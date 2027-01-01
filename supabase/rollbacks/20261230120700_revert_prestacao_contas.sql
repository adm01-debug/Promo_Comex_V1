begin;

-- ------------------------------------------------------------------
-- Reversao da E143 (prestacao_contas).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.prestacao_contas') is null then
    raise exception 'E143: a tabela prestacao_contas nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'prestacao_contas'
     and c.conrelid <> 'public.prestacao_contas'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E143: % chave(s) estrangeira(s) externa(s) dependem de prestacao_contas; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_prestacao_contas_updated_at on public.prestacao_contas;
  drop trigger if exists a_fill_tenant_id on public.prestacao_contas;

  drop table public.prestacao_contas;

  if to_regclass('public.prestacao_contas') is not null then
    v_falhas := v_falhas || array['a tabela prestacao_contas sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.numerario') is null then
    v_falhas := v_falhas || array['numerario sumiu'];
  end if;
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E143 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
