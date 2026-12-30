-- E060 - tabela `custo_categoria`, com a carga das categorias de custo
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- Cada linha diz se o custo compoe o valor aduaneiro, se entra na base do
-- ICMS, como se rateia entre os itens (`base_rateio_padrao`) e se e
-- recuperavel. O motor de custo nunca tem categoria no codigo.
-- D-60: `entra_na_base_icms` entra com o padrao de mercado e precisa da
-- conferencia do contador; por isso o texto do campo avisa. Mudar depois e
-- uma linha, nao uma migration.

begin;

create table if not exists public.custo_categoria (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  nome                  text          not null,
  grupo                 text          not null,
  compoe_valor_aduaneiro    boolean   not null default false,
  tributo_id            uuid,
  base_rateio_padrao    text          not null default 'valor',
  recuperavel           boolean       not null default false,
  ordem                 smallint      not null,
  ajuda_md              text,
  ativo                 boolean       not null default true,
  entra_na_base_icms    boolean       not null default false,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_custo_categoria primary key (id)
);

comment on table public.custo_categoria is
  'Categorias de custo da importacao: o que entra no valor aduaneiro, na base do ICMS e como se rateia.';

comment on column public.custo_categoria.grupo is 'Grupo: mercadoria, frete, seguro, tributo, despesa_local, despesa_origem, financeiro ou outros.';
comment on column public.custo_categoria.compoe_valor_aduaneiro is 'Verdadeiro quando o custo soma no valor aduaneiro.';
comment on column public.custo_categoria.tributo_id is 'Tributo correspondente, quando a categoria e um tributo.';
comment on column public.custo_categoria.base_rateio_padrao is 'Como se rateia entre os itens: valor, quantidade, peso, volume, conteiner ou igualitario.';
comment on column public.custo_categoria.entra_na_base_icms is 'Padrao de mercado para a base do ICMS; conferir com o contador.';

alter table public.custo_categoria drop constraint if exists uq_custo_categoria_codigo;
alter table public.custo_categoria add constraint uq_custo_categoria_codigo unique (codigo);
alter table public.custo_categoria drop constraint if exists fk_custo_categoria_tributo;
alter table public.custo_categoria add constraint fk_custo_categoria_tributo
  foreign key (tributo_id) references public.tributo(id) on delete restrict;
alter table public.custo_categoria drop constraint if exists ck_custo_categoria_grupo;
alter table public.custo_categoria add constraint ck_custo_categoria_grupo
  check (grupo in ('mercadoria','frete','seguro','tributo','despesa_local','despesa_origem','financeiro','outros'));
alter table public.custo_categoria drop constraint if exists ck_custo_categoria_rateio;
alter table public.custo_categoria add constraint ck_custo_categoria_rateio
  check (base_rateio_padrao in ('valor','quantidade','peso','volume','conteiner','igualitario'));

create index if not exists idx_custo_categoria_ordem
  on public.custo_categoria (ordem) where ativo;

drop trigger if exists trg_custo_categoria_updated_at on public.custo_categoria;
create trigger trg_custo_categoria_updated_at
  before update on public.custo_categoria
  for each row execute function public.comex_marcar_atualizacao();

drop policy if exists custo_categoria_leitura on public.custo_categoria;
create policy custo_categoria_leitura on public.custo_categoria
  for select to authenticated using (true);

drop policy if exists custo_categoria_insercao on public.custo_categoria;
create policy custo_categoria_insercao on public.custo_categoria
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists custo_categoria_alteracao on public.custo_categoria;
create policy custo_categoria_alteracao on public.custo_categoria
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

alter table public.custo_categoria enable row level security;

revoke all on public.custo_categoria from public, anon, authenticated;
grant select, insert, update on public.custo_categoria to authenticated;
grant all on public.custo_categoria to service_role;

-- Carga das categorias de custo.
insert into public.custo_categoria
  (codigo, nome, grupo, compoe_valor_aduaneiro, tributo_id, base_rateio_padrao,
   recuperavel, ordem, entra_na_base_icms, ajuda_md)
select d.cod, d.nome, d.grupo, d.va, t.id, d.rateio, d.rec, d.ordem, d.base_icms, d.ajuda
  from (values
    ('MERCADORIA','Mercadoria','mercadoria',true,null,'valor',false,10,true,'Valor FOB da mercadoria. E a base de quase tudo o que vem depois.'),
    ('FRETE_INT','Frete internacional','frete',true,null,'peso',false,20,true,'Frete do porto de origem ao porto de destino, conforme o incoterm. Entra no valor aduaneiro quando o incoterm e CIF.'),
    ('SEGURO','Seguro de carga','seguro',true,null,'valor',false,30,true,'Premio do seguro. Entra no valor aduaneiro quando o incoterm e CIF; quando nao ha apolice, usar o seguro padrao do parametro fiscal.'),
    ('THC_ORIGEM','THC na origem','despesa_origem',false,null,'conteiner',false,40,false,'Despesa de terminal no porto de origem. Fica fora do valor aduaneiro quando o incoterm e FOB.'),
    ('THC_DESTINO','THC no destino','despesa_local',false,null,'conteiner',false,50,true,'Despesa de terminal no porto brasileiro.'),
    ('ARMAZENAGEM','Armazenagem','despesa_local',false,null,'volume',false,60,true,'Estadia em armazem alfandegado ou de terceiros.'),
    ('SDA','SDA - taxa de armazenagem','despesa_local',false,null,'volume',false,61,true,'Taxa de armazenagem do terminal portuario.'),
    ('LIBERACAO_BL','Liberacao de BL','despesa_local',false,null,'conteiner',false,62,true,'Taxa do armador para liberar o conhecimento.'),
    ('DESCONSOLIDACAO','Desconsolidacao','despesa_local',false,null,'volume',false,63,true,'Custo de desconsolidar a carga no LCL.'),
    ('AFRMM','AFRMM','tributo',false,'AFRMM','igualitario',false,70,false,'Adicional ao frete maritimo. Aliquota no parametro fiscal AFRMM_PCT; so incide no modal maritimo.'),
    ('TUS','Taxa Siscomex','tributo',false,'TUS','igualitario',false,71,false,'Taxa de utilizacao do Siscomex, cobrada por declaracao e por adicao.'),
    ('II','Imposto de Importacao','tributo',true,'II','valor',false,80,true,'Incide sobre o valor aduaneiro, com a aliquota da NCM.'),
    ('IPI','IPI','tributo',false,'IPI','valor',false,81,false,'Incide sobre o valor aduaneiro somado ao II. Recuperavel conforme o regime.'),
    ('PIS','PIS na importacao','tributo',false,'PIS_IMP','valor',true,82,false,'Recuperavel no regime nao cumulativo.'),
    ('COFINS','COFINS na importacao','tributo',false,'COFINS_IMP','valor',true,83,false,'Recuperavel no regime nao cumulativo.'),
    ('ICMS','ICMS na importacao','tributo',false,'ICMS','valor',false,84,false,'Calculado por dentro, com o FCP do estado de destino.'),
    ('FCP','FCP','tributo',false,'FCP','valor',false,85,false,'Fundo de Combate a Pobreza, junto com o ICMS.'),
    ('ANTIDUMPING','Antidumping','tributo',false,'ANTIDUMPING','valor',false,86,false,'Direito antidumping, quando a NCM e o pais de origem estao na medida em vigor.'),
    ('DESPACHANTE','Honorarios do despachante','despesa_local',false,null,'igualitario',false,90,false,'Honorario do despachante aduaneiro, por declaracao.'),
    ('INSPECAO','Inspecao','despesa_local',false,null,'igualitario',false,91,false,'Laudo ou inspecao exigida por NCM ou pelo comprador.'),
    ('AMOSTRA','Envio de amostra','despesa_origem',false,null,'igualitario',false,92,false,'Custo de enviar amostra para aprovacao.'),
    ('DEMURRAGE','Demurrage','despesa_local',false,null,'conteiner',false,93,false,'Estadia de conteiner no porto. Custo puro, nao entra na base de tributo.'),
    ('TRANSPORTE_INTERNO','Transporte interno','despesa_local',false,null,'peso',false,94,false,'Transporte do porto ate o destino final.'),
    ('CAMBIO_TARIFA','Tarifa de cambio','financeiro',false,null,'igualitario',false,95,false,'Tarifa bancaria do contrato de cambio.'),
    ('IOF','IOF do cambio','financeiro',false,null,'igualitario',false,96,false,'IOF sobre a liquidacao do cambio, conforme o parametro fiscal.'),
    ('TAXA_TRADING','Taxa da trading','financeiro',false,null,'valor',false,97,false,'Comissao da trading, quando a compra e feita por ela.')
  ) as d(cod, nome, grupo, va, trib_cod, rateio, rec, ordem, base_icms, ajuda)
  left join public.tributo t on t.codigo = d.trib_cod
on conflict (codigo) do nothing;

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.custo_categoria') is null then raise exception 'E060 incompleta: custo_categoria ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='custo_categoria' and c.relrowsecurity) then
    raise exception 'E060 incompleta: custo_categoria sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='custo_categoria';
  if v_n <> 3 then raise exception 'E060 incompleta: custo_categoria tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.custo_categoria','select')
     or not has_table_privilege('authenticated','public.custo_categoria','select')
     or not has_table_privilege('service_role','public.custo_categoria','select') then
    raise exception 'E060 incompleta: privilegios de custo_categoria';
  end if;
  if not (exists (select 1 from public.custo_categoria having count(*) >= 26)) then raise exception 'E060 incompleta: carga incompleta'; end if;
  if not (exists (select 1 from public.custo_categoria c join public.tributo t on t.id=c.tributo_id where c.codigo='II' and t.codigo='II')) then raise exception 'E060 incompleta: II sem tributo ligado'; end if;
  if not (exists (select 1 from public.custo_categoria c join public.tributo t on t.id=c.tributo_id where c.codigo='AFRMM' and t.codigo='AFRMM')) then raise exception 'E060 incompleta: AFRMM sem tributo ligado'; end if;
  if not (exists (select 1 from public.custo_categoria where codigo='MERCADORIA' and compoe_valor_aduaneiro)) then raise exception 'E060 incompleta: MERCADORIA fora do valor aduaneiro'; end if;
  if not (not exists (select 1 from public.custo_categoria group by ordem having count(*) > 1)) then raise exception 'E060 incompleta: ordem duplicada'; end if;
end
$prova$;

commit;
