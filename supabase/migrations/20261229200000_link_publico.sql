-- ------------------------------------------------------------------
-- E034 — link_publico: acesso sem login a um recurso, por token.
-- O token nunca e gravado: só o HMAC-SHA256 dele com LINK_PUBLICO_PEPPER.
-- Quem cria (E192) calcula o hash; aqui fica o armazenamento e a revogacao.
-- ------------------------------------------------------------------

create table if not exists public.link_publico (
  id                  uuid primary key default gen_random_uuid(),
  tenant_id           uuid not null references public.tenants (id) on delete restrict,
  tipo                text not null,
  entidade_tipo       text not null,
  entidade_id         uuid not null,
  processo_id         uuid,
  token_hash          text not null,
  destinatario_nome   text,
  destinatario_email  text,
  idioma              text not null default 'pt',
  expira_em           timestamptz not null,
  revogado_em         timestamptz,
  revogado_por        uuid,
  acessos             integer not null default 0,
  ultimo_acesso_em    timestamptz,
  created_at          timestamptz not null default now(),
  created_by          uuid,
  updated_at          timestamptz not null default now(),
  updated_by          uuid,
  constraint uq_link_publico_token_hash unique (token_hash),
  constraint ck_link_publico_tipo
    check (tipo in ('cotacao', 'pedido', 'processo', 'despesa')),
  constraint ck_link_publico_entidade_tipo
    check (entidade_tipo in ('rfq_convite', 'pedido_exterior', 'processo_importacao', 'parceiro')),
  constraint ck_link_publico_expira check (expira_em > created_at)
);

comment on table public.link_publico is
  'Acesso sem login a um recurso, por token (E034). Guarda só o hash do token; é criado por criar_link_publico e revogado por revogar_link_publico (E192).';
comment on column public.link_publico.token_hash is
  'HMAC-SHA256 do token com o segredo LINK_PUBLICO_PEPPER do cofre (E029). O token em si nunca é gravado nem recuperável.';
comment on column public.link_publico.processo_id is
  'Despesa de parceiro dentro de um processo. Sem chave estrangeira no contrato.';
comment on column public.link_publico.expira_em is
  'Obrigatório: não existe link sem prazo. Link vigente tem revogado_em nulo e expira_em no futuro.';
comment on column public.link_publico.acessos is
  'Contador incrementado por validar_link_publico (E192), que roda sem usuário na sessão.';

create index if not exists idx_link_publico_entidade on public.link_publico (entidade_tipo, entidade_id);
create index if not exists idx_link_publico_tenant_id on public.link_publico (tenant_id);

drop trigger if exists a_fill_tenant_id on public.link_publico;
create trigger a_fill_tenant_id
  before insert on public.link_publico
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_link_publico_updated_at on public.link_publico;
create trigger trg_link_publico_updated_at
  before update on public.link_publico
  for each row execute function public.comex_marcar_atualizacao();

-- Com usuário na sessão só a revogação muda, e só uma vez. Sem usuário na
-- sessão (a função da E192 conta acesso) o gatilho deixa passar.
create or replace function public.link_publico_proteger_revogacao()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  v_usuario uuid := auth.uid();
begin
  if v_usuario is null then
    return new;
  end if;

  if old.revogado_em is not null then
    raise exception 'Este link já foi revogado e não muda mais.'
      using errcode = '22023';
  end if;

  if new.revogado_em is null then
    return new;
  end if;

  if (to_jsonb(new) - 'revogado_em' - 'revogado_por' - 'updated_at' - 'updated_by')
     <> (to_jsonb(old) - 'revogado_em' - 'revogado_por' - 'updated_at' - 'updated_by') then
    raise exception 'Só a revogação pode ser gravada em um link; crie outro link para mudar prazo ou destinatário.'
      using errcode = '22023';
  end if;

  new.revogado_por := v_usuario;
  return new;
end;
$$;

revoke all on function public.link_publico_proteger_revogacao() from public, anon, authenticated;

drop trigger if exists trg_link_publico_revogacao on public.link_publico;
create trigger trg_link_publico_revogacao
  before update on public.link_publico
  for each row execute function public.link_publico_proteger_revogacao();

alter table public.link_publico enable row level security;

drop policy if exists tenant_isolation_link_publico on public.link_publico;
create policy tenant_isolation_link_publico on public.link_publico
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists link_publico_leitura on public.link_publico;
create policy link_publico_leitura on public.link_publico
  for select to authenticated
  using (
    comex_papel_em(array['coordinator', 'diretor', 'admin']::public.app_role[])
    or created_by = (select auth.uid())
  );

-- Sem politica de escrita: criar e revogar só pela funcao da E192.
revoke all on public.link_publico from anon;
revoke insert, update, delete on public.link_publico from authenticated;
grant select on public.link_publico to authenticated;
grant all on public.link_publico to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols   integer;
  v_pol    integer;
begin
  select count(*) into v_cols
    from information_schema.columns
   where table_schema = 'public' and table_name = 'link_publico';
  if v_cols <> 19 then
    v_falhas := v_falhas || array['E034: colunas: ' || v_cols || ', esperado 19'];
  end if;

  select count(*) into v_pol
    from pg_policies where schemaname = 'public' and tablename = 'link_publico';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E034: politicas: ' || v_pol || ', esperado 2'];
  end if;

  if has_table_privilege('authenticated', 'public.link_publico', 'insert')
     or has_table_privilege('authenticated', 'public.link_publico', 'update')
     or has_table_privilege('authenticated', 'public.link_publico', 'delete')
     or not has_table_privilege('authenticated', 'public.link_publico', 'select') then
    v_falhas := v_falhas || array['E034: privilegios errados (authenticated so le)'];
  end if;
  if has_table_privilege('anon', 'public.link_publico', 'select') then
    v_falhas := v_falhas || array['E034: anon nao pode ler'];
  end if;
  if exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'link_publico'
                and column_name in ('token', 'token_plano')) then
    v_falhas := v_falhas || array['E034: nao pode existir coluna com o token em claro'];
  end if;
  if not exists (select 1 from pg_constraint
                  where conrelid = 'public.link_publico'::regclass
                    and conname = 'uq_link_publico_token_hash') then
    v_falhas := v_falhas || array['E034: token_hash tem de ser unico'];
  end if;
  if not exists (select 1 from pg_trigger
                  where tgrelid = 'public.link_publico'::regclass
                    and tgname = 'trg_link_publico_revogacao') then
    v_falhas := v_falhas || array['E034: falta o gatilho de revogacao'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E034: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
