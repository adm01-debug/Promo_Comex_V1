-- E120 - producao_acompanhamento: andamento da producao
-- F07, depende de E117 (pedido_exterior), E112 (processo_importacao) e E086 (interacao_fornecedor).

create table if not exists public.producao_acompanhamento (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  pedido_id uuid not null references public.pedido_exterior (id) on delete cascade,
  processo_id uuid references public.processo_importacao (id) on delete set null,
  informado_em date not null,
  marco public.marco_producao,
  pct_concluido numeric(5,2),
  descricao text,
  data_pronta_informada date,
  atraso_dias integer,
  fonte public.canal_contato,
  interacao_id uuid references public.interacao_fornecedor (id) on delete set null,
  registrado_por uuid,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_producao_acompanhamento_pct check (pct_concluido is null or pct_concluido between 0 and 100)
);

comment on table public.producao_acompanhamento is
  'Registro do andamento da producao informado pelo fornecedor, com foto (E120).';

create index if not exists idx_producao_acompanhamento_pedido_id_informado_em
  on public.producao_acompanhamento (pedido_id, informado_em desc);

drop trigger if exists a_fill_tenant_id on public.producao_acompanhamento;
create trigger a_fill_tenant_id
  before insert on public.producao_acompanhamento
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_producao_acompanhamento_updated_at on public.producao_acompanhamento;
create trigger trg_producao_acompanhamento_updated_at
  before update on public.producao_acompanhamento
  for each row execute function public.comex_marcar_atualizacao();

alter table public.producao_acompanhamento enable row level security;

drop policy if exists tenant_isolation_producao_acompanhamento on public.producao_acompanhamento;
create policy tenant_isolation_producao_acompanhamento on public.producao_acompanhamento
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists producao_acompanhamento_acesso on public.producao_acompanhamento;
create policy producao_acompanhamento_acesso on public.producao_acompanhamento
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.producao_acompanhamento from anon;
grant all on public.producao_acompanhamento to authenticated;
grant all on public.producao_acompanhamento to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'producao_acompanhamento'
     and is_generated = 'NEVER';
  if v_cols <> 17 then
    v_falhas := v_falhas || array['E120: producao_acompanhamento colunas: ' || v_cols || ', esperado 17'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'producao_acompanhamento';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E120: producao_acompanhamento politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.producao_acompanhamento', 'select') then
    v_falhas := v_falhas || array['E120: anon nao pode ler producao_acompanhamento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
