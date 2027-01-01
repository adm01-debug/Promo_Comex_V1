-- Reversão da E016. Só rodar em banco local ou de teste, nunca em produção.
-- pgcrypto, pg_net, pg_cron e supabase_vault ficam: a plataforma Supabase
-- depende das quatro para funcionar (criptografia, requisição http,
-- agendamento e cofre). Só saem as três que o Comex liga por conta própria.
begin;

drop extension if exists pgtap;
drop extension if exists unaccent;
drop extension if exists pg_trgm;

commit;
