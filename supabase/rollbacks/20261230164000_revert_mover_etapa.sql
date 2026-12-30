-- Reversao da E172.
begin;


drop function if exists public.avancar_processo_por_evento(uuid, text);
drop function if exists public.mover_processo_etapa(uuid, uuid, uuid, boolean, text, text);
do $rb$ begin
  if to_regprocedure('public.mover_processo_etapa(uuid,uuid,uuid,boolean,text,text)') is not null
     or to_regprocedure('public.avancar_processo_por_evento(uuid,text)') is not null then
    raise exception 'E172 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.processo_etapa_historico') is null then
    raise exception 'E172 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
