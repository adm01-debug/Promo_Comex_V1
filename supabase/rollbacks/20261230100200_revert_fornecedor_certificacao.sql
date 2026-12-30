-- Reverte E074 (fornecedor_certificacao). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.fornecedor_certificacao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.fornecedor_certificacao') is not null then v_sobra := v_sobra || array['tabela fornecedor_certificacao']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E074: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
