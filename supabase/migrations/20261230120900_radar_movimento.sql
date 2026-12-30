-- E145 - radar_movimento: consumo do limite do Radar
-- F08, depende de E007 (empresa), E112 (processo_importacao) e E138 (declaracao_importacao).

create table if not exists public.radar_movimento (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  empresa_id uuid not null references public.empresa (id) on delete cascade,
  processo_id uuid references public.processo_importacao (id) on delete set null,
  declaracao_id uuid references public.declaracao_importacao (id) on delete set null,
  data_referencia date not null,
  valor_usd numeric(18,2) not null,
  previsto boolean not null default true,
  observacao text,
  constraint ck_radar_movimento_valor check (valor_usd >= 0),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.radar_movimento is
  'Consumo do limite do Radar por operacao, na janela movel de seis meses de calendario (E145). Regra da IN RFB 1.984/2020, art. 17: conta o valor aduaneiro em dolar das declaracoes registradas; vale para a importacao direta, para o adquirente na conta e ordem e para o encomendante na encomenda; importacao sem cobertura cambial nao conta. O limite e da pessoa juridica: matriz e filiais somam.';

create index if not exists idx_radar_movimento_empresa_id_data_referencia
  on public.radar_movimento (empresa_id, data_referencia);

drop trigger if exists a_fill_tenant_id on public.radar_movimento;
create trigger a_fill_tenant_id
  before insert on public.radar_movimento
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_radar_movimento_updated_at on public.radar_movimento;
create trigger trg_radar_movimento_updated_at
  before update on public.radar_movimento
  for each row execute function public.comex_marcar_atualizacao();

alter table public.radar_movimento enable row level security;

drop policy if exists tenant_isolation_radar_movimento on public.radar_movimento;
create policy tenant_isolation_radar_movimento on public.radar_movimento
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists radar_movimento_acesso on public.radar_movimento;
create policy radar_movimento_acesso on public.radar_movimento
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.radar_movimento from anon;
grant all on public.radar_movimento to authenticated;
grant all on public.radar_movimento to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'radar_movimento';
  if v_cols <> 13 then
    v_falhas := v_falhas || array['E145: radar_movimento colunas: ' || v_cols || ', esperado 13'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'radar_movimento';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E145: radar_movimento politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.radar_movimento', 'select') then
    v_falhas := v_falhas || array['E145: anon nao pode ler radar_movimento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
