-- E108 - cobertura_fonte: o que cada fonte cobre
-- F07, depende de E091 (fonte_dados) e E095 (importador_nacional).

create table if not exists public.cobertura_fonte (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  fonte_id uuid not null references public.fonte_dados (id) on delete cascade,
  importador_id uuid references public.importador_nacional (id) on delete cascade,
  periodo_inicio date,
  periodo_fim date,
  data_corte date,
  registros integer not null default 0,
  fornecedores_distintos integer,
  pct_com_valor numeric(5,2),
  pct_com_exportador numeric(5,2),
  pct_com_ncm8 numeric(5,2),
  cobre_aereo boolean,
  calculada_em timestamptz not null default now(),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_cobertura_fonte_fonte_id_importador_id unique (fonte_id, importador_id),
  constraint ck_cobertura_fonte_pct check (
    (pct_com_valor is null or pct_com_valor between 0 and 100)
    and (pct_com_exportador is null or pct_com_exportador between 0 and 100)
    and (pct_com_ncm8 is null or pct_com_ncm8 between 0 and 100))
);

comment on table public.cobertura_fonte is
  'Retrato do que cada fonte cobre para cada importador: periodo, data de corte e quantos registros tem valor (E108). Mostra as lacunas antes que alguem conclua errado.';

create index if not exists idx_cobertura_fonte_fonte_id
  on public.cobertura_fonte (fonte_id);

create index if not exists idx_cobertura_fonte_importador_id
  on public.cobertura_fonte (importador_id);

drop trigger if exists a_fill_tenant_id on public.cobertura_fonte;
create trigger a_fill_tenant_id
  before insert on public.cobertura_fonte
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_cobertura_fonte_updated_at on public.cobertura_fonte;
create trigger trg_cobertura_fonte_updated_at
  before update on public.cobertura_fonte
  for each row execute function public.comex_marcar_atualizacao();

alter table public.cobertura_fonte enable row level security;

drop policy if exists tenant_isolation_cobertura_fonte on public.cobertura_fonte;
create policy tenant_isolation_cobertura_fonte on public.cobertura_fonte
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists cobertura_fonte_acesso on public.cobertura_fonte;
create policy cobertura_fonte_acesso on public.cobertura_fonte
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.cobertura_fonte from anon;
grant all on public.cobertura_fonte to authenticated;
grant all on public.cobertura_fonte to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'cobertura_fonte'
     and is_generated = 'NEVER';
  if v_cols <> 18 then
    v_falhas := v_falhas || array['E108: cobertura_fonte colunas: ' || v_cols || ', esperado 18'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'cobertura_fonte';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E108: cobertura_fonte politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.cobertura_fonte', 'select') then
    v_falhas := v_falhas || array['E108: anon nao pode ler cobertura_fonte'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
