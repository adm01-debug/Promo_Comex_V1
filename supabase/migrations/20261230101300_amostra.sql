-- --------------------------------------------------------------------------
-- E085 - amostra.
-- G07 Fornecedores: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Amostra do fornecedor, do pedido a avaliacao. guardada_em diz onde a amostra de
-- ouro esta fisicamente; lacrada_e_assinada marca a contraprova assinada pelas
-- duas partes. processo_id entra na E112 (fks_tardias).
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tipo_amostra') then
    create domain public.tipo_amostra as text;
  end if;
end
$dom$;
alter domain public.tipo_amostra drop constraint if exists ck_tipo_amostra_valor;
alter domain public.tipo_amostra add constraint ck_tipo_amostra_valor
  check (value in ('inicial', 'contraprova', 'pre_producao', 'amostra_de_ouro', 'producao', 'personalizada'));
do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_amostra') then
    create domain public.status_amostra as text;
  end if;
end
$dom$;
alter domain public.status_amostra drop constraint if exists ck_status_amostra_valor;
alter domain public.status_amostra add constraint ck_status_amostra_valor
  check (value in ('solicitada', 'paga', 'em_producao', 'enviada', 'em_transito', 'retida_alfandega', 'recebida', 'avaliada', 'cancelada'));
do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'resultado_avaliacao') then
    create domain public.resultado_avaliacao as text;
  end if;
end
$dom$;
alter domain public.resultado_avaliacao drop constraint if exists ck_resultado_avaliacao_valor;
alter domain public.resultado_avaliacao add constraint ck_resultado_avaliacao_valor
  check (value in ('aprovada', 'aprovada_com_ressalva', 'reprovada', 'pendente'));

create table if not exists public.amostra (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  codigo              text          not null,
  fornecedor_id       uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  produto_id          uuid          references public.produto (id) on delete set null,
  rfq_id              uuid          references public.rfq (id) on delete set null,
  cotacao_id          uuid          references public.cotacao_fornecedor (id) on delete set null,
  processo_id         uuid,
  tipo                public.tipo_amostra not null,
  quantidade          integer       not null default 1,
  custo               numeric(12,2),
  custo_frete         numeric(12,2),
  moeda_id            uuid          references public.moeda (id) on delete restrict,
  reembolsavel        boolean,
  courier_parceiro_id uuid          references public.parceiro (id) on delete set null,
  codigo_rastreio     text,
  valor_declarado_usd numeric(12,2),
  tributos_pagos_brl  numeric(12,2),
  solicitada_em       date          not null,
  enviada_em          date,
  recebida_em         date,
  status              public.status_amostra not null default 'solicitada',
  resultado           public.resultado_avaliacao not null default 'pendente',
  avaliacao           jsonb         not null default '{}',
  avaliacao_md        text,
  avaliada_por        uuid,
  avaliada_em         timestamptz,
  guardada_em         text,
  lacrada_e_assinada  boolean       not null default false,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_amostra primary key (id)
);

comment on table public.amostra is
  'Amostra do fornecedor, do pedido a avaliacao (E085). avaliacao traz criterio ->'
  ' nota e observacao; guardada_em diz onde a amostra de ouro esta fisicamente.';

alter table public.amostra drop constraint if exists uq_amostra_codigo;
alter table public.amostra add constraint uq_amostra_codigo unique (tenant_id, codigo);

alter table public.amostra drop constraint if exists ck_amostra_valores;
alter table public.amostra add constraint ck_amostra_valores
  check (quantidade > 0
     and (custo is null or custo >= 0)
     and (custo_frete is null or custo_frete >= 0)
     and (valor_declarado_usd is null or valor_declarado_usd >= 0)
     and (tributos_pagos_brl is null or tributos_pagos_brl >= 0));

alter table public.amostra drop constraint if exists ck_amostra_avaliacao;
alter table public.amostra add constraint ck_amostra_avaliacao
  check (jsonb_typeof(avaliacao) = 'object'
     and (resultado = 'pendente' or (avaliada_por is not null and avaliada_em is not null)));

alter table public.amostra drop constraint if exists ck_amostra_datas;
alter table public.amostra add constraint ck_amostra_datas
  check ((enviada_em is null or enviada_em >= solicitada_em)
     and (recebida_em is null or enviada_em is null or recebida_em >= enviada_em));

create index if not exists idx_amostra_fornecedor on public.amostra (fornecedor_id);
create index if not exists idx_amostra_status on public.amostra (status);
create index if not exists idx_amostra_tenant_id on public.amostra (tenant_id);
drop trigger if exists trg_amostra_updated_at on public.amostra;
create trigger trg_amostra_updated_at
  before update on public.amostra
  for each row execute function public.comex_marcar_atualizacao();

alter table public.amostra enable row level security;

drop policy if exists tenant_isolation_amostra on public.amostra;
create policy tenant_isolation_amostra on public.amostra
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists amostra_leitura on public.amostra;
create policy amostra_leitura on public.amostra
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists amostra_insercao on public.amostra;
create policy amostra_insercao on public.amostra
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists amostra_alteracao on public.amostra;
create policy amostra_alteracao on public.amostra
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists amostra_cancelamento on public.amostra;
create policy amostra_cancelamento on public.amostra
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.amostra from public, anon, authenticated;
grant select, insert, update on public.amostra to authenticated;
grant all on public.amostra to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('amostra', 5)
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
    raise exception 'E085: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
