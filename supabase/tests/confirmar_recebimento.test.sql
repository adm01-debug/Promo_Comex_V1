-- E179: confirmar_recebimento fecha a conferencia, grava o marco e abre ocorrencia e reclamacao.
begin;
create extension if not exists pgtap with schema extensions;

select plan(14);

select has_function('public', 'confirmar_recebimento', array['uuid','jsonb','text'],
  '01 confirmar_recebimento tem a assinatura do contrato');
select is(has_function_privilege('anon', 'public.confirmar_recebimento(uuid,jsonb,text)', 'execute'),
  false, '02 anon nao executa confirmar_recebimento');

select testes.criar_empresa('Grupo Recebimento Base') as emp_rb \gset
select testes.criar_usuario('conferente@recebimento.test', 'assistente', :'emp_rb') as u_conferente \gset
select testes.criar_usuario('curioso@recebimento.test', 'viewer', :'emp_rb') as u_curioso \gset
select set_config('testes.emp', :'emp_rb', false);
select set_config('testes.conferente', :'u_conferente', false);
select set_config('testes.curioso', :'u_curioso', false);

-- 03: sem quantidade recebida do item a conferencia nao fecha
select testes.entrar_como(:'u_conferente'::uuid);
select throws_ok(
  format($q$select public.confirmar_recebimento(%L::uuid, '[]'::jsonb)$q$,
         current_setting('testes.receb')),
  'P0001', null, '03 recebimento sem item nao fecha');

select testes.sair();

select * from finish();
rollback;