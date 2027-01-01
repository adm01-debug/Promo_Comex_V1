-- E050 - tabela de referencia `ncm`
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Tambem gravada pelo conector da tabela oficial (`service_role`).
-- Sem carga nesta etapa (D-50): a NCM tem mais de 10 mil linhas e vem da tabela
-- oficial pela E0xx de importacao. O campo `busca` e mantido por gatilho, para a
-- pesquisa textual nao depender do aplicativo.

begin;

create table if not exists public.ncm (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  descricao             text          not null,
  descricao_completa    text,
  capitulo              text          not null,
  posicao               text          not null,
  subposicao            text          not null,
  unidade_estatistica   text,
  vigencia_inicio       date,
  vigencia_fim          date,
  ativo                 boolean       not null default true,
  gifts_ncm_id          uuid,
  busca                 tsvector,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_ncm primary key (id)
);

comment on table public.ncm is
  'Nomenclatura Comum do Mercosul, sincronizada da tabela oficial, usada na classificacao fiscal.';

comment on column public.ncm.codigo is 'Codigo de 8 digitos da NCM, sem pontos.';
comment on column public.ncm.descricao is 'Descricao da NCM.';
comment on column public.ncm.descricao_completa is 'Descricao com a hierarquia do capitulo e da posicao.';
comment on column public.ncm.capitulo is 'Dois primeiros digitos da NCM.';
comment on column public.ncm.posicao is 'Quatro primeiros digitos da NCM.';
comment on column public.ncm.subposicao is 'Seis primeiros digitos da NCM.';
comment on column public.ncm.unidade_estatistica is 'Unidade estatistica exigida na declaracao.';
comment on column public.ncm.vigencia_inicio is 'Primeiro dia de vigencia da NCM.';
comment on column public.ncm.vigencia_fim is 'Ultimo dia de vigencia; vazio indica vigente.';
comment on column public.ncm.ativo is 'Falso quando a NCM sai da lista, sem apagar o historico.';
comment on column public.ncm.gifts_ncm_id is 'Id em ncm_codes do Gifts, dono do NCM de produto de catalogo.';
comment on column public.ncm.busca is 'Descricao preparada para busca textual, mantida por gatilho.';

alter table public.ncm drop constraint if exists uq_ncm_codigo;
alter table public.ncm add constraint uq_ncm_codigo unique (codigo);
alter table public.ncm drop constraint if exists ck_ncm_codigo;
alter table public.ncm add constraint ck_ncm_codigo check (codigo ~ '^[0-9]{8}$');
alter table public.ncm drop constraint if exists ck_ncm_hierarquia;
alter table public.ncm add constraint ck_ncm_hierarquia
  check (capitulo = left(codigo, 2) and posicao = left(codigo, 4)
     and subposicao = left(codigo, 6));
alter table public.ncm drop constraint if exists ck_ncm_vigencia;
alter table public.ncm add constraint ck_ncm_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);

create index if not exists idx_ncm_capitulo on public.ncm (capitulo);
create index if not exists idx_ncm_busca on public.ncm using gin (busca);

-- Gatilho de busca: mantem a coluna textual em dia, sem depender do aplicativo.
create or replace function public.comex_ncm_busca()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $fn$
begin
  new.busca := to_tsvector('portuguese',
    coalesce(new.codigo, '') || ' ' ||
    coalesce(new.descricao, '') || ' ' ||
    coalesce(new.descricao_completa, ''));
  return new;
end
$fn$;

comment on function public.comex_ncm_busca() is
  'Mantem a coluna `busca` da NCM a partir do codigo e da descricao.';
revoke all on function public.comex_ncm_busca() from public, anon, authenticated;
grant execute on function public.comex_ncm_busca() to service_role;

drop trigger if exists trg_ncm_busca on public.ncm;
create trigger trg_ncm_busca
  before insert or update of codigo, descricao, descricao_completa on public.ncm
  for each row execute function public.comex_ncm_busca();

drop trigger if exists trg_ncm_updated_at on public.ncm;
create trigger trg_ncm_updated_at
  before update on public.ncm
  for each row execute function public.comex_marcar_atualizacao();

alter table public.ncm enable row level security;

drop policy if exists ncm_leitura on public.ncm;
create policy ncm_leitura on public.ncm
  for select to authenticated using (true);

drop policy if exists ncm_insercao on public.ncm;
create policy ncm_insercao on public.ncm
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists ncm_alteracao on public.ncm;
create policy ncm_alteracao on public.ncm
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.ncm from public, anon, authenticated;
grant select, insert, update on public.ncm to authenticated;
grant all on public.ncm to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.ncm') is null then raise exception 'E050 incompleta: ncm ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='ncm' and c.relrowsecurity) then
    raise exception 'E050 incompleta: ncm sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='ncm';
  if v_n <> 3 then raise exception 'E050 incompleta: ncm tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.ncm','select')
     or not has_table_privilege('authenticated','public.ncm','select')
     or not has_table_privilege('service_role','public.ncm','select') then
    raise exception 'E050 incompleta: privilegios de ncm';
  end if;
  if not (exists (select 1 from pg_indexes where schemaname='public' and indexname='idx_ncm_busca')) then raise exception 'E050 incompleta: indice de busca ausente'; end if;
  if not (exists (select 1 from pg_trigger where tgname='trg_ncm_busca' and tgrelid='public.ncm'::regclass)) then raise exception 'E050 incompleta: gatilho de busca ausente'; end if;
  if not (exists (select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname='comex_ncm_busca')) then raise exception 'E050 incompleta: funcao de busca ausente'; end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.ncm'::regclass and conname='ck_ncm_hierarquia')) then raise exception 'E050 incompleta: ck de hierarquia ausente'; end if;
end
$prova$;

commit;
