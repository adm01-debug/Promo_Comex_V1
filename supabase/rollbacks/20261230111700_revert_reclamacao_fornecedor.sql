begin;

-- ------------------------------------------------------------------
-- Reversao da E125 (reclamacao_fornecedor).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.reclamacao_fornecedor') is null then
    raise exception 'E125: a tabela reclamacao_fornecedor nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'reclamacao_fornecedor'
     and c.conrelid <> 'public.reclamacao_fornecedor'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E125: % chave(s) estrangeira(s) externa(s) dependem de reclamacao_fornecedor; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_reclamacao_fornecedor_updated_at on public.reclamacao_fornecedor;
  drop trigger if exists a_fill_tenant_id on public.reclamacao_fornecedor;

  drop table public.reclamacao_fornecedor;

  if to_regclass('public.reclamacao_fornecedor') is not null then
    v_falhas := v_falhas || array['a tabela reclamacao_fornecedor sobreviveu'];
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
  if to_regclass('public.pedido_exterior') is null then
    v_falhas := v_falhas || array['pedido_exterior sumiu'];
  end if;
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior sumiu'];
  end if;
  if to_regclass('public.ocorrencia') is null then
    v_falhas := v_falhas || array['ocorrencia sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E125 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
