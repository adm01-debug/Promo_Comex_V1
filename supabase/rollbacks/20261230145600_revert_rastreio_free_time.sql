-- Reversao da E178.
begin;


drop function if exists public.registrar_evento_rastreio(uuid, text, timestamptz, jsonb);
drop function if exists public.calcular_free_time(uuid);
do $rb$ begin
  if to_regprocedure('public.registrar_evento_rastreio(uuid,text,timestamptz,jsonb)') is not null
     or to_regprocedure('public.calcular_free_time(uuid)') is not null then
    raise exception 'E178 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.rastreio_evento') is null then
    raise exception 'E178 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
