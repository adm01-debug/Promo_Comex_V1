-- E148 - Contrato de cambio
-- F10, depende de ['empresa', 'parceiro', 'moeda', 'anexo', 'cotacao_moeda'].

create table if not exists public.contrato_cambio (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  empresa_id uuid not null references public.empresa (id) on delete restrict,
  instituicao_id uuid not null references public.parceiro (id) on delete restrict,
  numero text,
  tipo public.tipo_contrato_cambio not null default 'pronto',
  modalidade public.modalidade_pagamento_cambio not null,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  valor_moeda numeric(18,2) not null,
  taxa numeric(14,6) not null,
  ptax_do_dia numeric(14,6),
  iof_brl numeric(14,2),
  tarifas_brl numeric(14,2),
  data_contratacao date not null,
  data_liquidacao date,
  natureza text,
  status public.status_contrato_cambio not null default 'contratado',
  saldo_a_vincular numeric(18,2),
  contrato_anexo_id uuid references public.anexo (id) on delete set null,
  swift_anexo_id uuid references public.anexo (id) on delete set null,
  valor_brl numeric(18,2) generated always as (round(valor_moeda * taxa, 2)) stored,
  spread_pct numeric(8,4) generated always as (((taxa - coalesce(ptax_do_dia, taxa)) / nullif(coalesce(ptax_do_dia, taxa), 0)) * 100) stored,
  vet numeric(14,6) generated always as (((valor_moeda * taxa) + coalesce(iof_brl, 0) + coalesce(tarifas_brl, 0)) / nullif(valor_moeda, 0)) stored,
  constraint uq_contrato_cambio_codigo unique (codigo),
  constraint ck_contrato_cambio_valor check (valor_moeda > 0 and taxa > 0),
  constraint ck_contrato_cambio_saldo check (saldo_a_vincular is null or saldo_a_vincular >= 0)
);

comment on table public.contrato_cambio is
  'Fechamento de cambio com colunas calculadas (valor em reais, spread contra a PTAX e VET). Um contrato pode liquidar pagamentos de varios processos.';

create index if not exists idx_contrato_cambio_empresa_data
  on public.contrato_cambio (empresa_id, data_contratacao desc);

create index if not exists idx_contrato_cambio_status
  on public.contrato_cambio (status);

drop trigger if exists a_fill_tenant_id on public.contrato_cambio;
create trigger a_fill_tenant_id
  before insert on public.contrato_cambio
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_contrato_cambio_updated_at on public.contrato_cambio;
create trigger trg_contrato_cambio_updated_at
  before update on public.contrato_cambio
  for each row execute function public.comex_marcar_atualizacao();

alter table public.contrato_cambio enable row level security;

drop policy if exists tenant_isolation_contrato_cambio on public.contrato_cambio;
create policy tenant_isolation_contrato_cambio on public.contrato_cambio
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists contrato_cambio_acesso on public.contrato_cambio;
create policy contrato_cambio_acesso on public.contrato_cambio
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.contrato_cambio from anon;
grant all on public.contrato_cambio to authenticated;
grant all on public.contrato_cambio to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'contrato_cambio';
  if v_cols <> 27 then
    v_falhas := v_falhas || array['E148: contrato_cambio colunas: ' || v_cols || ', esperado 27'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'contrato_cambio';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E148: contrato_cambio politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.contrato_cambio', 'select') then
    v_falhas := v_falhas || array['E148: anon nao pode ler contrato_cambio'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
