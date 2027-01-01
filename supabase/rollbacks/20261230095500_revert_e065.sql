-- --------------------------------------------------------------------------
-- REVERSAO de E065 - Preco combinado com o parceiro
-- Desfaz: supabase/migrations/20261230095500_parceiro_tabela_preco.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.parceiro_tabela_preco cascade;



do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['parceiro_tabela_preco'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if cardinality(v_sobra) > 0 then
    raise exception 'E065 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
