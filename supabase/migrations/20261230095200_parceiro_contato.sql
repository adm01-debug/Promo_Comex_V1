-- --------------------------------------------------------------------------
-- E064 - parceiro_contato.
-- G04 Parceiros: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Quem responder do lado do parceiro. O contato externo com recebe_alertas
-- recebe aviso sem login, pelos canais que o Zapp entrega.
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.parceiro_contato (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  parceiro_id         uuid          not null references public.parceiro (id) on delete cascade,
  nome                text          not null,
  cargo               text,
  email               text,
  telefone            text,
  whatsapp            text,
  idioma              text          not null default 'pt',
  principal           boolean       not null default false,
  recebe_alertas      boolean       not null default false,
  papeis_alerta       text[]        not null default '{}',
  ativo               boolean       not null default true,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_parceiro_contato primary key (id)
);

comment on table public.parceiro_contato is
  'Pessoa de contato do parceiro (E064). recebe_alertas liga o aviso sem login.';
comment on column public.parceiro_contato.email is
  'Contato comercial do parceiro, nunca pessoa fisica consumidora.';

alter table public.parceiro_contato drop constraint if exists ck_parceiro_contato_email;
alter table public.parceiro_contato add constraint ck_parceiro_contato_email
  check (email is null or email ~ '^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$');

create index if not exists idx_parceiro_contato_parceiro_id
  on public.parceiro_contato (parceiro_id);
create index if not exists idx_parceiro_contato_tenant_id
  on public.parceiro_contato (tenant_id);
-- So um principal por parceiro.
create unique index if not exists uq_parceiro_contato_principal
  on public.parceiro_contato (parceiro_id) where principal and cancelado_em is null;

drop trigger if exists trg_parceiro_contato_updated_at on public.parceiro_contato;
create trigger trg_parceiro_contato_updated_at
  before update on public.parceiro_contato
  for each row execute function public.comex_marcar_atualizacao();

alter table public.parceiro_contato enable row level security;

drop policy if exists tenant_isolation_parceiro_contato on public.parceiro_contato;
create policy tenant_isolation_parceiro_contato on public.parceiro_contato
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_contato_leitura on public.parceiro_contato;
create policy parceiro_contato_leitura on public.parceiro_contato
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_contato_insercao on public.parceiro_contato;
create policy parceiro_contato_insercao on public.parceiro_contato
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_contato_alteracao on public.parceiro_contato;
create policy parceiro_contato_alteracao on public.parceiro_contato
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_contato_cancelamento on public.parceiro_contato;
create policy parceiro_contato_cancelamento on public.parceiro_contato
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.parceiro_contato from public, anon, authenticated;
grant select, insert, update on public.parceiro_contato to authenticated;
grant all on public.parceiro_contato to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.parceiro_contato') is null then
    v_falhas := v_falhas || array['tabela parceiro_contato ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'parceiro_contato'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_parceiro_contato_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'parceiro_contato';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.parceiro_contato'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.parceiro_contato', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E064: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
