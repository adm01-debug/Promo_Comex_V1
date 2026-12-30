-- E103 -- homologacao_anatel: a base aberta de produtos homologados da Anatel.
-- Cada linha liga um solicitante brasileiro (CNPJ) a um fabricante estrangeiro:
-- e evidencia oficial de fabrica. Gravacao so por conector (E242) ou funcao,
-- com a chave de servico; o botao de vincular fornecedor da tela nao altera
-- esta tabela direto: passa pela fila de nomes (E100).

create table if not exists public.homologacao_anatel (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  numero_homologacao text not null,
  data_homologacao date,
  validade date,
  solicitante_cnpj text not null,
  solicitante_nome text,
  fabricante_nome text not null,
  fabricante_pais text,
  modelo text,
  nome_comercial text,
  tipo_produto text,
  categoria text,
  importador_id uuid references public.importador_nacional (id) on delete set null,
  fornecedor_id uuid references public.fornecedor_exterior (id) on delete set null,
  execucao_id uuid references public.fonte_execucao (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid,
  updated_by uuid,
  constraint uq_homologacao_anatel_numero_homologacao unique (numero_homologacao),
  constraint ck_homologacao_anatel_cnpj check (solicitante_cnpj ~ '^[0-9A-Z]+$'),
  constraint ck_homologacao_anatel_fabricante check (btrim(fabricante_nome) <> '')
);

comment on table public.homologacao_anatel is
  'Base aberta de produtos homologados da Anatel. Cada linha liga um solicitante brasileiro (CNPJ) a um fabricante estrangeiro: e evidencia oficial de fabrica. A evidencia em fornecedor_classe_evidencia e criada pelo conector (E242) e pela E189, nunca por gatilho desta tabela.';
comment on column public.homologacao_anatel.data_homologacao is
  'Do arquivo aberto da Anatel, coluna "Data da Homologacao".';
comment on column public.homologacao_anatel.numero_homologacao is
  'Do arquivo aberto da Anatel, coluna "Numero de Homologacao". Unico.';
comment on column public.homologacao_anatel.validade is
  'Nao vem no arquivo aberto da Anatel; fica nula.';
comment on column public.homologacao_anatel.solicitante_cnpj is
  'Do arquivo aberto da Anatel, coluna "CNPJ do Solicitante". So letras e digitos, sem pontuacao; nao se valida digito verificador nem tamanho porque o dado e da fonte.';
comment on column public.homologacao_anatel.solicitante_nome is
  'Do arquivo aberto da Anatel, coluna "Nome do Solicitante".';
comment on column public.homologacao_anatel.fabricante_nome is
  'Do arquivo aberto da Anatel, coluna "Nome do Fabricante", como a Anatel escreveu. O vinculo com o cadastro vai em fornecedor_id, por semelhanca de nome (indice de trigramas).';
comment on column public.homologacao_anatel.fabricante_pais is
  'Do arquivo aberto da Anatel, coluna "Pais do Fabricante".';
comment on column public.homologacao_anatel.modelo is
  'Do arquivo aberto da Anatel, coluna "Modelo".';
comment on column public.homologacao_anatel.nome_comercial is
  'Do arquivo aberto da Anatel, coluna "Nome Comercial".';
comment on column public.homologacao_anatel.tipo_produto is
  'Do arquivo aberto da Anatel, coluna "Tipo do Produto".';
comment on column public.homologacao_anatel.categoria is
  'Nao vem no arquivo aberto da Anatel; fica nula.';
comment on column public.homologacao_anatel.importador_id is
  'Importador nacional que e o solicitante do CNPJ, quando a fila de nomes resolve.';
comment on column public.homologacao_anatel.fornecedor_id is
  'Fornecedor estrangeiro que e o fabricante, quando a fila de nomes resolve.';
comment on column public.homologacao_anatel.execucao_id is
  'Execucao da fonte que trouxe a linha (fonte_execucao).';

create index if not exists idx_homologacao_anatel_solicitante_cnpj
  on public.homologacao_anatel (solicitante_cnpj);
create index if not exists idx_homologacao_anatel_fornecedor_id
  on public.homologacao_anatel (fornecedor_id);
create index if not exists idx_homologacao_anatel_fabricante_nome_trgm
  on public.homologacao_anatel using gin (fabricante_nome extensions.gin_trgm_ops);
create index if not exists idx_homologacao_anatel_importador_id
  on public.homologacao_anatel (importador_id);
create index if not exists idx_homologacao_anatel_tenant_id
  on public.homologacao_anatel (tenant_id);

drop trigger if exists a_fill_tenant_id on public.homologacao_anatel;
create trigger a_fill_tenant_id
  before insert on public.homologacao_anatel
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_homologacao_anatel_updated_at on public.homologacao_anatel;
create trigger trg_homologacao_anatel_updated_at
  before update on public.homologacao_anatel
  for each row execute function public.comex_marcar_atualizacao();

alter table public.homologacao_anatel enable row level security;

drop policy if exists tenant_isolation_homologacao_anatel on public.homologacao_anatel;
create policy tenant_isolation_homologacao_anatel on public.homologacao_anatel
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists homologacao_anatel_leitura on public.homologacao_anatel;
create policy homologacao_anatel_leitura on public.homologacao_anatel
  for select to authenticated
  using (public.comex_papel_em(
    array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
  ));

revoke all on public.homologacao_anatel from anon;
revoke all on public.homologacao_anatel from authenticated;
grant select on public.homologacao_anatel to authenticated;
grant all on public.homologacao_anatel to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_qtd integer;
begin
  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'homologacao_anatel';
  if v_qtd <> 20 then
    v_falhas := v_falhas || array['homologacao_anatel deveria ter 20 colunas (14 do contrato e 6 padrao); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd
    from pg_policies
   where schemaname = 'public' and tablename = 'homologacao_anatel'
     and policyname in ('tenant_isolation_homologacao_anatel', 'homologacao_anatel_leitura');
  if v_qtd <> 2 then
    v_falhas := v_falhas || array['faltam politicas: tem ' || v_qtd || ' das 2 do plano'];
  end if;

  select count(*) into v_qtd
    from pg_indexes
   where schemaname = 'public' and tablename = 'homologacao_anatel'
     and indexname in ('idx_homologacao_anatel_solicitante_cnpj',
                       'idx_homologacao_anatel_fornecedor_id',
                       'idx_homologacao_anatel_fabricante_nome_trgm',
                       'idx_homologacao_anatel_importador_id',
                       'uq_homologacao_anatel_numero_homologacao');
  if v_qtd <> 5 then
    v_falhas := v_falhas || array['faltam indices: tem ' || v_qtd || ' dos 5 do plano'];
  end if;

  if has_table_privilege('authenticated', 'public.homologacao_anatel', 'insert')
     or has_table_privilege('authenticated', 'public.homologacao_anatel', 'update')
     or has_table_privilege('authenticated', 'public.homologacao_anatel', 'delete') then
    v_falhas := v_falhas || array['authenticated so pode ler homologacao_anatel'];
  end if;
  if has_table_privilege('anon', 'public.homologacao_anatel', 'select') then
    v_falhas := v_falhas || array['anon nao pode ler homologacao_anatel'];
  end if;

  select count(*) into v_qtd
    from pg_description d
    join pg_class c on c.oid = d.objoid
    join pg_attribute a on a.attrelid = c.oid and a.attnum = d.objsubid
   where c.oid = 'public.homologacao_anatel'::regclass and d.description is not null;
  if v_qtd < 13 then
    v_falhas := v_falhas || array['faltam comentarios de coluna: tem ' || v_qtd || ' dos 13 que vem do arquivo'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E103 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
