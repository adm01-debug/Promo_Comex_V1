-- E018 — Base multiempresa no molde do Supply.
-- Causa: nenhuma tabela existe; toda tabela de negócio nasce com tenant_id apontando para tenants.
-- O que muda: cria app_role, organizations, tenants, user_tenants, user_organizations,
-- current_tenant_id(), fill_tenant_id_from_profile() e user_belongs_to_tenant().
-- Divergências do molde (registradas na PR):
--   * regime_tributario nasce text + check, não enum: o nome colide com a tabela do contrato (E055).
--   * tenants.default_currency nasce char(3) sem FK para currencies: a tabela não existe aqui (E023).
--   * tenants.organization_id entra já nesta migração (o molde o acrescentou depois).
-- RLS ligada e sem política nas quatro: fechadas para authenticated até a E019.
-- Idempotente. Reversão em supabase/rollbacks/20261228215900_revert_multiempresa.sql

-- 1. Enum de papel
do $tipo$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'app_role') then
    create type public.app_role as enum
      ('admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente');
  end if;
end
$tipo$;

do $status$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tenant_status') then
    create type public.tenant_status as enum ('active', 'suspended', 'trial', 'churned');
  end if;
end
$status$;

-- 2. organizations — grupo econômico
create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique not null,
  logo_url text,
  settings jsonb default '{}'::jsonb,
  cnpj_matriz text,
  razao_social text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

comment on table public.organizations is 'Grupo econômico: reúne as empresas (CNPJs) que compartilham usuários e cadastros.';
comment on column public.organizations.id is 'Identificador do grupo.';
comment on column public.organizations.name is 'Nome do grupo, mostrado na interface.';
comment on column public.organizations.slug is 'Apelido curto e único do grupo, usado em endereço e integração.';
comment on column public.organizations.logo_url is 'Endereço da imagem do logotipo do grupo.';
comment on column public.organizations.settings is 'Configurações gerais do grupo, em JSON.';
comment on column public.organizations.cnpj_matriz is 'CNPJ da empresa matriz do grupo.';
comment on column public.organizations.razao_social is 'Razão social da empresa matriz.';
comment on column public.organizations.created_at is 'Momento em que o grupo foi criado.';
comment on column public.organizations.updated_at is 'Momento da última alteração do grupo.';

-- 3. tenants — empresa (um CNPJ); fronteira de isolamento das tabelas de negócio
create table if not exists public.tenants (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  cnpj text,
  status public.tenant_status not null default 'trial',
  plan text not null default 'starter',
  settings jsonb not null default '{}'::jsonb,
  organization_id uuid references public.organizations(id) on delete set null,
  regime_tributario text,
  inscricao_estadual text,
  inscricao_municipal text,
  razao_social text,
  nome_fantasia text,
  uf text,
  endereco_fiscal jsonb default '{}'::jsonb,
  cor_identificacao text default '#6366f1',
  empresa_codigo text,
  default_currency char(3) not null default 'BRL',
  default_locale text not null default 'pt-BR',
  xbz_last_sync_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint tenants_regime_tributario_check check (
    regime_tributario is null
    or regime_tributario in ('simples_nacional', 'lucro_presumido', 'lucro_real', 'mei')
  )
);

comment on table public.tenants is 'Empresa do grupo (um CNPJ). É a fronteira de isolamento de todas as tabelas de negócio.';
comment on column public.tenants.id is 'Identificador da empresa; é o tenant_id das tabelas de negócio.';
comment on column public.tenants.slug is 'Apelido curto e único da empresa, usado em endereço e integração.';
comment on column public.tenants.name is 'Nome da empresa, mostrado na interface.';
comment on column public.tenants.cnpj is 'CNPJ da empresa, 14 dígitos.';
comment on column public.tenants.status is 'Situação da empresa: ativa, suspensa, em teste ou encerrada.';
comment on column public.tenants.plan is 'Plano contratado pela empresa.';
comment on column public.tenants.settings is 'Configurações gerais da empresa, em JSON.';
comment on column public.tenants.organization_id is 'Grupo econômico ao qual a empresa pertence.';
comment on column public.tenants.regime_tributario is 'Regime tributário: simples_nacional, lucro_presumido, lucro_real ou mei.';
comment on column public.tenants.inscricao_estadual is 'Inscrição estadual da empresa.';
comment on column public.tenants.inscricao_municipal is 'Inscrição municipal da empresa.';
comment on column public.tenants.razao_social is 'Razão social, como consta no CNPJ.';
comment on column public.tenants.nome_fantasia is 'Nome fantasia da empresa.';
comment on column public.tenants.uf is 'Unidade da federação da sede.';
comment on column public.tenants.endereco_fiscal is 'Endereço fiscal completo, em JSON.';
comment on column public.tenants.cor_identificacao is 'Cor usada para identificar a empresa na interface.';
comment on column public.tenants.empresa_codigo is 'Código da empresa nos sistemas internos do ecossistema.';
comment on column public.tenants.default_currency is 'Moeda padrão da empresa, em três letras.';
comment on column public.tenants.default_locale is 'Idioma padrão da interface da empresa.';
comment on column public.tenants.xbz_last_sync_at is 'Momento da última sincronização com o catálogo XBZ.';
comment on column public.tenants.created_at is 'Momento em que a empresa foi criada.';
comment on column public.tenants.updated_at is 'Momento da última alteração da empresa.';

create index if not exists idx_tenants_organization_id on public.tenants (organization_id);
create index if not exists idx_tenants_regime on public.tenants (regime_tributario);

-- 4. user_tenants — quais empresas cada usuário acessa
create table if not exists public.user_tenants (
  user_id uuid not null references auth.users(id) on delete cascade,
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  role public.app_role not null default 'viewer',
  is_default boolean not null default false,
  joined_at timestamptz not null default now(),
  primary key (user_id, tenant_id)
);

comment on table public.user_tenants is 'Quais empresas cada usuário acessa, com o papel dele e a empresa padrão.';
comment on column public.user_tenants.user_id is 'Usuário do login.';
comment on column public.user_tenants.tenant_id is 'Empresa à qual o usuário tem acesso.';
comment on column public.user_tenants.role is 'Papel do usuário nesta empresa.';
comment on column public.user_tenants.is_default is 'Marca a empresa que abre por padrão para o usuário.';
comment on column public.user_tenants.joined_at is 'Momento em que o acesso foi dado.';

create index if not exists idx_user_tenants_tenant on public.user_tenants (tenant_id);

-- 5. user_organizations — vínculo do usuário com o grupo
create table if not exists public.user_organizations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  role text default 'member',
  is_default boolean default false,
  created_at timestamptz default now(),
  unique (user_id, organization_id)
);

comment on table public.user_organizations is 'Vínculo do usuário com o grupo econômico.';
comment on column public.user_organizations.id is 'Identificador do vínculo.';
comment on column public.user_organizations.user_id is 'Usuário do login.';
comment on column public.user_organizations.organization_id is 'Grupo econômico ao qual o usuário tem acesso.';
comment on column public.user_organizations.role is 'Papel do usuário no grupo.';
comment on column public.user_organizations.is_default is 'Marca o grupo que abre por padrão para o usuário.';
comment on column public.user_organizations.created_at is 'Momento em que o vínculo foi criado.';

create index if not exists idx_user_organizations_organization on public.user_organizations (organization_id);

-- 6. Funções do molde
create or replace function public.current_tenant_id()
returns uuid
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select ut.tenant_id
    from public.user_tenants ut
   where ut.user_id = auth.uid()
     and ut.tenant_id = nullif(auth.jwt() ->> 'tenant_id', '')::uuid
  limit 1;
$$;

comment on function public.current_tenant_id() is
  'Empresa selecionada pelo token do usuário (ou o vínculo padrão). Usada nas políticas.';

create or replace function public.fill_tenant_id_from_profile()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_uid uuid := auth.uid();
  v_tenant uuid;
begin
  if v_uid is null then
    return new;
  end if;

  if new.tenant_id is not null
     and exists (select 1 from public.tenants t where t.id = new.tenant_id)
     and not exists (select 1 from public.tenants t where t.organization_id = new.tenant_id) then
    return new;
  end if;

  select ut.tenant_id into v_tenant
    from public.user_tenants ut
   where ut.user_id = v_uid and ut.is_default
   order by ut.joined_at
   limit 1;

  if v_tenant is null then
    select p.tenant_id into v_tenant
      from public.profiles p
     where p.user_id = v_uid or p.id = v_uid
     order by (p.user_id = v_uid) desc nulls last
     limit 1;
  end if;

  if v_tenant is not null then
    new.tenant_id := v_tenant;
  end if;

  return new;
end;
$$;

comment on function public.fill_tenant_id_from_profile() is
  'Gatilho antes de inserir: troca o tenant_id recebido pelo padrão do usuário logado.';

create or replace function public.user_belongs_to_tenant(_user_id uuid, _tenant_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select case
    when _user_id is distinct from auth.uid()
     and coalesce(nullif(current_setting('role', true), ''), 'none')
         not in ('none', 'postgres', 'service_role', 'supabase_admin')
      then false
    else exists (
      select 1 from public.user_tenants
      where user_id = _user_id and tenant_id = _tenant_id
    )
  end;
$$;

comment on function public.user_belongs_to_tenant(uuid, uuid) is
  'Diz se o usuário tem acesso à empresa; só responde sobre o próprio usuário para quem não é serviço.';

-- 7. RLS e permissões: fechadas para authenticated até a E019 (que traz as políticas)
alter table public.organizations enable row level security;
alter table public.tenants enable row level security;
alter table public.user_tenants enable row level security;
alter table public.user_organizations enable row level security;

revoke all on public.organizations, public.tenants, public.user_tenants, public.user_organizations
  from public, anon, authenticated;
grant select on public.organizations, public.tenants, public.user_tenants, public.user_organizations
  to authenticated;
grant all on public.organizations, public.tenants, public.user_tenants, public.user_organizations
  to service_role;

revoke all on function public.current_tenant_id() from public, anon;
grant execute on function public.current_tenant_id() to authenticated, service_role;

revoke all on function public.user_belongs_to_tenant(uuid, uuid) from public, anon;
grant execute on function public.user_belongs_to_tenant(uuid, uuid) to authenticated, service_role;

-- fill_tenant_id_from_profile() é chamada pelo gatilho: ninguém a executa direto.
revoke all on function public.fill_tenant_id_from_profile() from public, anon, authenticated;
grant execute on function public.fill_tenant_id_from_profile() to service_role;

-- 8. Prova
do $prova$
declare
  v_tab int;
  v_rls int;
  v_func int;
  v_enum int;
begin
  select count(*) into v_tab from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r'
     and c.relname in ('organizations', 'tenants', 'user_tenants', 'user_organizations');
  if v_tab <> 4 then
    raise exception 'E018: esperava 4 tabelas, achei %', v_tab;
  end if;

  select count(*) into v_rls from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
     and c.relname in ('organizations', 'tenants', 'user_tenants', 'user_organizations');
  if v_rls <> 4 then
    raise exception 'E018: esperava RLS ligada nas 4 tabelas, achei %', v_rls;
  end if;

  select count(*) into v_func from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public'
     and p.proname in ('current_tenant_id', 'fill_tenant_id_from_profile', 'user_belongs_to_tenant');
  if v_func <> 3 then
    raise exception 'E018: esperava 3 funcoes, achei %', v_func;
  end if;

  select count(*) into v_enum from pg_enum e join pg_type t on t.oid = e.enumtypid
    join pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname = 'app_role';
  if v_enum <> 7 then
    raise exception 'E018: app_role deveria ter 7 valores, tem %', v_enum;
  end if;

  if has_table_privilege('anon', 'public.tenants', 'select') then
    raise exception 'E018: anon nao pode ler public.tenants';
  end if;

  if has_function_privilege('anon', 'public.current_tenant_id()', 'execute') then
    raise exception 'E018: anon nao pode executar public.current_tenant_id()';
  end if;
end
$prova$;