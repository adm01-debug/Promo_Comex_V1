begin;

-- ------------------------------------------------------------------
-- Reversao da E164 (alerta).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.alerta') is null then
    raise exception 'E164: a tabela alerta nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'alerta'
     and c.conrelid <> 'public.alerta'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E164: % chave(s) estrangeira(s) externa(s) dependem de alerta; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.alerta;
  drop trigger if exists trg_alerta_updated_at on public.alerta;
  drop trigger if exists trg_alerta_busca on public.alerta;
  drop trigger if exists trg_alerta_codigo on public.alerta;
  drop trigger if exists trg_alerta_atividade on public.alerta;

  drop table public.alerta;

  if to_regclass('public.alerta') is not null then
    v_falhas := v_falhas || array['a tabela alerta sobreviveu'];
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
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.ocorrencia') is null then
    v_falhas := v_falhas || array['ocorrencia sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E164 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
