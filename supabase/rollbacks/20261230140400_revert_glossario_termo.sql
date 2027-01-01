begin;

-- ------------------------------------------------------------------
-- Reversao da E161 (glossario_termo).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.glossario_termo') is null then
    raise exception 'E161: a tabela glossario_termo nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'glossario_termo'
     and c.conrelid <> 'public.glossario_termo'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E161: % chave(s) estrangeira(s) externa(s) dependem de glossario_termo; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.glossario_termo;
  drop trigger if exists trg_glossario_termo_updated_at on public.glossario_termo;
  drop trigger if exists trg_glossario_termo_busca on public.glossario_termo;
  drop trigger if exists trg_glossario_termo_codigo on public.glossario_termo;
  drop trigger if exists trg_glossario_termo_atividade on public.glossario_termo;

drop trigger if exists trg_glossario_termo_busca on public.glossario_termo;
drop function if exists public.comex_glossario_termo_busca();

  drop table public.glossario_termo;

  if to_regclass('public.glossario_termo') is not null then
    v_falhas := v_falhas || array['a tabela glossario_termo sobreviveu'];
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
  if cardinality(v_falhas) > 0 then
    raise exception 'E161 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
