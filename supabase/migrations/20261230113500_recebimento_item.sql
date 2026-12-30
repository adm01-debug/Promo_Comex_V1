-- E134b - recebimento_item: item por item conferido
-- F08, depende de E134 (recebimento), E119 (processo_item) e E035 (anexo).

create table if not exists public.recebimento_item (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  recebimento_id uuid not null references public.recebimento (id) on delete cascade,
  processo_item_id uuid not null references public.processo_item (id) on delete restrict,
  quantidade_esperada numeric(14,3) not null,
  quantidade_recebida numeric(14,3),
  quantidade_avariada numeric(14,3) not null default 0,
  quantidade_fora_especificacao numeric(14,3) not null default 0,
  divergencia numeric(14,3) generated always as (coalesce(quantidade_recebida, 0) - quantidade_esperada) stored,
  observacao text,
  foto_anexo_id uuid references public.anexo (id) on delete set null,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_recebimento_item_recebimento_id_processo_item_id unique (recebimento_id, processo_item_id),
  constraint ck_recebimento_item_quantidades check (quantidade_esperada >= 0 and quantidade_avariada >= 0 and quantidade_fora_especificacao >= 0)
);

comment on table public.recebimento_item is
  'Item por item conferido na chegada (E134). A divergencia e gerada: quantidade recebida menos esperada.';

drop trigger if exists a_fill_tenant_id on public.recebimento_item;
create trigger a_fill_tenant_id
  before insert on public.recebimento_item
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_recebimento_item_updated_at on public.recebimento_item;
create trigger trg_recebimento_item_updated_at
  before update on public.recebimento_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.recebimento_item enable row level security;

drop policy if exists tenant_isolation_recebimento_item on public.recebimento_item;
create policy tenant_isolation_recebimento_item on public.recebimento_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists recebimento_item_acesso on public.recebimento_item;
create policy recebimento_item_acesso on public.recebimento_item
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.recebimento_item from anon;
grant all on public.recebimento_item to authenticated;
grant all on public.recebimento_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'recebimento_item';
  if v_cols <> 15 then
    v_falhas := v_falhas || array['E134b: recebimento_item colunas: ' || v_cols || ', esperado 15'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'recebimento_item';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E134b: recebimento_item politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.recebimento_item', 'select') then
    v_falhas := v_falhas || array['E134b: anon nao pode ler recebimento_item'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
