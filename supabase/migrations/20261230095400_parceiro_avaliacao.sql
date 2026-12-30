-- --------------------------------------------------------------------------
-- E066 - parceiro_avaliacao.
-- G04 Parceiros: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Nota por prazo, comunicacao, custo e qualidade. partner.nota e a media.
-- processo_id entra na E112, quando a tabela do processo existir (fks_tardias).
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.parceiro_avaliacao (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  parceiro_id         uuid          not null references public.parceiro (id) on delete cascade,
  processo_id         uuid,
  nota_prazo          smallint,
  nota_comunicacao    smallint,
  nota_custo          smallint,
  nota_qualidade      smallint,
  comentario          text,
  avaliado_por        uuid          not null default auth.uid(),

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_parceiro_avaliacao primary key (id)
);

comment on table public.parceiro_avaliacao is
  'Nota do parceiro em cada processo (E066). quatro criterios de 1 a 5.';

alter table public.parceiro_avaliacao drop constraint if exists ck_parceiro_avaliacao_prazo;
alter table public.parceiro_avaliacao add constraint ck_parceiro_avaliacao_prazo
  check (nota_prazo is null or (nota_prazo between 1 and 5));
alter table public.parceiro_avaliacao drop constraint if exists ck_parceiro_avaliacao_comunicacao;
alter table public.parceiro_avaliacao add constraint ck_parceiro_avaliacao_comunicacao
  check (nota_comunicacao is null or (nota_comunicacao between 1 and 5));
alter table public.parceiro_avaliacao drop constraint if exists ck_parceiro_avaliacao_custo;
alter table public.parceiro_avaliacao add constraint ck_parceiro_avaliacao_custo
  check (nota_custo is null or (nota_custo between 1 and 5));
alter table public.parceiro_avaliacao drop constraint if exists ck_parceiro_avaliacao_qualidade;
alter table public.parceiro_avaliacao add constraint ck_parceiro_avaliacao_qualidade
  check (nota_qualidade is null or (nota_qualidade between 1 and 5));

create index if not exists idx_parceiro_avaliacao_parceiro
  on public.parceiro_avaliacao (parceiro_id);
create index if not exists idx_parceiro_avaliacao_tenant_id
  on public.parceiro_avaliacao (tenant_id);

-- Mantem parceiro.nota como a media das quatro notas de todas as avaliacoes vivas.
create or replace function public.parceiro_avaliacao_recalcular_nota()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_parceiro uuid := coalesce(new.parceiro_id, old.parceiro_id);
  v_media numeric(3,1);
begin
  select round(avg(coalesce(nota_prazo, 0) + coalesce(nota_comunicacao, 0)
                 + coalesce(nota_custo, 0) + coalesce(nota_qualidade, 0)) / 4.0, 1)
    into v_media
    from public.parceiro_avaliacao
   where parceiro_id = v_parceiro
     and cancelado_em is null
     and (nota_prazo is not null or nota_comunicacao is not null
          or nota_custo is not null or nota_qualidade is not null);

  update public.parceiro set nota = v_media where id = v_parceiro;
  return coalesce(new, old);
end;
$$;

revoke all on function public.parceiro_avaliacao_recalcular_nota() from public, anon, authenticated;

drop trigger if exists trg_parceiro_avaliacao_nota on public.parceiro_avaliacao;
create trigger trg_parceiro_avaliacao_nota
  after insert or update or delete on public.parceiro_avaliacao
  for each row execute function public.parceiro_avaliacao_recalcular_nota();

drop trigger if exists trg_parceiro_avaliacao_updated_at on public.parceiro_avaliacao;
create trigger trg_parceiro_avaliacao_updated_at
  before update on public.parceiro_avaliacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.parceiro_avaliacao enable row level security;

drop policy if exists tenant_isolation_parceiro_avaliacao on public.parceiro_avaliacao;
create policy tenant_isolation_parceiro_avaliacao on public.parceiro_avaliacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_avaliacao_leitura on public.parceiro_avaliacao;
create policy parceiro_avaliacao_leitura on public.parceiro_avaliacao
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_avaliacao_insercao on public.parceiro_avaliacao;
create policy parceiro_avaliacao_insercao on public.parceiro_avaliacao
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_avaliacao_alteracao on public.parceiro_avaliacao;
create policy parceiro_avaliacao_alteracao on public.parceiro_avaliacao
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_avaliacao_cancelamento on public.parceiro_avaliacao;
create policy parceiro_avaliacao_cancelamento on public.parceiro_avaliacao
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.parceiro_avaliacao from public, anon, authenticated;
grant select, insert, update on public.parceiro_avaliacao to authenticated;
grant all on public.parceiro_avaliacao to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.parceiro_avaliacao') is null then
    v_falhas := v_falhas || array['tabela parceiro_avaliacao ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'parceiro_avaliacao'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_parceiro_avaliacao_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'parceiro_avaliacao';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.parceiro_avaliacao'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.parceiro_avaliacao', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E066: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
