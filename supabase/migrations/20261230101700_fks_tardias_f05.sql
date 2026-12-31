-- --------------------------------------------------------------------------
-- E089 - fechamento das FKs tardias da F05 e conferencia de leitura restrita.
-- Transversal: fecha o que pode ser fechado e prova que a conta bancaria segue sem leitura direta.
-- As FKs que dependiam de tabela de fase posterior ficam registradas como
-- pendencia viva (fks_tardias), nao como esquecimento: a prova recusa se alguma
-- tabela de destino existir e a FK ainda faltar. E confere de novo que
-- fornecedor_dado_bancario mantem leitura so por funcao.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;


-- 1. FKs tardias da F05: cada uma so entra quando a tabela de destino existir.
do $fks$
declare
  v_pend text[] := '{}';
begin
  -- produto_catalogo_pu.fabricante_fornecedor_id -> fornecedor_exterior (E071 ja existe)
  if to_regclass('public.produto_catalogo_pu') is not null
     and to_regclass('public.fornecedor_exterior') is not null
     and not exists (select 1 from pg_constraint where conname = 'fk_produto_catalogo_pu_fabricante') then
    alter table public.produto_catalogo_pu
      add constraint fk_produto_catalogo_pu_fabricante
      foreign key (fabricante_fornecedor_id) references public.fornecedor_exterior (id)
      on delete set null deferrable initially immediate;
  end if;

  -- produto_preco_historico.fornecedor_exterior_id -> fornecedor_exterior (E070 -> E071)
  if to_regclass('public.produto_preco_historico') is not null
     and to_regclass('public.fornecedor_exterior') is not null
     and not exists (select 1 from pg_constraint where conname = 'fk_produto_preco_historico_fornecedor') then
    alter table public.produto_preco_historico
      add constraint fk_produto_preco_historico_fornecedor
      foreign key (fornecedor_exterior_id) references public.fornecedor_exterior (id)
      on delete set null deferrable initially immediate;
  end if;

  -- produto.fornecedor_nacional_id -> importador_nacional (E095, ainda nao existe)
  if to_regclass('public.importador_nacional') is null then
    v_pend := v_pend || array['produto.fornecedor_nacional_id'];
  end if;

  -- produto_preco_historico.importador_nacional_id -> importador_nacional (E095)
  if to_regclass('public.importador_nacional') is null then
    v_pend := v_pend || array['produto_preco_historico.importador_nacional_id'];
  end if;

  -- parceiro_avaliacao.processo_id -> processo_importacao (E112)
  if to_regclass('public.processo_importacao') is null then
    v_pend := v_pend || array['parceiro_avaliacao.processo_id'];
  end if;

  -- fornecedor_avaliacao.processo_id -> processo_importacao (E112)
  if to_regclass('public.processo_importacao') is null then
    v_pend := v_pend || array['fornecedor_avaliacao.processo_id'];
  end if;

  -- rfq.processo_id -> processo_importacao (E112)
  if to_regclass('public.processo_importacao') is null then
    v_pend := v_pend || array['rfq.processo_id'];
  end if;

  -- amostra.processo_id -> processo_importacao (E112)
  if to_regclass('public.processo_importacao') is null then
    v_pend := v_pend || array['amostra.processo_id'];
  end if;

  -- inspecao.processo_id / pedido_id -> processo_importacao / pedido_exterior (E112)
  if to_regclass('public.processo_importacao') is null then
    v_pend := v_pend || array['inspecao.processo_id'];
  end if;
  if to_regclass('public.pedido_exterior') is null then
    v_pend := v_pend || array['inspecao.pedido_id'];
  end if;

  execute format(
    'comment on schema public is %L',
    'Comex. FKs tardias da F05 ainda pendentes por tabela de fase posterior: '
      || coalesce(array_to_string(v_pend, ', '), 'nenhuma'));
end;
$fks$;

-- 2. A conta bancaria continua sem leitura direta para o usuario logado.
do $g08$
declare
  v_falhas text[] := '{}';
begin
  if to_regclass('public.fornecedor_dado_bancario') is null then
    return;
  end if;

  if has_table_privilege('authenticated', 'public.fornecedor_dado_bancario', 'select') then
    v_falhas := v_falhas || array['authenticated le a tabela de dado bancario'];
  end if;

  if has_table_privilege('anon', 'public.fornecedor_dado_bancario', 'select') then
    v_falhas := v_falhas || array['anon le a tabela de dado bancario'];
  end if;

  if not exists (select 1 from pg_policies
                  where schemaname = 'public' and tablename = 'fornecedor_dado_bancario'
                    and policyname = 'fornecedor_dado_bancario_leitura') then
    v_falhas := v_falhas || array['falta a politica de leitura (a que nega)'];
  end if;

  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fornecedor_dado_bancario_ler') then
    v_falhas := v_falhas || array['falta fornecedor_dado_bancario_ler()'];
  end if;

  if to_regclass('public.produto_catalogo_pu') is not null
     and not exists (select 1 from pg_constraint where conname = 'fk_produto_catalogo_pu_fabricante') then
    v_falhas := v_falhas || array['FK do fabricante em produto_catalogo_pu nao entrou'];
  end if;

  if to_regclass('public.produto_preco_historico') is not null
     and not exists (select 1 from pg_constraint where conname = 'fk_produto_preco_historico_fornecedor') then
    v_falhas := v_falhas || array['FK do fornecedor em produto_preco_historico nao entrou'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E089: %', array_to_string(v_falhas, '; ');
  end if;
end;
$g08$;

commit;
