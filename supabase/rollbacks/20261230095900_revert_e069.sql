-- --------------------------------------------------------------------------
-- REVERSAO de E069 - Produto: conformidade e catalogo do fabricante
-- Desfaz: supabase/migrations/20261230095900_produto_catalogo_pu.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.produto_conformidade cascade;
drop table if exists public.produto_catalogo_pu cascade;

drop domain if exists public.tipo_exigencia cascade;
drop domain if exists public.status_conformidade cascade;
drop domain if exists public.situacao_catalogo_pu cascade;

do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['produto_catalogo_pu', 'produto_conformidade'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if cardinality(v_sobra) > 0 then
    raise exception 'E069 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
