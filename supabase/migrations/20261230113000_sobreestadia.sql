-- E130 - sobreestadia: demurrage, detention e armazenagem
-- F08, depende de E112 (processo_importacao), E127 (embarque) e E128 (conteiner).

create table if not exists public.sobreestadia (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  embarque_id uuid references public.embarque (id) on delete set null,
  conteiner_id uuid references public.conteiner (id) on delete set null,
  tipo public.tipo_cobranca_sobreestadia not null,
  inicio date not null,
  fim date,
  dias integer,
  tarifa_dia numeric(12,2),
  moeda_id uuid references public.moeda (id) on delete set null,
  valor_previsto numeric(14,2),
  valor_cobrado numeric(14,2),
  contestada boolean not null default false,
  motivo_md text,
  custo_lancamento_id uuid,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_sobreestadia_periodo check (fim is null or inicio <= fim)
);

comment on table public.sobreestadia is
  'Cobrancas de demurrage, detention e armazenagem, previstas e efetivas, por conteiner ou por embarque (E130).';

drop trigger if exists a_fill_tenant_id on public.sobreestadia;
create trigger a_fill_tenant_id
  before insert on public.sobreestadia
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_sobreestadia_updated_at on public.sobreestadia;
create trigger trg_sobreestadia_updated_at
  before update on public.sobreestadia
  for each row execute function public.comex_marcar_atualizacao();

alter table public.sobreestadia enable row level security;

drop policy if exists tenant_isolation_sobreestadia on public.sobreestadia;
create policy tenant_isolation_sobreestadia on public.sobreestadia
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists sobreestadia_acesso on public.sobreestadia;
create policy sobreestadia_acesso on public.sobreestadia
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.sobreestadia from anon;
grant all on public.sobreestadia to authenticated;
grant all on public.sobreestadia to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'sobreestadia';
  if v_cols <> 20 then
    v_falhas := v_falhas || array['E130: sobreestadia colunas: ' || v_cols || ', esperado 20'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'sobreestadia';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E130: sobreestadia politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.sobreestadia', 'select') then
    v_falhas := v_falhas || array['E130: anon nao pode ler sobreestadia'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
