-- --------------------------------------------------------------------------
-- E076 - verificacao_modelo e verificacao_modelo_item.
-- G10 Modelos e configuracao: todos da empresa leem; coordenador e administrador escrevem.
-- Modelo de lista de verificacao reutilizavel: diligencia de fornecedor,
-- conferencia de proforma, de invoice/packing, de BL, pre-embarque, primeira
-- importacao, recebimento, encerramento. versao sobe quando o modelo muda;
-- execucao guarda a versao que aplicou.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'resposta_checklist') then
    create domain public.resposta_checklist as text;
  end if;
end
$dom$;
alter domain public.resposta_checklist drop constraint if exists ck_resposta_checklist_valor;
alter domain public.resposta_checklist add constraint ck_resposta_checklist_valor
  check (value in ('ok', 'alerta', 'reprovado', 'nao_se_aplica', 'pendente'));

create table if not exists public.verificacao_modelo (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  codigo              text          not null,
  nome                text          not null,
  finalidade          text          not null,
  descricao_md        text,
  pontuacao_minima    smallint,
  ativo               boolean       not null default true,
  versao              smallint      not null default 1,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_verificacao_modelo primary key (id)
);

comment on table public.verificacao_modelo is
  'Modelo de lista de verificacao (E076). versao sobe a cada mudanca para a'
  ' execucao guardar com que modelo ela foi feita.';

alter table public.verificacao_modelo drop constraint if exists ck_verificacao_modelo_finalidade;
alter table public.verificacao_modelo add constraint ck_verificacao_modelo_finalidade
  check (finalidade in ('due_diligence_fornecedor', 'conferencia_proforma',
                        'conferencia_invoice_packing', 'conferencia_bl', 'pre_embarque',
                        'primeira_importacao', 'recebimento', 'encerramento', 'outro'));

alter table public.verificacao_modelo drop constraint if exists ck_verificacao_modelo_versao;
alter table public.verificacao_modelo add constraint ck_verificacao_modelo_versao
  check (versao >= 1 and (pontuacao_minima is null or pontuacao_minima >= 0));

alter table public.verificacao_modelo drop constraint if exists uq_verificacao_modelo_codigo;
alter table public.verificacao_modelo add constraint uq_verificacao_modelo_codigo
  unique (tenant_id, codigo);

create index if not exists idx_verificacao_modelo_finalidade
  on public.verificacao_modelo (finalidade) where ativo;
create index if not exists idx_verificacao_modelo_tenant_id
  on public.verificacao_modelo (tenant_id);

create table if not exists public.verificacao_modelo_item (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  modelo_id           uuid          not null references public.verificacao_modelo (id) on delete cascade,
  ordem               smallint      not null,
  grupo               text,
  pergunta            text          not null,
  ajuda_md            text,
  peso                smallint      not null default 1,
  critico             boolean       not null default false,
  exige_evidencia     boolean       not null default false,
  risco_catalogo_id   uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_verificacao_modelo_item primary key (id)
);

comment on table public.verificacao_modelo_item is
  'Item do modelo de verificacao (E076). critico=true reprovado ali reprova o conjunto.';

alter table public.verificacao_modelo_item drop constraint if exists ck_verificacao_modelo_item_peso;
alter table public.verificacao_modelo_item add constraint ck_verificacao_modelo_item_peso
  check (peso >= 1 and ordem >= 1);

alter table public.verificacao_modelo_item drop constraint if exists uq_verificacao_modelo_item;
alter table public.verificacao_modelo_item add constraint uq_verificacao_modelo_item
  unique (modelo_id, ordem);

create index if not exists idx_verificacao_modelo_item_modelo
  on public.verificacao_modelo_item (modelo_id, ordem);
create index if not exists idx_verificacao_modelo_item_tenant_id
  on public.verificacao_modelo_item (tenant_id);
drop trigger if exists trg_verificacao_modelo_updated_at on public.verificacao_modelo;
create trigger trg_verificacao_modelo_updated_at
  before update on public.verificacao_modelo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.verificacao_modelo enable row level security;

drop policy if exists tenant_isolation_verificacao_modelo on public.verificacao_modelo;
create policy tenant_isolation_verificacao_modelo on public.verificacao_modelo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_modelo_leitura on public.verificacao_modelo;
create policy verificacao_modelo_leitura on public.verificacao_modelo
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_modelo_insercao on public.verificacao_modelo;
create policy verificacao_modelo_insercao on public.verificacao_modelo
  for insert to authenticated
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_modelo_alteracao on public.verificacao_modelo;
create policy verificacao_modelo_alteracao on public.verificacao_modelo
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_modelo_cancelamento on public.verificacao_modelo;
create policy verificacao_modelo_cancelamento on public.verificacao_modelo
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.verificacao_modelo from public, anon, authenticated;
grant select, insert, update on public.verificacao_modelo to authenticated;
grant all on public.verificacao_modelo to service_role;

drop trigger if exists trg_verificacao_modelo_item_updated_at on public.verificacao_modelo_item;
create trigger trg_verificacao_modelo_item_updated_at
  before update on public.verificacao_modelo_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.verificacao_modelo_item enable row level security;

drop policy if exists tenant_isolation_verificacao_modelo_item on public.verificacao_modelo_item;
create policy tenant_isolation_verificacao_modelo_item on public.verificacao_modelo_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_modelo_item_leitura on public.verificacao_modelo_item;
create policy verificacao_modelo_item_leitura on public.verificacao_modelo_item
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_modelo_item_insercao on public.verificacao_modelo_item;
create policy verificacao_modelo_item_insercao on public.verificacao_modelo_item
  for insert to authenticated
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_modelo_item_alteracao on public.verificacao_modelo_item;
create policy verificacao_modelo_item_alteracao on public.verificacao_modelo_item
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_modelo_item_cancelamento on public.verificacao_modelo_item;
create policy verificacao_modelo_item_cancelamento on public.verificacao_modelo_item
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.verificacao_modelo_item from public, anon, authenticated;
grant select, insert, update on public.verificacao_modelo_item to authenticated;
grant all on public.verificacao_modelo_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  t        text;
  v_n      integer;
  v_pol    integer;
begin
  foreach t in array array['verificacao_modelo', 'verificacao_modelo_item'] loop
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
    raise exception 'E076: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
