-- E109 - kanban_etapa: colunas do Kanban
-- F07, depende de E017 (tenants), E018 (RLS), E025 comex_marcar_atualizacao e E026 fill_tenant_id_from_profile.

create table if not exists public.kanban_etapa (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  nome text not null,
  nome_curto text,
  macrofase public.macrofase not null,
  ordem smallint not null,
  cor text,
  sla_dias smallint,
  sla_critico_dias smallint,
  sla_origem text not null default 'fixo' check (sla_origem in ('fixo','marco_saida')),
  limite_wip smallint,
  aplica_modais text[] not null default '{}'::text[],
  aplica_modalidades text[] not null default '{}'::text[],
  orientacao_md text,
  artigo_id uuid,
  marco_entrada_codigo text,
  marco_saida_codigo text,
  terminal boolean not null default false,
  sistema boolean not null default false,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_kanban_etapa_codigo unique (codigo),
  constraint ck_kanban_etapa_ordem check (ordem > 0),
  constraint ck_kanban_etapa_sla check (sla_dias is null or sla_dias >= 0)
);

comment on table public.kanban_etapa is
  'Colunas do Kanban do processo de importacao (E109). Configuraveis pela empresa; as do manual sao sistema=true e nao podem ser apagadas nem reordenadas.';

create index if not exists idx_kanban_etapa_ordem
  on public.kanban_etapa (ordem) where ativo;

create index if not exists idx_kanban_etapa_macrofase
  on public.kanban_etapa (macrofase);

create index if not exists idx_kanban_etapa_ativo
  on public.kanban_etapa (ativo);

drop trigger if exists a_fill_tenant_id on public.kanban_etapa;
create trigger a_fill_tenant_id
  before insert on public.kanban_etapa
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_kanban_etapa_updated_at on public.kanban_etapa;
create trigger trg_kanban_etapa_updated_at
  before update on public.kanban_etapa
  for each row execute function public.comex_marcar_atualizacao();

alter table public.kanban_etapa enable row level security;

drop policy if exists tenant_isolation_kanban_etapa on public.kanban_etapa;
create policy tenant_isolation_kanban_etapa on public.kanban_etapa
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists kanban_etapa_acesso on public.kanban_etapa;
create policy kanban_etapa_acesso on public.kanban_etapa
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.kanban_etapa from anon;
grant all on public.kanban_etapa to authenticated;
grant all on public.kanban_etapa to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'kanban_etapa'
     and is_generated = 'NEVER';
  if v_cols <> 25 then
    v_falhas := v_falhas || array['E109: kanban_etapa colunas: ' || v_cols || ', esperado 25'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'kanban_etapa';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E109: kanban_etapa politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.kanban_etapa', 'select') then
    v_falhas := v_falhas || array['E109: anon nao pode ler kanban_etapa'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
