begin;

-- ------------------------------------------------------------------
-- Reversao da E141 (nota_fiscal).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.nota_fiscal') is null then
    raise exception 'E141: a tabela nota_fiscal nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'nota_fiscal'
     and c.conrelid <> 'public.nota_fiscal'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E141: % chave(s) estrangeira(s) externa(s) dependem de nota_fiscal; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_nota_fiscal_updated_at on public.nota_fiscal;
  drop trigger if exists a_fill_tenant_id on public.nota_fiscal;

  drop table public.nota_fiscal;

  if to_regclass('public.nota_fiscal') is not null then
    v_falhas := v_falhas || array['a tabela nota_fiscal sobreviveu'];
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
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E141 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
