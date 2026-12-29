-- E039 — vínculo com outro sistema do ecossistema: estrutura, restrições e grupo G26.
begin;

create extension if not exists pgtap with schema extensions;

select plan(19);

-- 1. Estrutura: a tabela existe, no molde [PADRAO], e o domínio tem os onze valores.
select has_table('public', 'vinculo_externo', '01 vinculo_externo existe');

select is(
  (select count(*) from unnest(enum_range(null::public.sistema_externo))),
  11::bigint, '02 o dominio sistema_externo tem onze valores');

select is(
  (select count(*) from unnest(enum_range(null::public.sistema_externo)) as e(valor)
    where e.valor::text in ('supply', 'gifts', 'finance', 'singu', 'estoki', 'loggi',
                            'zapp', 'dp', 'logcomex', 'rastreio', 'portal_unico')),
  11::bigint, '03 os onze valores do contrato existem no dominio');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'vinculo_externo'
      and column_name in ('id', 'tenant_id', 'created_at', 'updated_at', 'created_by', 'updated_by')),
  6::bigint, '04 as seis colunas padrao existem');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'vinculo_externo'
      and column_name in ('cancelado_em', 'cancelado_por', 'motivo_cancelamento')),
  0::bigint, '05 vinculo_externo nao recebe colunas de cancelamento (D-25)');

select fk_ok('public', 'vinculo_externo', 'tenant_id', 'public', 'tenants', 'id',
             '06 vinculo_externo.tenant_id aponta para tenants');

-- 2. Restrições de domínio.
select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values (current_setting('testes.emp_base')::uuid, 'bitrix24', 'fornecedor_exterior', gen_random_uuid(), 'deal', '9', 'envia')
  $insert$,
  '23514', null, '07 sistema fora do dominio e recusado');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values (current_setting('testes.emp_base')::uuid, 'gifts', 'fornecedor_exterior', gen_random_uuid(), 'seller', '9', 'espelha')
  $insert$,
  '23514', null, '08 direcao fora da lista e recusada');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao, situacao)
            values (current_setting('testes.emp_base')::uuid, 'gifts', 'fornecedor_exterior', gen_random_uuid(), 'seller', '9', 'ambos', 'quebrado')
  $insert$,
  '23514', null, '09 situacao fora da lista e recusada');

-- 3. service_role insere e a situação nasce pendente.
select testes.entrar_como_servico();

insert into public.vinculo_externo
  (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
values
  (:'emp_base'::uuid, 'gifts', 'fornecedor_exterior',
   gen_random_uuid(), 'seller', 'seller-77', 'ambos');

select testes.sair();

select is(
  (select situacao from public.vinculo_externo where id_externo = 'seller-77'),
  'pendente', '10 a situacao nasce pendente');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            select tenant_id, sistema, entidade_local, id_local, entidade_externa, 'seller-outro', direcao
              from public.vinculo_externo
  $insert$,
  '23505', null, '11 o trio sistema, entidade_local e id_local e unico');

select throws_ok(
  $insert$ insert into public.vinculo_externo
              (sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values ('gifts', 'fornecedor_exterior', gen_random_uuid(), 'seller', 'x1', 'ambos')
  $insert$,
  '23502', null, '12 sem tenant_id e sem sessao o insert falha com 23502');

-- 4. Grupo G26: comprador nao le; administrador le a do proprio grupo; coordenador le.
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

-- 5. Escrita: nada para authenticated, tudo para service_role.
select throws_ok(
  $insert$ insert into public.vinculo_externo
              (tenant_id, sistema, entidade_local, id_local, entidade_externa, id_externo, direcao)
            values (current_setting('testes.emp_base')::uuid, 'dp', 'colaborador_contato', gen_random_uuid(), 'colaborador', 'dp-1', 'envia')
  $insert$,
  '42501', null, '17 authenticated nao insere em vinculo_externo');

select is(
  (select count(*) from pg_policies where schemaname = 'public' and tablename = 'vinculo_externo'),
  2::bigint, '18 vinculo_externo tem duas politicas, sem nenhuma de escrita');

select is(
  (select (has_table_privilege('anon', 'public.vinculo_externo', 'select'),
           has_table_privilege('authenticated', 'public.vinculo_externo', 'select'),
           has_table_privilege('authenticated', 'public.vinculo_externo', 'insert'),
           has_table_privilege('authenticated', 'public.vinculo_externo', 'update'),
           has_table_privilege('authenticated', 'public.vinculo_externo', 'delete'),
           has_table_privilege('service_role', 'public.vinculo_externo', 'insert'))),
  (false, true, false, false, false, true),
  '19 anon fora, authenticated so le, service_role escreve');

select * from finish();

rollback;