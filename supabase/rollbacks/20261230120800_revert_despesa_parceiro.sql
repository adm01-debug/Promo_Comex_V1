begin;

-- ------------------------------------------------------------------
-- Reversao da E144 (despesa_parceiro).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.despesa_parceiro') is null then
    raise exception 'E144: a tabela despesa_parceiro nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'despesa_parceiro'
     and c.conrelid <> 'public.despesa_parceiro'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E144: % chave(s) estrangeira(s) externa(s) dependem de despesa_parceiro; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_despesa_parceiro_updated_at on public.despesa_parceiro;
  drop trigger if exists a_fill_tenant_id on public.despesa_parceiro;

  drop table public.despesa_parceiro;

  if to_regclass('public.despesa_parceiro') is not null then
    v_falhas := v_falhas || array['a tabela despesa_parceiro sobreviveu'];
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
  if to_regclass('public.parceiro') is null then
    v_falhas := v_falhas || array['parceiro sumiu'];
  end if;
  if to_regclass('public.prestacao_contas') is null then
    v_falhas := v_falhas || array['prestacao_contas sumiu'];
  end if;
  if to_regclass('public.custo_categoria') is null then
    v_falhas := v_falhas || array['custo_categoria sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E144 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
