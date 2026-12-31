-- E119 - processo_item: itens que viajam no processo
-- F07, depende de E112 (processo_importacao), E118 (pedido_item), E058 (ncm) e E052 (produto).

create table if not exists public.processo_item (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  pedido_item_id uuid references public.pedido_item (id) on delete set null,
  ordem smallint not null,
  produto_id uuid references public.produto (id) on delete set null,
  descricao text not null,
  descricao_en text,
  ncm_id uuid not null references public.ncm (id) on delete restrict,
  fabricante_fornecedor_id uuid references public.fornecedor_exterior (id) on delete set null,
  pais_origem_id uuid references public.pais (id) on delete restrict,
  quantidade numeric(14,3) not null,
  unidade_id uuid not null references public.unidade_medida (id) on delete restrict,
  preco_unitario numeric(14,4) not null,
  valor_total numeric(18,2),
  caixas integer,
  peso_liquido_kg numeric(14,3),
  peso_bruto_kg numeric(14,3),
  cbm numeric(10,4),
  conteiner_id uuid,
  exige_licenca boolean not null default false,
  tem_antidumping boolean not null default false,
  custo_unit_previsto_brl numeric(14,4),
  custo_unit_realizado_brl numeric(14,4),
  custo_unit_liquido_previsto_brl numeric(14,4),
  custo_unit_liquido_realizado_brl numeric(14,4),
  preco_nacional_ref_brl numeric(14,4),
  economia_pct numeric(6,2),
  quantidade_recebida numeric(14,3),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_processo_item_processo_id_ordem unique (processo_id, ordem),
  constraint ck_processo_item_quantidade check (quantidade > 0)
);

comment on table public.processo_item is
  'Itens que viajam neste processo; cada linha aloca parte ou todo um item de pedido (E119).';

create index if not exists idx_processo_item_processo_id_ordem
  on public.processo_item (processo_id, ordem);

create index if not exists idx_processo_item_produto_id
  on public.processo_item (produto_id);

create index if not exists idx_processo_item_pedido_item_id
  on public.processo_item (pedido_item_id);

drop trigger if exists a_fill_tenant_id on public.processo_item;
create trigger a_fill_tenant_id
  before insert on public.processo_item
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_item_updated_at on public.processo_item;
create trigger trg_processo_item_updated_at
  before update on public.processo_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_item enable row level security;

drop policy if exists tenant_isolation_processo_item on public.processo_item;
create policy tenant_isolation_processo_item on public.processo_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_item_acesso on public.processo_item;
create policy processo_item_acesso on public.processo_item
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_item from anon;
grant all on public.processo_item to authenticated;
grant all on public.processo_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_item'
     and is_generated = 'NEVER';
  if v_cols <> 33 then
    v_falhas := v_falhas || array['E119: processo_item colunas: ' || v_cols || ', esperado 33'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_item';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E119: processo_item politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_item', 'select') then
    v_falhas := v_falhas || array['E119: anon nao pode ler processo_item'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
