-- --------------------------------------------------------------------------
-- E078 - fornecedor_avaliacao.
-- G07 Fornecedores: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Nota do fornecedor depois de cada processo, seis criterios de 1 a 5.
-- Alimenta o placar de fornecedores; processo_id entra na E112 (fks_tardias).
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.fornecedor_avaliacao (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id       uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  processo_id         uuid,
  nota_qualidade      smallint,
  nota_prazo          smallint,
  nota_comunicacao    smallint,
  nota_preco          smallint,
  nota_documentos     smallint,
  nota_flexibilidade  smallint,
  compraria_de_novo   boolean,
  comentario          text,
  avaliado_por        uuid          not null default auth.uid(),

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_fornecedor_avaliacao primary key (id)
);

comment on table public.fornecedor_avaliacao is
  'Nota do fornecedor apos o processo (E078), seis criterios de 1 a 5.';

alter table public.fornecedor_avaliacao drop constraint if exists ck_fornecedor_avaliacao_qualidade;
alter table public.fornecedor_avaliacao add constraint ck_fornecedor_avaliacao_qualidade
  check (nota_qualidade is null or nota_qualidade between 1 and 5);

alter table public.fornecedor_avaliacao drop constraint if exists ck_fornecedor_avaliacao_prazo;
alter table public.fornecedor_avaliacao add constraint ck_fornecedor_avaliacao_prazo
  check (nota_prazo is null or nota_prazo between 1 and 5);

alter table public.fornecedor_avaliacao drop constraint if exists ck_fornecedor_avaliacao_comunicacao;
alter table public.fornecedor_avaliacao add constraint ck_fornecedor_avaliacao_comunicacao
  check (nota_comunicacao is null or nota_comunicacao between 1 and 5);

alter table public.fornecedor_avaliacao drop constraint if exists ck_fornecedor_avaliacao_preco;
alter table public.fornecedor_avaliacao add constraint ck_fornecedor_avaliacao_preco
  check (nota_preco is null or nota_preco between 1 and 5);

alter table public.fornecedor_avaliacao drop constraint if exists ck_fornecedor_avaliacao_documentos;
alter table public.fornecedor_avaliacao add constraint ck_fornecedor_avaliacao_documentos
  check (nota_documentos is null or nota_documentos between 1 and 5);

alter table public.fornecedor_avaliacao drop constraint if exists ck_fornecedor_avaliacao_flexibilidade;
alter table public.fornecedor_avaliacao add constraint ck_fornecedor_avaliacao_flexibilidade
  check (nota_flexibilidade is null or nota_flexibilidade between 1 and 5);

create index if not exists idx_fornecedor_avaliacao_fornecedor
  on public.fornecedor_avaliacao (fornecedor_id);
create index if not exists idx_fornecedor_avaliacao_processo
  on public.fornecedor_avaliacao (processo_id) where processo_id is not null;
create index if not exists idx_fornecedor_avaliacao_tenant_id
  on public.fornecedor_avaliacao (tenant_id);
drop trigger if exists trg_fornecedor_avaliacao_updated_at on public.fornecedor_avaliacao;
create trigger trg_fornecedor_avaliacao_updated_at
  before update on public.fornecedor_avaliacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fornecedor_avaliacao enable row level security;

drop policy if exists tenant_isolation_fornecedor_avaliacao on public.fornecedor_avaliacao;
create policy tenant_isolation_fornecedor_avaliacao on public.fornecedor_avaliacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_avaliacao_leitura on public.fornecedor_avaliacao;
create policy fornecedor_avaliacao_leitura on public.fornecedor_avaliacao
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_avaliacao_insercao on public.fornecedor_avaliacao;
create policy fornecedor_avaliacao_insercao on public.fornecedor_avaliacao
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_avaliacao_alteracao on public.fornecedor_avaliacao;
create policy fornecedor_avaliacao_alteracao on public.fornecedor_avaliacao
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_avaliacao_cancelamento on public.fornecedor_avaliacao;
create policy fornecedor_avaliacao_cancelamento on public.fornecedor_avaliacao
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.fornecedor_avaliacao from public, anon, authenticated;
grant select, insert, update on public.fornecedor_avaliacao to authenticated;
grant all on public.fornecedor_avaliacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  t        text;
  v_n      integer;
  v_pol    integer;
begin
  foreach t in array array['fornecedor_avaliacao'] loop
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
    if v_pol <> 5 then
      v_falhas := v_falhas || array[t || ': politicas ' || v_pol || ', esperado 5'];
    end if;

    if not (select relrowsecurity from pg_class where oid = ('public.' || t)::regclass) then
      v_falhas := v_falhas || array[t || ': RLS desligada'];
    end if;

    if has_table_privilege('anon', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': anon le'];
    end if;
  end loop;

  if cardinality(v_falhas) > 0 then
    raise exception 'E078: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
