-- E138 - declaracao_importacao: a DUIMP (ou DI antiga) do processo
-- F08, depende de E112 (processo_importacao), E035 (anexo) e E060 (local_logistico).

create table if not exists public.declaracao_importacao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  tipo public.tipo_declaracao not null,
  numero text,
  versao smallint not null default 1,
  importador_cnpj text not null,
  adquirente_cnpj text,
  encomendante_cnpj text,
  despachante_id uuid references public.parceiro (id) on delete set null,
  urf_despacho text,
  urf_entrada text,
  recinto_id uuid references public.local_logistico (id) on delete set null,
  data_registro timestamptz,
  canal public.canal_parametrizacao,
  data_canal timestamptz,
  data_desembaraco timestamptz,
  numero_comprovante text,
  status public.status_declaracao not null default 'em_elaboracao',
  taxas_cambio jsonb not null default '{}'::jsonb,
  valor_mercadoria_local_embarque_brl numeric(18,2),
  frete_brl numeric(18,2),
  seguro_brl numeric(18,2),
  valor_aduaneiro_brl numeric(18,2),
  total_ii numeric(18,2),
  total_ipi numeric(18,2),
  total_pis numeric(18,2),
  total_cofins numeric(18,2),
  total_antidumping numeric(18,2),
  total_cbs numeric(18,2),
  total_ibs numeric(18,2),
  total_is numeric(18,2),
  taxa_siscomex numeric(18,2),
  afrmm numeric(18,2),
  base_icms numeric(18,2),
  total_icms numeric(18,2),
  icms_diferido numeric(18,2),
  icms_forma text check (icms_forma in ('recolhido','diferido','exonerado','credito_presumido')),
  multas numeric(18,2),
  juros numeric(18,2),
  retificacoes smallint not null default 0,
  xml_anexo_id uuid references public.anexo (id) on delete set null,
  extrato_anexo_id uuid references public.anexo (id) on delete set null,
  consultada_fonte_em timestamptz,
  observacao_md text,
  constraint uq_declaracao_importacao_numero unique (numero),
  constraint ck_declaracao_importacao_taxas check (jsonb_typeof(taxas_cambio) = 'object'),
  constraint ck_declaracao_importacao_data check (data_registro is null or data_desembaraco is null or data_registro <= data_desembaraco),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.declaracao_importacao is
  'A DUIMP (ou a DI antiga) do processo (E138), com os totais de tributos efetivamente recolhidos.';

create index if not exists idx_declaracao_importacao_processo_id
  on public.declaracao_importacao (processo_id);

create index if not exists idx_declaracao_importacao_data_registro
  on public.declaracao_importacao (data_registro);

create index if not exists idx_declaracao_importacao_canal
  on public.declaracao_importacao (canal);

drop trigger if exists a_fill_tenant_id on public.declaracao_importacao;
create trigger a_fill_tenant_id
  before insert on public.declaracao_importacao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_declaracao_importacao_updated_at on public.declaracao_importacao;
create trigger trg_declaracao_importacao_updated_at
  before update on public.declaracao_importacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.declaracao_importacao enable row level security;

drop policy if exists tenant_isolation_declaracao_importacao on public.declaracao_importacao;
create policy tenant_isolation_declaracao_importacao on public.declaracao_importacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists declaracao_importacao_acesso on public.declaracao_importacao;
create policy declaracao_importacao_acesso on public.declaracao_importacao
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.declaracao_importacao from anon;
grant all on public.declaracao_importacao to authenticated;
grant all on public.declaracao_importacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'declaracao_importacao';
  if v_cols <> 49 then
    v_falhas := v_falhas || array['E138: declaracao_importacao colunas: ' || v_cols || ', esperado 49'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'declaracao_importacao';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E138: declaracao_importacao politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.declaracao_importacao', 'select') then
    v_falhas := v_falhas || array['E138: anon nao pode ler declaracao_importacao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
