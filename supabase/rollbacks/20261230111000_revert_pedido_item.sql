begin;

-- ------------------------------------------------------------------
-- Reversao da E118 (pedido_item).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.pedido_item') is null then
    raise exception 'E118: a tabela pedido_item nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'pedido_item'
     and c.conrelid <> 'public.pedido_item'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E118: % chave(s) estrangeira(s) externa(s) dependem de pedido_item; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_pedido_item_updated_at on public.pedido_item;
  drop trigger if exists a_fill_tenant_id on public.pedido_item;

  drop table public.pedido_item;

  if to_regclass('public.pedido_item') is not null then
    v_falhas := v_falhas || array['a tabela pedido_item sobreviveu'];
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
  if to_regclass('public.pedido_exterior') is null then
    v_falhas := v_falhas || array['pedido_exterior sumiu'];
  end if;
  if to_regclass('public.produto') is null then
    v_falhas := v_falhas || array['produto sumiu'];
  end if;
  if to_regclass('public.ncm') is null then
    v_falhas := v_falhas || array['ncm sumiu'];
  end if;
  if to_regclass('public.unidade_medida') is null then
    v_falhas := v_falhas || array['unidade_medida sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E118 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
