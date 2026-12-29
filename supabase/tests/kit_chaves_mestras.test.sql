begin;
create extension if not exists pgtap;
select plan(20);

-- 1. As duas tabelas do contrato existem, com RLS e chave primaria
select has_table('public', 'chave_mestra_registro', 'chave_mestra_registro existe');
select has_table('public', 'chave_mestra_alvo', 'chave_mestra_alvo existe');

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
      and c.relname in ('chave_mestra_registro', 'chave_mestra_alvo')),
  2, 'as duas tabelas do catalogo tem RLS ligada');

select col_is_pk('public', 'chave_mestra_registro', 'entidade', 'registro e chaveado por entidade');
select col_is_pk('public', 'chave_mestra_alvo', 'tabela', 'alvo e chaveado por tabela');

-- 2. O catalogo: nove entidades, com a coluna certa em cada uma
select is((select count(*)::int from public.chave_mestra_registro), 9,
          'o catalogo tem as nove entidades do dono');

select is(
  (select count(*)::int
     from (values
       ('empresa',        'singu_empresa_id',        'Singu'),
       ('contato',        'singu_contato_id',        'Singu'),
       ('fornecedor',     'singu_fornecedor_id',     'Singu'),
       ('transportadora', 'singu_transportadora_id', 'Singu'),
       ('cliente',        'cnpj',                    'Singu'),
       ('produto',        'gifts_produto_id',        'Gifts'),
       ('variante',       'gifts_variante_id',       'Gifts'),
       ('tecnica',        'gifts_tecnica_id',        'Gifts'),
       ('colaborador',    'dp_colaborador_id',       'DP V3')
     ) as e(entidade, coluna, dono)
     join public.chave_mestra_registro r
       on r.entidade = e.entidade and r.coluna = e.coluna and r.dono = e.dono),
  9, 'as nove colunas e os donos batem com a tabela do contrato');

select is(
  (select count(*)::int from public.chave_mestra_registro
    where tipo not in ('uuid', 'text') or comentario = ''), 0,
  'todo registro tem tipo uuid/text e comentario');

-- O CNPJ do dono e alfanumerico (IN RFB 2.229/2024): a chave nao pode ser uuid.
select ok(
  (select tipo = 'text' from public.chave_mestra_registro where entidade = 'cliente'),
  'a chave do cliente e texto (CNPJ alfanumerico), nao uuid');

-- 3. So o que as etapas ja entregues declararam: nenhuma tabela inexistente
-- pode estar declarada, senao chaves_mestras_aplicar devolveria tabela_inexistente.
select is(
  (select count(*)::int from public.chave_mestra_alvo a
    where to_regclass(a.tabela) is null), 0,
  'todo alvo declarado aponta para tabela existente');

-- 4. Motor do catalogo
select has_function('public', 'chaves_mestras_aplicar', array[]::text[], 'chaves_mestras_aplicar existe');
select has_function('public', 'chaves_sem_dono', array[]::text[], 'chaves_sem_dono existe');
select has_view('public', 'vw_chaves_sem_dono', 'a view do relatorio existe');

select is(
  (select count(*)::int from public.vw_chaves_sem_dono
    where tabela not in (select tabela from public.chave_mestra_alvo)), 0,
  'o relatorio so lista alvo declarado');

-- 5. O alvo exige tabela qualificada e entidade do catalogo
select throws_ok(
  $$ insert into public.chave_mestra_alvo (tabela, entidade) values ('produto', 'produto') $$,
  '23514', null,
  'alvo sem schema (public.) e recusado');

select throws_ok(
  $$ insert into public.chave_mestra_alvo (tabela, entidade) values ('public.x', 'inexistente') $$,
  '23503', null,
  'entidade fora das nove e recusada pela FK');

-- 6. O app nao opera o catalogo: quem declara e aplica e service_role
select testes.entrar_como('00000000-0000-0000-0000-0000000000e2');

select throws_ok(
  $$ insert into public.chave_mestra_registro (entidade, coluna, tipo, dono, comentario)
     values ('x', 'x_id', 'uuid', 'Singu', 'x') $$,
  '42501', null,
  'authenticated nao insere no catalogo');

select throws_ok(
  $$ insert into public.chave_mestra_alvo (tabela, entidade) values ('public.clientes', 'cliente') $$,
  '42501', null,
  'authenticated nao declara alvo');

-- Sem GRANT de SELECT, a recusa e na leitura: o app nao descobre nem o nome
-- das entidades do dono (42501, nao zero linha).
select throws_ok(
  $$ select count(*) from public.chave_mestra_registro $$,
  '42501', null,
  'authenticated nao le o catalogo (nem zero linha: recusa de privilegio)');

select throws_ok(
  $$ select public.chaves_mestras_aplicar() $$,
  '42501', null,
  'authenticated nao aplica chave (so service_role)');

select testes.sair();

select * from finish();
rollback;
