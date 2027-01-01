begin;

-- ------------------------------------------------------------------
-- Reversao da E147 (pagamento_exterior).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.pagamento_exterior') is null then
    raise exception 'E147: a tabela pagamento_exterior nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'pagamento_exterior'
     and c.conrelid <> 'public.pagamento_exterior'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E147: % chave(s) estrangeira(s) externa(s) dependem de pagamento_exterior; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_pagamento_exterior_updated_at on public.pagamento_exterior;
  drop trigger if exists a_fill_tenant_id on public.pagamento_exterior;

  drop table public.pagamento_exterior;

  if to_regclass('public.pagamento_exterior') is not null then
    v_falhas := v_falhas || array['a tabela pagamento_exterior sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.pedido_exterior') is null then
    v_falhas := v_falhas || array['pedido_exterior sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E147 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
