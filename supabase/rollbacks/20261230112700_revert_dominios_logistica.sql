-- Reversao dos dominios de logistica (F08, E127a).
do $rb$
declare
  v_dom text;
begin
  foreach v_dom in array array['tipo_cobranca_sobreestadia','status_recebimento','status_transporte','cobertura_seguro','tipo_frete_pagamento','status_conteiner','evento_rastreio','status_embarque','tipo_conhecimento'] loop
    begin
      execute format('drop domain if exists public.%I cascade', v_dom);
    exception when dependent_objects_still_exist then
      raise exception 'F08 dominios: a tabela que usa o dominio % ainda existe; reverta-a antes.', v_dom;
    end;
  end loop;

  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname = 'tipo_conhecimento') then
    raise exception 'F08 dominios: sobrou dominio';
  end if;
  if to_regclass('public.tenants') is null then
    raise exception 'F08 dominios: tenants sumiu';
  end if;
end;
$rb$;
