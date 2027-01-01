begin;

-- ------------------------------------------------------------------
-- Reversao da E100 (resolucao_entidade_fila).
-- Desfaz tudo o que a migration 20261229180000_resolucao_entidade_fila.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.resolucao_entidade_fila') is null then
    raise exception 'E100: a tabela resolucao_entidade_fila nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'resolucao_entidade_fila'
     and c.conrelid <> 'public.resolucao_entidade_fila'::regclass;

  if v_dep > 0 then
    raise exception 'E100: % chave(s) estrangeira(s) externa(s) dependem de resolucao_entidade_fila; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_resolucao_entidade_fila_normalizar on public.resolucao_entidade_fila;
  drop trigger if exists trg_resolucao_entidade_fila_updated_at on public.resolucao_entidade_fila;
  drop trigger if exists a_fill_tenant_id on public.resolucao_entidade_fila;

  drop table public.resolucao_entidade_fila;

  if to_regclass('public.resolucao_entidade_fila') is not null then
    v_falhas := v_falhas || array['a tabela resolucao_entidade_fila sobreviveu'];
  end if;
  -- Funcoes compartilhadas que a E100 apenas usa nao podem sair na reversao.
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'preencher_nome_normalizado') then
    v_falhas := v_falhas || array['preencher_nome_normalizado sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.embarque_registro') is null then
    v_falhas := v_falhas || array['embarque_registro (E099) sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E100 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
