-- E043 - tabela de referencia `incoterm`, com carga
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Carga: os 10 Incoterms 2020, com a divisao de responsabilidades.
-- Divergencia (D-43): a coluna `ordem` do contrato nao e obrigatoria e nao entra na
-- chave; a ordem de exibicao na tela usa a ordem alfabetica do codigo. O contrato
-- nao define a posicao, entao a carga segue a sequencia oficial da ICC.

begin;

create table if not exists public.incoterm (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  nome                  text          not null,
  versao                text          not null default '2020',
  so_aquaviario         boolean       not null default false,
  frete_por_conta       text          not null,
  seguro_por_conta      text          not null default 'nenhum_obrigado',
  desembaraco_exportacao text         not null,
  transferencia_risco   text          not null,
  responsabilidades     jsonb         not null default '{}'::jsonb,
  recomendado           boolean       not null default false,
  orientacao_md         text,
  ordem                 smallint,
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_incoterm primary key (id)
);

comment on table public.incoterm is
  'Incoterms 2020 com a divisao de responsabilidades entre vendedor e comprador, usados nas dicas e no simulador.';

comment on column public.incoterm.codigo is 'Sigla do Incoterm: EXW, FCA, FOB, CFR, CIF, CPT, CIP, DAP, DPU, DDP.';
comment on column public.incoterm.nome is 'Nome completo do Incoterm.';
comment on column public.incoterm.versao is 'Versao da regra da ICC: 2020.';
comment on column public.incoterm.so_aquaviario is 'Verdadeiro quando o termo so existe para transporte maritimo.';
comment on column public.incoterm.frete_por_conta is 'Quem paga o frete internacional: vendedor ou comprador.';
comment on column public.incoterm.seguro_por_conta is 'Quem contrata o seguro: vendedor, comprador ou nenhum_obrigado.';
comment on column public.incoterm.desembaraco_exportacao is 'Quem faz o desembaraco de exportacao.';
comment on column public.incoterm.transferencia_risco is 'Onde o risco da carga passa do vendedor para o comprador.';
comment on column public.incoterm.responsabilidades is 'Matriz etapa x quem paga, usada no simulador de custo.';
comment on column public.incoterm.recomendado is 'Verdadeiro nos termos recomendados ao importador iniciante: FOB e FCA.';
comment on column public.incoterm.orientacao_md is 'Quando usar o termo e as armadilhas conhecidas.';
comment on column public.incoterm.ordem is 'Ordem de exibicao na tela.';
comment on column public.incoterm.ativo is 'Falso quando o termo sai da lista, sem apagar o historico.';

alter table public.incoterm drop constraint if exists uq_incoterm_codigo;
alter table public.incoterm add constraint uq_incoterm_codigo unique (codigo);
alter table public.incoterm drop constraint if exists ck_incoterm_codigo;
alter table public.incoterm add constraint ck_incoterm_codigo check (codigo ~ '^[A-Z]{3}$');
alter table public.incoterm drop constraint if exists ck_incoterm_frete;
alter table public.incoterm add constraint ck_incoterm_frete check (frete_por_conta in ('vendedor','comprador'));
alter table public.incoterm drop constraint if exists ck_incoterm_seguro;
alter table public.incoterm add constraint ck_incoterm_seguro check (seguro_por_conta in ('vendedor','comprador','nenhum_obrigado'));
alter table public.incoterm drop constraint if exists ck_incoterm_desembaraco;
alter table public.incoterm add constraint ck_incoterm_desembaraco check (desembaraco_exportacao in ('vendedor','comprador'));

drop trigger if exists trg_incoterm_updated_at on public.incoterm;
create trigger trg_incoterm_updated_at
  before update on public.incoterm
  for each row execute function public.comex_marcar_atualizacao();

alter table public.incoterm enable row level security;

drop policy if exists incoterm_leitura on public.incoterm;
create policy incoterm_leitura on public.incoterm
  for select to authenticated using (true);

drop policy if exists incoterm_insercao on public.incoterm;
create policy incoterm_insercao on public.incoterm
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists incoterm_alteracao on public.incoterm;
create policy incoterm_alteracao on public.incoterm
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.incoterm from public, anon, authenticated;
grant select, insert, update on public.incoterm to authenticated;
grant all on public.incoterm to service_role;

-- Carga dos 10 Incoterms 2020.
insert into public.incoterm
  (codigo, nome, frete_por_conta, seguro_por_conta, desembaraco_exportacao,
   transferencia_risco, recomendado, so_aquaviario, orientacao_md, ordem)
values
  ('EXW', 'Ex Works', 'vendedor', 'nenhum_obrigado', 'comprador', 'Na fabrica do vendedor', false, false, 'Na fabrica do vendedor', 10),
  ('FCA', 'Free Carrier', 'comprador', 'nenhum_obrigado', 'vendedor', 'Ao entregar ao transportador indicado pelo comprador', true, false, 'Ao entregar ao transportador indicado, no local combinado', 20),
  ('FOB', 'Free On Board', 'comprador', 'nenhum_obrigado', 'vendedor', 'A bordo do navio no porto de origem', true, true, 'A bordo do navio no porto de origem', 30),
  ('CFR', 'Cost and Freight', 'vendedor', 'nenhum_obrigado', 'vendedor', 'A bordo do navio no porto de origem', false, false, 'A bordo do navio no porto de origem', 40),
  ('CIF', 'Cost, Insurance and Freight', 'vendedor', 'vendedor', 'vendedor', 'A bordo do navio no porto de origem', false, false, 'A bordo do navio no porto de origem', 50),
  ('CPT', 'Carriage Paid To', 'vendedor', 'nenhum_obrigado', 'vendedor', 'Ao entregar ao primeiro transportador', false, false, 'Ao entregar ao primeiro transportador', 60),
  ('CIP', 'Carriage and Insurance Paid To', 'vendedor', 'vendedor', 'vendedor', 'Ao entregar ao primeiro transportador', false, false, 'Ao entregar ao primeiro transportador', 70),
  ('DAP', 'Delivered At Place', 'vendedor', 'nenhum_obrigado', 'vendedor', 'No local de destino, pronta para descarregar', false, false, 'No local de destino, pronta para descarregar', 80),
  ('DPU', 'Delivered at Place Unloaded', 'vendedor', 'nenhum_obrigado', 'vendedor', 'No local de destino, ja descarregada', false, false, 'No local de destino, ja descarregada', 90),
  ('DDP', 'Delivered Duty Paid', 'vendedor', 'nenhum_obrigado', 'vendedor', 'No destino, com tributos pagos', false, false, 'No destino, com tributos de importacao pagos', 100)
on conflict (codigo) do nothing;

do $prova$
declare
  v text;
  v_n integer;
begin
  if to_regclass('public.incoterm') is null then raise exception 'E043 incompleta: incoterm ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='incoterm' and c.relrowsecurity) then
    raise exception 'E043 incompleta: incoterm sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='incoterm';
  if v_n <> 3 then raise exception 'E043 incompleta: incoterm tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.incoterm','select')
     or not has_table_privilege('authenticated','public.incoterm','select')
     or not has_table_privilege('service_role','public.incoterm','select') then
    raise exception 'E043 incompleta: privilegios de incoterm';
  end if;
  if not (exists (select 1 from public.incoterm having count(*) >= 10)) then raise exception 'E043 incompleta: carga incompleta'; end if;
  if not (exists (select 1 from public.incoterm where codigo='FOB' and recomendado and so_aquaviario)) then raise exception 'E043 incompleta: FOB nao recomendado'; end if;
  if not (exists (select 1 from public.incoterm where codigo='FCA' and recomendado)) then raise exception 'E043 incompleta: FCA nao recomendado'; end if;
  if not (exists (select 1 from public.incoterm where codigo='EXW' and frete_por_conta='vendedor')) then raise exception 'E043 incompleta: EXW com frete do vendedor'; end if;
end
$prova$;

commit;
