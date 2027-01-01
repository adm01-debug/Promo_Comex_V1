-- E168 - gerar_codigo, codigo_sequencia e o gatilho z_gerar_codigo.
-- Contrato: plano/etapas/F12_banco_funcoes_e_visoes.md (E168).
begin;
create extension if not exists pgtap;

select plan(37);

-- ------------------------------------------------------------------
-- Estrutura.
-- ------------------------------------------------------------------
select has_table('public', 'codigo_sequencia', 'tabela codigo_sequencia existe');
select has_column('public', 'codigo_sequencia', 'tenant_id', 'codigo_sequencia tem tenant_id');
select has_column('public', 'codigo_sequencia', 'prefixo', 'codigo_sequencia tem prefixo');
select has_column('public', 'codigo_sequencia', 'ano', 'codigo_sequencia tem ano');
select has_column('public', 'codigo_sequencia', 'ultimo', 'codigo_sequencia tem ultimo');
select ok(
  exists (select 1 from pg_constraint
    where conrelid = 'public.codigo_sequencia'::regclass
      and conname = 'uq_codigo_sequencia'
      and contype = 'u'
      and pg_get_constraintdef(oid) like '%UNIQUE NULLS NOT DISTINCT (tenant_id, prefixo, ano)%'),
  'uq_codigo_sequencia existe (sem repetir empresa, prefixo e ano)');

select ok(
  (select relrowsecurity from pg_class where oid = 'public.codigo_sequencia'::regclass),
  'RLS ligada em codigo_sequencia');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'codigo_sequencia'),
  0, 'codigo_sequencia sem politica (so as funcoes de codigo chegam nela)');

select ok(
  not has_table_privilege('authenticated', 'public.codigo_sequencia', 'select')
  and not has_table_privilege('authenticated', 'public.codigo_sequencia', 'insert')
  and not has_table_privilege('authenticated', 'public.codigo_sequencia', 'update'),
  'authenticated nao le nem altera codigo_sequencia');

select has_function('public', 'gerar_codigo', array['text'], 'gerar_codigo(prefixo) existe');
select has_function('public', 'gerar_codigo_da_empresa', array['text', 'uuid'],
  'gerar_codigo_da_empresa(prefixo, tenant_id) existe');
select has_function('public', 'preencher_codigo', array[]::text[],
  'preencher_codigo() de gatilho existe');

select ok(
  not has_function_privilege('authenticated', 'public.preencher_codigo()', 'execute'),
  'preencher_codigo nao exposta a authenticated');

-- Os 18 gatilhos z_gerar_codigo, um por tabela do contrato.
select is(
  (select count(*)::int from pg_trigger t
    where t.tgname = 'z_gerar_codigo' and not t.tgisinternal
      and t.tgrelid::regclass::text in (
        'processo_importacao', 'pedido_exterior', 'ocorrencia',
        'reclamacao_fornecedor', 'rfq', 'amostra', 'inspecao',
        'cotacao_frete', 'numerario', 'pagamento_exterior',
        'contrato_cambio', 'simulacao_custo', 'simulacao_comparacao',
        'fornecedor_exterior', 'produto', 'risco_catalogo',
        'decisao_registro', 'importador_nacional')),
  18, 'os 18 gatilhos z_gerar_codigo existem');

select is(
  (select count(*)::int from pg_trigger t
    where t.tgname = 'z_gerar_codigo' and not t.tgisinternal
      and t.tgrelid::regclass::text in (
        'kanban_etapa', 'kanban_etapa_item_modelo', 'marco_tipo',
        'regra_alerta', 'custo_categoria', 'documento_tipo',
        'beneficio_fiscal_uf', 'regime_tributario', 'fonte_dados',
        'verificacao_modelo', 'modelo_mensagem', 'indice_frete')),
  0, 'catalogo com codigo semantico nao recebe z_gerar_codigo');

select ok(
  (select bool_and(t.tgfoid = 'public.preencher_codigo()'::regprocedure)
     from pg_trigger t where t.tgname = 'z_gerar_codigo' and not t.tgisinternal),
  'todo z_gerar_codigo chama preencher_codigo()');

-- Prefixo de cada tabela: o argumento do gatilho e `tgargs[0]` como texto.
select is(
  (select rtrim(encode(t.tgargs, 'escape'), '\000')
     from pg_trigger t
    where t.tgname = 'z_gerar_codigo' and not t.tgisinternal
      and t.tgrelid::regclass::text = 'processo_importacao'),
  'IMP', 'processo_importacao usa o prefixo IMP');

select is(
  (select rtrim(encode(t.tgargs, 'escape'), '\000')
     from pg_trigger t
    where t.tgname = 'z_gerar_codigo' and not t.tgisinternal
      and t.tgrelid::regclass::text = 'fornecedor_exterior'),
  'FOR', 'fornecedor_exterior usa o prefixo FOR');

-- ------------------------------------------------------------------
-- Comportamento: numeracao propria por empresa, consecutiva, sem lacuna.
-- ------------------------------------------------------------------
select set_config('e168.empresa_a', testes.criar_empresa('Empresa A E168')::text, false);
select set_config('e168.empresa_b', testes.criar_empresa('Empresa B E168')::text, false);

select testes.entrar_como_servico();

select ok(
  public.gerar_codigo('FOR') ~ '^FOR-[0-9]{6}$', 'FOR sai no formato FOR-000001');
select ok(
  public.gerar_codigo('DEC') ~ '^DEC-[0-9]{4}$', 'DEC sai no formato DEC-0001');
select ok(
  public.gerar_codigo('IMP') ~ ('^IMP-' || extract(year from (now() at time zone 'America/Sao_Paulo'))::int || '-[0-9]{4}$'),
  'IMP sai no formato IMP-AAAA-0001 com o ano de Brasilia');
select ok(
  public.gerar_codigo('PO') ~ '^PO-[0-9]{4}-[0-9]{4}$', 'PO sai no formato PO-AAAA-0001');
select ok(
  public.gerar_codigo('CMP') ~ '^CMP-[0-9]{4}-[0-9]{4}$', 'CMP sai no formato CMP-AAAA-0001');

-- Duas insercoes seguidas geram numeros consecutivos.
select is(
  (select count(distinct codigo)::int from (
     select public.gerar_codigo_da_empresa('PRD', current_setting('e168.empresa_a')::uuid) as codigo
     from generate_series(1, 3)) x),
  3, 'tres codigos seguidos sao diferentes');

select is(
  (select array_agg(codigo order by codigo) from (
     select public.gerar_codigo_da_empresa('AMO', current_setting('e168.empresa_b')::uuid) as codigo
     from generate_series(1, 2)) x),
  array['AMO-' || extract(year from (now() at time zone 'America/Sao_Paulo'))::int || '-0001',
        'AMO-' || extract(year from (now() at time zone 'America/Sao_Paulo'))::int || '-0002'],
  'numeracao da empresa B e propria e consecutiva');

select is(
  (select ultimo from public.codigo_sequencia
    where tenant_id = current_setting('e168.empresa_b')::uuid and prefixo = 'AMO'),
  2::bigint, 'a empresa B tem seu proprio contador');

-- Codigo informado a mao e respeitado.
select lives_ok(
  $$ insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem)
     values (current_setting('e168.empresa_a')::uuid, 'FOR-MANUAL', 'Fornecedor manual',
             (select id from public.pais where codigo_iso2 = 'CN'), 'feira') $$,
  'codigo informado a mao entra sem erro');
select is(
  (select codigo from public.fornecedor_exterior where codigo = 'FOR-MANUAL'),
  'FOR-MANUAL', 'codigo informado a mao e mantido');

-- Codigo vazio e preenchido pelo gatilho.
select lives_ok(
  $$ insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel)
     values (current_setting('e168.empresa_a')::uuid, '', 'Importador sem codigo', 'fornecedor_atual') $$,
  'importador_nacional sem codigo passa pelo gatilho');

select ok(
  (select codigo ~ '^IMPN-[0-9]{4}$' from public.importador_nacional
    where nome_comercial = 'Importador sem codigo'),
  'gatilho acha o prefixo IMPN e grava o codigo');

-- Outro empresa nao compartilha o contador e o codigo sem empresa (risco_catalogo) tem numeracao propria.
select is(
  (select count(*)::int from public.importador_nacional
    where tenant_id = current_setting('e168.empresa_a')::uuid and codigo = 'IMPN-0001'),
  1, 'IMPN-0001 nasceu para a empresa A');

select is(
  public.gerar_codigo_da_empresa('FOR', current_setting('e168.empresa_b')::uuid),
  'FOR-000001', 'empresa B tem sua propria numeracao de FOR');

select ok(
  public.gerar_codigo_da_empresa('PRD', null) ~ '^PRD-[0-9]{6}$',
  'codigo sem empresa (risco_catalogo) sai com seis digitos');

-- Erros: prefixo desconhecido e CX001.
select throws_ok(
  $$ select public.gerar_codigo('XPTO') $$,
  'P0001', 'Prefixo de codigo desconhecido.', 'prefixo desconhecido recusa com CX001');
select throws_ok(
  $$ select public.gerar_codigo_da_empresa('', null) $$,
  'P0001', 'Informe o prefixo do codigo.', 'prefixo vazio recusa');

-- A numeracao e por empresa: B ainda esta no 1.
select is(
  public.gerar_codigo_da_empresa('AMO', current_setting('e168.empresa_b')::uuid),
  'AMO-' || extract(year from (now() at time zone 'America/Sao_Paulo'))::int || '-0003',
  'empresa B continua no 3, sem herdar o contador de A');

-- Rollback da E168: apaga os gatilhos e a tabela.
select ok(
  exists (select 1 from pg_trigger where tgname = 'z_gerar_codigo' and not tgisinternal),
  'os gatilhos z_gerar_codigo existem');

select * from finish();
rollback;
