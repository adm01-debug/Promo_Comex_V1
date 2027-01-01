-- Reverte E088 (contrato_fornecedor). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.contrato_fornecedor cascade;

drop domain if exists public.tipo_contrato_fornecedor cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.contrato_fornecedor') is not null then v_sobra := v_sobra || array['tabela contrato_fornecedor']; end if;
  if to_regtype('public.tipo_contrato_fornecedor') is not null then v_sobra := v_sobra || array['domain tipo_contrato_fornecedor']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E088: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
