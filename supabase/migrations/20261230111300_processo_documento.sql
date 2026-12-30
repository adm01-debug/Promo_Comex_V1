-- E121 - processo_documento: documentos do processo
-- F07, depende de E112 (processo_importacao), E037 (documento_tipo), E035 (anexo) e E117 (pedido_exterior).

create table if not exists public.processo_documento (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  documento_tipo_id uuid not null references public.documento_tipo (id) on delete restrict,
  embarque_id uuid,
  pedido_id uuid references public.pedido_exterior (id) on delete set null,
  numero text,
  data_emissao date,
  emitido_por text,
  situacao text not null default 'pendente' check (situacao in ('pendente','solicitado','recebido','em_conferencia','com_divergencia','aprovado','substituido','nao_se_aplica')),
  versao smallint not null default 1,
  anexo_id uuid references public.anexo (id) on delete set null,
  original_recebido boolean not null default false,
  original_recebido_em date,
  dados_extraidos jsonb,
  extraido_por text check (extraido_por in ('pessoa','ia','ia_revisada')),
  divergencias jsonb not null default '[]'::jsonb,
  conferido_por uuid,
  conferido_em timestamptz,
  prazo date,
  observacao text,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_processo_documento_divergencias check (jsonb_typeof(divergencias) = 'array')
);

comment on table public.processo_documento is
  'Documentos do processo, por tipo, com situacao e versao (E121). O arquivo fica em anexo.';

create index if not exists idx_processo_documento_processo_id_documento_tipo_id
  on public.processo_documento (processo_id, documento_tipo_id);

create index if not exists idx_processo_documento_situacao
  on public.processo_documento (situacao);

drop trigger if exists a_fill_tenant_id on public.processo_documento;
create trigger a_fill_tenant_id
  before insert on public.processo_documento
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_documento_updated_at on public.processo_documento;
create trigger trg_processo_documento_updated_at
  before update on public.processo_documento
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_documento enable row level security;

drop policy if exists tenant_isolation_processo_documento on public.processo_documento;
create policy tenant_isolation_processo_documento on public.processo_documento
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_documento_acesso on public.processo_documento;
create policy processo_documento_acesso on public.processo_documento
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_documento from anon;
grant all on public.processo_documento to authenticated;
grant all on public.processo_documento to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_documento'
     and is_generated = 'NEVER';
  if v_cols <> 25 then
    v_falhas := v_falhas || array['E121: processo_documento colunas: ' || v_cols || ', esperado 25'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_documento';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E121: processo_documento politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_documento', 'select') then
    v_falhas := v_falhas || array['E121: anon nao pode ler processo_documento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
