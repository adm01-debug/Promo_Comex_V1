-- E131 - cotacao_frete: proposta de frete do agente
-- F08, depende de E112 (processo_importacao), E064 (incoterm), E066 (moeda), E059 (tipo_conteiner), E035 (anexo) e E060 (local_logistico).

create table if not exists public.cotacao_frete (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  processo_id uuid references public.processo_importacao (id) on delete cascade,
  simulacao_id uuid,
  parceiro_id uuid not null references public.parceiro (id) on delete restrict,
  modal public.modal not null,
  origem_id uuid not null references public.local_logistico (id) on delete restrict,
  destino_id uuid not null references public.local_logistico (id) on delete restrict,
  incoterm_id uuid references public.incoterm (id) on delete set null,
  tipo_conteiner_id uuid references public.tipo_conteiner (id) on delete set null,
  quantidade_conteineres smallint,
  cbm numeric(10,3),
  peso_kg numeric(12,2),
  frete_valor numeric(14,2) not null,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  taxas_origem jsonb not null default '[]'::jsonb,
  taxas_destino jsonb not null default '[]'::jsonb,
  total_usd numeric(14,2),
  armador_id uuid references public.parceiro (id) on delete set null,
  servico text,
  transit_time_dias smallint,
  com_transbordo boolean,
  free_time_dias smallint,
  frete_pagamento public.tipo_frete_pagamento,
  inclui_seguro boolean not null default false,
  valida_ate date,
  recebida_em date not null,
  anexo_id uuid references public.anexo (id) on delete set null,
  escolhida boolean not null default false,
  motivo_escolha text,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_cotacao_frete_codigo unique (codigo),
  constraint ck_cotacao_frete_taxas check (jsonb_typeof(taxas_origem) = 'array' and jsonb_typeof(taxas_destino) = 'array')
);

comment on table public.cotacao_frete is
  'Proposta de frete de um agente de carga (E131). Varias propostas para a mesma rota sao comparadas lado a lado pelo total.';

create index if not exists idx_cotacao_frete_processo_id
  on public.cotacao_frete (processo_id);

create index if not exists idx_cotacao_frete_origem_id_destino_id_recebida_em
  on public.cotacao_frete (origem_id, destino_id, recebida_em desc);

drop trigger if exists a_fill_tenant_id on public.cotacao_frete;
create trigger a_fill_tenant_id
  before insert on public.cotacao_frete
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_cotacao_frete_updated_at on public.cotacao_frete;
create trigger trg_cotacao_frete_updated_at
  before update on public.cotacao_frete
  for each row execute function public.comex_marcar_atualizacao();

alter table public.cotacao_frete enable row level security;

drop policy if exists tenant_isolation_cotacao_frete on public.cotacao_frete;
create policy tenant_isolation_cotacao_frete on public.cotacao_frete
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists cotacao_frete_acesso on public.cotacao_frete;
create policy cotacao_frete_acesso on public.cotacao_frete
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.cotacao_frete from anon;
grant all on public.cotacao_frete to authenticated;
grant all on public.cotacao_frete to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'cotacao_frete';
  if v_cols <> 35 then
    v_falhas := v_falhas || array['E131: cotacao_frete colunas: ' || v_cols || ', esperado 35'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'cotacao_frete';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E131: cotacao_frete politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.cotacao_frete', 'select') then
    v_falhas := v_falhas || array['E131: anon nao pode ler cotacao_frete'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
