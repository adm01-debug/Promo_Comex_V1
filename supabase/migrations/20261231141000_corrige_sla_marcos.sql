-- Corrige a E173: recalcular_previsoes_processo lia t.prazo_dias de marco_tipo, coluna que nunca
-- existiu no contrato (E111 tem 9 colunas, nenhuma de prazo). A duracao de cada marco passa a ser
-- a do ultimo item da checklist da sua etapa (kanban_etapa_item_modelo.prazo_dias_na_etapa, por
-- empresa), como o plano manda para a previsao; sem item com prazo, a previsao fica como esta.
-- Idempotente. Reversao em supabase/rollbacks/20261231141000_revert_corrige_sla_marcos.sql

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
    select m.id, m.previsto_atual, m.origem,
           coalesce((select max(ei.prazo_dias_na_etapa)::numeric
                       from public.kanban_etapa_item_modelo ei
                       join public.kanban_etapa e on e.id = ei.etapa_id
                      where e.tenant_id = v_p.tenant_id
                        and e.codigo = t.etapa_codigo
                        and e.ativo and ei.ativo), 0) as dias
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

do $prova$
declare
  v_falhas text[] := array[]::text[];
begin
  if position('prazo_dias_na_etapa' in pg_get_functiondef('public.recalcular_previsoes_processo(uuid)'::regprocedure)) = 0 then
    v_falhas := v_falhas || array['recalcular_previsoes_processo sem a duracao pela etapa'];
  end if;
  if position('t.prazo_dias' in pg_get_functiondef('public.recalcular_previsoes_processo(uuid)'::regprocedure)) > 0 then
    v_falhas := v_falhas || array['recalcular_previsoes_processo ainda le t.prazo_dias'];
  end if;
  if array_length(v_falhas, 1) > 0 then
    raise exception 'E173 (correcao de prazo): %', array_to_string(v_falhas, '; ')
      using errcode = 'P0001', detail = 'CX000';
  end if;
end;
$prova$;

select public.comex_marcar_etapa('E173', 'corrige_sla_marcos');

commit;
