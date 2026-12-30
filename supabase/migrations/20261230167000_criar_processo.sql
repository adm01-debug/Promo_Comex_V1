-- E175 - criar_processo, duplicar_processo e cancelar_processo
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261230167000_revert_criar_processo.sql

begin;


create or replace function public.criar_processo(
  dados jsonb,
  itens jsonb default '[]'::jsonb)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_tenant uuid;
  v_etapa record;
  v_id uuid;
  v_item jsonb;
  v_ordem smallint := 0;
  v_campos text[] := array['titulo','empresa_id','modalidade','tipo_compra','cobertura_cambial',
    'fornecedor_principal_id','pais_origem_id','incoterm_id','moeda_id','valor_mercadoria',
    'frete_internacional','seguro_internacional','taxa_cambio_prevista','responsavel_id',
    'prioridade','data_carga_pronta_prevista','consome_radar','rfq_id','simulacao_id',
    'processo_origem_id','data_necessidade','observacao'];
  v_json jsonb;
  v_sql text;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;

  v_tenant := public.comex_tenant_atual();
  v_json := coalesce(dados, '{}'::jsonb) - 'itens';
  if nullif(btrim(v_json->>'titulo'), '') is null then
    raise exception 'Informe o titulo do processo.' using errcode = 'P0001', detail = 'CX001';
  end if;
  if nullif(v_json->>'empresa_id', '') is null then
    raise exception 'Informe a empresa importadora.' using errcode = 'P0001', detail = 'CX001';
  end if;

  -- primeira etapa ativa aplicavel a modalidade
  select e.* into v_etapa from public.kanban_etapa e
   where (e.tenant_id is null or e.tenant_id = v_tenant) and e.ativo and not e.terminal
     and (coalesce(v_json->>'modalidade','maritimo') = any(e.aplica_modalidades) or e.aplica_modalidades is null
          or cardinality(e.aplica_modalidades) = 0)
   order by e.ordem limit 1;
  if v_etapa.id is null then
    raise exception 'Nenhuma etapa de kanban ativa.' using errcode = 'P0001', detail = 'CX030';
  end if;

  v_sql := 'insert into public.processo_importacao (tenant_id, etapa_id, etapa_desde, status, saude, '
        || array_to_string(array(
             select quote_ident(k) from unnest(v_campos) k where v_json ? k), ', ')
        || ', created_by) values ('
        || quote_literal(v_tenant::text) || '::uuid, ' || quote_literal(v_etapa.id::text) || '::uuid, now(), '
        || quote_literal('ativo') || ', ' || quote_literal('verde') || ', '
        || coalesce(array_to_string(array(
             select '($1->>' || quote_literal(k) || ')'
               || case when k in ('empresa_id','fornecedor_principal_id','pais_origem_id','incoterm_id',
                                   'moeda_id','responsavel_id','rfq_id','simulacao_id','processo_origem_id')
                       then '::uuid'
                       when k in ('valor_mercadoria','frete_internacional','seguro_internacional','taxa_cambio_prevista')
                       then '::numeric'
                       when k in ('consome_radar') then '::boolean'
                       when k in ('data_carga_pronta_prevista','data_necessidade') then '::date'
                       else '' end
             from unnest(v_campos) k where v_json ? k), ', '), 'null')
        || ', auth.uid()) returning id';
  execute v_sql into v_id using v_json;

  insert into public.processo_etapa_historico (tenant_id, processo_id, de_etapa_id, para_etapa_id,
    movido_por, movido_em, permanencia_horas, retrocesso, forcado, origem, justificativa)
  values (v_tenant, v_id, null, v_etapa.id, auth.uid(), now(), null, false, false, 'criacao', 'abertura do processo');

  perform public.instanciar_checklist_etapa(v_id, v_etapa.id);

  for v_item in select * from jsonb_array_elements(coalesce(case when jsonb_typeof(itens) = 'array'
              then itens else coalesce(dados->'itens','[]'::jsonb) end, '[]'::jsonb))
  loop
    v_ordem := v_ordem + 1;
    insert into public.processo_item (tenant_id, processo_id, ordem, produto_id, descricao, ncm_id,
      fabricante_fornecedor_id, pais_origem_id, quantidade, unidade_id, preco_unitario, valor_total,
      caixas, peso_liquido_kg, peso_bruto_kg, cbm, pedido_item_id, exige_licenca, tem_antidumping)
    values (v_tenant, v_id, coalesce((v_item->>'ordem')::smallint, v_ordem),
      nullif(v_item->>'produto_id','')::uuid, v_item->>'descricao', nullif(v_item->>'ncm_id','')::uuid,
      nullif(v_item->>'fabricante_fornecedor_id','')::uuid, nullif(v_item->>'pais_origem_id','')::uuid,
      coalesce((v_item->>'quantidade')::numeric, 0), nullif(v_item->>'unidade_id','')::uuid,
      coalesce((v_item->>'preco_unitario')::numeric, 0),
      coalesce((v_item->>'valor_total')::numeric,
               coalesce((v_item->>'quantidade')::numeric, 0) * coalesce((v_item->>'preco_unitario')::numeric, 0)),
      nullif(v_item->>'caixas','')::integer, nullif(v_item->>'peso_liquido_kg','')::numeric,
      nullif(v_item->>'peso_bruto_kg','')::numeric, nullif(v_item->>'cbm','')::numeric,
      nullif(v_item->>'pedido_item_id','')::uuid,
      coalesce((v_item->>'exige_licenca')::boolean, false),
      coalesce((v_item->>'tem_antidumping')::boolean, false));
  end loop;

  perform public.recalcular_previsoes_processo(v_id);
  perform public.calcular_saude_processo(v_id);
  perform public.registrar_atividade('processo_importacao', v_id, 'criacao', 'Processo criado',
    jsonb_build_object('etapa', v_etapa.codigo, 'itens', v_ordem));
  return v_id;
end;
$$;

comment on function public.criar_processo(jsonb, jsonb) is
  'Abre o processo na primeira etapa aplicavel e cria os itens.';

revoke all on function public.criar_processo(jsonb, jsonb) from public, anon;
grant execute on function public.criar_processo(jsonb, jsonb) to authenticated, service_role;

create or replace function public.duplicar_processo(processo_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_o record;
  v_novo uuid;
  v_itens jsonb;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select p.* into v_o from public.processo_importacao p where p.id = duplicar_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
           'ordem', i.ordem, 'produto_id', i.produto_id, 'descricao', i.descricao, 'ncm_id', i.ncm_id,
           'fabricante_fornecedor_id', i.fabricante_fornecedor_id, 'pais_origem_id', i.pais_origem_id,
           'quantidade', i.quantidade, 'unidade_id', i.unidade_id, 'preco_unitario', i.preco_unitario,
           'caixas', i.caixas, 'peso_liquido_kg', i.peso_liquido_kg, 'peso_bruto_kg', i.peso_bruto_kg,
           'cbm', i.cbm, 'exige_licenca', i.exige_licenca, 'tem_antidumping', i.tem_antidumping,
           'pedido_item_id', null)), '[]'::jsonb)
    into v_itens from public.processo_item i where i.processo_id = v_o.id;

  v_novo := public.criar_processo(jsonb_build_object(
    'titulo', left(coalesce(v_o.titulo, 'Processo') || ' (copia)', 240),
    'empresa_id', v_o.empresa_id, 'modalidade', v_o.modalidade, 'tipo_compra', v_o.tipo_compra,
    'cobertura_cambial', v_o.cobertura_cambial, 'fornecedor_principal_id', v_o.fornecedor_principal_id,
    'pais_origem_id', v_o.pais_origem_id, 'incoterm_id', v_o.incoterm_id, 'moeda_id', v_o.moeda_id,
    'valor_mercadoria', v_o.valor_mercadoria, 'frete_internacional', v_o.frete_internacional,
    'seguro_internacional', v_o.seguro_internacional, 'taxa_cambio_prevista', v_o.taxa_cambio_prevista,
    'responsavel_id', v_o.responsavel_id, 'prioridade', v_o.prioridade,
    'consome_radar', v_o.consome_radar, 'processo_origem_id', v_o.id), v_itens);

  perform public.registrar_atividade('processo_importacao', v_novo, 'criacao',
    'Processo duplicado de ' || coalesce(v_o.codigo, v_o.id::text),
    jsonb_build_object('origem', v_o.id));
  return v_novo;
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

revoke all on function public.duplicar_processo(uuid) from public, anon;
revoke all on function public.cancelar_processo(uuid, text) from public, anon;
grant execute on function public.duplicar_processo(uuid) to authenticated, service_role;
grant execute on function public.cancelar_processo(uuid, text) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.criar_processo(jsonb,jsonb)') is null
     or to_regprocedure('public.duplicar_processo(uuid)') is null
     or to_regprocedure('public.cancelar_processo(uuid,text)') is null then
    v_falhas := v_falhas || array['funcoes da E175 ausentes'];
  end if;
  if to_regprocedure('public.criar_processo(jsonb,jsonb)') is not null then
    v_anon := has_function_privilege('anon', 'public.criar_processo(jsonb,jsonb)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa criar_processo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E175 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '175');
