begin;

-- ------------------------------------------------------------------
-- Reversao da E107b (importacao_arquivo_erro).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.importacao_arquivo_erro') is null then
    raise exception 'E107b: a tabela importacao_arquivo_erro nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'importacao_arquivo_erro'
     and c.conrelid <> 'public.importacao_arquivo_erro'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E107b: % chave(s) estrangeira(s) externa(s) dependem de importacao_arquivo_erro; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_importacao_arquivo_erro_updated_at on public.importacao_arquivo_erro;
  drop trigger if exists a_fill_tenant_id on public.importacao_arquivo_erro;

  drop table public.importacao_arquivo_erro;

  if to_regclass('public.importacao_arquivo_erro') is not null then
    v_falhas := v_falhas || array['a tabela importacao_arquivo_erro sobreviveu'];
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
  if to_regclass('public.importacao_arquivo') is null then
    v_falhas := v_falhas || array['importacao_arquivo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E107b rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
