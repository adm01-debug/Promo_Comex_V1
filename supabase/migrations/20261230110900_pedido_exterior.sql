-- E117 - pedido_exterior: pedido ao fornecedor estrangeiro
-- F07, depende de E040 (empresa), E066 (moeda), E064 (incoterm), E071 (fornecedor_exterior), E084 (cotacao_fornecedor), E090 (contrato_fornecedor) e E085 (amostra).

create table if not exists public.pedido_exterior (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  empresa_id uuid not null references public.empresa (id) on delete restrict,
  fornecedor_id uuid not null references public.fornecedor_exterior (id) on delete restrict,
  contato_id uuid references public.fornecedor_contato (id) on delete set null,
  cotacao_id uuid references public.cotacao_fornecedor (id) on delete set null,
  contrato_id uuid references public.contrato_fornecedor (id) on delete set null,
  data_pedido date not null,
  numero_proforma text,
  data_proforma date,
  proforma_conferida boolean not null default false,
  proforma_divergencias_md text,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  incoterm_id uuid not null references public.incoterm (id) on delete restrict,
  local_incoterm text,
  valor_total numeric(18,2) not null,
  pct_sinal numeric(5,2) not null default 30,
  gatilho_sinal public.gatilho_pagamento not null default 'na_confirmacao',
  gatilho_saldo public.gatilho_pagamento not null default 'contra_copia_do_bl',
  dias_apos_bl smallint,
  prazo_producao_dias smallint,
  data_carga_pronta_prometida date,
  data_carga_pronta_atual date,
  tolerancia_quantidade_pct numeric(5,2) default 0,
  multa_atraso_pct_dia numeric(5,3),
  prazo_reclamacao_dias smallint default 30,
  exige_inspecao boolean not null default true,
  amostra_de_ouro_id uuid references public.amostra (id) on delete set null,
  embalagem_md text,
  marcacao_caixas_md text,
  status public.status_pedido not null default 'rascunho',
  supply_pedido_compra_id uuid,
  observacao_md text,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_pedido_exterior_codigo unique (codigo),
  constraint ck_pedido_exterior_sinal check (pct_sinal between 0 and 100)
);

comment on table public.pedido_exterior is
  'Pedido de compra feito ao fornecedor estrangeiro e a proforma que o confirma (E117).';

create index if not exists idx_pedido_exterior_fornecedor_id_data_pedido
  on public.pedido_exterior (fornecedor_id, data_pedido desc);

create index if not exists idx_pedido_exterior_status
  on public.pedido_exterior (status);

drop trigger if exists a_fill_tenant_id on public.pedido_exterior;
create trigger a_fill_tenant_id
  before insert on public.pedido_exterior
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_pedido_exterior_updated_at on public.pedido_exterior;
create trigger trg_pedido_exterior_updated_at
  before update on public.pedido_exterior
  for each row execute function public.comex_marcar_atualizacao();

alter table public.pedido_exterior enable row level security;

drop policy if exists tenant_isolation_pedido_exterior on public.pedido_exterior;
create policy tenant_isolation_pedido_exterior on public.pedido_exterior
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists pedido_exterior_acesso on public.pedido_exterior;
create policy pedido_exterior_acesso on public.pedido_exterior
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.pedido_exterior from anon;
grant all on public.pedido_exterior to authenticated;
grant all on public.pedido_exterior to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'pedido_exterior'
     and is_generated = 'NEVER';
  if v_cols <> 38 then
    v_falhas := v_falhas || array['E117: pedido_exterior colunas: ' || v_cols || ', esperado 38'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'pedido_exterior';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E117: pedido_exterior politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.pedido_exterior', 'select') then
    v_falhas := v_falhas || array['E117: anon nao pode ler pedido_exterior'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
