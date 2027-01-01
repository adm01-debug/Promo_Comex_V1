begin;

-- ------------------------------------------------------------------
-- Reversao da E108 (cobertura_fonte).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.cobertura_fonte') is null then
    raise exception 'E108: a tabela cobertura_fonte nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'cobertura_fonte'
     and c.conrelid <> 'public.cobertura_fonte'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E108: % chave(s) estrangeira(s) externa(s) dependem de cobertura_fonte; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_cobertura_fonte_updated_at on public.cobertura_fonte;
  drop trigger if exists a_fill_tenant_id on public.cobertura_fonte;

  drop table public.cobertura_fonte;

  if to_regclass('public.cobertura_fonte') is not null then
    v_falhas := v_falhas || array['a tabela cobertura_fonte sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fill_tenant_id_from_profile') then
    v_falhas := v_falhas || array['fill_tenant_id_from_profile sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;
  if to_regclass('public.importador_nacional') is null then
    v_falhas := v_falhas || array['importador_nacional sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E108 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
