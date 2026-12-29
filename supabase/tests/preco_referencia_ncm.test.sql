-- E104 — preco_referencia_ncm
begin;

create extension if not exists pgtap;

select plan(19);

select has_table('public', 'preco_referencia_ncm', 'tabela preco_referencia_ncm existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'preco_referencia_ncm'),
  21, '16 colunas do contrato, o id e as 4 padrão, sem cancelamento');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.preco_referencia_ncm'::regclass
      and contype in ('c', 'u')),
  array['ck_preco_referencia_ncm_mes',
        'ck_preco_referencia_ncm_ncm',
        'ck_preco_referencia_ncm_numeros',
        'ck_preco_referencia_ncm_origem',
        'uq_preco_referencia_ncm_chave'],
  'as cinco restrições de regra do plano');

select ok(
  (select indnullsnotdistinct from pg_index
    where indexrelid = 'public.uq_preco_referencia_ncm_chave'::regclass),
  'a unicidade de sete colunas trata nulo como igual');

select is(
  (select count(*)::int from pg_attribute
    where attrelid = 'public.preco_referencia_ncm'::regclass and attgenerated <> ''),
  0, 'os preços médios não são colunas geradas');

select is(
  (length(pg_get_constraintdef(oid)) - length(replace(pg_get_constraintdef(oid), '''', ''))) / 2,
  4, 'o domínio de origem tem os quatro valores do contrato')
  from pg_constraint where conname = 'ck_preco_referencia_ncm_origem';

select has_index('public', 'preco_referencia_ncm',
                 'idx_preco_referencia_ncm_ncm_codigo_ano_mes',
                 'índice por NCM e mês');

select is(
  (select array_agg(policyname::text order by policyname collate "C") from pg_policies
    where schemaname = 'public' and tablename = 'preco_referencia_ncm'),
  array['preco_referencia_ncm_leitura', 'tenant_isolation_preco_referencia_ncm'],
  'as duas políticas do plano');

select ok(
  has_table_privilege('authenticated', 'public.preco_referencia_ncm', 'select')
  and not has_table_privilege('authenticated', 'public.preco_referencia_ncm', 'insert')
  and not has_table_privilege('authenticated', 'public.preco_referencia_ncm', 'update')
  and not has_table_privilege('authenticated', 'public.preco_referencia_ncm', 'delete')
  and not has_table_privilege('anon', 'public.preco_referencia_ncm', 'select'),
  'authenticated só lê e anon não lê');

-- ------------------------------------------------------------------ dados
select testes.sair();

select set_config('e104.tenant', testes.criar_empresa('Empresa Teste E104')::text, false);
select set_config('e104.outra', testes.criar_empresa('Outra Empresa E104')::text, false);
select set_config('e104.pais',
  (select id::text from public.pais where codigo_iso2 = 'CN'), false);

select set_config('e104.comprador', testes.criar_usuario(
  'buyer.e104@exemplo.test', 'buyer', current_setting('e104.tenant')::uuid)::text, false);
select set_config('e104.leitor', testes.criar_usuario(
  'viewer.e104@exemplo.test', 'viewer', current_setting('e104.tenant')::uuid)::text, false);
select set_config('e104.forasteiro', testes.criar_usuario(
  'fora.e104@exemplo.test', 'buyer', current_setting('e104.outra')::uuid)::text, false);

-- O conector grava com a chave de serviço.
select testes.entrar_como_servico();

select lives_ok(
  format($sql$
    insert into public.preco_referencia_ncm
      (tenant_id, ncm_codigo, pais_origem_id, ano_mes, valor_fob_usd,
       peso_liquido_kg, preco_medio_kg_usd, origem)
    values (%L, '42029200', %L, date '2026-11-01', 100000, 40000, 2.5, 'comexstat')
  $sql$, current_setting('e104.tenant'), current_setting('e104.pais')),
  'o conector grava o preço do NCM das bolsas e mochilas');

select throws_ok(
  format($sql$
    insert into public.preco_referencia_ncm
      (tenant_id, ncm_codigo, pais_origem_id, ano_mes, valor_fob_usd, origem)
    values (%L, '42029200', %L, date '2026-11-01', 999, 'comexstat')
  $sql$, current_setting('e104.tenant'), current_setting('e104.pais')),
  '23505', null,
  'a mesma chave com via, uf e urf nulos é recusada: nulo é igual a nulo');

select throws_ok(
  format($sql$
    insert into public.preco_referencia_ncm
      (tenant_id, ncm_codigo, pais_origem_id, ano_mes, via, origem)
    values (%L, '42029200', %L, date '2026-11-15', 'maritima', 'comexstat')
  $sql$, current_setting('e104.tenant'), current_setting('e104.pais')),
  '23514', null, 'ano_mes com dia 15 é recusado');

select throws_ok(
  format($sql$
    insert into public.preco_referencia_ncm
      (tenant_id, ncm_codigo, pais_origem_id, ano_mes, via, origem)
    values (%L, '4202.92.00', %L, date '2026-11-01', 'aerea', 'comexstat')
  $sql$, current_setting('e104.tenant'), current_setting('e104.pais')),
  '23514', null, 'NCM com ponto é recusado');

select throws_ok(
  format($sql$
    insert into public.preco_referencia_ncm
      (tenant_id, ncm_codigo, pais_origem_id, ano_mes, via, origem)
    values (%L, '42029200', %L, date '2026-11-01', 'rodoviaria', 'estimado')
  $sql$, current_setting('e104.tenant'), current_setting('e104.pais')),
  '23514', null, 'origem fora dos quatro valores é recusada');

select throws_ok(
  format($sql$
    insert into public.preco_referencia_ncm
      (tenant_id, ncm_codigo, pais_origem_id, ano_mes, via, valor_fob_usd, origem)
    values (%L, '42029200', %L, date '2026-11-01', 'fluvial', -1, 'comexstat')
  $sql$, current_setting('e104.tenant'), current_setting('e104.pais')),
  '23514', null, 'valor FOB negativo é recusado');

select testes.sair();

-- O comprador lê mas não grava.
select testes.entrar_como(current_setting('e104.comprador')::uuid);

select is(
  (select count(*)::int from public.preco_referencia_ncm),
  1, 'o comprador da empresa lê o preço de referência');

select throws_ok(
  format($sql$
    insert into public.preco_referencia_ncm
      (ncm_codigo, pais_origem_id, ano_mes, via, origem)
    values ('42029200', %L, date '2026-10-01', 'aerea', 'comexstat')
  $sql$, current_setting('e104.pais')),
  '42501', null, 'comprador não insere: gravação é do conector');

select testes.sair();

select testes.entrar_como(current_setting('e104.forasteiro')::uuid);

select is(
  (select count(*)::int from public.preco_referencia_ncm),
  0, 'usuário de outra empresa não lê preço algum');

select testes.sair();

select testes.entrar_como(current_setting('e104.leitor')::uuid);

select is(
  (select ncm_codigo from public.preco_referencia_ncm where via is null),
  '42029200', 'o leitor da empresa lê o preço do NCM');

select testes.sair();

select * from finish();
rollback;
