begin;

-- ------------------------------------------------------------------
-- Reversao da E114 (processo_etapa_historico).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.processo_etapa_historico') is null then
    raise exception 'E114: a tabela processo_etapa_historico nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'processo_etapa_historico'
     and c.conrelid <> 'public.processo_etapa_historico'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E114: % chave(s) estrangeira(s) externa(s) dependem de processo_etapa_historico; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_processo_etapa_historico_updated_at on public.processo_etapa_historico;
  drop trigger if exists a_fill_tenant_id on public.processo_etapa_historico;

  drop table public.processo_etapa_historico;

  if to_regclass('public.processo_etapa_historico') is not null then
    v_falhas := v_falhas || array['a tabela processo_etapa_historico sobreviveu'];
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
  if to_regclass('public.kanban_etapa') is null then
    v_falhas := v_falhas || array['kanban_etapa sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E114 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
