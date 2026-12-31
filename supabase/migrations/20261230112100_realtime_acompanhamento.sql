-- E126 - publica no Realtime as tabelas que as telas acompanham ao vivo
-- F07, depende de E112 (processo_importacao), E114 (processo_etapa_historico),
-- E115 (processo_checklist_item), E116 (processo_marco) e E123 (ocorrencia).
--
-- A tela do Kanban e as telas de detalhe do processo nao recarregam sozinhas:
-- elas ouvem o Realtime. Publicar a tabela aqui e o que faz o cartao se mover
-- na tela de quem esta olhando, sem F5.
--
-- A publicacao supabase_realtime existe em todo projeto Supabase; o bloco
-- abaixo nao falha se ela nao existir (banco descartavel sem Realtime).

do $pub$
declare
  v_tab text;
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    raise notice 'E126: publicacao supabase_realtime ausente; nada a publicar.';
    return;
  end if;

  foreach v_tab in array array[
      'processo_importacao',
      'processo_etapa_historico',
      'processo_checklist_item',
      'processo_marco',
      'ocorrencia'] loop
    if to_regclass('public.' || v_tab) is null then
      raise exception 'E126: a tabela % nao existe; a E112/E114/E115/E116/E123 precisa vir antes.', v_tab;
    end if;
    if not exists (select 1 from pg_publication_tables
                    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = v_tab) then
      execute format('alter publication supabase_realtime add table public.%I', v_tab);
    end if;
  end loop;
end;
$pub$;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    select count(*) into v_n from pg_publication_tables
     where pubname = 'supabase_realtime' and schemaname = 'public'
       and tablename in ('processo_importacao','processo_etapa_historico',
                         'processo_checklist_item','processo_marco','ocorrencia');
    if v_n <> 5 then
      v_falhas := v_falhas || array['E126: tabelas publicadas: ' || v_n || ', esperado 5'];
    end if;
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
