begin;

-- Reversao da E126 (realtime do acompanhamento).
do $rb$
declare
  v_tab text;
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    raise exception 'E126: a publicacao supabase_realtime nao existe; nada a reverter.';
  end if;

  foreach v_tab in array array['processo_importacao','processo_etapa_historico',
                                'processo_checklist_item','processo_marco','ocorrencia'] loop
    execute format('alter publication supabase_realtime drop table public.%I', v_tab);
  end loop;

  foreach v_tab in array array['processo_importacao','processo_etapa_historico',
                                'processo_checklist_item','processo_marco','ocorrencia'] loop
    if exists (select 1 from pg_publication_tables
                where pubname = 'supabase_realtime' and tablename = v_tab) then
      raise exception 'E126: a tabela % continua publicada', v_tab;
    end if;
    if to_regclass('public.' || v_tab) is null then
      raise exception 'E126: a tabela % sumiu; a reversao nao pode remover o que nao existe', v_tab;
    end if;
  end loop;
end;
$rb$;

commit;
