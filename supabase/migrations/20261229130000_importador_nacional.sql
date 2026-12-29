-- E095 — importador_nacional: empresas brasileiras que importam e que acompanhamos.
--
-- O cadastro do fornecedor nacional é do Singu: aqui só fica a chave
-- (`singu_fornecedor_id`, sem FK). Os CNPJs do importador ficam em
-- `importador_cnpj` (E096), porque um importador opera com vários, inclusive de
-- sócios diferentes.
--
-- Decisões desta etapa:
--   D-43  `codigo` (IMPN-0001) é obrigatório e único por empresa; o gerador
--         automático é da E168, então o teste informa o código.
--   D-44  `prioridade` vai de 1 a 5 e nasce 3; 1 é a mais alta.

begin;

-- 1. Tabela.
create table if not exists public.importador_nacional (
  id                   uuid          not null default gen_random_uuid(),
  tenant_id            uuid          not null references public.tenants (id) on delete restrict,
  codigo               text          not null,
  nome_comercial       text          not null,
  razao_social_principal text,
  papel                text          not null,
  grupo_economico      text,
  site                 text,
  segmento             text,
  monitorado           boolean       not null default true,
  prioridade           smallint      not null default 3,
  singu_fornecedor_id  uuid,
  observacao_md        text,
  cancelado_em         timestamptz,
  cancelado_por        uuid,
  motivo_cancelamento  text,
  created_at           timestamptz   not null default now(),
  updated_at           timestamptz   not null default now(),
  created_by           uuid          default auth.uid(),
  updated_by           uuid,
  constraint pk_importador_nacional primary key (id)
);

comment on table public.importador_nacional is
  'Empresas brasileiras que importam e que acompanhamos: fornecedores atuais (XBZ, Asia Import, Stricker, 88 Brindes, Artfacas, HWJ) e concorrentes. Os CNPJs ficam em importador_cnpj.';
comment on column public.importador_nacional.tenant_id is 'Coluna padrão de isolamento entre empresas.';
comment on column public.importador_nacional.codigo is
  'Código de negócio do importador, no formato IMPN-0001. Único por empresa; o gerador automático é da E168.';
comment on column public.importador_nacional.nome_comercial is 'Nome pelo qual o importador é conhecido no mercado.';
comment on column public.importador_nacional.razao_social_principal is
  'Razão social usada nas buscas das fontes, que procuram por razão social e não por nome comercial.';
comment on column public.importador_nacional.papel is
  'Relação com a Promo, do domínio papel_importador: fornecedor_atual, concorrente, fornecedor_e_concorrente, cliente ou outro.';
comment on column public.importador_nacional.grupo_economico is 'Grupo econômico a que o importador pertence.';
comment on column public.importador_nacional.site is 'Site público do importador.';
comment on column public.importador_nacional.segmento is 'Segmento em que o importador atua.';
comment on column public.importador_nacional.monitorado is
  'Verdadeiro quando as rotinas de monitoramento devem acompanhar este importador. Nasce verdadeiro.';
comment on column public.importador_nacional.prioridade is
  'Prioridade de acompanhamento, de 1 a 5; 1 é a mais alta. Nasce 3.';
comment on column public.importador_nacional.singu_fornecedor_id is
  'Chave do fornecedor nacional no Singu, dono do cadastro. Sem chave estrangeira: o Comex não copia o cadastro.';
comment on column public.importador_nacional.observacao_md is 'Observação livre em Markdown.';
comment on column public.importador_nacional.cancelado_em is 'Momento do cancelamento do cadastro.';
comment on column public.importador_nacional.cancelado_por is 'Quem cancelou o cadastro.';
comment on column public.importador_nacional.motivo_cancelamento is
  'Motivo do cancelamento, obrigatório quando há cancelado_em.';
comment on column public.importador_nacional.created_at is 'Momento da criação da linha.';
comment on column public.importador_nacional.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.importador_nacional.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.importador_nacional.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

-- 2. Unicidade e domínio.
alter table public.importador_nacional drop constraint if exists uq_importador_nacional_codigo;
alter table public.importador_nacional add constraint uq_importador_nacional_codigo
  unique (tenant_id, codigo);

alter table public.importador_nacional drop constraint if exists ck_importador_nacional_papel;
alter table public.importador_nacional add constraint ck_importador_nacional_papel
  check (papel in ('fornecedor_atual', 'concorrente', 'fornecedor_e_concorrente', 'cliente', 'outro'));

alter table public.importador_nacional drop constraint if exists ck_importador_nacional_prioridade;
alter table public.importador_nacional add constraint ck_importador_nacional_prioridade
  check (prioridade between 1 and 5);

alter table public.importador_nacional drop constraint if exists ck_importador_nacional_codigo_formato;
alter table public.importador_nacional add constraint ck_importador_nacional_codigo_formato
  check (btrim(codigo) <> '');

alter table public.importador_nacional drop constraint if exists ck_importador_nacional_cancelamento;
alter table public.importador_nacional add constraint ck_importador_nacional_cancelamento
  check (cancelado_em is null or btrim(coalesce(motivo_cancelamento, '')) <> '');

-- 3. Gatilhos padrão.
drop trigger if exists trg_importador_nacional_updated_at on public.importador_nacional;
create trigger trg_importador_nacional_updated_at
  before update on public.importador_nacional
  for each row execute function public.comex_marcar_atualizacao();

-- 4. Índices.
create index if not exists idx_importador_nacional_monitorado_prioridade
  on public.importador_nacional (monitorado, prioridade);
create index if not exists idx_importador_nacional_singu_fornecedor_id
  on public.importador_nacional (singu_fornecedor_id)
  where singu_fornecedor_id is not null;
create index if not exists idx_importador_nacional_tenant_id
  on public.importador_nacional (tenant_id);

-- 5. Chave mestra: o cadastro do fornecedor nacional é do Singu.
insert into public.chave_mestra_alvo (tabela, entidade)
values ('public.importador_nacional', 'fornecedor')
on conflict (tabela) do nothing;

-- 6. RLS e políticas (G11: todos da empresa leem; comprador, coordenador e
-- administrador escrevem; só coordenador e administrador cancelam). São cinco
-- políticas: a restritiva de tenant mais as quatro de papel.
alter table public.importador_nacional enable row level security;

drop policy if exists tenant_isolation_importador_nacional on public.importador_nacional;
create policy tenant_isolation_importador_nacional on public.importador_nacional
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists importador_nacional_leitura on public.importador_nacional;
create policy importador_nacional_leitura on public.importador_nacional
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists importador_nacional_insercao on public.importador_nacional;
create policy importador_nacional_insercao on public.importador_nacional
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists importador_nacional_alteracao on public.importador_nacional;
create policy importador_nacional_alteracao on public.importador_nacional
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists importador_nacional_cancelamento on public.importador_nacional;
create policy importador_nacional_cancelamento on public.importador_nacional
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

-- 7. Privilégios.
revoke all on public.importador_nacional from public, anon, authenticated;
grant select, insert, update on public.importador_nacional to authenticated;
grant all on public.importador_nacional to service_role;

-- 8. Prova.
do $prova$
declare
  v_faltando text;
  v_pol      integer;
begin
  select string_agg(item, '; ') into v_faltando
    from (select 'tabela' as item where to_regclass('public.importador_nacional') is null
          union all
          select 'chave_mestra_alvo' where not exists (
            select 1 from public.chave_mestra_alvo
             where tabela = 'public.importador_nacional' and entidade = 'fornecedor')
          union all
          select 'FK em singu_fornecedor_id' where exists (
            select 1 from pg_constraint
             where conrelid = 'public.importador_nacional'::regclass
               and contype = 'f' and conkey @> array[
                 (select attnum from pg_attribute
                   where attrelid = 'public.importador_nacional'::regclass
                     and attname = 'singu_fornecedor_id')])
          union all
          select 'gatilho trg_importador_nacional_updated_at' where not exists (
            select 1 from pg_trigger
             where tgrelid = 'public.importador_nacional'::regclass
               and tgname = 'trg_importador_nacional_updated_at')
          union all
          select 'RLS' where not (
            select relrowsecurity from pg_class where oid = 'public.importador_nacional'::regclass)
          union all
          select 'indice ' || nome from unnest(array[
            'idx_importador_nacional_monitorado_prioridade',
            'idx_importador_nacional_singu_fornecedor_id']) as nome
           where not exists (select 1 from pg_indexes
                              where schemaname = 'public' and tablename = 'importador_nacional'
                                and indexname = nome)
          union all
          select 'restringe ' || nome from unnest(array[
            'uq_importador_nacional_codigo', 'ck_importador_nacional_papel',
            'ck_importador_nacional_prioridade', 'ck_importador_nacional_codigo_formato',
            'ck_importador_nacional_cancelamento']) as nome
           where not exists (select 1 from pg_constraint
                              where conrelid = 'public.importador_nacional'::regclass
                                and conname = nome)
         ) as faltas;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'importador_nacional';
  if v_pol <> 5 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas: ' || v_pol || ' (esperado 5)';
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'importador_nacional'
     and permissive = 'RESTRICTIVE';
  if v_pol <> 1 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'restritiva: ' || v_pol || ' (esperado 1)';
  end if;

  if has_table_privilege('anon', 'public.importador_nacional', 'select')
     or not has_table_privilege('authenticated', 'public.importador_nacional', 'select')
     or not has_table_privilege('authenticated', 'public.importador_nacional', 'insert')
     or has_table_privilege('authenticated', 'public.importador_nacional', 'delete')
     or not has_table_privilege('service_role', 'public.importador_nacional', 'select') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'privilegios';
  end if;

  if v_faltando is not null then
    raise exception 'E095 incompleta: %', v_faltando;
  end if;
end
$prova$;

commit;