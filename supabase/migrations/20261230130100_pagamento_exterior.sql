-- E147 - Pagamento ao exterior
-- F10, depende de ['processo_importacao', 'pedido_exterior', 'embarque', 'fornecedor_exterior', 'parceiro', 'moeda', 'fornecedor_dado_bancario', 'processo_documento', 'anexo', 'contrato_cambio (E148)'].

create table if not exists public.pagamento_exterior (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  processo_id uuid references public.processo_importacao (id) on delete restrict,
  pedido_id uuid references public.pedido_exterior (id) on delete restrict,
  embarque_id uuid references public.embarque (id) on delete restrict,
  fornecedor_id uuid references public.fornecedor_exterior (id) on delete restrict,
  parceiro_id uuid references public.parceiro (id) on delete restrict,
  tipo public.tipo_pagamento_exterior not null,
  modalidade public.modalidade_pagamento_cambio not null default 'antecipado',
  percentual numeric(5,2),
  valor numeric(18,2) not null,
  valor_base_invoice numeric(18,2),
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  gatilho public.gatilho_pagamento,
  vencimento_previsto date,
  dado_bancario_id uuid references public.fornecedor_dado_bancario (id) on delete restrict,
  status public.status_pagamento not null default 'previsto',
  condicao_cumprida boolean not null default false,
  condicao_evidencia_id uuid references public.processo_documento (id) on delete set null,
  liberado_por uuid,
  liberado_em timestamptz,
  segundo_aprovador_id uuid,
  segundo_aprovado_em timestamptz,
  conta_conferida_no_envio_em timestamptz,
  contrato_cambio_id uuid references public.contrato_cambio (id) on delete set null,
  pago_em date,
  swift_anexo_id uuid references public.anexo (id) on delete set null,
  confirmado_em date,
  evento_solicitacao_id uuid,
  finance_conta_pagar_id uuid,
  observacao text,
  constraint uq_pagamento_exterior_codigo unique (codigo),
  constraint ck_pagamento_exterior_valor check (valor > 0),
  constraint ck_pagamento_exterior_favorecido check (fornecedor_id is not null or parceiro_id is not null),
  constraint ck_pagamento_exterior_percentual check (percentual is null or (percentual > 0 and percentual <= 100)),
  constraint ck_pagamento_exterior_segunda_aprovacao check (status not in ('liberado','cambio_fechado','enviado','confirmado_pelo_fornecedor') or segundo_aprovado_em is not null)
);

comment on table public.pagamento_exterior is
  'Remessa devida a fornecedor ou prestador no exterior. So libera com conta bancaria verificada e, em todo pagamento, com segunda aprovacao (D-14).';

create index if not exists idx_pagamento_exterior_processo_id
  on public.pagamento_exterior (processo_id);

create index if not exists idx_pagamento_exterior_status_venc
  on public.pagamento_exterior (status, vencimento_previsto);

create index if not exists idx_pagamento_exterior_pedido_id
  on public.pagamento_exterior (pedido_id);

drop trigger if exists a_fill_tenant_id on public.pagamento_exterior;
create trigger a_fill_tenant_id
  before insert on public.pagamento_exterior
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_pagamento_exterior_updated_at on public.pagamento_exterior;
create trigger trg_pagamento_exterior_updated_at
  before update on public.pagamento_exterior
  for each row execute function public.comex_marcar_atualizacao();

alter table public.pagamento_exterior enable row level security;

drop policy if exists tenant_isolation_pagamento_exterior on public.pagamento_exterior;
create policy tenant_isolation_pagamento_exterior on public.pagamento_exterior
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists pagamento_exterior_acesso on public.pagamento_exterior;
create policy pagamento_exterior_acesso on public.pagamento_exterior
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.pagamento_exterior from anon;
grant all on public.pagamento_exterior to authenticated;
grant all on public.pagamento_exterior to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'pagamento_exterior';
  if v_cols <> 37 then
    v_falhas := v_falhas || array['E147: pagamento_exterior colunas: ' || v_cols || ', esperado 37'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'pagamento_exterior';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E147: pagamento_exterior politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.pagamento_exterior', 'select') then
    v_falhas := v_falhas || array['E147: anon nao pode ler pagamento_exterior'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
