-- Testes da E071 — tabela fornecedor_exterior.
begin;
create extension if not exists pgtap;

select plan(36);

-- ------------------------------------------------------------------
-- Estrutura.
-- ------------------------------------------------------------------
select has_table('public', 'fornecedor_exterior', 'tabela fornecedor_exterior existe');

select is(
  (select array_agg(column_name::text order by ordinal_position)
     from information_schema.columns
    where table_schema = 'public' and table_name = 'fornecedor_exterior'
      and column_name not in ('id', 'tenant_id', 'created_at', 'updated_at', 'created_by',
                              'updated_by', 'cancelado_em', 'cancelado_por',
                              'motivo_cancelamento')),
  array['codigo', 'nome_en', 'nome_local', 'nome_curto', 'tipo_declarado', 'classe',
        'classe_pontuacao', 'classe_revisada_por', 'classe_revisada_em', 'pais_id',
        'provincia', 'cidade', 'endereco', 'endereco_fabrica', 'codigo_registro',
        'data_fundacao', 'capital_registrado', 'escopo_registrado', 'funcionarios',
        'capacidade_mensal', 'area_m2', 'faturamento_declarado', 'mercados', 'certificacoes',
        'produtos_principais', 'categorias', 'site', 'email_geral', 'telefone', 'grupo_id',
        'singu_fornecedor_id', 'status', 'origem', 'origem_detalhe', 'exporta_direto',
        'porto_embarque_id', 'incoterm_usual', 'moq_usual', 'prazo_producao_dias',
        'condicao_pagamento_usual', 'aceita_inspecao_terceiro', 'aceita_trade_assurance',
        'tem_conta_verificada', 'sancao_triado_em', 'sancao_resultado', 'nota_geral',
        'motivo_bloqueio', 'observacao_md', 'busca'],
  'colunas do contrato, na ordem');

select is(
  (select array_agg(column_name::text order by ordinal_position)
     from information_schema.columns
    where table_schema = 'public' and table_name = 'fornecedor_exterior'
      and column_name in ('id', 'tenant_id', 'created_at', 'updated_at', 'created_by',
                          'updated_by', 'cancelado_em', 'cancelado_por',
                          'motivo_cancelamento')),
  array['id', 'tenant_id', 'cancelado_em', 'cancelado_por', 'motivo_cancelamento',
        'created_at', 'updated_at', 'created_by', 'updated_by'],
  'colunas padrão e de cancelamento existem');

select ok(
  not exists (
    select 1 from pg_constraint
     where conrelid = 'public.fornecedor_exterior'::regclass and contype = 'f'
       and conkey = array[
         (select attnum from pg_attribute
           where attrelid = 'public.fornecedor_exterior'::regclass
             and attname = 'singu_fornecedor_id')]),
  'singu_fornecedor_id sem chave estrangeira');

select ok(
  not exists (
    select 1 from pg_constraint
     where conrelid = 'public.fornecedor_exterior'::regclass and contype = 'f'
       and conkey = array[
         (select attnum from pg_attribute
           where attrelid = 'public.fornecedor_exterior'::regclass
             and attname = 'porto_embarque_id')]),
  'porto_embarque_id sem chave estrangeira até a E167');

select is(
  (select array_agg(indexname::text order by indexname collate "C") from pg_indexes
    where schemaname = 'public' and tablename = 'fornecedor_exterior'
      and indexname like 'idx_%'),
  array['idx_fornecedor_exterior_busca', 'idx_fornecedor_exterior_classe',
        'idx_fornecedor_exterior_grupo_id', 'idx_fornecedor_exterior_nome_en_trgm',
        'idx_fornecedor_exterior_pais_id_cidade', 'idx_fornecedor_exterior_status'],
  'os seis índices do passo 7');

select is(
  (select array_agg(indexname::text order by indexname collate "C") from pg_indexes
    where schemaname = 'public' and tablename = 'fornecedor_exterior'
      and indexdef like '%USING gin%'),
  array['idx_fornecedor_exterior_busca', 'idx_fornecedor_exterior_nome_en_trgm'],
  'os dois índices GIN');

select is(
  (select count(*)::int from pg_trigger
    where tgrelid = 'public.fornecedor_exterior'::regclass and not tgisinternal
      and tgname <> 'z_gerar_codigo'),
  4, 'quatro gatilhos: empresa, atualiza??o, busca e espelho');
-- E168: o quinto e o codigo automatico, que nasce em toda tabela com codigo.
select is(
  (select count(*)::int from pg_trigger
    where tgrelid = 'public.fornecedor_exterior'::regclass
      and tgname = 'z_gerar_codigo' and tgfoid = (select p.oid from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'preencher_codigo' and p.pronargs = 0)),
  1, 'z_gerar_codigo preenche o codigo do fornecedor');

select is(
  (select relrowsecurity from pg_class where oid = 'public.fornecedor_exterior'::regclass),
  true, 'RLS habilitada');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'fornecedor_exterior'),
  5, 'cinco políticas');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'fornecedor_exterior'
      and permissive = 'RESTRICTIVE'),
  1, 'uma política restritiva');

select ok(
  not has_table_privilege('anon', 'public.fornecedor_exterior', 'select')
  and has_table_privilege('authenticated', 'public.fornecedor_exterior', 'select')
  and not has_table_privilege('authenticated', 'public.fornecedor_exterior', 'delete'),
  'anon não lê, authenticated lê e não apaga');

select ok(
  not has_function_privilege('authenticated', 'public.fornecedor_exterior_atualizar_busca()',
                             'execute'),
  'função de gatilho não exposta a authenticated');

-- ------------------------------------------------------------------
-- Comportamento.
-- ------------------------------------------------------------------
select set_config('e071.tenant', testes.criar_empresa('Empresa Teste E071')::text, false);

select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'buyer.e071@exemplo.test', 'buyer', current_setting('e071.tenant')::uuid));

select set_config('e071.pais', (select id::text from public.pais where codigo_iso2 = 'CN'), false);

select lives_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, nome_curto, pais_id,
                                            origem, cidade, produtos_principais)
    values (%L, 'FOR-TESTE-0001', 'Dongguan Chuangyizhe Technology Co., Ltd.',
            'Chuangyizhe', %L, 'marketplace', 'Dongguan', array['brindes', 'garrafas térmicas'])
  $insert$, current_setting('e071.tenant')::uuid, current_setting('e071.pais')::uuid),
  'comprador cadastra fornecedor estrangeiro');

select is(
  (select classe from public.fornecedor_exterior where codigo = 'FOR-TESTE-0001'),
  'indefinido', 'classe nasce indefinido');

select is(
  (select status from public.fornecedor_exterior where codigo = 'FOR-TESTE-0001'),
  'prospecto', 'status nasce prospecto');

select is(
  (select sancao_resultado from public.fornecedor_exterior where codigo = 'FOR-TESTE-0001'),
  'nao_triado', 'sanção nasce nao_triado');

select ok(
  (select busca @@ to_tsquery('portuguese', 'chuangyizhe')
     from public.fornecedor_exterior where codigo = 'FOR-TESTE-0001'),
  'busca casa com o nome do fornecedor');

select ok(
  (select busca @@ to_tsquery('portuguese', 'garrafas')
     from public.fornecedor_exterior where codigo = 'FOR-TESTE-0001'),
  'busca casa com o produto principal');

select lives_ok(
  format($update$
    update public.fornecedor_exterior
       set nome_en = 'Yiwu Higift Import and Export Co., Ltd.'
     where codigo = 'FOR-TESTE-0001' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  'comprador altera o nome');

select ok(
  (select busca @@ to_tsquery('portuguese', 'higift')
     from public.fornecedor_exterior where codigo = 'FOR-TESTE-0001'),
  'busca é recalculada quando o nome muda');

select set_config('e071.fornecedor',
  (select id::text from public.fornecedor_exterior where codigo = 'FOR-TESTE-0001'), false);

select lives_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem, grupo_id)
    values (%L, 'FOR-TESTE-0002', 'Higift Group Holdings Limited', %L, 'busca_web', %L)
  $insert$, current_setting('e071.tenant')::uuid, current_setting('e071.pais')::uuid,
  current_setting('e071.fornecedor')),
  'aceita grupo apontando para outro fornecedor');

select throws_ok(
  format($update$
    update public.fornecedor_exterior set grupo_id = id
     where codigo = 'FOR-TESTE-0001' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  '23514', null, 'recusa grupo apontando para si mesmo');

select throws_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem)
    values (%L, 'FOR-TESTE-0003', 'Origem inventada', %L, 'instagram')
  $insert$, current_setting('e071.tenant')::uuid, current_setting('e071.pais')::uuid),
  '23514', null, 'recusa origem fora do domínio');

select throws_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem)
    values (%L, 'FOR-TESTE-0001', 'Código repetido', %L, 'feira')
  $insert$, current_setting('e071.tenant')::uuid, current_setting('e071.pais')::uuid),
  '23505', null, 'recusa código repetido na mesma empresa');

select throws_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem,
                                            tem_conta_verificada)
    values (%L, 'FOR-TESTE-0004', 'Conta alegada', %L, 'feira', true)
  $insert$, current_setting('e071.tenant')::uuid, current_setting('e071.pais')::uuid),
  '42501', null, 'comprador não marca conta verificada na inserção');

select throws_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem,
                                            sancao_resultado)
    values (%L, 'FOR-TESTE-0005', 'Sanção alegada', %L, 'feira', 'limpo')
  $insert$, current_setting('e071.tenant')::uuid, current_setting('e071.pais')::uuid),
  '42501', null, 'comprador não grava resultado de sanção');

select throws_ok(
  format($update$
    update public.fornecedor_exterior set tem_conta_verificada = true
     where codigo = 'FOR-TESTE-0001' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  '42501', null, 'comprador não marca conta verificada na alteração');

select throws_ok(
  format($update$
    update public.fornecedor_exterior set status = 'bloqueado'
     where codigo = 'FOR-TESTE-0001' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  '23514', null, 'recusa bloqueio sem motivo');

select throws_ok(
  format($update$
    update public.fornecedor_exterior set cancelado_em = now(), motivo_cancelamento = 'teste'
     where codigo = 'FOR-TESTE-0001' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  '42501', null, 'comprador não cancela');

select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'viewer.e071@exemplo.test', 'viewer', current_setting('e071.tenant')::uuid));

select throws_ok(
  format($insert$
    insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem)
    values (%L, 'FOR-TESTE-0006', 'Leitor tenta inserir', %L, 'feira')
  $insert$, current_setting('e071.tenant')::uuid, current_setting('e071.pais')::uuid),
  '42501', null, 'leitor não insere');

select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'coord.e071@exemplo.test', 'coordinator', current_setting('e071.tenant')::uuid));

select throws_ok(
  format($update$
    update public.fornecedor_exterior
       set cancelado_em = now(), motivo_cancelamento = ''
     where codigo = 'FOR-TESTE-0001' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  '23514', null, 'coordenador não cancela sem motivo');

select lives_ok(
  format($update$
    update public.fornecedor_exterior
       set cancelado_em = now(), motivo_cancelamento = 'encerrou as atividades'
     where codigo = 'FOR-TESTE-0001' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  'coordenador cancela informando o motivo');

select testes.sair();

-- O dono do banco (service_role e conectores) mantém o espelho.
select lives_ok(
  format($update$
    update public.fornecedor_exterior
       set tem_conta_verificada = true, sancao_resultado = 'limpo', sancao_triado_em = now()
     where codigo = 'FOR-TESTE-0002' and tenant_id = %L
  $update$, current_setting('e071.tenant')::uuid),
  'o dono do banco gravou o espelho sem ser barrado');

select is(
  (select tem_conta_verificada from public.fornecedor_exterior where codigo = 'FOR-TESTE-0002'),
  true, 'espelho gravado pelo dono do banco');

select * from finish();
rollback;