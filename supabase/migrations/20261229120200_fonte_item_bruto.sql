-- E093 — fonte_item_bruto: camada bronze, a resposta da fonte como veio.
--
-- Grupo G13 (infraestrutura): RLS ligada e nenhuma politica. So a chave de servico
-- e funcao SECURITY DEFINER chegam aqui. A tabela e [SEM PADRAO]: so id,
-- organization_id e recebido_em; sem tenant_id, created_at, updated_at nem autoria.
-- Registro das decisoes: PROGRESSO.md, D-33 em diante.

-- 1. Dominios idempotentes -----------------------------------------------------

do $dominios$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_execucao') then
    create type public.status_execucao as enum
      ('agendada', 'em_andamento', 'concluida', 'concluida_com_erros', 'falhou', 'cancelada');
  end if;
end
$dominios$;

-- 2. Tabela --------------------------------------------------------------------

create table if not exists public.fonte_item_bruto (
  id                 uuid primary key default gen_random_uuid(),
  organization_id    uuid not null references public.organizations(id),
  fonte_id           uuid not null references public.fonte_dados(id) on delete cascade,
  execucao_id        uuid not null references public.fonte_execucao(id) on delete cascade,
  tipo_item          text not null,
  id_externo         text,
  hash_conteudo      text not null,
  payload            jsonb not null,
  recebido_em        timestamptz not null default now(),
  processado_em      timestamptz,
  erro_processamento text
);

comment on table public.fonte_item_bruto is
  'Camada bronze: a resposta da fonte exatamente como veio. Permite reprocessar sem pagar a fonte de novo. Linha so e apagada ao desfazer a importacao de um arquivo (E261) ou pela limpeza de item processado ha mais de 180 dias (rotina_limpar_infra, E191).';
comment on column public.fonte_item_bruto.organization_id is
  'Empresa dona do item: o grupo da empresa da execucao (tenants.organization_id do tenant_id de fonte_execucao); em rotina, a empresa de empresa_padrao_rotinas.';
comment on column public.fonte_item_bruto.payload is
  'Forma { original, mapeado }: original e o que a fonte mandou, mapeado usa os nomes de coluna da tabela de destino. processar_itens_brutos (E186) le so mapeado. Nunca e alterado: a unica mudanca permitida e marcar processado_em e erro_processamento, e reprocessar e limpar processado_em.';
comment on column public.fonte_item_bruto.hash_conteudo is
  'sha256 em hexadecimal minusculo do conteudo canonico (JSON com chaves ordenadas e sem espacos): de payload.mapeado no embarque, do payload inteiro nos demais tipos. Calculado pelo executor de fonte (E226); aqui so se confere o formato.';

-- 3. Restricoes ----------------------------------------------------------------

alter table public.fonte_item_bruto drop constraint if exists uq_fonte_item_bruto_fonte_id_tipo_item_hash_conteudo;
alter table public.fonte_item_bruto
  add constraint uq_fonte_item_bruto_fonte_id_tipo_item_hash_conteudo
  unique (fonte_id, tipo_item, hash_conteudo);

alter table public.fonte_item_bruto drop constraint if exists ck_fonte_item_bruto_hash;
alter table public.fonte_item_bruto
  add constraint ck_fonte_item_bruto_hash
  check (hash_conteudo ~ '^[0-9a-f]{64}$');

alter table public.fonte_item_bruto drop constraint if exists ck_fonte_item_bruto_tipo_item;
alter table public.fonte_item_bruto
  add constraint ck_fonte_item_bruto_tipo_item
  check (tipo_item ~ '^[a-z0-9_]+$');

-- 4. Indices -------------------------------------------------------------------

create index if not exists idx_fonte_item_bruto_execucao_id
  on public.fonte_item_bruto (execucao_id);

create index if not exists idx_fonte_item_bruto_processado_em
  on public.fonte_item_bruto (processado_em) where processado_em is null;

create index if not exists idx_fonte_item_bruto_organization_id
  on public.fonte_item_bruto (organization_id);

-- 5. RLS sem politica ----------------------------------------------------------

alter table public.fonte_item_bruto enable row level security;

-- 6. Privilegios ---------------------------------------------------------------

revoke all on public.fonte_item_bruto from public, anon, authenticated, service_role;
grant select, insert, delete on public.fonte_item_bruto to service_role;
grant update (processado_em, erro_processamento) on public.fonte_item_bruto to service_role;

-- 7. Prova ---------------------------------------------------------------------

do $prova$
declare
  v_pol int;
begin
  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'fonte_item_bruto';
  if v_pol <> 0 then
    raise exception 'E093: fonte_item_bruto nao pode ter politica (tem %)', v_pol;
  end if;

  if not (select relrowsecurity from pg_class where oid = 'public.fonte_item_bruto'::regclass) then
    raise exception 'E093: RLS desligada em fonte_item_bruto';
  end if;

  if has_table_privilege('authenticated', 'public.fonte_item_bruto', 'SELECT') then
    raise exception 'E093: authenticated nao pode ler a camada bronze';
  end if;

  if has_table_privilege('authenticated', 'public.fonte_item_bruto', 'DELETE') then
    raise exception 'E093: authenticated nao pode apagar item bruto';
  end if;

  if has_column_privilege('service_role', 'public.fonte_item_bruto', 'payload', 'UPDATE') then
    raise exception 'E093: nem a chave de servico altera o payload';
  end if;

  if not has_column_privilege('service_role', 'public.fonte_item_bruto', 'processado_em', 'UPDATE') then
    raise exception 'E093: a chave de servico precisa marcar processado_em';
  end if;

  if not exists (select 1 from pg_indexes
                  where schemaname = 'public' and tablename = 'fonte_item_bruto'
                    and indexname = 'idx_fonte_item_bruto_processado_em'
                    and indexdef like '%WHERE (processado_em IS NULL)%') then
    raise exception 'E093: falta o indice parcial de processado_em';
  end if;

  if exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'fonte_item_bruto'
                and column_name in ('tenant_id', 'created_at', 'updated_at', 'created_by', 'updated_by')) then
    raise exception 'E093: fonte_item_bruto e [SEM PADRAO] e nao tem colunas de tenant nem de autoria';
  end if;
end
$prova$;