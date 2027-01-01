begin;

-- ------------------------------------------------------------------
-- Reversao da E162 (dica_contextual).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.dica_contextual') is null then
    raise exception 'E162: a tabela dica_contextual nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'dica_contextual'
     and c.conrelid <> 'public.dica_contextual'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E162: % chave(s) estrangeira(s) externa(s) dependem de dica_contextual; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.dica_contextual;
  drop trigger if exists trg_dica_contextual_updated_at on public.dica_contextual;
  drop trigger if exists trg_dica_contextual_busca on public.dica_contextual;
  drop trigger if exists trg_dica_contextual_codigo on public.dica_contextual;
  drop trigger if exists trg_dica_contextual_atividade on public.dica_contextual;

  drop table public.dica_contextual;

  if to_regclass('public.dica_contextual') is not null then
    v_falhas := v_falhas || array['a tabela dica_contextual sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.conhecimento_artigo') is null then
    v_falhas := v_falhas || array['conhecimento_artigo sumiu'];
  end if;
  if to_regclass('public.glossario_termo') is null then
    v_falhas := v_falhas || array['glossario_termo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E162 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
