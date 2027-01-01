begin;

-- ------------------------------------------------------------------
-- Reversao da E135 (indice_frete).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.indice_frete') is null then
    raise exception 'E135: a tabela indice_frete nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'indice_frete'
     and c.conrelid <> 'public.indice_frete'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E135: % chave(s) estrangeira(s) externa(s) dependem de indice_frete; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_indice_frete_updated_at on public.indice_frete;
  drop trigger if exists a_fill_tenant_id on public.indice_frete;

  drop table public.indice_frete;

  if to_regclass('public.indice_frete') is not null then
    v_falhas := v_falhas || array['a tabela indice_frete sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E135 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
