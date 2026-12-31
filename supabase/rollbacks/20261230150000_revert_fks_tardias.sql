begin;

-- ------------------------------------------------------------------
-- Reversao da E167 (chaves estrangeiras tardias).
-- Derruba as 33 restricoes e a coluna embarque.cotacao_frete_id, que
-- nasceu nesta etapa. Todas as tabelas de origem e de destino
-- continuam existindo: esta etapa so ligou colunas que ja existiam.
-- ------------------------------------------------------------------
do $rb$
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
  v_n integer := 0;
begin
  select count(*) into v_n
    from pg_constraint c
    join pg_class r on r.oid = c.conrelid
    join pg_namespace n on n.oid = r.relnamespace
   where n.nspname = 'public' and c.contype = 'f' and c.conname like 'fk\_%';
  if v_n = 0 and not exists (select 1 from information_schema.columns
                              where table_schema = 'public' and table_name = 'embarque'
                                and column_name = 'cotacao_frete_id') then
    raise exception 'E167: as restricoes tardias nao existem; nada a reverter.';
  end if;

  for i in 1 .. array_length(v_itens, 1) loop
    begin
      execute format('alter table public.%I drop constraint if exists %I',
                     v_itens[i][1], 'fk_' || v_itens[i][1] || '_' || v_itens[i][2]);
    exception when undefined_table then
      null;
    end;
  end loop;

  drop index if exists public.idx_embarque_cotacao_frete;
  alter table public.embarque drop column if exists cotacao_frete_id;

  for i in 1 .. array_length(v_itens, 1) loop
    if exists (select 1 from pg_constraint c
                join pg_class r on r.oid = c.conrelid
                join pg_namespace n on n.oid = r.relnamespace
               where n.nspname = 'public' and c.conname = 'fk_' || v_itens[i][1] || '_' || v_itens[i][2]) then
      v_falhas := v_falhas || array['fk_' || v_itens[i][1] || '_' || v_itens[i][2] || ' sobreviveu'];
    end if;
  end loop;
  if exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'embarque'
                and column_name = 'cotacao_frete_id') then
    v_falhas := v_falhas || array['embarque.cotacao_frete_id sobreviveu'];
  end if;
  if to_regprocedure('public.comex_fase_aplicada(text, text)') is not null
     and to_regclass('public.comentario') is not null then
    delete from public.comentario
     where entidade_tipo = 'etapa_migration' and texto like 'F12/E167%';
  end if;
  if to_regclass('public.embarque') is null or to_regclass('public.pagamento_exterior') is null then
    v_falhas := v_falhas || array['tabela de origem sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E167 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
