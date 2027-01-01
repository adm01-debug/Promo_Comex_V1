-- E033 ? configuracao_sistema e excecao_exportacao.
-- O teste original (178 linhas, em psql com RAISE NOTICE) ficou em um autosave
-- que nao chegou a nenhuma branch; aqui na forma pgTAP que a CI roda.
begin;
select plan(35);

-- ============ 1. objetos, RLS e privilegios ============
select has_table('public'::name, 'configuracao_sistema'::name, '1 configuracao_sistema existe');
select has_table('public'::name, 'excecao_exportacao'::name, '2 excecao_exportacao existe');
select is((select count(*) from pg_class c where c.oid in
            ('public.configuracao_sistema'::regclass, 'public.excecao_exportacao'::regclass)
             and c.relrowsecurity), 2::bigint,
  '1 RLS ligada nas duas tabelas');
select ok(not has_table_privilege('anon', 'public.configuracao_sistema', 'select'),
  '2 anon nao le configuracao');
select ok(not has_table_privilege('anon', 'public.excecao_exportacao', 'select'),
  '3 anon nao le excecao de exportacao');
select ok(has_table_privilege('authenticated', 'public.configuracao_sistema', 'select'),
  '4 authenticated le configuracao (a policy limita a empresa)');
select ok(not has_table_privilege('authenticated', 'public.configuracao_sistema', 'delete'),
  '5 ninguem autenticado apaga configuracao');
select ok(not has_table_privilege('authenticated', 'public.excecao_exportacao', 'delete'),
  '6 ninguem autenticado apaga excecao');
select ok(not has_function_privilege('anon', 'public.usuario_pode_exportar(text)', 'execute'),
  '7 anon nao executa usuario_pode_exportar');
select ok(not has_function_privilege('anon', 'public.configuracao_sistema_semear(uuid)', 'execute'),
  '8 anon nao semeia configuracao');
select ok(has_function_privilege('authenticated', 'public.configuracao_permite_edicao(text)', 'execute'),
  '9 authenticated executa configuracao_permite_edicao');
select ok(has_function_privilege('authenticated', 'public.usuario_pode_exportar(text)', 'execute'),
  '10 authenticated executa usuario_pode_exportar');
select is((select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public'
              and p.proname in ('configuracao_proteger', 'configuracao_permite_edicao', 'usuario_pode_exportar')
              and not p.prosecdef), 0::bigint,
  '13 as funcoes de configuracao sao security definer');
select is((select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public'
              and p.proname in ('configuracao_proteger', 'configuracao_permite_edicao', 'usuario_pode_exportar')
              and not exists (select 1 from unnest(coalesce(p.proconfig, '{}'::text[])) c where c like 'search_path=%')), 0::bigint,
  '14 as funcoes fixam search_path');

-- ============ 2. cenario ============
create temp table cenario as
  select testes.criar_empresa('E033 A') as empresa_a,
         testes.criar_empresa('E033 B') as empresa_b;
create temp table quem (chave text, uid uuid);
insert into quem (chave, uid) values
  ('admin',     testes.criar_usuario('e033-admin@teste.local', 'admin', (select empresa_a from cenario))),
  ('coord',     testes.criar_usuario('e033-coord@teste.local', 'coordinator', (select empresa_a from cenario))),
  ('comprador', testes.criar_usuario('e033-comprador@teste.local', 'buyer', (select empresa_a from cenario))),
  ('diretor',   testes.criar_usuario('e033-diretor@teste.local', 'diretor', (select empresa_a from cenario))),
  ('outro',     testes.criar_usuario('e033-outro@teste.local', 'admin', (select empresa_b from cenario)));
-- os ids ficam fixos com grants: a sessao authenticated precisa le-los.
revoke all on cenario from public; grant select on cenario to authenticated;
revoke all on quem from public; grant select on quem to authenticated;

-- ============ 3. semente e regras de dado (dono do banco) ============
select is(public.configuracao_sistema_semear((select empresa_a from cenario)), 14,
  '11 semear grava os 14 parametros iniciais');
select is(public.configuracao_sistema_semear((select empresa_a from cenario)), 0,
  '12 semear de novo nao duplica nem sobrescreve');
select is((select count(*) from public.configuracao_sistema where tenant_id = (select empresa_a from cenario)),
  14::bigint, '17 a empresa A ficou com 14 parametros');

select throws_ok($$
  insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
  values ((select empresa_a from cenario), 'numero_com_texto', '"abc"'::jsonb, 'Ensaio', 'numero', 'admin')
$$, '23514', null, '18 valor que nao bate com o tipo e recusado');
select throws_ok($$
  insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_de, valida_ate)
  values ((select empresa_a from cenario), (select uid from quem where chave='coord'), '/x', 'y', 'Joaquim', now(), now() - interval '1 day')
$$, '23514', null, '19 excecao com validade invertida e recusada');
select throws_ok($$
  insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
  values ((select empresa_a from cenario), 'chave duplicada', '1'::jsonb, 'Ensaio', 'numero', 'admin')
$$, '23514', null, '20 chave com espaco e recusada (so minuscula, digito e _)');

-- chave e tipo nao mudam (gatilho de protecao)
select throws_ok($$
  update public.configuracao_sistema set chave = 'outro_nome'
   where tenant_id = (select empresa_a from cenario) and chave = 'moeda_padrao'
$$, '22023', null, '21 a chave do parametro nao muda');
select throws_ok($$
  update public.configuracao_sistema set tipo_valor = 'numero'
   where tenant_id = (select empresa_a from cenario) and chave = 'moeda_padrao'
$$, '22023', null, '22 o tipo do parametro nao muda');

-- ============ 4. RLS como coordenador ============
select testes.entrar_como((select uid from quem where chave='coord'));
select ok(not public.configuracao_permite_edicao('admin'),
  '13 coordenador nao edita chave que exige admin');
select ok(public.configuracao_permite_edicao('coordinator'),
  '14 coordenador edita chave de coordenador');
select throws_ok($$
  update public.configuracao_sistema set valor = '7'::jsonb
   where tenant_id = (select empresa_a from cenario) and chave = 'tolerancia_eta_dias'
$$, '42501', null, '25 coordenador nao altera chave de administrador');
select is((select valor from public.configuracao_sistema
            where tenant_id = (select empresa_a from cenario) and chave = 'tolerancia_eta_dias'),
  '2'::jsonb, '26 a chave de administrador continua com o valor semeado');
insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
values ((select empresa_a from cenario), 'chave_do_coordenador', '"x"'::jsonb, 'Ensaio', 'texto', 'coordinator');
select is((select count(*) from public.configuracao_sistema
            where tenant_id = (select empresa_a from cenario) and chave = 'chave_do_coordenador'),
  1::bigint, '26 coordenador cria chave propria');
select throws_ok($$
  insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
  values ((select empresa_a from cenario), (select uid from quem where chave='coord'), '/fornecedores', 'Ensaio', 'Joaquim', now() + interval '30 days')
$$, '42501', null, '27 coordenador nao concede excecao de exportacao');
select is((select count(*) from public.configuracao_sistema where tenant_id = (select empresa_b from cenario)),
  0::bigint, '28 coordenador nao ve parametro de outra empresa');

-- ============ 5. RLS como administrador e diretor ============
select testes.entrar_como((select uid from quem where chave='admin'));
update public.configuracao_sistema set valor = '7'::jsonb
 where tenant_id = (select empresa_a from cenario) and chave = 'tolerancia_eta_dias';
select is((select valor from public.configuracao_sistema
            where tenant_id = (select empresa_a from cenario) and chave = 'tolerancia_eta_dias'),
  '7'::jsonb, '29 administrador grava chave de administrador');
select throws_ok($$
  insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
  values ((select empresa_b from cenario), (select uid from quem where chave='outro'), '/relatorios', 'Fora', 'Joaquim', now() + interval '1 day')
$$, '42501', null, '30 administrador nao grava excecao em outra empresa');

select testes.entrar_como((select uid from quem where chave='diretor'));
insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
values ((select empresa_a from cenario), (select uid from quem where chave='comprador'), '/relatorios', 'Viagem', 'Joaquim', now() + interval '5 days');
select is((select count(*) from public.excecao_exportacao
            where tenant_id = (select empresa_a from cenario)
              and usuario_id = (select uid from quem where chave='comprador')),
  1::bigint, '31 diretor concede excecao de exportacao');
select testes.entrar_como((select uid from quem where chave='comprador'));
select ok(public.usuario_pode_exportar('/relatorios/vendas'),
  '32 o dono da excecao pode exportar a rota e as abaixo dela');
select is((select count(*) from public.excecao_exportacao where tenant_id = (select empresa_b from cenario)),
  0::bigint, '33 excecao de outra empresa nao aparece');
select testes.sair();
update public.excecao_exportacao set valida_de = now() - interval '2 days', valida_ate = now() - interval '1 second'
 where tenant_id = (select empresa_a from cenario) and usuario_id = (select uid from quem where chave='comprador');
select testes.entrar_como((select uid from quem where chave='comprador'));
select is(public.usuario_pode_exportar('/relatorios'), false, '34 excecao vencida nao libera');

select * from finish();
rollback;
