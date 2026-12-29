-- E103 — homologacao_anatel
begin;

create extension if not exists pgtap;

select plan(21);

select has_table('public', 'homologacao_anatel', 'tabela homologacao_anatel existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'homologacao_anatel'),
  20, '14 colunas do contrato e as 6 padrão, sem cancelamento');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.homologacao_anatel'::regclass
      and contype in ('c', 'u')),
  array['ck_homologacao_anatel_cnpj',
        'ck_homologacao_anatel_fabricante',
        'uq_homologacao_anatel_numero_homologacao'],
  'as três restrições de regra do plano');

select is(
  (select array_agg(indexname::text order by indexname collate "C") from pg_indexes
    where schemaname = 'public' and tablename = 'homologacao_anatel'),
  array['homologacao_anatel_pkey',
        'idx_homologacao_anatel_fabricante_nome_trgm',
        'idx_homologacao_anatel_fornecedor_id',
        'idx_homologacao_anatel_importador_id',
        'idx_homologacao_anatel_solicitante_cnpj',
        'idx_homologacao_anatel_tenant_id',
        'uq_homologacao_anatel_numero_homologacao'],
  'a chave primária, os quatro índices do passo 5, o de tenant e a unicidade');

select ok(
  (select indexdef like '%gin%' and indexdef like '%trgm%' from pg_indexes
    where schemaname = 'public' and tablename = 'homologacao_anatel'
      and indexname = 'idx_homologacao_anatel_fabricante_nome_trgm'),
  'o índice de nome do fabricante é de trigramas');

select is(
  (select array_agg(policyname::text order by policyname collate "C") from pg_policies
    where schemaname = 'public' and tablename = 'homologacao_anatel'),
  array['homologacao_anatel_leitura', 'tenant_isolation_homologacao_anatel'],
  'as duas políticas do plano');

select ok(
  has_table_privilege('authenticated', 'public.homologacao_anatel', 'select')
  and not has_table_privilege('authenticated', 'public.homologacao_anatel', 'insert')
  and not has_table_privilege('authenticated', 'public.homologacao_anatel', 'update')
  and not has_table_privilege('authenticated', 'public.homologacao_anatel', 'delete')
  and not has_table_privilege('anon', 'public.homologacao_anatel', 'select'),
  'authenticated só lê e anon não lê');

select ok(
  (select relrowsecurity from pg_class where oid = 'public.homologacao_anatel'::regclass),
  'a RLS está ligada');

select ok(
  (select count(*) from pg_description d
     join pg_class c on c.oid = d.objoid
     join pg_attribute a on a.attrelid = c.oid and a.attnum = d.objsubid
    where c.oid = 'public.homologacao_anatel'::regclass and d.description is not null) >= 9,
  'os comentários dizem de qual coluna do arquivo da Anatel cada campo vem');

-- ------------------------------------------------------------------ dados
select testes.sair();

select set_config('e103.tenant', testes.criar_empresa('Empresa Teste E103')::text, false);
select set_config('e103.outra', testes.criar_empresa('Outra Empresa E103')::text, false);
select set_config('e103.pais',
  (select id::text from public.pais where codigo_iso2 = 'CN'), false);

select testes.entrar_como_servico();

insert into public.fornecedor_exterior
  (id, tenant_id, codigo, nome_en, origem, pais_id, cidade, produtos_principais)
values
  ('00000000-0000-4000-8000-000000000103', current_setting('e103.tenant')::uuid,
   'FOR-E103-0001', 'Dongguan Chuangyizhe Technology Co., Ltd.', 'marketplace',
   current_setting('e103.pais')::uuid, 'Dongguan', array['carregador indutivo']);

select testes.sair();

select set_config('e103.comprador', testes.criar_usuario(
  'buyer.e103@exemplo.test', 'buyer', current_setting('e103.tenant')::uuid)::text, false);
select set_config('e103.leitor', testes.criar_usuario(
  'viewer.e103@exemplo.test', 'viewer', current_setting('e103.tenant')::uuid)::text, false);
select set_config('e103.forasteiro', testes.criar_usuario(
  'fora.e103@exemplo.test', 'buyer', current_setting('e103.outra')::uuid)::text, false);

-- O conector grava com a chave de serviço.
select testes.entrar_como_servico();

select lives_ok(
  format($sql$
    insert into public.homologacao_anatel
      (tenant_id, numero_homologacao, data_homologacao, solicitante_cnpj,
       solicitante_nome, fabricante_nome, fabricante_pais, modelo, tipo_produto,
       fornecedor_id)
    values (%L, '133602618100', date '2026-12-15', '01863445000168',
            'LIU JIAPEI PRESENTES LTDA', 'Dongguan Chuangyizhe Technology Co., Ltd.',
            'China', '04061/CLWXC008', 'Carregador indutivo para celular', %L)
  $sql$, current_setting('e103.tenant'),
        '00000000-0000-4000-8000-000000000103'),
  'o conector grava a homologação da Liu Jiapei');

select lives_ok(
  format($sql$
    insert into public.homologacao_anatel
      (tenant_id, numero_homologacao, data_homologacao, solicitante_cnpj,
       solicitante_nome, fabricante_nome, fabricante_pais, modelo, tipo_produto)
    values (%L, '133212618100', date '2026-12-10', '01863445000168',
            'LIU JIAPEI PRESENTES LTDA', 'Dongguan Chuangyizhe Technology Co., Ltd.',
            'China', '04363/CLKG01', 'Carregador indutivo para celular')
  $sql$, current_setting('e103.tenant')),
  'a segunda homologação do mesmo fabricante entra');

select is(
  (select count(*)::int from public.homologacao_anatel
    where fabricante_nome % 'Dongguan Chuangyizhe Technology'),
  2, 'a busca por semelhança de nome devolve as duas linhas');

select throws_ok(
  format($sql$
    insert into public.homologacao_anatel
      (tenant_id, numero_homologacao, solicitante_cnpj, fabricante_nome)
    values (%L, '133602618100', '01863445000168', 'Outro Fabricante')
  $sql$, current_setting('e103.tenant')),
  '23505', null, 'número de homologação repetido é recusado');

select throws_ok(
  format($sql$
    insert into public.homologacao_anatel
      (tenant_id, numero_homologacao, solicitante_cnpj, fabricante_nome)
    values (%L, '133702618100', '01.863.445/0001-68', 'Outro Fabricante')
  $sql$, current_setting('e103.tenant')),
  '23514', null, 'CNPJ com pontuação é recusado');

select throws_ok(
  format($sql$
    insert into public.homologacao_anatel
      (tenant_id, numero_homologacao, solicitante_cnpj, fabricante_nome)
    values (%L, '133802618100', '01863445000168', '   ')
  $sql$, current_setting('e103.tenant')),
  '23514', null, 'nome do fabricante em branco é recusado');

select testes.sair();

-- O comprador lê mas não grava.
select testes.entrar_como(current_setting('e103.comprador')::uuid);

select is(
  (select count(*)::int from public.homologacao_anatel),
  2, 'o comprador da empresa lê as duas homologações');

select throws_ok(
  format($sql$
    insert into public.homologacao_anatel
      (numero_homologacao, solicitante_cnpj, fabricante_nome)
    values ('139902618100', '01863445000168', 'Outro Fabricante')
  $sql$),
  '42501', null, 'comprador não insere: gravação é do conector');

select throws_ok(
  $sql$
    update public.homologacao_anatel
       set fornecedor_id = null
     where numero_homologacao = '133602618100'
  $sql$,
  '42501', null, 'comprador não altera o vínculo com o fabricante');

select is(
  (select fornecedor_id from public.homologacao_anatel
    where numero_homologacao = '133602618100'),
  '00000000-0000-4000-8000-000000000103'::uuid,
  'o vínculo com o fabricante continua o mesmo');

select testes.sair();

-- O usuário de outra empresa não lê.
select testes.entrar_como(current_setting('e103.forasteiro')::uuid);

select is(
  (select count(*)::int from public.homologacao_anatel),
  0, 'usuário de outra empresa não lê homologação alguma');

select testes.sair();

-- O leitor da empresa lê.
select testes.entrar_como(current_setting('e103.leitor')::uuid);

select is(
  (select count(*)::int from public.homologacao_anatel
    where numero_homologacao in ('133602618100', '133212618100')),
  2, 'o leitor da empresa lê as duas homologações');

select testes.sair();

select * from finish();
rollback;
