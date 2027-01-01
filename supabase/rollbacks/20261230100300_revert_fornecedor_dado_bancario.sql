-- Reverte E075 (fornecedor_dado_bancario). Ordem inversa: view, funcao, tabela, domain.

begin;

drop function if exists public.fornecedor_dado_bancario_ler(uuid) cascade;
drop function if exists public.propor_dado_bancario(uuid, uuid, text, text, text, uuid, text, uuid, text, text, boolean) cascade;
drop function if exists public.verificar_dado_bancario(uuid, text, uuid) cascade;
drop function if exists public.fornecedor_dado_bancario_proteger() cascade;
drop function if exists public.fornecedor_dado_bancario_antes_inserir() cascade;

drop table if exists public.fornecedor_dado_bancario cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.fornecedor_dado_bancario') is not null then v_sobra := v_sobra || array['tabela fornecedor_dado_bancario']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E075: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
