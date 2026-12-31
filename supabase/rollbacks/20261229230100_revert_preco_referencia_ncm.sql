begin;

-- ------------------------------------------------------------------
-- Reversao da E104 (preco_referencia_ncm).
-- Desfaz tudo o que a migration 20261229230100_preco_referencia_ncm.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.preco_referencia_ncm') is null then
    raise exception 'E104: a tabela preco_referencia_ncm nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'preco_referencia_ncm'
     and c.conrelid <> 'public.preco_referencia_ncm'::regclass;

  if v_dep > 0 then
    raise exception 'E104: % chave(s) estrangeira(s) externa(s) dependem de preco_referencia_ncm; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_preco_referencia_ncm_updated_at on public.preco_referencia_ncm;
  drop trigger if exists a_fill_tenant_id on public.preco_referencia_ncm;

  drop table public.preco_referencia_ncm;

  if to_regclass('public.preco_referencia_ncm') is not null then
    v_falhas := v_falhas || array['a tabela preco_referencia_ncm sobreviveu'];
  end if;
  -- O que a E104 apenas usa nao pode sair na reversao.
  if to_regclass('public.pais') is null then
    v_falhas := v_falhas || array['pais (E017) sumiu'];
  end if;
  if to_regclass('public.uf') is null then
    v_falhas := v_falhas || array['uf (E018) sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados (E025) sumiu'];
  end if;
  if to_regclass('public.homologacao_anatel') is null then
    v_falhas := v_falhas || array['homologacao_anatel (E103) sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E104 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
