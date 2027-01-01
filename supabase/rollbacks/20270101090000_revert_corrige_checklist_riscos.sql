-- Reversao de 20270101090000_corrige_checklist_riscos.sql: devolve as funcoes as versoes originais.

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

commit;
