-- E040 - prova das visoes contra dados de prova.
--
-- Tudo roda em transacao que termina em rollback: o banco de teste fica limpo.
-- Se qualquer visao devolver a linha errada, o select levanta excecao e o teste
-- falha.

begin;

select plan(13);

-- Dados de prova: um importador, dois fornecedores, duas relacoes comerciais,
-- um embarque registrado e um preco oficial do mesmo NCM, pais e mes.
do $$
declare
  v_tenant uuid; v_pais uuid; v_imp uuid; v_f1 uuid; v_f2 uuid;
  v_fonte uuid; v_ncm text; v_mes date;
begin
  insert into public.fonte_dados (codigo, nome, categoria, tipo, ativa)
  values ('qa_fonte', 'Fonte de Prova', 'estatistica', 'api', true) returning id into v_fonte;
  select id into v_pais from public.pais order by nome_pt limit 1;
  -- A empresa de prova nasce aqui: o repositorio nao semeia tenant e o teste
  -- nao pode depender de dado deixado por outro arquivo (credito: PR #54).
  v_tenant := testes.criar_empresa('Empresa Teste Visoes Fonte');
  v_ncm := '84713012';
  v_mes := (date_trunc('month', current_date) - interval '1 month')::date;

  insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel)
  values (v_tenant, 'QA-IMP-1', 'Importador de Prova', 'concorrente') returning id into v_imp;

  insert into public.importador_cnpj (tenant_id, importador_id, cnpj, tipo, uf_id)
  values (v_tenant, v_imp, '11222333000181', 'matriz', (select id from public.uf limit 1));

  insert into public.fornecedor_exterior
    (tenant_id, codigo, nome_en, pais_id, status, classe, nota_geral, tem_conta_verificada, origem, tipo_declarado)
  values (v_tenant, 'QA-F1', 'Acme Factory', v_pais, 'aprovado', 'fabrica_confirmada', 8.5, true, 'feira', 'fabrica')
  returning id into v_f1;

  insert into public.fornecedor_exterior
    (tenant_id, codigo, nome_en, pais_id, status, classe, origem, tipo_declarado)
  values (v_tenant, 'QA-F2', 'Beta Trading', v_pais, 'prospecto', 'trading_provavel', 'busca_web', 'trading')
  returning id into v_f2;

  insert into public.relacao_comercial
    (tenant_id, importador_id, fornecedor_id, primeiro_embarque, ultimo_embarque,
     qtd_embarques, valor_total_usd, participacao_embarques_pct, ativa_ultimos_12m)
  values (v_tenant, v_imp, v_f1, current_date - 400, current_date - 30, 12, 45000.50, 60, true),
         (v_tenant, v_imp, v_f2, current_date - 200, current_date - 20, 8, 12000.00, 40, true);

  insert into public.embarque_registro
    (tenant_id, fonte_id, id_externo, hash_dedup, data_embarque, data_registro, importador_nome_bruto, importador_id, importador_cnpj,
     fornecedor_id, pais_origem_id, ncm_codigo, ncm_digitos, valor_usd, peso_bruto_kg, origem_valor)
  -- o embarque tem de cair no mesmo mes do preco oficial (v_mes = mes anterior);
  -- current_date - 5 cai no mes corrente nos primeiros dias do mes e a
  -- comparacao de preco deixa de casar.
  values (v_tenant, v_fonte, 'QA-EMB-1', repeat('a', 64), v_mes + 4, now(), 'Importador de Prova', v_imp, '11222333000181',
          v_f1, v_pais, v_ncm, length(v_ncm), 10000, 1000, 'declarado'),
         (v_tenant, v_fonte, 'QA-EMB-2', repeat('b', 64), v_mes + 5, now(), 'Importador de Prova', v_imp, '11222333000181',
          v_f2, v_pais, v_ncm, length(v_ncm), 10000, 1000, 'declarado');

  insert into public.preco_referencia_ncm
    (tenant_id, ncm_codigo, pais_origem_id, ano_mes, via, valor_fob_usd, peso_liquido_kg, origem, fonte_id)
  values (v_tenant, v_ncm, v_pais, v_mes, 'maritima', 8000, 1000, 'comexstat', v_fonte);

  insert into public.fonte_execucao (tenant_id, fonte_id, gatilho, iniciada_em, concluida_em, situacao, erro_resumo)
  values (v_tenant, v_fonte, 'manual', now() - interval '2 hours', now() - interval '2 hours', 'falhou', 'prova');
end $$;

-- 1. vw_importador_resumo: uma linha por importador, com CNPJ, UF e fornecedores.
select is(
  (select cnpjs from public.vw_importador_resumo where codigo = 'QA-IMP-1'), 1::bigint,
  'vw_importador_resumo conta 1 CNPJ do importador de prova');

select is(
  (select fornecedores_conhecidos from public.vw_importador_resumo where codigo = 'QA-IMP-1'), 2::bigint,
  'vw_importador_resumo conta 2 fornecedores conhecidos');

select is(
  (select embarques_12m from public.vw_importador_resumo where codigo = 'QA-IMP-1'), 20::bigint,
  'vw_importador_resumo soma 20 embarques dos ultimos 12 meses');

-- 2. vw_importador_fornecedores: nome do fornecedor e marca de ja ser nosso.
select is(
  (select fornecedor_nome from public.vw_importador_fornecedores
    where importador_codigo = 'QA-IMP-1' and fornecedor_id = (select id from public.fornecedor_exterior where codigo = 'QA-F1')),
  'Acme Factory', 'vw_importador_fornecedores traz o nome do fornecedor');

-- 3. vw_matriz_importador_fornecedor: so entra par de fornecedor com dois ou mais
--    importadores, e a coluna conta os importadores atendidos por ele.
do $$
declare v_tenant uuid; v_pais uuid; v_imp2 uuid; v_f uuid;
begin
  select tenant_id into v_tenant from public.importador_nacional where codigo = 'QA-IMP-1';
  select pais_id into v_pais from public.fornecedor_exterior where codigo = 'QA-F1';
  select id into v_f from public.fornecedor_exterior where codigo = 'QA-F1';
  insert into public.importador_nacional (tenant_id, codigo, nome_comercial, papel)
  values (v_tenant, 'QA-IMP-2', 'Segundo Importador', 'concorrente') returning id into v_imp2;
  insert into public.relacao_comercial
    (tenant_id, importador_id, fornecedor_id, primeiro_embarque, ultimo_embarque,
     qtd_embarques, valor_total_usd, participacao_embarques_pct, ativa_ultimos_12m)
  values (v_tenant, v_imp2, v_f, current_date - 300, current_date - 10, 5, 7500.00, 100, true);
end $$;

select is(
  (select distinct importadores_atendidos from public.vw_matriz_importador_fornecedor
    where fornecedor_nome = 'Acme Factory'), 2::bigint,
  'vw_matriz mostra os 2 importadores atendidos pelo fornecedor de prova');

select is(
  (select count(*) from public.vw_matriz_importador_fornecedor
    where fornecedor_nome = 'Acme Factory'), 2::bigint,
  'vw_matriz devolve uma linha por par importador-fornecedor');

select is(
  (select count(*) from public.vw_matriz_importador_fornecedor
    where fornecedor_nome = 'Beta Trading'), 0::bigint,
  'vw_matriz nao mostra fornecedor que atende um importador so');

-- 4. vw_fornecedor_resumo: importadores atendidos e marca de fornecedor nosso.
select is(
  (select importadores_atendidos from public.vw_fornecedor_resumo where codigo = 'QA-F1'), 2::bigint,
  'vw_fornecedor_resumo conta os 2 importadores atendidos');

select is(
  (select ja_e_nosso_fornecedor from public.vw_importador_fornecedores
    where fornecedor_id = (select id from public.fornecedor_exterior where codigo = 'QA-F2')), false,
  'vw_importador_fornecedores marca fornecedor sem singu_fornecedor_id como nao sendo nosso');

-- 5. vw_preco_ncm_comparado: uma linha por NCM, pais e mes. O oficial e
--    8,0/kg (8.000/1.000); os dois embarques de prova somam 10,0/kg, +25%.
select is(
  (select round(diferenca_pct, 2) from public.vw_preco_ncm_comparado
    where ncm_codigo = '84713012' and ano_mes = (date_trunc('month', current_date) - interval '1 month')::date),
  25.00::numeric,
  'vw_preco_ncm_comparado aponta 25% acima da estatistica oficial');

select is(
  (select embarques from public.vw_preco_ncm_comparado
    where ncm_codigo = '84713012' and ano_mes = (date_trunc('month', current_date) - interval '1 month')::date),
  2::bigint,
  'vw_preco_ncm_comparado soma os embarques registrados do mes');

-- 6. vw_fonte_saude: sem sessao nao devolve nada (filtro auth.uid() is not null).
select is(
  (select count(*) from public.vw_fonte_saude), 0::bigint,
  'vw_fonte_saude nao expoe nada sem usuario autenticado');

-- 7. vw_fonte_saude com sessao: conta a execucao que falhou nas ultimas 24h.
do $$
begin
  perform set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-a000-000000000001","role":"authenticated"}', true);
end $$;
select cmp_ok(
  (select erros_24h from public.vw_fonte_saude where fonte_codigo = 'qa_fonte'),
  '>=', 1::bigint,
  'vw_fonte_saude conta a execucao que falhou nas ultimas 24 horas');

select * from finish();

rollback;