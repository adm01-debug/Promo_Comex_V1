-- E157 - Item da simulacao
-- F10, depende de ['simulacao_custo (E156)', 'produto', 'ncm'].

create table if not exists public.simulacao_item (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  simulacao_id uuid not null references public.simulacao_custo (id) on delete cascade,
  ordem smallint not null,
  produto_id uuid references public.produto (id) on delete set null,
  descricao text not null,
  ncm_id uuid not null references public.ncm (id) on delete restrict,
  quantidade numeric(14,3) not null,
  preco_unitario numeric(14,4) not null,
  peso_bruto_kg numeric(14,3),
  peso_liquido_kg numeric(14,3),
  cbm numeric(10,4),
  valor_aduaneiro_brl numeric(18,2),
  valor_ii numeric(18,2),
  valor_ipi numeric(18,2),
  valor_pis numeric(18,2),
  valor_cofins numeric(18,2),
  valor_antidumping numeric(18,2),
  valor_icms numeric(18,2),
  valor_cbs numeric(18,2),
  valor_ibs numeric(18,2),
  despesas_rateadas_brl numeric(18,2),
  custo_total_brl numeric(18,2),
  custo_unitario_brl numeric(18,4),
  custo_unitario_liquido_brl numeric(18,4),
  preco_nacional_ref_brl numeric(14,4),
  economia_pct numeric(8,2),
  preco_venda_sugerido_brl numeric(14,4),
  margem_pct numeric(8,2),
  constraint uq_simulacao_item unique (simulacao_id, ordem),
  constraint ck_simulacao_item_quantidade check (quantidade > 0),
  constraint ck_simulacao_item_preco check (preco_unitario >= 0),
  constraint ck_simulacao_item_ordem check (ordem > 0)
);

comment on table public.simulacao_item is
  'Item da simulacao, com tributo por tributo e custo unitario, incluindo o custo sem os tributos recuperaveis.';

create index if not exists idx_simulacao_item_simulacao
  on public.simulacao_item (simulacao_id, ordem);

drop trigger if exists a_fill_tenant_id on public.simulacao_item;
create trigger a_fill_tenant_id
  before insert on public.simulacao_item
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_simulacao_item_updated_at on public.simulacao_item;
create trigger trg_simulacao_item_updated_at
  before update on public.simulacao_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.simulacao_item enable row level security;

drop policy if exists tenant_isolation_simulacao_item on public.simulacao_item;
create policy tenant_isolation_simulacao_item on public.simulacao_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists simulacao_item_acesso on public.simulacao_item;
create policy simulacao_item_acesso on public.simulacao_item
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.simulacao_item from anon;
grant all on public.simulacao_item to authenticated;
grant all on public.simulacao_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'simulacao_item';
  if v_cols <> 33 then
    v_falhas := v_falhas || array['E157: simulacao_item colunas: ' || v_cols || ', esperado 33'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'simulacao_item';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E157: simulacao_item politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.simulacao_item', 'select') then
    v_falhas := v_falhas || array['E157: anon nao pode ler simulacao_item'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
