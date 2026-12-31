-- Reverte E080 (lista_sourcing). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.lista_sourcing_item cascade;
drop table if exists public.lista_sourcing cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.lista_sourcing_item') is not null then v_sobra := v_sobra || array['tabela lista_sourcing_item']; end if;
  if to_regclass('public.lista_sourcing') is not null then v_sobra := v_sobra || array['tabela lista_sourcing']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E080: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
