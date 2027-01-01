-- --------------------------------------------------------------------------
-- E073 - fornecedor_perfil_plataforma.
-- G07 Fornecedores: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- O que o marketplace declara e o que foi auditado de fato. auditada separa
-- 'o site diz que e fabrica' de 'alguem conferiu que e fabrica'.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

-- plataforma_fornecedor e enum na main (20261229080000_marketplace_catalogo).
-- Aqui so se confere que os treze valores do contrato estao la.
do $dom$
declare
  v_falta text[];
begin
  if to_regtype('public.plataforma_fornecedor') is null then
    raise exception 'E073: tipo plataforma_fornecedor nao existe (esperado da E267)'
      using errcode = 'P0002';
  end if;

  select array_agg(v.valor) into v_falta
    from (values ('alibaba'), ('made_in_china'), ('global_sources'), ('dhgate'),
                 ('hktdc'), ('sourcing_hktdc'), ('c1688'), ('chinagoods'),
                 ('indiamart'), ('tradeindia'), ('site_proprio'), ('linkedin'), ('outro')) v(valor)
   where not exists (select 1 from pg_enum e
                      where e.enumtypid = 'public.plataforma_fornecedor'::regtype
                        and e.enumlabel = v.valor);

  if v_falta is not null then
    raise exception 'E073: faltam valores em plataforma_fornecedor: %', array_to_string(v_falta, ', ')
      using errcode = 'P0002';
  end if;
end
$dom$;

create table if not exists public.fornecedor_perfil_plataforma (
  id                           uuid          not null default gen_random_uuid(),
  tenant_id                    uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id                uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  plataforma                   public.plataforma_fornecedor not null,
  url                          text          not null,
  id_externo                   text,
  tipo_empresa_declarado       text,
  auditada                     boolean       not null default false,
  auditora                     text,
  selos                        text[]        not null default '{}',
  anos_na_plataforma           smallint,
  tempo_resposta_h             numeric(5,1),
  nota                         numeric(3,1),
  funcionarios                 integer,
  area_m2                      integer,
  dados                        jsonb         not null default '{}',
  relatorio_auditoria_anexo_id uuid,
  coletado_em                  date          not null,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_fornecedor_perfil_plataforma primary key (id)
);

comment on table public.fornecedor_perfil_plataforma is
  'Perfil do fornecedor em cada marketplace (E073). auditada=true so depois de'
  ' consulta ao site da auditora.';

alter table public.fornecedor_perfil_plataforma drop constraint if exists uq_fornecedor_perfil_plataforma;
alter table public.fornecedor_perfil_plataforma add constraint uq_fornecedor_perfil_plataforma
  unique (fornecedor_id, plataforma);

alter table public.fornecedor_perfil_plataforma drop constraint if exists ck_fornecedor_perfil_plataforma_numeros;
alter table public.fornecedor_perfil_plataforma add constraint ck_fornecedor_perfil_plataforma_numeros
  check ((nota is null or nota between 0 and 5)
     and (tempo_resposta_h is null or tempo_resposta_h >= 0)
     and (anos_na_plataforma is null or anos_na_plataforma >= 0)
     and (funcionarios is null or funcionarios >= 0)
     and (area_m2 is null or area_m2 >= 0));

alter table public.fornecedor_perfil_plataforma drop constraint if exists ck_fornecedor_perfil_plataforma_url;
alter table public.fornecedor_perfil_plataforma add constraint ck_fornecedor_perfil_plataforma_url
  check (url ~* '^https?://');

create index if not exists idx_fornecedor_perfil_plataforma_fornecedor
  on public.fornecedor_perfil_plataforma (fornecedor_id);
create index if not exists idx_fornecedor_perfil_plataforma_tenant_id
  on public.fornecedor_perfil_plataforma (tenant_id);
create index if not exists idx_fornecedor_perfil_plataforma_plataforma
  on public.fornecedor_perfil_plataforma (plataforma);
drop trigger if exists trg_fornecedor_perfil_plataforma_updated_at on public.fornecedor_perfil_plataforma;
create trigger trg_fornecedor_perfil_plataforma_updated_at
  before update on public.fornecedor_perfil_plataforma
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fornecedor_perfil_plataforma enable row level security;

drop policy if exists tenant_isolation_fornecedor_perfil_plataforma on public.fornecedor_perfil_plataforma;
create policy tenant_isolation_fornecedor_perfil_plataforma on public.fornecedor_perfil_plataforma
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_perfil_plataforma_leitura on public.fornecedor_perfil_plataforma;
create policy fornecedor_perfil_plataforma_leitura on public.fornecedor_perfil_plataforma
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_perfil_plataforma_insercao on public.fornecedor_perfil_plataforma;
create policy fornecedor_perfil_plataforma_insercao on public.fornecedor_perfil_plataforma
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_perfil_plataforma_alteracao on public.fornecedor_perfil_plataforma;
create policy fornecedor_perfil_plataforma_alteracao on public.fornecedor_perfil_plataforma
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_perfil_plataforma_cancelamento on public.fornecedor_perfil_plataforma;
create policy fornecedor_perfil_plataforma_cancelamento on public.fornecedor_perfil_plataforma
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.fornecedor_perfil_plataforma from public, anon, authenticated;
grant select, insert, update on public.fornecedor_perfil_plataforma to authenticated;
grant all on public.fornecedor_perfil_plataforma to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  t        text;
  v_n      integer;
  v_pol    integer;
begin
  foreach t in array array['fornecedor_perfil_plataforma'] loop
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
    raise exception 'E073: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
