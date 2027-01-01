-- E135 - indice_frete: serie historica de frete
-- F08, depende de E095 (fonte_dados).

create table if not exists public.indice_frete (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  data date not null,
  valor numeric(14,2) not null,
  unidade text not null,
  rota text,
  fonte_id uuid references public.fonte_dados (id) on delete set null,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_indice_frete_codigo_data unique (codigo, data)
);

comment on table public.indice_frete is
  'Serie historica de indices publicos de frete, para saber se o momento e caro ou barato para embarcar (E135).';

drop trigger if exists a_fill_tenant_id on public.indice_frete;
create trigger a_fill_tenant_id
  before insert on public.indice_frete
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_indice_frete_updated_at on public.indice_frete;
create trigger trg_indice_frete_updated_at
  before update on public.indice_frete
  for each row execute function public.comex_marcar_atualizacao();

alter table public.indice_frete enable row level security;

drop policy if exists tenant_isolation_indice_frete on public.indice_frete;
create policy tenant_isolation_indice_frete on public.indice_frete
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists indice_frete_acesso on public.indice_frete;
create policy indice_frete_acesso on public.indice_frete
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.indice_frete from anon;
grant all on public.indice_frete to authenticated;
grant all on public.indice_frete to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'indice_frete';
  if v_cols <> 12 then
    v_falhas := v_falhas || array['E135: indice_frete colunas: ' || v_cols || ', esperado 12'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'indice_frete';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E135: indice_frete politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.indice_frete', 'select') then
    v_falhas := v_falhas || array['E135: anon nao pode ler indice_frete'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
