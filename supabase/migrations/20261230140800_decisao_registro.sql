-- E165 - Registro de decisao
-- F11, depende de .

create table if not exists public.decisao_registro (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  tipo text not null,
  titulo text not null,
  contexto_md text not null,
  opcoes_md text not null,
  decisao_md text not null,
  consequencias_md text,
  decidida_por text not null,
  decidida_em date not null,
  revisar_em date,
  substitui_id uuid references public.decisao_registro (id) on delete set null,
  entidade_tipo text,
  entidade_id uuid,
  status text not null default 'vigente',
  constraint uq_decisao_registro_codigo unique (codigo),
  constraint ck_decisao_registro_tipo check (tipo in ('negocio','operacao','fiscal','arquitetura','fornecedor')),
  constraint ck_decisao_registro_status check (status in ('proposta','vigente','substituida','revogada')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.decisao_registro is
  'Decisao de negocio ou de arquitetura com contexto, opcoes e motivo.';

create index if not exists idx_decisao_registro_status
  on public.decisao_registro (status);

create index if not exists idx_decisao_registro_entidade
  on public.decisao_registro (entidade_tipo, entidade_id);

drop trigger if exists a_fill_tenant_id on public.decisao_registro;
create trigger a_fill_tenant_id
  before insert on public.decisao_registro
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_decisao_registro_updated_at on public.decisao_registro;
create trigger trg_decisao_registro_updated_at
  before update on public.decisao_registro
  for each row execute function public.comex_marcar_atualizacao();

alter table public.decisao_registro enable row level security;

drop policy if exists tenant_isolation_decisao_registro on public.decisao_registro;
create policy tenant_isolation_decisao_registro on public.decisao_registro
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists decisao_registro_acesso on public.decisao_registro;
create policy decisao_registro_acesso on public.decisao_registro
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.decisao_registro from anon;
grant all on public.decisao_registro to authenticated;
grant all on public.decisao_registro to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'decisao_registro';
  if v_cols <> 20 then
    v_falhas := v_falhas || array['E165: decisao_registro colunas: ' || v_cols || ', esperado 20'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'decisao_registro';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E165: decisao_registro politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.decisao_registro', 'select') then
    v_falhas := v_falhas || array['E165: anon nao pode ler decisao_registro'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
