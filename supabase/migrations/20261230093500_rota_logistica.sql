-- E047 - tabela de referencia `rota_logistica`
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Sem carga nesta etapa (D-47): os tempos de transito vem da pesquisa de rotas, que
-- depende de `parceiro` (armadores), tabela da fase F04. A rota nasce vazia.
-- Divergencia (D-47b): `armador_parceiro_id` fica sem FK porque `parceiro` pertence
-- a uma fase posterior; a FK e criada na E1xx, quando `parceiro` existir.

begin;

create table if not exists public.rota_logistica (
  id                  uuid        not null default gen_random_uuid(),
  origem_id             uuid          not null,
  destino_id            uuid          not null,
  modal                 text          not null,
  transit_min_dias      smallint,
  transit_tipico_dias   smallint      not null,
  transit_max_dias      smallint,
  com_transbordo        boolean,
  armador_parceiro_id   uuid,
  servico               text,
  frequencia            text,
  fonte_url             text,
  conferido_em          date,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_rota_logistica primary key (id)
);

comment on table public.rota_logistica is
  'Tempo de transito tipico entre origem e destino, por modal. Base do simulador de prazos.';

comment on column public.rota_logistica.origem_id is 'Local de origem da rota.';
comment on column public.rota_logistica.destino_id is 'Local de destino da rota.';
comment on column public.rota_logistica.modal is 'Modal usado: maritimo_fcl, maritimo_lcl, aereo, courier ou rodoviario.';
comment on column public.rota_logistica.transit_min_dias is 'Menor prazo observado em dias.';
comment on column public.rota_logistica.transit_tipico_dias is 'Prazo tipico em dias.';
comment on column public.rota_logistica.transit_max_dias is 'Maior prazo observado em dias.';
comment on column public.rota_logistica.com_transbordo is 'Verdadeiro quando a rota tem transbordo.';
comment on column public.rota_logistica.armador_parceiro_id is 'Armador que opera o servico, quando houver.';
comment on column public.rota_logistica.servico is 'Nome do servico ou joint service.';
comment on column public.rota_logistica.frequencia is 'Frequencia declarada do servico.';
comment on column public.rota_logistica.fonte_url is 'Origem do dado.';
comment on column public.rota_logistica.conferido_em is 'Dia em que o dado foi conferido; vazio indica a conferir.';

alter table public.rota_logistica drop constraint if exists fk_rota_logistica_origem;
alter table public.rota_logistica add constraint fk_rota_logistica_origem
  foreign key (origem_id) references public.local_logistico(id) on delete restrict;
alter table public.rota_logistica drop constraint if exists fk_rota_logistica_destino;
alter table public.rota_logistica add constraint fk_rota_logistica_destino
  foreign key (destino_id) references public.local_logistico(id) on delete restrict;
alter table public.rota_logistica drop constraint if exists ck_rota_logistica_modal;
alter table public.rota_logistica add constraint ck_rota_logistica_modal
  check (modal in ('maritimo_fcl','maritimo_lcl','aereo','courier','rodoviario'));
alter table public.rota_logistica drop constraint if exists ck_rota_logistica_locais;
alter table public.rota_logistica add constraint ck_rota_logistica_locais
  check (origem_id <> destino_id);
alter table public.rota_logistica drop constraint if exists ck_rota_logistica_prazos;
alter table public.rota_logistica add constraint ck_rota_logistica_prazos
  check (transit_tipico_dias > 0
     and (transit_min_dias is null or transit_min_dias <= transit_tipico_dias)
     and (transit_max_dias is null or transit_max_dias >= transit_tipico_dias));
alter table public.rota_logistica drop constraint if exists uq_rota_logistica_servico;
alter table public.rota_logistica add constraint uq_rota_logistica_servico
  unique (origem_id, destino_id, modal, armador_parceiro_id, servico);

drop trigger if exists trg_rota_logistica_updated_at on public.rota_logistica;
create trigger trg_rota_logistica_updated_at
  before update on public.rota_logistica
  for each row execute function public.comex_marcar_atualizacao();

alter table public.rota_logistica enable row level security;

drop policy if exists rota_logistica_leitura on public.rota_logistica;
create policy rota_logistica_leitura on public.rota_logistica
  for select to authenticated using (true);

drop policy if exists rota_logistica_insercao on public.rota_logistica;
create policy rota_logistica_insercao on public.rota_logistica
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists rota_logistica_alteracao on public.rota_logistica;
create policy rota_logistica_alteracao on public.rota_logistica
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.rota_logistica from public, anon, authenticated;
grant select, insert, update on public.rota_logistica to authenticated;
grant all on public.rota_logistica to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.rota_logistica') is null then raise exception 'E047 incompleta: rota_logistica ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='rota_logistica' and c.relrowsecurity) then
    raise exception 'E047 incompleta: rota_logistica sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='rota_logistica';
  if v_n <> 3 then raise exception 'E047 incompleta: rota_logistica tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.rota_logistica','select')
     or not has_table_privilege('authenticated','public.rota_logistica','select')
     or not has_table_privilege('service_role','public.rota_logistica','select') then
    raise exception 'E047 incompleta: privilegios de rota_logistica';
  end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.rota_logistica'::regclass and conname='ck_rota_logistica_prazos')) then raise exception 'E047 incompleta: ck de prazos ausente'; end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.rota_logistica'::regclass and conname='uq_rota_logistica_servico')) then raise exception 'E047 incompleta: uq de servico ausente'; end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.rota_logistica'::regclass and conname='fk_rota_logistica_origem')) then raise exception 'E047 incompleta: fk de origem ausente'; end if;
end
$prova$;

commit;
