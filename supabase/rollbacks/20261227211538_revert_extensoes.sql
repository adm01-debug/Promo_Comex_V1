begin;

-- Reversão da E016. Só rodar em banco local ou de teste, nunca em produção.
-- pgcrypto, pg_net, pg_cron e supabase_vault ficam: a plataforma Supabase
-- depende das quatro para funcionar (criptografia, requisição http,
-- agendamento e cofre). Só saem as três que o Comex liga por conta própria.
-- Tabela que fica numa volta por fase e usa o trigrama: o indice sai antes
-- da extensao que ele depende.
drop index if exists public.idx_fornecedor_exterior_nome_en_trgm;

drop extension if exists pgtap;
drop extension if exists unaccent;
drop extension if exists pg_trgm;

commit;
