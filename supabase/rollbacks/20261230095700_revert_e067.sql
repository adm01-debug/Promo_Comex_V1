-- --------------------------------------------------------------------------
-- REVERSAO de E067 - Contrato com a trading
-- Desfaz: supabase/migrations/20261230095700_trading_contrato.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

drop table if exists public.trading_contrato cascade;



do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['trading_contrato'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if cardinality(v_sobra) > 0 then
    raise exception 'E067 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
