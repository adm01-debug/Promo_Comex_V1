-- --------------------------------------------------------------------------
-- E067 - trading_contrato.
-- G05 Condicoes comerciais: comprador, coordenador, financeiro, diretor e administrador leem; coordenador, financeiro e administrador escrevem.
-- Contrato com a trading: modalidade, UF de desembaraco, beneficio fiscal que
-- ela usa e o que cobra. pct_sinal_encomenda dispara ADIANTAMENTO_NA_ENCOMENDA.
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.trading_contrato (
  id                      uuid          not null default gen_random_uuid(),
  tenant_id               uuid          not null references public.tenants (id) on delete restrict,
  parceiro_id             uuid          not null references public.parceiro (id) on delete cascade,
  empresa_id              uuid          not null references public.empresa (id) on delete restrict,
  modalidade              text          not null,
  uf_desembaraco_id       uuid          not null references public.uf (id) on delete restrict,
  beneficio_fiscal_id     uuid          references public.beneficio_fiscal_uf (id) on delete restrict,
  taxa_administracao_pct  numeric(6,3),
  taxa_minima_brl         numeric(12,2),
  base_taxa               text,
  custos_inclusos_md      text,
  repasse_beneficio_pct   numeric(6,2),
  prazo_pagamento_md      text,
  pct_sinal_encomenda     numeric(5,2),
  vinculo_portal_unico_em date,
  vigencia_inicio         date          not null,
  vigencia_fim            date,
  anexo_id                uuid,
  ativo                   boolean       not null default true,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_trading_contrato primary key (id)
);

comment on table public.trading_contrato is
  'Contrato com a trading, por modalidade (E067). Na encomenda, adiantar acima de'
  ' pct_sinal_encomenda dispara ADIANTAMENTO_NA_ENCOMENDA.';

alter table public.trading_contrato drop constraint if exists ck_trading_contrato_modalidade;
alter table public.trading_contrato add constraint ck_trading_contrato_modalidade
  check (modalidade in ('conta_e_ordem', 'encomenda'));

alter table public.trading_contrato drop constraint if exists ck_trading_contrato_base;
alter table public.trading_contrato add constraint ck_trading_contrato_base
  check (base_taxa is null or base_taxa in ('cif', 'fob', 'valor_nf', 'custo_total'));

alter table public.trading_contrato drop constraint if exists ck_trading_contrato_pct;
alter table public.trading_contrato add constraint ck_trading_contrato_pct
  check ((taxa_administracao_pct is null or taxa_administracao_pct between 0 and 100)
     and (repasse_beneficio_pct is null or repasse_beneficio_pct between 0 and 100)
     and (pct_sinal_encomenda is null or pct_sinal_encomenda between 0 and 100));

alter table public.trading_contrato drop constraint if exists ck_trading_contrato_vigencia;
alter table public.trading_contrato add constraint ck_trading_contrato_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);

create index if not exists idx_trading_contrato_parceiro
  on public.trading_contrato (parceiro_id, ativo);
create index if not exists idx_trading_contrato_empresa
  on public.trading_contrato (empresa_id);
create index if not exists idx_trading_contrato_tenant_id
  on public.trading_contrato (tenant_id);

drop trigger if exists trg_trading_contrato_updated_at on public.trading_contrato;
create trigger trg_trading_contrato_updated_at
  before update on public.trading_contrato
  for each row execute function public.comex_marcar_atualizacao();

alter table public.trading_contrato enable row level security;

drop policy if exists tenant_isolation_trading_contrato on public.trading_contrato;
create policy tenant_isolation_trading_contrato on public.trading_contrato
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists trading_contrato_leitura on public.trading_contrato;
create policy trading_contrato_leitura on public.trading_contrato
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists trading_contrato_insercao on public.trading_contrato;
create policy trading_contrato_insercao on public.trading_contrato
  for insert to authenticated
  with check ((select public.comex_papel_em(array['coordinator', 'finance', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists trading_contrato_alteracao on public.trading_contrato;
create policy trading_contrato_alteracao on public.trading_contrato
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'finance', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['coordinator', 'finance', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists trading_contrato_cancelamento on public.trading_contrato;
create policy trading_contrato_cancelamento on public.trading_contrato
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.trading_contrato from public, anon, authenticated;
grant select, insert, update on public.trading_contrato to authenticated;
grant all on public.trading_contrato to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.trading_contrato') is null then
    v_falhas := v_falhas || array['tabela trading_contrato ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'trading_contrato'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_trading_contrato_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'trading_contrato';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.trading_contrato'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.trading_contrato', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E067: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
