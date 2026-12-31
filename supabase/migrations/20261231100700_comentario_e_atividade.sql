-- --------------------------------------------------------------------------
-- E036 - comentario e atividade: regras que so existem aqui.
--
-- As tabelas, indices, gatilhos de tenant/atualizacao, politicas e grants das
-- duas tabelas ja nascem na main (20261231100200), com o mesmo contrato e o
-- mesmo formato de coluna. Este arquivo traz o que so existe aqui:
--   - comentario_proteger_conteudo: entidade e autor nao mudam; texto alterado
--     marca editado_em; comentario cancelado nao volta;
--   - atividade_bloquear_alteracao: a linha do tempo so recebe insercao;
--   - registrar_atividade: porta unica de escrita da linha do tempo.
--
-- Idempotente. Reversao em supabase/rollbacks/20261231100700_revert_comentario_e_atividade.sql
-- Contrato: plano/contrato/dados_01_base_e_transversais.md e dados_11_visoes_e_funcoes.md.
-- --------------------------------------------------------------------------

begin;

-- O autor nao troca o comentario de lugar nem de dono; a coordenacao pode
-- fixar e cancelar.
create or replace function public.comentario_proteger_conteudo()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.entidade_tipo is distinct from old.entidade_tipo
     or new.entidade_id is distinct from old.entidade_id
     or new.autor_id is distinct from old.autor_id
     or new.tenant_id is distinct from old.tenant_id then
    raise exception 'CX040: o comentario nao muda de entidade, de autor nem de empresa.'
      using errcode = '22023';
  end if;

  if new.texto is distinct from old.texto then
    new.editado_em := now();
  end if;

  if old.cancelado_em is not null and new.cancelado_em is null then
    raise exception 'CX040: comentario cancelado nao volta; escreva outro.'
      using errcode = '22023';
  end if;

  return new;
end;
$$;

comment on function public.comentario_proteger_conteudo() is
  'Gatilho de comentario: a linha nao muda de entidade, de autor nem de empresa; texto alterado marca editado_em.';

revoke all on function public.comentario_proteger_conteudo() from public, anon, authenticated;

drop trigger if exists trg_comentario_proteger_conteudo on public.comentario;
create trigger trg_comentario_proteger_conteudo
  before update on public.comentario
  for each row execute function public.comentario_proteger_conteudo();

-- Nem UPDATE nem DELETE: atividade e registro de fato.
create or replace function public.atividade_bloquear_alteracao()
returns trigger
language plpgsql
as $$
begin
  raise exception 'CX040: atividade e registro de fato; nao se altera nem se apaga.'
    using errcode = '22023';
end;
$$;

comment on function public.atividade_bloquear_alteracao() is
  'Gatilho de atividade: recusa UPDATE e DELETE (a linha do tempo e so insercao).';

revoke all on function public.atividade_bloquear_alteracao() from public, anon, authenticated;

drop trigger if exists trg_atividade_sem_update on public.atividade;
create trigger trg_atividade_sem_update
  before update on public.atividade
  for each row execute function public.atividade_bloquear_alteracao();

drop trigger if exists trg_atividade_sem_delete on public.atividade;
create trigger trg_atividade_sem_delete
  before delete on public.atividade
  for each row execute function public.atividade_bloquear_alteracao();

-- A linha do tempo so recebe insercao feita por funcao: o revoke vem antes do
-- grant de select para o cliente nao ter como escrever pela tabela.
revoke update, delete on public.atividade from authenticated;
grant select, insert on public.atividade to authenticated;

-- Os tipos de fato das fases F04 a F08. A main restringe tipo a uma lista
-- fechada (criado, alterado, ... integracao); as rotinas destas fases registram
-- criacao, etapa, marco, previsao, pausa, pagamento, recebimento e o resto.
-- A lista e ampliada, nunca reduzida.
alter table public.atividade drop constraint if exists ck_atividade_tipo;
alter table public.atividade add constraint ck_atividade_tipo
  check (
    tipo in (
      'criado', 'alterado', 'cancelado', 'etapa_mudou', 'marco_registrado',
      'documento_anexado', 'documento_conferido', 'evento_rastreio', 'pagamento',
      'custo', 'alerta', 'ocorrencia', 'comentario', 'mensagem_enviada',
      'sincronizacao', 'aprovacao', 'link_publico', 'integracao',
      'criacao', 'cancelamento', 'etapa', 'marco', 'previsao', 'pausa', 'rotina',
      'recebimento', 'conferencia', 'checklist', 'inspecao', 'risco',
      'despesa', 'numerario', 'cambio', 'fechamento', 'alocacao', 'rastreio'
    )
  );

-- A unica porta de escrita. Chamada por funcoes de borda, gatilhos e rotinas;
-- tambem serve ao front quando o fato e do proprio usuario (comentar, anexar).
-- O tipo vem como texto livre (o dominio fechado e o do check da tabela) e a
-- empresa e a do processo quando a entidade pertence a um; fora de processo,
-- a empresa vem da propria entidade, quando ela tiver tenant_id.
create or replace function public.registrar_atividade(
  entidade_tipo text,
  entidade_id   uuid,
  tipo          text,
  titulo        text,
  detalhe       jsonb default '{}'::jsonb)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_entidade text := lower(btrim(coalesce(entidade_tipo, '')));
  v_processo uuid;
  v_tenant   uuid;
  v_ator     uuid;
  v_id       uuid;
begin
  if v_entidade = '' or v_entidade !~ '^[a-z][a-z0-9_]*$' then
    raise exception 'CX002: tipo de entidade nao reconhecido.' using errcode = 'P0001';
  end if;
  if entidade_id is null then
    raise exception 'CX002: informe a entidade.' using errcode = 'P0001';
  end if;

  v_ator := (select auth.uid());

  v_tenant := public.current_tenant_id();

  if v_entidade = 'processo_importacao' then
    v_processo := entidade_id;
    select p.tenant_id into v_tenant
      from public.processo_importacao p where p.id = entidade_id;
  elsif exists (select 1 from information_schema.columns c
                 where c.table_schema = 'public' and c.table_name = v_entidade
                   and c.column_name = 'processo_id') then
    execute format('select processo_id from public.%I where id = $1', v_entidade)
      into v_processo using entidade_id;
    if v_processo is not null then
      select p.tenant_id into v_tenant
        from public.processo_importacao p where p.id = v_processo;
    end if;
  elsif exists (select 1 from information_schema.columns c
                 where c.table_schema = 'public' and c.table_name = v_entidade
                   and c.column_name = 'tenant_id') then
    execute format('select tenant_id from public.%I where id = $1', v_entidade)
      into v_tenant using entidade_id;
  end if;

  insert into public.atividade (
    tenant_id, entidade_tipo, entidade_id, processo_id, tipo, titulo, detalhe,
    ator_id, origem, ocorrido_em)
  values (
    v_tenant, v_entidade, entidade_id, v_processo,
    coalesce(nullif(btrim(tipo), ''), 'criado'), titulo,
    coalesce(detalhe, '{}'::jsonb), v_ator, 'rotina', now())
  returning id into v_id;

  return v_id;
end;
$$;

comment on function public.registrar_atividade(text, uuid, text, text, jsonb) is
  'Grava uma linha da linha do tempo (E036). E a unica porta de escrita de atividade.';

revoke all on function public.registrar_atividade(text, uuid, text, text, jsonb) from public, anon;
grant execute on function public.registrar_atividade(text, uuid, text, text, jsonb) to authenticated, service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
begin
  select count(*) into v_n from pg_trigger
   where tgrelid = 'public.atividade'::regclass
     and tgname in ('trg_atividade_sem_update', 'trg_atividade_sem_delete')
     and tgenabled = 'O';
  if v_n <> 2 then
    v_falhas := v_falhas || array['E036: atividade tem de recusar UPDATE e DELETE'];
  end if;

  if not exists (select 1 from pg_proc where proname = 'registrar_atividade') then
    v_falhas := v_falhas || array['E036: falta registrar_atividade'];
  end if;

  if exists (
    select 1 from pg_trigger
     where tgrelid = 'public.comentario'::regclass
       and tgname = 'trg_comentario_proteger_conteudo'
       and tgenabled = 'O'
  ) = false then
    v_falhas := v_falhas || array['E036: falta o gatilho trg_comentario_proteger_conteudo'];
  end if;

  if has_table_privilege('authenticated', 'public.atividade', 'update')
     or has_table_privilege('authenticated', 'public.atividade', 'delete') then
    v_falhas := v_falhas || array['E036: authenticated nao altera atividade'];
  end if;

  -- tipo fora da lista ampliada tem de reprovar (e a lista nova tem de aceitar)
  begin
    perform public.registrar_atividade('tipo_que_nao_existe', gen_random_uuid(), 'criado', 'prova');
    v_falhas := v_falhas || array['E036: tipo de entidade invalido foi aceito'];
  exception when others then
    null;
  end;

  if cardinality(v_falhas) > 0 then
    raise exception 'E036 prova: %', array_to_string(v_falhas, '; ');
  end if;

  raise notice 'E036 ok: registrar_atividade, comentario e atividade so insercao';
end;
$prova$;

commit;
