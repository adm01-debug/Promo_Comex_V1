-- E037: etiqueta, etiqueta_vinculo, visao_salva e preferencia_usuario.
-- Contrato: plano/contrato/dados_01_base_e_transversais.md (parte B) e
-- permissoes.md (G24 para etiqueta_vinculo, G25 para o que e pessoal).
--
-- Etiqueta e marcacao coletiva da empresa: todos marcam, todos tiram
-- (G24 da DELETE em etiqueta_vinculo). Visao salva e preferencia sao pessoais:
-- so o dono ve e altera, e a visao marcada como compartilhada aparece para a
-- empresa toda, mas continua so do dono para escrever.

create table if not exists public.etiqueta (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  nome text not null,
  cor text not null,
  escopo text not null default 'geral',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint ck_etiqueta_nome check (nullif(btrim(nome), '') is not null),
  -- Cor em hexadecimal com #, para a tela pintar sem adivinhar o formato.
  constraint ck_etiqueta_cor check (cor ~ '^#[0-9A-Fa-f]{6}$'),
  constraint ck_etiqueta_escopo
    check (escopo in ('processo', 'fornecedor', 'produto', 'geral')),
  constraint uq_etiqueta_tenant_escopo_nome unique (tenant_id, escopo, nome)
);

comment on table public.etiqueta is
  'Marcacao colorida usada para agrupar processos, fornecedores e produtos na tela.';
comment on column public.etiqueta.escopo is
  'A que tipo de ficha a etiqueta se aplica. Geral serve para qualquer uma.';

create index if not exists idx_etiqueta_tenant_id on public.etiqueta (tenant_id);

drop trigger if exists a_fill_tenant_id on public.etiqueta;
create trigger a_fill_tenant_id
  before insert on public.etiqueta
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_etiqueta_updated_at on public.etiqueta;
create trigger trg_etiqueta_updated_at
  before update on public.etiqueta
  for each row execute function public.comex_marcar_atualizacao();

alter table public.etiqueta enable row level security;

drop policy if exists tenant_isolation_etiqueta on public.etiqueta;
create policy tenant_isolation_etiqueta on public.etiqueta
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists etiqueta_leitura on public.etiqueta;
create policy etiqueta_leitura on public.etiqueta
  for select to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
  );

drop policy if exists etiqueta_insercao on public.etiqueta;
create policy etiqueta_insercao on public.etiqueta
  for insert to authenticated
  with check (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
  );

drop policy if exists etiqueta_alteracao on public.etiqueta;
create policy etiqueta_alteracao on public.etiqueta
  for update to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
  )
  with check (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
  );

-- G24: apagar etiqueta e administrativo, porque leva os vinculos junto.
drop policy if exists etiqueta_exclusao on public.etiqueta;
create policy etiqueta_exclusao on public.etiqueta
  for delete to authenticated
  using (public.comex_papel_em(array['admin', 'coordinator']::public.app_role[]));

revoke all on public.etiqueta from anon;
grant select, insert, update, delete on public.etiqueta to authenticated;
grant all on public.etiqueta to service_role;

create table if not exists public.etiqueta_vinculo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  etiqueta_id uuid not null references public.etiqueta (id) on delete cascade,
  entidade_tipo text not null,
  entidade_id uuid not null,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  constraint ck_etiqueta_vinculo_entidade_tipo
    check (entidade_tipo ~ '^[a-z][a-z0-9_]*$'),
  constraint uq_etiqueta_vinculo unique (etiqueta_id, entidade_tipo, entidade_id)
);

comment on table public.etiqueta_vinculo is
  'Liga uma etiqueta a uma ficha. Qualquer pessoa da empresa marca e desmarca (G24).';

create index if not exists idx_etiqueta_vinculo_entidade
  on public.etiqueta_vinculo (entidade_tipo, entidade_id);
create index if not exists idx_etiqueta_vinculo_etiqueta on public.etiqueta_vinculo (etiqueta_id);
create index if not exists idx_etiqueta_vinculo_tenant_id on public.etiqueta_vinculo (tenant_id);

drop trigger if exists a_fill_tenant_id on public.etiqueta_vinculo;
create trigger a_fill_tenant_id
  before insert on public.etiqueta_vinculo
  for each row execute function public.fill_tenant_id_from_profile();

alter table public.etiqueta_vinculo enable row level security;

drop policy if exists tenant_isolation_etiqueta_vinculo on public.etiqueta_vinculo;
create policy tenant_isolation_etiqueta_vinculo on public.etiqueta_vinculo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists etiqueta_vinculo_leitura on public.etiqueta_vinculo;
create policy etiqueta_vinculo_leitura on public.etiqueta_vinculo
  for select to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
  );

drop policy if exists etiqueta_vinculo_insercao on public.etiqueta_vinculo;
create policy etiqueta_vinculo_insercao on public.etiqueta_vinculo
  for insert to authenticated
  with check (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
  );

drop policy if exists etiqueta_vinculo_exclusao on public.etiqueta_vinculo;
create policy etiqueta_vinculo_exclusao on public.etiqueta_vinculo
  for delete to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
  );

revoke all on public.etiqueta_vinculo from anon;
revoke update on public.etiqueta_vinculo from authenticated;
grant select, insert, delete on public.etiqueta_vinculo to authenticated;
grant all on public.etiqueta_vinculo to service_role;

create table if not exists public.visao_salva (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  usuario_id uuid not null default auth.uid(),
  tela text not null,
  nome text not null,
  filtros jsonb not null default '{}'::jsonb,
  colunas jsonb not null default '[]'::jsonb,
  ordenacao jsonb not null default '[]'::jsonb,
  agrupamento text,
  padrao boolean not null default false,
  compartilhada boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint ck_visao_salva_tela check (tela ~ '^/'),
  constraint ck_visao_salva_nome check (nullif(btrim(nome), '') is not null),
  constraint ck_visao_salva_filtros check (jsonb_typeof(filtros) = 'object'),
  constraint ck_visao_salva_colunas check (jsonb_typeof(colunas) = 'array'),
  constraint ck_visao_salva_ordenacao check (jsonb_typeof(ordenacao) = 'array'),
  constraint uq_visao_salva unique (usuario_id, tela, nome)
);

comment on table public.visao_salva is
  'Filtros, colunas e ordenacao que a pessoa salvou numa tela. Compartilhada aparece para a empresa, mas so o dono altera.';
comment on column public.visao_salva.tela is
  'Rota da tela onde a visao vale, por exemplo /processos.';

create index if not exists idx_visao_salva_usuario on public.visao_salva (usuario_id, tela);
create index if not exists idx_visao_salva_tenant_id on public.visao_salva (tenant_id);

-- Uma visao padrao por pessoa e tela: escolher outra desmarca a anterior.
create or replace function public.visao_salva_uma_padrao()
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
       and padrao
       and id <> new.id;
  end if;
  return new;
end;
$$;

comment on function public.visao_salva_uma_padrao() is
  'Antes de gravar, desmarca a visao padrao anterior da mesma pessoa na mesma tela.';

drop trigger if exists trg_visao_salva_uma_padrao on public.visao_salva;
create trigger trg_visao_salva_uma_padrao
  after insert or update of padrao on public.visao_salva
  for each row execute function public.visao_salva_uma_padrao();

drop trigger if exists a_fill_tenant_id on public.visao_salva;
create trigger a_fill_tenant_id
  before insert on public.visao_salva
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_visao_salva_updated_at on public.visao_salva;
create trigger trg_visao_salva_updated_at
  before update on public.visao_salva
  for each row execute function public.comex_marcar_atualizacao();

alter table public.visao_salva enable row level security;

drop policy if exists tenant_isolation_visao_salva on public.visao_salva;
create policy tenant_isolation_visao_salva on public.visao_salva
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G25: o dono ve as dele; as compartilhadas aparecem para a empresa.
drop policy if exists visao_salva_leitura on public.visao_salva;
create policy visao_salva_leitura on public.visao_salva
  for select to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
    and (usuario_id = auth.uid() or compartilhada)
  );

drop policy if exists visao_salva_insercao on public.visao_salva;
create policy visao_salva_insercao on public.visao_salva
  for insert to authenticated
  with check (
    usuario_id = auth.uid()
    and public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
  );

drop policy if exists visao_salva_alteracao on public.visao_salva;
create policy visao_salva_alteracao on public.visao_salva
  for update to authenticated
  using (usuario_id = auth.uid())
  with check (usuario_id = auth.uid());

drop policy if exists visao_salva_exclusao on public.visao_salva;
create policy visao_salva_exclusao on public.visao_salva
  for delete to authenticated
  using (usuario_id = auth.uid());

revoke all on public.visao_salva from anon;
grant select, insert, update, delete on public.visao_salva to authenticated;
grant all on public.visao_salva to service_role;

create table if not exists public.preferencia_usuario (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  usuario_id uuid not null default auth.uid(),
  chave text not null,
  valor jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint ck_preferencia_usuario_chave check (chave ~ '^[a-z][a-z0-9_]*$'),
  constraint ck_preferencia_usuario_valor check (valor <> 'null'::jsonb),
  constraint uq_preferencia_usuario unique (usuario_id, chave)
);

comment on table public.preferencia_usuario is
  'Ajuste pessoal da pessoa (tema, densidade, visao inicial, hora do resumo diario). Ninguem mais ve nem altera.';

create index if not exists idx_preferencia_usuario_usuario on public.preferencia_usuario (usuario_id);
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

-- G25: so o proprio usuario.
drop policy if exists preferencia_usuario_tudo on public.preferencia_usuario;
create policy preferencia_usuario_tudo on public.preferencia_usuario
  for all to authenticated
  using (usuario_id = auth.uid())
  with check (usuario_id = auth.uid());

revoke all on public.preferencia_usuario from anon;
grant select, insert, update, delete on public.preferencia_usuario to authenticated;
grant all on public.preferencia_usuario to service_role;

do $prova$
declare
  n integer;
begin
  select count(*) into n from information_schema.tables
   where table_schema = 'public'
     and table_name in ('etiqueta', 'etiqueta_vinculo', 'visao_salva', 'preferencia_usuario');
  if n <> 4 then
    raise exception 'E037: % tabelas criadas, esperado 4', n;
  end if;

  select count(*) into n from pg_policies
   where schemaname = 'public'
     and tablename in ('etiqueta', 'etiqueta_vinculo', 'visao_salva', 'preferencia_usuario');
  if n < 16 then
    raise exception 'E037: % politicas, esperado ao menos 16', n;
  end if;

  if not exists (
    select 1 from pg_trigger
     where tgname = 'trg_visao_salva_uma_padrao' and not tgisinternal
  ) then
    raise exception 'E037: gatilho de visao padrao ausente';
  end if;

  raise notice 'E037 ok: 4 tabelas, % politicas, visao padrao unica', n;
end
$prova$;