-- Reverte E077 (verificacao_execucao). Ordem inversa: view, funcao, tabela, domain.

begin;

drop function if exists public.verificacao_execucao_pontuar cascade;
drop function if exists public.verificacao_execucao_fixar_versao cascade;

drop table if exists public.verificacao_execucao_item cascade;
drop table if exists public.verificacao_execucao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.verificacao_execucao_item') is not null then v_sobra := v_sobra || array['tabela verificacao_execucao_item']; end if;
  if to_regclass('public.verificacao_execucao') is not null then v_sobra := v_sobra || array['tabela verificacao_execucao']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E077: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
