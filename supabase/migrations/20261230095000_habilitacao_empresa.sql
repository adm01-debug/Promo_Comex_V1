-- --------------------------------------------------------------------------
-- E062 - empresa_habilitacao.
-- G03 Empresas: todos da empresa leem; administrador e diretor escrevem.
-- Habilitacoes com validade (Radar, Anatel, Inmetro, Ibama, Anvisa, vinculo,
-- procuracao, certificado digital). O alerta de vencimento le valido_ate.
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tipo_habilitacao') then
    create domain public.tipo_habilitacao as text;
  end if;
end
$dom$;
alter domain public.tipo_habilitacao drop constraint if exists ck_tipo_habilitacao_valor;
alter domain public.tipo_habilitacao add constraint ck_tipo_habilitacao_valor
  check (value in ('radar', 'anatel_cadastro', 'inmetro_registro', 'ibama_ctf',
                   'anvisa_afe', 'vinculo_adquirente', 'procuracao_despachante',
                   'certificado_digital'));

create table if not exists public.empresa_habilitacao (
  id               uuid          not null default gen_random_uuid(),
  tenant_id        uuid          not null references public.tenants (id) on delete restrict,
  empresa_id       uuid          not null references public.empresa (id) on delete restrict,
  tipo             text          not null,
  numero           text,
  orgao_id         uuid          references public.orgao_anuente (id) on delete restrict,
  parceiro_id      uuid,
  emitido_em       date,
  valido_ate       date,
  situacao         text          not null default 'nao_possui',
  observacao       text,
  anexo_id         uuid,
  cancelado_em     timestamptz,
  cancelado_por    uuid,
  motivo_cancelamento text,
  created_at       timestamptz   not null default now(),
  updated_at       timestamptz   not null default now(),
  created_by       uuid          default auth.uid(),
  updated_by       uuid,
  constraint pk_empresa_habilitacao primary key (id)
);

comment on table public.empresa_habilitacao is
  'Habilitacao ou cadastro de orgao que a empresa precisa manter para importar (E062).'
  ' A filial usa o limite e o saldo do Radar da matriz.';

alter table public.empresa_habilitacao drop constraint if exists ck_empresa_habilitacao_situacao;
alter table public.empresa_habilitacao add constraint ck_empresa_habilitacao_situacao
  check (situacao in ('ativa', 'em_andamento', 'vencida', 'suspensa', 'nao_possui'));

alter table public.empresa_habilitacao drop constraint if exists ck_empresa_habilitacao_validade;
alter table public.empresa_habilitacao add constraint ck_empresa_habilitacao_validade
  check (valido_ate is null or emitido_em is null or valido_ate >= emitido_em);

create index if not exists idx_empresa_habilitacao_empresa_tipo
  on public.empresa_habilitacao (empresa_id, tipo);
create index if not exists idx_empresa_habilitacao_valido_ate
  on public.empresa_habilitacao (valido_ate) where valido_ate is not null;
create index if not exists idx_empresa_habilitacao_tenant_id
  on public.empresa_habilitacao (tenant_id);

drop trigger if exists trg_empresa_habilitacao_updated_at on public.empresa_habilitacao;
create trigger trg_empresa_habilitacao_updated_at
  before update on public.empresa_habilitacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.empresa_habilitacao enable row level security;

drop policy if exists tenant_isolation_empresa_habilitacao on public.empresa_habilitacao;
create policy tenant_isolation_empresa_habilitacao on public.empresa_habilitacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists empresa_habilitacao_leitura on public.empresa_habilitacao;
create policy empresa_habilitacao_leitura on public.empresa_habilitacao
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists empresa_habilitacao_insercao on public.empresa_habilitacao;
create policy empresa_habilitacao_insercao on public.empresa_habilitacao
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin', 'diretor']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists empresa_habilitacao_alteracao on public.empresa_habilitacao;
create policy empresa_habilitacao_alteracao on public.empresa_habilitacao
  for update to authenticated
  using ((select public.comex_papel_em(array['admin', 'diretor']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['admin', 'diretor']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists empresa_habilitacao_cancelamento on public.empresa_habilitacao;
create policy empresa_habilitacao_cancelamento on public.empresa_habilitacao
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.empresa_habilitacao from public, anon, authenticated;
grant select, insert, update on public.empresa_habilitacao to authenticated;
grant all on public.empresa_habilitacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.empresa_habilitacao') is null then
    v_falhas := v_falhas || array['tabela empresa_habilitacao ausente'];
  end if;

  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'empresa_habilitacao'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'trg_empresa_habilitacao_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'empresa_habilitacao';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;

  if not (select relrowsecurity from pg_class where oid = 'public.empresa_habilitacao'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;

  if has_table_privilege('anon', 'public.empresa_habilitacao', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E062: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
