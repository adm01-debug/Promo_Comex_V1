-- E160 - Artigo de conhecimento
-- F11, depende de .

create table if not exists public.conhecimento_artigo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  slug text not null,
  titulo text not null,
  categoria public.categoria_artigo not null,
  resumo text,
  corpo_md text not null,
  etapa_codigo text,
  aplica_modalidades text[] default '{}',
  tags text[] default '{}',
  ordem smallint,
  fontes jsonb not null default '[]',
  publicado boolean not null default true,
  revisado_em date,
  revisado_por uuid,
  busca tsvector,
  constraint uq_conhecimento_artigo_slug unique (slug),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.conhecimento_artigo is
  'Manual da importacao dentro do sistema, em markdown, ligado as etapas e as telas.';

create index if not exists idx_conhecimento_artigo_busca
  on public.conhecimento_artigo (busca);

create index if not exists idx_conhecimento_artigo_categoria
  on public.conhecimento_artigo (categoria, ordem);

-- Gatilho de busca: mantem a coluna textual em dia, sem depender do aplicativo.
create or replace function public.comex_conhecimento_artigo_busca()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $fn$
begin
  new.busca := to_tsvector('portuguese',
    coalesce(new.titulo, '') || ' ' ||
    coalesce(new.resumo, '') || ' ' ||
    coalesce(new.corpo_md, '') || ' ' ||
    coalesce(new.tags, ''));
  return new;
end
$fn$;

comment on function public.comex_conhecimento_artigo_busca() is
  'Mantem a coluna `busca` de conhecimento_artigo a partir das colunas de texto.';
revoke all on function public.comex_conhecimento_artigo_busca() from public, anon, authenticated;
grant execute on function public.comex_conhecimento_artigo_busca() to service_role;

drop trigger if exists trg_conhecimento_artigo_busca on public.conhecimento_artigo;
create trigger trg_conhecimento_artigo_busca
  before insert or update of titulo, resumo, corpo_md, tags on public.conhecimento_artigo
  for each row execute function public.comex_conhecimento_artigo_busca();

drop trigger if exists a_fill_tenant_id on public.conhecimento_artigo;
create trigger a_fill_tenant_id
  before insert on public.conhecimento_artigo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_conhecimento_artigo_updated_at on public.conhecimento_artigo;
create trigger trg_conhecimento_artigo_updated_at
  before update on public.conhecimento_artigo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.conhecimento_artigo enable row level security;

drop policy if exists tenant_isolation_conhecimento_artigo on public.conhecimento_artigo;
create policy tenant_isolation_conhecimento_artigo on public.conhecimento_artigo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists conhecimento_artigo_acesso on public.conhecimento_artigo;
create policy conhecimento_artigo_acesso on public.conhecimento_artigo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.conhecimento_artigo from anon;
grant all on public.conhecimento_artigo to authenticated;
grant all on public.conhecimento_artigo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'conhecimento_artigo';
  if v_cols <> 20 then
    v_falhas := v_falhas || array['E160: conhecimento_artigo colunas: ' || v_cols || ', esperado 20'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'conhecimento_artigo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E160: conhecimento_artigo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.conhecimento_artigo', 'select') then
    v_falhas := v_falhas || array['E160: anon nao pode ler conhecimento_artigo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
