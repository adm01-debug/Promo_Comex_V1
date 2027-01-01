-- Reverte E073 (fornecedor_perfil_plataforma). Ordem inversa: view, funcao, tabela, domain.

begin;

drop table if exists public.fornecedor_perfil_plataforma cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if to_regclass('public.fornecedor_perfil_plataforma') is not null then v_sobra := v_sobra || array['tabela fornecedor_perfil_plataforma']; end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E073: reversao incompleta: %', array_to_string(v_sobra, '; ');
  end if;
end;
$rev$;

commit;
