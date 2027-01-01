-- E019 — Perfis e papéis no molde do Supply.
-- Causa: sem profiles/user_roles não há como saber quem é o usuário nem o papel dele;
-- sem get_user_grupo_id()/tenant_in_my_group() não há como escrever as políticas da E018.
-- O que muda: cria profiles, user_roles, permissions, role_permissions, o gatilho de
-- cadastro (handle_new_user), seis funções, e as políticas das oito tabelas base.
-- Função extra copiada da origem, fora da lista do contrato: perfil_no_meu_grupo(uuid, uuid),
-- usada pelas políticas de admin de profiles e user_roles (20261207340000 do molde).
-- RLS: oito tabelas ligadas; permissões = só o que alguma política cobre.
-- Idempotente. Reversão em supabase/rollbacks/20261228171000_revert_perfis_papeis.sql

-- 1. Tipo app_role, garantido sem recriar
do $tipo$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'app_role') then
    create type public.app_role as enum
      ('admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente');
  end if;
end
$tipo$;

-- 2. profiles
create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  full_name text,
  email text,
  avatar_url text,
  department text,
  phone text,
  current_organization_id uuid references public.organizations(id),
  tenant_id uuid references public.tenants(id),
  empresa_default_id uuid references public.tenants(id) on delete set null,
  preferred_locale text not null default 'pt-BR',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is 'Perfil do usuário: nome, contato e o grupo e a empresa em que ele está.';
comment on column public.profiles.id is 'Identificador do perfil.';
comment on column public.profiles.user_id is 'Usuário do login; um perfil por usuário.';
comment on column public.profiles.full_name is 'Nome completo mostrado na interface.';
comment on column public.profiles.email is 'E-mail de contato do usuário.';
comment on column public.profiles.avatar_url is 'Endereço da foto do usuário.';
comment on column public.profiles.department is 'Departamento ou área do usuário.';
comment on column public.profiles.phone is 'Telefone do usuário.';
comment on column public.profiles.current_organization_id is 'Grupo econômico em que o usuário está trabalhando agora.';
comment on column public.profiles.tenant_id is 'Empresa do usuário; usado quando ele não escolheu outra.';
comment on column public.profiles.empresa_default_id is 'Empresa que abre por padrão para o usuário.';
comment on column public.profiles.preferred_locale is 'Idioma preferido da interface.';
comment on column public.profiles.created_at is 'Momento em que o perfil foi criado.';
comment on column public.profiles.updated_at is 'Momento da última alteração do perfil.';

create index if not exists idx_profiles_tenant on public.profiles (tenant_id);
create index if not exists idx_profiles_organization on public.profiles (current_organization_id);

-- 3. user_roles
create table if not exists public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null,
  created_at timestamptz not null default now(),
  unique (user_id, role)
);

comment on table public.user_roles is 'Papéis do usuário no sistema (um usuário pode acumular papéis).';
comment on column public.user_roles.id is 'Identificador do papel dado ao usuário.';
comment on column public.user_roles.user_id is 'Usuário que recebeu o papel.';
comment on column public.user_roles.role is 'Papel concedido.';
comment on column public.user_roles.created_at is 'Momento em que o papel foi concedido.';

create index if not exists idx_user_roles_user on public.user_roles (user_id);

-- 4. permissions e role_permissions
create table if not exists public.permissions (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  module text not null,
  action text not null,
  created_at timestamptz not null default now(),
  unique (module, action)
);

comment on table public.permissions is 'Catálogo de permissões, por módulo e ação.';
comment on column public.permissions.id is 'Identificador da permissão.';
comment on column public.permissions.name is 'Nome único da permissão.';
comment on column public.permissions.description is 'Explicação do que a permissão libera.';
comment on column public.permissions.module is 'Módulo do sistema a que a permissão pertence.';
comment on column public.permissions.action is 'Ação liberada dentro do módulo.';
comment on column public.permissions.created_at is 'Momento em que a permissão foi criada.';

create table if not exists public.role_permissions (
  id uuid primary key default gen_random_uuid(),
  role public.app_role not null,
  permission_id uuid not null references public.permissions(id) on delete cascade,
  created_at timestamptz not null default now(),
  created_by uuid references auth.users(id),
  unique (role, permission_id)
);

comment on table public.role_permissions is 'Quais permissões cada papel tem.';
comment on column public.role_permissions.id is 'Identificador do vínculo entre papel e permissão.';
comment on column public.role_permissions.role is 'Papel que recebe a permissão.';
comment on column public.role_permissions.permission_id is 'Permissão concedida ao papel.';
comment on column public.role_permissions.created_at is 'Momento em que o vínculo foi criado.';
comment on column public.role_permissions.created_by is 'Quem concedeu a permissão.';

create index if not exists idx_role_permissions_role on public.role_permissions (role);

-- 5. Funções do molde
create or replace function public.get_user_grupo_id()
returns uuid
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select current_organization_id from public.profiles where user_id = auth.uid() limit 1;
$$;

comment on function public.get_user_grupo_id() is 'Grupo econômico em que o usuário está trabalhando agora.';

create or replace function public.tenant_in_my_group(_tenant_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.tenants t
     where t.id = _tenant_id
       and t.organization_id = public.get_user_grupo_id()
  );
$$;

comment on function public.tenant_in_my_group(uuid) is 'Diz se a empresa pertence ao grupo do usuário logado.';

create or replace function public.get_my_organization()
returns uuid
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select current_organization_id from public.profiles where user_id = auth.uid();
$$;

comment on function public.get_my_organization() is 'Grupo do usuário logado (mesmo valor de get_user_grupo_id()).';

create or replace function public.has_role(_user_id uuid, _role public.app_role)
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
      select 1 from public.user_roles
      where user_id = _user_id and role = _role
    )
  end;
$$;

comment on function public.has_role(uuid, public.app_role) is
  'Diz se o usuário tem o papel; só responde sobre o próprio usuário para quem não é serviço.';

create or replace function public.get_user_role(_user_id uuid)
returns public.app_role
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select role from public.user_roles where user_id = _user_id limit 1;
$$;

comment on function public.get_user_role(uuid) is 'Primeiro papel do usuário.';

create or replace function public.get_my_permissions()
returns table(module text, action text)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select p.module, p.action
    from public.user_roles ur
    join public.role_permissions rp on rp.role = ur.role
    join public.permissions p on p.id = rp.permission_id
   where ur.user_id = auth.uid();
$$;

comment on function public.get_my_permissions() is 'Permissões (módulo e ação) do usuário logado.';

create or replace function public.perfil_no_meu_grupo(_tenant_id uuid, _org_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select public.tenant_in_my_group(_tenant_id)
      or (_org_id is not null and _org_id = public.get_user_grupo_id())
      or (_tenant_id is null and _org_id is null);
$$;

comment on function public.perfil_no_meu_grupo(uuid, uuid) is
  'Diz se o perfil está no grupo do usuário logado; perfil sem grupo (cadastro novo) conta como sim.';

-- 6. Gatilho de cadastro
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.profiles (user_id, full_name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.email),
    new.email
  )
  on conflict (user_id) do nothing;

  -- Nenhum papel e concedido aqui: o papel vem do convite do administrador
  -- (funcao de borda `admin-usuarios`, E291). Ordem da migration
  -- 20261231100500_sem_papel_automatico da main (achado da E031).

  return new;
end;
$$;

comment on function public.handle_new_user() is
  'Cria o perfil quando nasce um usuario. O papel e do convite do administrador (E291).';

create or replace function public.update_updated_at_column()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

comment on function public.update_updated_at_column() is 'Gatilho: atualiza a coluna updated_at a cada alteração.';

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.update_updated_at_column();

drop trigger if exists trg_tenants_updated_at on public.tenants;
create trigger trg_tenants_updated_at
  before update on public.tenants
  for each row execute function public.update_updated_at_column();

drop trigger if exists trg_organizations_updated_at on public.organizations;
create trigger trg_organizations_updated_at
  before update on public.organizations
  for each row execute function public.update_updated_at_column();

-- 7. RLS nas oito tabelas (as quatro da E018 já estavam ligadas)
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.permissions enable row level security;
alter table public.role_permissions enable row level security;
alter table public.organizations enable row level security;
alter table public.tenants enable row level security;
alter table public.user_tenants enable row level security;
alter table public.user_organizations enable row level security;

-- 8. Políticas, com os mesmos nomes e expressões da origem
drop policy if exists "Users can view their own profile" on public.profiles;
create policy "Users can view their own profile"
  on public.profiles for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can update their own profile" on public.profiles;
create policy "Users can update their own profile"
  on public.profiles for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can insert their own profile" on public.profiles;
create policy "Users can insert their own profile"
  on public.profiles for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Admins can view all profiles" on public.profiles;
create policy "Admins can view all profiles"
  on public.profiles for select to authenticated
  using (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    and public.perfil_no_meu_grupo(tenant_id, current_organization_id)
  );

drop policy if exists "Admins can manage all profiles" on public.profiles;
create policy "Admins can manage all profiles"
  on public.profiles for all to authenticated
  using (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    and public.perfil_no_meu_grupo(tenant_id, current_organization_id)
  )
  with check (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    and public.perfil_no_meu_grupo(tenant_id, current_organization_id)
  );

drop policy if exists "Users can view their own roles" on public.user_roles;
create policy "Users can view their own roles"
  on public.user_roles for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Admins can manage all roles" on public.user_roles;
create policy "Admins can manage all roles"
  on public.user_roles for all to authenticated
  using (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    and exists (
      select 1 from public.profiles p
       where p.user_id = user_roles.user_id
         and public.perfil_no_meu_grupo(p.tenant_id, p.current_organization_id)
    )
  )
  with check (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    and exists (
      select 1 from public.profiles p
       where p.user_id = user_roles.user_id
         and public.perfil_no_meu_grupo(p.tenant_id, p.current_organization_id)
    )
  );

drop policy if exists "Admins can view permissions" on public.permissions;
create policy "Admins can view permissions"
  on public.permissions for select to authenticated
  using (public.has_role(auth.uid(), 'admin'::public.app_role));

drop policy if exists "Admins can view role permissions" on public.role_permissions;
create policy "Admins can view role permissions"
  on public.role_permissions for select to authenticated
  using (public.has_role(auth.uid(), 'admin'::public.app_role));

drop policy if exists "Users can see their organizations" on public.organizations;
create policy "Users can see their organizations"
  on public.organizations for select to authenticated
  using (
    id = public.get_user_grupo_id()
    or id in (select uo.organization_id from public.user_organizations uo where uo.user_id = auth.uid())
  );

drop policy if exists "tenants visible to members" on public.tenants;
create policy "tenants visible to members"
  on public.tenants for select to authenticated
  using (public.user_belongs_to_tenant(auth.uid(), id));

drop policy if exists "user_tenants own rows" on public.user_tenants;
create policy "user_tenants own rows"
  on public.user_tenants for select to authenticated
  using (user_id = auth.uid());

drop policy if exists "Users can toggle their own default tenant" on public.user_tenants;
create policy "Users can toggle their own default tenant"
  on public.user_tenants for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists user_tenants_sem_insert_cliente on public.user_tenants;
create policy user_tenants_sem_insert_cliente
  on public.user_tenants for insert to anon, authenticated
  with check (false);

drop policy if exists user_tenants_sem_delete_cliente on public.user_tenants;
create policy user_tenants_sem_delete_cliente
  on public.user_tenants for delete to anon, authenticated
  using (false);

drop policy if exists "Users can see their own memberships" on public.user_organizations;
create policy "Users can see their own memberships"
  on public.user_organizations for select to authenticated
  using (user_id = auth.uid());

-- 9. Permissões da tabela: só o que alguma política cobre
revoke all on public.organizations, public.tenants, public.user_tenants, public.user_organizations,
               public.profiles, public.user_roles, public.permissions, public.role_permissions
  from public, anon, authenticated;

grant select on public.organizations to authenticated;
grant select on public.tenants to authenticated;
grant select, update on public.user_tenants to authenticated;
grant select on public.user_organizations to authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.user_roles to authenticated;
grant select on public.permissions to authenticated;
grant select on public.role_permissions to authenticated;

grant all on public.organizations, public.tenants, public.user_tenants, public.user_organizations,
              public.profiles, public.user_roles, public.permissions, public.role_permissions
  to service_role;

-- 10. Permissões das funções
revoke all on function public.get_user_grupo_id() from public, anon;
grant execute on function public.get_user_grupo_id() to authenticated, service_role;

revoke all on function public.get_my_organization() from public, anon;
grant execute on function public.get_my_organization() to authenticated, service_role;

revoke all on function public.tenant_in_my_group(uuid) from public, anon;
grant execute on function public.tenant_in_my_group(uuid) to authenticated, service_role;

revoke all on function public.perfil_no_meu_grupo(uuid, uuid) from public, anon;
grant execute on function public.perfil_no_meu_grupo(uuid, uuid) to authenticated, service_role;

revoke all on function public.has_role(uuid, public.app_role) from public, anon;
grant execute on function public.has_role(uuid, public.app_role) to authenticated, service_role;

revoke all on function public.get_user_role(uuid) from public, anon;
grant execute on function public.get_user_role(uuid) to authenticated, service_role;

revoke all on function public.get_my_permissions() from public, anon;
grant execute on function public.get_my_permissions() to authenticated, service_role;

-- funções de gatilho: ninguém executa direto
revoke all on function public.handle_new_user() from public, anon, authenticated;
revoke all on function public.update_updated_at_column() from public, anon, authenticated;

-- 11. Prova
do $prova$
declare
  v_tab int;
  v_func int;
  v_pol int;
  v_sem_pol text;
begin
  select count(*) into v_tab from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
     and c.relname in ('organizations', 'tenants', 'user_tenants', 'user_organizations',
                       'profiles', 'user_roles', 'permissions', 'role_permissions');
  if v_tab <> 8 then
    raise exception 'E019: esperava 8 tabelas com RLS, achei %', v_tab;
  end if;

  select count(*) into v_func from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public'
     and p.proname in ('has_role', 'get_user_role', 'get_my_permissions', 'get_my_organization',
                       'get_user_grupo_id', 'tenant_in_my_group', 'perfil_no_meu_grupo');
  if v_func <> 7 then
    raise exception 'E019: esperava 7 funcoes, achei %', v_func;
  end if;

  select count(distinct tablename) into v_pol
    from pg_policies where schemaname = 'public'
     and tablename in ('organizations', 'tenants', 'user_tenants', 'user_organizations',
                       'profiles', 'user_roles', 'permissions', 'role_permissions');
  if v_pol <> 8 then
    raise exception 'E019: esperava politica nas 8 tabelas, achei %', v_pol;
  end if;

  select string_agg(c.relname, ', ') into v_sem_pol
    from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relkind = 'r'
     and c.relname in ('organizations', 'tenants', 'user_tenants', 'user_organizations',
                       'profiles', 'user_roles', 'permissions', 'role_permissions')
     and not exists (select 1 from pg_policies p where p.schemaname = 'public' and p.tablename = c.relname);
  if v_sem_pol is not null then
    raise exception 'E019: tabela sem politica: %', v_sem_pol;
  end if;

  if has_function_privilege('anon', 'public.has_role(uuid, public.app_role)', 'execute') then
    raise exception 'E019: anon nao pode executar public.has_role()';
  end if;

  if has_function_privilege('anon', 'public.get_my_permissions()', 'execute') then
    raise exception 'E019: anon nao pode executar public.get_my_permissions()';
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'on_auth_user_created'
                  and tgrelid = 'auth.users'::regclass) then
    raise exception 'E019: gatilho on_auth_user_created ausente';
  end if;
end
$prova$;