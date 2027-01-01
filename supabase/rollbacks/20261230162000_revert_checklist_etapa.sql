-- Reversao da E170.
begin;


drop function if exists public.marcar_checklist_item(uuid, text, text, uuid);
drop function if exists public.instanciar_checklist_etapa(uuid, uuid);
do $rb$ begin
  if to_regprocedure('public.marcar_checklist_item(uuid,text,text,uuid)') is not null
     or to_regprocedure('public.instanciar_checklist_etapa(uuid,uuid)') is not null then
    raise exception 'E170 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.processo_checklist_item') is null then
    raise exception 'E170 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
