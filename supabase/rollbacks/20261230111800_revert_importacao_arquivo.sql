begin;

-- ------------------------------------------------------------------
-- Reversao da E107 (importacao_arquivo).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.importacao_arquivo') is null then
    raise exception 'E107: a tabela importacao_arquivo nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'importacao_arquivo'
     and c.conrelid <> 'public.importacao_arquivo'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E107: % chave(s) estrangeira(s) externa(s) dependem de importacao_arquivo; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_importacao_arquivo_updated_at on public.importacao_arquivo;
  drop trigger if exists a_fill_tenant_id on public.importacao_arquivo;

  drop table public.importacao_arquivo;

  if to_regclass('public.importacao_arquivo') is not null then
    v_falhas := v_falhas || array['a tabela importacao_arquivo sobreviveu'];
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
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;
  if to_regclass('public.layout_importacao') is null then
    v_falhas := v_falhas || array['layout_importacao sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if to_regclass('public.importador_nacional') is null then
    v_falhas := v_falhas || array['importador_nacional sumiu'];
  end if;
  if to_regclass('public.fonte_execucao') is null then
    v_falhas := v_falhas || array['fonte_execucao sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E107 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
