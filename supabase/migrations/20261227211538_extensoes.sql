-- E016 — Extensões do Promo Comex.
-- Sete extensões, sem cláusula de versão: a partir de 05/08/2026 a Supabase
-- ignora versão explícita em create extension. O esquema é o que muda de uma
-- para outra: as funções de texto e de criptografia ficam em extensions, o
-- agendador em pg_catalog e o cofre em vault.

create schema if not exists extensions;

create extension if not exists pgcrypto with schema extensions;
create extension if not exists pg_trgm with schema extensions;
create extension if not exists unaccent with schema extensions;
create extension if not exists pgtap with schema extensions;
create extension if not exists pg_net with schema extensions;
create extension if not exists pg_cron with schema pg_catalog;
create extension if not exists supabase_vault with schema vault;

-- O esquema net do pg_net não pode chegar a anon nem a authenticated: só
-- rotina que roda como postgres o usa. A partir da 1.0.0 ele já nasce fechado,
-- mas o banco local do CLI ainda traz a 0.20.4.
do $prova$
begin
  if exists (select 1 from pg_namespace where nspname = 'net') then
    execute 'revoke all on schema net from public, anon, authenticated';
  end if;
end
$prova$;

do $prova$
declare
  faltando text;
begin
  select string_agg(e.nome, ', ' order by e.nome)
    into faltando
  from (values
    ('pgcrypto', 'extensions'),
    ('pg_trgm', 'extensions'),
    ('unaccent', 'extensions'),
    ('pgtap', 'extensions'),
    ('pg_net', 'extensions'),
    ('pg_cron', 'pg_catalog'),
    ('supabase_vault', 'vault')
  ) as e(nome, esquema)
  where not exists (
    select 1
    from pg_extension x
    join pg_namespace n on n.oid = x.extnamespace
    where x.extname = e.nome
      and n.nspname = e.esquema
  );

  if faltando is not null then
    raise exception 'E016: extensao ausente ou no esquema errado: %', faltando;
  end if;
end
$prova$;
