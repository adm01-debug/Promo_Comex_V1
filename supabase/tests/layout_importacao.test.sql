-- E106 — layout_importacao
begin;

create extension if not exists pgtap;

select plan(24);



select has_table('public', 'layout_importacao', 'tabela layout_importacao existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'layout_importacao'),
  20, '11 colunas do contrato, o id, as 3 de cancelamento e as 5 padrão');

select is(
  (select column_default from information_schema.columns
    where table_schema = 'public' and table_name = 'layout_importacao'
      and column_name = 'codificacao'),
  '''utf-8''::text', 'codificacao nasce utf-8');

select is(
  (select column_default from information_schema.columns
    where table_schema = 'public' and table_name = 'layout_importacao'
      and column_name = 'separador_decimal'),
  '''.''::text', 'separador_decimal nasce ponto');

select is(
  (select column_default from information_schema.columns
    where table_schema = 'public' and table_name = 'layout_importacao'
      and column_name = 'linha_cabecalho'),
  '1', 'a linha de cabeçalho nasce na 1');

select is(
  (select column_default from information_schema.columns
    where table_schema = 'public' and table_name = 'layout_importacao'
      and column_name = 'mapeamento'),
  null, 'mapeamento é obrigatório: sem padrão');

select is(
  (select column_default from information_schema.columns
    where table_schema = 'public' and table_name = 'layout_importacao'
      and column_name = 'transformacoes'),
  '''{}''::jsonb', 'transformacoes nasce vazio');

select is(
  (length(pg_get_constraintdef(oid)) - length(replace(pg_get_constraintdef(oid), '''', ''))) / 2,
  3, 'o domínio de formato tem os três valores do contrato')
  from pg_constraint where conname = 'ck_layout_importacao_formato';

select ok(
  (select pg_get_constraintdef(oid) like '%jsonb_typeof(mapeamento)%'
          and pg_get_constraintdef(oid) like '%{}%'
          and pg_get_constraintdef(oid) like '%transformacoes%'
     from pg_constraint where conname = 'ck_layout_importacao_json'),
  'ck_layout_importacao_json recusa mapeamento vazio e exige objeto');

select ok(
  (select pg_get_constraintdef(oid) like '%csv%'
     from pg_constraint where conname = 'ck_layout_importacao_csv'),
  'csv exige separador');

select ok(
  (select indexdef like 'CREATE UNIQUE%'
          and indexdef like '%(fonte_id)%'
          and indexdef like '%padrao%'
          and indexdef like '%cancelado_em IS NULL%'
     from pg_indexes where schemaname = 'public' and tablename = 'layout_importacao'
       and indexname = 'uq_layout_importacao_padrao'),
  'uq_layout_importacao_padrao: um padrão ativo por fonte');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'layout_importacao'),
  5, 'layout_importacao tem as cinco políticas do plano');

select ok(
  not has_table_privilege('authenticated', 'public.layout_importacao', 'delete')
  and not has_table_privilege('anon', 'public.layout_importacao', 'select'),
  'authenticated não apaga e anon não lê');

select is(
  (select count(*)::int from public.layout_importacao),
  0, 'a migração não insere layout nenhum');

-- ------------------------------------------------------------------ dados
select testes.sair();

select set_config('e106.tenant', testes.criar_empresa('Empresa Teste E106')::text, false);
select set_config('e106.outra', testes.criar_empresa('Outra Empresa E106')::text, false);

insert into public.fonte_dados (codigo, nome, categoria, tipo, paga)
values ('wmb52', '52wmb', 'embarques', 'arquivo', true)
returning id as f \gset
select set_config('e106.fonte', :'f', false);

insert into public.fonte_dados (codigo, nome, categoria, tipo, paga)
values ('volza', 'Volza', 'embarques', 'arquivo', true)
returning id as f2 \gset
select set_config('e106.fonte2', :'f2', false);

select testes.sair();
select set_config('e106.comprador', testes.criar_usuario(
  'buyer.e106@exemplo.test', 'buyer', current_setting('e106.tenant')::uuid)::text, false);
select set_config('e106.leitor', testes.criar_usuario(
  'viewer.e106@exemplo.test', 'viewer', current_setting('e106.tenant')::uuid)::text, false);
select testes.sair();

-- Caso feliz: o comprador cria o layout da planilha de teste.
select testes.entrar_como(current_setting('e106.comprador')::uuid);

select lives_ok(
  format($sql$
    insert into public.layout_importacao
      (id, fonte_id, nome, formato, separador, formato_data, mapeamento, padrao)
    values ('00000000-0000-4000-8000-000000001106', %L, 'Planilha de teste',
            'csv', ';', 'DD/MM/YYYY',
            '{"Exportador": "exportador_nome_bruto", "Data": "data_registro", "NCM": "ncm_codigo", "Peso (kg)": "peso_bruto_kg"}'::jsonb,
            true)
  $sql$, current_setting('e106.fonte')),
  'comprador cria o layout "Planilha de teste" da fonte wmb52');

select is(
  (select mapeamento->>'NCM' from public.layout_importacao
    where id = '00000000-0000-4000-8000-000000001106'),
  'ncm_codigo', 'o mapeamento guarda o destino de cada coluna');

select throws_ok(
  format($sql$
    insert into public.layout_importacao
      (fonte_id, nome, formato, separador, mapeamento, padrao)
    values (%L, 'Segundo padrão', 'csv', ';', '{"Exportador": "exportador_nome_bruto"}'::jsonb, true)
  $sql$, current_setting('e106.fonte')),
  '23505', null, 'a mesma fonte não aceita um segundo layout padrão');

select lives_ok(
  format($sql$
    insert into public.layout_importacao
      (fonte_id, nome, formato, separador, mapeamento, padrao)
    values (%L, 'Planilha secundária', 'csv', ',', '{"Exportador": "exportador_nome_bruto"}'::jsonb, false)
  $sql$, current_setting('e106.fonte')),
  'o layout não padrão é aceito');

select throws_ok(
  format($sql$
    insert into public.layout_importacao
      (fonte_id, nome, formato, mapeamento, padrao)
    values (%L, 'Planilha de teste', 'xlsx', '{"A": "b"}'::jsonb, false)
  $sql$, current_setting('e106.fonte')),
  '23505', null, 'o mesmo nome na mesma fonte é recusado');

select throws_ok(
  format($sql$
    insert into public.layout_importacao (fonte_id, nome, formato, mapeamento)
    values (%L, 'Vazio', 'json', '{}'::jsonb)
  $sql$, current_setting('e106.fonte2')),
  '23514', null, 'mapeamento vazio é recusado');

select throws_ok(
  format($sql$
    insert into public.layout_importacao (fonte_id, nome, formato, mapeamento)
    values (%L, 'Sem separador', 'csv', '{"A": "b"}'::jsonb)
  $sql$, current_setting('e106.fonte2')),
  '23514', null, 'csv sem separador é recusado');

select throws_ok(
  format($sql$
    insert into public.layout_importacao (fonte_id, nome, formato, mapeamento)
    values (%L, 'Pdf', 'pdf', '{"A": "b"}'::jsonb)
  $sql$, current_setting('e106.fonte2')),
  '23514', null, 'formato pdf é recusado');

select throws_ok(
  format($sql$
    insert into public.layout_importacao (fonte_id, nome, formato, separador_decimal, mapeamento)
    values (%L, 'Decimal ruim', 'csv', ';', '{"A": "b"}'::jsonb)
  $sql$, current_setting('e106.fonte2')),
  '23514', null, 'separador decimal diferente de ponto ou vírgula é recusado');

select throws_ok(
  format($sql$
    insert into public.layout_importacao (fonte_id, nome, formato, linha_cabecalho, mapeamento)
    values (%L, 'Cabeçalho zero', 'csv', 0, '{"A": "b"}'::jsonb)
  $sql$, current_setting('e106.fonte2')),
  '23514', null, 'linha de cabeçalho menor que 1 é recusada');

-- O leitor não cria layout.
select testes.sair();
select testes.entrar_como(current_setting('e106.leitor')::uuid);

select throws_ok(
  format($sql$
    insert into public.layout_importacao (fonte_id, nome, formato, mapeamento)
    values (%L, 'Do leitor', 'json', '{"A": "b"}'::jsonb)
  $sql$, current_setting('e106.fonte2')),
  '42501', null, 'o leitor não cria layout');

select testes.sair();

select * from finish();
rollback;
