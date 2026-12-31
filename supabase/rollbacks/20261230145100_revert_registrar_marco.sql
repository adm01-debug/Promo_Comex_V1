-- Reversao da E173.
begin;


drop function if exists public.registrar_marco(uuid, text, timestamptz, text);
drop function if exists public.recalcular_previsoes_processo(uuid);
do $rb$ begin
  if to_regprocedure('public.registrar_marco(uuid,text,timestamptz,text)') is not null
     or to_regprocedure('public.recalcular_previsoes_processo(uuid)') is not null then
    raise exception 'E173 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.processo_marco') is null then
    raise exception 'E173 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
