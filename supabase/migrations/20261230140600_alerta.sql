-- E164 - Alerta
-- F11, depende de regra_alerta (E163), processo_importacao, ocorrencia.

create table if not exists public.alerta (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  regra_id uuid not null references public.regra_alerta (id) on delete restrict,
  entidade_tipo text not null,
  entidade_id uuid not null,
  processo_id uuid references public.processo_importacao (id) on delete cascade,
  severidade public.severidade not null,
  titulo text not null,
  mensagem text not null,
  dados jsonb not null default '{}',
  chave_dedup text not null,
  status public.status_alerta not null default 'aberto',
  responsavel_id uuid,
  vence_em timestamptz,
  renovado_em timestamptz,
  reconhecido_por uuid,
  reconhecido_em timestamptz,
  resolvido_em timestamptz,
  resolucao text,
  ocorrencia_id uuid references public.ocorrencia (id) on delete set null,
  adiado_ate date,
  motivo_adiamento text,
  constraint uq_alerta_chave_dedup unique (chave_dedup),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.alerta is
  'Cada aviso gerado por uma regra para uma entidade; a chave de deduplicacao impede aviso repetido.';

create index if not exists idx_alerta_status_severidade
  on public.alerta (status, severidade);

create index if not exists idx_alerta_processo
  on public.alerta (processo_id);

create index if not exists idx_alerta_responsavel
  on public.alerta (responsavel_id, status);

drop trigger if exists a_fill_tenant_id on public.alerta;
create trigger a_fill_tenant_id
  before insert on public.alerta
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_alerta_updated_at on public.alerta;
create trigger trg_alerta_updated_at
  before update on public.alerta
  for each row execute function public.comex_marcar_atualizacao();

alter table public.alerta enable row level security;

drop policy if exists tenant_isolation_alerta on public.alerta;
create policy tenant_isolation_alerta on public.alerta
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists alerta_acesso on public.alerta;
create policy alerta_acesso on public.alerta
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.alerta from anon;
grant all on public.alerta to authenticated;
grant all on public.alerta to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'alerta';
  if v_cols <> 26 then
    v_falhas := v_falhas || array['E164: alerta colunas: ' || v_cols || ', esperado 26'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'alerta';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E164: alerta politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.alerta', 'select') then
    v_falhas := v_falhas || array['E164: anon nao pode ler alerta'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
