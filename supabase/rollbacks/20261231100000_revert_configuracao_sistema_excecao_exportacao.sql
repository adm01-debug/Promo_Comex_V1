-- ------------------------------------------------------------------
-- Reversao da E033 (configuracao_sistema e excecao_exportacao).
-- Desfaz tudo o que a migration 20261231100000_configuracao_sistema_excecao_exportacao.sql criou.
-- O que a E033 apenas usa (tenants, funcoes de papel) nao sai na reversao.
-- ------------------------------------------------------------------
do $funcoes$
declare
  r record;
begin
  for r in
    select tg.tgname, c.relname
      from pg_trigger tg
      join pg_class c on c.oid = tg.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
     where n.nspname = 'public'
       and not tg.tgisinternal
       and c.relname in ('configuracao_sistema', 'excecao_exportacao')
  loop
    execute format('drop trigger if exists %I on public.%I', r.tgname, r.relname);
  end loop;
end;
$funcoes$;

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
     and c.conrelid <> r.oid;

  if v_dep > 0 then
    raise exception 'E033: % chave(s) estrangeira(s) externa(s) dependem das tabelas da E033; reverta-as antes.', v_dep;
  end if;

  drop function if exists public.configuracao_sistema_semear(uuid);
  drop function if exists public.configuracao_permite_edicao(text);
  drop function if exists public.usuario_pode_exportar(uuid);
  drop function if exists public.configuracao_sistema_valor(uuid, text);
  drop table if exists public.excecao_exportacao;
  drop table if exists public.configuracao_sistema;

  if to_regclass('public.configuracao_sistema') is not null then
    v_falhas := v_falhas || array['a tabela configuracao_sistema sobreviveu'];
  end if;
  if to_regclass('public.excecao_exportacao') is not null then
    v_falhas := v_falhas || array['a tabela excecao_exportacao sobreviveu'];
  end if;
  if to_regprocedure('public.usuario_pode_exportar(uuid)') is not null then
    v_falhas := v_falhas || array['a funcao usuario_pode_exportar sobreviveu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;
