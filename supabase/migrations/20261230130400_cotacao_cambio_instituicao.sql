-- E150 - Cotacao de cambio por instituicao
-- F10, depende de ['parceiro', 'moeda', 'pagamento_exterior (E147)'].

create table if not exists public.cotacao_cambio_instituicao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  instituicao_id uuid not null references public.parceiro (id) on delete restrict,
  moeda_id uuid not null references public.moeda (id) on delete restrict,
  valor_moeda numeric(18,2) not null,
  taxa_ofertada numeric(14,6) not null,
  tarifas_brl numeric(14,2),
  iof_brl numeric(14,2),
  ptax_referencia numeric(14,6),
  cotada_em timestamptz not null,
  valida_ate timestamptz,
  pagamento_id uuid references public.pagamento_exterior (id) on delete set null,
  escolhida boolean not null default false,
  vet numeric(14,6) generated always as (((valor_moeda * taxa_ofertada) + coalesce(iof_brl, 0) + coalesce(tarifas_brl, 0)) / nullif(valor_moeda, 0)) stored,
  constraint ck_cotacao_cambio_inst_valor check (valor_moeda > 0 and taxa_ofertada > 0)
);

comment on table public.cotacao_cambio_instituicao is
  'Cotacoes pedidas a bancos e corretoras antes de fechar, para comparar o custo efetivo.';

create index if not exists idx_cotacao_cambio_inst_instituicao
  on public.cotacao_cambio_instituicao (instituicao_id, cotada_em desc);

create index if not exists idx_cotacao_cambio_inst_pagamento
  on public.cotacao_cambio_instituicao (pagamento_id);

drop trigger if exists a_fill_tenant_id on public.cotacao_cambio_instituicao;
create trigger a_fill_tenant_id
  before insert on public.cotacao_cambio_instituicao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_cotacao_cambio_instituicao_updated_at on public.cotacao_cambio_instituicao;
create trigger trg_cotacao_cambio_instituicao_updated_at
  before update on public.cotacao_cambio_instituicao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.cotacao_cambio_instituicao enable row level security;

drop policy if exists tenant_isolation_cotacao_cambio_instituicao on public.cotacao_cambio_instituicao;
create policy tenant_isolation_cotacao_cambio_instituicao on public.cotacao_cambio_instituicao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists cotacao_cambio_instituicao_acesso on public.cotacao_cambio_instituicao;
create policy cotacao_cambio_instituicao_acesso on public.cotacao_cambio_instituicao
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.cotacao_cambio_instituicao from anon;
grant all on public.cotacao_cambio_instituicao to authenticated;
grant all on public.cotacao_cambio_instituicao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'cotacao_cambio_instituicao';
  if v_cols <> 15 then
    v_falhas := v_falhas || array['E150: cotacao_cambio_instituicao colunas: ' || v_cols || ', esperado 15'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'cotacao_cambio_instituicao';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E150: cotacao_cambio_instituicao politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.cotacao_cambio_instituicao', 'select') then
    v_falhas := v_falhas || array['E150: anon nao pode ler cotacao_cambio_instituicao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
