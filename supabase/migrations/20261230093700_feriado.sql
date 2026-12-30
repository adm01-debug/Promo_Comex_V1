-- E049 - tabela de referencia `feriado`, com carga das paradas da China
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Tambem gravada pelo conector de feriados (`service_role`).
-- Carga: as 4 paradas que mudam o prazo da importacao chinesa (Ano Novo Lunar,
-- Dia do Trabalho, Golden Week e Dia Nacional), mais os feriados nacionais
-- brasileiros de data fixa. Feriados moveis entram pela tela e pelo conector.

begin;

create table if not exists public.feriado (
  id                  uuid        not null default gen_random_uuid(),
  pais_id               uuid          not null,
  uf_id                 uuid,
  data_inicio           date          not null,
  data_fim              date          not null,
  nome                  text          not null,
  tipo                  text          not null,
  impacto_md            text,
  fonte                 text,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_feriado primary key (id)
);

comment on table public.feriado is
  'Feriados e paradas de fabrica que mudam o prazo do planejamento.';

comment on column public.feriado.pais_id is 'Pais do feriado ou da parada.';
comment on column public.feriado.uf_id is 'Unidade da federacao, quando o feriado e estadual.';
comment on column public.feriado.data_inicio is 'Primeiro dia do periodo.';
comment on column public.feriado.data_fim is 'Ultimo dia do periodo.';
comment on column public.feriado.nome is 'Nome do feriado ou da parada.';
comment on column public.feriado.tipo is 'Tipo: feriado, parada_fabrica, alta_temporada ou porto_fechado.';
comment on column public.feriado.impacto_md is 'O que muda no planejamento no periodo.';
comment on column public.feriado.fonte is 'Origem do dado.';

alter table public.feriado drop constraint if exists fk_feriado_pais;
alter table public.feriado add constraint fk_feriado_pais
  foreign key (pais_id) references public.pais(id) on delete restrict;
alter table public.feriado drop constraint if exists fk_feriado_uf;
alter table public.feriado add constraint fk_feriado_uf
  foreign key (uf_id) references public.uf(id) on delete restrict;
alter table public.feriado drop constraint if exists ck_feriado_tipo;
alter table public.feriado add constraint ck_feriado_tipo
  check (tipo in ('feriado','parada_fabrica','alta_temporada','porto_fechado'));
alter table public.feriado drop constraint if exists ck_feriado_periodo;
alter table public.feriado add constraint ck_feriado_periodo check (data_fim >= data_inicio);
alter table public.feriado drop constraint if exists uq_feriado_nome;
alter table public.feriado add constraint uq_feriado_nome unique (pais_id, data_inicio, nome);

create index if not exists idx_feriado_data on public.feriado (data_inicio, data_fim);

drop trigger if exists trg_feriado_updated_at on public.feriado;
create trigger trg_feriado_updated_at
  before update on public.feriado
  for each row execute function public.comex_marcar_atualizacao();

alter table public.feriado enable row level security;

drop policy if exists feriado_leitura on public.feriado;
create policy feriado_leitura on public.feriado
  for select to authenticated using (true);

drop policy if exists feriado_insercao on public.feriado;
create policy feriado_insercao on public.feriado
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists feriado_alteracao on public.feriado;
create policy feriado_alteracao on public.feriado
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists feriado_exclusao on public.feriado;
create policy feriado_exclusao on public.feriado
  for delete to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.feriado from public, anon, authenticated;
grant select, insert, update, delete on public.feriado to authenticated;
grant all on public.feriado to service_role;

-- Carga das paradas da China e dos feriados nacionais brasileiros de data fixa.
insert into public.feriado (pais_id, data_inicio, data_fim, nome, tipo, impacto_md, fonte)
select p.id, d.ini, d.fim, d.nome, d.tipo, d.imp, 'calendario oficial'
  from (values
    ('CN','2026-02-15'::date,'2026-02-23'::date,'Ano Novo Lunar (Festival da Primavera)','porto_fechado','Fabricas e portos da China param por 1 a 3 semanas. Todo pedido a ser embarcado depois de 24/02 precisa do prazo somado a parada; e a maior armadilha do calendario chines.'),
    ('CN','2026-05-01'::date,'2026-05-05'::date,'Dia do Trabalho','feriado','Parada de 5 dias. Fabricas reduzem a producao na semana anterior.'),
    ('CN','2026-10-01'::date,'2026-10-07'::date,'Golden Week e Dia Nacional','feriado','Parada de 7 dias. Portos e fabricas fecham; embarques se concentram antes e depois.'),
    ('CN','2026-09-25'::date,'2026-09-25'::date,'Festival do Meio do Outono','feriado','Feriado de 1 a 3 dias, com parada de producao de 2 a 3 dias na pratica.'),
    ('BR','2026-01-01'::date,'2026-01-01'::date,'Confraternizacao Universal','feriado','Feriado nacional.'),
    ('BR','2026-04-21'::date,'2026-04-21'::date,'Tiradentes','feriado','Feriado nacional.'),
    ('BR','2026-05-01'::date,'2026-05-01'::date,'Dia do Trabalho','feriado','Feriado nacional.'),
    ('BR','2026-09-07'::date,'2026-09-07'::date,'Independencia do Brasil','feriado','Feriado nacional.'),
    ('BR','2026-10-12'::date,'2026-10-12'::date,'Nossa Senhora Aparecida','feriado','Feriado nacional.'),
    ('BR','2026-11-02'::date,'2026-11-02'::date,'Finados','feriado','Feriado nacional.'),
    ('BR','2026-11-15'::date,'2026-11-15'::date,'Proclamacao da Republica','feriado','Feriado nacional.'),
    ('BR','2026-11-20'::date,'2026-11-20'::date,'Consciencia Negra','feriado','Feriado nacional.'),
    ('BR','2026-12-25'::date,'2026-12-25'::date,'Natal','feriado','Feriado nacional.')
  ) as d(pais, ini, fim, nome, tipo, imp)
  join public.pais p on p.codigo_iso2 = d.pais
on conflict (pais_id, data_inicio, nome) do nothing;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.feriado') is null then raise exception 'E049 incompleta: feriado ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='feriado' and c.relrowsecurity) then
    raise exception 'E049 incompleta: feriado sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='feriado';
  if v_n <> 4 then raise exception 'E049 incompleta: feriado tem % politicas (esperado 4)', v_n; end if;
  if has_table_privilege('anon','public.feriado','select')
     or not has_table_privilege('authenticated','public.feriado','select')
     or not has_table_privilege('service_role','public.feriado','select') then
    raise exception 'E049 incompleta: privilegios de feriado';
  end if;
  if not (exists (select 1 from public.feriado f join public.pais p on p.id=f.pais_id where p.codigo_iso2='CN' having count(*) >= 4)) then raise exception 'E049 incompleta: carga da China incompleta'; end if;
  if not (exists (select 1 from public.feriado f join public.pais p on p.id=f.pais_id where p.codigo_iso2='BR' having count(*) >= 9)) then raise exception 'E049 incompleta: carga do Brasil incompleta'; end if;
  if not (exists (select 1 from public.feriado where nome like 'Ano Novo Lunar%' and tipo='porto_fechado')) then raise exception 'E049 incompleta: Ano Novo Lunar ausente'; end if;
end
$prova$;

commit;
