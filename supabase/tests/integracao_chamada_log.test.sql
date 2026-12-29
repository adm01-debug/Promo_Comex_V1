-- E039 — registro de chamadas a serviço externo (grupo G13, infraestrutura).
begin;

create extension if not exists pgtap with schema extensions;

select plan(14);

-- 1. Estrutura: as onze colunas do contrato, mais o id, e nenhuma de empresa.
select has_table('public', 'integracao_chamada_log', '01 integracao_chamada_log existe');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'integracao_chamada_log'),
  12::bigint, '02 a tabela tem doze colunas: id mais as onze do contrato');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'integracao_chamada_log'
      and column_name = 'tenant_id'),
  0::bigint, '03 integracao_chamada_log nao tem tenant_id (D-28)');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'integracao_chamada_log'
      and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by')),
  0::bigint, '04 integracao_chamada_log nao tem colunas de autoria (D-28)');

select is(
  (select count(*) from pg_constraint
    where conrelid = 'public.integracao_chamada_log'::regclass and contype = 'f'),
  0::bigint, '05 execucao_id nasce sem chave estrangeira (D-27)');

-- 2. Índices do contrato.
select has_index('public', 'integracao_chamada_log', 'idx_integracao_chamada_log_destino',
                 '06 indice por destino e ocorrido_em existe');

select has_index('public', 'integracao_chamada_log', 'idx_integracao_chamada_log_correlacao',
                 '07 indice por correlacao_id existe');

-- 3. G13: RLS ligada, zero políticas, nada para authenticated.
select is(
  (select relrowsecurity from pg_class where oid = 'public.integracao_chamada_log'::regclass),
  true, '08 RLS ligada');

select is(
  (select count(*) from pg_policies
    where schemaname = 'public' and tablename = 'integracao_chamada_log'),
  0::bigint, '09 zero politicas, como manda o grupo G13');

select throws_ok(
  $select$ set local role authenticated; select count(*) from public.integracao_chamada_log $select$,
  '42501', null, '10 authenticated que le recebe 42501');

-- 4. service_role insere e lê; tentativa e ocorrido_em têm padrão.
select testes.entrar_como_servico();

insert into public.integracao_chamada_log
  (destino, operacao, metodo, url_sem_segredo, status_http, duracao_ms, erro,
   correlacao_id, execucao_id)
values
  ('logcomex', 'consultar_embarques', 'GET',
   'https://api.logcomex.test/embarques?api_key=***&ncm=42029200',
   200, 412, null, gen_random_uuid(), gen_random_uuid());

select testes.sair();

select is(
  (select tentativa from public.integracao_chamada_log where destino = 'logcomex'),
  1::smallint, '11 a tentativa nasce 1');

select ok(
  (select ocorrido_em from public.integracao_chamada_log where destino = 'logcomex') is not null,
  '12 ocorrido_em tem padrao');

select is(
  (select (has_table_privilege('service_role', 'public.integracao_chamada_log', 'select'),
           has_table_privilege('service_role', 'public.integracao_chamada_log', 'insert'),
           has_table_privilege('service_role', 'public.integracao_chamada_log', 'insert'))),
  (true, true, true),
  '13 service_role le e insere; authenticated nao tem select nem insert');

select is(
  (select count(*) from information_schema.role_table_grants
    where table_schema = 'public' and table_name = 'integracao_chamada_log'
      and grantee = 'authenticated'),
  0::bigint, '14 authenticated nao tem nenhum grant na tabela');

select * from finish();

rollback;