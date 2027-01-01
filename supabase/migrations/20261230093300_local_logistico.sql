-- E045 - tabela de referencia `local_logistico`
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Sem carga nesta etapa (D-45): as 200+ linhas de portos e aeroportos vem da E096
-- (`importador_cnpj`) e da planilha de portos, que ainda nao estao no repositorio.
-- A tabela nasce vazia e o administrador cadastra pela tela.
-- Divergencia (D-45b): `uf_id` fica sem FK obrigatoria porque o contrato o marca com
-- `FK?uf` (opcional) e portos fora do Brasil nao tem UF.

begin;

create table if not exists public.local_logistico (
  id                  uuid        not null default gen_random_uuid(),
  tipo                  text          not null,
  unlocode              text,
  nome                  text          not null,
  nome_alternativos     text[]        not null default '{}',
  cidade                text,
  uf_id                 uuid,
  pais_id               uuid          not null,
  pai_id                uuid,
  operador              text,
  codigo_urf            text,
  codigo_recinto        text,
  latitude              numeric(9,6),
  longitude             numeric(9,6),
  site                  text,
  url_programacao_navios text,
  recebe_asia_direto    boolean,
  observacao            text,
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_local_logistico primary key (id)
);

comment on table public.local_logistico is
  'Portos, aeroportos, terminais, portos secos e cidades de origem, usados no planejamento e no prazo.';

comment on column public.local_logistico.tipo is 'Tipo do local: porto, aeroporto, terminal, porto_seco, clia, armazem, fabrica ou cidade.';
comment on column public.local_logistico.unlocode is 'Codigo das Nacoes Unidas para locais de comercio: CNNGB, BRSSZ.';
comment on column public.local_logistico.nome is 'Nome do local.';
comment on column public.local_logistico.nome_alternativos is 'Como o local aparece em BL e bases de embarque.';
comment on column public.local_logistico.cidade is 'Cidade do local.';
comment on column public.local_logistico.uf_id is 'Unidade da federacao do local, quando no Brasil.';
comment on column public.local_logistico.pais_id is 'Pais do local.';
comment on column public.local_logistico.pai_id is 'Local pai, quando o registro e terminal de um porto.';
comment on column public.local_logistico.operador is 'Empresa que opera o terminal: BTP, Santos Brasil, TCP, Portonave.';
comment on column public.local_logistico.codigo_urf is 'Codigo da unidade da Receita Federal no local.';
comment on column public.local_logistico.codigo_recinto is 'Codigo do recinto alfandegado.';
comment on column public.local_logistico.latitude is 'Latitude em graus decimais.';
comment on column public.local_logistico.longitude is 'Longitude em graus decimais.';
comment on column public.local_logistico.site is 'Pagina do local ou do operador.';
comment on column public.local_logistico.url_programacao_navios is 'Pagina publica de escalas de navios.';
comment on column public.local_logistico.recebe_asia_direto is 'Verdadeiro quando ha servico direto com a Asia.';
comment on column public.local_logistico.observacao is 'Observacao livre do administrador.';
comment on column public.local_logistico.ativo is 'Falso quando o local sai da lista, sem apagar o historico.';

alter table public.local_logistico drop constraint if exists uq_local_logistico_unlocode;
alter table public.local_logistico add constraint uq_local_logistico_unlocode unique (unlocode);
alter table public.local_logistico drop constraint if exists ck_local_logistico_tipo;
alter table public.local_logistico add constraint ck_local_logistico_tipo
  check (tipo in ('porto','aeroporto','terminal','porto_seco','clia','armazem','fabrica','cidade'));
alter table public.local_logistico drop constraint if exists fk_local_logistico_pais;
alter table public.local_logistico add constraint fk_local_logistico_pais
  foreign key (pais_id) references public.pais(id) on delete restrict;
alter table public.local_logistico drop constraint if exists fk_local_logistico_uf;
alter table public.local_logistico add constraint fk_local_logistico_uf
  foreign key (uf_id) references public.uf(id) on delete restrict;
alter table public.local_logistico drop constraint if exists fk_local_logistico_pai;
alter table public.local_logistico add constraint fk_local_logistico_pai
  foreign key (pai_id) references public.local_logistico(id) on delete restrict;
alter table public.local_logistico drop constraint if exists ck_local_logistico_pai;
alter table public.local_logistico add constraint ck_local_logistico_pai
  check (pai_id is null or pai_id <> id);
alter table public.local_logistico drop constraint if exists ck_local_logistico_coordenadas;
alter table public.local_logistico add constraint ck_local_logistico_coordenadas
  check ((latitude is null and longitude is null)
         or (latitude between -90 and 90 and longitude between -180 and 180));

create index if not exists idx_local_logistico_pais_tipo on public.local_logistico (pais_id, tipo);
create index if not exists idx_local_logistico_nome_alt on public.local_logistico using gin (nome_alternativos);
create index if not exists idx_local_logistico_nome on public.local_logistico using gin (nome extensions.gin_trgm_ops);

drop trigger if exists trg_local_logistico_updated_at on public.local_logistico;
create trigger trg_local_logistico_updated_at
  before update on public.local_logistico
  for each row execute function public.comex_marcar_atualizacao();

alter table public.local_logistico enable row level security;

drop policy if exists local_logistico_leitura on public.local_logistico;
create policy local_logistico_leitura on public.local_logistico
  for select to authenticated using (true);

drop policy if exists local_logistico_insercao on public.local_logistico;
create policy local_logistico_insercao on public.local_logistico
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists local_logistico_alteracao on public.local_logistico;
create policy local_logistico_alteracao on public.local_logistico
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.local_logistico from public, anon, authenticated;
grant select, insert, update on public.local_logistico to authenticated;
grant all on public.local_logistico to service_role;

do $prova$
declare
  v text;
  v_n integer;
begin
  if to_regclass('public.local_logistico') is null then raise exception 'E045 incompleta: local_logistico ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='local_logistico' and c.relrowsecurity) then
    raise exception 'E045 incompleta: local_logistico sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='local_logistico';
  if v_n <> 3 then raise exception 'E045 incompleta: local_logistico tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.local_logistico','select')
     or not has_table_privilege('authenticated','public.local_logistico','select')
     or not has_table_privilege('service_role','public.local_logistico','select') then
    raise exception 'E045 incompleta: privilegios de local_logistico';
  end if;
  if not (exists (select 1 from pg_constraint where conrelid='public.local_logistico'::regclass and conname='fk_local_logistico_pais')) then raise exception 'E045 incompleta: fk de pais ausente'; end if;
  if not (exists (select 1 from pg_indexes where schemaname='public' and indexname='idx_local_logistico_nome_alt')) then raise exception 'E045 incompleta: indice gin de nome ausente'; end if;
end
$prova$;

commit;
