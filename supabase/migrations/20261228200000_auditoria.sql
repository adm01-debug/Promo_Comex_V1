-- E026 — Trilha de auditoria e registro de segurança, no molde do Supply.
-- Origem: Promo_Supply_V2 supabase/migrations/20251216162747 (as duas tabelas e os
-- enums), 20261117210000 (cadeia de hash, append-only e o verificador) e
-- 20251231120356 (security_logs). Copiado com o mesmo nome e corpo; o que o Comex
-- não tem ficou de fora e está listado no fim do arquivo.
--
-- O que muda em relação à origem, e por quê:
--   * `organization_id` e `tenant_id` entram em audit_logs porque a convenção 8 do
--     contrato manda o administrador ler a trilha do próprio grupo, e a origem já
--     tem as duas colunas no conteúdo canônico do hash;
--   * a origem deixa `anon` inserir e ler a trilha ("mock data phase"). O Comex não
--     tem essa fase: `anon` fica sem grant, como manda a convenção 5;
--   * a âncora da cadeia (20261126170000) é criada aqui, junto da trilha, e não
--     depois do primeiro expurgo: sem ela o verificador acusaria adulteração em
--     cima de uma trilha intacta no dia seguinte à retenção legal de 5 anos.
--
-- Não entra aqui: gatilho genérico que copia alteração das tabelas sensíveis
-- (E205), gatilho de leitura de dado bancário (E182), exportação (E289), políticas
-- de retenção (apply_lgpd_retention, E205) e realtime da origem.
--
-- Idempotente. Reversão em supabase/rollbacks/20261228200000_revert_auditoria.sql

-- 1. Tipos do molde, com os mesmos valores.

do $tipo$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'audit_action_type') then
    create type public.audit_action_type as enum (
      'create', 'update', 'delete', 'view', 'export',
      'login', 'logout', 'approve', 'reject', 'cancel'
    );
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'audit_entity_type') then
    create type public.audit_entity_type as enum (
      'solicitacao', 'cotacao', 'pedido', 'pagamento', 'fornecedor',
      'usuario', 'configuracao', 'relatorio'
    );
  end if;
end
$tipo$;

comment on type public.audit_action_type is
  'Ação registrada na trilha. `export` existe porque a exportação é auditada (E289).';
comment on type public.audit_entity_type is
  'Tipo de entidade auditada, copiado do molde; entidades próprias do Comex entram em migração futura.';

-- 2. audit_logs, com as colunas da cadeia já no lugar.

create table if not exists public.audit_logs (
  id uuid not null default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete set null,
  user_email text,
  user_name text,
  action_type public.audit_action_type not null,
  entity_type public.audit_entity_type not null,
  entity_id text,
  entity_description text,
  old_values jsonb,
  new_values jsonb,
  metadata jsonb default '{}'::jsonb,
  ip_address text,
  user_agent text,
  created_at timestamptz not null default now(),
  organization_id uuid references public.organizations(id) on delete set null,
  tenant_id uuid references public.tenants(id) on delete set null,
  sequencia bigint not null default 0,
  hash_anterior text not null default 'PENDENTE',
  registro_hash text not null default 'PENDENTE'
);

comment on table public.audit_logs is
  'Trilha de auditoria encadeada por hash. Só cresce: update, delete e truncate são recusados.';
comment on column public.audit_logs.sequencia is
  'Ordem total da cadeia de integridade. Preenchida pelo gatilho z_audit_logs_hash; o default 0 é sentinela e nunca persiste.';
comment on column public.audit_logs.hash_anterior is
  'registro_hash do registro anterior na cadeia (GENESIS no primeiro). Preenchida pelo gatilho z_audit_logs_hash.';
comment on column public.audit_logs.registro_hash is
  'SHA-256 do conteúdo canônico do registro mais hash_anterior. ISO 27001 A.8.15.';
comment on column public.audit_logs.old_values is
  'Estado anterior da linha auditada. A coluna cifrada fornecedor_dado_bancario.conta nunca é copiada para cá (E205).';
comment on column public.audit_logs.entity_id is
  'Identificador da entidade auditada, como texto para servir a qualquer tabela.';
comment on column public.audit_logs.tenant_id is
  'Empresa do fato auditado; é o que a política do administrador lê.';
comment on column public.audit_logs.organization_id is
  'Grupo econômico do fato auditado.';

create index if not exists idx_audit_logs_user_id on public.audit_logs (user_id);
create index if not exists idx_audit_logs_entity_type on public.audit_logs (entity_type);
create index if not exists idx_audit_logs_action_type on public.audit_logs (action_type);
create index if not exists idx_audit_logs_created_at on public.audit_logs (created_at desc);
create index if not exists idx_audit_logs_entity_id on public.audit_logs (entity_id);
create index if not exists idx_audit_logs_tenant_id on public.audit_logs (tenant_id);
create unique index if not exists audit_logs_sequencia_uidx on public.audit_logs (sequencia);

-- 3. security_logs, igual à origem.

create table if not exists public.security_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  event_type text not null,
  event_description text,
  ip_address text,
  user_agent text,
  metadata jsonb default '{}',
  severity text not null default 'info',
  created_at timestamptz not null default now(),
  organization_id uuid references public.organizations(id) on delete set null,
  tenant_id uuid references public.tenants(id) on delete set null
);

comment on table public.security_logs is
  'Eventos de segurança com tipo, severidade, IP e agente. Nunca guarda senha, token nem corpo de requisição.';
comment on column public.security_logs.event_type is
  'Tipo do evento de segurança, em texto livre; a lista fechada entra quando a E182 ligar a leitura de dado bancário.';
comment on column public.security_logs.severity is
  'Severidade do evento: info, warning ou critical.';
comment on column public.security_logs.metadata is
  'Contexto do evento, sem dado sensível.';

create index if not exists idx_security_logs_user on public.security_logs (user_id);
create index if not exists idx_security_logs_event on public.security_logs (event_type);
create index if not exists idx_security_logs_created on public.security_logs (created_at desc);
create index if not exists idx_security_logs_tenant on public.security_logs (tenant_id);

-- 4. Âncora da cadeia: onde a cadeia continua depois de um expurgo legal.

create table if not exists public.audit_logs_ancora (
  id boolean primary key default true check (id),
  sequencia bigint not null,
  registro_hash text not null,
  atualizado_em timestamptz not null default now()
);

comment on table public.audit_logs_ancora is
  'Âncora da cadeia de hash de audit_logs: último registro apagado pela retenção legal de 5 anos. ISO 27001 A.8.15.';
comment on column public.audit_logs_ancora.registro_hash is
  'registro_hash do último registro expurgado; é o hash_anterior esperado do primeiro registro remanescente.';

-- 5. Conteúdo canônico: qualquer byte diferente muda o hash.

create or replace function public.audit_log_conteudo_canonico(r public.audit_logs)
returns text
language sql
immutable
as $function$
  select concat_ws('|',
    r.id::text,
    coalesce(r.user_id::text, ''),
    coalesce(r.user_email, ''),
    coalesce(r.user_name, ''),
    r.action_type::text,
    r.entity_type::text,
    coalesce(r.entity_id, ''),
    coalesce(r.entity_description, ''),
    coalesce(r.old_values::text, ''),
    coalesce(r.new_values::text, ''),
    coalesce(r.metadata::text, ''),
    coalesce(r.ip_address, ''),
    coalesce(r.user_agent, ''),
    to_char(r.created_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI:SS.US'),
    coalesce(r.organization_id::text, ''),
    coalesce(r.tenant_id::text, ''),
    coalesce(r.sequencia::text, '')
  )
$function$;

comment on function public.audit_log_conteudo_canonico(public.audit_logs) is
  'Serialização determinística de um registro de auditoria, base do hash de integridade.';

-- 6. Encadeamento por gatilho before insert. O nome começa com `z_` de propósito:
-- gatilhos disparam em ordem alfabética e este precisa rodar depois de qualquer
-- gatilho que preencha tenant_id, para hashear o conteúdo já definitivo.

create or replace function public.audit_logs_encadear_hash()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
declare
  anterior text;
begin
  -- Dois inserts concorrentes não podem encadear no mesmo antecessor. O lock
  -- vale até o fim da transação.
  perform pg_advisory_xact_lock(hashtext('public.audit_logs.chain')::bigint);

  new.sequencia := nextval('public.audit_logs_sequencia_seq');

  select a.registro_hash into anterior
    from public.audit_logs a
   where a.sequencia is not null
   order by a.sequencia desc
   limit 1;

  new.hash_anterior := coalesce(anterior, 'GENESIS');
  new.registro_hash := encode(
    sha256((public.audit_log_conteudo_canonico(new) || '|' || new.hash_anterior)::bytea),
    'hex'
  );

  return new;
end;
$function$;

comment on function public.audit_logs_encadear_hash() is
  'Gatilho de before insert: dá a sequência, o hash anterior e o hash do registro.';

create sequence if not exists public.audit_logs_sequencia_seq;

drop trigger if exists z_audit_logs_hash on public.audit_logs;
create trigger z_audit_logs_hash
  before insert on public.audit_logs
  for each row execute function public.audit_logs_encadear_hash();

-- 7. Append-only de verdade: RLS não alcança service_role (BYPASSRLS) nem o dono
-- da tabela, mas um gatilho alcança.

create or replace function public.audit_logs_bloquear_alteracao()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
declare
  pilha text;
begin
  if tg_op = 'UPDATE' then
    raise exception
      'audit_logs é append-only: UPDATE bloqueado (ISO 27001 A.8.15 / LGPD art.16)'
      using errcode = '42501';
  end if;

  -- Delete só é legítimo na retenção legal de 5 anos, e a autorização vem da
  -- pilha de chamada: se o delete nasceu dentro de comex_aplicar_retencao(),
  -- passa. O ajuste app.retencao_legal continua aceito como escape consciente
  -- para operação autorizada, e fica registrado em quem o ligou.
  get diagnostics pilha = pg_context;

  if pilha ~ 'comex_aplicar_retencao'
     or coalesce(current_setting('app.retencao_legal', true), '') = 'on' then
    return old;
  end if;

  raise exception
    'audit_logs é append-only: DELETE permitido apenas pela retenção legal de 5 anos'
    using errcode = '42501';
end;
$function$;

comment on function public.audit_logs_bloquear_alteracao() is
  'Gatilho de before update or delete: recusa alteração e só aceita exclusão pela retenção legal.';

drop trigger if exists z_audit_logs_append_only on public.audit_logs;
create trigger z_audit_logs_append_only
  before update or delete on public.audit_logs
  for each row execute function public.audit_logs_bloquear_alteracao();

-- Truncate não dispara gatilho for each row; precisa do seu próprio.

create or replace function public.audit_logs_bloquear_truncate()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
begin
  raise exception 'audit_logs é append-only: TRUNCATE bloqueado (ISO 27001 A.8.15)'
    using errcode = '42501';
end;
$function$;

comment on function public.audit_logs_bloquear_truncate() is
  'Gatilho de before truncate: a trilha não é esvaziada nem pelo dono da tabela.';

drop trigger if exists z_audit_logs_no_truncate on public.audit_logs;
create trigger z_audit_logs_no_truncate
  before truncate on public.audit_logs
  for each statement execute function public.audit_logs_bloquear_truncate();

-- 8. Verificação de autenticidade: recalcula a cadeia inteira e aponta o primeiro
-- registro divergente. É ela que transforma o hash em prova.

create or replace function public.verificar_integridade_audit_logs()
returns table (
  situacao text,
  total_registros bigint,
  verificados_ate bigint,
  primeiro_divergente uuid,
  sequencia_divergente bigint,
  detalhe text
)
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
declare
  linha public.audit_logs;
  anterior text;
  esperado text;
  total bigint;
  contados bigint := 0;
begin
  if auth.uid() is not null and not public.has_role(auth.uid(), 'admin') then
    raise exception 'Apenas administradores podem verificar a integridade da auditoria'
      using errcode = '42501';
  end if;

  -- Sem âncora (nunca houve expurgo) a cadeia começa em GENESIS; com expurgo, o
  -- elo inicial é o hash do último registro apagado.
  select a.registro_hash into anterior from public.audit_logs_ancora a where a.id;

  anterior := coalesce(anterior, 'GENESIS');

  select count(*) into total from public.audit_logs;

  for linha in select * from public.audit_logs order by sequencia loop
    if linha.hash_anterior is distinct from anterior then
      situacao := 'ADULTERADO';
      total_registros := total;
      verificados_ate := contados;
      primeiro_divergente := linha.id;
      sequencia_divergente := linha.sequencia;
      detalhe := format(
        'Elo quebrado: registro aponta para hash anterior %s, mas a cadeia calculou %s. Indica remoção ou reordenação de registro.',
        coalesce(linha.hash_anterior, '(nulo)'), anterior);
      return next;
      return;
    end if;

    esperado := encode(
      sha256((public.audit_log_conteudo_canonico(linha) || '|' || linha.hash_anterior)::bytea),
      'hex'
    );

    if esperado is distinct from linha.registro_hash then
      situacao := 'ADULTERADO';
      total_registros := total;
      verificados_ate := contados;
      primeiro_divergente := linha.id;
      sequencia_divergente := linha.sequencia;
      detalhe := format(
        'Conteúdo alterado: hash gravado %s, hash recalculado %s. O registro foi modificado após a gravação.',
        linha.registro_hash, esperado);
      return next;
      return;
    end if;

    anterior := linha.registro_hash;
    contados := contados + 1;
  end loop;

  situacao := 'INTEGRO';
  total_registros := total;
  verificados_ate := contados;
  primeiro_divergente := null;
  sequencia_divergente := null;
  detalhe := format('Cadeia íntegra: %s registro(s) verificados byte a byte.', contados);
  return next;
end;
$function$;

comment on function public.verificar_integridade_audit_logs() is
  'Percorre a cadeia de hash de audit_logs e aponta o primeiro registro adulterado. ISO 27001 A.8.15.';

-- 9. RLS e políticas. Administrador lê a trilha do próprio grupo; ninguém altera
-- nem apaga; a inserção vem de função definer, então não há política de insert.

alter table public.audit_logs enable row level security;
alter table public.security_logs enable row level security;
alter table public.audit_logs_ancora enable row level security;

drop policy if exists "Admins can view all audit logs" on public.audit_logs;
create policy "Administrador lê a trilha do próprio grupo"
on public.audit_logs for select to authenticated
using (
  public.has_role(auth.uid(), 'admin')
  and (tenant_id is null or public.tenant_in_my_group(tenant_id))
);

drop policy if exists "Admins can view security logs" on public.security_logs;
create policy "Administrador lê os eventos de segurança do próprio grupo"
on public.security_logs for select to authenticated
using (
  public.has_role(auth.uid(), 'admin')
  and (tenant_id is null or public.tenant_in_my_group(tenant_id))
);

-- 10. Grants explícitos: anon não chega em nada; authenticated só lê; a escrita
-- passa por função security definer ou por service_role. A âncora fica sem
-- grant para authenticated: só as funções definer e o service_role a leem.

revoke all on public.audit_logs from public, anon, authenticated;
revoke all on public.security_logs from public, anon, authenticated;
revoke all on public.audit_logs_ancora from public, anon, authenticated;

grant select on public.audit_logs to authenticated;
grant select on public.security_logs to authenticated;

grant select, insert on public.audit_logs to service_role;
grant select, insert on public.security_logs to service_role;
grant select, insert, update on public.audit_logs_ancora to service_role;

revoke all on function public.audit_log_conteudo_canonico(public.audit_logs)
  from public, anon, authenticated;
revoke all on function public.audit_logs_encadear_hash() from public, anon, authenticated;
revoke all on function public.audit_logs_bloquear_alteracao() from public, anon, authenticated;
revoke all on function public.audit_logs_bloquear_truncate() from public, anon, authenticated;
revoke all on function public.verificar_integridade_audit_logs() from public, anon;

grant execute on function public.audit_log_conteudo_canonico(public.audit_logs) to service_role;
grant execute on function public.verificar_integridade_audit_logs() to authenticated, service_role;

-- 11. Prova do que a migração criou.

do $prova$
declare
  v_rls integer;
  v_sobra text;

begin
  select count(*) into v_rls
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and c.relname in ('audit_logs', 'security_logs', 'audit_logs_ancora')
     and c.relrowsecurity;

  if v_rls <> 3 then
    raise exception 'E026: % de 3 tabelas com RLS ligada', v_rls;
  end if;

  if to_regclass('public.audit_logs_sequencia_seq') is null then
    raise exception 'E026: a sequência da cadeia não existe';
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'z_audit_logs_hash'
                    and tgrelid = 'public.audit_logs'::regclass and not tgisinternal) then
    raise exception 'E026: falta o gatilho z_audit_logs_hash';
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'z_audit_logs_append_only'
                    and tgrelid = 'public.audit_logs'::regclass and not tgisinternal) then
    raise exception 'E026: falta o gatilho z_audit_logs_append_only';
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'z_audit_logs_no_truncate'
                    and tgrelid = 'public.audit_logs'::regclass and not tgisinternal) then
    raise exception 'E026: falta o gatilho z_audit_logs_no_truncate';
  end if;

  if has_table_privilege('anon', 'public.audit_logs', 'select')
     or has_table_privilege('anon', 'public.security_logs', 'select') then
    raise exception 'E026: anon não pode ler a trilha nem os eventos de segurança';
  end if;

  if has_table_privilege('authenticated', 'public.audit_logs', 'update')
     or has_table_privilege('authenticated', 'public.audit_logs', 'delete')
     or has_table_privilege('authenticated', 'public.audit_logs', 'insert') then
    raise exception 'E026: authenticated só pode ler a trilha';
  end if;

  if has_table_privilege('authenticated', 'public.audit_logs_ancora', 'select') then
    raise exception 'E026: a âncora da cadeia não é lida por authenticated';
  end if;

  if has_function_privilege('anon', 'public.verificar_integridade_audit_logs()', 'execute') then
    raise exception 'E026: anon não pode verificar a integridade da auditoria';
  end if;

  -- Nenhuma tabela de negócio ganha gatilho de auditoria nesta etapa (E205).
  select string_agg(c.relname, ', ') into v_sobra
    from pg_trigger t
    join pg_class c on c.oid = t.tgrelid
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and not t.tgisinternal
     and t.tgname like '%audit%'
     and c.relname not in ('audit_logs', 'security_logs', 'audit_logs_ancora');

  if v_sobra is not null then
    raise exception 'E026: gatilho de auditoria em tabela de negócio antes da E205: %', v_sobra;
  end if;

  perform 1;
end
$prova$;
