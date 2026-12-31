-- E057 - tabela `medida_defesa_comercial`, com antidumping em vigor
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- Gravada tambem pelo conector (`service_role`).
-- D-57: a carga fica para a E0xx, porque cada linha depende de um ato
-- normativo especifico e de uma NCM conferida. A tabela nasce vazia, pronta
-- para receber o que o verificador de conformidade consulta.

begin;

create table if not exists public.medida_defesa_comercial (
  id                  uuid        not null default gen_random_uuid(),
  tipo                  text          not null,
  ncm_prefixo           text          not null,
  produto_descricao     text          not null,
  pais_origem_id        uuid          not null,
  tipo_direito          text          not null,
  valor                 numeric(14,4) not null,
  unidade               text          not null,
  excecoes              jsonb         not null default '[]'::jsonb,
  ato_normativo         text          not null,
  vigencia_inicio       date          not null,
  vigencia_fim          date,
  fonte_url             text,
  conferido_em          date,
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_medida_defesa_comercial primary key (id)
);

comment on table public.medida_defesa_comercial is
  'Antidumping e medidas parecidas em vigor, por NCM e pais de origem.';

comment on column public.medida_defesa_comercial.tipo is 'Tipo: antidumping, salvaguarda ou compensatoria.';
comment on column public.medida_defesa_comercial.ncm_prefixo is 'Codigo de 8 digitos da NCM ou apenas o prefixo.';
comment on column public.medida_defesa_comercial.pais_origem_id is 'Pais de origem atingido pela medida.';
comment on column public.medida_defesa_comercial.tipo_direito is 'Tipo do direito: ad_valorem, especifica ou mista.';
comment on column public.medida_defesa_comercial.excecoes is 'Exportadores com direito diferente, com o valor de cada um.';
comment on column public.medida_defesa_comercial.ato_normativo is 'Resolucao ou circular que criou a medida.';

alter table public.medida_defesa_comercial drop constraint if exists fk_medida_defesa_pais;
alter table public.medida_defesa_comercial add constraint fk_medida_defesa_pais
  foreign key (pais_origem_id) references public.pais(id) on delete restrict;
alter table public.medida_defesa_comercial drop constraint if exists ck_medida_defesa_tipo;
alter table public.medida_defesa_comercial add constraint ck_medida_defesa_tipo
  check (tipo in ('antidumping','salvaguarda','compensatoria'));
alter table public.medida_defesa_comercial drop constraint if exists ck_medida_defesa_direito;
alter table public.medida_defesa_comercial add constraint ck_medida_defesa_direito
  check (tipo_direito in ('ad_valorem','especifica','mista'));
alter table public.medida_defesa_comercial drop constraint if exists ck_medida_defesa_prefixo;
alter table public.medida_defesa_comercial add constraint ck_medida_defesa_prefixo
  check (ncm_prefixo ~ '^[0-9]{2,8}$');
alter table public.medida_defesa_comercial drop constraint if exists ck_medida_defesa_vigencia;
alter table public.medida_defesa_comercial add constraint ck_medida_defesa_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);
alter table public.medida_defesa_comercial drop constraint if exists ck_medida_defesa_valor;
alter table public.medida_defesa_comercial add constraint ck_medida_defesa_valor
  check (valor >= 0);

create index if not exists idx_medida_defesa_busca
  on public.medida_defesa_comercial (ncm_prefixo text_pattern_ops, pais_origem_id);

drop trigger if exists trg_medida_defesa_comercial_updated_at on public.medida_defesa_comercial;
create trigger trg_medida_defesa_comercial_updated_at
  before update on public.medida_defesa_comercial
  for each row execute function public.comex_marcar_atualizacao();

drop policy if exists medida_defesa_comercial_leitura on public.medida_defesa_comercial;
create policy medida_defesa_comercial_leitura on public.medida_defesa_comercial
  for select to authenticated using (true);

drop policy if exists medida_defesa_comercial_insercao on public.medida_defesa_comercial;
create policy medida_defesa_comercial_insercao on public.medida_defesa_comercial
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists medida_defesa_comercial_alteracao on public.medida_defesa_comercial;
create policy medida_defesa_comercial_alteracao on public.medida_defesa_comercial
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

alter table public.medida_defesa_comercial enable row level security;

revoke all on public.medida_defesa_comercial from public, anon, authenticated;
grant select, insert, update on public.medida_defesa_comercial to authenticated;
grant all on public.medida_defesa_comercial to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.medida_defesa_comercial') is null then raise exception 'E057 incompleta: medida_defesa_comercial ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='medida_defesa_comercial' and c.relrowsecurity) then
    raise exception 'E057 incompleta: medida_defesa_comercial sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='medida_defesa_comercial';
  if v_n <> 3 then raise exception 'E057 incompleta: medida_defesa_comercial tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.medida_defesa_comercial','select')
     or not has_table_privilege('authenticated','public.medida_defesa_comercial','select')
     or not has_table_privilege('service_role','public.medida_defesa_comercial','select') then
    raise exception 'E057 incompleta: privilegios de medida_defesa_comercial';
  end if;
  if not (exists (select 1 from pg_indexes where schemaname='public' and indexname='idx_medida_defesa_busca')) then raise exception 'E057 incompleta: indice de busca ausente'; end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.medida_defesa_comercial'::regclass and conname='ck_medida_defesa_tipo')) then raise exception 'E057 incompleta: ck de tipo ausente'; end if;
end
$prova$;

commit;
