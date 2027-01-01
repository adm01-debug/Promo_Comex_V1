begin;

-- ------------------------------------------------------------------
-- Reversao da E166a (marca de etapa aplicada).
-- Derruba as duas funcoes, a tabela de marca criada pela migration e
-- as linhas de marca legadas que existem em `comentario` (E036).
-- ------------------------------------------------------------------
do $rb$
declare
  v_n integer;
begin
  if to_regprocedure('public.comex_marcar_etapa(text, text)') is null
     and to_regprocedure('public.comex_fase_aplicada(text, text)') is null
     and to_regclass('public.marca_etapa_migration') is null then
    raise exception 'E166a: funcoes e tabela de marca nao existem; nada a reverter.';
  end if;
  if to_regclass('public.comentario') is not null then
    delete from public.comentario where entidade_tipo = 'etapa_migration';
  end if;
  drop function if exists public.comex_marcar_etapa(text, text);
  drop function if exists public.comex_fase_aplicada(text, text);
  drop table if exists public.marca_etapa_migration;
  select count(*) into v_n from pg_proc p join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname in ('comex_fase_aplicada', 'comex_marcar_etapa');
  if v_n > 0 then
    raise exception 'E166a rollback: % funcao(oes) sobreviveu(ram)', v_n;
  end if;
  if to_regclass('public.marca_etapa_migration') is not null then
    raise exception 'E166a rollback: tabela marca_etapa_migration sobreviveu';
  end if;
end;
$rb$;

commit;
