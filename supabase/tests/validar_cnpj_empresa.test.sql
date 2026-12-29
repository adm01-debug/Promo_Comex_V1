-- Testes da E061 — validar_cnpj e tabela empresa.
begin;
create extension if not exists pgtap;

select plan(31);

-- ------------------------------------------------------------------
-- validar_cnpj: função imutável, strict e restrita a authenticated.
-- ------------------------------------------------------------------
select has_function('public', 'validar_cnpj', array['text'], 'validar_cnpj(text) existe');

select is(
  (select provolatile from pg_proc
    where oid = 'public.validar_cnpj(text)'::regprocedure),
  'i', 'validar_cnpj é IMMUTABLE');

select is(
  (select proisstrict from pg_proc
    where oid = 'public.validar_cnpj(text)'::regprocedure),
  true, 'validar_cnpj é STRICT (nulo devolve nulo)');

select ok(
  has_function_privilege('authenticated', 'public.validar_cnpj(text)', 'execute'),
  'authenticated pode executar validar_cnpj');

select ok(
  not has_function_privilege('anon', 'public.validar_cnpj(text)', 'execute'),
  'anon não pode executar validar_cnpj');

select is(public.validar_cnpj('11222333000181'), true, 'aceita CNPJ numérico sem máscara');
select is(public.validar_cnpj('11.222.333/0001-81'), true, 'aceita CNPJ numérico com máscara');
select is(public.validar_cnpj('12ABC34501DE35'), true, 'aceita CNPJ alfanumérico');
select is(public.validar_cnpj('12abc34501de35'), true, 'aceita CNPJ alfanumérico em minúsculas');
select is(public.validar_cnpj('11.222.333/0001-8'), false, 'recusa 13 posições');
select is(public.validar_cnpj('11222333000180'), false, 'recusa primeiro dígito errado');
select is(public.validar_cnpj('11222333000191'), false, 'recusa segundo dígito errado');
select is(public.validar_cnpj('12ABC34501DE36'), false, 'recusa dígito errado no alfanumérico');
select is(public.validar_cnpj('12ABC34501DEA5'), false, 'recusa letra na posição do dígito');
select is(public.validar_cnpj('00000000000000'), false, 'recusa zeros');
select is(public.validar_cnpj(''), false, 'recusa texto vazio');
select is(public.validar_cnpj(null), null, 'nulo devolve nulo');

-- ------------------------------------------------------------------
-- empresa: estrutura, restrições, políticas e privilégios.
-- ------------------------------------------------------------------
select has_table('public', 'empresa', 'empresa existe');

select col_is_pk('public', 'empresa', 'id', 'id é a chave primária');

select ok(
  not exists (select 1 from pg_attribute
               where attrelid = 'public.empresa'::regclass
                 and attname = 'a_fill_tenant_id'),
  'empresa não tem gatilho a_fill_tenant_id (tabela com empresa_tenant_id)');

select has_trigger('public', 'empresa', 'trg_empresa_updated_at', 'gatilho de atualização');
select has_trigger('public', 'empresa', 'trg_empresa_tenant', 'gatilho de tenant');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.empresa'::regclass and contype in ('u', 'c')),
  array['ck_empresa_cancelamento', 'ck_empresa_cnpj_digitos', 'ck_empresa_cnpj_formato',
        'ck_empresa_matriz', 'ck_empresa_radar_limite_usd', 'ck_empresa_radar_modalidade',
        'ck_empresa_regime', 'ck_empresa_tenant', 'uq_empresa_cnpj',
        'uq_empresa_empresa_tenant_id', 'uq_empresa_finance_empresa_id'],
  'restrições de unicidade e de domínio da empresa');

select ok(
  (select relrowsecurity from pg_class where oid = 'public.empresa'::regclass),
  'empresa está com RLS habilitada');

select is(
  (select array_agg(policyname::text order by policyname collate "C") from pg_policies
    where schemaname = 'public' and tablename = 'empresa'),
  array['empresa_alteracao', 'empresa_cancelamento', 'empresa_insercao',
        'empresa_leitura', 'tenant_isolation_empresa'],
  'cinco políticas: quatro de papel e uma restritiva de tenant');

select is(
  (select permissive from pg_policies
    where schemaname = 'public' and tablename = 'empresa'
      and policyname = 'tenant_isolation_empresa'),
  'RESTRICTIVE', 'tenant_isolation_empresa é restritiva');

select ok(
  has_table_privilege('authenticated', 'public.empresa', 'select')
  and has_table_privilege('authenticated', 'public.empresa', 'insert')
  and has_table_privilege('authenticated', 'public.empresa', 'update')
  and not has_table_privilege('authenticated', 'public.empresa', 'delete'),
  'authenticated lê, insere e altera, sem apagar');

select ok(
  not has_table_privilege('anon', 'public.empresa', 'select'),
  'anon não lê empresa');

-- ------------------------------------------------------------------
-- Comportamento.
-- ------------------------------------------------------------------
select set_config('e061.tenant', testes.criar_empresa('Empresa Teste E061')::text, false) is not null,
  'empresa de teste criada';

create temp table admin061 as
select u.id from testes.criar_usuario('admin.e061@exemplo.test', 'admin', current_setting('e061.tenant')::uuid) u;

select testes.entrar_como((select id from admin061));

select lives_ok(
  format($insert$
    insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime,
                                uf_id, cidade, radar_modalidade)
    values (%L, %L, 'Importadora Teste', '11222333000181', 'lucro_real',
            (select id from public.uf where sigla = 'SP'), 'São Paulo', 'limitada')
  $insert$, current_setting('e061.tenant')::uuid, current_setting('e061.tenant')::uuid),
  'admin cadastra empresa com CNPJ válido');

select throws_ok(
  format($insert$
    insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime,
                                uf_id, cidade)
    values (%L, %L, 'CNPJ errado', '11222333000180', 'lucro_real',
            (select id from public.uf where sigla = 'SP'), 'São Paulo')
  $insert$, current_setting('e061.tenant')::uuid, current_setting('e061.tenant')::uuid),
  '23514', null, 'recusa CNPJ com dígito errado');

select throws_ok(
  format($insert$
    insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime,
                                uf_id, cidade)
    values (%L, %L, 'CNPJ formatado', '11.222.333/0001-81', 'lucro_real',
            (select id from public.uf where sigla = 'SP'), 'São Paulo')
  $insert$, current_setting('e061.tenant')::uuid, current_setting('e061.tenant')::uuid),
  '23514', null, 'recusa CNPJ com máscara (guarda 14 posições)');

select throws_ok(
  format($insert$
    insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime,
                                uf_id, cidade)
    values (%L, %L, 'Regime errado', '11.222.333/0001-81', 'simples_naciona',
            (select id from public.uf where sigla = 'SP'), 'São Paulo')
  $insert$, current_setting('e061.tenant')::uuid, current_setting('e061.tenant')::uuid),
  '23514', null, 'recusa regime fora do domínio');

select is(
  (select tenant_id from public.empresa where cnpj = '11222333000181'),
  (select empresa_tenant_id from public.empresa where cnpj = '11222333000181'),
  'tenant_id acompanha empresa_tenant_id');

select is(
  (select radar_modalidade from public.empresa where cnpj = '11222333000181'),
  'limitada', 'radar_modalidade gravada');

select is(
  (select count(*)::int from public.empresa), 1, 'admin vê a empresa que cadastrou');

select testes.entrar_como((select id from testes.criar_usuario(
  'obs.e061@exemplo.test', 'observador', current_setting('e061.tenant')::uuid)));

select is(
  (select count(*)::int from public.empresa), 1, 'observador lê a empresa do grupo');

select throws_ok(
  format($insert$
    insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime,
                                uf_id, cidade)
    values (%L, %L, 'Observador', '11.222.333/0001-81', 'lucro_real',
            (select id from public.uf where sigla = 'SP'), 'São Paulo')
  $insert$, current_setting('e061.tenant')::uuid, current_setting('e061.tenant')::uuid),
  '42501', null, 'observador não insere empresa');

select testes.sair();

select * from finish();
rollback;
