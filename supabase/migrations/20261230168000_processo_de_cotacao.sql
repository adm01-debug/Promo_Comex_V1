-- E176 - criar_processo_de_cotacao e criar_processo_de_simulacao
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261230168000_revert_processo_de_cotacao.sql

begin;


create or replace function public.criar_processo_de_cotacao(cotacao_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $fcot$
declare
  v_c record;
  v_rfq record;
  v_novo uuid;
  v_itens jsonb;
  v_total numeric;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;

  select c.* into v_c from public.cotacao_fornecedor c where c.id = criar_processo_de_cotacao.cotacao_id;
  if not found then
    raise exception 'Cotacao nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_c.cancelado_em is not null then
    raise exception 'Cotacao cancelada nao gera processo.' using errcode = 'P0001', detail = 'CX024';
  end if;

  select r.* into v_rfq from public.rfq r where r.id = v_c.rfq_id;
  if not found then
    raise exception 'RFQ da cotacao nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_rfq.processo_id is not null then
    return v_rfq.processo_id;
  end if;
  if v_rfq.cotacao_vencedora_id is distinct from v_c.id then
    raise exception 'So a cotacao vencedora gera processo.' using errcode = 'P0001', detail = 'CX024';
  end if;

  select coalesce(sum(i.quantidade * i.preco_unitario), 0) into v_total
    from public.cotacao_fornecedor_item i
   where i.cotacao_id = v_c.id and i.cancelado_em is null;

  select coalesce(jsonb_agg(jsonb_build_object(
           'ordem', ri.ordem,
           'descricao', ri.descricao,
           'produto_id', ri.produto_id,
           'quantidade', i.quantidade,
           'preco_unitario', i.preco_unitario,
           'caixas', case when i.unidades_por_caixa > 0 then ceil(i.quantidade::numeric / i.unidades_por_caixa)::int else null end,
           'peso_bruto_kg', case when i.caixa_peso_bruto_kg is not null and i.unidades_por_caixa > 0 then ceil(i.quantidade::numeric / i.unidades_por_caixa) * i.caixa_peso_bruto_kg else null end,
           'cbm', case when i.caixa_comprimento_cm is not null and i.unidades_por_caixa > 0
                       then round(ceil(i.quantidade::numeric / i.unidades_por_caixa) * i.caixa_comprimento_cm * i.caixa_largura_cm * i.caixa_altura_cm / 1000000.0, 4)
                       else null end)), '[]'::jsonb)
    into v_itens
    from public.cotacao_fornecedor_item i
    join public.rfq_item ri on ri.id = i.rfq_item_id
   where i.cotacao_id = v_c.id and i.cancelado_em is null;

  v_novo := public.criar_processo(jsonb_build_object(
    'titulo', left(coalesce(v_rfq.titulo, v_rfq.codigo, 'Processo'), 240),
    'empresa_id', v_rfq.empresa_id,
    'modalidade', 'maritimo',
    'tipo_compra', 'direta',
    'fornecedor_principal_id', v_c.fornecedor_id,
    'incoterm_id', coalesce(v_c.incoterm_id, v_rfq.incoterm_id),
    'moeda_id', coalesce(v_c.moeda_id, v_rfq.moeda_id),
    'valor_mercadoria', v_total,
    'responsavel_id', v_rfq.responsavel_id,
    'rfq_id', v_rfq.id,
    'data_necessidade', v_rfq.prazo_entrega_desejado), v_itens);

  update public.rfq r set processo_id = v_novo, status = 'convertida', updated_at = now() where r.id = v_rfq.id;
  perform public.registrar_atividade('processo_importacao', v_novo, 'criacao',
    'Processo aberto a partir da cotacao vencedora', jsonb_build_object('cotacao_id', v_c.id, 'rfq_id', v_rfq.id));
  return v_novo;
end;
$fcot$;

comment on function public.criar_processo_de_cotacao(uuid) is
  'Converte a cotacao vencedora em processo, levando itens e volumes.';

create or replace function public.criar_processo_de_simulacao(simulacao_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $fsim$
declare
  v_s record;
  v_novo uuid;
  v_itens jsonb;
  v_itens_sim jsonb;
  v_existe boolean;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;

  select s.* into v_s from public.simulacao_custo s where s.id = criar_processo_de_simulacao.simulacao_id;
  if not found then
    raise exception 'Simulacao nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_s.processo_id is not null then
    return v_s.processo_id;
  end if;

  select exists (select 1 from information_schema.columns
                  where table_schema = 'public' and table_name = 'simulacao_custo' and column_name = 'itens')
    into v_existe;
  if v_existe then
    execute 'select jsonb_agg(jsonb_build_object(''ordem'', x.ordem, ''descricao'', x.descricao,
              ''quantidade'', x.quantidade, ''preco_unitario'', x.preco_unitario,
              ''produto_id'', x.produto_id, ''ncm_id'', x.ncm_id))
               from public.simulacao_custo_item x where x.simulacao_id = $1' into v_itens_sim using v_s.id;
  end if;
  v_itens := coalesce(v_itens_sim, coalesce(v_s.entradas->'itens', '[]'::jsonb));

  v_novo := public.criar_processo(jsonb_build_object(
    'titulo', left(coalesce(v_s.nome, v_s.codigo, 'Processo da simulacao'), 240),
    'empresa_id', v_s.empresa_id,
    'modalidade', v_s.modalidade,
    'tipo_compra', case when v_s.trading_contrato_id is not null then 'trading' else 'direta' end,
    'cobertura_cambial', case when v_s.trading_contrato_id is not null then 'trading' else 'banco' end,
    'fornecedor_principal_id', v_s.fornecedor_id,
    'incoterm_id', v_s.incoterm_id,
    'moeda_id', v_s.moeda_id,
    'frete_internacional', v_s.frete_internacional,
    'seguro_internacional', v_s.seguro_internacional,
    'taxa_cambio_prevista', v_s.taxa_cambio,
    'simulacao_id', v_s.id), coalesce(v_itens, '[]'::jsonb));

  update public.simulacao_custo s set processo_id = v_novo, updated_at = now() where s.id = v_s.id;
  perform public.registrar_atividade('processo_importacao', v_novo, 'criacao',
    'Processo aberto a partir da simulacao', jsonb_build_object('simulacao_id', v_s.id));
  return v_novo;
end;
$fsim$;

comment on function public.criar_processo_de_simulacao(uuid) is
  'Converte a simulacao em processo, aprovando os numeros simulados.';

revoke all on function public.criar_processo_de_cotacao(uuid) from public, anon;
revoke all on function public.criar_processo_de_simulacao(uuid) from public, anon;
grant execute on function public.criar_processo_de_cotacao(uuid) to authenticated, service_role;
grant execute on function public.criar_processo_de_simulacao(uuid) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.criar_processo_de_cotacao(uuid)') is null
     or to_regprocedure('public.criar_processo_de_simulacao(uuid)') is null then
    v_falhas := v_falhas || array['funcoes da E176 ausentes'];
  end if;
  if to_regprocedure('public.criar_processo_de_cotacao(uuid)') is not null then
    v_anon := has_function_privilege('anon', 'public.criar_processo_de_cotacao(uuid)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa criar_processo_de_cotacao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E176 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '176');
