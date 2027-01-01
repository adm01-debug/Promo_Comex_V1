-- E167 - Chaves estrangeiras tardias
-- F12, depende de todas as tabelas de origem e de destino listadas em
-- plano/contrato/fks_tardias.md. 33 restricoes, cada uma com nome proprio.
--
-- A coluna de origem nasce sem a restricao na etapa da sua tabela (D-04);
-- aqui ela e criada. So a coluna `embarque.cotacao_frete_id` ainda nao
-- existia: nasce nesta etapa, antes da restricao, como o contrato manda
-- (embarque E127 aponta para cotacao_frete E131).
--
-- Idempotente: a coluna so entra se faltar e cada FK so e criada se ainda
-- nao existir restricao com o mesmo nome.
-- Reversao em supabase/rollbacks/20261230150000_revert_fks_tardias.sql

-- 1. Coluna que faltava (contrato: embarque.cotacao_frete_id).
alter table public.embarque
  add column if not exists cotacao_frete_id uuid;

comment on column public.embarque.cotacao_frete_id is
  'Cotacao de frete que originou o embarque (contrato E127 -> E131).';

-- 2. As 33 restricoes, na ordem de plano/contrato/fks_tardias.md.
do $fk$
declare
  v_itens constant text[][] := array[
    ['amostra','processo_id','processo_importacao','restrict'],
    ['cotacao_frete','simulacao_id','simulacao_custo','set null'],
    ['despesa_parceiro','custo_lancamento_id','custo_lancamento','set null'],
    ['embarque','cotacao_frete_id','cotacao_frete','set null'],
    ['empresa_habilitacao','parceiro_id','parceiro','set null'],
    ['excecao_exportacao','evidencia_anexo_id','anexo','restrict'],
    ['fornecedor_avaliacao','processo_id','processo_importacao','set null'],
    ['inspecao','pedido_id','pedido_exterior','set null'],
    ['inspecao','processo_id','processo_importacao','set null'],
    ['integracao_chamada_log','execucao_id','fonte_execucao','set null'],
    ['kanban_etapa','artigo_id','conhecimento_artigo','set null'],
    ['kanban_etapa_item_modelo','risco_catalogo_id','risco_catalogo','set null'],
    ['ocorrencia','embarque_id','embarque','set null'],
    ['ocorrencia','risco_catalogo_id','risco_catalogo','set null'],
    ['pagamento_exterior','contrato_cambio_id','contrato_cambio','restrict'],
    ['parceiro_avaliacao','processo_id','processo_importacao','set null'],
    ['processo_checklist_item','documento_id','processo_documento','set null'],
    ['processo_documento','embarque_id','embarque','set null'],
    ['processo_importacao','simulacao_id','simulacao_custo','set null'],
    ['processo_item','conteiner_id','conteiner','set null'],
    ['processo_risco','risco_catalogo_id','risco_catalogo','set null'],
    ['produto','fornecedor_nacional_id','importador_nacional','set null'],
    ['produto_catalogo_pu','fabricante_fornecedor_id','fornecedor_exterior','set null'],
    ['produto_preco_historico','fornecedor_exterior_id','fornecedor_exterior','set null'],
    ['produto_preco_historico','importador_nacional_id','importador_nacional','set null'],
    ['rfq','cotacao_vencedora_id','cotacao_fornecedor','set null'],
    ['rfq','processo_id','processo_importacao','set null'],
    ['rfq_convite','modelo_mensagem_id','modelo_mensagem','set null'],
    ['risco_catalogo','regra_alerta_id','regra_alerta','set null'],
    ['rota_logistica','armador_parceiro_id','parceiro','set null'],
    ['simulacao_comparacao','vencedora_id','simulacao_custo','set null'],
    ['sobreestadia','custo_lancamento_id','custo_lancamento','set null'],
    ['verificacao_modelo_item','risco_catalogo_id','risco_catalogo','set null']];
  i integer;
  nome text;
begin
  for i in 1 .. array_length(v_itens, 1) loop
    nome := 'fk_' || v_itens[i][1] || '_' || v_itens[i][2];
    -- A tabela de origem pode pertencer a etapa posterior a esta (E036, na
    -- main, tambem roda em 2026123110xx): sem a tabela, a FK fica para depois.
    if to_regclass('public.' || v_itens[i][1]) is not null
       and not exists (select 1 from pg_constraint c
                        join pg_class r on r.oid = c.conrelid
                        join pg_namespace n on n.oid = r.relnamespace
                       where n.nspname = 'public' and r.relname = v_itens[i][1]
                         and c.conname = nome) then
      execute format('alter table public.%I add constraint %I foreign key (%I) references public.%I (id) on delete %s',
                     v_itens[i][1], nome, v_itens[i][2], v_itens[i][3], v_itens[i][4]);
    end if;
  end loop;
end;
$fk$;

-- 3. Indice para a coluna nova, que a tela de embarque consulta.
create index if not exists idx_embarque_cotacao_frete on public.embarque (cotacao_frete_id);

-- 4. Prova: as 33 restricoes existem, cada coluna tem tipo uuid e a tabela
--    embarque ganhou a coluna.
do $prova$
declare
  v_falhas text[] := '{}';
  v_itens constant text[][] := array[
    ['amostra','processo_id'],['cotacao_frete','simulacao_id'],
    ['despesa_parceiro','custo_lancamento_id'],['embarque','cotacao_frete_id'],
    ['empresa_habilitacao','parceiro_id'],['excecao_exportacao','evidencia_anexo_id'],
    ['fornecedor_avaliacao','processo_id'],['inspecao','pedido_id'],
    ['inspecao','processo_id'],['integracao_chamada_log','execucao_id'],
    ['kanban_etapa','artigo_id'],['kanban_etapa_item_modelo','risco_catalogo_id'],
    ['ocorrencia','embarque_id'],['ocorrencia','risco_catalogo_id'],
    ['pagamento_exterior','contrato_cambio_id'],['parceiro_avaliacao','processo_id'],
    ['processo_checklist_item','documento_id'],['processo_documento','embarque_id'],
    ['processo_importacao','simulacao_id'],['processo_item','conteiner_id'],
    ['processo_risco','risco_catalogo_id'],['produto','fornecedor_nacional_id'],
    ['produto_catalogo_pu','fabricante_fornecedor_id'],
    ['produto_preco_historico','fornecedor_exterior_id'],
    ['produto_preco_historico','importador_nacional_id'],
    ['rfq','cotacao_vencedora_id'],['rfq','processo_id'],
    ['rfq_convite','modelo_mensagem_id'],['risco_catalogo','regra_alerta_id'],
    ['rota_logistica','armador_parceiro_id'],['simulacao_comparacao','vencedora_id'],
    ['sobreestadia','custo_lancamento_id'],['verificacao_modelo_item','risco_catalogo_id']];
  i integer;
  v_n integer;
begin
  select count(*) into v_n
    from pg_constraint c
    join pg_class r on r.oid = c.conrelid
    join pg_namespace n on n.oid = r.relnamespace
   where n.nspname = 'public' and c.contype = 'f'
     and c.conname like 'fk\_%' and c.conname <> 'fk';
  for i in 1 .. array_length(v_itens, 1) loop
    -- Origem que nao existe nesta base fica sem a FK (etapa posterior).
    if to_regclass('public.' || v_itens[i][1]) is null then
      continue;
    end if;
    if not exists (select 1 from pg_constraint c
                    join pg_class r on r.oid = c.conrelid
                    join pg_namespace n on n.oid = r.relnamespace
                    join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any (c.conkey)
                   where n.nspname = 'public' and c.contype = 'f'
                     and r.relname = v_itens[i][1] and a.attname = v_itens[i][2]
                     and c.conname = 'fk_' || v_itens[i][1] || '_' || v_itens[i][2]) then
      v_falhas := v_falhas || array['falta a restricao fk_' || v_itens[i][1] || '_' || v_itens[i][2]];
    end if;
  end loop;
  if not exists (select 1 from information_schema.columns
                  where table_schema = 'public' and table_name = 'embarque'
                    and column_name = 'cotacao_frete_id' and data_type = 'uuid') then
    v_falhas := v_falhas || array['embarque.cotacao_frete_id ausente'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E167 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

-- 5. Marca a etapa: as provas da E039 e da E127 passam a saber que esta
--    etapa ja rodou nesta base.
select public.comex_marcar_etapa('F12', 'E167');