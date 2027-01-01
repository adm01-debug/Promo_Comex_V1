-- E113 - processo_participante: quem acompanha
-- F07, depende de E112 (processo_importacao) e E078/E080 (parceiro_contato, fornecedor_contato).

create table if not exists public.processo_participante (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid not null references public.processo_importacao (id) on delete cascade,
  usuario_id uuid,
  parceiro_contato_id uuid references public.parceiro_contato (id) on delete cascade,
  fornecedor_contato_id uuid references public.fornecedor_contato (id) on delete cascade,
  papel public.papel_no_processo not null,
  recebe_alertas boolean not null default true,
  tipos_alerta text[] not null default '{}'::text[],
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_processo_participante_um_contato check (
    (case when usuario_id is null then 0 else 1 end)
  + (case when parceiro_contato_id is null then 0 else 1 end)
  + (case when fornecedor_contato_id is null then 0 else 1 end) = 1)
);

comment on table public.processo_participante is
  'Quem acompanha o processo, interno ou externo (E113). Contato externo recebe aviso sem precisar de login.';

create index if not exists idx_processo_participante_processo_id
  on public.processo_participante (processo_id);

create index if not exists idx_processo_participante_usuario_id
  on public.processo_participante (usuario_id);

drop trigger if exists a_fill_tenant_id on public.processo_participante;
create trigger a_fill_tenant_id
  before insert on public.processo_participante
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_processo_participante_updated_at on public.processo_participante;
create trigger trg_processo_participante_updated_at
  before update on public.processo_participante
  for each row execute function public.comex_marcar_atualizacao();

alter table public.processo_participante enable row level security;

drop policy if exists tenant_isolation_processo_participante on public.processo_participante;
create policy tenant_isolation_processo_participante on public.processo_participante
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists processo_participante_acesso on public.processo_participante;
create policy processo_participante_acesso on public.processo_participante
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.processo_participante from anon;
grant all on public.processo_participante to authenticated;
grant all on public.processo_participante to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'processo_participante'
     and is_generated = 'NEVER';
  if v_cols <> 13 then
    v_falhas := v_falhas || array['E113: processo_participante colunas: ' || v_cols || ', esperado 13'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'processo_participante';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E113: processo_participante politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.processo_participante', 'select') then
    v_falhas := v_falhas || array['E113: anon nao pode ler processo_participante'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
