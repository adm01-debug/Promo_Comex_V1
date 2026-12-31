-- --------------------------------------------------------------------------
-- REVERSAO de E069 - Conformidade de produto e catalogo PU
-- Desfaz: supabase/migrations/20261230095700_produto_conformidade_catalogo.sql
--         e supabase/migrations/20261230095900_produto_catalogo_pu.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.produto_conformidade cascade;

drop table if exists public.produto_catalogo_pu cascade;

drop domain if exists public.situacao_catalogo_pu cascade;
drop domain if exists public.status_conformidade cascade;
drop domain if exists public.tipo_exigencia cascade;

do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['produto_conformidade', 'produto_catalogo_pu'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  foreach t in array array['tipo_exigencia', 'status_conformidade', 'situacao_catalogo_pu'] loop
    if exists (select 1 from pg_type ty join pg_namespace n on n.oid = ty.typnamespace
                where n.nspname = 'public' and ty.typname = t) then
      v_sobra := v_sobra || array['dominio ' || t];
    end if;
  end loop;
  if cardinality(v_sobra) > 0 then
    raise exception 'E069 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
