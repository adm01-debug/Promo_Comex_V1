-- --------------------------------------------------------------------------
-- E068 - produto, com cubagem calculada e busca.
-- G06 Produtos: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Produto do ponto de vista da importacao. Espelha o cadastro mestre do Gifts:
-- gifts_produto_id e gifts_variante_id so mudam pela sincronizacao.
-- caixa_cbm e coluna gerada (C x L x A / 1000000). busca mantida por gatilho.
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_produto') then
    create domain public.status_produto as text;
  end if;
end
$dom$;
alter domain public.status_produto drop constraint if exists ck_status_produto_valor;
alter domain public.status_produto add constraint ck_status_produto_valor
  check (value in ('ideia', 'em_estudo', 'em_cotacao', 'aprovado', 'em_importacao',
                   'ativo', 'descontinuado'));

create table if not exists public.produto (
  id                      uuid          not null default gen_random_uuid(),
  tenant_id               uuid          not null references public.tenants (id) on delete restrict,
  codigo                  text          not null,
  gifts_produto_id        uuid,
  gifts_variante_id       uuid,
  sku_promo               text,
  nome                    text          not null,
  nome_en                 text,
  nome_zh                 text,
  descricao               text,
  descricao_tecnica_md    text,
  categoria               text,
  ncm_id                  uuid          references public.ncm (id) on delete restrict,
  ncm_confianca           text,
  unidade_id              uuid          references public.unidade_medida (id) on delete restrict,
  material                text,
  especificacoes          jsonb         not null default '{}',
  peso_unit_g             numeric(10,2),
  comprimento_cm          numeric(8,2),
  largura_cm              numeric(8,2),
  altura_cm               numeric(8,2),
  unidades_por_caixa      integer,
  caixa_comprimento_cm    numeric(8,2),
  caixa_largura_cm        numeric(8,2),
  caixa_altura_cm         numeric(8,2),
  caixa_peso_bruto_kg     numeric(8,2),
  caixa_cbm               numeric(8,4) generated always as
                          (round((coalesce(caixa_comprimento_cm, 0)
                                * coalesce(caixa_largura_cm, 0)
                                * coalesce(caixa_altura_cm, 0)) / 1000000.0, 4)) stored,
  tem_bateria             boolean       not null default false,
  tem_radiofrequencia     boolean       not null default false,
  contato_alimento        boolean       not null default false,
  uso_infantil            boolean       not null default false,
  marca_terceiro          boolean       not null default false,
  foto_url                text,
  status                  text          not null default 'ideia',
  fornecedor_nacional_id  uuid,
  preco_nacional_brl      numeric(12,4),
  preco_nacional_em       date,
  preco_alvo_usd          numeric(12,4),
  volume_anual_estimado   integer,
  observacao              text,
  busca                   tsvector,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_produto primary key (id)
);

comment on table public.produto is
  'Produto na visao da importacao (E068). O cadastro mestre e do Gifts; aqui fica'
  ' o que a importacao precisa (NCM, cubagem, exigencias regulatorias, preco alvo).';
comment on column public.produto.caixa_cbm is
  'Volume da caixa em metros cubicos, calculado: C x L x A / 1000000.';
comment on column public.produto.busca is
  'Texto de busca sem acento, mantido pelo gatilho trg_produto_busca.';

alter table public.produto drop constraint if exists ck_produto_ncm_confianca;
alter table public.produto add constraint ck_produto_ncm_confianca
  check (ncm_confianca is null or ncm_confianca in ('sugerida', 'conferida', 'consulta_formal'));

alter table public.produto drop constraint if exists ck_produto_medidas;
alter table public.produto add constraint ck_produto_medidas
  check ((peso_unit_g is null or peso_unit_g >= 0)
     and (comprimento_cm is null or comprimento_cm >= 0)
     and (largura_cm is null or largura_cm >= 0)
     and (altura_cm is null or altura_cm >= 0)
     and (unidades_por_caixa is null or unidades_por_caixa > 0)
     and (caixa_peso_bruto_kg is null or caixa_peso_bruto_kg >= 0));

alter table public.produto drop constraint if exists uq_produto_codigo;
alter table public.produto add constraint uq_produto_codigo unique (tenant_id, codigo);

alter table public.produto drop constraint if exists uq_produto_gifts;
alter table public.produto add constraint uq_produto_gifts unique (gifts_produto_id);

create index if not exists idx_produto_ncm_id on public.produto (ncm_id);
create index if not exists idx_produto_status on public.produto (status);
create index if not exists idx_produto_tenant_id on public.produto (tenant_id);
create index if not exists idx_produto_busca on public.produto using gin (busca);

-- A busca junta nome, codigo, material e categoria, sem acento.
create or replace function public.produto_montar_busca()
returns trigger
language plpgsql
security definer
set search_path = public, extensions, pg_temp
as $$
begin
  new.busca :=
    to_tsvector('portuguese',
      coalesce(new.nome, '') || ' ' ||
      coalesce(new.codigo, '') || ' ' ||
      coalesce(new.sku_promo, '') || ' ' ||
      coalesce(new.nome_en, '') || ' ' ||
      coalesce(new.material, '') || ' ' ||
      coalesce(new.categoria, ''));
  return new;
end;
$$;

revoke all on function public.produto_montar_busca() from public, anon, authenticated;

drop trigger if exists trg_produto_busca on public.produto;
create trigger trg_produto_busca
  before insert or update of nome, codigo, sku_promo, nome_en, material, categoria
  on public.produto
  for each row execute function public.produto_montar_busca();

drop trigger if exists trg_produto_updated_at on public.produto;
create trigger trg_produto_updated_at
  before update on public.produto
  for each row execute function public.comex_marcar_atualizacao();

alter table public.produto enable row level security;

drop policy if exists tenant_isolation_produto on public.produto;
create policy tenant_isolation_produto on public.produto
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists produto_leitura on public.produto;
create policy produto_leitura on public.produto
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists produto_insercao on public.produto;
create policy produto_insercao on public.produto
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_alteracao on public.produto;
create policy produto_alteracao on public.produto
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists produto_cancelamento on public.produto;
create policy produto_cancelamento on public.produto
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.produto from public, anon, authenticated;
grant select, insert, update on public.produto to authenticated;
grant all on public.produto to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.produto') is null then
    v_falhas := v_falhas || array['tabela produto ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'produto'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_produto_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'produto';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.produto'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.produto', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if not exists (select 1 from information_schema.columns
                  where table_schema = 'public' and table_name = 'produto'
                    and column_name = 'caixa_cbm' and is_generated = 'ALWAYS') then
    v_falhas := v_falhas || array['caixa_cbm nao e coluna gerada'];
  end if;

  if not exists (select 1 from pg_trigger
                  where tgname = 'trg_produto_busca' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de busca ausente'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E068: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
