-- E040 - as visoes do contrato que hoje tem tabela para ler.
--
-- O contrato (plano/contrato/dados_11_visoes_e_funcoes.md) pede 32 visoes. As
-- demais leem tabelas ainda nao criadas (processo_importacao, conteiner,
-- pagamento_exterior, pedido, cotacao, alerta, documento, etc.); cada uma nasce
-- junto com as tabelas da etapa dona dela. Aqui entram as que ja tem o que ler,
-- com as colunas que o contrato descreve.
--
-- security_invoker = true em todas, exceto vw_fonte_saude, que o contrato define
-- como visao com dono porque conta linhas de fonte_item_bruto, tabela de
-- infraestrutura sem politica de leitura.

-- 1. Saude de cada fonte de dados.
create or replace view public.vw_fonte_saude
with (security_invoker = false) as
select f.codigo as fonte_codigo,
       f.nome as fonte_nome,
       f.categoria,
       f.ativa,
       f.ultima_execucao_em,
       f.ultima_situacao,
       (select count(*) from public.fonte_execucao x
         where x.fonte_id = f.id
           and x.situacao = 'falhou'
           and x.iniciada_em >= now() - interval '24 hours') as erros_24h,
       (select count(*) from public.fonte_item_bruto i
         where i.fonte_id = f.id and i.processado_em is null) as fila_processamento,
       (select count(*) from public.busca_plataforma b
         where b.estado = 'falhou'
           and b.executada_em >= now() - interval '24 hours') as buscas_com_falha_24h,
       case when public.comex_pode_configurar() then
         coalesce((select sum(c.custo_usd) from public.fonte_consumo c
                    where c.fonte_id = f.id
                      and c.ocorrido_em >= date_trunc('month', now())), 0::numeric)
       end as consumo_mes_usd,
       case when public.comex_pode_configurar() then f.orcamento_mensal_usd end as teto_mes_usd
  from public.fonte_dados f
 where auth.uid() is not null
   and f.cancelado_em is null;

comment on view public.vw_fonte_saude is
  'Saude das fontes: nome, situacao, erros de 24h, fila e falhas de busca; consumo e teto so para coordenador e administrador.';

-- 2. Resumo por importador nacional.
create or replace view public.vw_importador_resumo
with (security_invoker = true) as
select i.id as importador_id,
       i.codigo,
       i.nome_comercial,
       i.razao_social_principal,
       i.papel,
       i.segmento,
       i.monitorado,
       i.prioridade,
       (select count(*) from public.importador_cnpj c
         where c.importador_id = i.id and c.cancelado_em is null) as cnpjs,
       (select string_agg(distinct u.sigla, ', ' order by u.sigla)
          from public.importador_cnpj c
          join public.uf u on u.id = c.uf_id
         where c.importador_id = i.id and c.cancelado_em is null) as ufs,
       (select count(distinct r.fornecedor_id) from public.relacao_comercial r
         where r.importador_id = i.id) as fornecedores_conhecidos,
       (select count(*) from public.relacao_comercial r
         where r.importador_id = i.id and r.ativa_ultimos_12m) as relacoes_ativas_12m,
       (select coalesce(sum(r.qtd_embarques), 0) from public.relacao_comercial r
         where r.importador_id = i.id
           and r.ultimo_embarque >= current_date - interval '12 months') as embarques_12m,
       (select coalesce(sum(e.valor_usd), 0) from public.embarque_registro e
         where e.importador_id = i.id
           and e.data_embarque >= current_date - interval '12 months') as valor_12m_usd,
       (select string_agg(distinct f.codigo, ', ' order by f.codigo)
          from public.embarque_registro e
          join public.fonte_dados f on f.id = e.fonte_id
         where e.importador_id = i.id) as fontes,
       (select max(r.ultimo_embarque) from public.relacao_comercial r
         where r.importador_id = i.id) as ultimo_dado,
       (select max(r.recalculada_em) from public.relacao_comercial r
         where r.importador_id = i.id) as dados_recalculados_em,
       (select count(*) from public.monitoramento_achado a
         where a.importador_id = i.id and a.visto_em is null) as achados_nao_vistos
  from public.importador_nacional i
 where i.cancelado_em is null;

comment on view public.vw_importador_resumo is
  'Uma linha por importador nacional: CNPJs, UFs, fornecedores, embarques e valor dos ultimos 12 meses, fontes e achados nao vistos.';

-- 3. Quem atende quem.
create or replace view public.vw_importador_fornecedores
with (security_invoker = true) as
select r.importador_id,
       i.codigo as importador_codigo,
       i.nome_comercial as importador_nome,
       r.fornecedor_id,
       coalesce(nullif(btrim(f.nome_en), ''), f.nome_local, f.codigo) as fornecedor_nome,
       p.nome_pt as pais,
       f.cidade,
       f.classe,
       f.classe_pontuacao,
       f.nota_geral,
       f.status as fornecedor_status,
       r.primeiro_embarque,
       r.ultimo_embarque,
       r.qtd_embarques,
       r.peso_total_kg,
       r.valor_total_usd,
       r.participacao_embarques_pct,
       r.participacao_valor_pct,
       r.ncms_principais,
       r.ativa_ultimos_12m,
       r.recalculada_em,
       (f.singu_fornecedor_id is not null) as ja_e_nosso_fornecedor
  from public.relacao_comercial r
  join public.importador_nacional i on i.id = r.importador_id
  join public.fornecedor_exterior f on f.id = r.fornecedor_id
  left join public.pais p on p.id = f.pais_id;

comment on view public.vw_importador_fornecedores is
  'Relacao comercial com nome, pais, cidade, classe, pontuacao e nota do fornecedor, e se ele ja e fornecedor nosso.';

-- 4. Matriz importador x fornecedor, so para quem atende dois ou mais.
create or replace view public.vw_matriz_importador_fornecedor
with (security_invoker = true) as
with por_par as (
  select r.fornecedor_id,
         r.importador_id,
         sum(r.qtd_embarques) as embarques,
         sum(r.valor_total_usd) as valor_usd,
         max(r.ultimo_embarque) as ultimo_embarque
    from public.relacao_comercial r
   group by r.fornecedor_id, r.importador_id
), multi as (
  select fornecedor_id
    from por_par
   group by fornecedor_id
  having count(*) >= 2
)
select m.fornecedor_id,
       coalesce(nullif(btrim(f.nome_en), ''), f.nome_local, f.codigo) as fornecedor_nome,
       f.classe,
       f.status as fornecedor_status,
       pp.importador_id,
       i.codigo as importador_codigo,
       i.nome_comercial as importador_nome,
       i.papel as importador_papel,
       pp.embarques,
       pp.valor_usd,
       pp.ultimo_embarque,
       (select count(*) from por_par x where x.fornecedor_id = m.fornecedor_id) as importadores_atendidos
  from multi m
  join public.fornecedor_exterior f on f.id = m.fornecedor_id
  join por_par pp on pp.fornecedor_id = m.fornecedor_id
  join public.importador_nacional i on i.id = pp.importador_id;

comment on view public.vw_matriz_importador_fornecedor is
  'Matriz de embarques por par importador-fornecedor, so fornecedores que atendem dois ou mais importadores.';

-- 5. Resumo por fornecedor exterior.
create or replace view public.vw_fornecedor_resumo
with (security_invoker = true) as
select f.id as fornecedor_id,
       f.codigo,
       coalesce(nullif(btrim(f.nome_en), ''), f.nome_local, f.codigo) as nome,
       f.nome_local,
       f.nome_curto,
       p.nome_pt as pais,
       f.provincia,
       f.cidade,
       f.site,
       f.email_geral,
       f.telefone,
       f.tipo_declarado,
       f.classe,
       f.classe_pontuacao,
       f.classe_revisada_em,
       f.nota_geral,
       f.status,
       f.origem,
       f.exporta_direto,
       f.aceita_inspecao_terceiro,
       f.aceita_trade_assurance,
       f.tem_conta_verificada,
       f.sancao_resultado,
       f.sancao_triado_em,
       (select count(*) from public.fornecedor_classe_evidencia e
         where e.fornecedor_id = f.id and e.cancelado_em is null) as evidencias,
       (select count(*) from public.embarque_registro b
         where b.fornecedor_id = f.id) as embarques_registrados,
       (select count(distinct r.importador_id) from public.relacao_comercial r
         where r.fornecedor_id = f.id) as importadores_atendidos,
       (select coalesce(sum(r.valor_total_usd), 0) from public.relacao_comercial r
         where r.fornecedor_id = f.id) as valor_12m_usd,
       (select max(r.ultimo_embarque) from public.relacao_comercial r
         where r.fornecedor_id = f.id) as ultimo_dado,
       f.singu_fornecedor_id,
       (f.singu_fornecedor_id is not null) as ja_e_nosso_fornecedor
  from public.fornecedor_exterior f
  left join public.pais p on p.id = f.pais_id
 where f.cancelado_em is null;

comment on view public.vw_fornecedor_resumo is
  'Uma linha por fornecedor exterior: dados principais, classe, situacao, contatos, evidencias, embarques, importadores que atende e valor.';

-- 6. Preco oficial por NCM x preco dos embarques registrados.
create or replace view public.vw_preco_ncm_comparado
with (security_invoker = true) as
with oficial as (
  select r.ncm_codigo,
         r.pais_origem_id,
         r.ano_mes,
         sum(r.valor_fob_usd) as valor_oficial_usd,
         sum(r.peso_liquido_kg) as peso_oficial_kg,
         case when coalesce(sum(r.peso_liquido_kg), 0) > 0
              then sum(r.valor_fob_usd) / sum(r.peso_liquido_kg) end as preco_oficial_kg_usd
    from public.preco_referencia_ncm r
   group by r.ncm_codigo, r.pais_origem_id, r.ano_mes
), registrado as (
  select e.ncm_codigo,
         e.pais_origem_id,
         date_trunc('month', e.data_embarque)::date as ano_mes,
         count(*) as embarques,
         sum(e.valor_usd) as valor_registrado_usd,
         sum(e.peso_bruto_kg) as peso_registrado_kg,
         case when coalesce(sum(e.peso_bruto_kg), 0) > 0
              then sum(e.valor_usd) / sum(e.peso_bruto_kg) end as preco_registrado_kg_usd
    from public.embarque_registro e
   where e.ncm_codigo is not null
     and e.data_embarque is not null
     and e.valor_usd is not null
   group by e.ncm_codigo, e.pais_origem_id, date_trunc('month', e.data_embarque)::date
)
select coalesce(o.ncm_codigo, g.ncm_codigo) as ncm_codigo,
       coalesce(o.pais_origem_id, g.pais_origem_id) as pais_origem_id,
       p.nome_pt as pais,
       coalesce(o.ano_mes, g.ano_mes) as ano_mes,
       o.preco_oficial_kg_usd,
       o.valor_oficial_usd,
       o.peso_oficial_kg,
       g.preco_registrado_kg_usd,
       g.valor_registrado_usd,
       g.peso_registrado_kg,
       g.embarques,
       case when o.preco_oficial_kg_usd is not null and g.preco_registrado_kg_usd is not null
            then ((g.preco_registrado_kg_usd - o.preco_oficial_kg_usd) / o.preco_oficial_kg_usd) * 100 end
         as diferenca_pct
  from oficial o
  full join registrado g
    on g.ncm_codigo = o.ncm_codigo
   and g.pais_origem_id is not distinct from o.pais_origem_id
   and g.ano_mes = o.ano_mes
  left join public.pais p on p.id = coalesce(o.pais_origem_id, g.pais_origem_id);

comment on view public.vw_preco_ncm_comparado is
  'Por NCM, pais e mes: preco medio por quilo da estatistica oficial ao lado do preco medio dos embarques registrados, com a diferenca %.';

grant select on public.vw_fonte_saude to authenticated;
grant select on public.vw_importador_resumo to authenticated;
grant select on public.vw_importador_fornecedores to authenticated;
grant select on public.vw_matriz_importador_fornecedor to authenticated;
grant select on public.vw_fornecedor_resumo to authenticated;
grant select on public.vw_preco_ncm_comparado to authenticated;
revoke all on public.vw_fonte_saude from anon;
revoke all on public.vw_importador_resumo from anon;
revoke all on public.vw_importador_fornecedores from anon;
revoke all on public.vw_matriz_importador_fornecedor from anon;
revoke all on public.vw_fornecedor_resumo from anon;
revoke all on public.vw_preco_ncm_comparado from anon;