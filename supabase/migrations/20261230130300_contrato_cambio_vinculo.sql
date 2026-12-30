-- E149 - Vinculo contrato x pagamento
-- F10, depende de ['contrato_cambio (E148)', 'pagamento_exterior (E147)'].

create table if not exists public.contrato_cambio_vinculo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  contrato_id uuid not null references public.contrato_cambio (id) on delete cascade,
  pagamento_id uuid not null references public.pagamento_exterior (id) on delete cascade,
  valor_moeda numeric(18,2) not null,
  constraint uq_contrato_cambio_vinculo unique (contrato_id, pagamento_id),
  constraint ck_contrato_cambio_vinculo_valor check (valor_moeda > 0)
);

comment on table public.contrato_cambio_vinculo is
  'Quanto de cada contrato de cambio paga cada remessa ao exterior.';

create index if not exists idx_contrato_cambio_vinculo_pagamento
  on public.contrato_cambio_vinculo (pagamento_id);

drop trigger if exists a_fill_tenant_id on public.contrato_cambio_vinculo;
create trigger a_fill_tenant_id
  before insert on public.contrato_cambio_vinculo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_contrato_cambio_vinculo_updated_at on public.contrato_cambio_vinculo;
create trigger trg_contrato_cambio_vinculo_updated_at
  before update on public.contrato_cambio_vinculo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.contrato_cambio_vinculo enable row level security;

drop policy if exists tenant_isolation_contrato_cambio_vinculo on public.contrato_cambio_vinculo;
create policy tenant_isolation_contrato_cambio_vinculo on public.contrato_cambio_vinculo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists contrato_cambio_vinculo_acesso on public.contrato_cambio_vinculo;
create policy contrato_cambio_vinculo_acesso on public.contrato_cambio_vinculo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.contrato_cambio_vinculo from anon;
grant all on public.contrato_cambio_vinculo to authenticated;
grant all on public.contrato_cambio_vinculo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'contrato_cambio_vinculo';
  if v_cols <> 7 then
    v_falhas := v_falhas || array['E149: contrato_cambio_vinculo colunas: ' || v_cols || ', esperado 7'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'contrato_cambio_vinculo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E149: contrato_cambio_vinculo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.contrato_cambio_vinculo', 'select') then
    v_falhas := v_falhas || array['E149: anon nao pode ler contrato_cambio_vinculo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
