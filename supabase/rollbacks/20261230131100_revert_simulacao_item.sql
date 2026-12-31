begin;

-- ------------------------------------------------------------------
-- Reversao da E157 (simulacao_item).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.simulacao_item') is null then
    raise exception 'E157: a tabela simulacao_item nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'simulacao_item'
     and c.conrelid <> 'public.simulacao_item'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E157: % chave(s) estrangeira(s) externa(s) dependem de simulacao_item; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_simulacao_item_updated_at on public.simulacao_item;
  drop trigger if exists a_fill_tenant_id on public.simulacao_item;

  drop table public.simulacao_item;

  if to_regclass('public.simulacao_item') is not null then
    v_falhas := v_falhas || array['a tabela simulacao_item sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.simulacao_custo') is null then
    v_falhas := v_falhas || array['simulacao_custo sumiu'];
  end if;
  if to_regclass('public.ncm') is null then
    v_falhas := v_falhas || array['ncm sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E157 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
