-- E054 - tabela `parametro_fiscal` e a funcao `parametro_fiscal_vigente`
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; administrador e finance gravam.
-- O motor de calculo le daqui e nunca tem numero fixo no codigo.
-- D-54: a carga cobre os parametros de valor conhecido (PIS e COFINS na
-- importacao, IOF do cambio, seguro padrao). AFRMM, Taxa Siscomex e as
-- aliquotas da reforma entram pela E0xx: sao faixas e regras que precisam
-- de fonte e conferencia antes de virar numero no sistema.

begin;

create table if not exists public.parametro_fiscal (
  id                  uuid        not null default gen_random_uuid(),
  chave                 text          not null,
  valor_numero          numeric(18,6),
  valor_json            jsonb,
  unidade               text,
  vigencia_inicio       date          not null,
  vigencia_fim          date,
  base_legal            text          not null,
  fonte_url             text,
  conferido_em          date,
  conferido_por         uuid,
  observacao            text,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_parametro_fiscal primary key (id)
);

comment on table public.parametro_fiscal is
  'Parametros de calculo fiscal com vigencia. O motor de calculo le daqui, nunca tem numero fixo no codigo.';

comment on column public.parametro_fiscal.chave is 'Chave do parametro: PIS_IMP_PCT, COFINS_IMP_PCT, IOF_CAMBIO_PCT, SEGURO_PADRAO_PCT.';
comment on column public.parametro_fiscal.valor_numero is 'Valor do parametro quando e um numero so.';
comment on column public.parametro_fiscal.valor_json is 'Faixas e tabelas do parametro, quando nao cabe em um numero.';
comment on column public.parametro_fiscal.unidade is 'Unidade do valor: pct, BRL ou USD.';
comment on column public.parametro_fiscal.vigencia_inicio is 'Primeiro dia de vigencia.';
comment on column public.parametro_fiscal.vigencia_fim is 'Ultimo dia de vigencia; vazio indica vigente.';
comment on column public.parametro_fiscal.base_legal is 'Norma que fixa o parametro.';
comment on column public.parametro_fiscal.conferido_em is 'Data da conferencia do valor.';
comment on column public.parametro_fiscal.conferido_por is 'Quem conferiu o valor.';

alter table public.parametro_fiscal drop constraint if exists ck_parametro_fiscal_valor;
alter table public.parametro_fiscal add constraint ck_parametro_fiscal_valor
  check (valor_numero is not null or valor_json is not null);
alter table public.parametro_fiscal drop constraint if exists ck_parametro_fiscal_vigencia;
alter table public.parametro_fiscal add constraint ck_parametro_fiscal_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);
alter table public.parametro_fiscal drop constraint if exists uq_parametro_fiscal;
alter table public.parametro_fiscal add constraint uq_parametro_fiscal unique (chave, vigencia_inicio);

create index if not exists idx_parametro_fiscal_chave
  on public.parametro_fiscal (chave, vigencia_inicio desc);

drop trigger if exists trg_parametro_fiscal_updated_at on public.parametro_fiscal;
create trigger trg_parametro_fiscal_updated_at
  before update on public.parametro_fiscal
  for each row execute function public.comex_marcar_atualizacao();

alter table public.parametro_fiscal enable row level security;

drop policy if exists parametro_fiscal_leitura on public.parametro_fiscal;
create policy parametro_fiscal_leitura on public.parametro_fiscal
  for select to authenticated using (true);

drop policy if exists parametro_fiscal_insercao on public.parametro_fiscal;
create policy parametro_fiscal_insercao on public.parametro_fiscal
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin','finance']::public.app_role[])));

drop policy if exists parametro_fiscal_alteracao on public.parametro_fiscal;
create policy parametro_fiscal_alteracao on public.parametro_fiscal
  for update to authenticated
  using ((select public.comex_papel_em(array['admin','finance']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin','finance']::public.app_role[])));

revoke all on public.parametro_fiscal from public, anon, authenticated;
grant select, insert, update on public.parametro_fiscal to authenticated;
grant all on public.parametro_fiscal to service_role;

-- Devolve o valor do parametro em vigor na data pedida. Sem linha vigente,
-- devolve nulo: o motor de calculo decide se recusa a conta ou avisa.
create or replace function public.parametro_fiscal_vigente(p_chave text, p_data date default current_date)
returns numeric
language sql
stable
set search_path = public, pg_temp
as $fn$
  select pf.valor_numero
    from public.parametro_fiscal pf
   where pf.chave = p_chave
     and pf.vigencia_inicio <= p_data
     and (pf.vigencia_fim is null or pf.vigencia_fim >= p_data)
   order by pf.vigencia_inicio desc
   limit 1;
$fn$;

comment on function public.parametro_fiscal_vigente(text, date) is
  'Valor do parametro fiscal em vigor na data pedida; nulo quando nao ha linha vigente.';
revoke all on function public.parametro_fiscal_vigente(text, date) from public, anon;
grant execute on function public.parametro_fiscal_vigente(text, date) to authenticated, service_role;

-- Carga dos parametros de valor conhecido.
insert into public.parametro_fiscal (chave, valor_numero, unidade, vigencia_inicio, base_legal, observacao)
select d.chave, d.valor, d.un, d.ini::date, d.base, d.obs
  from (values
    ('PIS_IMP_PCT',       1.650000::numeric, 'pct', '2026-01-01', 'Lei 10.637/2002', 'Aliquota geral do PIS na importacao.'),
    ('COFINS_IMP_PCT',    7.600000::numeric, 'pct', '2026-01-01', 'Lei 10.833/2003', 'Aliquota geral da COFINS na importacao.'),
    ('IOF_CAMBIO_PCT',    0.380000::numeric, 'pct', '2026-01-01', 'Decreto 6.306/2007', 'IOF sobre liquidacao de cambio de importacao.'),
    ('SEGURO_PADRAO_PCT', 0.200000::numeric, 'pct', '2026-01-01', 'Pratica de mercado', 'Seguro padrao sobre o valor FOB quando nao ha apolice.')
  ) as d(chave, valor, un, ini, base, obs)
on conflict (chave, vigencia_inicio) do nothing;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.parametro_fiscal') is null then raise exception 'E054 incompleta: parametro_fiscal ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='parametro_fiscal' and c.relrowsecurity) then
    raise exception 'E054 incompleta: parametro_fiscal sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='parametro_fiscal';
  if v_n <> 3 then raise exception 'E054 incompleta: parametro_fiscal tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.parametro_fiscal','select')
     or not has_table_privilege('authenticated','public.parametro_fiscal','select')
     or not has_table_privilege('service_role','public.parametro_fiscal','select') then
    raise exception 'E054 incompleta: privilegios de parametro_fiscal';
  end if;
  if not (exists (select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname='parametro_fiscal_vigente')) then raise exception 'E054 incompleta: funcao ausente'; end if;
  if not (exists (select 1 from public.parametro_fiscal having count(*) >= 4)) then raise exception 'E054 incompleta: carga incompleta'; end if;
  if not (public.parametro_fiscal_vigente('PIS_IMP_PCT', '2026-06-01') = 1.65) then raise exception 'E054 incompleta: PIS com valor errado'; end if;
  if not (public.parametro_fiscal_vigente('NAO_EXISTE', '2026-06-01') is null) then raise exception 'E054 incompleta: parametro inexistente devolve valor'; end if;
end
$prova$;

commit;
