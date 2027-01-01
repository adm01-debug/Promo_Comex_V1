-- E139b - declaracao_item: item da adicao
-- F09, depende de E139 (declaracao_adicao), E119 (processo_item) e E062 (unidade_medida).

create table if not exists public.declaracao_item (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  adicao_id uuid not null references public.declaracao_adicao (id) on delete cascade,
  processo_item_id uuid references public.processo_item (id) on delete set null,
  sequencia smallint not null,
  descricao text not null,
  codigo_catalogo text,
  quantidade numeric(14,3) not null,
  unidade_id uuid references public.unidade_medida (id) on delete set null,
  valor_unitario numeric(18,6),
  valor_total_moeda numeric(18,2),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_declaracao_item_adicao_id_sequencia unique (adicao_id, sequencia),
  constraint ck_declaracao_item_quantidade check (quantidade > 0)
);

comment on table public.declaracao_item is
  'Itens de cada adicao da declaracao (E139): o que cada NCM declarado cobre em produto do processo.';

drop trigger if exists a_fill_tenant_id on public.declaracao_item;
create trigger a_fill_tenant_id
  before insert on public.declaracao_item
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_declaracao_item_updated_at on public.declaracao_item;
create trigger trg_declaracao_item_updated_at
  before update on public.declaracao_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.declaracao_item enable row level security;

drop policy if exists tenant_isolation_declaracao_item on public.declaracao_item;
create policy tenant_isolation_declaracao_item on public.declaracao_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists declaracao_item_acesso on public.declaracao_item;
create policy declaracao_item_acesso on public.declaracao_item
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.declaracao_item from anon;
grant all on public.declaracao_item to authenticated;
grant all on public.declaracao_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'declaracao_item';
  if v_cols <> 15 then
    v_falhas := v_falhas || array['E139b: declaracao_item colunas: ' || v_cols || ', esperado 15'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'declaracao_item';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E139b: declaracao_item politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.declaracao_item', 'select') then
    v_falhas := v_falhas || array['E139b: anon nao pode ler declaracao_item'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
