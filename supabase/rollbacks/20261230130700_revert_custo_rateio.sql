begin;

-- ------------------------------------------------------------------
-- Reversao da E153 (custo_rateio).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.custo_rateio') is null then
    raise exception 'E153: a tabela custo_rateio nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'custo_rateio'
     and c.conrelid <> 'public.custo_rateio'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E153: % chave(s) estrangeira(s) externa(s) dependem de custo_rateio; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_custo_rateio_updated_at on public.custo_rateio;
  drop trigger if exists a_fill_tenant_id on public.custo_rateio;

  drop table public.custo_rateio;

  if to_regclass('public.custo_rateio') is not null then
    v_falhas := v_falhas || array['a tabela custo_rateio sobreviveu'];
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
  if to_regclass('public.processo_item') is null then
    v_falhas := v_falhas || array['processo_item sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E153 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
