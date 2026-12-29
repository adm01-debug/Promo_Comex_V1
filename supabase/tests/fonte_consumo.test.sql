-- E094 — fonte_consumo: gasto por consulta, restrições de número e papéis.
begin;

create extension if not exists pgtap with schema extensions;

select plan(15);

-- 1. Estrutura.
select has_table('public', 'fonte_consumo', '01 fonte_consumo existe');

select is(
  (select numeric_precision::int from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_consumo' and column_name = 'custo_usd'),
  12, '02 custo_usd tem precisao 12');

select is(
  (select numeric_scale::int from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_consumo' and column_name = 'custo_usd'),
  6, '03 custo_usd tem 6 casas decimais');

select is(
  (select count(*) from pg_policies where schemaname = 'public' and tablename = 'fonte_consumo'),
  4::bigint, '04 a tabela tem quatro politicas');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_consumo'
      and column_name in ('cancelado_em', 'cancelado_por', 'motivo_cancelamento')),
  0::bigint, '05 a tabela nao tem cancelamento');

select ok(
  exists (select 1 from pg_indexes
           where schemaname = 'public' and tablename = 'fonte_consumo'
             and indexname = 'idx_fonte_consumo_fonte_id_ocorrido_em'
             and indexdef like '%ocorrido_em DESC%'),
  '06 o indice do contrato ordena ocorrido_em decrescente');

select fk_ok('public', 'fonte_consumo', 'execucao_id', 'public', 'fonte_execucao', 'id',
             '07 execucao_id aponta para fonte_execucao');

-- 2. Dados de apoio.
select testes.criar_empresa('Grupo Consumo') as emp_c \gset
select testes.criar_usuario('admin.consumo@teste.local', 'admin', :'emp_c') as admin_c \gset
select testes.criar_usuario('coord.consumo@teste.local', 'coordinator', :'emp_c') as coord_c \gset
select testes.criar_usuario('comprador.consumo@teste.local', 'buyer', :'emp_c') as comp_c \gset
select set_config('testes.emp_c', :'emp_c', false) is not null as _c1 \gset

insert into public.fonte_dados (codigo, nome, categoria, tipo, paga)
values ('wondev', 'Won.dev', 'embarques', 'api', true)
returning id as fonte_w \gset
select set_config('testes.fonte_w', :'fonte_w', false) is not null as _c2 \gset

-- 3. Feliz: consumo do mes soma 2.
select testes.entrar_como_servico();
insert into public.fonte_consumo (tenant_id, fonte_id, operacao, resultados, custo_usd)
values (:'emp_c'::uuid, :'fonte_w'::uuid, 'shipments_search', 250, 2.000000);
select testes.sair();

select is(
  (select sum(custo_usd) from public.fonte_consumo
    where fonte_id = :'fonte_w'::uuid
      and ocorrido_em >= date_trunc('month', now())),
  2.000000::numeric, '08 a soma do mes da fonte da 2');

-- 4. Recusas, já como chave de serviço.
select testes.entrar_como_servico();

select throws_ok(
  $neg$ insert into public.fonte_consumo (tenant_id, fonte_id, operacao, custo_usd)
        values (current_setting('testes.emp_c')::uuid, current_setting('testes.fonte_w')::uuid,
                'shipments_search', -1) $neg$,
  '23514', null, '09 custo negativo e recusado');

select throws_ok(
  $vazia$ insert into public.fonte_consumo (tenant_id, fonte_id, operacao)
           values (current_setting('testes.emp_c')::uuid, current_setting('testes.fonte_w')::uuid, '  ') $vazia$,
  '23514', null, '10 operacao em branco e recusada');

select throws_ok(
  $fk$ insert into public.fonte_consumo (tenant_id, fonte_id, operacao)
        values (current_setting('testes.emp_c')::uuid, gen_random_uuid(), 'x') $fk$,
  '23503', null, '11 fonte inexistente e recusada com 23503');

select throws_ok(
  $sem$ insert into public.fonte_consumo (fonte_id, operacao)
        values (current_setting('testes.fonte_w')::uuid, 'x') $sem$,
  '23502', null, '12 sem tenant_id e sem sessao o insert falha com 23502');

select testes.sair();

-- 5. Papéis.
select testes.entrar_como(:'comp_c');
select is((select count(*) from public.fonte_consumo), 0::bigint, '13 comprador le zero linhas');
select testes.sair();

select testes.entrar_como(:'coord_c');
select is((select count(*) from public.fonte_consumo), 1::bigint, '14 coordenador le o consumo do proprio grupo');
select throws_ok(
  $ins$ insert into public.fonte_consumo (tenant_id, fonte_id, operacao)
        values ((select tenant_id from public.fonte_consumo limit 1),
                (select fonte_id from public.fonte_consumo limit 1), 'x') $ins$,
  '42501', null, '15 coordenador nao insere consumo');
select testes.sair();

select * from finish();

rollback;