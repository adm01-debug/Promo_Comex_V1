begin;

-- ------------------------------------------------------------------
-- Reversao da E151 (exposicao_cambial).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.exposicao_cambial') is null then
    raise exception 'E151: a tabela exposicao_cambial nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'exposicao_cambial'
     and c.conrelid <> 'public.exposicao_cambial'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E151: % chave(s) estrangeira(s) externa(s) dependem de exposicao_cambial; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_exposicao_cambial_updated_at on public.exposicao_cambial;
  drop trigger if exists a_fill_tenant_id on public.exposicao_cambial;

  drop table public.exposicao_cambial;

  if to_regclass('public.exposicao_cambial') is not null then
    v_falhas := v_falhas || array['a tabela exposicao_cambial sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.empresa') is null then
    v_falhas := v_falhas || array['empresa sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E151 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
