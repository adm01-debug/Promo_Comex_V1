begin;

-- ------------------------------------------------------------------
-- Reversao da E035 (anexo).
-- Desfaz tudo o que a migration 20261229210000_anexo.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.anexo') is null then
    raise exception 'E035: a tabela anexo nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'anexo'
     and c.conrelid <> 'public.anexo'::regclass;

  if v_dep > 0 then
    raise exception 'E035: % chave(s) estrangeira(s) externa(s) dependem de anexo; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_anexo_protecao on public.anexo;
  drop trigger if exists trg_anexo_updated_at on public.anexo;
  drop trigger if exists trg_anexo_versao on public.anexo;
  drop trigger if exists a_fill_tenant_id on public.anexo;

  drop table public.anexo;
  drop function if exists public.anexo_proteger();
  drop function if exists public.anexo_definir_versao();

  if to_regclass('public.anexo') is not null then
    v_falhas := v_falhas || array['a tabela anexo sobreviveu'];
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname in ('anexo_proteger', 'anexo_definir_versao')) then
    v_falhas := v_falhas || array['uma funcao de gatilho de anexo sobreviveu'];
  end if;
  -- O que a E035 apenas usa nao pode sair na reversao.
  if to_regclass('public.link_publico') is null then
    v_falhas := v_falhas || array['link_publico (E034) sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fill_tenant_id_from_profile') then
    v_falhas := v_falhas || array['fill_tenant_id_from_profile sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E035 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
