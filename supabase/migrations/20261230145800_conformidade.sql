-- E180 - conformidade de produto e processo, tamanho de amostra AQL
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261226220000_revert_conformidade.sql

begin;


create or replace function public.verificar_conformidade_produto(produto_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $fvpc$
declare
  v_pr record;
  v_pend jsonb := '[]'::jsonb;
  v_n integer := 0;
  r record;
begin
  select p.* into v_pr from public.produto p where p.id = verificar_conformidade_produto.produto_id;
  if not found then
    raise exception 'Produto nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  for r in
    select c.* from public.produto_conformidade c
     where c.produto_id = v_pr.id and c.cancelado_em is null and c.obrigatoria
  loop
    v_n := v_n + 1;
    if r.status not in ('aprovado','vigente','deferido','dispensado','nao_exigido') then
      v_pend := v_pend || jsonb_build_array(jsonb_build_object('conformidade_id', r.id, 'tipo', r.tipo,
        'motivo', 'status ' || coalesce(r.status, 'nulo')));
    elsif r.validade is not null and r.validade < current_date then
      v_pend := v_pend || jsonb_build_array(jsonb_build_object('conformidade_id', r.id, 'tipo', r.tipo,
        'motivo', 'vencido em ' || r.validade::text));
    end if;
  end loop;

  return jsonb_build_object('produto_id', v_pr.id, 'exigencias', v_n,
    'conforme', v_n = 0 or jsonb_array_length(v_pend) = 0, 'pendencias', v_pend);
end;
$fvpc$;

comment on function public.verificar_conformidade_produto(uuid) is
  'Confere cada exigencia obrigatoria do produto: status e validade.';

create or replace function public.verificar_conformidade_processo(processo_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $fvpr$
declare
  v_p record;
  v_pend jsonb := '[]'::jsonb;
  v_prod jsonb;
  r record;
  v_lic integer := 0;
begin
  select p.* into v_p from public.processo_importacao p where p.id = verificar_conformidade_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  for r in select distinct i.produto_id from public.processo_item i
            where i.processo_id = v_p.id and i.produto_id is not null
  loop
    v_prod := public.verificar_conformidade_produto(r.produto_id);
    if not (v_prod ->> 'conforme')::boolean then
      v_pend := v_pend || jsonb_build_array(jsonb_build_object('produto_id', r.produto_id,
        'pendencias', v_prod -> 'pendencias'));
    end if;
  end loop;

  -- licencas obrigatorias que bloqueiam embarque
  for r in
    select l.* from public.licenca l
     where l.processo_id = v_p.id and l.bloqueia_embarque
       and l.status not in ('deferida','dispensada','nao_exigida')
  loop
    v_lic := v_lic + 1;
    v_pend := v_pend || jsonb_build_array(jsonb_build_object('licenca_id', r.id, 'tipo', r.tipo,
      'motivo', 'licenca ' || coalesce(r.status, 'pendente')));
  end loop;

  -- itens que exigem licenca e nao tem nenhuma
  for r in
    select i.id from public.processo_item i
     where i.processo_id = v_p.id and i.exige_licenca
       and not exists (select 1 from public.licenca l where l.processo_item_id = i.id
                        and l.status in ('deferida','dispensada','nao_exigida'))
  loop
    v_pend := v_pend || jsonb_build_array(jsonb_build_object('processo_item_id', r.id,
      'motivo', 'item exige licenca e nao tem'));
  end loop;

  return jsonb_build_object('processo_id', v_p.id, 'conforme', jsonb_array_length(v_pend) = 0,
    'pendencias', v_pend, 'licencas_em_falta', v_lic);
end;
$fvpr$;

create or replace function public.tamanho_amostra_aql(tamanho_lote integer, nivel text default 'II')
returns jsonb
language plpgsql
immutable
set search_path = public, pg_temp
as $faql$
declare
  v_letra text := upper(coalesce(nivel, 'II'));
  v_cod text;
  v_n integer;
  v_ac integer;
  v_am integer;
begin
  if tamanho_lote is null or tamanho_lote <= 0 then
    raise exception 'Informe o tamanho do lote.' using errcode = 'P0001', detail = 'CX001';
  end if;
  -- letra de codigo pela tabela ISO 2859-1
  v_cod := case
    when tamanho_lote <= 8 then 'A'
    when tamanho_lote <= 15 then 'B'
    when tamanho_lote <= 25 then 'C'
    when tamanho_lote <= 50 then 'D'
    when tamanho_lote <= 90 then 'E'
    when tamanho_lote <= 150 then 'F'
    when tamanho_lote <= 280 then 'G'
    when tamanho_lote <= 500 then 'H'
    when tamanho_lote <= 1200 then 'J'
    when tamanho_lote <= 3200 then 'K'
    when tamanho_lote <= 10000 then 'L'
    when tamanho_lote <= 35000 then 'M'
    when tamanho_lote <= 150000 then 'N'
    when tamanho_lote <= 500000 then 'P'
    else 'Q' end;
  -- amostra pelo codigo e pelo nivel (I, II, III)
  v_n := case v_cod
    when 'A' then case v_letra when 'I' then 2 when 'III' then 2 else 2 end
    when 'B' then case v_letra when 'I' then 2 when 'III' then 3 else 2 end
    when 'C' then case v_letra when 'I' then 2 when 'III' then 5 else 3 end
    when 'D' then case v_letra when 'I' then 3 when 'III' then 8 else 5 end
    when 'E' then case v_letra when 'I' then 5 when 'III' then 13 else 8 end
    when 'F' then case v_letra when 'I' then 8 when 'III' then 20 else 13 end
    when 'G' then case v_letra when 'I' then 13 when 'III' then 32 else 20 end
    when 'H' then case v_letra when 'I' then 20 when 'III' then 50 else 32 end
    when 'J' then case v_letra when 'I' then 32 when 'III' then 125 else 80 end
    when 'K' then case v_letra when 'I' then 50 when 'III' then 200 else 125 end
    when 'L' then case v_letra when 'I' then 80 when 'III' then 315 else 200 end
    when 'M' then case v_letra when 'I' then 125 when 'III' then 500 else 315 end
    when 'N' then case v_letra when 'I' then 200 when 'III' then 800 else 500 end
    when 'P' then case v_letra when 'I' then 315 when 'III' then 1250 else 800 end
    else case v_letra when 'I' then 500 when 'III' then 2000 else 1250 end end;
  if v_n >= tamanho_lote then v_n := tamanho_lote; end if;
  v_ac := round(v_n * case v_letra when 'I' then 0.01 when 'III' then 0.04 else 0.025 end)::integer;
  v_am := round(v_n * case v_letra when 'I' then 0.025 when 'III' then 0.10 else 0.065 end)::integer;
  return jsonb_build_object('tamanho_lote', tamanho_lote, 'nivel', v_letra, 'codigo_letra', v_cod,
    'tamanho_amostra', v_n, 'aceite_critico', 0, 'aceite_maior', coalesce(v_ac, 0),
    'aceite_menor', coalesce(v_am, 0));
end;
$faql$;

comment on function public.tamanho_amostra_aql(integer, text) is
  'Tabela ISO 2859-1 simplificada: codigo letra, amostra e numeros de aceitacao.';

revoke all on function public.verificar_conformidade_produto(uuid) from public, anon;
revoke all on function public.verificar_conformidade_processo(uuid) from public, anon;
revoke all on function public.tamanho_amostra_aql(integer, text) from public, anon;
grant execute on function public.verificar_conformidade_produto(uuid) to authenticated, service_role;
grant execute on function public.verificar_conformidade_processo(uuid) to authenticated, service_role;
grant execute on function public.tamanho_amostra_aql(integer, text) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_r jsonb; v_anon boolean := false;
begin
  if to_regprocedure('public.verificar_conformidade_produto(uuid)') is null then
    v_falhas := v_falhas || array['verificar_conformidade_produto ausente'];
  end if;
  if to_regprocedure('public.verificar_conformidade_processo(uuid)') is null then
    v_falhas := v_falhas || array['verificar_conformidade_processo ausente'];
  end if;
  if to_regprocedure('public.tamanho_amostra_aql(integer,text)') is null then
    v_falhas := v_falhas || array['tamanho_amostra_aql ausente'];
  else
    v_r := public.tamanho_amostra_aql(1000, 'II');
    if (v_r ->> 'tamanho_amostra')::integer <> 80 then
      v_falhas := v_falhas || array['AQL 1000/II deveria dar amostra 80, deu ' || (v_r ->> 'tamanho_amostra')];
    end if;
    v_anon := has_function_privilege('anon', 'public.tamanho_amostra_aql(integer,text)', 'execute');
    if v_anon then
      v_falhas := v_falhas || array['anon executa tamanho_amostra_aql'];
    end if;
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E180 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '180');
