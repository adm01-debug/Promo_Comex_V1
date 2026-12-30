-- Reversao da E183.
begin;


drop function if exists public.aprovar_despesa_parceiro(uuid, boolean, numeric, text);
drop function if exists public.aprovar_numerario(uuid, boolean, numeric, text);
drop function if exists public.desfazer_vinculo_cambio(uuid, text);
drop function if exists public.vincular_cambio_pagamento(uuid, uuid, numeric);
do $rb$ begin
  if to_regprocedure('public.vincular_cambio_pagamento(uuid,uuid,numeric)') is not null
     or to_regprocedure('public.desfazer_vinculo_cambio(uuid,text)') is not null
     or to_regprocedure('public.aprovar_numerario(uuid,boolean,numeric,text)') is not null
     or to_regprocedure('public.aprovar_despesa_parceiro(uuid,boolean,numeric,text)') is not null then
    raise exception 'E183 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.contrato_cambio_vinculo') is null or to_regclass('public.numerario') is null
     or to_regclass('public.despesa_parceiro') is null then
    raise exception 'E183 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
