-- E154 - Fechamento do processo
-- F10, depende de ['processo_importacao'].

create table if not exists public.fechamento_processo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete restrict,
  fechado_em timestamptz not null default now(),
  fechado_por uuid not null,
  custo_previsto_brl numeric(18,2),
  custo_realizado_brl numeric(18,2),
  variacao_pct numeric(8,2),
  taxa_cambio_media numeric(14,6),
  fator_nacionalizacao numeric(8,4),
  tributos_brl numeric(18,2),
  tributos_recuperaveis_brl numeric(18,2),
  custo_logistico_brl numeric(18,2),
  custos_extras_brl numeric(18,2),
  economia_vs_nacional_brl numeric(18,2),
  economia_vs_nacional_pct numeric(8,2),
  lead_time_total_dias integer,
  lead_time_por_etapa jsonb not null default '{}'::jsonb,
  memoria jsonb not null default '{}'::jsonb,
  licoes_md text,
  constraint uq_fechamento_processo unique (processo_id),
  constraint ck_fechamento_processo_lead check (lead_time_total_dias is null or lead_time_total_dias >= 0)
);

comment on table public.fechamento_processo is
  'Fotografia final do processo: custo total, custo por unidade, previsto contra realizado e economia contra a compra nacional.';

create index if not exists idx_fechamento_processo_fechado_em
  on public.fechamento_processo (fechado_em desc);

drop trigger if exists a_fill_tenant_id on public.fechamento_processo;
create trigger a_fill_tenant_id
  before insert on public.fechamento_processo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_fechamento_processo_updated_at on public.fechamento_processo;
create trigger trg_fechamento_processo_updated_at
  before update on public.fechamento_processo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fechamento_processo enable row level security;

drop policy if exists tenant_isolation_fechamento_processo on public.fechamento_processo;
create policy tenant_isolation_fechamento_processo on public.fechamento_processo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fechamento_processo_acesso on public.fechamento_processo;
create policy fechamento_processo_acesso on public.fechamento_processo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.fechamento_processo from anon;
grant all on public.fechamento_processo to authenticated;
grant all on public.fechamento_processo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'fechamento_processo';
  if v_cols <> 22 then
    v_falhas := v_falhas || array['E154: fechamento_processo colunas: ' || v_cols || ', esperado 22'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'fechamento_processo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E154: fechamento_processo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.fechamento_processo', 'select') then
    v_falhas := v_falhas || array['E154: anon nao pode ler fechamento_processo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
