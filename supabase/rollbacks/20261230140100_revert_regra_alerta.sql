begin;

-- ------------------------------------------------------------------
-- Reversao da E163 (regra_alerta).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.regra_alerta') is null then
    raise exception 'E163: a tabela regra_alerta nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'regra_alerta'
     and c.conrelid <> 'public.regra_alerta'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E163: % chave(s) estrangeira(s) externa(s) dependem de regra_alerta; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.regra_alerta;
  drop trigger if exists trg_regra_alerta_updated_at on public.regra_alerta;
  drop trigger if exists trg_regra_alerta_busca on public.regra_alerta;
  drop trigger if exists trg_regra_alerta_codigo on public.regra_alerta;
  drop trigger if exists trg_regra_alerta_atividade on public.regra_alerta;

  drop table public.regra_alerta;

  if to_regclass('public.regra_alerta') is not null then
    v_falhas := v_falhas || array['a tabela regra_alerta sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E163 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
