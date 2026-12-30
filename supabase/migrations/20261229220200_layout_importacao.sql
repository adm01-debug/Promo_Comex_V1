-- E106 -- layout_importacao: o mapa salvo entre as colunas de um arquivo
-- exportado por uma fonte e os campos de embarque_registro. Quem le o arquivo
-- e aplica o mapa e a funcao de importacao (E260); esta etapa nao le arquivo
-- nenhum e nao insere layout nenhum. Os layouts prontos entram na E262,
-- depois de conferidos com arquivo real (o 52wmb nao documenta o formato).

create table if not exists public.layout_importacao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  fonte_id uuid not null references public.fonte_dados (id) on delete cascade,
  nome text not null,
  formato text not null,
  separador text,
  codificacao text default 'utf-8',
  linha_cabecalho smallint not null default 1,
  formato_data text,
  separador_decimal text default '.',
  mapeamento jsonb not null,
  transformacoes jsonb not null default '{}',
  padrao boolean not null default false,
  cancelado_em timestamptz,
  cancelado_por uuid,
  motivo_cancelamento text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid,
  updated_by uuid,
  constraint uq_layout_importacao_fonte_id_nome unique (fonte_id, nome),
  constraint ck_layout_importacao_formato check (formato in ('csv', 'xlsx', 'json')),
  constraint ck_layout_importacao_json check (
    jsonb_typeof(mapeamento) = 'object'
    and mapeamento <> '{}'::jsonb
    and jsonb_typeof(transformacoes) = 'object'
  ),
  constraint ck_layout_importacao_csv
    check (formato <> 'csv' or separador is not null),
  constraint ck_layout_importacao_decimal
    check (separador_decimal is null or separador_decimal in ('.', ',')),
  constraint ck_layout_importacao_cabecalho
    check (linha_cabecalho >= 1),
  constraint ck_layout_importacao_cancelamento
    check (cancelado_em is null or nullif(btrim(motivo_cancelamento), '') is not null)
);

comment on table public.layout_importacao is
  'Mapa salvo das colunas de um arquivo exportado por uma fonte para os campos de embarque_registro. Cada fonte tem no maximo um layout padrao ativo; o segundo e recusado com 23505.';
comment on column public.layout_importacao.mapeamento is
  'Objeto {coluna_do_arquivo: campo_de_destino}. O destino e uma coluna de embarque_registro que quem importa pode preencher; ficam de fora id, tenant_id, hash_dedup, preco_por_kg_usd, importador_id, fornecedor_id e as colunas de controle. O banco nao confere os nomes: quem confere e a funcao de importacao (E260).';
comment on column public.layout_importacao.transformacoes is
  'Regras por campo, por exemplo tirar pontos do NCM ou converter tonelada em quilo. O formato das regras e definido na E260.';
comment on column public.layout_importacao.separador is
  'Separador de campo do CSV. Obrigatorio quando formato = csv.';
comment on column public.layout_importacao.formato_data is
  'Formato das datas do arquivo, por exemplo DD/MM/YYYY.';
comment on column public.layout_importacao.linha_cabecalho is
  'Linha do arquivo que traz o cabecalho. A contagem comeca em 1.';
comment on column public.layout_importacao.separador_decimal is
  'Separador decimal do arquivo: ponto ou virgula. Nasce ponto.';
comment on column public.layout_importacao.padrao is
  'Layout usado quando quem importa nao escolhe nenhum. Um padrao ativo por fonte.';

create unique index if not exists uq_layout_importacao_padrao
  on public.layout_importacao (fonte_id) where padrao and cancelado_em is null;

create index if not exists idx_layout_importacao_fonte_id
  on public.layout_importacao (fonte_id);
create index if not exists idx_layout_importacao_tenant_id
  on public.layout_importacao (tenant_id);

drop trigger if exists a_fill_tenant_id on public.layout_importacao;
create trigger a_fill_tenant_id
  before insert on public.layout_importacao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_layout_importacao_updated_at on public.layout_importacao;
create trigger trg_layout_importacao_updated_at
  before update on public.layout_importacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.layout_importacao enable row level security;

drop policy if exists tenant_isolation_layout_importacao on public.layout_importacao;
create policy tenant_isolation_layout_importacao on public.layout_importacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists layout_importacao_leitura on public.layout_importacao;
create policy layout_importacao_leitura on public.layout_importacao
  for select to authenticated
  using (public.comex_papel_em(
    array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
  ));

drop policy if exists layout_importacao_insercao on public.layout_importacao;
create policy layout_importacao_insercao on public.layout_importacao
  for insert to authenticated
  with check (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

drop policy if exists layout_importacao_alteracao on public.layout_importacao;
create policy layout_importacao_alteracao on public.layout_importacao
  for update to authenticated
  using (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
  with check (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

-- Cancelar e preencher cancelado_em: so coordenador e administrador.
drop policy if exists layout_importacao_cancelamento on public.layout_importacao;
create policy layout_importacao_cancelamento on public.layout_importacao
  for update to authenticated
  using (public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]));

revoke all on public.layout_importacao from anon;
revoke delete on public.layout_importacao from authenticated;
grant select, insert, update on public.layout_importacao to authenticated;
grant all on public.layout_importacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_qtd integer;
  v_def text;
begin
  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'layout_importacao';
  if v_qtd <> 20 then
    v_falhas := v_falhas || array['layout_importacao deveria ter 20 colunas (11 do contrato, o id, 3 de cancelamento e 5 padrao); tem ' || v_qtd];
  end if;

  if not exists (select 1 from pg_constraint where conname = 'uq_layout_importacao_fonte_id_nome'
                  and pg_get_constraintdef(oid) like '%(fonte_id, nome)%') then
    v_falhas := v_falhas || array['falta a unicidade (fonte_id, nome)'];
  end if;

  select indexdef into v_def
    from pg_indexes
   where schemaname = 'public' and tablename = 'layout_importacao'
     and indexname = 'uq_layout_importacao_padrao';
  if v_def is null or v_def not like 'CREATE UNIQUE%'
     or v_def not like '%cancelado_em IS NULL%' then
    v_falhas := v_falhas || array['uq_layout_importacao_padrao deveria ser unico em (fonte_id) com padrao e cancelado_em is null'];
  end if;

  select pg_get_constraintdef(oid) into v_def
    from pg_constraint where conname = 'ck_layout_importacao_formato';
  if v_def is null or (length(v_def) - length(replace(v_def, '''', ''))) / 2 <> 3 then
    v_falhas := v_falhas || array['ck_layout_importacao_formato deveria ter os 3 formatos do contrato'];
  end if;

  select pg_get_constraintdef(oid) into v_def
    from pg_constraint where conname = 'ck_layout_importacao_json';
  if v_def is null or v_def not like '%{}%' then
    v_falhas := v_falhas || array['ck_layout_importacao_json deveria recusar mapeamento vazio'];
  end if;

  select count(*) into v_qtd
    from pg_policies
   where schemaname = 'public' and tablename = 'layout_importacao';
  if v_qtd <> 5 then
    v_falhas := v_falhas || array['layout_importacao deveria ter 5 politicas; tem ' || v_qtd];
  end if;

  if has_table_privilege('authenticated', 'public.layout_importacao', 'delete') then
    v_falhas := v_falhas || array['authenticated nao pode ter delete'];
  end if;
  if has_table_privilege('anon', 'public.layout_importacao', 'select') then
    v_falhas := v_falhas || array['anon nao pode ler'];
  end if;

  select count(*) into v_qtd from public.layout_importacao;
  if v_qtd <> 0 then
    v_falhas := v_falhas || array['a migracao nao pode inserir layout; ha ' || v_qtd];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E106 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
