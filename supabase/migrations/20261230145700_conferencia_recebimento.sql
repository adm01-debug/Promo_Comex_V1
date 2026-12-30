-- E179 - executar_conferencia_cruzada e confirmar_recebimento
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261226210000_revert_conferencia_recebimento.sql

begin;


create or replace function public.executar_conferencia_cruzada(processo_id uuid, tolerancia_pct numeric default 1)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $fcx$
declare
  v_p record;
  v_tol numeric := coalesce(tolerancia_pct, 1);
  v_n integer := 0;
  r record;
  v_valores text[];
  v_base text;
  v_dif numeric;
  v_confere boolean;
  v_grav text;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente','finance']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select p.* into v_p from public.processo_importacao p where p.id = executar_conferencia_cruzada.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  delete from public.conferencia_cruzada c where c.processo_id = v_p.id and not c.resolvido;

  for r in
    select i.id as item_ref, i.descricao,
           (i.quantidade * i.preco_unitario)::numeric(14,2) as pedido,
           (select pi.preco_unitario from public.pedido_item pi
             join public.pedido_exterior pe on pe.id = pi.pedido_id
             join public.processo_item cx on cx.pedido_item_id = pi.id
            where cx.id = i.id limit 1) as preco_pedido,
           (select coalesce(sum(k.quantidade), 0) from public.recebimento_item k
              join public.recebimento rc on rc.id = k.recebimento_id
             where k.processo_item_id = i.id and rc.status in ('conferido','divergencia')) as recebido
      from public.processo_item i where i.processo_id = v_p.id
  loop
    -- quantidade declarada x recebida
    if r.recebido is not null then
      v_dif := abs(coalesce(r.recebido, 0) - coalesce(r.pedido, 0));
      v_confere := v_dif <= greatest(0, coalesce(r.pedido, 0)) * (v_tol / 100.0);
      v_grav := case when v_confere then 'baixa' when v_dif > coalesce(r.pedido, 0) * 0.1 then 'critica' else 'media' end;
      insert into public.conferencia_cruzada (tenant_id, processo_id, executada_em, executada_por, campo,
        item_ref, valor_pedido, valor_recebido, confere, tolerancia_aplicada, gravidade)
      values (v_p.tenant_id, v_p.id, now(), auth.uid(), 'quantidade', r.item_ref::text,
        coalesce(r.pedido, 0)::text, coalesce(r.recebido, 0)::text, v_confere, v_tol || '%', v_grav);
      v_n := v_n + 1;
    end if;
  end loop;

  -- totais do processo x declaracao de importacao
  declare
    v_total_proc numeric;
    v_total_decl numeric;
  begin
    select coalesce(sum(i.quantidade * i.preco_unitario), 0) into v_total_proc
      from public.processo_item i where i.processo_id = v_p.id;
    select coalesce(sum(value::numeric), 0) into v_total_decl
      from public.declaracao_item d join public.declaracao_importacao di on di.id = d.declaracao_id
     where di.processo_id = v_p.id;
    if v_total_decl > 0 then
      v_dif := abs(v_total_decl - v_total_proc);
      v_confere := v_dif <= greatest(v_total_proc, 0) * (v_tol / 100.0);
      insert into public.conferencia_cruzada (tenant_id, processo_id, executada_em, executada_por, campo,
        valor_pedido, valor_declaracao, confere, tolerancia_aplicada, gravidade)
      values (v_p.tenant_id, v_p.id, now(), auth.uid(), 'valor_total',
        v_total_proc::text, v_total_decl::text, v_confere, v_tol || '%',
        case when v_confere then 'baixa' when v_dif > v_total_proc * 0.1 then 'critica' else 'media' end);
      v_n := v_n + 1;
    end if;
  end;

  perform public.registrar_atividade('processo_importacao', v_p.id, 'conferencia',
    'Conferencia cruzada executada', jsonb_build_object('achados', v_n, 'tolerancia_pct', v_tol));
  return v_n;
end;
$fcx$;

comment on function public.executar_conferencia_cruzada(uuid, numeric) is
  'Compara pedido, recebido e declarado; grava os achados com gravidade.';

create or replace function public.confirmar_recebimento(
  recebimento_id uuid, itens jsonb default '[]'::jsonb)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $frec$
declare
  v_r record;
  v_it jsonb;
  v_conf boolean := true;
  v_div integer := 0;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select r.* into v_r from public.recebimento r where r.id = confirmar_recebimento.recebimento_id for update;
  if not found then
    raise exception 'Recebimento nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_r.status in ('conferido','cancelado') then
    raise exception 'Recebimento ja conferido ou cancelado.' using errcode = 'P0001', detail = 'CX024';
  end if;

  for v_it in select * from jsonb_array_elements(coalesce(itens, '[]'::jsonb))
  loop
    update public.recebimento_item k
       set quantidade_recebida = coalesce((v_it->>'quantidade_recebida')::numeric, k.quantidade_recebida),
           quantidade_avariada = coalesce((v_it->>'quantidade_avariada')::numeric, k.quantidade_avariada),
           quantidade_fora_especificacao = coalesce((v_it->>'quantidade_fora_especificacao')::numeric, k.quantidade_fora_especificacao),
           divergencia = coalesce((v_it->>'quantidade_recebida')::numeric, k.quantidade_recebida)
                        - coalesce(k.quantidade_esperada, 0),
           observacao = coalesce(v_it->>'observacao', k.observacao),
           updated_at = now()
     where k.id = nullif(v_it->>'id', '')::uuid and k.recebimento_id = v_r.id;

    if coalesce((v_it->>'quantidade_avariada')::numeric, 0) > 0
       or coalesce((v_it->>'quantidade_fora_especificacao')::numeric, 0) > 0 then
      v_conf := false;
    end if;
  end loop;

  select coalesce(count(*), 0) into v_div from public.recebimento_item k
   where k.recebimento_id = v_r.id and coalesce(k.divergencia, 0) <> 0;
  if v_div > 0 then
    v_conf := false;
  end if;

  delete from public.recebimento_item k
   where k.recebimento_id = v_r.id and k.processo_item_id is null;

  -- quantidades recebidas por item do processo
  update public.processo_item i
     set quantidade_recebida = coalesce((
           select sum(k.quantidade_recebida) from public.recebimento_item k
            join public.recebimento rc on rc.id = k.recebimento_id
           where k.processo_item_id = i.id and rc.status in ('conferido','divergencia')), 0),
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
     set status = case when v_conf then 'conferido' else 'divergencia' end, updated_at = now()
   where id = v_r.id;

  if not v_conf then
    insert into public.alerta (tenant_id, entidade_tipo, entidade_id, processo_id, severidade, titulo, mensagem,
      chave_dedup, status, vence_em)
    values (v_r.tenant_id, 'recebimento', v_r.id, v_r.processo_id, 'alto', 'Recebimento com divergencia',
      'O recebimento tem ' || v_div::text || ' item(ns) com divergencia ou avaria.',
      'RECEBIMENTO_DIVERGENCIA:' || v_r.id::text, 'aberto', current_date)
    on conflict do nothing;
  end if;

  perform public.registrar_atividade('recebimento', v_r.id, 'recebimento',
    case when v_conf then 'Recebimento conferido' else 'Recebimento com divergencia' end,
    jsonb_build_object('divergencias', v_div));
end;
$frec$;

comment on function public.confirmar_recebimento(uuid, jsonb) is
  'Confere o recebimento, atualiza quantidades recebidas e abre alerta se houver divergencia.';

revoke all on function public.executar_conferencia_cruzada(uuid, numeric) from public, anon;
revoke all on function public.confirmar_recebimento(uuid, jsonb) from public, anon;
grant execute on function public.executar_conferencia_cruzada(uuid, numeric) to authenticated, service_role;
grant execute on function public.confirmar_recebimento(uuid, jsonb) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.executar_conferencia_cruzada(uuid,numeric)') is null then
    v_falhas := v_falhas || array['executar_conferencia_cruzada ausente'];
  end if;
  if to_regprocedure('public.confirmar_recebimento(uuid,jsonb)') is null then
    v_falhas := v_falhas || array['confirmar_recebimento ausente'];
  end if;
  if to_regprocedure('public.confirmar_recebimento(uuid,jsonb)') is not null then
    v_anon := has_function_privilege('anon', 'public.confirmar_recebimento(uuid,jsonb)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa confirmar_recebimento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E179 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '179');
