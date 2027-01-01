begin;

-- ------------------------------------------------------------------
-- Reversao da E120 (producao_acompanhamento).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.producao_acompanhamento') is null then
    raise exception 'E120: a tabela producao_acompanhamento nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'producao_acompanhamento'
     and c.conrelid <> 'public.producao_acompanhamento'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E120: % chave(s) estrangeira(s) externa(s) dependem de producao_acompanhamento; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_producao_acompanhamento_updated_at on public.producao_acompanhamento;
  drop trigger if exists a_fill_tenant_id on public.producao_acompanhamento;

  drop table public.producao_acompanhamento;

  if to_regclass('public.producao_acompanhamento') is not null then
    v_falhas := v_falhas || array['a tabela producao_acompanhamento sobreviveu'];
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
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.interacao_fornecedor') is null then
    v_falhas := v_falhas || array['interacao_fornecedor sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E120 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
