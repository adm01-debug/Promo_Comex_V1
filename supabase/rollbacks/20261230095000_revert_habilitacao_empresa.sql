-- --------------------------------------------------------------------------
-- REVERSAO de E062 - Habilitacao da empresa por tipo
-- Desfaz: supabase/migrations/20261230095000_habilitacao_empresa.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.empresa_habilitacao cascade;

drop domain if exists public.tipo_habilitacao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['empresa_habilitacao'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if exists (select 1 from pg_type ty join pg_namespace n on n.oid = ty.typnamespace
              where n.nspname = 'public' and ty.typname = 'tipo_habilitacao') then
    v_sobra := v_sobra || array['dominio tipo_habilitacao'];
  end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E062 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
