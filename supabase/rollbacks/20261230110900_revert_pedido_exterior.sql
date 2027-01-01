begin;

-- ------------------------------------------------------------------
-- Reversao da E117 (pedido_exterior).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.pedido_exterior') is null then
    raise exception 'E117: a tabela pedido_exterior nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'pedido_exterior'
     and c.conrelid <> 'public.pedido_exterior'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E117: % chave(s) estrangeira(s) externa(s) dependem de pedido_exterior; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_pedido_exterior_updated_at on public.pedido_exterior;
  drop trigger if exists a_fill_tenant_id on public.pedido_exterior;

  drop table public.pedido_exterior;

  if to_regclass('public.pedido_exterior') is not null then
    v_falhas := v_falhas || array['a tabela pedido_exterior sobreviveu'];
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
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior sumiu'];
  end if;
  if to_regclass('public.cotacao_fornecedor') is null then
    v_falhas := v_falhas || array['cotacao_fornecedor sumiu'];
  end if;
  if to_regclass('public.contrato_fornecedor') is null then
    v_falhas := v_falhas || array['contrato_fornecedor sumiu'];
  end if;
  if to_regclass('public.amostra') is null then
    v_falhas := v_falhas || array['amostra sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if to_regclass('public.incoterm') is null then
    v_falhas := v_falhas || array['incoterm sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E117 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
