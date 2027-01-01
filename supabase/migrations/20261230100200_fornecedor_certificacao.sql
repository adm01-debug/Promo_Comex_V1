-- --------------------------------------------------------------------------
-- E074 - fornecedor_certificacao.
-- G07 Fornecedores: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Licenca comercial, registro de exportador, BSCI, ISO, FSC e laudos. verificado
-- so vira true quando alguem consultou no site do emissor ou viu o carimbo.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.fornecedor_certificacao (
  id              uuid          not null default gen_random_uuid(),
  tenant_id       uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id   uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  tipo            text          not null,
  numero          text,
  emissor         text,
  emitido_em      date,
  valido_ate      date,
  verificado      boolean       not null default false,
  verificado_como text,
  anexo_id        uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_fornecedor_certificacao primary key (id)
);

comment on table public.fornecedor_certificacao is
  'Certificacao do fornecedor (E074). valido_ate no passado = certificado vencido'
  ' e o fornecedor sai de homologado.';

alter table public.fornecedor_certificacao drop constraint if exists ck_fornecedor_certificacao_tipo;
alter table public.fornecedor_certificacao add constraint ck_fornecedor_certificacao_tipo
  check (tipo in ('licenca_comercial', 'registro_exportador', 'bsci', 'sedex_smeta',
                  'iso_9001', 'iso_14001', 'fsc', 'relatorio_auditoria', 'laudo_produto',
                  'outro'));

alter table public.fornecedor_certificacao drop constraint if exists ck_fornecedor_certificacao_datas;
alter table public.fornecedor_certificacao add constraint ck_fornecedor_certificacao_datas
  check (valido_ate is null or emitido_em is null or valido_ate >= emitido_em);

create index if not exists idx_fornecedor_certificacao_fornecedor
  on public.fornecedor_certificacao (fornecedor_id);
create index if not exists idx_fornecedor_certificacao_validade
  on public.fornecedor_certificacao (valido_ate) where valido_ate is not null;
create index if not exists idx_fornecedor_certificacao_tenant_id
  on public.fornecedor_certificacao (tenant_id);
drop trigger if exists trg_fornecedor_certificacao_updated_at on public.fornecedor_certificacao;
create trigger trg_fornecedor_certificacao_updated_at
  before update on public.fornecedor_certificacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fornecedor_certificacao enable row level security;

drop policy if exists tenant_isolation_fornecedor_certificacao on public.fornecedor_certificacao;
create policy tenant_isolation_fornecedor_certificacao on public.fornecedor_certificacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_certificacao_leitura on public.fornecedor_certificacao;
create policy fornecedor_certificacao_leitura on public.fornecedor_certificacao
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_certificacao_insercao on public.fornecedor_certificacao;
create policy fornecedor_certificacao_insercao on public.fornecedor_certificacao
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_certificacao_alteracao on public.fornecedor_certificacao;
create policy fornecedor_certificacao_alteracao on public.fornecedor_certificacao
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_certificacao_cancelamento on public.fornecedor_certificacao;
create policy fornecedor_certificacao_cancelamento on public.fornecedor_certificacao
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.fornecedor_certificacao from public, anon, authenticated;
grant select, insert, update on public.fornecedor_certificacao to authenticated;
grant all on public.fornecedor_certificacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  t        text;
  v_n      integer;
  v_pol    integer;
begin
  foreach t in array array['fornecedor_certificacao'] loop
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
    raise exception 'E074: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
