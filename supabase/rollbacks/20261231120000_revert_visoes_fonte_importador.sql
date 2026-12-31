-- ------------------------------------------------------------------
-- Reversao da E040 (visoes de fonte e importador).
-- Desfaz as seis visoes que a migration 20261231120000_visoes_fonte_importador.sql criou.
-- As tabelas que elas leem sao de etapas anteriores e nao saem na reversao.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_visoes text[] := array[
    'vw_fonte_saude', 'vw_importador_resumo', 'vw_importador_fornecedores',
    'vw_matriz_importador_fornecedor', 'vw_fornecedor_resumo', 'vw_preco_ncm_comparado'];
  v_visao text;
  v_dep integer;
begin
  select count(*) into v_dep
    from pg_depend d
    join pg_rewrite w on w.oid = d.objid
    join pg_class v on v.oid = w.ev_class
    join pg_namespace nv on nv.oid = v.relnamespace
   where nv.nspname = 'public'
     and v.relname = any (v_visoes)
     and d.refobjid in (select r.oid from pg_rewrite r
                         join pg_class c on c.oid = r.ev_class
                        where c.relname = any (v_visoes) and c.oid <> v.oid);

  foreach v_visao in array v_visoes loop
    execute format('drop view if exists public.%I', v_visao);
  end loop;

  foreach v_visao in array v_visoes loop
    if to_regclass('public.' || v_visao) is not null then
      v_falhas := v_falhas || array['a visao ' || v_visao || ' sobreviveu'];
    end if;
  end loop;
  -- O que a E040 apenas usa nao pode sair na reversao.
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados (E025) sumiu'];
  end if;
  if to_regclass('public.importador_nacional') is null then
    v_falhas := v_falhas || array['importador_nacional (E030) sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E040 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;
