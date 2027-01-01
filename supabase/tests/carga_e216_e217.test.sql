-- E216/E217: valida a carga semeada em producao (14 etapas, 30 marcos, 80 itens do
-- checklist, 49 regras de alerta e 77 riscos) no tenant da empresa matriz.
--
-- A carga e semeada em producao (supabase/seeds, empresa_padrao_rotinas com matriz=true),
-- nao por migration: um banco de teste recem-criado nao a tem. Aqui a carga e aplicada
-- dentro da transacao, no tenant de teste, e o codigo de tenant das consultas e trocado
-- dinamicamente, para que o teste valide o conteudo da carga em qualquer banco.
begin;

create extension if not exists pgtap with schema extensions;

select plan(30);

select testes.criar_empresa('Empresa Carga E216 E217') as emp_cg \gset

-- os arquivos de seed leem comex.carga_tenant_id; o teste aponta para o tenant de teste.
-- Os seeds sao copiados para /tmp/e2xx_seed.sql e incluidos com \i (ver 00000_auxiliares ou o README do teste).
--   psql -f supabase/tests/carga_e216_e217.test.sql
select set_config('comex.carga_tenant_id', :'emp_cg', true);

\i /tmp/e216_seed.sql
\i /tmp/e217_seed.sql

-- consultas abaixo: :'emp' e o tenant de teste
select :'emp_cg'::text as emp \gset

select is((select count(*)::int from public.kanban_etapa where tenant_id = :'emp'::uuid), 14,
  '01 carga tem 14 etapas no tenant da matriz');

select is((select count(*)::int from public.kanban_etapa
            where tenant_id = :'emp'::uuid and terminal), 1,
  '02 so a etapa encerramento e terminal');

select is((select count(*)::int from public.kanban_etapa
            where tenant_id = :'emp'::uuid and ativo), 14,
  '03 as 14 etapas estao ativas');

select is((select string_agg(ordem::text, ',' order by ordem) from public.kanban_etapa
            where tenant_id = :'emp'::uuid),
  '10,20,30,40,50,60,70,80,90,100,110,120,130,140',
  '04 ordem das etapas cresce de 10 em 10');

select is((select count(*)::int from public.kanban_etapa
            where tenant_id = :'emp'::uuid and sla_origem = 'marco_saida'),
  2, '05 duas etapas usam SLA por marco de saida (producao e transito)');

select is((select count(*)::int from public.kanban_etapa
            where tenant_id = :'emp'::uuid and sla_origem = 'fixo'), 12,
  '06 doze etapas usam SLA fixo');

select is((select count(*)::int from public.kanban_etapa
            where tenant_id = :'emp'::uuid and sla_origem = 'fixo' and sla_dias is null), 0,
  '07 toda etapa com SLA fixo tem sla_dias preenchido');

select is((select count(*)::int from public.marco_tipo where tenant_id = :'emp'::uuid), 30,
  '08 carga tem 30 marcos no tenant da matriz');

select is((select count(*)::int from public.marco_tipo
            where tenant_id = :'emp'::uuid and vem_do_rastreio), 10,
  '09 dez marcos vem do rastreio');

select is((select count(*)::int from public.kanban_etapa_item_modelo where tenant_id = :'emp'::uuid), 80,
  '10 carga tem 80 itens de checklist no tenant da matriz');

select is((select count(*)::int from public.kanban_etapa_item_modelo
            where tenant_id = :'emp'::uuid and obrigatorio), 62,
  '11 sessenta e dois itens sao obrigatorios');

select is((select string_agg(tipo::text || '=' || qtd::text, ',' order by tipo) from (
            select tipo, count(*) as qtd from public.kanban_etapa_item_modelo
             where tenant_id = :'emp'::uuid group by tipo) t),
  'aprovacao=2,automatico=1,campo_preenchido=13,documento=9,manual=52,pagamento=3',
  '12 distribuicao por tipo de item (manual 52, campo 13, documento 9, pagamento 3, aprovacao 2, automatico 1)');

select is((select count(*)::int from public.kanban_etapa_item_modelo
            where tenant_id = :'emp'::uuid and documento_tipo_id is not null), 3,
  '13 tres itens apontam para documento_tipo existente');

select is((select count(*)::int from public.kanban_etapa_item_modelo i
             left join public.documento_tipo d on d.id = i.documento_tipo_id
            where i.tenant_id = :'emp'::uuid
              and i.documento_tipo_id is not null and d.id is null), 0,
  '14 nenhum documento_tipo_id da carga esta quebrado');

select is((select string_agg(distinct d.codigo, ',' order by d.codigo) from public.kanban_etapa_item_modelo i
             join public.documento_tipo d on d.id = i.documento_tipo_id
            where i.tenant_id = :'emp'::uuid), 'APOLICE,LPCO,PO',
  '15 os itens com documento sao APOLICE, LPCO e PO');

select is((select count(*)::int from public.kanban_etapa_item_modelo
            where tenant_id = :'emp'::uuid and risco_catalogo_id is not null), 25,
  '16 vinte e cinco itens carregam risco_catalogo_id');

select is((select count(*)::int from public.kanban_etapa_item_modelo i
             left join public.risco_catalogo r on r.id = i.risco_catalogo_id
            where i.tenant_id = :'emp'::uuid
              and i.risco_catalogo_id is not null and r.id is null), 0,
  '17 todo risco_catalogo_id de item existe no catalogo');

select is((select count(*)::int from public.kanban_etapa_item_modelo
            where tenant_id = :'emp'::uuid and campo_referencia is not null), 13,
  '18 treze itens de campo preenchido tem campo_referencia');

select is((select count(*)::int from public.kanban_etapa_item_modelo i
            where i.tenant_id = :'emp'::uuid and i.campo_referencia is not null
              and not exists (
                select 1 from information_schema.columns c
                 where c.table_schema = 'public'
                   and c.table_name = split_part(i.campo_referencia, '.', 1)
                   and c.column_name = split_part(i.campo_referencia, '.', 2))), 0,
  '19 todo campo_referencia aponta para coluna real do schema public');

select is((select count(*)::int from public.kanban_etapa_item_modelo i
            where i.tenant_id = :'emp'::uuid
              and not (i.aplica_modais <@ '{maritimo_fcl,maritimo_lcl,aereo,courier,rodoviario}'::text[])), 0,
  '20 aplica_modais so usa modais conhecidos');

select is((select count(*)::int from public.kanban_etapa_item_modelo i
            where i.tenant_id = :'emp'::uuid
              and not (i.aplica_modalidades <@ '{direta,conta_e_ordem,encomenda}'::text[])), 0,
  '21 aplica_modalidades so usa modalidades conhecidas');

select is((select count(*)::int from public.kanban_etapa_item_modelo i
            join public.kanban_etapa k on k.id = i.etapa_id
           where i.tenant_id = :'emp'::uuid and k.tenant_id <> i.tenant_id), 0,
  '22 todo item pertence a etapa do mesmo tenant');

select is((select count(*)::int from public.kanban_etapa k
            where k.tenant_id = :'emp'::uuid and k.marco_saida_codigo is not null
              and not exists (select 1 from public.marco_tipo m
                               where m.codigo = k.marco_saida_codigo
                                 and m.tenant_id = k.tenant_id)), 0,
  '23 todo marco_saida_codigo de etapa existe em marco_tipo do mesmo tenant');

select is((select count(*)::int from public.kanban_etapa k
            where k.tenant_id = :'emp'::uuid and k.marco_saida_codigo is null), 0,
  '24 toda etapa da carga tem marco de saida');

select is((select count(*)::int from public.regra_alerta where tenant_id = :'emp'::uuid), 49,
  '25 carga tem 49 regras de alerta no tenant da matriz');

select is((select count(*)::int from public.regra_alerta
            where tenant_id = :'emp'::uuid and gatilho = 'evento' and evento_origem is not null), 15,
  '26 quinze regras sao de evento com evento_origem preenchido');

select is((select count(*)::int from public.regra_alerta
            where tenant_id = :'emp'::uuid and gatilho = 'agendado' and evento_origem is null), 34,
  '27 trinta e quatro regras sao agendadas e sem evento_origem');

select is((select count(*)::int from public.regra_alerta r
            where r.tenant_id = :'emp'::uuid
              and r.tipo not in ('conformidade','custo','divergencia','documento_faltando','evento_rastreio',
                                 'inteligencia','limite','mudanca_de_data','permanencia_em_etapa','prazo',
                                 'seguranca','vencimento')), 0,
  '28 tipos de regra usados estao no dominio conhecido');

select is((select count(*)::int from public.risco_catalogo where tenant_id = :'emp'::uuid), 77,
  '29 carga tem 77 riscos no catalogo do tenant da matriz');

select is((select count(*)::int from public.risco_catalogo
            where tenant_id = :'emp'::uuid and regra_alerta_id is not null), 16,
  '30 dezesseis riscos apontam para regra_alerta');

select * from finish();
rollback;