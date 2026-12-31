-- Reversao da E177.
begin;


drop function if exists public.alocar_item_pedido(uuid, uuid, numeric);
drop function if exists public.gerar_parcelas_pedido(uuid);
drop function if exists public.recalcular_saldo_pedido(uuid);
do $rb$ begin
  if to_regprocedure('public.gerar_parcelas_pedido(uuid)') is not null
     or to_regprocedure('public.recalcular_saldo_pedido(uuid)') is not null
     or to_regprocedure('public.alocar_item_pedido(uuid,uuid,numeric)') is not null then
    raise exception 'E177 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.pedido_exterior') is null then
    raise exception 'E177 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
