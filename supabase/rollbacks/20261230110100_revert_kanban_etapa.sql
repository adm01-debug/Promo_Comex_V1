begin;

-- ------------------------------------------------------------------
-- Reversao da E109 (kanban_etapa).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.kanban_etapa') is null then
    raise exception 'E109: a tabela kanban_etapa nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'kanban_etapa'
     and c.conrelid <> 'public.kanban_etapa'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E109: % chave(s) estrangeira(s) externa(s) dependem de kanban_etapa; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_kanban_etapa_updated_at on public.kanban_etapa;
  drop trigger if exists a_fill_tenant_id on public.kanban_etapa;

  drop table public.kanban_etapa;

  if to_regclass('public.kanban_etapa') is not null then
    v_falhas := v_falhas || array['a tabela kanban_etapa sobreviveu'];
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
  if cardinality(v_falhas) > 0 then
    raise exception 'E109 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
