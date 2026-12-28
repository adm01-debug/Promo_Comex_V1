-- E022 — modelo de eventos do kit + destino de laco local.
--
-- O que este teste guarda: o barramento nao tem politica (so service_role e
-- security definer chegam), a publicacao e idempotente por chave de negocio,
-- sem destino ativo o evento nao some (vira falha registrada) e um aplicativo
-- logado nao enxerga a fila.

begin;
create extension if not exists pgtap;
select plan(19);

select has_table('public', 'outbox', 'outbox existe');
select has_table('public', 'outbox_entregas', 'outbox_entregas existe');
select has_table('public', 'evento_destinos', 'evento_destinos existe');
select has_table('public', 'evento_publicacao_falha', 'evento_publicacao_falha existe');
select has_table('public', 'evento_inbox', 'evento_inbox existe');
select has_table('public', 'evento_inbox_erros', 'evento_inbox_erros existe');
select has_table('public', 'contratos_produzidos', 'contratos_produzidos existe');

select is(
  (select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
      and c.relname in ('outbox','outbox_entregas','evento_destinos','evento_publicacao_falha',
                        'evento_inbox','evento_inbox_erros','contratos_produzidos')),
  7, 'as sete tabelas do barramento tem RLS ligada');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public'
      and tablename in ('outbox','outbox_entregas','evento_destinos','evento_publicacao_falha',
                        'evento_inbox','evento_inbox_erros','contratos_produzidos')),
  0, 'nenhuma politica no barramento');

select ok(not has_function_privilege('anon', 'public.eventos_publicar(text, text, jsonb, jsonb, text, integer)', 'execute'),
  'anon nao executa eventos_publicar');
select ok(not has_function_privilege('authenticated', 'public.eventos_publicar(text, text, jsonb, jsonb, text, integer)', 'execute'),
  'authenticated nao executa eventos_publicar');
select ok(not has_function_privilege('anon', 'public.eventos_destino_salvar(text, text, text[], text, boolean, integer)', 'execute'),
  'anon nao executa eventos_destino_salvar');
select ok(not has_function_privilege('anon', 'public.eventos_rota_testar(text, text)', 'execute'),
  'anon nao executa eventos_rota_testar');

-- ---------------------------------------------------------------------------
-- (1) e (2) publicar entrega ao destino ativo e a chave de negocio idempotiza
-- ---------------------------------------------------------------------------
create function pg_temp.e022_criar_destino(p_nome text, p_ativo boolean default true)
returns void language sql as $$
  select public.eventos_destino_salvar(
    p_nome, 'http://127.0.0.1:54321/functions/v1/eventos-inbox',
    array['e022.teste'], 'PROMO_EVENTOS_E022', p_ativo);
$$;

select pg_temp.e022_criar_destino('e022.destino');

create temp table e022 as
  select public.eventos_publicar('e022.teste.evento', 'comex',
           '{"ok": true}'::jsonb, '{}'::jsonb, 'nota-1') as evento_id;

select matches((select evento_id from e022), '^[0-9a-f-]{36}$',
  'eventos_publicar devolve o evento_id');

select is(
  (select count(*)::int from public.outbox o, e022
    where o.evento_id = e022.evento_id::uuid),
  1, 'o evento entra na fila de saida uma vez');

select is(
  (select count(*)::int from public.outbox_entregas e, e022
    where e.evento_id = e022.evento_id::uuid and e.destino = 'e022.destino' and e.status = 'pendente'),
  1, 'a entrega para o destino nasce pendente');

select is(
  public.eventos_publicar('e022.teste.evento', 'comex', '{}'::jsonb, '{}'::jsonb, 'nota-1'),
  (select evento_id from e022), 'mesmo tipo e chave devolvem o mesmo evento_id');

select is(
  (select count(*)::int from public.outbox where tipo = 'e022.teste.evento'),
  1, 'republicar nao cria linha nova na fila');

-- ---------------------------------------------------------------------------
-- (3) chave vazia e (5) tipo fora do formato: recusa na hora, fila limpa
-- ---------------------------------------------------------------------------
select throws_ok(
  $$ select public.eventos_publicar('e022.teste.evento', 'comex', '{}'::jsonb, '{}'::jsonb, '  ') $$,
  '22023', null, 'sem chave de negocio o evento nao e publicado');

select throws_ok(
  $$ select public.eventos_publicar('E022 Errado', 'comex', '{}'::jsonb, '{}'::jsonb, 'nota-2') $$,
  '22023', null, 'tipo fora do formato `dominio.fato` e recusado');

-- ---------------------------------------------------------------------------
-- (4) sem destino ativo o evento nao some: fica registrado como falha
-- ---------------------------------------------------------------------------
select public.eventos_destino_ativar('e022.destino', false);

select is(
  public.eventos_publicar('e022.teste.evento', 'comex', '{}'::jsonb, '{}'::jsonb, 'nota-3'),
  'sem_destino_ativo', 'sem destino ativo a publicacao devolve sem_destino_ativo');

select is(
  (select count(*)::int from public.evento_publicacao_falha
    where motivo = 'sem_destino' and origem = 'comex'),
  1, 'a falha da publicacao fica registrada com motivo sem_destino');

select public.eventos_destino_ativar('e022.destino', true);

-- ---------------------------------------------------------------------------
-- (6) aplicativo logado nao enxerga a fila
-- ---------------------------------------------------------------------------
select testes.entrar_como('00000000-0000-0000-0000-0000000000e2');
select is(
  (select count(*)::int from public.outbox),
  0, 'authenticated nao le a fila de saida');
select testes.sair();

select * from finish();
rollback;