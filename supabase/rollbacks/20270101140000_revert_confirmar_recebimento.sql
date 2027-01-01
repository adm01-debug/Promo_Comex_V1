-- Reversao da E179 (parte 2): volta confirmar_recebimento para a versao da E179 original.
begin;

drop function if exists public.confirmar_recebimento(uuid, jsonb, text);

do $rb$ begin
  if to_regprocedure('public.confirmar_recebimento(uuid,jsonb,text)') is not null then
    raise exception 'E179 rollback: funcao de tres argumentos sobreviveu';
  end if;
  if to_regclass('public.recebimento') is null or to_regclass('public.reclamacao_fornecedor') is null then
    raise exception 'E179 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;