-- E041 — pais e uf: estrutura, cargas, restrições e políticas do G01.
begin;

create extension if not exists pgtap with schema extensions;

select plan(26);

-- 1. Estrutura.
select has_table('public', 'pais', '01 pais existe');
select has_table('public', 'uf', '02 uf existe');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'pais' and column_name = 'tenant_id'),
  0::bigint, '03 pais e uma tabela [PADRAO SEM TENANT]');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'pais'
      and column_name in ('codigo_iso2', 'codigo_iso3', 'codigo_bacen', 'nome_pt', 'nome_en',
                          'nome_local', 'acordo_preferencial', 'observacao', 'ativo')),
  9::bigint, '04 as nove colunas do contrato de pais existem');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'pais'
      and column_name in ('cancelado_em', 'cancelado_por', 'motivo_cancelamento')),
  3::bigint, '05 as tres colunas de cancelamento de pais existem');

select is(
  (select count(*) from pg_trigger
    where tgrelid in ('public.pais'::regclass, 'public.uf'::regclass)
      and tgname = 'a_fill_tenant_id'),
  0::bigint, '06 a_fill_tenant_id nao existe nas duas tabelas');

select ok(
  exists (select 1 from pg_trigger
           where tgrelid = 'public.pais'::regclass and tgname = 'trg_pais_updated_at')
  and exists (select 1 from pg_trigger
           where tgrelid = 'public.uf'::regclass and tgname = 'trg_uf_updated_at'),
  '07 os dois gatilhos de updated_at existem');

select is(
  (select regiao from public.uf where sigla = 'SP' and codigo_ibge = '35'),
  'Sudeste', '08 uf tem SP com codigo 35 na regiao Sudeste');

-- 2. Carga.
select is((select count(*) from public.pais), 249::bigint, '09 pais tem as 249 linhas do Anexo A');
select is((select count(*) from public.uf), 27::bigint, '10 uf tem as 27 linhas');

select is(
  (select codigo_iso3 || '/' || nome_local from public.pais where codigo_iso2 = 'CN'),
  'CHN/中国', '11 a China tem codigo ISO 3 e nome local');

select ok(
  exists (select 1 from public.pais where codigo_iso2 = 'BR' and codigo_iso3 = 'BRA')
  and exists (select 1 from public.pais where codigo_iso2 = 'IN' and codigo_iso3 = 'IND')
  and exists (select 1 from public.pais where codigo_iso2 = 'HK' and codigo_iso3 = 'HKG'),
  '12 BR, IN e HK estao na carga');

select is(
  (select count(*) from public.pais where acordo_preferencial or codigo_bacen is not null),
  0::bigint, '13 codigo_bacen e acordo_preferencial ficam sem carga (D-41)');

select is(
  (select nome_en from public.pais where codigo_iso2 = 'CI'),
  'Côte d''Ivoire', '14 o apóstrofo do nome em ingles foi escapado');

-- 3. Restrições.
select testes.criar_empresa('Grupo Pais') as emp_p \gset
select testes.criar_usuario('admin.pais@teste.local', 'admin', :'emp_p') as admin_p \gset
select testes.criar_usuario('leitor.pais@teste.local', 'viewer', :'emp_p') as leitor_p \gset

select testes.entrar_como(:'admin_p');

insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
values ('ZZ', 'ZZZ', 'Pais de teste', 'Test country');

select is(
  (select ativo from public.pais where codigo_iso2 = 'ZZ'),
  true, '15 administrador insere pais e ele nasce ativo');

select throws_ok(
  $insert$ insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
            values ('ZZ', 'ZZY', 'Repetido', 'Repeated') $insert$,
  '23505', null, '16 codigo_iso2 repetido e recusado');

select throws_ok(
  $insert$ insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
            values ('XTS', 'XTX', 'Tres letras', 'Three letters') $insert$,
  '23514', null, '17 codigo_iso2 com tres letras e recusado');

select throws_ok(
  $update$ update public.pais set cancelado_em = now() where codigo_iso2 = 'ZZ' $update$,
  '23514', null, '18 cancelamento sem motivo e recusado');

select throws_ok(
  $insert$ insert into public.uf (sigla, nome, regiao, codigo_ibge)
            values ('XTS', 'Tres letras', 'Sul', '99') $insert$,
  '23514', null, '19 sigla de uf com tres letras e recusada');

select throws_ok(
  $insert$ insert into public.uf (sigla, nome, regiao, codigo_ibge)
            values ('XT', 'Estado teste', 'Leste', '98') $insert$,
  '23514', null, '20 regiao fora da lista e recusada');

select lives_ok(
  format($update$ update public.pais
              set cancelado_em = now(), cancelado_por = %L, motivo_cancelamento = 'teste de cancelamento'
            where codigo_iso2 = 'ZZ' $update$, :'admin_p'),
  '21 cancelamento com motivo e aceito');

select is(
  (select cancelado_por from public.pais where codigo_iso2 = 'ZZ'),
  :'admin_p'::uuid, '22 cancelado_por guarda quem cancelou'
);

select testes.sair();

-- 4. G01: leitor le, nao insere.
select testes.entrar_como(:'leitor_p');

select is(
  (select count(*) from public.uf),
  27::bigint, '23 leitor le as unidades da federacao');

select throws_ok(
  $insert$ insert into public.uf (sigla, nome, regiao, codigo_ibge)
            values ('XT', 'Estado teste', 'Sul', '98') $insert$,
  '42501', null, '24 leitor nao insere uf');

select throws_ok(
  $insert$ insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
            values ('XY', 'XYZ', 'Teste', 'Test') $insert$,
  '42501', null, '25 leitor nao insere pais');

select testes.sair();

select is(
  (select count(*) from pg_policies
    where schemaname = 'public' and tablename in ('pais', 'uf')),
  8::bigint, '26 pais e uf tem quatro politicas cada');

select * from finish();

rollback;
