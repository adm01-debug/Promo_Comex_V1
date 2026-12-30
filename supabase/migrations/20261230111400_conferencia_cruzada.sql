-- E122 - conferencia_cruzada: auditoria pedido x documentos
-- F07, depende de E112 (processo_importacao).

create table if not exists public.conferencia_cruzada (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  executada_em timestamptz not null default now(),
  executada_por uuid,
  campo text not null,
  item_ref text,
  valor_pedido text,
  valor_proforma text,
  valor_invoice text,
  valor_packing text,
  valor_bl text,
  valor_declaracao text,
  valor_pago text,
  confere boolean not null,
  tolerancia_aplicada text,
  gravidade public.severidade,
  resolvido boolean not null default false,
  resolucao text,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_conferencia_cruzada_gravidade check (confere or gravidade is not null)
);

comment on table public.conferencia_cruzada is
  'Resultado da auditoria entre pedido, proforma, invoice, packing list, BL, declaracao e pagamentos (E122). Um registro por campo comparado.';

create index if not exists idx_conferencia_cruzada_processo_id_confere
  on public.conferencia_cruzada (processo_id, confere);

drop trigger if exists a_fill_tenant_id on public.conferencia_cruzada;
create trigger a_fill_tenant_id
  before insert on public.conferencia_cruzada
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_conferencia_cruzada_updated_at on public.conferencia_cruzada;
create trigger trg_conferencia_cruzada_updated_at
  before update on public.conferencia_cruzada
  for each row execute function public.comex_marcar_atualizacao();

alter table public.conferencia_cruzada enable row level security;

drop policy if exists tenant_isolation_conferencia_cruzada on public.conferencia_cruzada;
create policy tenant_isolation_conferencia_cruzada on public.conferencia_cruzada
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists conferencia_cruzada_acesso on public.conferencia_cruzada;
create policy conferencia_cruzada_acesso on public.conferencia_cruzada
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.conferencia_cruzada from anon;
grant all on public.conferencia_cruzada to authenticated;
grant all on public.conferencia_cruzada to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'conferencia_cruzada'
     and is_generated = 'NEVER';
  if v_cols <> 23 then
    v_falhas := v_falhas || array['E122: conferencia_cruzada colunas: ' || v_cols || ', esperado 23'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'conferencia_cruzada';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E122: conferencia_cruzada politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.conferencia_cruzada', 'select') then
    v_falhas := v_falhas || array['E122: anon nao pode ler conferencia_cruzada'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
