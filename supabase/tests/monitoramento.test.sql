-- E105 — monitoramento e monitoramento_achado
begin;

create extension if not exists pgtap;

select plan(31);

select has_table('public', 'monitoramento', 'tabela monitoramento existe');
select has_table('public', 'monitoramento_achado', 'tabela monitoramento_achado existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'monitoramento'),
  21, '12 colunas do contrato, 3 de cancelamento e as 6 padrão');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'monitoramento_achado'),
  17, '11 colunas do contrato, o id e as 5 padrão, sem cancelamento');

select ok(
  not exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'monitoramento_achado'
                 and column_name = 'cancelado_em'),
  'achado não é cancelado: é o histórico do que mudou');

select is(
  (length(pg_get_constraintdef(oid)) - length(replace(pg_get_constraintdef(oid), '''', ''))) / 2,
  5, 'o domínio de tipo de monitoramento tem os cinco valores do contrato')
  from pg_constraint where conname = 'ck_monitoramento_tipo';

select is(
  (length(pg_get_constraintdef(oid)) - length(replace(pg_get_constraintdef(oid), '''', ''))) / 2,
  9, 'o domínio de tipo de achado tem os nove valores do contrato')
  from pg_constraint where conname = 'ck_monitoramento_achado_tipo';

select ok(
  (select pg_get_constraintdef(oid) like '%par_importador_fornecedor%'
          and pg_get_constraintdef(oid) like '%palavra_chave%'
          and pg_get_constraintdef(oid) like '%ncm%'
     from pg_constraint where conname = 'ck_monitoramento_alvo'),
  'ck_monitoramento_alvo exige o alvo de cada um dos cinco tipos');

select is(
  (select column_default from information_schema.columns
    where table_schema = 'public' and table_name = 'monitoramento'
      and column_name = 'frequencia_cron'),
  '''0 6 * * 1''::text', 'frequencia_cron nasce segunda-feira às 6h');

select ok(
  (select indexdef like '%WHERE%' and indexdef like '%cancelado_em IS NULL%'
     from pg_indexes where schemaname = 'public' and tablename = 'monitoramento'
       and indexname = 'idx_monitoramento_ativo'),
  'o índice do ativo só olha o monitoramento não cancelado');

select ok(
  (select indexdef like '%visto_em IS NULL%' from pg_indexes
    where schemaname = 'public' and tablename = 'monitoramento_achado'
      and indexname = 'idx_monitoramento_achado_nao_visto'),
  'o índice dos não vistos é parcial');

select is(
  (select policyname::text from pg_policies
    where schemaname = 'public' and tablename = 'monitoramento'
      and policyname = 'monitoramento_cancelamento'),
  'monitoramento_cancelamento',
  'monitoramento tem a de cancelar; o achado não');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'monitoramento'),
  5, 'monitoramento tem as cinco políticas do plano');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'monitoramento_achado'),
  4, 'monitoramento_achado tem quatro políticas, sem a de cancelar');

select ok(
  not has_table_privilege('authenticated', 'public.monitoramento', 'delete')
  and not has_table_privilege('authenticated', 'public.monitoramento_achado', 'delete')
  and not has_table_privilege('anon', 'public.monitoramento', 'select'),
  'authenticated não apaga e anon não lê');

-- ------------------------------------------------------------------ dados
select testes.sair();

select set_config('e105.tenant', testes.criar_empresa('Empresa Teste E105')::text, false);
select set_config('e105.outra', testes.criar_empresa('Outra Empresa E105')::text, false);
select set_config('e105.pais',
  (select id::text from public.pais where codigo_iso2 = 'CN'), false);

select testes.entrar_como_servico();

insert into public.importador_nacional
  (id, tenant_id, codigo, nome_comercial, razao_social_principal, papel)
values
  ('00000000-0000-4000-8000-000000001105', current_setting('e105.tenant')::uuid,
   'IMP-E105-0001', 'Liu Jiapei', 'LIU JIAPEI PRESENTES LTDA', 'fornecedor_atual');

insert into public.fornecedor_exterior
  (id, tenant_id, codigo, nome_en, origem, pais_id, cidade)
values
  ('00000000-0000-4000-8000-000000002105', current_setting('e105.tenant')::uuid,
   'FOR-E105-0001', 'Baitaixing Supply Chain', 'marketplace',
   current_setting('e105.pais')::uuid, 'Yiwu');

select testes.sair();

select set_config('e105.comprador', testes.criar_usuario(
  'buyer.e105@exemplo.test', 'buyer', current_setting('e105.tenant')::uuid)::text, false);
select set_config('e105.coordenador', testes.criar_usuario(
  'coord.e105@exemplo.test', 'coordinator', current_setting('e105.tenant')::uuid)::text, false);
select set_config('e105.assistente', testes.criar_usuario(
  'assistente.e105@exemplo.test', 'assistente', current_setting('e105.tenant')::uuid)::text, false);
select set_config('e105.leitor', testes.criar_usuario(
  'viewer.e105@exemplo.test', 'viewer', current_setting('e105.tenant')::uuid)::text, false);

-- Caso feliz: o comprador cria o monitoramento do importador.
select testes.entrar_como(current_setting('e105.comprador')::uuid);

select lives_ok(
  format($sql$
    insert into public.monitoramento (id, nome, tipo, importador_id)
    values ('00000000-0000-4000-8000-000000003105',
            'Fornecedores novos da XBZ', 'importador', %L)
  $sql$, '00000000-0000-4000-8000-000000001105'),
  'comprador cria o monitoramento "Fornecedores novos da XBZ"');

select is(
  (select frequencia_cron from public.monitoramento
    where id = '00000000-0000-4000-8000-000000003105'),
  '0 6 * * 1', 'o monitoramento nasce com a rodada de segunda-feira às 6h');

select throws_ok(
  $sql$
    insert into public.monitoramento (nome, tipo)
    values ('Sem alvo', 'importador')
  $sql$,
  '23514', null, 'monitoramento de importador sem importador_id é recusado');

select throws_ok(
  format($sql$
    insert into public.monitoramento (nome, tipo, importador_id)
    values ('Par pela metade', 'par_importador_fornecedor', %L)
  $sql$, '00000000-0000-4000-8000-000000001105'),
  '23514', null, 'o par só com o importador é recusado');

-- O assistente não cria monitoramento.
select testes.sair();
select testes.entrar_como(current_setting('e105.assistente')::uuid);

select throws_ok(
  format($sql$
    insert into public.monitoramento (nome, tipo, importador_id)
    values ('Do assistente', 'importador', %L)
  $sql$, '00000000-0000-4000-8000-000000001105'),
  '42501', null, 'o assistente não cria monitoramento');

select testes.sair();

-- A rotina grava o achado como service_role.
select testes.entrar_como_servico();

select lives_ok(
  format($sql$
    insert into public.monitoramento_achado
      (id, tenant_id, monitoramento_id, tipo, titulo, dados, fornecedor_id)
    values ('00000000-0000-4000-8000-000000004105', %L,
            '00000000-0000-4000-8000-000000003105', 'fornecedor_novo',
            'Baitaixing Supply Chain apareceu como fornecedor',
            '{"embarques_antes": 0, "embarques_depois": 3}'::jsonb,
            '00000000-0000-4000-8000-000000002105')
  $sql$, current_setting('e105.tenant')),
  'a rodada grava o achado de fornecedor novo');

select throws_ok(
  format($sql$
    insert into public.monitoramento_achado
      (tenant_id, monitoramento_id, tipo, titulo)
    values (%L, '00000000-0000-4000-8000-000000003105', 'boato', 'Boato')
  $sql$, current_setting('e105.tenant')),
  '23514', null, 'tipo de achado fora do domínio é recusado');

select throws_ok(
  format($sql$
    insert into public.monitoramento_achado
      (tenant_id, monitoramento_id, tipo, titulo, visto_em)
    values (%L, '00000000-0000-4000-8000-000000003105', 'fornecedor_sumiu',
            'Sumiu', now())
  $sql$, current_setting('e105.tenant')),
  '23514', null, 'visto_em sem visto_por é recusado');

select testes.sair();

-- O comprador marca o achado como visto e diz o que fez.
select testes.entrar_como(current_setting('e105.comprador')::uuid);

select lives_ok(
  $sql$
    update public.monitoramento_achado
       set visto_por = (select auth.uid()), visto_em = now(), acao_tomada = 'virou cotação'
     where id = '00000000-0000-4000-8000-000000004105'
  $sql$,
  'o comprador marca o achado como visto e grava a ação tomada');

select is(
  (select acao_tomada from public.monitoramento_achado
    where id = '00000000-0000-4000-8000-000000004105'),
  'virou cotação', 'a ação tomada fica registrada');

-- O assistente lê mas não altera.
select testes.sair();
select testes.entrar_como(current_setting('e105.assistente')::uuid);

select is(
  (select count(*)::int from public.monitoramento_achado),
  1, 'o assistente lê o achado');

select lives_ok(
  $sql$
    update public.monitoramento_achado
       set acao_tomada = 'descartado'
     where id = '00000000-0000-4000-8000-000000004105'
  $sql$,
  'a alteração do assistente não alcança linha nenhuma');

select is(
  (select acao_tomada from public.monitoramento_achado
    where id = '00000000-0000-4000-8000-000000004105'),
  'virou cotação', 'a ação tomada continua a do comprador');

-- O leitor não cria monitoramento.
select testes.sair();
select testes.entrar_como(current_setting('e105.leitor')::uuid);

select throws_ok(
  format($sql$
    insert into public.monitoramento (nome, tipo, importador_id)
    values ('Do leitor', 'importador', %L)
  $sql$, '00000000-0000-4000-8000-000000001105'),
  '42501', null, 'leitor não cria monitoramento');

-- O coordenador desliga o monitoramento sem apagar o histórico.
select testes.sair();
select testes.entrar_como(current_setting('e105.coordenador')::uuid);

select lives_ok(
  $sql$
    update public.monitoramento set ativo = false
     where id = '00000000-0000-4000-8000-000000003105'
  $sql$,
  'o coordenador desliga o monitoramento com ativo = false');

select is(
  (select count(*)::int from public.monitoramento_achado),
  1, 'o histórico do achado sobrevive ao desligamento');

select testes.sair();

select * from finish();
rollback;
