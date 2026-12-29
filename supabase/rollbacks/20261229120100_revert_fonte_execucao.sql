-- Reversão da E092 — remove o histórico de execuções das fontes.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and k.confrelid = 'public.fonte_execucao'::regclass;

  if v_dep is not null then
    raise exception 'fonte_execucao ainda é referenciada por: %', v_dep;
  end if;

  if exists (select 1 from pg_proc
              where pronamespace = 'public'::regnamespace
                and prosrc like '%fonte_execucao%') then
    raise exception 'há função em public que ainda cita fonte_execucao';
  end if;
end
$guarda$;

drop trigger if exists trg_fonte_execucao_espelhar on public.fonte_execucao;
drop trigger if exists a_fill_tenant_id on public.fonte_execucao;
drop trigger if exists trg_fonte_execucao_updated_at on public.fonte_execucao;
drop table if exists public.fonte_execucao;
drop function if exists public.fonte_execucao_espelhar_na_fonte();

do $conferencia$
begin
  if to_regclass('public.fonte_execucao') is not null then
    raise exception 'fonte_execucao não foi removida';
  end if;

  if exists (select 1 from pg_proc where proname = 'fonte_execucao_espelhar_na_fonte') then
    raise exception 'a função do gatilho continuou no banco';
  end if;

  if to_regclass('public.fonte_dados') is null then
    raise exception 'fonte_dados sumiu junto, e não devia';
  end if;
end
$conferencia$;

commit;