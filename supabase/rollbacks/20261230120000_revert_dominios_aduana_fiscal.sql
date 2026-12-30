-- Reversao dos dominios de aduana e fiscal (F09, E137a).
do $rb$
declare
  v_dom text;
begin
  foreach v_dom in array array['status_despesa','status_numerario','tipo_nota_fiscal','status_exigencia','status_declaracao','canal_parametrizacao','tipo_declaracao','status_licenca','tipo_licenca'] loop
    begin
      execute format('drop domain if exists public.%I cascade', v_dom);
    exception when dependent_objects_still_exist then
      raise exception 'F09 dominios: a tabela que usa o dominio % ainda existe; reverta-a antes.', v_dom;
    end;
  end loop;

  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname = 'tipo_licenca') then
    raise exception 'F09 dominios: sobrou dominio';
  end if;
  if to_regclass('public.tenants') is null then
    raise exception 'F09 dominios: tenants sumiu';
  end if;
end;
$rb$;
