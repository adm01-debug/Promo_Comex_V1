-- Reversão da E028 (observabilidade). Recusa se alguma das tabelas tiver
-- linha: apagar batimento, alerta ou chave de idempotência em uso perderia
-- registro operacional. Esvazie de propósito, se for o caso, e rode de novo.

begin;

do $guarda$
declare
  v_total bigint;
  v_nomes text;
begin
  select string_agg(tabela, ', ') into v_nomes
    from (
      select 'cron_heartbeats' as tabela,
             (select count(*) from public.cron_heartbeats) as n
      union all select 'system_alerts',
             (select count(*) from public.system_alerts)
      union all select 'dependency_health',
             (select count(*) from public.dependency_health)
      union all select 'dependency_health_history',
             (select count(*) from public.dependency_health_history)
      union all select 'edge_function_calls',
             (select count(*) from public.edge_function_calls)
      union all select 'webhook_events',
             (select count(*) from public.webhook_events)
      union all select 'rate_limit_logs',
             (select count(*) from public.rate_limit_logs)
      union all select 'cron_watchdog_seen',
             (select count(*) from public.cron_watchdog_seen)
    ) x
   where n > 0;

  if v_nomes is not null then
    raise exception 'revert_observabilidade: tabelas com linha, reversão recusada: %', v_nomes;
  end if;

  select count(*) into v_total
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and c.relname in ('cron_heartbeats', 'system_alerts', 'dependency_health',
                       'dependency_health_history', 'edge_function_calls',
                       'webhook_events', 'rate_limit_logs', 'cron_watchdog_seen');

  if v_total = 0 then
    raise exception 'revert_observabilidade: nada a reverter, as tabelas não existem';
  end if;
end;
$guarda$;

-- Funções
drop function if exists public.check_rate_limit(text, text, integer, integer);
drop function if exists public._invoke_edge_function(text);
drop function if exists public.resolve_stale_system_error_alerts();
drop function if exists public.cron_watchdog();
drop function if exists public.upsert_cron_heartbeat(text, text, text);

-- Tabelas (os gatilhos, índices e políticas caem junto)
drop table if exists public.system_alerts;
drop table if exists public.dependency_health_history;
drop table if exists public.dependency_health;
drop table if exists public.webhook_events;
drop table if exists public.edge_function_calls;
drop table if exists public.rate_limit_logs;
drop table if exists public.cron_watchdog_seen;
drop table if exists public.cron_heartbeats;

do $prova$
declare
  v_sobra text;
begin
  select string_agg(f, ', ') into v_sobra
    from unnest(array['cron_heartbeats', 'system_alerts', 'dependency_health',
                      'dependency_health_history', 'edge_function_calls',
                      'webhook_events', 'rate_limit_logs', 'cron_watchdog_seen']) f
   where to_regclass('public.' || f) is not null;

  if v_sobra is not null then
    raise exception 'revert_observabilidade: tabela sobrando: %', v_sobra;
  end if;

  select string_agg(f, ', ') into v_sobra
    from unnest(array['public.check_rate_limit(text,text,integer,integer)',
                      'public._invoke_edge_function(text)',
                      'public.resolve_stale_system_error_alerts()',
                      'public.upsert_cron_heartbeat(text,text,text)']) f
   where to_regprocedure(f) is not null;

  if v_sobra is not null then
    raise exception 'revert_observabilidade: função sobrando: %', v_sobra;
  end if;

  -- O que não é desta etapa continua de pé.
  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    raise exception 'revert_observabilidade: public.comex_marcar_atualizacao() sumiu';
  end if;

  if to_regprocedure('public.tenant_in_my_group(uuid)') is null then
    raise exception 'revert_observabilidade: public.tenant_in_my_group(uuid) sumiu';
  end if;
end;
$prova$;

commit;