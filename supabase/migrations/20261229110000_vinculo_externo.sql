-- E039 — Vínculo com outro sistema do ecossistema.
-- Contrato: plano/contrato/dados_01_base_e_transversais.md, parte B (domínio
-- `sistema_externo` e tabela `vinculo_externo`); plano/contrato/permissoes.md,
-- grupo G26 (Acesso externo): leem coordenador, diretor e administrador; a
-- escrita é só por função.
--
-- Divergências registradas no PROGRESSO.md:
--   D-25 — `vinculo_externo` não recebe as três colunas de cancelamento: a
--          tabela é gravada só por função de integração (F18) e a seção 3 das
--          convenções manda pular o cancelamento nesse caso. "Cancelar" aqui é
--          apagar o vínculo, feito pela função que desfaz a sincronização.
--   D-26 — `id_externo` é texto e `ultimo_evento_id` não é chave: os dois
--          apontam para registro do barramento ou de outro sistema, cuja chave
--          pode não ser uuid (contrato, "Detalhes que não podem faltar").
--
-- Idempotente. Reversão em supabase/rollbacks/20261229110000_revert_vinculo_externo.sql

-- 1. Domínio sistema_externo, com os onze valores do contrato, na ordem.
do $dominio$
declare
  v_tipo oid := to_regtype('public.sistema_externo');
begin
  if v_tipo is null then
    create type public.sistema_externo as enum (
      'supply', 'gifts', 'finance', 'singu', 'estoki', 'loggi',
      'zapp', 'dp', 'logcomex', 'rastreio', 'portal_unico'
    );
    return;
  end if;
end
$dominio$;

comment on type public.sistema_externo is
  'Sistemas do ecossistema com que o Comex troca registro: Supply, Gifts, Finance, Singu, Estoki, Loggi, Zapp, DP, Logcomex, Rastreio e Portal Único.';

-- 2. Tabela, no molde da seção 3 das convenções ([PADRAO]).
create table if not exists public.vinculo_externo (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id),
  sistema text not null,
  entidade_local text not null,
  id_local uuid not null,
  entidade_externa text not null,
  id_externo text not null,
  direcao text not null,
  ultimo_evento_id uuid,
  sincronizado_em timestamptz,
  situacao text not null default 'pendente',
  ultimo_erro text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid
);

comment on table public.vinculo_externo is
  'Liga um registro do Comex ao registro correspondente em outro sistema do ecossistema, quando a chave do dono não cabe em coluna própria, e guarda a situação da última sincronização.';
comment on column public.vinculo_externo.id is
  'Identificador do vínculo.';
comment on column public.vinculo_externo.tenant_id is
  'Empresa a que o registro local pertence; preenchida pelo gatilho a_fill_tenant_id.';
comment on column public.vinculo_externo.sistema is
  'Sistema do outro lado do vínculo (domínio sistema_externo).';
comment on column public.vinculo_externo.entidade_local is
  'Nome da tabela ou da entidade do Comex de onde sai o vínculo (por exemplo, fornecedor_exterior).';
comment on column public.vinculo_externo.id_local is
  'Identificador do registro no Comex.';
comment on column public.vinculo_externo.entidade_externa is
  'Nome da entidade no outro sistema (por exemplo, deal, spa_expedicao, fornecedor).';
comment on column public.vinculo_externo.id_externo is
  'Identificador do registro no outro sistema; texto porque a chave de lá pode não ser uuid.';
comment on column public.vinculo_externo.direcao is
  'Sentido da sincronização: envia, recebe ou ambos.';
comment on column public.vinculo_externo.ultimo_evento_id is
  'Identificador do último evento trocado, no barramento; sem chave, porque o barramento pode estar em outro banco.';
comment on column public.vinculo_externo.sincronizado_em is
  'Momento da última sincronização bem-sucedida.';
comment on column public.vinculo_externo.situacao is
  'Situação do vínculo: ok, pendente, erro ou divergente. Nasce pendente.';
comment on column public.vinculo_externo.ultimo_erro is
  'Mensagem curta do último erro de sincronização; nunca leva segredo nem corpo de resposta.';
comment on column public.vinculo_externo.created_at is
  'Momento em que o vínculo foi criado.';
comment on column public.vinculo_externo.updated_at is
  'Momento da última alteração do vínculo; mantido por gatilho.';
comment on column public.vinculo_externo.created_by is
  'Quem criou o vínculo: o usuário da sessão ou a função de integração.';
comment on column public.vinculo_externo.updated_by is
  'Quem alterou o vínculo pela última vez; mantido por gatilho.';

-- 3. Restrições de domínio e de regra.
alter table public.vinculo_externo drop constraint if exists ck_vinculo_externo_sistema;
alter table public.vinculo_externo add constraint ck_vinculo_externo_sistema
  check (
    sistema in ('supply', 'gifts', 'finance', 'singu', 'estoki', 'loggi',
                'zapp', 'dp', 'logcomex', 'rastreio', 'portal_unico')
  );

alter table public.vinculo_externo drop constraint if exists ck_vinculo_externo_direcao;
alter table public.vinculo_externo add constraint ck_vinculo_externo_direcao
  check (direcao in ('envia', 'recebe', 'ambos'));

alter table public.vinculo_externo drop constraint if exists ck_vinculo_externo_situacao;
alter table public.vinculo_externo add constraint ck_vinculo_externo_situacao
  check (situacao in ('ok', 'pendente', 'erro', 'divergente'));

alter table public.vinculo_externo drop constraint if exists uq_vinculo_externo_local;
alter table public.vinculo_externo add constraint uq_vinculo_externo_local
  unique (sistema, entidade_local, id_local);

-- 4. Índices: o caminho de quem procura o registro local a partir do externo.
create index if not exists idx_vinculo_externo_externo
  on public.vinculo_externo (sistema, entidade_externa, id_externo);

create index if not exists idx_vinculo_externo_tenant_id
  on public.vinculo_externo (tenant_id);

-- 5. Gatilhos padrão: a empresa sai do perfil e a autoria da alteração é do padrão.
drop trigger if exists a_fill_tenant_id on public.vinculo_externo;
create trigger a_fill_tenant_id
  before insert on public.vinculo_externo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_vinculo_externo_updated_at on public.vinculo_externo;
create trigger trg_vinculo_externo_updated_at
  before update on public.vinculo_externo
  for each row execute function public.comex_marcar_atualizacao();

-- 6. RLS e permissões do grupo G26: authenticated só lê; nada de insert, update
--    nem delete — quem grava é a função de integração, com service_role.
alter table public.vinculo_externo enable row level security;

drop policy if exists tenant_isolation_vinculo_externo on public.vinculo_externo;
create policy tenant_isolation_vinculo_externo
on public.vinculo_externo as restrictive for all to authenticated
using (public.tenant_in_my_group(tenant_id))
with check (public.tenant_in_my_group(tenant_id));

drop policy if exists vinculo_externo_leitura on public.vinculo_externo;
create policy vinculo_externo_leitura
on public.vinculo_externo for select to authenticated
using (
  public.comex_papel_em(array['coordinator', 'diretor', 'admin']::public.app_role[])
  and public.tenant_in_my_group(tenant_id)
);

revoke all on public.vinculo_externo from public, anon, authenticated;
grant select on public.vinculo_externo to authenticated;
grant all on public.vinculo_externo to service_role;

-- 7. Prova dentro da migração: o que esta etapa prometeu está de pé.
do $prova$
declare
  v_faltando text;
  v_pol integer;
begin
  select string_agg(v.valor, ', ') into v_faltando
    from unnest(array['supply', 'gifts', 'finance', 'singu', 'estoki', 'loggi',
                      'zapp', 'dp', 'logcomex', 'rastreio', 'portal_unico']) as v(valor)
   where not exists (
     select 1 from pg_enum e
      where e.enumtypid = 'public.sistema_externo'::regtype and e.enumlabel = v.valor);
  if v_faltando is not null then
    raise exception 'E039: faltam valores no dominio sistema_externo: %', v_faltando;
  end if;

  if to_regclass('public.vinculo_externo') is null then
    raise exception 'E039: tabela public.vinculo_externo ausente';
  end if;

  if not (select relrowsecurity from pg_class where oid = 'public.vinculo_externo'::regclass) then
    raise exception 'E039: vinculo_externo sem RLS';
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'vinculo_externo';
  if v_pol <> 2 then
    raise exception 'E039: vinculo_externo deveria ter 2 politicas, tem %', v_pol;
  end if;

  foreach v_faltando in array array['ck_vinculo_externo_sistema',
                                    'ck_vinculo_externo_direcao',
                                    'ck_vinculo_externo_situacao',
                                    'uq_vinculo_externo_local']
  loop
    if not exists (
      select 1 from pg_constraint c
       where c.conrelid = 'public.vinculo_externo'::regclass and c.conname = v_faltando
    ) then
      raise exception 'E039: restricao ausente em vinculo_externo: %', v_faltando;
    end if;
  end loop;

  foreach v_faltando in array array['idx_vinculo_externo_externo',
                                    'a_fill_tenant_id',
                                    'trg_vinculo_externo_updated_at']
  loop
    if v_faltando like 'idx%' then
      if to_regclass('public.' || v_faltando) is null then
        raise exception 'E039: indice ausente em vinculo_externo: %', v_faltando;
      end if;
    elsif not exists (
      select 1 from pg_trigger t
       where t.tgrelid = 'public.vinculo_externo'::regclass
         and t.tgname = v_faltando and not t.tgisinternal
    ) then
      raise exception 'E039: gatilho ausente em vinculo_externo: %', v_faltando;
    end if;
  end loop;

  if has_table_privilege('anon', 'public.vinculo_externo', 'select') then
    raise exception 'E039: anon nao pode ler vinculo_externo';
  end if;

  if has_table_privilege('authenticated', 'public.vinculo_externo', 'insert')
     or has_table_privilege('authenticated', 'public.vinculo_externo', 'update')
     or has_table_privilege('authenticated', 'public.vinculo_externo', 'delete') then
    raise exception 'E039: authenticated nao pode escrever em vinculo_externo: a escrita e so por funcao';
  end if;
end
$prova$;