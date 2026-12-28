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
  tenant_id            uuid references public.tenants(id) on delete cascade,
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
-- 8.5 cron_watchdog — a vigia das rotinas agendadas.
--    Corpo igual ao da origem (correções de 13/12/2026 inclusive), com três
--    ajustes de vocabulário: alert_type prefixado por `cron_watchdog.` e
--    `cron_heartbeat.`, severity em maiúsculas e o alerta de entrega travada
--    com o mesmo tipo da origem.
create or replace function public.cron_watchdog()
returns void
language plpgsql
security definer
set search_path = public, cron, extensions, pg_temp
as $$
declare
  v_job              record;
  v_periodo_seg      integer;
  v_sla_seg          integer;
  v_idade_seg        integer;
  v_base             timestamptz;
  v_falhas_janela    integer;
  v_execucoes_janela integer;
  v_janela_seg       integer;
  v_sem_rodar_seg    integer;
  v_min_falhas       integer;
  v_alert_type       text;
  v_hb               record;
  v_dispatch_travados integer;
  v_hb_periodo_seg   integer;
  v_hb_folga_seg     integer;
  v_hb_job_run       timestamptz;
  v_dead_letter_type constant text := 'alert_dispatch_dead_letter';
begin
  perform public.resolve_stale_system_error_alerts();

  -- Ancora os jobs novos; sem isso não há como saber desde quando observamos.
  insert into public.cron_watchdog_seen (jobid, jobname)
  select j.jobid, j.jobname from cron.job j where j.active
  on conflict (jobid) do nothing;

  -- Esquece jobs que deixaram de existir ou de estar ativos.
  delete from public.cron_watchdog_seen s
   where not exists (select 1 from cron.job j where j.jobid = s.jobid and j.active);

  for v_job in
    select j.jobid, j.jobname, j.schedule, s.first_seen, lr.last_run
      from cron.job j
      join public.cron_watchdog_seen s on s.jobid = j.jobid
      left join lateral (
        select max(d.start_time) as last_run
          from cron.job_run_details d
         where d.jobid = j.jobid
      ) lr on true
     where j.active
  loop
    -- Período real pelo campo mais específico do cron (dow > dom > mês).
    v_periodo_seg := case
      when v_job.schedule ~ '^\S+\s+\S+\s+\*\s+\*\s+\*\s*$' then
        case
          when split_part(v_job.schedule, ' ', 2) = '*' then
            case
              when split_part(v_job.schedule, ' ', 1) = '*' then 60
              when split_part(v_job.schedule, ' ', 1) ~ '^\*/[0-9]+$'
                then substring(split_part(v_job.schedule, ' ', 1) from 3)::integer * 60
              else 3600
            end
          when split_part(v_job.schedule, ' ', 2) ~ '^\*/[0-9]+$'
            then substring(split_part(v_job.schedule, ' ', 2) from 3)::integer * 3600
          else 86400
        end
      when split_part(v_job.schedule, ' ', 5) <> '*' then 604800
      when split_part(v_job.schedule, ' ', 6) <> '*' then 2592000
      when split_part(v_job.schedule, ' ', 3) ~ '^\*/[0-9]+$'
        then substring(split_part(v_job.schedule, ' ', 3) from 3)::integer * 86400
      when split_part(v_job.schedule, ' ', 3) <> '*' then 2678400
      else 2592000
    end;

    v_sla_seg := greatest(v_periodo_seg * 3, 600);

    if v_job.last_run is null then
      -- Sem histórico: usa a âncora, com folga de 1 período + 1 h, para não
      -- acusar parada antes do primeiro slot esperado.
      v_base := v_job.first_seen;
      v_idade_seg := extract(epoch from now() - v_base)::integer;
      v_sla_seg := greatest(v_periodo_seg + 3600, 600);
    else
      v_idade_seg := extract(epoch from now() - v_job.last_run)::integer;
    end if;

    v_alert_type := 'cron_watchdog.stalled.' || v_job.jobname;

    if v_idade_seg > v_sla_seg then
      -- Um alerta aberto por job.
      if not exists (
        select 1 from public.system_alerts
         where alert_type = v_alert_type and resolved_at is null
      ) then
        insert into public.system_alerts (alert_type, severity, message, metadata, source)
        values (
          v_alert_type,
          'HIGH',
          format('Rotina %s parada (última execução: %s, sem rodar há %sh, limite: %s min, agenda: %s)',
                 v_job.jobname,
                 coalesce(v_job.last_run::text, 'nunca'),
                 greatest(v_idade_seg, 0) / 3600,
                 v_sla_seg / 60,
                 v_job.schedule),
          jsonb_build_object(
            'job', v_job.jobname,
            'schedule', v_job.schedule,
            'last_run', v_job.last_run,
            'first_seen', v_job.first_seen,
            'period_seconds', v_periodo_seg,
            'sla_minutes', v_sla_seg / 60,
            'age_seconds', v_idade_seg
          ),
          'cron_watchdog'
        );
      else
        update public.system_alerts
           set metadata = jsonb_build_object(
                 'job', v_job.jobname,
                 'schedule', v_job.schedule,
                 'last_run', v_job.last_run,
                 'first_seen', v_job.first_seen,
                 'period_seconds', v_periodo_seg,
                 'sla_minutes', v_sla_seg / 60,
                 'age_seconds', v_idade_seg
               )
         where alert_type = v_alert_type and resolved_at is null;
      end if;
    else
      update public.system_alerts
         set resolved_at = now()
       where alert_type = v_alert_type and resolved_at is null;
    end if;

    -- Janela por tempo (a retenção de cron.job_run_details é de 7 dias).
    v_janela_seg := least(v_periodo_seg * 3, 604800);

    select (count(*) filter (where d.status = 'failed'))::integer,
           (count(*) filter (where d.status <> 'running'))::integer
      into v_falhas_janela, v_execucoes_janela
      from cron.job_run_details d
     where d.jobid = v_job.jobid
       and d.start_time > now() - make_interval(secs => v_janela_seg);

    v_min_falhas := case when v_periodo_seg * 2 > v_janela_seg then 1 else 2 end;

    if v_execucoes_janela > 0
       and v_falhas_janela = v_execucoes_janela
       and v_falhas_janela >= v_min_falhas then
      v_alert_type := 'cron_watchdog.failing.' || v_job.jobname;
      if not exists (
        select 1 from public.system_alerts
         where alert_type = v_alert_type and resolved_at is null
      ) then
        insert into public.system_alerts (alert_type, severity, message, metadata, source)
        values (
          v_alert_type,
          'HIGH',
          format('Rotina %s falhou nas %s execuções dos últimos %s min (agenda: %s)',
                 v_job.jobname, v_falhas_janela, v_janela_seg / 60, v_job.schedule),
          jsonb_build_object(
            'job', v_job.jobname,
            'schedule', v_job.schedule,
            'failures_in_window', v_falhas_janela,
            'runs_in_window', v_execucoes_janela,
            'window_seconds', v_janela_seg,
            'period_seconds', v_periodo_seg
          ),
          'cron_watchdog'
        );
      end if;
    else
      update public.system_alerts
         set resolved_at = now()
       where alert_type = 'cron_watchdog.failing.' || v_job.jobname
         and resolved_at is null;
    end if;

    -- Job ativo que não rodou na sua janela: folga de 1,5 período, piso de 6 h.
    v_alert_type := 'cron_watchdog.sem_execucao.' || v_job.jobname;

    v_sem_rodar_seg := case
      when v_job.last_run is null then 2147483647
      else extract(epoch from now() - v_job.last_run)::integer
    end;

    if v_execucoes_janela = 0
       and v_sem_rodar_seg >= greatest((v_periodo_seg * 3) / 2, 21600) then
      if not exists (
        select 1 from public.system_alerts
         where alert_type = v_alert_type and resolved_at is null
      ) then
        insert into public.system_alerts (alert_type, severity, message, metadata, source)
        values (
          v_alert_type,
          'HIGH',
          format('Rotina %s está ativa (agenda: %s) e %s',
                 v_job.jobname,
                 v_job.schedule,
                 case when v_job.last_run is null
                      then 'nunca registrou execução desde que o vigia observa'
                      else format('não tem execução há %s min: o agendador não a dispara',
                                  v_sem_rodar_seg / 60)
                 end),
          jsonb_build_object(
            'job', v_job.jobname,
            'schedule', v_job.schedule,
            'runs_in_window', 0,
            'window_seconds', v_janela_seg,
            'sem_execucao_seconds', case when v_job.last_run is null then null
                                         else v_sem_rodar_seg end,
            'period_seconds', v_periodo_seg
          ),
          'cron_watchdog'
        );
      end if;
    else
      update public.system_alerts
         set resolved_at = now()
       where alert_type = v_alert_type and resolved_at is null;
    end if;
  end loop;

  -- cron_heartbeats: o lado da função de borda que cron.job_run_details não vê.
  for v_hb in
    select h.job_name, h.last_run_at, h.last_status, h.last_error, h.run_count, lr.last_run
      from public.cron_heartbeats h
      left join lateral (
        select max(d.start_time) as last_run
          from cron.job j
          join cron.job_run_details d on d.jobid = j.jobid
         where j.active
           and (j.jobname = h.job_name or j.command ilike '%' || h.job_name || '%')
      ) lr on true
     where h.run_count > 0
     order by h.job_name
  loop
    v_alert_type := 'cron_heartbeat.error.' || v_hb.job_name;

    if v_hb.last_status = 'error' then
      if not exists (
        select 1 from public.system_alerts
         where alert_type = v_alert_type and resolved_at is null
      ) then
        insert into public.system_alerts (alert_type, severity, message, metadata, source)
        values (
          v_alert_type,
          'HIGH',
          format('Rotina %s falhou na última execução (%s): %s',
                 v_hb.job_name, v_hb.last_run_at,
                 coalesce(v_hb.last_error, 'sem mensagem')),
          jsonb_build_object(
            'job', v_hb.job_name,
            'source', 'cron_heartbeats',
            'last_status', v_hb.last_status,
            'last_run_at', v_hb.last_run_at,
            'last_error', v_hb.last_error,
            'run_count', v_hb.run_count
          ),
          'cron_watchdog'
        );
      end if;
    else
      update public.system_alerts
         set resolved_at = now()
       where alert_type = v_alert_type and resolved_at is null;
    end if;

    -- O job foi disparado pelo agendador depois do último batimento (além da
    -- folga proporcional): a função de borda não executou ou morreu antes de
    -- registrar.
    v_alert_type := 'cron_heartbeat.stale.' || v_hb.job_name;

    select min(case
                 when split_part(j.schedule, ' ', 1) ~ '^\*/[0-9]+$'
                   then substring(split_part(j.schedule, ' ', 1) from 3)::integer * 60
                 when split_part(j.schedule, ' ', 1) <> '*'
                   or split_part(j.schedule, ' ', 2) <> '*' then 3600
                 when split_part(j.schedule, ' ', 3) <> '*'
                   or split_part(j.schedule, ' ', 4) <> '*'
                   or split_part(j.schedule, ' ', 5) <> '*'
                   or split_part(j.schedule, ' ', 6) <> '*' then 86400
                 else 60
               end)
      into v_hb_periodo_seg
      from cron.job j
     where j.active
       and (j.jobname = v_hb.job_name or j.command ilike '%' || v_hb.job_name || '%');

    if v_hb_periodo_seg is null then
      v_hb_folga_seg := 3600;
    else
      v_hb_folga_seg := least(greatest(v_hb_periodo_seg * 2, 3600), 10800);
    end if;

    select max(d.start_time)
      into v_hb_job_run
      from cron.job j
      join cron.job_run_details d on d.jobid = j.jobid
     where j.active
       and (j.jobname = v_hb.job_name or j.command ilike '%' || v_hb.job_name || '%');

    -- Guarda de corrida: o agendador dispara no minuto exato e a função de
    -- borda grava o batimento segundos depois. Janela de 30 min = duas rodadas
    -- do vigia; o defeito real (função que nunca grava) continua sendo pego.
    if v_hb_job_run is not null
       and v_hb_job_run > now() - interval '30 minutes' then
      continue;
    end if;

    if v_hb_job_run is not null
       and v_hb_job_run > v_hb.last_run_at + make_interval(secs => v_hb_folga_seg) then
      if not exists (
        select 1 from public.system_alerts
         where alert_type = v_alert_type and resolved_at is null
      ) then
        insert into public.system_alerts (alert_type, severity, message, metadata, source)
        values (
          v_alert_type,
          'HIGH',
          format('Rotina %s foi disparada em %s mas o batimento parou em %s: a função de borda não executou ou falhou antes de registrar',
                 v_hb.job_name, v_hb_job_run, v_hb.last_run_at),
          jsonb_build_object(
            'job', v_hb.job_name,
            'source', 'cron_heartbeats',
            'last_status', v_hb.last_status,
            'last_heartbeat', v_hb.last_run_at,
            'last_job_run', v_hb_job_run,
            'run_count', v_hb.run_count
          ),
          'cron_watchdog'
        );
      else
        update public.system_alerts
           set metadata = jsonb_build_object(
                 'job', v_hb.job_name,
                 'source', 'cron_heartbeats',
                 'last_status', v_hb.last_status,
                 'last_heartbeat', v_hb.last_run_at,
                 'last_job_run', v_hb_job_run,
                 'run_count', v_hb.run_count
               )
         where alert_type = v_alert_type and resolved_at is null;
      end if;
    else
      update public.system_alerts
         set resolved_at = now()
       where alert_type = v_alert_type and resolved_at is null;
    end if;
  end loop;

  -- Alerta que travou na entrega sem avisar ninguém.
  select count(*)::integer
    into v_dispatch_travados
    from public.system_alerts
   where resolved_at is null
     and alert_type <> v_dead_letter_type
     and dispatch_status in ('failed', 'exhausted')
     and created_at < now() - interval '2 hours';

  if v_dispatch_travados > 0 then
    if not exists (
      select 1 from public.system_alerts
       where alert_type = v_dead_letter_type and resolved_at is null
    ) then
      insert into public.system_alerts (alert_type, severity, message, metadata, source)
      values (
        v_dead_letter_type,
        'HIGH',
        format('%s alertas abertos não foram entregues a nenhum canal (falha de envio há mais de 2 h)',
               v_dispatch_travados),
        jsonb_build_object(
          'pending_alerts', v_dispatch_travados,
          'checked_at', now(),
          'source', 'cron_watchdog'
        ),
        'cron_watchdog'
      );
    else
      update public.system_alerts
         set metadata = jsonb_build_object(
               'pending_alerts', v_dispatch_travados,
               'checked_at', now(),
               'source', 'cron_watchdog'
             )
       where alert_type = v_dead_letter_type and resolved_at is null;
    end if;
  else
    update public.system_alerts
       set resolved_at = now()
     where alert_type = v_dead_letter_type and resolved_at is null;
  end if;
end;
$$;

comment on function public.cron_watchdog() is
  'Vigia das rotinas agendadas: acusa rotina parada, rotina que falha, batimento parado e alerta travado no envio. Chamada a cada 15 minutos pelo agendador (E228).';

revoke all on function public.cron_watchdog() from public, anon, authenticated;
grant execute on function public.cron_watchdog() to service_role;
-- ---------------------------------------------------------------------------
-- 9. Gatilhos de atualização e autoria
-- ---------------------------------------------------------------------------
drop trigger if exists trg_cron_heartbeats_updated_at on public.cron_heartbeats;
create trigger trg_cron_heartbeats_updated_at
  before update of job_name, last_run_at, last_status, last_error,
    run_count, success_count, error_count
  on public.cron_heartbeats
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_system_alerts_updated_at on public.system_alerts;
create trigger trg_system_alerts_updated_at
  before update on public.system_alerts
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_dependency_health_updated_at on public.dependency_health;
create trigger trg_dependency_health_updated_at
  before update on public.dependency_health
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_webhook_events_updated_at on public.webhook_events;
create trigger trg_webhook_events_updated_at
  before update on public.webhook_events
  for each row execute function public.comex_marcar_atualizacao();

-- ---------------------------------------------------------------------------
-- 10. RLS
--     G13 (cron_heartbeats, edge_function_calls, webhook_events) e as tabelas
--     de apoio do limite de taxa e do vigia: RLS ligada, nenhuma política.
--     system_alerts, dependency_health e dependency_health_history: políticas.
-- ---------------------------------------------------------------------------
alter table public.cron_heartbeats           enable row level security;
alter table public.edge_function_calls       enable row level security;
alter table public.webhook_events            enable row level security;
alter table public.rate_limit_logs           enable row level security;
alter table public.cron_watchdog_seen        enable row level security;
alter table public.system_alerts             enable row level security;
alter table public.dependency_health         enable row level security;
alter table public.dependency_health_history enable row level security;

-- system_alerts: o time vê o alerta da sua empresa e o alerta global (sem
-- empresa); só o administrador marca como resolvido, e só da própria empresa.
drop policy if exists alertas_le on public.system_alerts;
create policy alertas_le on public.system_alerts
  for select to authenticated
  using (
    case
      when public.comex_papel_em(array['admin', 'diretor', 'coordinator', 'buyer', 'finance']::public.app_role[])
        then (tenant_id is null or public.tenant_in_my_group(tenant_id))
      else false
    end
  );

drop policy if exists alertas_admin_resolve on public.system_alerts;
create policy alertas_admin_resolve on public.system_alerts
  for update to authenticated
  using (
    public.comex_papel_em(array['admin']::public.app_role[])
    and (tenant_id is null or public.tenant_in_my_group(tenant_id))
  )
  with check (
    public.comex_papel_em(array['admin']::public.app_role[])
    and (tenant_id is null or public.tenant_in_my_group(tenant_id))
  );

-- dependency_health: retrato de infraestrutura, comum às empresas (D-11).
-- Lê o administrador; quem grava é a função de borda, com service_role.
drop policy if exists saude_dependencias_le_admin on public.dependency_health;
create policy saude_dependencias_le_admin on public.dependency_health
  for select to authenticated
  using (public.comex_papel_em(array['admin']::public.app_role[]));

drop policy if exists saude_dependencias_hist_le_admin on public.dependency_health_history;
create policy saude_dependencias_hist_le_admin on public.dependency_health_history
  for select to authenticated
  using (public.comex_papel_em(array['admin']::public.app_role[]));

drop policy if exists saude_dependencias_hist_grava_admin on public.dependency_health_history;
create policy saude_dependencias_hist_grava_admin on public.dependency_health_history
  for insert to authenticated
  with check (public.comex_papel_em(array['admin']::public.app_role[]));

-- ---------------------------------------------------------------------------
-- 11. Privilégios
-- ---------------------------------------------------------------------------
revoke all on public.cron_heartbeats           from anon, authenticated;
revoke all on public.edge_function_calls       from anon, authenticated;
revoke all on public.webhook_events            from anon, authenticated;
revoke all on public.rate_limit_logs           from anon, authenticated;
revoke all on public.cron_watchdog_seen        from anon, authenticated;

revoke all on public.system_alerts             from anon;
revoke all on public.dependency_health         from anon;
revoke all on public.dependency_health_history from anon;

grant all on public.cron_heartbeats           to service_role;
grant all on public.edge_function_calls       to service_role;
grant all on public.webhook_events            to service_role;
grant all on public.rate_limit_logs           to service_role;
grant all on public.cron_watchdog_seen        to service_role;
grant all on public.system_alerts             to service_role;
grant all on public.dependency_health         to service_role;
grant all on public.dependency_health_history to service_role;

grant select, update on public.system_alerts             to authenticated;
grant select         on public.dependency_health         to authenticated;
grant select, insert on public.dependency_health_history to authenticated;

-- ---------------------------------------------------------------------------
-- 12. Prova
-- ---------------------------------------------------------------------------
do $prova$
declare
  v_faltando text;
begin
  -- As oito tabelas existem.
  select string_agg(t, ', ') into v_faltando
    from unnest(array['cron_heartbeats', 'system_alerts', 'dependency_health',
                      'dependency_health_history', 'edge_function_calls',
                      'webhook_events', 'rate_limit_logs', 'cron_watchdog_seen']) t
   where not exists (
     select 1 from pg_class c
       join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public' and c.relname = t and c.relkind = 'r'
   );

  if v_faltando is not null then
    raise exception 'E028: tabelas ausentes: %', v_faltando;
  end if;

  -- RLS ligada nas oito.
  select string_agg(c.relname, ', ') into v_faltando
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and c.relname in ('cron_heartbeats', 'system_alerts', 'dependency_health',
                       'dependency_health_history', 'edge_function_calls',
                       'webhook_events', 'rate_limit_logs', 'cron_watchdog_seen')
     and not c.relrowsecurity;

  if v_faltando is not null then
    raise exception 'E028: RLS desligada em: %', v_faltando;
  end if;

  -- As cinco tabelas de infraestrutura não têm política nenhuma.
  select string_agg(distinct tablename, ', ') into v_faltando
    from pg_policies
   where schemaname = 'public'
     and tablename in ('cron_heartbeats', 'edge_function_calls', 'webhook_events',
                       'rate_limit_logs', 'cron_watchdog_seen');

  if v_faltando is not null then
    raise exception 'E028: G13 tem política, contrariando permissoes.md: %', v_faltando;
  end if;

  -- authenticated não alcança a infraestrutura por privilégio de tabela.
  select string_agg(t, ', ') into v_faltando
    from unnest(array['cron_heartbeats', 'edge_function_calls', 'webhook_events',
                      'rate_limit_logs', 'cron_watchdog_seen']) t
   where has_table_privilege('authenticated', 'public.' || t, 'select')
      or has_table_privilege('authenticated', 'public.' || t, 'insert')
      or has_table_privilege('authenticated', 'public.' || t, 'update')
      or has_table_privilege('authenticated', 'public.' || t, 'delete');

  if v_faltando is not null then
    raise exception 'E028: authenticated tem privilégio em infraestrutura: %', v_faltando;
  end if;

  -- anon não alcança nenhuma das oito.
  select string_agg(t, ', ') into v_faltando
    from unnest(array['cron_heartbeats', 'system_alerts', 'dependency_health',
                      'dependency_health_history', 'edge_function_calls',
                      'webhook_events', 'rate_limit_logs', 'cron_watchdog_seen']) t
   where has_table_privilege('anon', 'public.' || t, 'select');

  if v_faltando is not null then
    raise exception 'E028: anon lê: %', v_faltando;
  end if;

  -- Nenhuma política de system_alerts libera insert livre.
  if exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'system_alerts'
       and cmd = 'INSERT' and with_check = 'true'
  ) then
    raise exception 'E028: política de insert livre em system_alerts';
  end if;

  -- As cinco funções existem.
  select string_agg(f, ', ') into v_faltando
    from unnest(array['upsert_cron_heartbeat(text,text,text)',
                      'resolve_stale_system_error_alerts()',
                      '_invoke_edge_function(text)',
                      'check_rate_limit(text,text,integer,integer)',
                      'cron_watchdog()']) f
   where to_regprocedure('public.' || f) is null;

  if v_faltando is not null then
    raise exception 'E028: funções ausentes: %', v_faltando;
  end if;

  select string_agg(p.proname, ', ') into v_faltando
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public'
     and p.proname in ('upsert_cron_heartbeat', 'resolve_stale_system_error_alerts',
                       '_invoke_edge_function', 'check_rate_limit', 'cron_watchdog')
     and not exists (
       select 1 from unnest(p.proconfig) c where c like 'search_path=%'
     );

  if v_faltando is not null then
    raise exception 'E028: função sem search_path fixo: %', v_faltando;
  end if;

  -- anon não executa nenhuma das cinco.
  select string_agg(f, ', ') into v_faltando
    from unnest(array['public.upsert_cron_heartbeat(text,text,text)',
                      'public.resolve_stale_system_error_alerts()',
                      'public._invoke_edge_function(text)',
                      'public.check_rate_limit(text,text,integer,integer)',
                      'public.cron_watchdog()']) f
   where has_function_privilege('anon', f, 'execute');

  if v_faltando is not null then
    raise exception 'E028: anon executa: %', v_faltando;
  end if;

  -- authenticated não executa as que mexem em infraestrutura de rotina.
  select string_agg(f, ', ') into v_faltando
    from unnest(array['public.upsert_cron_heartbeat(text,text,text)',
                      'public.resolve_stale_system_error_alerts()',
                      'public._invoke_edge_function(text)',
                      'public.cron_watchdog()']) f
   where has_function_privilege('authenticated', f, 'execute');

  if v_faltando is not null then
    raise exception 'E028: authenticated executa função de rotina: %', v_faltando;
  end if;

  -- Esta migração não agenda rotina (isso é a E228). Os dois jobs que existem
  -- vêm do kit de tarefas (20261228174000) e não podem ser tocados aqui.
  if exists (
    select 1 from cron.job
     where jobname not in ('promo-tarefas-varrer-atrasos', 'promo-tarefas-robos')
  ) then
    raise exception 'E028: esta migração não agenda rotina';
  end if;
end;
$prova$;

commit;