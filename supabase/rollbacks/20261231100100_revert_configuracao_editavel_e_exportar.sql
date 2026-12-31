-- ------------------------------------------------------------------
-- Reversao da E033b (configuracao editavel e exportacao).
-- Desfaz o que a migration 20261231100100_configuracao_editavel_e_exportar.sql criou.
-- As tabelas configuracao_sistema e excecao_exportacao sao da E033 e so saem na
-- reversao dela; aqui saem as funcoes e o gatilho que esta migration acrescentou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
begin
  if to_regprocedure('public.usuario_pode_exportar(text)') is null
     and to_regprocedure('public.configuracao_permite_edicao(text)') is null
     and to_regprocedure('public.configuracao_proteger()') is null then
    raise exception 'E033b: as funcoes da E033b nao existem; nada a reverter.';
  end if;

  drop trigger if exists trg_configuracao_proteger on public.configuracao_sistema;
  drop function if exists public.configuracao_proteger();
  drop function if exists public.usuario_pode_exportar(text);
  drop function if exists public.configuracao_permite_edicao(text);

  if to_regprocedure('public.configuracao_proteger()') is not null then
    v_falhas := v_falhas || array['a funcao configuracao_proteger sobreviveu'];
  end if;
  if to_regprocedure('public.usuario_pode_exportar(text)') is not null then
    v_falhas := v_falhas || array['a funcao usuario_pode_exportar sobreviveu'];
  end if;
  if to_regprocedure('public.configuracao_permite_edicao(text)') is not null then
    v_falhas := v_falhas || array['a funcao configuracao_permite_edicao sobreviveu'];
  end if;
  if not exists (select 1 from pg_trigger tg join pg_class c on c.oid = tg.tgrelid
                  where c.relname = 'configuracao_sistema' and tg.tgname = 'trg_configuracao_proteger') then
    null;
  else
    v_falhas := v_falhas || array['o gatilho trg_configuracao_proteger sobreviveu'];
  end if;
  -- O que a E033b apenas usa nao pode sair na reversao.
  if to_regclass('public.configuracao_sistema') is null then
    v_falhas := v_falhas || array['configuracao_sistema (E033) sumiu'];
  end if;
  if to_regclass('public.excecao_exportacao') is null then
    v_falhas := v_falhas || array['excecao_exportacao (E033) sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033b reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;
