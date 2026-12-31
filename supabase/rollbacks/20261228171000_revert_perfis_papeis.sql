begin;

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

drop function if exists public.perfil_no_meu_grupo(uuid, uuid);
drop function if exists public.get_my_permissions();
drop function if exists public.get_user_role(uuid);
drop function if exists public.has_role(uuid, public.app_role);
drop function if exists public.get_my_organization();
-- Tenant e grupo sao usados por politicas que FICAM de pe numa volta por fase
-- (auditoria, notificacoes, monitoramento...). A queda e um corte limpo:
-- as politicas dessas tabelas saem antes, e a fase anterior as recria
-- quando rodar de novo. Por isso o aviso e explicito.
do $politicas$
declare
  r record;
begin
  for r in
    select schemaname, tablename, policyname
      from pg_policies
     where schemaname = 'public'
       and (coalesce(qual, '') ~ 'tenant_in_my_group|get_user_grupo_id|user_belongs_to_tenant'
         or coalesce(with_check, '') ~ 'tenant_in_my_group|get_user_grupo_id|user_belongs_to_tenant')
  loop
    execute format('drop policy if exists %I on %I.%I', r.policyname, r.schemaname, r.tablename);
  end loop;
end
$politicas$;

do $rls$
declare
  r record;
begin
  for r in select tablename from pg_tables where schemaname = 'public' and rowsecurity
  loop
    if not exists (select 1 from pg_policies
                    where schemaname = 'public' and tablename = r.tablename) then
      execute format('alter table public.%I disable row level security', r.tablename);
    end if;
  end loop;
end
$rls$;

drop function if exists public.tenant_in_my_group(uuid);
drop function if exists public.get_user_grupo_id();

commit;
