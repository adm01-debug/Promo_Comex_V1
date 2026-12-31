-- Desfaz: supabase/migrations/20261230231000_prova_e039_apos_fk_tardia.sql
--
-- Nao cria nem remove objeto: so confere a chave estrangeira da E167. Desfazer
-- a restricao em si e o 20261230150000_revert_fks_tardias.sql.
begin;

comment on column public.integracao_chamada_log.execucao_id is
  'Execucao de fonte a que a chamada pertence; a chave estrangeira entra na E167.';

commit;
