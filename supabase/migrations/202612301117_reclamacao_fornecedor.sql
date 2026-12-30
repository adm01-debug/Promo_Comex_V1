-- E125 - reclamacao_fornecedor: pleito contra o fornecedor
-- F07, depende de E112 (processo_importacao), E117 (pedido_exterior), E071 (fornecedor_exterior) e E123 (ocorrencia).

create table if not exists public.reclamacao_fornecedor (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  pedido_id uuid references public.pedido_exterior (id) on delete set null,
  fornecedor_id uuid not null references public.fornecedor_exterior (id) on delete restrict,
  ocorrencia_id uuid references public.ocorrencia (id) on delete set null,
  motivo text not null check (motivo in ('qualidade','falta','atraso','divergencia_especificacao','embalagem','documento','outro')),
  descricao_md text not null,
  quantidade_afetada numeric(14,3),
  valor_pleiteado numeric(14,2),
  moeda_id uuid references public.moeda (id) on delete restrict,
  aberta_em date not null,
  status text not null default 'aberta' check (status in ('aberta','em_negociacao','acordo','recusada','encerrada')),
  acordo_tipo text check (acordo_tipo in ('reembolso','desconto_proximo_pedido','reposicao','credito','nenhum')),
  valor_acordado numeric(14,2),
  acordo_cumprido boolean,
  encerrada_em date,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_reclamacao_fornecedor_codigo unique (codigo)
);

comment on table public.reclamacao_fornecedor is
  'Pleito contra o fornecedor por qualidade, falta ou atraso, com o acordo obtido (E125).';

create index if not exists idx_reclamacao_fornecedor_processo_id
  on public.reclamacao_fornecedor (processo_id);

create index if not exists idx_reclamacao_fornecedor_fornecedor_id
  on public.reclamacao_fornecedor (fornecedor_id);

create index if not exists idx_reclamacao_fornecedor_status
  on public.reclamacao_fornecedor (status);

drop trigger if exists a_fill_tenant_id on public.reclamacao_fornecedor;
create trigger a_fill_tenant_id
  before insert on public.reclamacao_fornecedor
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_reclamacao_fornecedor_updated_at on public.reclamacao_fornecedor;
create trigger trg_reclamacao_fornecedor_updated_at
  before update on public.reclamacao_fornecedor
  for each row execute function public.comex_marcar_atualizacao();

alter table public.reclamacao_fornecedor enable row level security;

drop policy if exists tenant_isolation_reclamacao_fornecedor on public.reclamacao_fornecedor;
create policy tenant_isolation_reclamacao_fornecedor on public.reclamacao_fornecedor
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists reclamacao_fornecedor_acesso on public.reclamacao_fornecedor;
create policy reclamacao_fornecedor_acesso on public.reclamacao_fornecedor
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.reclamacao_fornecedor from anon;
grant all on public.reclamacao_fornecedor to authenticated;
grant all on public.reclamacao_fornecedor to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'reclamacao_fornecedor'
     and is_generated = 'NEVER';
  if v_cols <> 22 then
    v_falhas := v_falhas || array['E125: reclamacao_fornecedor colunas: ' || v_cols || ', esperado 22'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'reclamacao_fornecedor';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E125: reclamacao_fornecedor politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.reclamacao_fornecedor', 'select') then
    v_falhas := v_falhas || array['E125: anon nao pode ler reclamacao_fornecedor'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
