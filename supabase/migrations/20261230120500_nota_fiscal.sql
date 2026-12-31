-- E141 - nota_fiscal: notas ligadas ao processo
-- F08, depende de E112 (processo_importacao) e E035 (anexo).

create table if not exists public.nota_fiscal (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  tipo public.tipo_nota_fiscal not null,
  numero text not null,
  serie text,
  chave_acesso text,
  data_emissao date not null,
  emitente_cnpj text not null,
  emitente_nome text,
  destinatario_cnpj text,
  cfop text,
  valor_produtos numeric(18,2),
  valor_total numeric(18,2) not null,
  valor_icms numeric(18,2),
  valor_ipi numeric(18,2),
  conferida boolean not null default false,
  divergencias_md text,
  xml_anexo_id uuid references public.anexo (id) on delete set null,
  pdf_anexo_id uuid references public.anexo (id) on delete set null,
  finance_documento_id uuid,
  constraint uq_nota_fiscal_chave_acesso unique (chave_acesso),
  constraint ck_nota_fiscal_chave check (chave_acesso is null or chave_acesso ~ '^[0-9]{44}$'),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.nota_fiscal is
  'Notas ligadas ao processo (E141): a de entrada da importacao, as da trading e o conhecimento de transporte.';

create index if not exists idx_nota_fiscal_processo_id_tipo
  on public.nota_fiscal (processo_id, tipo);

drop trigger if exists a_fill_tenant_id on public.nota_fiscal;
create trigger a_fill_tenant_id
  before insert on public.nota_fiscal
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_nota_fiscal_updated_at on public.nota_fiscal;
create trigger trg_nota_fiscal_updated_at
  before update on public.nota_fiscal
  for each row execute function public.comex_marcar_atualizacao();

alter table public.nota_fiscal enable row level security;

drop policy if exists tenant_isolation_nota_fiscal on public.nota_fiscal;
create policy tenant_isolation_nota_fiscal on public.nota_fiscal
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists nota_fiscal_acesso on public.nota_fiscal;
create policy nota_fiscal_acesso on public.nota_fiscal
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.nota_fiscal from anon;
grant all on public.nota_fiscal to authenticated;
grant all on public.nota_fiscal to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'nota_fiscal';
  if v_cols <> 25 then
    v_falhas := v_falhas || array['E141: nota_fiscal colunas: ' || v_cols || ', esperado 25'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'nota_fiscal';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E141: nota_fiscal politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.nota_fiscal', 'select') then
    v_falhas := v_falhas || array['E141: anon nao pode ler nota_fiscal'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
