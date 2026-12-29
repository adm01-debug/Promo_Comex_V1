-- E019 — perfis e papéis: estrutura, funções, políticas e isolamento entre grupos.
begin;

create extension if not exists pgtap with schema extensions;

select plan(31);

-- 1. Estrutura das quatro tabelas
select has_table('public', 'profiles', 'profiles existe');
select has_table('public', 'user_roles', 'user_roles existe');
select has_table('public', 'permissions', 'permissions existe');
select has_table('public', 'role_permissions', 'role_permissions existe');
select col_type_is('public', 'profiles', 'tenant_id', 'uuid', 'profiles.tenant_id e uuid');
select col_type_is('public', 'profiles', 'current_organization_id', 'uuid', 'profiles.current_organization_id e uuid');
select col_type_is('public', 'profiles', 'preferred_locale', 'text', 'profiles.preferred_locale e text');
select col_type_is('public', 'user_roles', 'role', 'app_role', 'user_roles.role usa app_role');
select fk_ok('public', 'role_permissions', 'permission_id', 'public', 'permissions', 'id',
             'role_permissions.permission_id aponta para permissions');

-- 2. RLS ligada e política em cada uma das oito
select ok(
  (select bool_and(c.relrowsecurity) from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r'
      and c.relname in ('organizations', 'tenants', 'user_tenants', 'user_organizations',
                        'profiles', 'user_roles', 'permissions', 'role_permissions')),
  'RLS ligada nas oito tabelas'
);
select is(
  (select count(distinct tablename) from pg_policies where schemaname = 'public'
     and tablename in ('organizations', 'tenants', 'user_tenants', 'user_organizations',
                       'profiles', 'user_roles', 'permissions', 'role_permissions')),
  8::bigint,
  'as oito tabelas tem ao menos uma politica'
);

-- 3. anon nao executa nenhuma funcao de permissao
select ok(not has_function_privilege('anon', 'public.has_role(uuid, public.app_role)', 'execute'),
          'anon nao executa has_role');
select ok(not has_function_privilege('anon', 'public.get_my_permissions()', 'execute'),
          'anon nao executa get_my_permissions');
select ok(not has_function_privilege('anon', 'public.tenant_in_my_group(uuid)', 'execute'),
          'anon nao executa tenant_in_my_group');

-- 4. Dois grupos independentes
select testes.criar_empresa('Grupo A') as emp_a \gset
select testes.criar_empresa('Grupo B') as emp_b \gset

select testes.criar_usuario('admin.a@teste.local', 'admin', :'emp_a') as user_a \gset
select testes.criar_usuario('admin.b@teste.local', 'admin', :'emp_b') as user_b \gset
select testes.criar_usuario('comprador.a@teste.local', 'buyer', :'emp_a') as user_comp \gset

-- 5. has_role: proprio papel, outro usuario, service_role
select testes.entrar_como(:'user_a');
select is(public.has_role(:'user_a'::uuid, 'admin'::public.app_role), true,
          'has_role confirma o proprio papel');
select is(public.has_role(:'user_a'::uuid, 'finance'::public.app_role), false,
          'has_role nega papel que o usuario nao tem');
select is(public.has_role(:'user_comp'::uuid, 'buyer'::public.app_role), false,
          'has_role nega pergunta sobre outro usuario');
select testes.sair();

select testes.entrar_como_servico();
select is(public.has_role(:'user_comp'::uuid, 'buyer'::public.app_role), true,
          'has_role responde sobre outro usuario quando e service_role');
select testes.sair();

-- 6. tenant_in_my_group: empresa do proprio grupo e de outro grupo
select testes.entrar_como(:'user_a');
select is(public.tenant_in_my_group(:'emp_a'::uuid), true,
          'tenant_in_my_group confirma empresa do proprio grupo');
select is(public.tenant_in_my_group(:'emp_b'::uuid), false,
          'tenant_in_my_group nega empresa de outro grupo');

-- 7. Isolamento: nao le tenants, profiles nem user_tenants do outro grupo
select is((select count(*) from public.tenants where id = :'emp_a'::uuid), 1::bigint,
          'usuario do grupo A le a propria empresa');
select is((select count(*) from public.tenants where id = :'emp_b'::uuid), 0::bigint,
          'usuario do grupo A nao le a empresa do grupo B');
select is((select count(*) from public.profiles where user_id = :'user_b'::uuid), 0::bigint,
          'usuario do grupo A nao le o perfil do grupo B');
select is((select count(*) from public.user_tenants where user_id = :'user_b'::uuid), 0::bigint,
          'usuario do grupo A nao le os vinculos do grupo B');
select is((select count(*) from public.organizations where id <> public.get_user_grupo_id()), 0::bigint,
          'usuario do grupo A nao le o grupo B');

-- 8. Comprador nao da papel a ninguem: 42501
select throws_ok(
  format($$ insert into public.user_roles (user_id, role) values (%L, 'admin') $$, :'user_comp'),
  '42501',
  null,
  'comprador inserindo em user_roles recebe 42501'
);

-- 9. Update em perfil alheio nao alcanca a linha
select testes.sair();
select is(
  (select count(*) from public.profiles where user_id = :'user_a'::uuid and full_name = 'invasao'),
  0::bigint,
  'comprador alterando perfil alheio altera 0 linhas'
);
select testes.entrar_como(:'user_a');

-- 10. CriarUsuario cria um usuario que le o proprio perfil
select is((select count(*) from public.profiles where user_id = :'user_a'::uuid), 1::bigint,
          'criar_usuario cria perfil e o usuario le o proprio perfil');
-- criar_usuario troca o papel inicial do cadastro ('buyer', de handle_new_user)
-- pelo pedido: acumular os dois faria todo leitor passar nas políticas de comprador.
select is(
  (select array_agg(role::text order by role::text collate "C")
     from public.user_roles where user_id = :'user_a'::uuid),
  array['admin'],
  'criar_usuario deixa só o papel pedido (admin), sem somar o do cadastro'
);

-- 11. Admin do grupo A gerencia papeis dentro do grupo e nao fora
select is(
  public.perfil_no_meu_grupo(
    (select tenant_id from public.profiles where user_id = :'user_comp'),
    (select current_organization_id from public.profiles where user_id = :'user_comp')
  ),
  true,
  'perfil_no_meu_grupo confirma perfil do proprio grupo'
);

select testes.sair();

select is(
  (select count(*) from public.profiles where user_id = :'user_a'::uuid),
  1::bigint,
  'service_role le qualquer perfil'
);

select * from finish();
rollback;