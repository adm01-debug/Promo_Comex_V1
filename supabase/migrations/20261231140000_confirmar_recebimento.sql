-- E179 (parte 2) - confirmar_recebimento fecha a conferencia como o contrato pede
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md (funcao: confirmar_recebimento),
-- plano/etapas/F12_banco_funcoes_e_visoes.md (E179) e codigos_de_erro.md (CX063, CX064).
-- O que esta migration corrige:
--   1. gravava status 'divergencia', que nao existe no dominio status_recebimento
--      (CHECK violado: toda conferencia com divergencia falhava com 23514);
--   2. recusava com CX024 em vez de CX063; conferia recebimento do Estoki (CX064 ausente);
--   3. nao gravava o marco 'conferido';
--   4. nao exigia quantidade_recebida nos itens;
--   5. nao abria ocorrencia nem reclamacao ao fornecedor na divergencia;
--   6. devolvia void em vez de jsonb;
--   7. gravava severidade 'alto' no alerta, fora do dominio severidade (e 'alta');
--   8. inseria o alerta sem regra_id (NOT NULL) e sem regra; a regra propria RECEBIMENTO_DIVERGENCIA
--      entra aqui (o resto das 49 e da E217) e a chave_dedup segue o formato da E164.
-- Idempotente. Reversao em supabase/rollbacks/20261231140000_revert_confirmar_recebimento.sql

begin;


create or replace function public.confirmar_recebimento(
  recebimento_id uuid, itens jsonb default '[]'::jsonb, origem_chamada text default 'pessoa')
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $frec$
declare
  v_r record;
  v_p record;
  v_pedido record;
  v_it jsonb;
  v_item record;
  v_conf boolean := true;
  v_div integer := 0;
  v_avaria numeric := 0;
  v_falta numeric := 0;
  v_fora numeric := 0;
  v_tipo public.tipo_ocorrencia;
  v_motivo text;
  v_marco uuid;
  v_oc uuid;
  v_rec uuid;
  v_prazo smallint;
  v_titulo text;
  v_desc text;
  v_status public.status_recebimento;
begin
  if coalesce(origem_chamada, 'pessoa') <> 'estoki'
     and not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;

  select r.* into v_r from public.recebimento r
   where r.id = confirmar_recebimento.recebimento_id for update;
  if not found then
    raise exception 'Recebimento nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_r.status not in ('aguardando', 'em_conferencia') then
    raise exception 'Este recebimento ja foi confirmado.' using errcode = 'P0001', detail = 'CX063';
  end if;
  -- o recebimento e do Estoki: aqui so leitura, quem fecha e o tratador do evento (E295/E299)
  if coalesce(origem_chamada, 'pessoa') <> 'estoki' and (
       v_r.origem = 'estoki'
       or exists (select 1 from public.configuracao_sistema c
                   where c.tenant_id = v_r.tenant_id and c.chave = 'recebimento_modo'
                     and c.valor = '"estoki"'::jsonb)) then
    raise exception 'O recebimento e conferido no Estoki.' using errcode = 'P0001', detail = 'CX064';
  end if;

  select p.* into v_p from public.processo_importacao p where p.id = v_r.processo_id;
  if v_r.conferente_id is null then
    update public.recebimento set conferente_id = auth.uid() where id = v_r.id;
  end if;

  for v_it in select * from jsonb_array_elements(coalesce(itens, '[]'::jsonb))
  loop
    if nullif(v_it->>'quantidade_recebida', '') is null then
      raise exception 'Informe a quantidade recebida de cada item.' using errcode = 'P0001', detail = 'CX001';
    end if;

    update public.recebimento_item k
       set quantidade_recebida = (v_it->>'quantidade_recebida')::numeric,
           quantidade_avariada = coalesce((v_it->>'quantidade_avariada')::numeric, k.quantidade_avariada),
           quantidade_fora_especificacao = coalesce((v_it->>'quantidade_fora_especificacao')::numeric,
                                                    k.quantidade_fora_especificacao),
           observacao = coalesce(v_it->>'observacao', k.observacao),
           updated_at = now()
     where k.id = nullif(v_it->>'id', '')::uuid and k.recebimento_id = v_r.id;

    if not found then
      raise exception 'Item do recebimento nao encontrado.' using errcode = 'P0001', detail = 'CX012';
    end if;
    if coalesce((v_it->>'quantidade_avariada')::numeric, 0) > 0
       or coalesce((v_it->>'quantidade_fora_especificacao')::numeric, 0) > 0 then
      v_conf := false;
    end if;
  end loop;

  -- item sem quantidade recebida trava a conferencia
  if exists (select 1 from public.recebimento_item k
              where k.recebimento_id = v_r.id and k.quantidade_recebida is null) then
    raise exception 'Informe a quantidade recebida de cada item.' using errcode = 'P0001', detail = 'CX001';
  end if;

  select coalesce(count(*), 0),
         coalesce(sum(k.quantidade_avariada), 0),
         coalesce(sum(greatest(k.quantidade_esperada - k.quantidade_recebida, 0)), 0),
         coalesce(sum(k.quantidade_fora_especificacao), 0)
    into v_div, v_avaria, v_falta, v_fora
    from public.recebimento_item k
   where k.recebimento_id = v_r.id
     and (coalesce(k.divergencia, 0) <> 0
          or coalesce(k.quantidade_avariada, 0) > 0
          or coalesce(k.quantidade_fora_especificacao, 0) > 0);
  if v_div > 0 then
    v_conf := false;
  end if;

  -- linha de recebimento sem item (Estoki manda so o total) nao fica pendurada
  delete from public.recebimento_item k
   where k.recebimento_id = v_r.id and k.processo_item_id is null;

  -- soma o recebido em processo_item e leva ao pedido pelo gatilho da E177
  update public.processo_item i
     set quantidade_recebida = coalesce((
           select sum(k.quantidade_recebida) from public.recebimento_item k
            join public.recebimento rc on rc.id = k.recebimento_id
           where k.processo_item_id = i.id
             and rc.status in ('conferido', 'conferido_com_divergencia')), 0),
         updated_at = now()
   where i.processo_id = v_r.processo_id
     and i.id in (select k.processo_item_id from public.recebimento_item k where k.recebimento_id = v_r.id);

  update public.pedido_item pi
     set quantidade_recebida = coalesce((
           select sum(i.quantidade_recebida) from public.processo_item i
            where i.pedido_item_id = pi.id), 0),
         updated_at = now()
   where pi.id in (select i.pedido_item_id from public.processo_item i
                    where i.processo_id = v_r.processo_id and i.pedido_item_id is not null);

  update public.recebimento
     set status = case when v_conf then 'conferido' else 'conferido_com_divergencia' end,
         recebido_em = coalesce(recebido_em, now()), updated_at = now()
   where id = v_r.id
  returning status into v_status;

  -- marco 'conferido' (E116/E179), gravado por conta propria porque o tratador do Estoki
  -- roda como servico e registrar_marco exige papel de pessoa
  perform public.recalcular_previsoes_processo(v_p.id);

  select t.id into v_marco from public.marco_tipo t
   where t.codigo = 'conferido'
     and (t.tenant_id is null or t.tenant_id = v_r.tenant_id)
   order by t.tenant_id nulls last limit 1;
  if v_marco is not null then
    insert into public.processo_marco (tenant_id, processo_id, marco_tipo_id, previsto_original,
      previsto_atual, realizado_em, origem)
    values (v_r.tenant_id, v_p.id, v_marco, now(), now(), now(), 'manual')
    on conflict (processo_id, marco_tipo_id) do nothing;
  end if;

  if not v_conf then
    -- motivo na ordem do contrato: falta, qualidade, divergencia de especificacao
    if v_falta > 0 then
      v_tipo := 'falta'; v_motivo := 'falta';
    elsif v_avaria > 0 then
      v_tipo := 'avaria'; v_motivo := 'qualidade';
    else
      v_tipo := 'outro'; v_motivo := 'divergencia_especificacao';
    end if;

    v_prazo := coalesce((
      select pe.prazo_reclamacao_dias from public.pedido_exterior pe
        join public.pedido_item pi on pi.pedido_id = pe.id
        join public.processo_item i on i.pedido_item_id = pi.id
       where i.processo_id = v_p.id and pe.prazo_reclamacao_dias is not null
       limit 1), 30);
    v_titulo := case v_tipo
                  when 'falta' then 'Falta na conferencia do recebimento'
                  when 'avaria' then 'Avaria na conferencia do recebimento'
                  else 'Item fora da especificacao no recebimento' end;
    v_desc := 'Itens com divergencia: ' || v_div::text
      || case when v_falta > 0 then '; falta ' || v_falta::text else '' end
      || case when v_avaria > 0 then '; avaria ' || v_avaria::text else '' end
      || case when v_fora > 0 then '; fora de especificacao ' || v_fora::text else '' end;

    insert into public.ocorrencia (tenant_id, processo_id, tipo, severidade, titulo, descricao_md,
      detectada_por, prazo_solucao, created_by)
    values (v_r.tenant_id, v_p.id, v_tipo, 'alta', v_titulo, v_desc, 'pessoa',
      (coalesce(v_r.recebido_em, now())::date + v_prazo), auth.uid())
    returning id into v_oc;

    -- reclama ao fornecedor do pedido do processo, se houver
    select pe.id as pedido_id, pe.fornecedor_id into v_pedido
      from public.pedido_item pi
      join public.pedido_exterior pe on pe.id = pi.pedido_id
      join public.processo_item i on i.pedido_item_id = pi.id
      join public.recebimento_item k on k.processo_item_id = i.id
     where k.recebimento_id = v_r.id and coalesce(k.divergencia, 0) <> 0
     limit 1;

    if v_pedido.fornecedor_id is not null then
      insert into public.reclamacao_fornecedor (tenant_id, processo_id, pedido_id, fornecedor_id,
        ocorrencia_id, motivo, descricao_md, quantidade_afetada, aberta_em, created_by)
      values (v_r.tenant_id, v_p.id, v_pedido.pedido_id, v_pedido.fornecedor_id, v_oc, v_motivo, v_desc,
        v_falta + v_avaria + v_fora, coalesce(v_r.recebido_em, now())::date, auth.uid())
      returning id into v_rec;
    end if;

    -- alerta pela regra da E217 ('DADO_BANCARIO_ALTERADO' nao serve aqui: e de mudanca de conta).
    -- A regra QUE ESTA FUNCAO USA entra junto, uma so (bloco PENDENTE da E217); os canais e os
    -- papeis seguem a tabela da E217: alta -> sistema+email, responsavel do processo.
    insert into public.regra_alerta (tenant_id, codigo, nome, descricao_md, tipo, gatilho, evento_origem,
      parametros, severidade, canais, papeis_destino, avisa_externos, cria_ocorrencia, cria_tarefa, orientacao_md)
    values (v_r.tenant_id, 'RECEBIMENTO_DIVERGENCIA', 'Recebimento com divergencia',
      'Dispara quando a conferencia do recebimento fecha com falta, avaria ou item fora da especificacao. '
      || 'Padrao: alerta para o responsavel do processo e e-mail assim que o recebimento e conferido.',
      'conformidade', 'evento', 'recebimento.conferido', '{}'::jsonb, 'alta',
      array['sistema', 'email'], array['responsavel'], false, false, true,
      'Confira a ocorrencia e a reclamacao abertas com o fornecedor, reuna as fotos e a contagem e responda dentro '
      || 'do prazo de reclamacao do pedido. Antes de decidir com dinheiro, confirmar com o despachante e com o contador.')
    on conflict (codigo) do nothing;
    insert into public.alerta (tenant_id, regra_id, entidade_tipo, entidade_id, processo_id, severidade, titulo, mensagem,
      chave_dedup, status, vence_em)
    select v_r.tenant_id, g.id, 'recebimento', v_r.id, v_r.processo_id, 'alta', 'Recebimento com divergencia',
      'O recebimento tem ' || v_div::text || ' item(ns) com divergencia ou avaria.',
      'RECEBIMENTO_DIVERGENCIA|recebimento:' || v_r.id::text || '|conferido', 'aberto', current_date
      from public.regra_alerta g where g.codigo = 'RECEBIMENTO_DIVERGENCIA'
    on conflict (chave_dedup) do nothing;
  end if;

  perform public.registrar_atividade('recebimento', v_r.id, 'recebimento',
    case when v_conf then 'Recebimento conferido' else 'Recebimento com divergencia' end,
    jsonb_build_object('divergencias', v_div, 'ocorrencia_id', v_oc, 'reclamacao_id', v_rec));

  return jsonb_build_object('status', v_status, 'ocorrencia_id', v_oc, 'reclamacao_id', v_rec);
end;
$frec$;

comment on function public.confirmar_recebimento(uuid, jsonb, text) is
  'Fecha a conferencia: soma o recebido, grava o marco conferido e, na divergencia, abre ocorrencia e reclamacao ao fornecedor.';

revoke all on function public.confirmar_recebimento(uuid, jsonb, text) from public, anon;
grant execute on function public.confirmar_recebimento(uuid, jsonb, text) to authenticated, service_role;
drop function if exists public.confirmar_recebimento(uuid, jsonb);

do $prova$
declare v_falhas text[] := '{}';
begin
  if to_regprocedure('public.confirmar_recebimento(uuid,jsonb,text)') is null then
    v_falhas := v_falhas || array['confirmar_recebimento ausente'];
  end if;
  if to_regprocedure('public.confirmar_recebimento(uuid,jsonb)') is not null then
    v_falhas := v_falhas || array['assinatura antiga de confirmar_recebimento sobreviveu'];
  end if;

  if has_function_privilege('anon', 'public.confirmar_recebimento(uuid,jsonb,text)', 'execute') then
    v_falhas := v_falhas || array['anon executa confirmar_recebimento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E179 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '179');