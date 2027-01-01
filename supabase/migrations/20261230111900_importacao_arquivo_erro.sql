-- E107b - importacao_arquivo_erro: erros por linha
-- F07, depende de E107 (importacao_arquivo).

create table if not exists public.importacao_arquivo_erro (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  importacao_id uuid not null references public.importacao_arquivo (id) on delete cascade,
  linha integer not null,
  coluna text,
  valor text,
  mensagem text not null,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

comment on table public.importacao_arquivo_erro is
  'Cada erro de leitura de um arquivo de importacao, por linha e coluna (E107).';

create index if not exists idx_importacao_arquivo_erro_importacao_id_linha
  on public.importacao_arquivo_erro (importacao_id, linha);

drop trigger if exists a_fill_tenant_id on public.importacao_arquivo_erro;
create trigger a_fill_tenant_id
  before insert on public.importacao_arquivo_erro
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_importacao_arquivo_erro_updated_at on public.importacao_arquivo_erro;
create trigger trg_importacao_arquivo_erro_updated_at
  before update on public.importacao_arquivo_erro
  for each row execute function public.comex_marcar_atualizacao();

alter table public.importacao_arquivo_erro enable row level security;

drop policy if exists tenant_isolation_importacao_arquivo_erro on public.importacao_arquivo_erro;
create policy tenant_isolation_importacao_arquivo_erro on public.importacao_arquivo_erro
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists importacao_arquivo_erro_acesso on public.importacao_arquivo_erro;
create policy importacao_arquivo_erro_acesso on public.importacao_arquivo_erro
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.importacao_arquivo_erro from anon;
grant all on public.importacao_arquivo_erro to authenticated;
grant all on public.importacao_arquivo_erro to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'importacao_arquivo_erro'
     and is_generated = 'NEVER';
  if v_cols <> 11 then
    v_falhas := v_falhas || array['E107b: importacao_arquivo_erro colunas: ' || v_cols || ', esperado 11'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'importacao_arquivo_erro';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E107b: importacao_arquivo_erro politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.importacao_arquivo_erro', 'select') then
    v_falhas := v_falhas || array['E107b: anon nao pode ler importacao_arquivo_erro'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
