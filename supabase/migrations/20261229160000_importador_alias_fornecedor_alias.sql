-- E098 — importador_alias e fornecedor_alias, com índices de semelhança
-- F06, depende de E016 (pg_trgm), E025 (comex_marcar_atualizacao), E071 (fornecedor_exterior),
-- E095 (importador_nacional), E097 (normalizar_nome_empresa).

create or replace function public.preencher_nome_normalizado()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  NEW.nome_normalizado := public.normalizar_nome_empresa(NEW.nome_bruto);
  return NEW;
end;
$$;

comment on function public.preencher_nome_normalizado() is
  'Gatilho BEFORE INSERT OR UPDATE de importador_alias e fornecedor_alias: o nome normalizado e sempre calculado a partir do bruto e o valor mandado por quem insere e ignorado (E098).';

create table if not exists public.importador_alias (
  id                uuid primary key default gen_random_uuid(),
  tenant_id         uuid not null references public.tenants (id) on delete restrict,
  importador_id     uuid not null references public.importador_nacional (id) on delete restrict,
  nome_bruto        text not null,
  nome_normalizado  text not null,
  fonte_id          uuid references public.fonte_dados (id) on delete set null,
  confirmado        boolean not null default false,
  created_at         timestamptz not null default now(),
  created_by        uuid,
  updated_at     timestamptz not null default now(),
  updated_by    uuid,
  cancelado_em      timestamptz,
  cancelado_por     uuid,
  motivo_cancelamento text,
  constraint ck_importador_alias_nome_bruto check (btrim(nome_bruto) <> ''),
  constraint ck_importador_alias_nome_normalizado check (nome_normalizado <> ''),
  constraint ck_importador_alias_cancelamento check (
    (cancelado_em is null and cancelado_por is null and motivo_cancelamento is null)
    or (cancelado_em is not null and btrim(coalesce(motivo_cancelamento, '')) <> '')
  )
);

comment on table public.importador_alias is
  'Como o importador aparece escrito nas bases de embarque. nome_bruto guarda o original da fonte e nunca e corrigido; nome_normalizado e sempre recalculado pelo gatilho (E098).';
comment on column public.importador_alias.confirmado is
  'Apelido confirmado aponta para um cadastro so (indice unico parcial). Apelido nao confirmado e sugestao e pode repetir.';

comment on table public.importador_alias is
  'Como o importador aparece escrito nas bases de embarque. nome_bruto guarda o original da fonte e nunca e corrigido; nome_normalizado e sempre recalculado pelo gatilho (E098).';

do $guarda$
begin
  if not exists (select 1 from pg_constraint where conname = 'uq_importador_alias_nome_normalizado_importador_id' and conrelid = 'public.importador_alias'::regclass) then
    alter table public.importador_alias
      add constraint uq_importador_alias_nome_normalizado_importador_id unique (nome_normalizado, importador_id);
  end if;
end $guarda$;

create index if not exists idx_importador_alias_nome_normalizado_trgm
  on public.importador_alias using gin (nome_normalizado extensions.gin_trgm_ops);

create unique index if not exists uq_importador_alias_confirmado
  on public.importador_alias (nome_normalizado)
  where confirmado and cancelado_em is null;

create index if not exists idx_importador_alias_importador_id on public.importador_alias (importador_id);

drop trigger if exists a_fill_tenant_id on public.importador_alias;
create trigger a_fill_tenant_id
  before insert on public.importador_alias
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_importador_alias_updated_at on public.importador_alias;
create trigger trg_importador_alias_updated_at
  before update on public.importador_alias
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_importador_alias_normalizar on public.importador_alias;
create trigger trg_importador_alias_normalizar
  before insert or update on public.importador_alias
  for each row execute function public.preencher_nome_normalizado();

alter table public.importador_alias enable row level security;

drop policy if exists tenant_isolation_importador_alias on public.importador_alias;
create policy tenant_isolation_importador_alias on public.importador_alias
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists importador_alias_leitura on public.importador_alias;
create policy importador_alias_leitura on public.importador_alias
  for select to authenticated
  using (public.tenant_in_my_group(tenant_id));

drop policy if exists importador_alias_insercao on public.importador_alias;
create policy importador_alias_insercao on public.importador_alias
  for insert to authenticated
  with check (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['buyer','coordinator','admin']::public.app_role[]));

drop policy if exists importador_alias_alteracao on public.importador_alias;
create policy importador_alias_alteracao on public.importador_alias
  for update to authenticated
  using (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['buyer','coordinator','admin']::public.app_role[]))
  with check (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['buyer','coordinator','admin']::public.app_role[]));

drop policy if exists importador_alias_cancelamento on public.importador_alias;
create policy importador_alias_cancelamento on public.importador_alias
  for update to authenticated
  using (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['coordinator','admin']::public.app_role[]))
  with check (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['coordinator','admin']::public.app_role[]));

revoke all on public.importador_alias from public, anon, authenticated;
grant select, insert, update on public.importador_alias to authenticated;
grant all on public.importador_alias to service_role;
create table if not exists public.fornecedor_alias (
  id                uuid primary key default gen_random_uuid(),
  tenant_id         uuid not null references public.tenants (id) on delete restrict,
  fornecedor_id     uuid not null references public.fornecedor_exterior (id) on delete restrict,
  nome_bruto        text not null,
  nome_normalizado  text not null,
  idioma            text not null default 'en',
  fonte_id          uuid references public.fonte_dados (id) on delete set null,
  confirmado        boolean not null default false,
  created_at         timestamptz not null default now(),
  created_by        uuid,
  updated_at     timestamptz not null default now(),
  updated_by    uuid,
  cancelado_em      timestamptz,
  cancelado_por     uuid,
  motivo_cancelamento text,
  constraint ck_fornecedor_alias_nome_bruto check (btrim(nome_bruto) <> ''),
  constraint ck_fornecedor_alias_nome_normalizado check (nome_normalizado <> ''),
  constraint ck_fornecedor_alias_idioma check (idioma ~ '^[a-z]{2}$'),
  constraint ck_fornecedor_alias_cancelamento check (
    (cancelado_em is null and cancelado_por is null and motivo_cancelamento is null)
    or (cancelado_em is not null and btrim(coalesce(motivo_cancelamento, '')) <> '')
  )
);

comment on table public.fornecedor_alias is
  'Como um fornecedor estrangeiro aparece escrito nas fontes. Liga o nome bruto ao cadastro em fornecedor_exterior; nome_normalizado e sempre recalculado pelo gatilho (E098).';

do $guarda$
begin
  if not exists (select 1 from pg_constraint where conname = 'uq_fornecedor_alias_nome_normalizado_fornecedor_id' and conrelid = 'public.fornecedor_alias'::regclass) then
    alter table public.fornecedor_alias
      add constraint uq_fornecedor_alias_nome_normalizado_fornecedor_id unique (nome_normalizado, fornecedor_id);
  end if;
end $guarda$;

create index if not exists idx_fornecedor_alias_nome_normalizado_trgm
  on public.fornecedor_alias using gin (nome_normalizado extensions.gin_trgm_ops);

create unique index if not exists uq_fornecedor_alias_confirmado
  on public.fornecedor_alias (nome_normalizado)
  where confirmado and cancelado_em is null;

create index if not exists idx_fornecedor_alias_fornecedor_id on public.fornecedor_alias (fornecedor_id);

drop trigger if exists a_fill_tenant_id on public.fornecedor_alias;
create trigger a_fill_tenant_id
  before insert on public.fornecedor_alias
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_fornecedor_alias_updated_at on public.fornecedor_alias;
create trigger trg_fornecedor_alias_updated_at
  before update on public.fornecedor_alias
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_fornecedor_alias_normalizar on public.fornecedor_alias;
create trigger trg_fornecedor_alias_normalizar
  before insert or update on public.fornecedor_alias
  for each row execute function public.preencher_nome_normalizado();

alter table public.fornecedor_alias enable row level security;

drop policy if exists tenant_isolation_fornecedor_alias on public.fornecedor_alias;
create policy tenant_isolation_fornecedor_alias on public.fornecedor_alias
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_alias_leitura on public.fornecedor_alias;
create policy fornecedor_alias_leitura on public.fornecedor_alias
  for select to authenticated
  using (public.tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_alias_insercao on public.fornecedor_alias;
create policy fornecedor_alias_insercao on public.fornecedor_alias
  for insert to authenticated
  with check (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['buyer','coordinator','admin']::public.app_role[]));

drop policy if exists fornecedor_alias_alteracao on public.fornecedor_alias;
create policy fornecedor_alias_alteracao on public.fornecedor_alias
  for update to authenticated
  using (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['buyer','coordinator','admin']::public.app_role[]))
  with check (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['buyer','coordinator','admin']::public.app_role[]));

drop policy if exists fornecedor_alias_cancelamento on public.fornecedor_alias;
create policy fornecedor_alias_cancelamento on public.fornecedor_alias
  for update to authenticated
  using (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['coordinator','admin']::public.app_role[]))
  with check (public.tenant_in_my_group(tenant_id) and public.comex_papel_em(array['coordinator','admin']::public.app_role[]));

revoke all on public.fornecedor_alias from public, anon, authenticated;
grant select, insert, update on public.fornecedor_alias to authenticated;
grant all on public.fornecedor_alias to service_role;
revoke all on function public.preencher_nome_normalizado() from public, anon, authenticated;

do $prova$
declare
  v_imp uuid;
  v_for uuid;
  v_norm text;
  v_falhas text[] := '{}';
begin
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                 where n.nspname = 'public' and p.proname = 'preencher_nome_normalizado') then
    v_falhas := v_falhas || 'funcao preencher_nome_normalizado ausente';
  end if;

  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                 where n.nspname = 'public' and p.proname = 'normalizar_nome_empresa') then
    v_falhas := v_falhas || 'dependencia normalizar_nome_empresa (E097) ausente';
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'trg_importador_alias_normalizar') then
    v_falhas := v_falhas || 'gatilho trg_importador_alias_normalizar ausente';
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_fornecedor_alias_normalizar') then
    v_falhas := v_falhas || 'gatilho trg_fornecedor_alias_normalizar ausente';
  end if;

  if not exists (select 1 from pg_indexes where schemaname = 'public'
                 and indexname = 'idx_importador_alias_nome_normalizado_trgm') then
    v_falhas := v_falhas || 'indice gin de importador_alias ausente';
  end if;
  if not exists (select 1 from pg_indexes where schemaname = 'public'
                 and indexname = 'idx_fornecedor_alias_nome_normalizado_trgm') then
    v_falhas := v_falhas || 'indice gin de fornecedor_alias ausente';
  end if;

  if not exists (select 1 from pg_indexes where schemaname = 'public'
                 and indexname = 'uq_importador_alias_confirmado') then
    v_falhas := v_falhas || 'indice unico parcial de importador_alias confirmado ausente';
  end if;
  if not exists (select 1 from pg_indexes where schemaname = 'public'
                 and indexname = 'uq_fornecedor_alias_confirmado') then
    v_falhas := v_falhas || 'indice unico parcial de fornecedor_alias confirmado ausente';
  end if;

  if not exists (select 1 from pg_class where oid = 'public.importador_alias'::regclass and relrowsecurity) then
    v_falhas := v_falhas || 'RLS nao habilitada em importador_alias';
  end if;
  if not exists (select 1 from pg_class where oid = 'public.fornecedor_alias'::regclass and relrowsecurity) then
    v_falhas := v_falhas || 'RLS nao habilitada em fornecedor_alias';
  end if;

  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'importador_alias'
                 and policyname = 'importador_alias_insercao') then
    v_falhas := v_falhas || 'politica de insercao de importador_alias ausente';
  end if;
  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'fornecedor_alias'
                 and policyname = 'fornecedor_alias_alteracao') then
    v_falhas := v_falhas || 'politica de alteracao de fornecedor_alias ausente';
  end if;
  if (select count(*) from pg_policies where schemaname = 'public' and tablename = 'importador_alias') <> 5 then
    v_falhas := v_falhas || 'importador_alias sem as cinco politicas';
  end if;
  if (select count(*) from pg_policies where schemaname = 'public' and tablename = 'fornecedor_alias') <> 5 then
    v_falhas := v_falhas || 'fornecedor_alias sem as cinco politicas';
  end if;
  if has_table_privilege('anon', 'public.fornecedor_alias', 'select')
     or not has_table_privilege('authenticated', 'public.fornecedor_alias', 'insert')
     or has_table_privilege('authenticated', 'public.fornecedor_alias', 'delete') then
    v_falhas := v_falhas || 'privilegios de fornecedor_alias errados';
  end if;

  -- o normalizador precisa estar ligado antes de qualquer uso; confere o resultado nos dois sentidos
  v_norm := public.normalizar_nome_empresa('Yiwu Higift Import and Export Co Ltd');
  if v_norm is distinct from 'YIWU HIGIFT' then
    v_falhas := v_falhas || format('normalizador devolveu %s, esperado YIWU HIGIFT', coalesce(v_norm, 'nulo'));
  end if;

  if array_length(v_falhas, 1) > 0 then
    raise exception 'E098: %', array_to_string(v_falhas, '; ');
  end if;
  raise notice 'E098: tabelas, gatilhos, indices e politicas conferidos';
end
$prova$;