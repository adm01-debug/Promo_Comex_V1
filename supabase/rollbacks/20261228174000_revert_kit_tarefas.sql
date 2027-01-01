-- Reversao de 20261228174000_kit_tarefas.sql (E023).
--
-- Ordem obrigatoria do kit, medida no catalogo:
--   gatilho -> view -> tabelas -> funcoes presas em CHECK (cascade) -> funcoes ->
--   o que o modelo acrescentou em acesso_usuario.
-- Por que as tabelas vem antes das funcoes: 75 funcoes do modelo tem dependencia
-- cruzada e a ordem alfabetica nao a resolve; com as tabelas ja fora, o DROP
-- FUNCTION nao encontra mais nenhum objeto dependente.
-- `acesso_usuario.time_id` NAO e removida: a coluna e do promo-acessos (E021).

-- 1. Gatilhos
begin;

drop trigger if exists tarefas_antes_de_gravar on public.tarefas;
drop trigger if exists tarefas_conferir_checklist on public.tarefas;
drop trigger if exists tarefas_conferir_coluna on public.tarefas;
drop trigger if exists tarefas_conferir_fechamento on public.tarefas;
drop trigger if exists tarefas_registrar_evento on public.tarefas;
drop trigger if exists tarefas_robos_disparar on public.tarefas;
drop trigger if exists tarefas_robo_antes_de_gravar on public.tarefa_robos;
drop trigger if exists tarefas_robo_guardar_versao on public.tarefa_robos;
drop trigger if exists tarefas_robos_disparar_comentario on public.tarefa_comentarios;

-- 2. View
drop view if exists public.tarefa_inbox_sem_tratador;

-- 3. Tabelas
drop table if exists public.tarefas cascade;
drop table if exists public.tarefa_times_dp cascade;
drop table if exists public.tarefa_rodizio_posicao cascade;
drop table if exists public.tarefa_robos cascade;
drop table if exists public.tarefa_robo_versoes cascade;
drop table if exists public.tarefa_robo_passos cascade;
drop table if exists public.tarefa_robo_execucoes cascade;
drop table if exists public.tarefa_quadros cascade;
drop table if exists public.tarefa_papeis_vagos cascade;
drop table if exists public.tarefa_motivos_cancelamento cascade;
drop table if exists public.tarefa_modelos_aviso cascade;
drop table if exists public.tarefa_inbox cascade;
drop table if exists public.tarefa_ferias cascade;
drop table if exists public.tarefa_feriados cascade;
drop table if exists public.tarefa_eventos cascade;
drop table if exists public.tarefa_config cascade;
drop table if exists public.tarefa_comentarios cascade;
drop table if exists public.tarefa_colunas cascade;
drop table if exists public.tarefa_checklist cascade;
drop table if exists public.tarefa_carteira cascade;
drop table if exists public.tarefa_anexos cascade;
drop table if exists public.regras_tarefa cascade;

-- 4. Funcoes
-- O DROP FUNCTION exige a lista de tipos, e ela muda entre versoes do kit (ex.: tarefas_pode
-- ganhou p_time_id). Aqui se pergunta ao catalogo quais `public.tarefas_*` e
-- `public.promo_tarefas_*` existem e se derruba uma a uma, com cascade para soltar politica,
-- CHECK e gatilho que ainda dependam delas. Repetivel: na segunda vez nao ha o que derrubar.
do $revert$
declare
  v_assinatura text;
  v_faltando text[] := '{}';
  v_resto text;
begin
  for v_assinatura in
    select p.oid::regprocedure::text
      from pg_proc p
     where p.pronamespace = 'public'::regnamespace
       and (p.proname like 'tarefas\_%' or p.proname like 'promo\_tarefas\_%')
     order by 1
  loop
    execute format('drop function if exists %s cascade', v_assinatura);
  end loop;

  -- Prova: nao sobro funcao, tabela, gatilho nem view do motor
  select string_agg(oid::regprocedure::text, ', ') into v_resto
    from pg_proc
   where pronamespace = 'public'::regnamespace
     and (proname like 'tarefas\_%' or proname like 'promo\_tarefas\_%');
  if v_resto is not null then
    v_faltando := v_faltando || ('funcao ' || v_resto);
  end if;
  if to_regclass('public.tarefas') is not null or to_regclass('public.tarefa_quadros') is not null then
    v_faltando := v_faltando || 'tabela do motor ainda existe';
  end if;
  if exists (select 1 from pg_trigger where not tgisinternal and tgname like 'tarefas\_%') then
    v_faltando := v_faltando || 'gatilho do motor ainda existe';
  end if;
  if to_regclass('public.tarefa_inbox_sem_tratador') is not null then
    v_faltando := v_faltando || 'view tarefa_inbox_sem_tratador ainda existe';
  end if;
  if array_length(v_faltando, 1) > 0 then
    raise exception 'E023 reversao incompleta: %', array_to_string(v_faltando, ', ');
  end if;
end $revert$;

-- 6. O que o modelo acrescentou em acesso_usuario
alter table public.acesso_usuario drop constraint if exists acesso_usuario_chefe_fk;
drop index if exists public.acesso_usuario_dp_idx;
alter table public.acesso_usuario drop column if exists chefe_id;
alter table public.acesso_usuario drop column if exists dp_colaborador_id;

commit;
