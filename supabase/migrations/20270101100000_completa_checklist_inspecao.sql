-- E170/E181 - completa o contrato: item avulso, atribuicao, licao que vira item, contagem de
-- pendencias, indice unico do checklist (sem ele a instanciacao duplicava), condicao avaliada por
-- funcao acessivel e decidir_inspecao com a assinatura (inspecao_id, decisao, parecer).
-- * processo_checklist_item nasceu sem o UQ (processo_id, etapa_id, modelo_item_id) que o contrato
--   manda e que o "ON CONFLICT" da instanciacao precisa; o indice unico parcial entra antes.
-- * decidir_inspecao antiga era (inspecao_id, parecer, liberar, motivo) e nao gravava o marco
--   inspecao_aprovada nem reavaliava a condicao inspecao_reprovada: ganha a assinatura do contrato
--   e a antiga e removida depois da nova existir.
-- Idempotente. Reversao em supabase/rollbacks/20270101110000_completa_checklist_inspecao.sql

begin;

-- ------------------------------------------------------------------
-- UQ do contrato (E115): voltar e avancar de novo nunca duplica item
-- ------------------------------------------------------------------
create unique index if not exists uq_processo_checklist_item_modelo
  on public.processo_checklist_item (processo_id, etapa_id, modelo_item_id)
  where modelo_item_id is not null;

-- ------------------------------------------------------------------
-- contagem de pendencias obrigatorias (interna, usada pelas outras etapas)
-- ------------------------------------------------------------------
create or replace function public.contar_pendencias_processo(p_processo_id uuid)
returns integer
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select count(*)::integer
    from public.processo_checklist_item i
    join public.processo_importacao p on p.id = i.processo_id
   where i.processo_id = p_processo_id
     and i.obrigatorio
     and i.status in ('pendente', 'bloqueado')
     and exists (select 1 from public.kanban_etapa e
                  where e.id = i.etapa_id and e.ordem <= coalesce(
                    (select e2.ordem from public.kanban_etapa e2 where e2.id = p.etapa_id), 32767));
$$;

comment on function public.contar_pendencias_processo(uuid) is
  'Conta os itens obrigatorios pendentes ou bloqueados da etapa atual e das anteriores (contrato dados_06_processo).';

revoke all on function public.contar_pendencias_processo(uuid) from public, anon, authenticated;
grant execute on function public.contar_pendencias_processo(uuid) to service_role;

-- ------------------------------------------------------------------
-- avaliar_condicao_item: nome interno do contrato para checklist_condicao_vale
-- ------------------------------------------------------------------
create or replace function public.avaliar_condicao_item(processo_id uuid, condicao public.condicao_item_checklist)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select public.checklist_condicao_vale(
           processo_id,
           (select p.tenant_id from public.processo_importacao p where p.id = processo_id),
           condicao);
$$;

comment on function public.avaliar_condicao_item(uuid, public.condicao_item_checklist) is
  'Diz se a condicao vale para o processo; nome interno usado por instanciar_checklist_etapa (E170).';

revoke all on function public.avaliar_condicao_item(uuid, public.condicao_item_checklist) from public, anon, authenticated;
grant execute on function public.avaliar_condicao_item(uuid, public.condicao_item_checklist) to service_role;

-- ------------------------------------------------------------------
-- instanciar_checklist_etapa: ON CONFLICT no indice novo (contrato, regra 1 da F12)
-- ------------------------------------------------------------------
create or replace function public.instanciar_checklist_etapa(processo_id uuid, etapa_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $$
#variable_conflict use_variable
declare
  v_p record;
  v_etapa uuid := etapa_id;
  v_criados integer := 0;
begin
  select p.id, p.tenant_id, p.modal, p.modalidade, p.tipo_compra, p.etapa_id into v_p
    from public.processo_importacao p where p.id = processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[])
     and coalesce(current_setting('comex.chamada_interna', true), 'off') <> 'on' then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_etapa is null then
    v_etapa := v_p.etapa_id;
  end if;
  if v_etapa is null then
    return 0;
  end if;

  insert into public.processo_checklist_item
    (tenant_id, processo_id, etapa_id, modelo_item_id, codigo, ordem, titulo, tipo, obrigatorio,
     status, papel_responsavel, responsavel_id, prazo)
  select v_p.tenant_id, v_p.id, v_etapa, m.id, m.codigo, m.ordem, m.titulo, m.tipo, m.obrigatorio,
         'pendente', m.papel_responsavel,
         (select pp.usuario_id from public.processo_participante pp
           where pp.processo_id = v_p.id and pp.papel = m.papel_responsavel::text
           order by pp.created_at limit 1),
         (current_date + coalesce(m.prazo_dias_na_etapa, 0))
    from public.kanban_etapa_item_modelo m
   where m.etapa_id = v_etapa
     and m.ativo
     and (m.aplica_modais is null or cardinality(m.aplica_modais) = 0 or v_p.modal is null
          or v_p.modal = any (m.aplica_modais))
     and (m.aplica_modalidades is null or cardinality(m.aplica_modalidades) = 0 or v_p.modalidade is null
          or v_p.modalidade = any (m.aplica_modalidades))
     and public.checklist_condicao_vale(v_p.id, v_p.tenant_id, m.condicao)
     and not exists (select 1 from public.processo_checklist_item x
                      where x.processo_id = v_p.id and x.etapa_id = v_etapa
                        and x.modelo_item_id = m.id);
  get diagnostics v_criados = row_count;

  -- pendente cuja condicao deixou de valer vira nao_se_aplica; o que voltou a valer volta a pendente
  update public.processo_checklist_item i
     set status = 'nao_se_aplica', updated_at = now()
    from public.kanban_etapa_item_modelo m
   where i.processo_id = v_p.id and i.etapa_id = v_etapa and i.modelo_item_id = m.id
     and i.status = 'pendente'
     and not public.checklist_condicao_vale(v_p.id, v_p.tenant_id, m.condicao);

  update public.processo_checklist_item i
     set status = 'pendente', updated_at = now()
    from public.kanban_etapa_item_modelo m
   where i.processo_id = v_p.id and i.etapa_id = v_etapa and i.modelo_item_id = m.id
     and i.status = 'nao_se_aplica'
     and public.checklist_condicao_vale(v_p.id, v_p.tenant_id, m.condicao);

  perform public.recalcular_pendencias_processo(v_p.id);

  return coalesce(v_criados, 0);
end;
$$;

comment on function public.instanciar_checklist_etapa(uuid, uuid) is
  'Copia para o processo os itens do modelo que se aplicam ao modal, a modalidade e a condicao; nunca duplica. Devolve quantos criou.';

revoke all on function public.instanciar_checklist_etapa(uuid, uuid) from public, anon;
grant execute on function public.instanciar_checklist_etapa(uuid, uuid) to authenticated, service_role;

-- ------------------------------------------------------------------
-- recalcular_pendencias_processo (interna): processo_importacao.pendencias_abertas
-- ------------------------------------------------------------------
create or replace function public.recalcular_pendencias_processo(p_processo_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_n integer;
begin
  v_n := public.contar_pendencias_processo(p_processo_id);
  update public.processo_importacao
     set pendencias_abertas = v_n, updated_at = now()
   where id = p_processo_id and pendencias_abertas is distinct from v_n;
  return v_n;
end;
$$;

comment on function public.recalcular_pendencias_processo(uuid) is
  'Grava em processo_importacao.pendencias_abertas a contagem atual (E170, item 6).';

revoke all on function public.recalcular_pendencias_processo(uuid) from public, anon, authenticated;
grant execute on function public.recalcular_pendencias_processo(uuid) to service_role;

-- ------------------------------------------------------------------
-- adicionar_item_checklist: item avulso, so daquele processo
-- ------------------------------------------------------------------
create or replace function public.adicionar_item_checklist(processo_id uuid, etapa_id uuid, dados jsonb)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
#variable_conflict use_variable
declare
  v_p record;
  v_etapa uuid := etapa_id;
  v_id uuid;
  v_titulo text := nullif(btrim(coalesce(dados ->> 'titulo', '')), '');
  v_ordem smallint;
begin
  select p.id, p.tenant_id, p.etapa_id into v_p from public.processo_importacao p where p.id = processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente','finance']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_titulo is null then
    raise exception 'Informe o titulo do item.' using errcode = 'P0001', detail = 'CX010';
  end if;
  if v_etapa is null then
    v_etapa := v_p.etapa_id;
  end if;
  if v_etapa is null then
    raise exception 'O processo ainda nao esta em nenhuma etapa.' using errcode = 'P0001', detail = 'CX010';
  end if;
  if not exists (select 1 from public.kanban_etapa e where e.id = v_etapa) then
    raise exception 'Etapa nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;

  select coalesce(max(i.ordem), 0) + 1 into v_ordem
    from public.processo_checklist_item i
   where i.processo_id = v_p.id and i.etapa_id = v_etapa;

  insert into public.processo_checklist_item
    (tenant_id, processo_id, etapa_id, modelo_item_id, codigo, ordem, titulo, tipo, obrigatorio,
     status, papel_responsavel, responsavel_id, prazo, observacao)
  values (v_p.tenant_id, v_p.id, v_etapa, null,
          nullif(btrim(coalesce(dados ->> 'codigo', '')), ''),
          v_ordem, v_titulo,
          coalesce(nullif(btrim(coalesce(dados ->> 'tipo', '')), ''), 'manual'),
          coalesce((dados ->> 'obrigatorio')::boolean, true),
          'pendente',
          nullif(btrim(coalesce(dados ->> 'papel_responsavel', '')), '')::public.papel_no_processo,
          nullif(btrim(coalesce(dados ->> 'responsavel_id', '')), '')::uuid,
          nullif(btrim(coalesce(dados ->> 'prazo', '')), '')::date,
          nullif(btrim(coalesce(dados ->> 'observacao', '')), ''))
  returning id into v_id;

  perform public.registrar_atividade('processo_checklist_item', v_id, 'checklist',
    'Item avulso ' || v_titulo,
    jsonb_build_object('processo_id', v_p.id, 'etapa_id', v_etapa));
  perform public.recalcular_pendencias_processo(v_p.id);
  return v_id;
end;
$$;

comment on function public.adicionar_item_checklist(uuid, uuid, jsonb) is
  'Cria item avulso do checklist (modelo_item_id nulo); titulo obrigatorio em dados.';

revoke all on function public.adicionar_item_checklist(uuid, uuid, jsonb) from public, anon;
grant execute on function public.adicionar_item_checklist(uuid, uuid, jsonb) to authenticated, service_role;

-- ------------------------------------------------------------------
-- atribuir_item_checklist: muda responsavel e prazo
-- ------------------------------------------------------------------
create or replace function public.atribuir_item_checklist(item_id uuid, responsavel_id uuid, prazo date)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
#variable_conflict use_variable
declare
  v_i record;
begin
  select i.id, i.processo_id, i.titulo, i.responsavel_id, i.prazo into v_i
    from public.processo_checklist_item i where i.id = item_id;
  if not found then
    raise exception 'Item de checklist nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente','finance']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if responsavel_id is not null
     and not exists (select 1 from public.processo_participante pp
                      where pp.processo_id = v_i.processo_id and pp.usuario_id = responsavel_id)
     and not exists (select 1 from public.processo_importacao p
                      join public.acesso_usuario u on u.colaborador_id = responsavel_id
                     where p.id = v_i.processo_id) then
    raise exception 'O responsavel nao participa deste processo.' using errcode = 'P0001', detail = 'CX010';
  end if;

  update public.processo_checklist_item i
     set responsavel_id = coalesce(atribuir_item_checklist.responsavel_id, i.responsavel_id),
         prazo = coalesce(atribuir_item_checklist.prazo, i.prazo),
         updated_at = now()
   where i.id = v_i.id;

  perform public.registrar_atividade('processo_checklist_item', v_i.id, 'checklist',
    'Item ' || v_i.titulo || ' atribuido',
    jsonb_build_object('processo_id', v_i.processo_id, 'responsavel_id', responsavel_id, 'prazo', prazo));
end;
$$;

comment on function public.atribuir_item_checklist(uuid, uuid, date) is
  'Troca responsavel e prazo do item do checklist; nulo mantem o valor atual.';

revoke all on function public.atribuir_item_checklist(uuid, uuid, date) from public, anon;
grant execute on function public.atribuir_item_checklist(uuid, uuid, date) to authenticated, service_role;

-- ------------------------------------------------------------------
-- licao_virar_item: a licao vira item do modelo e fica marcada
-- ------------------------------------------------------------------
create or replace function public.licao_virar_item(licao_id uuid, etapa_id uuid, dados jsonb)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
#variable_conflict use_variable
declare
  v_l record;
  v_titulo text := nullif(btrim(coalesce(dados ->> 'titulo', '')), '');
  v_codigo text := nullif(btrim(coalesce(dados ->> 'codigo', '')), '');
  v_ordem smallint;
  v_modelo uuid;
begin
  select l.id, l.tenant_id, l.processo_id, l.o_que_fazer_diferente_md into v_l
    from public.licao_aprendida l where l.id = licao_id;
  if not found then
    raise exception 'Licao nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_titulo is null then
    raise exception 'Informe o titulo do item.' using errcode = 'P0001', detail = 'CX010';
  end if;
  if not exists (select 1 from public.kanban_etapa e where e.id = etapa_id) then
    raise exception 'Etapa nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;

  select coalesce(max(m.ordem), 0) + 1 into v_ordem
    from public.kanban_etapa_item_modelo m where m.etapa_id = licao_virar_item.etapa_id;

  insert into public.kanban_etapa_item_modelo
    (tenant_id, etapa_id, codigo, ordem, titulo, ajuda_md, tipo, obrigatorio, papel_responsavel, ativo)
  values (v_l.tenant_id, licao_virar_item.etapa_id,
          coalesce(v_codigo, 'licao_' || substr(v_l.id::text, 1, 8)),
          v_ordem, v_titulo,
          coalesce(nullif(btrim(coalesce(dados ->> 'ajuda_md', '')), ''), v_l.o_que_fazer_diferente_md),
          coalesce(nullif(btrim(coalesce(dados ->> 'tipo', '')), ''), 'manual'),
          coalesce((dados ->> 'obrigatorio')::boolean, false),
          nullif(btrim(coalesce(dados ->> 'papel_responsavel', '')), '')::public.papel_no_processo,
          true)
  returning id into v_modelo;

  update public.licao_aprendida l
     set virou_item_de_checklist = true, kanban_item_modelo_id = v_modelo, updated_at = now()
   where l.id = v_l.id;

  perform public.registrar_atividade('licao_aprendida', v_l.id, 'checklist',
    'Licao virou item de checklist',
    jsonb_build_object('etapa_id', etapa_id, 'modelo_item_id', v_modelo, 'processo_id', v_l.processo_id));

  -- o processo de origem ja recebe o item
  if v_l.processo_id is not null then
    perform set_config('comex.chamada_interna', 'on', true);
    perform public.instanciar_checklist_etapa(v_l.processo_id, licao_virar_item.etapa_id);
    perform set_config('comex.chamada_interna', 'off', true);
  end if;

  return v_modelo;
end;
$$;

comment on function public.licao_virar_item(uuid, uuid, jsonb) is
  'Cria o item em kanban_etapa_item_modelo e marca a licao como virou item de checklist.';

revoke all on function public.licao_virar_item(uuid, uuid, jsonb) from public, anon;
grant execute on function public.licao_virar_item(uuid, uuid, jsonb) to authenticated, service_role;

-- ------------------------------------------------------------------
-- marcar_checklist_item: recalcula pendencias e nao aceita item automatico a mao
-- ------------------------------------------------------------------
create or replace function public.marcar_checklist_item(
  item_id uuid, status text, observacao text default null, anexo_id uuid default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
#variable_conflict use_variable
declare
  v_i record;
  v_status text := lower(btrim(coalesce(status, '')));
  v_ator uuid;
  v_modelo record;
  v_ok boolean := false;
begin
  select i.*, p.status as processo_status,
         coalesce(m.tipo, i.tipo::text) as tipo_item,
         m.campo_referencia, m.documento_tipo_id, m.verificacao_modelo_id
    into v_i
    from public.processo_checklist_item i
    join public.processo_importacao p on p.id = i.processo_id
    left join public.kanban_etapa_item_modelo m on m.id = i.modelo_item_id
   where i.id = marcar_checklist_item.item_id;
  if not found then
    raise exception 'Item de checklist nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente','finance']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_status not in ('pendente', 'feito', 'bloqueado', 'dispensado', 'nao_se_aplica') then
    raise exception 'Situacao do item invalida.' using errcode = 'P0001', detail = 'CX010';
  end if;
  if v_i.tipo_item = 'automatico' and v_status = 'feito' then
    raise exception 'Item automatico nao e marcado a mao.' using errcode = 'P0001', detail = 'CX010';
  end if;
  -- dispensar item obrigatorio: motivo e papel de compra
  if v_status = 'dispensado' and v_i.obrigatorio then
    if coalesce(btrim(observacao), '') = '' then
      raise exception 'Item obrigatorio so pode ser dispensado com motivo.' using errcode = 'P0001', detail = 'CX010';
    end if;
    if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[]) then
      raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
    end if;
  end if;

  -- evidencia por tipo de item (E170, "Detalhes que nao podem faltar")
  if v_status = 'feito' and v_i.obrigatorio then
    if v_i.tipo_item in ('documento', 'pagamento', 'campo_preenchido', 'verificacao') then
      if v_i.tipo_item = 'documento' then
        v_ok := v_i.documento_id is not null
          and exists (select 1 from public.processo_documento d
                       where d.id = v_i.documento_id and d.situacao::text = 'aprovado');
        if not v_ok and v_i.documento_tipo_id is not null then
          select d.id into v_i.documento_id
            from public.processo_documento d
           where d.processo_id = v_i.processo_id and d.documento_tipo_id = v_i.documento_tipo_id
             and d.situacao::text = 'aprovado'
           order by d.created_at desc limit 1;
          v_ok := v_i.documento_id is not null;
        end if;
      elsif v_i.tipo_item = 'pagamento' then
        v_ok := exists (select 1 from public.pagamento_exterior g
                         where g.processo_id = v_i.processo_id
                           and g.status::text in ('enviado', 'confirmado_pelo_fornecedor'));
      elsif v_i.tipo_item = 'campo_preenchido' then
        if v_i.campo_referencia is null
           or v_i.campo_referencia !~ '^[a-z_]+[.][a-z_]+$'
           or split_part(v_i.campo_referencia, '.', 1) not in
              ('processo_importacao', 'embarque', 'conteiner', 'declaracao_importacao',
               'transporte_interno', 'recebimento', 'pedido_exterior') then
          raise exception 'Campo de referencia desconhecido para este item.'
            using errcode = 'P0001', detail = 'CX011';
        end if;
        execute format('select exists (select 1 from public.%I t where t.processo_id = $1 and %I is not null)',
                       split_part(v_i.campo_referencia, '.', 1), split_part(v_i.campo_referencia, '.', 2))
          into v_ok using v_i.processo_id;
      elsif v_i.tipo_item = 'verificacao' then
        v_ok := v_i.verificacao_modelo_id is not null and exists (
          select 1 from public.verificacao_execucao v
           where v.modelo_id = v_i.verificacao_modelo_id
             and v.status::text = 'concluida'
             and ((v.entidade_tipo = 'processo_importacao' and v.entidade_id = v_i.processo_id)
               or exists (select 1 from public.processo_item cx
                            join public.pedido_exterior pe on pe.id = cx.pedido_id
                           where cx.processo_id = v_i.processo_id and v.entidade_tipo = 'pedido_exterior'
                             and v.entidade_id = pe.id)));
      end if;
    elsif v_i.anexo_id is not null or anexo_id is not null then
      v_ok := true;
    end if;
    if not v_ok then
      raise exception 'Falta a evidencia deste item: documento aprovado ou pagamento enviado.'
        using errcode = 'P0001', detail = 'CX011';
    end if;
  end if;

  select u.colaborador_id into v_ator from public.acesso_usuario u where u.auth_user_id = auth.uid();

  update public.processo_checklist_item i
     set status = v_status,
         observacao = coalesce(marcar_checklist_item.observacao, i.observacao),
         motivo_dispensa = case when v_status = 'dispensado' then marcar_checklist_item.observacao
                                when v_status in ('pendente', 'bloqueado') then null
                                else i.motivo_dispensa end,
         anexo_id = coalesce(marcar_checklist_item.anexo_id, i.anexo_id),
         documento_id = coalesce(v_i.documento_id, i.documento_id),
         feito_por = case when v_status = 'feito' then coalesce(v_ator, i.feito_por) else null end,
         feito_em = case when v_status = 'feito' then now() else null end,
         updated_at = now()
   where i.id = v_i.id;

  perform public.registrar_atividade('processo_checklist_item', v_i.id, 'checklist',
    'Item ' || v_i.titulo || ' -> ' || v_status,
    jsonb_build_object('processo_id', v_i.processo_id, 'etapa_id', v_i.etapa_id, 'status', v_status));
  perform public.recalcular_pendencias_processo(v_i.processo_id);
end;
$$;

comment on function public.marcar_checklist_item(uuid, text, text, uuid) is
  'Conclui com a evidencia do tipo do item, dispensa com motivo ou reabre um item do checklist.';

revoke all on function public.marcar_checklist_item(uuid, text, text, uuid) from public, anon;
grant execute on function public.marcar_checklist_item(uuid, text, text, uuid) to authenticated, service_role;

-- ------------------------------------------------------------------
-- decidir_inspecao(inspecao_id, decisao, parecer): assinatura do contrato (E181)
-- ------------------------------------------------------------------
create or replace function public.decidir_inspecao(inspecao_id uuid, decisao text, parecer text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
#variable_conflict use_variable
declare
  v_i record;
  v_d text := lower(btrim(coalesce(decisao, '')));
  v_status_anterior text;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','diretor']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_d not in ('liberar', 'liberar_com_ressalva', 'barrar') then
    raise exception 'Decisao da inspecao invalida.' using errcode = 'P0001', detail = 'CX010';
  end if;

  select i.* into v_i from public.inspecao i where i.id = decidir_inspecao.inspecao_id for update;
  if not found then
    raise exception 'Inspecao nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_i.cancelado_em is not null then
    raise exception 'Inspecao cancelada.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if v_i.relatorio_anexo_id is null then
    raise exception 'O relatorio da inspecao ainda nao foi registrado.' using errcode = 'P0001', detail = 'CX071';
  end if;
  v_status_anterior := v_i.status::text;
  if v_status_anterior = 'reprovada' then
    if v_d = 'liberar' then
      raise exception 'Liberar inspecao reprovada exige coordenador, diretor ou administrador, com parecer.'
        using errcode = '42501', detail = 'CX072';
    end if;
    if v_d = 'liberar_com_ressalva'
       and (not public.comex_papel_em(array['admin','coordinator','diretor']::app_role[])
            or coalesce(btrim(parecer), '') = '') then
      raise exception 'Liberar inspecao reprovada exige coordenador, diretor ou administrador, com parecer.'
        using errcode = '42501', detail = 'CX072';
    end if;
  end if;

  update public.inspecao i
     set status = case v_d when 'liberar' then 'aprovada'
                           when 'liberar_com_ressalva' then 'aprovada_condicional'
                           else 'reprovada' end,
         parecer_md = coalesce(nullif(btrim(parecer), ''), i.parecer_md),
         libera_embarque = v_d <> 'barrar',
         decidido_por = auth.uid(), decidido_em = now(), updated_at = now()
   where i.id = v_i.id;

  if v_d = 'barrar' and v_i.processo_id is not null then
    insert into public.ocorrencia (tenant_id, processo_id, tipo, severidade, titulo, descricao_md, status)
    values (v_i.tenant_id, v_i.processo_id, 'reprovacao_qualidade', 'alta', 'Inspecao reprovada',
      coalesce(nullif(btrim(parecer), ''), 'Inspecao ' || coalesce(v_i.codigo, '') || ' reprovada.'),
      'aberta');
    insert into public.alerta (tenant_id, regra_id, entidade_tipo, entidade_id, processo_id, severidade,
      titulo, mensagem, chave_dedup, status, vence_em)
    select v_i.tenant_id, g.id, 'inspecao', v_i.id, v_i.processo_id, 'critica', 'Inspecao reprovada',
      'A inspecao ' || coalesce(v_i.codigo, '') || ' foi reprovada e segura o embarque.',
      'INSPECAO_REPROVADA|inspecao:' || v_i.id::text || '|barrar', 'aberto', current_date
      from public.regra_alerta g where g.codigo = 'INSPECAO_REPROVADA'
    on conflict (chave_dedup) do nothing;
  end if;

  -- liberacao grava o marco inspecao_aprovada quando existir
  if v_d <> 'barrar' and v_i.processo_id is not null then
    perform set_config('comex.chamada_interna', 'on', true);
    begin
      perform public.registrar_marco(v_i.processo_id, 'inspecao_aprovada', current_date, null);
    exception when others then
      null; -- sem o tipo de marco carregado nada quebra (regra 7 da F12)
    end;
    perform set_config('comex.chamada_interna', 'off', true);
  end if;

  perform public.registrar_atividade('inspecao', v_i.id, 'inspecao',
    case v_d when 'barrar' then 'Inspecao reprovada' else 'Inspecao liberada' end,
    jsonb_build_object('decisao', v_d, 'processo_id', v_i.processo_id));

  -- a condicao inspecao_reprovada pode ter mudado: refaz a lista da etapa atual
  if v_i.processo_id is not null then
    perform set_config('comex.chamada_interna', 'on', true);
    perform public.instanciar_checklist_etapa(v_i.processo_id, null);
    perform set_config('comex.chamada_interna', 'off', true);
    perform public.calcular_saude_processo(v_i.processo_id);
  end if;
end;
$$;

comment on function public.decidir_inspecao(uuid, text, text) is
  'Libera, libera com ressalva ou barra a inspecao; grava o parecer e quem decidiu (E181).';

revoke all on function public.decidir_inspecao(uuid, text, text) from public, anon;
grant execute on function public.decidir_inspecao(uuid, text, text) to authenticated, service_role;

-- a versao antiga (parecer, liberar, motivo) nao e chamada por ninguem deste repositorio
drop function if exists public.decidir_inspecao(uuid, text, boolean, text);

commit;