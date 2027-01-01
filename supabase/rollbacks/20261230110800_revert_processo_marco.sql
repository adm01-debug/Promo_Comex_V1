begin;

-- ------------------------------------------------------------------
-- Reversao da E116 (processo_marco).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.processo_marco') is null then
    raise exception 'E116: a tabela processo_marco nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'processo_marco'
     and c.conrelid <> 'public.processo_marco'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E116: % chave(s) estrangeira(s) externa(s) dependem de processo_marco; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_processo_marco_updated_at on public.processo_marco;
  drop trigger if exists a_fill_tenant_id on public.processo_marco;

  drop table public.processo_marco;

  if to_regclass('public.processo_marco') is not null then
    v_falhas := v_falhas || array['a tabela processo_marco sobreviveu'];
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
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.marco_tipo') is null then
    v_falhas := v_falhas || array['marco_tipo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E116 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
