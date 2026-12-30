-- E139 - declaracao_adicao: adicoes da declaracao
-- F08, depende de E138 (declaracao_importacao), E137 (licenca) e E030 (ncm).

create table if not exists public.declaracao_adicao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  declaracao_id uuid not null references public.declaracao_importacao (id) on delete cascade,
  numero smallint not null,
  ncm_id uuid not null references public.ncm (id) on delete restrict,
  fornecedor_id uuid references public.fornecedor_exterior (id) on delete set null,
  fabricante_fornecedor_id uuid references public.fornecedor_exterior (id) on delete set null,
  pais_origem_id uuid references public.pais (id) on delete set null,
  incoterm_codigo text,
  quantidade_estatistica numeric(18,4),
  peso_liquido_kg numeric(14,3),
  valor_aduaneiro_brl numeric(18,2),
  regime_ii text,
  aliq_ii numeric(8,4),
  valor_ii numeric(18,2),
  aliq_ipi numeric(8,4),
  valor_ipi numeric(18,2),
  aliq_pis numeric(8,4),
  valor_pis numeric(18,2),
  aliq_cofins numeric(8,4),
  valor_cofins numeric(18,2),
  valor_antidumping numeric(18,2),
  aliq_icms numeric(8,4),
  valor_icms numeric(18,2),
  valor_cbs numeric(18,2),
  valor_ibs numeric(18,2),
  licenca_id uuid references public.licenca (id) on delete set null,
  constraint uq_declaracao_adicao_declaracao_id_numero unique (declaracao_id, numero),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.declaracao_adicao is
  'Adicoes da DI ou itens da DUIMP agrupados por NCM e regime (E139).';

create index if not exists idx_declaracao_adicao_declaracao_id_numero
  on public.declaracao_adicao (declaracao_id, numero);

drop trigger if exists a_fill_tenant_id on public.declaracao_adicao;
create trigger a_fill_tenant_id
  before insert on public.declaracao_adicao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_declaracao_adicao_updated_at on public.declaracao_adicao;
create trigger trg_declaracao_adicao_updated_at
  before update on public.declaracao_adicao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.declaracao_adicao enable row level security;

drop policy if exists tenant_isolation_declaracao_adicao on public.declaracao_adicao;
create policy tenant_isolation_declaracao_adicao on public.declaracao_adicao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists declaracao_adicao_acesso on public.declaracao_adicao;
create policy declaracao_adicao_acesso on public.declaracao_adicao
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.declaracao_adicao from anon;
grant all on public.declaracao_adicao to authenticated;
grant all on public.declaracao_adicao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'declaracao_adicao';
  if v_cols <> 31 then
    v_falhas := v_falhas || array['E139: declaracao_adicao colunas: ' || v_cols || ', esperado 31'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'declaracao_adicao';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E139: declaracao_adicao politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.declaracao_adicao', 'select') then
    v_falhas := v_falhas || array['E139: anon nao pode ler declaracao_adicao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
