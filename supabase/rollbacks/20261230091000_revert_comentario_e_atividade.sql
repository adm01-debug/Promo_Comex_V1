-- ------------------------------------------------------------------
-- Reversao da E036 (comentario e atividade).
-- Desfaz tudo o que a migration 20261230091000_comentario_e_atividade.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.comentario') is null and to_regclass('public.atividade') is null then
    raise exception 'E036: as tabelas da E036 nao existem; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname in ('comentario', 'atividade')
     and r.relname not in ('comentario', 'atividade');

  if v_dep > 0 then
    raise exception 'E036: % chave(s) estrangeira(s) externa(s) dependem das tabelas da E036; reverta-as antes.', v_dep;
  end if;

  drop function if exists public.registrar_atividade(text, uuid, tipo_atividade, text, jsonb, uuid, origem_atividade, text);
  drop table if exists public.atividade;
  drop table if exists public.comentario;
  drop type if exists public.origem_atividade;
  drop type if exists public.tipo_atividade;

  if to_regclass('public.atividade') is not null then
    v_falhas := v_falhas || array['a tabela atividade sobreviveu'];
  end if;
  if to_regclass('public.comentario') is not null then
    v_falhas := v_falhas || array['a tabela comentario sobreviveu'];
  end if;
  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname in ('tipo_atividade', 'origem_atividade')) then
    v_falhas := v_falhas || array['os dominios tipo_atividade/origem_atividade sobreviveram'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E036 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;