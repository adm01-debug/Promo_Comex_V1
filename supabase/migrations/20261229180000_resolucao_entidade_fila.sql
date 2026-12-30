-- E100 — resolucao_entidade_fila, a fila de deduplicacao de nomes
-- F06, depende de E017 (tenants), E018 (RLS e papeis), E025 (comex_marcar_atualizacao),
-- E091 (fonte_dados), E097 (normalizar_nome_empresa) e E098 (preencher_nome_normalizado).
-- Nao ha cancelamento: o nome que nao deve ser ligado a nada vira 'ignorado' ou 'rejeitado'.

create table if not exists public.resolucao_entidade_fila (
  id                 uuid primary key default gen_random_uuid(),
  tenant_id          uuid not null references public.tenants (id) on delete restrict,
  tipo               text not null,
  nome_bruto         text not null,
  nome_normalizado   text not null,
  fonte_id           uuid references public.fonte_dados (id) on delete set null,
  sugestao_id        uuid,
  similaridade       numeric(5,4),
  registros_afetados integer not null default 0,
  status             text not null default 'pendente',
  resolvido_id       uuid,
  resolvido_por      uuid,
  resolvido_em       timestamptz,
  desfeito_em        timestamptz,
  created_at         timestamptz not null default now(),
  created_by         uuid,
  updated_at         timestamptz not null default now(),
  updated_by         uuid,
  constraint ck_resolucao_entidade_fila_tipo
    check (tipo in ('importador', 'fornecedor', 'porto', 'parceiro')),
  constraint ck_resolucao_entidade_fila_status
    check (status in ('pendente', 'confirmado', 'rejeitado', 'criado_novo', 'ignorado')),
  constraint ck_resolucao_entidade_fila_nome_bruto check (btrim(nome_bruto) <> ''),
  constraint ck_resolucao_entidade_fila_nome_normalizado check (nome_normalizado <> ''),
  constraint ck_resolucao_entidade_fila_numeros
    check ((similaridade is null or similaridade between 0 and 1)
       and registros_afetados >= 0),
  constraint ck_resolucao_entidade_fila_resolvido
    check (status not in ('confirmado', 'criado_novo') or resolvido_id is not null),
  -- NULLS NOT DISTINCT: fonte_id aceita nulo, e sem isso o mesmo nome sem fonte
  -- entraria quantas vezes a proxima rodada quisesse.
  constraint uq_resolucao_entidade_fila_tipo_nome_normalizado_fonte_id
    unique nulls not distinct (tipo, nome_normalizado, fonte_id)
);

comment on table public.resolucao_entidade_fila is
  'Fila de deduplicacao do plano (E100): nomes brutos ainda nao ligados a um cadastro, com a melhor sugestao. Uma pessoa confirma, rejeita, cria cadastro novo, ignora ou desfaz. Quem enche a fila e processar_itens_brutos (E186) e o conector da Anatel (E242); quem resolve e resolver_entidade e quem desfaz e desfazer_resolucao (E187).';
comment on column public.resolucao_entidade_fila.tipo is
  'Que cadastro o nome pertence: importador, fornecedor, porto ou parceiro.';
comment on column public.resolucao_entidade_fila.sugestao_id is
  'Melhor sugestao de cadastro, sem chave estrangeira porque o alvo depende de tipo: importador aponta para importador_nacional, fornecedor para fornecedor_exterior, porto para local_logistico e parceiro para parceiro.';
comment on column public.resolucao_entidade_fila.resolvido_id is
  'Cadastro ao qual o nome foi ligado, sem chave estrangeira porque o alvo depende de tipo: importador aponta para importador_nacional, fornecedor para fornecedor_exterior, porto para local_logistico e parceiro para parceiro.';
comment on column public.resolucao_entidade_fila.similaridade is
  'Resultado de similarity() do pg_trgm, de 0 a 1, com quatro casas.';
comment on column public.resolucao_entidade_fila.registros_afetados is
  'Quantos registros brutos esperam por esta decisao. A fila e ordenada por ele, do maior para o menor: resolve-se primeiro o nome que destrava mais embarques.';
comment on column public.resolucao_entidade_fila.status is
  'pendente, confirmado, rejeitado, criado_novo ou ignorado. Nao existe cancelamento: o que nao deve ser ligado a nada vira ignorado ou rejeitado.';

create index if not exists idx_resolucao_entidade_fila_status_registros_afetados
  on public.resolucao_entidade_fila (status, registros_afetados desc);

create index if not exists idx_resolucao_entidade_fila_nome_normalizado_trgm
  on public.resolucao_entidade_fila using gin (nome_normalizado extensions.gin_trgm_ops);

drop trigger if exists a_fill_tenant_id on public.resolucao_entidade_fila;
create trigger a_fill_tenant_id
  before insert on public.resolucao_entidade_fila
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_resolucao_entidade_fila_updated_at on public.resolucao_entidade_fila;
create trigger trg_resolucao_entidade_fila_updated_at
  before update on public.resolucao_entidade_fila
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_resolucao_entidade_fila_normalizar on public.resolucao_entidade_fila;
create trigger trg_resolucao_entidade_fila_normalizar
  before insert or update on public.resolucao_entidade_fila
  for each row execute function public.preencher_nome_normalizado();

alter table public.resolucao_entidade_fila enable row level security;

drop policy if exists tenant_isolation_resolucao_entidade_fila on public.resolucao_entidade_fila;
create policy tenant_isolation_resolucao_entidade_fila on public.resolucao_entidade_fila
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists resolucao_entidade_fila_leitura on public.resolucao_entidade_fila;
create policy resolucao_entidade_fila_leitura on public.resolucao_entidade_fila
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists resolucao_entidade_fila_insercao on public.resolucao_entidade_fila;
create policy resolucao_entidade_fila_insercao on public.resolucao_entidade_fila
  for insert to authenticated
  with check (tenant_in_my_group(tenant_id)
              and comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

drop policy if exists resolucao_entidade_fila_alteracao on public.resolucao_entidade_fila;
create policy resolucao_entidade_fila_alteracao on public.resolucao_entidade_fila
  for update to authenticated
  using (tenant_in_my_group(tenant_id)
         and comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
  with check (tenant_in_my_group(tenant_id)
              and comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

revoke all on public.resolucao_entidade_fila from anon;
grant select, insert, update on public.resolucao_entidade_fila to authenticated;
grant all on public.resolucao_entidade_fila to service_role;

-- Prova: o estado final da tabela e o que o plano pede.
do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_idx    integer;
begin
  select count(*) into v_cols
    from information_schema.columns
   where table_schema = 'public' and table_name = 'resolucao_entidade_fila';

  if v_cols <> 18 then
    v_falhas := v_falhas || array['E100: colunas: ' || v_cols || ', esperado 18'];
  end if;

  if not exists (
    select 1 from pg_index
     where indexrelid = 'public.uq_resolucao_entidade_fila_tipo_nome_normalizado_fonte_id'::regclass
       and indnullsnotdistinct)
  then
    v_falhas := v_falhas || array['E100: a unicidade nao trata fonte_id nulo como igual'];
  end if;

  if not exists (
    select 1 from pg_indexes
     where schemaname = 'public'
       and indexname = 'idx_resolucao_entidade_fila_status_registros_afetados')
  then
    v_falhas := v_falhas || array['E100: falta o indice (status, registros_afetados desc)'];
  end if;

  select count(*) into v_idx
    from pg_policies where schemaname = 'public' and tablename = 'resolucao_entidade_fila';
  if v_idx <> 4 then
    v_falhas := v_falhas || array['E100: politicas: ' || v_idx || ', esperado 4'];
  end if;

  if exists (
    select 1 from information_schema.columns
     where table_schema = 'public' and table_name = 'resolucao_entidade_fila'
       and column_name like 'cancelado%')
  then
    v_falhas := v_falhas || array['E100: a fila nasce sem colunas de cancelamento'];
  end if;

  if exists (
    select 1 from pg_constraint c
      join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any (c.conkey)
     where c.conrelid = 'public.resolucao_entidade_fila'::regclass and c.contype = 'f'
       and a.attname in ('sugestao_id', 'resolvido_id'))
  then
    v_falhas := v_falhas || array['E100: sugestao_id e resolvido_id nao tem chave estrangeira'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
