-- E128 - conteiner: os conteineres do embarque
-- F08, depende de E127 (embarque) e E059 (tipo_conteiner).

create table if not exists public.conteiner (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  embarque_id uuid not null references public.embarque (id) on delete cascade,
  numero text not null,
  tipo_conteiner_id uuid not null references public.tipo_conteiner (id) on delete restrict,
  lacre text,
  peso_bruto_kg numeric(12,2),
  vgm_kg numeric(12,2),
  volumes integer,
  status public.status_conteiner not null default 'previsto',
  data_descarga date,
  data_saida_terminal date,
  data_entrega date,
  data_devolucao_vazio date,
  free_time_fim date,
  dias_excedidos integer,
  tarifa_dia numeric(12,2),
  tarifa_moeda_id uuid references public.moeda (id) on delete set null,
  avariado boolean not null default false,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_conteiner_embarque_id_numero unique (embarque_id, numero),
  constraint ck_conteiner_numero check (numero ~ '^[A-Z]{4}[0-9]{7}$')
);

comment on table public.conteiner is
  'Conteineres do embarque (E128). O numero tem 4 letras e 7 digitos, conferido pela funcao validar_numero_conteiner.';

create index if not exists idx_conteiner_free_time_fim
  on public.conteiner (free_time_fim) where data_devolucao_vazio is null;

create index if not exists idx_conteiner_numero
  on public.conteiner (numero);

drop trigger if exists a_fill_tenant_id on public.conteiner;
create trigger a_fill_tenant_id
  before insert on public.conteiner
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_conteiner_updated_at on public.conteiner;
create trigger trg_conteiner_updated_at
  before update on public.conteiner
  for each row execute function public.comex_marcar_atualizacao();

alter table public.conteiner enable row level security;

drop policy if exists tenant_isolation_conteiner on public.conteiner;
create policy tenant_isolation_conteiner on public.conteiner
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists conteiner_acesso on public.conteiner;
create policy conteiner_acesso on public.conteiner
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.conteiner from anon;
grant all on public.conteiner to authenticated;
grant all on public.conteiner to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'conteiner';
  if v_cols <> 23 then
    v_falhas := v_falhas || array['E128: conteiner colunas: ' || v_cols || ', esperado 23'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'conteiner';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E128: conteiner politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.conteiner', 'select') then
    v_falhas := v_falhas || array['E128: anon nao pode ler conteiner'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
