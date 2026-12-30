-- E105 -- monitoramento e monitoramento_achado: o que vigiar, com que
-- frequencia, e o que mudou desde a rodada anterior. A rotina que roda os
-- monitoramentos vencidos e a monitoramentos-rodar (E266); esta etapa nao
-- agenda nada e nao cria gatilho de achado.

create table if not exists public.monitoramento (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  nome text not null,
  tipo text not null,
  importador_id uuid references public.importador_nacional (id) on delete cascade,
  fornecedor_id uuid references public.fornecedor_exterior (id) on delete cascade,
  ncm_codigo text,
  palavra_chave text,
  fontes uuid[] not null default '{}',
  frequencia_cron text not null default '0 6 * * 1',
  ativo boolean not null default true,
  notificar_usuarios uuid[] default '{}',
  ultima_rodada_em timestamptz,
  resumo_ultima_rodada jsonb,
  cancelado_em timestamptz,
  cancelado_por uuid,
  motivo_cancelamento text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid,
  updated_by uuid,
  constraint ck_monitoramento_tipo check (tipo in (
    'importador', 'fornecedor', 'ncm', 'palavra_chave', 'par_importador_fornecedor'
  )),
  constraint ck_monitoramento_alvo check (
    (tipo = 'importador' and importador_id is not null)
    or (tipo = 'fornecedor' and fornecedor_id is not null)
    or (tipo = 'ncm' and ncm_codigo is not null)
    or (tipo = 'palavra_chave' and btrim(coalesce(palavra_chave, '')) <> '')
    or (tipo = 'par_importador_fornecedor' and importador_id is not null and fornecedor_id is not null)
  ),
  constraint ck_monitoramento_ncm check (ncm_codigo is null or ncm_codigo ~ '^[0-9]{2,8}$'),
  constraint ck_monitoramento_cancelamento
    check (cancelado_em is null or nullif(btrim(motivo_cancelamento), '') is not null)
);

comment on table public.monitoramento is
  'O que vigiar e com que frequencia. Cada rodada compara com a anterior e gera achados em monitoramento_achado. Desligar um monitoramento e ativo = false; desistir dele e cancelar, com motivo.';
comment on column public.monitoramento.fontes is
  'Lista de id de fonte_dados que a rodada consulta. Coluna de lista nao aceita chave estrangeira; quem aponta para fonte inexistente e ignorado pela rotina.';
comment on column public.monitoramento.frequencia_cron is
  'Expressao cron da rodada. Nasce 0 6 * * 1 (segunda-feira as 6h); quem agenda e a monitoramentos-rodar (E266).';
comment on column public.monitoramento.notificar_usuarios is
  'Quem recebe o achado. Vazio quer dizer o grupo todo pela tela.';

create index if not exists idx_monitoramento_ativo
  on public.monitoramento (ativo) where cancelado_em is null;
create index if not exists idx_monitoramento_tenant_id
  on public.monitoramento (tenant_id);

create table if not exists public.monitoramento_achado (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  monitoramento_id uuid not null references public.monitoramento (id) on delete cascade,
  tipo text not null,
  titulo text not null,
  descricao text,
  dados jsonb not null default '{}',
  importador_id uuid references public.importador_nacional (id) on delete set null,
  fornecedor_id uuid references public.fornecedor_exterior (id) on delete set null,
  detectado_em timestamptz not null default now(),
  visto_por uuid,
  visto_em timestamptz,
  acao_tomada text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid,
  updated_by uuid,
  constraint ck_monitoramento_achado_tipo check (tipo in (
    'fornecedor_novo', 'fornecedor_sumiu', 'volume_subiu', 'volume_caiu', 'ncm_novo',
    'preco_caiu', 'preco_subiu', 'porto_novo', 'primeira_homologacao'
  )),
  constraint ck_monitoramento_achado_visto check ((visto_por is null) = (visto_em is null)),
  constraint ck_monitoramento_achado_dados check (jsonb_typeof(dados) = 'object')
);

comment on table public.monitoramento_achado is
  'O que a rodada encontrou de diferente da anterior. Achado nao e cancelado nem apagado: e o historico do que mudou. Desligar um monitoramento e ativo = false em monitoramento.';
comment on column public.monitoramento_achado.dados is
  'Os numeros que sustentam o achado, por exemplo os embarques antes e depois.';
comment on column public.monitoramento_achado.acao_tomada is
  'O que a pessoa fez com o achado: virou cotacao, descartado, e assim por diante.';

create index if not exists idx_monitoramento_achado_monitoramento_id_detectado_em
  on public.monitoramento_achado (monitoramento_id, detectado_em desc);
create index if not exists idx_monitoramento_achado_nao_visto
  on public.monitoramento_achado (detectado_em desc) where visto_em is null;
create index if not exists idx_monitoramento_achado_importador_id
  on public.monitoramento_achado (importador_id);
create index if not exists idx_monitoramento_achado_tenant_id
  on public.monitoramento_achado (tenant_id);

drop trigger if exists a_fill_tenant_id on public.monitoramento;
create trigger a_fill_tenant_id
  before insert on public.monitoramento
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_monitoramento_updated_at on public.monitoramento;
create trigger trg_monitoramento_updated_at
  before update on public.monitoramento
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists a_fill_tenant_id on public.monitoramento_achado;
create trigger a_fill_tenant_id
  before insert on public.monitoramento_achado
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_monitoramento_achado_updated_at on public.monitoramento_achado;
create trigger trg_monitoramento_achado_updated_at
  before update on public.monitoramento_achado
  for each row execute function public.comex_marcar_atualizacao();

alter table public.monitoramento enable row level security;

drop policy if exists tenant_isolation_monitoramento on public.monitoramento;
create policy tenant_isolation_monitoramento on public.monitoramento
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists monitoramento_leitura on public.monitoramento;
create policy monitoramento_leitura on public.monitoramento
  for select to authenticated
  using (public.comex_papel_em(
    array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
  ));

drop policy if exists monitoramento_insercao on public.monitoramento;
create policy monitoramento_insercao on public.monitoramento
  for insert to authenticated
  with check (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

drop policy if exists monitoramento_alteracao on public.monitoramento;
create policy monitoramento_alteracao on public.monitoramento
  for update to authenticated
  using (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
  with check (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

-- Cancelar e preencher cancelado_em: so coordenador e administrador.
drop policy if exists monitoramento_cancelamento on public.monitoramento;
create policy monitoramento_cancelamento on public.monitoramento
  for update to authenticated
  using (public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]));

alter table public.monitoramento_achado enable row level security;

drop policy if exists tenant_isolation_monitoramento_achado on public.monitoramento_achado;
create policy tenant_isolation_monitoramento_achado on public.monitoramento_achado
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists monitoramento_achado_leitura on public.monitoramento_achado;
create policy monitoramento_achado_leitura on public.monitoramento_achado
  for select to authenticated
  using (public.comex_papel_em(
    array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
  ));

drop policy if exists monitoramento_achado_insercao on public.monitoramento_achado;
create policy monitoramento_achado_insercao on public.monitoramento_achado
  for insert to authenticated
  with check (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

drop policy if exists monitoramento_achado_alteracao on public.monitoramento_achado;
create policy monitoramento_achado_alteracao on public.monitoramento_achado
  for update to authenticated
  using (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
  with check (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

revoke all on public.monitoramento from anon;
revoke delete on public.monitoramento from authenticated;
grant select, insert, update on public.monitoramento to authenticated;
grant all on public.monitoramento to service_role;

revoke all on public.monitoramento_achado from anon;
revoke delete on public.monitoramento_achado from authenticated;
grant select, insert, update on public.monitoramento_achado to authenticated;
grant all on public.monitoramento_achado to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_qtd integer;
  v_def text;
begin
  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'monitoramento';
  if v_qtd <> 21 then
    v_falhas := v_falhas || array['monitoramento deveria ter 21 colunas (12 do contrato, 3 de cancelamento e 6 padrao); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'monitoramento_achado';
  if v_qtd <> 17 then
    v_falhas := v_falhas || array['monitoramento_achado deveria ter 17 colunas (11 do contrato, o id e as 5 padrao); tem ' || v_qtd];
  end if;

  if not exists (select 1 from information_schema.columns
                  where table_schema = 'public' and table_name = 'monitoramento'
                    and column_name = 'cancelado_em') then
    v_falhas := v_falhas || array['monitoramento precisa de cancelamento'];
  end if;
  if exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'monitoramento_achado'
                and column_name = 'cancelado_em') then
    v_falhas := v_falhas || array['monitoramento_achado nao tem cancelamento'];
  end if;

  select pg_get_constraintdef(oid) into v_def
    from pg_constraint where conname = 'ck_monitoramento_alvo';
  if v_def is null or v_def not like '%par_importador_fornecedor%'
     or v_def not like '%palavra_chave%' then
    v_falhas := v_falhas || array['ck_monitoramento_alvo nao cobre os cinco tipos'];
  end if;

  select pg_get_constraintdef(oid) into v_def
    from pg_constraint where conname = 'ck_monitoramento_achado_tipo';
  if v_def is null or (length(v_def) - length(replace(v_def, '''', ''))) / 2 <> 9 then
    v_falhas := v_falhas || array['ck_monitoramento_achado_tipo deveria ter os 9 valores do dominio'];
  end if;

  select column_default into v_def
    from information_schema.columns
   where table_schema = 'public' and table_name = 'monitoramento'
     and column_name = 'frequencia_cron';
  if v_def is null or v_def not like '%0 6 * * 1%' then
    v_falhas := v_falhas || array['frequencia_cron deveria nascer 0 6 * * 1'];
  end if;

  select count(*) into v_qtd
    from pg_policies
   where schemaname = 'public' and tablename = 'monitoramento';
  if v_qtd <> 5 then
    v_falhas := v_falhas || array['monitoramento deveria ter 5 politicas; tem ' || v_qtd];
  end if;

  select count(*) into v_qtd
    from pg_policies
   where schemaname = 'public' and tablename = 'monitoramento_achado';
  if v_qtd <> 4 then
    v_falhas := v_falhas || array['monitoramento_achado deveria ter 4 politicas; tem ' || v_qtd];
  end if;

  if has_table_privilege('authenticated', 'public.monitoramento', 'delete')
     or has_table_privilege('authenticated', 'public.monitoramento_achado', 'delete') then
    v_falhas := v_falhas || array['authenticated nao pode ter delete nas duas tabelas'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E105 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
