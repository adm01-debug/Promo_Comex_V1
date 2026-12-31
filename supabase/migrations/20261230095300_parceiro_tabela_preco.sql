-- --------------------------------------------------------------------------
-- E065 - parceiro_tabela_preco.
-- G05 Condicoes comerciais: comprador, coordenador, financeiro, diretor e administrador leem; coordenador, financeiro e administrador escrevem.
-- Preco combinado com cada parceiro, para estimar e conferir a despesa.
-- Leitor e assistente NAO veem preco combinado (G05).
-- Contrato: plano/contrato/dados_03_empresas_parceiros_produtos.md.
-- --------------------------------------------------------------------------

begin;

create table if not exists public.parceiro_tabela_preco (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  parceiro_id         uuid          not null references public.parceiro (id) on delete cascade,
  servico             text          not null,
  custo_categoria_id  uuid          references public.custo_categoria (id) on delete restrict,
  base                text          not null,
  valor               numeric(14,4) not null,
  moeda_id            uuid          not null references public.moeda (id) on delete restrict,
  minimo              numeric(14,2),
  maximo              numeric(14,2),
  condicao            text,
  vigencia_inicio     date          not null,
  vigencia_fim        date,
  anexo_id            uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_parceiro_tabela_preco primary key (id)
);

comment on table public.parceiro_tabela_preco is
  'Preco combinado com o parceiro, com vigencia (E065). Alterar nao apaga a vigencia anterior.';

alter table public.parceiro_tabela_preco drop constraint if exists ck_parceiro_tabela_preco_base;
alter table public.parceiro_tabela_preco add constraint ck_parceiro_tabela_preco_base
  check (base in ('fixo', 'pct_cif', 'pct_fob', 'por_conteiner', 'por_processo',
                  'por_kg', 'por_m3', 'por_dia'));

alter table public.parceiro_tabela_preco drop constraint if exists ck_parceiro_tabela_preco_valor;
alter table public.parceiro_tabela_preco add constraint ck_parceiro_tabela_preco_valor
  check (valor >= 0);

alter table public.parceiro_tabela_preco drop constraint if exists ck_parceiro_tabela_preco_vigencia;
alter table public.parceiro_tabela_preco add constraint ck_parceiro_tabela_preco_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);

alter table public.parceiro_tabela_preco drop constraint if exists ck_parceiro_tabela_preco_faixa;
alter table public.parceiro_tabela_preco add constraint ck_parceiro_tabela_preco_faixa
  check (minimo is null or maximo is null or maximo >= minimo);

create index if not exists idx_parceiro_tabela_preco_parceiro
  on public.parceiro_tabela_preco (parceiro_id, servico);
create index if not exists idx_parceiro_tabela_preco_tenant_id
  on public.parceiro_tabela_preco (tenant_id);
create index if not exists idx_parceiro_tabela_preco_vigencia
  on public.parceiro_tabela_preco (vigencia_inicio desc);

drop trigger if exists trg_parceiro_tabela_preco_updated_at on public.parceiro_tabela_preco;
create trigger trg_parceiro_tabela_preco_updated_at
  before update on public.parceiro_tabela_preco
  for each row execute function public.comex_marcar_atualizacao();

alter table public.parceiro_tabela_preco enable row level security;

drop policy if exists tenant_isolation_parceiro_tabela_preco on public.parceiro_tabela_preco;
create policy tenant_isolation_parceiro_tabela_preco on public.parceiro_tabela_preco
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_tabela_preco_leitura on public.parceiro_tabela_preco;
create policy parceiro_tabela_preco_leitura on public.parceiro_tabela_preco
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists parceiro_tabela_preco_insercao on public.parceiro_tabela_preco;
create policy parceiro_tabela_preco_insercao on public.parceiro_tabela_preco
  for insert to authenticated
  with check ((select public.comex_papel_em(array['coordinator', 'finance', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_tabela_preco_alteracao on public.parceiro_tabela_preco;
create policy parceiro_tabela_preco_alteracao on public.parceiro_tabela_preco
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'finance', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['coordinator', 'finance', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists parceiro_tabela_preco_cancelamento on public.parceiro_tabela_preco;
create policy parceiro_tabela_preco_cancelamento on public.parceiro_tabela_preco
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.parceiro_tabela_preco from public, anon, authenticated;
grant select, insert, update on public.parceiro_tabela_preco to authenticated;
grant all on public.parceiro_tabela_preco to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_pol    integer;
  v_qual   text;
begin
  if to_regclass('public.parceiro_tabela_preco') is null then
    v_falhas := v_falhas || array['tabela parceiro_tabela_preco ausente'];
  end if;
  select count(*) into v_n from information_schema.columns
   where table_schema = 'public' and table_name = 'parceiro_tabela_preco'
     and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                         'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
  if v_n <> 7 then
    v_falhas := v_falhas || array['colunas padrao: ' || v_n || ', esperado 7'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_parceiro_tabela_preco_updated_at' and not tgisinternal) then
    v_falhas := v_falhas || array['gatilho de atualizacao ausente'];
  end if;
  select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = 'parceiro_tabela_preco';
  if v_pol <> 5 then
    v_falhas := v_falhas || array['politicas: ' || v_pol || ', esperado 5'];
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.parceiro_tabela_preco'::regclass) then
    v_falhas := v_falhas || array['RLS desligada'];
  end if;
  if has_table_privilege('anon', 'public.parceiro_tabela_preco', 'select') then
    v_falhas := v_falhas || array['anon le'];
  end if;

  -- G05: preco so e escrito por coordenador, financeiro e administrador.
  select pg_get_expr(polwithcheck, polrelid) into v_qual
    from pg_policy
   where polrelid = 'public.parceiro_tabela_preco'::regclass
     and polname = 'parceiro_tabela_preco_insercao';
  if v_qual is null
     or v_qual not like '%coordinator%'
     or v_qual not like '%finance%'
     or v_qual not like '%admin%' then
    v_falhas := v_falhas || array['escrita sem os papeis de G05'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E065: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
