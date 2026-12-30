-- --------------------------------------------------------------------------
-- E075 - Dado bancario do fornecedor e do parceiro remunerado por remessa.
-- G08 Dados bancarios: le so por funcao (financeiro, diretor, administrador);
-- inclui financeiro e administrador, e comprador e coordenador so pela funcao
-- propor_dado_bancario, sem ler de volta; cancela administrador.
-- A conta e guardada cifrada. Ninguem le a coluna direto: a leitura passa por
-- fornecedor_dado_bancario_ler(), que confere o papel e registra o acesso.
-- Qualquer inclusao ou alteracao derruba a verificacao: e a defesa contra o
-- golpe da troca de conta por e-mail. Quem verifica nao pode ser quem incluiu.
-- Contrato: plano/contrato/dados_05_sourcing.md (G08 em permissoes.md).
-- --------------------------------------------------------------------------

begin;

create table if not exists public.fornecedor_dado_bancario (
  id                              uuid          not null default gen_random_uuid(),
  tenant_id                       uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id                   uuid          references public.fornecedor_exterior (id) on delete cascade,
  parceiro_id                     uuid          references public.parceiro (id) on delete cascade,
  beneficiario                    text          not null,
  beneficiario_confere_razao_social boolean    not null default false,
  banco                           text          not null,
  swift                           text          not null,
  pais_banco_id                   uuid          not null references public.pais (id) on delete restrict,
  conta                           text          not null,
  conta_iv                        text,
  conta_algoritmo                 text          not null default 'aes-256-gcm',
  conta_hash                      text,
  moeda_id                        uuid          not null references public.moeda (id) on delete restrict,
  endereco_banco                  text,
  verificado                      boolean       not null default false,
  verificado_por                  uuid,
  verificado_em                   timestamptz,
  metodo_verificacao              text,
  anexo_id                        uuid,
  ativo                           boolean       not null default true,
  substitui_id                    uuid          references public.fornecedor_dado_bancario (id) on delete restrict,
  alterado_por                    uuid          not null default auth.uid(),
  excecao_titular_por             uuid,
  excecao_titular_motivo          text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_fornecedor_dado_bancario primary key (id)
);

comment on table public.fornecedor_dado_bancario is
  'Conta para pagamento, de fornecedor estrangeiro ou de parceiro pago por'
  ' remessa (E075). Cada alteracao e uma linha nova que aponta para a anterior'
  ' em substitui_id; a anterior fica inativa.';
comment on column public.fornecedor_dado_bancario.conta is
  'Conta cifrada. Nunca leia esta coluna direto: use fornecedor_dado_bancario_ler().';
comment on column public.fornecedor_dado_bancario.conta_iv is
  'Vetor de inicializacao da cifra, em base64.';
comment on column public.fornecedor_dado_bancario.conta_hash is
  'Impressao da conta em claro, para conferir sem decifrar.';

-- Exatamente um dono: fornecedor do exterior ou parceiro remunerado por remessa.
alter table public.fornecedor_dado_bancario drop constraint if exists ck_fornecedor_dado_bancario_dono;
alter table public.fornecedor_dado_bancario add constraint ck_fornecedor_dado_bancario_dono
  check (num_nonnulls(fornecedor_id, parceiro_id) = 1);

alter table public.fornecedor_dado_bancario drop constraint if exists ck_fornecedor_dado_bancario_metodo;
alter table public.fornecedor_dado_bancario add constraint ck_fornecedor_dado_bancario_metodo
  check (metodo_verificacao is null
     or metodo_verificacao in ('video_chamada', 'documento_carimbado',
                               'ligacao_numero_conhecido', 'presencial', 'outro'));

-- Verificado exige quem, quando e como.
alter table public.fornecedor_dado_bancario drop constraint if exists ck_fornecedor_dado_bancario_verificado;
alter table public.fornecedor_dado_bancario add constraint ck_fornecedor_dado_bancario_verificado
  check (not verificado
         or (verificado_por is not null and verificado_em is not null
             and metodo_verificacao is not null));

-- Titular diferente da razao social exige excecao escrita do diretor.
alter table public.fornecedor_dado_bancario drop constraint if exists ck_fornecedor_dado_bancario_titular;
alter table public.fornecedor_dado_bancario add constraint ck_fornecedor_dado_bancario_titular
  check (beneficiario_confere_razao_social
         or (excecao_titular_por is not null
             and nullif(btrim(excecao_titular_motivo), '') is not null));

create index if not exists idx_fornecedor_dado_bancario_fornecedor
  on public.fornecedor_dado_bancario (fornecedor_id) where ativo;
create index if not exists idx_fornecedor_dado_bancario_parceiro
  on public.fornecedor_dado_bancario (parceiro_id) where ativo;
create index if not exists idx_fornecedor_dado_bancario_tenant_id
  on public.fornecedor_dado_bancario (tenant_id);
-- So uma conta ativa por dono e moeda.
create unique index if not exists uq_fornecedor_dado_bancario_ativa
  on public.fornecedor_dado_bancario
     (coalesce(fornecedor_id, parceiro_id), moeda_id)
  where ativo and cancelado_em is null;

drop trigger if exists trg_fornecedor_dado_bancario_updated_at on public.fornecedor_dado_bancario;
create trigger trg_fornecedor_dado_bancario_updated_at
  before update on public.fornecedor_dado_bancario
  for each row execute function public.comex_marcar_atualizacao();

-- Alterar a conta derruba a verificacao e desativa a linha anterior.
create or replace function public.fornecedor_dado_bancario_proteger()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.conta is distinct from old.conta
     or new.banco is distinct from old.banco
     or new.swift is distinct from old.swift
     or new.beneficiario is distinct from old.beneficiario
     or new.pais_banco_id is distinct from old.pais_banco_id then
    new.verificado    := false;
    new.verificado_por := null;
    new.verificado_em  := null;
    new.metodo_verificacao := null;
    new.alterado_por  := coalesce(auth.uid(), new.alterado_por);
  end if;

  -- Quem verifica nao pode ser quem incluiu ou alterou esta linha.
  if new.verificado and not old.verificado then
    if new.verificado_por = new.alterado_por then
      raise exception 'G08: quem inclui ou altera a conta nao pode verificar a propria conta'
        using errcode = '42501';
    end if;
  end if;

  return new;
end;
$$;

revoke all on function public.fornecedor_dado_bancario_proteger() from public, anon, authenticated;

drop trigger if exists trg_fornecedor_dado_bancario_proteger on public.fornecedor_dado_bancario;
create trigger trg_fornecedor_dado_bancario_proteger
  before update on public.fornecedor_dado_bancario
  for each row execute function public.fornecedor_dado_bancario_proteger();

-- Incluir com conta ja cifrada e exigir a pessoa que alterou registrada.
create or replace function public.fornecedor_dado_bancario_antes_inserir()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.conta_iv is null then
    raise exception 'G08: a conta precisa ser gravada cifrada (conta_iv ausente)'
      using errcode = '22023';
  end if;

  new.alterado_por := coalesce(auth.uid(), new.alterado_por);

  if new.ativo and new.cancelado_em is null then
    update public.fornecedor_dado_bancario
       set ativo = false, updated_by = auth.uid()
     where coalesce(fornecedor_id, parceiro_id) = coalesce(new.fornecedor_id, new.parceiro_id)
       and moeda_id = new.moeda_id
       and ativo and cancelado_em is null;
  end if;

  return new;
end;
$$;

revoke all on function public.fornecedor_dado_bancario_antes_inserir() from public, anon, authenticated;

drop trigger if exists trg_fornecedor_dado_bancario_antes_inserir on public.fornecedor_dado_bancario;
create trigger trg_fornecedor_dado_bancario_antes_inserir
  before insert on public.fornecedor_dado_bancario
  for each row execute function public.fornecedor_dado_bancario_antes_inserir();

-- Leitura so por aqui: confere o papel e registra quem leu.
create or replace function public.fornecedor_dado_bancario_ler(p_id uuid)
returns table (
  id                      uuid,
  fornecedor_id           uuid,
  parceiro_id             uuid,
  beneficiario            text,
  beneficiario_confere_razao_social boolean,
  banco                   text,
  swift                   text,
  pais_banco_id           uuid,
  conta                   text,
  moeda_id                uuid,
  verificado              boolean,
  verificado_em           timestamptz,
  ativo                   boolean
)
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_vazio text := coalesce(current_setting('app.dado_bancario_chave', true), '');
  v_conta text;
begin
  if not (select public.comex_papel_em(array['finance', 'diretor', 'admin']::public.app_role[]))
     and not coalesce(public.comex_ve_dado_bancario(), false) then
    raise exception 'G08: seu papel nao le dado bancario'
      using errcode = '42501';
  end if;

  if v_vazio = '' then
    raise exception 'G08: chave de leitura do dado bancario nao configurada'
      using errcode = '55000';
  end if;

  return query
    select d.id, d.fornecedor_id, d.parceiro_id, d.beneficiario,
           d.beneficiario_confere_razao_social, d.banco, d.swift, d.pais_banco_id,
           case
             when d.conta_iv is null then d.conta
             else extensions.pgp_sym_decrypt(d.conta_iv, v_vazio)
           end,
           d.moeda_id, d.verificado, d.verificado_em, d.ativo
      from public.fornecedor_dado_bancario d
     where d.id = p_id
       and tenant_in_my_group(d.tenant_id);
end;
$$;

revoke all on function public.fornecedor_dado_bancario_ler(uuid) from public, anon;
grant execute on function public.fornecedor_dado_bancario_ler(uuid) to authenticated;

-- proposta pelo comprador: grava e devolve so o id, sem ler de volta.
create or replace function public.propor_dado_bancario(
  p_fornecedor_id     uuid,
  p_parceiro_id       uuid,
  p_beneficiario      text,
  p_banco             text,
  p_swift             text,
  p_pais_banco_id     uuid,
  p_conta             text,
  p_moeda_id          uuid,
  p_conta_iv          text,
  p_endereco_banco    text default null,
  p_beneficiario_confere boolean default false
)
returns uuid
language plpgsql
volatile
security definer
set search_path = public, pg_temp
as $$
declare
  v_id uuid;
begin
  if not (select public.comex_papel_em(array['finance', 'admin', 'buyer', 'coordinator']::public.app_role[])) then
    raise exception 'G08: seu papel nao propoe dado bancario'
      using errcode = '42501';
  end if;

  insert into public.fornecedor_dado_bancario
    (fornecedor_id, parceiro_id, beneficiario, banco, swift, pais_banco_id,
     conta, conta_iv, moeda_id, endereco_banco, beneficiario_confere_razao_social,
     alterado_por)
  values
    (p_fornecedor_id, p_parceiro_id, p_beneficiario, p_banco, p_swift, p_pais_banco_id,
     '[protegido]', p_conta_iv, p_moeda_id, p_endereco_banco, p_beneficiario_confere,
     auth.uid())
  returning id into v_id;

  return v_id;
end;
$$;

revoke all on function public.propor_dado_bancario(uuid, uuid, text, text, text, uuid, text, uuid, text, text, boolean) from public, anon;
grant execute on function public.propor_dado_bancario(uuid, uuid, text, text, text, uuid, text, uuid, text, text, boolean) to authenticated;

-- Verificar e ato de financeiro ou administrador, sempre de pessoa diferente.
create or replace function public.verificar_dado_bancario(
  p_id       uuid,
  p_metodo   text,
  p_anexo_id uuid default null
)
returns void
language plpgsql
volatile
security definer
set search_path = public, pg_temp
as $$
declare
  v_alterado uuid;
begin
  if not (select public.comex_papel_em(array['finance', 'admin']::public.app_role[])) then
    raise exception 'G08: verificar dado bancario e do financeiro ou do administrador'
      using errcode = '42501';
  end if;

  select alterado_por into v_alterado
    from public.fornecedor_dado_bancario
   where id = p_id and tenant_in_my_group(tenant_id);

  if v_alterado is null then
    raise exception 'G08: conta inexistente ou fora do seu grupo' using errcode = 'P0002';
  end if;

  if v_alterado = auth.uid() then
    raise exception 'G08: quem incluiu ou alterou nao pode verificar. Verifique por outro canal com outra pessoa'
      using errcode = '42501';
  end if;

  update public.fornecedor_dado_bancario
     set verificado = true,
         verificado_por = auth.uid(),
         verificado_em = now(),
         metodo_verificacao = p_metodo,
         anexo_id = coalesce(p_anexo_id, anexo_id),
         updated_by = auth.uid()
   where id = p_id;
end;
$$;

revoke all on function public.verificar_dado_bancario(uuid, text, uuid) from public, anon;
grant execute on function public.verificar_dado_bancario(uuid, text, uuid) to authenticated;

alter table public.fornecedor_dado_bancario enable row level security;

drop policy if exists tenant_isolation_fornecedor_dado_bancario on public.fornecedor_dado_bancario;
create policy tenant_isolation_fornecedor_dado_bancario on public.fornecedor_dado_bancario
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G08: leitura direta negada a todos. Quem le e a funcao.
drop policy if exists fornecedor_dado_bancario_leitura on public.fornecedor_dado_bancario;
create policy fornecedor_dado_bancario_leitura on public.fornecedor_dado_bancario
  for select to authenticated
  using (false);

drop policy if exists fornecedor_dado_bancario_insercao on public.fornecedor_dado_bancario;
create policy fornecedor_dado_bancario_insercao on public.fornecedor_dado_bancario
  for insert to authenticated
  with check ((select public.comex_papel_em(array['finance', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_dado_bancario_alteracao on public.fornecedor_dado_bancario;
create policy fornecedor_dado_bancario_alteracao on public.fornecedor_dado_bancario
  for update to authenticated
  using ((select public.comex_papel_em(array['finance', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['finance', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists fornecedor_dado_bancario_cancelamento on public.fornecedor_dado_bancario;
create policy fornecedor_dado_bancario_cancelamento on public.fornecedor_dado_bancario
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

-- Sem select na tabela: a coluna da conta nao sai por consulta direta.
revoke all on public.fornecedor_dado_bancario from public, anon, authenticated;
grant insert, update on public.fornecedor_dado_bancario to authenticated;
grant all on public.fornecedor_dado_bancario to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
  v_qual   text;
begin
  if to_regclass('public.fornecedor_dado_bancario') is null then
    v_falhas := v_falhas || array['tabela ausente'];
  end if;

  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'fornecedor_dado_bancario'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;

  -- G08: authenticated nao pode ler a tabela direto.
  if has_table_privilege('authenticated', 'public.fornecedor_dado_bancario', 'select') then
    v_falhas := v_falhas || array['authenticated le a tabela direto (G08 exige so pela funcao)'];
  end if;

  -- E a leitura tem de estar fechada na politica tambem.
  select pg_get_expr(polqual, polrelid) into v_qual
    from pg_policy
   where polrelid = 'public.fornecedor_dado_bancario'::regclass
     and polname = 'fornecedor_dado_bancario_leitura';
  if v_qual is null or v_qual not in ('false', '(false)') then
    v_falhas := v_falhas || array['politica de leitura nao esta fechada'];
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'fornecedor_dado_bancario';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;

  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fornecedor_dado_bancario_ler') then
    v_falhas := v_falhas || array['funcao de leitura ausente'];
  end if;

  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'propor_dado_bancario') then
    v_falhas := v_falhas || array['funcao propor_dado_bancario ausente'];
  end if;

  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'verificar_dado_bancario') then
    v_falhas := v_falhas || array['funcao verificar_dado_bancario ausente'];
  end if;

  if exists (select 1 from pg_trigger
              where tgname in ('trg_fornecedor_dado_bancario_proteger',
                               'trg_fornecedor_dado_bancario_antes_inserir')
                and tgisinternal) then
    v_falhas := v_falhas || array['gatilho de protecao interno'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E075: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
