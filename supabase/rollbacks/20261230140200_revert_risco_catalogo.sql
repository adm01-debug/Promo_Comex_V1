begin;

-- ------------------------------------------------------------------
-- Reversao da E159 (risco_catalogo).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.risco_catalogo') is null then
    raise exception 'E159: a tabela risco_catalogo nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'risco_catalogo'
     and c.conrelid <> 'public.risco_catalogo'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E159: % chave(s) estrangeira(s) externa(s) dependem de risco_catalogo; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.risco_catalogo;
  drop trigger if exists trg_risco_catalogo_updated_at on public.risco_catalogo;
  drop trigger if exists trg_risco_catalogo_busca on public.risco_catalogo;
  drop trigger if exists trg_risco_catalogo_codigo on public.risco_catalogo;
  drop trigger if exists trg_risco_catalogo_atividade on public.risco_catalogo;

  drop table public.risco_catalogo;

  if to_regclass('public.risco_catalogo') is not null then
    v_falhas := v_falhas || array['a tabela risco_catalogo sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.regra_alerta') is null then
    v_falhas := v_falhas || array['regra_alerta sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E159 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
