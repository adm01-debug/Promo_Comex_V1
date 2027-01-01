-- Reverte E087 (inspecao_item). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.inspecao_item cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.inspecao_item') is not null then v_sobra := v_sobra || array['tabela inspecao_item']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E087: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
