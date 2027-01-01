-- Reversao de 20270101080000_corrige_checklist_riscos.sql: devolve as funcoes as versoes originais
-- (calcular_saude_processo, cancelar_processo, validar_saida_etapa, instanciar_checklist_etapa,
--  marcar_checklist_item, sugerir_riscos_processo) e remove checklist_condicao_vale.

begin;

create or replace function public.calcular_saude_processo(processo_id uuid)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_et record;
  v_motivos text[] := '{}';
  v_saude text;
  v_dias integer;
  v_limite timestamptz;
  v_critico timestamptz;
begin
  select p.* into v_p from public.processo_importacao p
   where p.id = calcular_saude_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  if v_p.status = 'pausado' then
    v_saude := 'cinza';
    v_motivos := array['processo pausado'];
    update public.processo_importacao set saude = v_saude, saude_motivos = v_motivos, updated_at = now()
     where id = v_p.id;
    return v_saude;
  end if;

  select e.* into v_et from public.kanban_etapa e where e.id = v_p.etapa_id;
  v_dias := greatest(0, floor(extract(epoch from (now() - coalesce(v_p.etapa_desde, v_p.created_at))) / 86400.0)::integer
                     - coalesce(v_p.dias_pausado, 0));
  if v_et.sla_origem = 'marco_saida' and v_et.marco_saida_codigo is not null then
    select m.previsto_atual into v_limite
      from public.processo_marco m join public.marco_tipo t on t.id = m.marco_tipo_id
     where m.processo_id = v_p.id and t.codigo = v_et.marco_saida_codigo limit 1;
    v_critico := v_limite + interval '7 days';
  else
    v_limite := coalesce(v_p.etapa_desde, v_p.created_at) + (coalesce(v_et.sla_dias, 9999) || ' days')::interval;
    v_critico := coalesce(v_p.etapa_desde, v_p.created_at) + (coalesce(v_et.sla_critico_dias, 9999) || ' days')::interval;
  end if;

  -- vermelho
  if exists (select 1 from public.alerta a where a.processo_id = v_p.id and a.severidade = 'critico'
              and a.status in ('aberto','reconhecido','em_tratamento')) then
    v_motivos := v_motivos || 'alerta critico aberto';
  end if;
  if v_p.free_time_fim is not null and v_p.free_time_fim < current_date then
    v_motivos := v_motivos || 'free time vencido';
  end if;
  if v_critico is not null and now() > v_critico then
    v_motivos := v_motivos || 'etapa acima do SLA critico';
  end if;
  if exists (select 1 from public.pagamento_exterior g where g.processo_id = v_p.id
              and g.vencimento_previsto < current_date and g.status not in ('enviado','confirmado_pelo_fornecedor','cancelado')) then
    v_motivos := v_motivos || 'pagamento vencido';
  end if;
  if cardinality(v_motivos) > 0 then
    v_saude := 'vermelho';
  else
    -- amarelo
    if exists (select 1 from public.alerta a where a.processo_id = v_p.id and a.severidade = 'alto'
                and a.status in ('aberto','reconhecido','em_tratamento')) then
      v_motivos := v_motivos || 'alerta alto aberto';
    end if;
    if v_limite is not null and now() > v_limite then
      v_motivos := v_motivos || 'etapa acima do SLA';
    end if;
    if v_p.eta_original is not null and v_p.eta is not null and v_p.eta::date > v_p.eta_original::date + 3 then
      v_motivos := v_motivos || 'ETA atrasada alem da tolerancia';
    end if;
    if exists (select 1 from public.processo_checklist_item i
                where i.processo_id = v_p.id and i.obrigatorio and i.status in ('pendente','em_andamento')
                  and i.prazo is not null and i.prazo < current_date) then
      v_motivos := v_motivos || 'pendencia obrigatoria vencida';
    end if;
    v_saude := case when cardinality(v_motivos) > 0 then 'amarelo' else 'verde' end;
  end if;

  update public.processo_importacao
     set saude = v_saude, saude_motivos = v_motivos, updated_at = now()
   where id = v_p.id;
  return v_saude;
end;
$$;

create or replace function public.cancelar_processo(processo_id uuid, motivo text)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_p record; v_terminal uuid;
begin
  select p.* into v_p from public.processo_importacao p where p.id = cancelar_processo.processo_id for update;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_p.status = 'cancelado' then
    return;
  end if;
  if nullif(btrim(motivo), '') is null then
    raise exception 'Informe o motivo do cancelamento.' using errcode = 'P0001', detail = 'CX023';
  end if;
  if exists (select 1 from public.pagamento_exterior g where g.processo_id = v_p.id
              and g.status in ('enviado','confirmado_pelo_fornecedor')) then
    raise exception 'Ha pagamento ja enviado ao fornecedor; cancele o pagamento antes.' using errcode = 'P0001', detail = 'CX024';
  end if;

  update public.pagamento_exterior
     set status = 'cancelado', observacao = coalesce(observacao || ' | ', '') || 'processo cancelado: ' || motivo,
         updated_at = now()
   where processo_id = v_p.id and status in ('previsto','condicao_cumprida','liberado');

  update public.processo_checklist_item
     set status = 'nao_se_aplica', observacao = 'processo cancelado', motivo_dispensa = motivo, updated_at = now()
   where processo_id = v_p.id and status in ('pendente','em_andamento');

  update public.alerta set status = 'resolvido', resolvido_em = now(), resolucao = 'processo cancelado', updated_at = now()
   where processo_id = v_p.id and status in ('aberto','reconhecido','em_tratamento');

  select e.id into v_terminal from public.kanban_etapa e where e.terminal and e.ativo order by e.ordem desc limit 1;

  update public.processo_importacao
     set status = 'cancelado', motivo_cancelamento = motivo, etapa_id = coalesce(v_terminal, etapa_id),
         etapa_desde = now(), saude = 'cinza', updated_at = now()
   where id = v_p.id;

  insert into public.processo_etapa_historico (tenant_id, processo_id, de_etapa_id, para_etapa_id,
    movido_por, movido_em, retrocesso, forcado, justificativa, origem)
  values (v_p.tenant_id, v_p.id, v_p.etapa_id, coalesce(v_terminal, v_p.etapa_id), auth.uid(), now(),
          false, true, motivo, 'cancelamento');

  perform public.registrar_atividade('processo_importacao', v_p.id, 'cancelamento', 'Processo cancelado',
    jsonb_build_object('motivo', motivo));
end;
$$;

create or replace function public.validar_saida_etapa(processo_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_impedimentos jsonb := '[]'::jsonb;
  v_itens jsonb;
  v_docs jsonb;
  v_extra jsonb;
begin
  select p.id, p.etapa_id, p.status, p.tenant_id into v_p
    from public.processo_importacao p where p.id = validar_saida_etapa.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_p.status <> 'ativo' then
    return jsonb_build_object('pode_sair', false, 'processo_status', v_p.status,
      'impedimentos', jsonb_build_array(jsonb_build_object(
        'tipo', 'situacao', 'mensagem', 'Processo ' || v_p.status || ' nao muda de etapa.')));
  end if;

  -- itens obrigatorios pendentes desta etapa e das anteriores (pendencia que seguiu)
  select coalesce(jsonb_agg(jsonb_build_object(
           'tipo', 'checklist', 'item_id', i.id, 'codigo', i.codigo, 'titulo', i.titulo,
           'etapa_id', i.etapa_id, 'etapa_codigo', e.codigo, 'responsavel_id', i.responsavel_id,
           'papel', i.papel_responsavel, 'prazo', i.prazo,
           'o_que_fazer', 'Concluir ou dispensar com motivo: ' || i.titulo) order by e.ordem, i.ordem), '[]'::jsonb)
    into v_itens
    from public.processo_checklist_item i
    join public.kanban_etapa e on e.id = i.etapa_id
   where i.processo_id = v_p.id
     and e.ordem <= coalesce((select etapa.ordem from public.kanban_etapa etapa where etapa.id = v_p.etapa_id), 0)
     and i.obrigatorio
     and i.status in ('pendente', 'em_andamento');
  v_impedimentos := v_impedimentos || coalesce(v_itens, '[]'::jsonb);

  -- documentos obrigatorios da etapa atual nao aprovados
  select coalesce(jsonb_agg(jsonb_build_object(
           'tipo', 'documento', 'documento_tipo', t.codigo, 'documento_titulo', t.nome,
           'situacao', coalesce(d.situacao, 'ausente'),
           'o_que_fazer', 'Anexar e aprovar o documento ' || t.nome) order by t.ordem), '[]'::jsonb)
    into v_docs
    from public.documento_tipo t
    left join public.processo_documento d
      on d.processo_id = v_p.id and d.documento_tipo_id = t.id
   where t.ativo and t.etapa_exigida_codigo = (select e.codigo from public.kanban_etapa e where e.id = v_p.etapa_id)
     and coalesce(d.situacao, 'ausente') not in ('aprovado', 'nao_aplicavel');
  v_impedimentos := v_impedimentos || coalesce(v_docs, '[]'::jsonb);

  -- inspecao reprovada sem decisao
  if exists (select 1 from public.inspecao n
              where n.processo_id = v_p.id and n.status = 'reprovada' and n.decidido_em is null
                and n.cancelado_em is null) then
    v_impedimentos := v_impedimentos || jsonb_build_array(jsonb_build_object(
      'tipo', 'inspecao', 'mensagem', 'Inspecao reprovada sem decisao.',
      'o_que_fazer', 'Registrar a decisao da inspecao (liberar, liberar com ressalva ou barrar).'));
  end if;

  -- licenca que bloqueia embarque e nao esta deferida
  if exists (select 1 from public.licenca l
              where l.processo_id = v_p.id and l.bloqueia_embarque
                and l.status not in ('deferida', 'dispensada', 'nao_exigida')) then
    v_impedimentos := v_impedimentos || jsonb_build_array(jsonb_build_object(
      'tipo', 'licenca', 'mensagem', 'Licenca que bloqueia embarque ainda nao deferida.',
      'o_que_fazer', 'Obter a licenca ou registrar a dispensa com base legal.'));
  end if;

  return jsonb_build_object(
    'processo_id', v_p.id,
    'etapa_id', v_p.etapa_id,
    'pode_sair', jsonb_array_length(v_impedimentos) = 0,
    'quantidade', jsonb_array_length(v_impedimentos),
    'impedimentos', v_impedimentos);
end;
$$;

-- E170/E181: versoes originais de instanciar_checklist_etapa, marcar_checklist_item e sugerir_riscos_processo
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

create or replace function public.sugerir_riscos_processo(processo_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $fsr$
declare
  v_p record;
  v_et record;
  v_n integer := 0;
  r record;
  v_criado boolean;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select p.* into v_p from public.processo_importacao p where p.id = sugerir_riscos_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  select e.* into v_et from public.kanban_etapa e where e.id = v_p.etapa_id;

  for r in
    select c.* from public.risco_catalogo c
     where c.ativo
       and (c.tenant_id is null or c.tenant_id = v_p.tenant_id)
       and (c.etapa_codigo is null or c.etapa_codigo = v_et.codigo)
       and (coalesce(v_p.modalidade, 'maritimo') = any(c.aplica_modalidades) or c.aplica_modalidades is null
            or cardinality(c.aplica_modalidades) = 0)
       and (coalesce(v_p.modal, 'nao_aplicavel') = any(c.aplica_modais) or c.aplica_modais is null
            or cardinality(c.aplica_modais) = 0)
  loop
    v_criado := false;
    -- aplica_quando: campo, operador e valor no jsonb
    if coalesce(r.aplica_quando, '{}'::jsonb) = '{}'::jsonb then
      v_criado := true;
    else
      begin
        execute format('select coalesce((select case when ($1->>%L) %s %L then true else false end), false)',
                       r.aplica_quando->>'campo',
                       case coalesce(r.aplica_quando->>'operacao', 'igual')
                         when 'diferente' then '<>'
                         when 'maior' then '>'
                         when 'menor' then '<'
                         when 'contem' then 'like'
                         else '=' end,
                       case when coalesce(r.aplica_quando->>'operacao', 'igual') = 'contem'
                            then '%' || coalesce(r.aplica_quando->>'valor', '') || '%'
                            else coalesce(r.aplica_quando->>'valor', '') end)
          into v_criado
          using to_jsonb(v_p);
      exception when others then
        v_criado := false;
      end;
    end if;

    if v_criado and not exists (select 1 from public.processo_risco x
                                 where x.processo_id = v_p.id and x.risco_catalogo_id = r.id
                                   and x.status <> 'descartado') then
      insert into public.processo_risco (tenant_id, processo_id, risco_catalogo_id, probabilidade, impacto,
        pontuacao, motivo_md, mitigacao_md, status)
      values (v_p.tenant_id, v_p.id, r.id, coalesce(r.probabilidade_padrao, 3), coalesce(r.impacto_padrao, 3),
        coalesce(r.probabilidade_padrao, 3) * coalesce(r.impacto_padrao, 3), r.sinal_de_alerta_md,
        r.mitigacao_md, 'identificado');
      v_n := v_n + 1;
    end if;
  end loop;

  if v_n > 0 then
    perform public.registrar_atividade('processo_importacao', v_p.id, 'risco',
      'Riscos sugeridos pelo catalogo', jsonb_build_object('novos', v_n, 'etapa', v_et.codigo));
  end if;
  return v_n;
end;
$fsr$;
comment on function public.sugerir_riscos_processo(uuid) is
  'Aplica o catalogo de riscos ao processo, sem duplicar risco ativo.';

drop function if exists public.checklist_condicao_vale(uuid, uuid, public.condicao_item_checklist);

do $rb$ begin
  if to_regprocedure('public.checklist_condicao_vale(uuid,uuid,public.condicao_item_checklist)') is not null then
    raise exception 'rollback 20270101080000: checklist_condicao_vale sobreviveu';
  end if;
end; $rb$;

commit;
