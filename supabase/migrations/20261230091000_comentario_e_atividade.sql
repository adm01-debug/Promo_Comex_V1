-- --------------------------------------------------------------------------
-- E036 - comentario e atividade.
-- Comentario: a conversa dentro de qualquer entidade (G24, colaboracao).
-- Atividade: a linha do tempo de negocio de qualquer entidade (G15). So
-- insercao, e so por funcao; a tabela e o unico registro e ninguem altera.
-- Contrato: plano/contrato/dados_01_base_e_transversais.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dm$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid=t.typnamespace
                  where n.nspname='public' and t.typname='tipo_atividade') then
    create domain public.tipo_atividade as text;
  end if;
end
$dm$;
alter domain public.tipo_atividade drop constraint if exists ck_tipo_atividade_valor;
alter domain public.tipo_atividade add constraint ck_tipo_atividade_valor
  check (value in (
    'criado', 'alterado', 'cancelado', 'etapa_mudou', 'marco_registrado',
    'documento_anexado', 'documento_conferido', 'evento_rastreio', 'pagamento',
    'custo', 'alerta', 'ocorrencia', 'comentario', 'mensagem_enviada',
    'sincronizacao', 'aprovacao', 'link_publico', 'integracao'));

do $dm$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid=t.typnamespace
                  where n.nspname='public' and t.typname='origem_atividade') then
    create domain public.origem_atividade as text;
  end if;
end
$dm$;
alter domain public.origem_atividade drop constraint if exists ck_origem_atividade_valor;
alter domain public.origem_atividade add constraint ck_origem_atividade_valor
  check (value in (
    'tela', 'funcao_de_borda', 'rotina', 'gatilho', 'fonte_externa',
    'link_publico', 'integracao'));

create table if not exists public.comentario (
  id                uuid primary key default gen_random_uuid(),
  tenant_id         uuid not null references public.tenants (id) on delete restrict,
  entidade_tipo     text not null,
  entidade_id       uuid not null,
  texto             text not null,
  mencoes           uuid[] not null default '{}',
  autor_id          uuid not null,
  respondendo_a_id  uuid references public.comentario (id) on delete restrict,
  fixado            boolean not null default false,
  editado_em        timestamptz,
  cancelado_em      timestamptz,
  created_at        timestamptz not null default now(),
  created_by        uuid,
  updated_at        timestamptz not null default now(),
  updated_by        uuid,
  constraint ck_comentario_texto check (btrim(texto) <> ''),
  constraint ck_comentario_sem_auto_resposta check (respondendo_a_id is null or respondendo_a_id <> id)
);

comment on table public.comentario is
  'Conversa dentro de qualquer entidade (E036). O autor altera o proprio texto (G24); coordenador e administrador cancelam.';
comment on column public.comentario.mencoes is
  'Ids dos usuarios citados no texto; a notificacao e disparada pela funcao do comentario.';
comment on column public.comentario.cancelado_em is
  'Nada e apagado: excluir comentario e preencher esta coluna.';

create index if not exists idx_comentario_entidade on public.comentario (entidade_tipo, entidade_id, created_at);
create index if not exists idx_comentario_tenant_id on public.comentario (tenant_id);
create index if not exists idx_comentario_respondendo_a on public.comentario (respondendo_a_id)
  where respondendo_a_id is not null;

drop trigger if exists a_fill_tenant_id on public.comentario;
create trigger a_fill_tenant_id
  before insert on public.comentario
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_comentario_updated_at on public.comentario;
create trigger trg_comentario_updated_at
  before update on public.comentario
  for each row execute function public.comex_marcar_atualizacao();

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

revoke all on function public.comentario_proteger_conteudo() from public, anon, authenticated;

drop trigger if exists trg_comentario_proteger_conteudo on public.comentario;
create trigger trg_comentario_proteger_conteudo
  before update on public.comentario
  for each row execute function public.comentario_proteger_conteudo();

alter table public.comentario enable row level security;

drop policy if exists tenant_isolation_comentario on public.comentario;
create policy tenant_isolation_comentario on public.comentario
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G24: todos da empresa leem; todos menos o leitor escrevem; o autor,
-- coordenador e administrador alteram; o leitor nao comenta.
drop policy if exists comentario_leitura on public.comentario;
create policy comentario_leitura on public.comentario
  for select to authenticated
  using (true);

drop policy if exists comentario_criacao on public.comentario;
create policy comentario_criacao on public.comentario
  for insert to authenticated
  with check (
    autor_id = (select auth.uid())
    and comex_papel_em(array['buyer', 'coordinator', 'diretor', 'admin', 'assistente']::public.app_role[])
  );

drop policy if exists comentario_alteracao on public.comentario;
create policy comentario_alteracao on public.comentario
  for update to authenticated
  using (
    autor_id = (select auth.uid())
    or comex_papel_em(array['coordinator', 'admin']::public.app_role[])
  )
  with check (
    autor_id = (select auth.uid())
    or comex_papel_em(array['coordinator', 'admin']::public.app_role[])
  );

grant select, insert, update on public.comentario to authenticated;
revoke all on public.comentario from anon;
grant all on public.comentario to service_role;

-- --------------------------------------------------------------------------

create table if not exists public.atividade (
  id            uuid primary key default gen_random_uuid(),
  tenant_id     uuid not null references public.tenants (id) on delete restrict,
  entidade_tipo text not null,
  entidade_id   uuid not null,
  processo_id   uuid,
  tipo          public.tipo_atividade not null,
  titulo        text not null,
  detalhe       jsonb not null default '{}',
  ator_id       uuid,
  ator_externo  text,
  origem        public.origem_atividade not null default 'tela',
  ocorrido_em   timestamptz not null default now(),
  created_at    timestamptz not null default now(),
  created_by    uuid,
  constraint ck_atividade_titulo check (btrim(titulo) <> '')
);

comment on table public.atividade is
  'Linha do tempo de negocio de qualquer entidade (E036). So insercao: nao tem updated_at, nao se altera e nao se apaga; e o registro do que aconteceu.';
comment on column public.atividade.processo_id is
  'Preenchido quando a entidade pertence a um processo; sem chave estrangeira enquanto a tabela processo_importacao nao existir (fks_tardias).';
comment on column public.atividade.ator_externo is
  'Nome do contato externo quando o fato veio por link publico; ator_id fica nulo.';

create index if not exists idx_atividade_entidade on public.atividade (entidade_tipo, entidade_id, ocorrido_em desc);
create index if not exists idx_atividade_processo on public.atividade (processo_id, ocorrido_em desc)
  where processo_id is not null;
create index if not exists idx_atividade_tenant_id on public.atividade (tenant_id);

drop trigger if exists a_fill_tenant_id on public.atividade;
create trigger a_fill_tenant_id
  before insert on public.atividade
  for each row execute function public.fill_tenant_id_from_profile();

-- Nem UPDATE nem DELETE: so inserir.
create or replace function public.atividade_bloquear_alteracao()
returns trigger
language plpgsql
as $$
begin
  raise exception 'CX040: atividade e registro de fato; nao se altera nem se apaga.'
    using errcode = '22023';
end;
$$;

revoke all on function public.atividade_bloquear_alteracao() from public, anon, authenticated;

drop trigger if exists trg_atividade_sem_update on public.atividade;
create trigger trg_atividade_sem_update
  before update on public.atividade
  for each row execute function public.atividade_bloquear_alteracao();

drop trigger if exists trg_atividade_sem_delete on public.atividade;
create trigger trg_atividade_sem_delete
  before delete on public.atividade
  for each row execute function public.atividade_bloquear_alteracao();

alter table public.atividade enable row level security;

drop policy if exists tenant_isolation_atividade on public.atividade;
create policy tenant_isolation_atividade on public.atividade
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G15: todos da empresa leem; ninguem escreve pela tabela - a linha nasce da
-- funcao registrar_atividade, que grava como dona da tabela.
drop policy if exists atividade_leitura on public.atividade;
create policy atividade_leitura on public.atividade
  for select to authenticated
  using (true);

revoke all on public.atividade from anon;
revoke insert, update, delete on public.atividade from authenticated;
grant select on public.atividade to authenticated;
grant all on public.atividade to service_role;

-- A unica porta de escrita. Chamada por funcoes de borda, gatilhos e rotinas;
-- tambem serve ao front quando o fato e do proprio usuario (comentar, anexar).
create or replace function public.registrar_atividade(
  p_entidade_tipo text,
  p_entidade_id   uuid,
  p_tipo          public.tipo_atividade,
  p_titulo        text,
  p_detalhe       jsonb default '{}',
  p_processo_id   uuid default null,
  p_origem        public.origem_atividade default 'tela',
  p_ator_externo  text default null
)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_id uuid;
begin
  if p_entidade_id is null or btrim(coalesce(p_entidade_tipo, '')) = '' then
    raise exception 'CX040: informar entidade_tipo e entidade_id na atividade.'
      using errcode = '22023';
  end if;

  insert into public.atividade (
    entidade_tipo, entidade_id, processo_id, tipo, titulo, detalhe,
    ator_id, ator_externo, origem)
  values (
    p_entidade_tipo, p_entidade_id, p_processo_id, p_tipo, p_titulo,
    coalesce(p_detalhe, '{}'),
    case when p_ator_externo is null then (select auth.uid()) end,
    p_ator_externo,
    p_origem)
  returning id into v_id;

  return v_id;
end;
$$;

comment on function public.registrar_atividade(text, uuid, public.tipo_atividade, text, jsonb, uuid, public.origem_atividade, text) is
  'Grava uma linha da linha do tempo (E036). E a unica porta de escrita de atividade.';

revoke all on function public.registrar_atividade(text, uuid, public.tipo_atividade, text, jsonb, uuid, public.origem_atividade, text) from public, anon;
grant execute on function public.registrar_atividade(text, uuid, public.tipo_atividade, text, jsonb, uuid, public.origem_atividade, text) to authenticated, service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
begin
  select count(*) into v_n
    from information_schema.tables
   where table_schema = 'public' and table_name in ('comentario', 'atividade');
  if v_n <> 2 then
    v_falhas := v_falhas || array['E036: tabelas: ' || v_n || ', esperado 2'];
  end if;

  select count(*) into v_n from pg_policies
   where schemaname = 'public' and tablename = 'comentario';
  if v_n <> 4 then
    v_falhas := v_falhas || array['E036: politicas de comentario: ' || v_n || ', esperado 4'];
  end if;

  select count(*) into v_n from pg_policies
   where schemaname = 'public' and tablename = 'atividade';
  if v_n <> 2 then
    v_falhas := v_falhas || array['E036: politicas de atividade: ' || v_n || ', esperado 2'];
  end if;

  if has_table_privilege('authenticated', 'public.atividade', 'insert')
     or has_table_privilege('authenticated', 'public.atividade', 'update')
     or has_table_privilege('authenticated', 'public.atividade', 'delete')
     or not has_table_privilege('authenticated', 'public.atividade', 'select') then
    v_falhas := v_falhas || array['E036: atividade e so insercao por funcao; authenticated so le'];
  end if;

  if not has_table_privilege('authenticated', 'public.comentario', 'insert') then
    v_falhas := v_falhas || array['E036: comentario precisa de insert para o autor'];
  end if;

  if has_table_privilege('anon', 'public.comentario', 'select')
     or has_table_privilege('anon', 'public.atividade', 'select') then
    v_falhas := v_falhas || array['E036: anon nao pode ler'];
  end if;

  if not exists (select 1 from pg_proc where proname = 'registrar_atividade') then
    v_falhas := v_falhas || array['E036: falta registrar_atividade'];
  end if;

  select count(*) into v_n from pg_trigger
   where tgrelid = 'public.atividade'::regclass
     and tgname in ('trg_atividade_sem_update', 'trg_atividade_sem_delete')
     and tgenabled = 'O';
  if v_n <> 2 then
    v_falhas := v_falhas || array['E036: atividade tem de recusar UPDATE e DELETE'];
  end if;

  -- O dominio recusa valor fora da lista do contrato.
  begin
    perform 'xyz'::public.tipo_atividade;
    v_falhas := v_falhas || array['E036: tipo_atividade aceitou valor fora do contrato'];
  exception when check_violation then
    null;
  end;

  if cardinality(v_falhas) > 0 then
    raise exception 'E036: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
