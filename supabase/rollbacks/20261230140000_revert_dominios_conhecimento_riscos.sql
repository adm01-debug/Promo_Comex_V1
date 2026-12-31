begin;

-- Reversao dos dominios de conhecimento, risco e orientacao (F11).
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
     and bt.typname = any (array['categoria_risco','categoria_artigo','categoria_termo','tipo_regra_alerta','status_alerta']);
  if v_uso is not null then
    raise exception 'F11 dominios: ainda em uso em %s; reverta essas tabelas antes.', v_uso;
  end if;

  foreach v_dom in array array['status_alerta','tipo_regra_alerta','categoria_termo','categoria_artigo','categoria_risco'] loop
    begin
      execute format('drop domain if exists public.%I cascade', v_dom);
    exception when dependent_objects_still_exist then
      raise exception 'F11 dominios: a tabela que usa o dominio % ainda existe; reverta-a antes.', v_dom;
    end;
  end loop;

  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname = 'status_alerta') then
    raise exception 'F11 dominios: sobrou dominio';
  end if;
end;
$rb$;

commit;
