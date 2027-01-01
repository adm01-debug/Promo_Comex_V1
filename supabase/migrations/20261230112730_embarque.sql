-- E127 - embarque: um conhecimento de embarque (versao 20261230112730; 20261230112700 = dominios E127a)
-- F08, depende de E112 (processo_importacao) e E066 (moeda).

create table if not exists public.embarque (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  sequencia smallint not null default 1,
  modal public.modal not null,
  tipo_conhecimento public.tipo_conhecimento,
  numero_reserva text,
  bl_master text,
  bl_house text,
  awb text,
  codigo_rastreio_courier text,
  armador_id uuid references public.parceiro (id) on delete set null,
  agente_carga_id uuid references public.parceiro (id) on delete set null,
  navio text,
  viagem text,
  imo text,
  origem_id uuid references public.local_logistico (id) on delete set null,
  transbordo_id uuid references public.local_logistico (id) on delete set null,
  destino_id uuid references public.local_logistico (id) on delete set null,
  terminal_destino_id uuid references public.local_logistico (id) on delete set null,
  data_limite_carga timestamptz,
  data_limite_documentos timestamptz,
  etd date,
  atd date,
  eta_original date,
  eta date,
  eta_avisada date,
  ata date,
  data_descarga date,
  data_presenca_carga date,
  ce_mercante text,
  afrmm_pago boolean not null default false,
  afrmm_pago_em date,
  frete_valor numeric(14,2),
  frete_moeda_id uuid references public.moeda (id) on delete set null,
  frete_pagamento public.tipo_frete_pagamento,
  free_time_dias smallint,
  free_time_contado_de text not null default 'descarga' check (free_time_contado_de in ('descarga','atracacao','saida_do_terminal')),
  free_time_conta_dia_base boolean not null default true,
  free_time_fim date,
  local_devolucao_vazio text,
  armazenagem_periodo_fim date,
  volumes integer,
  peso_bruto_kg numeric(14,3),
  cbm numeric(10,3),
  status public.status_embarque not null default 'a_reservar',
  bl_rascunho_aprovado boolean not null default false,
  bl_rascunho_aprovado_por uuid,
  bl_liberado boolean not null default false,
  bl_liberado_em date,
  rastreio_ativo boolean not null default false,
  rastreio_fonte_id uuid references public.fonte_dados (id) on delete set null,
  rastreio_id_externo text,
  rastreio_ultima_consulta timestamptz,
  rastreio_ultima_mudanca timestamptz,
  ultima_latitude numeric(9,6),
  ultima_longitude numeric(9,6),
  observacao text,
  rastreio_situacao text not null default 'desligado' check (rastreio_situacao in ('desligado','verificando','ativo','nao_encontrado','concluido')),
  rastreio_ativado_em timestamptz,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_embarque_processo_id_sequencia unique (processo_id, sequencia),
  constraint ck_embarque_datas check (etd is null or eta is null or etd <= eta)
);

comment on table public.embarque is
  'Um conhecimento de embarque (E127). Um processo costuma ter um embarque; pode ter mais em embarques parciais.';

create index if not exists idx_embarque_rastreio_ativo
  on public.embarque (rastreio_ativo) where rastreio_ativo;

create index if not exists idx_embarque_bl_master
  on public.embarque (bl_master);

create index if not exists idx_embarque_bl_house
  on public.embarque (bl_house);

create index if not exists idx_embarque_eta
  on public.embarque (eta);

drop trigger if exists a_fill_tenant_id on public.embarque;
create trigger a_fill_tenant_id
  before insert on public.embarque
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_embarque_updated_at on public.embarque;
create trigger trg_embarque_updated_at
  before update on public.embarque
  for each row execute function public.comex_marcar_atualizacao();

alter table public.embarque enable row level security;

drop policy if exists tenant_isolation_embarque on public.embarque;
create policy tenant_isolation_embarque on public.embarque
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists embarque_acesso on public.embarque;
create policy embarque_acesso on public.embarque
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.embarque from anon;
grant all on public.embarque to authenticated;
grant all on public.embarque to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
  v_etapa boolean;
begin
  -- cotacao_frete_id nasce na E167 (plano/contrato/fks_tardias.md), fora desta etapa.
  -- A etapa E167 (plano/contrato/fks_tardias.md) muda esta tabela; depois
  -- dela esta prova deixa de valer. Pergunta pelo nome da etapa por SQL
  -- dinamico: antes da E166a a funcao nem existe.
  v_etapa := false;
  if to_regclass('public.comentario') is not null
     and exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_fase_aplicada') then
    execute 'select public.comex_fase_aplicada(''F12'', ''E167'')' into v_etapa;
  end if;

  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'embarque'
     and column_name <> 'cotacao_frete_id';
  if v_cols <> 64 and not v_etapa then
    v_falhas := v_falhas || array['E127: embarque colunas: ' || v_cols || ', esperado 64'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'embarque';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E127: embarque politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.embarque', 'select') then
    v_falhas := v_falhas || array['E127: anon nao pode ler embarque'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
