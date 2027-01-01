-- E114 - processo_etapa_historico: cada mudanca de coluna
-- F07, depende de E112 (processo_importacao) e E109 (kanban_etapa).

create table if not exists public.processo_etapa_historico (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  de_etapa_id uuid references public.kanban_etapa (id) on delete restrict,
  para_etapa_id uuid not null references public.kanban_etapa (id) on delete restrict,
  movido_por uuid,
  movido_em timestamptz not null default now(),
  permanencia_horas numeric(10,1),
  retrocesso boolean not null default false,
  forcado boolean not null default false,
  justificativa text,
  origem text not null default 'arrastar' check (origem in ('arrastar','botao','automacao','rastreio','importacao')),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_processo_etapa_historico_justifica check (
    (not forcado and not retrocesso) or (justificativa is not null and length(btrim(justificativa)) > 0))
);

comment on table public.processo_etapa_historico is
  'Cada mudanca de coluna do cartao, com quem moveu e quanto tempo ficou (E114). Base do lead time por etapa.';

create index if not exists idx_processo_etapa_historico_processo_id_movido_em
  on public.processo_etapa_historico (processo_id, movido_em);

drop trigger if exists a_fill_tenant_id on public.processo_etapa_historico;
create trigger a_fill_tenant_id
  before insert on public.processo_etapa_historico
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_etapa_historico_updated_at on public.processo_etapa_historico;
create trigger trg_processo_etapa_historico_updated_at
  before update on public.processo_etapa_historico
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_etapa_historico enable row level security;

drop policy if exists tenant_isolation_processo_etapa_historico on public.processo_etapa_historico;
create policy tenant_isolation_processo_etapa_historico on public.processo_etapa_historico
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_etapa_historico_acesso on public.processo_etapa_historico;
create policy processo_etapa_historico_acesso on public.processo_etapa_historico
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_etapa_historico from anon;
grant all on public.processo_etapa_historico to authenticated;
grant all on public.processo_etapa_historico to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_etapa_historico'
     and is_generated = 'NEVER';
  if v_cols <> 16 then
    v_falhas := v_falhas || array['E114: processo_etapa_historico colunas: ' || v_cols || ', esperado 16'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_etapa_historico';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E114: processo_etapa_historico politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_etapa_historico', 'select') then
    v_falhas := v_falhas || array['E114: anon nao pode ler processo_etapa_historico'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
