begin;

-- ------------------------------------------------------------------
-- Reversao da E152 (custo_lancamento).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.custo_lancamento') is null then
    raise exception 'E152: a tabela custo_lancamento nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'custo_lancamento'
     and c.conrelid <> 'public.custo_lancamento'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E152: % chave(s) estrangeira(s) externa(s) dependem de custo_lancamento; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_custo_lancamento_updated_at on public.custo_lancamento;
  drop trigger if exists a_fill_tenant_id on public.custo_lancamento;

  drop table public.custo_lancamento;

  if to_regclass('public.custo_lancamento') is not null then
    v_falhas := v_falhas || array['a tabela custo_lancamento sobreviveu'];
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
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E152 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
