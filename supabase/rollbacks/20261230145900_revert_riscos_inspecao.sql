-- Reversao da E181.
begin;


drop function if exists public.decidir_inspecao(uuid, text, boolean, text);
drop function if exists public.sugerir_riscos_processo(uuid);
do $rb$ begin
  if to_regprocedure('public.sugerir_riscos_processo(uuid)') is not null
     or to_regprocedure('public.decidir_inspecao(uuid,text,boolean,text)') is not null then
    raise exception 'E181 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.inspecao') is null or to_regclass('public.processo_risco') is null then
    raise exception 'E181 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
