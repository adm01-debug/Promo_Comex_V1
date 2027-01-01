-- E166 - Pergunta ao assistente
-- F11, depende de .

create table if not exists public.assistente_consulta (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  usuario_id uuid not null,
  pergunta text not null,
  contexto_tipo text,
  contexto_id uuid,
  resposta_md text,
  fontes jsonb not null default '[]',
  modelo text,
  tokens_entrada integer,
  tokens_saida integer,
  custo_usd numeric(10,6),
  avaliacao smallint,
  constraint ck_assistente_consulta_avaliacao check (avaliacao is null or avaliacao in (-1, 1)),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.assistente_consulta is
  'Perguntas feitas ao assistente do sistema e as respostas, com as fontes usadas.';

create index if not exists idx_assistente_consulta_usuario
  on public.assistente_consulta (usuario_id, created_at desc);

create index if not exists idx_assistente_consulta_contexto
  on public.assistente_consulta (contexto_tipo, contexto_id);

drop trigger if exists a_fill_tenant_id on public.assistente_consulta;
create trigger a_fill_tenant_id
  before insert on public.assistente_consulta
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_assistente_consulta_updated_at on public.assistente_consulta;
create trigger trg_assistente_consulta_updated_at
  before update on public.assistente_consulta
  for each row execute function public.comex_marcar_atualizacao();

alter table public.assistente_consulta enable row level security;

drop policy if exists tenant_isolation_assistente_consulta on public.assistente_consulta;
create policy tenant_isolation_assistente_consulta on public.assistente_consulta
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists assistente_consulta_acesso on public.assistente_consulta;
create policy assistente_consulta_acesso on public.assistente_consulta
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.assistente_consulta from anon;
grant all on public.assistente_consulta to authenticated;
grant all on public.assistente_consulta to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'assistente_consulta';
  if v_cols <> 17 then
    v_falhas := v_falhas || array['E166: assistente_consulta colunas: ' || v_cols || ', esperado 17'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'assistente_consulta';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E166: assistente_consulta politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.assistente_consulta', 'select') then
    v_falhas := v_falhas || array['E166: anon nao pode ler assistente_consulta'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
