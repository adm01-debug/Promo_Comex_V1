begin;

-- ------------------------------------------------------------------
-- Reversao da E139b (declaracao_item).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.declaracao_item') is null then
    raise exception 'E139b: a tabela declaracao_item nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'declaracao_item'
     and c.conrelid <> 'public.declaracao_item'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E139b: % chave(s) estrangeira(s) externa(s) dependem de declaracao_item; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_declaracao_item_updated_at on public.declaracao_item;
  drop trigger if exists a_fill_tenant_id on public.declaracao_item;

  drop table public.declaracao_item;

  if to_regclass('public.declaracao_item') is not null then
    v_falhas := v_falhas || array['a tabela declaracao_item sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.declaracao_adicao') is null then
    v_falhas := v_falhas || array['declaracao_adicao sumiu'];
  end if;
  if to_regclass('public.processo_item') is null then
    v_falhas := v_falhas || array['processo_item sumiu'];
  end if;
  if to_regclass('public.unidade_medida') is null then
    v_falhas := v_falhas || array['unidade_medida sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E139b rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
