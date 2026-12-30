-- E042 - tabelas de referência `moeda` e `cotacao_moeda`, com carga.
--
-- Fase F03. Tabelas [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; só o administrador cria, altera e cancela.
-- `cotacao_moeda` também é gravada pelo conector da PTAX (`service_role`).
--
-- Divergência (D-42): `moeda` e `cotacao_moeda` são [PADRAO SEM TENANT] e por isso não
-- recebem as três colunas de cancelamento listadas na regra de "nada se apaga" —
-- `ativo` marca a moeda em desuso. O contrato diz que tabela de parâmetro não as recebe.

begin;

-- 1. Tabelas.
create table if not exists public.moeda (
  id                  uuid        not null default gen_random_uuid(),
  codigo              text        not null,
  nome                text        not null,
  simbolo             text,
  codigo_bcb          text,
  casas_decimais      smallint    not null default 2,
  ativo               boolean     not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_moeda primary key (id)
);

comment on table public.moeda is
  'Moedas usadas na negociação, no câmbio e na formação de preço.';
comment on column public.moeda.codigo is 'Código ISO 4217 de três letras: USD, CNY, INR, EUR, BRL.';
comment on column public.moeda.nome is 'Nome da moeda em português.';
comment on column public.moeda.simbolo is 'Símbolo usado na tela: US$, ¥, R$.';
comment on column public.moeda.codigo_bcb is 'Código da moeda no boletim PTAX do Banco Central.';
comment on column public.moeda.casas_decimais is 'Casas decimais na apresentação e no arredondamento.';
comment on column public.moeda.ativo is 'Falso quando a moeda sai da lista, sem apagar o histórico.';
comment on column public.moeda.created_at is 'Momento da criação da linha.';
comment on column public.moeda.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.moeda.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.moeda.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

create table if not exists public.cotacao_moeda (
  id                  uuid        not null default gen_random_uuid(),
  moeda_id            uuid        not null,
  data                date        not null,
  taxa_compra         numeric(14,6) not null,
  taxa_venda          numeric(14,6) not null,
  tipo_boletim        text        not null default 'fechamento',
  fonte               text        not null default 'bcb_ptax',
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_cotacao_moeda primary key (id)
);

comment on table public.cotacao_moeda is
  'Cotação de fechamento de cada moeda por dia, alimentada pelo conector da PTAX do Banco Central.';
comment on column public.cotacao_moeda.moeda_id is 'Moeda cotada.';
comment on column public.cotacao_moeda.data is 'Dia da cotação, no fuso de Brasília.';
comment on column public.cotacao_moeda.taxa_compra is 'Taxa de compra do boletim, em reais por unidade da moeda.';
comment on column public.cotacao_moeda.taxa_venda is 'Taxa de venda do boletim, em reais por unidade da moeda.';
comment on column public.cotacao_moeda.tipo_boletim is 'Tipo do boletim PTAX: abertura ou fechamento.';
comment on column public.cotacao_moeda.fonte is 'Origem do número: bcb_ptax, manual, contrato.';
comment on column public.cotacao_moeda.created_at is 'Momento da criação da linha.';
comment on column public.cotacao_moeda.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.cotacao_moeda.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.cotacao_moeda.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

-- 2. Unicidade, domínio e regras.
alter table public.moeda drop constraint if exists uq_moeda_codigo;
alter table public.moeda add constraint uq_moeda_codigo unique (codigo);
alter table public.moeda drop constraint if exists ck_moeda_codigo;
alter table public.moeda add constraint ck_moeda_codigo check (codigo ~ '^[A-Z]{3}$');
alter table public.moeda drop constraint if exists ck_moeda_casas;
alter table public.moeda add constraint ck_moeda_casas check (casas_decimais between 0 and 6);

alter table public.cotacao_moeda drop constraint if exists fk_cotacao_moeda_moeda;
alter table public.cotacao_moeda add constraint fk_cotacao_moeda_moeda
  foreign key (moeda_id) references public.moeda(id) on delete restrict;
alter table public.cotacao_moeda drop constraint if exists uq_cotacao_moeda_dia;
alter table public.cotacao_moeda add constraint uq_cotacao_moeda_dia
  unique (moeda_id, data, fonte, tipo_boletim);
alter table public.cotacao_moeda drop constraint if exists ck_cotacao_moeda_taxas;
alter table public.cotacao_moeda add constraint ck_cotacao_moeda_taxas
  check (taxa_compra > 0 and taxa_venda > 0);
alter table public.cotacao_moeda drop constraint if exists ck_cotacao_moeda_boletim;
alter table public.cotacao_moeda add constraint ck_cotacao_moeda_boletim
  check (tipo_boletim in ('abertura', 'fechamento'));

create index if not exists idx_cotacao_moeda_data on public.cotacao_moeda (data desc);
create index if not exists idx_cotacao_moeda_moeda_data on public.cotacao_moeda (moeda_id, data desc);

-- 3. Gatilho padrão de updated_at e autoria (sem a_fill_tenant_id: tabelas sem empresa).
drop trigger if exists trg_moeda_updated_at on public.moeda;
create trigger trg_moeda_updated_at
  before update on public.moeda
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_cotacao_moeda_updated_at on public.cotacao_moeda;
create trigger trg_cotacao_moeda_updated_at
  before update on public.cotacao_moeda
  for each row execute function public.comex_marcar_atualizacao();

-- 4. RLS e políticas (G01: todos leem; só administrador grava `moeda`; cotação é do conector).
alter table public.moeda enable row level security;
alter table public.cotacao_moeda enable row level security;

drop policy if exists moeda_leitura on public.moeda;
create policy moeda_leitura on public.moeda
  for select to authenticated using (true);

drop policy if exists moeda_insercao on public.moeda;
create policy moeda_insercao on public.moeda
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists moeda_alteracao on public.moeda;
create policy moeda_alteracao on public.moeda
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists cotacao_moeda_leitura on public.cotacao_moeda;
create policy cotacao_moeda_leitura on public.cotacao_moeda
  for select to authenticated using (true);

drop policy if exists cotacao_moeda_escrita on public.cotacao_moeda;
create policy cotacao_moeda_escrita on public.cotacao_moeda
  for all to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

-- 5. Privilégios.
revoke all on public.moeda from public, anon, authenticated;
revoke all on public.cotacao_moeda from public, anon, authenticated;
grant select, insert, update on public.moeda to authenticated;
grant select, insert, update, delete on public.cotacao_moeda to authenticated;
grant all on public.moeda to service_role;
grant all on public.cotacao_moeda to service_role;

-- 6. Carga das cinco moedas de negócio (PTAX: códigos 220 USD, 218 CNY, 1157 INR, 978 EUR).
insert into public.moeda (codigo, nome, simbolo, codigo_bcb, casas_decimais)
values
  ('USD', 'Dólar dos Estados Unidos', 'US$', '220',  2),
  ('CNY', 'Yuan chinês',             '¥',   '218',  4),
  ('INR', 'Rupia indiana',           '₹',   '1157', 4),
  ('EUR', 'Euro',                    '€',   '978',  4),
  ('BRL', 'Real brasileiro',         'R$',  null,   2)
on conflict (codigo) do nothing;

-- 7. Prova.
do $prova$
declare
  v_faltando text;
  v_n        integer;
  v_pol      integer;
  v_arr      text[];
begin
  v_arr := array['moeda', 'cotacao_moeda'];
  foreach v_faltando in array v_arr loop
    if to_regclass('public.' || v_faltando) is null then
      raise exception 'E042 incompleta: % ausente', v_faltando;
    end if;
    if not exists (select 1 from pg_class c join pg_namespace n on n.oid = c.relnamespace
                    where n.nspname = 'public' and c.relname = v_faltando and c.relrowsecurity) then
      raise exception 'E042 incompleta: % sem RLS', v_faltando;
    end if;
    if has_table_privilege('anon', 'public.' || v_faltando, 'select')
       or not has_table_privilege('authenticated', 'public.' || v_faltando, 'select')
       or not has_table_privilege('service_role', 'public.' || v_faltando, 'select') then
      raise exception 'E042 incompleta: privilegios de %', v_faltando;
    end if;
  end loop;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'moeda';
  if v_pol <> 3 then
    raise exception ' E042 incompleta: moeda tem % politicas (esperado 3)', v_pol;
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'cotacao_moeda';
  if v_pol <> 2 then
    raise exception 'E042 incompleta: cotacao_moeda tem % politicas (esperado 2)', v_pol;
  end if;

  if exists (select 1 from pg_policies where schemaname = 'public'
              and tablename in ('moeda', 'cotacao_moeda') and permissive = 'RESTRICTIVE') then
    raise exception 'E042 incompleta: politica restritiva inesperada';
  end if;

  select count(*) into v_n from public.moeda;
  if v_n < 5 then
    raise exception 'E042 incompleta: carga de moeda tem % linhas (esperado 5)', v_n;
  end if;

  if not exists (select 1 from public.moeda where codigo = 'USD' and codigo_bcb = '220') then
    raise exception 'E042 incompleta: USD sem codigo PTAX 220';
  end if;
  if not exists (select 1 from public.moeda where codigo = 'CNY' and codigo_bcb = '218') then
    raise exception 'E042 incompleta: CNY sem codigo PTAX 218';
  end if;
  if not exists (select 1 from public.moeda where codigo = 'BRL' and casas_decimais = 2) then
    raise exception 'E042 incompleta: BRL ausente';
  end if;

  if not exists (select 1 from pg_constraint
                  where conrelid = 'public.cotacao_moeda'::regclass
                    and conname = 'uq_cotacao_moeda_dia') then
    raise exception 'E042 incompleta: uq_cotacao_moeda_dia ausente';
  end if;
end
$prova$;

commit;