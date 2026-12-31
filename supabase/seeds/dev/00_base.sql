-- E031 ? semente de desenvolvimento: um grupo, uma empresa e sete usuarios,
-- um por papel. Repetivel (on conflict do nothing).
--
-- So roda no `db reset` local, pela configuracao [db.seed]. Nenhum fluxo de
-- producao le supabase/seeds/dev/.
--
-- Nenhuma senha vive aqui: cada usuario nasce com hash de um uuid aleatorio.
-- Para definir a senha local, veja docs/agentes/banco_local.md.

-- 1. Trava: so roda em banco que nunca viu e-mail de verdade.
do $$
begin
  if exists (
    select 1 from auth.users
     where email is not null and email not like '%@comex.test'
  ) then
    raise exception
      'Semente de desenvolvimento recusada: ha usuario de e-mail real neste banco. '
      'Ela so roda no banco local do Comex.';
  end if;
end
$$;

-- 2. Grupo e empresa, com identificadores fixos.
insert into public.organizations (id, name, slug)
values ('00000000-0000-4000-a000-000000000001', 'Grupo Promo ? desenvolvimento', 'grupo-promo-dev')
on conflict (id) do nothing;

insert into public.tenants (id, slug, name, status, organization_id, razao_social)
values (
  '00000000-0000-4000-a000-000000000002',
  'promo-brindes-dev',
  'Promo Brindes ? desenvolvimento',
  'trial',
  '00000000-0000-4000-a000-000000000001',
  'Promo Brindes Comercio de Brindes Ltda (desenvolvimento)')
on conflict (id) do nothing;

-- 3. Os sete usuarios, um por papel.
--    ids terminados em 0001..0007 para documentos e testes de ponta a ponta.
with u(papel, email, nome, id, seq) as (
  values
    ('admin',       'admin@comex.test',       'Ana Administradora', '00000000-0000-4000-a000-000000000001'::uuid, 1),
    ('diretor',     'diretor@comex.test',     'Davi Diretor',       '00000000-0000-4000-a000-000000000002'::uuid, 2),
    ('coordinator', 'coordenador@comex.test', 'Carla Coordenadora', '00000000-0000-4000-a000-000000000003'::uuid, 3),
    ('buyer',       'comprador@comex.test',   'Bruno Comprador',    '00000000-0000-4000-a000-000000000004'::uuid, 4),
    ('finance',     'financeiro@comex.test',  'Fabia Financeira',   '00000000-0000-4000-a000-000000000005'::uuid, 5),
    ('assistente',  'assistente@comex.test',  'Alice Assistente',   '00000000-0000-4000-a000-000000000006'::uuid, 6),
    ('viewer',      'leitor@comex.test',      'Lucas Leitor',       '00000000-0000-4000-a000-000000000007'::uuid, 7)
),
inseridos as (
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, created_at, updated_at,
    raw_app_meta_data, raw_user_meta_data,
    confirmation_token, recovery_token, email_change_token_new, email_change,
    is_sso_user, is_anonymous)
  select
    '00000000-0000-0000-0000-000000000000', u.id, 'authenticated', 'authenticated', u.email,
    extensions.crypt(gen_random_uuid()::text, extensions.gen_salt('bf')),
    now(), now(), now(),
    jsonb_build_object('provider', 'email', 'providers', array['email']),
    jsonb_build_object('full_name', u.nome),
    '', '', '', '',
    false, false
    from u
  on conflict (id) do nothing
  returning id, email
)
insert into auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select u.id::text, u.id,
       jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true,
                          'phone_verified', false),
       'email', now(), now(), now()
  from u
 where u.id in (select id from inseridos)
on conflict do nothing;

-- 4. Perfil: o gatilho on_auth_user_created ja criou a linha; aqui so completa.
update public.profiles p
   set tenant_id = '00000000-0000-4000-a000-000000000002',
       current_organization_id = '00000000-0000-4000-a000-000000000001',
       full_name = coalesce(nullif(btrim(p.full_name), ''), u.nome),
       email = u.email
  from (
    values
      ('admin@comex.test',       'Ana Administradora'),
      ('diretor@comex.test',     'Davi Diretor'),
      ('coordenador@comex.test', 'Carla Coordenadora'),
      ('comprador@comex.test',   'Bruno Comprador'),
      ('financeiro@comex.test',  'Fabia Financeira'),
      ('assistente@comex.test',  'Alice Assistente'),
      ('leitor@comex.test',      'Lucas Leitor')
  ) as u(email, nome)
 where p.user_id in (select id from auth.users where email = u.email);

-- 5. Papel, empresa padrao, organizacao e vinculo de acessos.
insert into public.user_roles (user_id, role)
select a.id, u.papel::public.app_role
  from (
    values
      ('admin@comex.test',       'admin'),
      ('diretor@comex.test',     'diretor'),
      ('coordenador@comex.test', 'coordinator'),
      ('comprador@comex.test',   'buyer'),
      ('financeiro@comex.test',  'finance'),
      ('assistente@comex.test',  'assistente'),
      ('leitor@comex.test',      'viewer')
  ) as u(email, papel)
  join auth.users a on a.email = u.email
on conflict (user_id, role) do nothing;

insert into public.user_tenants (user_id, tenant_id, role, is_default)
select a.id, '00000000-0000-4000-a000-000000000002', u.papel::public.app_role, true
  from (
    values
      ('admin@comex.test',       'admin'),
      ('diretor@comex.test',     'diretor'),
      ('coordenador@comex.test', 'coordinator'),
      ('comprador@comex.test',   'buyer'),
      ('financeiro@comex.test',  'finance'),
      ('assistente@comex.test',  'assistente'),
      ('leitor@comex.test',      'viewer')
  ) as u(email, papel)
  join auth.users a on a.email = u.email
on conflict (user_id, tenant_id) do nothing;

insert into public.user_organizations (user_id, organization_id, role, is_default)
select a.id, '00000000-0000-4000-a000-000000000001', 'member', true
  from auth.users a
 where a.email in ('admin@comex.test', 'diretor@comex.test', 'coordenador@comex.test',
                  'comprador@comex.test', 'financeiro@comex.test', 'assistente@comex.test',
                  'leitor@comex.test')
on conflict (user_id, organization_id) do nothing;

insert into public.acesso_usuario (auth_user_id, colaborador_id, email, ativo)
select a.id, a.id, a.email, true
  from auth.users a
 where a.email in ('admin@comex.test', 'diretor@comex.test', 'coordenador@comex.test',
                  'comprador@comex.test', 'financeiro@comex.test', 'assistente@comex.test',
                  'leitor@comex.test')
on conflict (auth_user_id) do nothing;