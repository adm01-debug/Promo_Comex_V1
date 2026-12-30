-- E152 - Lancamento de custo
-- F10, depende de ['processo_importacao', 'custo_categoria', 'moeda', 'parceiro', 'processo_item', 'anexo'].

create table if not exists public.custo_lancamento (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete restrict,
  categoria_id uuid not null references public.custo_categoria (id) on delete restrict,
  tipo public.tipo_lancamento not null,
  descricao text,
  valor numeric(18,2) not null,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  taxa_cambio numeric(14,6) not null default 1,
  data_competencia date not null,
  parceiro_id uuid references public.parceiro (id) on delete restrict,
  origem public.origem_lancamento not null default 'manual',
  origem_id uuid,
  base_rateio public.base_rateio,
  processo_item_id uuid references public.processo_item (id) on delete set null,
  compoe_valor_aduaneiro boolean not null default false,
  recuperavel boolean not null default false,
  pago boolean not null default false,
  pago_em date,
  documento_numero text,
  anexo_id uuid references public.anexo (id) on delete set null,
  finance_conta_pagar_id uuid,
  observacao text,
  valor_brl numeric(18,2) generated always as (round(valor * taxa_cambio, 2)) stored,
  constraint ck_custo_lancamento_valor check (valor >= 0),
  constraint ck_custo_lancamento_taxa check (taxa_cambio > 0),
  constraint ck_custo_lancamento_pago check ((pago = false and pago_em is null) or pago = true)
);

comment on table public.custo_lancamento is
  'Toda linha de custo de um processo, prevista ou realizada, na moeda original e em reais.';

create index if not exists idx_custo_lancamento_processo
  on public.custo_lancamento (processo_id, tipo, categoria_id);

create index if not exists idx_custo_lancamento_origem
  on public.custo_lancamento (origem, origem_id);

drop trigger if exists a_fill_tenant_id on public.custo_lancamento;
create trigger a_fill_tenant_id
  before insert on public.custo_lancamento
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_custo_lancamento_updated_at on public.custo_lancamento;
create trigger trg_custo_lancamento_updated_at
  before update on public.custo_lancamento
  for each row execute function public.comex_marcar_atualizacao();

alter table public.custo_lancamento enable row level security;

drop policy if exists tenant_isolation_custo_lancamento on public.custo_lancamento;
create policy tenant_isolation_custo_lancamento on public.custo_lancamento
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists custo_lancamento_acesso on public.custo_lancamento;
create policy custo_lancamento_acesso on public.custo_lancamento
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.custo_lancamento from anon;
grant all on public.custo_lancamento to authenticated;
grant all on public.custo_lancamento to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'custo_lancamento';
  if v_cols <> 27 then
    v_falhas := v_falhas || array['E152: custo_lancamento colunas: ' || v_cols || ', esperado 27'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'custo_lancamento';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E152: custo_lancamento politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.custo_lancamento', 'select') then
    v_falhas := v_falhas || array['E152: anon nao pode ler custo_lancamento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
