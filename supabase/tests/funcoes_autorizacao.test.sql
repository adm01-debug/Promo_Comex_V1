-- E025 — tabela-verdade das funções de autorização e formato de perfil_atual.
begin;
select plan(46);

-- Papéis e o que cada função deve responder (contrato/permissoes.md).
create temp table esperado (papel public.app_role, ve_financeiro boolean,
  edita_financeiro boolean, ve_dado_bancario boolean, pode_forcar_etapa boolean,
  pode_configurar boolean) on commit drop;

insert into esperado values
  ('admin',       true,  true,  true,  true,  true),
  ('coordinator', true,  false, false, true,  true),
  ('buyer',       true,  false, false, false, false),
  ('assistente',  false, false, false, false, false),
  ('finance',     true,  true,  true,  false, false),
  ('diretor',     true,  false, true,  true,  false),
  ('viewer',      false, false, false, false, false);

select has_function('public'::name, 'comex_papel_em'::name, array['public.app_role[]']::text[],
  '1 comex_papel_em existe');
select has_function('public'::name, 'comex_ve_financeiro'::name, array[]::text[],
  '2 comex_ve_financeiro existe');
select has_function('public'::name, 'comex_edita_financeiro'::name, array[]::text[],
  '3 comex_edita_financeiro existe');
select has_function('public'::name, 'comex_ve_dado_bancario'::name, array[]::text[],
  '4 comex_ve_dado_bancario existe');
select has_function('public'::name, 'comex_pode_forcar_etapa'::name, array[]::text[],
  '5 comex_pode_forcar_etapa existe');
select has_function('public'::name, 'comex_pode_configurar'::name, array[]::text[],
  '6 comex_pode_configurar existe');
select has_function('public'::name, 'perfil_atual'::name, array[]::text[],
  '7 perfil_atual existe');

-- Uma empresa e um usuário por papel; cada um na sua empresa.
create temp table empresa as
  select testes.criar_empresa('Comex Autorização') as id;

create temp table usuarios (papel public.app_role, uid uuid) on commit drop;

insert into usuarios (papel, uid)
select e.papel, testes.criar_usuario(
         'e025-' || e.papel || '@teste.local', e.papel::text, (select id from empresa))
  from esperado e;

-- 35 asserções: 7 papéis × 5 funções.
-- 8: comex_ve_financeiro, papel por papel.
select is(public.comex_ve_financeiro(), e.ve_financeiro, '8 ' || e.papel::text || ': comex_ve_financeiro')
  from usuarios u join esperado e on e.papel = u.papel
 where (select testes.entrar_como(u.uid)) is not null
 order by e.papel offset 8 rows fetch next 1 row only;

-- 9: comex_edita_financeiro, papel por papel.
select is(public.comex_edita_financeiro(), e.edita_financeiro, '9 ' || e.papel::text || ': comex_edita_financeiro')
  from usuarios u join esperado e on e.papel = u.papel
 where (select testes.entrar_como(u.uid)) is not null
 order by e.papel offset 9 rows fetch next 1 row only;

-- 10: comex_ve_dado_bancario, papel por papel.
select is(public.comex_ve_dado_bancario(), e.ve_dado_bancario, '10 ' || e.papel::text || ': comex_ve_dado_bancario')
  from usuarios u join esperado e on e.papel = u.papel
 where (select testes.entrar_como(u.uid)) is not null
 order by e.papel offset 10 rows fetch next 1 row only;

-- 11: comex_pode_forcar_etapa, papel por papel.
select is(public.comex_pode_forcar_etapa(), e.pode_forcar_etapa, '11 ' || e.papel::text || ': comex_pode_forcar_etapa')
  from usuarios u join esperado e on e.papel = u.papel
 where (select testes.entrar_como(u.uid)) is not null
 order by e.papel offset 11 rows fetch next 1 row only;

-- 12: comex_pode_configurar, papel por papel.
select is(public.comex_pode_configurar(), e.pode_configurar, '12 ' || e.papel::text || ': comex_pode_configurar')
  from usuarios u join esperado e on e.papel = u.papel
 where (select testes.entrar_como(u.uid)) is not null
 order by e.papel offset 12 rows fetch next 1 row only;

-- Detalhe por papel, para o diagnóstico apontar qual papel errou.
select is(public.comex_papel_em(array['admin']::public.app_role[]), true,
  '13 admin tem o papel admin');

-- Sem sessão: tudo falso.
select testes.sair();
select is(public.comex_ve_financeiro(), false, '14 sem sessão: ve_financeiro falso');
select is(public.comex_edita_financeiro(), false, '15 sem sessão: edita_financeiro falso');
select is(public.comex_ve_dado_bancario(), false, '16 sem sessão: ve_dado_bancario falso');
select is(public.comex_pode_forcar_etapa(), false, '17 sem sessão: pode_forcar_etapa falso');
select is(public.comex_pode_configurar(), false, '18 sem sessão: pode_configurar falso');
select is(public.comex_papel_em(array['admin']::public.app_role[]), false,
  '19 sem sessão: comex_papel_em falso');

-- Usuário autenticado sem papel: tudo falso.
create temp table sem_papel as
  select testes.criar_usuario('e025-sem-papel@teste.local', null, (select id from empresa)) as uid;

select testes.entrar_como((select uid from sem_papel));
select is(public.comex_ve_financeiro(), false, '20 sem papel: ve_financeiro falso');
select is(public.comex_edita_financeiro(), false, '21 sem papel: edita_financeiro falso');
select is(public.comex_ve_dado_bancario(), false, '22 sem papel: ve_dado_bancario falso');
select is(public.comex_pode_forcar_etapa(), false, '23 sem papel: pode_forcar_etapa falso');
select is(public.comex_pode_configurar(), false, '24 sem papel: pode_configurar falso');

-- perfil_atual: formato e conteúdo.
select is((public.perfil_atual() ->> 'usuario_id')::uuid,
  (select uid from sem_papel), '25 perfil_atual devolve o próprio usuário');
select is(public.perfil_atual() -> 'papeis', '[]'::jsonb,
  '26 perfil_atual de quem não tem papel traz papeis vazio');
select is(public.perfil_atual() ->> 'email', 'e025-sem-papel@teste.local',
  '27 perfil_atual traz o e-mail do perfil');
select is((public.perfil_atual() ->> 'tenant_id')::uuid, null::uuid,
  '28 perfil_atual sem empresa escolhida no token traz tenant_id nulo');
select is(jsonb_array_length(public.perfil_atual() -> 'empresas'), 1,
  '29 perfil_atual lista a empresa do usuário');
select is(public.perfil_atual() -> 'empresas' -> 0 -> 'nome', to_jsonb('Comex Autorização'::text),
  '30 perfil_atual traz o nome da empresa');
select is(public.perfil_atual() -> 'empresas' -> 0 ->> 'tenant_id',
  (select id from empresa)::text, '31 perfil_atual traz o id da empresa');

-- Com papel e empresa escolhida no token.
select testes.entrar_como((select uid from usuarios where papel = 'finance'));
select is(public.perfil_atual() -> 'papeis', to_jsonb(array['finance']),
  '32 perfil_atual de financeiro traz o papel');
select is((public.perfil_atual() ->> 'tenant_id')::uuid, (select id from empresa),
  '33 perfil_atual traz a empresa do token');

-- Quem tem dois papéis recebe os dois.
insert into public.user_roles (user_id, role)
select uid, 'diretor' from usuarios where papel = 'admin';
select is(public.perfil_atual() -> 'papeis', to_jsonb(array['admin', 'diretor']),
  '34 perfil_atual soma os papéis do usuário');
delete from public.user_roles ur
  using usuarios u
 where u.papel = 'admin' and ur.user_id = u.uid and ur.role = 'diretor';

-- Sem sessão, perfil_atual recusa.
select testes.sair();
select throws_ok('select public.perfil_atual()', '42501', null,
  '35 perfil_atual sem sessão levanta 42501');

-- anon não executa nenhuma das sete.
select ok(not has_function_privilege('anon', 'public.comex_papel_em(public.app_role[])', 'execute'),
  '36 anon não executa comex_papel_em');
select ok(not has_function_privilege('anon', 'public.comex_ve_financeiro()', 'execute'),
  '37 anon não executa comex_ve_financeiro');
select ok(not has_function_privilege('anon', 'public.comex_edita_financeiro()', 'execute'),
  '38 anon não executa comex_edita_financeiro');
select ok(not has_function_privilege('anon', 'public.comex_ve_dado_bancario()', 'execute'),
  '39 anon não executa comex_ve_dado_bancario');
select ok(not has_function_privilege('anon', 'public.comex_pode_forcar_etapa()', 'execute'),
  '40 anon não executa comex_pode_forcar_etapa');
select ok(not has_function_privilege('anon', 'public.comex_pode_configurar()', 'execute'),
  '41 anon não executa comex_pode_configurar');
select ok(not has_function_privilege('anon', 'public.perfil_atual()', 'execute'),
  '42 anon não executa perfil_atual');

-- As sete são security definer com search_path fixo.
select is(
  (select count(*) from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.proname in ('comex_papel_em', 'comex_ve_financeiro', 'comex_edita_financeiro',
                        'comex_ve_dado_bancario', 'comex_pode_forcar_etapa',
                        'comex_pode_configurar', 'perfil_atual')
      and p.prosecdef
      and p.proconfig @> array['search_path=public, pg_temp']),
  7::bigint, '43 as sete são security definer com search_path fixo');

select is(
  (select count(*) from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.proname in ('comex_papel_em', 'comex_ve_financeiro', 'comex_edita_financeiro',
                        'comex_ve_dado_bancario', 'comex_pode_forcar_etapa',
                        'comex_pode_configurar', 'perfil_atual')
      and p.provolatile = 's'),
  7::bigint, '44 as sete são stable');

select ok(has_function_privilege('authenticated', 'public.perfil_atual()', 'execute'),
  '45 authenticated executa perfil_atual');

-- Nenhuma função de autorização fora da lista do contrato.
select is(
  (select count(*) from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.proname like 'comex\_%'
      and p.proname not in ('comex_papel_em', 'comex_ve_financeiro', 'comex_edita_financeiro',
                            'comex_ve_dado_bancario', 'comex_pode_forcar_etapa',
                            'comex_pode_configurar', 'comex_marcar_atualizacao')),
  0::bigint, '46 nenhuma função comex_ fora da lista do contrato');

select * from finish();
rollback;
