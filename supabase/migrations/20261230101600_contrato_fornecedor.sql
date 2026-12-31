-- --------------------------------------------------------------------------
-- E088 - contrato_fornecedor.
-- G07 Fornecedores: todos da empresa leem; coordenador e administrador escrevem e cancelam.
-- Contrato com fornecedor: pedido-contrato, NDA, molde, exclusividade, qualidade
-- ou geral. tem_carimbo_empresa marca o contrato com o carimbo da empresa;
-- multa de atraso e tolerancia de quantidade ficam no contrato, nao na cabeca
-- de quem negocia.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tipo_contrato_fornecedor') then
    create domain public.tipo_contrato_fornecedor as text;
  end if;
end
$dom$;
alter domain public.tipo_contrato_fornecedor drop constraint if exists ck_tipo_contrato_fornecedor_valor;
alter domain public.tipo_contrato_fornecedor add constraint ck_tipo_contrato_fornecedor_valor
  check (value in ('pedido_contrato', 'confidencialidade_nnn', 'molde_ferramental', 'exclusividade', 'qualidade', 'geral'));

create table if not exists public.contrato_fornecedor (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id       uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  tipo                public.tipo_contrato_fornecedor not null,
  numero              text,
  titulo              text          not null,
  assinado_em         date,
  vigencia_fim        date,
  idiomas             text[]        not null default '{en}',
  lei_aplicavel       text,
  foro                text,
  multa_atraso_pct_dia numeric(5,3),
  multa_atraso_teto_pct numeric(5,2),
  tolerancia_quantidade_pct numeric(5,2),
  garantia_meses      smallint,
  clausulas_md        text,
  tem_carimbo_empresa boolean       not null default false,
  assinado_por        text,
  anexo_id            uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_contrato_fornecedor primary key (id)
);

comment on table public.contrato_fornecedor is
  'Contrato com fornecedor (E088): prazo, foro, multa de atraso e tolerancia de'
  ' quantidade ficam escritos, nao na memoria de quem negociou.';

alter table public.contrato_fornecedor drop constraint if exists ck_contrato_fornecedor_idiomas;
alter table public.contrato_fornecedor add constraint ck_contrato_fornecedor_idiomas
  check (cardinality(idiomas) >= 1);

alter table public.contrato_fornecedor drop constraint if exists ck_contrato_fornecedor_multas;
alter table public.contrato_fornecedor add constraint ck_contrato_fornecedor_multas
  check ((multa_atraso_pct_dia is null or multa_atraso_pct_dia between 0 and 100)
     and (multa_atraso_teto_pct is null or multa_atraso_teto_pct between 0 and 100)
     and (tolerancia_quantidade_pct is null or tolerancia_quantidade_pct between 0 and 100)
     and (garantia_meses is null or garantia_meses >= 0));

alter table public.contrato_fornecedor drop constraint if exists ck_contrato_fornecedor_vigencia;
alter table public.contrato_fornecedor add constraint ck_contrato_fornecedor_vigencia
  check (vigencia_fim is null or assinado_em is null or vigencia_fim >= assinado_em);

create index if not exists idx_contrato_fornecedor_fornecedor
  on public.contrato_fornecedor (fornecedor_id, tipo);
create index if not exists idx_contrato_fornecedor_vigencia
  on public.contrato_fornecedor (vigencia_fim) where vigencia_fim is not null;
create index if not exists idx_contrato_fornecedor_tenant_id
  on public.contrato_fornecedor (tenant_id);
drop trigger if exists trg_contrato_fornecedor_updated_at on public.contrato_fornecedor;
create trigger trg_contrato_fornecedor_updated_at
  before update on public.contrato_fornecedor
  for each row execute function public.comex_marcar_atualizacao();

alter table public.contrato_fornecedor enable row level security;

drop policy if exists tenant_isolation_contrato_fornecedor on public.contrato_fornecedor;
create policy tenant_isolation_contrato_fornecedor on public.contrato_fornecedor
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists contrato_fornecedor_leitura on public.contrato_fornecedor;
create policy contrato_fornecedor_leitura on public.contrato_fornecedor
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists contrato_fornecedor_insercao on public.contrato_fornecedor;
create policy contrato_fornecedor_insercao on public.contrato_fornecedor
  for insert to authenticated
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists contrato_fornecedor_alteracao on public.contrato_fornecedor;
create policy contrato_fornecedor_alteracao on public.contrato_fornecedor
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists contrato_fornecedor_cancelamento on public.contrato_fornecedor;
create policy contrato_fornecedor_cancelamento on public.contrato_fornecedor
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.contrato_fornecedor from public, anon, authenticated;
grant select, insert, update on public.contrato_fornecedor to authenticated;
grant all on public.contrato_fornecedor to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('contrato_fornecedor', 5)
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
    raise exception 'E088: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
