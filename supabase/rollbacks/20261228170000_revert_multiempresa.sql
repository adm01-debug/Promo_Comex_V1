-- Reversão de 20261228215900_multiempresa.sql (E018).
-- Desfaz na ordem inversa: funções, tabelas, tipos.

-- tenant_in_my_group sai na reversao de perfis e papeis (E019), que roda
-- antes desta; a tabela das politicas que a chamam cai nessa mesma reversao.
drop function if exists public.user_belongs_to_tenant(uuid, uuid);
drop function if exists public.fill_tenant_id_from_profile();
drop function if exists public.current_tenant_id();

drop table if exists public.user_organizations;
drop table if exists public.user_tenants;
drop table if exists public.tenants;
drop table if exists public.organizations;

drop type if exists public.tenant_status;
drop type if exists public.app_role;