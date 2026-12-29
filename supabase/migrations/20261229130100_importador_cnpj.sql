-- E096 — importador_cnpj: todos os CNPJs de um importador nacional.
--
-- Um importador opera com vários CNPJs, inclusive de sócios diferentes
-- (matriz, filiais e empresas ligadas ao grupo). O CNPJ é único no sistema
-- inteiro: um CNPJ pertence a um só importador.
--
-- Decisões desta etapa:
--   D-45  `cnpj` guarda 14 posições sem ponto, barra nem traço, em maiúsculas,
--         aceitando letra nas doze primeiras (CNPJ alfanumérico, IN RFB
--         2.229/2024); o dígito verificador é o mesmo `validar_cnpj` da E061.
--   D-46  CNPJ do tipo `ligada` exige `vinculo_evidencia`: a empresa de outro
--         sócio só entra no grupo dizendo o que a liga (endereço, telefone,
--         sócio em comum).

begin;

-- 1. Tabela.
create table if not exists public.importador_cnpj (
  id                   uuid          not null default gen_random_uuid(),
  tenant_id            uuid          not null references public.tenants (id) on delete restrict,
  importador_id        uuid          not null references public.importador_nacional (id) on delete restrict,
  cnpj                 text          not null,
  tipo                 text          not null,
  razao_social         text,
  nome_fantasia        text,
  uf_id                uuid          references public.uf (id) on delete restrict,
  cidade               text,
  endereco             text,
  data_abertura        date,
  situacao_cadastral   text,
  cnae_principal       text,
  radar_situacao       text,
  radar_modalidade     text,
  radar_consultado_em  date,
  vinculo_evidencia    text,
  consultado_em        timestamptz,
  fonte_id             uuid          references public.fonte_dados (id) on delete restrict,
  cancelado_em         timestamptz,
  cancelado_por        uuid,
  motivo_cancelamento  text,
  created_at           timestamptz   not null default now(),
  updated_at           timestamptz   not null default now(),
  created_by           uuid          default auth.uid(),
  updated_by           uuid,
  constraint pk_importador_cnpj primary key (id)
);

comment on table public.importador_cnpj is
  'Todos os CNPJs de um importador nacional (matriz, filiais e empresas ligadas), enriquecidos pela consulta pública de CNPJ.';
comment on column public.importador_cnpj.tenant_id is 'Coluna padrão de isolamento entre empresas.';
comment on column public.importador_cnpj.importador_id is 'Importador nacional a que o CNPJ pertence.';
comment on column public.importador_cnpj.cnpj is
  'CNPJ de 14 posições sem ponto, barra nem traço, em maiúsculas; aceita alfanumérico. Quem formata para mostrar é a tela.';
comment on column public.importador_cnpj.tipo is
  'Papel do CNPJ dentro do grupo: matriz, filial ou ligada (empresa de outro sócio ligada ao grupo).';
comment on column public.importador_cnpj.razao_social is
  'Razão social como consta no CNPJ, preenchida pelo conector de CNPJ (E241).';
comment on column public.importador_cnpj.nome_fantasia is 'Nome fantasia.';
comment on column public.importador_cnpj.uf_id is 'Unidade da federação do estabelecimento.';
comment on column public.importador_cnpj.cidade is 'Cidade do estabelecimento.';
comment on column public.importador_cnpj.endereco is 'Endereço do estabelecimento.';
comment on column public.importador_cnpj.data_abertura is 'Data de abertura do CNPJ.';
comment on column public.importador_cnpj.situacao_cadastral is 'Situação cadastral na Receita.';
comment on column public.importador_cnpj.cnae_principal is 'CNAE principal do estabelecimento.';
comment on column public.importador_cnpj.radar_situacao is
  'Resultado da consulta pública de habilitação no RADAR, como veio da fonte.';
comment on column public.importador_cnpj.radar_modalidade is
  'Modalidade de habilitação no RADAR, como veio da fonte: expressa, limitada ou ilimitada.';
comment on column public.importador_cnpj.radar_consultado_em is 'Data da última consulta pública de habilitação.';
comment on column public.importador_cnpj.vinculo_evidencia is
  'Por que o CNPJ foi ligado ao grupo (endereço, telefone ou sócio em comum). Obrigatório quando tipo é ligada.';
comment on column public.importador_cnpj.consultado_em is 'Momento da última consulta de CNPJ.';
comment on column public.importador_cnpj.fonte_id is 'Fonte que trouxe ou atualizou o cadastro.';
comment on column public.importador_cnpj.cancelado_em is 'Momento do cancelamento do vínculo.';
comment on column public.importador_cnpj.cancelado_por is 'Quem cancelou o vínculo.';
comment on column public.importador_cnpj.motivo_cancelamento is
  'Motivo do cancelamento, obrigatório quando há cancelado_em.';
comment on column public.importador_cnpj.created_at is 'Momento da criação da linha.';
comment on column public.importador_cnpj.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.importador_cnpj.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.importador_cnpj.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

-- 2. Unicidade e domínio.
alter table public.importador_cnpj drop constraint if exists uq_importador_cnpj_cnpj;
alter table public.importador_cnpj add constraint uq_importador_cnpj_cnpj unique (cnpj);

alter table public.importador_cnpj drop constraint if exists ck_importador_cnpj_tipo;
alter table public.importador_cnpj add constraint ck_importador_cnpj_tipo
  check (tipo in ('matriz', 'filial', 'ligada'));

-- 3. Regras.
alter table public.importador_cnpj drop constraint if exists ck_importador_cnpj_formato;
alter table public.importador_cnpj add constraint ck_importador_cnpj_formato
  check (cnpj ~ '^[0-9A-Z]{12}[0-9]{2}$');

alter table public.importador_cnpj drop constraint if exists ck_importador_cnpj_digitos;
alter table public.importador_cnpj add constraint ck_importador_cnpj_digitos
  check (public.validar_cnpj(cnpj));

alter table public.importador_cnpj drop constraint if exists ck_importador_cnpj_vinculo;
alter table public.importador_cnpj add constraint ck_importador_cnpj_vinculo
  check (tipo <> 'ligada' or btrim(coalesce(vinculo_evidencia, '')) <> '');

alter table public.importador_cnpj drop constraint if exists ck_importador_cnpj_cancelamento;
alter table public.importador_cnpj add constraint ck_importador_cnpj_cancelamento
  check (cancelado_em is null or btrim(coalesce(motivo_cancelamento, '')) <> '');

-- 4. Gatilhos padrão.
drop trigger if exists trg_importador_cnpj_updated_at on public.importador_cnpj;
create trigger trg_importador_cnpj_updated_at
  before update on public.importador_cnpj
  for each row execute function public.comex_marcar_atualizacao();

-- 5. Índices.
create index if not exists idx_importador_cnpj_importador_id
  on public.importador_cnpj (importador_id);
create index if not exists idx_importador_cnpj_tenant_id
  on public.importador_cnpj (tenant_id);
create index if not exists idx_importador_cnpj_fonte_id
  on public.importador_cnpj (fonte_id)
  where fonte_id is not null;

-- 6. RLS e políticas (G11: todos da empresa leem; comprador, coordenador e
-- administrador escrevem; só coordenador e administrador cancelam).
alter table public.importador_cnpj enable row level security;

drop policy if exists tenant_isolation_importador_cnpj on public.importador_cnpj;
create policy tenant_isolation_importador_cnpj on public.importador_cnpj
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists importador_cnpj_leitura on public.importador_cnpj;
create policy importador_cnpj_leitura on public.importador_cnpj
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists importador_cnpj_insercao on public.importador_cnpj;
create policy importador_cnpj_insercao on public.importador_cnpj
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists importador_cnpj_alteracao on public.importador_cnpj;
create policy importador_cnpj_alteracao on public.importador_cnpj
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists importador_cnpj_cancelamento on public.importador_cnpj;
create policy importador_cnpj_cancelamento on public.importador_cnpj
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

-- 7. Privilégios.
revoke all on public.importador_cnpj from public, anon, authenticated;
grant select, insert, update on public.importador_cnpj to authenticated;
grant all on public.importador_cnpj to service_role;

-- 8. Prova.
do $prova$
declare
  v_faltando text;
  v_pol      integer;
begin
  select string_agg(item, '; ') into v_faltando
    from (select 'tabela' as item where to_regclass('public.importador_cnpj') is null
          union all
          select 'gatilho trg_importador_cnpj_updated_at' where not exists (
            select 1 from pg_trigger
             where tgrelid = 'public.importador_cnpj'::regclass
               and tgname = 'trg_importador_cnpj_updated_at')
          union all
          select 'RLS' where not (
            select relrowsecurity from pg_class where oid = 'public.importador_cnpj'::regclass)
          union all
          select 'indice ' || nome from unnest(array[
            'idx_importador_cnpj_importador_id']) as nome
           where not exists (select 1 from pg_indexes
                              where schemaname = 'public' and tablename = 'importador_cnpj'
                                and indexname = nome)
          union all
          select 'restringe ' || nome from unnest(array[
            'uq_importador_cnpj_cnpj', 'ck_importador_cnpj_tipo',
            'ck_importador_cnpj_formato', 'ck_importador_cnpj_digitos',
            'ck_importador_cnpj_vinculo', 'ck_importador_cnpj_cancelamento']) as nome
           where not exists (select 1 from pg_constraint
                              where conrelid = 'public.importador_cnpj'::regclass
                                and conname = nome)
          union all
          select 'FK ' || nome from unnest(array[
            'importador_cnpj_importador_id_fkey', 'importador_cnpj_uf_id_fkey',
            'importador_cnpj_fonte_id_fkey']) as nome
           where not exists (select 1 from pg_constraint
                              where conrelid = 'public.importador_cnpj'::regclass
                                and conname = nome)
         ) as faltas;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'importador_cnpj';
  if v_pol <> 5 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas: ' || v_pol || ' (esperado 5)';
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'importador_cnpj'
     and permissive = 'RESTRICTIVE';
  if v_pol <> 1 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'restritiva: ' || v_pol || ' (esperado 1)';
  end if;

  if has_table_privilege('anon', 'public.importador_cnpj', 'select')
     or not has_table_privilege('authenticated', 'public.importador_cnpj', 'select')
     or not has_table_privilege('authenticated', 'public.importador_cnpj', 'insert')
     or has_table_privilege('authenticated', 'public.importador_cnpj', 'delete')
     or not has_table_privilege('service_role', 'public.importador_cnpj', 'select') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'privilegios';
  end if;

  if v_faltando is not null then
    raise exception 'E096 incompleta: %', v_faltando;
  end if;
end
$prova$;

commit;