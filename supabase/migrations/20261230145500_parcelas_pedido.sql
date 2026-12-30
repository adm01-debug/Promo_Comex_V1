-- E177 - alocar_item_pedido, gerar_parcelas_pedido e recalcular_saldo_pedido
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261226190000_revert_parcelas_pedido.sql

begin;


create or replace function public.recalcular_saldo_pedido(pedido_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $fsaldo$
declare
  v_p record;
  v_total numeric := 0;
  v_alocado numeric := 0;
  v_recebido numeric := 0;
  v_pago numeric := 0;
begin
  select p.* into v_p from public.pedido_exterior p where p.id = recalcular_saldo_pedido.pedido_id;
  if not found then
    raise exception 'Pedido nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  select coalesce(sum(i.quantidade * i.preco_unitario), 0),
         coalesce(sum(i.quantidade_alocada), 0),
         coalesce(sum(i.quantidade_recebida), 0)
    into v_total, v_alocado, v_recebido
    from public.pedido_item i where i.pedido_id = v_p.id;

  select coalesce(sum(g.valor), 0) into v_pago
    from public.pagamento_exterior g
   where g.pedido_id = v_p.id and g.status in ('enviado','confirmado_pelo_fornecedor');

  if v_total <> coalesce(v_p.valor_total, -1) then
    update public.pedido_exterior set valor_total = v_total, updated_at = now() where id = v_p.id;
  end if;

  return jsonb_build_object('pedido_id', v_p.id, 'valor_total', v_total, 'valor_pago', v_pago,
                            'saldo', v_total - v_pago, 'quantidade_total', v_alocado,
                            'quantidade_recebida', v_recebido);
end;
$fsaldo$;

comment on function public.recalcular_saldo_pedido(uuid) is
  'Recalcula valor do pedido, total pago e saldo em aberto.';

create or replace function public.gerar_parcelas_pedido(pedido_id uuid)
returns setof uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $fparc$
declare
  v_p record;
  v_saldo record;
  v_base numeric;
  v_sinal numeric;
  v_gatilho text;
  v_existente uuid;
  v_id uuid;
  v_ids uuid[] := '{}';
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','finance']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;

  select p.* into v_p from public.pedido_exterior p where p.id = gerar_parcelas_pedido.pedido_id for update;
  if not found then
    raise exception 'Pedido nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_p.status in ('cancelado','encerrado') then
    raise exception 'Pedido cancelado ou encerrado nao gera parcelas.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if coalesce(v_p.valor_total, 0) <= 0 then
    raise exception 'Pedido sem valor; inclua os itens antes.' using errcode = 'P0001', detail = 'CX001';
  end if;

  v_saldo := public.recalcular_saldo_pedido(v_p.id);
  v_base := (v_saldo ->> 'valor_total')::numeric;
  v_sinal := round(v_base * coalesce(v_p.pct_sinal, 0) / 100.0, 2);

  -- sinal
  if coalesce(v_p.pct_sinal, 0) > 0 then
    select g.id into v_existente from public.pagamento_exterior g
     where g.pedido_id = v_p.id and g.tipo = 'sinal' and g.status <> 'cancelado' limit 1;
    if v_existente is null then
      insert into public.pagamento_exterior (tenant_id, processo_id, pedido_id, fornecedor_id, tipo, modalidade,
        percentual, valor, moeda_id, gatilho, vencimento_previsto, status, observacao)
      values (v_p.tenant_id, (select x.processo_id from public.pedido_exterior_processo x
                               where x.pedido_id = v_p.id limit 1), v_p.id, v_p.fornecedor_id, 'sinal', 'transferencia',
        v_p.pct_sinal, v_sinal, v_p.moeda_id, coalesce(v_p.gatilho_sinal, 'assinatura_proforma'),
        v_p.data_proforma + 5, 'previsto', 'gerado automaticamente pela regra do pedido')
      returning id into v_id;
      v_ids := v_ids || v_id;
    end if;
  end if;

  -- saldo
  v_gatilho := coalesce(v_p.gatilho_saldo, 'copia_bl');
  if v_base - v_sinal > 0 then
    select g.id into v_existente from public.pagamento_exterior g
     where g.pedido_id = v_p.id and g.tipo = 'saldo' and g.status <> 'cancelado' limit 1;
    if v_existente is null then
      insert into public.pagamento_exterior (tenant_id, pedido_id, fornecedor_id, tipo, modalidade,
        percentual, valor, moeda_id, gatilho, vencimento_previsto, status, observacao)
      values (v_p.tenant_id, v_p.id, v_p.fornecedor_id, 'saldo', 'transferencia',
        100 - coalesce(v_p.pct_sinal, 0), v_base - v_sinal, v_p.moeda_id, v_gatilho,
        case when v_gatilho = 'dias_apos_bl' then current_date + coalesce(v_p.dias_apos_bl, 0)
             when v_gatilho = 'copia_bl' then (coalesce(v_p.data_carga_pronta_atual, v_p.data_carga_pronta_prometida, current_date) + 21)
             else (coalesce(v_p.data_carga_pronta_atual, v_p.data_carga_pronta_prometida, current_date) + 30) end,
        'previsto', 'saldo gerado pela regra do pedido')
      returning id into v_id;
      v_ids := v_ids || v_id;
    end if;
  end if;

  -- percentuais customizados
  if v_p.gatilho_saldo = 'percentual_fixo' and v_ids = '{}' then
    insert into public.pagamento_exterior (tenant_id, pedido_id, fornecedor_id, tipo, modalidade,
      percentual, valor, moeda_id, gatilho, vencimento_previsto, status, observacao)
    values (v_p.tenant_id, v_p.id, v_p.fornecedor_id, 'saldo', 'transferencia',
      100, v_base, v_p.moeda_id, 'copia_bl', current_date, 'previsto', 'parcela unica')
    returning id into v_id;
    v_ids := v_ids || v_id;
  end if;

  perform public.registrar_atividade('pedido_exterior', v_p.id, 'pagamento', 'Parcelas do pedido geradas',
    jsonb_build_object('parcelas', coalesce(array_length(v_ids, 1), 0), 'valor_base', v_base));

  return query select unnest(v_ids);
end;
$fparc$;

comment on function public.gerar_parcelas_pedido(uuid) is
  'Gera sinal e saldo do pedido conforme o gatilho; nao duplica parcela existente.';

create or replace function public.alocar_item_pedido(pedido_id uuid, item_id uuid, quantidade numeric)
returns numeric
language plpgsql
security definer
set search_path = public, pg_temp
as $faloc$
declare
  v_p record;
  v_i record;
  v_disponivel numeric;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select p.* into v_p from public.pedido_exterior p where p.id = alocar_item_pedido.pedido_id;
  if not found then
    raise exception 'Pedido nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  select i.* into v_i from public.pedido_item i where i.id = alocar_item_pedido.item_id and i.pedido_id = v_p.id;
  if not found then
    raise exception 'Item do pedido nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if coalesce(quantidade, 0) <= 0 then
    raise exception 'Informe a quantidade a alocar.' using errcode = 'P0001', detail = 'CX001';
  end if;

  v_disponivel := coalesce(v_i.quantidade, 0) - coalesce(v_i.quantidade_alocada, 0)
                - coalesce(v_i.quantidade_recebida, 0);
  if quantidade > v_disponivel then
    raise exception 'Quantidade acima do saldo do item (disponivel %).', v_disponivel
      using errcode = 'P0001', detail = 'CX024';
  end if;

  update public.pedido_item
     set quantidade_alocada = coalesce(quantidade_alocada, 0) + quantidade, updated_at = now()
   where id = v_i.id;

  perform public.registrar_atividade('pedido_exterior', v_p.id, 'alocacao', 'Quantidade alocada',
    jsonb_build_object('item_id', v_i.id, 'quantidade', quantidade));
  return v_disponivel - quantidade;
end;
$faloc$;

revoke all on function public.gerar_parcelas_pedido(uuid) from public, anon;
revoke all on function public.recalcular_saldo_pedido(uuid) from public, anon;
revoke all on function public.alocar_item_pedido(uuid, uuid, numeric) from public, anon;
grant execute on function public.gerar_parcelas_pedido(uuid) to authenticated, service_role;
grant execute on function public.recalcular_saldo_pedido(uuid) to authenticated, service_role;
grant execute on function public.alocar_item_pedido(uuid, uuid, numeric) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.recalcular_saldo_pedido(uuid)') is null then
    v_falhas := v_falhas || array['recalcular_saldo_pedido ausente'];
  end if;
  if to_regprocedure('public.gerar_parcelas_pedido(uuid)') is null then
    v_falhas := v_falhas || array['gerar_parcelas_pedido ausente'];
  end if;
  if to_regprocedure('public.alocar_item_pedido(uuid,uuid,numeric)') is null then
    v_falhas := v_falhas || array['alocar_item_pedido ausente'];
  end if;
  if to_regprocedure('public.gerar_parcelas_pedido(uuid)') is not null then
    v_anon := has_function_privilege('anon', 'public.gerar_parcelas_pedido(uuid)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa gerar_parcelas_pedido'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E177 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '177');
