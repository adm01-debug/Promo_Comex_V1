-- ------------------------------------------------------------------
-- Reversao da E033b (configuracao editavel e exportacao).
-- Desfaz o que a migration 20261231100100_configuracao_editavel_e_exportar.sql criou.
-- As tabelas configuracao_sistema e excecao_exportacao sao da E033; aqui saem as
-- funcoes e o gatilho que esta migration acrescentou.
--
-- A ordem inversa do ledger reverte a E033 (20261231100000) ANTES desta (E033b).
-- Quando as tabelas da E033 ja sairam, o gatilho morre com a tabela e o que
-- resta e apagar as funcoes desta etapa; sem isso a reversao falha na ordem
-- numerica invertida.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_tabela boolean := to_regclass('public.configuracao_sistema') is not null;
  v_excecao boolean := to_regclass('public.excecao_exportacao') is not null;
begin
  if to_regprocedure('public.usuario_pode_exportar(text)') is null
     and to_regprocedure('public.configuracao_permite_edicao(text)') is null
     and to_regprocedure('public.configuracao_proteger()') is null then
    raise exception 'E033b: as funcoes da E033b nao existem; nada a reverter.';
  end if;

  if v_tabela then
    drop trigger if exists trg_configuracao_proteger on public.configuracao_sistema;
  end if;
  drop function if exists public.configuracao_proteger() cascade;
  drop function if exists public.usuario_pode_exportar(text) cascade;
  drop function if exists public.configuracao_permite_edicao(text) cascade;

  if to_regprocedure('public.configuracao_proteger()') is not null then
    v_falhas := v_falhas || array['a funcao configuracao_proteger sobreviveu'];
  end if;
  if to_regprocedure('public.usuario_pode_exportar(text)') is not null then
    v_falhas := v_falhas || array['a funcao usuario_pode_exportar sobreviveu'];
  end if;
  if to_regprocedure('public.configuracao_permite_edicao(text)') is not null then
    v_falhas := v_falhas || array['a funcao configuracao_permite_edicao sobreviveu'];
  end if;
  if v_tabela and exists (select 1 from pg_trigger tg join pg_class c on c.oid = tg.tgrelid
                           where c.relname = 'configuracao_sistema' and tg.tgname = 'trg_configuracao_proteger') then
    v_falhas := v_falhas || array['o gatilho trg_configuracao_proteger sobreviveu'];
  end if;
  if not v_tabela and not v_excecao then
    raise notice 'E033b reversao: tabelas da E033 ja revertidas; funcoes da E033b removidas.';
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033b reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;