-- E101 — relacao_comercial, a camada ouro por par importador x fornecedor
-- F06, depende de E017 (tenants), E018 (RLS e papeis), E025 (comex_marcar_atualizacao),
-- E071 (fornecedor_exterior), E091 (fonte_dados) e E095 (importador_nacional).
-- Ninguem edita esta tabela a mao: quem a recalcula e consolidar_relacoes_comerciais (E188).

create table if not exists public.relacao_comercial (
  id                          uuid primary key default gen_random_uuid(),
  tenant_id                   uuid not null references public.tenants (id) on delete restrict,
  importador_id               uuid not null references public.importador_nacional (id) on delete restrict,
  fornecedor_id               uuid not null references public.fornecedor_exterior (id) on delete restrict,
  primeiro_embarque           date,
  ultimo_embarque             date,
  qtd_embarques               integer not null default 0,
  peso_total_kg               numeric(18,3),
  valor_total_usd             numeric(18,2),
  participacao_embarques_pct  numeric(6,2),
  participacao_valor_pct      numeric(6,2),
  ncms_principais             jsonb not null default '[]'::jsonb,
  portos_origem               jsonb not null default '[]'::jsonb,
  serie_mensal                jsonb not null default '[]'::jsonb,
  fontes                      text[] not null default '{}',
  fonte_principal_id          uuid references public.fonte_dados (id) on delete set null,
  contagem_por_fonte          jsonb not null default '{}'::jsonb,
  ativa_ultimos_12m           boolean not null default false,
  recalculada_em              timestamptz not null default now(),
  created_at                  timestamptz not null default now(),
  created_by                  uuid,
  updated_at                  timestamptz not null default now(),
  updated_by                  uuid,
  constraint uq_relacao_comercial_importador_id_fornecedor_id
    unique (importador_id, fornecedor_id),
  constraint ck_relacao_comercial_numeros check (
    qtd_embarques >= 0
    and (peso_total_kg is null or peso_total_kg >= 0)
    and (valor_total_usd is null or valor_total_usd >= 0)
    and (participacao_embarques_pct is null or participacao_embarques_pct between 0 and 100)
    and (participacao_valor_pct is null or participacao_valor_pct between 0 and 100)
  ),
  constraint ck_relacao_comercial_datas check (
    primeiro_embarque is null or ultimo_embarque is null or primeiro_embarque <= ultimo_embarque
  ),
  constraint ck_relacao_comercial_json check (
    jsonb_typeof(ncms_principais) = 'array'
    and jsonb_typeof(portos_origem) = 'array'
    and jsonb_typeof(serie_mensal) = 'array'
    and jsonb_typeof(contagem_por_fonte) = 'object'
  )
);

comment on table public.relacao_comercial is
  'Camada ouro do plano (E101): o resumo de cada par importador nacional x fornecedor estrangeiro. Recalculada por consolidar_relacoes_comerciais (E188); ninguem edita a mao.';
comment on column public.relacao_comercial.fonte_principal_id is
  'A fonte com mais registros do par no periodo. qtd_embarques, peso_total_kg e valor_total_usd vem so dela: fontes diferentes nunca sao somadas.';
comment on column public.relacao_comercial.qtd_embarques is
  'Embarques do par na fonte principal, nunca somados entre fontes. O numero de cada fonte fica em contagem_por_fonte.';
comment on column public.relacao_comercial.peso_total_kg is
  'Peso do par na fonte principal, nunca somado entre fontes. O numero de cada fonte fica em contagem_por_fonte.';
comment on column public.relacao_comercial.valor_total_usd is
  'Valor do par na fonte principal, nunca somado entre fontes. O numero de cada fonte fica em contagem_por_fonte.';
comment on column public.relacao_comercial.contagem_por_fonte is
  'As fontes divergem na contagem de fornecedores e de embarques; aqui cada fonte mostra o seu numero lado a lado, com o codigo da fonte como chave. A tela mostra por fonte e nao soma.';
comment on column public.relacao_comercial.ncms_principais is
  'Formato [{ncm, embarques, peso, valor}].';
comment on column public.relacao_comercial.serie_mensal is
  'Formato [{mes, embarques, peso, valor}].';
comment on column public.relacao_comercial.portos_origem is
  'Lista dos portos de origem do par.';
comment on column public.relacao_comercial.ativa_ultimos_12m is
  'Gravado pela funcao de consolidacao (E188), nao por gatilho.';

create index if not exists idx_relacao_comercial_fornecedor_id
  on public.relacao_comercial (fornecedor_id);

create index if not exists idx_relacao_comercial_fonte_principal_id
  on public.relacao_comercial (fonte_principal_id);

drop trigger if exists a_fill_tenant_id on public.relacao_comercial;
create trigger a_fill_tenant_id
  before insert on public.relacao_comercial
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_relacao_comercial_updated_at on public.relacao_comercial;
create trigger trg_relacao_comercial_updated_at
  before update on public.relacao_comercial
  for each row execute function public.comex_marcar_atualizacao();

alter table public.relacao_comercial enable row level security;

drop policy if exists tenant_isolation_relacao_comercial on public.relacao_comercial;
create policy tenant_isolation_relacao_comercial on public.relacao_comercial
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists relacao_comercial_leitura on public.relacao_comercial;
create policy relacao_comercial_leitura on public.relacao_comercial
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

-- So leitura por sessao: quem escreve e a funcao da E188, como dona.
revoke all on public.relacao_comercial from anon;
revoke insert, update, delete on public.relacao_comercial from authenticated;
grant select on public.relacao_comercial to authenticated;
grant all on public.relacao_comercial to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols
    from information_schema.columns
   where table_schema = 'public' and table_name = 'relacao_comercial';

  if v_cols <> 23 then
    v_falhas := v_falhas || array['E101: colunas: ' || v_cols || ', esperado 23'];
  end if;

  select count(*) into v_pol
    from pg_policies where schemaname = 'public' and tablename = 'relacao_comercial';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E101: politicas: ' || v_pol || ', esperado 2'];
  end if;

  if has_table_privilege('authenticated', 'public.relacao_comercial', 'insert')
     or has_table_privilege('authenticated', 'public.relacao_comercial', 'update')
     or has_table_privilege('authenticated', 'public.relacao_comercial', 'delete')
     or not has_table_privilege('authenticated', 'public.relacao_comercial', 'select') then
    v_falhas := v_falhas || array['E101: privilegios errados (authenticated so le)'];
  end if;

  if has_table_privilege('anon', 'public.relacao_comercial', 'select') then
    v_falhas := v_falhas || array['E101: anon nao pode ler'];
  end if;

  if not exists (
    select 1 from pg_constraint
     where conrelid = 'public.relacao_comercial'::regclass
       and conname = 'uq_relacao_comercial_importador_id_fornecedor_id')
  then
    v_falhas := v_falhas || array['E101: falta a unicidade do par importador x fornecedor'];
  end if;

  if exists (
    select 1 from information_schema.columns
     where table_schema = 'public' and table_name = 'relacao_comercial'
       and column_name like 'cancelado%')
  then
    v_falhas := v_falhas || array['E101: a tabela nasce sem colunas de cancelamento'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
