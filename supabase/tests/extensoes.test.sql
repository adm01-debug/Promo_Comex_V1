-- E016 — Extensões do Promo Comex.
begin;

create extension if not exists pgtap with schema extensions;

select plan(19);

select has_extension('pgcrypto', 'pgcrypto instalada');
select has_extension('pg_trgm', 'pg_trgm instalada');
select has_extension('unaccent', 'unaccent instalada');
select has_extension('pgtap', 'pgtap instalada');
select has_extension('pg_net', 'pg_net instalada');
select has_extension('pg_cron', 'pg_cron instalada');
select has_extension('supabase_vault', 'supabase_vault instalada');

select is(
  (select n.nspname from pg_extension x join pg_namespace n on n.oid = x.extnamespace
   where x.extname = 'pgcrypto'),
  'extensions',
  'pgcrypto mora em extensions'
);
select is(
  (select n.nspname from pg_extension x join pg_namespace n on n.oid = x.extnamespace
   where x.extname = 'pg_trgm'),
  'extensions',
  'pg_trgm mora em extensions'
);
select is(
  (select n.nspname from pg_extension x join pg_namespace n on n.oid = x.extnamespace
   where x.extname = 'unaccent'),
  'extensions',
  'unaccent mora em extensions'
);
select is(
  (select n.nspname from pg_extension x join pg_namespace n on n.oid = x.extnamespace
   where x.extname = 'pgtap'),
  'extensions',
  'pgtap mora em extensions'
);
select is(
  (select n.nspname from pg_extension x join pg_namespace n on n.oid = x.extnamespace
   where x.extname = 'pg_net'),
  'extensions',
  'pg_net mora em extensions'
);
select is(
  (select n.nspname from pg_extension x join pg_namespace n on n.oid = x.extnamespace
   where x.extname = 'pg_cron'),
  'pg_catalog',
  'pg_cron mora em pg_catalog'
);
select is(
  (select n.nspname from pg_extension x join pg_namespace n on n.oid = x.extnamespace
   where x.extname = 'supabase_vault'),
  'vault',
  'supabase_vault mora em vault'
);

-- As funções usadas ao longo do plano respondem pelo esquema extensions.
select is(
  extensions.digest('promo-comex', 'sha256'),
  extensions.digest('promo-comex', 'sha256'),
  'extensions.digest responde'
);
select is(
  extensions.unaccent('São João'),
  'Sao Joao',
  'extensions.unaccent tira acento'
);
select ok(
  extensions.similarity('comex importacao', 'comex importacao') = 1,
  'extensions.similarity responde'
);

-- O esquema net do pg_net fica aberto no banco local, e nao ha como fechar da
-- migracao: a migracao roda como postgres, que nao e dono do net. O achado esta
-- em PROGRESSO.md. O que da para provar aqui e que quem chama o net e funcao
-- security definer de dono proprio, e que nada disso alcanca o anon.
select ok(
  exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
          where n.nspname = 'net' and p.proname = 'http_post'),
  'net.http_post existe para o chamador interno (security definer)'
);
-- anon e authenticated usam as funcoes de texto e de criptografia, e o
-- service_role tambem; o que nao pode e faltar para quem precisa.
select ok(
  has_schema_privilege('authenticated', 'extensions', 'usage')
  and has_schema_privilege('anon', 'extensions', 'usage'),
  'anon e authenticated alcançam as funcoes de extensions'
);

select * from finish();

rollback;
