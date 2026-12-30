-- E153 - Rateio de custo por item
-- F10, depende de ['processo_importacao', 'processo_item', 'custo_categoria'].

create table if not exists public.custo_rateio (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete restrict,
  processo_item_id uuid not null references public.processo_item (id) on delete restrict,
  categoria_id uuid not null references public.custo_categoria (id) on delete restrict,
  tipo public.tipo_lancamento not null,
  base_usada public.base_rateio not null,
  valor_brl numeric(18,4) not null,
  calculado_em timestamptz not null default now(),
  constraint uq_custo_rateio unique (processo_id, processo_item_id, categoria_id, tipo),
  constraint ck_custo_rateio_valor check (valor_brl >= 0)
);

comment on table public.custo_rateio is
  'Resultado do rateio dos custos pelos itens do processo, gerado por ratear_custos_processo().';

create index if not exists idx_custo_rateio_item
  on public.custo_rateio (processo_item_id);

drop trigger if exists a_fill_tenant_id on public.custo_rateio;
create trigger a_fill_tenant_id
  before insert on public.custo_rateio
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_custo_rateio_updated_at on public.custo_rateio;
create trigger trg_custo_rateio_updated_at
  before update on public.custo_rateio
  for each row execute function public.comex_marcar_atualizacao();

alter table public.custo_rateio enable row level security;

drop policy if exists tenant_isolation_custo_rateio on public.custo_rateio;
create policy tenant_isolation_custo_rateio on public.custo_rateio
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists custo_rateio_acesso on public.custo_rateio;
create policy custo_rateio_acesso on public.custo_rateio
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.custo_rateio from anon;
grant all on public.custo_rateio to authenticated;
grant all on public.custo_rateio to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'custo_rateio';
  if v_cols <> 11 then
    v_falhas := v_falhas || array['E153: custo_rateio colunas: ' || v_cols || ', esperado 11'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'custo_rateio';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E153: custo_rateio politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.custo_rateio', 'select') then
    v_falhas := v_falhas || array['E153: anon nao pode ler custo_rateio'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
