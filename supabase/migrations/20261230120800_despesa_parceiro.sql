-- E144 - despesa_parceiro: despesa lancada por prestador
-- F08, depende de E112 (processo_importacao), E144b (prestacao_contas), E010 (parceiro), E066 (moeda) e E035 (anexo).

create table if not exists public.despesa_parceiro (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  parceiro_id uuid not null references public.parceiro (id) on delete restrict,
  prestacao_id uuid references public.prestacao_contas (id) on delete cascade,
  custo_categoria_id uuid not null references public.custo_categoria (id) on delete restrict,
  descricao text not null,
  valor numeric(14,2) not null,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  data date not null,
  documento_numero text,
  anexo_id uuid references public.anexo (id) on delete set null,
  valor_tabela numeric(14,2),
  acima_da_tabela boolean not null default false,
  status public.status_despesa not null default 'lancada',
  aprovada_por uuid,
  aprovada_em timestamptz,
  motivo_glosa text,
  custo_lancamento_id uuid,
  constraint ck_despesa_parceiro_valor check (valor > 0),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.despesa_parceiro is
  'Despesa lancada por um prestador para aprovacao (E144). Aprovada, vira custo_lancamento realizado.';

create index if not exists idx_despesa_parceiro_processo_id
  on public.despesa_parceiro (processo_id);

create index if not exists idx_despesa_parceiro_status
  on public.despesa_parceiro (status);

drop trigger if exists a_fill_tenant_id on public.despesa_parceiro;
create trigger a_fill_tenant_id
  before insert on public.despesa_parceiro
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_despesa_parceiro_updated_at on public.despesa_parceiro;
create trigger trg_despesa_parceiro_updated_at
  before update on public.despesa_parceiro
  for each row execute function public.comex_marcar_atualizacao();

alter table public.despesa_parceiro enable row level security;

drop policy if exists tenant_isolation_despesa_parceiro on public.despesa_parceiro;
create policy tenant_isolation_despesa_parceiro on public.despesa_parceiro
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists despesa_parceiro_acesso on public.despesa_parceiro;
create policy despesa_parceiro_acesso on public.despesa_parceiro
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.despesa_parceiro from anon;
grant all on public.despesa_parceiro to authenticated;
grant all on public.despesa_parceiro to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'despesa_parceiro';
  if v_cols <> 23 then
    v_falhas := v_falhas || array['E144: despesa_parceiro colunas: ' || v_cols || ', esperado 23'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'despesa_parceiro';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E144: despesa_parceiro politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.despesa_parceiro', 'select') then
    v_falhas := v_falhas || array['E144: anon nao pode ler despesa_parceiro'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
