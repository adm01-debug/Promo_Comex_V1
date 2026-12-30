-- ------------------------------------------------------------------
-- Reversao da E126 (publicacao no Realtime).
-- Tira as tabelas de acompanhamento ao vivo da publicacao supabase_realtime.
-- ------------------------------------------------------------------
do $rb$
declare
  v_tab    text;
  v_falhas text[] := '{}';
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    raise exception 'E126: a publicacao supabase_realtime nao existe; nada a reverter.';
  end if;

  -- As tabelas precisam existir para saírem da publicacao; se ja foram
  -- derrubadas, o Realtime as removeu junto e nao ha o que fazer.
  foreach v_tab in array array[
      'processo_importacao',
      'processo_etapa_historico',
      'processo_checklist_item',
      'processo_marco',
      'ocorrencia'] loop
    if exists (select 1 from pg_publication_tables
                where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = v_tab) then
      execute format('alter publication supabase_realtime drop table public.%I', v_tab);
    end if;
  end loop;

  if exists (select 1 from pg_publication_tables
              where pubname = 'supabase_realtime' and schemaname = 'public'
                and tablename in ('processo_importacao','processo_etapa_historico',
                                  'processo_checklist_item','processo_marco','ocorrencia')) then
    v_falhas := v_falhas || array['as tabelas continuam na publicacao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E126 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;
