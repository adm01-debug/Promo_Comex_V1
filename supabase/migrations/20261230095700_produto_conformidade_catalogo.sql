-- --------------------------------------------------------------------------
-- E069 - Produto: conformidade regulatoria e catalogo do fabricante.
-- G06 Produtos: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Conformidade: cada exigencia regulatoria do produto (INMETRO, ANATEL, ANVISA...)
-- com seu comprovante. Pedido com exigencia obrigatoria sem comprovante nao segue.
-- produto_catalogo_pu guarda o que o fabricante oferece ao preco dele, com o
-- preco normalizado por unidade para comparar com o custo unitario.
-- O dominio tipo_exigencia nasce aqui (o contrato usa, mas nao define).
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tipo_exigencia') then
    create domain public.tipo_exigencia as text;
  end if;
end
$dom$;
alter domain public.tipo_exigencia drop constraint if exists ck_tipo_exigencia_valor;
alter domain public.tipo_exigencia add constraint ck_tipo_exigencia_valor
  check (value in ('inmetro', 'anvisa', 'anatel', 'ibama', 'exercito', 'mapa', 'receita_federal', 'certificado_origem', 'msds', 'madeira_isenta', 'outro'));

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_conformidade') then
    create domain public.status_conformidade as text;
  end if;
end
$dom$;
alter domain public.status_conformidade drop constraint if exists ck_status_conformidade_valor;
alter domain public.status_conformidade add constraint ck_status_conformidade_valor
  check (value in ('pendente', 'em_andamento', 'aprovada', 'reprovada', 'dispensada', 'vencida'));

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'situacao_catalogo_pu') then
    create domain public.situacao_catalogo_pu as text;
  end if;
end
$dom$;
alter domain public.situacao_catalogo_pu drop constraint if exists ck_situacao_catalogo_pu_valor;
alter domain public.situacao_catalogo_pu add constraint ck_situacao_catalogo_pu_valor
  check (value in ('novo', 'confirmado', 'esgotado', 'substituido', 'sem_fabricacao'));

create table if not exists public.produto_conformidade (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  produto_id          uuid          not null references public.produto (id) on delete cascade,
  tipo                public.tipo_exigencia not null,
  orgao_anuente_id    uuid          references public.orgao_anuente (id) on delete restrict,
  ncm_exigencia_id    uuid          references public.ncm_exigencia (id) on delete restrict,
  obrigatoria         boolean       not null default true,
  status              public.status_conformidade not null default 'pendente',
  numero_registro     text,
  validade            date,
  comprovante_url     text,
  comprovante_id      uuid,
  verificada_em       timestamptz,
  verificada_por      uuid,
  observacao          text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_produto_conformidade primary key (id)
);

comment on table public.produto_conformidade is
  'Exigencia regulatoria aplicada ao produto, com comprovante (E069).';
comment on column public.produto_conformidade.tipo is
  'Tipo da exigencia (dominio tipo_exigencia), alinhado a ncm_exigencia.tipo.';

alter table public.produto_conformidade drop constraint if exists ck_produto_conformidade_aprovada;
alter table public.produto_conformidade add constraint ck_produto_conformidade_aprovada
  check (status <> 'aprovada'
         or (numero_registro is not null
             and (validade is null or validade >= date_trunc('month', current_date)::date)));

create index if not exists idx_produto_conformidade_produto
  on public.produto_conformidade (produto_id, tipo);
create index if not exists idx_produto_conformidade_pendente
  on public.produto_conformidade (tenant_id) where status in ('pendente', 'em_andamento');
create index if not exists idx_produto_conformidade_validade
  on public.produto_conformidade (validade) where validade is not null;
drop trigger if exists trg_produto_conformidade_updated_at on public.produto_conformidade;
create trigger trg_produto_conformidade_updated_at
  before update on public.produto_conformidade
  for each row execute function public.comex_marcar_atualizacao();

alter table public.produto_conformidade enable row level security;

drop policy if exists tenant_isolation_produto_conformidade on public.produto_conformidade;
create policy tenant_isolation_produto_conformidade on public.produto_conformidade
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists produto_conformidade_leitura on public.produto_conformidade;
create policy produto_conformidade_leitura on public.produto_conformidade
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists produto_conformidade_insercao on public.produto_conformidade;
create policy produto_conformidade_insercao on public.produto_conformidade
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_conformidade_alteracao on public.produto_conformidade;
create policy produto_conformidade_alteracao on public.produto_conformidade
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_conformidade_cancelamento on public.produto_conformidade;
create policy produto_conformidade_cancelamento on public.produto_conformidade
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.produto_conformidade from public, anon, authenticated;
grant select, insert, update on public.produto_conformidade to authenticated;
grant all on public.produto_conformidade to service_role;

create table if not exists public.produto_catalogo_pu (
  id                       uuid          not null default gen_random_uuid(),
  tenant_id                uuid          not null references public.tenants (id) on delete restrict,
  produto_id               uuid          not null references public.produto (id) on delete cascade,
  fabricante_fornecedor_id uuid,
  codigo_fabricante        text,
  nome_fabricante          text,
  moeda_id                 uuid          not null references public.moeda (id) on delete restrict,
  preco_unit               numeric(14,4) not null,
  preco_total              numeric(14,4),
  preco_final_unit         numeric(14,4),
  unidade_id               uuid          references public.unidade_medida (id) on delete restrict,
  moq                      integer,
  prazo_dias               integer,
  embalagem                text,
  origem_arquivo           text,
  pagina_arquivo           integer,
  situacao                 public.situacao_catalogo_pu not null default 'novo',
  confirmado_em            timestamptz,
  observacao               text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_produto_catalogo_pu primary key (id)
);

comment on table public.produto_catalogo_pu is
  'O que cada fabricante oferece ao preco dele, por unidade (E069).'
  ' preco_final_unit normaliza preco_total pela quantidade para comparar custo unitario.';

alter table public.produto_catalogo_pu drop constraint if exists ck_produto_catalogo_pu_preco;
alter table public.produto_catalogo_pu add constraint ck_produto_catalogo_pu_preco
  check (preco_unit >= 0
     and (preco_total is null or preco_total >= 0)
     and (preco_final_unit is null or preco_final_unit >= 0)
     and (moq is null or moq > 0));

create index if not exists idx_produto_catalogo_pu_produto
  on public.produto_catalogo_pu (produto_id);
create index if not exists idx_produto_catalogo_pu_fabricante
  on public.produto_catalogo_pu (fabricante_fornecedor_id);
create index if not exists idx_produto_catalogo_pu_tenant_id
  on public.produto_catalogo_pu (tenant_id);
create index if not exists idx_produto_catalogo_pu_situacao
  on public.produto_catalogo_pu (situacao);
drop trigger if exists trg_produto_catalogo_pu_updated_at on public.produto_catalogo_pu;
create trigger trg_produto_catalogo_pu_updated_at
  before update on public.produto_catalogo_pu
  for each row execute function public.comex_marcar_atualizacao();

alter table public.produto_catalogo_pu enable row level security;

drop policy if exists tenant_isolation_produto_catalogo_pu on public.produto_catalogo_pu;
create policy tenant_isolation_produto_catalogo_pu on public.produto_catalogo_pu
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists produto_catalogo_pu_leitura on public.produto_catalogo_pu;
create policy produto_catalogo_pu_leitura on public.produto_catalogo_pu
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists produto_catalogo_pu_insercao on public.produto_catalogo_pu;
create policy produto_catalogo_pu_insercao on public.produto_catalogo_pu
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_catalogo_pu_alteracao on public.produto_catalogo_pu;
create policy produto_catalogo_pu_alteracao on public.produto_catalogo_pu
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_catalogo_pu_cancelamento on public.produto_catalogo_pu;
create policy produto_catalogo_pu_cancelamento on public.produto_catalogo_pu
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.produto_catalogo_pu from public, anon, authenticated;
grant select, insert, update on public.produto_catalogo_pu to authenticated;
grant all on public.produto_catalogo_pu to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.produto_catalogo_pu') is null then
    v_falhas := v_falhas || array['tabela produto_catalogo_pu ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'produto_catalogo_pu'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_produto_catalogo_pu_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'produto_catalogo_pu';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.produto_catalogo_pu'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.produto_catalogo_pu', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if not exists (select 1 from pg_policies
                  where schemaname = 'public' and tablename = 'produto_conformidade') then
    v_falhas := v_falhas || array['produto_conformidade sem politica'];
  end if;

  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tipo_exigencia') then
    v_falhas := v_falhas || array['dominio tipo_exigencia ausente'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E069: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
