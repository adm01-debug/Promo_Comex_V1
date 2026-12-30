-- E116 - processo_marco: linha do tempo do processo
-- F07, depende de E111 (marco_tipo) e E112 (processo_importacao).

create table if not exists public.processo_marco (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  marco_tipo_id uuid not null references public.marco_tipo (id) on delete cascade,
  previsto_original timestamptz,
  previsto_atual timestamptz,
  realizado_em timestamptz,
  realizado_rastreio_em timestamptz,
  origem public.origem_marco not null default 'estimativa',
  observacao text,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_processo_marco_processo_id_marco_tipo_id unique (processo_id, marco_tipo_id)
);

comment on table public.processo_marco is
  'Linha do tempo do processo: previsto, replanejado e realizado de cada marco (E116). Dado digitado por pessoa nunca e sobrescrito pelo rastreio; o rastreio grava em campo proprio.';

create index if not exists idx_processo_marco_processo_id
  on public.processo_marco (processo_id);

create index if not exists idx_processo_marco_realizado_em
  on public.processo_marco (realizado_em);

drop trigger if exists a_fill_tenant_id on public.processo_marco;
create trigger a_fill_tenant_id
  before insert on public.processo_marco
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_marco_updated_at on public.processo_marco;
create trigger trg_processo_marco_updated_at
  before update on public.processo_marco
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_marco enable row level security;

drop policy if exists tenant_isolation_processo_marco on public.processo_marco;
create policy tenant_isolation_processo_marco on public.processo_marco
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_marco_acesso on public.processo_marco;
create policy processo_marco_acesso on public.processo_marco
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_marco from anon;
grant all on public.processo_marco to authenticated;
grant all on public.processo_marco to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_marco'
     and is_generated = 'NEVER';
  if v_cols <> 14 then
    v_falhas := v_falhas || array['E116: processo_marco colunas: ' || v_cols || ', esperado 14'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_marco';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E116: processo_marco politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_marco', 'select') then
    v_falhas := v_falhas || array['E116: anon nao pode ler processo_marco'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
