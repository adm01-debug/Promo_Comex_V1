-- --------------------------------------------------------------------------
-- E086 - inspecao.
-- G09 Compra: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Inspecao na fabrica ou laboratorio, com AQL. libera_embarque e a decisao final
-- de quem aprovou, com data e pessoa. reinspecao_de_id amarra a reinspacao a
-- inspecao reprovada. processo_id e pedido_id entram na E112 (fks_tardias).
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tipo_inspecao') then
    create domain public.tipo_inspecao as text;
  end if;
end
$dom$;
alter domain public.tipo_inspecao drop constraint if exists ck_tipo_inspecao_valor;
alter domain public.tipo_inspecao add constraint ck_tipo_inspecao_valor
  check (value in ('auditoria_fabrica', 'inicial_de_producao', 'durante_producao', 'pre_embarque', 'supervisao_carregamento', 'teste_laboratorio'));
do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_inspecao') then
    create domain public.status_inspecao as text;
  end if;
end
$dom$;
alter domain public.status_inspecao drop constraint if exists ck_status_inspecao_valor;
alter domain public.status_inspecao add constraint ck_status_inspecao_valor
  check (value in ('a_agendar', 'agendada', 'realizada', 'relatorio_recebido', 'aprovada', 'aprovada_condicional', 'reprovada', 'cancelada'));

create table if not exists public.inspecao (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  codigo              text          not null,
  processo_id         uuid,
  pedido_id           uuid,
  fornecedor_id       uuid          not null references public.fornecedor_exterior (id) on delete restrict,
  tipo                public.tipo_inspecao not null,
  parceiro_id         uuid          references public.parceiro (id) on delete set null,
  data_agendada       date,
  data_realizada      date,
  local               text,
  aql_nivel_inspecao  text          default 'II',
  aql_critico         numeric(4,2)  default 0,
  aql_maior           numeric(4,2)  default 2.5,
  aql_menor           numeric(4,2)  default 4.0,
  tamanho_lote        integer,
  tamanho_amostra     integer,
  aceite_maior        integer,
  aceite_menor        integer,
  defeitos_criticos   integer,
  defeitos_maiores    integer,
  defeitos_menores    integer,
  pct_produzido       numeric(5,2),
  pct_embalado        numeric(5,2),
  status              public.status_inspecao not null default 'a_agendar',
  custo               numeric(12,2),
  moeda_id            uuid          references public.moeda (id) on delete restrict,
  relatorio_anexo_id  uuid,
  parecer_md          text,
  acao_corretiva_md   text,
  reinspecao_de_id    uuid          references public.inspecao (id) on delete set null,
  libera_embarque     boolean,
  decidido_por        uuid,
  decidido_em         timestamptz,
  excecao_agendamento_md text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_inspecao primary key (id)
);

comment on table public.inspecao is
  'Inspecao de fabrica ou laboratorio com AQL (E086). libera_embarque e a decisao'
  ' final, com quem decidiu e quando; excecao_agendamento_md explica agendar com'
  ' menos de 80% embalado.';

alter table public.inspecao drop constraint if exists uq_inspecao_codigo;
alter table public.inspecao add constraint uq_inspecao_codigo unique (tenant_id, codigo);

alter table public.inspecao drop constraint if exists ck_inspecao_aql;
alter table public.inspecao add constraint ck_inspecao_aql
  check ((aql_critico is null or aql_critico between 0 and 100)
     and (aql_maior is null or aql_maior between 0 and 100)
     and (aql_menor is null or aql_menor between 0 and 100)
     and (tamanho_lote is null or tamanho_lote > 0)
     and (tamanho_amostra is null or tamanho_amostra > 0)
     and (aceite_maior is null or aceite_maior >= 0)
     and (aceite_menor is null or aceite_menor >= 0));

alter table public.inspecao drop constraint if exists ck_inspecao_defeitos;
alter table public.inspecao add constraint ck_inspecao_defeitos
  check ((defeitos_criticos is null or defeitos_criticos >= 0)
     and (defeitos_maiores is null or defeitos_maiores >= 0)
     and (defeitos_menores is null or defeitos_menores >= 0)
     and (pct_produzido is null or pct_produzido between 0 and 100)
     and (pct_embalado is null or pct_embalado between 0 and 100)
     and (custo is null or custo >= 0));

alter table public.inspecao drop constraint if exists ck_inspecao_decisao;
alter table public.inspecao add constraint ck_inspecao_decisao
  check (libera_embarque is null or (decidido_por is not null and decidido_em is not null));

alter table public.inspecao drop constraint if exists ck_inspecao_reinspecao;
alter table public.inspecao add constraint ck_inspecao_reinspecao
  check (reinspecao_de_id is null or reinspecao_de_id <> id);

create index if not exists idx_inspecao_fornecedor on public.inspecao (fornecedor_id);
create index if not exists idx_inspecao_status on public.inspecao (status);
create index if not exists idx_inspecao_data on public.inspecao (data_agendada)
  where data_agendada is not null;
create index if not exists idx_inspecao_tenant_id on public.inspecao (tenant_id);
drop trigger if exists trg_inspecao_updated_at on public.inspecao;
create trigger trg_inspecao_updated_at
  before update on public.inspecao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.inspecao enable row level security;

drop policy if exists tenant_isolation_inspecao on public.inspecao;
create policy tenant_isolation_inspecao on public.inspecao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists inspecao_leitura on public.inspecao;
create policy inspecao_leitura on public.inspecao
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists inspecao_insercao on public.inspecao;
create policy inspecao_insercao on public.inspecao
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists inspecao_alteracao on public.inspecao;
create policy inspecao_alteracao on public.inspecao
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists inspecao_cancelamento on public.inspecao;
create policy inspecao_cancelamento on public.inspecao
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.inspecao from public, anon, authenticated;
grant select, insert, update on public.inspecao to authenticated;
grant all on public.inspecao to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('inspecao', 5)
    ) v(nome, politicas) loop
    t := r.nome;

    if to_regclass('public.' || t) is null then
      v_falhas := v_falhas || array['tabela ' || t || ' ausente'];
      continue;
    end if;

    select count(*) into v_n from information_schema.columns
     where table_schema = 'public' and table_name = t
       and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                           'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
    if v_n <> 7 then
      v_falhas := v_falhas || array[t || ': colunas padrao ' || v_n || ', esperado 7'];
    end if;

    if not exists (select 1 from pg_trigger
                    where tgname = 'trg_' || t || '_updated_at' and not tgisinternal) then
      v_falhas := v_falhas || array[t || ': gatilho de atualizacao ausente'];
    end if;

    select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = t;
    if v_pol <> r.politicas then
      v_falhas := v_falhas || array[t || ': politicas ' || v_pol || ', esperado ' || r.politicas];
    end if;

    if not (select relrowsecurity from pg_class where oid = ('public.' || t)::regclass) then
      v_falhas := v_falhas || array[t || ': RLS desligada'];
    end if;

    if has_table_privilege('anon', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': anon le'];
    end if;

    if not has_table_privilege('authenticated', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': authenticated nao le'];
    end if;
  end loop;

  if cardinality(v_falhas) > 0 then
    raise exception 'E086: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
