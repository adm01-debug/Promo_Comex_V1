-- E118 - pedido_item: itens do pedido
-- F07, depende de E117 (pedido_exterior), E052 (produto), E058 (ncm) e E060 (unidade_medida).

create table if not exists public.pedido_item (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  pedido_id uuid not null references public.pedido_exterior (id) on delete cascade,
  ordem smallint not null,
  produto_id uuid references public.produto (id) on delete set null,
  descricao text not null,
  descricao_en text not null,
  referencia_fornecedor text,
  ncm_id uuid references public.ncm (id) on delete restrict,
  hs_fornecedor text,
  quantidade numeric(14,3) not null,
  unidade_id uuid not null references public.unidade_medida (id) on delete restrict,
  preco_unitario numeric(14,4) not null,
  valor_total numeric(18,2) generated always as (round(quantidade * preco_unitario, 2)) stored,
  personalizacao_md text,
  especificacao_md text,
  unidades_por_caixa integer,
  caixa_cbm numeric(8,4),
  caixa_peso_bruto_kg numeric(8,2),
  peso_liquido_unit_kg numeric(10,4),
  quantidade_alocada numeric(14,3) not null default 0,
  quantidade_recebida numeric(14,3) not null default 0,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_pedido_item_pedido_id_ordem unique (pedido_id, ordem),
  constraint ck_pedido_item_quantidade check (quantidade > 0),
  constraint ck_pedido_item_alocada check (quantidade_alocada >= 0 and quantidade_alocada <= quantidade)
);

comment on table public.pedido_item is
  'Itens do pedido ao exterior (E118).';

create index if not exists idx_pedido_item_pedido_id_ordem
  on public.pedido_item (pedido_id, ordem);

drop trigger if exists a_fill_tenant_id on public.pedido_item;
create trigger a_fill_tenant_id
  before insert on public.pedido_item
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_pedido_item_updated_at on public.pedido_item;
create trigger trg_pedido_item_updated_at
  before update on public.pedido_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.pedido_item enable row level security;

drop policy if exists tenant_isolation_pedido_item on public.pedido_item;
create policy tenant_isolation_pedido_item on public.pedido_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists pedido_item_acesso on public.pedido_item;
create policy pedido_item_acesso on public.pedido_item
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.pedido_item from anon;
grant all on public.pedido_item to authenticated;
grant all on public.pedido_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'pedido_item'
     and is_generated = 'NEVER';
  if v_cols <> 26 then
    v_falhas := v_falhas || array['E118: pedido_item colunas: ' || v_cols || ', esperado 26'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'pedido_item';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E118: pedido_item politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.pedido_item', 'select') then
    v_falhas := v_falhas || array['E118: anon nao pode ler pedido_item'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
