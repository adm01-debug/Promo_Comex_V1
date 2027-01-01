begin;

create extension if not exists pgtap with schema extensions;

create schema if not exists testes;

create or replace function testes.entrar_como(p_usuario uuid)
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config(
    'request.jwt.claims',
    json_build_object('sub', p_usuario, 'role', 'authenticated')::text,
    true
  );
end;
$$;

create or replace function testes.entrar_como_servico()
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'service_role', true);
  perform set_config('request.jwt.claims', json_build_object('role', 'service_role')::text, true);
end;
$$;

create or replace function testes.sair()
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'postgres', true);
  perform set_config('request.jwt.claims', '', true);
end;
$$;

grant usage on schema testes to anon, authenticated, service_role;
grant execute on function testes.entrar_como(uuid) to anon, authenticated, service_role;
grant execute on function testes.entrar_como_servico() to anon, authenticated, service_role;
grant execute on function testes.sair() to anon, authenticated, service_role;

create or replace function testes.criar_empresa(p_nome text)
returns uuid
language plpgsql
as $$
declare
  v_grupo uuid;
  v_empresa uuid;
  v_slug text := lower(regexp_replace(p_nome, '[^a-zA-Z0-9]+', '-', 'g')) || '-' || substr(gen_random_uuid()::text, 1, 8);
begin
  insert into public.organizations (name, slug)
  values (p_nome, v_slug)
  returning id into v_grupo;

  insert into public.tenants (name, slug, organization_id)
  values (p_nome, v_slug, v_grupo)
  returning id into v_empresa;

  return v_empresa;
end;
$$;

grant execute on function testes.criar_empresa(text) to anon, authenticated, service_role;

create or replace function testes.criar_usuario(p_email text, p_papel text, p_tenant_id uuid)
returns uuid
language plpgsql
as $$
declare
  v_uid uuid := gen_random_uuid();
  v_org uuid;
begin
  insert into auth.users (id, email, aud, role)
  values (v_uid, p_email, 'authenticated', 'authenticated');

  select organization_id into v_org from public.tenants where id = p_tenant_id;

  -- handle_new_user (E017) grava 'buyer' em todo cadastro novo. Sem apagar aqui,
  -- o papel pedido entra ao lado de 'buyer' e o usuario passaria em toda
  -- politica de comprador — um leitor viraria comprador nos testes.
  delete from public.user_roles where user_id = v_uid;

  update public.profiles
     set tenant_id = p_tenant_id,
         current_organization_id = v_org
   where user_id = v_uid;

  if p_papel is not null then
    insert into public.user_roles (user_id, role)
    values (v_uid, p_papel::public.app_role)
    on conflict (user_id, role) do nothing;
  end if;

  insert into public.user_tenants (user_id, tenant_id, role, is_default)
  values (v_uid, p_tenant_id, coalesce(p_papel::public.app_role, 'viewer'), true)
  on conflict (user_id, tenant_id) do nothing;

  insert into public.user_organizations (user_id, organization_id, role, is_default)
  values (v_uid, v_org, 'member', true)
  on conflict (user_id, organization_id) do nothing;

  return v_uid;
end;
$$;

grant execute on function testes.criar_usuario(text, text, uuid) to anon, authenticated, service_role;
select plan(1);
select ok(true, 'auxiliares instalados');
select * from finish();

commit;
