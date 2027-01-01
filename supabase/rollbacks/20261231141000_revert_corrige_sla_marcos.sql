-- Reversao da correcao de prazo da E173: volta recalcular_previsoes_processo a versao publicada.
-- Tambem idempotente; recusa se a funcao ja nao existir.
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
    if r.origem = 'manual' and r.previsto_atual is not null then
      v_atual := r.previsto_atual;
    else
      v_atual := v_atual + (r.dias || ' days')::interval;
      update public.processo_marco m
         set previsto_atual = v_atual, updated_at = now()
       where m.id = r.id and m.previsto_atual is distinct from v_atual;
    end if;
  end loop;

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

do $rb$ begin
  if to_regprocedure('public.recalcular_previsoes_processo(uuid)') is null then
    raise exception 'E173 rollback: funcao nao existe';
  end if;
end; $rb$;

commit;
