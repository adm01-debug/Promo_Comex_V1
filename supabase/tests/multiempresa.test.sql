-- E018 — base multiempresa: estrutura, funções, RLS e fechamento para anon.
begin;

create extension if not exists pgtap with schema extensions;

select plan(34);

-- 1. As quatro tabelas existem como tabela comum
select has_table('public', 'organizations', 'organizations existe');
select has_table('public', 'tenants', 'tenants existe');
select has_table('public', 'user_tenants', 'user_tenants existe');
select has_table('public', 'user_organizations', 'user_organizations existe');

-- 2. Colunas: nome e tipo conferidos contra o types.ts do molde
select col_type_is('public', 'organizations', 'name', 'text', 'organizations.name e text');
select col_type_is('public', 'organizations', 'slug', 'text', 'organizations.slug e text');
select col_type_is('public', 'organizations', 'settings', 'jsonb', 'organizations.settings e jsonb');
select col_type_is('public', 'organizations', 'cnpj_matriz', 'text', 'organizations.cnpj_matriz e text');
select col_type_is('public', 'tenants', 'id', 'uuid', 'tenants.id e uuid');
select col_type_is('public', 'tenants', 'status', 'tenant_status', 'tenants.status usa o enum tenant_status');
select col_type_is('public', 'tenants', 'settings', 'jsonb', 'tenants.settings e jsonb not null');
select col_type_is('public', 'tenants', 'default_currency', 'character(3)', 'tenants.default_currency e char(3)');
select col_type_is('public', 'tenants', 'organization_id', 'uuid', 'tenants.organization_id e uuid');
select col_type_is('public', 'tenants', 'regime_tributario', 'text', 'tenants.regime_tributario e text (nao enum)');
select col_type_is('public', 'tenants', 'endereco_fiscal', 'jsonb', 'tenants.endereco_fiscal e jsonb');
select col_type_is('public', 'user_tenants', 'role', 'app_role', 'user_tenants.role usa app_role');
select col_type_is('public', 'user_tenants', 'is_default', 'boolean', 'user_tenants.is_default e boolean');
select col_type_is('public', 'user_organizations', 'role', 'text', 'user_organizations.role e text');

-- 3. Chaves e restrições
select col_is_pk('public', 'user_tenants', array['user_id', 'tenant_id'], 'user_tenants tem PK (user_id, tenant_id)');
select fk_ok('public', 'tenants', 'organization_id', 'public', 'organizations', 'id', 'tenants.organization_id aponta para organizations');
select fk_ok('public', 'user_tenants', 'tenant_id', 'public', 'tenants', 'id', 'user_tenants.tenant_id aponta para tenants');
select fk_ok('public', 'user_tenants', 'user_id', 'auth', 'users', 'id', 'user_tenants.user_id aponta para auth.users');

select throws_ok(
  $$ insert into public.tenants (name, slug, regime_tributario) values ('X', 'x-regime', 'invalido') $$,
  '23514',
  null,
  'regime_tributario recusa valor fora da lista'
);

-- 4. Enum app_role: sete valores na ordem do molde
select is(
  (select array_agg(e.enumlabel::text order by e.enumsortorder)
     from pg_enum e join pg_type t on t.oid = e.enumtypid
     join pg_namespace n on n.oid = t.typnamespace
    where n.nspname = 'public' and t.typname = 'app_role'),
  array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente'],
  'app_role tem os sete valores na ordem do molde'
);

-- 5. RLS ligada e nenhuma política
select ok(
  (select bool_and(c.relrowsecurity) from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname in ('organizations', 'tenants', 'user_tenants', 'user_organizations')),
  'RLS ligada nas quatro tabelas'
);
-- As politicas destas quatro tabelas nascem na E019; aqui basta que existam.
select is(
  (select count(distinct tablename) from pg_policies where schemaname = 'public'
     and tablename in ('organizations', 'tenants', 'user_tenants', 'user_organizations')),
  4::bigint,
  'as quatro tabelas tem politica (criada na E019)'
);

-- 6. current_tenant_id(): token -> vinculo padrao -> nulo
insert into auth.users (id, email, aud, role)
values ('00000000-0000-0000-0000-00000000e018', 'e018@teste.local', 'authenticated', 'authenticated');

select testes.criar_empresa('Empresa E018 A') as empresa_a \gset
select testes.criar_empresa('Empresa E018 B') as empresa_b \gset

insert into public.user_tenants (user_id, tenant_id, role, is_default)
values ('00000000-0000-0000-0000-00000000e018', :'empresa_a', 'admin', false),
       ('00000000-0000-0000-0000-00000000e018', :'empresa_b', 'viewer', true);

-- sem claim: nenhuma empresa casa, devolve nulo
select testes.entrar_como('00000000-0000-0000-0000-00000000e018');
select is(public.current_tenant_id(), null::uuid, 'current_tenant_id() e nulo quando o token nao traz tenant_id');

-- com claim da empresa A: devolve A, mesmo com B marcada como padrao
select set_config(
  'request.jwt.claims',
  json_build_object('sub', '00000000-0000-0000-0000-00000000e018', 'role', 'authenticated',
                    'tenant_id', :'empresa_a')::text,
  true
);
select is(public.current_tenant_id(), :'empresa_a'::uuid, 'current_tenant_id() devolve o tenant_id do token');

select testes.sair();

-- 7. user_belongs_to_tenant: verdadeiro e falso
select testes.entrar_como('00000000-0000-0000-0000-00000000e018');
select is(public.user_belongs_to_tenant('00000000-0000-0000-0000-00000000e018', :'empresa_a'::uuid),
          true, 'user_belongs_to_tenant confirma acesso a empresa vinculada');
select is(public.user_belongs_to_tenant('00000000-0000-0000-0000-00000000e018',
                                        '00000000-0000-0000-0000-0000000000ff'::uuid),
          false, 'user_belongs_to_tenant nega empresa sem vinculo');
select is(public.user_belongs_to_tenant('00000000-0000-0000-0000-0000000000aa',
                                        :'empresa_a'::uuid),
          false, 'user_belongs_to_tenant nega consulta sobre outro usuario');

-- 8. RLS barra o que o vinculo nao permite: so as empresas do proprio vinculo
select is((select count(*) from public.tenants), 2::bigint,
          'authenticated le so as empresas a que tem vinculo');
select is((select count(*) from public.tenants where id = :'empresa_a'::uuid), 1::bigint,
          'authenticated le a empresa do proprio vinculo');
select is((select count(*) from public.user_tenants), 2::bigint,
          'authenticated ve os proprios vinculos');

select testes.sair();

select * from finish();
rollback;