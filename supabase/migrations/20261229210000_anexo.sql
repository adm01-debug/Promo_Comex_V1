-- E035 — anexo: metadados de todo arquivo guardado no Storage, ligado a
-- qualquer entidade. O arquivo vive no bucket; a linha guarda bucket, caminho,
-- tamanho e hash. Anexo nunca muda de entidade e nao e apagado: cancelar e
-- preencher cancelado_em e o motivo, e as visoes filtram cancelado_em is null.

create table if not exists public.anexo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  entidade_tipo text not null,
  entidade_id uuid not null,
  bucket text not null,
  caminho text not null,
  nome_arquivo text not null,
  tipo_mime text not null,
  tamanho_bytes bigint not null,
  hash_sha256 text not null,
  categoria text,
  descricao text,
  versao smallint not null default 1,
  substitui_id uuid references public.anexo (id),
  compartilhavel boolean not null default false,
  enviado_por uuid,
  enviado_por_link_id uuid references public.link_publico (id),
  cancelado_em timestamptz,
  cancelado_por uuid,
  motivo_cancelamento text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid,
  updated_by uuid,
  constraint ck_anexo_bucket
    check (bucket in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico')),
  constraint ck_anexo_caminho_empresa
    check (caminho like tenant_id::text || '/%'),
  constraint ck_anexo_tamanho check (tamanho_bytes > 0),
  constraint ck_anexo_hash check (hash_sha256 ~ '^[0-9a-f]{64}$'),
  constraint ck_anexo_entidade_tipo check (entidade_tipo ~ '^[a-z][a-z0-9_]*$'),
  constraint ck_anexo_cancelamento
    check (cancelado_em is null or nullif(btrim(motivo_cancelamento), '') is not null),
  constraint uq_anexo_bucket_caminho unique (bucket, caminho)
);

comment on table public.anexo is
  'Metadados do arquivo no Storage. O arquivo nunca e apagado: cancelar e preencher cancelado_em com o motivo, e as visoes e telas filtram cancelado_em is null.';
comment on column public.anexo.caminho is
  'Formato <tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>. A restricao ck_anexo_caminho_empresa impede o caminho com tenant_id de outra empresa.';
comment on column public.anexo.hash_sha256 is
  'Hash do arquivo, 64 caracteres hexadecimais minusculos. Serve para reconhecer reenvio do mesmo arquivo.';
comment on column public.anexo.versao is
  'Versao nova e linha nova com substitui_id preenchido; a linha antiga nao e alterada nem cancelada por isso. Gravada pelo gatilho trg_anexo_versao.';
comment on column public.anexo.substitui_id is
  'Anexo que esta versao substitui. Precisa ser da mesma entidade.';
comment on column public.anexo.compartilhavel is
  'So anexo marcado como verdadeiro pode aparecer em link publico. Nasce falso.';
comment on column public.anexo.enviado_por_link_id is
  'Preenchido quando o arquivo chegou por link publico: gravado por funcao de borda com service_role, com enviado_por nulo.';
comment on column public.anexo.cancelado_em is
  'Cancelamento: o arquivo no Storage nao e removido. So quem enviou, coordenador e administrador cancelam.';
comment on column public.anexo.cancelado_por is
  'Quem cancelou, gravado pelo gatilho trg_anexo_protecao.';

create index if not exists idx_anexo_entidade on public.anexo (entidade_tipo, entidade_id);
create index if not exists idx_anexo_tenant_id on public.anexo (tenant_id);
create index if not exists idx_anexo_substitui_id on public.anexo (substitui_id);
create index if not exists idx_anexo_enviado_por_link_id on public.anexo (enviado_por_link_id);
create index if not exists idx_anexo_enviado_por on public.anexo (enviado_por);

-- Versao: com substitui_id, o anexo substituido precisa ser da mesma entidade
-- e a versao passa a ser a dele mais 1.
create or replace function public.anexo_definir_versao()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_anterior public.anexo%rowtype;
  v_usuario uuid := (select auth.uid());
begin
  if v_usuario is not null and new.enviado_por is null then
    new.enviado_por := v_usuario;
  end if;

  if new.substitui_id is null then
    new.versao := 1;
    return new;
  end if;

  select * into v_anterior from public.anexo where id = new.substitui_id;
  if not found then
    raise exception 'Anexo substuido % nao existe.', new.substitui_id
      using errcode = '22023';
  end if;
  if v_anterior.entidade_tipo is distinct from new.entidade_tipo
     or v_anterior.entidade_id is distinct from new.entidade_id then
    raise exception 'Anexo so substitui anexo da mesma entidade: o anexo % e de % %.',
      new.substitui_id, v_anterior.entidade_tipo, v_anterior.entidade_id
      using errcode = '22023';
  end if;

  new.versao := (v_anterior.versao + 1)::smallint;
  return new;
end;
$fn$;

revoke all on function public.anexo_definir_versao() from public, anon, authenticated;

drop trigger if exists trg_anexo_versao on public.anexo;
create trigger trg_anexo_versao
  before insert on public.anexo
  for each row execute function public.anexo_definir_versao();

drop trigger if exists a_fill_tenant_id on public.anexo;
create trigger a_fill_tenant_id
  before insert on public.anexo
  for each row execute function public.fill_tenant_id_from_profile();

-- Protecao: os campos do arquivo e da entidade nao mudam depois de gravados, e
-- cancelar so pela regra do plano (quem enviou, coordenador, administrador).
create or replace function public.anexo_proteger()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_usuario uuid := (select auth.uid());
  v_motivo text;
begin
  if new.bucket is distinct from old.bucket
     or new.caminho is distinct from old.caminho
     or new.nome_arquivo is distinct from old.nome_arquivo
     or new.tipo_mime is distinct from old.tipo_mime
     or new.tamanho_bytes is distinct from old.tamanho_bytes
     or new.hash_sha256 is distinct from old.hash_sha256
     or new.entidade_tipo is distinct from old.entidade_tipo
     or new.entidade_id is distinct from old.entidade_id
     or new.versao is distinct from old.versao
     or new.substitui_id is distinct from old.substitui_id then
    raise exception 'Anexo nao muda de arquivo, de versao nem de entidade: para trocar, envie uma versao nova com substitui_id.'
      using errcode = '22023';
  end if;

  if old.cancelado_em is not null and new.cancelado_em is distinct from old.cancelado_em then
    raise exception 'Anexo cancelado nao volta atras.' using errcode = '22023';
  end if;

  if new.cancelado_em is not null and old.cancelado_em is null then
    -- Sem usuario na sessao e a funcao de borda (service_role) encerrando o
    -- anexo por fora; ela responde por si.
    if v_usuario is not null then
      if v_usuario is distinct from old.enviado_por
         and not public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]) then
        raise exception 'So quem enviou, coordenador e administrador cancelam o anexo.'
          using errcode = '42501';
      end if;

      if nullif(btrim(new.motivo_cancelamento), '') is null
         and v_usuario = old.enviado_por then
        new.motivo_cancelamento := 'Removido por quem enviou';
      end if;
    end if;

    new.cancelado_por := v_usuario;
  end if;

  v_motivo := nullif(btrim(new.motivo_cancelamento), '');
  if new.cancelado_em is not null and v_motivo is null then
    raise exception 'Cancelar anexo exige motivo.' using errcode = '23514';
  end if;

  return new;
end;
$fn$;

revoke all on function public.anexo_proteger() from public, anon, authenticated;

drop trigger if exists trg_anexo_protecao on public.anexo;
create trigger trg_anexo_protecao
  before update on public.anexo
  for each row execute function public.anexo_proteger();

drop trigger if exists trg_anexo_updated_at on public.anexo;
create trigger trg_anexo_updated_at
  before update on public.anexo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.anexo enable row level security;

drop policy if exists tenant_isolation_anexo on public.anexo;
create policy tenant_isolation_anexo on public.anexo
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G24: todos da empresa leem; dado bancario segue G08 e as tabelas do G19
-- seguem financeiro.
drop policy if exists anexo_leitura on public.anexo;
create policy anexo_leitura on public.anexo
  for select to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
    and case
          when entidade_tipo = 'fornecedor_dado_bancario' then public.comex_ve_dado_bancario()
          when entidade_tipo in (
            'pagamento_exterior', 'contrato_cambio', 'contrato_cambio_vinculo',
            'cotacao_cambio_instituicao', 'exposicao_cambial', 'numerario',
            'prestacao_contas', 'despesa_parceiro', 'custo_lancamento',
            'custo_rateio', 'fechamento_processo'
          ) then public.comex_ve_financeiro()
          else true
        end
  );

drop policy if exists anexo_insercao on public.anexo;
create policy anexo_insercao on public.anexo
  for insert to authenticated
  with check (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'diretor', 'assistente']::public.app_role[]
    )
    and enviado_por = (select auth.uid())
    and case
          when entidade_tipo = 'fornecedor_dado_bancario' then public.comex_edita_financeiro()
          when entidade_tipo in ('custo_lancamento', 'despesa_parceiro') then
            public.comex_edita_financeiro()
            or public.comex_papel_em(array['buyer', 'coordinator']::public.app_role[])
          when entidade_tipo in (
            'pagamento_exterior', 'contrato_cambio', 'contrato_cambio_vinculo',
            'cotacao_cambio_instituicao', 'exposicao_cambial', 'numerario',
            'prestacao_contas', 'custo_rateio', 'fechamento_processo'
          ) then public.comex_edita_financeiro()
          else true
        end
  );

drop policy if exists anexo_alteracao on public.anexo;
create policy anexo_alteracao on public.anexo
  for update to authenticated
  using (
    (
      enviado_por = (select auth.uid())
      or public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])
    )
    and case
          when entidade_tipo = 'fornecedor_dado_bancario' then public.comex_ve_dado_bancario()
          when entidade_tipo in (
            'pagamento_exterior', 'contrato_cambio', 'contrato_cambio_vinculo',
            'cotacao_cambio_instituicao', 'exposicao_cambial', 'numerario',
            'prestacao_contas', 'despesa_parceiro', 'custo_lancamento',
            'custo_rateio', 'fechamento_processo'
          ) then public.comex_ve_financeiro()
          else true
        end
  )
  with check (
    (
      enviado_por = (select auth.uid())
      or public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])
    )
    and case
          when entidade_tipo = 'fornecedor_dado_bancario' then public.comex_ve_dado_bancario()
          when entidade_tipo in (
            'pagamento_exterior', 'contrato_cambio', 'contrato_cambio_vinculo',
            'cotacao_cambio_instituicao', 'exposicao_cambial', 'numerario',
            'prestacao_contas', 'despesa_parceiro', 'custo_lancamento',
            'custo_rateio', 'fechamento_processo'
          ) then public.comex_ve_financeiro()
          else true
        end
  );

revoke all on public.anexo from anon;
revoke delete on public.anexo from authenticated;
grant select, insert, update on public.anexo to authenticated;
grant all on public.anexo to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_qtd integer;
begin
  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'anexo';
  if v_qtd <> 24 then
    v_falhas := v_falhas || array['anexo deveria ter 24 colunas (16 do contrato, 2 de cancelamento e 6 padrao); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd from pg_policies where schemaname = 'public' and tablename = 'anexo';
  if v_qtd <> 4 then
    v_falhas := v_falhas || array['anexo deveria ter 4 politicas; tem ' || v_qtd];
  end if;

  if not exists (
    select 1 from pg_constraint c
     where c.conname = 'anexo_enviado_por_link_id_fkey'
       and c.confrelid = 'public.link_publico'::regclass
  ) then
    v_falhas := v_falhas || array['falta a chave estrangeira de enviado_por_link_id para link_publico'];
  end if;

  if not exists (
    select 1 from pg_constraint c
     where c.conname = 'anexo_substitui_id_fkey'
       and c.confrelid = 'public.anexo'::regclass
  ) then
    v_falhas := v_falhas || array['falta a chave estrangeira de substitui_id para anexo'];
  end if;

  select count(*) into v_qtd
    from pg_constraint
   where conrelid = 'public.anexo'::regclass and contype = 'c';
  if v_qtd < 6 then
    v_falhas := v_falhas || array['anexo deveria ter ao menos 6 restricoes de regra; tem ' || v_qtd];
  end if;

  if not exists (
    select 1 from pg_trigger
     where tgrelid = 'public.anexo'::regclass and tgname = 'trg_anexo_versao'
  ) then
    v_falhas := v_falhas || array['falta o gatilho trg_anexo_versao'];
  end if;

  if not exists (
    select 1 from pg_trigger
     where tgrelid = 'public.anexo'::regclass and tgname = 'trg_anexo_protecao'
  ) then
    v_falhas := v_falhas || array['falta o gatilho trg_anexo_protecao'];
  end if;

  if has_table_privilege('authenticated', 'public.anexo', 'delete') then
    v_falhas := v_falhas || array['authenticated nao pode ter delete em anexo'];
  end if;

  if not has_table_privilege('authenticated', 'public.anexo', 'insert') then
    v_falhas := v_falhas || array['authenticated precisa de insert em anexo'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E035 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
