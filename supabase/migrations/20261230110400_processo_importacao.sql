-- E112 - processo_importacao: o cartao do Kanban
-- F07, depende de E040 (empresa), E062 (pais), E064 (incoterm), E066 (moeda), E109 (kanban_etapa) e E111 (marco_tipo).

create table if not exists public.processo_importacao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  titulo text not null,
  empresa_id uuid not null references public.empresa (id) on delete restrict,
  modalidade public.modalidade_importacao not null,
  tipo_compra text not null default 'primeira_compra' check (tipo_compra in ('primeira_compra','recompra')),
  cobertura_cambial boolean not null default true,
  processo_origem_id uuid references public.processo_importacao (id) on delete set null,
  importador_registro_parceiro_id uuid references public.parceiro (id) on delete restrict,
  trading_contrato_id uuid references public.trading_contrato (id) on delete restrict,
  fornecedor_principal_id uuid references public.fornecedor_exterior (id) on delete restrict,
  pais_origem_id uuid not null references public.pais (id) on delete restrict,
  modal public.modal not null,
  incoterm_id uuid not null references public.incoterm (id) on delete restrict,
  local_incoterm text,
  origem_id uuid references public.local_logistico (id) on delete restrict,
  destino_id uuid references public.local_logistico (id) on delete restrict,
  recinto_id uuid references public.local_logistico (id) on delete restrict,
  uf_desembaraco_id uuid references public.uf (id) on delete restrict,
  uf_destino_id uuid references public.uf (id) on delete restrict,
  beneficio_fiscal_id uuid references public.beneficio_fiscal_uf (id) on delete restrict,
  despachante_id uuid references public.parceiro (id) on delete restrict,
  agente_carga_id uuid references public.parceiro (id) on delete restrict,
  seguradora_id uuid references public.parceiro (id) on delete restrict,
  transportadora_id uuid references public.parceiro (id) on delete restrict,
  etapa_id uuid not null references public.kanban_etapa (id) on delete restrict,
  etapa_desde timestamptz not null default now(),
  ordem_na_coluna numeric,
  status public.status_processo not null default 'rascunho',
  saude public.saude_processo not null default 'verde',
  saude_motivos text[] not null default '{}'::text[],
  prioridade public.prioridade not null default 'normal',
  responsavel_id uuid,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  valor_mercadoria numeric(18,2),
  frete_internacional numeric(18,2),
  seguro_internacional numeric(18,2),
  valor_cif_usd numeric(18,2),
  taxa_cambio_prevista numeric(14,6),
  custo_previsto_brl numeric(18,2),
  custo_realizado_brl numeric(18,2),
  regime_tributario_id uuid references public.regime_tributario (id) on delete restrict,
  data_pedido date,
  data_necessidade date,
  data_limite_pedido date,
  data_carga_pronta_prevista date,
  etd date,
  eta date,
  eta_original date,
  data_chegada date,
  data_registro_declaracao date,
  data_desembaraco date,
  data_entrega date,
  free_time_fim date,
  dias_atraso_eta integer,
  numero_declaracao text,
  canal text check (canal in ('verde','amarelo','vermelho','cinza')),
  bl_principal text,
  rfq_id uuid references public.rfq (id) on delete set null,
  simulacao_id uuid,
  consome_radar boolean not null default true,
  nivel_risco smallint,
  pendencias_abertas smallint not null default 0,
  alertas_abertos smallint not null default 0,
  referencia_interna text,
  observacao_md text,
  motivo_pausa text,
  pausado_em timestamptz,
  dias_pausado integer not null default 0,
  motivo_cancelamento text,
  concluido_em timestamptz,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_processo_importacao_codigo unique (codigo),
  constraint ck_processo_importacao_datas check (etd is null or eta is null or etd <= eta),
  constraint ck_processo_importacao_contadores check (pendencias_abertas >= 0 and alertas_abertos >= 0 and dias_pausado >= 0)
);

comment on table public.processo_importacao is
  'O cartao do Kanban: uma carga do planejamento ao encerramento (E112). Guarda partes, rota, modalidade, valores e datas principais; as datas completas ficam em processo_marco.';

create index if not exists idx_processo_importacao_etapa_id_ordem_na_coluna
  on public.processo_importacao (etapa_id, ordem_na_coluna);

create index if not exists idx_processo_importacao_status
  on public.processo_importacao (status);

create index if not exists idx_processo_importacao_eta
  on public.processo_importacao (eta);

create index if not exists idx_processo_importacao_responsavel_id
  on public.processo_importacao (responsavel_id);

create index if not exists idx_processo_importacao_fornecedor_principal_id
  on public.processo_importacao (fornecedor_principal_id);

create index if not exists idx_processo_importacao_free_time_fim
  on public.processo_importacao (free_time_fim);

drop trigger if exists a_fill_tenant_id on public.processo_importacao;
create trigger a_fill_tenant_id
  before insert on public.processo_importacao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_importacao_updated_at on public.processo_importacao;
create trigger trg_processo_importacao_updated_at
  before update on public.processo_importacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_importacao enable row level security;

drop policy if exists tenant_isolation_processo_importacao on public.processo_importacao;
create policy tenant_isolation_processo_importacao on public.processo_importacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_importacao_acesso on public.processo_importacao;
create policy processo_importacao_acesso on public.processo_importacao
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_importacao from anon;
grant all on public.processo_importacao to authenticated;
grant all on public.processo_importacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_importacao'
     and is_generated = 'NEVER';
  if v_cols <> 76 then
    v_falhas := v_falhas || array['E112: processo_importacao colunas: ' || v_cols || ', esperado 76'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_importacao';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E112: processo_importacao politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_importacao', 'select') then
    v_falhas := v_falhas || array['E112: anon nao pode ler processo_importacao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
