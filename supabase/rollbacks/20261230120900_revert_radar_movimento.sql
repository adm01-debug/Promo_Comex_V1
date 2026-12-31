begin;

-- ------------------------------------------------------------------
-- Reversao da E145 (radar_movimento).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.radar_movimento') is null then
    raise exception 'E145: a tabela radar_movimento nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'radar_movimento'
     and c.conrelid <> 'public.radar_movimento'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E145: % chave(s) estrangeira(s) externa(s) dependem de radar_movimento; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_radar_movimento_updated_at on public.radar_movimento;
  drop trigger if exists a_fill_tenant_id on public.radar_movimento;

  drop table public.radar_movimento;

  if to_regclass('public.radar_movimento') is not null then
    v_falhas := v_falhas || array['a tabela radar_movimento sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.empresa') is null then
    v_falhas := v_falhas || array['empresa sumiu'];
  end if;
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.declaracao_importacao') is null then
    v_falhas := v_falhas || array['declaracao_importacao sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E145 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
