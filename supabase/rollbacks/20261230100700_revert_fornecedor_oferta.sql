-- Reverte E079 (fornecedor_oferta). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.fornecedor_oferta cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.fornecedor_oferta') is not null then v_sobra := v_sobra || array['tabela fornecedor_oferta']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E079: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
