-- E104 -- preco_referencia_ncm: o preco medio por NCM, pais de origem e mes.
-- Fonte oficial agregada (Comex Stat ou UN Comtrade) ou calculado dos
-- embarques. Serve para medir mercado e desconfiar de preco fora da curva.
-- Gravacao so por conector ou funcao (grupo G11): a estatistica oficial e
-- agregada e nao identifica empresa.

create table if not exists public.preco_referencia_ncm (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  ncm_codigo text not null,
  pais_origem_id uuid not null references public.pais (id),
  ano_mes date not null,
  via text,
  uf_id uuid references public.uf (id),
  urf text,
  valor_fob_usd numeric(18, 2),
  frete_usd numeric(18, 2),
  seguro_usd numeric(18, 2),
  peso_liquido_kg numeric(18, 3),
  quantidade_estatistica numeric(18, 3),
  preco_medio_kg_usd numeric(14, 4),
  preco_medio_unid_usd numeric(14, 4),
  origem text not null,
  fonte_id uuid references public.fonte_dados (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid,
  updated_by uuid,
  constraint uq_preco_referencia_ncm_chave
    unique nulls not distinct (ncm_codigo, pais_origem_id, ano_mes, via, uf_id, urf, origem),
  constraint ck_preco_referencia_ncm_origem
    check (origem in ('comexstat', 'comtrade', 'embarques', 'outro')),
  constraint ck_preco_referencia_ncm_ncm check (ncm_codigo ~ '^[0-9]{2,8}$'),
  constraint ck_preco_referencia_ncm_mes check (extract(day from ano_mes) = 1),
  constraint ck_preco_referencia_ncm_numeros check (
    (valor_fob_usd is null or valor_fob_usd >= 0)
    and (frete_usd is null or frete_usd >= 0)
    and (seguro_usd is null or seguro_usd >= 0)
    and (peso_liquido_kg is null or peso_liquido_kg >= 0)
    and (quantidade_estatistica is null or quantidade_estatistica >= 0)
    and (preco_medio_kg_usd is null or preco_medio_kg_usd >= 0)
    and (preco_medio_unid_usd is null or preco_medio_unid_usd >= 0)
  )
);

comment on table public.preco_referencia_ncm is
  'Preco medio por NCM, pais de origem e mes. A estatistica oficial (Comex Stat, UN Comtrade) e agregada e nao identifica empresa; serve para medir mercado e desconfiar de preco fora da curva.';
comment on column public.preco_referencia_ncm.ncm_codigo is
  'NCM so com digitos, sem ponto.';
comment on column public.preco_referencia_ncm.ano_mes is
  'Sempre o primeiro dia do mes.';
comment on column public.preco_referencia_ncm.valor_fob_usd is
  'Do Comex Stat, metricFOB.';
comment on column public.preco_referencia_ncm.peso_liquido_kg is
  'Do Comex Stat, metricKG.';
comment on column public.preco_referencia_ncm.quantidade_estatistica is
  'Do Comex Stat, metricStatistic.';
comment on column public.preco_referencia_ncm.frete_usd is
  'Do Comex Stat, metricFreight.';
comment on column public.preco_referencia_ncm.seguro_usd is
  'Do Comex Stat, metricInsurance.';
comment on column public.preco_referencia_ncm.preco_medio_kg_usd is
  'FOB dividido pelo peso liquido. Coluna comum, calculada por quem grava; nao e gerada.';
comment on column public.preco_referencia_ncm.preco_medio_unid_usd is
  'FOB dividido pela quantidade estatistica. Coluna comum, calculada por quem grava; nao e gerada.';
comment on column public.preco_referencia_ncm.origem is
  'Quem gravou: comexstat (E239), comtrade (E240) ou embarques (calculo dos proprios embarques). A recarga do mesmo mes usa ON CONFLICT na unicidade de sete colunas.';

create index if not exists idx_preco_referencia_ncm_ncm_codigo_ano_mes
  on public.preco_referencia_ncm (ncm_codigo, ano_mes);
create index if not exists idx_preco_referencia_ncm_tenant_id
  on public.preco_referencia_ncm (tenant_id);

drop trigger if exists a_fill_tenant_id on public.preco_referencia_ncm;
create trigger a_fill_tenant_id
  before insert on public.preco_referencia_ncm
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_preco_referencia_ncm_updated_at on public.preco_referencia_ncm;
create trigger trg_preco_referencia_ncm_updated_at
  before update on public.preco_referencia_ncm
  for each row execute function public.comex_marcar_atualizacao();

alter table public.preco_referencia_ncm enable row level security;

drop policy if exists tenant_isolation_preco_referencia_ncm on public.preco_referencia_ncm;
create policy tenant_isolation_preco_referencia_ncm on public.preco_referencia_ncm
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists preco_referencia_ncm_leitura on public.preco_referencia_ncm;
create policy preco_referencia_ncm_leitura on public.preco_referencia_ncm
  for select to authenticated
  using (public.comex_papel_em(
    array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
  ));

revoke all on public.preco_referencia_ncm from anon;
revoke all on public.preco_referencia_ncm from authenticated;
grant select on public.preco_referencia_ncm to authenticated;
grant all on public.preco_referencia_ncm to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_qtd integer;
begin
  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'preco_referencia_ncm';
  if v_qtd <> 21 then
    v_falhas := v_falhas || array['preco_referencia_ncm deveria ter 21 colunas (16 do contrato, o id e as 4 padrao); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd
    from pg_attribute
   where attrelid = 'public.preco_referencia_ncm'::regclass and attgenerated <> '';
  if v_qtd <> 0 then
    v_falhas := v_falhas || array['preco_referencia_ncm nao pode ter coluna gerada; tem ' || v_qtd];
  end if;

  if not (select indnullsnotdistinct from pg_index
           where indexrelid = 'public.uq_preco_referencia_ncm_chave'::regclass) then
    v_falhas := v_falhas || array['uq_preco_referencia_ncm_chave precisa tratar nulo como igual (NULLS NOT DISTINCT)'];
  end if;

  if (length(pg_get_constraintdef((select oid from pg_constraint where conname = 'ck_preco_referencia_ncm_origem')))
      - length(replace(pg_get_constraintdef((select oid from pg_constraint where conname = 'ck_preco_referencia_ncm_origem')), '''', ''))) / 2 <> 4 then
    v_falhas := v_falhas || array['ck_preco_referencia_ncm_origem deveria ter os 4 valores do contrato'];
  end if;

  select count(*) into v_qtd
    from pg_policies
   where schemaname = 'public' and tablename = 'preco_referencia_ncm'
     and policyname in ('tenant_isolation_preco_referencia_ncm', 'preco_referencia_ncm_leitura');
  if v_qtd <> 2 then
    v_falhas := v_falhas || array['faltam politicas: tem ' || v_qtd || ' das 2 do plano'];
  end if;

  if has_table_privilege('authenticated', 'public.preco_referencia_ncm', 'insert')
     or has_table_privilege('authenticated', 'public.preco_referencia_ncm', 'update')
     or has_table_privilege('authenticated', 'public.preco_referencia_ncm', 'delete') then
    v_falhas := v_falhas || array['authenticated so pode ler preco_referencia_ncm'];
  end if;
  if has_table_privilege('anon', 'public.preco_referencia_ncm', 'select') then
    v_falhas := v_falhas || array['anon nao pode ler preco_referencia_ncm'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E104 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
