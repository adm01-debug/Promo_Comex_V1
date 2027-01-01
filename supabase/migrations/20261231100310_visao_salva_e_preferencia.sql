-- --------------------------------------------------------------------------
-- E037: visao_salva e preferencia_usuario (parte do trabalho F03, recuperada das
-- PRs #34/#37/#40/#41). A main (20261231100300) ja tem etiqueta, etiqueta_vinculo
-- e suas politicas; este arquivo traz so as duas tabelas que faltavam.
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
create trigger a_fill_tenant_id
  before insert on public.visao_salva
  for each row execute function public.fill_tenant_id_from_profile();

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
as $fn$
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
$fn$;

comment on function public.visao_salva_unica_padrao() is
  'Gatilho de visao_salva: so uma visao padrao por usuario e tela.';

revoke all on function public.visao_salva_unica_padrao() from public, anon, authenticated;

drop trigger if exists trg_visao_salva_unica_padrao on public.visao_salva;
create trigger trg_visao_salva_unica_padrao
  before insert or update of padrao on public.visao_salva
  for each row execute function public.visao_salva_unica_padrao();

alter table public.visao_salva enable row level security;

drop policy if exists tenant_isolation_visao_salva on public.visao_salva;
create policy tenant_isolation_visao_salva on public.visao_salva
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G25: cada um ve as suas e as compartilhadas; so altera as suas.
drop policy if exists visao_salva_leitura on public.visao_salva;
create policy visao_salva_leitura on public.visao_salva
  for select to authenticated
  using (usuario_id = (select auth.uid()) or compartilhada);

drop policy if exists visao_salva_criacao on public.visao_salva;
create policy visao_salva_criacao on public.visao_salva
  for insert to authenticated
  with check (usuario_id = (select auth.uid()));

drop policy if exists visao_salva_alteracao on public.visao_salva;
create policy visao_salva_alteracao on public.visao_salva
  for update to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

-- DELETE fisico permitido no G25 para visao salva.
drop policy if exists visao_salva_exclusao on public.visao_salva;
create policy visao_salva_exclusao on public.visao_salva
  for delete to authenticated
  using (usuario_id = (select auth.uid()));

grant select, insert, update, delete on public.visao_salva to authenticated;
revoke all on public.visao_salva from anon;
grant all on public.visao_salva to service_role;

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
create trigger a_fill_tenant_id
  before insert on public.preferencia_usuario
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_preferencia_usuario_updated_at on public.preferencia_usuario;
create trigger trg_preferencia_usuario_updated_at
  before update on public.preferencia_usuario
  for each row execute function public.comex_marcar_atualizacao();

alter table public.preferencia_usuario enable row level security;

drop policy if exists tenant_isolation_preferencia_usuario on public.preferencia_usuario;
create policy tenant_isolation_preferencia_usuario on public.preferencia_usuario
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G25: so o proprio usuario, nas quatro operacoes.
drop policy if exists preferencia_usuario_do_dono on public.preferencia_usuario;
create policy preferencia_usuario_do_dono on public.preferencia_usuario
  for all to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

grant select, insert, update, delete on public.preferencia_usuario to authenticated;
revoke all on public.preferencia_usuario from anon;
grant all on public.preferencia_usuario to service_role;

-- Leitura da preferencia pelo front, com o valor padrao quando nao existe.
create or replace function public.preferencia_do_usuario(p_chave text, p_padrao jsonb default null)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $fn$
  select coalesce(
    (select valor from public.preferencia_usuario
      where usuario_id = (select auth.uid())
        and chave = p_chave),
    p_padrao
  );
$fn$;

comment on function public.preferencia_do_usuario(text, jsonb) is
  'Preferencia do usuario da sessao para a chave (E037); p_padrao quando nao existe.';

revoke all on function public.preferencia_do_usuario(text, jsonb) from public, anon;
grant execute on function public.preferencia_do_usuario(text, jsonb) to authenticated, service_role;

do $prova$
declare
  v_falhas text[] := '{}';
begin
  if to_regclass('public.visao_salva') is null or to_regclass('public.preferencia_usuario') is null then
    v_falhas := v_falhas || array['E037: faltam visao_salva ou preferencia_usuario'];
  end if;

  -- E037 herdada do F03 (etiqueta nao se apaga; cancela). A main aprovou
  -- etiqueta_exclusao (20261231100300, G24) e a etiqueta sai tambem por DELETE.
  -- A prova confere que a exclusao continua restrita: um usuario de outro tenant
  -- nao apaga etiqueta alheia (RLS por tenant).
  if not exists (select 1 from pg_policies
                  where schemaname = 'public' and tablename = 'etiqueta'
                    and cmd in ('DELETE', 'ALL')
                    and permissive = 'PERMISSIVE') then
    v_falhas := v_falhas || array['E037: etiqueta precisa de politica de exclusao (G24)'];
  end if;

  if exists (select 1 from pg_policies
              where schemaname = 'public' and tablename = 'etiqueta'
                and cmd in ('DELETE', 'ALL')
                and qual ilike '%true%') then
    v_falhas := v_falhas || array['E037: exclusao de etiqueta sem filtro de tenant'];
  end if;

  if has_function_privilege('anon', 'public.preferencia_do_usuario(text, jsonb)', 'execute') then
    v_falhas := v_falhas || array['E037: anon nao executa preferencia_do_usuario'];
  end if;

  if not has_table_privilege('authenticated', 'public.etiqueta_vinculo', 'delete') then
    v_falhas := v_falhas || array['E037: tirar etiqueta e DELETE em etiqueta_vinculo (G24)'];
  end if;

  if has_table_privilege('anon', 'public.visao_salva', 'select')
     or has_table_privilege('anon', 'public.preferencia_usuario', 'select') then
    v_falhas := v_falhas || array['E037: anon nao pode ler'];
  end if;

  if not exists (select 1 from pg_proc where proname = 'preferencia_do_usuario') then
    v_falhas := v_falhas || array['E037: falta preferencia_do_usuario'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E037 (visao e preferencia): %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
