-- Modelo de migração do Promo Comex (E017).
-- Copie este arquivo com `npx supabase migration new <slug>`, não com cópia à
-- mão: o CLI é quem gera o carimbo. Troque [TABELA] pelo nome real em
-- snake_case, no singular. Um assunto por arquivo.
--
-- A ordem dos blocos é a da seção 6 de plano/contrato/dados_00_convencoes.md e
-- não deve mudar: tabela → comentários → índices → gatilhos → RLS → grant →
-- política restritiva → políticas por papel → funções → prova.

-- 1. Tabela
create table if not exists public.[tabela] (
  -- colunas padrão [PADRAO], na ordem da seção 3 das convenções
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants (id),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  created_by   uuid default auth.uid(),
  updated_by   uuid,

  -- colunas do contrato
  codigo       text not null,
  nome         text not null,
  ativo        boolean not null default true,

  constraint uq_[tabela]_tenant_codigo unique (tenant_id, codigo)
);

-- 2. Comentários, em português, na tabela e em cada coluna
comment on table public.[tabela] is '...';
comment on column public.[tabela].codigo is '...';
comment on column public.[tabela].nome is '...';

-- 3. Índices: tenant_id, cada coluna de chave estrangeira e os do contrato
create index if not exists idx_[tabela]_tenant_id on public.[tabela] (tenant_id);

-- 4. Gatilhos padrão
create or replace trigger a_fill_tenant_id
  before insert on public.[tabela]
  for each row execute function public.fill_tenant_id_from_profile();

create or replace trigger trg_[tabela]_updated_at
  before update on public.[tabela]
  for each row execute function public.comex_marcar_atualizacao();

-- 5. RLS
alter table public.[tabela] enable row level security;

-- 6. Privilégios: explícitos, porque o banco local concede tudo por padrão e o
--    projeto novo da nuvem não concede nada. anon não recebe nada, e delete só
--    onde o contrato disser.
revoke all on public.[tabela] from anon, authenticated, service_role;
grant select, insert, update on public.[tabela] to authenticated;
grant all on public.[tabela] to service_role;

-- 7. Política restritiva de empresa, sempre por último entre as de empresa
drop policy if exists tenant_isolation_[tabela] on public.[tabela];
create policy tenant_isolation_[tabela] on public.[tabela]
  as restrictive for all to authenticated
  using (public.tenant_in_my_group(tenant_id))
  with check (public.tenant_in_my_group(tenant_id));

-- 8. Políticas por papel, uma por operação, com o nome fixo
drop policy if exists [tabela]_leitura on public.[tabela];
create policy [tabela]_leitura on public.[tabela]
  for select to authenticated
  using (true);

drop policy if exists [tabela]_insercao on public.[tabela];
create policy [tabela]_insercao on public.[tabela]
  for insert to authenticated
  with check ((select auth.uid()) is not null);

drop policy if exists [tabela]_alteracao on public.[tabela];
create policy [tabela]_alteracao on public.[tabela]
  for update to authenticated
  using ((select auth.uid()) is not null)
  with check ((select auth.uid()) is not null);

-- 9. Funções: security definer, search_path fixo, conferência de quem chama
create or replace function public.[funcao](p_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is null then
    raise exception 'Sem sessão.' using errcode = '42501';
  end if;

  -- regra de negócio: código CX da função, em DETAIL
  raise exception 'Mensagem da tela.'
    using errcode = 'P0001', detail = 'CX000';
end;
$$;

revoke all on function public.[funcao](uuid) from public, anon;
grant execute on function public.[funcao](uuid) to authenticated, service_role;

-- 10. Prova
do $prova$
begin
  if not exists (
    select 1 from pg_tables
    where schemaname = 'public' and tablename = '[tabela]'
  ) then
    raise exception 'a tabela public.[tabela] nao foi criada';
  end if;

  if not exists (
    select 1 from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relname = '[tabela]' and c.relrowsecurity
  ) then
    raise exception 'RLS nao esta ligada em public.[tabela]';
  end if;

  if (select count(*) from pg_policies
      where schemaname = 'public' and tablename = '[tabela]') <> 4 then
    raise exception 'public.[tabela] deveria ter 4 politicas';
  end if;

  if (select count(*) from pg_trigger
      where tgrelid = 'public.[tabela]'::regclass
        and tgname in ('a_fill_tenant_id', 'trg_[tabela]_updated_at')) <> 2 then
    raise exception 'faltam gatilhos em public.[tabela]';
  end if;

  if has_function_privilege('anon', 'public.[funcao](uuid)', 'execute') then
    raise exception 'anon nao pode executar public.[funcao]';
  end if;
end
$prova$;
