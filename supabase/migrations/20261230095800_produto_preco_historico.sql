-- --------------------------------------------------------------------------
-- E070 - produto_preco_historico.
-- G06 Produtos: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Serie de preco por fornecedor, para responder se o preco subiu e para calcular
-- a variacao. fornecedor_exterior_id entra na E071 e importador_nacional_id na
-- E095 (fks_tardias); aqui ficam as colunas, sem vinculo ainda.
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.produto_preco_historico (
  id                      uuid          not null default gen_random_uuid(),
  tenant_id               uuid          not null references public.tenants (id) on delete restrict,
  produto_id              uuid          not null references public.produto (id) on delete cascade,
  fornecedor_exterior_id  uuid,
  importador_nacional_id  uuid,
  fonte                   text          not null,
  moeda_id                uuid          not null references public.moeda (id) on delete restrict,
  preco                   numeric(14,4) not null,
  preco_brl               numeric(14,4),
  cotacao_usada           numeric(14,6),
  quantidade              integer,
  referencia_em           date          not null,
  cotacao_id              uuid          references public.cotacao_moeda (id) on delete restrict,
  origem_arquivo          text,
  observacao              text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_produto_preco_historico primary key (id)
);

comment on table public.produto_preco_historico is
  'Serie historica de preco do produto por fornecedor (E070), base da variacao de preco.';

alter table public.produto_preco_historico drop constraint if exists ck_produto_preco_historico_fonte;
alter table public.produto_preco_historico add constraint ck_produto_preco_historico_fonte
  check (fonte in ('cotacao', 'catalogo', 'importador_nacional', 'manual', 'spot'));

alter table public.produto_preco_historico drop constraint if exists ck_produto_preco_historico_valor;
alter table public.produto_preco_historico add constraint ck_produto_preco_historico_valor
  check (preco >= 0
     and (preco_brl is null or preco_brl >= 0)
     and (quantidade is null or quantidade > 0));

alter table public.produto_preco_historico drop constraint if exists ck_produto_preco_historico_origem;
alter table public.produto_preco_historico add constraint ck_produto_preco_historico_origem
  check (num_nonnulls(fornecedor_exterior_id, importador_nacional_id) <= 1);

create index if not exists idx_produto_preco_historico_produto
  on public.produto_preco_historico (produto_id, referencia_em desc);
create index if not exists idx_produto_preco_historico_tenant_id
  on public.produto_preco_historico (tenant_id);
create index if not exists idx_produto_preco_historico_exterior
  on public.produto_preco_historico (fornecedor_exterior_id)
  where fornecedor_exterior_id is not null;

drop trigger if exists trg_produto_preco_historico_updated_at on public.produto_preco_historico;
create trigger trg_produto_preco_historico_updated_at
  before update on public.produto_preco_historico
  for each row execute function public.comex_marcar_atualizacao();

alter table public.produto_preco_historico enable row level security;

drop policy if exists tenant_isolation_produto_preco_historico on public.produto_preco_historico;
create policy tenant_isolation_produto_preco_historico on public.produto_preco_historico
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists produto_preco_historico_leitura on public.produto_preco_historico;
create policy produto_preco_historico_leitura on public.produto_preco_historico
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists produto_preco_historico_insercao on public.produto_preco_historico;
create policy produto_preco_historico_insercao on public.produto_preco_historico
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_preco_historico_alteracao on public.produto_preco_historico;
create policy produto_preco_historico_alteracao on public.produto_preco_historico
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_preco_historico_cancelamento on public.produto_preco_historico;
create policy produto_preco_historico_cancelamento on public.produto_preco_historico
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.produto_preco_historico from public, anon, authenticated;
grant select, insert, update on public.produto_preco_historico to authenticated;
grant all on public.produto_preco_historico to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.produto_preco_historico') is null then
    v_falhas := v_falhas || array['tabela produto_preco_historico ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'produto_preco_historico'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_produto_preco_historico_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'produto_preco_historico';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.produto_preco_historico'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.produto_preco_historico', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E070: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
