-- E055 - tabela `regime_tributario`, com a carga dos periodos da reforma
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- Os periodos vem da LC 214/2025: a conta muda em 2027, em 2029 e em 2033.
-- Quem le `tributos_aplicaveis` e o motor de calculo, pela chave do tributo.

begin;

create table if not exists public.regime_tributario (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  nome                  text          not null,
  vigencia_inicio       date          not null,
  vigencia_fim          date,
  tributos_aplicaveis   text[]        not null,
  versao_formula        text          not null,
  descricao_md          text,
  base_legal            text,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_regime_tributario primary key (id)
);

comment on table public.regime_tributario is
  'Conjunto de tributos e versao de formula validos em um periodo, por causa da reforma tributaria.';

comment on column public.regime_tributario.codigo is 'Codigo do periodo: PRE_REFORMA, TRANSICAO_2027, TRANSICAO_2029_2032 ou POS_2033.';
comment on column public.regime_tributario.nome is 'Nome do periodo.';
comment on column public.regime_tributario.tributos_aplicaveis is 'Codigos dos tributos que incidem no periodo.';
comment on column public.regime_tributario.versao_formula is 'Versao do motor de calculo a usar no periodo.';
comment on column public.regime_tributario.base_legal is 'Norma que fixa o periodo.';

alter table public.regime_tributario drop constraint if exists uq_regime_tributario_codigo;
alter table public.regime_tributario add constraint uq_regime_tributario_codigo unique (codigo);
alter table public.regime_tributario drop constraint if exists ck_regime_tributario_vigencia;
alter table public.regime_tributario add constraint ck_regime_tributario_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);

create index if not exists idx_regime_tributario_vigencia
  on public.regime_tributario (vigencia_inicio, vigencia_fim);

drop trigger if exists trg_regime_tributario_updated_at on public.regime_tributario;
create trigger trg_regime_tributario_updated_at
  before update on public.regime_tributario
  for each row execute function public.comex_marcar_atualizacao();

alter table public.regime_tributario enable row level security;

drop policy if exists regime_tributario_leitura on public.regime_tributario;
create policy regime_tributario_leitura on public.regime_tributario
  for select to authenticated using (true);

drop policy if exists regime_tributario_insercao on public.regime_tributario;
create policy regime_tributario_insercao on public.regime_tributario
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists regime_tributario_alteracao on public.regime_tributario;
create policy regime_tributario_alteracao on public.regime_tributario
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.regime_tributario from public, anon, authenticated;
grant select, insert, update on public.regime_tributario to authenticated;
grant all on public.regime_tributario to service_role;

-- Carga dos quatro periodos da LC 214/2025.
insert into public.regime_tributario
  (codigo, nome, vigencia_inicio, vigencia_fim, tributos_aplicaveis, versao_formula, descricao_md, base_legal)
select d.cod, d.nome, d.ini::date, d.fim::date, d.tribs, d.versao, d.descricao, d.base
  from (values
    ('PRE_REFORMA','Antes da reforma','2000-01-01','2026-12-31',
     array['II','IPI','PIS_IMP','COFINS_IMP','ICMS','FCP','AFRMM','TUS','ANTIDUMPING'],
     'v1_pre_reforma',
     'Conta classica: PIS e COFINS sobre o valor aduaneiro, ICMS por dentro com FCP.',
     'LC 87/1996 e LC 214/2025, art. 4o'),
    ('TRANSICAO_2027','Transicao 2027','2027-01-01','2028-12-31',
     array['II','IPI','PIS_IMP','COFINS_IMP','ICMS','FCP','AFRMM','TUS','ANTIDUMPING','CBS'],
     'v2_transicao_2027',
     'A CBS entra em 2027 com aliquota de teste e o PIS e a COFINS saem gradualmente.',
     'LC 214/2025, art. 4o e art. 10'),
    ('TRANSICAO_2029_2032','Transicao 2029 a 2032','2029-01-01','2032-12-31',
     array['II','IPI','AFRMM','TUS','ANTIDUMPING','CBS','IBS','IS'],
     'v3_transicao_2029',
     'IBS entra em 2029; ICMS e ISS caem por reducao anual ate 2032.',
     'LC 214/2025, art. 4o e art. 11'),
    ('POS_2033','Depois de 2033','2033-01-01',null,
     array['II','IPI','AFRMM','TUS','ANTIDUMPING','CBS','IBS','IS'],
     'v4_pos_reforma',
     'Regime definitivo: CBS e IBS sobre o valor aduaneiro, sem PIS, COFINS e ICMS.',
     'LC 214/2025, art. 4o e art. 13')
  ) as d(cod, nome, ini, fim, tribs, versao, descricao, base)
on conflict (codigo) do nothing;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.regime_tributario') is null then raise exception 'E055 incompleta: regime_tributario ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='regime_tributario' and c.relrowsecurity) then
    raise exception 'E055 incompleta: regime_tributario sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='regime_tributario';
  if v_n <> 3 then raise exception 'E055 incompleta: regime_tributario tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.regime_tributario','select')
     or not has_table_privilege('authenticated','public.regime_tributario','select')
     or not has_table_privilege('service_role','public.regime_tributario','select') then
    raise exception 'E055 incompleta: privilegios de regime_tributario';
  end if;
  if not (exists (select 1 from public.regime_tributario having count(*) >= 4)) then raise exception 'E055 incompleta: carga incompleta'; end if;
  if not (exists (select 1 from public.regime_tributario where codigo='POS_2033' and 'CBS' = any(tributos_aplicaveis))) then raise exception 'E055 incompleta: POS_2033 sem CBS'; end if;
  if not (not exists (select 1 from public.regime_tributario where codigo='PRE_REFORMA' and 'CBS' = any(tributos_aplicaveis))) then raise exception 'E055 incompleta: PRE_REFORMA com CBS'; end if;
end
$prova$;

commit;
