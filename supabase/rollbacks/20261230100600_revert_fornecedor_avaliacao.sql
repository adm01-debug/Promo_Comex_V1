-- Reverte E078 (fornecedor_avaliacao). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.fornecedor_avaliacao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.fornecedor_avaliacao') is not null then v_sobra := v_sobra || array['tabela fornecedor_avaliacao']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E078: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
