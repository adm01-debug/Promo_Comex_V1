-- E134 - recebimento: conferencia fisica na chegada
-- F08, depende de E112 (processo_importacao) e E133 (transporte_interno).

create table if not exists public.recebimento (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  transporte_id uuid references public.transporte_interno (id) on delete set null,
  recebido_em timestamptz,
  local text,
  conferente_id uuid,
  lacre_conferido boolean,
  lacre_integro boolean,
  status public.status_recebimento not null default 'aguardando',
  observacao_md text,
  fotos_anexo_ids uuid[] not null default '{}'::uuid[],
  entrada_estoque_em timestamptz,
  estoki_recebimento_id uuid,
  origem text not null default 'manual' check (origem in ('manual','estoki')),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_recebimento_conferente check (status = 'aguardando' or conferente_id is not null)
);

comment on table public.recebimento is
  'Espelho da conferencia fisica (E134). O recebimento e do Estoki; o Comex avisa a chegada prevista e grava aqui o que o Estoki devolver.';

drop trigger if exists a_fill_tenant_id on public.recebimento;
create trigger a_fill_tenant_id
  before insert on public.recebimento
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_recebimento_updated_at on public.recebimento;
create trigger trg_recebimento_updated_at
  before update on public.recebimento
  for each row execute function public.comex_marcar_atualizacao();

alter table public.recebimento enable row level security;

drop policy if exists tenant_isolation_recebimento on public.recebimento;
create policy tenant_isolation_recebimento on public.recebimento
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists recebimento_acesso on public.recebimento;
create policy recebimento_acesso on public.recebimento
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.recebimento from anon;
grant all on public.recebimento to authenticated;
grant all on public.recebimento to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'recebimento';
  if v_cols <> 19 then
    v_falhas := v_falhas || array['E134: recebimento colunas: ' || v_cols || ', esperado 19'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'recebimento';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E134: recebimento politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.recebimento', 'select') then
    v_falhas := v_falhas || array['E134: anon nao pode ler recebimento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
