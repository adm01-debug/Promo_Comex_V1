begin;

-- ------------------------------------------------------------------
-- Reversao da E103 (homologacao_anatel).
-- Desfaz tudo o que a migration 20261229230000_homologacao_anatel.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.homologacao_anatel') is null then
    raise exception 'E103: a tabela homologacao_anatel nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'homologacao_anatel'
     and c.conrelid <> 'public.homologacao_anatel'::regclass;

  if v_dep > 0 then
    raise exception 'E103: % chave(s) estrangeira(s) externa(s) dependem de homologacao_anatel; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_homologacao_anatel_updated_at on public.homologacao_anatel;
  drop trigger if exists a_fill_tenant_id on public.homologacao_anatel;

  drop table public.homologacao_anatel;

  if to_regclass('public.homologacao_anatel') is not null then
    v_falhas := v_falhas || array['a tabela homologacao_anatel sobreviveu'];
  end if;
  -- O que a E103 apenas usa nao pode sair na reversao.
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior (E071) sumiu'];
  end if;
  if to_regclass('public.importador_nacional') is null then
    v_falhas := v_falhas || array['importador_nacional (E095) sumiu'];
  end if;
  if to_regclass('public.fornecedor_classe_evidencia') is null then
    v_falhas := v_falhas || array['fornecedor_classe_evidencia (E102) sumiu'];
  end if;
  if to_regprocedure('public.comex_papel_em(public.app_role[])') is null then
    v_falhas := v_falhas || array['comex_papel_em sumiu'];
  end if;
  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E103 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
