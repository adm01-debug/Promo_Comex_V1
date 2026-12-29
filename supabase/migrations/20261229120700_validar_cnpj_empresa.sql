-- E061 — função `validar_cnpj` e tabela `empresa` (grupo G03).
--
-- Fase F04. A função vem antes da tabela porque `ck_empresa_cnpj_digitos`
-- depende dela: é a única exceção admitida à ordem de blocos da E017.
--
-- Divergências registradas no PROGRESSO.md:
--   D-42  `empresa` não é declarada em `chave_mestra_alvo`: no registro do kit a
--         entidade `empresa` aponta para `singu_empresa_id`, que é outra coisa
--         (cadastro mestre do Singu, tratado na F18). `finance_empresa_id` é
--         preenchida pela integração da E297.

begin;

-- 1. validar_cnpj — aceita máscara e minúsculas, aceita CNPJ alfanumérico.
create or replace function public.validar_cnpj(cnpj text)
returns boolean
language plpgsql
immutable
strict
set search_path = public, pg_temp
as $$
declare
  v_texto text;
  v_pesos1 integer[] := array[5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  v_pesos2 integer[] := array[6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  -- Os pesos sao lidos de tras para frente: o ultimo elemento pesa sobre o primeiro digito.
  v_soma   integer;
  v_resto  integer;
  v_d1     integer;
  v_d2     integer;
  i        integer;
begin
  v_texto := upper(regexp_replace(cnpj, '[./ -]', '', 'g'));

  if v_texto !~ '^[0-9A-Z]{12}[0-9]{2}$' then
    return false;
  end if;

  if v_texto = '00000000000000' then
    return false;
  end if;

  v_soma := 0;
  for i in 1..12 loop
    v_soma := v_soma + (ascii(substr(v_texto, i, 1)) - 48) * v_pesos1[i];
  end loop;
  v_resto := v_soma % 11;
  v_d1 := case when v_resto < 2 then 0 else 11 - v_resto end;

  v_soma := 0;
  for i in 1..13 loop
    v_soma := v_soma + (ascii(substr(v_texto, i, 1)) - 48) * v_pesos2[i];
  end loop;
  v_resto := v_soma % 11;
  v_d2 := case when v_resto < 2 then 0 else 11 - v_resto end;

  return v_d1 = (ascii(substr(v_texto, 13, 1)) - 48)
     and v_d2 = (ascii(substr(v_texto, 14, 1)) - 48);
end;
$$;

comment on function public.validar_cnpj(text) is
  'Verdadeiro quando o texto é um CNPJ válido de 14 posições, inclusive alfanumérico. Aceita máscara e minúsculas; nulo devolve nulo.';

revoke all on function public.validar_cnpj(text) from public, anon, authenticated;
grant execute on function public.validar_cnpj(text) to authenticated, service_role;

-- 2. Tabela.
create table if not exists public.empresa (
  id                 uuid          not null default gen_random_uuid(),
  tenant_id          uuid          not null references public.tenants (id) on delete restrict,
  empresa_tenant_id  uuid          not null references public.tenants (id) on delete restrict,
  finance_empresa_id uuid,
  razao_social       text          not null,
  nome_fantasia      text,
  cnpj               text          not null,
  inscricao_estadual text,
  regime             text          not null,
  uf_id              uuid          not null references public.uf (id) on delete restrict,
  cidade             text          not null,
  endereco           text,
  cep                text,
  cnae_principal     text,
  matriz_id          uuid          references public.empresa (id) on delete restrict,
  radar_modalidade   text          not null default 'nao_habilitada',
  radar_limite_usd   numeric(14,2),
  radar_valido_ate   date,
  contribuinte_icms  boolean       not null default true,
  ativo              boolean       not null default true,
  cancelado_em       timestamptz,
  cancelado_por      uuid,
  motivo_cancelamento text,
  created_at         timestamptz   not null default now(),
  updated_at         timestamptz   not null default now(),
  created_by         uuid          default auth.uid(),
  updated_by         uuid,
  constraint pk_empresa primary key (id)
);

comment on table public.empresa is
  'As empresas do grupo que podem figurar como importadora, adquirente ou encomendante. Cada linha estende um tenants com os dados de importação; o cadastro mestre é do Finance.';
comment on column public.empresa.tenant_id is 'Coluna padrão de isolamento entre empresas.';
comment on column public.empresa.empresa_tenant_id is 'A empresa do grupo que esta linha detalha; tem sempre o mesmo valor de tenant_id.';
comment on column public.empresa.finance_empresa_id is 'Chave da empresa no Finance, dono do cadastro; preenchida pela integração (E297).';
comment on column public.empresa.razao_social is 'Razão social como consta no CNPJ.';
comment on column public.empresa.nome_fantasia is 'Nome fantasia da empresa.';
comment on column public.empresa.cnpj is
  'CNPJ de 14 posições, sem máscara e em maiúsculas; aceita alfanumérico e exige dígito verificador válido.';
comment on column public.empresa.inscricao_estadual is 'Inscrição estadual.';
comment on column public.empresa.regime is 'Regime tributário, do domínio regime_empresa.';
comment on column public.empresa.uf_id is 'Unidade da federação da sede.';
comment on column public.empresa.cidade is 'Cidade da sede.';
comment on column public.empresa.endereco is 'Endereço da sede.';
comment on column public.empresa.cep is 'CEP da sede.';
comment on column public.empresa.cnae_principal is 'CNAE principal da empresa.';
comment on column public.empresa.matriz_id is 'Empresa matriz, quando esta linha é filial.';
comment on column public.empresa.radar_modalidade is
  'Habilitação no RADAR Comércio Exterior: nao_habilitada, expressa, limitada ou ilimitada.';
comment on column public.empresa.radar_limite_usd is
  'Limite por seis meses consecutivos, em valor aduaneiro; a filial usa o limite e o saldo da matriz.';
comment on column public.empresa.radar_valido_ate is 'Validade da habilitação no RADAR.';
comment on column public.empresa.contribuinte_icms is 'Verdadeiro quando a empresa é contribuinte do ICMS.';
comment on column public.empresa.ativo is 'Falso quando a empresa sai do uso, sem apagar o histórico.';
comment on column public.empresa.cancelado_em is 'Momento do cancelamento do cadastro.';
comment on column public.empresa.cancelado_por is 'Quem cancelou o cadastro.';
comment on column public.empresa.motivo_cancelamento is 'Motivo do cancelamento, obrigatório quando há cancelado_em.';
comment on column public.empresa.created_at is 'Momento da criação da linha.';
comment on column public.empresa.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.empresa.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.empresa.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

-- 3. Unicidade e domínio.
alter table public.empresa drop constraint if exists uq_empresa_empresa_tenant_id;
alter table public.empresa add constraint uq_empresa_empresa_tenant_id unique (empresa_tenant_id);
alter table public.empresa drop constraint if exists uq_empresa_finance_empresa_id;
alter table public.empresa add constraint uq_empresa_finance_empresa_id unique (finance_empresa_id);
alter table public.empresa drop constraint if exists uq_empresa_cnpj;
alter table public.empresa add constraint uq_empresa_cnpj unique (cnpj);

alter table public.empresa drop constraint if exists ck_empresa_regime;
alter table public.empresa add constraint ck_empresa_regime
  check (regime in ('simples_nacional', 'lucro_presumido', 'lucro_real'));
alter table public.empresa drop constraint if exists ck_empresa_radar_modalidade;
alter table public.empresa add constraint ck_empresa_radar_modalidade
  check (radar_modalidade in ('nao_habilitada', 'expressa', 'limitada', 'ilimitada'));

-- 4. Regras.
alter table public.empresa drop constraint if exists ck_empresa_cnpj_formato;
alter table public.empresa add constraint ck_empresa_cnpj_formato
  check (cnpj ~ '^[0-9A-Z]{12}[0-9]{2}$');
alter table public.empresa drop constraint if exists ck_empresa_cnpj_digitos;
alter table public.empresa add constraint ck_empresa_cnpj_digitos
  check (public.validar_cnpj(cnpj));
alter table public.empresa drop constraint if exists ck_empresa_radar_limite_usd;
alter table public.empresa add constraint ck_empresa_radar_limite_usd
  check (radar_limite_usd is null or radar_limite_usd > 0);
alter table public.empresa drop constraint if exists ck_empresa_matriz;
alter table public.empresa add constraint ck_empresa_matriz
  check (matriz_id is null or matriz_id <> id);
alter table public.empresa drop constraint if exists ck_empresa_tenant;
alter table public.empresa add constraint ck_empresa_tenant
  check (tenant_id = empresa_tenant_id);
alter table public.empresa drop constraint if exists ck_empresa_cancelamento;
alter table public.empresa add constraint ck_empresa_cancelamento
  check (cancelado_em is null or btrim(coalesce(motivo_cancelamento, '')) <> '');

-- 5. tenant_id acompanha empresa_tenant_id: a fill padrão traria a empresa de quem
-- cadastra, não a empresa cadastrada.
create or replace function public.empresa_igualar_tenant()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  new.tenant_id := new.empresa_tenant_id;
  return new;
end;
$$;

comment on function public.empresa_igualar_tenant() is
  'Gatilho de before insert or update da empresa: tenant_id recebe empresa_tenant_id.';

revoke all on function public.empresa_igualar_tenant() from public, anon, authenticated;
grant execute on function public.empresa_igualar_tenant() to service_role;

drop trigger if exists trg_empresa_tenant on public.empresa;
create trigger trg_empresa_tenant
  before insert or update on public.empresa
  for each row execute function public.empresa_igualar_tenant();

drop trigger if exists trg_empresa_updated_at on public.empresa;
create trigger trg_empresa_updated_at
  before update on public.empresa
  for each row execute function public.comex_marcar_atualizacao();

-- 6. Índices.
create index if not exists idx_empresa_tenant_id on public.empresa (tenant_id);
create index if not exists idx_empresa_uf_id on public.empresa (uf_id);
create index if not exists idx_empresa_matriz_id on public.empresa (matriz_id);

-- 7. RLS e políticas (G03: todos da empresa leem; administrador e diretor escrevem;
-- só administrador cancela). São cinco políticas: a restritiva de tenant mais as quatro de papel.
alter table public.empresa enable row level security;

drop policy if exists tenant_isolation_empresa on public.empresa;
create policy tenant_isolation_empresa on public.empresa
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists empresa_leitura on public.empresa;
create policy empresa_leitura on public.empresa
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists empresa_insercao on public.empresa;
create policy empresa_insercao on public.empresa
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin', 'diretor']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists empresa_alteracao on public.empresa;
create policy empresa_alteracao on public.empresa
  for update to authenticated
  using ((select public.comex_papel_em(array['admin', 'diretor']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['admin', 'diretor']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists empresa_cancelamento on public.empresa;
create policy empresa_cancelamento on public.empresa
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

-- 8. Privilégios.
revoke all on public.empresa from public, anon, authenticated;
grant select, insert, update on public.empresa to authenticated;
grant all on public.empresa to service_role;

-- 9. Prova.
do $prova$
declare
  v_faltando text;
  v_pol      integer;
  v_caso     text;
  v_esperado boolean;
begin
  if not exists (
    select 1 from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = 'validar_cnpj'
      and p.provolatile = 'i' and p.proisstrict) then
    raise exception 'E061: public.validar_cnpj(text) nao existe, nao e IMMUTABLE ou nao e STRICT';
  end if;

  if has_function_privilege('anon', 'public.validar_cnpj(text)', 'execute') then
    raise exception 'E061: anon nao pode executar public.validar_cnpj(text)';
  end if;

  if not has_function_privilege('authenticated', 'public.validar_cnpj(text)', 'execute') then
    raise exception 'E061: authenticated precisa executar public.validar_cnpj(text)';
  end if;

  for v_caso, v_esperado in
    select * from (values
      ('11222333000181', true), ('12ABC34501DE35', true),
      ('11.222.333/0001-81', true), ('12abc34501de35', true),
      ('11222333000180', false), ('00000000000000', false),
      ('12ABC34501DE36', false), ('12ABC34501DEA5', false)) as t (cnpj, esperado)
  loop
    if public.validar_cnpj(v_caso) is distinct from v_esperado then
      raise exception 'E061: validar_cnpj(%) devolveu %, esperado %', v_caso,
        public.validar_cnpj(v_caso), v_esperado;
    end if;
  end loop;

  select string_agg(item, '; ') into v_faltando
    from (select 'tabela' as item where to_regclass('public.empresa') is null
          union all
          select 'gatilho trg_empresa_updated_at' where not exists (
            select 1 from pg_trigger
             where tgrelid = 'public.empresa'::regclass and tgname = 'trg_empresa_updated_at')
          union all
          select 'gatilho trg_empresa_tenant' where not exists (
            select 1 from pg_trigger
             where tgrelid = 'public.empresa'::regclass and tgname = 'trg_empresa_tenant')
          union all
          select 'RLS' where not (
            select relrowsecurity from pg_class where oid = 'public.empresa'::regclass)
          union all
          select 'indice ' || nome from unnest(array[
            'idx_empresa_tenant_id', 'idx_empresa_uf_id', 'idx_empresa_matriz_id']) as nome
           where not exists (select 1 from pg_indexes
                              where schemaname = 'public' and tablename = 'empresa'
                                and indexname = nome)
          union all
          select 'restringe ' || nome from unnest(array[
            'uq_empresa_empresa_tenant_id', 'uq_empresa_finance_empresa_id', 'uq_empresa_cnpj',
            'ck_empresa_regime', 'ck_empresa_radar_modalidade', 'ck_empresa_cnpj_formato',
            'ck_empresa_cnpj_digitos', 'ck_empresa_radar_limite_usd', 'ck_empresa_matriz',
            'ck_empresa_tenant', 'ck_empresa_cancelamento']) as nome
           where not exists (select 1 from pg_constraint
                              where conrelid = 'public.empresa'::regclass and conname = nome)
         ) as faltas;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'empresa';
  if v_pol <> 5 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas: ' || v_pol || ' (esperado 5)';
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'empresa' and permissive = 'RESTRICTIVE';
  if v_pol <> 1 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'restritiva: ' || v_pol || ' (esperado 1)';
  end if;

  if has_table_privilege('anon', 'public.empresa', 'select')
     or not has_table_privilege('authenticated', 'public.empresa', 'select')
     or not has_table_privilege('authenticated', 'public.empresa', 'insert')
     or has_table_privilege('authenticated', 'public.empresa', 'delete')
     or not has_table_privilege('service_role', 'public.empresa', 'select') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'privilegios';
  end if;

  if v_faltando is not null then
    raise exception 'E061 incompleta: %', v_faltando;
  end if;
end
$prova$;

commit;
