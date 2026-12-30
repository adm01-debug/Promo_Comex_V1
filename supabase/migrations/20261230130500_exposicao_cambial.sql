-- E151 - Exposicao cambial diaria
-- F10, depende de ['empresa', 'moeda'].

create table if not exists public.exposicao_cambial (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  data date not null,
  empresa_id uuid not null references public.empresa (id) on delete restrict,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  valor_em_aberto numeric(18,2) not null,
  valor_protegido numeric(18,2) not null default 0,
  taxa_media_orcada numeric(14,6),
  taxa_do_dia numeric(14,6),
  variacao_brl numeric(18,2) generated always as (round((valor_em_aberto - valor_protegido) * (coalesce(taxa_do_dia, 0) - coalesce(taxa_media_orcada, 0)), 2)) stored,
  constraint uq_exposicao_cambial unique (data, empresa_id, moeda_id),
  constraint ck_exposicao_cambial_protegido check (valor_protegido >= 0 and valor_protegido <= valor_em_aberto)
);

comment on table public.exposicao_cambial is
  'Fotografia diaria do quanto a empresa deve em moeda estrangeira e a que taxa cada parcela foi orcada.';

create index if not exists idx_exposicao_cambial_data
  on public.exposicao_cambial (data desc);

drop trigger if exists a_fill_tenant_id on public.exposicao_cambial;
create trigger a_fill_tenant_id
  before insert on public.exposicao_cambial
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_exposicao_cambial_updated_at on public.exposicao_cambial;
create trigger trg_exposicao_cambial_updated_at
  before update on public.exposicao_cambial
  for each row execute function public.comex_marcar_atualizacao();

alter table public.exposicao_cambial enable row level security;

drop policy if exists tenant_isolation_exposicao_cambial on public.exposicao_cambial;
create policy tenant_isolation_exposicao_cambial on public.exposicao_cambial
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists exposicao_cambial_acesso on public.exposicao_cambial;
create policy exposicao_cambial_acesso on public.exposicao_cambial
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.exposicao_cambial from anon;
grant all on public.exposicao_cambial to authenticated;
grant all on public.exposicao_cambial to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'exposicao_cambial';
  if v_cols <> 12 then
    v_falhas := v_falhas || array['E151: exposicao_cambial colunas: ' || v_cols || ', esperado 12'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'exposicao_cambial';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E151: exposicao_cambial politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.exposicao_cambial', 'select') then
    v_falhas := v_falhas || array['E151: anon nao pode ler exposicao_cambial'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
