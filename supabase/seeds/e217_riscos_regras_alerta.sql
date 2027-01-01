-- E217 - Carga das 49 regras de alerta e dos 77 riscos do catalogo (v1, manual sec. 5 e pesquisa 04).
-- Esperado: 49 regras (34 agendadas, 15 de evento com evento_origem), 77 riscos; 16 riscos com regra e 25 itens com risco (vinculos so quando nulo).
-- Idempotente (on conflict do nothing). Empresa: comex.carga_tenant_id, senao empresa_padrao_rotinas, senao a mais antiga.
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
  -- E217: 49 regras de alerta
  insert into public.regra_alerta (tenant_id, codigo, nome, descricao_md, tipo, gatilho, evento_origem, parametros, severidade, canais, papeis_destino, avisa_externos, cria_ocorrencia, cria_tarefa, orientacao_md, ativo)
  select v_tenant, d.codigo, d.nome, d.descricao, d.tipo::public.tipo_regra_alerta, d.gatilho, d.evento, d.parametros, d.sev::public.severidade, d.canais, d.papeis, false, d.oc, d.tar, d.ori, true
    from jsonb_to_recordset($dados$
[
 {
  "codigo": "PARADO_NA_ETAPA",
  "nome": "Processo parado na etapa",
  "descricao": "Dispara quando permanência acima do prazo da etapa; na etapa de prazo dinâmico, depois da data prevista do marco de saída. Padrão: prazo e dobro do prazo; data prevista e sete dias depois.",
  "tipo": "permanencia_em_etapa",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "multiplos_do_prazo": [
    1,
    2
   ],
   "severidade_no_ultimo": "alta"
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "A etapa passou do prazo e o processo está parado. Veja o que falta concluir e cobre o responsável."
 },
 {
  "codigo": "DATA_LIMITE_PEDIDO",
  "nome": "Data limite do pedido",
  "descricao": "Dispara quando falta pouco para a data limite do pedido. Padrão: 7 e 2 dias antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    7,
    2
   ]
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "A data limite do pedido está próxima; se passar, a carga chega depois do prazo de uso."
 },
 {
  "codigo": "PRODUCAO_ATRASADA",
  "nome": "Produção atrasada",
  "descricao": "Dispara quando nova data de carga pronta além da prometida. Padrão: qualquer atraso.",
  "tipo": "mudanca_de_data",
  "gatilho": "evento",
  "evento": "producao_acompanhamento.data_adiada",
  "parametros": {},
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": true,
  "tar": true,
  "ori": "O fornecedor informou nova data de carga pronta além da prometida. Replaneje o embarque e o custo do atraso."
 },
 {
  "codigo": "FERIADO_CHINA",
  "nome": "Produção ou embarque em feriado chinês",
  "descricao": "Dispara quando produção ou embarque cai em parada de fábrica. Padrão: 45 dias antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    45
   ]
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "Produção ou embarque cai em parada de fábrica na China. Antecipe ou renegocie o prazo."
 },
 {
  "codigo": "INSPECAO_REPROVADA",
  "nome": "Inspeção reprovada",
  "descricao": "Dispara quando resultado reprovado. Padrão: imediato.",
  "tipo": "conformidade",
  "gatilho": "evento",
  "evento": "inspecao.reprovada",
  "parametros": {},
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": true,
  "tar": true,
  "ori": "A inspeção reprovou o lote. Decida entre correção, nova inspeção ou cancelamento antes de pagar o saldo."
 },
 {
  "codigo": "DOC_OBRIGATORIO_FALTANDO",
  "nome": "Documento obrigatório faltando",
  "descricao": "Dispara quando documento exigido pela etapa não aprovado. Padrão: 3 dias na etapa.",
  "tipo": "documento_faltando",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    3
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Documento exigido pela etapa não foi aprovado. Anexe o documento ou justifique a dispensa."
 },
 {
  "codigo": "CORTE_DOCUMENTOS",
  "nome": "Corte de documentos do embarque",
  "descricao": "Dispara quando data limite dos documentos do embarque. Padrão: 3 e 1 dia antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    3,
    1
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "O prazo para fechar os documentos do embarque está vencendo. Complete invoice, packing list e BL."
 },
 {
  "codigo": "ETA_MUDOU",
  "nome": "Previsão de chegada mudou",
  "descricao": "Dispara quando previsão de chegada mudou além da tolerância, comparada com a última previsão avisada. Padrão: 2 dias.",
  "tipo": "mudanca_de_data",
  "gatilho": "evento",
  "evento": "rastreio.eta_alterada",
  "parametros": {},
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "A previsão de chegada mudou além da tolerância. Confirme com o armador e avise o cliente."
 },
 {
  "codigo": "CARGA_ROLADA",
  "nome": "Carga rolada",
  "descricao": "Dispara quando navio ou viagem mudou depois da reserva, pelo rastreio ou por alteração digitada. Padrão: imediato.",
  "tipo": "evento_rastreio",
  "gatilho": "evento",
  "evento": "rastreio.rolagem",
  "parametros": {},
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": true,
  "tar": true,
  "ori": "Navio ou viagem mudou depois da reserva. Atualize a reserva, o custo e as datas."
 },
 {
  "codigo": "SALDO_SEM_CONDICAO",
  "nome": "Saldo pago sem condição",
  "descricao": "Dispara quando tentativa de pagar saldo sem cópia do BL ou sem inspeção aprovada. Padrão: imediato.",
  "tipo": "seguranca",
  "gatilho": "evento",
  "evento": "pagamento_exterior.saldo_sem_condicao",
  "parametros": {},
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": true,
  "ori": "Tentativa de pagar o saldo sem cópia do BL ou sem inspeção aprovada. O pagamento está travado."
 },
 {
  "codigo": "DADO_BANCARIO_ALTERADO",
  "nome": "Dado bancário do fornecedor alterado",
  "descricao": "Dispara quando conta do fornecedor incluída ou alterada. Padrão: imediato.",
  "tipo": "seguranca",
  "gatilho": "evento",
  "evento": "fornecedor_dado_bancario.alterado",
  "parametros": {},
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "papel:finance",
   "papel:diretor"
  ],
  "oc": true,
  "tar": true,
  "ori": "A conta do fornecedor foi incluída ou alterada. Confirme por telefone antes de pagar; é o golpe mais comum."
 },
 {
  "codigo": "PAGAMENTO_VENCENDO",
  "nome": "Pagamento ao exterior vencendo",
  "descricao": "Dispara quando vencimento de pagamento ao exterior. Padrão: 5 e 1 dia antes.",
  "tipo": "vencimento",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    5,
    1
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": true,
  "ori": "Pagamento ao exterior perto do vencimento. Programe a remessa para não gerar multa ou atraso."
 },
 {
  "codigo": "ORIGINAL_NAO_RECEBIDO",
  "nome": "BL original não recebido",
  "descricao": "Dispara quando chegada próxima sem BL original nem liberação eletrônica. Padrão: 7 dias antes da chegada.",
  "tipo": "documento_faltando",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    7
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "A carga chega perto e o BL original nem a liberação eletrônica chegaram. Cobre o fornecedor e o armador."
 },
 {
  "codigo": "NUMERARIO_NAO_APROVADO",
  "nome": "Numerário não aprovado",
  "descricao": "Dispara quando chegada próxima sem numerário aprovado. Padrão: 5 dias antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    5
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": true,
  "ori": "A carga chega perto sem numerário aprovado. Envie o pedido ao banco para liberar a retirada."
 },
 {
  "codigo": "NUMERARIO_ACIMA_DO_PREVISTO",
  "nome": "Numerário acima do previsto",
  "descricao": "Dispara quando numerário pedido maior que o estimado. Padrão: 10%.",
  "tipo": "custo",
  "gatilho": "evento",
  "evento": "numerario.acima_do_previsto",
  "parametros": {
   "limite_pct": 10
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": false,
  "ori": "Numerário pedido maior que o estimado. Revise a base de cálculo antes de aprovar."
 },
 {
  "codigo": "FREE_TIME_VENCENDO",
  "nome": "Free time do contêiner vencendo",
  "descricao": "Dispara quando fim do free time do contêiner. Padrão: 7, 3 e 1 dia antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    7,
    3,
    1
   ],
   "severidade_no_ultimo": "critica"
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "O free time do contêiner está terminando. Devolva o vazio ou negocie a extensão."
 },
 {
  "codigo": "FREE_TIME_VENCIDO",
  "nome": "Free time vencido",
  "descricao": "Dispara quando contêiner não devolvido depois do free time. Padrão: um alerta, renovado todo dia com os dias e o valor acumulado.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "repetir": "diario"
  },
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": true,
  "tar": true,
  "ori": "Contêiner não devolvido depois do free time. O custo de detenção corre a cada dia."
 },
 {
  "codigo": "CARGA_SEM_DECLARACAO",
  "nome": "Presença de carga sem declaração",
  "descricao": "Dispara quando presença de carga sem declaração registrada. Padrão: 6 dias.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    6
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Há presença de carga sem declaração de importação registrada. Registre a DUIMP para iniciar o desembaraço."
 },
 {
  "codigo": "DECLARACAO_SEM_DESEMBARACO",
  "nome": "Declaração registrada sem desembaraço",
  "descricao": "Dispara quando declaração registrada sem desembaraço. Padrão: 11 dias.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    11
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Declaração registrada sem desembaraço há muitos dias. Verifique exigências e canal."
 },
 {
  "codigo": "DESEMBARACO_SEM_RETIRADA",
  "nome": "Desembaraço sem retirada",
  "descricao": "Dispara quando desembaraço sem retirada. Padrão: 6 dias.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    6
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Carga desembaraçada e ainda não retirada. Retire ou pague a armazenagem e evite custo extra."
 },
 {
  "codigo": "RISCO_ABANDONO",
  "nome": "Risco de abandono da carga",
  "descricao": "Dispara quando carga sem declaração perto do prazo de abandono. Padrão: 60 e 75 dias.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    60,
    75
   ]
  },
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Carga sem declaração perto do prazo de abandono. Registre a declaração ou peça retificação."
 },
 {
  "codigo": "EXIGENCIA_VENCENDO",
  "nome": "Exigência fiscal vencendo",
  "descricao": "Dispara quando prazo de exigência fiscal. Padrão: 2 dias antes.",
  "tipo": "vencimento",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    2
   ]
  },
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Prazo para atender exigência fiscal vencendo. Responda com os documentos ou peça prorrogação."
 },
 {
  "codigo": "LICENCA_VENCENDO",
  "nome": "Licença ou certificação vencendo",
  "descricao": "Dispara quando validade de licença ou certificação. Padrão: 30, 15 e 7 dias antes.",
  "tipo": "vencimento",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    30,
    15,
    7
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Licença ou certificação perto do vencimento. Renove antes que bloqueie o embarque."
 },
 {
  "codigo": "HABILITACAO_VENCENDO",
  "nome": "Habilitação da empresa vencendo",
  "descricao": "Dispara quando validade de habilitação da empresa. Padrão: 60 e 30 dias antes.",
  "tipo": "vencimento",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    60,
    30
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "papel:coordinator",
   "papel:admin"
  ],
  "oc": false,
  "tar": true,
  "ori": "Habilitação da empresa perto do vencimento. Renove para não perder o Radar."
 },
 {
  "codigo": "RADAR_PERTO_DO_LIMITE",
  "nome": "Limite do Radar perto do teto",
  "descricao": "Dispara quando uso do limite na janela de seis meses. Padrão: 80%.",
  "tipo": "limite",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "limite_pct": 80
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "papel:coordinator",
   "papel:admin"
  ],
  "oc": false,
  "tar": true,
  "ori": "Uso do limite do Radar acima de 80% na janela de seis meses. Peça ampliação ou reduza a compra."
 },
 {
  "codigo": "CUSTO_ACIMA_DO_PREVISTO",
  "nome": "Custo acima do previsto",
  "descricao": "Dispara quando realizado acima do previsto por categoria. Padrão: 10%.",
  "tipo": "custo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "limite_pct": 10
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "Realizado acima do previsto na categoria. Reveja o orçamento e o preço de venda."
 },
 {
  "codigo": "DESPESA_ACIMA_DA_TABELA",
  "nome": "Despesa de parceiro acima da tabela",
  "descricao": "Dispara quando despesa de parceiro acima da tabela combinada. Padrão: qualquer valor.",
  "tipo": "custo",
  "gatilho": "evento",
  "evento": "despesa_parceiro.acima_da_tabela",
  "parametros": {},
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": false,
  "ori": "Despesa de parceiro acima da tabela combinada. Confira o contrato e conteste antes de pagar."
 },
 {
  "codigo": "DIVERGENCIA_DOCUMENTAL",
  "nome": "Divergência entre documentos",
  "descricao": "Dispara quando conferência cruzada achou diferença. Padrão: imediato.",
  "tipo": "divergencia",
  "gatilho": "evento",
  "evento": "conferencia_cruzada.divergencia",
  "parametros": {},
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": true,
  "tar": true,
  "ori": "A conferência cruzada achou diferença entre documentos. Corrija o documento antes do embarque ou da declaração."
 },
 {
  "codigo": "ANTIDUMPING_NO_ITEM",
  "nome": "Item com antidumping",
  "descricao": "Dispara quando item com medida de defesa comercial. Padrão: na criação.",
  "tipo": "conformidade",
  "gatilho": "evento",
  "evento": "processo_item.antidumping",
  "parametros": {},
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Item com medida de defesa comercial. Calcule o direito antidumping antes de fechar o preço."
 },
 {
  "codigo": "FORNECEDOR_EM_SANCAO",
  "nome": "Fornecedor ou banco em lista de sanções",
  "descricao": "Dispara quando nome do fornecedor ou do banco em lista de sanções. Padrão: imediato.",
  "tipo": "seguranca",
  "gatilho": "evento",
  "evento": "fornecedor_exterior.sancao",
  "parametros": {},
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "papel:coordinator",
   "papel:finance"
  ],
  "oc": false,
  "tar": true,
  "ori": "Fornecedor ou banco aparece em lista de sanções. Não pague até a conclusão da análise."
 },
 {
  "codigo": "FORNECEDOR_NOVO_DETECTADO",
  "nome": "Fornecedor novo detectado",
  "descricao": "Dispara quando monitoramento achou fornecedor novo de um importador. Padrão: na rodada.",
  "tipo": "inteligencia",
  "gatilho": "evento",
  "evento": "monitoramento.fornecedor_novo",
  "parametros": {},
  "sev": "informativa",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "papel:buyer"
  ],
  "oc": false,
  "tar": false,
  "ori": "Monitoramento achou fornecedor novo de um importador. Verifique vínculos e cadastre se fizer sentido."
 },
 {
  "codigo": "PARAMETRO_FISCAL_SEM_CONFERENCIA",
  "nome": "Parâmetro fiscal sem conferência",
  "descricao": "Dispara quando parâmetro sem conferência recente. Padrão: 90 dias.",
  "tipo": "vencimento",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    90
   ]
  },
  "sev": "baixa",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "papel:admin"
  ],
  "oc": false,
  "tar": false,
  "ori": "Parâmetro fiscal sem conferência recente. Confira a tabela oficial do tributo."
 },
 {
  "codigo": "FONTE_FALHANDO",
  "nome": "Fonte de dados falhando",
  "descricao": "Dispara quando fonte de dados com erro seguido. Padrão: 3 execuções.",
  "tipo": "limite",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "execucoes": 3
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "papel:admin"
  ],
  "oc": false,
  "tar": false,
  "ori": "A fonte de dados falhou em execuções seguidas. Verifique o conector e o acesso."
 },
 {
  "codigo": "FONTE_PERTO_DO_TETO",
  "nome": "Gasto da fonte paga perto do teto",
  "descricao": "Dispara quando gasto da fonte paga perto do teto mensal. Padrão: 80%.",
  "tipo": "limite",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "limite_pct": 80
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "papel:admin"
  ],
  "oc": false,
  "tar": false,
  "ori": "Gasto da fonte paga perto do teto mensal. Revise o volume de consultas."
 },
 {
  "codigo": "CARGA_PRONTA_VENCIDA",
  "nome": "Data de carga pronta vencida",
  "descricao": "Dispara quando data de carga pronta passou sem o marco de produção concluída. Padrão: 1 e 5 dias depois.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    1,
    5
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "A data de carga pronta passou sem o marco de produção concluída. Confirme com o fornecedor e registre o atraso."
 },
 {
  "codigo": "PRODUCAO_SEM_NOTICIA",
  "nome": "Produção sem notícia",
  "descricao": "Dispara quando pedido em produção sem registro de andamento. Padrão: 10 dias.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    10
   ]
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "Pedido em produção sem registro de andamento há muitos dias. Peça notícia ao fornecedor."
 },
 {
  "codigo": "COTACAO_VENCENDO",
  "nome": "Cotação vencendo",
  "descricao": "Dispara quando validade da cotação do fornecedor escolhido ou da cotação de frete escolhida. Padrão: 5 e 1 dia antes.",
  "tipo": "vencimento",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    5,
    1
   ]
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "A validade da cotação escolhida está vencendo. Renove ou confirme o preço."
 },
 {
  "codigo": "LICENCA_PENDENTE",
  "nome": "Licença pendente perto da carga pronta",
  "descricao": "Dispara quando licença que bloqueia o embarque ainda não deferida perto da data de carga pronta. Padrão: 21 e 7 dias antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    21,
    7
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Licença que bloqueia o embarque ainda não deferida perto da data de carga pronta. Cobre o despachante e o órgão."
 },
 {
  "codigo": "EMBARCOU_COM_PENDENCIA",
  "nome": "Carga embarcou com pendência",
  "descricao": "Dispara quando carga embarcou com seguro, inspeção, licença ou saldo pendente. Padrão: imediato.",
  "tipo": "conformidade",
  "gatilho": "evento",
  "evento": "processo_importacao.embarcou_com_pendencia",
  "parametros": {},
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "A carga embarcou com seguro, inspeção, licença ou saldo pendente. Regularize antes da declaração."
 },
 {
  "codigo": "CATALOGO_PENDENTE",
  "nome": "Produto ainda não ativo no Catálogo do Portal Único",
  "descricao": "Dispara quando produto ainda não ativo no Catálogo do Portal Único perto da chegada. Padrão: 15 e 7 dias antes.",
  "tipo": "conformidade",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    15,
    7
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Produto ainda não ativo no Catálogo do Portal Único perto da chegada. Ative o cadastro para agilizar o desembaraço."
 },
 {
  "codigo": "ARMAZENAGEM_MUDA_DE_PERIODO",
  "nome": "Armazenagem muda de período",
  "descricao": "Dispara quando carga no terminal perto do fim do período de armazenagem em curso. Padrão: 2 dias antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    2
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Carga no terminal perto do fim do período de armazenagem em curso. Retire ou pague a nova tabela."
 },
 {
  "codigo": "CAMBIO_ACIMA_DO_ORCADO",
  "nome": "Câmbio acima do orçado",
  "descricao": "Dispara quando taxa do dia acima da taxa orçada, com parcela em aberto. Padrão: 5%.",
  "tipo": "custo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "limite_pct": 5
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": false,
  "ori": "Taxa do dia acima da taxa orçada com parcela em aberto. Avalie antecipar o pagamento."
 },
 {
  "codigo": "ANTECIPADO_SEM_EMBARQUE",
  "nome": "Pagamento antecipado sem embarque",
  "descricao": "Dispara quando pagamento antecipado sem embarque, perto do limite de 360 dias. Padrão: 300 e 340 dias.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias": [
    300,
    340
   ]
  },
  "sev": "critica",
  "canais": [
   "sistema",
   "email",
   "whatsapp"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": true,
  "ori": "Pagamento antecipado sem embarque perto do limite de 360 dias. Cobre o embarque ou peça devolução."
 },
 {
  "codigo": "ADIANTAMENTO_NA_ENCOMENDA",
  "nome": "Adiantamento a trading na encomenda",
  "descricao": "Dispara quando pagamento à trading acima do sinal do contrato antes da nota de venda. Padrão: imediato.",
  "tipo": "conformidade",
  "gatilho": "evento",
  "evento": "numerario.adiantamento_encomenda",
  "parametros": {},
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel",
   "financeiro"
  ],
  "oc": false,
  "tar": true,
  "ori": "Pagamento à trading acima do sinal do contrato antes da nota de venda. Trave até receber a nota."
 },
 {
  "codigo": "PRAZO_DE_RECLAMACAO_VENCENDO",
  "nome": "Prazo de reclamação vencendo",
  "descricao": "Dispara quando falta ou avaria no recebimento sem reclamação aberta, perto do prazo do contrato. Padrão: 5 dias antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    5
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": true,
  "ori": "Falta ou avaria no recebimento sem reclamação aberta perto do prazo do contrato. Abra a reclamação agora."
 },
 {
  "codigo": "PRECO_ABAIXO_DA_REFERENCIA",
  "nome": "Preço abaixo da referência oficial",
  "descricao": "Dispara quando preço por quilo do item muito abaixo da estatística oficial do NCM. Padrão: 40% abaixo.",
  "tipo": "custo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "limite_pct": 40
  },
  "sev": "media",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": false,
  "tar": false,
  "ori": "Preço por quilo muito abaixo da estatística oficial do NCM. Verifique subfaturamento e risco aduaneiro."
 },
 {
  "codigo": "PRODUTO_COM_FORNECEDOR_UNICO",
  "nome": "Produto com fornecedor único",
  "descricao": "Dispara quando produto ativo com um só fornecedor homologado. Padrão: rodada mensal.",
  "tipo": "inteligencia",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {},
  "sev": "informativa",
  "canais": [
   "sistema"
  ],
  "papeis": [
   "papel:buyer"
  ],
  "oc": false,
  "tar": false,
  "ori": "Produto ativo com um só fornecedor homologado. Homologue uma segunda fonte."
 },
 {
  "codigo": "RADAR_SEM_OPERACAO",
  "nome": "Radar perto de cair por falta de operação",
  "descricao": "Dispara quando habilitação perto de cair por 12 meses sem operação. Padrão: 60 e 30 dias antes.",
  "tipo": "prazo",
  "gatilho": "agendado",
  "evento": null,
  "parametros": {
   "dias_antes": [
    60,
    30
   ]
  },
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "papel:coordinator",
   "papel:admin"
  ],
  "oc": false,
  "tar": true,
  "ori": "Habilitação perto de cair por 12 meses sem operação. Verifique a data da última operação."
 },
 {
  "codigo": "CANAL_NAO_VERDE",
  "nome": "Declaração em canal não verde",
  "descricao": "Dispara quando declaração caiu em canal amarelo, vermelho ou cinza: abre ocorrência e refaz as previsões. Padrão: imediato.",
  "tipo": "conformidade",
  "gatilho": "evento",
  "evento": "declaracao_importacao.canal",
  "parametros": {},
  "sev": "alta",
  "canais": [
   "sistema",
   "email"
  ],
  "papeis": [
   "responsavel"
  ],
  "oc": true,
  "tar": true,
  "ori": "A declaração caiu em canal amarelo, vermelho ou cinza. Abra a ocorrência e refaça as previsões."
 }
]
$dados$::jsonb) as d(codigo text, nome text, descricao text, tipo text, gatilho text, evento text, parametros jsonb, sev text, canais text[], papeis text[], oc boolean, tar boolean, ori text)
   where d.gatilho = 'evento' and nullif(btrim(coalesce(d.evento, '')), '') is not null or d.gatilho = 'agendado'
   on conflict (codigo) do nothing;

  -- E217: 77 riscos do catalogo
  insert into public.risco_catalogo (tenant_id, codigo, categoria, etapa_codigo, titulo, como_acontece_md, sinal_de_alerta_md, mitigacao_md, controle_no_sistema_md, probabilidade_padrao, impacto_padrao, aplica_modais, aplica_modalidades, aplica_quando, fonte_url, ativo)
  select v_tenant, d.codigo, d.categoria::public.categoria_risco, d.etapa, d.titulo, d.como, d.sinal, d.mit, d.ctrl, d.prob, d.imp, coalesce(d.mods, '{}'::text[]), '{}'::text[], coalesce(d.aq, '{}'::jsonb), d.url, true
    from jsonb_to_recordset($dados$
[
 {
  "codigo": "RSC-001",
  "categoria": "fornecedor",
  "etapa": "cotacao",
  "titulo": "Empresa de fachada",
  "como": "Licença falsa, cancelada ou emprestada",
  "sinal": "Não informa nome chinês nem USCC; status diferente de ativo",
  "mit": "Conferir no registro oficial antes de pagar amostra",
  "ctrl": "USCC/GSTIN/IEC, status, data e print da consulta",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {
   "primeira_compra": true
  },
  "url": null
 },
 {
  "codigo": "RSC-002",
  "categoria": "fornecedor",
  "etapa": "cotacao",
  "titulo": "Trading que se passa por fábrica",
  "como": "Intermediário esconde a fábrica e a margem",
  "sinal": "Catálogo amplo demais; recusa vídeo ao vivo",
  "mit": "Vídeo-visita ou auditoria; exigir endereço fabril",
  "ctrl": "Tipo de fornecedor, endereço da fábrica, evidência",
  "prob": 4,
  "imp": 3,
  "mods": [],
  "aq": {
   "primeira_compra": true
  },
  "url": null
 },
 {
  "codigo": "RSC-003",
  "categoria": "fornecedor",
  "etapa": "cotacao",
  "titulo": "Capacidade ou escopo incompatível",
  "como": "Aceita pedido fora da linha e subcontrata",
  "sinal": "Preço e prazo bons demais",
  "mit": "Checar escopo, capital, fundação e referências",
  "ctrl": "Escopo, capital, fundação, capacidade mensal",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {
   "primeira_compra": true
  },
  "url": null
 },
 {
  "codigo": "RSC-004",
  "categoria": "fornecedor",
  "etapa": "cotacao",
  "titulo": "Certificado falso ou vencido",
  "como": "PDF de BSCI, ISO ou laudo adulterado",
  "sinal": "Sem número verificável",
  "mit": "Validar direto no emissor",
  "ctrl": "Certificado, emissor, número, validade, validação",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {
   "primeira_compra": true
  },
  "url": null
 },
 {
  "codigo": "RSC-005",
  "categoria": "fornecedor",
  "etapa": "cotacao",
  "titulo": "Fornecedor único",
  "como": "Família inteira numa só fábrica",
  "sinal": "Sem cotação alternativa",
  "mit": "Homologar segundo fornecedor",
  "ctrl": "Fornecedores aprovados por família",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {
   "primeira_compra": true
  },
  "url": null
 },
 {
  "codigo": "RSC-006",
  "categoria": "contrato",
  "etapa": "pedido",
  "titulo": "Especificação vaga",
  "como": "Pedido por foto; fábrica escolhe o mais barato",
  "sinal": "PI sem material, gramatura, Pantone",
  "mit": "Ficha técnica e amostra de referência assinada",
  "ctrl": "Ficha técnica versionada por SKU",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-007",
  "categoria": "contrato",
  "etapa": "pedido",
  "titulo": "Contrato inexequível",
  "como": "Só PI em inglês, sem carimbo",
  "sinal": "Fornecedor recusa carimbar",
  "mit": "Contrato bilíngue carimbado, foro executável na China",
  "ctrl": "Contrato, carimbo, foro, versão",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-008",
  "categoria": "contrato",
  "etapa": "pedido",
  "titulo": "Reajuste após o sinal",
  "como": "Alega alta de matéria-prima ou câmbio",
  "sinal": "Cotação sem validade",
  "mit": "Preço e validade fixados; regra de reajuste",
  "ctrl": "Validade da cotação; preço travado",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-009",
  "categoria": "contrato",
  "etapa": "pedido",
  "titulo": "Incoterm mal escolhido",
  "como": "CIF barato esconde taxas altas no destino",
  "sinal": "Frete muito abaixo do mercado",
  "mit": "FOB com agente próprio; comparar custo posto",
  "ctrl": "Incoterm, local nomeado, custo previsto × real",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-010",
  "categoria": "contrato",
  "etapa": "pedido",
  "titulo": "MOQ e sobras",
  "como": "Lote mínimo acima da demanda",
  "sinal": "MOQ por cor ou por logo",
  "mit": "Negociar MOQ e tolerância de quantidade",
  "ctrl": "MOQ, tolerância (±%)",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-011",
  "categoria": "pagamento_cambio",
  "etapa": "sinal",
  "titulo": "Troca de conta por e-mail",
  "como": "Golpista imita o fornecedor e manda \"nova conta\" ([guia](https://harris-sliwoski.com/blog/the-bank-account-switch-scam-what-to-do-before-and-after-it-happens-to-you/))",
  "sinal": "Conta em outro país ou outro titular; urgência",
  "mit": "Conta fixada em contrato; confirmar por telefone conhecido; dupla aprovação",
  "ctrl": "Conta aprovada por fornecedor; bloqueio de alteração",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": "https://harris-sliwoski.com/blog/the-bank-account-switch-scam-what-to-do-before-and-after-it-happens-to-you/"
 },
 {
  "codigo": "RSC-012",
  "categoria": "pagamento_cambio",
  "etapa": "sinal",
  "titulo": "Conta de pessoa física ou offshore",
  "como": "Pagamento pedido a terceiro",
  "sinal": "Titular difere da razão social",
  "mit": "Pagar só à empresa contratada",
  "ctrl": "Titular da conta × razão social",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-013",
  "categoria": "pagamento_cambio",
  "etapa": "sinal",
  "titulo": "Sinal perdido",
  "como": "Fornecedor some ou atrasa após receber",
  "sinal": "Pressa; sem histórico",
  "mit": "Pedido-piloto; Trade Assurance ou L/C; saldo após inspeção",
  "ctrl": "Marcos de pagamento ligados a evidências",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {
   "primeira_compra": true
  },
  "url": null
 },
 {
  "codigo": "RSC-014",
  "categoria": "pagamento_cambio",
  "etapa": "sinal",
  "titulo": "Variação cambial",
  "como": "Dólar sobe entre pedido e saldo",
  "sinal": "Margem calculada no câmbio do dia",
  "mit": "Trava ou NDF; gatilho no preço de venda",
  "ctrl": "Câmbio orçado × fechado por parcela",
  "prob": 4,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-015",
  "categoria": "pagamento_cambio",
  "etapa": "sinal",
  "titulo": "Antecipado sem embarque",
  "como": "Pagou e a carga não saiu em 360 dias ([BCB](https://br.ccb.com/media/files/fc9c4e51fc8e1b11ee917e005056ae3d97/fd441995a8e1d11ee917e005056ae3d97/resolucao-bcb-277.pdf))",
  "sinal": "Pagamento antigo sem BL",
  "mit": "Controlar prazo; repatriar se frustrar",
  "ctrl": "Data do pagamento e data-limite",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": "https://br.ccb.com/media/files/fc9c4e51fc8e1b11ee917e005056ae3d97/fd441995a8e1d11ee917e005056ae3d97/resolucao-bcb-277.pdf"
 },
 {
  "codigo": "RSC-016",
  "categoria": "pagamento_cambio",
  "etapa": "sinal",
  "titulo": "Valores inconsistentes",
  "como": "Invoice, câmbio e DUIMP não batem",
  "sinal": "Desconto \"por fora\"",
  "mit": "Valor único em todos os documentos",
  "ctrl": "Conciliação pagamento × invoice × DUIMP",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-017",
  "categoria": "producao",
  "etapa": "producao",
  "titulo": "Atraso de produção",
  "como": "Fila, falta de material",
  "sinal": "Sem fotos nem relatório semanal",
  "mit": "Cronograma com marcos; multa por atraso",
  "ctrl": "Datas planejadas × reais",
  "prob": 4,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-018",
  "categoria": "producao",
  "etapa": "producao",
  "titulo": "Feriados",
  "como": "Ano-Novo Chinês (6/2/2027) para fábricas por semanas ([guia](https://www.newbuyingagent.com/resources/chinese-new-year-2027-february-6-the-china-production-schedule-survival-guide))",
  "sinal": "Pedido fechado em dezembro ou janeiro",
  "mit": "Antecipar pedidos",
  "ctrl": "Calendário de feriados China/Índia",
  "prob": 4,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": "https://www.newbuyingagent.com/resources/chinese-new-year-2027-february-6-the-china-production-schedule-survival-guide"
 },
 {
  "codigo": "RSC-019",
  "categoria": "producao",
  "etapa": "producao",
  "titulo": "Subcontratação oculta",
  "como": "Produção vai a oficina desconhecida",
  "sinal": "Endereço de inspeção muda",
  "mit": "Proibir em contrato; inspecionar no local declarado",
  "ctrl": "Endereço de produção confirmado",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-020",
  "categoria": "producao",
  "etapa": "producao",
  "titulo": "Troca de material",
  "como": "Inox 201 por 304, bateria menor",
  "sinal": "Peso menor; preço abaixo do custo",
  "mit": "Especificar material e testar",
  "ctrl": "Material especificado × laudo",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-021",
  "categoria": "producao",
  "etapa": "producao",
  "titulo": "Erro de personalização",
  "como": "Logo, cor ou posição errados",
  "sinal": "Sem aprovação de arte",
  "mit": "Aprovar arte e amostra pré-produção",
  "ctrl": "Arte aprovada, Pantone, foto da amostra",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-022",
  "categoria": "qualidade",
  "etapa": "inspecao",
  "titulo": "Amostra perfeita, lote ruim",
  "como": "Amostra feita à mão ou comprada de outro",
  "sinal": "Fábrica evita inspeção",
  "mit": "Amostra lacrada; inspeção de terceiro; saldo só após aprovar",
  "ctrl": "Resultado por lote; bloqueio do saldo",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-023",
  "categoria": "qualidade",
  "etapa": "inspecao",
  "titulo": "Inspeção só no fim",
  "como": "Defeito aparece com tudo pronto",
  "sinal": "Pedido novo sem inspeção intermediária",
  "mit": "Inspeção durante a produção",
  "ctrl": "Plano de inspeção por pedido",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-024",
  "categoria": "qualidade",
  "etapa": "inspecao",
  "titulo": "AQL não combinado",
  "como": "Disputa sobre o que é defeito",
  "sinal": "Contrato sem AQL",
  "mit": "Fixar nível, AQL e lista de defeitos",
  "ctrl": "AQL, nível, defeitos por SKU",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-025",
  "categoria": "qualidade",
  "etapa": "inspecao",
  "titulo": "Carga trocada após inspeção",
  "como": "Caixas aprovadas são substituídas",
  "sinal": "Embarque bem depois da inspeção",
  "mit": "Supervisão de carregamento e lacre",
  "ctrl": "Número do lacre, fotos",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-026",
  "categoria": "qualidade",
  "etapa": "inspecao",
  "titulo": "Laudo que não vale",
  "como": "Teste do fornecedor, antigo ou de outro modelo",
  "sinal": "Laudo sem modelo ou data",
  "mit": "Ensaio em laboratório aceito pelo certificador",
  "ctrl": "Laudo, laboratório, modelo, validade",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-027",
  "categoria": "embalagem_rotulagem",
  "etapa": "pedido",
  "titulo": "Rótulo sem português",
  "como": "Faltam dados exigidos pelo CDC",
  "sinal": "Arte só em inglês",
  "mit": "Aprovar arte do rótulo antes de produzir",
  "ctrl": "Checklist de rotulagem por SKU",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-028",
  "categoria": "embalagem_rotulagem",
  "etapa": "pedido",
  "titulo": "Falta origem ou importador",
  "como": "Sem país de origem e CNPJ",
  "sinal": "Arte sem esses campos",
  "mit": "Incluir na arte",
  "ctrl": "Campos origem e CNPJ",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-029",
  "categoria": "embalagem_rotulagem",
  "etapa": "pedido",
  "titulo": "Etiqueta têxtil irregular",
  "como": "Sem composição, cuidados ou CNPJ ([Inmetro](https://www.gov.br/inmetro/pt-br/acesso-a-informacao/perguntas-frequentes/avaliacao-da-conformidade/produtos-texteis/o-que-a-medida-regulatoria-para-produtos-texteis-estabelece))",
  "sinal": "Etiqueta só de marca",
  "mit": "Seguir a Portaria 118/2021; testar composição",
  "ctrl": "Composição declarada × laudo",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": "https://www.gov.br/inmetro/pt-br/acesso-a-informacao/perguntas-frequentes/avaliacao-da-conformidade/produtos-texteis/o-que-a-medida-regulatoria-para-produtos-texteis-estabelece"
 },
 {
  "codigo": "RSC-030",
  "categoria": "embalagem_rotulagem",
  "etapa": "pedido",
  "titulo": "Embalagem fraca",
  "como": "Caixa não resiste ao transporte",
  "sinal": "Sem teste de queda",
  "mit": "Especificar caixa; teste na inspeção",
  "ctrl": "Especificação de embalagem",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-031",
  "categoria": "embalagem_rotulagem",
  "etapa": "pedido",
  "titulo": "Madeira sem marca IPPC",
  "como": "Palete sem tratamento ([MAPA](https://www.normasbrasil.com.br/norma/portaria-514-2022_438318.html))",
  "sinal": "Palete comum",
  "mit": "Exigir marca IPPC ou palete sem madeira bruta",
  "ctrl": "Tipo de palete, foto da marca",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": "https://www.normasbrasil.com.br/norma/portaria-514-2022_438318.html"
 },
 {
  "codigo": "RSC-032",
  "categoria": "embalagem_rotulagem",
  "etapa": "pedido",
  "titulo": "Selo indevido",
  "como": "Selo Inmetro ou Anatel impresso sem registro",
  "sinal": "Selo na amostra do fornecedor",
  "mit": "Imprimir só após o registro",
  "ctrl": "Número de registro por SKU",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-033",
  "categoria": "embarque_frete",
  "etapa": "embarque",
  "titulo": "Lítio recusado",
  "como": "Bateria sem UN 38.3 ou não declarada ([IATA](https://www.iata.org/contentassets/05e6d8742b0047259bf3a700bc9d42b9/lithium-battery-guidance-document.pdf))",
  "sinal": "Fornecedor não tem o relatório",
  "mit": "Exigir UN 38.3 e MSDS antes de cotar",
  "ctrl": "Marcador \"contém lítio\", Wh, documentos",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {
   "tem_bateria": true
  },
  "url": "https://www.iata.org/contentassets/05e6d8742b0047259bf3a700bc9d42b9/lithium-battery-guidance-document.pdf"
 },
 {
  "codigo": "RSC-034",
  "categoria": "embarque_frete",
  "etapa": "embarque",
  "titulo": "Rolagem de carga",
  "como": "Navio lotado ou escala omitida",
  "sinal": "Alta temporada",
  "mit": "Reservar cedo; folga no prazo",
  "ctrl": "ETD/ETA previstos × reais",
  "prob": 4,
  "imp": 3,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ],
  "aq": {
   "tem_transbordo": true
  },
  "url": null
 },
 {
  "codigo": "RSC-035",
  "categoria": "embarque_frete",
  "etapa": "embarque",
  "titulo": "Frete imprevisível",
  "como": "Taxas locais fora da cotação",
  "sinal": "Cotação só do frete",
  "mit": "Cotação completa origem-destino",
  "ctrl": "Custos por embarque",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-036",
  "categoria": "embarque_frete",
  "etapa": "embarque",
  "titulo": "Demurrage e detention",
  "como": "Contêiner além do prazo livre",
  "sinal": "Prazo livre curto; documento atrasado",
  "mit": "Negociar prazo livre; conferir documentos antes",
  "ctrl": "Prazo livre e data-limite",
  "prob": 3,
  "imp": 3,
  "mods": [
   "maritimo_fcl",
   "maritimo_lcl"
  ],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-037",
  "categoria": "embarque_frete",
  "etapa": "embarque",
  "titulo": "Avaria ou extravio",
  "como": "Sem seguro ou cobertura mínima",
  "sinal": "CIF com seguro básico",
  "mit": "Seguro próprio",
  "ctrl": "Apólice, valor segurado",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-038",
  "categoria": "embarque_frete",
  "etapa": "embarque",
  "titulo": "Carga fracionada",
  "como": "Consolidação atrasa e avaria",
  "sinal": "Volume pequeno",
  "mit": "Avaliar contêiner cheio; reforçar embalagem",
  "ctrl": "Modal e tipo de carga",
  "prob": 3,
  "imp": 3,
  "mods": [
   "maritimo_lcl"
  ],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-039",
  "categoria": "embarque_frete",
  "etapa": "embarque",
  "titulo": "Peso divergente",
  "como": "Packing list errado",
  "sinal": "Frete recalculado",
  "mit": "Conferir pesos na inspeção",
  "ctrl": "Peso/CBM previstos × reais",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-040",
  "categoria": "documentos",
  "etapa": "embarque",
  "titulo": "Documentos divergentes",
  "como": "Invoice, packing list e BL não batem",
  "sinal": "Rascunhos não revisados",
  "mit": "Conferir rascunhos antes do embarque",
  "ctrl": "Checklist de consistência",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-041",
  "categoria": "documentos",
  "etapa": "embarque",
  "titulo": "Descrição genérica",
  "como": "\"Gift\", \"promotional item\"",
  "sinal": "Invoice sem material e função",
  "mit": "Descrição técnica padrão",
  "ctrl": "Descrição por SKU (NCM e atributos)",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-042",
  "categoria": "documentos",
  "etapa": "embarque",
  "titulo": "BL retido",
  "como": "Fornecedor segura o BL até o saldo",
  "sinal": "Saldo em atraso",
  "mit": "Saldo contra cópia do BL; combinar telex release",
  "ctrl": "Situação do BL",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-043",
  "categoria": "documentos",
  "etapa": "embarque",
  "titulo": "Documento faltante",
  "como": "Sem packing list: multa de R$ 500 ([RFB](https://www.gov.br/receitafederal/pt-br/assuntos/aduana-e-comercio-exterior/manuais/despacho-de-importacao/topicos-1/infracoes-e-penalidades/multas-na-importacao/quadro-resumo))",
  "sinal": "Dossiê incompleto",
  "mit": "Lista de documentos por embarque",
  "ctrl": "Dossiê digital por processo",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": "https://www.gov.br/receitafederal/pt-br/assuntos/aduana-e-comercio-exterior/manuais/despacho-de-importacao/topicos-1/infracoes-e-penalidades/multas-na-importacao/quadro-resumo"
 },
 {
  "codigo": "RSC-044",
  "categoria": "documentos",
  "etapa": "embarque",
  "titulo": "Arquivo perdido",
  "como": "Fiscalização posterior pede provas",
  "sinal": "Papéis espalhados",
  "mit": "Arquivo digital com prazo de guarda",
  "ctrl": "Repositório com retenção",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-045",
  "categoria": "licencas",
  "etapa": "planejamento",
  "titulo": "Embarque sem licença",
  "como": "Produto exigia LPCO prévio: multa de 30% ([RFB](https://www.gov.br/receitafederal/pt-br/assuntos/aduana-e-comercio-exterior/manuais/despacho-de-importacao/topicos-1/infracoes-e-penalidades/multas-na-importacao/quadro-resumo))",
  "sinal": "NCM com \"Requer LPCO\"",
  "mit": "Simular tratamento antes do pedido",
  "ctrl": "Tratamento por SKU; trava de embarque",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": "https://www.gov.br/receitafederal/pt-br/assuntos/aduana-e-comercio-exterior/manuais/despacho-de-importacao/topicos-1/infracoes-e-penalidades/multas-na-importacao/quadro-resumo"
 },
 {
  "codigo": "RSC-046",
  "categoria": "licencas",
  "etapa": "planejamento",
  "titulo": "Eletrônico sem Anatel",
  "como": "Produto com rádio, bateria ou carregador",
  "sinal": "Fornecedor mostra só CE/FCC",
  "mit": "Homologar antes de comprar",
  "ctrl": "Número de homologação por modelo",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {
   "tem_bateria": true
  },
  "url": null
 },
 {
  "codigo": "RSC-047",
  "categoria": "licencas",
  "etapa": "planejamento",
  "titulo": "Brinquedo ou artigo escolar sem Inmetro",
  "como": "Brinde infantil tratado como comum",
  "sinal": "Atrai menores de 14 anos",
  "mit": "Enquadrar cada SKU; certificar",
  "ctrl": "Enquadramento regulatório; registro",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-048",
  "categoria": "licencas",
  "etapa": "planejamento",
  "titulo": "Contato com alimento sem laudo",
  "como": "Garrafa ou copo sem ensaio de migração",
  "sinal": "Fornecedor sem laudo",
  "mit": "Laudo por material",
  "ctrl": "Laudo por material e SKU",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-049",
  "categoria": "licencas",
  "etapa": "planejamento",
  "titulo": "Regra muda",
  "como": "Novo atributo ou LPCO entra em vigor",
  "sinal": "Comunicado Siscomex",
  "mit": "Monitorar notícias; revalidar SKU",
  "ctrl": "Data da última conferência",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-050",
  "categoria": "licencas",
  "etapa": "planejamento",
  "titulo": "Certificado de terceiro",
  "como": "Registro pertence a outro importador",
  "sinal": "Certificado sem seu CNPJ",
  "mit": "Registro próprio ou autorização do titular",
  "ctrl": "Titular do certificado",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-051",
  "categoria": "despacho_aduaneiro",
  "etapa": "despacho",
  "titulo": "NCM errada",
  "como": "Classificação por analogia ou pelo menor imposto",
  "sinal": "Dúvida entre posições; kits",
  "mit": "Parecer técnico; consulta formal à Receita",
  "ctrl": "NCM, fundamento, responsável, data",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-052",
  "categoria": "despacho_aduaneiro",
  "etapa": "despacho",
  "titulo": "Canal vermelho ou cinza",
  "como": "Seleção por risco; importador novo",
  "sinal": "Primeiras operações; preço baixo",
  "mit": "Dossiê pronto; reserva de prazo e caixa",
  "ctrl": "Canal e dias por DUIMP",
  "prob": 4,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-053",
  "categoria": "despacho_aduaneiro",
  "etapa": "despacho",
  "titulo": "Subfaturamento",
  "como": "Preço declarado menor que o pago",
  "sinal": "Oferta de \"invoice menor\"",
  "mit": "Recusar; guardar prova de pagamento",
  "ctrl": "Pagamento × invoice",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-054",
  "categoria": "despacho_aduaneiro",
  "etapa": "despacho",
  "titulo": "Abandono",
  "como": "Carga sem despacho por 90 dias ([Fazcomex](https://www.fazcomex.com.br/importacao/perdimento-de-mercadoria-importada-por-abandono))",
  "sinal": "Falta de caixa ou de licença",
  "mit": "Alertas de prazo",
  "ctrl": "Dias desde a descarga",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": "https://www.fazcomex.com.br/importacao/perdimento-de-mercadoria-importada-por-abandono"
 },
 {
  "codigo": "RSC-055",
  "categoria": "despacho_aduaneiro",
  "etapa": "despacho",
  "titulo": "Ocultação do comprador",
  "como": "Terceiro paga ou é o real adquirente",
  "sinal": "Recursos de terceiros",
  "mit": "Declarar conta e ordem ou encomenda",
  "ctrl": "Modalidade; origem dos recursos",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-056",
  "categoria": "despacho_aduaneiro",
  "etapa": "despacho",
  "titulo": "Declaração inexata",
  "como": "Quantidade, modelo ou atributo errado",
  "sinal": "Digitação manual",
  "mit": "Dupla conferência antes do registro",
  "ctrl": "Checklist pré-registro",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-057",
  "categoria": "tributos_fiscal",
  "etapa": "planejamento",
  "titulo": "Custo mal calculado",
  "como": "Esquece ICMS, AFRMM, taxas",
  "sinal": "Planilha só com II",
  "mit": "Simulador de custo posto",
  "ctrl": "Motor de cálculo por NCM e UF",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-058",
  "categoria": "tributos_fiscal",
  "etapa": "planejamento",
  "titulo": "Antidumping ignorado",
  "como": "NCM com direito adicional",
  "sinal": "Caneca, caneta, alto-falante",
  "mit": "Checar lista oficial antes de cotar",
  "ctrl": "Marcador por NCM e origem",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-059",
  "categoria": "tributos_fiscal",
  "etapa": "planejamento",
  "titulo": "Transição tributária",
  "como": "CBS e IBS em 2027",
  "sinal": "Planilha de 2026",
  "mit": "Alíquotas por vigência",
  "ctrl": "Tabelas com data de vigência",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-060",
  "categoria": "tributos_fiscal",
  "etapa": "planejamento",
  "titulo": "Nota de entrada errada",
  "como": "NF-e diverge da DUIMP",
  "sinal": "Digitação manual",
  "mit": "Emitir a partir da DUIMP",
  "ctrl": "Conciliação NF × DUIMP",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-061",
  "categoria": "tributos_fiscal",
  "etapa": "planejamento",
  "titulo": "Limite de habilitação",
  "como": "Teto semestral estoura ([DHL](https://www.dhl.com/discover/pt-br/conselhos-de-logistica/radar-siscomex))",
  "sinal": "Pedido maior que o saldo",
  "mit": "Pedir revisão antes",
  "ctrl": "Saldo do limite",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": "https://www.dhl.com/discover/pt-br/conselhos-de-logistica/radar-siscomex"
 },
 {
  "codigo": "RSC-062",
  "categoria": "logistica_interna",
  "etapa": "liberacao",
  "titulo": "Armazenagem cara",
  "como": "Dias extras no terminal",
  "sinal": "Retirada sem agenda",
  "mit": "Agendar transporte antes do desembaraço",
  "ctrl": "Custo de armazenagem",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-063",
  "categoria": "logistica_interna",
  "etapa": "recebimento",
  "titulo": "Falta ou avaria",
  "como": "Recebimento sem conferência",
  "sinal": "Caixas amassadas",
  "mit": "Conferência contra packing list, com fotos",
  "ctrl": "Registro de recebimento",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-064",
  "categoria": "logistica_interna",
  "etapa": "transporte",
  "titulo": "Roubo no trajeto",
  "como": "Carga visada",
  "sinal": "Rota de risco",
  "mit": "Seguro e gerenciamento de risco",
  "ctrl": "Apólice rodoviária",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-065",
  "categoria": "logistica_interna",
  "etapa": "planejamento",
  "titulo": "Estoque parado",
  "como": "Compra maior que a venda",
  "sinal": "Item sem histórico",
  "mit": "Começar por itens de giro",
  "ctrl": "Giro por SKU",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-066",
  "categoria": "pos_venda",
  "etapa": "encerramento",
  "titulo": "Defeito em campo",
  "como": "Bateria, vazamento, pintura",
  "sinal": "Reclamações repetidas",
  "mit": "Peças extras; cláusula de garantia",
  "ctrl": "Taxa de defeito por lote",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-067",
  "categoria": "pos_venda",
  "etapa": "encerramento",
  "titulo": "Recall",
  "como": "Produto perigoso já entregue",
  "sinal": "Acidente relatado",
  "mit": "Rastrear lote até o cliente",
  "ctrl": "Lote → clientes",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-068",
  "categoria": "pos_venda",
  "etapa": "encerramento",
  "titulo": "Garantia inexequível",
  "como": "Fornecedor distante",
  "sinal": "Sem cláusula",
  "mit": "Crédito ou reposição no pedido seguinte",
  "ctrl": "Créditos por fornecedor",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-069",
  "categoria": "pos_venda",
  "etapa": "encerramento",
  "titulo": "Responsabilidade do importador",
  "como": "Responde como fabricante perante o consumidor ([CDC](https://www.planalto.gov.br/ccivil_03/leis/l8078compilado.htm), art. 12)",
  "sinal": "Item de risco",
  "mit": "Seguro de responsabilidade civil",
  "ctrl": "Apólice",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": "https://www.planalto.gov.br/ccivil_03/leis/l8078compilado.htm"
 },
 {
  "codigo": "RSC-070",
  "categoria": "propriedade_intelectual",
  "etapa": "cotacao",
  "titulo": "Cópia de marca ou design",
  "como": "Fábrica oferece \"réplica\"",
  "sinal": "Personagem ou logotipo famoso",
  "mit": "Recusar; pesquisar no INPI",
  "ctrl": "Checagem de PI por SKU",
  "prob": 3,
  "imp": 5,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-071",
  "categoria": "propriedade_intelectual",
  "etapa": "cotacao",
  "titulo": "Logo sem autorização",
  "como": "Cliente não é titular da marca",
  "sinal": "Marca de terceiro na arte",
  "mit": "Termo de autorização",
  "ctrl": "Autorização arquivada",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-072",
  "categoria": "propriedade_intelectual",
  "etapa": "cotacao",
  "titulo": "Molde usado para terceiros",
  "como": "Fábrica vende seu design",
  "sinal": "Produto igual em catálogo alheio",
  "mit": "Cláusula de propriedade de moldes",
  "ctrl": "Registro de moldes pagos",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-073",
  "categoria": "propriedade_intelectual",
  "etapa": "cotacao",
  "titulo": "Marca registrada por terceiro na China",
  "como": "Registro local alheio (NÃO VERIFICADO)",
  "sinal": "Marca própria em catálogo chinês",
  "mit": "Avaliar registro na China",
  "ctrl": "Situação da marca por país",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-074",
  "categoria": "reputacao",
  "etapa": "cotacao",
  "titulo": "Trabalho irregular",
  "como": "Fábrica sem auditoria social",
  "sinal": "Recusa auditoria",
  "mit": "BSCI ou SMETA válido",
  "ctrl": "Auditoria, nota, validade",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {
   "sem_auditoria": true
  },
  "url": null
 },
 {
  "codigo": "RSC-075",
  "categoria": "reputacao",
  "etapa": "cotacao",
  "titulo": "Suborno a inspetor",
  "como": "Fábrica paga pelo laudo",
  "sinal": "Relatório sem fotos",
  "mit": "Empresa com política de integridade; rodízio",
  "ctrl": "Inspetor por inspeção",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-076",
  "categoria": "reputacao",
  "etapa": "cotacao",
  "titulo": "Alegação ambiental sem prova",
  "como": "\"Reciclado\", \"bambu\", \"biodegradável\"",
  "sinal": "Sem certificado",
  "mit": "Exigir evidência",
  "ctrl": "Evidência por alegação",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 },
 {
  "codigo": "RSC-077",
  "categoria": "reputacao",
  "etapa": "cotacao",
  "titulo": "Brinde irregular no cliente",
  "como": "Cliente corporativo exige conformidade",
  "sinal": "Pedido de laudos",
  "mit": "Dossiê por pedido",
  "ctrl": "Dossiê exportável",
  "prob": 3,
  "imp": 3,
  "mods": [],
  "aq": {},
  "url": null
 }
]
$dados$::jsonb) as d(codigo text, categoria text, etapa text, titulo text, como text, sinal text, mit text, ctrl text, prob smallint, imp smallint, mods text[], aq jsonb, url text)
   where d.titulo is not null
   on conflict (codigo) do nothing;

  -- E217: vinculos risco -> regra e item -> risco (so quando nulo)
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'DADO_BANCARIO_ALTERADO' and r.tenant_id = v_tenant and r.codigo = 'RSC-011' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'SALDO_SEM_CONDICAO' and r.tenant_id = v_tenant and r.codigo = 'RSC-013' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'PRODUCAO_ATRASADA' and r.tenant_id = v_tenant and r.codigo = 'RSC-017' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'FERIADO_CHINA' and r.tenant_id = v_tenant and r.codigo = 'RSC-018' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'INSPECAO_REPROVADA' and r.tenant_id = v_tenant and r.codigo = 'RSC-022' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'CARGA_ROLADA' and r.tenant_id = v_tenant and r.codigo = 'RSC-034' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'FREE_TIME_VENCENDO' and r.tenant_id = v_tenant and r.codigo = 'RSC-036' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'DIVERGENCIA_DOCUMENTAL' and r.tenant_id = v_tenant and r.codigo = 'RSC-040' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'DOC_OBRIGATORIO_FALTANDO' and r.tenant_id = v_tenant and r.codigo = 'RSC-043' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'ORIGINAL_NAO_RECEBIDO' and r.tenant_id = v_tenant and r.codigo = 'RSC-042' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'RISCO_ABANDONO' and r.tenant_id = v_tenant and r.codigo = 'RSC-054' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'ANTIDUMPING_NO_ITEM' and r.tenant_id = v_tenant and r.codigo = 'RSC-058' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'CUSTO_ACIMA_DO_PREVISTO' and r.tenant_id = v_tenant and r.codigo = 'RSC-057' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'PARAMETRO_FISCAL_SEM_CONFERENCIA' and r.tenant_id = v_tenant and r.codigo = 'RSC-059' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'RADAR_PERTO_DO_LIMITE' and r.tenant_id = v_tenant and r.codigo = 'RSC-061' and r.regra_alerta_id is null;
  update public.risco_catalogo r set regra_alerta_id = g.id from public.regra_alerta g where g.tenant_id = v_tenant and g.codigo = 'DESEMBARACO_SEM_RETIRADA' and r.tenant_id = v_tenant and r.codigo = 'RSC-062' and r.regra_alerta_id is null;

  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-051' and m.tenant_id = v_tenant and m.codigo = 'planejamento_ncm_definido' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-045' and m.tenant_id = v_tenant and m.codigo = 'planejamento_conformidade_rodada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-057' and m.tenant_id = v_tenant and m.codigo = 'planejamento_simulacao_aprovada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-061' and m.tenant_id = v_tenant and m.codigo = 'planejamento_radar_suficiente' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-001' and m.tenant_id = v_tenant and m.codigo = 'cotacao_diligencia_aprovada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-002' and m.tenant_id = v_tenant and m.codigo = 'cotacao_classe_registrada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-022' and m.tenant_id = v_tenant and m.codigo = 'cotacao_amostra_aprovada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-006' and m.tenant_id = v_tenant and m.codigo = 'pedido_pedido_enviado' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-007' and m.tenant_id = v_tenant and m.codigo = 'pedido_contrato_carimbado' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-011' and m.tenant_id = v_tenant and m.codigo = 'pedido_conta_verificada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-021' and m.tenant_id = v_tenant and m.codigo = 'producao_pre_producao_aprovada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-017' and m.tenant_id = v_tenant and m.codigo = 'producao_carga_pronta_confirmada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-024' and m.tenant_id = v_tenant and m.codigo = 'inspecao_inspecao_realizada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-034' and m.tenant_id = v_tenant and m.codigo = 'embarque_reserva_confirmada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-037' and m.tenant_id = v_tenant and m.codigo = 'embarque_seguro_contratado' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-040' and m.tenant_id = v_tenant and m.codigo = 'embarque_rascunhos_conferidos' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-013' and m.tenant_id = v_tenant and m.codigo = 'transito_saldo_contra_bl' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-042' and m.tenant_id = v_tenant and m.codigo = 'transito_bl_original_liberado' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-036' and m.tenant_id = v_tenant and m.codigo = 'chegada_descarga_registrada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-036' and m.tenant_id = v_tenant and m.codigo = 'transporte_vazio_devolvido' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-054' and m.tenant_id = v_tenant and m.codigo = 'despacho_declaracao_registrada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-052' and m.tenant_id = v_tenant and m.codigo = 'despacho_canal_informado' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-062' and m.tenant_id = v_tenant and m.codigo = 'liberacao_armazenagem_paga' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-060' and m.tenant_id = v_tenant and m.codigo = 'liberacao_nota_de_entrada' and m.risco_catalogo_id is null;
  update public.kanban_etapa_item_modelo m set risco_catalogo_id = r.id from public.risco_catalogo r where r.tenant_id = v_tenant and r.codigo = 'RSC-063' and m.tenant_id = v_tenant and m.codigo = 'recebimento_avarias_registradas' and m.risco_catalogo_id is null;

  -- prova minima
  if (select count(*) from public.kanban_etapa where tenant_id = v_tenant and ativo) < 14
     or (select count(*) from public.kanban_etapa_item_modelo where tenant_id = v_tenant) < 80
     or (select count(*) from public.marco_tipo where tenant_id = v_tenant) < 30
     or (select count(*) from public.regra_alerta where tenant_id = v_tenant) < 49
     or (select count(*) from public.risco_catalogo where tenant_id = v_tenant) < 77
     or (select count(*) from public.risco_catalogo where tenant_id = v_tenant and regra_alerta_id is not null) < 16
     or (select count(*) from public.kanban_etapa_item_modelo where tenant_id = v_tenant and risco_catalogo_id is not null) < 25 then
    raise exception 'E216/E217: carga incompleta' using errcode = 'P0001', detail = 'CX000';
  end if;
  if (select count(*) from public.regra_alerta where tenant_id = v_tenant) < 49
     or (select count(*) from public.risco_catalogo where tenant_id = v_tenant) < 77
     or (select count(*) from public.risco_catalogo where tenant_id = v_tenant and regra_alerta_id is not null) < 16
     or (select count(*) from public.kanban_etapa_item_modelo where tenant_id = v_tenant and risco_catalogo_id is not null) < 25 then
    raise exception 'E217: carga incompleta' using errcode = 'P0001', detail = 'CX000';
  end if;
  raise notice 'E217: carga aplicada';
end;
$carga$;

commit;
