-- E026 — trilha de auditoria: append-only, cadeia de hash e política de leitura.
begin;
select plan(34);

select has_table('public'::name, 'audit_logs'::name, '1 audit_logs existe');
select has_table('public'::name, 'security_logs'::name, '2 security_logs existe');
select has_table('public'::name, 'audit_logs_ancora'::name, '3 audit_logs_ancora existe');

select is((select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid
            where t.typname = 'audit_action_type'), 10::bigint,
  '4 audit_action_type tem os 10 valores do molde');
select is((select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid
            where t.typname = 'audit_entity_type'), 8::bigint,
  '5 audit_entity_type tem os 8 valores do molde');

select is((select count(*) from pg_class c where c.oid in
            ('public.audit_logs'::regclass, 'public.security_logs'::regclass,
             'public.audit_logs_ancora'::regclass) and c.relrowsecurity), 3::bigint,
  '6 RLS ligada nas três tabelas');
select is((select count(*) from pg_policies where schemaname = 'public'
            and tablename = 'audit_logs'), 1::bigint,
  '7 audit_logs tem uma política, só de leitura do administrador');
select is((select count(*) from pg_policies where schemaname = 'public'
            and tablename = 'security_logs'), 1::bigint,
  '8 security_logs tem uma política, só de leitura do administrador');

select ok(not has_table_privilege('anon', 'public.audit_logs', 'select'),
  '9 anon não lê a trilha');
select ok(not has_table_privilege('authenticated', 'public.audit_logs', 'insert'),
  '10 authenticated não insere na trilha');
select ok(not has_table_privilege('authenticated', 'public.audit_logs', 'update'),
  '11 authenticated não altera a trilha');
select ok(not has_table_privilege('authenticated', 'public.audit_logs', 'delete'),
  '12 authenticated não apaga da trilha');
select ok(not has_table_privilege('authenticated', 'public.audit_logs', 'truncate'),
  '13 authenticated não trunca a trilha');
select ok(has_table_privilege('authenticated', 'public.audit_logs', 'select'),
  '14 authenticated lê a trilha (a política filtra)');
select ok(not has_table_privilege('authenticated', 'public.audit_logs_ancora', 'select'),
  '15 authenticated não lê a âncora da cadeia');

-- Cenário: duas empresas, um administrador de cada, um comprador.
create temp table cenario as
  select testes.criar_empresa('Comex Auditoria') as empresa,
         testes.criar_empresa('Comex Auditoria Outra') as outra;

create temp table quem (chave text, papel public.app_role, uid uuid);

insert into quem (chave, papel, uid) values
  ('admin', 'admin',      testes.criar_usuario('e026-admin@teste.local', 'admin', (select empresa from cenario))),
  ('admin_outra', 'admin', testes.criar_usuario('e026-admin2@teste.local', 'admin', (select outra from cenario))),
  ('buyer', 'buyer',      testes.criar_usuario('e026-buyer@teste.local', 'buyer', (select empresa from cenario)));

-- handle_new_user dá `buyer` a todo mundo; aqui cada um precisa só do seu papel.
delete from public.user_roles ur using quem q
 where ur.user_id = q.uid and ur.role <> q.papel;

grant select on quem, cenario to authenticated;
grant insert on public.audit_logs to authenticated;

-- 1) Três inserções, que formam a cadeia.
insert into public.audit_logs (action_type, entity_type, entity_id, tenant_id, metadata)
values ('create', 'fornecedor', 'f-1', (select empresa from cenario), '{"ordem": 1}'::jsonb),
       ('update', 'fornecedor', 'f-1', (select empresa from cenario), '{"ordem": 2}'::jsonb),
       ('approve', 'pagamento', 'p-1', (select empresa from cenario), '{"ordem": 3}'::jsonb);

select is((select count(*) from public.audit_logs where entity_id in ('f-1', 'p-1')), 3::bigint,
  '16 três registros gravados');

select is((select hash_anterior from public.audit_logs where entity_id = 'f-1' and metadata->>'ordem' = '1'),
  'GENESIS', '17 o primeiro registro encadeia em GENESIS');

select is(
  (select string_agg(a.hash_anterior, ',' order by a.sequencia)
     from public.audit_logs a where a.entity_id in ('f-1', 'p-1')),
  'GENESIS,' || (select string_agg(b.registro_hash, ',' order by b.sequencia)
                   from public.audit_logs b
                  where b.entity_id in ('f-1', 'p-1')
                    and b.sequencia < (select max(c.sequencia) from public.audit_logs c
                                        where c.entity_id in ('f-1', 'p-1'))),
  '18 o hash anterior de cada registro é o registro_hash do anterior');

select is((select count(distinct sequencia) from public.audit_logs), 3::bigint,
  '19 a sequência não se repete');

select is((select situacao from public.verificar_integridade_audit_logs()), 'INTEGRO',
  '20 a cadeia recém-gravada está íntegra');
select is((select total_registros from public.verificar_integridade_audit_logs()), 3::bigint,
  '21 o verificador percorre os três registros');

-- 2) Append-only: update, delete e truncate recusados para quem tem privilégio de tabela.
select throws_ok(
  $q$update public.audit_logs set new_values = '{"x": 1}'::jsonb where entity_id = 'f-1'$q$,
  '42501', null, '22 update na trilha é recusado');

select throws_ok(
  $q$delete from public.audit_logs where entity_id = 'f-1'$q$,
  '42501', null, '23 delete na trilha é recusado');

select throws_ok(
  $q$truncate public.audit_logs$q$,
  '42501', null, '24 truncate na trilha é recusado');

-- 3) O hash é prova: adulterar com os gatilhos desligados muda o resultado.
select testes.sair();
alter table public.audit_logs disable trigger z_audit_logs_append_only;
update public.audit_logs set metadata = '{"ordem": 99}'::jsonb
 where entity_id = 'f-1' and metadata->>'ordem' = '2';
alter table public.audit_logs enable trigger z_audit_logs_append_only;

select is((select situacao from public.verificar_integridade_audit_logs()), 'ADULTERADO',
  '25 adulteração é detectada');
select is((select sequencia_divergente from public.verificar_integridade_audit_logs()),
  (select sequencia from public.audit_logs where metadata->>'ordem' = '99'),
  '26 o verificador aponta o registro adulterado');
select is((select verificados_ate from public.verificar_integridade_audit_logs()), 1::bigint,
  '27 o verificador para no primeiro elo divergente');

-- Restaura o conteúdo e a cadeia volta a fechar: o hash é o mesmo de antes.
alter table public.audit_logs disable trigger z_audit_logs_append_only;
update public.audit_logs set metadata = '{"ordem": 2}'::jsonb where metadata->>'ordem' = '99';
alter table public.audit_logs enable trigger z_audit_logs_append_only;
select is((select situacao from public.verificar_integridade_audit_logs()), 'INTEGRO',
  '28 restaurando o conteúdo a cadeia fecha de novo');

-- 4) Quem lê a trilha, pela política. A troca de sessão precisa vir antes da
-- consulta que a mede: como argumento do `entrar_como` dentro da mesma instrução
-- o valor não é atualizado (docs/banco/testes_de_banco.md).
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'admin'));
select is((select count(*) from public.audit_logs), 3::bigint,
  '29 o administrador lê os três registros do próprio grupo');
select is((select count(*) from public.audit_logs where not public.tenant_in_my_group(tenant_id)), 0::bigint,
  '30 o administrador só vê a trilha do próprio grupo');

-- Outra empresa: administrador de outro grupo, com trilha no próprio grupo, não vê a desta.
select testes.sair();
insert into public.audit_logs (action_type, entity_type, entity_id, tenant_id)
values ('create', 'fornecedor', 'g-1', (select outra from cenario));
select testes.entrar_como((select uid from quem where chave = 'admin_outra'));
select is((select count(*) from public.audit_logs where entity_id in ('f-1', 'p-1')), 0::bigint,
  '31 administrador da outra empresa não lê a trilha alheia');
select is((select count(*) from public.audit_logs), 1::bigint,
  '34 administrador da outra empresa lê só a trilha do próprio grupo');
select testes.sair();

-- Comprador autenticado não vê nada, mesmo lendo a tabela.
select testes.entrar_como((select uid from quem where chave = 'buyer'));
select is((select count(*) from public.audit_logs), 0::bigint,
  '32 o comprador não lê a trilha');
select is((select count(*) from public.security_logs), 0::bigint,
  '33 o comprador não lê os eventos de segurança');
select testes.sair();

select * from finish();
rollback;
