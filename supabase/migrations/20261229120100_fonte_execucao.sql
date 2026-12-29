-- E092 — cada rodada de sincronização ou importação de uma fonte (grupo G12).
--
-- Divergências registradas no PROGRESSO.md:
--   D-32  Sem colunas de cancelamento: cancelar é gravar `situacao = 'cancelada'`
--         com `concluida_em`, como manda a regra comum 4 da F06.
--   D-33  A chave `integracao_chamada_log.execucao_id` → `fonte_execucao` fica
--         para a E167, como a spec da E092 pede.

begin;

create table if not exists public.fonte_execucao (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  fonte_id            uuid          not null references public.fonte_dados (id) on delete restrict,
  gatilho             text          not null,
  parametros          jsonb         not null default '{}'::jsonb,
  iniciada_em         timestamptz   not null default now(),
  concluida_em        timestamptz,
  situacao            text          not null default 'em_andamento',
  itens_lidos         integer       not null default 0,
  itens_novos         integer       not null default 0,
  itens_atualizados   integer       not null default 0,
  itens_duplicados    integer       not null default 0,
  itens_com_erro      integer       not null default 0,
  creditos_consumidos numeric(14,2),
  custo_usd           numeric(12,4),
  erro_resumo         text,
  solicitada_por      uuid,
  correlacao_id       uuid          not null default gen_random_uuid(),
  created_at          timestamptz   not null default now(),
  updated_at          timestamptz   not null default now(),
  created_by          uuid          default auth.uid(),
  updated_by          uuid,
  constraint pk_fonte_execucao primary key (id)
);

comment on table public.fonte_execucao is
  'Cada rodada de sincronização ou importação de uma fonte.';
comment on column public.fonte_execucao.tenant_id is
  'Empresa dona da execução. Rotina e webhook informam a empresa de empresa_padrao_rotinas.';
comment on column public.fonte_execucao.fonte_id is 'Fonte executada.';
comment on column public.fonte_execucao.gatilho is
  'O que disparou: cron, manual, webhook, arquivo ou evento.';
comment on column public.fonte_execucao.parametros is 'Parâmetros da rodada, sem segredo.';
comment on column public.fonte_execucao.iniciada_em is 'Início da rodada.';
comment on column public.fonte_execucao.concluida_em is
  'Fim da rodada. Obrigatório nas situações que encerram a execução.';
comment on column public.fonte_execucao.situacao is
  'Situação, do domínio status_execucao. Cancelar é gravar cancelada com concluida_em.';
comment on column public.fonte_execucao.itens_lidos is 'Itens lidos da fonte.';
comment on column public.fonte_execucao.itens_novos is 'Itens novos gravados.';
comment on column public.fonte_execucao.itens_atualizados is 'Itens existentes atualizados.';
comment on column public.fonte_execucao.itens_duplicados is 'Itens descartados por já existirem.';
comment on column public.fonte_execucao.itens_com_erro is 'Itens recusados por erro.';
comment on column public.fonte_execucao.creditos_consumidos is 'Créditos consumidos na fonte.';
comment on column public.fonte_execucao.custo_usd is 'Custo em dólar da rodada.';
comment on column public.fonte_execucao.erro_resumo is
  'Mensagem curta do erro. Nunca leva segredo, cabeçalho de autenticação nem corpo de resposta.';
comment on column public.fonte_execucao.solicitada_por is
  'Quem pediu a rodada, quando houve usuário. Rotina e webhook deixam nulo.';
comment on column public.fonte_execucao.correlacao_id is
  'O mesmo identificador gravado em integracao_chamada_log.correlacao_id para as chamadas desta execução.';

alter table public.fonte_execucao drop constraint if exists ck_fonte_execucao_gatilho;
alter table public.fonte_execucao
  add constraint ck_fonte_execucao_gatilho
  check (gatilho in ('cron', 'manual', 'webhook', 'arquivo', 'evento'));

alter table public.fonte_execucao drop constraint if exists ck_fonte_execucao_situacao;
alter table public.fonte_execucao
  add constraint ck_fonte_execucao_situacao
  check (situacao in ('agendada', 'em_andamento', 'concluida', 'concluida_com_avisos',
                      'falhou', 'cancelada'));

alter table public.fonte_execucao drop constraint if exists ck_fonte_execucao_contadores;
alter table public.fonte_execucao
  add constraint ck_fonte_execucao_contadores
  check (itens_lidos >= 0 and itens_novos >= 0 and itens_atualizados >= 0
     and itens_duplicados >= 0 and itens_com_erro >= 0
     and (creditos_consumidos is null or creditos_consumidos >= 0)
     and (custo_usd is null or custo_usd >= 0));

alter table public.fonte_execucao drop constraint if exists ck_fonte_execucao_fim;
alter table public.fonte_execucao
  add constraint ck_fonte_execucao_fim
  check ((situacao not in ('concluida', 'concluida_com_avisos', 'falhou', 'cancelada')
          or concluida_em is not null)
     and (concluida_em is null or concluida_em >= iniciada_em));

alter table public.fonte_execucao drop constraint if exists ck_fonte_execucao_erro;
alter table public.fonte_execucao
  add constraint ck_fonte_execucao_erro
  check (situacao <> 'falhou' or btrim(coalesce(erro_resumo, '')) <> '');

create index if not exists idx_fonte_execucao_fonte_id_iniciada_em
  on public.fonte_execucao (fonte_id, iniciada_em desc);
create index if not exists idx_fonte_execucao_correlacao_id
  on public.fonte_execucao (correlacao_id);
create index if not exists idx_fonte_execucao_tenant_id
  on public.fonte_execucao (tenant_id);

-- Espelha a execução mais recente na fonte, para a tela não varrer o histórico.
create or replace function public.fonte_execucao_espelhar_na_fonte()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  update public.fonte_dados
     set ultima_execucao_em = new.iniciada_em,
         ultima_situacao = new.situacao
   where id = new.fonte_id
     and (ultima_execucao_em is null or ultima_execucao_em <= new.iniciada_em);

  return null;
end;
$$;

comment on function public.fonte_execucao_espelhar_na_fonte() is
  'Gravada por gatilho: leva a execução mais recente para fonte_dados.ultima_execucao_em e ultima_situacao.';

revoke all on function public.fonte_execucao_espelhar_na_fonte() from public, anon, authenticated;

drop trigger if exists trg_fonte_execucao_espelhar on public.fonte_execucao;
create trigger trg_fonte_execucao_espelhar
  after insert or update of situacao on public.fonte_execucao
  for each row execute function public.fonte_execucao_espelhar_na_fonte();

drop trigger if exists a_fill_tenant_id on public.fonte_execucao;
create trigger a_fill_tenant_id
  before insert on public.fonte_execucao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_fonte_execucao_updated_at on public.fonte_execucao;
create trigger trg_fonte_execucao_updated_at
  before update on public.fonte_execucao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fonte_execucao enable row level security;

drop policy if exists tenant_isolation_fonte_execucao on public.fonte_execucao;
create policy tenant_isolation_fonte_execucao on public.fonte_execucao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fonte_execucao_leitura on public.fonte_execucao;
create policy fonte_execucao_leitura on public.fonte_execucao
  for select to authenticated
  using ((select comex_papel_em(array['coordinator', 'admin']::app_role[])));

drop policy if exists fonte_execucao_insercao on public.fonte_execucao;
create policy fonte_execucao_insercao on public.fonte_execucao
  for insert to authenticated
  with check ((select comex_papel_em(array['admin']::app_role[])));

drop policy if exists fonte_execucao_alteracao on public.fonte_execucao;
create policy fonte_execucao_alteracao on public.fonte_execucao
  for update to authenticated
  using ((select comex_papel_em(array['admin']::app_role[])))
  with check ((select comex_papel_em(array['admin']::app_role[])));

revoke all on public.fonte_execucao from public, anon, authenticated;
grant select, insert, update on public.fonte_execucao to authenticated;
grant all on public.fonte_execucao to service_role;

do $prova$
declare
  v_faltando text;
  v_pol      integer;
begin
  select string_agg(item, '; ') into v_faltando
    from (select 'tabela' as item where to_regclass('public.fonte_execucao') is null
          union all
          select 'restringe ' || nome from unnest(array[
            'ck_fonte_execucao_gatilho', 'ck_fonte_execucao_situacao',
            'ck_fonte_execucao_contadores', 'ck_fonte_execucao_fim',
            'ck_fonte_execucao_erro']) as nome
           where not exists (select 1 from pg_constraint
                              where conrelid = 'public.fonte_execucao'::regclass
                                and conname = nome)
          union all
          select 'indice ' || nome from unnest(array[
            'idx_fonte_execucao_fonte_id_iniciada_em',
            'idx_fonte_execucao_correlacao_id']) as nome
           where not exists (select 1 from pg_indexes
                              where schemaname = 'public' and tablename = 'fonte_execucao'
                                and indexname = nome)
          union all
          select 'chave estrangeira para fonte_dados' where not exists (
            select 1 from pg_constraint
             where conrelid = 'public.fonte_execucao'::regclass and contype = 'f'
               and confrelid = 'public.fonte_dados'::regclass)
          union all
          select 'gatilho ' || nome from unnest(array[
            'a_fill_tenant_id', 'trg_fonte_execucao_espelhar',
            'trg_fonte_execucao_updated_at']) as nome
           where not exists (select 1 from pg_trigger
                              where tgrelid = 'public.fonte_execucao'::regclass
                                and tgname = nome)
          union all
          select 'coluna de cancelamento' where exists (
            select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'fonte_execucao'
               and column_name = 'cancelado_em')
          union all
          select 'RLS' where not (
            select relrowsecurity from pg_class where oid = 'public.fonte_execucao'::regclass)
          union all
          select 'funcao com security definer' where not exists (
            select 1 from pg_proc
             where proname = 'fonte_execucao_espelhar_na_fonte' and prosecdef)
         ) as faltas;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'fonte_execucao';

  if v_pol <> 4 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas: ' || v_pol || ' (esperado 4)';
  end if;

  if v_faltando is not null then
    raise exception 'E092 incompleta: %', v_faltando;
  end if;
end
$prova$;

commit;