-- E100 — resolucao_entidade_fila
begin;

create extension if not exists pgtap;

select plan(19);

select has_table('public', 'resolucao_entidade_fila', 'tabela resolucao_entidade_fila existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'resolucao_entidade_fila'),
  18, 'colunas do contrato, a de empresa e as padrão');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.resolucao_entidade_fila'::regclass and contype = 'c'),
  array['ck_resolucao_entidade_fila_nome_bruto',
        'ck_resolucao_entidade_fila_nome_normalizado',
        'ck_resolucao_entidade_fila_numeros',
        'ck_resolucao_entidade_fila_resolvido',
        'ck_resolucao_entidade_fila_status',
        'ck_resolucao_entidade_fila_tipo'],
  'seis restrições de domínio e de regra');

select ok(
  (select indnullsnotdistinct from pg_index
    where indexrelid = 'public.uq_resolucao_entidade_fila_tipo_nome_normalizado_fonte_id'::regclass),
  'a unicidade trata fonte_id nulo como igual');

select has_index('public', 'resolucao_entidade_fila',
                 'idx_resolucao_entidade_fila_status_registros_afetados',
                 'indice do contrato: (status, registros_afetados desc)');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'resolucao_entidade_fila'),
  4, 'quatro políticas: a restritiva de empresa, leitura, inserção e alteração');

select ok(
  not exists (
    select 1 from pg_constraint c
      join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any (c.conkey)
     where c.conrelid = 'public.resolucao_entidade_fila'::regclass and c.contype = 'f'
       and a.attname in ('sugestao_id', 'resolvido_id')),
  'sugestao_id e resolvido_id sem chave estrangeira (o alvo depende de tipo)');

select ok(
  exists (
    select 1 from pg_constraint c
      join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any (c.conkey)
     where c.conrelid = 'public.resolucao_entidade_fila'::regclass and c.contype = 'f'
       and a.attname = 'fonte_id'),
  'fonte_id aponta para fonte_dados');

-- Feliz: o nome normalizado é calculado, não vem de quem insere.
select set_config('e100.tenant', testes.criar_empresa('Empresa Teste E100')::text, false);

select testes.entrar_como_servico();

insert into public.fonte_dados (id, codigo, prioridade, nome, categoria, tipo, paga, configuracao)
values ('00000000-0000-4000-8000-000000000089', 'fonte_e100_a', 1, 'Fonte de teste E100',
        'embarques', 'arquivo', false, '{}'::jsonb);

select lives_ok(
  format($insert$
    insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto, fonte_id,
             registros_afetados, nome_normalizado)
    values (%L, 'fornecedor', 'Baitaixing Supply Chain Co. Ltd.',
            '00000000-0000-4000-8000-000000000089', 42, 'valor mandado deve ser ignorado')
  $insert$, current_setting('e100.tenant')::uuid),
  'nome de fornecedor entra na fila');

select is(
  (select nome_normalizado from public.resolucao_entidade_fila
    where nome_bruto = 'Baitaixing Supply Chain Co. Ltd.'),
  'BAITAIXING SUPPLY CHAIN', 'o gatilho calcula o normalizado e ignora o valor mandado');

select is(
  (select status from public.resolucao_entidade_fila
    where nome_bruto = 'Baitaixing Supply Chain Co. Ltd.'),
  'pendente', 'status nasce pendente');

select throws_ok(
  format($insert$
    insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto, fonte_id)
    values (%L, 'fornecedor', 'BAITAIXING SUPPLY CHAIN CO., LTD',
            '00000000-0000-4000-8000-000000000089')
  $insert$, current_setting('e100.tenant')::uuid),
  '23505', null, 'recusa o mesmo nome normalizado, do mesmo tipo e da mesma fonte');

-- Sem fonte: o nome sem fonte entra uma vez só.
insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto)
values (current_setting('e100.tenant')::uuid, 'importador', 'Sem Fonte E100');

select throws_ok(
  format($insert$
    insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto)
    values (%L, 'importador', 'SEM FONTE E100')
  $insert$, current_setting('e100.tenant')::uuid),
  '23505', null, 'fonte nula conta como igual: o mesmo nome sem fonte entra uma vez só');

select throws_ok(
  format($insert$
    insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto, similaridade)
    values (%L, 'porto', 'Porto de Ningbo', 1.2)
  $insert$, current_setting('e100.tenant')::uuid),
  '23514', null, 'recusa similaridade fora de 0 a 1');

select throws_ok(
  format($insert$
    insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto, status)
    values (%L, 'porto', 'Porto de Xiamen', 'confirmado')
  $insert$, current_setting('e100.tenant')::uuid),
  '23514', null, 'recusa confirmado sem resolvido_id');

select throws_ok(
  format($insert$
    insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto)
    values (%L, 'navio', 'Nome com tipo fora do domínio')
  $insert$, current_setting('e100.tenant')::uuid),
  '23514', null, 'recusa tipo fora do domínio');

-- Leitor lê e não insere.
select testes.sair();

select testes.entrar_como(testes.criar_usuario(
  'viewer.e100@exemplo.test', 'viewer', current_setting('e100.tenant')::uuid));

select is(
  (select count(*)::int from public.resolucao_entidade_fila),
  2, 'leitor vê os dois nomes da própria empresa');

select throws_ok(
  format($insert$
    insert into public.resolucao_entidade_fila (tenant_id, tipo, nome_bruto)
    values (%L, 'parceiro', 'Tentativa do leitor')
  $insert$, current_setting('e100.tenant')::uuid),
  '42501', null, 'leitor não insere: a matriz G11 dá escrita a buyer, coordinator e admin');

-- Empresa alheia não enxerga.
select testes.sair();

select set_config('e100.outra', testes.criar_empresa('Empresa Alheia E100')::text, false);

select testes.entrar_como(testes.criar_usuario(
  'viewer.outra.e100@exemplo.test', 'viewer', current_setting('e100.outra')::uuid));

select is(
  (select count(*)::int from public.resolucao_entidade_fila),
  0, 'empresa alheia não lê a fila de outra empresa');

select * from finish();
rollback;
