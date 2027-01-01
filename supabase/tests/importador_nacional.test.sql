-- Testes da E095 — tabela importador_nacional.
begin;
create extension if not exists pgtap;

select plan(20);

-- ------------------------------------------------------------------
-- Estrutura.
-- ------------------------------------------------------------------
select has_table('public', 'importador_nacional', 'tabela importador_nacional existe');

select is(
  (select array_agg(column_name::text order by ordinal_position)
     from information_schema.columns
    where table_schema = 'public' and table_name = 'importador_nacional'),
  array['id', 'tenant_id', 'codigo', 'nome_comercial', 'razao_social_principal', 'papel',
        'grupo_economico', 'site', 'segmento', 'monitorado', 'prioridade',
        'singu_fornecedor_id', 'observacao_md', 'cancelado_em', 'cancelado_por',
        'motivo_cancelamento', 'created_at', 'updated_at', 'created_by', 'updated_by'],
  'colunas do contrato, as padrão e as de cancelamento');

select is(
  (select count(*)::int from pg_constraint
    where conrelid = 'public.importador_nacional'::regclass and contype = 'f'),
  1, 'só a coluna do tenant é chave estrangeira');

select ok(
  not exists (
    select 1 from pg_constraint
     where conrelid = 'public.importador_nacional'::regclass and contype = 'f'
       and conkey = array[
         (select attnum from pg_attribute
           where attrelid = 'public.importador_nacional'::regclass
             and attname = 'singu_fornecedor_id')]),
  'singu_fornecedor_id sem chave estrangeira (o cadastro é do Singu)');

select is(
  (select entidade from public.chave_mestra_alvo where tabela = 'public.importador_nacional'),
  'fornecedor', 'chave mestra aponta importador_nacional para fornecedor');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.importador_nacional'::regclass and contype in ('u', 'c')),
  array['ck_importador_nacional_cancelamento', 'ck_importador_nacional_codigo_formato',
        'ck_importador_nacional_papel', 'ck_importador_nacional_prioridade',
        'uq_importador_nacional_codigo'],
  'restrições de unicidade e de domínio do importador');

select has_index('public', 'importador_nacional', 'idx_importador_nacional_monitorado_prioridade',
  'índice de monitorado e prioridade');

select has_index('public', 'importador_nacional', 'idx_importador_nacional_singu_fornecedor_id',
  'índice parcial de singu_fornecedor_id');

select is(
  (select count(*)::int from pg_trigger
    where tgrelid = 'public.importador_nacional'::regclass
      and not tgisinternal and tgname <> 'z_gerar_codigo'),
  1, 's? o gatilho de atualiza??o');
-- E168: o segundo e o codigo automatico, que nasce em toda tabela com codigo.
select is(
  (select count(*)::int from pg_trigger
    where tgrelid = 'public.importador_nacional'::regclass
      and tgname = 'z_gerar_codigo' and tgfoid = (select p.oid from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'preencher_codigo' and p.pronargs = 0)),
  1, 'z_gerar_codigo preenche o codigo do importador');

select is(
  (select relrowsecurity from pg_class where oid = 'public.importador_nacional'::regclass),
  true, 'RLS habilitada');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'importador_nacional'),
  5, 'cinco políticas');

select ok(
  not has_table_privilege('anon', 'public.importador_nacional', 'select')
  and has_table_privilege('authenticated', 'public.importador_nacional', 'select')
  and not has_table_privilege('authenticated', 'public.importador_nacional', 'delete'),
  'anon não lê, authenticated lê e não apaga');

-- ------------------------------------------------------------------
-- Comportamento.
-- ------------------------------------------------------------------
select set_config('e095.tenant', testes.criar_empresa('Empresa Teste E095')::text, false);

select testes.entrar_como(testes.criar_usuario(
  'buyer.e095@exemplo.test', 'buyer', current_setting('e095.tenant')::uuid));

select lives_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial,
                                            razao_social_principal, papel)
    values (%L, 'IMPN-0001', 'XBZ Brindes', 'Liu Jiapei Presentes Ltda', 'fornecedor_atual')
  $insert$, current_setting('e095.tenant')::uuid),
  'comprador cadastra importador');

select is(
  (select monitorado from public.importador_nacional where codigo = 'IMPN-0001'),
  true, 'monitorado nasce verdadeiro');

select is(
  (select prioridade::int from public.importador_nacional where codigo = 'IMPN-0001'),
  3, 'prioridade nasce 3');

select lives_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel, prioridade)
    values (%L, 'IMPN-0005', 'Concorrente de teste', 'concorrente', 1)
  $insert$, current_setting('e095.tenant')::uuid),
  'aceita prioridade 1 (a mais alta)');

select throws_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel)
    values (%L, 'IMPN-0002', 'Papel inventado', 'parceiro')
  $insert$, current_setting('e095.tenant')::uuid),
  '23514', null, 'recusa papel fora do domínio');

select throws_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel, prioridade)
    values (%L, 'IMPN-0003', 'Prioridade alta demais', 'concorrente', 9)
  $insert$, current_setting('e095.tenant')::uuid),
  '23514', null, 'recusa prioridade fora de 1..5');

select throws_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel)
    values (%L, 'IMPN-0001', 'Código repetido', 'concorrente')
  $insert$, current_setting('e095.tenant')::uuid),
  '23505', null, 'recusa código repetido na mesma empresa');

select throws_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel, cancelado_em)
    values (%L, 'IMPN-0006', 'Cancelado sem motivo', 'outro', now())
  $insert$, current_setting('e095.tenant')::uuid),
  '42501', null, 'comprador não cancela (só coordenador e admin)');

select * from finish();
rollback;