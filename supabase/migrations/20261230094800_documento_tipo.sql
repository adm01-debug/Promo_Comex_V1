-- E059 - tabela `documento_tipo`, com a carga dos documentos da importacao
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador grava.
-- Cada linha diz quem emite o documento, em que etapa ele passa a ser
-- cobrado, em que modal vale e o que conferir nele (`campos_conferencia`).
-- D-59: `etapa_exigida_codigo` entra vazio porque a tabela de etapas do
-- Kanban ainda nao existe; a E0xx liga o codigo da etapa depois. Nenhuma
-- linha perde o dado: o campo fica nulo ate a ligacao, e nada se apaga.

begin;

create table if not exists public.documento_tipo (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  nome                  text          not null,
  nome_en               text,
  descricao_md          text          not null,
  emissor               text          not null,
  etapa_exigida_codigo  text,
  aplica_modais         text[]        not null default '{}',
  aplica_modalidades    text[]        not null default '{}',
  campos_conferencia    jsonb         not null default '[]'::jsonb,
  original_fisico       boolean       not null default false,
  ordem                 smallint,
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_documento_tipo primary key (id)
);

comment on table public.documento_tipo is
  'Catalogo dos documentos da importacao, com o que conferir em cada um.';

comment on column public.documento_tipo.codigo is 'Codigo do documento: PO, PI, CI, PL, BL, AWB, DI, DUIMP, NF_ENTRADA, CAMBIO, LAUDO, entre outros.';
comment on column public.documento_tipo.emissor is 'Quem emite: fornecedor, armador, transportadora, despachante, banco, orgao, importador.';
comment on column public.documento_tipo.etapa_exigida_codigo is 'Codigo da etapa do Kanban em que o documento passa a ser cobrado.';
comment on column public.documento_tipo.aplica_modais is 'Modais em que o documento se aplica: maritimo, aereo, rodoviario, ferroviario.';
comment on column public.documento_tipo.aplica_modalidades is 'Modalidades em que se aplica: FCL, LCL, aereo, courier.';
comment on column public.documento_tipo.campos_conferencia is 'Itens a conferir no documento, com dica de cada um.';
comment on column public.documento_tipo.original_fisico is 'Verdadeiro quando o original em papel ou viavel e exigido.';

alter table public.documento_tipo drop constraint if exists uq_documento_tipo_codigo;
alter table public.documento_tipo add constraint uq_documento_tipo_codigo unique (codigo);
alter table public.documento_tipo drop constraint if exists ck_documento_tipo_emissor;
alter table public.documento_tipo add constraint ck_documento_tipo_emissor
  check (emissor in ('fornecedor','armador','transportadora','despachante','banco','orgao','importador','seguradora','laboratorio'));

create index if not exists idx_documento_tipo_etapa
  on public.documento_tipo (etapa_exigida_codigo, ordem);

drop trigger if exists trg_documento_tipo_updated_at on public.documento_tipo;
create trigger trg_documento_tipo_updated_at
  before update on public.documento_tipo
  for each row execute function public.comex_marcar_atualizacao();

drop policy if exists documento_tipo_leitura on public.documento_tipo;
create policy documento_tipo_leitura on public.documento_tipo
  for select to authenticated using (true);

drop policy if exists documento_tipo_insercao on public.documento_tipo;
create policy documento_tipo_insercao on public.documento_tipo
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists documento_tipo_alteracao on public.documento_tipo;
create policy documento_tipo_alteracao on public.documento_tipo
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

alter table public.documento_tipo enable row level security;

revoke all on public.documento_tipo from public, anon, authenticated;
grant select, insert, update on public.documento_tipo to authenticated;
grant all on public.documento_tipo to service_role;

-- Carga do catalogo de documentos da importacao.
insert into public.documento_tipo
  (codigo, nome, nome_en, descricao_md, emissor, aplica_modais, aplica_modalidades,
   original_fisico, ordem)
select d.cod, d.nome, d.nome_en, d.descricao, d.emissor, d.modais, d.mods, d.orig, d.ordem
  from (values
    ('PO','Pedido de compra','Purchase order','Pedido do comprador ao fornecedor. E o documento que abre o processo.','importador',array['maritimo','aereo','rodoviario']::text[],array['FCL','LCL','aereo','courier']::text[],false,10),
    ('PI','Proforma invoice','Proforma invoice','Documento do fornecedor com preco, prazo e condicao antes do pedido fechado.','fornecedor',array['maritimo','aereo']::text[],array['FCL','LCL','aereo']::text[],false,20),
    ('CI','Commercial invoice','Commercial invoice','Fatura comercial. E a base do valor aduaneiro e de toda a conta fiscal.','fornecedor',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],true,30),
    ('PL','Packing list','Packing list','Lista de volumes, pesos e medidas. Base do frete e da conferencia fisica.','fornecedor',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,40),
    ('BL','Bill of lading','Bill of lading','Conhecimento de embarque maritimo. E o documento que da posse da carga.','armador',array['maritimo']::text[],array['FCL','LCL']::text[],false,50),
    ('HBL','House bill of lading','House bill of lading','Conhecimento emitido pelo agente de carga no LCL.','transportadora',array['maritimo']::text[],array['LCL']::text[],false,51),
    ('AWB','Air waybill','Air waybill','Conhecimento aereo.','transportadora',array['aereo']::text[],array['aereo','courier']::text[],false,52),
    ('CO','Certificate of origin','Certificate of origin','Certificado de origem, necessario para beneficio tarifario.','orgao',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],true,60),
    ('LI','Licenca de importacao','Import licence','Licenca emitida no Siscomex para produto com anuencia.','orgao',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,70),
    ('LPCO','LPCO','Single window licence','Licenca, permissao, certificado e outros documentos no Portal Unico.','orgao',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,71),
    ('DI','Declaracao de importacao','Import declaration','Declaracao no Siscomex, usada no regime antigo.','despachante',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,80),
    ('DUIMP','DUIMP','Single import declaration','Declaracao unica de importacao, que substitui a DI.','despachante',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,81),
    ('NF_ENTRADA','Nota fiscal de entrada','Inbound invoice','Nota fiscal que da entrada da mercadoria no estoque e no fiscal.','importador',array['maritimo','aereo','rodoviario']::text[],array['FCL','LCL','aereo','courier']::text[],false,90),
    ('CAMBIO','Contrato de cambio','Exchange contract','Contrato de cambio fechado para pagar o fornecedor.','banco',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,91),
    ('APOLICE','Apolice de seguro','Insurance policy','Apolice de seguro da carga.','seguradora',array['maritimo','aereo','rodoviario']::text[],array['FCL','LCL','aereo','courier']::text[],false,92),
    ('LAUDO','Laudo de inspecao','Inspection report','Laudo de inspecao da mercadoria, exigido por NCM ou pelo comprador.','laboratorio',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,93),
    ('MSDS','Ficha de seguranca','Material safety data sheet','Ficha de seguranca do produto quimico, exigida para embarque.','fornecedor',array['maritimo','aereo']::text[],array['FCL','LCL','aereo']::text[],false,94),
    ('PNR','Prestacao de contas','Funds application','Prestacao de contas do numerario ao despachante.','despachante',array['maritimo','aereo']::text[],array['FCL','LCL','aereo','courier']::text[],false,95),
    ('PROCURACAO','Procuracao','Power of attorney','Procuracao ao despachante para representar a empresa no despacho.','importador',array['maritimo','aereo','rodoviario']::text[],array['FCL','LCL','aereo','courier']::text[],true,96)
  ) as d(cod, nome, nome_en, descricao, emissor, modais, mods, orig, ordem)
on conflict (codigo) do nothing;

-- Itens a conferir em cada documento.
update public.documento_tipo set campos_conferencia = '[{"item":"Preco unitario","dica":"Confere com a cotacao aprovada."}, {"item":"Incoterm","dica":"Confere com o que foi negociado."}, {"item":"Prazo de entrega","dica":"Bate com a data prometida ao cliente."}]'::jsonb
  where codigo = 'PO';
update public.documento_tipo set campos_conferencia = '[{"item":"Dados do fornecedor","dica":"Razao social e endereco no pais de origem."}, {"item":"Incoterm","dica":"Igual ao do pedido."}, {"item":"Validade","dica":"A proforma tem prazo."}]'::jsonb
  where codigo = 'PI';
update public.documento_tipo set campos_conferencia = '[{"item":"Valor total","dica":"Soma dos itens confere com o pedido."}, {"item":"Incoterm","dica":"Igual ao da proforma."}, {"item":"Peso bruto","dica":"Bate com o packing list."}, {"item":"Pais de origem","dica":"Declarado item por item."}, {"item":"NCM","dica":"Confere com a classificacao feita aqui."}]'::jsonb
  where codigo = 'CI';
update public.documento_tipo set campos_conferencia = '[{"item":"Numero de volumes","dica":"Bate com o conhecimento de embarque."}, {"item":"Peso bruto e liquido","dica":"Bate com a fatura."}, {"item":"Cubagem","dica":"Bate com a cotacao de frete."}]'::jsonb
  where codigo = 'PL';
update public.documento_tipo set campos_conferencia = '[{"item":"Consignatario","dica":"Tem de ser o importador ou quem ele indicou."}, {"item":"Porto de descarga","dica":"Confere com o planejado."}, {"item":"Frete","dica":"Prepaid ou collect, conforme o incoterm."}, {"item":"Clausulas","dica":"Sem ressalva de avaria."}]'::jsonb
  where codigo = 'BL';
update public.documento_tipo set campos_conferencia = '[{"item":"Agente","dica":"Quem e o agente e quem responde no destino."}, {"item":"Consolidacao","dica":"Tem de casar com o master."}]'::jsonb
  where codigo = 'HBL';
update public.documento_tipo set campos_conferencia = '[{"item":"Numero de volumes","dica":"Bate com o packing list."}, {"item":"Peso taxavel","dica":"Bate com o frete."}, {"item":"Aeroporto de destino","dica":"Confere com o planejado."}]'::jsonb
  where codigo = 'AWB';
update public.documento_tipo set campos_conferencia = '[{"item":"Acordo","dica":"Qual acordo da origem ao beneficio."}, {"item":"NCM","dica":"Confere com a fatura."}, {"item":"Validade","dica":"O certificado tem prazo."}]'::jsonb
  where codigo = 'CO';
update public.documento_tipo set campos_conferencia = '[{"item":"Numero e data","dica":"Conferem no Siscomex."}, {"item":"Orgao anuente","dica":"E o orgao da NCM."}, {"item":"Validade","dica":"Nao pode vencer antes do embarque."}]'::jsonb
  where codigo = 'LI';
update public.documento_tipo set campos_conferencia = '[{"item":"Numero do LPCO","dica":"Conferem no Portal Unico."}, {"item":"Orgao","dica":"E o orgao da NCM."}, {"item":"Condicao","dica":"Bate com a condicao da exigencia."}]'::jsonb
  where codigo = 'LPCO';
update public.documento_tipo set campos_conferencia = '[{"item":"Numero e data de registro","dica":"Conferem no Siscomex."}, {"item":"Valor aduaneiro","dica":"Bate com a conta do sistema."}, {"item":"Tributos","dica":"Batem com a conta do sistema."}]'::jsonb
  where codigo = 'DI';
update public.documento_tipo set campos_conferencia = '[{"item":"Numero e data","dica":"Conferem no Portal Unico."}, {"item":"Valor aduaneiro","dica":"Bate com a conta do sistema."}, {"item":"Tributos","dica":"Batem com a conta do sistema."}, {"item":"NCM","dica":"Confere com a classificacao feita aqui."}]'::jsonb
  where codigo = 'DUIMP';
update public.documento_tipo set campos_conferencia = '[{"item":"Valor total","dica":"Bate com a conta do sistema."}, {"item":"Creditos de ICMS e IPI","dica":"Batem com a apuracao."}, {"item":"CFOP","dica":"E o de importacao."}]'::jsonb
  where codigo = 'NF_ENTRADA';
update public.documento_tipo set campos_conferencia = '[{"item":"Taxa","dica":"Bate com a usada na conta."}, {"item":"IOF","dica":"Bate com o parametro fiscal."}, {"item":"Vencimento","dica":"Bate com o prazo do fornecedor."}]'::jsonb
  where codigo = 'CAMBIO';
update public.documento_tipo set campos_conferencia = '[{"item":"Valor segurado","dica":"Cobre o valor da carga e o frete."}, {"item":"Cobertura","dica":"Cobre o risco do trajeto."}, {"item":"Vigencia","dica":"Cobre as datas do embarque."}]'::jsonb
  where codigo = 'APOLICE';
update public.documento_tipo set campos_conferencia = '[{"item":"Escopo","dica":"Cobre o que a NCM exige."}, {"item":"Data","dica":"Antes do embarque."}, {"item":"Laboratorio","dica":"E acreditado."}]'::jsonb
  where codigo = 'LAUDO';
update public.documento_tipo set campos_conferencia = '[{"item":"Versao","dica":"E a atual."}, {"item":"Classificacao","dica":"Bate com a carga perigosa declarada."}]'::jsonb
  where codigo = 'MSDS';
update public.documento_tipo set campos_conferencia = '[{"item":"Comprovantes","dica":"Todos os pagos estao comprovados."}, {"item":"Saldo","dica":"Devolvido ou cobrado."}]'::jsonb
  where codigo = 'PNR';
update public.documento_tipo set campos_conferencia = '[{"item":"Poderes","dica":"Cobrem representacao e despacho."}, {"item":"Validade","dica":"Nao venceu."}]'::jsonb
  where codigo = 'PROCURACAO';

do $prova$
declare
  v_n integer;
begin
  if to_regclass('public.documento_tipo') is null then raise exception 'E059 incompleta: documento_tipo ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='documento_tipo' and c.relrowsecurity) then
    raise exception 'E059 incompleta: documento_tipo sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='documento_tipo';
  if v_n <> 3 then raise exception 'E059 incompleta: documento_tipo tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.documento_tipo','select')
     or not has_table_privilege('authenticated','public.documento_tipo','select')
     or not has_table_privilege('service_role','public.documento_tipo','select') then
    raise exception 'E059 incompleta: privilegios de documento_tipo';
  end if;
  if not (exists (select 1 from public.documento_tipo having count(*) >= 19)) then raise exception 'E059 incompleta: carga incompleta'; end if;
  if not (exists (select 1 from public.documento_tipo where codigo='CI')) then raise exception 'E059 incompleta: sem CI'; end if;
  if not (exists (select 1 from public.documento_tipo where codigo='DUIMP')) then raise exception 'E059 incompleta: sem DUIMP'; end if;
  if not (exists (select 1 from public.documento_tipo where codigo='CI' and jsonb_array_length(campos_conferencia) >= 3)) then raise exception 'E059 incompleta: CI sem itens de conferencia'; end if;
  if not (exists (select 1 from public.documento_tipo where codigo='BL' and 'maritimo' = any(aplica_modais))) then raise exception 'E059 incompleta: BL com modal errado'; end if;
end
$prova$;

commit;
