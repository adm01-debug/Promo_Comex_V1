-- E183 - cambio vinculado, numerario e despesa de parceiro
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261227000000_revert_cambio_numerario_despesa.sql

begin;


create or replace function public.vincular_cambio_pagamento(contrato_cambio_id uuid, pagamento_id uuid, valor_moeda numeric default null)
returns numeric
language plpgsql
security definer
set search_path = public, pg_temp
as $fvc$
declare
  v_c record;
  v_g record;
  v_v numeric;
  v_saldo numeric;
  v_soma numeric;
begin
  if not public.comex_papel_em(array['finance','diretor','admin']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select c.* into v_c from public.contrato_cambio c where c.id = vincular_cambio_pagamento.contrato_cambio_id for update;
  if not found then
    raise exception 'Contrato de cambio nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  select g.* into v_g from public.pagamento_exterior g where g.id = vincular_cambio_pagamento.pagamento_id for update;
  if not found then
    raise exception 'Pagamento nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_c.moeda_id is not null and v_c.moeda_id <> v_g.moeda_id then
    raise exception 'Moeda do contrato difere da moeda do pagamento.' using errcode = 'P0001', detail = 'CX025';
  end if;
  if v_g.contrato_cambio_id = v_c.id then
    select coalesce(sum(x.valor_moeda), 0) into v_soma
      from public.contrato_cambio_vinculo x where x.pagamento_id = v_g.id;
    return v_soma;
  end if;
  if v_g.contrato_cambio_id is not null then
    raise exception 'Pagamento ja vinculado a outro contrato de cambio.' using errcode = 'P0001', detail = 'CX024';
  end if;

  v_v := coalesce(valor_moeda, v_g.valor);
  if coalesce(v_v, 0) <= 0 then
    raise exception 'Informe o valor em moeda estrangeira.' using errcode = 'P0001', detail = 'CX001';
  end if;

  v_saldo := coalesce(v_c.saldo_a_vincular, v_c.valor_moeda) - coalesce(
    (select sum(x.valor_moeda) from public.contrato_cambio_vinculo x where x.contrato_id = v_c.id), 0);
  if v_v > v_saldo + 0.0001 then
    raise exception 'Saldo do contrato de cambio insuficiente (saldo %).', v_saldo using errcode = 'P0001', detail = 'CX025';
  end if;

  insert into public.contrato_cambio_vinculo (tenant_id, contrato_id, pagamento_id, valor_moeda)
  values (v_c.tenant_id, v_c.id, v_g.id, v_v);

  update public.pagamento_exterior set contrato_cambio_id = v_c.id, updated_at = now() where id = v_g.id;

  perform public.registrar_atividade('pagamento_exterior', v_g.id, 'cambio', 'Cambio vinculado ao pagamento',
    jsonb_build_object('contrato_id', v_c.id, 'valor_moeda', v_v));
  return v_v;
end;
$fvc$;

comment on function public.vincular_cambio_pagamento(uuid, uuid, numeric) is
  'Vincula pagamento a contrato de cambio, sem exceder o saldo.';

create or replace function public.desfazer_vinculo_cambio(pagamento_id uuid, motivo text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $fdv$
declare
  v_g record;
begin
  if not public.comex_papel_em(array['finance','diretor','admin']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select g.* into v_g from public.pagamento_exterior g where g.id = desfazer_vinculo_cambio.pagamento_id for update;
  if not found then
    raise exception 'Pagamento nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_g.contrato_cambio_id is null then
    return;
  end if;
  if v_g.status in ('enviado','confirmado_pelo_fornecedor') then
    raise exception 'Pagamento ja enviado nao pode ter o cambio desfeito.' using errcode = 'P0001', detail = 'CX024';
  end if;
  delete from public.contrato_cambio_vinculo where pagamento_id = v_g.id;
  update public.pagamento_exterior set contrato_cambio_id = null, updated_at = now() where id = v_g.id;
  perform public.registrar_atividade('pagamento_exterior', v_g.id, 'cambio', 'Vinculo de cambio desfeito',
    jsonb_build_object('contrato_id', v_g.contrato_cambio_id, 'motivo', motivo));
end;
$fdv$;

comment on function public.desfazer_vinculo_cambio(uuid, text) is
  'Devolve o valor vinculado ao saldo do contrato de cambio.';

create or replace function public.aprovar_numerario(numerario_id uuid, aprovado boolean default true, valor_aprovado numeric default null, motivo text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $fan$
declare
  v_n record;
  v_v numeric;
  v_limite numeric;
begin
  if not public.comex_papel_em(array['finance','diretor','admin','coordinator']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select n.* into v_n from public.numerario n where n.id = aprovar_numerario.numerario_id for update;
  if not found then
    raise exception 'Numerario nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_n.status in ('pago','recusado') then
    raise exception 'Numerario ja encerrado.' using errcode = 'P0001', detail = 'CX024';
  end if;

  if not coalesce(aprovado, true) then
    if nullif(btrim(coalesce(motivo, '')), '') is null then
      raise exception 'Informe o motivo da recusa.' using errcode = 'P0001', detail = 'CX023';
    end if;
    update public.numerario set status = 'recusado', aprovado_por = auth.uid(), aprovado_em = now(),
           observacao = motivo, updated_at = now() where id = v_n.id;
    perform public.registrar_atividade('numerario', v_n.id, 'numerario', 'Numerario recusado',
      jsonb_build_object('motivo', motivo));
    return;
  end if;

  v_v := coalesce(valor_aprovado, v_n.valor_solicitado);
  if v_v <= 0 then
    raise exception 'Valor aprovado invalido.' using errcode = 'P0001', detail = 'CX001';
  end if;

  -- pedido muito acima da estimativa do sistema exige justificativa
  if v_n.valor_estimado_sistema is not null and v_n.valor_estimado_sistema > 0 then
    v_limite := v_n.valor_estimado_sistema * 1.20;
    if v_v > v_limite and nullif(btrim(coalesce(motivo, '')), '') is null then
      raise exception 'Valor acima de 20%% da estimativa exige justificativa.' using errcode = 'P0001', detail = 'CX023';
    end if;
  end if;

  update public.numerario
     set status = 'aprovado', aprovado_por = auth.uid(), aprovado_em = now(),
         valor_solicitado = v_v, observacao = coalesce(motivo, observacao), updated_at = now()
   where id = v_n.id;

  perform public.registrar_atividade('numerario', v_n.id, 'numerario', 'Numerario aprovado',
    jsonb_build_object('valor', v_v));
end;
$fan$;

comment on function public.aprovar_numerario(uuid, boolean, numeric, text) is
  'Aprova ou recusa o adiantamento; acima de 20% da estimativa exige justificativa.';

create or replace function public.aprovar_despesa_parceiro(despesa_id uuid, aprovado boolean default true, valor_aprovado numeric default null, motivo text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $fad$
declare
  v_d record;
  v_v numeric;
begin
  if not public.comex_papel_em(array['finance','diretor','admin','coordinator']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select d.* into v_d from public.despesa_parceiro d where d.id = aprovar_despesa_parceiro.despesa_id for update;
  if not found then
    raise exception 'Despesa nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_d.status in ('aprovada','glosada','recusada') then
    raise exception 'Despesa ja decidida.' using errcode = 'P0001', detail = 'CX024';
  end if;

  if not coalesce(aprovado, true) then
    update public.despesa_parceiro
       set status = 'glosada', aprovada_por = auth.uid(), aprovada_em = now(), motivo_glosa = motivo, updated_at = now()
     where id = v_d.id;
    perform public.registrar_atividade('despesa_parceiro', v_d.id, 'despesa', 'Despesa glosada',
      jsonb_build_object('motivo', motivo, 'valor', v_d.valor));
    return;
  end if;

  v_v := coalesce(valor_aprovado, v_d.valor);
  if v_v <= 0 then
    raise exception 'Valor aprovado invalido.' using errcode = 'P0001', detail = 'CX001';
  end if;
  -- acima da tabela com diferenca exige justificativa
  if coalesce(v_d.acima_da_tabela, false) and nullif(btrim(coalesce(motivo, '')), '') is null then
    raise exception 'Despesa acima da tabela exige justificativa.' using errcode = 'P0001', detail = 'CX023';
  end if;

  update public.despesa_parceiro
     set status = case when v_v < v_d.valor then 'aprovada_parcial' else 'aprovada' end,
         valor = v_v, aprovada_por = auth.uid(), aprovada_em = now(),
         motivo_glosa = case when v_v < v_d.valor then motivo else null end, updated_at = now()
   where id = v_d.id;

  perform public.registrar_atividade('despesa_parceiro', v_d.id, 'despesa', 'Despesa aprovada',
    jsonb_build_object('valor', v_v, 'original', v_d.valor));
end;
$fad$;

comment on function public.aprovar_despesa_parceiro(uuid, boolean, numeric, text) is
  'Aprova, aprova parcialmente ou glosa despesa de parceiro.';

revoke all on function public.vincular_cambio_pagamento(uuid, uuid, numeric) from public, anon;
revoke all on function public.desfazer_vinculo_cambio(uuid, text) from public, anon;
revoke all on function public.aprovar_numerario(uuid, boolean, numeric, text) from public, anon;
revoke all on function public.aprovar_despesa_parceiro(uuid, boolean, numeric, text) from public, anon;
grant execute on function public.vincular_cambio_pagamento(uuid, uuid, numeric) to authenticated, service_role;
grant execute on function public.desfazer_vinculo_cambio(uuid, text) to authenticated, service_role;
grant execute on function public.aprovar_numerario(uuid, boolean, numeric, text) to authenticated, service_role;
grant execute on function public.aprovar_despesa_parceiro(uuid, boolean, numeric, text) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.vincular_cambio_pagamento(uuid,uuid,numeric)') is null then
    v_falhas := v_falhas || array['vincular_cambio_pagamento ausente'];
  end if;
  if to_regprocedure('public.desfazer_vinculo_cambio(uuid,text)') is null then
    v_falhas := v_falhas || array['desfazer_vinculo_cambio ausente'];
  end if;
  if to_regprocedure('public.aprovar_numerario(uuid,boolean,numeric,text)') is null then
    v_falhas := v_falhas || array['aprovar_numerario ausente'];
  end if;
  if to_regprocedure('public.aprovar_despesa_parceiro(uuid,boolean,numeric,text)') is null then
    v_falhas := v_falhas || array['aprovar_despesa_parceiro ausente'];
  end if;
  if to_regprocedure('public.aprovar_despesa_parceiro(uuid,boolean,numeric,text)') is not null then
    v_anon := has_function_privilege('anon', 'public.aprovar_despesa_parceiro(uuid,boolean,numeric,text)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa aprovar_despesa_parceiro'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E183 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '183');
