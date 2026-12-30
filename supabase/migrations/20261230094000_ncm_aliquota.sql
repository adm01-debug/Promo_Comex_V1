-- E052 - tabela `ncm_aliquota`, com vigencia
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- Gravada tambem pelo conector da tabela oficial (`service_role`).
-- Nunca se apaga: fecha-se a vigencia e insere-se a linha nova.

begin;

create table if not exists public.ncm_aliquota (
  id                  uuid        not null default gen_random_uuid(),
  ncm_id                uuid          not null,
  tributo_id            uuid          not null,
  tipo                  text          not null default 'ad_valorem',
  aliquota_pct          numeric(8,4),
  valor_especifico      numeric(14,4),
  unidade_especifica    text,
  ex_codigo             text,
  vigencia_inicio       date          not null,
  vigencia_fim          date,
  fonte                 text          not null,
  fonte_url             text,
  conferido_em          date,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_ncm_aliquota primary key (id)
);

comment on table public.ncm_aliquota is
  'Aliquota de cada tributo por NCM, com vigencia. A linha antiga nao se apaga: fecha-se a vigencia.';

comment on column public.ncm_aliquota.ncm_id is 'NCM a que a aliquota se aplica.';
comment on column public.ncm_aliquota.tributo_id is 'Tributo a que a aliquota se refere.';
comment on column public.ncm_aliquota.tipo is 'Tipo: ad_valorem, especifica ou mista.';
comment on column public.ncm_aliquota.aliquota_pct is 'Aliquota percentual.';
comment on column public.ncm_aliquota.valor_especifico is 'Valor por unidade, quando a aliquota e especifica.';
comment on column public.ncm_aliquota.unidade_especifica is 'Unidade do valor especifico: USD/kg, USD/un.';
comment on column public.ncm_aliquota.ex_codigo is 'Destaque ou ex-tarifario a que a aliquota se aplica.';
comment on column public.ncm_aliquota.vigencia_inicio is 'Primeiro dia de vigencia.';
comment on column public.ncm_aliquota.vigencia_fim is 'Ultimo dia de vigencia; vazio indica vigente.';
comment on column public.ncm_aliquota.fonte is 'Origem do dado: tec, tipi, lc214 ou manual.';
comment on column public.ncm_aliquota.conferido_em is 'Data em que a aliquota foi conferida; vazio indica a conferir.';

alter table public.ncm_aliquota drop constraint if exists fk_ncm_aliquota_ncm;
alter table public.ncm_aliquota add constraint fk_ncm_aliquota_ncm
  foreign key (ncm_id) references public.ncm(id) on delete restrict;
alter table public.ncm_aliquota drop constraint if exists fk_ncm_aliquota_tributo;
alter table public.ncm_aliquota add constraint fk_ncm_aliquota_tributo
  foreign key (tributo_id) references public.tributo(id) on delete restrict;
alter table public.ncm_aliquota drop constraint if exists ck_ncm_aliquota_tipo;
alter table public.ncm_aliquota add constraint ck_ncm_aliquota_tipo
  check (tipo in ('ad_valorem','especifica','mista'));
alter table public.ncm_aliquota drop constraint if exists ck_ncm_aliquota_vigencia;
alter table public.ncm_aliquota add constraint ck_ncm_aliquota_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);
alter table public.ncm_aliquota drop constraint if exists ck_ncm_aliquota_valor;
alter table public.ncm_aliquota add constraint ck_ncm_aliquota_valor
  check (tipo <> 'ad_valorem' or aliquota_pct is not null);
alter table public.ncm_aliquota drop constraint if exists uq_ncm_aliquota;
alter table public.ncm_aliquota add constraint uq_ncm_aliquota
  unique nulls not distinct (ncm_id, tributo_id, ex_codigo, vigencia_inicio);

create index if not exists idx_ncm_aliquota_busca
  on public.ncm_aliquota (ncm_id, tributo_id, vigencia_inicio desc);

drop trigger if exists trg_ncm_aliquota_updated_at on public.ncm_aliquota;
create trigger trg_ncm_aliquota_updated_at
  before update on public.ncm_aliquota
  for each row execute function public.comex_marcar_atualizacao();

alter table public.ncm_aliquota enable row level security;

drop policy if exists ncm_aliquota_leitura on public.ncm_aliquota;
create policy ncm_aliquota_leitura on public.ncm_aliquota
  for select to authenticated using (true);

drop policy if exists ncm_aliquota_insercao on public.ncm_aliquota;
create policy ncm_aliquota_insercao on public.ncm_aliquota
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists ncm_aliquota_alteracao on public.ncm_aliquota;
create policy ncm_aliquota_alteracao on public.ncm_aliquota
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.ncm_aliquota from public, anon, authenticated;
grant select, insert, update on public.ncm_aliquota to authenticated;
grant all on public.ncm_aliquota to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.ncm_aliquota') is null then raise exception 'E052 incompleta: ncm_aliquota ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='ncm_aliquota' and c.relrowsecurity) then
    raise exception 'E052 incompleta: ncm_aliquota sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='ncm_aliquota';
  if v_n <> 3 then raise exception 'E052 incompleta: ncm_aliquota tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.ncm_aliquota','select')
     or not has_table_privilege('authenticated','public.ncm_aliquota','select')
     or not has_table_privilege('service_role','public.ncm_aliquota','select') then
    raise exception 'E052 incompleta: privilegios de ncm_aliquota';
  end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.ncm_aliquota'::regclass and conname='uq_ncm_aliquota' and pg_get_constraintdef(oid) ilike '%%NULLS NOT DISTINCT%%')) then raise exception 'E052 incompleta: uq nula nao distinta'; end if;
  if not (exists (select 1 from pg_indexes where schemaname='public' and indexname='idx_ncm_aliquota_busca')) then raise exception 'E052 incompleta: indice de busca ausente'; end if;
end
$prova$;

commit;
