begin;

-- ------------------------------------------------------------------
-- Reversao da E160 (conhecimento_artigo).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.conhecimento_artigo') is null then
    raise exception 'E160: a tabela conhecimento_artigo nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'conhecimento_artigo'
     and c.conrelid <> 'public.conhecimento_artigo'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E160: % chave(s) estrangeira(s) externa(s) dependem de conhecimento_artigo; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.conhecimento_artigo;
  drop trigger if exists trg_conhecimento_artigo_updated_at on public.conhecimento_artigo;
  drop trigger if exists trg_conhecimento_artigo_busca on public.conhecimento_artigo;
  drop trigger if exists trg_conhecimento_artigo_codigo on public.conhecimento_artigo;
  drop trigger if exists trg_conhecimento_artigo_atividade on public.conhecimento_artigo;

drop trigger if exists trg_conhecimento_artigo_busca on public.conhecimento_artigo;
drop function if exists public.comex_conhecimento_artigo_busca();

  drop table public.conhecimento_artigo;

  if to_regclass('public.conhecimento_artigo') is not null then
    v_falhas := v_falhas || array['a tabela conhecimento_artigo sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E160 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
