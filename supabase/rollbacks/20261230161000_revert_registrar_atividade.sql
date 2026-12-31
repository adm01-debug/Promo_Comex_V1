-- Reversao da E169.
begin;


drop function if exists public.registrar_atividade(text, uuid, text, text, jsonb);
do $rb$ begin
  if to_regprocedure('public.registrar_atividade(text,uuid,text,text,jsonb)') is not null then
    raise exception 'E169 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.atividade') is null then
    raise exception 'E169 rollback: tabela atividade sumiu';
  end if;
end; $rb$;

commit;
