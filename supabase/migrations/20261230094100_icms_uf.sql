-- E053 - tabela `icms_uf`, com a aliquota interna de cada unidade da federacao
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- Gravada tambem pelo conector (`service_role`).
-- D-53: a tabela entra SEM carga. Aliquota de ICMS muda por lei estadual e
-- numero errado aqui vira preco errado. A carga entra pela E0xx, com a fonte
-- e a data de conferencia de cada estado, e `conferido_em` vazio faz o
-- simulador avisar que o numero ainda nao foi conferido.

begin;

create table if not exists public.icms_uf (
  id                  uuid        not null default gen_random_uuid(),
  uf_id                 uuid          not null,
  aliquota_interna_pct  numeric(6,2)  not null,
  fcp_pct               numeric(6,2)  not null default 0,
  aliquota_interestadual_importado_pct numeric(6,2) not null default 4,
  vigencia_inicio       date          not null,
  vigencia_fim          date,
  base_legal            text,
  fonte_url             text,
  conferido_em          date,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_icms_uf primary key (id)
);

comment on table public.icms_uf is
  'Aliquota de ICMS por unidade da federacao, com vigencia e data de conferencia.';

comment on column public.icms_uf.uf_id is 'Unidade da federacao.';
comment on column public.icms_uf.aliquota_interna_pct is 'Aliquota interna do estado.';
comment on column public.icms_uf.fcp_pct is 'Percentual do Fundo de Combate a Pobreza.';
comment on column public.icms_uf.aliquota_interestadual_importado_pct is 'Aliquota interestadual aplicada a mercadoria importada.';
comment on column public.icms_uf.vigencia_inicio is 'Primeiro dia de vigencia.';
comment on column public.icms_uf.vigencia_fim is 'Ultimo dia de vigencia; vazio indica vigente.';
comment on column public.icms_uf.base_legal is 'Lei ou decreto estadual que fixa a aliquota.';
comment on column public.icms_uf.conferido_em is 'Data da conferencia; vazio faz o simulador avisar.';

alter table public.icms_uf drop constraint if exists fk_icms_uf_uf;
alter table public.icms_uf add constraint fk_icms_uf_uf
  foreign key (uf_id) references public.uf(id) on delete restrict;
alter table public.icms_uf drop constraint if exists ck_icms_uf_vigencia;
alter table public.icms_uf add constraint ck_icms_uf_vigencia
  check (vigencia_fim is null or vigencia_fim >= vigencia_inicio);
alter table public.icms_uf drop constraint if exists ck_icms_uf_faixa;
alter table public.icms_uf add constraint ck_icms_uf_faixa
  check (aliquota_interna_pct between 0 and 100
     and fcp_pct between 0 and 100
     and aliquota_interestadual_importado_pct between 0 and 100);
alter table public.icms_uf drop constraint if exists uq_icms_uf_vigencia;
alter table public.icms_uf add constraint uq_icms_uf_vigencia unique (uf_id, vigencia_inicio);

drop trigger if exists trg_icms_uf_updated_at on public.icms_uf;
create trigger trg_icms_uf_updated_at
  before update on public.icms_uf
  for each row execute function public.comex_marcar_atualizacao();

alter table public.icms_uf enable row level security;

drop policy if exists icms_uf_leitura on public.icms_uf;
create policy icms_uf_leitura on public.icms_uf
  for select to authenticated using (true);

drop policy if exists icms_uf_insercao on public.icms_uf;
create policy icms_uf_insercao on public.icms_uf
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists icms_uf_alteracao on public.icms_uf;
create policy icms_uf_alteracao on public.icms_uf
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.icms_uf from public, anon, authenticated;
grant select, insert, update on public.icms_uf to authenticated;
grant all on public.icms_uf to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.icms_uf') is null then raise exception 'E053 incompleta: icms_uf ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='icms_uf' and c.relrowsecurity) then
    raise exception 'E053 incompleta: icms_uf sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='icms_uf';
  if v_n <> 3 then raise exception 'E053 incompleta: icms_uf tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.icms_uf','select')
     or not has_table_privilege('authenticated','public.icms_uf','select')
     or not has_table_privilege('service_role','public.icms_uf','select') then
    raise exception 'E053 incompleta: privilegios de icms_uf';
  end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.icms_uf'::regclass and conname='uq_icms_uf_vigencia')) then raise exception 'E053 incompleta: uq de vigencia ausente'; end if;
end
$prova$;

commit;
