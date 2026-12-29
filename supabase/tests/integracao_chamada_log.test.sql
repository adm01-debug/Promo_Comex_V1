-- E223 — integracao_chamada_log: G13 ja a criou na E039. Aqui so se confere o
-- que a etapa de log promete, e uma coluna ganha o CHECK de esquema de URL.
begin;

create extension if not exists pgtap with schema extensions;

select plan(19);

-- 1. Estrutura (criada na E039, contrato dados_01 partes B e C).
select has_table('public', 'integracao_chamada_log', '01 integracao_chamada_log existe');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'integracao_chamada_log'),
  12::bigint, '02 a tabela tem id mais as onze colunas do contrato');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'integracao_chamada_log'
      and column_name in ('tenant_id', 'created_at', 'updated_at')),
  0::bigint, '03 a tabela nao tem tenant_id nem carimbos de autoria');

select is(
  (select count(*) from pg_policies where schemaname = 'public' and tablename = 'integracao_chamada_log'),
  0::bigint, '04 a tabela nao tem politica');

select is(
  (select relrowsecurity from pg_class where oid = 'public.integracao_chamada_log'::regclass),
  true, '05 a RLS esta ligada');

select ok(
  has_table_privilege('anon', 'public.integracao_chamada_log', 'SELECT') = false
  and has_table_privilege('authenticated', 'public.integracao_chamada_log', 'SELECT') = false,
  '06 nem anon nem authenticated leem a tabela');

select ok(
  has_table_privilege('service_role', 'public.integracao_chamada_log', 'INSERT')
  and has_table_privilege('authenticated', 'public.integracao_chamada_log', 'INSERT') = false,
  '07 service_role grava e authenticated nao');

select ok(
  exists (select 1 from pg_indexes
           where schemaname = 'public' and tablename = 'integracao_chamada_log'
             and indexname = 'idx_integracao_chamada_log_destino'
             and indexdef like '%ocorrido_em DESC%'),
  '08 o indice do contrato ordena ocorrido_em decrescente');

select ok(
  exists (select 1 from pg_indexes
           where schemaname = 'public' and tablename = 'integracao_chamada_log'
             and indexname = 'idx_integracao_chamada_log_correlacao'),
  '09 existe o indice por correlacao_id');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'integracao_chamada_log'
      and column_name = 'execucao_id'),
  1::bigint, '10 execucao_id existe');

-- 2. Restricoes de coluna.
select lives_ok(
  $$insert into public.integracao_chamada_log
      (destino, operacao, metodo, url_sem_segredo, status_http, duracao_ms, correlacao_id)
    values ('singu', 'listar_fornecedores', 'GET', 'https://api.singu.test/f?api_key=***', 200, 42,
            gen_random_uuid())$$,
  '11 uma chamada bem-sucedida pode ser gravada');

select throws_ok(
  $$insert into public.integracao_chamada_log
      (destino, operacao, metodo, url_sem_segredo, tentativa)
    values ('singu', 'x', 'GET', 'https://api.singu.test/x', 0)$$,
  '23514', null,
  '12 tentativa comeca em 1: zero e recusado');

select throws_ok(
  $$insert into public.integracao_chamada_log
      (destino, operacao, metodo, url_sem_segredo, status_http)
    values ('singu', 'x', 'GET', 'https://api.singu.test/x', 999)$$,
  '23514', null,
  '13 status_http fora de 100 a 599 e recusado');

select throws_ok(
  $$insert into public.integracao_chamada_log
      (destino, operacao, metodo, url_sem_segredo, erro)
    values ('singu', 'x', 'GET', 'https://api.singu.test/x', repeat('e', 501))$$,
  '23514', null,
  '14 erro acima de 500 caracteres e recusado');

select throws_ok(
  $$insert into public.integracao_chamada_log
      (destino, operacao, metodo, url_sem_segredo)
    values ('singu', 'x', 'GET', 'api.singu.test/x')$$,
  '23514', null,
  '15 url sem esquema e recusada');

-- 3. Recusa da sessao autenticada: sem politica, nada passa para `authenticated`.
select testes.entrar_como('00000000-0000-0000-0000-0000000000c3');

select throws_ok(
  $$select count(*) from public.integracao_chamada_log$$,
  '42501', null,
  '16 authenticated nao le a tabela');

select throws_ok(
  $$update public.integracao_chamada_log set destino = 'outro'$$,
  '42501', null,
  '17 authenticated nao altera a linha gravada');

select throws_ok(
  $$delete from public.integracao_chamada_log$$,
  '42501', null,
  '18 authenticated nao apaga a linha gravada');

select throws_ok(
  $$insert into public.integracao_chamada_log
      (destino, operacao, metodo, url_sem_segredo)
    values ('singu', 'x', 'GET', 'https://api.singu.test/x')$$,
  '42501', null,
  '19 authenticated nao grava na tabela');

select testes.sair();

select * from finish();

rollback;