-- E216 - Carga das 14 etapas do Kanban, dos 30 marcos e dos 80 itens do modelo de lista de verificacao (v1, manual sec. 3 e 4).
-- Esperado: 14 etapas ativas (1 terminal: encerramento), 80 itens (62 obrigatorios), 30 marcos (10 vem do rastreio).
-- Idempotente (on conflict do nothing); nao mexe em carga existente. Empresa: comex.carga_tenant_id, senao empresa_padrao_rotinas, senao a mais antiga.
-- documento_tipo_id fica nulo para CONTRATO, UN38_3, SWIFT, REL_INSPECAO, CI_RFB e PREST_CONTAS (nao existem em documento_tipo ate a E214).
-- E216 - Carga das etapas do Kanban, marcos e listas de verificacao, e E217 - biblioteca de riscos e regras de alerta.
-- Fonte: plano/05_MANUAL_DA_IMPORTACAO.md secoes 3, 4 e 5 (v1, pesquisa 27/12/2026).
-- Esperado: 14 etapas, 80 itens (62 obrigatorios), 30 marcos (10 do rastreio); 49 regras, 77 riscos (16 com regra, 25 itens com risco).
-- Idempotente: on conflict do nothing; vinculo so quando nulo. Empresa: comex.carga_tenant_id, senao empresa_padrao_rotinas, senao a mais antiga.
begin;

do $carga$
declare
  v_tenant uuid;
begin
  v_tenant := nullif(current_setting('comex.carga_tenant_id', true), '')::uuid;
  if v_tenant is null then
    begin
      select t.id into v_tenant from public.configuracao_sistema c join public.tenants t on (c.valor->>'matriz')::boolean and t.id::text is not null where c.chave = 'empresa_padrao_rotinas' limit 1;
    exception when others then v_tenant := null; end;
  end if;
  if v_tenant is null then
    select id into v_tenant from public.tenants order by created_at limit 1;
  end if;
  if v_tenant is null then raise notice 'E216/E217: nenhuma empresa (tenants) para receber a carga; nada gravado.'; return; end if;
  perform set_config('comex.carga_tenant_id', v_tenant::text, true);

  -- E216: 14 etapas
  insert into public.kanban_etapa (tenant_id, codigo, nome, macrofase, ordem, sla_dias, sla_critico_dias, sla_origem, aplica_modais, aplica_modalidades, marco_saida_codigo, terminal, sistema, ativo, orientacao_md)
  select v_tenant, d.codigo, d.nome, d.macrofase::public.macrofase, d.ordem, d.sla, case when d.sla is null then null else 2*d.sla end,
         case when d.sla is null then 'marco_saida' else 'fixo' end, d.mods, '{}'::text[], d.marco, d.terminal, true, true, d.orient
    from jsonb_to_recordset($dados$
[
 {
  "codigo": "planejamento",
  "nome": "Planejamento",
  "macrofase": "planejar",
  "ordem": 10,
  "sla": 7,
  "mods": [],
  "marco": "planejamento_aprovado",
  "terminal": false,
  "orient": "Quem faz: compras e financeiro. Riscos típicos: comprar item que exige certificação sem saber; estourar o limite do Radar; margem que some com o imposto."
 },
 {
  "codigo": "cotacao",
  "nome": "Cotação",
  "macrofase": "comprar",
  "ordem": 20,
  "sla": 14,
  "mods": [],
  "marco": "fornecedor_escolhido",
  "terminal": false,
  "orient": "Quem faz: compras. Riscos típicos: trading que se apresenta como fábrica; amostra perfeita e lote ruim; preço bom com especificação trocada."
 },
 {
  "codigo": "pedido",
  "nome": "Pedido e proforma",
  "macrofase": "comprar",
  "ordem": 30,
  "sla": 5,
  "mods": [],
  "marco": "pedido_confirmado",
  "terminal": false,
  "orient": "Quem faz: compras. Riscos típicos: golpe da troca de conta por e-mail; pedido sem especificação escrita; licença que precisava existir antes do embarque."
 },
 {
  "codigo": "sinal",
  "nome": "Sinal",
  "macrofase": "comprar",
  "ordem": 40,
  "sla": 3,
  "mods": [],
  "marco": "sinal_pago",
  "terminal": false,
  "orient": "Quem faz: financeiro. Riscos típicos: pagar para conta errada; diferença de taxa alta por não cotar."
 },
 {
  "codigo": "producao",
  "nome": "Produção",
  "macrofase": "produzir",
  "ordem": 50,
  "sla": null,
  "mods": [],
  "marco": "producao_concluida",
  "terminal": false,
  "orient": "Quem faz: compras. Riscos típicos: atraso descoberto só no fim; parada de fábrica no Ano Novo Chinês; material trocado."
 },
 {
  "codigo": "inspecao",
  "nome": "Inspeção",
  "macrofase": "produzir",
  "ordem": 60,
  "sla": 5,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "marco": "inspecao_aprovada",
  "terminal": false,
  "orient": "Quem faz: compras, com empresa de inspeção. Riscos típicos: embarcar lote reprovado por pressa; pagar o saldo antes do relatório. Só existe nos modais: maritimo_fcl, maritimo_lcl, aereo, rodoviario."
 },
 {
  "codigo": "embarque",
  "nome": "Reserva e embarque",
  "macrofase": "embarcar",
  "ordem": 70,
  "sla": 10,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "marco": "embarcado",
  "terminal": false,
  "orient": "Quem faz: compras e agente de carga. Riscos típicos: BL com erro, que custa caro para corrigir depois; carga rolada para outro navio; embarcar sem licença. Só existe nos modais: maritimo_fcl, maritimo_lcl, aereo, rodoviario."
 },
 {
  "codigo": "transito",
  "nome": "Em trânsito",
  "macrofase": "transitar",
  "ordem": 80,
  "sla": null,
  "mods": [],
  "marco": "chegada",
  "terminal": false,
  "orient": "Quem faz: financeiro, compras e despachante. Riscos típicos: chegar sem documento original; previsão de chegada que muda e ninguém vê; numerário pedido em cima da hora."
 },
 {
  "codigo": "chegada",
  "nome": "Chegada",
  "macrofase": "nacionalizar",
  "ordem": 90,
  "sla": 3,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "marco": "presenca_de_carga",
  "terminal": false,
  "orient": "Quem faz: despachante e agente de carga. Riscos típicos: free time correndo sem ninguém contar; taxa de destino fora do combinado. Só existe nos modais: maritimo_fcl, maritimo_lcl, aereo, rodoviario."
 },
 {
  "codigo": "despacho",
  "nome": "Despacho aduaneiro",
  "macrofase": "nacionalizar",
  "ordem": 100,
  "sla": 5,
  "mods": [],
  "marco": "desembaracado",
  "terminal": false,
  "orient": "Quem faz: despachante. Riscos típicos: classificação contestada (multa de 1% do valor aduaneiro); licença faltando (multa de 30%); valor contestado; carga parada: sem declaração em 90 dias vira abandono."
 },
 {
  "codigo": "liberacao",
  "nome": "Liberação e retirada",
  "macrofase": "entregar",
  "ordem": 110,
  "sla": 3,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "marco": "retirada",
  "terminal": false,
  "orient": "Quem faz: despachante e transportadora. Riscos típicos: armazenagem que dobra por atraso de um dia; nota com valor errado. Só existe nos modais: maritimo_fcl, maritimo_lcl, aereo, rodoviario."
 },
 {
  "codigo": "transporte",
  "nome": "Transporte interno",
  "macrofase": "entregar",
  "ordem": 120,
  "sla": 3,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "marco": "entregue",
  "terminal": false,
  "orient": "Quem faz: transportadora. Riscos típicos: cobrança de sobreestadia por devolução tardia do vazio. Só existe nos modais: maritimo_fcl, maritimo_lcl, aereo, rodoviario."
 },
 {
  "codigo": "recebimento",
  "nome": "Recebimento",
  "macrofase": "entregar",
  "ordem": 130,
  "sla": 2,
  "mods": [],
  "marco": "conferido",
  "terminal": false,
  "orient": "Quem faz: estoque. Riscos típicos: descobrir falta depois de perder o prazo de reclamação."
 },
 {
  "codigo": "encerramento",
  "nome": "Encerramento",
  "macrofase": "encerrar",
  "ordem": 140,
  "sla": 15,
  "mods": [],
  "marco": "encerrado",
  "terminal": true,
  "orient": "Quem faz: financeiro e compras."
 }
]
$dados$::jsonb) as d(codigo text, nome text, macrofase text, ordem smallint, sla smallint, mods text[], marco text, terminal boolean, orient text)
   on conflict (codigo) do nothing;

  -- E216: 30 marcos (nomes em ingles da pesquisa 04, secao A)
  insert into public.marco_tipo (tenant_id, codigo, nome, nome_en, ordem, etapa_codigo, vem_do_rastreio, evento_rastreio_codigo, obrigatorio, aplica_modais)
  select v_tenant, d.codigo, d.nome, d.nome_en, d.ordem, d.etapa, d.rastreio, d.evento, d.obrigatorio, d.mods
    from jsonb_to_recordset($dados$
[
 {
  "codigo": "planejamento_aprovado",
  "nome": "Planejamento aprovado",
  "nome_en": "Planning Approved",
  "etapa": "planejamento",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 1,
  "mods": []
 },
 {
  "codigo": "fornecedor_escolhido",
  "nome": "Fornecedor escolhido",
  "nome_en": "Supplier Selected",
  "etapa": "cotacao",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 2,
  "mods": []
 },
 {
  "codigo": "amostra_aprovada",
  "nome": "Amostra aprovada",
  "nome_en": "Sample Approved",
  "etapa": "cotacao",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 3,
  "mods": []
 },
 {
  "codigo": "pedido_confirmado",
  "nome": "Pedido confirmado",
  "nome_en": "PO Issued",
  "etapa": "pedido",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 4,
  "mods": []
 },
 {
  "codigo": "sinal_pago",
  "nome": "Sinal pago",
  "nome_en": "Deposit Paid",
  "etapa": "sinal",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 5,
  "mods": []
 },
 {
  "codigo": "producao_iniciada",
  "nome": "Produção iniciada",
  "nome_en": "Production Started",
  "etapa": "producao",
  "rastreio": false,
  "evento": null,
  "obrigatorio": false,
  "ordem": 6,
  "mods": []
 },
 {
  "codigo": "amostra_pre_producao_aprovada",
  "nome": "Amostra de pré-produção aprovada",
  "nome_en": "Pre-Production Sample Approved",
  "etapa": "producao",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 7,
  "mods": []
 },
 {
  "codigo": "producao_concluida",
  "nome": "Produção concluída",
  "nome_en": "Cargo Ready",
  "etapa": "producao",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 8,
  "mods": []
 },
 {
  "codigo": "inspecao_aprovada",
  "nome": "Inspeção aprovada",
  "nome_en": "Pre-Shipment Inspection Approved",
  "etapa": "inspecao",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 9,
  "mods": []
 },
 {
  "codigo": "reserva_confirmada",
  "nome": "Reserva confirmada",
  "nome_en": "Booking Confirmed",
  "etapa": "embarque",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 10,
  "mods": []
 },
 {
  "codigo": "carga_entregue_no_porto",
  "nome": "Carga entregue no porto",
  "nome_en": "Gate In Full",
  "etapa": "embarque",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 11,
  "mods": []
 },
 {
  "codigo": "embarcado",
  "nome": "Embarcado",
  "nome_en": "Loaded on Vessel",
  "etapa": "embarque",
  "rastreio": true,
  "evento": "embarcado",
  "obrigatorio": true,
  "ordem": 12,
  "mods": []
 },
 {
  "codigo": "bl_emitido",
  "nome": "BL emitido",
  "nome_en": "House Bill of Lading Issued",
  "etapa": "transito",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 13,
  "mods": []
 },
 {
  "codigo": "saldo_pago",
  "nome": "Saldo pago",
  "nome_en": "Balance Paid",
  "etapa": "transito",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 14,
  "mods": []
 },
 {
  "codigo": "documentos_originais_recebidos",
  "nome": "Documentos originais recebidos",
  "nome_en": "Originals Received",
  "etapa": "transito",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 15,
  "mods": []
 },
 {
  "codigo": "transbordo",
  "nome": "Transbordo",
  "nome_en": "Transshipment",
  "etapa": "transito",
  "rastreio": true,
  "evento": "chegada_transbordo",
  "obrigatorio": false,
  "ordem": 16,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ]
 },
 {
  "codigo": "chegada",
  "nome": "Chegada",
  "nome_en": "Vessel Arrived",
  "etapa": "transito",
  "rastreio": true,
  "evento": "chegada_destino",
  "obrigatorio": true,
  "ordem": 17,
  "mods": []
 },
 {
  "codigo": "atracado",
  "nome": "Atracado",
  "nome_en": "Vessel Berthed",
  "etapa": "chegada",
  "rastreio": true,
  "evento": "atracado",
  "obrigatorio": true,
  "ordem": 18,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ]
 },
 {
  "codigo": "descarregado",
  "nome": "Descarregado",
  "nome_en": "Discharged",
  "etapa": "chegada",
  "rastreio": true,
  "evento": "descarregado",
  "obrigatorio": true,
  "ordem": 19,
  "mods": []
 },
 {
  "codigo": "presenca_de_carga",
  "nome": "Presença de carga",
  "nome_en": "Available for Pickup",
  "etapa": "chegada",
  "rastreio": true,
  "evento": "presenca_de_carga",
  "obrigatorio": true,
  "ordem": 20,
  "mods": []
 },
 {
  "codigo": "declaracao_registrada",
  "nome": "Declaração registrada",
  "nome_en": "Import Filing Filed",
  "etapa": "despacho",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 21,
  "mods": []
 },
 {
  "codigo": "canal_definido",
  "nome": "Canal definido",
  "nome_en": "Customs Channel Assigned",
  "etapa": "despacho",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 22,
  "mods": []
 },
 {
  "codigo": "desembaracado",
  "nome": "Desembaraçado",
  "nome_en": "Customs Clearance",
  "etapa": "despacho",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 23,
  "mods": []
 },
 {
  "codigo": "icms_recolhido",
  "nome": "ICMS recolhido",
  "nome_en": "ICMS Paid",
  "etapa": "despacho",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 24,
  "mods": []
 },
 {
  "codigo": "carga_liberada_pelo_armador",
  "nome": "Carga liberada pelo armador",
  "nome_en": "Cargo Released",
  "etapa": "liberacao",
  "rastreio": true,
  "evento": "liberado_pelo_armador",
  "obrigatorio": true,
  "ordem": 25,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ]
 },
 {
  "codigo": "retirada",
  "nome": "Retirada",
  "nome_en": "Gate Out Full",
  "etapa": "liberacao",
  "rastreio": true,
  "evento": "saida_do_terminal",
  "obrigatorio": true,
  "ordem": 26,
  "mods": []
 },
 {
  "codigo": "entregue",
  "nome": "Entregue",
  "nome_en": "Delivered in Full",
  "etapa": "transporte",
  "rastreio": true,
  "evento": "entregue",
  "obrigatorio": true,
  "ordem": 27,
  "mods": []
 },
 {
  "codigo": "vazio_devolvido",
  "nome": "Vazio devolvido",
  "nome_en": "Empty Returned",
  "etapa": "transporte",
  "rastreio": true,
  "evento": "vazio_devolvido",
  "obrigatorio": true,
  "ordem": 28,
  "mods": [
   "maritimo_fcl"
  ]
 },
 {
  "codigo": "conferido",
  "nome": "Conferido",
  "nome_en": "Receiving Checked",
  "etapa": "recebimento",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 29,
  "mods": []
 },
 {
  "codigo": "encerrado",
  "nome": "Encerrado",
  "nome_en": "PO Complete",
  "etapa": "encerramento",
  "rastreio": false,
  "evento": null,
  "obrigatorio": true,
  "ordem": 30,
  "mods": []
 }
]
$dados$::jsonb) as d(codigo text, nome text, nome_en text, etapa text, rastreio boolean, evento text, obrigatorio boolean, ordem smallint, mods text[])
   on conflict (codigo) do nothing;

  -- E216: 80 itens do modelo
  insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, documento_tipo_id, campo_referencia, papel_responsavel, aplica_modais, aplica_modalidades, condicao, ativo)
  select v_tenant, e.id, d.codigo, d.ordem, d.titulo, d.tipo::public.tipo_item_checklist, d.obrigatorio, dt.id, d.campo, d.papel::public.papel_no_processo, coalesce(d.mods, '{}'::text[]), coalesce(d.mods_modal, '{}'::text[]), d.cond::public.condicao_item_checklist, true
    from jsonb_to_recordset($dados$
[
 {
  "etapa": "planejamento",
  "codigo": "planejamento_ncm_definido",
  "ordem": 1,
  "titulo": "Produto com NCM definido e parecer de classificação.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "planejamento",
  "codigo": "planejamento_conformidade_rodada",
  "ordem": 2,
  "titulo": "Verificação de conformidade rodada: licenças, órgãos, antidumping.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "planejamento",
  "codigo": "planejamento_simulacao_aprovada",
  "ordem": 3,
  "titulo": "Simulação de custo aprovada, com economia contra o preço nacional.",
  "tipo": "aprovacao",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "planejamento",
  "codigo": "planejamento_modalidade_escolhida",
  "ordem": 4,
  "titulo": "Modalidade escolhida e, se houver trading, contrato vigente.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "planejamento",
  "codigo": "planejamento_radar_suficiente",
  "ordem": 5,
  "titulo": "Saldo do Radar suficiente para o valor previsto.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "planejamento",
  "codigo": "planejamento_data_limite_calculada",
  "ordem": 6,
  "titulo": "Data de necessidade informada e data limite do pedido calculada, com os feriados da China.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "planejamento",
  "codigo": "planejamento_riscos_revisados",
  "ordem": 7,
  "titulo": "Riscos do processo revisados.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "cotacao",
  "codigo": "cotacao_tres_fornecedores",
  "ordem": 1,
  "titulo": "Pedido de cotação enviado a pelo menos três fornecedores.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "primeira_compra",
  "papel": "comprador"
 },
 {
  "etapa": "cotacao",
  "codigo": "cotacao_diligencia_aprovada",
  "ordem": 2,
  "titulo": "Diligência do fornecedor escolhido aprovada: registro empresarial, escopo de fabricação, endereço de fábrica, auditoria, triagem em listas de sanções.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "primeira_compra",
  "papel": "comprador"
 },
 {
  "etapa": "cotacao",
  "codigo": "cotacao_classe_registrada",
  "ordem": 3,
  "titulo": "Classe do fornecedor registrada com evidências (fábrica, trading ou indefinido).",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "primeira_compra",
  "papel": "comprador"
 },
 {
  "etapa": "cotacao",
  "codigo": "cotacao_amostra_aprovada",
  "ordem": 4,
  "titulo": "Amostra aprovada e guardada como amostra de ouro.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "primeira_compra",
  "papel": "comprador"
 },
 {
  "etapa": "cotacao",
  "codigo": "cotacao_cotacao_escolhida",
  "ordem": 5,
  "titulo": "Cotação vencedora escolhida pelo custo nacionalizado, com a justificativa.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "cotacao",
  "codigo": "cotacao_recompra_conferida",
  "ordem": 6,
  "titulo": "Recompra: fornecedor homologado, amostra de ouro guardada e cotação atualizada, com validade vigente.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "recompra",
  "papel": "comprador"
 },
 {
  "etapa": "cotacao",
  "codigo": "cotacao_frete_cotado",
  "ordem": 7,
  "titulo": "Cotações de frete pedidas a dois ou mais agentes de carga.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_pedido_enviado",
  "ordem": 1,
  "titulo": "Pedido de compra enviado com especificação, tolerâncias, embalagem, marcação das caixas, prazo, multa por atraso e direito de inspeção.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "PO",
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_proforma_conferida",
  "ordem": 2,
  "titulo": "Proforma recebida e conferida contra o pedido: razão social, itens, preços, incoterm, porto, prazo, dados bancários.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_contrato_carimbado",
  "ordem": 3,
  "titulo": "Contrato ou pedido com carimbo da empresa do fornecedor.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "CONTRATO",
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_conta_verificada",
  "ordem": 4,
  "titulo": "Dados bancários do fornecedor verificados por outro canal; o titular da conta é a mesma empresa do contrato.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_arte_rotulo_aprovada",
  "ordem": 5,
  "titulo": "Arte do rótulo e da etiqueta aprovada antes de produzir: texto em português, país de origem, importador com CNPJ e, em têxtil, composição e cuidados.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_bateria_documentos",
  "ordem": 6,
  "titulo": "Bateria: relatório UN 38.3 e ficha de segurança recebidos antes de fechar o pedido.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "UN38_3",
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "tem_bateria",
  "papel": "comprador"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_incoterm_fob",
  "ordem": 7,
  "titulo": "Incoterm recomendado para começar: FOB, com frete e seguro contratados pela empresa.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "pedido",
  "codigo": "pedido_catalogo_iniciado",
  "ordem": 8,
  "titulo": "Cadastro do produto no Catálogo do Portal Único iniciado; licença pedida, se o item exigir licença antes do embarque.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "sinal",
  "codigo": "sinal_sinal_liberado",
  "ordem": 1,
  "titulo": "Pagamento do sinal liberado no sistema, com as travas atendidas.",
  "tipo": "pagamento",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "tem_sinal",
  "papel": "financeiro"
 },
 {
  "etapa": "sinal",
  "codigo": "sinal_cambio_fechado",
  "ordem": 2,
  "titulo": "Câmbio fechado e comprovante da remessa anexado.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "SWIFT",
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "tem_sinal_com_cambio",
  "papel": "financeiro"
 },
 {
  "etapa": "sinal",
  "codigo": "sinal_recebimento_confirmado",
  "ordem": 3,
  "titulo": "Confirmação de recebimento pelo fornecedor.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "tem_sinal",
  "papel": "financeiro"
 },
 {
  "etapa": "sinal",
  "codigo": "sinal_adiantamento_encomenda",
  "ordem": 4,
  "titulo": "Encomenda: adiantamento à trading dentro do sinal do contrato; valor acima dele pode fazer a operação ser tratada como conta e ordem.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [
   "encomenda"
  ],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "sinal",
  "codigo": "sinal_cambio_cotado",
  "ordem": 5,
  "titulo": "Cotação de câmbio em pelo menos duas instituições, comparando o custo efetivo contra a taxa oficial do dia.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "producao",
  "codigo": "producao_pre_producao_aprovada",
  "ordem": 1,
  "titulo": "Amostra de pré-produção aprovada antes da produção em massa.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "primeira_compra_ou_personalizado",
  "papel": "comprador"
 },
 {
  "etapa": "producao",
  "codigo": "producao_carga_pronta_confirmada",
  "ordem": 2,
  "titulo": "Data de carga pronta confirmada pelo fornecedor.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "pedido_exterior.data_carga_pronta_atual",
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "producao",
  "codigo": "producao_acompanhamento_semanal",
  "ordem": 3,
  "titulo": "Acompanhamento semanal com foto: matéria-prima, início, metade, acabamento, embalagem.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "producao",
  "codigo": "producao_inspecao_durante",
  "ordem": 4,
  "titulo": "Inspeção durante a produção no primeiro pedido de um fornecedor, quando o valor justificar.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "producao",
  "codigo": "producao_pre_embarque_agendada",
  "ordem": 5,
  "titulo": "Inspeção pré-embarque agendada para quando a produção estiver concluída e 80% embalada.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "producao",
  "codigo": "producao_reserva_pedida",
  "ordem": 6,
  "titulo": "Reserva de frete pedida duas a três semanas antes da carga pronta.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "inspecao",
  "codigo": "inspecao_inspecao_realizada",
  "ordem": 1,
  "titulo": "Inspeção pré-embarque realizada por terceiro, com amostragem definida (nível II; crítico 0; maior 2,5; menor 4,0, salvo outro acordo).",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "exige_inspecao",
  "papel": "comprador"
 },
 {
  "etapa": "inspecao",
  "codigo": "inspecao_relatorio_decidido",
  "ordem": 2,
  "titulo": "Relatório recebido e decisão registrada: liberar, liberar com ressalva ou barrar.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "REL_INSPECAO",
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "exige_inspecao",
  "papel": "comprador"
 },
 {
  "etapa": "inspecao",
  "codigo": "inspecao_reprovacao_tratada",
  "ordem": 3,
  "titulo": "Reprovação tratada: retrabalho e nova inspeção antes de qualquer saldo.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "inspecao_reprovada",
  "papel": "comprador"
 },
 {
  "etapa": "inspecao",
  "codigo": "inspecao_quantidade_e_rotulo",
  "ordem": 4,
  "titulo": "Conferência de quantidade, embalagem, marcação das caixas e rótulo em português.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_reserva_confirmada",
  "ordem": 1,
  "titulo": "Reserva confirmada, com navio, data limite de entrega da carga e data limite dos documentos.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "embarque.numero_reserva",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "agente_carga"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_seguro_contratado",
  "ordem": 2,
  "titulo": "Seguro internacional contratado antes do embarque.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "APOLICE",
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_rascunhos_conferidos",
  "ordem": 3,
  "titulo": "Rascunhos de invoice, packing list e BL conferidos entre si e contra o pedido: consignatário com CNPJ, descrição, NCM, quantidades, pesos, volumes, incoterm, portos.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_bl_rascunho_aprovado",
  "ordem": 4,
  "titulo": "Rascunho do BL aprovado por escrito.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "embarque.bl_rascunho_aprovado",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_licenca_deferida",
  "ordem": 5,
  "titulo": "Licença deferida, se o item exige licença antes do embarque.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "LPCO",
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "exige_licenca_antes_do_embarque",
  "papel": "despachante"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_saldo_antes_do_embarque",
  "ordem": 6,
  "titulo": "Saldo pago antes do embarque, com a inspeção aprovada.",
  "tipo": "pagamento",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "saldo_antes_do_embarque",
  "papel": "financeiro"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_madeira_ippc",
  "ordem": 7,
  "titulo": "Embalagem de madeira com marca IPPC, ou palete sem madeira bruta, confirmada pelo fornecedor.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "embarque",
  "codigo": "embarque_free_time_negociado",
  "ordem": 8,
  "titulo": "Free time negociado e registrado; supervisão de carregamento quando o valor justificar.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "transito",
  "codigo": "transito_bl_recebido",
  "ordem": 1,
  "titulo": "BL emitido e cópia recebida.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "agente_carga"
 },
 {
  "etapa": "transito",
  "codigo": "transito_saldo_contra_bl",
  "ordem": 2,
  "titulo": "Saldo pago contra cópia do BL e relatório de inspeção aprovado.",
  "tipo": "pagamento",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": "saldo_contra_bl",
  "papel": "financeiro"
 },
 {
  "etapa": "transito",
  "codigo": "transito_bl_original_liberado",
  "ordem": 3,
  "titulo": "BL original recebido ou liberação eletrônica confirmada.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "embarque.bl_liberado",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "agente_carga"
 },
 {
  "etapa": "transito",
  "codigo": "transito_documentos_ao_despachante",
  "ordem": 4,
  "titulo": "Documentos enviados ao despachante: invoice, packing list, BL, certificados.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "transito",
  "codigo": "transito_numerario_aprovado",
  "ordem": 5,
  "titulo": "Numerário estimado e aprovado.",
  "tipo": "aprovacao",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "transito",
  "codigo": "transito_rastreio_ativo",
  "ordem": 6,
  "titulo": "Rastreio ativo; mudança de previsão de chegada acompanhada.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "transito",
  "codigo": "transito_rascunho_declaracao",
  "ordem": 7,
  "titulo": "Rascunho da declaração conferido contra invoice, packing list e catálogo; produto ativo no Catálogo do Portal Único.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [
   "direta"
  ],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "chegada",
  "codigo": "chegada_descarga_registrada",
  "ordem": 1,
  "titulo": "Atracação e descarga registradas; início do free time registrado.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "embarque.data_descarga",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "agente_carga"
 },
 {
  "etapa": "chegada",
  "codigo": "chegada_afrmm_pago",
  "ordem": 2,
  "titulo": "AFRMM pago e conhecimento eletrônico regular.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "embarque.afrmm_pago",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "chegada",
  "codigo": "chegada_presenca_de_carga",
  "ordem": 3,
  "titulo": "Presença de carga informada pelo terminal.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "embarque.data_presenca_carga",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "chegada",
  "codigo": "chegada_taxas_conferidas",
  "ordem": 4,
  "titulo": "Taxas do agente no destino conferidas contra a cotação.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "agente_carga"
 },
 {
  "etapa": "despacho",
  "codigo": "despacho_declaracao_registrada",
  "ordem": 1,
  "titulo": "Declaração registrada (DUIMP) e número informado.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "processo_importacao.numero_declaracao",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "despacho",
  "codigo": "despacho_tributos_recolhidos",
  "ordem": 2,
  "titulo": "Tributos recolhidos; comprovantes anexados.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "despacho",
  "codigo": "despacho_canal_informado",
  "ordem": 3,
  "titulo": "Canal informado; exigências respondidas no prazo.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "processo_importacao.canal",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "despacho",
  "codigo": "despacho_icms_resolvido",
  "ordem": 4,
  "titulo": "ICMS recolhido ou exonerado, conforme o caso.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "declaracao_importacao.icms_forma",
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "despacho",
  "codigo": "despacho_desembaraco_registrado",
  "ordem": 5,
  "titulo": "Desembaraço registrado, com o comprovante.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "CI_RFB",
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "despacho",
  "codigo": "despacho_tributos_courier",
  "ordem": 6,
  "titulo": "Tributos da remessa expressa pagos ao courier, com o comprovante.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "courier"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "despacho",
  "codigo": "despacho_tributos_comparados",
  "ordem": 7,
  "titulo": "Tributos recolhidos comparados com a simulação.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "liberacao",
  "codigo": "liberacao_armazenagem_paga",
  "ordem": 1,
  "titulo": "Armazenagem e taxas do terminal pagas.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "liberacao",
  "codigo": "liberacao_liberada_pelo_armador",
  "ordem": 2,
  "titulo": "Carga liberada pelo armador.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "liberacao",
  "codigo": "liberacao_nota_de_entrada",
  "ordem": 3,
  "titulo": "Nota fiscal de entrada emitida e conferida contra a declaração (ou nota da trading recebida).",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "despachante"
 },
 {
  "etapa": "liberacao",
  "codigo": "liberacao_transporte_contratado",
  "ordem": 4,
  "titulo": "Transporte contratado, com seguro.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "transportadora"
 },
 {
  "etapa": "transporte",
  "codigo": "transporte_entrega_confirmada",
  "ordem": 1,
  "titulo": "Coleta realizada e entrega confirmada.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "transporte_interno.entrega_realizada",
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "transportadora"
 },
 {
  "etapa": "transporte",
  "codigo": "transporte_vazio_devolvido",
  "ordem": 2,
  "titulo": "Contêiner vazio devolvido dentro do prazo, com comprovante.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "conteiner.data_devolucao_vazio",
  "mods": [
   "maritimo_fcl"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "transportadora"
 },
 {
  "etapa": "recebimento",
  "codigo": "recebimento_lacre_conferido",
  "ordem": 1,
  "titulo": "Lacre conferido.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [
   "maritimo_fcl"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "responsavel"
 },
 {
  "etapa": "recebimento",
  "codigo": "recebimento_itens_contados",
  "ordem": 2,
  "titulo": "Itens contados contra o packing list.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "responsavel"
 },
 {
  "etapa": "recebimento",
  "codigo": "recebimento_avarias_registradas",
  "ordem": 3,
  "titulo": "Avarias e faltas fotografadas e registradas.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "responsavel"
 },
 {
  "etapa": "recebimento",
  "codigo": "recebimento_entrada_no_estoque",
  "ordem": 4,
  "titulo": "Entrada no estoque feita.",
  "tipo": "campo_preenchido",
  "obrigatorio": true,
  "doc": null,
  "campo": "recebimento.entrada_estoque_em",
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "responsavel"
 },
 {
  "etapa": "recebimento",
  "codigo": "recebimento_reclamacao_aberta",
  "ordem": 5,
  "titulo": "Reclamação ao fornecedor aberta, se houver divergência, dentro do prazo de reclamação do contrato.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "encerramento",
  "codigo": "encerramento_prestacao_conferida",
  "ordem": 1,
  "titulo": "Prestação de contas do despachante recebida e conferida.",
  "tipo": "documento",
  "obrigatorio": true,
  "doc": "PREST_CONTAS",
  "campo": null,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl",
   "aereo",
   "rodoviario"
  ],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "encerramento",
  "codigo": "encerramento_custos_lancados",
  "ordem": 2,
  "titulo": "Todos os custos realizados lançados; rateio feito.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "encerramento",
  "codigo": "encerramento_processo_fechado",
  "ordem": 3,
  "titulo": "Processo fechado: custo por unidade, previsto contra realizado, economia contra o nacional.",
  "tipo": "automatico",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "financeiro"
 },
 {
  "etapa": "encerramento",
  "codigo": "encerramento_avaliacoes_feitas",
  "ordem": 4,
  "titulo": "Fornecedor e parceiros avaliados.",
  "tipo": "manual",
  "obrigatorio": true,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "encerramento",
  "codigo": "encerramento_licoes_registradas",
  "ordem": 5,
  "titulo": "Lições aprendidas registradas; o que virou regra entra na lista de verificação da etapa.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 },
 {
  "etapa": "encerramento",
  "codigo": "encerramento_dossie_arquivado",
  "ordem": 6,
  "titulo": "Dossiê do processo arquivado.",
  "tipo": "manual",
  "obrigatorio": false,
  "doc": null,
  "campo": null,
  "mods": [],
  "mods_modal": [],
  "cond": null,
  "papel": "comprador"
 }
]
$dados$::jsonb) as d(etapa text, codigo text, ordem smallint, titulo text, tipo text, obrigatorio boolean, doc text, campo text, mods text[], mods_modal text[], cond text, papel text)
    join public.kanban_etapa e on e.tenant_id = v_tenant and e.codigo = d.etapa
    left join public.documento_tipo dt on dt.codigo = d.doc
   on conflict (etapa_id, codigo) do nothing;

  if (select count(*) from public.kanban_etapa where tenant_id = v_tenant and ativo) < 14
     or (select count(*) from public.kanban_etapa_item_modelo where tenant_id = v_tenant) < 80
     or (select count(*) from public.marco_tipo where tenant_id = v_tenant) < 30 then
    raise exception 'E216: carga incompleta' using errcode = 'P0001', detail = 'CX000';
  end if;
  raise notice 'E216: carga aplicada';
end;
$carga$;

commit;
