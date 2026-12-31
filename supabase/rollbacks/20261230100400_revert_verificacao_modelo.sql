-- Reverte E076 (verificacao_modelo). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.verificacao_modelo_item cascade;
drop table if exists public.verificacao_modelo cascade;

drop domain if exists public.resposta_checklist cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.verificacao_modelo_item') is not null then v_sobra := v_sobra || array['tabela verificacao_modelo_item']; end if;
  if to_regclass('public.verificacao_modelo') is not null then v_sobra := v_sobra || array['tabela verificacao_modelo']; end if;
  if to_regtype('public.resposta_checklist') is not null then v_sobra := v_sobra || array['domain resposta_checklist']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E076: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
