-- ------------------------------------------------------------------
-- Reversao da E034 (link_publico).
-- Desfaz tudo o que a migration 20261229200000_link_publico.sql criou.
-- ------------------------------------------------------------------
begin;

do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.link_publico') is null then
    raise exception 'E034: a tabela link_publico nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'link_publico'
     and c.conrelid <> 'public.link_publico'::regclass;

  if v_dep > 0 then
    raise exception 'E034: % chave(s) estrangeira(s) externa(s) dependem de link_publico; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_link_publico_revogacao on public.link_publico;
  drop trigger if exists trg_link_publico_updated_at on public.link_publico;
  drop trigger if exists a_fill_tenant_id on public.link_publico;

  drop table public.link_publico;
  drop function if exists public.link_publico_proteger_revogacao();

  if to_regclass('public.link_publico') is not null then
    v_falhas := v_falhas || array['a tabela link_publico sobreviveu'];
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'link_publico_proteger_revogacao') then
    v_falhas := v_falhas || array['a funcao link_publico_proteger_revogacao sobreviveu'];
  end if;
  -- Funcoes compartilhadas que a E034 apenas usa nao podem sair na reversao.
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fill_tenant_id_from_profile') then
    v_falhas := v_falhas || array['fill_tenant_id_from_profile sumiu'];
  end if;
  if to_regclass('public.relacao_comercial') is null then
    v_falhas := v_falhas || array['relacao_comercial (E101) sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E034 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
