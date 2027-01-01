begin;

-- ------------------------------------------------------------------
-- Reversao da E168 (gerar_codigo e gatilhos de codigo).
-- ------------------------------------------------------------------
do $rb$
declare
  r record;
  v_n integer;
begin
  if to_regprocedure('public.gerar_codigo(text)') is null
     and to_regclass('public.sequencia_codigo') is null then
    raise exception 'E168: gerar_codigo e sequencia_codigo nao existem; nada a reverter.';
  end if;

  for r in
    select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
      join pg_attribute a on a.attrelid = c.oid
     where n.nspname = 'public' and c.relkind = 'r'
       and a.attname = 'codigo' and a.attnum > 0 and not a.attisdropped
       and c.relname <> 'sequencia_codigo'
  loop
    execute format('drop trigger if exists trg_%s_codigo on public.%I', r.relname, r.relname);
  end loop;

  drop function if exists public.comex_preencher_codigo();
  drop function if exists public.gerar_codigo(text);
  drop table if exists public.sequencia_codigo;

  select count(*) into v_n from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname in ('gerar_codigo', 'comex_preencher_codigo');
  if v_n > 0 or to_regclass('public.sequencia_codigo') is not null then
    raise exception 'E168 rollback: objeto sobreviveu';
  end if;
  -- as tabelas de negocio continuam existindo
  if to_regclass('public.processo_importacao') is null then
    raise exception 'E168 rollback: tabela de negocio sumiu';
  end if;
end;
$rb$;

commit;
