-- E162 - Dica no ponto de uso
-- F11, depende de conhecimento_artigo (E160), glossario_termo (E161).

create table if not exists public.dica_contextual (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  chave text not null,
  titulo text,
  texto_md text not null,
  artigo_id uuid references public.conhecimento_artigo (id) on delete set null,
  glossario_termo_id uuid references public.glossario_termo (id) on delete set null,
  gravidade public.severidade not null default 'informativa',
  ativo boolean not null default true,
  constraint uq_dica_contextual_chave unique (chave),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.dica_contextual is
  'Dica curta mostrada no ponto de uso: em uma tela, em um campo ou em uma etapa.';

create index if not exists idx_dica_contextual_ativo
  on public.dica_contextual (ativo);

drop trigger if exists a_fill_tenant_id on public.dica_contextual;
create trigger a_fill_tenant_id
  before insert on public.dica_contextual
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_dica_contextual_updated_at on public.dica_contextual;
create trigger trg_dica_contextual_updated_at
  before update on public.dica_contextual
  for each row execute function public.comex_marcar_atualizacao();

alter table public.dica_contextual enable row level security;

drop policy if exists tenant_isolation_dica_contextual on public.dica_contextual;
create policy tenant_isolation_dica_contextual on public.dica_contextual
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists dica_contextual_acesso on public.dica_contextual;
create policy dica_contextual_acesso on public.dica_contextual
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.dica_contextual from anon;
grant all on public.dica_contextual to authenticated;
grant all on public.dica_contextual to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'dica_contextual';
  if v_cols <> 13 then
    v_falhas := v_falhas || array['E162: dica_contextual colunas: ' || v_cols || ', esperado 13'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'dica_contextual';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E162: dica_contextual politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.dica_contextual', 'select') then
    v_falhas := v_falhas || array['E162: anon nao pode ler dica_contextual'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
