-- --------------------------------------------------------------------------
-- E079 - fornecedor_oferta.
-- G07 Fornecedores: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Produtos que o fornecedor oferece, com preco e pedido minimo de vitrine ou de
-- cotacao. origem separa o que veio de vitrine, de cotacao, de catalogo ou de feira.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.fornecedor_oferta (
  id                 uuid          not null default gen_random_uuid(),
  tenant_id          uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id      uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  produto_id         uuid          references public.produto (id) on delete set null,
  descricao          text          not null,
  referencia_fornecedor text,
  tipo_produto       text,
  preco_min          numeric(14,4),
  preco_max          numeric(14,4),
  moeda_id           uuid          references public.moeda (id) on delete restrict,
  moq                integer,
  unidade_id         uuid          references public.unidade_medida (id) on delete restrict,
  prazo_producao_dias smallint,
  url                text,
  foto_url           text,
  origem             text          not null,
  coletado_em        date          not null,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_fornecedor_oferta primary key (id)
);

comment on table public.fornecedor_oferta is
  'Oferta do fornecedor: produto, preco de vitrine e pedido minimo (E079).';

alter table public.fornecedor_oferta drop constraint if exists ck_fornecedor_oferta_origem;
alter table public.fornecedor_oferta add constraint ck_fornecedor_oferta_origem
  check (origem in ('vitrine', 'cotacao', 'catalogo', 'feira'));

alter table public.fornecedor_oferta drop constraint if exists ck_fornecedor_oferta_precos;
alter table public.fornecedor_oferta add constraint ck_fornecedor_oferta_precos
  check ((preco_min is null or preco_min >= 0)
     and (preco_max is null or preco_max >= 0)
     and (preco_min is null or preco_max is null or preco_max >= preco_min)
     and (moq is null or moq > 0)
     and (prazo_producao_dias is null or prazo_producao_dias >= 0));

create index if not exists idx_fornecedor_oferta_fornecedor
  on public.fornecedor_oferta (fornecedor_id);
create index if not exists idx_fornecedor_oferta_produto
  on public.fornecedor_oferta (produto_id) where produto_id is not null;
create index if not exists idx_fornecedor_oferta_tenant_id
  on public.fornecedor_oferta (tenant_id);
create index if not exists idx_fornecedor_oferta_coleta
  on public.fornecedor_oferta (coletado_em desc);
drop trigger if exists trg_fornecedor_oferta_updated_at on public.fornecedor_oferta;
create trigger trg_fornecedor_oferta_updated_at
  before update on public.fornecedor_oferta
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fornecedor_oferta enable row level security;

drop policy if exists tenant_isolation_fornecedor_oferta on public.fornecedor_oferta;
create policy tenant_isolation_fornecedor_oferta on public.fornecedor_oferta
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_oferta_leitura on public.fornecedor_oferta;
create policy fornecedor_oferta_leitura on public.fornecedor_oferta
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_oferta_insercao on public.fornecedor_oferta;
create policy fornecedor_oferta_insercao on public.fornecedor_oferta
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_oferta_alteracao on public.fornecedor_oferta;
create policy fornecedor_oferta_alteracao on public.fornecedor_oferta
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_oferta_cancelamento on public.fornecedor_oferta;
create policy fornecedor_oferta_cancelamento on public.fornecedor_oferta
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.fornecedor_oferta from public, anon, authenticated;
grant select, insert, update on public.fornecedor_oferta to authenticated;
grant all on public.fornecedor_oferta to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  t        text;
  v_n      integer;
  v_pol    integer;
begin
  foreach t in array array['fornecedor_oferta'] loop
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
    raise exception 'E079: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
