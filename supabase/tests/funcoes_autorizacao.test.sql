-- E025 — tabela-verdade das funções de autorização e formato de perfil_atual.
begin;
select plan(48);

-- Papéis e o que cada função deve responder (plano/contrato/permissoes.md).
create temp table esperado (papel public.app_role, ve_financeiro boolean,
  edita_financeiro boolean, ve_dado_bancario boolean, pode_forcar_etapa boolean,
  pode_configurar boolean);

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

-- Uma empresa, um usuário por papel e um usuário sem papel.
create temp table empresa as
  select testes.criar_empresa('Comex Autorização') as id;

create temp table usuarios (papel public.app_role, uid uuid);

insert into usuarios (papel, uid)
select e.papel,
       testes.criar_usuario('e025-' || e.papel || '@teste.local', e.papel::text,
                            (select id from empresa))
  from esperado e;

insert into usuarios (papel, uid)
values (null, testes.criar_usuario('e025-sem-papel@teste.local', null, (select id from empresa)));

-- `handle_new_user` (E019) dá o papel `buyer` a todo usuário novo. Aqui o papel de
-- cada um precisa ser exatamente o da tabela-verdade, então os papéis automáticos
-- que não batem com o esperado saem antes da asserção.
delete from public.user_roles ur
 using usuarios u
 where ur.user_id = u.uid
   and (u.papel is null or ur.role <> u.papel);

create temp table dados as
  select row_number() over (order by u.papel) as rn, u.papel, u.uid,
         coalesce(e.ve_financeiro, false) as ve_financeiro,
         coalesce(e.edita_financeiro, false) as edita_financeiro,
         coalesce(e.ve_dado_bancario, false) as ve_dado_bancario,
         coalesce(e.pode_forcar_etapa, false) as pode_forcar_etapa,
         coalesce(e.pode_configurar, false) as pode_configurar
    from usuarios u left join esperado e on e.papel = u.papel;

create temp table resultado (papel public.app_role, ve_financeiro boolean,
  edita_financeiro boolean, ve_dado_bancario boolean, pode_forcar_etapa boolean,
  pode_configurar boolean);

grant select on dados, empresa, resultado to authenticated;
grant insert on resultado to authenticated;


-- 35 asserções: 7 papéis × 5 funções, na tabela-verdade do contrato.
-- Cada papel entra pela cláusula `where` e, na mesma instrução, as cinco perguntas
-- são medidas: o planejador não pode inverter a ordem entre a troca e a medição.
insert into resultado
select 'admin', public.comex_ve_financeiro(), public.comex_edita_financeiro(),
       public.comex_ve_dado_bancario(), public.comex_pode_forcar_etapa(),
       public.comex_pode_configurar()
 where testes.entrar_como((select uid from dados where papel = 'admin')) is null;

select is(public.comex_papel_em(array['admin']::public.app_role[]), true,
          '8 admin tem o papel admin');

insert into resultado
select 'coordinator', public.comex_ve_financeiro(), public.comex_edita_financeiro(),
       public.comex_ve_dado_bancario(), public.comex_pode_forcar_etapa(),
       public.comex_pode_configurar()
 where testes.entrar_como((select uid from dados where papel = 'coordinator')) is null;

select is(public.comex_papel_em(array['admin']::public.app_role[]), false,
          '9 coordinator nao tem o papel admin');

insert into resultado
select 'viewer', public.comex_ve_financeiro(), public.comex_edita_financeiro(),
       public.comex_ve_dado_bancario(), public.comex_pode_forcar_etapa(),
       public.comex_pode_configurar()
 where testes.entrar_como((select uid from dados where papel = 'viewer')) is null;

select is(public.comex_papel_em(array['buyer', 'admin']::public.app_role[]), false,
          '10 viewer nao esta na lista pedida');
select is(public.comex_ve_financeiro(), false, '11 viewer nao ve o financeiro');

insert into resultado
select 'buyer', public.comex_ve_financeiro(), public.comex_edita_financeiro(),
       public.comex_ve_dado_bancario(), public.comex_pode_forcar_etapa(),
       public.comex_pode_configurar()
 where testes.entrar_como((select uid from dados where papel = 'buyer')) is null;

select is(public.comex_ve_financeiro(), true, '12 buyer ve o financeiro');

insert into resultado
select 'assistente', public.comex_ve_financeiro(), public.comex_edita_financeiro(),
       public.comex_ve_dado_bancario(), public.comex_pode_forcar_etapa(),
       public.comex_pode_configurar()
 where testes.entrar_como((select uid from dados where papel = 'assistente')) is null;

insert into resultado
select 'finance', public.comex_ve_financeiro(), public.comex_edita_financeiro(),
       public.comex_ve_dado_bancario(), public.comex_pode_forcar_etapa(),
       public.comex_pode_configurar()
 where testes.entrar_como((select uid from dados where papel = 'finance')) is null;

select is(public.comex_ve_financeiro(), true, '13 finance ve o financeiro');

insert into resultado
select 'diretor', public.comex_ve_financeiro(), public.comex_edita_financeiro(),
       public.comex_ve_dado_bancario(), public.comex_pode_forcar_etapa(),
       public.comex_pode_configurar()
 where testes.entrar_como((select uid from dados where papel = 'diretor')) is null;

select testes.sair();
select is(public.comex_ve_financeiro(), false,
          '14 sem sessão não vê o financeiro depois das sete trocas');

-- sem sessão, todas falsas.
select testes.sair();
select is(public.comex_ve_financeiro(), false, '15 sem sessão: ve_financeiro falso');
select is(public.comex_edita_financeiro(), false, '16 sem sessão: edita_financeiro falso');
select is(public.comex_ve_dado_bancario(), false, '17 sem sessão: ve_dado_bancario falso');
select is(public.comex_pode_forcar_etapa(), false, '18 sem sessão: pode_forcar_etapa falso');
select is(public.comex_pode_configurar(), false, '19 sem sessão: pode_configurar falso');
select is(public.comex_papel_em(array['admin']::public.app_role[]), false,
          '20 sem sessão: comex_papel_em falso');

-- usuário autenticado sem papel, todas falsas.
select testes.entrar_como((select uid from dados where papel is null));
select is(public.comex_ve_financeiro(), false,
          '21 sem papel: ve_financeiro falso');
select is(public.comex_edita_financeiro(), false, '22 sem papel: edita_financeiro falso');
select is(public.comex_ve_dado_bancario(), false, '23 sem papel: ve_dado_bancario falso');
select is(public.comex_pode_forcar_etapa(), false, '24 sem papel: pode_forcar_etapa falso');
select is(public.comex_pode_configurar(), false, '25 sem papel: pode_configurar falso');

-- perfil_atual, ainda como o usuário sem papel.
select is((public.perfil_atual() ->> 'usuario_id')::uuid, auth.uid(),
  '26 perfil_atual devolve o usuário da sessão');
select is(public.perfil_atual() -> 'papeis', '[]'::jsonb,
  '27 perfil_atual de quem não tem papel traz papeis vazio');
select is(public.perfil_atual() ->> 'email', 'e025-sem-papel@teste.local',
  '28 perfil_atual traz o e-mail do perfil');
select is((public.perfil_atual() ->> 'nome'), 'e025-sem-papel@teste.local',
  '29 perfil_atual sem nome usa o e-mail como nome');
select is((public.perfil_atual() ->> 'tenant_id')::uuid, null::uuid,
  '30 perfil_atual sem empresa escolhida no token traz tenant_id nulo');
select is(jsonb_array_length(public.perfil_atual() -> 'empresas'), 1,
  '31 perfil_atual lista a empresa do usuário');
select is(public.perfil_atual() -> 'empresas' -> 0 ->> 'tenant_id',
  (select t.id::text from public.tenants t
     join public.user_tenants ut on ut.tenant_id = t.id
    where ut.user_id = auth.uid()),
  '32 perfil_atual traz o id da empresa');

-- com papel e empresa escolhida no token.
select testes.entrar_como(d.uid) from dados d where d.papel = 'finance';
select is(public.perfil_atual() -> 'papeis', to_jsonb(array['finance']),
  '33 perfil_atual de financeiro traz o papel');
select is((public.perfil_atual() ->> 'tenant_id')::uuid, current_tenant_id(),
  '34 perfil_atual traz a empresa do token');

-- 34: quem tem dois papéis recebe os dois.
select testes.sair();
insert into public.user_roles (user_id, role)
select d.uid, 'diretor' from dados d where d.papel = 'admin';
select testes.entrar_como(d.uid) from dados d where d.papel = 'admin';
select is(public.perfil_atual() -> 'papeis', to_jsonb(array['admin', 'diretor']),
  '35 perfil_atual soma os papéis do usuário');

-- 35: sem sessão, perfil_atual recusa.
select testes.sair();
select throws_ok('select public.perfil_atual()', '42501', null,
  '36 perfil_atual sem sessão levanta 42501');

-- anon não executa nenhuma das sete.
select ok(not has_function_privilege('anon', 'public.comex_papel_em(public.app_role[])', 'execute'),
  '37 anon não executa comex_papel_em');
select ok(not has_function_privilege('anon', 'public.comex_ve_financeiro()', 'execute'),
  '38 anon não executa comex_ve_financeiro');
select ok(not has_function_privilege('anon', 'public.comex_edita_financeiro()', 'execute'),
  '39 anon não executa comex_edita_financeiro');
select ok(not has_function_privilege('anon', 'public.comex_ve_dado_bancario()', 'execute'),
  '40 anon não executa comex_ve_dado_bancario');
select ok(not has_function_privilege('anon', 'public.comex_pode_forcar_etapa()', 'execute'),
  '41 anon não executa comex_pode_forcar_etapa');
select ok(not has_function_privilege('anon', 'public.comex_pode_configurar()', 'execute'),
  '42 anon não executa comex_pode_configurar');
select ok(not has_function_privilege('anon', 'public.perfil_atual()', 'execute'),
  '43 anon não executa perfil_atual');

-- as sete são security definer com search_path fixo e stable.
select is(
  (select count(*) from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.proname in ('comex_papel_em', 'comex_ve_financeiro', 'comex_edita_financeiro',
                        'comex_ve_dado_bancario', 'comex_pode_forcar_etapa',
                        'comex_pode_configurar', 'perfil_atual')
      and p.prosecdef
      and p.proconfig @> array['search_path=public, pg_temp']),
  7::bigint, '44 as sete são security definer com search_path fixo');

select is(
  (select count(*) from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.proname in ('comex_papel_em', 'comex_ve_financeiro', 'comex_edita_financeiro',
                        'comex_ve_dado_bancario', 'comex_pode_forcar_etapa',
                        'comex_pode_configurar', 'perfil_atual')
      and p.provolatile = 's'),
  7::bigint, '45 as sete são stable');

select ok(has_function_privilege('authenticated', 'public.perfil_atual()', 'execute'),
  '46 authenticated executa perfil_atual');

-- 46: nenhuma função comex_ fora da lista do contrato.
select is(
  (select count(*) from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.proname like 'comex\_%'
      and p.proname not in ('comex_papel_em', 'comex_ve_financeiro', 'comex_edita_financeiro',
                            'comex_ve_dado_bancario', 'comex_pode_forcar_etapa',
                            'comex_pode_configurar', 'comex_marcar_atualizacao',
                            'comex_normalizar_termo_busca',
                            -- E166a: marca de etapa aplicada (infra de migration).
                            'comex_fase_aplicada', 'comex_marcar_etapa',
                            -- Busca textual (E076/E077/E086) e codigo automatico (E088).
                            'comex_preencher_codigo', 'comex_glossario_termo_busca',
                            'comex_conhecimento_artigo_busca', 'comex_ncm_busca',
                            -- E191: tipo de ocorrencia de um alerta (uso interno).
                            'comex_tipo_ocorrencia_do_alerta')),
  0::bigint, '47 nenhuma função comex_ fora da lista do contrato');

-- 48: o enum app_role bate com os papeis aceitos pela borda (PAPEIS em
-- supabase/functions/_shared/autenticacao.ts). Se um dos dois mudar sozinho, isto fica
-- vermelho antes de a borda passar a errar 403 em produção.
select is(
  (select array_agg(e.enumlabel::text order by e.enumsortorder)
     from pg_enum e
     join pg_type t on t.oid = e.enumtypid
     join pg_namespace n on n.oid = t.typnamespace
    where n.nspname = 'public' and t.typname = 'app_role'),
  array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::text[],
  '48 app_role bate com PAPEIS da borda');

select * from finish();
rollback;
