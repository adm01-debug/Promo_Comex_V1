-- E137 - licenca: licencas e anuencias de um processo
-- F08, depende de E112 (processo_importacao), E119 (processo_item), E035 (anexo) e E055 (ncm_exigencia).

create table if not exists public.licenca (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  processo_item_id uuid references public.processo_item (id) on delete cascade,
  ncm_exigencia_id uuid references public.ncm_exigencia (id) on delete set null,
  tipo public.tipo_licenca not null,
  orgao_id uuid not null references public.orgao_anuente (id) on delete restrict,
  numero text,
  solicitada_em date,
  deferida_em date,
  valida_ate date,
  valida_para_embarque_ate date,
  status public.status_licenca not null default 'a_solicitar',
  bloqueia_embarque boolean not null default false,
  custo_brl numeric(12,2),
  exigencia_md text,
  responsavel_parceiro_id uuid references public.parceiro (id) on delete set null,
  anexo_id uuid references public.anexo (id) on delete set null,
  constraint ck_licenca_datas check (solicitada_em is null or deferida_em is null or solicitada_em <= deferida_em),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.licenca is
  'Licencas e anuencias de um processo (E137). O verificador de conformidade cria as linhas a partir de ncm_exigencia; ninguem precisa lembrar.';

create index if not exists idx_licenca_processo_id
  on public.licenca (processo_id);

create index if not exists idx_licenca_status
  on public.licenca (status);

create index if not exists idx_licenca_valida_ate
  on public.licenca (valida_ate);

drop trigger if exists a_fill_tenant_id on public.licenca;
create trigger a_fill_tenant_id
  before insert on public.licenca
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_licenca_updated_at on public.licenca;
create trigger trg_licenca_updated_at
  before update on public.licenca
  for each row execute function public.comex_marcar_atualizacao();

alter table public.licenca enable row level security;

drop policy if exists tenant_isolation_licenca on public.licenca;
create policy tenant_isolation_licenca on public.licenca
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists licenca_acesso on public.licenca;
create policy licenca_acesso on public.licenca
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.licenca from anon;
grant all on public.licenca to authenticated;
grant all on public.licenca to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'licenca';
  if v_cols <> 22 then
    v_falhas := v_falhas || array['E137: licenca colunas: ' || v_cols || ', esperado 22'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'licenca';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E137: licenca politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.licenca', 'select') then
    v_falhas := v_falhas || array['E137: anon nao pode ler licenca'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
