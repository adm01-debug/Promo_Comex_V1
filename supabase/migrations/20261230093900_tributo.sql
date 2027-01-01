-- E051 - tabela de referencia `tributo`, com carga dos tributos da importacao
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- `ordem_calculo` diz em que ordem o motor soma os tributos, porque uns entram
-- na base dos outros (ICMS na base do IPI, por exemplo).

begin;

create table if not exists public.tributo (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  nome                  text          not null,
  esfera                text          not null,
  base_legal            text,
  recuperavel_lucro_real    boolean   not null default false,
  recuperavel_presumido     boolean   not null default false,
  ordem_calculo         smallint      not null,
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_tributo primary key (id)
);

comment on table public.tributo is
  'Cada tributo que incide na importacao, com a ordem de calculo e a recuperabilidade.';

comment on column public.tributo.codigo is 'Codigo do tributo: II, IPI, PIS_IMP, COFINS_IMP, ICMS, FCP, AFRMM, TUS, ANTIDUMPING, CBS, IBS ou IS.';
comment on column public.tributo.nome is 'Nome do tributo.';
comment on column public.tributo.esfera is 'Esfera: federal, estadual, municipal ou nao_tributario.';
comment on column public.tributo.base_legal is 'Norma que cria o tributo.';
comment on column public.tributo.recuperavel_lucro_real is 'Verdadeiro quando gera credito no lucro real.';
comment on column public.tributo.recuperavel_presumido is 'Verdadeiro quando gera credito no lucro presumido.';
comment on column public.tributo.ordem_calculo is 'Ordem em que o motor calcula o tributo; menor primeiro.';
comment on column public.tributo.ativo is 'Falso quando o tributo sai da lista, sem apagar o historico.';

alter table public.tributo drop constraint if exists uq_tributo_codigo;
alter table public.tributo add constraint uq_tributo_codigo unique (codigo);
alter table public.tributo drop constraint if exists ck_tributo_esfera;
alter table public.tributo add constraint ck_tributo_esfera
  check (esfera in ('federal','estadual','municipal','nao_tributario'));

drop trigger if exists trg_tributo_updated_at on public.tributo;
create trigger trg_tributo_updated_at
  before update on public.tributo
  for each row execute function public.comex_marcar_atualizacao();

alter table public.tributo enable row level security;

drop policy if exists tributo_leitura on public.tributo;
create policy tributo_leitura on public.tributo
  for select to authenticated using (true);

drop policy if exists tributo_insercao on public.tributo;
create policy tributo_insercao on public.tributo
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists tributo_alteracao on public.tributo;
create policy tributo_alteracao on public.tributo
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.tributo from public, anon, authenticated;
grant select, insert, update on public.tributo to authenticated;
grant all on public.tributo to service_role;


-- Carga dos tributos da importacao, incluindo os da reforma (CBS, IBS, IS).
insert into public.tributo (codigo, nome, esfera, base_legal, recuperavel_lucro_real,
                            recuperavel_presumido, ordem_calculo)
select d.cod, d.nome, d.esf, d.base, d.r1, d.r2, d.ordem
  from (values
    ('II','Imposto de Importacao','federal','Decreto-lei 37/1966',false,false,10),
    ('IPI','Imposto sobre Produtos Industrializados','federal','Lei 4.502/1964',false,false,20),
    ('PIS_IMP','PIS na importacao','federal','Lei 10.637/2002',true,false,30),
    ('COFINS_IMP','COFINS na importacao','federal','Lei 10.833/2003',true,false,31),
    ('ICMS','ICMS na importacao','estadual','LC 87/1996',false,false,40),
    ('FCP','Fundo de Combate a Pobreza','estadual','EC 42/2003',false,false,41),
    ('AFRMM','Adicional ao Frete para Renovacao da Marinha Mercante','federal','Lei 10.893/2004',false,false,5),
    ('TUS','Taxa de Utilizacao do Siscomex','federal','Lei 9.716/1998',false,false,1),
    ('ANTIDUMPING','Direito antidumping','federal','Decreto 8.058/2013',false,false,11),
    ('CBS','Contribuicao sobre Bens e Servicos','federal','LC 214/2025',true,false,50),
    ('IBS','Imposto sobre Bens e Servicos','estadual','LC 214/2025',false,false,51),
    ('IS','Imposto Seletivo','federal','LC 214/2025',false,false,52)
  ) as d(cod, nome, esf, base, r1, r2, ordem)
on conflict (codigo) do nothing;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.tributo') is null then raise exception 'E051 incompleta: tributo ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='tributo' and c.relrowsecurity) then
    raise exception 'E051 incompleta: tributo sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='tributo';
  if v_n <> 3 then raise exception 'E051 incompleta: tributo tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.tributo','select')
     or not has_table_privilege('authenticated','public.tributo','select')
     or not has_table_privilege('service_role','public.tributo','select') then
    raise exception 'E051 incompleta: privilegios de tributo';
  end if;
  if not (exists (select 1 from public.tributo having count(*) >= 12)) then raise exception 'E051 incompleta: carga incompleta'; end if;
  if not (exists (select 1 from public.tributo where codigo='II')) then raise exception 'E051 incompleta: sem II'; end if;
  if not (exists (select 1 from public.tributo where codigo='CBS')) then raise exception 'E051 incompleta: sem CBS'; end if;
  if not (exists (select 1 from public.tributo where codigo='PIS_IMP' and recuperavel_lucro_real)) then raise exception 'E051 incompleta: PIS nao recuperavel'; end if;
end
$prova$;

commit;
