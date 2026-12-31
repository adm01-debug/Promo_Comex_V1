-- Reversão de 20261228171000_perfis_papeis.sql (E019).
-- Desfaz na ordem inversa; não toca nas tabelas e funções da E018.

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

-- A funcao acima e chamada por politicas de tabelas que ficam: as politicas
-- saem antes dela, senao o banco recusa a queda em cascata.
drop policy if exists notificacao_no_meu_grupo on public.notifications;

drop function if exists public.perfil_no_meu_grupo(uuid, uuid);
drop function if exists public.get_my_permissions();
drop function if exists public.get_user_role(uuid);
drop function if exists public.has_role(uuid, public.app_role);
drop function if exists public.get_my_organization();
drop function if exists public.tenant_in_my_group(uuid);
drop function if exists public.get_user_grupo_id();