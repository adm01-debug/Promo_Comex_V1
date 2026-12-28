begin;
create extension if not exists pgtap;
select plan(31);

-- 1. As sete tabelas do contrato existem, com RLS ligada
select has_table('public', 'tarefas', 'tarefas existe');
select has_table('public', 'tarefa_quadros', 'tarefa_quadros existe');
select has_table('public', 'tarefa_colunas', 'tarefa_colunas existe');
select has_table('public', 'tarefa_checklist', 'tarefa_checklist existe');
select has_table('public', 'tarefa_eventos', 'tarefa_eventos existe');
select has_table('public', 'tarefa_inbox', 'tarefa_inbox existe');
select has_table('public', 'regras_tarefa', 'regras_tarefa existe');

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
      and c.relname in ('tarefas','tarefa_quadros','tarefa_colunas','tarefa_checklist',
                        'tarefa_eventos','tarefa_inbox','regras_tarefa')),
  7, 'as sete tabelas do contrato tem RLS ligada');

-- 2. O motor completo: funcoes que o resto do sistema chama
select has_function('public', 'tarefas_pode', array['text','uuid','uuid','text'],
                    'tarefas_pode(text, uuid, uuid, text) existe');
select has_function('public', 'tarefas_processar_evento',
                    array['uuid','text','text','jsonb'], 'tarefas_processar_evento existe');
select has_function('public', 'tarefas_varrer_atrasos',
                    array['timestamp with time zone'], 'tarefas_varrer_atrasos existe');
select has_view('public', 'tarefa_inbox_sem_tratador', 'a view do inbox existe');

-- 3. O quadro Importação: um quadro, seis colunas, uma por status
select is(
  (select count(*)::int from public.tarefa_quadros where sistema = 'comex'),
  1, 'existe exatamente um quadro do sistema comex');

select is(
  (select count(*)::int from public.tarefa_quadros
    where sistema = 'comex' and slug = 'importacao' and nome = 'Importação'
      and tipo = 'time' and time_id = 'importacao' and posicao = 0
      and distribuicao = 'fila' and exigir_resultado = 'regra' and ativo),
  1, 'o quadro e importacao/Importação, tipo time, fila, exigir resultado pela regra');

select is(
  (select count(*)::int from public.tarefa_colunas c
     join public.tarefa_quadros q on q.id = c.quadro_id
    where q.sistema = 'comex' and c.ativo),
  6, 'o quadro tem seis colunas ativas');

select is(
  (select string_agg(c.status, ',' order by c.posicao) from public.tarefa_colunas c
     join public.tarefa_quadros q on q.id = c.quadro_id
    where q.sistema = 'comex'),
  'backlog,todo,doing,waiting,done,cancelled',
  'as seis colunas cobrem os seis status, na ordem');

select is(
  (select string_agg(c.nome, ',' order by c.posicao) from public.tarefa_colunas c
     join public.tarefa_quadros q on q.id = c.quadro_id
    where q.sistema = 'comex'),
  'Backlog,A fazer,Em andamento,Aguardando,Concluído,Cancelado',
  'os nomes das colunas sao os do plano');

select is(
  (select count(*)::int from public.tarefa_colunas c
     join public.tarefa_quadros q on q.id = c.quadro_id
    where q.sistema = 'comex' and c.limite_cartoes is not null),
  0, 'nenhuma coluna com limite de cartoes');

select is(
  (select time_id from public.tarefa_times_dp where dp_departamento = 'importacao'),
  'importacao', 'o de-para do DP tem o time importacao');

-- 4. Nada de regra: as regras do Comex sao da E301
select is(
  (select count(*)::int from public.regras_tarefa where sistema = 'comex'),
  0, 'nenhuma regra de tarefa do comex nesta etapa');

-- 5. O aplicativo nao apaga tarefa (o kit nao da delete)
select ok(not has_table_privilege('authenticated', 'public.tarefas', 'DELETE'),
  'authenticated sem DELETE em tarefas');
select ok(not has_table_privilege('authenticated', 'public.tarefa_quadros', 'DELETE'),
  'authenticated sem DELETE em tarefa_quadros');
select ok(has_table_privilege('authenticated', 'public.tarefas', 'SELECT'),
  'authenticated le tarefas (o que o RLS filtra)');

-- 6. Sem vinculo em acesso_usuario, o logado nao enxerga nada
select testes.entrar_como('00000000-0000-0000-0000-0000000000e1');
select is(
  (select count(*)::int from public.tarefas),
  0, 'usuario sem linha em acesso_usuario le zero tarefas');
select is(
  (select count(*)::int from public.tarefa_quadros),
  0, 'usuario sem linha em acesso_usuario le zero quadros');
select testes.sair();

-- 7. Repetir o bloco do quadro nao duplica nada
-- (o corpo do DO da migracao, rodado de novo, sem o insert do quadro)
do $t$
begin
  insert into public.tarefa_colunas (quadro_id, nome, status, posicao, ativo)
  select q.id, c.nome, c.status, c.pos, true
    from public.tarefa_quadros q,
         (values ('Backlog','backlog',0), ('A fazer','todo',1), ('Em andamento','doing',2),
                 ('Aguardando','waiting',3), ('Concluído','done',4), ('Cancelado','cancelled',5)
         ) as c(nome, status, pos)
   where q.sistema = 'comex' and q.slug = 'importacao'
     and not exists (select 1 from public.tarefa_colunas x
                      where x.quadro_id = q.id and x.status = c.status);

  insert into public.tarefa_quadros (sistema, time_id, nome, tipo, slug, posicao, distribuicao, exigir_resultado, ativo)
  select 'comex', 'importacao', 'Importação', 'time', 'importacao', 0, 'fila', 'regra', true
   where not exists (select 1 from public.tarefa_quadros where sistema = 'comex' and slug = 'importacao');
end $t$;

select is((select count(*)::int from public.tarefa_quadros where sistema = 'comex'),
          1, 'rodar o bloco do quadro de novo nao cria quadro novo');
select is(
  (select count(*)::int from public.tarefa_colunas c join public.tarefa_quadros q on q.id = c.quadro_id
    where q.sistema = 'comex'),
  6, 'rodar o bloco do quadro de novo nao cria coluna nova');

-- 8. O que o modelo garante: status fora da lista e recusado, e tarefa sem titulo tambem
select throws_ok(
  $$insert into public.tarefas (sistema, quadro_id, titulo, status)
    select 'comex', q.id, 'Teste', 'concluida' from public.tarefa_quadros q where q.sistema = 'comex' limit 1$$,
  '23514', null, 'status fora da lista do kit e recusado');

select throws_ok(
  $$insert into public.tarefas (sistema, quadro_id, titulo, status)
    select 'comex', q.id, '   ', 'todo' from public.tarefa_quadros q where q.sistema = 'comex' limit 1$$,
  '23514', null, 'tarefa sem titulo e recusada');

-- 9. Uma tarefa de verdade entra na coluna A fazer
insert into public.tarefas (sistema, quadro_id, titulo, status, chave_idempotencia)
select 'comex', q.id, 'Conferir invoice do fornecedor', 'todo', 'comex.teste.invoice'
  from public.tarefa_quadros q where q.sistema = 'comex';

select is(
  (select count(*)::int from public.tarefas where sistema = 'comex' and status = 'todo'),
  1, 'uma tarefa nasce em A fazer');

select is(
  (select count(*)::int from public.tarefa_eventos e
     join public.tarefas t on t.id = e.tarefa_id
    where t.sistema = 'comex'),
  1, 'a tarefa nasce com um evento registrado (o gatilho do kit)');

select * from finish();
rollback;
