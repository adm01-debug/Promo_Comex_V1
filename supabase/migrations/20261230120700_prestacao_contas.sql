-- E143 - prestacao_contas: fechamento do numerario
-- F08, depende de E142 (numerario) e E112 (processo_importacao).

create table if not exists public.prestacao_contas (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  numerario_id uuid not null references public.numerario (id) on delete cascade,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  recebida_em date not null,
  total_despesas numeric(18,2) not null,
  total_adiantado numeric(18,2) not null,
  saldo numeric(18,2) generated always as (total_adiantado - total_despesas) stored,
  saldo_liquidado_em date,
  status text not null default 'recebida' check (status in ('recebida','em_conferencia','aprovada','contestada','encerrada')),
  conferida_por uuid,
  conferida_em timestamptz,
  contestacao_md text,
  anexo_id uuid references public.anexo (id) on delete set null,
  constraint uq_prestacao_contas_numerario_id unique (numerario_id),
  constraint ck_prestacao_contas_valores check (total_despesas >= 0 and total_adiantado >= 0),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.prestacao_contas is
  'Fechamento do numerario (E143): o que foi gasto de fato, com comprovante, e o saldo a devolver ou a complementar.';

drop trigger if exists a_fill_tenant_id on public.prestacao_contas;
create trigger a_fill_tenant_id
  before insert on public.prestacao_contas
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_prestacao_contas_updated_at on public.prestacao_contas;
create trigger trg_prestacao_contas_updated_at
  before update on public.prestacao_contas
  for each row execute function public.comex_marcar_atualizacao();

alter table public.prestacao_contas enable row level security;

drop policy if exists tenant_isolation_prestacao_contas on public.prestacao_contas;
create policy tenant_isolation_prestacao_contas on public.prestacao_contas
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists prestacao_contas_acesso on public.prestacao_contas;
create policy prestacao_contas_acesso on public.prestacao_contas
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.prestacao_contas from anon;
grant all on public.prestacao_contas to authenticated;
grant all on public.prestacao_contas to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'prestacao_contas';
  if v_cols <> 18 then
    v_falhas := v_falhas || array['E143: prestacao_contas colunas: ' || v_cols || ', esperado 18'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'prestacao_contas';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E143: prestacao_contas politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.prestacao_contas', 'select') then
    v_falhas := v_falhas || array['E143: anon nao pode ler prestacao_contas'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
