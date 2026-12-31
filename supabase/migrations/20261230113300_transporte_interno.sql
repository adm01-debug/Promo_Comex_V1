-- E133 - transporte_interno: do porto ao armazem
-- F08, depende de E112 (processo_importacao), E035 (anexo), E060 (local_logistico) e E062 (uf).

create table if not exists public.transporte_interno (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  transportadora_id uuid references public.parceiro (id) on delete set null,
  tipo text not null default 'conteiner_cheio' check (tipo in ('conteiner_cheio','carga_solta','transito_aduaneiro','aereo_nacional')),
  origem_id uuid references public.local_logistico (id) on delete set null,
  destino_endereco text not null,
  destino_uf_id uuid references public.uf (id) on delete set null,
  coleta_agendada timestamptz,
  coleta_realizada timestamptz,
  entrega_prevista timestamptz,
  entrega_realizada timestamptz,
  cte_numero text,
  cte_chave text,
  valor numeric(14,2),
  placa text,
  motorista text,
  seguro_transporte boolean,
  status public.status_transporte not null default 'a_contratar',
  comprovante_anexo_id uuid references public.anexo (id) on delete set null,
  observacao text,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_transporte_interno_datas check (entrega_prevista is null or entrega_realizada is null or entrega_prevista <= entrega_realizada)
);

comment on table public.transporte_interno is
  'Registro do transporte do porto ao armazem (E133). O frete rodoviario nacional e do Loggi: quando a integracao existir, este registro espelha a coleta de la.';

drop trigger if exists a_fill_tenant_id on public.transporte_interno;
create trigger a_fill_tenant_id
  before insert on public.transporte_interno
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_transporte_interno_updated_at on public.transporte_interno;
create trigger trg_transporte_interno_updated_at
  before update on public.transporte_interno
  for each row execute function public.comex_marcar_atualizacao();

alter table public.transporte_interno enable row level security;

drop policy if exists tenant_isolation_transporte_interno on public.transporte_interno;
create policy tenant_isolation_transporte_interno on public.transporte_interno
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists transporte_interno_acesso on public.transporte_interno;
create policy transporte_interno_acesso on public.transporte_interno
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.transporte_interno from anon;
grant all on public.transporte_interno to authenticated;
grant all on public.transporte_interno to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'transporte_interno';
  if v_cols <> 25 then
    v_falhas := v_falhas || array['E133: transporte_interno colunas: ' || v_cols || ', esperado 25'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'transporte_interno';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E133: transporte_interno politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.transporte_interno', 'select') then
    v_falhas := v_falhas || array['E133: anon nao pode ler transporte_interno'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
