-- Reversao da E174.
begin;


drop function if exists public.rotina_fechar_dia();
drop function if exists public.retomar_processo(uuid);
drop function if exists public.pausar_processo(uuid, text);
drop function if exists public.calcular_saude_processo(uuid);
do $rb$ begin
  if to_regprocedure('public.calcular_saude_processo(uuid)') is not null
     or to_regprocedure('public.pausar_processo(uuid,text)') is not null
     or to_regprocedure('public.retomar_processo(uuid)') is not null
     or to_regprocedure('public.rotina_fechar_dia()') is not null then
    raise exception 'E174 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.processo_importacao') is null then
    raise exception 'E174 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
