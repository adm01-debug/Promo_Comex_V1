-- Reverte E085 (amostra). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.amostra cascade;

drop domain if exists public.tipo_amostra cascade;
drop domain if exists public.status_amostra cascade;
drop domain if exists public.resultado_avaliacao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.amostra') is not null then v_sobra := v_sobra || array['tabela amostra']; end if;
  if to_regtype('public.tipo_amostra') is not null then v_sobra := v_sobra || array['domain tipo_amostra']; end if;
  if to_regtype('public.status_amostra') is not null then v_sobra := v_sobra || array['domain status_amostra']; end if;
  if to_regtype('public.resultado_avaliacao') is not null then v_sobra := v_sobra || array['domain resultado_avaliacao']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E085: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
