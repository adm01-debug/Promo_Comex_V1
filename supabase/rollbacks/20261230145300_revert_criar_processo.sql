-- Reversao da E175.
begin;


drop function if exists public.cancelar_processo(uuid, text);
drop function if exists public.duplicar_processo(uuid);
drop function if exists public.criar_processo(jsonb, jsonb);
do $rb$ begin
  if to_regprocedure('public.criar_processo(jsonb,jsonb)') is not null
     or to_regprocedure('public.duplicar_processo(uuid)') is not null
     or to_regprocedure('public.cancelar_processo(uuid,text)') is not null then
    raise exception 'E175 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.processo_importacao') is null then
    raise exception 'E175 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
