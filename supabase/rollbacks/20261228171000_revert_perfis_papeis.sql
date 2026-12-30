-- Reversão de 20261228171000_perfis_papeis.sql (E019).
-- Desfaz na ordem inversa; não toca nas tabelas e funções da E018.

-- Policies que a E019 criou em tabelas da E018 precisam sair antes dos drops.
drop policy if exists "Users can see their organizations" on public.organizations;
drop policy if exists "users can see tenants in their organizations" on public.tenants;
drop policy if exists "Users can see their organizations" on public.tenants;

drop trigger if exists on_auth_user_created on auth.users;
drop trigger if exists trg_profiles_updated_at on public.profiles;
drop trigger if exists trg_tenants_updated_at on public.tenants;
drop trigger if exists trg_organizations_updated_at on public.organizations;

drop function if exists public.handle_new_user();
drop function if exists public.update_updated_at_column();
-- As tabelas primeiro: as funções abaixo são chamadas por políticas delas
drop table if exists public.role_permissions;
drop table if exists public.permissions;
drop table if exists public.user_roles;
drop table if exists public.profiles;

drop function if exists public.perfil_no_meu_grupo(uuid, uuid);
drop function if exists public.get_my_permissions();
drop function if exists public.get_user_role(uuid);
drop function if exists public.has_role(uuid, public.app_role);
drop function if exists public.tenant_in_my_group(uuid);
drop function if exists public.get_user_grupo_id();
drop function if exists public.get_my_organization();
