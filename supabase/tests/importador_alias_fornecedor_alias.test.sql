-- Testes da E098 — importador_alias e fornecedor_alias.
begin;
create extension if not exists pgtap;

select plan(41);

-- ------------------------------------------------------------------
-- Estrutura.
-- ------------------------------------------------------------------
select has_table('public', 'importador_alias', 'tabela importador_alias existe');
select has_table('public', 'fornecedor_alias', 'tabela fornecedor_alias existe');

select is(
  (select array_agg(column_name::text order by ordinal_position)
     from information_schema.columns
    where table_schema = 'public' and table_name = 'importador_alias'),
  array['id', 'tenant_id', 'importador_id', 'nome_bruto', 'nome_normalizado', 'fonte_id',
        'confirmado', 'criado_em', 'criado_por', 'atualizado_em', 'atualizado_por',
        'cancelado_em', 'cancelado_por', 'motivo_cancelamento'],
  'colunas do contrato de importador_alias, as padrão e as de cancelamento');

select is(
  (select array_agg(column_name::text order by ordinal_position)
     from information_schema.columns
    where table_schema = 'public' and table_name = 'fornecedor_alias'),
  array['id', 'tenant_id', 'fornecedor_id', 'nome_bruto', 'nome_normalizado', 'idioma',
        'fonte_id', 'confirmado', 'criado_em', 'criado_por', 'atualizado_em', 'atualizado_por',
        'cancelado_em', 'cancelado_por', 'motivo_cancelamento'],
  'colunas do contrato de fornecedor_alias, as padrão e as de cancelamento');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.importador_alias'::regclass and contype = 'u'),
  array['uq_importador_alias_nome_normalizado_importador_id'],
  'unicidade de nome normalizado por importador');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.fornecedor_alias'::regclass and contype = 'u'),
  array['uq_fornecedor_alias_nome_normalizado_fornecedor_id'],
  'unicidade de nome normalizado por fornecedor');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.importador_alias'::regclass and contype = 'c'),
  array['ck_importador_alias_cancelamento', 'ck_importador_alias_nome_bruto',
        'ck_importador_alias_nome_normalizado'],
  'restrições de domínio de importador_alias');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.fornecedor_alias'::regclass and contype = 'c'),
  array['ck_fornecedor_alias_cancelamento', 'ck_fornecedor_alias_idioma',
        'ck_fornecedor_alias_nome_bruto', 'ck_fornecedor_alias_nome_normalizado'],
  'restrições de domínio de fornecedor_alias');

select is(
  (select indexname from pg_indexes where schemaname = 'public'
     and tablename = 'importador_alias' and indexdef like '%gin_trgm_ops%'),
  'idx_importador_alias_nome_normalizado_trgm',
  'índice de semelhança de importador_alias');

select is(
  (select indexname from pg_indexes where schemaname = 'public'
     and tablename = 'fornecedor_alias' and indexdef like '%gin_trgm_ops%'),
  'idx_fornecedor_alias_nome_normalizado_trgm',
  'índice de semelhança de fornecedor_alias');

select is(
  (select indexdef from pg_indexes where schemaname = 'public'
     and indexname = 'uq_importador_alias_confirmado'),
  'CREATE UNIQUE INDEX uq_importador_alias_confirmado ON public.importador_alias USING btree (nome_normalizado) WHERE (confirmado AND (cancelado_em IS NULL))',
  'índice único parcial de apelido confirmado do importador');

select is(
  (select count(*)::int from pg_indexes where schemaname = 'public'
     and indexname = 'uq_fornecedor_alias_confirmado'),
  1, 'índice único parcial de apelido confirmado do fornecedor');

select is(
  (select array_agg(tgname::text order by tgname collate "C") from pg_trigger
    where tgrelid = 'public.importador_alias'::regclass and not tgisinternal),
  array['a_fill_tenant_id', 'trg_importador_alias_normalizar', 'trg_importador_alias_updated_at'],
  'três gatilhos em importador_alias');

select is(
  (select array_agg(tgname::text order by tgname collate "C") from pg_trigger
    where tgrelid = 'public.fornecedor_alias'::regclass and not tgisinternal),
  array['a_fill_tenant_id', 'trg_fornecedor_alias_normalizar', 'trg_fornecedor_alias_updated_at'],
  'três gatilhos em fornecedor_alias');

select ok(
  exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname = 'preencher_nome_normalizado'),
  'função preencher_nome_normalizado existe');

select ok(
  not has_function_privilege('authenticated',
    'public.preencher_nome_normalizado()', 'execute'),
  'authenticated não executa a função de gatilho');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'importador_alias'),
  5, 'cinco políticas em importador_alias');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'fornecedor_alias'),
  5, 'cinco políticas em fornecedor_alias');

select ok(
  (select relrowsecurity from pg_class where oid = 'public.importador_alias'::regclass)
  and (select relrowsecurity from pg_class where oid = 'public.fornecedor_alias'::regclass),
  'RLS habilitada nas duas tabelas');

select ok(
  not has_table_privilege('anon', 'public.fornecedor_alias', 'select')
  and has_table_privilege('authenticated', 'public.importador_alias', 'insert')
  and not has_table_privilege('authenticated', 'public.fornecedor_alias', 'delete'),
  'anon não lê, authenticated insere e ninguém apaga');

-- ------------------------------------------------------------------
-- Comportamento.
-- ------------------------------------------------------------------
select set_config('e098.tenant', testes.criar_empresa('Empresa Teste E098')::text, false);

select testes.entrar_como(testes.criar_usuario(
  'buyer.e098@exemplo.test', 'buyer', current_setting('e098.tenant')::uuid));

select lives_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel)
    values (%L, 'IMPN-E098-1', 'Importador de teste', 'fornecedor_atual')
  $insert$, current_setting('e098.tenant')::uuid),
  'comprador cadastra o importador de teste');

select lives_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id)
    values (%L, 'FEX-E098-1', 'Yiwu Higift Import and Export Co Ltd',
            (select id from public.pais where codigo_iso2 = 'CN'))
  $insert$, current_setting('e098.tenant')::uuid),
  'comprador cadastra o fornecedor de teste');

-- Caso feliz do contrato: o sufixo societário sai do nome do importador.
select is(
  (select nome_normalizado from public.importador_alias
    where nome_bruto = 'LIU JIAPEI PRESENTES LTDA'),
  'LIU JIAPEI PRESENTES', 'apelido do importador sai normalizado');

-- Caso feliz do contrato: o fornecedor sai com o sufixo de importação e exportação removido.
select is(
  (select nome_normalizado from public.fornecedor_alias
    where nome_bruto = 'Yiwu Higift Import and Export Co Ltd'),
  'YIWU HIGIFT', 'apelido do fornecedor sai normalizado');

-- A busca por semelhança encontra a mesma empresa escrita de outro jeito.
select is(
  (select count(*)::int from public.fornecedor_alias
    where nome_normalizado % public.normalizar_nome_empresa('Yiwu Higifts Imp. & Exp. Co., Ltd')),
  1, 'busca por semelhança encontra o fornecedor escrito de outro jeito');

-- O valor mandado por quem insere é ignorado: o gatilho recalcula.
select is(
  (select nome_normalizado from public.fornecedor_alias
    where insertou_falso = true),
  'YIWU HIGIFT', 'nome normalizado mandado na inserção é ignorado');-- Apelidos declarados aqui, um por asserção, para os testes contarem em ordem.
select lives_ok(
  format($insert$
    insert into public.importador_alias (tenant_id, importador_id, nome_bruto)
    values (%L, (select id from public.importador_nacional where codigo = 'IMPN-E098-1'),
            'LIU JIAPEI PRESENTES LTDA')
  $insert$, current_setting('e098.tenant')::uuid),
  'comprador cadastra o apelido do importador');

select lives_ok(
  format($insert$
    insert into public.fornecedor_alias (tenant_id, fornecedor_id, nome_bruto, nome_normalizado)
    values (%L, (select id from public.fornecedor_exterior where codigo = 'FEX-E098-1'),
            'Yiwu Higift Import and Export Co Ltd', 'TEXTO ALEATORIO IGNORADO')
  $insert$, current_setting('e098.tenant')::uuid),
  'comprador cadastra o apelido do fornecedor');

select is(
  (select nome_normalizado from public.importador_alias
    where nome_bruto = 'LIU JIAPEI PRESENTES LTDA'),
  'LIU JIAPEI PRESENTES', 'apelido do importador sai normalizado');

select is(
  (select nome_normalizado from public.fornecedor_alias
    where nome_bruto = 'Yiwu Higift Import and Export Co Ltd'),
  'YIWU HIGIFT', 'apelido do fornecedor sai normalizado, ignorando o valor mandado');

select is(
  (select count(*)::int from public.fornecedor_alias
    where nome_normalizado % public.normalizar_nome_empresa('Yiwu Higifts Imp. & Exp. Co., Ltd')),
  1, 'busca por semelhança encontra o fornecedor escrito de outro jeito');

select lives_ok(
  format($insert$
    update public.fornecedor_alias set nome_bruto = 'YIWU HIGIFT TRADING CO., LTD.'
     where nome_bruto = 'Yiwu Higift Import and Export Co Ltd'
  $insert$),
  'alterar o nome bruto é aceito');

select is(
  (select nome_normalizado from public.fornecedor_alias
    where nome_bruto = 'YIWU HIGIFT TRADING CO., LTD.'),
  'YIWU HIGIFT TRADING', 'nome normalizado é recalculado quando o bruto muda');

select throws_ok(
  format($insert$
    insert into public.importador_alias (tenant_id, importador_id, nome_bruto)
    values (%L, (select id from public.importador_nacional where codigo = 'IMPN-E098-1'),
            'Liu Jiapei Presentes Ltda.')
  $insert$, current_setting('e098.tenant')::uuid),
  '23505', null, 'recusa o mesmo nome normalizado para o mesmo importador');

select throws_ok(
  format($insert$
    insert into public.fornecedor_alias (tenant_id, fornecedor_id, nome_bruto)
    values (%L, (select id from public.fornecedor_exterior where codigo = 'FEX-E098-1'), '...')
  $insert$, current_setting('e098.tenant')::uuid),
  '23514', null, 'recusa nome que normaliza para vazio');

select throws_ok(
  format($insert$
    insert into public.fornecedor_alias (tenant_id, fornecedor_id, nome_bruto, cancelado_em)
    values (%L, (select id from public.fornecedor_exterior where codigo = 'FEX-E098-1'),
            'Cancelado sem motivo', now())
  $insert$, current_setting('e098.tenant')::uuid),
  '42501', null, 'comprador não cancela (só coordenador e admin)');

-- Um nome confirmado aponta para um cadastro só.
select lives_ok(
  format($insert$
    update public.importador_alias set confirmado = true
     where nome_bruto = 'LIU JIAPEI PRESENTES LTDA'
  $insert$),
  'comprador confirma o apelido');

select lives_ok(
  format($insert$
    insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel)
    values (%L, 'IMPN-E098-2', 'Segundo importador de teste', 'concorrente')
  $insert$, current_setting('e098.tenant')::uuid),
  'cadastra um segundo importador');

select throws_ok(
  format($insert$
    insert into public.importador_alias (tenant_id, importador_id, nome_bruto, confirmado)
    values (%L, (select id from public.importador_nacional where codigo = 'IMPN-E098-2'),
            'Liu Jiapei Presentes Ltda.', true)
  $insert$, current_setting('e098.tenant')::uuid),
  '23505', null, 'recusa o mesmo nome confirmado para um segundo importador');

select lives_ok(
  format($insert$
    insert into public.importador_alias (tenant_id, importador_id, nome_bruto)
    values (%L, (select id from public.importador_nacional where codigo = 'IMPN-E098-2'),
            'LIU JIAPEI PRESENTES LTDA')
  $insert$, current_setting('e098.tenant')::uuid),
  'aceita o mesmo nome não confirmado em outro importador');

-- Leitor não insere e comprador não apaga.
select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'viewer.e098@exemplo.test', 'viewer', current_setting('e098.tenant')::uuid));

select throws_ok(
  format($insert$
    insert into public.fornecedor_alias (tenant_id, fornecedor_id, nome_bruto)
    values (%L, (select id from public.fornecedor_exterior where codigo = 'FEX-E098-1'),
            'Leitor tentando inserir')
  $insert$, current_setting('e098.tenant')::uuid),
  '42501', null, 'leitor não insere apelido');

select is(
  (select count(*)::int from public.fornecedor_alias),
  1, 'leitor lê os apelidos da própria empresa');

-- Coordenador cancela.
select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'coord.e098@exemplo.test', 'coordinator', current_setting('e098.tenant')::uuid));

select lives_ok(
  format($insert$
    update public.fornecedor_alias
       set cancelado_em = now(), motivo_cancelamento = 'Apelido duplicado'
     where nome_bruto = 'YIWU HIGIFT TRADING CO., LTD.'
  $insert$),
  'coordenador cancela o apelido');

-- Outra empresa não enxerga nada destas tabelas.
select testes.sair();

select set_config('e098.outra', testes.criar_empresa('Empresa Alheia E098')::text, false);

select testes.entrar_como(testes.criar_usuario(
  'buyer.outra.e098@exemplo.test', 'buyer', current_setting('e098.outra')::uuid));

select is(
  (select count(*)::int from public.importador_alias),
  0, 'empresa alheia não lê apelidos de importador');

select is(
  (select count(*)::int from public.fornecedor_alias),
  0, 'empresa alheia não lê apelidos de fornecedor');

select * from finish();
rollback;