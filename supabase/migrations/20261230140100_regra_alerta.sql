-- E163 - Regra do motor de alertas
-- F11, depende de .

create table if not exists public.regra_alerta (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  nome text not null,
  descricao_md text not null,
  tipo public.tipo_regra_alerta not null,
  gatilho text not null,
  evento_origem text,
  parametros jsonb not null default '{}',
  severidade public.severidade not null,
  canais text[] not null default '{sistema}',
  papeis_destino text[] not null default '{responsavel}',
  avisa_externos boolean not null default false,
  cria_ocorrencia boolean not null default false,
  cria_tarefa boolean not null default false,
  orientacao_md text,
  ativo boolean not null default true,
  constraint uq_regra_alerta_codigo unique (codigo),
  constraint ck_regra_alerta_gatilho check (gatilho in ('agendado','evento')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.regra_alerta is
  'Regra do motor de alertas, com parametros ajustaveis e liga/desliga.';

create index if not exists idx_regra_alerta_tipo
  on public.regra_alerta (tipo);

create index if not exists idx_regra_alerta_ativo
  on public.regra_alerta (ativo);

drop trigger if exists a_fill_tenant_id on public.regra_alerta;
create trigger a_fill_tenant_id
  before insert on public.regra_alerta
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_regra_alerta_updated_at on public.regra_alerta;
create trigger trg_regra_alerta_updated_at
  before update on public.regra_alerta
  for each row execute function public.comex_marcar_atualizacao();

alter table public.regra_alerta enable row level security;

drop policy if exists tenant_isolation_regra_alerta on public.regra_alerta;
create policy tenant_isolation_regra_alerta on public.regra_alerta
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists regra_alerta_acesso on public.regra_alerta;
create policy regra_alerta_acesso on public.regra_alerta
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.regra_alerta from anon;
grant all on public.regra_alerta to authenticated;
grant all on public.regra_alerta to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'regra_alerta';
  if v_cols <> 21 then
    v_falhas := v_falhas || array['E163: regra_alerta colunas: ' || v_cols || ', esperado 21'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'regra_alerta';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E163: regra_alerta politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.regra_alerta', 'select') then
    v_falhas := v_falhas || array['E163: anon nao pode ler regra_alerta'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
