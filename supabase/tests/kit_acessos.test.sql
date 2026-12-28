-- Teste da E021: modelo de acessos do kit promo-tarefas.
begin;
create extension if not exists pgtap;
select plan(19);

-- 1. As quatro tabelas e suas chaves primarias
select has_table('public', 'acesso_usuario', 'acesso_usuario existe');
-- acesso_usuario nao tem PK no modelo: a identidade e por indices unicos
select has_index('public', 'acesso_usuario', 'acesso_usuario_user_id_uidx',
                 'acesso_usuario tem indice unico por user_id');
select has_table('public', 'acesso_papeis', 'acesso_papeis existe');
select has_pk('public', 'acesso_papeis', 'acesso_papeis tem chave primaria');
select has_table('public', 'acesso_delegacao', 'acesso_delegacao existe');
select has_pk('public', 'acesso_delegacao', 'acesso_delegacao tem chave primaria');
select has_table('public', 'acesso_auditoria', 'acesso_auditoria existe');
select has_pk('public', 'acesso_auditoria', 'acesso_auditoria tem chave primaria');

-- 2. RLS ligada nas quatro
select is(
  (select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
      and c.relname in ('acesso_usuario', 'acesso_papeis', 'acesso_delegacao', 'acesso_auditoria')),
  4::bigint,
  'RLS ligada nas quatro tabelas de acesso'
);

-- 3. Sem vinculo (o vinculo e criado pelo DP, com service_role), acesso_meu_colaborador_id e nulo
select is(public.acesso_meu_colaborador_id(), null::uuid,
          'sem vinculo em acesso_usuario, acesso_meu_colaborador_id e nulo');

-- 4. Depois do vinculo por auth_user_id, devolve o colaborador
insert into public.acesso_usuario (auth_user_id, colaborador_id, email)
values ('00000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000c1', 'pessoa.c1@teste.local');
select testes.entrar_como('00000000-0000-0000-0000-0000000000d1');
select is(public.acesso_meu_colaborador_id(), '00000000-0000-0000-0000-0000000000c1'::uuid,
          'vinculo por auth_user_id devolve o colaborador_id');

-- 5. Com ativo = false volta a nulo (quem liga e desliga e o DP, com service_role)
select testes.sair();
update public.acesso_usuario set ativo = false
 where auth_user_id = '00000000-0000-0000-0000-0000000000d1';
select testes.entrar_como('00000000-0000-0000-0000-0000000000d1');
select is(public.acesso_meu_colaborador_id(), null::uuid,
          'vinculo inativo devolve nulo');
select testes.sair();
update public.acesso_usuario set ativo = true
 where auth_user_id = '00000000-0000-0000-0000-0000000000d1';
select testes.entrar_como('00000000-0000-0000-0000-0000000000d1');

-- 6. acesso_tem_papel: verdadeiro no sistema comex, falso em outro sistema
-- (papel tambem chega pelo DP, com service_role)
select testes.sair();
insert into public.acesso_papeis (colaborador_id, sistema, papel)
values ('00000000-0000-0000-0000-0000000000c1', 'comex', 'comprador');
select testes.entrar_como('00000000-0000-0000-0000-0000000000d1');
select is(public.acesso_tem_papel('comprador', 'comex'), true,
          'acesso_tem_papel verdadeiro para papel ativo do sistema comex');
select is(public.acesso_tem_papel('comprador', 'outro_sistema'), false,
          'acesso_tem_papel falso para o mesmo papel em outro sistema');

-- 7. acesso_auditoria recusa update e delete. Nao ha grant de update nem delete
-- para authenticated: o erro e de privilegio (42501), antes mesmo da RLS.
select testes.entrar_como('00000000-0000-0000-0000-0000000000d1');
select throws_ok(
  $$ update public.acesso_auditoria set acao = 'mudou' where acao = 'x' $$,
  '42501', null, 'acesso_auditoria recusa update'
);
select throws_ok(
  $$ delete from public.acesso_auditoria where acao = 'x' $$,
  '42501', null, 'acesso_auditoria recusa delete'
);
select testes.sair();
select is(
  (select count(*) from public.acesso_auditoria),
  0::bigint,
  'nenhuma linha de auditoria foi inserida pela migracao'
);

-- 8. Ninguem de fora alcanca as tabelas do modelo
select testes.entrar_como('00000000-0000-0000-0000-0000000000d1');
select is((select count(*) from public.acesso_usuario), 1::bigint,
          'usuario logado le so a propria linha de acesso_usuario');
select is((select count(*) from public.acesso_usuario where colaborador_id <> '00000000-0000-0000-0000-0000000000c1'), 0::bigint,
          'usuario logado nao le linha de acesso de outra pessoa');

select testes.sair();
select * from finish();
rollback;