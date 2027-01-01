-- E046 - tabela de referencia `tipo_conteiner`, com carga
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Carga: os tipos de uso corrente no comercio exterior brasileiro.

begin;

create table if not exists public.tipo_conteiner (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  descricao             text          not null,
  volume_util_m3        numeric(6,2),
  carga_max_kg          numeric(8,0),
  tara_kg               numeric(8,0),
  comprimento_int_m     numeric(5,2),
  largura_int_m         numeric(5,2),
  altura_int_m          numeric(5,2),
  teu                   numeric(3,1),
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_tipo_conteiner primary key (id)
);

comment on table public.tipo_conteiner is
  'Tipos de conteiner usados na cotacao e no calculo do frete.';

comment on column public.tipo_conteiner.codigo is 'Codigo ISO do conteiner: 20DV, 40DV, 40HC, 40RF, LCL.';
comment on column public.tipo_conteiner.descricao is 'Descricao do tipo.';
comment on column public.tipo_conteiner.volume_util_m3 is 'Volume util interno em metros cubicos.';
comment on column public.tipo_conteiner.carga_max_kg is 'Carga maxima util em quilogramas.';
comment on column public.tipo_conteiner.tara_kg is 'Peso vazio do conteiner em quilogramas.';
comment on column public.tipo_conteiner.comprimento_int_m is 'Comprimento interno em metros.';
comment on column public.tipo_conteiner.largura_int_m is 'Largura interna em metros.';
comment on column public.tipo_conteiner.altura_int_m is 'Altura interna em metros.';
comment on column public.tipo_conteiner.teu is 'Equivalentes de vinte pes em unidades TEU.';
comment on column public.tipo_conteiner.ativo is 'Falso quando o tipo sai da lista, sem apagar o historico.';

alter table public.tipo_conteiner drop constraint if exists uq_tipo_conteiner_codigo;
alter table public.tipo_conteiner add constraint uq_tipo_conteiner_codigo unique (codigo);
alter table public.tipo_conteiner drop constraint if exists ck_tipo_conteiner_teu;
alter table public.tipo_conteiner add constraint ck_tipo_conteiner_teu check (teu is null or teu > 0);
alter table public.tipo_conteiner drop constraint if exists ck_tipo_conteiner_medidas;
alter table public.tipo_conteiner add constraint ck_tipo_conteiner_medidas
  check ((volume_util_m3 is null or volume_util_m3 > 0)
     and (carga_max_kg is null or carga_max_kg > 0)
     and (tara_kg is null or tara_kg > 0));

drop trigger if exists trg_tipo_conteiner_updated_at on public.tipo_conteiner;
create trigger trg_tipo_conteiner_updated_at
  before update on public.tipo_conteiner
  for each row execute function public.comex_marcar_atualizacao();

alter table public.tipo_conteiner enable row level security;

drop policy if exists tipo_conteiner_leitura on public.tipo_conteiner;
create policy tipo_conteiner_leitura on public.tipo_conteiner
  for select to authenticated using (true);

drop policy if exists tipo_conteiner_insercao on public.tipo_conteiner;
create policy tipo_conteiner_insercao on public.tipo_conteiner
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists tipo_conteiner_alteracao on public.tipo_conteiner;
create policy tipo_conteiner_alteracao on public.tipo_conteiner
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.tipo_conteiner from public, anon, authenticated;
grant select, insert, update on public.tipo_conteiner to authenticated;
grant all on public.tipo_conteiner to service_role;

-- Carga dos tipos de uso corrente.
insert into public.tipo_conteiner
  (codigo, descricao, volume_util_m3, carga_max_kg, tara_kg,
   comprimento_int_m, largura_int_m, altura_int_m, teu)
values
  ('20DV', 'Conteiner seco de 20 pes', 33.2, 28230, 2200, 5.9, 2.35, 2.39, 1),
  ('40DV', 'Conteiner seco de 40 pes', 67.7, 26700, 3750, 12.03, 2.35, 2.39, 2),
  ('40HC', 'Conteiner seco de 40 pes high cube', 76.4, 26580, 3900, 12.03, 2.35, 2.69, 2),
  ('20RF', 'Conteiner refrigerado de 20 pes', 28.3, 27700, 3080, 5.44, 2.29, 2.27, 1),
  ('40RF', 'Conteiner refrigerado de 40 pes high cube', 67.3, 29600, 4800, 11.56, 2.28, 2.54, 2),
  ('40OT', 'Conteiner open top de 40 pes', 65.9, 26630, 3810, 12.03, 2.35, 2.34, 2),
  ('40FR', 'Conteiner flat rack de 40 pes', null, 39900, 5480, 12.08, 2.34, 1.96, 2),
  ('20TK', 'Conteiner tanque de 20 pes', 21.0, 21000, 3600, 6.06, 2.44, 2.2, 1),
  ('LCL', 'Carga solta consolidada, sem conteiner inteiro', null, null, null, null, null, null, null)
on conflict (codigo) do nothing;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.tipo_conteiner') is null then raise exception 'E046 incompleta: tipo_conteiner ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='tipo_conteiner' and c.relrowsecurity) then
    raise exception 'E046 incompleta: tipo_conteiner sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='tipo_conteiner';
  if v_n <> 3 then raise exception 'E046 incompleta: tipo_conteiner tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.tipo_conteiner','select')
     or not has_table_privilege('authenticated','public.tipo_conteiner','select')
     or not has_table_privilege('service_role','public.tipo_conteiner','select') then
    raise exception 'E046 incompleta: privilegios de tipo_conteiner';
  end if;
  if not (exists (select 1 from public.tipo_conteiner having count(*) >= 9)) then raise exception 'E046 incompleta: carga incompleta'; end if;
  if not (exists (select 1 from public.tipo_conteiner where codigo='40HC' and teu = 2)) then raise exception 'E046 incompleta: 40HC com teu diferente de 2'; end if;
  if not (exists (select 1 from public.tipo_conteiner where codigo='LCL' and volume_util_m3 is null)) then raise exception 'E046 incompleta: LCL com volume'; end if;
end
$prova$;

commit;
