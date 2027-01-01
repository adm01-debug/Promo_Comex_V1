begin;

-- ------------------------------------------------------------------
-- Reversao da E105 (monitoramento e monitoramento_achado).
-- Desfaz tudo o que a migration 20261229220100_monitoramento.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.monitoramento') is null
     and to_regclass('public.monitoramento_achado') is null then
    raise exception 'E105: monitoramento e monitoramento_achado nao existem; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname in ('monitoramento', 'monitoramento_achado')
     and c.conrelid not in ('public.monitoramento'::regclass, 'public.monitoramento_achado'::regclass);

  if v_dep > 0 then
    raise exception 'E105: % chave(s) estrangeira(s) externa(s) dependem de monitoramento; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_monitoramento_achado_updated_at on public.monitoramento_achado;
  drop trigger if exists a_fill_tenant_id on public.monitoramento_achado;

  drop table if exists public.monitoramento_achado;

  drop trigger if exists trg_monitoramento_updated_at on public.monitoramento;
  drop trigger if exists a_fill_tenant_id on public.monitoramento;

  drop table if exists public.monitoramento;

  if to_regclass('public.monitoramento') is not null
     or to_regclass('public.monitoramento_achado') is not null then
    v_falhas := v_falhas || array['uma das tabelas de monitoramento sobreviveu'];
  end if;
  -- O que a E105 apenas usa nao pode sair na reversao.
  if to_regclass('public.importador_nacional') is null then
    v_falhas := v_falhas || array['importador_nacional (E095) sumiu'];
  end if;
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior (E071) sumiu'];
  end if;
  -- preco_referencia_ncm (E104) nasce DEPOIS desta fase: numa volta completa
  -- ja saiu, e isso nao e falha. A conferencia so vale se a tabela existir
  -- ainda -- aí ela nao pode ter caido junto.
  if to_regclass('public.monitoramento') is null
     and to_regclass('public.preco_referencia_ncm') is not null then
    v_falhas := v_falhas || array['preco_referencia_ncm (E104) sofreu efeito colateral'];
  end if;
  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E105 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
