-- E058 - tabela `beneficio_fiscal_uf`, com os regimes estaduais de ICMS
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- Gravada tambem pelo conector (`service_role`).
-- Base do comparador de porto e estado.
-- D-58: a carga fica para a E0xx, por regime e com a lei estadual de cada um:
-- carga efetiva errada muda a decisao de porto e o preco final.

begin;

create table if not exists public.beneficio_fiscal_uf (
  id                  uuid        not null default gen_random_uuid(),
  uf_id                         uuid          not null,
  codigo                        text          not null,
  nome                          text          not null,
  tipo                          text          not null,
  publico                       text          not null,
  carga_efetiva_interna_pct         numeric(6,2),
  carga_efetiva_interestadual_pct   numeric(6,2),
  antecipacao_pct               numeric(6,2),
  taxa_fundo_pct                numeric(6,2),
  aliquota_destacada_interna_pct numeric(6,3),
  exige_garantia                boolean,
  requisitos_md                 text,
  riscos_md                     text,
  base_legal                    text,
  fonte_url                     text,
  vigencia_inicio               date,
  vigencia_fim                  date,
  conferido_em                  date,
  ativo                         boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_beneficio_fiscal_uf primary key (id)
);

comment on table public.beneficio_fiscal_uf is
  'Regimes estaduais de ICMS na importacao. Base do comparador de porto e estado.';

comment on column public.beneficio_fiscal_uf.codigo is 'Codigo do regime: SC_TTD_409, ES_FUNDAP.';
comment on column public.beneficio_fiscal_uf.tipo is 'Tipo: isencao, reducao_base, credito_presumido, diferimento ou regime_especial.';
comment on column public.beneficio_fiscal_uf.publico is 'Publico: qualquer, industria, comercio, centro_distribuicao ou importador_contribuinte.';
comment on column public.beneficio_fiscal_uf.carga_efetiva_interna_pct is 'Carga efetiva na saida interna.';
comment on column public.beneficio_fiscal_uf.carga_efetiva_interestadual_pct is 'Carga efetiva na saida interestadual.';
comment on column public.beneficio_fiscal_uf.aliquota_destacada_interna_pct is 'Aliquota que o regime manda destacar na saida interna; vazio indica sem ganho calculado.';
comment on column public.beneficio_fiscal_uf.riscos_md is 'O que a empresa perde ou arrisca ao entrar no regime.';
comment on column public.beneficio_fiscal_uf.conferido_em is 'Data da conferencia; vazio faz o comparador avisar.';

alter table public.beneficio_fiscal_uf drop constraint if exists fk_beneficio_fiscal_uf;
alter table public.beneficio_fiscal_uf add constraint fk_beneficio_fiscal_uf
  foreign key (uf_id) references public.uf(id) on delete restrict;
alter table public.beneficio_fiscal_uf drop constraint if exists ck_beneficio_fiscal_tipo;
alter table public.beneficio_fiscal_uf add constraint ck_beneficio_fiscal_tipo
  check (tipo in ('isencao','reducao_base','credito_presumido','diferimento','regime_especial'));
alter table public.beneficio_fiscal_uf drop constraint if exists ck_beneficio_fiscal_publico;
alter table public.beneficio_fiscal_uf add constraint ck_beneficio_fiscal_publico
  check (publico in ('qualquer','industria','comercio','centro_distribuicao','importador_contribuinte'));
alter table public.beneficio_fiscal_uf drop constraint if exists ck_beneficio_fiscal_vigencia;
alter table public.beneficio_fiscal_uf add constraint ck_beneficio_fiscal_vigencia
  check (vigencia_fim is null or vigencia_inicio is null or vigencia_fim >= vigencia_inicio);
alter table public.beneficio_fiscal_uf drop constraint if exists uq_beneficio_fiscal;
alter table public.beneficio_fiscal_uf add constraint uq_beneficio_fiscal
  unique nulls not distinct (codigo, vigencia_inicio);

create index if not exists idx_beneficio_fiscal_uf
  on public.beneficio_fiscal_uf (uf_id, ativo);

drop trigger if exists trg_beneficio_fiscal_uf_updated_at on public.beneficio_fiscal_uf;
create trigger trg_beneficio_fiscal_uf_updated_at
  before update on public.beneficio_fiscal_uf
  for each row execute function public.comex_marcar_atualizacao();

drop policy if exists beneficio_fiscal_uf_leitura on public.beneficio_fiscal_uf;
create policy beneficio_fiscal_uf_leitura on public.beneficio_fiscal_uf
  for select to authenticated using (true);

drop policy if exists beneficio_fiscal_uf_insercao on public.beneficio_fiscal_uf;
create policy beneficio_fiscal_uf_insercao on public.beneficio_fiscal_uf
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists beneficio_fiscal_uf_alteracao on public.beneficio_fiscal_uf;
create policy beneficio_fiscal_uf_alteracao on public.beneficio_fiscal_uf
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

alter table public.beneficio_fiscal_uf enable row level security;

revoke all on public.beneficio_fiscal_uf from public, anon, authenticated;
grant select, insert, update on public.beneficio_fiscal_uf to authenticated;
grant all on public.beneficio_fiscal_uf to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.beneficio_fiscal_uf') is null then raise exception 'E058 incompleta: beneficio_fiscal_uf ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='beneficio_fiscal_uf' and c.relrowsecurity) then
    raise exception 'E058 incompleta: beneficio_fiscal_uf sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='beneficio_fiscal_uf';
  if v_n <> 3 then raise exception 'E058 incompleta: beneficio_fiscal_uf tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.beneficio_fiscal_uf','select')
     or not has_table_privilege('authenticated','public.beneficio_fiscal_uf','select')
     or not has_table_privilege('service_role','public.beneficio_fiscal_uf','select') then
    raise exception 'E058 incompleta: privilegios de beneficio_fiscal_uf';
  end if;
  if not (exists (select 1 from pg_constraint where conname='uq_beneficio_fiscal' and pg_get_constraintdef(oid) ilike '%NULLS NOT DISTINCT%')) then raise exception 'E058 incompleta: uq nula nao distinta'; end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.beneficio_fiscal_uf'::regclass and conname='ck_beneficio_fiscal_publico')) then raise exception 'E058 incompleta: ck de publico ausente'; end if;
end
$prova$;

commit;
