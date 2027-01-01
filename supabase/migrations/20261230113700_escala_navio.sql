-- E136 - escala_navio: programacao de navios no porto
-- F08, depende de E060 (local_logistico) e E095 (fonte_dados).

create table if not exists public.escala_navio (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  local_id uuid not null references public.local_logistico (id) on delete cascade,
  navio text not null,
  viagem text,
  armador_bruto text,
  imo text,
  chegada_prevista timestamptz,
  atracacao_prevista timestamptz,
  atracacao_real timestamptz,
  saida_prevista timestamptz,
  situacao text,
  fonte_id uuid references public.fonte_dados (id) on delete set null,
  coletado_em timestamptz not null default now(),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_escala_navio_local_id_navio_viagem unique (local_id, navio, viagem)
);

comment on table public.escala_navio is
  'Programacao publica de navios nos portos de destino, quando o terminal divulga (E136).';

drop trigger if exists a_fill_tenant_id on public.escala_navio;
create trigger a_fill_tenant_id
  before insert on public.escala_navio
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_escala_navio_updated_at on public.escala_navio;
create trigger trg_escala_navio_updated_at
  before update on public.escala_navio
  for each row execute function public.comex_marcar_atualizacao();

alter table public.escala_navio enable row level security;

drop policy if exists tenant_isolation_escala_navio on public.escala_navio;
create policy tenant_isolation_escala_navio on public.escala_navio
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists escala_navio_acesso on public.escala_navio;
create policy escala_navio_acesso on public.escala_navio
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.escala_navio from anon;
grant all on public.escala_navio to authenticated;
grant all on public.escala_navio to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'escala_navio';
  if v_cols <> 18 then
    v_falhas := v_falhas || array['E136: escala_navio colunas: ' || v_cols || ', esperado 18'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'escala_navio';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E136: escala_navio politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.escala_navio', 'select') then
    v_falhas := v_falhas || array['E136: anon nao pode ler escala_navio'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
