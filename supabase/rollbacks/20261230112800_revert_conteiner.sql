begin;

-- ------------------------------------------------------------------
-- Reversao da E128 (conteiner).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.conteiner') is null then
    raise exception 'E128: a tabela conteiner nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'conteiner'
     and c.conrelid <> 'public.conteiner'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E128: % chave(s) estrangeira(s) externa(s) dependem de conteiner; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_conteiner_updated_at on public.conteiner;
  drop trigger if exists a_fill_tenant_id on public.conteiner;

  drop table public.conteiner;

  if to_regclass('public.conteiner') is not null then
    v_falhas := v_falhas || array['a tabela conteiner sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.embarque') is null then
    v_falhas := v_falhas || array['embarque sumiu'];
  end if;
  if to_regclass('public.tipo_conteiner') is null then
    v_falhas := v_falhas || array['tipo_conteiner sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E128 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
