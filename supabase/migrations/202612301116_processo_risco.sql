-- E124 - processo_risco: riscos do processo
-- F07, depende de E112 (processo_importacao) e E123 (ocorrencia); risco_catalogo_id aponta para a biblioteca de riscos.

create table if not exists public.processo_risco (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  risco_catalogo_id uuid not null,
  probabilidade smallint not null,
  impacto smallint not null,
  pontuacao smallint generated always as (probabilidade * impacto) stored,
  motivo_md text,
  mitigacao_md text,
  responsavel_id uuid,
  status public.status_risco not null default 'identificado',
  ocorrencia_id uuid references public.ocorrencia (id) on delete set null,
  revisado_em timestamptz,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_processo_risco_processo_id_risco_catalogo_id unique (processo_id, risco_catalogo_id),
  constraint ck_processo_risco_escala check (probabilidade between 1 and 5 and impacto between 1 and 5)
);

comment on table public.processo_risco is
  'Registro de riscos de um processo (E124). Nasce da biblioteca de riscos conforme modal, modalidade, produto e fornecedor.';

create index if not exists idx_processo_risco_processo_id
  on public.processo_risco (processo_id);

create index if not exists idx_processo_risco_status
  on public.processo_risco (status);

drop trigger if exists a_fill_tenant_id on public.processo_risco;
create trigger a_fill_tenant_id
  before insert on public.processo_risco
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_risco_updated_at on public.processo_risco;
create trigger trg_processo_risco_updated_at
  before update on public.processo_risco
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_risco enable row level security;

drop policy if exists tenant_isolation_processo_risco on public.processo_risco;
create policy tenant_isolation_processo_risco on public.processo_risco
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_risco_acesso on public.processo_risco;
create policy processo_risco_acesso on public.processo_risco
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_risco from anon;
grant all on public.processo_risco to authenticated;
grant all on public.processo_risco to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_risco'
     and is_generated = 'NEVER';
  if v_cols <> 17 then
    v_falhas := v_falhas || array['E124: processo_risco colunas: ' || v_cols || ', esperado 17'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_risco';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E124: processo_risco politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_risco', 'select') then
    v_falhas := v_falhas || array['E124: anon nao pode ler processo_risco'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
