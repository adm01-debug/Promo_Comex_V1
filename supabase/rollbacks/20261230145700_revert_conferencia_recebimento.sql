-- Reversao da E179.
begin;


drop function if exists public.confirmar_recebimento(uuid, jsonb);
drop function if exists public.executar_conferencia_cruzada(uuid, numeric);
do $rb$ begin
  if to_regprocedure('public.confirmar_recebimento(uuid,jsonb)') is not null
     or to_regprocedure('public.executar_conferencia_cruzada(uuid,numeric)') is not null then
    raise exception 'E179 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.recebimento') is null or to_regclass('public.conferencia_cruzada') is null then
    raise exception 'E179 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
