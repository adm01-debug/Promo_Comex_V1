-- E155 - Comparacao de cenarios
-- F10, depende de [].

create table if not exists public.simulacao_comparacao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  codigo text not null,
  nome text not null,
  tipo public.tipo_cenario not null,
  descricao_md text,
  criterio text not null default 'menor_custo',
  vencedora_id uuid,
  recomendacao_md text,
  riscos_md text,
  decidida_por uuid,
  decidida_em timestamptz,
  constraint uq_simulacao_comparacao_codigo unique (codigo),
  constraint ck_simulacao_comparacao_criterio check (criterio in ('menor_custo','menor_prazo','menor_caixa','equilibrado')),
  constraint ck_simulacao_comparacao_decisao check (decidida_em is null or decidida_por is not null)
);

comment on table public.simulacao_comparacao is
  'Conjunto de simulacoes da mesma compra em cenarios diferentes: responde por qual porto, qual estado e qual modalidade vale mais.';

create index if not exists idx_simulacao_comparacao_tipo
  on public.simulacao_comparacao (tipo);

drop trigger if exists a_fill_tenant_id on public.simulacao_comparacao;
create trigger a_fill_tenant_id
  before insert on public.simulacao_comparacao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_simulacao_comparacao_updated_at on public.simulacao_comparacao;
create trigger trg_simulacao_comparacao_updated_at
  before update on public.simulacao_comparacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.simulacao_comparacao enable row level security;

drop policy if exists tenant_isolation_simulacao_comparacao on public.simulacao_comparacao;
create policy tenant_isolation_simulacao_comparacao on public.simulacao_comparacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists simulacao_comparacao_acesso on public.simulacao_comparacao;
create policy simulacao_comparacao_acesso on public.simulacao_comparacao
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.simulacao_comparacao from anon;
grant all on public.simulacao_comparacao to authenticated;
grant all on public.simulacao_comparacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'simulacao_comparacao';
  if v_cols <> 15 then
    v_falhas := v_falhas || array['E155: simulacao_comparacao colunas: ' || v_cols || ', esperado 15'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'simulacao_comparacao';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E155: simulacao_comparacao politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.simulacao_comparacao', 'select') then
    v_falhas := v_falhas || array['E155: anon nao pode ler simulacao_comparacao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
