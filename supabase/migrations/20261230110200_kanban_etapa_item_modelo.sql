-- E110 - kanban_etapa_item_modelo: itens padrao de cada etapa
-- F07, depende de E109 (kanban_etapa).

create table if not exists public.kanban_etapa_item_modelo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  etapa_id uuid not null references public.kanban_etapa (id) on delete cascade,
  codigo text not null,
  ordem smallint not null,
  titulo text not null,
  ajuda_md text,
  tipo public.tipo_item_checklist not null default 'manual',
  obrigatorio boolean not null default true,
  documento_tipo_id uuid references public.documento_tipo (id) on delete restrict,
  campo_referencia text,
  verificacao_modelo_id uuid references public.verificacao_modelo (id) on delete restrict,
  papel_responsavel public.papel_no_processo,
  prazo_dias_na_etapa smallint,
  aplica_modais text[] not null default '{}'::text[],
  aplica_modalidades text[] not null default '{}'::text[],
  condicao public.condicao_item_checklist,
  risco_catalogo_id uuid,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_kanban_etapa_item_modelo_etapa_id_codigo unique (etapa_id, codigo)
);

comment on table public.kanban_etapa_item_modelo is
  'Lista de verificacao padrao de cada etapa do Kanban (E110). Ao entrar na etapa, o processo recebe uma copia destes itens.';

create index if not exists idx_kanban_etapa_item_modelo_etapa_id_ordem
  on public.kanban_etapa_item_modelo (etapa_id, ordem);

create index if not exists idx_kanban_etapa_item_modelo_ativo
  on public.kanban_etapa_item_modelo (ativo);

drop trigger if exists a_fill_tenant_id on public.kanban_etapa_item_modelo;
create trigger a_fill_tenant_id
  before insert on public.kanban_etapa_item_modelo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_kanban_etapa_item_modelo_updated_at on public.kanban_etapa_item_modelo;
create trigger trg_kanban_etapa_item_modelo_updated_at
  before update on public.kanban_etapa_item_modelo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.kanban_etapa_item_modelo enable row level security;

drop policy if exists tenant_isolation_kanban_etapa_item_modelo on public.kanban_etapa_item_modelo;
create policy tenant_isolation_kanban_etapa_item_modelo on public.kanban_etapa_item_modelo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists kanban_etapa_item_modelo_acesso on public.kanban_etapa_item_modelo;
create policy kanban_etapa_item_modelo_acesso on public.kanban_etapa_item_modelo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.kanban_etapa_item_modelo from anon;
grant all on public.kanban_etapa_item_modelo to authenticated;
grant all on public.kanban_etapa_item_modelo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'kanban_etapa_item_modelo'
     and is_generated = 'NEVER';
  if v_cols <> 23 then
    v_falhas := v_falhas || array['E110: kanban_etapa_item_modelo colunas: ' || v_cols || ', esperado 23'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'kanban_etapa_item_modelo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E110: kanban_etapa_item_modelo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.kanban_etapa_item_modelo', 'select') then
    v_falhas := v_falhas || array['E110: anon nao pode ler kanban_etapa_item_modelo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
