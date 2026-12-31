begin;

-- ------------------------------------------------------------------
-- Reversao da E130 (sobreestadia).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.sobreestadia') is null then
    raise exception 'E130: a tabela sobreestadia nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'sobreestadia'
     and c.conrelid <> 'public.sobreestadia'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E130: % chave(s) estrangeira(s) externa(s) dependem de sobreestadia; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_sobreestadia_updated_at on public.sobreestadia;
  drop trigger if exists a_fill_tenant_id on public.sobreestadia;

  drop table public.sobreestadia;

  if to_regclass('public.sobreestadia') is not null then
    v_falhas := v_falhas || array['a tabela sobreestadia sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.embarque') is null then
    v_falhas := v_falhas || array['embarque sumiu'];
  end if;
  if to_regclass('public.conteiner') is null then
    v_falhas := v_falhas || array['conteiner sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E130 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
