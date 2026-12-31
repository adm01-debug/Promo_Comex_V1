begin;

-- ------------------------------------------------------------------
-- Reversao da E033 (configuracao_sistema e excecao_exportacao).
-- Desfaz tudo o que a migration 20261230090000_configuracao_e_excecao.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.configuracao_sistema') is null
     and to_regclass('public.excecao_exportacao') is null then
    raise exception 'E033: as tabelas da E033 nao existem; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname in ('configuracao_sistema', 'excecao_exportacao')
     and r.relname not in ('configuracao_sistema', 'excecao_exportacao');

  if v_dep > 0 then
    raise exception 'E033: % chave(s) estrangeira(s) externa(s) dependem das tabelas da E033; reverta-as antes.', v_dep;
  end if;

  -- O que a E033 apenas usa nao pode sair na reversao.
  -- As tabelas primeiro: os gatilhos delas dependem das funcoes abaixo.
  drop table if exists public.excecao_exportacao;
  drop table if exists public.configuracao_sistema;
  drop function if exists public.usuario_pode_exportar(text);
  drop function if exists public.configuracao_do_sistema(text, jsonb);
  drop function if exists public.configuracao_sistema_conferir_papel();
  drop function if exists public.configuracao_sistema_conferir_valor();

  if to_regclass('public.configuracao_sistema') is not null then
    v_falhas := v_falhas || array['a tabela configuracao_sistema sobreviveu'];
  end if;
  if to_regclass('public.excecao_exportacao') is not null then
    v_falhas := v_falhas || array['a tabela excecao_exportacao sobreviveu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo (E032) sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
