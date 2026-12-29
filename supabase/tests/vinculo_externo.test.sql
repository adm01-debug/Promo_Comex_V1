-- E039 — vinculo_externo: dominio, unicidade, RLS por grupo e privilegios.
begin;

create extension if not exists pgtap with schema extensions;

select plan(19);

-- 1. Estrutura: id, dezoito colunas totais e as seis colunas [PADRAO].
select has_table('public', 'vinculo_externo', '01 vinculo_externo existe');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'vinculo_externo'),
  16::bigint, '02 a tabela tem dezesseis colunas');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'vinculo_externo'
      and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by', 'situacao')),
  5::bigint, '03 as colunas [PADRAO] e situacao existem');

select fk_ok('public', 'vinculo_externo', 'tenant_id', 'public', 'tenants', 'id',
             '04 tenant_id aponta para tenants');

-- 2. Dominio: sistema aceita os onze sistemas do ecossistema.
select is(
  (select array_agg(e.enumlabel order by e.enumsortorder)::text[]
     from pg_enum e join pg_type t on t.oid = e.enumtypid
    where t.typname = 'sistema_externo'),
  array['supply','gifts','finance','singu','estoki','loggi','zapp','dp','logcomex','rastreio','portal_unico']::text[],
  '05 o dominio sistema_externo tem os onze sistemas');

-- 3. Recusas de dominio; o tenant vem de um valor simples para a recusa ser do CHECK.
select testes.criar_empresa('Grupo Vinculo Base') as emp_base \gset
select set_config('testes.tenant_base', :'emp_base', false);

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values (current_setting('testes.tenant_base')::uuid, 'bitrix24',
                    'fornecedor_exterior', gen_random_uuid(), 'deal', '9', 'envia')
  $insert$,
  '23514', null, '06 sistema fora do dominio e recusado');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values (current_setting('testes.tenant_base')::uuid, 'gifts',
                    'fornecedor_exterior', gen_random_uuid(), 'seller', '9', 'espelha')
  $insert$,
  '23514', null, '07 direcao fora da lista e recusada');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao, situacao)
            values (current_setting('testes.tenant_base')::uuid, 'gifts',
                    'fornecedor_exterior', gen_random_uuid(), 'seller', '9', 'ambos', 'quebrado')
  $insert$,
  '23514', null, '08 situacao fora da lista e recusada');

-- 4. service_role insere e a situacao nasce pendente.
select testes.entrar_como_servico();

insert into public.vinculo_externo
  (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
values
  (:'emp_base'::uuid, 'gifts', 'fornecedor_exterior', gen_random_uuid(), 'seller', 'seller-77', 'ambos');

select testes.sair();

select is(
  (select situacao from public.vinculo_externo where id_externo = 'seller-77'),
  'pendente', '09 a situacao nasce pendente');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            select tenant_id, sistema, entidade_local, id_local, entidade_externa, 'seller-outro', direcao
              from public.vinculo_externo
             where id_externo = 'seller-77'
  $insert$,
  '23505', null, '10 o trio sistema, entidade_local e id_local e unico');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values ('gifts', 'fornecedor_exterior', gen_random_uuid(), 'seller', 'x1', 'ambos')
  $insert$,
  '23502', null, '11 sem tenant_id e sem sessao o insert falha com 23502');

select throws_ok(
  $update$ update public.vinculo_externo set sistema = 'bitrix24' where id_externo = 'seller-77' $update$,
  '23514', null, '12 a troca de sistema tambem passa pelo dominio');

-- 5. G26: comprador nao le; coordenador e administrador leem so o proprio grupo.
select testes.criar_empresa('Grupo Vinculo A') as emp_a \gset
select testes.criar_empresa('Grupo Vinculo B') as emp_b \gset
select testes.criar_usuario('admin.vinc.a@teste.local', 'admin', :'emp_a') as admin_a \gset
select testes.criar_usuario('coord.vinc.a@teste.local', 'coordinator', :'emp_a') as coord_a \gset
select testes.criar_usuario('comprador.vinc.a@teste.local', 'buyer', :'emp_a') as comp_a \gset
select testes.criar_usuario('admin.vinc.b@teste.local', 'admin', :'emp_b') as admin_b \gset

insert into public.vinculo_externo
  (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
values
  (:'emp_a'::uuid, 'singu', 'fornecedor_exterior', gen_random_uuid(), 'fornecedor', 'singu-1', 'recebe'),
  (:'emp_b'::uuid, 'singu', 'fornecedor_exterior', gen_random_uuid(), 'fornecedor', 'singu-2', 'recebe');

select testes.entrar_como(:'comp_a');
select is(
  (select count(*) from public.vinculo_externo),
  0::bigint, '13 comprador le zero linhas');
select testes.sair();

select testes.entrar_como(:'coord_a');
select is(
  (select count(*) from public.vinculo_externo where tenant_id = :'emp_a'::uuid),
  1::bigint, '14 coordenador le o vinculo do proprio grupo');
select testes.sair();

select testes.entrar_como(:'admin_a');
select is(
  (select count(*) from public.vinculo_externo where tenant_id = :'emp_b'::uuid),
  0::bigint, '15 administrador nao ve o vinculo de outro grupo');
select is(
  (select count(*) from public.vinculo_externo),
  1::bigint, '16 administrador ve so o vinculo do proprio grupo');
select testes.sair();

select testes.entrar_como(:'admin_b');
select is(
  (select count(*) from public.vinculo_externo),
  1::bigint, '17 o administrador do grupo B ve so o vinculo do grupo B');
select testes.sair();

-- 6. Escrita: nada para authenticated, tudo para service_role.
select throws_ok(
  $insert$ set local role authenticated; insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values (current_setting('testes.tenant_base')::uuid, 'dp',
                    'colaborador_contato', gen_random_uuid(), 'colaborador', 'dp-1', 'envia')
  $insert$,
  '42501', null, '18 authenticated nao insere em vinculo_externo');

select is(
  (select count(*) from pg_policies where schemaname = 'public' and tablename = 'vinculo_externo'),
  2::bigint, '19 vinculo_externo tem duas politicas: leitura por papel e isolamento');

select * from finish();

rollback;