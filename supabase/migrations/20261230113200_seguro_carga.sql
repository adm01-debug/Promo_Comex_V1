-- E132 - seguro_carga: apolice da carga
-- F08, depende de E112 (processo_importacao) e E066 (moeda).

create table if not exists public.seguro_carga (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  seguradora_id uuid references public.parceiro (id) on delete set null,
  contratado_por text not null check (contratado_por in ('empresa','fornecedor','agente_carga','trading')),
  apolice text,
  averbacao text,
  cobertura public.cobertura_seguro,
  valor_segurado numeric(18,2),
  moeda_id uuid references public.moeda (id) on delete set null,
  premio numeric(14,2),
  vigencia_inicio date,
  vigencia_fim date,
  cobre_porta_a_porta boolean,
  franquia_md text,
  anexo_id uuid references public.anexo (id) on delete set null,
  sinistro_aberto boolean not null default false,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_seguro_carga_vigencia check (vigencia_inicio is null or vigencia_fim is null or vigencia_inicio <= vigencia_fim)
);

comment on table public.seguro_carga is
  'Seguro da carga do processo (E132).';

drop trigger if exists a_fill_tenant_id on public.seguro_carga;
create trigger a_fill_tenant_id
  before insert on public.seguro_carga
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_seguro_carga_updated_at on public.seguro_carga;
create trigger trg_seguro_carga_updated_at
  before update on public.seguro_carga
  for each row execute function public.comex_marcar_atualizacao();

alter table public.seguro_carga enable row level security;

drop policy if exists tenant_isolation_seguro_carga on public.seguro_carga;
create policy tenant_isolation_seguro_carga on public.seguro_carga
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists seguro_carga_acesso on public.seguro_carga;
create policy seguro_carga_acesso on public.seguro_carga
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.seguro_carga from anon;
grant all on public.seguro_carga to authenticated;
grant all on public.seguro_carga to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'seguro_carga';
  if v_cols <> 21 then
    v_falhas := v_falhas || array['E132: seguro_carga colunas: ' || v_cols || ', esperado 21'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'seguro_carga';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E132: seguro_carga politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.seguro_carga', 'select') then
    v_falhas := v_falhas || array['E132: anon nao pode ler seguro_carga'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
