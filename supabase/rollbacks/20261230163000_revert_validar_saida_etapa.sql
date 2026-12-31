-- Reversao da E171.
begin;


drop function if exists public.validar_saida_etapa(uuid);
do $rb$ begin
  if to_regprocedure('public.validar_saida_etapa(uuid)') is not null then
    raise exception 'E171 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.processo_checklist_item') is null then
    raise exception 'E171 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
