-- E140 - exigencia_fiscal: exigencias da fiscalizacao
-- F08, depende de E138 (declaracao_importacao) e E123 (ocorrencia).

create table if not exists public.exigencia_fiscal (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  declaracao_id uuid not null references public.declaracao_importacao (id) on delete cascade,
  aberta_em timestamptz not null default now(),
  descricao_md text not null,
  tipo text check (tipo in ('documento','classificacao','valoracao','origem','licenca','conferencia_fisica','laudo','outro')),
  prazo date,
  status public.status_exigencia not null default 'aberta',
  resposta_md text,
  atendida_em timestamptz,
  multa_brl numeric(14,2),
  ocorrencia_id uuid references public.ocorrencia (id) on delete set null,
  constraint ck_exigencia_fiscal_atendimento check (status not in ('atendida','prorrogada','convertida_em_multa') or atendida_em is not null),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.exigencia_fiscal is
  'Exigencias feitas pela fiscalizacao durante o despacho (E140).';

create index if not exists idx_exigencia_fiscal_declaracao_id
  on public.exigencia_fiscal (declaracao_id);

create index if not exists idx_exigencia_fiscal_status_prazo
  on public.exigencia_fiscal (status, prazo);

drop trigger if exists a_fill_tenant_id on public.exigencia_fiscal;
create trigger a_fill_tenant_id
  before insert on public.exigencia_fiscal
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_exigencia_fiscal_updated_at on public.exigencia_fiscal;
create trigger trg_exigencia_fiscal_updated_at
  before update on public.exigencia_fiscal
  for each row execute function public.comex_marcar_atualizacao();

alter table public.exigencia_fiscal enable row level security;

drop policy if exists tenant_isolation_exigencia_fiscal on public.exigencia_fiscal;
create policy tenant_isolation_exigencia_fiscal on public.exigencia_fiscal
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists exigencia_fiscal_acesso on public.exigencia_fiscal;
create policy exigencia_fiscal_acesso on public.exigencia_fiscal
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.exigencia_fiscal from anon;
grant all on public.exigencia_fiscal to authenticated;
grant all on public.exigencia_fiscal to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'exigencia_fiscal';
  if v_cols <> 16 then
    v_falhas := v_falhas || array['E140: exigencia_fiscal colunas: ' || v_cols || ', esperado 16'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'exigencia_fiscal';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E140: exigencia_fiscal politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.exigencia_fiscal', 'select') then
    v_falhas := v_falhas || array['E140: anon nao pode ler exigencia_fiscal'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
