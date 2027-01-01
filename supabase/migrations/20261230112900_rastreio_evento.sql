-- E129 - rastreio_evento: linha do tempo do rastreio
-- F08, depende de E127 (embarque), E128 (conteiner), E095 (fonte_dados) e E096 (fonte_item_bruto).

create table if not exists public.rastreio_evento (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  embarque_id uuid not null references public.embarque (id) on delete cascade,
  conteiner_id uuid references public.conteiner (id) on delete cascade,
  codigo public.evento_rastreio not null,
  descricao_original text,
  local_bruto text,
  local_id uuid references public.local_logistico (id) on delete set null,
  navio text,
  viagem text,
  ocorrido_em timestamptz not null,
  e_previsao boolean not null default false,
  fonte_id uuid references public.fonte_dados (id) on delete set null,
  item_bruto_id uuid references public.fonte_item_bruto (id) on delete set null,
  id_externo text,
  hash_evento text not null,
  digitado_por uuid,
  recebido_em timestamptz not null default now(),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_rastreio_evento_hash_evento unique (hash_evento)
);

comment on table public.rastreio_evento is
  'Eventos de rastreio vindos de fonte externa ou digitados (E129). Gravacao idempotente pelo hash: o mesmo evento nao entra duas vezes.';

create index if not exists idx_rastreio_evento_embarque_id_ocorrido_em
  on public.rastreio_evento (embarque_id, ocorrido_em);

drop trigger if exists a_fill_tenant_id on public.rastreio_evento;
create trigger a_fill_tenant_id
  before insert on public.rastreio_evento
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_rastreio_evento_updated_at on public.rastreio_evento;
create trigger trg_rastreio_evento_updated_at
  before update on public.rastreio_evento
  for each row execute function public.comex_marcar_atualizacao();

alter table public.rastreio_evento enable row level security;

drop policy if exists tenant_isolation_rastreio_evento on public.rastreio_evento;
create policy tenant_isolation_rastreio_evento on public.rastreio_evento
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists rastreio_evento_acesso on public.rastreio_evento;
create policy rastreio_evento_acesso on public.rastreio_evento
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.rastreio_evento from anon;
grant all on public.rastreio_evento to authenticated;
grant all on public.rastreio_evento to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'rastreio_evento';
  if v_cols <> 22 then
    v_falhas := v_falhas || array['E129: rastreio_evento colunas: ' || v_cols || ', esperado 22'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'rastreio_evento';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E129: rastreio_evento politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.rastreio_evento', 'select') then
    v_falhas := v_falhas || array['E129: anon nao pode ler rastreio_evento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
