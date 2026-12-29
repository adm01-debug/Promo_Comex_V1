-- E092 — fonte_execucao: regras de fim, contadores, espelho na fonte e RLS por grupo.
begin;

create extension if not exists pgtap with schema extensions;

select plan(20);

-- 1. Estrutura.
select has_table('public', 'fonte_execucao', '01 fonte_execucao existe');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_execucao'
      and column_name in ('cancelado_em', 'cancelado_por', 'motivo_cancelamento')),
  0::bigint, '02 a tabela nao tem colunas de cancelamento (D-32)');

select fk_ok('public', 'fonte_execucao', 'fonte_id', 'public', 'fonte_dados', 'id',
             '03 fonte_id aponta para fonte_dados');

select is(
  (select count(*) from information_schema.role_table_grants
    where table_schema = 'public' and table_name = 'fonte_execucao'
      and grantee = 'anon'),
  0::bigint, '04 anon nao tem nenhum grant');

select ok(
  (select prosecdef from pg_proc where proname = 'fonte_execucao_espelhar_na_fonte'),
  '05 a funcao do gatilho e security definer');

-- 2. Dados de apoio.
select testes.criar_empresa('Grupo Execucao') as emp_e \gset
select set_config('testes.emp_e', :'emp_e', false) is not null as _c1 \gset
select testes.criar_usuario('admin.exec@teste.local', 'admin', :'emp_e') as admin_e \gset
select testes.criar_usuario('coord.exec@teste.local', 'coordinator', :'emp_e') as coord_e \gset
select testes.criar_usuario('comprador.exec@teste.local', 'buyer', :'emp_e') as comp_e \gset

insert into public.fonte_dados (codigo, nome, categoria, tipo)
values ('wmb52_exec', '52wmb', 'embarques', 'arquivo')
returning id as fonte_e \gset
select set_config('testes.fonte_e', :'fonte_e', false) is not null as _c2 \gset

-- 3. Feliz: service_role abre a execucao e a fonte espelha em_andamento.
insert into public.fonte_execucao (tenant_id, fonte_id, gatilho)
values (current_setting('testes.emp_e')::uuid, current_setting('testes.fonte_e')::uuid, 'cron');

select is(
  (select ultima_situacao from public.fonte_dados where id = :'fonte_e'::uuid),
  'em_andamento', '06 a fonte espelha em_andamento ao abrir a execucao');

select ok(
  (select ultima_execucao_em is not null from public.fonte_dados where id = :'fonte_e'::uuid),
  '07 a fonte recebe ultima_execucao_em');

-- 4. Conclusao com contadores.
update public.fonte_execucao
   set situacao = 'concluida',
       concluida_em = now(),
       itens_lidos = 10,
       itens_novos = 8
 where fonte_id = :'fonte_e'::uuid;

select is(
  (select ultima_situacao from public.fonte_dados where id = :'fonte_e'::uuid),
  'concluida', '08 a fonte espelha concluida ao concluir');

select is(
  (select (itens_lidos, itens_novos) from public.fonte_execucao where fonte_id = :'fonte_e'::uuid),
  (10, 8), '09 os contadores foram gravados');

-- 5. Execucao mais antiga inserida depois nao sobrescreve a fonte.
insert into public.fonte_execucao (tenant_id, fonte_id, gatilho, iniciada_em, situacao)
values (current_setting('testes.emp_e')::uuid, current_setting('testes.fonte_e')::uuid, 'manual', now() - interval '2 hours', 'agendada');

select is(
  (select ultima_situacao from public.fonte_dados where id = :'fonte_e'::uuid),
  'concluida', '10 execucao mais antiga nao sobrescreve a situacao da fonte');

-- 6. Recusas de regra.
select throws_ok(
  $insert$ insert into public.fonte_execucao (fonte_id, gatilho)
            select fonte_id, 'cron' from public.fonte_execucao limit 1 $insert$,
  '23502', null, '11 sem tenant_id e sem sessao o insert falha com 23502');

select throws_ok(
  $insert$ insert into public.fonte_execucao (tenant_id, fonte_id, gatilho, situacao)
            values (current_setting('testes.emp_e')::uuid, current_setting('testes.fonte_e')::uuid,
                    'cron', 'falhou') $insert$,
  '23514', null, '12 falhou sem erro_resumo e recusado');

select throws_ok(
  $insert$ insert into public.fonte_execucao (tenant_id, fonte_id, gatilho, situacao)
            values (current_setting('testes.emp_e')::uuid, current_setting('testes.fonte_e')::uuid,
                    'cron', 'concluida') $insert$,
  '23514', null, '13 concluida sem concluida_em e recusada');

select throws_ok(
  $insert$ insert into public.fonte_execucao (tenant_id, fonte_id, gatilho, itens_lidos)
            values (current_setting('testes.emp_e')::uuid, current_setting('testes.fonte_e')::uuid,
                    'cron', -1) $insert$,
  '23514', null, '14 contador negativo e recusado');

select throws_ok(
  $insert$ insert into public.fonte_execucao (tenant_id, fonte_id, gatilho)
            values (current_setting('testes.emp_e')::uuid, current_setting('testes.fonte_e')::uuid,
                    'api') $insert$,
  '23514', null, '15 gatilho fora da lista e recusado');

select throws_ok(
  $update$ update public.fonte_execucao set concluida_em = now() - interval '1 day',
                  situacao = 'concluida'
             where fonte_id = (select id from public.fonte_dados limit 1) $update$,
  '23514', null, '16 concluida_em anterior a iniciada_em e recusada');

select throws_ok(
  $insert$ insert into public.fonte_execucao (tenant_id, fonte_id, gatilho)
            values (current_setting('testes.emp_e')::uuid, gen_random_uuid(), 'cron') $insert$,
  '23503', null, '17 fonte inexistente e recusada com 23503');

-- 7. RLS.
select testes.entrar_como(:'comp_e');
select is(
  (select count(*) from public.fonte_execucao),
  0::bigint, '18 comprador le zero linhas');
select testes.sair();

select testes.entrar_como(:'coord_e');
select is(
  (select count(*) from public.fonte_execucao),
  2::bigint, '19 coordenador le as duas execucoes do proprio grupo');
select throws_ok(
  $insert$ insert into public.fonte_execucao (tenant_id, fonte_id, gatilho)
            values ((select tenant_id from public.fonte_execucao limit 1),
                    (select fonte_id from public.fonte_execucao limit 1), 'manual') $insert$,
  '42501', null, '20 coordenador nao insere execucao');
select testes.sair();

select * from finish();

rollback;
