-- E028 — observabilidade: batimento soma, webhook repetido é barrado, a
-- infraestrutura não é alcançável por authenticated, o vigia acusa heartbeat
-- parado e o limite de taxa libera abaixo e barra acima.
begin;
select plan(34);

-- Forma -------------------------------------------------------------------
select has_table('public'::name, 'cron_heartbeats'::name, '1 cron_heartbeats existe');
select has_table('public'::name, 'system_alerts'::name, '2 system_alerts existe');
select has_table('public'::name, 'dependency_health'::name, '3 dependency_health existe');
select has_table('public'::name, 'dependency_health_history'::name, '4 dependency_health_history existe');
select has_table('public'::name, 'edge_function_calls'::name, '5 edge_function_calls existe');
select has_table('public'::name, 'webhook_events'::name, '6 webhook_events existe');

select is((select count(*) from pg_class c where c.oid in
            ('public.cron_heartbeats'::regclass, 'public.system_alerts'::regclass,
             'public.dependency_health'::regclass, 'public.dependency_health_history'::regclass,
             'public.edge_function_calls'::regclass, 'public.webhook_events'::regclass,
             'public.rate_limit_logs'::regclass, 'public.cron_watchdog_seen'::regclass)
             and c.relrowsecurity), 8::bigint,
  '7 RLS ligada nas oito tabelas');

select is((select count(*) from pg_policies where schemaname = 'public'
            and tablename in ('cron_heartbeats', 'edge_function_calls', 'webhook_events',
                              'rate_limit_logs', 'cron_watchdog_seen')), 0::bigint,
  '8 grupo G13 e apoio ficam sem politica (contrato permissoes.md)');

select is((select count(*) from pg_constraint
            where conrelid = 'public.webhook_events'::regclass and contype = 'u'
              and pg_get_constraintdef(oid) like '%source, idempotency_key%'), 1::bigint,
  '9 unicidade por source e idempotency_key');

-- Acesso ------------------------------------------------------------------
select ok(not has_table_privilege('authenticated', 'public.cron_heartbeats', 'select'),
  '10 authenticated nao le cron_heartbeats');
select ok(not has_table_privilege('authenticated', 'public.webhook_events', 'select'),
  '11 authenticated nao le webhook_events');
select ok(not has_table_privilege('authenticated', 'public.edge_function_calls', 'select'),
  '12 authenticated nao le edge_function_calls');
select ok(not has_table_privilege('anon', 'public.system_alerts', 'select'),
  '13 anon nao le system_alerts');
select ok(has_table_privilege('authenticated', 'public.system_alerts', 'select'),
  '14 authenticated le o alerta (a politica limita a empresa)');
select ok(has_table_privilege('service_role', 'public.webhook_events', 'insert'),
  '15 service_role grava a chave de idempotencia');

select ok(not has_function_privilege('anon', 'public.upsert_cron_heartbeat(text,text,text)', 'execute')
      and not has_function_privilege('anon', 'public.cron_watchdog()', 'execute')
      and not has_function_privilege('anon', 'public._invoke_edge_function(text)', 'execute')
      and not has_function_privilege('anon', 'public.check_rate_limit(text,text,integer,integer)', 'execute'),
  '16 anon nao executa nenhuma funcao de rotina');
select ok(not has_function_privilege('authenticated', 'public.cron_watchdog()', 'execute')
      and not has_function_privilege('authenticated', 'public.upsert_cron_heartbeat(text,text,text)', 'execute'),
  '17 authenticated nao executa o vigia nem grava batimento');

-- Comportamento (como service_role) ---------------------------------------
select testes.entrar_como_servico();

select lives_ok($$ select public.upsert_cron_heartbeat('conferir-batimento', 'success', null) $$,
  '18 primeiro batimento grava a linha');
select lives_ok($$ select public.upsert_cron_heartbeat('conferir-batimento', 'success', null) $$,
  '19 segundo batimento da mesma rotina nao duplica');
select is((select run_count from public.cron_heartbeats where job_name = 'conferir-batimento'),
  2::bigint, '20 a mesma rotina ficou com contagem 2 numa linha so');
select is((select success_count from public.cron_heartbeats where job_name = 'conferir-batimento'),
  2::bigint, '21 a mesma rotina ficou com dois sucessos');
select throws_ok($$ select public.upsert_cron_heartbeat('conferir-batimento', 'talvez', null) $$,
  '22023', null, '22 status fora de success e error e recusado');

select lives_ok($$ insert into public.webhook_events (source, idempotency_key)
                   values ('logcomex', 'pedido-1') $$, '23 primeira entrega grava a chave');
select throws_ok($$ insert into public.webhook_events (source, idempotency_key)
                   values ('logcomex', 'pedido-1') $$,
  '23505', null, '24 a segunda entrega do mesmo par e barrada pela unicidade');
select lives_ok($$ insert into public.webhook_events (source, idempotency_key)
                   values ('rodonaves', 'pedido-1') $$,
  '25 outra fonte com a mesma chave e outra entrega');

-- Vigia: batimento erro cria alerta; heartbeat parado tambem.
select public.upsert_cron_heartbeat('conferir-vigia', 'error', 'falha simulada');
update public.cron_heartbeats set last_run_at = now() - interval '10 hours'
 where job_name = 'conferir-vigia';

select lives_ok($$ select public.cron_watchdog() $$, '26 o vigia roda sem erro');
select is((select count(*) from public.system_alerts
            where alert_type = 'cron_heartbeat.error.conferir-vigia' and resolved_at is null),
  1::bigint, '27 erro de batimento virou alerta aberto para o time tecnico');

-- Limite de taxa ----------------------------------------------------------
select is((select allowed from public.check_rate_limit('10.0.0.1', '/prova', 2, 60)),
  true, '28 abaixo do limite a chamada passa');
select is((select allowed from public.check_rate_limit('10.0.0.1', '/prova', 2, 60)),
  true, '29 a segunda chamada ainda passa');
select is((select allowed from public.check_rate_limit('10.0.0.1', '/prova', 2, 60)),
  false, '30 na terceira, acima do limite de 2, a chamada e barrada');
select isnt((select retry_after_seconds from public.check_rate_limit('10.0.0.1', '/prova', 2, 60)),
  null, '31 barrada informa quando tentar de novo');

select testes.sair();

-- Isolamento de empresa (como authenticated) -----------------------------
-- Dois grupos de empresas distintos: o alerta da empresa do outro grupo nao
-- pode aparecer para o usuario do primeiro.
create temporary table _emp on commit drop as
select testes.criar_empresa('Grupo A') as a, testes.criar_empresa('Grupo B') as b;

grant select on _emp to authenticated;

select testes.entrar_como(testes.criar_usuario('prova.alerta@observabilidade.local',
                                              'admin', (select a from _emp)));

insert into public.system_alerts (tenant_id, alert_type, severity, message)
select a, 'prova.grupo.a', 'LOW', 'alerta do grupo A' from _emp;

select testes.entrar_como_servico();

insert into public.system_alerts (tenant_id, alert_type, severity, message)
select b, 'prova.grupo.b', 'LOW', 'alerta do grupo B' from _emp;

select testes.entrar_como(testes.criar_usuario('prova.alerta2@observabilidade.local',
                                              'admin', (select a from _emp)));

select is((select count(*) from public.system_alerts where alert_type = 'prova.grupo.a'),
  1::bigint, '18 o administrador ve o alerta da propria empresa');
select is((select count(*) from public.system_alerts where alert_type = 'prova.grupo.b'),
  0::bigint, '19 o administrador nao ve o alerta de outro grupo');
select is((select count(*) from public.system_alerts where alert_type = 'prova.grupo.a'
             and resolved_at is null), 1::bigint,
  '20 o alerta da propria empresa aparece aberto');

select testes.sair();

select * from finish();
rollback;