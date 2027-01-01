-- E161 - Termo do glossario
-- F11, depende de conhecimento_artigo (E160).

create table if not exists public.glossario_termo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete restrict,
  termo text not null,
  sigla text,
  termo_en text,
  termo_zh text,
  definicao text not null,
  exemplo text,
  categoria public.categoria_termo not null,
  ver_tambem text[] default '{}',
  artigo_id uuid references public.conhecimento_artigo (id) on delete set null,
  busca tsvector,
  constraint uq_glossario_termo_termo unique (termo),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid default auth.uid()
);

comment on table public.glossario_termo is
  'Termo do comercio exterior com sigla, traducao e definicao em linguagem simples.';

create index if not exists idx_glossario_termo_busca
  on public.glossario_termo (busca);

create index if not exists idx_glossario_termo_sigla
  on public.glossario_termo (sigla);

-- Gatilho de busca: mantem a coluna textual em dia, sem depender do aplicativo.
create or replace function public.comex_glossario_termo_busca()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $fn$
begin
  new.busca := to_tsvector('portuguese',
    coalesce(new.termo, '') || ' ' ||
    coalesce(new.sigla, '') || ' ' ||
    coalesce(new.termo_en, '') || ' ' ||
    coalesce(new.termo_zh, '') || ' ' ||
    coalesce(new.definicao, ''));
  return new;
end
$fn$;

comment on function public.comex_glossario_termo_busca() is
  'Mantem a coluna `busca` de glossario_termo a partir das colunas de texto.';
revoke all on function public.comex_glossario_termo_busca() from public, anon, authenticated;
grant execute on function public.comex_glossario_termo_busca() to service_role;

drop trigger if exists trg_glossario_termo_busca on public.glossario_termo;
create trigger trg_glossario_termo_busca
  before insert or update of termo, sigla, termo_en, termo_zh, definicao on public.glossario_termo
  for each row execute function public.comex_glossario_termo_busca();

drop trigger if exists a_fill_tenant_id on public.glossario_termo;
create trigger a_fill_tenant_id
  before insert on public.glossario_termo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_glossario_termo_updated_at on public.glossario_termo;
create trigger trg_glossario_termo_updated_at
  before update on public.glossario_termo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.glossario_termo enable row level security;

drop policy if exists tenant_isolation_glossario_termo on public.glossario_termo;
create policy tenant_isolation_glossario_termo on public.glossario_termo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists glossario_termo_acesso on public.glossario_termo;
create policy glossario_termo_acesso on public.glossario_termo
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

revoke all on public.glossario_termo from anon;
grant all on public.glossario_termo to authenticated;
grant all on public.glossario_termo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols integer;
  v_pol integer;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'glossario_termo';
  if v_cols <> 16 then
    v_falhas := v_falhas || array['E161: glossario_termo colunas: ' || v_cols || ', esperado 16'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'glossario_termo';
  if v_pol <> 2 then
    v_falhas := v_falhas || array['E161: glossario_termo politicas: ' || v_pol || ', esperado 2'];
  end if;
  if has_table_privilege('anon', 'public.glossario_termo', 'select') then
    v_falhas := v_falhas || array['E161: anon nao pode ler glossario_termo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
