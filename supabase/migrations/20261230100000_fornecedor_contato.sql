-- --------------------------------------------------------------------------
-- E072 - fornecedor_contato.
-- G07 Fornecedores: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Quem responde do lado do fornecedor no exterior. wechat_id e o canal que
-- realmente funciona na China; idioma e fuso evitam responder na madrugada errada.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.fornecedor_contato (
  id              uuid          not null default gen_random_uuid(),
  tenant_id       uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id   uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  nome            text          not null,
  cargo           text,
  email           text,
  telefone        text,
  whatsapp        text,
  wechat_id       text,
  plataforma_id   text,
  idioma          text          not null default 'en',
  fuso_horario    text          not null default 'Asia/Shanghai',
  principal       boolean       not null default false,
  ativo           boolean       not null default true,
  observacao      text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_fornecedor_contato primary key (id)
);

comment on table public.fornecedor_contato is
  'Contato do fornecedor no exterior (E072). assistente cria, como diz G07.';
comment on column public.fornecedor_contato.wechat_id is
  'Canal mais usado na China; vazio para fornecedores de fora.';

alter table public.fornecedor_contato drop constraint if exists ck_fornecedor_contato_email;
alter table public.fornecedor_contato add constraint ck_fornecedor_contato_email
  check (email is null or email ~ '^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$');

create index if not exists idx_fornecedor_contato_fornecedor
  on public.fornecedor_contato (fornecedor_id);
create index if not exists idx_fornecedor_contato_tenant_id
  on public.fornecedor_contato (tenant_id);
create unique index if not exists uq_fornecedor_contato_principal
  on public.fornecedor_contato (fornecedor_id) where principal and ativo and cancelado_em is null;
drop trigger if exists trg_fornecedor_contato_updated_at on public.fornecedor_contato;
create trigger trg_fornecedor_contato_updated_at
  before update on public.fornecedor_contato
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fornecedor_contato enable row level security;

drop policy if exists tenant_isolation_fornecedor_contato on public.fornecedor_contato;
create policy tenant_isolation_fornecedor_contato on public.fornecedor_contato
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_contato_leitura on public.fornecedor_contato;
create policy fornecedor_contato_leitura on public.fornecedor_contato
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_contato_insercao on public.fornecedor_contato;
create policy fornecedor_contato_insercao on public.fornecedor_contato
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_contato_alteracao on public.fornecedor_contato;
create policy fornecedor_contato_alteracao on public.fornecedor_contato
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_contato_cancelamento on public.fornecedor_contato;
create policy fornecedor_contato_cancelamento on public.fornecedor_contato
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.fornecedor_contato from public, anon, authenticated;
grant select, insert, update on public.fornecedor_contato to authenticated;
grant all on public.fornecedor_contato to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  t        text;
  v_n      integer;
  v_pol    integer;
begin
  foreach t in array array['fornecedor_contato'] loop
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
    raise exception 'E072: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
