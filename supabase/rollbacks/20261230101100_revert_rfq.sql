-- Reverte E083 (rfq). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.rfq_convite cascade;
drop table if exists public.rfq_item cascade;
drop table if exists public.rfq cascade;

drop domain if exists public.status_rfq cascade;
drop domain if exists public.status_convite cascade;
drop domain if exists public.status_cotacao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.rfq_convite') is not null then v_sobra := v_sobra || array['tabela rfq_convite']; end if;
  if to_regclass('public.rfq_item') is not null then v_sobra := v_sobra || array['tabela rfq_item']; end if;
  if to_regclass('public.rfq') is not null then v_sobra := v_sobra || array['tabela rfq']; end if;
  if to_regtype('public.status_rfq') is not null then v_sobra := v_sobra || array['domain status_rfq']; end if;
  if to_regtype('public.status_convite') is not null then v_sobra := v_sobra || array['domain status_convite']; end if;
  if to_regtype('public.status_cotacao') is not null then v_sobra := v_sobra || array['domain status_cotacao']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E083: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
