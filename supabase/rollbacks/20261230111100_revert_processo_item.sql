begin;

-- ------------------------------------------------------------------
-- Reversao da E119 (processo_item).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.processo_item') is null then
    raise exception 'E119: a tabela processo_item nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'processo_item'
     and c.conrelid <> 'public.processo_item'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E119: % chave(s) estrangeira(s) externa(s) dependem de processo_item; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_processo_item_updated_at on public.processo_item;
  drop trigger if exists a_fill_tenant_id on public.processo_item;

  drop table public.processo_item;

  if to_regclass('public.processo_item') is not null then
    v_falhas := v_falhas || array['a tabela processo_item sobreviveu'];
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
  if to_regclass('public.pedido_item') is null then
    v_falhas := v_falhas || array['pedido_item sumiu'];
  end if;
  if to_regclass('public.ncm') is null then
    v_falhas := v_falhas || array['ncm sumiu'];
  end if;
  if to_regclass('public.produto') is null then
    v_falhas := v_falhas || array['produto sumiu'];
  end if;
  if to_regclass('public.unidade_medida') is null then
    v_falhas := v_falhas || array['unidade_medida sumiu'];
  end if;
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior sumiu'];
  end if;
  if to_regclass('public.pais') is null then
    v_falhas := v_falhas || array['pais sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E119 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
