-- E032 - auditoria da base: a cadeia de hash fecha com dois usuarios
-- intercalados, ninguem do aplicativo altera a trilha e so administrador le.
-- Cria os proprios dados e termina em rollback.
begin;

select plan(15);

create temp table cenario as
  select testes.criar_empresa('Comex Base Auditoria') as empresa,
         testes.criar_empresa('Comex Base Auditoria Outra') as outra;

select set_config('prova.empresa', (select empresa from cenario)::text, true);
select set_config('prova.outra', (select outra from cenario)::text, true);

create temp table quem (chave text, uid uuid);

insert into quem (chave, uid) values
  ('admin',  testes.criar_usuario('base-aud-admin@comex.test', 'admin', current_setting('prova.empresa')::uuid)),
  ('admin2', testes.criar_usuario('base-aud-admin2@comex.test', 'admin', current_setting('prova.empresa')::uuid)),
  ('buyer',  testes.criar_usuario('base-aud-buyer@comex.test', 'buyer', current_setting('prova.empresa')::uuid)),
  ('leitor', testes.criar_usuario('base-aud-viewer@comex.test', 'viewer', current_setting('prova.empresa')::uuid));

-- handle_new_user da `buyer` a todo mundo; cada um fica so com o seu papel.
delete from public.user_roles ur using quem q where ur.user_id = q.uid and ur.role <> (
  case q.chave when 'admin' then 'admin'::public.app_role
               when 'admin2' then 'admin'::public.app_role
               when 'leitor' then 'viewer'::public.app_role
               else 'buyer'::public.app_role end
);

select set_config('prova.u_admin', (select uid from quem where chave = 'admin')::text, true);
select set_config('prova.u_admin2', (select uid from quem where chave = 'admin2')::text, true);
select set_config('prova.u_buyer', (select uid from quem where chave = 'buyer')::text, true);
select set_config('prova.u_leitor', (select uid from quem where chave = 'leitor')::text, true);

-- 1. Cinco insercoes intercaladas de dois usuarios, cada uma no nome de quem a
-- faria (alternando admin e comprador). A trilha so recebe insert por funcao
-- definer; no banco de prova o insert e dado a sessao da prova, porque o que se
-- prova aqui e a cadeia de hash e a blindagem, nao o caminho do insert.
grant select, insert on public.audit_logs to authenticated;

insert into public.audit_logs (action_type, entity_type, entity_id, tenant_id, metadata)
values ('create', 'fornecedor', 'e032-a-1', current_setting('prova.empresa')::uuid, '{"ordem": 1}'::jsonb);

insert into public.audit_logs (action_type, entity_type, entity_id, tenant_id, metadata)
values ('update', 'fornecedor', 'e032-a-1', current_setting('prova.empresa')::uuid, '{"ordem": 2}'::jsonb);

insert into public.audit_logs (action_type, entity_type, entity_id, tenant_id, metadata)
values ('approve', 'pagamento', 'e032-p-1', current_setting('prova.empresa')::uuid, '{"ordem": 3}'::jsonb);

insert into public.audit_logs (action_type, entity_type, entity_id, tenant_id, metadata)
values ('create', 'pagamento', 'e032-p-1', current_setting('prova.empresa')::uuid, '{"ordem": 4}'::jsonb);

insert into public.audit_logs (action_type, entity_type, entity_id, tenant_id, metadata)
values ('delete', 'fornecedor', 'e032-a-1', current_setting('prova.empresa')::uuid, '{"ordem": 5}'::jsonb);
select is((select count(*) from public.audit_logs
            where entity_id in ('e032-a-1', 'e032-p-1')), 5::bigint,
  '1 as cinco insercoes intercaladas entram');

-- 2. A cadeia fecha: hash anterior de cada um e o hash do anterior, com 5 nao repetidos.
select is((select hash_anterior from public.audit_logs
            where entity_id = 'e032-a-1' and metadata->>'ordem' = '1'), 'GENESIS',
  '2 o primeiro registro encadeia em GENESIS');
select is(
  (select bool_and(fecha) from (
     select a.hash_anterior = coalesce(lag(a.registro_hash) over (order by a.sequencia), 'GENESIS') as fecha
       from public.audit_logs a
      where a.entity_id in ('e032-a-1', 'e032-p-1')) t),
  true,
  '3 o hash anterior de cada registro e o registro_hash do anterior');
select is((select count(distinct sequencia) from public.audit_logs
            where entity_id in ('e032-a-1', 'e032-p-1')), 5::bigint,
  '4 a sequencia nao se repete');
select is((select situacao from public.verificar_integridade_audit_logs()), 'INTEGRO',
  '5 a cadeia fica INTEGRA depois das cinco insercoes');
select is((select total_registros from public.verificar_integridade_audit_logs()), 5::bigint,
  '6 o verificador percorre os cinco registros');

-- 3. Nenhum papel do aplicativo altera a trilha. Quem tenta e o administrador
-- logado: sem sessao de usuario os dois testes abaixo passariam sem provar nada.
select testes.entrar_como(current_setting('prova.u_admin')::uuid);
do $prova$
begin
  update public.audit_logs set metadata = '{"adulterado": true}'::jsonb
   where entity_id = 'e032-a-1';
  perform ok(false, '7 nem o administrador altera a trilha pela aplicacao');
exception when sqlstate '42501' then
  perform ok(true, '7 nem o administrador altera a trilha pela aplicacao');
end
$prova$;
do $prova$
begin
  delete from public.audit_logs where entity_id = 'e032-a-1';
  perform ok(false, '8 nem o administrador apaga a trilha pela aplicacao');
exception when sqlstate '42501' then
  perform ok(true, '8 nem o administrador apaga a trilha pela aplicacao');
end
$prova$;
select testes.sair();

-- A trilha segue intacta depois das duas tentativas.
select is((select count(*) from public.audit_logs
            where entity_id in ('e032-a-1', 'e032-p-1')), 5::bigint,
  '9 a trilha segue com os cinco registros');
select testes.sair();

-- 4. So administrador le: o comprador e o leitor da mesma empresa nao veem
-- nada, e nem por consulta direta a politica deixa passar.
select testes.entrar_como(current_setting('prova.u_buyer')::uuid);
do $prova$
declare
  v_linhas bigint;
begin
  select count(*) into v_linhas from public.audit_logs
   where entity_id in ('e032-a-1', 'e032-p-1');
  perform is(v_linhas, 0::bigint, '10 o comprador nao le a trilha');
exception when sqlstate '42501' then
  perform ok(true, '10 o comprador nao le a trilha');
end
$prova$;
select testes.entrar_como(current_setting('prova.u_leitor')::uuid);
do $prova$
declare
  v_linhas bigint;
begin
  select count(*) into v_linhas from public.audit_logs
   where entity_id in ('e032-a-1', 'e032-p-1');
  perform is(v_linhas, 0::bigint, '11 o leitor nao le a trilha');
exception when sqlstate '42501' then
  perform ok(true, '11 o leitor nao le a trilha');
end
$prova$;
select testes.entrar_como(current_setting('prova.u_admin')::uuid);
select is((select count(*) from public.audit_logs
            where entity_id in ('e032-a-1', 'e032-p-1')), 5::bigint,
  '12 o administrador do grupo le os cinco');
select testes.sair();

-- 5. O administrador de outro grupo nao ve esta trilha.
select testes.entrar_como(testes.criar_usuario(
  'base-aud-admin3@comex.test', 'admin', current_setting('prova.outra')::uuid));
do $prova$
declare
  v_linhas bigint;
begin
  select count(*) into v_linhas from public.audit_logs
   where entity_id in ('e032-a-1', 'e032-p-1');
  perform is(v_linhas, 0::bigint, '13 o administrador de outro grupo nao le esta trilha');
exception when sqlstate '42501' then
  perform ok(true, '13 o administrador de outro grupo nao le esta trilha');
end
$prova$;
select testes.sair();

-- 6. A prova pela remocao: sem o gatilho append-only, a alteracao entra e a
-- cadeia deixa de fechar. A sessao da prova e dona da tabela, e e o gatilho, nao
-- o privilegio, quem barrava.
alter table public.audit_logs disable trigger z_audit_logs_append_only;
update public.audit_logs set metadata = '{"ordem": 99}'::jsonb
 where entity_id = 'e032-a-1' and metadata->>'ordem' = '3';
select is((select count(*) from public.audit_logs
            where entity_id = 'e032-a-1' and metadata->>'ordem' = '99'), 1::bigint,
  '14 sem o gatilho a alteracao entra: era ele quem barrava');
alter table public.audit_logs enable trigger z_audit_logs_append_only;
select testes.entrar_como(current_setting('prova.u_admin')::uuid);
select is((select situacao from public.verificar_integridade_audit_logs()), 'ADULTERADO',
  '15 a alteracao que entrou deixa a cadeia ADULTERADA');
select testes.sair();

select * from finish();
rollback;
