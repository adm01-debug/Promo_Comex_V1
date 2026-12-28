-- E028 — Observabilidade no molde do Supply: batimentos de rotina, alertas de
-- sistema, saúde de dependências, chamadas de função de borda e idempotência
-- de webhook. Contrato: plano/contrato/dados_01_base_e_transversais.md A.1;
-- grupo G13 de plano/contrato/permissoes.md; colunas de
-- pesquisa/08_padroes_do_ecossistema.md seções 3.1 e 6.
--
-- Origem lida no molde Promo_Supply_V2 (somente leitura):
--   20260719000002_cron_heartbeats.sql             cron_heartbeats + upsert_cron_heartbeat
--   20260531125027_8ce8e485-...sql                 system_alerts (forma inicial)
--   20260711153129_a4440396-...sql                 colunas de envio do alerta
--   20260712195408_36fb0763-...sql                 title e description
--   20260712195624_e846749d-...sql                 message passa a aceitar nulo
--   20260712200134_0821e431-...sql                 replica identity full
--   20261117170000_corrige_alertas_sistema...sql   source
--   20261127200000_severity_canonica...sql         severity só maiúsculas
--   20261128198000_claim_alerts_batch.sql          dispatch_lease_until
--   20260715175240_11392519-...sql                 política de leitura por empresa
--   20261127131500_rls_update_user_tenants...sql   política de update do administrador
--   20260421160810_7f1de1f2-...sql                 dependency_health
--   20260421163010_8e70fa6e-...sql                 dependency_health_history
--   20261223150000_invoke_edge_function...sql      edge_function_calls + _invoke_edge_function
--   20260711150417_cfbf98b4-...sql                 webhook_events + check_rate_limit
--   20251231120356_3ae6d121-...sql                 rate_limit_logs (tabela de apoio)
--   20261122150000_cron_watchdog_sla...sql         cron_watchdog_seen
--   20261213250000_cron_watchdog_job_ativo...sql   corpo final de cron_watchdog
--   20261122140000_dedupe_system_error_alerts.sql  resolve_stale_system_error_alerts
--
-- Divergências deliberadas em relação à origem (vão na PR):
--   D-09 cron_heartbeats, edge_function_calls e webhook_events passam a ser
--        **infra**: a origem deixa authenticated ler as três (política ampla em
--        cron_heartbeats, política de administrador nas outras duas). O grupo
--        G13 do contrato manda RLS ligada e nenhuma política, só service_role.
--   D-10 system_alerts ganha `tenant_id` com chave estrangeira para `empresa`
--        (a origem não tem FK) e `resolved_by` com FK para o perfil; `resolved_by`
--        é o único campo que o administrador altera por política.
--   D-11 dependency_health e dependency_health_history ficam **sem** tenant_id
--        (retrato de infraestrutura, comum às empresas, como na origem), mas a
--        leitura é restrita a administrador: o retrato expõe nomes de dependência
--        e mensagens de erro de fornecedor, que leitor e assistente não veem.
--   D-12 a origem cria `cron_watchdog_seen` (âncora dos jobs do pg_cron); é
--        infraestrutura, então também é copiada aqui.
--   D-13 `_invoke_edge_function` lê o endereço do projeto na tabela
--        `configuracao_sistema` em vez de embutir o subdomínio do projeto do
--        molde, e o segredo do molde não é copiado: E029 cria o cofre e E228
--        agenda as rotinas.
--
-- Nada é agendado aqui (E228). Nenhum segredo é criado aqui (E029).

begin;

-- ---------------------------------------------------------------------------
-- 1. cron_heartbeats — último batimento de cada rotina agendada
-- ---------------------------------------------------------------------------
create table if not exists public.cron_heartbeats (
  job_name      text primary key,
  last_run_at   timestamptz not null default now(),
  last_status   text not null default 'unknown'
                check (last_status in ('success', 'error', 'unknown')),
  last_error    text,
  run_count     bigint not null default 0,
  success_count bigint not null default 0,
  error_count   bigint not null default 0,
  updated_at    timestamptz not null default now()
);

comment on table public.cron_heartbeats is
  'Último batimento de cada rotina agendada. A rotina grava aqui ao terminar, por upsert_cron_heartbeat(), e cron_watchdog() lê para acusar parada e falha.';
comment on column public.cron_heartbeats.job_name is
  'Nome da rotina, igual ao nome usado na edge function e no agendamento.';
comment on column public.cron_heartbeats.last_status is
  'success, error ou unknown (unknown é o estado inicial de rotina que ainda não rodou).';
comment on column public.cron_heartbeats.last_error is
  'Mensagem do último erro. Nunca traz conta bancária, segredo nem dado pessoal.';

create index if not exists cron_heartbeats_status_idx
  on public.cron_heartbeats (last_status, last_run_at desc);

-- ---------------------------------------------------------------------------
-- 2. system_alerts — alertas para o time técnico
--    O alerta de negócio do Comex é a tabela `alerta` (E164).
-- ---------------------------------------------------------------------------
create table if not exists public.system_alerts (
  id                   uuid primary key default gen_random_uuid(),
  created_at           timestamptz not null default now(),
  tenant_id            uuid references public.empresa(id) on delete cascade,
  alert_type           text not null,
  severity             text not null,
  message              text,
  title                text,
  description          text,
  source               text,
  metadata             jsonb not null default '{}'::jsonb,
  resolved_at          timestamptz,
  resolved_by          uuid,
  dispatched_at        timestamptz,
  dispatch_status      text,
  dispatch_error       text,
  dispatch_lease_until timestamptz,
  constraint system_alerts_severidade_maiuscula check (severity ~ '^[A-Z][A-Z_]*$')
);

alter table public.system_alerts replica identity full;

comment on table public.system_alerts is
  'Alerta operacional para o time técnico: rotina parada, falha de dependência, erro de função de borda. Alerta de negócio é a tabela `alerta`.';
comment on column public.system_alerts.tenant_id is
  'Empresa afetada. Nulo quando o alerta vale para todas (rotina global, banco, infraestrutura).';
comment on column public.system_alerts.alert_type is
  'Tipo estável do alerta, em minúsculas com ponto: cron_watchdog.stalled.<job>, cron_heartbeat.error.<job>, SYSTEM_ERROR. É a chave de deduplicação: um alerta aberto por tipo.';
comment on column public.system_alerts.severity is
  'HIGH, CRITICAL, MEDIUM, LOW ou INFO, sempre em maiúsculas.';
comment on column public.system_alerts.message is
  'Texto legível do que aconteceu. Nunca traz conta bancária, segredo nem dado pessoal.';
comment on column public.system_alerts.source is
  'Função ou rotina que criou o alerta (ex.: cron_watchdog). Complementa alert_type.';
comment on column public.system_alerts.metadata is
  'Detalhe estruturado do alerta (job, schedule, contagens). Sem dado pessoal.';
comment on column public.system_alerts.resolved_by is
  'Quem marcou o alerta como resolvido. É o único campo que o administrador pode alterar por política.';
comment on column public.system_alerts.dispatch_status is
  'Estado do envio para os canais da equipe (pending, sent, failed, exhausted).';
comment on column public.system_alerts.dispatch_lease_until is
  'Carimbo de posse do despachante: outro processo não pega o mesmo alerta antes deste instante.';

create index if not exists system_alerts_aberto_idx
  on public.system_alerts (alert_type, created_at desc)
  where resolved_at is null;

create index if not exists system_alerts_empresa_created_idx
  on public.system_alerts (tenant_id, created_at desc);

create index if not exists system_alerts_envio_pendente_idx
  on public.system_alerts (severity, dispatched_at)
  where dispatched_at is null and severity in ('HIGH', 'CRITICAL');

-- ---------------------------------------------------------------------------
-- 3. dependency_health e dependency_health_history — saúde das dependências
-- ---------------------------------------------------------------------------
create table if not exists public.dependency_health (
  id         boolean primary key default true check (id),
  payload    jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.dependency_health is
  'Retrato atual da saúde das dependências externas (serviço, estado, latência, última verificação). Uma única linha.';

create table if not exists public.dependency_health_history (
  id             uuid primary key default gen_random_uuid(),
  payload        jsonb not null,
  drift_count    integer not null default 0,
  barrel_imports integer not null default 0,
  generated_at   timestamptz not null default now(),
  created_at     timestamptz not null default now(),
  created_by     uuid
);

comment on table public.dependency_health_history is
  'Histórico de retratos de saúde das dependências, um por verificação. Serve para ver quando uma dependência começou a falhar.';

create index if not exists dependency_health_history_generated_at_idx
  on public.dependency_health_history (generated_at desc);

-- ---------------------------------------------------------------------------
-- 4. edge_function_calls — qual função de borda falhou em cada disparo
-- ---------------------------------------------------------------------------
create table if not exists public.edge_function_calls (
  request_id    bigint primary key,
  function_name text not null,
  fired_at      timestamptz not null default now(),
  checked_at    timestamptz,
  status_code   integer,
  outcome       text
);

comment on table public.edge_function_calls is
  'Correlação request_id -> função de borda, gravada por _invoke_edge_function no disparo. Permite ler a resposta do pg_net e saber qual função falhou.';
comment on column public.edge_function_calls.request_id is
  'Identificador devolvido pelo net.http_post.';
comment on column public.edge_function_calls.status_code is
  'Código HTTP devolvido pela função de borda, preenchido quando o verificador lê a resposta.';
comment on column public.edge_function_calls.outcome is
  'Resultado classificado do disparo (ok, http_error, timeout, sem_resposta).';

create index if not exists edge_function_calls_pendentes_idx
  on public.edge_function_calls (function_name, fired_at desc)
  where checked_at is null;

create index if not exists edge_function_calls_funcao_fired_idx
  on public.edge_function_calls (function_name, fired_at desc);

-- ---------------------------------------------------------------------------
-- 5. webhook_events — base da idempotência de toda entrada por webhook
-- ---------------------------------------------------------------------------
create table if not exists public.webhook_events (
  id               uuid primary key default gen_random_uuid(),
  source           text not null,
  idempotency_key  text not null,
  status           text not null default 'processed'
                   check (status in ('processing', 'processed', 'failed')),
  response_payload jsonb,
  error_message    text,
  request_headers  jsonb,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  unique (source, idempotency_key)
);

comment on table public.webhook_events is
  'Cache de idempotência de toda entrada por webhook (Logcomex, rastreio, Portal Único). A segunda entrega com o mesmo par source e idempotency_key esbarra na unicidade e é descartada sem efeito.';
comment on column public.webhook_events.source is
  'Nome curto da fonte que enviou (logcomex, rodonaves, portal_unico).';
comment on column public.webhook_events.idempotency_key is
  'Chave de idempotência da fonte, lida do corpo ou de cabeçalho pelo módulo de idempotência.';
comment on column public.webhook_events.request_headers is
  'Cabeçalhos da requisição, gravados pelo módulo de idempotência. **Nunca** guarda cabeçalho de autenticação (Authorization, x-webhook-signature, x-api-key): quem filtra é o módulo da E225 antes de gravar.';
comment on column public.webhook_events.status is
  'processing, processed ou failed. O módulo da E225 só marca processed depois de aplicar o efeito.';

create index if not exists webhook_events_source_created_idx
  on public.webhook_events (source, created_at desc);

-- ---------------------------------------------------------------------------
-- 6. rate_limit_logs — tabela de apoio de check_rate_limit
-- ---------------------------------------------------------------------------
create table if not exists public.rate_limit_logs (
  id            uuid primary key default gen_random_uuid(),
  ip_address    text not null,
  endpoint      text not null,
  request_count integer not null default 1,
  window_start  timestamptz not null default now(),
  blocked       boolean not null default false,
  user_id       uuid,
  user_agent    text,
  retry_after   timestamptz,
  created_at    timestamptz not null default now()
);

comment on table public.rate_limit_logs is
  'Registro de chamadas por identificador e endpoint, base do limite de taxa de check_rate_limit(). Infraestrutura: só service_role.';
comment on column public.rate_limit_logs.ip_address is
  'Identificador da origem: endereço IP ou outro identificador estável passado por quem chama.';
comment on column public.rate_limit_logs.retry_after is
  'Instante a partir do qual a origem pode tentar de novo, gravado quando a chamada é barrada.';

create index if not exists rate_limit_logs_ident_endpoint_window_idx
  on public.rate_limit_logs (ip_address, endpoint, created_at desc);

create index if not exists rate_limit_logs_created_idx
  on public.rate_limit_logs (created_at);

-- ---------------------------------------------------------------------------
-- 7. cron_watchdog_seen — âncora de primeira observação de cada job do pg_cron
-- ---------------------------------------------------------------------------
create table if not exists public.cron_watchdog_seen (
  jobid      integer primary key,
  jobname    text not null,
  first_seen timestamptz not null default now()
);

comment on table public.cron_watchdog_seen is
  'Primeira vez que cron_watchdog() viu cada job do pg_cron. Sem isso não há como distinguir job recém-agendado de job quebrado sem histórico. Infraestrutura: só service_role.';

-- ---------------------------------------------------------------------------
-- 8. Funções copiadas do molde: mesmo nome, assinatura e corpo.
-- ---------------------------------------------------------------------------

-- 8.1 upsert_cron_heartbeat — a rotina grava o próprio batimento.
create or replace function public.upsert_cron_heartbeat(
  p_job_name text,
  p_status   text,
  p_error    text default null
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if p_job_name is null or btrim(p_job_name) = '' then
    raise exception 'upsert_cron_heartbeat: p_job_name obrigatório'
      using errcode = '22023';
  end if;

  if p_status not in ('success', 'error') then
    raise exception 'upsert_cron_heartbeat: p_status deve ser success ou error, recebido %', p_status
      using errcode = '22023';
  end if;

  insert into public.cron_heartbeats (
    job_name, last_run_at, last_status, last_error,
    run_count, success_count, error_count, updated_at
  ) values (
    p_job_name, now(), p_status, p_error,
    1,
    case when p_status = 'success' then 1 else 0 end,
    case when p_status = 'error'   then 1 else 0 end,
    now()
  )
  on conflict (job_name) do update set
    last_run_at   = now(),
    last_status   = excluded.last_status,
    last_error    = excluded.last_error,
    run_count     = cron_heartbeats.run_count + 1,
    success_count = cron_heartbeats.success_count + excluded.success_count,
    error_count   = cron_heartbeats.error_count + excluded.error_count,
    updated_at    = now();
end;
$$;

comment on function public.upsert_cron_heartbeat(text, text, text) is
  'Grava o batimento da rotina: cria ou atualiza a linha do job e soma a contagem. Chamada só por rotina de borda com service_role.';

revoke all on function public.upsert_cron_heartbeat(text, text, text) from public, anon, authenticated;
grant execute on function public.upsert_cron_heartbeat(text, text, text) to service_role;

-- 8.2 resolve_stale_system_error_alerts — fecha erro que parou de acontecer.
create or replace function public.resolve_stale_system_error_alerts()
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_resolvidos integer;
begin
  with vencidos as (
    update public.system_alerts
       set resolved_at = now()
     where alert_type = 'SYSTEM_ERROR'
       and resolved_at is null
       and coalesce((metadata ->> 'last_seen')::timestamptz, created_at) < now() - interval '24 hours'
    returning 1
  )
  select count(*) into v_resolvidos from vencidos;
  return v_resolvidos;
end;
$$;

comment on function public.resolve_stale_system_error_alerts() is
  'Fecha os alertas SYSTEM_ERROR que não voltaram a acontecer nas últimas 24 horas. Devolve quantos fechou.';

revoke all on function public.resolve_stale_system_error_alerts() from public, anon, authenticated;
grant execute on function public.resolve_stale_system_error_alerts() to service_role;

-- 8.3 _invoke_edge_function — dispara rotina agendada e registra a correlação.
create or replace function public._invoke_edge_function(_name text)
returns bigint
language plpgsql
security definer
set search_path = public, extensions, pg_temp
as $$
declare
  v_req_id bigint;
  v_base   text;
  v_url    text;
  v_chave  text;
begin
  -- D-13: o endereço do projeto vem da configuração, não fica embutido.
  select nullif(btrim(valor), '') into v_base
    from public.configuracao_sistema
   where chave = 'funcoes_borda_urlbase'
   limit 1;

  if v_base is null then
    raise warning 'configuracao_sistema.funcoes_borda_urlbase ausente; funcao de borda % nao chamada', _name;
    return null;
  end if;

  v_url := rtrim(v_base, '/') || '/functions/v1/' || _name;

  select decrypted_secret into v_chave
    from vault.decrypted_secrets
   where name = 'edge_invoke_service_key'
   limit 1;

  if v_chave is null or v_chave = '' then
    raise warning 'edge_invoke_service_key ausente no cofre; funcao de borda % nao chamada', _name;
    return null;
  end if;

  select net.http_post(
    url := v_url,
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer ' || v_chave,
      'x-request-id', gen_random_uuid()::text,
      'x-cron-invocation', 'true'
    ),
    body := jsonb_build_object('cron', true, 'invoked_at', now()),
    timeout_milliseconds := 30000
  ) into v_req_id;

  if v_req_id is not null then
    insert into public.edge_function_calls (request_id, function_name)
    values (v_req_id, _name)
    on conflict (request_id) do nothing;
  end if;

  return v_req_id;
end;
$$;

comment on function public._invoke_edge_function(text) is
  'Chama a função de borda agendada por pg_net e registra request_id -> function_name, para que o verificador saiba qual função falhou.';

revoke all on function public._invoke_edge_function(text) from public, anon, authenticated;
grant execute on function public._invoke_edge_function(text) to service_role;

-- 8.4 check_rate_limit — limite de taxa por identificador e endpoint.
create or replace function public.check_rate_limit(
  _identifier     text,
  _endpoint       text,
  _max_requests   integer default 60,
  _window_seconds integer default 60
)
returns table (allowed boolean, remaining integer, retry_after_seconds integer)
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_contagem   integer;
  v_janela     timestamptz := now() - make_interval(secs => _window_seconds);
  v_mais_velho timestamptz;
begin
  if _identifier is null or btrim(_identifier) = '' then
    raise exception 'check_rate_limit: _identifier obrigatorio'
      using errcode = '22023';
  end if;

  if _endpoint is null or btrim(_endpoint) = '' then
    raise exception 'check_rate_limit: _endpoint obrigatorio'
      using errcode = '22023';
  end if;

  if _max_requests is null or _max_requests < 1 then
    raise exception 'check_rate_limit: _max_requests deve ser pelo menos 1'
      using errcode = '22023';
  end if;

  if _window_seconds is null or _window_seconds < 1 then
    raise exception 'check_rate_limit: _window_seconds deve ser pelo menos 1'
      using errcode = '22023';
  end if;

  select count(*), min(created_at)
    into v_contagem, v_mais_velho
    from public.rate_limit_logs
   where ip_address = _identifier
     and endpoint = _endpoint
     and created_at >= v_janela;

  if v_contagem >= _max_requests then
    insert into public.rate_limit_logs (ip_address, endpoint, request_count, blocked, retry_after)
    values (_identifier, _endpoint, v_contagem, true,
            coalesce(v_mais_velho, now()) + make_interval(secs => _window_seconds));

    return query select false, 0,
      greatest(1, extract(epoch from
        (coalesce(v_mais_velho, now()) + make_interval(secs => _window_seconds) - now()))::integer);
    return;
  end if;

  insert into public.rate_limit_logs (ip_address, endpoint, request_count, blocked)
  values (_identifier, _endpoint, 1, false);

  return query select true, _max_requests - v_contagem - 1, 0;
end;
$$;

comment on function public.check_rate_limit(text, text, integer, integer) is
  'Libera a chamada abaixo do limite e barra acima, contando por identificador e endpoint dentro da janela em segundos.';

revoke all on function public.check_rate_limit(text, text, integer, integer) from public, anon;
grant execute on function public.check_rate_limit(text, text, integer, integer) to authenticated, service_role;