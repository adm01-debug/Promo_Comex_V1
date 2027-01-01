-- E173 - registrar_marco e recalcular_previsoes_processo
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261226150000_revert_registrar_marco.sql

begin;


create or replace function public.recalcular_previsoes_processo(processo_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_ancora timestamptz;
  v_atual timestamptz;
  v_dias numeric;
  r record;
begin
  select p.* into v_p from public.processo_importacao p
   where p.id = recalcular_previsoes_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  -- ancora: ultimo realizado; sem realizado, o pedido
  select max(coalesce(m.realizado_em, m.realizado_rastreio_em)) into v_ancora
    from public.processo_marco m where m.processo_id = v_p.id;
  v_ancora := coalesce(v_ancora, v_p.data_pedido::timestamptz, v_p.created_at);
  v_atual := v_ancora;

  for r in
    select m.id, m.previsto_atual, m.origem, coalesce(t.prazo_dias, 0) as dias
      from public.processo_marco m
      join public.marco_tipo t on t.id = m.marco_tipo_id
     where m.processo_id = v_p.id
       and m.realizado_em is null and m.realizado_rastreio_em is null
     order by t.ordem
  loop
    -- previsao replanejada por pessoa (manual) e respeitada e vira base
    if r.origem = 'manual' and r.previsto_atual is not null then
      v_atual := r.previsto_atual;
    else
      v_atual := v_atual + (r.dias || ' days')::interval;
      update public.processo_marco m
         set previsto_atual = v_atual, updated_at = now()
       where m.id = r.id and m.previsto_atual is distinct from v_atual;
    end if;
  end loop;

  -- datas-resumo do processo a partir dos marcos
  update public.processo_importacao p
     set eta = coalesce(
           (select m.previsto_atual from public.processo_marco m
              join public.marco_tipo t on t.id = m.marco_tipo_id
             where m.processo_id = p.id and t.codigo = 'chegada' limit 1),
           p.eta),
         dias_atraso_eta = greatest(0, coalesce(
           extract(day from (
             (select m.previsto_atual from public.processo_marco m
                join public.marco_tipo t on t.id = m.marco_tipo_id
               where m.processo_id = p.id and t.codigo = 'chegada' limit 1)
             - p.eta_original)), 0)::integer),
         updated_at = now()
   where p.id = v_p.id;

  -- movimento previsto do Radar acompanha a data de necessidade
  if v_p.consome_radar and v_p.data_necessidade is not null then
    update public.radar_movimento rm
       set data_referencia = v_p.data_necessidade, updated_at = now()
     where rm.processo_id = v_p.id and rm.previsto
       and rm.data_referencia is distinct from v_p.data_necessidade;
  end if;

  perform public.registrar_atividade('processo_importacao', v_p.id, 'previsao',
    'Previsoes recalculadas', jsonb_build_object('ancora', v_ancora));
end;
$$;

comment on function public.recalcular_previsoes_processo(uuid) is
  'Recalcula em cascata as datas previstas dos marcos seguintes.';

revoke all on function public.recalcular_previsoes_processo(uuid) from public, anon;
grant execute on function public.recalcular_previsoes_processo(uuid) to authenticated, service_role;

create or replace function public.registrar_marco(
  processo_id uuid, marco_codigo text, data timestamptz default now(), origem text default 'manual')
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_t record;
  v_m record;
  v_origem text := coalesce(origem, 'manual');
  v_data timestamptz := coalesce(data, now());
begin
  select p.* into v_p from public.processo_importacao p
   where p.id = registrar_marco.processo_id for update;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente','finance']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;

  select t.* into v_t from public.marco_tipo t
   where t.codigo = registrar_marco.marco_codigo
     and (t.tenant_id is null or t.tenant_id = v_p.tenant_id)
   order by t.tenant_id nulls last limit 1;
  if v_t.id is null then
    raise exception 'Marco desconhecido.' using errcode = 'P0001', detail = 'CX030';
  end if;
  if v_data > now() + interval '1 minute' then
    raise exception 'A data do marco nao pode estar no futuro.' using errcode = 'P0001', detail = 'CX031';
  end if;

  select m.* into v_m from public.processo_marco m
   where m.processo_id = v_p.id and m.marco_tipo_id = v_t.id;

  if v_m.id is null then
    insert into public.processo_marco (tenant_id, processo_id, marco_tipo_id, previsto_original,
      previsto_atual, realizado_em, realizado_rastreio_em, origem)
    values (v_p.tenant_id, v_p.id, v_t.id, v_data, v_data,
            case when v_origem = 'rastreio' then null else v_data end,
            case when v_origem = 'rastreio' then v_data else null end,
            v_origem);
  else
    -- rastreio nunca sobrescreve dado digitado; previsao nunca vira realizado
    if v_origem = 'rastreio' then
      if v_m.realizado_rastreio_em is null then
        update public.processo_marco set realizado_rastreio_em = v_data, updated_at = now()
         where id = v_m.id;
      end if;
    else
      if v_m.realizado_em is null then
        update public.processo_marco set realizado_em = v_data, updated_at = now()
         where id = v_m.id;
      end if;
    end if;
  end if;

  -- datas-resumo do processo
  if v_t.codigo = 'chegada' then
    update public.processo_importacao set data_chegada = v_data::date, updated_at = now() where id = v_p.id;
  elsif v_t.codigo = 'embarque' then
    update public.processo_importacao set etd = v_data::date, updated_at = now() where id = v_p.id;
  elsif v_t.codigo = 'entrega' then
    update public.processo_importacao set data_entrega = v_data::date, updated_at = now() where id = v_p.id;
  elsif v_t.codigo = 'desembaraco' then
    update public.processo_importacao set data_desembaraco = v_data::date, updated_at = now() where id = v_p.id;
  end if;

  perform public.recalcular_previsoes_processo(v_p.id);
  perform public.registrar_atividade('processo_importacao', v_p.id, 'marco',
    'Marco ' || v_t.codigo || ' em ' || v_data::date::text,
    jsonb_build_object('marco', v_t.codigo, 'origem', v_origem));

  -- marco fisico move o cartao
  if v_t.codigo in ('embarque', 'chegada', 'descarga', 'presenca_carga', 'entrega', 'vazio_devolvido') then
    perform public.avancar_processo_por_evento(v_p.id, v_t.codigo);
  end if;
end;
$$;

comment on function public.registrar_marco(uuid, text, timestamptz, text) is
  'Grava o realizado de um marco; rastreio nunca sobrescreve dado digitado.';

revoke all on function public.registrar_marco(uuid, text, timestamptz, text) from public, anon;
grant execute on function public.registrar_marco(uuid, text, timestamptz, text) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}';
begin
  if to_regprocedure('public.registrar_marco(uuid,text,timestamptz,text)') is null then
    v_falhas := v_falhas || array['registrar_marco ausente'];
  end if;
  if to_regprocedure('public.recalcular_previsoes_processo(uuid)') is null then
    v_falhas := v_falhas || array['recalcular_previsoes_processo ausente'];
  end if;
  if has_function_privilege('anon', 'public.registrar_marco(uuid,text,timestamptz,text)', 'execute') then
    v_falhas := v_falhas || array['anon executa registrar_marco'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E173 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '173');
