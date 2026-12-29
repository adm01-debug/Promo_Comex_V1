-- E102 — fornecedor_classe_evidencia
begin;

create extension if not exists pgtap;

select plan(26);

select has_table('public', 'fornecedor_classe_evidencia',
                 'tabela fornecedor_classe_evidencia existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'fornecedor_classe_evidencia'),
  20, '11 colunas do contrato, 3 de cancelamento e as 6 padrão');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.fornecedor_classe_evidencia'::regclass
      and contype = 'c'),
  array['ck_fornecedor_classe_evidencia_aponta_para',
        'ck_fornecedor_classe_evidencia_cancelamento',
        'ck_fornecedor_classe_evidencia_descricao',
        'ck_fornecedor_classe_evidencia_peso',
        'ck_fornecedor_classe_evidencia_sinal',
        'ck_fornecedor_classe_evidencia_tipo',
        'ck_fornecedor_classe_evidencia_url'],
  'as sete restrições de regra do plano');

select is(
  (length(pg_get_constraintdef(oid)) - length(replace(pg_get_constraintdef(oid), '''', ''))) / 2,
  14, 'o domínio de tipo tem os catorze valores do contrato')
  from pg_constraint where conname = 'ck_fornecedor_classe_evidencia_tipo';

select has_index('public', 'fornecedor_classe_evidencia',
                 'idx_fornecedor_classe_evidencia_fornecedor_id',
                 'índice por fornecedor');

select is(
  (select array_agg(policyname::text order by policyname collate "C") from pg_policies
    where schemaname = 'public' and tablename = 'fornecedor_classe_evidencia'),
  array['fornecedor_classe_evidencia_alteracao',
        'fornecedor_classe_evidencia_cancelamento',
        'fornecedor_classe_evidencia_insercao',
        'fornecedor_classe_evidencia_leitura',
        'tenant_isolation_fornecedor_classe_evidencia'],
  'as cinco políticas do plano');

select ok(
  (select with_check like '%registrado_por%' from pg_policies
    where schemaname = 'public' and tablename = 'fornecedor_classe_evidencia'
      and policyname = 'fornecedor_classe_evidencia_insercao'),
  'a política de criar carrega a conferência de quem registrou');

select ok(
  (select with_check like '%assistente%' from pg_policies
    where schemaname = 'public' and tablename = 'fornecedor_classe_evidencia'
      and policyname = 'fornecedor_classe_evidencia_insercao')
  and (select with_check not like '%assistente%' from pg_policies
    where schemaname = 'public' and tablename = 'fornecedor_classe_evidencia'
      and policyname = 'fornecedor_classe_evidencia_alteracao'),
  'o assistente cria mas não altera');

select ok(
  has_table_privilege('authenticated', 'public.fornecedor_classe_evidencia', 'select')
  and has_table_privilege('authenticated', 'public.fornecedor_classe_evidencia', 'insert')
  and has_table_privilege('authenticated', 'public.fornecedor_classe_evidencia', 'update')
  and not has_table_privilege('authenticated', 'public.fornecedor_classe_evidencia', 'delete'),
  'authenticated lê, insere e altera, e não apaga');

-- ------------------------------------------------------------------ dados
select testes.sair();

select set_config('e102.tenant', testes.criar_empresa('Empresa Teste E102')::text, false);
select set_config('e102.outra', testes.criar_empresa('Outra Empresa E102')::text, false);
select set_config('e102.pais',
  (select id::text from public.pais where codigo_iso2 = 'CN'), false);

select testes.entrar_como_servico();

insert into public.fornecedor_exterior
  (id, tenant_id, codigo, nome_en, origem, pais_id, cidade, produtos_principais)
values
  ('00000000-0000-4000-8000-000000000102', current_setting('e102.tenant')::uuid,
   'FOR-E102-0001', 'Dongguan Chuangyizhe Technology Co., Ltd.', 'marketplace',
   current_setting('e102.pais')::uuid, 'Dongguan', array['carregador indutivo']),
  ('00000000-0000-4000-8000-000000000103', current_setting('e102.tenant')::uuid,
   'FOR-E102-0002', 'Yiwu Higift', 'marketplace',
   current_setting('e102.pais')::uuid, 'Yiwu', array['brindes']);

select testes.sair();

select set_config('e102.comprador', testes.criar_usuario(
  'buyer.e102@exemplo.test', 'buyer', current_setting('e102.tenant')::uuid)::text, false);
select set_config('e102.assistente', testes.criar_usuario(
  'assistente.e102@exemplo.test', 'assistente', current_setting('e102.tenant')::uuid)::text, false);
select set_config('e102.coordenador', testes.criar_usuario(
  'coord.e102@exemplo.test', 'coordinator', current_setting('e102.tenant')::uuid)::text, false);
select set_config('e102.leitor', testes.criar_usuario(
  'viewer.e102@exemplo.test', 'viewer', current_setting('e102.tenant')::uuid)::text, false);
select set_config('e102.forasteiro', testes.criar_usuario(
  'fora.e102@exemplo.test', 'buyer', current_setting('e102.outra')::uuid)::text, false);

select testes.entrar_como(current_setting('e102.comprador')::uuid);

-- Caso feliz: a fábrica, a trading e o sinal de razão social.
select lives_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'anatel_fabricante', 'fabrica', 5,
            'Fabricante em 6 homologações Anatel da Liu Jiapei, dezembro de 2026',
            date '2026-12-15')
  $sql$, '00000000-0000-4000-8000-000000000102'),
  'comprador registra a evidência de fábrica da Dongguan Chuangyizhe');

select lives_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'registro_empresarial', 'trading', -4, 'Ramo registrado: atacado',
            date '2026-12-01')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  'comprador registra a evidência de trading da Yiwu Higift');

select is(
  (select count(*)::int from public.fornecedor_classe_evidencia),
  2, 'comprador lê as duas evidências');

select is(
  (select sum(peso)::int from public.fornecedor_classe_evidencia
    where fornecedor_id = '00000000-0000-4000-8000-000000000102'),
  5, 'a convenção de sinal soma a evidência de fábrica');

-- Recusas de domínio.
select throws_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'nome_razao_social', 'trading', 3, 'sinal trocado', date '2026-12-01')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  '23514', null, 'trading com peso positivo é recusado');

select throws_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'visita', 'fabrica', 6, 'peso fora da faixa', date '2026-12-01')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  '23514', null, 'peso 6 é recusado');

select throws_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'capital_social', 'fabrica', 2, 'capital social não é evidência', date '2026-12-01')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  '23514', null, 'tipo fora do domínio é recusado: capital social não é evidência');

select throws_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'porte', 'neutro', 1, 'neutra com peso', date '2026-12-01')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  '23514', null, 'neutro com peso 1 é recusado: neutro vale zero');

select throws_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'site_proprio', 'fabrica', 1, '   ', date '2026-12-01')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  '23514', null, 'descrição em branco é recusada');

-- Assistente insere evidência.
select testes.entrar_como(current_setting('e102.assistente')::uuid);

select lives_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'nome_razao_social', 'trading', -1,
            'Nome com Import & Export: sinal fraco, heurística sem fonte', date '2026-12-10')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  'assistente insere a evidência de razão social');

select is(
  (select registrado_por from public.fornecedor_classe_evidencia
    where descricao like 'Nome com Import & Export%'),
  current_setting('e102.assistente')::uuid,
  'a evidência do assistente grava quem registrou');

-- O assistente não altera: a alteração não atinge linha nenhuma.
update public.fornecedor_classe_evidencia set peso = -5
 where descricao like 'Nome com Import & Export%';

select is(
  (select peso::int from public.fornecedor_classe_evidencia
    where descricao like 'Nome com Import & Export%'),
  -1, 'assistente não altera evidência: o peso fica onde estava');

-- Leitor não insere.
select testes.entrar_como(current_setting('e102.leitor')::uuid);

select throws_ok(
  format($sql$
    insert into public.fornecedor_classe_evidencia
      (fornecedor_id, tipo, aponta_para, peso, descricao, observado_em)
    values (%L, 'visita', 'fabrica', 3, 'leitor não cria', date '2026-12-01')
  $sql$, '00000000-0000-4000-8000-000000000103'),
  '42501', null, 'leitor insere evidência e recebe 42501');

-- Cancelamento: coordenador com motivo, e evidência cancelada não volta atrás.
select testes.entrar_como(current_setting('e102.coordenador')::uuid);

select set_config('e102.evidencia',
  (select id::text from public.fornecedor_classe_evidencia
    where descricao like 'Nome com Import & Export%'), false);

select lives_ok(
  format($sql$
    update public.fornecedor_classe_evidencia
       set cancelado_em = now(), motivo_cancelamento = 'Heurística fraca demais'
     where id = %L
  $sql$, current_setting('e102.evidencia')),
  'coordenador cancela a evidência com motivo');

select throws_ok(
  format($sql$
    update public.fornecedor_classe_evidencia set cancelado_em = null, motivo_cancelamento = null
     where id = %L
  $sql$, current_setting('e102.evidencia')),
  '22023', null, 'evidência cancelada não volta atrás');

select is(
  (select count(*)::int from public.fornecedor_classe_evidencia where cancelado_em is null),
  2, 'a evidência cancelada sai da soma: sobram duas');

-- Usuário de outro grupo não vê nada.
select testes.entrar_como(current_setting('e102.forasteiro')::uuid);

select is(
  (select count(*)::int from public.fornecedor_classe_evidencia),
  0, 'usuário de outra empresa lê zero evidências');

select testes.sair();

select * from finish();
rollback;
