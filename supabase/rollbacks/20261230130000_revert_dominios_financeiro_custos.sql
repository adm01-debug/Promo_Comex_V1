begin;

-- Reversao dos dominios de financeiro, cambio, custo e simulacao (F10).
do $rb$
declare
  v_dom text;
  v_uso text;
begin
  -- dominio em uso com cascade derruba a COLUNA da tabela que ainda existe; recusa e manda reverter a tabela antes.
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
     and bt.typname = any (array['base_rateio','tipo_pagamento_exterior','status_pagamento','modalidade_pagamento_cambio','tipo_contrato_cambio','status_contrato_cambio','tipo_lancamento','origem_lancamento','status_simulacao','tipo_cenario']);
  if v_uso is not null then
    raise exception 'F10 dominios: ainda em uso em %; reverta essas tabelas antes.', v_uso;
  end if;

  foreach v_dom in array array['tipo_cenario','status_simulacao','origem_lancamento','tipo_lancamento','status_contrato_cambio','tipo_contrato_cambio','modalidade_pagamento_cambio','status_pagamento','tipo_pagamento_exterior','base_rateio'] loop
    begin
      execute format('drop domain if exists public.%I cascade', v_dom);
    exception when dependent_objects_still_exist then
      raise exception 'F10 dominios: a tabela que usa o dominio % ainda existe; reverta-a antes.', v_dom;
    end;
  end loop;

  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname = 'base_rateio') then
    raise exception 'F10 dominios: sobrou dominio';
  end if;
end;
$rb$;

commit;
