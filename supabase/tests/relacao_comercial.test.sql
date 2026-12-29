-- E101 — relacao_comercial
begin;

create extension if not exists pgtap;

select plan(20);

select has_table('public', 'relacao_comercial', 'tabela relacao_comercial existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'relacao_comercial'),
  23, 'colunas do contrato, a de empresa e as padrão');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.relacao_comercial'::regclass and contype = 'c'),
  array['ck_relacao_comercial_datas', 'ck_relacao_comercial_json',
        'ck_relacao_comercial_numeros'],
  'as três restrições de regra do plano');

select has_index('public', 'relacao_comercial', 'uq_relacao_comercial_importador_id_fornecedor_id',
                 'o par importador x fornecedor é único');

select has_index('public', 'relacao_comercial', 'idx_relacao_comercial_fornecedor_id',
                 'índice por fornecedor');

select has_index('public', 'relacao_comercial', 'idx_relacao_comercial_fonte_principal_id',
                 'índice por fonte principal');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'relacao_comercial'),
  2, 'duas políticas: a de empresa e a de leitura');

select ok(
  has_table_privilege('authenticated', 'public.relacao_comercial', 'select')
  and not has_table_privilege('authenticated', 'public.relacao_comercial', 'insert')
  and not has_table_privilege('authenticated', 'public.relacao_comercial', 'update')
  and not has_table_privilege('authenticated', 'public.relacao_comercial', 'delete'),
  'authenticated só lê: quem recalcula é a função da E188');

select ok(
  not has_table_privilege('anon', 'public.relacao_comercial', 'select'),
  'anon não lê');

-- O par do estudo: XBZ e Yiwu Higift, com a fonte wmb52.
select set_config('e101.tenant', testes.criar_empresa('Empresa Teste E101')::text, false);

select testes.entrar_como_servico();

select set_config('e101.pais',
  (select id::text from public.pais where codigo_iso2 = 'CN'), false);

insert into public.fonte_dados (id, codigo, prioridade, nome, categoria, tipo, paga, configuracao)
values ('00000000-0000-4000-8000-000000000079', 'wmb52', 1, '52wmb de teste E101',
        'embarques', 'arquivo', false, '{}'::jsonb);

insert into public.importador_nacional (id, tenant_id, codigo, nome_comercial, papel)
values ('00000000-0000-4000-8000-000000000078', current_setting('e101.tenant')::uuid,
        'IMPN-E101-1', 'XBZ Importadora de teste', 'fornecedor_atual');

insert into public.fornecedor_exterior (id, tenant_id, codigo, nome_en, origem, pais_id)
values ('00000000-0000-4000-8000-000000000077', current_setting('e101.tenant')::uuid,
        'FOR-E101-0001', 'Yiwu Higift Co., Ltd.', 'marketplace', current_setting('e101.pais')::uuid);

select lives_ok(
  format($insert$
    insert into public.relacao_comercial (tenant_id, importador_id, fornecedor_id,
             primeiro_embarque, ultimo_embarque, qtd_embarques, peso_total_kg, valor_total_usd,
             participacao_embarques_pct, participacao_valor_pct, ncms_principais, portos_origem,
             serie_mensal, fontes, fonte_principal_id, contagem_por_fonte, ativa_ultimos_12m)
    values (%L, '00000000-0000-4000-8000-000000000078', '00000000-0000-4000-8000-000000000077',
            '2024-01-15', '2025-06-30', 1242, 18720.500, 45678.90, 74.73, 61.20,
            '[{"ncm":"39241000","embarques":120,"peso":1800.5,"valor":9000.00}]'::jsonb,
            '["NINGBO"]'::jsonb,
            '[{"mes":"2025-06","embarques":12,"peso":180.5,"valor":900.00}]'::jsonb,
            '{wmb52}', '00000000-0000-4000-8000-000000000079', '{"wmb52": 1242}'::jsonb, true)
  $insert$, current_setting('e101.tenant')::uuid),
  'o par XBZ e Yiwu Higift do estudo entra');

select is(
  (select contagem_por_fonte from public.relacao_comercial),
  '{"wmb52": 1242}'::jsonb, 'a contagem por fonte guarda o número de cada fonte lado a lado');

select is(
  (select fontes from public.relacao_comercial),
  array['wmb52'], 'fontes lista o código da fonte');

select throws_ok(
  format($insert$
    insert into public.relacao_comercial (tenant_id, importador_id, fornecedor_id)
    values (%L, '00000000-0000-4000-8000-000000000078', '00000000-0000-4000-8000-000000000077')
  $insert$, current_setting('e101.tenant')::uuid),
  '23505', 'duplicate key value violates unique constraint "uq_relacao_comercial_importador_id_fornecedor_id"',
  'recusa o mesmo par de novo');

-- Recusas de domínio com um par novo para cada, sem depender da unicidade.
insert into public.importador_nacional (id, tenant_id, codigo, nome_comercial, papel)
values ('00000000-0000-4000-8000-000000000076', current_setting('e101.tenant')::uuid,
        'IMPN-E101-2', 'Segundo importador de teste', 'concorrente');

insert into public.fornecedor_exterior (id, tenant_id, codigo, nome_en, origem, pais_id)
values ('00000000-0000-4000-8000-000000000075', current_setting('e101.tenant')::uuid,
        'FOR-E101-0002', 'Outro fornecedor de teste', 'marketplace', current_setting('e101.pais')::uuid);

select throws_ok(
  format($insert$
    insert into public.relacao_comercial (tenant_id, importador_id, fornecedor_id, participacao_valor_pct)
    values (%L, '00000000-0000-4000-8000-000000000076', '00000000-0000-4000-8000-000000000075', 120)
  $insert$, current_setting('e101.tenant')::uuid),
  '23514', null, 'recusa participação de valor acima de 100');

select throws_ok(
  format($insert$
    insert into public.relacao_comercial (tenant_id, importador_id, fornecedor_id, serie_mensal)
    values (%L, '00000000-0000-4000-8000-000000000076', '00000000-0000-4000-8000-000000000075',
            '{}'::jsonb)
  $insert$, current_setting('e101.tenant')::uuid),
  '23514', null, 'recusa série mensal que não é lista');

select throws_ok(
  format($insert$
    insert into public.relacao_comercial (tenant_id, importador_id, fornecedor_id,
             primeiro_embarque, ultimo_embarque)
    values (%L, '00000000-0000-4000-8000-000000000076', '00000000-0000-4000-8000-000000000075',
            '2025-01-01', '2024-01-01')
  $insert$, current_setting('e101.tenant')::uuid),
  '23514', null, 'recusa último embarque anterior ao primeiro');

select throws_ok(
  format($insert$
    insert into public.relacao_comercial (tenant_id, importador_id, fornecedor_id, qtd_embarques)
    values (%L, '00000000-0000-4000-8000-000000000076', '00000000-0000-4000-8000-000000000075', -1)
  $insert$, current_setting('e101.tenant')::uuid),
  '23514', null, 'recusa quantidade negativa de embarques');

-- Comprador lê e não grava; administrador também não.
select testes.sair();

select set_config('e101.comprador', testes.criar_usuario(
  'buyer.e101@exemplo.test', 'buyer', current_setting('e101.tenant')::uuid)::text, false);

select testes.sair();

select testes.entrar_como(current_setting('e101.comprador')::uuid);

select is(
  (select count(*)::int from public.relacao_comercial),
  1, 'comprador lê a linha do par');

select throws_ok(
  format($insert$
    insert into public.relacao_comercial (tenant_id, importador_id, fornecedor_id)
    values (%L, '00000000-0000-4000-8000-000000000076', '00000000-0000-4000-8000-000000000075')
  $insert$, current_setting('e101.tenant')::uuid),
  '42501', null, 'comprador não insere: a camada ouro é da função da E188');

select testes.sair();

select set_config('e101.admin', testes.criar_usuario(
  'admin.e101@exemplo.test', 'admin', current_setting('e101.tenant')::uuid)::text, false);

select testes.sair();

select testes.entrar_como(current_setting('e101.admin')::uuid);

select throws_ok(
  'update public.relacao_comercial set qtd_embarques = 1',
  '42501', null, 'administrador também não altera à mão');

select * from finish();
rollback;
