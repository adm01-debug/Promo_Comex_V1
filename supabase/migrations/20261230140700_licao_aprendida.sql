-- E165 - Licao aprendida
-- F11, depende de processo_importacao, ocorrencia, fornecedor_exterior, kanban_etapa_item_modelo.

create table if not exists public.licao_aprendida (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  processo_id uuid references public.processo_importacao (id) on delete set null,
  ocorrencia_id uuid references public.ocorrencia (id) on delete set null,
  fornecedor_id uuid references public.fornecedor_exterior (id) on delete set null,
  categoria public.categoria_risco not null,
  o_que_aconteceu_md text not null,
  o_que_fazer_diferente_md text not null,
  virou_item_de_checklist boolean not null default false,
  kanban_item_modelo_id uuid references public.kanban_etapa_item_modelo (id) on delete set null,
  registrada_por uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.licao_aprendida is
  'O que deu errado numa importacao e o que fazer diferente da proxima vez.';

create index if not exists idx_licao_aprendida_categoria
  on public.licao_aprendida (categoria);

create index if not exists idx_licao_aprendida_fornecedor
  on public.licao_aprendida (fornecedor_id);

drop trigger if exists a_fill_tenant_id on public.licao_aprendida;
create trigger a_fill_tenant_id
  before insert on public.licao_aprendida
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_licao_aprendida_updated_at on public.licao_aprendida;
create trigger trg_licao_aprendida_updated_at
  before update on public.licao_aprendida
  for each row execute function public.comex_marcar_atualizacao();

alter table public.licao_aprendida enable row level security;

drop policy if exists tenant_isolation_licao_aprendida on public.licao_aprendida;
create policy tenant_isolation_licao_aprendida on public.licao_aprendida
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists licao_aprendida_acesso on public.licao_aprendida;
create policy licao_aprendida_acesso on public.licao_aprendida
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.licao_aprendida from anon;
grant all on public.licao_aprendida to authenticated;
grant all on public.licao_aprendida to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'licao_aprendida';
  if v_cols <> 15 then
    v_falhas := v_falhas || array['E165: licao_aprendida colunas: ' || v_cols || ', esperado 15'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'licao_aprendida';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E165: licao_aprendida politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.licao_aprendida', 'select') then
    v_falhas := v_falhas || array['E165: anon nao pode ler licao_aprendida'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
