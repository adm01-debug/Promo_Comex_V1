-- Testes da E099 — embarque_registro (camada prata).
begin;
create extension if not exists pgtap;

select plan(42);

-- ------------------------------------------------------------------
-- Estrutura.
-- ------------------------------------------------------------------
select has_table('public', 'embarque_registro', 'tabela embarque_registro existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'embarque_registro'),
  59, 'colunas do contrato, as padrão e as de vínculo');

select is(
  (select attgenerated from pg_attribute
    where attrelid = 'public.embarque_registro'::regclass and attname = 'preco_por_kg_usd'),
  's', 'preco_por_kg_usd é coluna gerada');

select is(
  (select count(*)::int from pg_indexes
    where schemaname = 'public' and tablename = 'embarque_registro'),
  12, 'doze índices (chave primária, duas únicas, cinco do contrato e quatro de apoio)');

select has_index('public', 'embarque_registro', 'uq_embarque_registro_hash_dedup',
  'unicidade do hash aponta a mesma linha reenviada');

select has_index('public', 'embarque_registro', 'uq_embarque_registro_fonte_id_id_externo',
  'unicidade parcial por fonte e id externo');

select has_index('public', 'embarque_registro', 'idx_embarque_registro_descricao_produto_busca',
  'índice de texto da descrição');

select has_index('public', 'embarque_registro', 'idx_embarque_registro_importador_norm_pendente',
  'índice de normalizado pendente do importador');

select has_index('public', 'embarque_registro', 'idx_embarque_registro_exportador_norm_pendente',
  'índice de normalizado pendente do exportador');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.embarque_registro'::regclass and contype = 'c'),
  array['ck_embarque_registro_cnpj', 'ck_embarque_registro_fcl_lcl',
        'ck_embarque_registro_hash', 'ck_embarque_registro_modal',
        'ck_embarque_registro_ncm', 'ck_embarque_registro_numeros',
        'ck_embarque_registro_origem_valor', 'ck_embarque_registro_tipo_bl',
        'ck_embarque_registro_valor'],
  'nove restrições de domínio e de regra');

select ok(
  not exists (
    select 1 from pg_constraint c
      join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any (c.conkey)
     where c.conrelid = 'public.embarque_registro'::regclass and c.contype = 'f'
       and a.attname in ('porto_origem_id', 'porto_destino_id')),
  'portos nascem sem chave estrangeira (local_logistico é a E045)');

select ok(
  not exists (
    select 1 from pg_constraint
     where conrelid = 'public.embarque_registro'::regclass and contype = 'f'
       and conkey = array[(select attnum from pg_attribute
                            where attrelid = 'public.embarque_registro'::regclass
                              and attname = 'item_bruto_id')]
       and confdeltype <> 'n'),
  'item_bruto_id usa ON DELETE SET NULL (a linha sobrevive à limpeza de 180 dias)');

select ok(
  not has_table_privilege('authenticated', 'public.embarque_registro', 'insert')
  and not has_table_privilege('authenticated', 'public.embarque_registro', 'update')
  and not has_table_privilege('authenticated', 'public.embarque_registro', 'delete')
  and has_table_privilege('authenticated', 'public.embarque_registro', 'select'),
  'authenticated só lê; gravação é de service_role (função ou conector)');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'embarque_registro'),
  2, 'duas políticas: a restritiva de empresa e a de leitura');

select ok(
  not exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'embarque_registro'
                 and column_name like 'cancelado%'),
  'sem colunas de cancelamento');

-- ------------------------------------------------------------------
-- Comportamento. Gravação como service_role, com tenant_id informado.
-- ------------------------------------------------------------------
select set_config('e099.tenant', testes.criar_empresa('Empresa Teste E099')::text, false);

select testes.entrar_como_servico();

insert into public.fonte_dados (id, codigo, prioridade, nome, categoria, tipo, paga, configuracao)
values ('00000000-0000-4000-8000-000000000099', 'fonte_e099_a', 1, 'Fonte de teste E099',
        'embarques', 'arquivo', false, '{}'::jsonb);

insert into public.fonte_dados (id, codigo, prioridade, nome, categoria, tipo, paga, configuracao)
values ('00000000-0000-4000-8000-000000000098', 'fonte_e099_b', 2, 'Outra fonte de teste E099',
        'embarques', 'arquivo', false, '{}'::jsonb);

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, exportador_nome_bruto, porto_origem_bruto,
             peso_bruto_kg, volumes, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2018-07-21',
            'H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda',
            'Xiamen Real Supply Chain Management Co., Ltd.', 'NINGBO',
            18720, 506, 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  'embarque real da HWJ entra');

select is(
  (select hash_dedup from public.embarque_registro
    where importador_nome_bruto like 'H. W. J%'),
  '1aa4c567e1fcdda9708d1beec2edbb202cad615e4c8e6603927bd50da1b86e55',
  'hash do embarque da HWJ é o do contrato');

select is(
  (select preco_por_kg_usd from public.embarque_registro
    where importador_nome_bruto like 'H. W. J%'),
  null::numeric, 'sem valor, preço por quilo fica nulo');

select is(
  (select tipo_bl from public.embarque_registro where importador_nome_bruto like 'H. W. J%'),
  'desconhecido', 'tipo_bl nasce desconhecido');

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, valor_usd, peso_liquido_kg, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-03-01',
            'Empresa com valor declarado', 1000, 400, 'declarado')
  $insert$, current_setting('e099.tenant')::uuid),
  'embarque com valor declarado entra');

select is(
  (select preco_por_kg_usd from public.embarque_registro
    where importador_nome_bruto = 'Empresa com valor declarado'),
  2.5000::numeric, 'preço por quilo é o valor dividido pelo peso líquido');

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, exportador_nome_bruto, porto_origem_bruto,
             peso_bruto_kg, volumes, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000098', '2018-07-21',
            'H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda',
            'Xiamen Real Supply Chain Management Co., Ltd.', 'NINGBO',
            18720, 506, 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  'o mesmo embarque em outra fonte entra como segunda linha');

select is(
  (select count(*)::int from public.embarque_registro where data_registro = '2018-07-21'),
  2, 'duas fontes, duas linhas, nenhuma soma entre fontes');

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, id_externo, data_registro,
             importador_nome_bruto, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', 'EXT-1', '2024-05-05',
            'Mesmo dia sem BL', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  'registro com id externo EXT-1 entra');

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, id_externo, data_registro,
             importador_nome_bruto, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', 'EXT-2', '2024-05-05',
            'Mesmo dia sem BL', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  'registro igual com EXT-2 entra: id externo é a chave, não o hash');

select is(
  (select hash_dedup from public.embarque_registro where id_externo = 'EXT-1'),
  encode(sha256(convert_to('00000000-0000-4000-8000-000000000099|id|EXT-1', 'UTF8')), 'hex'),
  'com id externo o hash é sha256(fonte|id|id_externo)');

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, id_externo, data_registro,
             importador_nome_bruto, peso_bruto_kg, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', 'EXT-3', '2024-06-06',
            'Nomes escritos de outro jeito', 100, 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  'primeiro registro sem id externo entra');

select throws_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, exportador_nome_bruto, peso_bruto_kg, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2018-07-21',
            'H W J COMERCIO E IMPORTACAO E EXPORTACAO DE VESTUARIOS E PRESENTES LTDA.',
            'XIAMEN REAL SUPPLY CHAIN MANAGEMENT CO LTD', 18720.000, 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  '23505', null, 'recusa o mesmo embarque com o nome escrito de outro jeito');

select throws_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, id_externo, data_registro,
             importador_nome_bruto, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', 'EXT-1', '2024-07-07',
            'Outro embarque', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  '23505', null, 'recusa o mesmo id externo na mesma fonte');

select throws_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, valor_usd, origem_valor, peso_bruto_kg, preco_por_kg_usd)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-08-08',
            'Tentando mandar coluna gerada', 500, 'declarado', 100, 5)
  $insert$, current_setting('e099.tenant')::uuid),
  '428C9', null, 'recusa valor informado em coluna gerada');

select throws_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-09-09',
            'Sem valor', 'declarado')
  $insert$, current_setting('e099.tenant')::uuid),
  '23514', null, 'recusa origem declarado sem valor');

select throws_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, ncm_codigo, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-09-10',
            'NCM com pontos', '4202.92.00', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  '23514', null, 'recusa NCM com pontuação');

select throws_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, tipo_bl, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-09-11',
            'Tipo de BL inventado', 'filho', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  '23514', null, 'recusa tipo de BL fora do domínio');

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, ncm_codigo, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-09-12',
            'NCM de quatro dígitos', '4202', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  'aceita NCM de quatro dígitos do conhecimento marítimo');

select is(
  (select ncm_digitos from public.embarque_registro
    where importador_nome_bruto = 'NCM de quatro dígitos'),
  4::smallint, 'ncm_digitos conta quantos dígitos vieram');

-- O item bruto de verdade: o embarque nasce de um item da camada bronze.
insert into public.fonte_execucao (id, tenant_id, fonte_id, gatilho, situacao, concluida_em)
values ('00000000-0000-4000-8000-000000000097', current_setting('e099.tenant')::uuid,
        '00000000-0000-4000-8000-000000000099', 'arquivo', 'concluida', now());

insert into public.fonte_item_bruto (id, organization_id, fonte_id, execucao_id,
         tipo_item, hash_conteudo, payload)
select '00000000-0000-4000-8000-000000000096', t.organization_id,
       '00000000-0000-4000-8000-000000000099', '00000000-0000-4000-8000-000000000097',
       'embarque', encode(sha256(convert_to('item-e099', 'UTF8')), 'hex'), '{}'::jsonb
  from public.tenants t where t.id = current_setting('e099.tenant')::uuid;

select lives_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, item_bruto_id, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-10-10',
            'Embarque que perde o item bruto', '00000000-0000-4000-8000-000000000096', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  'embarque com o item bruto de origem entra');

delete from public.fonte_item_bruto where id = '00000000-0000-4000-8000-000000000096';

select is(
  (select item_bruto_id from public.embarque_registro
    where importador_nome_bruto = 'Embarque que perde o item bruto'),
  null::uuid, 'limpar o item bruto deixa o embarque sem vínculo, não apaga o embarque');


select is(
  (select dado_espelho from public.embarque_registro
    where importador_nome_bruto = 'Embarque que perde o item bruto'),
  false, 'dado_espelho nasce falso');

select is(
  (select campos_ausentes from public.embarque_registro
    where importador_nome_bruto = 'Embarque que perde o item bruto'),
  '{}'::text[], 'campos_ausentes nasce vazio');

-- Comprador lê e não grava.
select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'buyer.e099@exemplo.test', 'buyer', current_setting('e099.tenant')::uuid));

select is(
  (select count(*)::int from public.embarque_registro),
  8, 'comprador lê os embarques da própria empresa');

select throws_ok(
  format($insert$
    insert into public.embarque_registro (tenant_id, fonte_id, data_registro,
             importador_nome_bruto, origem_valor)
    values (%L, '00000000-0000-4000-8000-000000000099', '2024-11-11',
            'Tentativa do comprador', 'ausente')
  $insert$, current_setting('e099.tenant')::uuid),
  '42501', null, 'comprador não insere: gravação é de conector ou função');

-- Outra empresa não enxerga.
select testes.sair();

select set_config('e099.outra', testes.criar_empresa('Empresa Alheia E099')::text, false);

select testes.entrar_como(testes.criar_usuario(
  'buyer.outra.e099@exemplo.test', 'buyer', current_setting('e099.outra')::uuid));

select is(
  (select count(*)::int from public.embarque_registro),
  0, 'empresa alheia não lê embarques de outra empresa');

select * from finish();
rollback;