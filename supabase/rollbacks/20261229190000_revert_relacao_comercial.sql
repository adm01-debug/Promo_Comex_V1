begin;

-- ------------------------------------------------------------------
-- Reversao da E101 (relacao_comercial).
-- Desfaz tudo o que a migration 20261229190000_relacao_comercial.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.relacao_comercial') is null then
    raise exception 'E101: a tabela relacao_comercial nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'relacao_comercial'
     and c.conrelid <> 'public.relacao_comercial'::regclass;

  if v_dep > 0 then
    raise exception 'E101: % chave(s) estrangeira(s) externa(s) dependem de relacao_comercial; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_relacao_comercial_updated_at on public.relacao_comercial;
  drop trigger if exists a_fill_tenant_id on public.relacao_comercial;

  drop table public.relacao_comercial;

  if to_regclass('public.relacao_comercial') is not null then
    v_falhas := v_falhas || array['a tabela relacao_comercial sobreviveu'];
  end if;
  -- Funcoes e tabelas que a E101 apenas usa nao podem sair na reversao.
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fill_tenant_id_from_profile') then
    v_falhas := v_falhas || array['fill_tenant_id_from_profile sumiu'];
  end if;
  if to_regclass('public.importador_nacional') is null then
    v_falhas := v_falhas || array['importador_nacional sumiu'];
  end if;
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior sumiu'];
  end if;
  if to_regclass('public.embarque_registro') is null then
    v_falhas := v_falhas || array['embarque_registro (E099) sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E101 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
