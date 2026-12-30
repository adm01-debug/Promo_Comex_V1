-- --------------------------------------------------------------------------
-- REVERSAO de E066 - Nota do parceiro por processo
-- Desfaz: supabase/migrations/20261230095600_parceiro_avaliacao.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.parceiro_avaliacao cascade;



do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['parceiro_avaliacao'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if cardinality(v_sobra) > 0 then
    raise exception 'E066 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
