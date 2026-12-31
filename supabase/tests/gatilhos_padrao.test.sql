-- E017 — Gatilho padrão de atualização e autoria.
begin;

create extension if not exists pgtap with schema extensions;

select plan(20);

select has_function('public'::name, 'comex_marcar_atualizacao'::name, 'a funcao de gatilho existe');
select is(
  (select p.prorettype::regtype::text from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao'),
  'trigger',
  'a funcao devolve trigger'
);
select is(
  (select p.prosecdef from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao'),
  true,
  'a funcao e security definer'
);
select ok(
  (select 'search_path=public, pg_temp' = any (p.proconfig) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao'),
  'a funcao tem search_path fixo'
);
select is(has_function_privilege('anon', 'public.comex_marcar_atualizacao()', 'execute'), false, 'anon nao executa');
select is(has_function_privilege('authenticated', 'public.comex_marcar_atualizacao()', 'execute'), false, 'authenticated nao executa');
select is(has_function_privilege('service_role', 'public.comex_marcar_atualizacao()', 'execute'), true, 'service_role executa');

-- Tabela descartável dentro da transação, com o desenho que toda tabela
-- [PADRAO] terá. Some no rollback no fim do arquivo.
create table public.teste_gatilho (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid,
  codigo text not null,
  valor numeric,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid
);

create trigger trg_teste_gatilho_updated_at
  before update on public.teste_gatilho
  for each row execute function public.comex_marcar_atualizacao();

-- a tabela de ensaio nasce sem politica e sem grant: o papel authenticated
-- nao enxerga nem altera sem esta concessao, e as assercoes seguintes nao rodam
grant select, insert, update, delete on public.teste_gatilho to authenticated;
alter table public.teste_gatilho enable row level security;
create policy teste_gatilho_ensaio on public.teste_gatilho
  for all to authenticated using (true) with check (true);

select is(
  (select count(*)::int from pg_trigger
   where tgrelid = 'public.teste_gatilho'::regclass and tgname = 'trg_teste_gatilho_updated_at'),
  1,
  'o gatilho foi instalado na tabela'
);

-- Caso feliz: um dono e um autor bem definidos, sem depender de auth.
insert into public.teste_gatilho (id, codigo, valor, created_at, updated_at, created_by, updated_by)
values (
  '00000000-0000-0000-0000-000000000001',
  'T-1',
  10,
  '2026-01-01 00:00:00+00',
  '2026-01-01 00:00:00+00',
  '00000000-0000-0000-0000-0000000000aa',
  null
);

select testes.entrar_como('00000000-0000-0000-0000-0000000000bb');

update public.teste_gatilho
   set valor = 20,
       created_at = '1999-01-01 00:00:00+00',
       created_by = '00000000-0000-0000-0000-0000000000cc'
 where id = '00000000-0000-0000-0000-000000000001';

select testes.sair();

select ok(
  (select updated_at > '2026-01-01 00:00:00+00'::timestamptz from public.teste_gatilho
   where id = '00000000-0000-0000-0000-000000000001'),
  'updated_at muda no update'
);
select is(
  (select updated_by from public.teste_gatilho where id = '00000000-0000-0000-0000-000000000001'),
  '00000000-0000-0000-0000-0000000000bb'::uuid,
  'updated_by recebe o usuario da sessao'
);
select is(
  (select created_at from public.teste_gatilho where id = '00000000-0000-0000-0000-000000000001'),
  '2026-01-01 00:00:00+00'::timestamptz,
  'created_at nao muda, mesmo enviado no update'
);
select is(
  (select created_by from public.teste_gatilho where id = '00000000-0000-0000-0000-000000000001'),
  '00000000-0000-0000-0000-0000000000aa'::uuid,
  'created_by nao muda, mesmo enviado no update'
);
select is(
  (select valor from public.teste_gatilho where id = '00000000-0000-0000-0000-000000000001'),
  20::numeric,
  'o valor enviado pelo cliente e gravado'
);

-- Sem sessao: updated_at muda e updated_by fica como estava, sem erro.
update public.teste_gatilho set valor = 30
 where id = '00000000-0000-0000-0000-000000000001';

select is(
  (select updated_by from public.teste_gatilho where id = '00000000-0000-0000-0000-000000000001'),
  '00000000-0000-0000-0000-0000000000bb'::uuid,
  'sem sessao, updated_by fica como estava'
);

-- Recusa 1: linha que nao existe nao e atualizada.
select is(
  (select count(*)::int from public.teste_gatilho) ,
  1,
  'so existe a linha inserida'
);

delete from public.teste_gatilho where id = '00000000-0000-0000-0000-000000000001';

update public.teste_gatilho set valor = 99 where id = '00000000-0000-0000-0000-000000000001';

select is(
  (select count(*)::int from public.teste_gatilho),
  0,
  'update em linha apagada nao recria nada'
);

-- Recusa 2: o gatilho nao cria updated_by sozinho numa insercao.
insert into public.teste_gatilho (id, codigo, valor, created_by)
values ('00000000-0000-0000-0000-000000000002', 'T-2', 5, null);

select is(
  (select updated_by from public.teste_gatilho where id = '00000000-0000-0000-0000-000000000002'),
  null::uuid,
  'insercao deixa updated_by nulo'
);
select is(
  (select count(*)::int from pg_trigger
   where tgrelid = 'public.teste_gatilho'::regclass and tgname = 'trg_teste_gatilho_updated_at' and tgisinternal),
  0,
  'o gatilho e do usuario, nao interno'
);
select is(
  (select tgfoid::regproc::text from pg_trigger
   where tgrelid = 'public.teste_gatilho'::regclass and tgname = 'trg_teste_gatilho_updated_at'),
  'comex_marcar_atualizacao',
  'o gatilho aponta para a funcao certa'
);
select is(
  (select tgtype from pg_trigger
   where tgrelid = 'public.teste_gatilho'::regclass and tgname = 'trg_teste_gatilho_updated_at'),
  19::smallint,
  'o gatilho e before update for each row'
);

select * from finish();

rollback;
