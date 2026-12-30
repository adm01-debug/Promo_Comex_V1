-- E115 - processo_checklist_item: copia viva da lista
-- F07, depende de E110 (kanban_etapa_item_modelo), E035 (anexo) e E112 (processo_importacao).

create table if not exists public.processo_checklist_item (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  etapa_id uuid not null references public.kanban_etapa (id) on delete restrict,
  modelo_item_id uuid references public.kanban_etapa_item_modelo (id) on delete set null,
  codigo text,
  ordem smallint not null,
  titulo text not null,
  tipo public.tipo_item_checklist not null,
  obrigatorio boolean not null default true,
  status public.status_checklist not null default 'pendente',
  responsavel_id uuid,
  papel_responsavel public.papel_no_processo,
  prazo date,
  feito_por uuid,
  feito_em timestamptz,
  documento_id uuid,
  anexo_id uuid references public.anexo (id) on delete set null,
  observacao text,
  motivo_dispensa text,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_processo_checklist_item_feito check ((status = 'feito') = (feito_em is not null))
);

comment on table public.processo_checklist_item is
  'Copia viva da lista de verificacao da etapa para um processo (E115). Item obrigatorio pendente continua na etapa em que nasceu e trava a proxima saida.';

create index if not exists idx_processo_checklist_item_processo_id_etapa_id_ordem
  on public.processo_checklist_item (processo_id, etapa_id, ordem);

create index if not exists idx_processo_checklist_item_prazo
  on public.processo_checklist_item (prazo) where status = 'pendente';

drop trigger if exists a_fill_tenant_id on public.processo_checklist_item;
create trigger a_fill_tenant_id
  before insert on public.processo_checklist_item
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_checklist_item_updated_at on public.processo_checklist_item;
create trigger trg_processo_checklist_item_updated_at
  before update on public.processo_checklist_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_checklist_item enable row level security;

drop policy if exists tenant_isolation_processo_checklist_item on public.processo_checklist_item;
create policy tenant_isolation_processo_checklist_item on public.processo_checklist_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_checklist_item_acesso on public.processo_checklist_item;
create policy processo_checklist_item_acesso on public.processo_checklist_item
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_checklist_item from anon;
grant all on public.processo_checklist_item to authenticated;
grant all on public.processo_checklist_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_checklist_item'
     and is_generated = 'NEVER';
  if v_cols <> 24 then
    v_falhas := v_falhas || array['E115: processo_checklist_item colunas: ' || v_cols || ', esperado 24'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_checklist_item';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E115: processo_checklist_item politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_checklist_item', 'select') then
    v_falhas := v_falhas || array['E115: anon nao pode ler processo_checklist_item'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
