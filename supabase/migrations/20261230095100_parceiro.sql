-- --------------------------------------------------------------------------
-- E063 - parceiro.
-- G04 Parceiros: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Prestadores da cadeia: despachante, agente de carga, trading, transportadora,
-- armador, cia aerea, courier, seguradora, banco, corretora, inspetora, laboratorio,
-- certificadora, armazem, terminal, consultoria, contador. O armador traz o codigo
-- SCAC e os prefixos de conteiner que o rastreio usa para achar o dono da carga.
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'tipo_parceiro') then
    create domain public.tipo_parceiro as text;
  end if;
end
$dom$;
alter domain public.tipo_parceiro drop constraint if exists ck_tipo_parceiro_valor;
alter domain public.tipo_parceiro add constraint ck_tipo_parceiro_valor
  check (value in ('despachante', 'agente_carga', 'trading', 'transportadora', 'armador',
                   'cia_aerea', 'courier', 'seguradora', 'banco', 'corretora_cambio',
                   'inspetora', 'laboratorio', 'certificadora', 'armazem', 'terminal',
                   'consultoria', 'contador'));

create table if not exists public.parceiro (
  id                      uuid          not null default gen_random_uuid(),
  tenant_id               uuid          not null references public.tenants (id) on delete restrict,
  tipo                    text          not null,
  razao_social            text          not null,
  nome_fantasia           text,
  documento               text,
  cnpj                    text,
  singu_fornecedor_id     uuid,
  singu_transportadora_id uuid,
  pais_id                 uuid          references public.pais (id) on delete restrict,
  uf_id                   uuid          references public.uf (id) on delete restrict,
  cidade                  text,
  endereco                text,
  site                    text,
  scac                    text,
  prefixos_conteiner      text[]        not null default '{}',
  iata                    text,
  atende_locais           uuid[]        not null default '{}',
  nota                    numeric(3,1),
  condicoes_md            text,
  observacao              text,
  ativo                   boolean       not null default true,
  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,
  constraint pk_parceiro primary key (id)
);

comment on table public.parceiro is
  'Prestador de servico da cadeia de importacao (E063). Um armador e uma corretora'
  ' de cambio sao parceiros de tipos diferentes.';

alter table public.parceiro drop constraint if exists ck_parceiro_nota;
alter table public.parceiro add constraint ck_parceiro_nota
  check (nota is null or (nota >= 0 and nota <= 5));

alter table public.parceiro drop constraint if exists ck_parceiro_documento;
alter table public.parceiro add constraint ck_parceiro_documento
  check (cnpj is null or public.validar_cnpj(cnpj));

create index if not exists idx_parceiro_tipo_ativo on public.parceiro (tipo, ativo);
create index if not exists idx_parceiro_tenant_id on public.parceiro (tenant_id);
create index if not exists idx_parceiro_cnpj on public.parceiro (cnpj) where cnpj is not null;
create index if not exists idx_parceiro_scac on public.parceiro (scac) where scac is not null;

drop trigger if exists trg_parceiro_updated_at on public.parceiro;
create trigger trg_parceiro_updated_at
  before update on public.parceiro
  for each row execute function public.comex_marcar_atualizacao();

alter table public.parceiro enable row level security;

drop policy if exists tenant_isolation_parceiro on public.parceiro;
create policy tenant_isolation_parceiro on public.parceiro
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_leitura on public.parceiro;
create policy parceiro_leitura on public.parceiro
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_insercao on public.parceiro;
create policy parceiro_insercao on public.parceiro
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_alteracao on public.parceiro;
create policy parceiro_alteracao on public.parceiro
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_cancelamento on public.parceiro;
create policy parceiro_cancelamento on public.parceiro
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.parceiro from public, anon, authenticated;
grant select, insert, update on public.parceiro to authenticated;
grant all on public.parceiro to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
begin
  if to_regclass('public.parceiro') is null then
    v_falhas := v_falhas || array['tabela parceiro ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'parceiro'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_parceiro_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'parceiro';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.parceiro'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.parceiro', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E063: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

-- A E062 nao pode apontar para parceiro porque a tabela ainda nao existia.
-- A chave entra agora, no mesmo commit que cria o destino.
alter table public.empresa_habilitacao drop constraint if exists fk_empresa_habilitacao_parceiro;
alter table public.empresa_habilitacao add constraint fk_empresa_habilitacao_parceiro
  foreign key (parceiro_id) references public.parceiro (id)
  on delete restrict deferrable initially immediate;

do $fk$
begin
  if not exists (select 1 from pg_constraint
                  where conname = 'fk_empresa_habilitacao_parceiro'
                    and conrelid = 'public.empresa_habilitacao'::regclass) then
    raise exception 'E063: a chave de empresa_habilitacao para parceiro nao foi criada';
  end if;
  -- fks_tardias: a chave nasce diferida, para o ciclo habilitacao -> parceiro
  -- poder gravar o vinculo depois, dentro da mesma transacao.
  if not exists (select 1 from pg_constraint
                  where conname = 'fk_empresa_habilitacao_parceiro'
                    and conrelid = 'public.empresa_habilitacao'::regclass
                    and condeferrable) then
    raise exception 'E063: a chave com parceiro nao e diferivel (deferrable)';
  end if;
end
$fk$;
