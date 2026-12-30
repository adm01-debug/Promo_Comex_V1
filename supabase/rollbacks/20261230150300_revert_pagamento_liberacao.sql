-- Reversao da E182.
begin;


drop trigger if exists trg_fornecedor_dado_bancario_alteracao on public.fornecedor_dado_bancario;
drop function if exists public.registrar_envio_pagamento(uuid, uuid, timestamptz, jsonb);
drop function if exists public.liberar_pagamento(uuid, text);
drop function if exists public.registrar_alteracao_dado_bancario();
do $rb$ begin
  if to_regprocedure('public.liberar_pagamento(uuid,text)') is not null
     or to_regprocedure('public.registrar_envio_pagamento(uuid,uuid,timestamptz,jsonb)') is not null
     or to_regprocedure('public.registrar_alteracao_dado_bancario()') is not null then
    raise exception 'E182 rollback: funcao sobreviveu';
  end if;
  if exists (select 1 from pg_trigger where tgname = 'trg_fornecedor_dado_bancario_alteracao') then
    raise exception 'E182 rollback: gatilho sobreviveu';
  end if;
  if to_regclass('public.fornecedor_dado_bancario') is null then
    raise exception 'E182 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
