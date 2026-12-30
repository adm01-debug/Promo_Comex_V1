-- E156 - Simulacao de custo de importacao
-- F10, depende de ['simulacao_comparacao (E155)', 'empresa', 'trading_contrato', 'fornecedor_exterior', 'cotacao_fornecedor', 'incoterm', 'local_logistico', 'uf', 'beneficio_fiscal_uf', 'tipo_conteiner', 'moeda', 'regime_tributario', 'processo_importacao'].

create table if not exists public.simulacao_custo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  nome text not null,
  comparacao_id uuid references public.simulacao_comparacao (id) on delete set null,
  empresa_id uuid references public.empresa (id) on delete restrict,
  modalidade public.modalidade_importacao not null,
  trading_contrato_id uuid references public.trading_contrato (id) on delete set null,
  fornecedor_id uuid references public.fornecedor_exterior (id) on delete restrict,
  cotacao_id uuid references public.cotacao_fornecedor (id) on delete set null,
  modal public.modal not null,
  incoterm_id uuid not null references public.incoterm (id) on delete restrict,
  origem_id uuid references public.local_logistico (id) on delete restrict,
  destino_id uuid references public.local_logistico (id) on delete restrict,
  uf_desembaraco_id uuid not null references public.uf (id) on delete restrict,
  uf_destino_id uuid not null references public.uf (id) on delete restrict,
  beneficio_fiscal_id uuid references public.beneficio_fiscal_uf (id) on delete set null,
  tipo_conteiner_id uuid references public.tipo_conteiner (id) on delete set null,
  quantidade_conteineres smallint,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  taxa_cambio numeric(14,6) not null,
  data_referencia date not null,
  regime_tributario_id uuid not null references public.regime_tributario (id) on delete restrict,
  versao_motor text not null,
  frete_internacional numeric(18,2),
  seguro_internacional numeric(18,2),
  despesas jsonb not null default '[]'::jsonb,
  premissas_md text,
  totais jsonb not null default '{}'::jsonb,
  memoria jsonb not null default '{}'::jsonb,
  custo_total_brl numeric(18,2),
  fator_nacionalizacao numeric(8,4),
  prazo_total_dias integer,
  desembolso_caixa jsonb not null default '[]'::jsonb,
  avisos jsonb not null default '[]'::jsonb,
  status public.status_simulacao not null default 'rascunho',
  processo_id uuid references public.processo_importacao (id) on delete set null,
  entradas jsonb not null default '{}'::jsonb,
  constraint uq_simulacao_custo_codigo unique (codigo),
  constraint ck_simulacao_custo_taxa check (taxa_cambio > 0),
  constraint ck_simulacao_custo_conteineres check (quantidade_conteineres is null or quantidade_conteineres > 0),
  constraint ck_simulacao_custo_despesas check (jsonb_typeof(despesas) = 'array'),
  constraint ck_simulacao_custo_caixa check (jsonb_typeof(desembolso_caixa) = 'array'),
  constraint ck_simulacao_custo_avisos check (jsonb_typeof(avisos) = 'array')
);

comment on table public.simulacao_custo is
  'Calculo de custo antes da compra: guarda entradas completas, a versao do motor, os totais e a memoria de calculo.';

create index if not exists idx_simulacao_custo_status
  on public.simulacao_custo (status);

create index if not exists idx_simulacao_custo_comparacao
  on public.simulacao_custo (comparacao_id);

create index if not exists idx_simulacao_custo_processo
  on public.simulacao_custo (processo_id);

drop trigger if exists a_fill_tenant_id on public.simulacao_custo;
create trigger a_fill_tenant_id
  before insert on public.simulacao_custo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_simulacao_custo_updated_at on public.simulacao_custo;
create trigger trg_simulacao_custo_updated_at
  before update on public.simulacao_custo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.simulacao_custo enable row level security;

drop policy if exists tenant_isolation_simulacao_custo on public.simulacao_custo;
create policy tenant_isolation_simulacao_custo on public.simulacao_custo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists simulacao_custo_acesso on public.simulacao_custo;
create policy simulacao_custo_acesso on public.simulacao_custo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.simulacao_custo from anon;
grant all on public.simulacao_custo to authenticated;
grant all on public.simulacao_custo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'simulacao_custo';
  if v_cols <> 44 then
    v_falhas := v_falhas || array['E156: simulacao_custo colunas: ' || v_cols || ', esperado 44'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'simulacao_custo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E156: simulacao_custo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.simulacao_custo', 'select') then
    v_falhas := v_falhas || array['E156: anon nao pode ler simulacao_custo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
