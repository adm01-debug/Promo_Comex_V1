-- Testes da E096 — tabela importador_cnpj.
begin;
create extension if not exists pgtap;

select plan(23);

-- ------------------------------------------------------------------
-- Estrutura.
-- ------------------------------------------------------------------
select has_table('public', 'importador_cnpj', 'tabela importador_cnpj existe');

select is(
  (select array_agg(column_name::text order by ordinal_position)
     from information_schema.columns
    where table_schema = 'public' and table_name = 'importador_cnpj'),
  array['id', 'tenant_id', 'importador_id', 'cnpj', 'tipo', 'razao_social', 'nome_fantasia',
        'uf_id', 'cidade', 'endereco', 'data_abertura', 'situacao_cadastral',
        'cnae_principal', 'radar_situacao', 'radar_modalidade', 'radar_consultado_em',
        'vinculo_evidencia', 'consultado_em', 'fonte_id', 'cancelado_em', 'cancelado_por',
        'motivo_cancelamento', 'created_at', 'updated_at', 'created_by', 'updated_by'],
  'colunas do contrato, as padrão e as de cancelamento');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.importador_cnpj'::regclass and contype = 'f'),
  array['importador_cnpj_fonte_id_fkey', 'importador_cnpj_importador_id_fkey',
        'importador_cnpj_tenant_id_fkey', 'importador_cnpj_uf_id_fkey'],
  'chaves para tenant, importador, uf e fonte');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.importador_cnpj'::regclass and contype in ('u', 'c')),
  array['ck_importador_cnpj_cancelamento', 'ck_importador_cnpj_digitos',
        'ck_importador_cnpj_formato', 'ck_importador_cnpj_tipo',
        'ck_importador_cnpj_vinculo', 'uq_importador_cnpj_cnpj'],
  'restrições de unicidade, tipo, formato, dígito e vínculo');

select has_index('public', 'importador_cnpj', 'idx_importador_cnpj_importador_id',
  'índice do importador');

select is(
  (select relrowsecurity from pg_class where oid = 'public.importador_cnpj'::regclass),
  true, 'RLS habilitada');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'importador_cnpj'),
  5, 'cinco políticas');

select is(
  (select permissive from pg_policies
    where schemaname = 'public' and tablename = 'importador_cnpj'
      and policyname = 'tenant_isolation_importador_cnpj'),
  'RESTRICTIVE', 'a política de tenant é restritiva');

select ok(
  not has_table_privilege('anon', 'public.importador_cnpj', 'select')
  and has_table_privilege('authenticated', 'public.importador_cnpj', 'select')
  and not has_table_privilege('authenticated', 'public.importador_cnpj', 'delete'),
  'anon não lê, authenticated lê e não apaga');

-- ------------------------------------------------------------------
-- Comportamento: CNPJs reais do estudo.
-- ------------------------------------------------------------------
select set_config('e096.tenant', testes.criar_empresa('Empresa Teste E096')::text, false);

select testes.entrar_como(testes.criar_usuario(
  'buyer.e096@exemplo.test', 'buyer', current_setting('e096.tenant')::uuid));

select lives_ok(
  format($insert$
    insert into public.importador_nacional (id, tenant_id, codigo, nome_comercial, papel)
    values ('11111111-1111-1111-1111-111111111111'::uuid, %L, 'IMPN-0101',
            'Importadora E096', 'fornecedor_atual')
  $insert$, current_setting('e096.tenant')::uuid),
  'cadastra o importador dono dos CNPJs');

select lives_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo)
    values (%L, '11111111-1111-1111-1111-111111111111'::uuid, '01863445000168', 'matriz')
  $insert$, current_setting('e096.tenant')::uuid),
  'aceita CNPJ real de matriz');

select lives_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo, uf_id)
    values (%L, '11111111-1111-1111-1111-111111111111'::uuid, '01863445000249', 'filial',
            (select id from public.uf where sigla = 'SP'))
  $insert$, current_setting('e096.tenant')::uuid),
  'aceita CNPJ real de filial do mesmo importador');

select is((select count(*)::int from public.importador_cnpj), 2,
  'o importador tem dois CNPJs');

select throws_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo)
    values (%L, '11111111-1111-1111-1111-111111111111'::uuid, '12345678000199', 'matriz')
  $insert$, current_setting('e096.tenant')::uuid),
  '23514', null,
  'recusa o CNPJ de preenchimento pelo dígito verificador');

select throws_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo)
    values (%L, '11111111-1111-1111-1111-111111111111'::uuid, '01.863.445/0001-68', 'matriz')
  $insert$, current_setting('e096.tenant')::uuid),
  '23514', null,
  'recusa CNPJ com pontuação');

select lives_ok(
  format($insert$
    insert into public.importador_nacional (id, tenant_id, codigo, nome_comercial, papel)
    values ('22222222-2222-2222-2222-222222222222'::uuid, %L, 'IMPN-0102',
            'Outro importador', 'concorrente')
  $insert$, current_setting('e096.tenant')::uuid),
  'cadastra um segundo importador');

select throws_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo)
    values (%L, '22222222-2222-2222-2222-222222222222'::uuid, '01863445000168', 'matriz')
  $insert$, current_setting('e096.tenant')::uuid),
  '23505', null,
  'recusa o mesmo CNPJ para outro importador');

select throws_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo)
    values (%L, '11111111-1111-1111-1111-111111111111'::uuid, '11222333000181', 'ligada')
  $insert$, current_setting('e096.tenant')::uuid),
  '23514', null,
  'recusa CNPJ ligada sem evidência de vínculo');

select lives_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo, vinculo_evidencia)
    values (%L, '11111111-1111-1111-1111-111111111111'::uuid, '11222333000181', 'ligada',
            'mesmo endereço e sócio em comum')
  $insert$, current_setting('e096.tenant')::uuid),
  'aceita CNPJ ligada com evidência');

select is(
  (select tipo from public.importador_cnpj where cnpj = '11222333000181'),
  'ligada', 'tipo ligada gravado');

select is(
  (select count(*)::int from public.importador_cnpj
    where importador_id = '11111111-1111-1111-1111-111111111111'::uuid),
  3, 'o primeiro importador ficou com três CNPJs');

select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'view.e096@exemplo.test', 'viewer', current_setting('e096.tenant')::uuid));

select is(
  (select count(*)::int from public.importador_cnpj),
  3, 'leitor vê os CNPJs da empresa');

select throws_ok(
  format($insert$
    insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo)
    values (%L, '11111111-1111-1111-1111-111111111111'::uuid, '33000167000101', 'matriz')
  $insert$, current_setting('e096.tenant')::uuid),
  '42501', null,
  'leitor não insere CNPJ');

select * from finish();
rollback;