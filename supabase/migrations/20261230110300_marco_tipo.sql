-- E111 - marco_tipo: catalogo dos marcos
-- F07, depende de E017 (tenants), E018 (RLS) e E109 (kanban_etapa).

create table if not exists public.marco_tipo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  nome text not null,
  nome_en text not null,
  ordem smallint not null,
  etapa_codigo text not null,
  vem_do_rastreio boolean not null default false,
  evento_rastreio_codigo text,
  obrigatorio boolean not null default true,
  aplica_modais text[] not null default '{}'::text[],
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_marco_tipo_codigo unique (codigo)
);

comment on table public.marco_tipo is
  'Catalogo dos marcos de uma importacao, em portugues e ingles, na ordem em que acontecem (E111). A lista completa esta na secao 4 do manual.';

create index if not exists idx_marco_tipo_ordem
  on public.marco_tipo (ordem);

create index if not exists idx_marco_tipo_etapa_codigo
  on public.marco_tipo (etapa_codigo);

drop trigger if exists a_fill_tenant_id on public.marco_tipo;
create trigger a_fill_tenant_id
  before insert on public.marco_tipo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_marco_tipo_updated_at on public.marco_tipo;
create trigger trg_marco_tipo_updated_at
  before update on public.marco_tipo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.marco_tipo enable row level security;

drop policy if exists tenant_isolation_marco_tipo on public.marco_tipo;
create policy tenant_isolation_marco_tipo on public.marco_tipo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists marco_tipo_acesso on public.marco_tipo;
create policy marco_tipo_acesso on public.marco_tipo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.marco_tipo from anon;
grant all on public.marco_tipo to authenticated;
grant all on public.marco_tipo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'marco_tipo'
     and is_generated = 'NEVER';
  if v_cols <> 15 then
    v_falhas := v_falhas || array['E111: marco_tipo colunas: ' || v_cols || ', esperado 15'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'marco_tipo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E111: marco_tipo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.marco_tipo', 'select') then
    v_falhas := v_falhas || array['E111: anon nao pode ler marco_tipo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
