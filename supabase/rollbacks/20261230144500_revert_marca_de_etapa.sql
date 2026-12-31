begin;

-- ------------------------------------------------------------------
-- Reversao da E166a (marca de etapa aplicada).
-- Derruba as duas funcoes e as linhas de marca que elas gravaram.
-- ------------------------------------------------------------------
do $rb$
declare
  v_n integer;
begin
  if to_regprocedure('public.comex_marcar_etapa(text, text)') is null
     and to_regprocedure('public.comex_fase_aplicada(text, text)') is null then
    raise exception 'E166a: as funcoes de marca nao existem; nada a reverter.';
  end if;
  delete from public.comentario where entidade_tipo = 'etapa_migration';
  drop function if exists public.comex_marcar_etapa(text, text);
  drop function if exists public.comex_fase_aplicada(text, text);
  select count(*) into v_n from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname in ('comex_fase_aplicada', 'comex_marcar_etapa');
  if v_n > 0 then
    raise exception 'E166a rollback: % funcao(oes) sobreviveu(ram)', v_n;
  end if;
end;
$rb$;

commit;
