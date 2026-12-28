-- E027 — notificações e preferências: dono lê e altera só as suas, ninguém lê as dos
-- outros, quem cria para outra pessoa é service_role, e a empresa isola as linhas.
begin;
select plan(30);

select has_table('public'::name, 'notifications'::name, '1 notifications existe');
select has_table('public'::name, 'notification_preferences'::name, '2 notification_preferences existe');

select is((select count(*) from pg_class c where c.oid in
            ('public.notifications'::regclass, 'public.notification_preferences'::regclass)
             and c.relrowsecurity), 2::bigint,
  '3 RLS ligada nas duas tabelas');

-- Colunas iguais às da origem (types.ts do molde) mais tenant_id.
select is((select count(*) from information_schema.columns
            where table_schema = 'public' and table_name = 'notifications'), 14::bigint,
  '4 notifications tem as 13 colunas do molde mais tenant_id');
select is((select count(*) from information_schema.columns
            where table_schema = 'public' and table_name = 'notification_preferences'), 14::bigint,
  '5 notification_preferences tem as 13 colunas do molde mais tenant_id');
select is((select column_default from information_schema.columns
            where table_schema = 'public' and table_name = 'notifications'
              and column_name = 'priority'), '''medium''::text',
  '6 priority nasce com o padrão medium do molde');
select is((select is_nullable from information_schema.columns
            where table_schema = 'public' and table_name = 'notifications'
              and column_name = 'tenant_id'), 'NO',
  '7 tenant_id é obrigatório');

select ok(not has_table_privilege('anon', 'public.notifications', 'select'),
  '8 anon não lê notificações');
select ok(not has_table_privilege('anon', 'public.notification_preferences', 'select'),
  '9 anon não lê preferências');
select ok(has_table_privilege('authenticated', 'public.notifications', 'insert'),
  '10 authenticated insere (a política limita ao próprio usuário)');
select ok(has_table_privilege('service_role', 'public.notifications', 'insert'),
  '11 service_role cria aviso para qualquer usuário');
select is((select count(*) from pg_policies
            where schemaname = 'public' and tablename = 'notifications'
              and cmd = 'INSERT' and with_check = 'true'), 0::bigint,
  '12 nenhuma política de insert aberta a todos');
select ok(not has_function_privilege('authenticated', 'public.zz_notificacoes_preenchem_empresa()', 'execute'),
  '13 a função de gatilho não é executável por authenticated');
select is((select count(*) from pg_trigger
            where tgrelid = 'public.notification_preferences'::regclass
              and tgname = 'notification_preferences_marcar_atualizacao' and not tgisinternal),
  1::bigint, '14 gatilho de updated_at das preferências existe');

-- Cenário: empresa A com dois usuários (a e b) e empresa B com outro.
create temp table cenario as
  select testes.criar_empresa('E027 A') as empresa_a,
         testes.criar_empresa('E027 B') as empresa_b;

create temp table quem (chave text, uid uuid);

insert into quem (chave, uid) values
  ('a',     testes.criar_usuario('e027-a@teste.local', 'buyer', (select empresa_a from cenario))),
  ('b',     testes.criar_usuario('e027-b@teste.local', 'buyer', (select empresa_a from cenario))),
  ('outro', testes.criar_usuario('e027-outro@teste.local', 'buyer', (select empresa_b from cenario)));

grant select on quem, cenario to authenticated;

-- Caso 1: a recebe um aviso por service_role.
insert into public.notifications (user_id, type, title, message, tenant_id)
values ((select uid from quem where chave = 'a'), 'pedido', 'Pedido 1',
        'O pedido 1 foi aprovado.', (select empresa_a from cenario));

-- Caso 2: a lê a própria notificação.
select testes.entrar_como((select uid from quem where chave = 'a'));
select is((select count(*) from public.notifications), 1::bigint,
  '15 a lê a notificação que recebeu');

-- Caso 3: a marca a sua como lida.
update public.notifications set read = true where user_id = auth.uid();
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'a'));
select is((select count(*) from public.notifications where read), 1::bigint,
  '16 a marca a própria notificação como lida');

-- Caso 4: b não lê e não altera a de a.
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'b'));
select is((select count(*) from public.notifications), 0::bigint,
  '17 b não lê a notificação de a');
select is((select count(*) from public.notifications
            where user_id = (select uid from quem where chave = 'a')), 0::bigint,
  '18 b não enxerga a linha de a nem por filtro direto');
update public.notifications set read = false where user_id = (select uid from quem where chave = 'a');
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'a'));
select is((select count(*) from public.notifications where read), 1::bigint,
  '19 b não alterou a notificação de a');

-- Caso 5: a grava a própria preferência.
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'a'));
insert into public.notification_preferences (user_id, tenant_id, email_notifications)
values (auth.uid(), (select empresa_a from cenario), true);
select is((select email_notifications from public.notification_preferences
            where user_id = auth.uid()), true,
  '20 a grava e lê a própria preferência');
select is((select count(*) from public.notification_preferences), 1::bigint,
  '21 a vê só a própria preferência');

-- Caso 6: b não lê a preferência de a.
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'b'));
select is((select count(*) from public.notification_preferences), 0::bigint,
  '22 b não lê a preferência de a');

-- Caso 7: anon não chega nas tabelas: sem grant, o acesso é recusado.
select testes.sair();
select ok(not has_table_privilege('anon', 'public.notifications', 'select'),
  '23 anon não lê notificações (sem privilégio)');
select ok(not has_table_privilege('anon', 'public.notification_preferences', 'select'),
  '24 anon não lê preferências (sem privilégio)');

-- Caso extra 1: usuário da empresa B recebe aviso próprio e continua sem ver o de a.
insert into public.notifications (user_id, type, title, message, tenant_id)
values ((select uid from quem where chave = 'outro'), 'pedido', 'Pedido 9',
        'Aviso da empresa B.', (select empresa_b from cenario));
select testes.entrar_como((select uid from quem where chave = 'outro'));
select is((select count(*) from public.notifications), 1::bigint,
  '25 usuário da empresa B lê só o próprio aviso');
select is((select count(*) from public.notifications
            where user_id = (select uid from quem where chave = 'a')), 0::bigint,
  '26 usuário da empresa B não vê o aviso da empresa A');

-- Caso extra 2: b da mesma empresa de a não vê o aviso de a (colega não é dono).
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'b'));
select is((select count(*) from public.notifications), 0::bigint,
  '27 colega da mesma empresa não lê o aviso alheio');

-- Caso extra 3: a apaga o próprio aviso (a origem dá delete; aqui também).
select testes.sair();
select testes.entrar_como((select uid from quem where chave = 'a'));
delete from public.notifications where user_id = auth.uid();
select is((select count(*) from public.notifications), 0::bigint,
  '28 a apaga o próprio aviso');
select testes.sair();
select is((select count(*) from public.notifications
            where user_id = (select uid from quem where chave = 'a')), 0::bigint,
  '29 o aviso de a saiu da tabela');

-- Caso extra 4: anon não insere notificação.
select ok(not has_table_privilege('anon', 'public.notifications', 'insert'),
  '30 anon não insere notificação');

select * from finish();
rollback;
