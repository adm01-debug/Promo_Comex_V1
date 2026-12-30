-- Reversao da E184.
begin;


drop function if exists public.fechar_processo(uuid);
drop function if exists public.ratear_custos_processo(uuid, text);
do $rb$ begin
  if to_regprocedure('public.fechar_processo(uuid)') is not null
     or to_regprocedure('public.ratear_custos_processo(uuid,text)') is not null then
    raise exception 'E184 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.fechamento_processo') is null or to_regclass('public.custo_rateio') is null then
    raise exception 'E184 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
