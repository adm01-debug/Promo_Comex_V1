-- Reverte 20270101100000_completa_checklist_inspecao.sql (E170/E181).
-- Remove o que foi criado aqui e restaura as versoes vigentes antes desta migration.
drop function if exists public.adicionar_item_checklist(uuid, uuid, jsonb);
drop function if exists public.atribuir_item_checklist(uuid, uuid, date);
drop function if exists public.licao_virar_item(uuid, uuid, jsonb);
drop function if exists public.contar_pendencias_processo(uuid);
drop function if exists public.recalcular_pendencias_processo(uuid);
drop function if exists public.avaliar_condicao_item(uuid, public.condicao_item_checklist);
drop function if exists public.decidir_inspecao(uuid, text, text);
drop index if exists public.uq_processo_checklist_item_modelo;

-- Versoes anteriores de instanciar_checklist_etapa, marcar_checklist_item e decidir_inspecao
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

create or replace function public.decidir_inspecao(inspecao_id uuid, parecer text, liberar boolean, motivo text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $fdi$
declare
  v_i record;
  v_acao text;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select i.* into v_i from public.inspecao i where i.id = decidir_inspecao.inspecao_id for update;
  if not found then
    raise exception 'Inspecao nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_i.cancelado_em is not null then
    raise exception 'Inspecao cancelada.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if v_i.decidido_em is not null then
    raise exception 'Inspecao ja decidida.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if not coalesce(liberar, false) and nullif(btrim(coalesce(motivo, parecer)), '') is null then
    raise exception 'Sem liberacao, informe o motivo (acao corretiva).' using errcode = 'P0001', detail = 'CX023';
  end if;

  v_acao := case when liberar then 'reprovada_com_liberacao' else 'reprovada' end;

  update public.inspecao
     set status = case when liberar then 'aprovada' else 'reprovada' end,
         parecer_md = coalesce(nullif(parecer, ''), parecer_md),
         acao_corretiva_md = case when liberar then acao_corretiva_md else coalesce(motivo, parecer) end,
         libera_embarque = coalesce(liberar, false),
         decidido_por = auth.uid(), decidido_em = now(), updated_at = now()
   where id = v_i.id;

  if not liberar then
    insert into public.alerta (tenant_id, entidade_tipo, entidade_id, processo_id, severidade, titulo, mensagem,
      chave_dedup, status, vence_em)
    values (v_i.tenant_id, 'inspecao', v_i.id, v_i.processo_id, 'critico', 'Inspecao reprovada',
      'A inspecao ' || coalesce(v_i.codigo, '') || ' foi reprovada e segura o embarque.',
      'INSPECAO_REPROVADA:' || v_i.id::text, 'aberto', current_date)
    on conflict do nothing;
  end if;

  perform public.registrar_atividade('inspecao', v_i.id, 'inspecao',
    case when liberar then 'Inspecao aprovada' else 'Inspecao reprovada' end,
    jsonb_build_object('decisao', v_acao, 'processo_id', v_i.processo_id));

  if v_i.processo_id is not null then
    perform public.calcular_saude_processo(v_i.processo_id);
  end if;
end;
$fdi$;

comment on function public.decidir_inspecao(uuid, text, boolean, text) is
  'Registra o parecer da inspecao; reprovar abre alerta critico e segura o embarque.';

revoke all on function public.sugerir_riscos_processo(uuid) from public, anon;
revoke all on function public.decidir_inspecao(uuid, text, boolean, text) from public, anon;
grant execute on function public.sugerir_riscos_processo(uuid) to authenticated, service_role;
grant execute on function public.decidir_inspecao(uuid, text, boolean, text) to authenticated, service_role;
