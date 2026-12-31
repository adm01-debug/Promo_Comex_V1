-- Desfaz: supabase/migrations/20261230230000_prova_e024_nao_transporta_estado.sql
--
-- Nao cria tabela, coluna nem indice: so confere o catalogo de chaves. Nao ha
-- objeto de banco a devolver; a prova volta sozinha com o texto anterior.
begin;

comment on table public.chave_mestra_alvo is
  'Declaracao deste sistema (E039): qual tabela local e qual entidade do ecossistema. So esta tabela muda de repo para repo.';

commit;
