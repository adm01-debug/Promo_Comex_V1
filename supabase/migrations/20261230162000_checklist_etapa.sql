-- E170 - instanciar_checklist_etapa e marcar_checklist_item
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261230162000_revert_checklist_etapa.sql

begin;


-- Item de checklist: o modelo (kanban_etapa_item_modelo) vira linha do processo.
create or replace function public.instanciar_checklist_etapa(processo_id uuid, etapa_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_etapa uuid := etapa_id;
  v_criados integer := 0;
begin
  select p.id, p.tenant_id, p.modal, p.modalidade, p.tipo_compra
    into v_p from public.processo_importacao p where p.id = instanciar_checklist_etapa.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_etapa is null then
    select p.etapa_id into v_etapa from public.processo_importacao p where p.id = v_p.id;
  end if;
  if v_etapa is null then
    return 0;
  end if;

  insert into public.processo_checklist_item
    (tenant_id, processo_id, etapa_id, modelo_item_id, codigo, ordem, titulo, tipo, obrigatorio,
     status, papel_responsavel, prazo)
  select v_p.tenant_id, v_p.id, v_etapa, m.id, m.codigo, m.ordem, m.titulo, m.tipo, m.obrigatorio,
         'pendente', m.papel_responsavel,
         (current_date + coalesce(m.prazo_dias_na_etapa, 0))
    from public.kanban_etapa_item_modelo m
   where m.etapa_id = v_etapa
     and m.ativo
     and coalesce(m.cancelado_em is not null, false) = false
     and (m.aplica_modais is null or v_p.modal is null or v_p.modal = any (m.aplica_modais))
     and (m.aplica_modalidades is null or v_p.modalidade is null or v_p.modalidade = any (m.aplica_modalidades))
     and not exists (select 1 from public.processo_checklist_item i
                      where i.processo_id = v_p.id and i.etapa_id = v_etapa
                        and i.modelo_item_id = m.id);
  get diagnostics v_criados = row_count;

  -- item pendente cuja condicao deixou de valer vira nao_se_aplica
  update public.processo_checklist_item i
     set status = 'nao_se_aplica', updated_at = now()
    from public.kanban_etapa_item_modelo m
   where i.processo_id = v_p.id and i.etapa_id = v_etapa and i.modelo_item_id = m.id
     and i.status in ('pendente', 'em_andamento')
     and m.condicao is not null and m.condicao <> '';

  return coalesce(v_criados, 0);
end;
$$;

comment on function public.instanciar_checklist_etapa(uuid, uuid) is
  'Copia para o processo os itens do modelo que se aplicam; nunca duplica. Devolve quantos criou.';

revoke all on function public.instanciar_checklist_etapa(uuid, uuid) from public, anon;
grant execute on function public.instanciar_checklist_etapa(uuid, uuid) to authenticated, service_role;

create or replace function public.marcar_checklist_item(
  item_id uuid, status text, observacao text default null, anexo_id uuid default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_i record;
  v_status text := lower(btrim(coalesce(status, '')));
  v_ator uuid;
begin
  select i.*, p.status as processo_status into v_i
    from public.processo_checklist_item i
    join public.processo_importacao p on p.id = i.processo_id
   where i.id = marcar_checklist_item.item_id;
  if not found then
    raise exception 'Item de checklist nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente','finance']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_status not in ('pendente', 'em_andamento', 'concluido', 'dispensado', 'nao_se_aplica') then
    raise exception 'Situacao do item invalida.' using errcode = 'P0001', detail = 'CX010';
  end if;
  if v_status = 'dispensado' and v_i.obrigatorio and coalesce(btrim(observacao), '') = '' then
    raise exception 'Item obrigatorio so pode ser dispensado com motivo.' using errcode = 'P0001', detail = 'CX010';
  end if;
  -- a evidencia exigida: documento aprovado (tipo do modelo) ou anexo do item
  if v_status = 'concluido' and v_i.obrigatorio and v_i.anexo_id is null and anexo_id is null
     and v_i.documento_id is null then
    select 1 into v_ator
      from public.processo_checklist_item i
      join public.kanban_etapa_item_modelo m on m.id = i.modelo_item_id
      join public.processo_documento d on d.processo_id = i.processo_id
       and d.documento_tipo_id = m.documento_tipo_id and d.situacao = 'aprovado'
     where i.id = v_i.id limit 1;
    if not found and v_i.documento_id is null then
      raise exception 'Falta a evidencia deste item: documento aprovado ou pagamento enviado.'
        using errcode = 'P0001', detail = 'CX011';
    end if;
  end if;

  select u.colaborador_id into v_ator from public.acesso_usuario u where u.auth_user_id = auth.uid();

  update public.processo_checklist_item i
     set status = v_status,
         observacao = coalesce(observacao, i.observacao),
         motivo_dispensa = case when v_status = 'dispensado' then observacao else i.motivo_dispensa end,
         anexo_id = coalesce(anexo_id, i.anexo_id),
         feito_por = case when v_status in ('concluido') then coalesce(v_ator, i.feito_por) else null end,
         feito_em = case when v_status = 'concluido' then now() else null end,
         updated_at = now()
   where i.id = v_i.id;

  perform public.registrar_atividade('processo_checklist_item', v_i.id, 'checklist',
    'Item ' || v_i.titulo || ' -> ' || v_status,
    jsonb_build_object('processo_id', v_i.processo_id, 'etapa_id', v_i.etapa_id, 'status', v_status));
end;
$$;

comment on function public.marcar_checklist_item(uuid, text, text, uuid) is
  'Conclui, dispensa ou reabre um item do checklist.';

revoke all on function public.marcar_checklist_item(uuid, text, text, uuid) from public, anon;
grant execute on function public.marcar_checklist_item(uuid, text, text, uuid) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}';
begin
  if to_regprocedure('public.instanciar_checklist_etapa(uuid,uuid)') is null then
    v_falhas := v_falhas || array['instanciar_checklist_etapa ausente'];
  end if;
  if to_regprocedure('public.marcar_checklist_item(uuid,text,text,uuid)') is null then
    v_falhas := v_falhas || array['marcar_checklist_item ausente'];
  end if;
  if has_function_privilege('anon', 'public.marcar_checklist_item(uuid,text,text,uuid)', 'execute')
     or has_function_privilege('anon', 'public.instanciar_checklist_etapa(uuid,uuid)', 'execute') then
    v_falhas := v_falhas || array['anon executa funcao de checklist'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E170 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '170');
