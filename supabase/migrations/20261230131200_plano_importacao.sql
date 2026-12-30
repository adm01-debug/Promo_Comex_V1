-- E158 - Plano de importacao
-- F10, depende de ['empresa', 'produto', 'processo_importacao', 'rfq'].

create table if not exists public.plano_importacao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  empresa_id uuid not null references public.empresa (id) on delete restrict,
  ano smallint not null,
  mes smallint not null,
  produto_id uuid references public.produto (id) on delete set null,
  descricao text,
  quantidade numeric(14,3),
  valor_usd_estimado numeric(18,2),
  verba_brl numeric(18,2),
  data_necessidade date,
  processo_id uuid references public.processo_importacao (id) on delete set null,
  status text not null default 'planejado',
  prazo_total_dias integer,
  rfq_id uuid references public.rfq (id) on delete set null,
  data_limite_pedido date generated always as ((data_necessidade - prazo_total_dias)) stored,
  constraint ck_plano_importacao_mes check (mes between 1 and 12),
  constraint ck_plano_importacao_ano check (ano between 2000 and 2100),
  constraint ck_plano_importacao_status check (status in ('planejado','em_cotacao','pedido_feito','cancelado')),
  constraint ck_plano_importacao_quantidade check (quantidade is null or quantidade > 0),
  constraint ck_plano_importacao_prazo check (prazo_total_dias is null or prazo_total_dias >= 0)
);

comment on table public.plano_importacao is
  'Planejamento de compras do periodo, contra a verba e contra o limite do Radar.';

create index if not exists idx_plano_importacao_empresa_ano_mes
  on public.plano_importacao (empresa_id, ano, mes);

create index if not exists idx_plano_importacao_status
  on public.plano_importacao (status);

drop trigger if exists a_fill_tenant_id on public.plano_importacao;
create trigger a_fill_tenant_id
  before insert on public.plano_importacao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_plano_importacao_updated_at on public.plano_importacao;
create trigger trg_plano_importacao_updated_at
  before update on public.plano_importacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.plano_importacao enable row level security;

drop policy if exists tenant_isolation_plano_importacao on public.plano_importacao;
create policy tenant_isolation_plano_importacao on public.plano_importacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists plano_importacao_acesso on public.plano_importacao;
create policy plano_importacao_acesso on public.plano_importacao
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.plano_importacao from anon;
grant all on public.plano_importacao to authenticated;
grant all on public.plano_importacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'plano_importacao';
  if v_cols <> 21 then
    v_falhas := v_falhas || array['E158: plano_importacao colunas: ' || v_cols || ', esperado 21'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'plano_importacao';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E158: plano_importacao politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.plano_importacao', 'select') then
    v_falhas := v_falhas || array['E158: anon nao pode ler plano_importacao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
