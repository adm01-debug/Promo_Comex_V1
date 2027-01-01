-- E056 - tabelas `orgao_anuente` e `ncm_exigencia`, com a carga dos orgaos
--
-- Fase F03. Tabelas [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- `ncm_exigencia` alimenta o verificador de conformidade: diz o que cada NCM
-- exige de licenca, homologacao ou certificacao e em que momento.
-- D-56: `ncm_exigencia` entra SEM carga. A exigencia muda por ato do orgao e
-- errar aqui trava embarque valido ou libera mercadoria sem licenca. A carga
-- entra pela E0xx, NCM por NCM, com a fonte no `fonte_url`.

begin;

create table if not exists public.orgao_anuente (
  id                  uuid        not null default gen_random_uuid(),
  sigla                 text          not null,
  nome                  text          not null,
  site                  text,
  sistema_licenca       text,
  orientacao_md         text,
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_orgao_anuente primary key (id)
);

comment on table public.orgao_anuente is
  'Orgaos que exigem licenca, homologacao ou certificacao para importar.';

comment on column public.orgao_anuente.sigla is 'Sigla do orgao: ANATEL, INMETRO, ANVISA, IBAMA, MAPA, DECEX.';
comment on column public.orgao_anuente.nome is 'Nome do orgao.';
comment on column public.orgao_anuente.site is 'Site do orgao.';
comment on column public.orgao_anuente.sistema_licenca is 'Onde a licenca e pedida: LPCO no Portal Unico, sistema proprio.';
comment on column public.orgao_anuente.orientacao_md is 'Como pedir a licenca, em passos.';
comment on column public.orgao_anuente.ativo is 'Falso quando o orgao sai da lista, sem apagar o historico.';

alter table public.orgao_anuente drop constraint if exists uq_orgao_anuente_sigla;
alter table public.orgao_anuente add constraint uq_orgao_anuente_sigla unique (sigla);

drop trigger if exists trg_orgao_anuente_updated_at on public.orgao_anuente;
create trigger trg_orgao_anuente_updated_at
  before update on public.orgao_anuente
  for each row execute function public.comex_marcar_atualizacao();

drop policy if exists orgao_anuente_leitura on public.orgao_anuente;
create policy orgao_anuente_leitura on public.orgao_anuente
  for select to authenticated using (true);

drop policy if exists orgao_anuente_insercao on public.orgao_anuente;
create policy orgao_anuente_insercao on public.orgao_anuente
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists orgao_anuente_alteracao on public.orgao_anuente;
create policy orgao_anuente_alteracao on public.orgao_anuente
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

alter table public.orgao_anuente enable row level security;

revoke all on public.orgao_anuente from public, anon, authenticated;
grant select, insert, update on public.orgao_anuente to authenticated;
grant all on public.orgao_anuente to service_role;

-- Carga dos orgaos anuentes.
insert into public.orgao_anuente (sigla, nome, site, sistema_licenca, orientacao_md)
select d.sig, d.nome, d.site, d.sist, d.orient
  from (values
    ('ANATEL','Agencia Nacional de Telecomunicacoes','https://www.gov.br/anatel','LPCO no Portal Unico','Homologacao obrigatoria para produto com radiofrequencia (bluetooth, wi-fi, celular). Pedir a certificacao no laboratorio antes de embarcar: o LPCO nao anda sem o certificado.'),
    ('INMETRO','Instituto Nacional de Metrologia, Qualidade e Tecnologia','https://www.gov.br/inmetro','LPCO no Portal Unico','Certificacao compulsoria para brinquedo, material eletrico, chuveiro, capacitores, entre outros. Conferir a portaria do produto.'),
    ('ANVISA','Agencia Nacional de Vigilancia Sanitaria','https://www.gov.br/anvisa','LPCO no Portal Unico','Produto cosmetico, alimento, medicamento e dispositivo medico. Exige registro ou notificacao antes do embarque.'),
    ('IBAMA','Instituto Brasileiro do Meio Ambiente','https://www.gov.br/ibama','LPCO no Portal Unico','Madeira, produto quimico controlado e animal silvestre. Exige licenca especifica por especie.'),
    ('MAPA','Ministerio da Agricultura e Pecuaria','https://www.gov.br/agricultura','LPCO no Portal Unico','Alimento, insumo agropecuario e produto de origem animal ou vegetal.'),
    ('DECEX','Departamento de Comercio Exterior','https://www.gov.br/mdic','Siscomex','Guia de importacao para produto com anuencia ou sujeito a cota.'),
    ('INMETRO_ETIQUETA','INMETRO - etiqueta de eficiencia','https://www.gov.br/inmetro','Sistema proprio','Etiqueta de eficiencia energetica para eletrodomestico e iluminacao.')
  ) as d(sig, nome, site, sist, orient)
on conflict (sigla) do nothing;

create table if not exists public.ncm_exigencia (
  id                  uuid        not null default gen_random_uuid(),
  ncm_prefixo           text          not null,
  orgao_id              uuid          not null,
  tipo                  text          not null,
  descricao             text          not null,
  condicao              text,
  momento               text          not null,
  prazo_tipico_dias     smallint,
  custo_tipico_brl      numeric(12,2),
  bloqueia_embarque     boolean       not null default false,
  base_legal            text,
  fonte_url             text,
  vigencia_inicio       date,
  vigencia_fim          date,
  conferido_em          date,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_ncm_exigencia primary key (id)
);

comment on table public.ncm_exigencia is
  'O que cada NCM ou faixa de NCM exige de licenca, homologacao ou certificacao, e em que momento.';

comment on column public.ncm_exigencia.ncm_prefixo is 'Codigo de 8 digitos da NCM ou apenas o prefixo (ex.: 8504).';
comment on column public.ncm_exigencia.tipo is 'Tipo: licenca, homologacao, certificacao, registro, anuencia ou inspecao.';
comment on column public.ncm_exigencia.condicao is 'Quando a exigencia se aplica (ex.: so com bluetooth).';
comment on column public.ncm_exigencia.momento is 'Momento: antes_do_embarque, antes_do_desembaraco ou depois_do_desembaraco.';
comment on column public.ncm_exigencia.bloqueia_embarque is 'Verdadeiro quando o embarque nao pode sair sem o documento.';
comment on column public.ncm_exigencia.conferido_em is 'Data da conferencia; vazio faz o verificador avisar.';

alter table public.ncm_exigencia drop constraint if exists fk_ncm_exigencia_orgao;
alter table public.ncm_exigencia add constraint fk_ncm_exigencia_orgao
  foreign key (orgao_id) references public.orgao_anuente(id) on delete restrict;
alter table public.ncm_exigencia drop constraint if exists ck_ncm_exigencia_tipo;
alter table public.ncm_exigencia add constraint ck_ncm_exigencia_tipo
  check (tipo in ('licenca','homologacao','certificacao','registro','anuencia','inspecao'));
alter table public.ncm_exigencia drop constraint if exists ck_ncm_exigencia_momento;
alter table public.ncm_exigencia add constraint ck_ncm_exigencia_momento
  check (momento in ('antes_do_embarque','antes_do_desembaraco','depois_do_desembaraco'));
alter table public.ncm_exigencia drop constraint if exists ck_ncm_exigencia_prefixo;
alter table public.ncm_exigencia add constraint ck_ncm_exigencia_prefixo
  check (ncm_prefixo ~ '^[0-9]{2,8}$');
alter table public.ncm_exigencia drop constraint if exists ck_ncm_exigencia_vigencia;
alter table public.ncm_exigencia add constraint ck_ncm_exigencia_vigencia
  check (vigencia_fim is null or vigencia_inicio is null or vigencia_fim >= vigencia_inicio);
alter table public.ncm_exigencia drop constraint if exists uq_ncm_exigencia;
alter table public.ncm_exigencia add constraint uq_ncm_exigencia
  unique nulls not distinct (ncm_prefixo, orgao_id, tipo, fonte_url);

create index if not exists idx_ncm_exigencia_prefixo
  on public.ncm_exigencia (ncm_prefixo text_pattern_ops);

drop trigger if exists trg_ncm_exigencia_updated_at on public.ncm_exigencia;
create trigger trg_ncm_exigencia_updated_at
  before update on public.ncm_exigencia
  for each row execute function public.comex_marcar_atualizacao();

drop policy if exists ncm_exigencia_leitura on public.ncm_exigencia;
create policy ncm_exigencia_leitura on public.ncm_exigencia
  for select to authenticated using (true);

drop policy if exists ncm_exigencia_insercao on public.ncm_exigencia;
create policy ncm_exigencia_insercao on public.ncm_exigencia
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists ncm_exigencia_alteracao on public.ncm_exigencia;
create policy ncm_exigencia_alteracao on public.ncm_exigencia
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

alter table public.ncm_exigencia enable row level security;

revoke all on public.ncm_exigencia from public, anon, authenticated;
grant select, insert, update on public.ncm_exigencia to authenticated;
grant all on public.ncm_exigencia to service_role;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.orgao_anuente') is null then raise exception 'E056 incompleta: orgao_anuente ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='orgao_anuente' and c.relrowsecurity) then
    raise exception 'E056 incompleta: orgao_anuente sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='orgao_anuente';
  if v_n <> 3 then raise exception 'E056 incompleta: orgao_anuente tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.orgao_anuente','select')
     or not has_table_privilege('authenticated','public.orgao_anuente','select')
     or not has_table_privilege('service_role','public.orgao_anuente','select') then
    raise exception 'E056 incompleta: privilegios de orgao_anuente';
  end if;
  if to_regclass('public.ncm_exigencia') is null then raise exception 'E056 incompleta: ncm_exigencia ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='ncm_exigencia' and c.relrowsecurity) then
    raise exception 'E056 incompleta: ncm_exigencia sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='ncm_exigencia';
  if v_n <> 3 then raise exception 'E056 incompleta: ncm_exigencia tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.ncm_exigencia','select')
     or not has_table_privilege('authenticated','public.ncm_exigencia','select')
     or not has_table_privilege('service_role','public.ncm_exigencia','select') then
    raise exception 'E056 incompleta: privilegios de ncm_exigencia';
  end if;
  if not (exists (select 1 from public.orgao_anuente having count(*) >= 7)) then raise exception 'E056 incompleta: carga dos orgaos incompleta'; end if;
  if not (exists (select 1 from public.orgao_anuente where sigla='ANATEL')) then raise exception 'E056 incompleta: ANATEL ausente'; end if;
  if not (exists (select 1 from pg_indexes where schemaname='public' and indexname='idx_ncm_exigencia_prefixo')) then raise exception 'E056 incompleta: indice de prefixo ausente'; end if;
  if not (exists (select 1 from pg_constraint where conname='uq_ncm_exigencia' and pg_get_constraintdef(oid) ilike '%NULLS NOT DISTINCT%')) then raise exception 'E056 incompleta: uq nula nao distinta'; end if;
end
$prova$;

commit;
