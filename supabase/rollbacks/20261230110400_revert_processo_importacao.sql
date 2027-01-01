begin;

-- ------------------------------------------------------------------
-- Reversao da E112 (processo_importacao).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.processo_importacao') is null then
    raise exception 'E112: a tabela processo_importacao nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'processo_importacao'
     and c.conrelid <> 'public.processo_importacao'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E112: % chave(s) estrangeira(s) externa(s) dependem de processo_importacao; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_processo_importacao_updated_at on public.processo_importacao;
  drop trigger if exists a_fill_tenant_id on public.processo_importacao;

  drop table public.processo_importacao;

  if to_regclass('public.processo_importacao') is not null then
    v_falhas := v_falhas || array['a tabela processo_importacao sobreviveu'];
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
  if to_regclass('public.empresa') is null then
    v_falhas := v_falhas || array['empresa sumiu'];
  end if;
  if to_regclass('public.pais') is null then
    v_falhas := v_falhas || array['pais sumiu'];
  end if;
  if to_regclass('public.incoterm') is null then
    v_falhas := v_falhas || array['incoterm sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if to_regclass('public.kanban_etapa') is null then
    v_falhas := v_falhas || array['kanban_etapa sumiu'];
  end if;
  if to_regclass('public.marco_tipo') is null then
    v_falhas := v_falhas || array['marco_tipo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E112 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
