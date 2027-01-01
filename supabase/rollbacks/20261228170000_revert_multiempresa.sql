begin;

-- Reversão de 20261228215900_multiempresa.sql (E018).
-- Desfaz na ordem inversa: funções, tabelas, tipos.

do $politicas$
declare
  r record;
begin
  for r in
    select schemaname, tablename, policyname
      from pg_policies
     where schemaname = 'public'
       and (coalesce(qual, '') ~ 'user_belongs_to_tenant|get_user_grupo_id|current_tenant_id|fill_tenant_id_from_profile'
         or coalesce(with_check, '') ~ 'user_belongs_to_tenant|get_user_grupo_id|current_tenant_id|fill_tenant_id_from_profile')
  loop
    execute format('drop policy if exists %I on %I.%I', r.policyname, r.schemaname, r.tablename);
  end loop;
end
$politicas$;

-- tenant_in_my_group sai na reversao de perfis e papeis (E019), que roda
-- antes desta (ordem decrescente). As politicas que a chamavam ja sairam la.
drop function if exists public.user_belongs_to_tenant(uuid, uuid);
drop function if exists public.fill_tenant_id_from_profile();
drop function if exists public.current_tenant_id();

drop table if exists public.user_organizations;
drop table if exists public.user_tenants;
drop table if exists public.tenants;
drop table if exists public.organizations;

drop type if exists public.tenant_status;
drop type if exists public.app_role;

commit;
