-- Reverte E086 (inspecao). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.inspecao cascade;

drop domain if exists public.tipo_inspecao cascade;
drop domain if exists public.status_inspecao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.inspecao') is not null then v_sobra := v_sobra || array['tabela inspecao']; end if;
  if to_regtype('public.tipo_inspecao') is not null then v_sobra := v_sobra || array['domain tipo_inspecao']; end if;
  if to_regtype('public.status_inspecao') is not null then v_sobra := v_sobra || array['domain status_inspecao']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E086: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
