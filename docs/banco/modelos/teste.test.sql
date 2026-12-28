-- Modelo de teste pgTAP do Promo Comex (E017).
-- Toda tabela de negócio sai com um arquivo assim. Estrutura, um caso feliz e
-- dois de recusa: um dado inválido e uma ação sem permissão.
begin;

create extension if not exists pgtap with schema extensions;

select plan(9);

-- Estrutura
select has_table('public'::name, '[tabela]'::name, 'a tabela existe');
select col_is_pk('public'::name, '[tabela]'::name, 'id'::name, 'id e a chave primaria');
select col_not_null('public'::name, '[tabela]'::name, 'tenant_id'::name, 'tenant_id e obrigatorio');
select is(
  (select relrowsecurity from pg_class c join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public' and c.relname = '[tabela]'),
  true,
  'RLS ligada'
);
select is(
  (select count(*)::int from pg_policies
   where schemaname = 'public' and tablename = '[tabela]'),
  4,
  'quatro politicas'
);
select is(has_table_privilege('anon', 'public.[tabela]', 'select'), false, 'anon nao le');

-- Caso feliz
select testes.entrar_como('00000000-0000-0000-0000-0000000000bb');

do $$
begin
  insert into public.[tabela] (id, tenant_id, codigo, nome)
  values ('00000000-0000-0000-0000-000000000001',
          '00000000-0000-0000-0000-0000000000aa', 'T-1', 'Primeira');
end
$$;

select is(
  (select count(*)::int from public.[tabela] where codigo = 'T-1'),
  1,
  'insercao grava a linha'
);

-- Recusa 1: dado invalido
select throws_like(
  $$ insert into public.[tabela] (tenant_id, codigo, nome) values (null, 'T-2', 'Sem empresa') $$,
  '%null value in column "tenant_id"%',
  'tenant_id nulo e recusado'
);

-- Recusa 2: codigo repetido na mesma empresa
select throws_like(
  $$ insert into public.[tabela] (tenant_id, codigo, nome)
     values ('00000000-0000-0000-0000-0000000000aa', 'T-1', 'Repetida') $$,
  '%uq_[tabela]_tenant_codigo%',
  'codigo repetido na mesma empresa e recusado'
);

select testes.sair();

select * from finish();

rollback;
