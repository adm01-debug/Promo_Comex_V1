-- --------------------------------------------------------------------------
-- REVERSAO de E063 - Parceiro de negocio
-- Desfaz: supabase/migrations/20261230095100_parceiro.sql
-- Ordem: dependentes (despesa_parceiro, empresa_habilitacao) antes da mae.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.empresa_habilitacao cascade;

drop table if exists public.parceiro cascade;

drop domain if exists public.tipo_parceiro cascade;

do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['empresa_habilitacao', 'parceiro'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if exists (select 1 from pg_type ty join pg_namespace n on n.oid = ty.typnamespace
              where n.nspname = 'public' and ty.typname = 'tipo_parceiro') then
    v_sobra := v_sobra || array['dominio tipo_parceiro'];
  end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E063 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
