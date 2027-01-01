-- E048 - tabela de referencia `tarifa_local`
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Sem carga nesta etapa (D-48): as tarifas publicas de terminal entram pela tela de
-- cadastros e pela pesquisa de tarifas; nao estao no repositorio.

begin;

create table if not exists public.tarifa_local (
  id                  uuid        not null default gen_random_uuid(),
  local_id              uuid          not null,
  servico               text          not null,
  base                  text          not null,
  valor                 numeric(14,4) not null,
  moeda_id              uuid          not null,
  periodo_dias          smallint,
  ordem_periodo         smallint,
  minimo                numeric(14,2),
  tipo_conteiner_id     uuid,
  vigencia_inicio       date          not null,
  vigencia_fim          date,
  fonte_url             text,
  conferido_em          date,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_tarifa_local primary key (id)
);

comment on table public.tarifa_local is
  'Tarifas publicas de terminais e recintos, para estimar o custo no destino.';

comment on column public.tarifa_local.local_id is 'Terminal ou recinto da tarifa.';
comment on column public.tarifa_local.servico is 'Servico cobrado: armazenagem, capatazia, escaneamento, posicionamento, pesagem, liberacao.';
comment on column public.tarifa_local.base is 'Base do calculo: pct_cif, por_conteiner, por_tonelada, por_m3 ou fixo.';
comment on column public.tarifa_local.valor is 'Valor da tarifa na moeda indicada.';
comment on column public.tarifa_local.moeda_id is 'Moeda do valor.';
comment on column public.tarifa_local.periodo_dias is 'Tamanho do periodo de armazenagem, quando a tarifa e por periodo.';
comment on column public.tarifa_local.ordem_periodo is 'Ordem do periodo: 1o periodo, 2o periodo.';
comment on column public.tarifa_local.minimo is 'Valor minimo cobrado, quando houver.';
comment on column public.tarifa_local.tipo_conteiner_id is 'Tipo de conteiner ao qual a tarifa se aplica.';
comment on column public.tarifa_local.vigencia_inicio is 'Primeiro dia de vigencia da tarifa.';
comment on column public.tarifa_local.vigencia_fim is 'Ultimo dia de vigencia; vazio indica vigente.';
comment on column public.tarifa_local.fonte_url is 'Origem publica do valor.';
comment on column public.tarifa_local.conferido_em is 'Dia em que o valor foi conferido; vazio indica a conferir.';

alter table public.tarifa_local drop constraint if exists fk_tarifa_local_local;
alter table public.tarifa_local add constraint fk_tarifa_local_local
  foreign key (local_id) references public.local_logistico(id) on delete restrict;
alter table public.tarifa_local drop constraint if exists fk_tarifa_local_moeda;
alter table public.tarifa_local add constraint fk_tarifa_local_moeda
  foreign key (moeda_id) references public.moeda(id) on delete restrict;
alter table public.tarifa_local drop constraint if exists fk_tarifa_local_tipo_conteiner;
alter table public.tarifa_local add constraint fk_tarifa_local_tipo_conteiner
  foreign key (tipo_conteiner_id) references public.tipo_conteiner(id) on delete restrict;
alter table public.tarifa_local drop constraint if exists ck_tarifa_local_base;
alter table public.tarifa_local add constraint ck_tarifa_local_base
  check (base in ('pct_cif','por_conteiner','por_tonelada','por_m3','fixo'));
alter table public.tarifa_local drop constraint if exists ck_tarifa_local_valor;
alter table public.tarifa_local add constraint ck_tarifa_local_valor check (valor >= 0);
alter table public.tarifa_local drop constraint if exists ck_tarifa_local_vigencia;
alter table public.tarifa_local add constraint ck_tarifa_local_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);

create index if not exists idx_tarifa_local_servico
  on public.tarifa_local (local_id, servico, vigencia_inicio desc);

drop trigger if exists trg_tarifa_local_updated_at on public.tarifa_local;
create trigger trg_tarifa_local_updated_at
  before update on public.tarifa_local
  for each row execute function public.comex_marcar_atualizacao();

alter table public.tarifa_local enable row level security;

drop policy if exists tarifa_local_leitura on public.tarifa_local;
create policy tarifa_local_leitura on public.tarifa_local
  for select to authenticated using (true);

drop policy if exists tarifa_local_insercao on public.tarifa_local;
create policy tarifa_local_insercao on public.tarifa_local
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists tarifa_local_alteracao on public.tarifa_local;
create policy tarifa_local_alteracao on public.tarifa_local
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.tarifa_local from public, anon, authenticated;
grant select, insert, update on public.tarifa_local to authenticated;
grant all on public.tarifa_local to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.tarifa_local') is null then raise exception 'E048 incompleta: tarifa_local ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='tarifa_local' and c.relrowsecurity) then
    raise exception 'E048 incompleta: tarifa_local sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='tarifa_local';
  if v_n <> 3 then raise exception 'E048 incompleta: tarifa_local tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.tarifa_local','select')
     or not has_table_privilege('authenticated','public.tarifa_local','select')
     or not has_table_privilege('service_role','public.tarifa_local','select') then
    raise exception 'E048 incompleta: privilegios de tarifa_local';
  end if;
  if not (exists (select 1 from pg_indexes where schemaname='public' and indexname='idx_tarifa_local_servico')) then raise exception 'E048 incompleta: indice de servico ausente'; end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.tarifa_local'::regclass and conname='ck_tarifa_local_base')) then raise exception 'E048 incompleta: ck de base ausente'; end if;
end
$prova$;

commit;
