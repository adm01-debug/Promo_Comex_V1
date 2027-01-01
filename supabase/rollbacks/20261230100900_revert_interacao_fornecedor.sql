-- Reverte E081 (interacao_fornecedor). Ordem inversa: view, funcao, tabela, domain.

begin;

drop view if exists public.vw_minhas_pendencias cascade;

drop table if exists public.interacao_fornecedor cascade;

drop domain if exists public.canal_contato cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.interacao_fornecedor') is not null then v_sobra := v_sobra || array['tabela interacao_fornecedor']; end if;
  if to_regtype('public.canal_contato') is not null then v_sobra := v_sobra || array['domain canal_contato']; end if;
  if to_regclass('public.vw_minhas_pendencias') is not null then v_sobra := v_sobra || array['view vw_minhas_pendencias']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E081: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
