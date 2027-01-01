begin;

-- Reversao dos dominios de logistica (F08, E127a).
do $rb$
declare
  v_dom text;
  v_uso text;
begin
  -- um dominio em uso nao pode sair com cascade: o cascade derruba a COLUNA da tabela
  -- que ainda existe. Por isso a reversao recusa e manda reverter a tabela antes.
  select string_agg(distinct c.relname || '.' || a.attname, ', ')
    into v_uso
    from pg_attribute a
    join pg_class c on c.oid = a.attrelid
    join pg_namespace n on n.oid = c.relnamespace
    join pg_type t on t.oid = a.atttypid
    join pg_type bt on bt.oid = t.typbasetype
    join pg_namespace bn on bn.oid = bt.typnamespace
   where n.nspname = 'public' and c.relkind = 'r' and a.attnum > 0 and not a.attisdropped
     and t.typtype = 'd' and t.typnamespace = bn.oid
     and bt.typname = any (array['tipo_cobranca_sobreestadia','status_recebimento','status_transporte','cobertura_seguro','tipo_frete_pagamento','status_conteiner','evento_rastreio','status_embarque','tipo_conhecimento']);
  if v_uso is not null then
    raise exception 'F08 dominios: ainda em uso em %; reverta essas tabelas antes.', v_uso;
  end if;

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

commit;
