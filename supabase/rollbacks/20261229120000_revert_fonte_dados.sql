-- Reversão da E091 — remove o catálogo de fontes.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and k.confrelid = 'public.fonte_dados'::regclass;

  if v_dep is not null then
    raise exception 'fonte_dados ainda é referenciada por: %', v_dep;
  end if;

  if exists (select 1 from pg_proc
              where pronamespace = 'public'::regnamespace
                and prosrc like '%fonte_dados%') then
    raise exception 'há função em public que ainda cita fonte_dados';
  end if;
end
$guarda$;

drop trigger if exists trg_fonte_dados_updated_at on public.fonte_dados;
drop table if exists public.fonte_dados;

-- Os domínios nasceram nesta migration; saem junto (só saem quando ninguém mais usa).
drop type if exists public.tipo_fonte;
drop type if exists public.categoria_fonte;
drop type if exists public.status_execucao;

do $conferencia$
begin
  if to_regclass('public.fonte_dados') is not null then
    raise exception 'fonte_dados não foi removida';
  end if;

  if not exists (select 1 from pg_proc where proname = 'comex_marcar_atualizacao') then
    raise exception 'a função comex_marcar_atualizacao sumiu junto';
  end if;

  if to_regtype('public.tipo_fonte') is not null
     or to_regtype('public.categoria_fonte') is not null
     or to_regtype('public.status_execucao') is not null then
    raise exception 'Reversao incompleta: sobrou dominio de fonte de dados';
  end if;
end
$conferencia$;

commit;