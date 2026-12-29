-- E071 — fornecedor_exterior: cadastro mestre das empresas estrangeiras.
--
-- Fase F05. Guarda tanto as empresas que hoje vendem para os importadores
-- nacionais quanto as candidatas a vender para nós. `codigo` (FOR-000123) é
-- informado por quem insere até a E168 gerar sozinho.
--
-- Decisões desta etapa:
--   D-48  `busca` é tsvector em português com unaccent, mantido pelo gatilho
--         `fornecedor_exterior_atualizar_busca` (peso A nome, B produtos e
--         certificações, C cidade, província e registro).
--   D-49  `tem_conta_verificada`, `sancao_resultado` e `sancao_triado_em` são
--         espelho mantido por função (E182, E247). O gatilho
--         `fornecedor_exterior_proteger_espelho` recusa gravação feita por
--         `authenticated`, sem SECURITY DEFINER, porque só assim vê o papel.
--   D-50  `porto_embarque_id` nasce sem chave estrangeira: `local_logistico`
--         (E045) é etapa posterior; a restrição entra na E167.

begin;

-- 1. Tabela.
create table if not exists public.fornecedor_exterior (
  id                        uuid          not null default gen_random_uuid(),
  tenant_id                 uuid          not null references public.tenants (id) on delete restrict,
  codigo                    text          not null,
  nome_en                   text          not null,
  nome_local                text,
  nome_curto                text,
  tipo_declarado            text          not null default 'nao_informado',
  classe                    text          not null default 'indefinido',
  classe_pontuacao          smallint      not null default 0,
  classe_revisada_por       uuid,
  classe_revisada_em        timestamptz,
  pais_id                   uuid          not null references public.pais (id) on delete restrict,
  provincia                 text,
  cidade                    text,
  endereco                  text,
  endereco_fabrica          text,
  codigo_registro           text,
  data_fundacao             date,
  capital_registrado        text,
  escopo_registrado         text,
  funcionarios              integer,
  capacidade_mensal         text,
  area_m2                   integer,
  faturamento_declarado     text,
  mercados                  text[]        not null default '{}',
  certificacoes             text[]        not null default '{}',
  produtos_principais       text[]        not null default '{}',
  categorias                text[]        not null default '{}',
  site                      text,
  email_geral               text,
  telefone                  text,
  grupo_id                  uuid          references public.fornecedor_exterior (id) on delete restrict,
  singu_fornecedor_id       uuid,
  status                    text          not null default 'prospecto',
  origem                    text          not null,
  origem_detalhe            text,
  exporta_direto            boolean,
  porto_embarque_id         uuid,
  incoterm_usual            text,
  moq_usual                 text,
  prazo_producao_dias       smallint,
  condicao_pagamento_usual  text,
  aceita_inspecao_terceiro  boolean,
  aceita_trade_assurance    boolean,
  tem_conta_verificada      boolean       not null default false,
  sancao_triado_em          timestamptz,
  sancao_resultado          text          not null default 'nao_triado',
  nota_geral                numeric(3,1),
  motivo_bloqueio           text,
  observacao_md             text,
  busca                     tsvector,
  cancelado_em              timestamptz,
  cancelado_por             uuid,
  motivo_cancelamento       text,
  created_at                timestamptz   not null default now(),
  updated_at                timestamptz   not null default now(),
  created_by                uuid          default auth.uid(),
  updated_by                uuid,
  constraint pk_fornecedor_exterior primary key (id)
);

comment on table public.fornecedor_exterior is
  'Cadastro mestre das empresas estrangeiras: as que vendem para os importadores nacionais e as candidatas a vender para a Promo.';
comment on column public.fornecedor_exterior.codigo is
  'Código de negócio do fornecedor, no formato FOR-000123. Único por empresa; o gerador automático é da E168.';
comment on column public.fornecedor_exterior.nome_en is
  'Razão social em inglês, como consta no documento. Não é normalizada nem passada para maiúsculas.';
comment on column public.fornecedor_exterior.nome_local is 'Razão social em chinês ou no idioma local.';
comment on column public.fornecedor_exterior.nome_curto is 'Nome curto pelo qual o fornecedor é conhecido.';
comment on column public.fornecedor_exterior.tipo_declarado is
  'Tipo declarado pelo fornecedor, do domínio tipo_declarado_fornecedor: fabrica, trading, fabrica_com_trading, agente ou nao_informado.';
comment on column public.fornecedor_exterior.classe is
  'Classe calculada pelas evidências (E189), do domínio classe_fornecedor. Nasce indefinido.';
comment on column public.fornecedor_exterior.classe_pontuacao is
  'Soma dos pesos das evidências de classe (E189). Nasce 0.';
comment on column public.fornecedor_exterior.classe_revisada_por is 'Quem revisou a classe calculada.';
comment on column public.fornecedor_exterior.classe_revisada_em is 'Quando a classe calculada foi revisada.';
comment on column public.fornecedor_exterior.pais_id is 'País da sede do fornecedor.';
comment on column public.fornecedor_exterior.provincia is 'Província ou estado da sede.';
comment on column public.fornecedor_exterior.cidade is 'Cidade da sede.';
comment on column public.fornecedor_exterior.endereco is 'Endereço do escritório.';
comment on column public.fornecedor_exterior.endereco_fabrica is 'Endereço da fábrica, quando difere do escritório.';
comment on column public.fornecedor_exterior.codigo_registro is
  'Código de crédito social unificado (China), IEC ou GSTIN (Índia).';
comment on column public.fornecedor_exterior.data_fundacao is 'Data de fundação da empresa.';
comment on column public.fornecedor_exterior.capital_registrado is
  'Capital registrado, como no registro empresarial, com a unidade.';
comment on column public.fornecedor_exterior.escopo_registrado is 'Atividade declarada no registro empresarial.';
comment on column public.fornecedor_exterior.funcionarios is 'Número de funcionários declarado.';
comment on column public.fornecedor_exterior.capacidade_mensal is
  'Capacidade declarada por mês, em texto, com a unidade.';
comment on column public.fornecedor_exterior.area_m2 is 'Área da fábrica em metros quadrados.';
comment on column public.fornecedor_exterior.faturamento_declarado is
  'Faturamento declarado, em texto, com a unidade e o ano.';
comment on column public.fornecedor_exterior.mercados is 'Mercados de exportação declarados.';
comment on column public.fornecedor_exterior.certificacoes is 'Certificações declaradas (ISO, BSCI, Sedex e outras).';
comment on column public.fornecedor_exterior.produtos_principais is 'Produtos principais fabricados ou negociados.';
comment on column public.fornecedor_exterior.categorias is 'Categorias de produto em que o fornecedor atua.';
comment on column public.fornecedor_exterior.site is 'Site público do fornecedor.';
comment on column public.fornecedor_exterior.email_geral is 'E-mail geral do fornecedor; os contatos ficam em fornecedor_contato.';
comment on column public.fornecedor_exterior.telefone is 'Telefone geral, com o código do país.';
comment on column public.fornecedor_exterior.grupo_id is
  'Controladora ou empresa-irmã, na própria tabela.';
comment on column public.fornecedor_exterior.singu_fornecedor_id is
  'Chave do fornecedor no Singu. Sem chave estrangeira: o cadastro mora no Comex.';
comment on column public.fornecedor_exterior.status is
  'Situação do fornecedor, do domínio status_fornecedor. Nasce prospecto.';
comment on column public.fornecedor_exterior.origem is
  'Como o fornecedor entrou no cadastro, do domínio origem_fornecedor.';
comment on column public.fornecedor_exterior.origem_detalhe is 'Detalhe livre da origem.';
comment on column public.fornecedor_exterior.exporta_direto is 'Verdadeiro quando tem registro de exportador próprio.';
comment on column public.fornecedor_exterior.porto_embarque_id is
  'Porto de embarque habitual, em local_logistico (E045). Sem chave estrangeira até a E167.';
comment on column public.fornecedor_exterior.incoterm_usual is 'Incoterm habitual nas negociações.';
comment on column public.fornecedor_exterior.moq_usual is
  'Quantidade mínima de pedido habitual, em texto, com a unidade.';
comment on column public.fornecedor_exterior.prazo_producao_dias is 'Prazo de produção habitual, em dias.';
comment on column public.fornecedor_exterior.condicao_pagamento_usual is 'Condição de pagamento habitual.';
comment on column public.fornecedor_exterior.aceita_inspecao_terceiro is
  'Verdadeiro quando aceita inspeção por terceiro.';
comment on column public.fornecedor_exterior.aceita_trade_assurance is
  'Verdadeiro quando aceita a proteção de pagamento do marketplace.';
comment on column public.fornecedor_exterior.tem_conta_verificada is
  'Espelho de fornecedor_dado_bancario: há conta ativa e verificada. Não revela a conta; só as funções gravam.';
comment on column public.fornecedor_exterior.sancao_triado_em is
  'Momento da última triagem em listas de sanções. Só o conector fonte-sancoes (E247) grava.';
comment on column public.fornecedor_exterior.sancao_resultado is
  'Resultado da triagem de sanções: nao_triado, limpo ou achado. Só o conector de sanções grava.';
comment on column public.fornecedor_exterior.nota_geral is 'Nota geral de avaliação, de 0 a 10.';
comment on column public.fornecedor_exterior.motivo_bloqueio is
  'Motivo do bloqueio, obrigatório quando status é bloqueado.';
comment on column public.fornecedor_exterior.observacao_md is 'Observação livre em Markdown.';
comment on column public.fornecedor_exterior.busca is
  'Texto de busca em português, sem acento, mantido pelo gatilho.';
comment on column public.fornecedor_exterior.cancelado_em is 'Momento do cancelamento do cadastro.';
comment on column public.fornecedor_exterior.cancelado_por is 'Quem cancelou o cadastro.';
comment on column public.fornecedor_exterior.motivo_cancelamento is
  'Motivo do cancelamento, obrigatório quando há cancelado_em.';
comment on column public.fornecedor_exterior.created_at is 'Momento da criação da linha.';
comment on column public.fornecedor_exterior.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.fornecedor_exterior.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.fornecedor_exterior.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

-- 2. Unicidade e domínios.
alter table public.fornecedor_exterior drop constraint if exists uq_fornecedor_exterior_codigo;
alter table public.fornecedor_exterior add constraint uq_fornecedor_exterior_codigo
  unique (tenant_id, codigo);

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_tipo_declarado;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_tipo_declarado
  check (tipo_declarado in ('fabrica', 'trading', 'fabrica_com_trading', 'agente', 'nao_informado'));

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_classe;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_classe
  check (classe in ('fabrica_confirmada', 'fabrica_provavel', 'indefinido',
                    'trading_provavel', 'trading_confirmada', 'agente_de_carga'));

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_status;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_status
  check (status in ('prospecto', 'em_avaliacao', 'aprovado', 'homologado',
                    'em_observacao', 'bloqueado', 'inativo'));

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_origem;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_origem
  check (origem in ('inteligencia_embarques', 'anatel', 'marketplace', 'feira',
                    'indicacao', 'busca_web', 'contato_recebido'));

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_sancao;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_sancao
  check (sancao_resultado in ('nao_triado', 'limpo', 'achado'));

-- 3. Restrições de regra.
alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_grupo;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_grupo
  check (grupo_id is null or grupo_id <> id);

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_bloqueio;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_bloqueio
  check (status <> 'bloqueado' or btrim(coalesce(motivo_bloqueio, '')) <> '');

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_numeros;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_numeros
  check (coalesce(funcionarios >= 0, true)
         and coalesce(area_m2 >= 0, true)
         and coalesce(prazo_producao_dias >= 0, true));

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_cancelamento;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_cancelamento
  check (cancelado_em is null or btrim(coalesce(motivo_cancelamento, '')) <> '');

alter table public.fornecedor_exterior drop constraint if exists ck_fornecedor_exterior_codigo_formato;
alter table public.fornecedor_exterior add constraint ck_fornecedor_exterior_codigo_formato
  check (btrim(codigo) <> '');

-- 4. Índices.
create index if not exists idx_fornecedor_exterior_classe
  on public.fornecedor_exterior (classe);
create index if not exists idx_fornecedor_exterior_status
  on public.fornecedor_exterior (status);
create index if not exists idx_fornecedor_exterior_pais_id_cidade
  on public.fornecedor_exterior (pais_id, cidade);
create index if not exists idx_fornecedor_exterior_busca
  on public.fornecedor_exterior using gin (busca);
create index if not exists idx_fornecedor_exterior_nome_en_trgm
  on public.fornecedor_exterior using gin (nome_en extensions.gin_trgm_ops);
create index if not exists idx_fornecedor_exterior_grupo_id
  on public.fornecedor_exterior (grupo_id) where grupo_id is not null;

-- 5. Gatilhos: empresa, updated_at, busca e trava do espelho.
drop trigger if exists a_fill_tenant_id on public.fornecedor_exterior;
create trigger a_fill_tenant_id
  before insert on public.fornecedor_exterior
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_fornecedor_exterior_updated_at on public.fornecedor_exterior;
create trigger trg_fornecedor_exterior_updated_at
  before update on public.fornecedor_exterior
  for each row execute function public.comex_marcar_atualizacao();

create or replace function public.fornecedor_exterior_atualizar_busca()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $fn$
begin
  new.busca :=
      setweight(to_tsvector('portuguese', extensions.unaccent(coalesce(new.codigo, ''))), 'A')
   || setweight(to_tsvector('portuguese', extensions.unaccent(coalesce(new.nome_en, ''))), 'A')
   || setweight(to_tsvector('portuguese', extensions.unaccent(coalesce(new.nome_local, ''))), 'A')
   || setweight(to_tsvector('portuguese', extensions.unaccent(coalesce(new.nome_curto, ''))), 'A')
   || setweight(to_tsvector('portuguese', extensions.unaccent(
        concat_ws(' ', array_to_string(new.produtos_principais, ' '),
                       array_to_string(new.categorias, ' '),
                       array_to_string(new.certificacoes, ' ')))), 'B')
   || setweight(to_tsvector('portuguese', extensions.unaccent(
        concat_ws(' ', new.cidade, new.provincia, new.codigo_registro))), 'C');
  return new;
end
$fn$;

drop trigger if exists trg_fornecedor_exterior_busca on public.fornecedor_exterior;
create trigger trg_fornecedor_exterior_busca
  before insert or update on public.fornecedor_exterior
  for each row execute function public.fornecedor_exterior_atualizar_busca();

create or replace function public.fornecedor_exterior_proteger_espelho()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $fn$
begin
  if current_user = 'authenticated' then
    if tg_op = 'INSERT' then
      if new.tem_conta_verificada
         or new.sancao_resultado <> 'nao_triado'
         or new.sancao_triado_em is not null then
        raise exception 'tem_conta_verificada e sancao_* são mantidos por função: usuário não grava'
          using errcode = '42501';
      end if;
    elsif new.tem_conta_verificada is distinct from old.tem_conta_verificada
       or new.sancao_resultado is distinct from old.sancao_resultado
       or new.sancao_triado_em is distinct from old.sancao_triado_em then
      raise exception 'tem_conta_verificada e sancao_* são mantidos por função: usuário não altera'
        using errcode = '42501';
    end if;
  end if;
  return new;
end
$fn$;

drop trigger if exists trg_fornecedor_exterior_espelho on public.fornecedor_exterior;
create trigger trg_fornecedor_exterior_espelho
  before insert or update on public.fornecedor_exterior
  for each row execute function public.fornecedor_exterior_proteger_espelho();

revoke all on function public.fornecedor_exterior_atualizar_busca() from public, anon, authenticated;
revoke all on function public.fornecedor_exterior_proteger_espelho() from public, anon, authenticated;

-- 6. RLS e políticas (G07).
alter table public.fornecedor_exterior enable row level security;

drop policy if exists tenant_isolation_fornecedor_exterior on public.fornecedor_exterior;
create policy tenant_isolation_fornecedor_exterior on public.fornecedor_exterior
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_exterior_leitura on public.fornecedor_exterior;
create policy fornecedor_exterior_leitura on public.fornecedor_exterior
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_exterior_insercao on public.fornecedor_exterior;
create policy fornecedor_exterior_insercao on public.fornecedor_exterior
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_exterior_alteracao on public.fornecedor_exterior;
create policy fornecedor_exterior_alteracao on public.fornecedor_exterior
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_exterior_cancelamento on public.fornecedor_exterior;
create policy fornecedor_exterior_cancelamento on public.fornecedor_exterior
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

-- 7. Privilégios.
revoke all on public.fornecedor_exterior from public, anon, authenticated;
grant select, insert, update on public.fornecedor_exterior to authenticated;
grant all on public.fornecedor_exterior to service_role;

-- 8. Prova.
do $prova$
declare
  v_faltando text;
  v_pol      integer;
begin
  select string_agg(item, '; ') into v_faltando
    from (select 'tabela' as item where to_regclass('public.fornecedor_exterior') is null
          union all
          select 'FK em singu_fornecedor_id' where exists (
            select 1 from pg_constraint
             where conrelid = 'public.fornecedor_exterior'::regclass
               and contype = 'f' and conkey @> array[
                 (select attnum from pg_attribute
                   where attrelid = 'public.fornecedor_exterior'::regclass
                     and attname = 'singu_fornecedor_id')])
          union all
          select 'FK em porto_embarque_id (entra na E167)' where exists (
            select 1 from pg_constraint
             where conrelid = 'public.fornecedor_exterior'::regclass
               and contype = 'f' and conkey @> array[
                 (select attnum from pg_attribute
                   where attrelid = 'public.fornecedor_exterior'::regclass
                     and attname = 'porto_embarque_id')])
          union all
          select 'gatilho ' || nome from unnest(array[
            'a_fill_tenant_id', 'trg_fornecedor_exterior_updated_at',
            'trg_fornecedor_exterior_busca', 'trg_fornecedor_exterior_espelho']) as nome
           where not exists (select 1 from pg_trigger
                              where tgrelid = 'public.fornecedor_exterior'::regclass
                                and tgname = nome)
          union all
          select 'RLS' where not (
            select relrowsecurity from pg_class where oid = 'public.fornecedor_exterior'::regclass)
          union all
          select 'indice ' || nome from unnest(array[
            'idx_fornecedor_exterior_classe', 'idx_fornecedor_exterior_status',
            'idx_fornecedor_exterior_pais_id_cidade', 'idx_fornecedor_exterior_busca',
            'idx_fornecedor_exterior_nome_en_trgm', 'idx_fornecedor_exterior_grupo_id']) as nome
           where not exists (select 1 from pg_indexes
                              where schemaname = 'public' and tablename = 'fornecedor_exterior'
                                and indexname = nome)
          union all
          select 'indice GIN ' || nome from unnest(array[
            'idx_fornecedor_exterior_busca', 'idx_fornecedor_exterior_nome_en_trgm']) as nome
           where not exists (select 1 from pg_indexes
                              where schemaname = 'public' and tablename = 'fornecedor_exterior'
                                and indexname = nome and indexdef like '%USING gin%')
          union all
          select 'restringe ' || nome from unnest(array[
            'uq_fornecedor_exterior_codigo', 'ck_fornecedor_exterior_tipo_declarado',
            'ck_fornecedor_exterior_classe', 'ck_fornecedor_exterior_status',
            'ck_fornecedor_exterior_origem', 'ck_fornecedor_exterior_sancao',
            'ck_fornecedor_exterior_grupo', 'ck_fornecedor_exterior_bloqueio',
            'ck_fornecedor_exterior_numeros', 'ck_fornecedor_exterior_cancelamento',
            'ck_fornecedor_exterior_codigo_formato']) as nome
           where not exists (select 1 from pg_constraint
                              where conrelid = 'public.fornecedor_exterior'::regclass
                                and conname = nome)
         ) as faltas;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'fornecedor_exterior';
  if v_pol <> 5 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas: ' || v_pol || ' (esperado 5)';
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'fornecedor_exterior'
     and permissive = 'RESTRICTIVE';
  if v_pol <> 1 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'restritiva: ' || v_pol || ' (esperado 1)';
  end if;

  if exists (select 1 from pg_proc p, aclexplode(p.proacl) a
              where p.oid = 'public.fornecedor_exterior_atualizar_busca()'::regprocedure
                and a.grantee = 0) then
    v_faltando := coalesce(v_faltando || '; ', '') || 'funcao de gatilho exposta a public';
  end if;

  if has_table_privilege('anon', 'public.fornecedor_exterior', 'select')
     or not has_table_privilege('authenticated', 'public.fornecedor_exterior', 'select')
     or not has_table_privilege('authenticated', 'public.fornecedor_exterior', 'insert')
     or has_table_privilege('authenticated', 'public.fornecedor_exterior', 'delete')
     or not has_table_privilege('service_role', 'public.fornecedor_exterior', 'select') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'privilegios';
  end if;

  if v_faltando is not null then
    raise exception 'E071 incompleta: %', v_faltando;
  end if;
end
$prova$;

commit;