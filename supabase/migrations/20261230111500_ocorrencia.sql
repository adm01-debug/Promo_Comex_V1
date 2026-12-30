-- E123 - ocorrencia: tudo o que sai do previsto
-- F07, depende de E112 (processo_importacao).

create table if not exists public.ocorrencia (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  embarque_id uuid,
  tipo public.tipo_ocorrencia not null,
  severidade public.severidade not null default 'media',
  titulo text not null,
  descricao_md text,
  aberta_em timestamptz not null default now(),
  detectada_por text not null default 'pessoa' check (detectada_por in ('pessoa','rastreio','regra','parceiro')),
  responsavel_id uuid,
  parceiro_id uuid references public.parceiro (id) on delete set null,
  impacto_dias integer,
  impacto_custo_brl numeric(14,2),
  status public.status_ocorrencia not null default 'aberta',
  plano_acao_md text,
  prazo_solucao date,
  solucao_md text,
  causa_raiz text,
  encerrada_em timestamptz,
  risco_catalogo_id uuid,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_ocorrencia_codigo unique (codigo)
);

comment on table public.ocorrencia is
  'Tudo o que sai do previsto no processo (E123). Cada ocorrencia tem impacto em dias e em dinheiro e, ao encerrar, uma licao.';

create index if not exists idx_ocorrencia_processo_id
  on public.ocorrencia (processo_id);

create index if not exists idx_ocorrencia_status_severidade
  on public.ocorrencia (status, severidade);

drop trigger if exists a_fill_tenant_id on public.ocorrencia;
create trigger a_fill_tenant_id
  before insert on public.ocorrencia
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_ocorrencia_updated_at on public.ocorrencia;
create trigger trg_ocorrencia_updated_at
  before update on public.ocorrencia
  for each row execute function public.comex_marcar_atualizacao();

alter table public.ocorrencia enable row level security;

drop policy if exists tenant_isolation_ocorrencia on public.ocorrencia;
create policy tenant_isolation_ocorrencia on public.ocorrencia
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists ocorrencia_acesso on public.ocorrencia;
create policy ocorrencia_acesso on public.ocorrencia
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.ocorrencia from anon;
grant all on public.ocorrencia to authenticated;
grant all on public.ocorrencia to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'ocorrencia'
     and is_generated = 'NEVER';
  if v_cols <> 26 then
    v_falhas := v_falhas || array['E123: ocorrencia colunas: ' || v_cols || ', esperado 26'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'ocorrencia';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E123: ocorrencia politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.ocorrencia', 'select') then
    v_falhas := v_falhas || array['E123: anon nao pode ler ocorrencia'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
