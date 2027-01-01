-- ------------------------------------------------------------------
-- Reversao da E106 (layout_importacao).
-- Desfaz tudo o que a migration 20261229220200_layout_importacao.sql criou.
-- ------------------------------------------------------------------
begin;

do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.layout_importacao') is null then
    raise exception 'E106: layout_importacao nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'layout_importacao'
     and c.conrelid <> 'public.layout_importacao'::regclass;

  if v_dep > 0 then
    raise exception 'E106: % chave(s) estrangeira(s) externa(s) dependem de layout_importacao; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_layout_importacao_updated_at on public.layout_importacao;
  drop trigger if exists a_fill_tenant_id on public.layout_importacao;

  drop table if exists public.layout_importacao;

  if to_regclass('public.layout_importacao') is not null then
    v_falhas := v_falhas || array['layout_importacao sobreviveu a reversao'];
  end if;
  -- O que a E106 apenas usa nao pode sair na reversao.
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados (E017) sumiu'];
  end if;
  if to_regclass('public.embarque_registro') is null then
    v_falhas := v_falhas || array['embarque_registro (E091) sumiu'];
  end if;
  if to_regclass('public.monitoramento') is null then
    v_falhas := v_falhas || array['monitoramento (E105) sumiu'];
  end if;
  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E106 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
