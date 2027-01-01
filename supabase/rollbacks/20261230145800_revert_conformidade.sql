-- Reversao da E180.
begin;


drop function if exists public.tamanho_amostra_aql(integer, text);
drop function if exists public.verificar_conformidade_processo(uuid);
drop function if exists public.verificar_conformidade_produto(uuid);
do $rb$ begin
  if to_regprocedure('public.tamanho_amostra_aql(integer,text)') is not null
     or to_regprocedure('public.verificar_conformidade_produto(uuid)') is not null
     or to_regprocedure('public.verificar_conformidade_processo(uuid)') is not null then
    raise exception 'E180 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.produto_conformidade') is null then
    raise exception 'E180 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
