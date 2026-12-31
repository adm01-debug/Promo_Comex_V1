-- E159 - Biblioteca de riscos
-- F11, depende de regra_alerta (E163).

create table if not exists public.risco_catalogo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  categoria public.categoria_risco not null,
  etapa_codigo text,
  titulo text not null,
  como_acontece_md text not null,
  sinal_de_alerta_md text not null,
  mitigacao_md text not null,
  controle_no_sistema_md text,
  probabilidade_padrao smallint not null,
  impacto_padrao smallint not null,
  aplica_modais text[] not null default '{}',
  aplica_modalidades text[] not null default '{}',
  aplica_quando jsonb not null default '{}',
  regra_alerta_id uuid references public.regra_alerta (id) on delete set null,
  fonte_url text,
  ativo boolean not null default true,
  constraint uq_risco_catalogo_codigo unique (codigo),
  constraint ck_risco_catalogo_probabilidade check (probabilidade_padrao between 1 and 5),
  constraint ck_risco_catalogo_impacto check (impacto_padrao between 1 and 5),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.risco_catalogo is
  'Biblioteca de riscos da importacao, com sinal, mitigacao e controle no sistema.';

create index if not exists idx_risco_catalogo_categoria
  on public.risco_catalogo (categoria);

create index if not exists idx_risco_catalogo_etapa
  on public.risco_catalogo (etapa_codigo);

drop trigger if exists a_fill_tenant_id on public.risco_catalogo;
create trigger a_fill_tenant_id
  before insert on public.risco_catalogo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_risco_catalogo_updated_at on public.risco_catalogo;
create trigger trg_risco_catalogo_updated_at
  before update on public.risco_catalogo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.risco_catalogo enable row level security;

drop policy if exists tenant_isolation_risco_catalogo on public.risco_catalogo;
create policy tenant_isolation_risco_catalogo on public.risco_catalogo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists risco_catalogo_acesso on public.risco_catalogo;
create policy risco_catalogo_acesso on public.risco_catalogo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.risco_catalogo from anon;
grant all on public.risco_catalogo to authenticated;
grant all on public.risco_catalogo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'risco_catalogo';
  if v_cols <> 22 then
    v_falhas := v_falhas || array['E159: risco_catalogo colunas: ' || v_cols || ', esperado 22'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'risco_catalogo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E159: risco_catalogo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.risco_catalogo', 'select') then
    v_falhas := v_falhas || array['E159: anon nao pode ler risco_catalogo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
