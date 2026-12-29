-- Reversão da E094 — remove o consumo por consulta.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and k.confrelid = 'public.fonte_consumo'::regclass;

  if v_dep is not null then
    raise exception 'fonte_consumo ainda é referenciada por: %', v_dep;
  end if;
end
$guarda$;

drop table if exists public.fonte_consumo;

do $conferencia$
begin
  if to_regclass('public.fonte_consumo') is not null then
    raise exception 'fonte_consumo não foi removida';
  end if;

  if to_regclass('public.fonte_dados') is null or to_regclass('public.fonte_execucao') is null then
    raise exception 'as tabelas das E091/E092 sumiram junto, e não deviam';
  end if;
end
$conferencia$;

commit;