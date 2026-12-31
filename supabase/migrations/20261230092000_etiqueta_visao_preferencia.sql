-- --------------------------------------------------------------------------
-- E037 - etiqueta, etiqueta_vinculo, visao_salva e preferencia_usuario.
-- Etiqueta: marcacao livre do usuario (G10, modelos e configuracao).
-- Visao salva e preferencia: dado pessoal (G25) - cada um ve e altera o seu;
-- visao compartilhada e lida por todos da empresa.
-- Contrato: plano/contrato/dados_01_base_e_transversais.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

begin;

create table if not exists public.etiqueta (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants (id) on delete restrict,
  nome        text not null,
  cor         text not null,
  escopo      text not null default 'geral',
  created_at  timestamptz not null default now(),
  created_by  uuid,
  updated_at  timestamptz not null default now(),
  updated_by  uuid,
  cancelado_em timestamptz,
  cancelado_por uuid,
  motivo_cancelamento text,
  constraint uq_etiqueta_escopo_nome unique (tenant_id, escopo, nome),
  constraint ck_etiqueta_escopo
    check (escopo in ('processo', 'fornecedor', 'produto', 'geral')),
  constraint ck_etiqueta_cor check (cor ~ '^#[0-9A-Fa-f]{6}$'),
  constraint ck_etiqueta_nome check (btrim(nome) <> '')
);

comment on table public.etiqueta is
  'Etiqueta de marcacao com escopo e cor (E037). Nome unico por empresa e escopo; cancelar preenche cancelado_em.';
comment on column public.etiqueta.cor is
  'Cor em hexadecimal (#RRGGBB), a mesma que o componente do front espera.';

create index if not exists idx_etiqueta_tenant_id on public.etiqueta (tenant_id);

drop trigger if exists a_fill_tenant_id on public.etiqueta;
drop trigger if exists a_fill_tenant_id on public.etiqueta;
create trigger a_fill_tenant_id
  before insert on public.etiqueta
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_etiqueta_updated_at on public.etiqueta;
drop trigger if exists trg_etiqueta_updated_at on public.etiqueta;
create trigger trg_etiqueta_updated_at
  before update on public.etiqueta
  for each row execute function public.comex_marcar_atualizacao();

create table if not exists public.etiqueta_vinculo (
  id            uuid primary key default gen_random_uuid(),
  tenant_id     uuid not null references public.tenants (id) on delete restrict,
  etiqueta_id   uuid not null references public.etiqueta (id) on delete cascade,
  entidade_tipo text not null,
  entidade_id   uuid not null,
  created_at    timestamptz not null default now(),
  created_by    uuid,
  constraint uq_etiqueta_vinculo unique (etiqueta_id, entidade_tipo, entidade_id)
);

comment on table public.etiqueta_vinculo is
  'Prende a etiqueta a qualquer entidade (E037). Tirar a etiqueta e DELETE, o unico DELETE permitido do G24.';

create index if not exists idx_etiqueta_vinculo_entidade on public.etiqueta_vinculo (entidade_tipo, entidade_id);
create index if not exists idx_etiqueta_vinculo_tenant_id on public.etiqueta_vinculo (tenant_id);

drop trigger if exists a_fill_tenant_id on public.etiqueta_vinculo;
drop trigger if exists a_fill_tenant_id on public.etiqueta_vinculo;
create trigger a_fill_tenant_id
  before insert on public.etiqueta_vinculo
  for each row execute function public.fill_tenant_id_from_profile();

-- Um vinculo so pode usar etiqueta da mesma empresa.
create or replace function public.etiqueta_vinculo_conferir_empresa()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_tenant uuid;
begin
  select tenant_id into v_tenant from public.etiqueta where id = new.etiqueta_id;

  if v_tenant is distinct from new.tenant_id then
    raise exception 'CX040: a etiqueta e de outra empresa.'
      using errcode = '22023';
  end if;

  return new;
end;
$$;

revoke all on function public.etiqueta_vinculo_conferir_empresa() from public, anon, authenticated;

drop trigger if exists trg_etiqueta_vinculo_empresa on public.etiqueta_vinculo;
drop trigger if exists trg_etiqueta_vinculo_empresa on public.etiqueta_vinculo;
create trigger trg_etiqueta_vinculo_empresa
  before insert or update on public.etiqueta_vinculo
  for each row execute function public.etiqueta_vinculo_conferir_empresa();

alter table public.etiqueta enable row level security;

drop policy if exists tenant_isolation_etiqueta on public.etiqueta;
drop policy if exists tenant_isolation_etiqueta on public.etiqueta;
create policy tenant_isolation_etiqueta on public.etiqueta
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G10: todos da empresa leem; coordinator e admin criam e alteram; admin
-- cancela (o cancelamento e UPDATE de cancelado_em, nao DELETE).
drop policy if exists etiqueta_leitura on public.etiqueta;
drop policy if exists etiqueta_leitura on public.etiqueta;
create policy etiqueta_leitura on public.etiqueta
  for select to authenticated
  using (true);

drop policy if exists etiqueta_criacao on public.etiqueta;
drop policy if exists etiqueta_criacao on public.etiqueta;
create policy etiqueta_criacao on public.etiqueta
  for insert to authenticated
  with check (comex_papel_em(array['coordinator', 'admin']::public.app_role[]));

drop policy if exists etiqueta_alteracao on public.etiqueta;
drop policy if exists etiqueta_alteracao on public.etiqueta;
create policy etiqueta_alteracao on public.etiqueta
  for update to authenticated
  using (comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
  with check (comex_papel_em(array['coordinator', 'admin']::public.app_role[]));

grant select, insert, update on public.etiqueta to authenticated;
revoke all on public.etiqueta from anon;
grant all on public.etiqueta to service_role;

alter table public.etiqueta_vinculo enable row level security;

drop policy if exists tenant_isolation_etiqueta_vinculo on public.etiqueta_vinculo;
drop policy if exists tenant_isolation_etiqueta_vinculo on public.etiqueta_vinculo;
create policy tenant_isolation_etiqueta_vinculo on public.etiqueta_vinculo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists etiqueta_vinculo_leitura on public.etiqueta_vinculo;
drop policy if exists etiqueta_vinculo_leitura on public.etiqueta_vinculo;
create policy etiqueta_vinculo_leitura on public.etiqueta_vinculo
  for select to authenticated
  using (true);

drop policy if exists etiqueta_vinculo_criacao on public.etiqueta_vinculo;
drop policy if exists etiqueta_vinculo_criacao on public.etiqueta_vinculo;
create policy etiqueta_vinculo_criacao on public.etiqueta_vinculo
  for insert to authenticated
  with check (comex_papel_em(array['buyer', 'coordinator', 'diretor', 'admin', 'assistente']::public.app_role[]));

drop policy if exists etiqueta_vinculo_retirada on public.etiqueta_vinculo;
drop policy if exists etiqueta_vinculo_retirada on public.etiqueta_vinculo;
create policy etiqueta_vinculo_retirada on public.etiqueta_vinculo
  for delete to authenticated
  using (comex_papel_em(array['buyer', 'coordinator', 'diretor', 'admin', 'assistente']::public.app_role[]));

grant select, insert, delete on public.etiqueta_vinculo to authenticated;
revoke all on public.etiqueta_vinculo from anon;
grant all on public.etiqueta_vinculo to service_role;

-- --------------------------------------------------------------------------

create table if not exists public.visao_salva (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants (id) on delete restrict,
  usuario_id  uuid not null,
  tela        text not null,
  nome        text not null,
  filtros     jsonb not null default '{}',
  colunas     jsonb not null default '[]',
  ordenacao   jsonb not null default '[]',
  agrupamento text,
  padrao      boolean not null default false,
  compartilhada boolean not null default false,
  created_at  timestamptz not null default now(),
  created_by  uuid,
  updated_at  timestamptz not null default now(),
  updated_by  uuid,
  constraint uq_visao_salva_nome unique (tenant_id, usuario_id, tela, nome),
  constraint ck_visao_salva_tela check (btrim(tela) <> ''),
  constraint ck_visao_salva_filtros check (jsonb_typeof(filtros) = 'object'),
  constraint ck_visao_salva_colunas check (jsonb_typeof(colunas) = 'array'),
  constraint ck_visao_salva_ordenacao check (jsonb_typeof(ordenacao) = 'array')
);

comment on table public.visao_salva is
  'Filtros, colunas e ordenacao salvos de uma tela (E037). Do usuario; compartilhada, o resto da empresa le.';

create index if not exists idx_visao_salva_usuario on public.visao_salva (usuario_id, tela);
create index if not exists idx_visao_salva_tenant_id on public.visao_salva (tenant_id);

drop trigger if exists a_fill_tenant_id on public.visao_salva;
drop trigger if exists a_fill_tenant_id on public.visao_salva;
create trigger a_fill_tenant_id
  before insert on public.visao_salva
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_visao_salva_updated_at on public.visao_salva;
drop trigger if exists trg_visao_salva_updated_at on public.visao_salva;
create trigger trg_visao_salva_updated_at
  before update on public.visao_salva
  for each row execute function public.comex_marcar_atualizacao();

-- Padrao e um so por usuario e tela: marcar uma desmarca a anterior.
create or replace function public.visao_salva_unica_padrao()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.padrao then
    update public.visao_salva
       set padrao = false
     where usuario_id = new.usuario_id
       and tela = new.tela
       and id <> new.id
       and padrao;
  end if;

  return new;
end;
$$;

revoke all on function public.visao_salva_unica_padrao() from public, anon, authenticated;

drop trigger if exists trg_visao_salva_unica_padrao on public.visao_salva;
drop trigger if exists trg_visao_salva_unica_padrao on public.visao_salva;
create trigger trg_visao_salva_unica_padrao
  before insert or update of padrao on public.visao_salva
  for each row execute function public.visao_salva_unica_padrao();

alter table public.visao_salva enable row level security;

drop policy if exists tenant_isolation_visao_salva on public.visao_salva;
drop policy if exists tenant_isolation_visao_salva on public.visao_salva;
create policy tenant_isolation_visao_salva on public.visao_salva
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G25: cada um ve as suas e as compartilhadas; so altera as suas.
drop policy if exists visao_salva_leitura on public.visao_salva;
drop policy if exists visao_salva_leitura on public.visao_salva;
create policy visao_salva_leitura on public.visao_salva
  for select to authenticated
  using (usuario_id = (select auth.uid()) or compartilhada);

drop policy if exists visao_salva_criacao on public.visao_salva;
drop policy if exists visao_salva_criacao on public.visao_salva;
create policy visao_salva_criacao on public.visao_salva
  for insert to authenticated
  with check (usuario_id = (select auth.uid()));

drop policy if exists visao_salva_alteracao on public.visao_salva;
drop policy if exists visao_salva_alteracao on public.visao_salva;
create policy visao_salva_alteracao on public.visao_salva
  for update to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

-- DELETE fisico permitido no G25 para visao salva.
drop policy if exists visao_salva_exclusao on public.visao_salva;
drop policy if exists visao_salva_exclusao on public.visao_salva;
create policy visao_salva_exclusao on public.visao_salva
  for delete to authenticated
  using (usuario_id = (select auth.uid()));

grant select, insert, update, delete on public.visao_salva to authenticated;
revoke all on public.visao_salva from anon;
grant all on public.visao_salva to service_role;

-- --------------------------------------------------------------------------

create table if not exists public.preferencia_usuario (
  id         uuid primary key default gen_random_uuid(),
  tenant_id  uuid not null references public.tenants (id) on delete restrict,
  usuario_id uuid not null,
  chave      text not null,
  valor      jsonb not null,
  created_at timestamptz not null default now(),
  created_by uuid,
  updated_at timestamptz not null default now(),
  updated_by uuid,
  constraint uq_preferencia_usuario_chave unique (usuario_id, chave),
  constraint ck_preferencia_usuario_chave check (btrim(chave) <> '')
);

comment on table public.preferencia_usuario is
  'Preferencia do usuario por chave (E037): tema, densidade, visao inicial, resumo_diario_hora. Cada um ve e altera so a sua.';

create index if not exists idx_preferencia_usuario_tenant_id on public.preferencia_usuario (tenant_id);

drop trigger if exists a_fill_tenant_id on public.preferencia_usuario;
drop trigger if exists a_fill_tenant_id on public.preferencia_usuario;
create trigger a_fill_tenant_id
  before insert on public.preferencia_usuario
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_preferencia_usuario_updated_at on public.preferencia_usuario;
drop trigger if exists trg_preferencia_usuario_updated_at on public.preferencia_usuario;
create trigger trg_preferencia_usuario_updated_at
  before update on public.preferencia_usuario
  for each row execute function public.comex_marcar_atualizacao();

alter table public.preferencia_usuario enable row level security;

drop policy if exists tenant_isolation_preferencia_usuario on public.preferencia_usuario;
drop policy if exists tenant_isolation_preferencia_usuario on public.preferencia_usuario;
create policy tenant_isolation_preferencia_usuario on public.preferencia_usuario
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G25: so o proprio usuario, nas quatro operacoes.
drop policy if exists preferencia_usuario_do_dono on public.preferencia_usuario;
drop policy if exists preferencia_usuario_do_dono on public.preferencia_usuario;
create policy preferencia_usuario_do_dono on public.preferencia_usuario
  for all to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

grant select, insert, update, delete on public.preferencia_usuario to authenticated;
revoke all on public.preferencia_usuario from anon;
grant all on public.preferencia_usuario to service_role;

-- Leitura/gravacao de preferencia pelo front, com o valor padrao quando nao
-- existe. Uma chamada por tela, em vez de duas.
create or replace function public.preferencia_do_usuario(p_chave text, p_padrao jsonb default null)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select coalesce(
    (select valor from public.preferencia_usuario
      where usuario_id = (select auth.uid())
        and chave = p_chave),
    p_padrao
  );
$$;

comment on function public.preferencia_do_usuario(text, jsonb) is
  'Preferencia do usuario da sessao para a chave (E037); p_padrao quando nao existe.';

revoke all on function public.preferencia_do_usuario(text, jsonb) from public, anon;
grant execute on function public.preferencia_do_usuario(text, jsonb) to authenticated;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_tenant uuid;
  v_ok     boolean := false;
begin
  select count(*) into v_n
    from information_schema.tables
   where table_schema = 'public'
     and table_name in ('etiqueta', 'etiqueta_vinculo', 'visao_salva', 'preferencia_usuario');
  if v_n <> 4 then
    v_falhas := v_falhas || array['E037: tabelas: ' || v_n || ', esperado 4'];
  end if;

  select count(*) into v_n from pg_policies
   where schemaname = 'public'
     and tablename in ('etiqueta', 'etiqueta_vinculo', 'visao_salva', 'preferencia_usuario');
  if v_n <> 15 then
    v_falhas := v_falhas || array['E037: politicas: ' || v_n || ', esperado 15'];
  end if;

  -- G10: a etiqueta nao tem politica permisiva de DELETE; cancelar e UPDATE.
  -- (As ALL restrictive sao o isolamento de empresa, nao concedem nada.)
  if exists (select 1 from pg_policies
              where schemaname = 'public' and tablename = 'etiqueta'
                and cmd in ('DELETE', 'ALL')
                and permissive = 'PERMISSIVE') then
    v_falhas := v_falhas || array['E037: etiqueta nao se apaga; cancela'];
  end if;

  if has_function_privilege('anon', 'public.preferencia_do_usuario(text, jsonb)', 'execute') then
    v_falhas := v_falhas || array['E037: anon nao executa preferencia_do_usuario'];
  end if;

  if not has_table_privilege('authenticated', 'public.etiqueta_vinculo', 'delete') then
    v_falhas := v_falhas || array['E037: tirar etiqueta e DELETE em etiqueta_vinculo (G24)'];
  end if;

  if has_table_privilege('anon', 'public.etiqueta', 'select')
     or has_table_privilege('anon', 'public.visao_salva', 'select')
     or has_table_privilege('anon', 'public.preferencia_usuario', 'select') then
    v_falhas := v_falhas || array['E037: anon nao pode ler'];
  end if;

  if not exists (select 1 from pg_proc where proname = 'preferencia_do_usuario') then
    v_falhas := v_falhas || array['E037: falta preferencia_do_usuario'];
  end if;

  -- A cor fora do formato e recusada. Sem empresa (banco vazio) a prova pula.
  select id into v_tenant from public.tenants limit 1;
  if v_tenant is not null then
    begin
      insert into public.etiqueta (tenant_id, nome, cor)
      values (v_tenant, 'prova-cor-invalida', '#abc');
      v_ok := true;
    exception when check_violation then
      null;
    end;
    if v_ok then
      v_falhas := v_falhas || array['E037: cor invalida aceita'];
    end if;
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E037: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
