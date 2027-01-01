begin;

-- ------------------------------------------------------------------
-- Reversao da E136 (escala_navio).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.escala_navio') is null then
    raise exception 'E136: a tabela escala_navio nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'escala_navio'
     and c.conrelid <> 'public.escala_navio'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E136: % chave(s) estrangeira(s) externa(s) dependem de escala_navio; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_escala_navio_updated_at on public.escala_navio;
  drop trigger if exists a_fill_tenant_id on public.escala_navio;

  drop table public.escala_navio;

  if to_regclass('public.escala_navio') is not null then
    v_falhas := v_falhas || array['a tabela escala_navio sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.local_logistico') is null then
    v_falhas := v_falhas || array['local_logistico sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E136 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
