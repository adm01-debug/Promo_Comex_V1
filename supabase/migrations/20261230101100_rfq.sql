-- --------------------------------------------------------------------------
-- E083 - rfq, rfq_item e rfq_convite.
-- G09 Compra: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Pedido de cotacao para varios fornecedores nos mesmos itens. cotacao_vencedora_id
-- e decisao_md registram qual proposta ganhou e por que. processo_id entra na
-- E112 (fks_tardias); link_publico_id fica para quando link_publico existir.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_rfq') then
    create domain public.status_rfq as text;
  end if;
end
$dom$;
alter domain public.status_rfq drop constraint if exists ck_status_rfq_valor;
alter domain public.status_rfq add constraint ck_status_rfq_valor
  check (value in ('rascunho', 'enviado', 'em_resposta', 'em_comparacao', 'concluido', 'cancelado'));
do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_convite') then
    create domain public.status_convite as text;
  end if;
end
$dom$;
alter domain public.status_convite drop constraint if exists ck_status_convite_valor;
alter domain public.status_convite add constraint ck_status_convite_valor
  check (value in ('pendente', 'enviado', 'visualizado', 'respondido', 'recusou', 'sem_resposta'));
do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_cotacao') then
    create domain public.status_cotacao as text;
  end if;
end
$dom$;
alter domain public.status_cotacao drop constraint if exists ck_status_cotacao_valor;
alter domain public.status_cotacao add constraint ck_status_cotacao_valor
  check (value in ('recebida', 'em_analise', 'finalista', 'aprovada', 'rejeitada', 'expirada'));

create table if not exists public.rfq (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  codigo              text          not null,
  titulo              text          not null,
  descricao_md        text,
  empresa_id          uuid          references public.empresa (id) on delete set null,
  incoterm_id         uuid          references public.incoterm (id) on delete set null,
  porto_embarque_id   uuid          references public.local_logistico (id) on delete set null,
  destino_id          uuid          references public.local_logistico (id) on delete set null,
  moeda_id            uuid          not null references public.moeda (id) on delete restrict,
  prazo_resposta      date,
  prazo_entrega_desejado date,
  exige_amostra       boolean       not null default true,
  exige_inspecao      boolean       not null default true,
  condicao_pagamento_desejada text,
  status              public.status_rfq not null default 'rascunho',
  responsavel_id      uuid,
  cotacao_vencedora_id uuid,
  decisao_md          text,
  processo_id         uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_rfq primary key (id)
);

comment on table public.rfq is
  'Pedido de cotacao a varios fornecedores (E083). cotacao_vencedora_id aponta'
  ' para cotacao_fornecedor (FK entra na E084) e decisao_md diz por que venceu.';

alter table public.rfq drop constraint if exists uq_rfq_codigo;
alter table public.rfq add constraint uq_rfq_codigo unique (tenant_id, codigo);

alter table public.rfq drop constraint if exists ck_rfq_prazos;
alter table public.rfq add constraint ck_rfq_prazos
  check (prazo_entrega_desejado is null or prazo_resposta is null
         or prazo_entrega_desejado >= prazo_resposta);

create index if not exists idx_rfq_status on public.rfq (status);
create index if not exists idx_rfq_tenant_id on public.rfq (tenant_id);

create table if not exists public.rfq_item (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  rfq_id              uuid          not null references public.rfq (id) on delete cascade,
  ordem               smallint      not null,
  produto_id          uuid          references public.produto (id) on delete set null,
  descricao           text          not null,
  especificacao_md    text          not null,
  quantidades         integer[]     not null,
  preco_alvo          numeric(14,4),
  personalizacao_md   text,
  embalagem_md        text,
  norma_exigida       text,
  foto_referencia_anexo_id uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_rfq_item primary key (id)
);

comment on table public.rfq_item is
  'Item pedido no RFQ (E083). quantidades traz as faixas a cotar (ex.: 500, 1000, 3000).';

alter table public.rfq_item drop constraint if exists ck_rfq_item_tamanho;
alter table public.rfq_item add constraint ck_rfq_item_tamanho
  check (ordem >= 1 and cardinality(quantidades) >= 1);

alter table public.rfq_item drop constraint if exists ck_rfq_item_quantidades;
alter table public.rfq_item add constraint ck_rfq_item_quantidades
  check (array_position(quantidades, null) is null and preco_alvo is null or preco_alvo >= 0);

alter table public.rfq_item drop constraint if exists uq_rfq_item_ordem;
alter table public.rfq_item add constraint uq_rfq_item_ordem unique (rfq_id, ordem);

create index if not exists idx_rfq_item_rfq on public.rfq_item (rfq_id, ordem);
create index if not exists idx_rfq_item_tenant_id on public.rfq_item (tenant_id);

create table if not exists public.rfq_convite (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  rfq_id              uuid          not null references public.rfq (id) on delete cascade,
  fornecedor_id       uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  contato_id          uuid          references public.fornecedor_contato (id) on delete set null,
  canal               public.canal_contato not null,
  modelo_mensagem_id  uuid          references public.modelo_mensagem (id) on delete set null,
  enviado_em          timestamptz,
  status              public.status_convite not null default 'pendente',
  link_publico_id     uuid,
  lembretes_enviados  smallint      not null default 0,
  ultimo_lembrete_em  timestamptz,
  motivo_recusa       text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_rfq_convite primary key (id)
);

comment on table public.rfq_convite is
  'Convite de um RFQ a um fornecedor (E083). link_publico_id entra quando o link'
  ' sem login existir; lembretes_enviados evita insistir sem controle.';

alter table public.rfq_convite drop constraint if exists ck_rfq_convite_lembretes;
alter table public.rfq_convite add constraint ck_rfq_convite_lembretes
  check (lembretes_enviados >= 0);

alter table public.rfq_convite drop constraint if exists ck_rfq_convite_envio;
alter table public.rfq_convite add constraint ck_rfq_convite_envio
  check (status in ('pendente', 'sem_resposta') or enviado_em is not null);

alter table public.rfq_convite drop constraint if exists uq_rfq_convite;
alter table public.rfq_convite add constraint uq_rfq_convite unique (rfq_id, fornecedor_id);

create index if not exists idx_rfq_convite_rfq on public.rfq_convite (rfq_id);
create index if not exists idx_rfq_convite_fornecedor on public.rfq_convite (fornecedor_id);
create index if not exists idx_rfq_convite_tenant_id on public.rfq_convite (tenant_id);

drop trigger if exists trg_rfq_updated_at on public.rfq;
create trigger trg_rfq_updated_at
  before update on public.rfq
  for each row execute function public.comex_marcar_atualizacao();

alter table public.rfq enable row level security;

drop policy if exists tenant_isolation_rfq on public.rfq;
create policy tenant_isolation_rfq on public.rfq
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists rfq_leitura on public.rfq;
create policy rfq_leitura on public.rfq
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists rfq_insercao on public.rfq;
create policy rfq_insercao on public.rfq
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists rfq_alteracao on public.rfq;
create policy rfq_alteracao on public.rfq
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists rfq_cancelamento on public.rfq;
create policy rfq_cancelamento on public.rfq
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.rfq from public, anon, authenticated;
grant select, insert, update on public.rfq to authenticated;
grant all on public.rfq to service_role;

drop trigger if exists trg_rfq_item_updated_at on public.rfq_item;
create trigger trg_rfq_item_updated_at
  before update on public.rfq_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.rfq_item enable row level security;

drop policy if exists tenant_isolation_rfq_item on public.rfq_item;
create policy tenant_isolation_rfq_item on public.rfq_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists rfq_item_leitura on public.rfq_item;
create policy rfq_item_leitura on public.rfq_item
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists rfq_item_insercao on public.rfq_item;
create policy rfq_item_insercao on public.rfq_item
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists rfq_item_alteracao on public.rfq_item;
create policy rfq_item_alteracao on public.rfq_item
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists rfq_item_cancelamento on public.rfq_item;
create policy rfq_item_cancelamento on public.rfq_item
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.rfq_item from public, anon, authenticated;
grant select, insert, update on public.rfq_item to authenticated;
grant all on public.rfq_item to service_role;

drop trigger if exists trg_rfq_convite_updated_at on public.rfq_convite;
create trigger trg_rfq_convite_updated_at
  before update on public.rfq_convite
  for each row execute function public.comex_marcar_atualizacao();

alter table public.rfq_convite enable row level security;

drop policy if exists tenant_isolation_rfq_convite on public.rfq_convite;
create policy tenant_isolation_rfq_convite on public.rfq_convite
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists rfq_convite_leitura on public.rfq_convite;
create policy rfq_convite_leitura on public.rfq_convite
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists rfq_convite_insercao on public.rfq_convite;
create policy rfq_convite_insercao on public.rfq_convite
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists rfq_convite_alteracao on public.rfq_convite;
create policy rfq_convite_alteracao on public.rfq_convite
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists rfq_convite_cancelamento on public.rfq_convite;
create policy rfq_convite_cancelamento on public.rfq_convite
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.rfq_convite from public, anon, authenticated;
grant select, insert, update on public.rfq_convite to authenticated;
grant all on public.rfq_convite to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('rfq', 5), ('rfq_item', 5), ('rfq_convite', 5)
    ) v(nome, politicas) loop
    t := r.nome;

    if to_regclass('public.' || t) is null then
      v_falhas := v_falhas || array['tabela ' || t || ' ausente'];
      continue;
    end if;

    select count(*) into v_n from information_schema.columns
     where table_schema = 'public' and table_name = t
       and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                           'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
    if v_n <> 7 then
      v_falhas := v_falhas || array[t || ': colunas padrao ' || v_n || ', esperado 7'];
    end if;

    if not exists (select 1 from pg_trigger
                    where tgname = 'trg_' || t || '_updated_at' and not tgisinternal) then
      v_falhas := v_falhas || array[t || ': gatilho de atualizacao ausente'];
    end if;

    select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = t;
    if v_pol <> r.politicas then
      v_falhas := v_falhas || array[t || ': politicas ' || v_pol || ', esperado ' || r.politicas];
    end if;

    if not (select relrowsecurity from pg_class where oid = ('public.' || t)::regclass) then
      v_falhas := v_falhas || array[t || ': RLS desligada'];
    end if;

    if has_table_privilege('anon', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': anon le'];
    end if;

    if not has_table_privilege('authenticated', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': authenticated nao le'];
    end if;
  end loop;

  if cardinality(v_falhas) > 0 then
    raise exception 'E083: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
