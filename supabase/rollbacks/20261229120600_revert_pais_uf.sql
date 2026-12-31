-- Reversão da E041 — remove as tabelas de referência pais e uf.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and k.confrelid in ('public.pais'::regclass, 'public.uf'::regclass);

  if v_dep is not null then
    raise exception 'pais ou uf ainda são referenciadas por: %', v_dep;
  end if;
end
$guarda$;

-- As tabelas que apontam para elas nascem em migracao posterior; a volta
-- por fase as remove antes (as proprias reversoes sao guardadas).
do $dependentes$
begin
  if to_regclass('public.monitoramento_achado') is not null then
    drop trigger if exists zz_monitoramento_achado_empresa on public.monitoramento_achado;
    drop trigger if exists zz_monitoramento_empresa on public.monitoramento;
    drop table public.monitoramento_achado;
    drop table public.monitoramento;
  end if;
end
$dependentes$;

drop trigger if exists trg_pais_updated_at on public.pais;
drop trigger if exists trg_uf_updated_at on public.uf;
drop table if exists public.pais;
drop table if exists public.uf;

do $conferencia$
begin
  if to_regclass('public.pais') is not null or to_regclass('public.uf') is not null then
    raise exception 'pais ou uf não foram removidas';
  end if;

  if not exists (select 1 from pg_proc where proname = 'comex_marcar_atualizacao') then
    raise exception 'a função comex_marcar_atualizacao sumiu junto';
  end if;
end
$conferencia$;

commit;
