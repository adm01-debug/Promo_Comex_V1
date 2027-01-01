-- --------------------------------------------------------------------------
-- Desfaz a E089 (fks tardias da F05 e a conferencia de leitura restrita).
-- A migration so adiciona duas FKs e um comentario de schema, e so quando as
-- tabelas de destino existem; o resto dela e prova. Aqui as FKs saem e o
-- comentario volta ao que era.
-- --------------------------------------------------------------------------

begin;

alter table if exists public.produto_catalogo_pu
  drop constraint if exists fk_produto_catalogo_pu_fabricante;

alter table if exists public.produto_preco_historico
  drop constraint if exists fk_produto_preco_historico_fornecedor;

comment on schema public is null;

commit;