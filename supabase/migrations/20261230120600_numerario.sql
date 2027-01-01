-- E142 - numerario: adiantamento do despachante ou da trading
-- F08, depende de E112 (processo_importacao), E035 (anexo) e E010 (parceiro).

create table if not exists public.numerario (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  parceiro_id uuid not null references public.parceiro (id) on delete restrict,
  solicitado_em date not null,
  valor_solicitado numeric(18,2) not null,
  previsao_itens jsonb not null default '[]'::jsonb,
  valor_estimado_sistema numeric(18,2),
  diferenca_pct numeric(6,2) generated always as (case when coalesce(valor_estimado_sistema, 0) = 0 then null else round((valor_solicitado - valor_estimado_sistema) / valor_estimado_sistema * 100, 2) end) stored,
  vencimento date,
  status public.status_numerario not null default 'solicitado',
  aprovado_por uuid,
  aprovado_em timestamptz,
  pago_em date,
  valor_pago numeric(18,2),
  comprovante_anexo_id uuid references public.anexo (id) on delete set null,
  finance_conta_pagar_id uuid,
  observacao text,
  constraint uq_numerario_codigo unique (codigo),
  constraint ck_numerario_itens check (jsonb_typeof(previsao_itens) = 'array'),
  constraint ck_numerario_valor check (valor_solicitado > 0),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.numerario is
  'Adiantamento pedido pelo despachante ou pela trading para pagar tributos e despesas do processo (E142).';

create index if not exists idx_numerario_processo_id
  on public.numerario (processo_id);

create index if not exists idx_numerario_status_vencimento
  on public.numerario (status, vencimento);

drop trigger if exists a_fill_tenant_id on public.numerario;
create trigger a_fill_tenant_id
  before insert on public.numerario
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_numerario_updated_at on public.numerario;
create trigger trg_numerario_updated_at
  before update on public.numerario
  for each row execute function public.comex_marcar_atualizacao();

alter table public.numerario enable row level security;

drop policy if exists tenant_isolation_numerario on public.numerario;
create policy tenant_isolation_numerario on public.numerario
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists numerario_acesso on public.numerario;
create policy numerario_acesso on public.numerario
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.numerario from anon;
grant all on public.numerario to authenticated;
grant all on public.numerario to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'numerario';
  if v_cols <> 23 then
    v_falhas := v_falhas || array['E142: numerario colunas: ' || v_cols || ', esperado 23'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'numerario';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E142: numerario politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.numerario', 'select') then
    v_falhas := v_falhas || array['E142: anon nao pode ler numerario'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
