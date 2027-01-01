begin;

-- ------------------------------------------------------------------
-- Reversao da E165 (decisao_registro).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.decisao_registro') is null then
    raise exception 'E165: a tabela decisao_registro nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'decisao_registro'
     and c.conrelid <> 'public.decisao_registro'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E165: % chave(s) estrangeira(s) externa(s) dependem de decisao_registro; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.decisao_registro;
  drop trigger if exists trg_decisao_registro_updated_at on public.decisao_registro;
  drop trigger if exists trg_decisao_registro_busca on public.decisao_registro;
  drop trigger if exists trg_decisao_registro_codigo on public.decisao_registro;
  drop trigger if exists trg_decisao_registro_atividade on public.decisao_registro;

  drop table public.decisao_registro;

  if to_regclass('public.decisao_registro') is not null then
    v_falhas := v_falhas || array['a tabela decisao_registro sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E165 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
