-- E036: comentario e atividade. Contrato:
-- plano/contrato/dados_01_base_e_transversais.md (parte B) e permissoes.md (G24).
--
-- comentario guarda a conversa; atividade guarda a linha do tempo de negocio.
-- atividade e so insercao: nao tem update nem delete, nem para administrador.
-- Comentario nao e apagado: cancelado_em marca, e o texto continua na tela como
-- cancelado, para nao sumir historico de decisao.

do $dm$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid=t.typnamespace
                  where n.nspname='public' and t.typname='tipo_atividade') then
    create domain public.tipo_atividade as text;
  end if;
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid=t.typnamespace
                  where n.nspname='public' and t.typname='origem_atividade') then
    create domain public.origem_atividade as text;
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
alter domain public.origem_atividade drop constraint if exists ck_origem_atividade_valor;
alter domain public.origem_atividade add constraint ck_origem_atividade_valor
  check (value in (
    'tela', 'funcao_de_borda', 'rotina', 'gatilho', 'fonte_externa',
    'link_publico', 'integracao'));

create table if not exists public.comentario (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  entidade_tipo text not null,
  entidade_id uuid not null,
  texto text not null,
  mencoes uuid[] not null default '{}',
  autor_id uuid not null default auth.uid(),
  respondendo_a_id uuid references public.comentario (id),
  fixado boolean not null default false,
  editado_em timestamptz,
  cancelado_em timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint ck_comentario_entidade_tipo
    check (entidade_tipo ~ '^[a-z][a-z0-9_]*$'),
  constraint ck_comentario_texto check (nullif(btrim(texto), '') is not null),
  constraint ck_comentario_autor check (autor_id is not null)
);

comment on table public.comentario is
  'Conversa presa a qualquer entidade do sistema. Nao e apagado: cancelar marca cancelado_em e mantem o texto na tela.';
comment on column public.comentario.mencoes is
  'Usuarios citados no texto. A tela de notificacao le daqui para avisar quem foi citado.';
comment on column public.comentario.respondendo_a_id is
  'Comentario respondido, quando este e resposta dentro de um fio.';
comment on column public.comentario.fixado is
  'Comentario fixado aparece no topo da lista, mesmo que seja antigo.';

create index if not exists idx_comentario_entidade
  on public.comentario (entidade_tipo, entidade_id, created_at);
create index if not exists idx_comentario_tenant_id on public.comentario (tenant_id);
create index if not exists idx_comentario_autor_id on public.comentario (autor_id);
create index if not exists idx_comentario_respondendo_a_id on public.comentario (respondendo_a_id);

drop trigger if exists a_fill_tenant_id on public.comentario;
create trigger a_fill_tenant_id
  before insert on public.comentario
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_comentario_updated_at on public.comentario;
create trigger trg_comentario_updated_at
  before update on public.comentario
  for each row execute function public.comex_marcar_atualizacao();

alter table public.comentario enable row level security;

drop policy if exists tenant_isolation_comentario on public.comentario;
create policy tenant_isolation_comentario on public.comentario
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G24: todos da empresa leem a conversa.
drop policy if exists comentario_leitura on public.comentario;
create policy comentario_leitura on public.comentario
  for select to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
  );

drop policy if exists comentario_insercao on public.comentario;
create policy comentario_insercao on public.comentario
  for insert to authenticated
  with check (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
  );

-- G24: so o autor, o coordenador e o administrador alteram (editar, fixar,
-- cancelar). A conferencia de autoria fica no gatilho, porque depende do OLD.
drop policy if exists comentario_alteracao on public.comentario;
create policy comentario_alteracao on public.comentario
  for update to authenticated
  using (
    public.comex_papel_em(array['admin', 'coordinator', 'diretor']::public.app_role[])
    or autor_id = auth.uid()
  )
  with check (
    public.comex_papel_em(array['admin', 'coordinator', 'diretor']::public.app_role[])
    or autor_id = auth.uid()
  );

revoke all on public.comentario from anon;
revoke delete on public.comentario from authenticated;
grant select, insert, update on public.comentario to authenticated;
grant all on public.comentario to service_role;

create table if not exists public.atividade (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  entidade_tipo text not null,
  entidade_id uuid not null,
  processo_id uuid,
  tipo text not null,
  titulo text not null,
  detalhe jsonb not null default '{}'::jsonb,
  ator_id uuid,
  ator_externo text,
  origem text not null default 'tela',
  ocorrido_em timestamptz not null default now(),
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  constraint ck_atividade_entidade_tipo check (entidade_tipo ~ '^[a-z][a-z0-9_]*$'),
  constraint ck_atividade_tipo
    check (
      tipo in (
        'criado', 'alterado', 'cancelado', 'etapa_mudou', 'marco_registrado',
        'documento_anexado', 'documento_conferido', 'evento_rastreio', 'pagamento',
        'custo', 'alerta', 'ocorrencia', 'comentario', 'mensagem_enviada',
        'sincronizacao', 'aprovacao', 'link_publico', 'integracao'
      )
    ),
  constraint ck_atividade_origem
    check (
      origem in (
        'tela', 'funcao_de_borda', 'rotina', 'gatilho', 'fonte_externa',
        'link_publico', 'integracao'
      )
    ),
  constraint ck_atividade_titulo check (nullif(btrim(titulo), '') is not null),
  constraint ck_atividade_detalhe check (jsonb_typeof(detalhe) = 'object'),
  -- Veio por link publico sem contato identificado nao tem ator interno: nesse
  -- caso o nome do externo e obrigatorio, para a linha do tempo nao ficar anonima.
  constraint ck_atividade_ator
    check (ator_id is not null or nullif(btrim(ator_externo), '') is not null or origem <> 'link_publico')
);

comment on table public.atividade is
  'Linha do tempo de negocio de qualquer entidade. So insercao: nunca se altera nem se apaga o que aconteceu.';
comment on column public.atividade.processo_id is
  'Preenchido quando a entidade pertence a um processo, para a aba de historico do processo trazer tudo junto.';
comment on column public.atividade.detalhe is
  'O que mudou, em json (de, para, valores). A tela monta o texto a partir daqui.';
comment on column public.atividade.ator_externo is
  'Nome de quem agiu de fora, quando a acao veio por link publico.';

create index if not exists idx_atividade_entidade
  on public.atividade (entidade_tipo, entidade_id, ocorrido_em desc);
create index if not exists idx_atividade_processo
  on public.atividade (processo_id, ocorrido_em desc);
create index if not exists idx_atividade_tenant_id on public.atividade (tenant_id);
create index if not exists idx_atividade_tipo on public.atividade (tipo);

drop trigger if exists a_fill_tenant_id on public.atividade;
create trigger a_fill_tenant_id
  before insert on public.atividade
  for each row execute function public.fill_tenant_id_from_profile();

alter table public.atividade enable row level security;

drop policy if exists tenant_isolation_atividade on public.atividade;
create policy tenant_isolation_atividade on public.atividade
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists atividade_leitura on public.atividade;
create policy atividade_leitura on public.atividade
  for select to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
  );

-- Quem escreve a linha e o sistema (funcao, rotina, integracao) e a tela.
-- So o servidor grava: o cliente nao inventa linha do tempo.
drop policy if exists atividade_insercao on public.atividade;
create policy atividade_insercao on public.atividade
  for insert to authenticated
  with check (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
    and origem in ('tela', 'funcao_de_borda', 'integracao')
  );

revoke all on public.atividade from anon;
revoke update, delete on public.atividade from authenticated;
grant select, insert on public.atividade to authenticated;
grant all on public.atividade to service_role;

do $prova$
declare
  n_comentario integer;
  n_atividade integer;
begin
  select count(*) into n_comentario
    from information_schema.columns
   where table_schema = 'public' and table_name = 'comentario';
  select count(*) into n_atividade
    from information_schema.columns
   where table_schema = 'public' and table_name = 'atividade';

  if n_comentario <> 15 then
    raise exception 'E036: comentario tem % colunas, esperado 15', n_comentario;
  end if;
  if n_atividade <> 14 then
    raise exception 'E036: atividade tem % colunas, esperado 14', n_atividade;
  end if;

  if not exists (
    select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
     where n.nspname = 'public' and t.typname in ('tipo_atividade', 'origem_atividade')
       and t.typtype = 'd'
  ) then
    raise exception 'E036: dominio tipo_atividade ou origem_atividade ausente';
  end if;

  if not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'atividade' and policyname like '%alteracao%'
  ) and exists (
    select 1 from information_schema.role_table_grants
     where table_schema = 'public' and table_name = 'atividade'
       and grantee = 'authenticated' and privilege_type = 'UPDATE'
  ) then
    raise exception 'E036: atividade permite alteracao';
  end if;

  raise notice 'E036 ok: comentario % colunas, atividade % colunas, so insercao', n_comentario, n_atividade;
end
$prova$;