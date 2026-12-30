-- ------------------------------------------------------------------
-- Reversao dos dominios do processo de importacao (F07).
-- ------------------------------------------------------------------
do $rb$
declare
  v_dom text;
begin
  foreach v_dom in array array['status_importacao_arquivo','origem_marco','status_risco','status_ocorrencia',
      'severidade','tipo_ocorrencia','marco_producao','gatilho_pagamento','status_pedido','papel_no_processo',
      'condicao_item_checklist','status_checklist','tipo_item_checklist','prioridade','saude_processo',
      'status_processo','macrofase','modalidade_importacao','modal'] loop
    begin
      execute format('drop domain if exists public.%I cascade', v_dom);
    exception when dependent_objects_still_exist then
      raise exception 'F07 dominios: a tabela que usa o dominio % ainda existe; reverta-a antes.', v_dom;
    end;
  end loop;

  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname = 'modal') then
    raise exception 'F07 dominios: sobrou dominio';
  end if;
end;
$rb$;
