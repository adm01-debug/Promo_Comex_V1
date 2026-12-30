-- E146 - classificacao_fiscal_parecer: como se chegou ao NCM
-- F08, depende de E020 (produto), E030 (ncm), E010 (parceiro) e E035 (anexo).

create table if not exists public.classificacao_fiscal_parecer (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  produto_id uuid not null references public.produto (id) on delete cascade,
  ncm_id uuid not null references public.ncm (id) on delete restrict,
  ncm_alternativas text[] not null default '{}'::text[],
  fundamento_md text not null,
  consulta_formal_numero text,
  validado_por_parceiro_id uuid references public.parceiro (id) on delete set null,
  validado_em date,
  risco public.severidade,
  anexo_id uuid references public.anexo (id) on delete set null,
  vigente boolean not null default true,
  constraint ck_classificacao_fiscal_parecer_fundamento check (length(btrim(fundamento_md)) > 0),
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.classificacao_fiscal_parecer is
  'Registro de como se chegou ao NCM de um produto (E146): regra aplicada, alternativas descartadas e quem validou. Protege em caso de questionamento.';

drop trigger if exists a_fill_tenant_id on public.classificacao_fiscal_parecer;
create trigger a_fill_tenant_id
  before insert on public.classificacao_fiscal_parecer
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_classificacao_fiscal_parecer_updated_at on public.classificacao_fiscal_parecer;
create trigger trg_classificacao_fiscal_parecer_updated_at
  before update on public.classificacao_fiscal_parecer
  for each row execute function public.comex_marcar_atualizacao();

alter table public.classificacao_fiscal_parecer enable row level security;

drop policy if exists tenant_isolation_classificacao_fiscal_parecer on public.classificacao_fiscal_parecer;
create policy tenant_isolation_classificacao_fiscal_parecer on public.classificacao_fiscal_parecer
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists classificacao_fiscal_parecer_acesso on public.classificacao_fiscal_parecer;
create policy classificacao_fiscal_parecer_acesso on public.classificacao_fiscal_parecer
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.classificacao_fiscal_parecer from anon;
grant all on public.classificacao_fiscal_parecer to authenticated;
grant all on public.classificacao_fiscal_parecer to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'classificacao_fiscal_parecer';
  if v_cols <> 16 then
    v_falhas := v_falhas || array['E146: classificacao_fiscal_parecer colunas: ' || v_cols || ', esperado 16'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'classificacao_fiscal_parecer';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E146: classificacao_fiscal_parecer politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.classificacao_fiscal_parecer', 'select') then
    v_falhas := v_falhas || array['E146: anon nao pode ler classificacao_fiscal_parecer'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
