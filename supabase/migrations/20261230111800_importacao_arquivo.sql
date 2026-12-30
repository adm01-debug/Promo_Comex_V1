-- E107 - importacao_arquivo: cada arquivo enviado
-- F07, depende de E091 (fonte_dados), E106 (layout_importacao), E095 (importador_nacional), E035 (anexo) e E092 (fonte_execucao).

create table if not exists public.importacao_arquivo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  fonte_id uuid not null references public.fonte_dados (id) on delete restrict,
  layout_id uuid references public.layout_importacao (id) on delete set null,
  execucao_id uuid references public.fonte_execucao (id) on delete set null,
  anexo_id uuid not null references public.anexo (id) on delete restrict,
  nome_arquivo text not null,
  hash_arquivo text not null,
  alvo_importador_id uuid references public.importador_nacional (id) on delete set null,
  periodo_inicio date,
  periodo_fim date,
  status public.status_importacao_arquivo not null default 'enviado',
  linhas_total integer,
  linhas_ok integer,
  linhas_duplicadas integer,
  linhas_com_erro integer,
  enviado_por uuid not null,
  concluido_em timestamptz,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint ck_importacao_arquivo_periodo check (periodo_inicio is null or periodo_fim is null or periodo_inicio <= periodo_fim)
);

comment on table public.importacao_arquivo is
  'Cada arquivo de embarques enviado pela tela de importacao (E107). O mesmo arquivo nao entra duas vezes enquanto nao for desfeito.';

create index if not exists idx_importacao_arquivo_fonte_id
  on public.importacao_arquivo (fonte_id);

create index if not exists idx_importacao_arquivo_status
  on public.importacao_arquivo (status);

drop trigger if exists a_fill_tenant_id on public.importacao_arquivo;
create trigger a_fill_tenant_id
  before insert on public.importacao_arquivo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_importacao_arquivo_updated_at on public.importacao_arquivo;
create trigger trg_importacao_arquivo_updated_at
  before update on public.importacao_arquivo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.importacao_arquivo enable row level security;

drop policy if exists tenant_isolation_importacao_arquivo on public.importacao_arquivo;
create policy tenant_isolation_importacao_arquivo on public.importacao_arquivo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists importacao_arquivo_acesso on public.importacao_arquivo;
create policy importacao_arquivo_acesso on public.importacao_arquivo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.importacao_arquivo from anon;
grant all on public.importacao_arquivo to authenticated;
grant all on public.importacao_arquivo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'importacao_arquivo'
     and is_generated = 'NEVER';
  if v_cols <> 22 then
    v_falhas := v_falhas || array['E107: importacao_arquivo colunas: ' || v_cols || ', esperado 22'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'importacao_arquivo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E107: importacao_arquivo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.importacao_arquivo', 'select') then
    v_falhas := v_falhas || array['E107: anon nao pode ler importacao_arquivo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
