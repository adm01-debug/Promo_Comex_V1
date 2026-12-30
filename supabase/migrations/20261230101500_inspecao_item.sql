-- --------------------------------------------------------------------------
-- E087 - inspecao_item.
-- G09 Compra: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Cada criterio conferido na inspecao, com o especificado, o encontrado e a
-- gravidade quando reprovado. resultado usa o domain resposta_checklist criado
-- na E076.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;


create table if not exists public.inspecao_item (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  inspecao_id         uuid          not null references public.inspecao (id) on delete cascade,
  ordem               smallint      not null,
  grupo               text,
  criterio            text          not null,
  especificado        text,
  encontrado          text,
  resultado           public.resposta_checklist not null default 'pendente',
  gravidade           text,
  foto_anexo_id       uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_inspecao_item primary key (id)
);

comment on table public.inspecao_item is
  'Criterio conferido na inspecao (E087): o especificado, o encontrado e a gravidade.';

alter table public.inspecao_item drop constraint if exists ck_inspecao_item_gravidade;
alter table public.inspecao_item add constraint ck_inspecao_item_gravidade
  check (gravidade is null or gravidade in ('critico', 'maior', 'menor'));

alter table public.inspecao_item drop constraint if exists ck_inspecao_item_ordem;
alter table public.inspecao_item add constraint ck_inspecao_item_ordem
  check (ordem >= 1);

alter table public.inspecao_item drop constraint if exists ck_inspecao_item_reprovado;
alter table public.inspecao_item add constraint ck_inspecao_item_reprovado
  check (resultado <> 'reprovado' or gravidade is not null);

alter table public.inspecao_item drop constraint if exists uq_inspecao_item;
alter table public.inspecao_item add constraint uq_inspecao_item unique (inspecao_id, ordem);

create index if not exists idx_inspecao_item_inspecao on public.inspecao_item (inspecao_id, ordem);
create index if not exists idx_inspecao_item_tenant_id on public.inspecao_item (tenant_id);
drop trigger if exists trg_inspecao_item_updated_at on public.inspecao_item;
create trigger trg_inspecao_item_updated_at
  before update on public.inspecao_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.inspecao_item enable row level security;

drop policy if exists tenant_isolation_inspecao_item on public.inspecao_item;
create policy tenant_isolation_inspecao_item on public.inspecao_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists inspecao_item_leitura on public.inspecao_item;
create policy inspecao_item_leitura on public.inspecao_item
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists inspecao_item_insercao on public.inspecao_item;
create policy inspecao_item_insercao on public.inspecao_item
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists inspecao_item_alteracao on public.inspecao_item;
create policy inspecao_item_alteracao on public.inspecao_item
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists inspecao_item_cancelamento on public.inspecao_item;
create policy inspecao_item_cancelamento on public.inspecao_item
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.inspecao_item from public, anon, authenticated;
grant select, insert, update on public.inspecao_item to authenticated;
grant all on public.inspecao_item to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('inspecao_item', 5)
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
    raise exception 'E087: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
