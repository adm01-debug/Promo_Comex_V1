-- Reversao idempotente da funcao de parametro fiscal vigente (E054).
begin;

drop function if exists public.parametro_fiscal_vigente(text, date) cascade;

do $rb$
begin
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'parametro_fiscal_vigente') then
    raise exception 'reversao incompleta: parametro_fiscal_vigente continua no banco';
  end if;
end
$rb$;

commit;
