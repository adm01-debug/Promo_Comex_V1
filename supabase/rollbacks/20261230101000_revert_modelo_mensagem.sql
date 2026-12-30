-- Reverte E082 (modelo_mensagem). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.modelo_mensagem cascade;

drop domain if exists public.finalidade_mensagem cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.modelo_mensagem') is not null then v_sobra := v_sobra || array['tabela modelo_mensagem']; end if;
  if to_regtype('public.finalidade_mensagem') is not null then v_sobra := v_sobra || array['domain finalidade_mensagem']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E082: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
