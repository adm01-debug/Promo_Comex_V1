-- Reverte E084 (cotacao_fornecedor). Ordem inversa: view, funcao, tabela, domain.

begin;

-- A FK de rfq para cotacao_fornecedor sai antes da tabela.
alter table public.rfq drop constraint if exists fk_rfq_cotacao_vencedora;

drop table if exists public.cotacao_fornecedor_item cascade;
drop table if exists public.cotacao_fornecedor cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.cotacao_fornecedor_item') is not null then v_sobra := v_sobra || array['tabela cotacao_fornecedor_item']; end if;
  if to_regclass('public.cotacao_fornecedor') is not null then v_sobra := v_sobra || array['tabela cotacao_fornecedor']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E084: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
