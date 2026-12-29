-- E093 — fonte_item_bruto: camada bronze, unicidade e privilegios.
begin;

create extension if not exists pgtap with schema extensions;

select plan(22);

-- 1. Estrutura.
select has_table('public', 'fonte_item_bruto', '01 fonte_item_bruto existe');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_item_bruto'
      and column_name in ('tenant_id', 'created_at', 'updated_at', 'created_by', 'updated_by')),
  0::bigint, '02 a tabela e [SEM PADRAO]');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_item_bruto'),
  11::bigint, '03 a tabela tem 11 colunas (id, organization_id e as nove do contrato)');

select is(
  (select count(*) from pg_policies where schemaname = 'public' and tablename = 'fonte_item_bruto'),
  0::bigint, '04 nenhuma politica');

select ok(
  (select relrowsecurity from pg_class where oid = 'public.fonte_item_bruto'::regclass),
  '05 RLS ligada');

select ok(
  exists (select 1 from pg_indexes
           where schemaname = 'public' and tablename = 'fonte_item_bruto'
             and indexname = 'idx_fonte_item_bruto_processado_em'
             and indexdef like '%WHERE (processado_em IS NULL)%'),
  '06 o indice de pendentes tem o predicado processado_em IS NULL');

select ok(not has_table_privilege('authenticated', 'public.fonte_item_bruto', 'SELECT'),
          '07 authenticated nao le a camada bronze');
select ok(not has_table_privilege('authenticated', 'public.fonte_item_bruto', 'DELETE'),
          '08 authenticated nao apaga item bruto');
select ok(not has_column_privilege('authenticated', 'public.fonte_item_bruto', 'payload', 'UPDATE'),
          '09 authenticated nao altera o payload');
select ok(not has_column_privilege('service_role', 'public.fonte_item_bruto', 'payload', 'UPDATE'),
          '10 a chave de servico nao altera o payload');
select ok(has_column_privilege('service_role', 'public.fonte_item_bruto', 'processado_em', 'UPDATE'),
          '11 a chave de servico marca processado_em');

select fk_ok('public', 'fonte_item_bruto', 'execucao_id', 'public', 'fonte_execucao', 'id',
             '12 execucao_id aponta para fonte_execucao');

-- 2. Dados de apoio.
select testes.criar_empresa('Grupo Bronze') as emp_b \gset
select testes.criar_usuario('admin.bronze@teste.local', 'admin', :'emp_b') as admin_b \gset
select set_config('testes.emp_b', :'emp_b', false) is not null as _c1 \gset
select organization_id as org_b from public.tenants where id = :'emp_b'::uuid \gset
select set_config('testes.org_b', :'org_b', false) is not null as _c2 \gset

insert into public.fonte_dados (codigo, nome, categoria, tipo)
values ('wmb52_bronze', '52wmb', 'embarques', 'arquivo')
returning id as fonte_b \gset
select set_config('testes.fonte_b', :'fonte_b', false) is not null as _c3 \gset

select testes.entrar_como_servico();
insert into public.fonte_execucao (tenant_id, fonte_id, gatilho)
values (:'emp_b'::uuid, :'fonte_b'::uuid, 'manual')
returning id as exec_b \gset
select set_config('testes.exec_b', :'exec_b', false) is not null as _c4 \gset

-- 3. Feliz: insere embarque, depois marca processado.
insert into public.fonte_item_bruto
       (organization_id, fonte_id, execucao_id, tipo_item, id_externo, hash_conteudo, payload)
values (:'org_b'::uuid, :'fonte_b'::uuid, :'exec_b'::uuid, 'embarque', 'EXP-1',
        encode(sha256(convert_to(jsonb_build_object(
          'original', jsonb_build_object('ncm', '9503'),
          'mapeado', jsonb_build_object('ncm', '9503'))::text, 'UTF8')), 'hex'),
        jsonb_build_object('original', jsonb_build_object('ncm', '9503'),
                           'mapeado', jsonb_build_object('ncm', '9503')));

update public.fonte_item_bruto
   set processado_em = now()
 where execucao_id = :'exec_b'::uuid;
select testes.sair();

select is(
  (select count(*) from public.fonte_item_bruto
    where execucao_id = :'exec_b'::uuid and processado_em is not null),
  1::bigint, '12 insere item bruto e marca processado_em');

-- 4. Recusas, já como chave de serviço.
select testes.entrar_como_servico();

select throws_ok(
  $ins$ insert into public.fonte_item_bruto
          (organization_id, fonte_id, execucao_id, tipo_item, hash_conteudo, payload)
        values (current_setting('testes.org_b')::uuid, current_setting('testes.fonte_b')::uuid,
                current_setting('testes.exec_b')::uuid, 'embarque',
                encode(sha256(convert_to(jsonb_build_object(
                  'original', jsonb_build_object('ncm', '9503'),
                  'mapeado', jsonb_build_object('ncm', '9503'))::text, 'UTF8')), 'hex'),
                jsonb_build_object('original', jsonb_build_object('ncm', '9503'),
                                   'mapeado', jsonb_build_object('ncm', '9503'))) $ins$,
  '23505', null, '13 mesmo conteudo da mesma fonte e tipo e recusado com 23505');

select throws_ok(
  $upd$ update public.fonte_item_bruto set payload = '{}'::jsonb
          where execucao_id = current_setting('testes.exec_b')::uuid $upd$,
  '42501', null, '14 nem a chave de servico altera o payload');


select throws_ok(
  $hash$ insert into public.fonte_item_bruto
           (organization_id, fonte_id, execucao_id, tipo_item, hash_conteudo, payload)
         values (current_setting('testes.org_b')::uuid, current_setting('testes.fonte_b')::uuid,
                 current_setting('testes.exec_b')::uuid, 'empresa', 'abc', '{}'::jsonb) $hash$,
  '23514', null, '15 hash fora do formato sha256 e recusado');

select throws_ok(
  $org$ insert into public.fonte_item_bruto
          (fonte_id, execucao_id, tipo_item, hash_conteudo, payload)
        values (current_setting('testes.fonte_b')::uuid, current_setting('testes.exec_b')::uuid,
                'empresa', repeat('a', 64), '{}'::jsonb) $org$,
  '23502', null, '16 organization_id obrigatorio');

select throws_ok(
  $tipo$ insert into public.fonte_item_bruto
           (organization_id, fonte_id, execucao_id, tipo_item, hash_conteudo, payload)
         values (current_setting('testes.org_b')::uuid, current_setting('testes.fonte_b')::uuid,
                 current_setting('testes.exec_b')::uuid, 'Empresa Nova', repeat('b', 64), '{}'::jsonb) $tipo$,
  '23514', null, '17 tipo_item em maiuscula e com espaco e recusado');

select lives_ok(
  $del$ delete from public.fonte_item_bruto
          where execucao_id = current_setting('testes.exec_b')::uuid $del$,
  '18 a chave de servico apaga item bruto (desfazer importacao, E261)');
select lives_ok(
  $upd2$ update public.fonte_item_bruto set erro_processamento = null
           where execucao_id = current_setting('testes.exec_b')::uuid $upd2$,
  '19 a chave de servico regrava o erro de processamento');

select testes.sair();

select testes.entrar_como(:'admin_b');
select throws_ok(
  $sel$ select count(*) from public.fonte_item_bruto $sel$,
  '42501', null, '21 administrador logado nao le a camada bronze');
select throws_ok(
  $del2$ delete from public.fonte_item_bruto where false $del2$,
  '42501', null, '22 administrador logado nao apaga item bruto');
select testes.sair();

select * from finish();

rollback;