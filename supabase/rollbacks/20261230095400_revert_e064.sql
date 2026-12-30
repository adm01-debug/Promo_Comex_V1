-- --------------------------------------------------------------------------
-- REVERSAO de E064 - Contato do parceiro
-- Desfaz: supabase/migrations/20261230095400_parceiro_contato.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.parceiro_contato cascade;



do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['parceiro_contato'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if cardinality(v_sobra) > 0 then
    raise exception 'E064 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
