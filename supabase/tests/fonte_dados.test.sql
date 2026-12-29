-- E091 — fonte_dados: catálogo sem empresa, leitura por coordenador e escrita por administrador.
begin;

create extension if not exists pgtap with schema extensions;

select plan(18);

-- 1. Estrutura.
select has_table('public', 'fonte_dados', '01 fonte_dados existe');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_dados' and column_name = 'tenant_id'),
  0::bigint, '02 fonte_dados nao tem tenant_id (D-30)');

select is(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_dados'
      and column_name in ('codigo', 'prioridade', 'nome', 'categoria', 'tipo', 'paga',
                          'url_base', 'url_documentacao', 'variavel_segredo', 'configuracao',
                          'frequencia_cron', 'limite_requisicoes', 'custo_por_consulta_usd',
                          'orcamento_mensal_usd', 'cobertura_md', 'termos_uso_md', 'ativa',
                          'ultima_execucao_em', 'ultima_situacao')),
  19::bigint, '03 as dezenove colunas do contrato existem');

select ok(
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'fonte_dados'
      and column_name in ('cancelado_em', 'cancelado_por', 'motivo_cancelamento')) = 3,
  '04 as tres colunas de cancelamento existem');

select is(
  (select count(*) from pg_trigger
    where tgrelid = 'public.fonte_dados'::regclass and tgname = 'a_fill_tenant_id'),
  0::bigint, '05 a_fill_tenant_id nao existe na tabela');

select ok(
  exists (select 1 from pg_trigger
           where tgrelid = 'public.fonte_dados'::regclass and tgname = 'trg_fonte_dados_updated_at'),
  '06 trg_fonte_dados_updated_at existe');

-- 2. Caso feliz: administrador insere fonte paga desligada.
select testes.criar_empresa('Grupo Fontes') as emp_f \gset
select testes.criar_usuario('admin.fontes@teste.local', 'admin', :'emp_f') as admin_f \gset
select testes.criar_usuario('coord.fontes@teste.local', 'coordinator', :'emp_f') as coord_f \gset
select testes.criar_usuario('comprador.fontes@teste.local', 'buyer', :'emp_f') as comp_f \gset

select testes.entrar_como(:'admin_f');

insert into public.fonte_dados (codigo, nome, categoria, tipo, paga, custo_por_consulta_usd,
                                orcamento_mensal_usd, variavel_segredo)
values ('wmb52', '52wmb', 'embarques', 'arquivo', true, 0.02, 200.00, 'WONDEV_API_KEY');

select testes.sair();

select is(
  (select count(*) from public.fonte_dados where codigo = 'wmb52'),
  1::bigint, '07 administrador insere a fonte wmb52');

select is(
  (select (ativa, prioridade) from public.fonte_dados where codigo = 'wmb52'),
  (false, 100::smallint), '08 a fonte nasce desligada e com prioridade 100 (D-11)');

-- 3. Recusas de regra.
select throws_ok(
  $insert$ insert into public.fonte_dados (codigo, nome, categoria, tipo, paga, ativa)
            values ('wondev', 'Wondev', 'embarques', 'api', true, true) $insert$,
  '23514', null, '09 fonte paga ligada sem teto mensal e recusada');

select throws_ok(
  $insert$ insert into public.fonte_dados (codigo, nome, categoria, tipo, variavel_segredo)
            values ('logcomex', 'Logcomex', 'embarques', 'api', 'valor-colado-por-engano') $insert$,
  '23514', null, '10 segredo colado no lugar do nome da variavel e recusado');

select throws_ok(
  $insert$ insert into public.fonte_dados (codigo, nome, categoria, tipo)
            values ('Logcomex BR', 'Logcomex', 'embarques', 'api') $insert$,
  '23514', null, '11 codigo fora do formato e recusado');

select throws_ok(
  $insert$ insert into public.fonte_dados (codigo, nome, categoria, tipo)
            values ('wmb52', 'Outra', 'embarques', 'arquivo') $insert$,
  '23505', null, '12 codigo repetido e recusado');

select throws_ok(
  $insert$ insert into public.fonte_dados (codigo, nome, categoria, tipo)
            values ('comexstat', 'Comex Stat', 'estatistica', 'planilha') $insert$,
  '23514', null, '13 categoria ou tipo fora do dominio sao recusados');

select throws_ok(
  $update$ update public.fonte_dados set configuracao = '[]'::jsonb where codigo = 'wmb52' $update$,
  '23514', null, '14 configuracao precisa ser objeto');

select throws_ok(
  $update$ update public.fonte_dados set custo_por_consulta_usd = -1 where codigo = 'wmb52' $update$,
  '23514', null, '15 custo negativo e recusado');

-- 4. Grupo G12: so administrador escreve, so administrador e coordenador leem.
select testes.entrar_como(:'coord_f');

select throws_ok(
  $insert$ insert into public.fonte_dados (codigo, nome, categoria, tipo)
            values ('trademo', 'Trademo', 'embarques', 'api') $insert$,
  '42501', null, '16 coordenador nao insere fonte');

select is(
  (select count(*) from public.fonte_dados),
  1::bigint, '17 coordenador le o catalogo');

select testes.sair();

select testes.entrar_como(:'comp_f');
select is(
  (select count(*) from public.fonte_dados),
  0::bigint, '18 comprador le zero linhas');
select testes.sair();

select * from finish();

rollback;