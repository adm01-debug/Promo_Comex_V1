-- E091 — catálogo de fontes externas (grupo G12).
--
-- Divergências registradas no PROGRESSO.md:
--   D-30  A tabela é [PADRAO SEM TENANT]: não tem `tenant_id` nem o gatilho
--         `a_fill_tenant_id`. O alcance é global do grupo de empresas.
--   D-31  `ultima_execucao_em` e `ultima_situacao` são mantidas pelo gatilho da
--         E092; a E091 as cria vazias e nenhum usuário as digita.

begin;

-- 1. Domínios do contrato (dados_04_inteligencia.md, linhas 9 a 16).
do $dominio$
begin
  if not exists (select 1 from pg_type where typname = 'tipo_fonte') then
    create type public.tipo_fonte as enum (
      'api', 'arquivo', 'manual', 'dados_abertos', 'conector_mcp', 'raspagem_terceiro'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'categoria_fonte') then
    create type public.categoria_fonte as enum (
      'embarques', 'cadastro_empresa', 'cambio', 'tributos', 'estatistica',
      'conformidade', 'rastreio', 'marketplace', 'frete', 'calendario', 'ia', 'logistica'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'status_execucao') then
    create type public.status_execucao as enum (
      'agendada', 'em_andamento', 'concluida', 'concluida_com_avisos', 'falhou', 'cancelada'
    );
  end if;
end
$dominio$;

comment on type public.tipo_fonte is
  'Como a fonte entrega o dado: api, arquivo, manual, dados_abertos, conector_mcp ou raspagem_terceiro.';
comment on type public.categoria_fonte is
  'Assunto que a fonte cobre: embarques, cadastro de empresa, câmbio, tributos, estatística, conformidade, rastreio, marketplace, frete, calendário, ia ou logística.';
comment on type public.status_execucao is
  'Situação de uma rodada de fonte: agendada, em_andamento, concluida, concluida_com_avisos, falhou ou cancelada.';

-- 2. Tabela.
create table if not exists public.fonte_dados (
  id                     uuid        not null default gen_random_uuid(),
  codigo                 text        not null,
  prioridade             smallint    not null default 100,
  nome                   text        not null,
  categoria              text        not null,
  tipo                   text        not null,
  paga                   boolean     not null default false,
  url_base               text,
  url_documentacao       text,
  variavel_segredo       text,
  configuracao           jsonb       not null default '{}'::jsonb,
  frequencia_cron        text,
  limite_requisicoes     text,
  custo_por_consulta_usd numeric(12,6),
  orcamento_mensal_usd   numeric(12,2),
  cobertura_md           text,
  termos_uso_md          text,
  ativa                  boolean     not null default false,
  ultima_execucao_em     timestamptz,
  ultima_situacao        text,
  cancelado_em           timestamptz,
  cancelado_por          uuid,
  motivo_cancelamento    text,
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now(),
  created_by             uuid        default auth.uid(),
  updated_by             uuid,
  constraint pk_fonte_dados primary key (id)
);

comment on table public.fonte_dados is
  'Catálogo de todas as fontes externas, pagas e gratuitas. Segredos nunca ficam aqui: só o nome da variável de ambiente.';
comment on column public.fonte_dados.codigo is
  'Identificador usado em integracao_chamada_log.destino e nos nomes das funções de borda: logcomex, wmb52, bcb_ptax, anatel.';
comment on column public.fonte_dados.prioridade is
  'Menor vence quando duas fontes trazem o mesmo marco de rastreio. Padrão 100.';
comment on column public.fonte_dados.nome is 'Nome legível da fonte.';
comment on column public.fonte_dados.categoria is 'Assunto coberto, do domínio categoria_fonte.';
comment on column public.fonte_dados.tipo is 'Forma de entrega, do domínio tipo_fonte.';
comment on column public.fonte_dados.paga is 'Verdadeiro quando a consulta custa dinheiro.';
comment on column public.fonte_dados.url_base is 'Endereço base da fonte, sem credencial na URL.';
comment on column public.fonte_dados.url_documentacao is 'Endereço da documentação da fonte.';
comment on column public.fonte_dados.variavel_segredo is
  'Só o NOME da variável de ambiente com a credencial, como WONDEV_API_KEY. Valor de chave nunca entra aqui.';
comment on column public.fonte_dados.configuracao is 'Parâmetros não sensíveis da coleta.';
comment on column public.fonte_dados.frequencia_cron is 'Expressão cron, quando a fonte sincroniza sozinha.';
comment on column public.fonte_dados.limite_requisicoes is 'Limite de requisições contratado, em texto livre.';
comment on column public.fonte_dados.custo_por_consulta_usd is 'Custo de cada consulta, em dólar.';
comment on column public.fonte_dados.orcamento_mensal_usd is
  'Teto de gasto mensal; ao atingir, a fonte para. Obrigatório para ligar fonte paga.';
comment on column public.fonte_dados.cobertura_md is 'Países, período, modais cobertos e lacunas, em Markdown.';
comment on column public.fonte_dados.termos_uso_md is 'Resumo dos termos de uso da fonte, em Markdown.';
comment on column public.fonte_dados.ativa is
  'Fonte desligada por padrão (D-11). Fonte paga só liga com orçamento mensal informado.';
comment on column public.fonte_dados.ultima_execucao_em is
  'Mantida pelo gatilho da E092. Ninguém digita esta coluna.';
comment on column public.fonte_dados.ultima_situacao is
  'Mantida pelo gatilho da E092, do domínio status_execucao. Ninguém digita esta coluna.';
comment on column public.fonte_dados.cancelado_em is 'Momento do cancelamento do cadastro da fonte.';
comment on column public.fonte_dados.cancelado_por is 'Quem cancelou o cadastro da fonte.';
comment on column public.fonte_dados.motivo_cancelamento is 'Motivo do cancelamento, obrigatório quando há cancelado_em.';

-- 3. Restrições de unicidade e de domínio.
alter table public.fonte_dados drop constraint if exists uq_fonte_dados_codigo;
alter table public.fonte_dados
  add constraint uq_fonte_dados_codigo unique (codigo);

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_categoria;
alter table public.fonte_dados
  add constraint ck_fonte_dados_categoria
  check (categoria in ('embarques', 'cadastro_empresa', 'cambio', 'tributos', 'estatistica',
                       'conformidade', 'rastreio', 'marketplace', 'frete', 'calendario',
                       'ia', 'logistica'));

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_tipo;
alter table public.fonte_dados
  add constraint ck_fonte_dados_tipo
  check (tipo in ('api', 'arquivo', 'manual', 'dados_abertos', 'conector_mcp', 'raspagem_terceiro'));

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_ultima_situacao;
alter table public.fonte_dados
  add constraint ck_fonte_dados_ultima_situacao
  check (ultima_situacao is null
         or ultima_situacao in ('agendada', 'em_andamento', 'concluida',
                                'concluida_com_avisos', 'falhou', 'cancelada'));

-- 4. Restrições de regra.
alter table public.fonte_dados drop constraint if exists ck_fonte_dados_codigo;
alter table public.fonte_dados
  add constraint ck_fonte_dados_codigo
  check (codigo ~ '^[a-z0-9_]+$');

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_variavel_segredo;
alter table public.fonte_dados
  add constraint ck_fonte_dados_variavel_segredo
  check (variavel_segredo is null or variavel_segredo ~ '^[A-Z][A-Z0-9_]*$');

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_teto;
alter table public.fonte_dados
  add constraint ck_fonte_dados_teto
  check (not (paga and ativa) or orcamento_mensal_usd is not null);

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_numeros;
alter table public.fonte_dados
  add constraint ck_fonte_dados_numeros
  check ((custo_por_consulta_usd is null or custo_por_consulta_usd >= 0)
     and (orcamento_mensal_usd is null or orcamento_mensal_usd >= 0));

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_configuracao;
alter table public.fonte_dados
  add constraint ck_fonte_dados_configuracao
  check (jsonb_typeof(configuracao) = 'object');

alter table public.fonte_dados drop constraint if exists ck_fonte_dados_cancelamento;
alter table public.fonte_dados
  add constraint ck_fonte_dados_cancelamento
  check (cancelado_em is null
         or btrim(coalesce(motivo_cancelamento, '')) <> '');

-- 5. Índices.
create index if not exists idx_fonte_dados_categoria
  on public.fonte_dados (categoria, tipo);
create index if not exists idx_fonte_dados_ativa
  on public.fonte_dados (ativa) where ativa;

-- 6. Gatilho de atualização. Sem a_fill_tenant_id: a tabela não tem tenant_id.
drop trigger if exists trg_fonte_dados_updated_at on public.fonte_dados;
create trigger trg_fonte_dados_updated_at
  before update on public.fonte_dados
  for each row execute function public.comex_marcar_atualizacao();

-- 7. RLS e políticas (G12: leem coordenador e administrador; escreve só o administrador).
alter table public.fonte_dados enable row level security;

drop policy if exists fonte_dados_leitura on public.fonte_dados;
create policy fonte_dados_leitura on public.fonte_dados
  for select to authenticated
  using ((select comex_papel_em(array['coordinator', 'admin']::app_role[])));

drop policy if exists fonte_dados_insercao on public.fonte_dados;
create policy fonte_dados_insercao on public.fonte_dados
  for insert to authenticated
  with check ((select comex_papel_em(array['admin']::app_role[])) and cancelado_em is null);

drop policy if exists fonte_dados_alteracao on public.fonte_dados;
create policy fonte_dados_alteracao on public.fonte_dados
  for update to authenticated
  using ((select comex_papel_em(array['admin']::app_role[])) and cancelado_em is null)
  with check ((select comex_papel_em(array['admin']::app_role[])) and cancelado_em is null);

drop policy if exists fonte_dados_cancelamento on public.fonte_dados;
create policy fonte_dados_cancelamento on public.fonte_dados
  for update to authenticated
  using ((select comex_papel_em(array['admin']::app_role[])))
  with check ((select comex_papel_em(array['admin']::app_role[])));

-- 8. Privilégios.
revoke all on public.fonte_dados from public, anon, authenticated;
grant select, insert, update on public.fonte_dados to authenticated;
grant all on public.fonte_dados to service_role;

-- 9. Prova.
do $prova$
declare
  v_faltando text;
  v_pol      integer;
begin
  select string_agg(item, '; ') into v_faltando
    from (select 'tabela' as item where to_regclass('public.fonte_dados') is null
          union all
          select 'coluna tenant_id' where exists (
            select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'fonte_dados'
               and column_name = 'tenant_id')
          union all
          select 'gatilho a_fill_tenant_id' where exists (
            select 1 from pg_trigger
             where tgrelid = 'public.fonte_dados'::regclass and tgname = 'a_fill_tenant_id')
          union all
          select 'gatilho trg_fonte_dados_updated_at' where not exists (
            select 1 from pg_trigger
             where tgrelid = 'public.fonte_dados'::regclass and tgname = 'trg_fonte_dados_updated_at')
          union all
          select 'RLS' where not (
            select relrowsecurity from pg_class where oid = 'public.fonte_dados'::regclass)
          union all
          select 'restringe ' || nome from unnest(array[
            'uq_fonte_dados_codigo', 'ck_fonte_dados_categoria', 'ck_fonte_dados_tipo',
            'ck_fonte_dados_ultima_situacao', 'ck_fonte_dados_codigo',
            'ck_fonte_dados_variavel_segredo', 'ck_fonte_dados_teto',
            'ck_fonte_dados_numeros', 'ck_fonte_dados_configuracao',
            'ck_fonte_dados_cancelamento']) as nome
           where not exists (select 1 from pg_constraint
                              where conrelid = 'public.fonte_dados'::regclass
                                and conname = nome)
          union all
          select 'dominio ' || nome from unnest(array[
            'tipo_fonte', 'categoria_fonte', 'status_execucao']) as nome
           where not exists (select 1 from pg_type where typname = nome)
         ) as faltas;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'fonte_dados';

  if v_pol <> 4 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas: ' || v_pol || ' (esperado 4)';
  end if;

  if exists (select 1 from pg_policies
              where schemaname = 'public' and tablename = 'fonte_dados' and permissive = 'RESTRICTIVE') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politica restritiva inesperada';
  end if;

  if has_table_privilege('anon', 'public.fonte_dados', 'select')
     or not has_table_privilege('authenticated', 'public.fonte_dados', 'select')
     or not has_table_privilege('authenticated', 'public.fonte_dados', 'insert')
     or has_table_privilege('authenticated', 'public.fonte_dados', 'delete')
     or not has_table_privilege('service_role', 'public.fonte_dados', 'select') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'privilegios';
  end if;

  if v_faltando is not null then
    raise exception 'E091 incompleta: %', v_faltando;
  end if;
end
$prova$;

commit;