-- Reversao da E176.
begin;


drop function if exists public.criar_processo_de_simulacao(uuid);
drop function if exists public.criar_processo_de_cotacao(uuid);
do $rb$ begin
  if to_regprocedure('public.criar_processo_de_cotacao(uuid)') is not null
     or to_regprocedure('public.criar_processo_de_simulacao(uuid)') is not null then
    raise exception 'E176 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.rfq') is null or to_regclass('public.simulacao_custo') is null then
    raise exception 'E176 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
