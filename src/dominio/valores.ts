// Gerado por scripts/gerar-dominios.mjs a partir de plano/contrato. Não editar à mão.
//
// Fonte: blocos `### dominio:` de plano/contrato/*.md e a seção 4 de
// plano/contrato/dados_00_convencoes.md. Front e funções de borda importam os
// valores daqui e nunca redigitam uma lista.

export const TIPO_ATIVIDADE = [
  'criado',
  'alterado',
  'cancelado',
  'etapa_mudou',
  'marco_registrado',
  'documento_anexado',
  'documento_conferido',
  'evento_rastreio',
  'pagamento',
  'custo',
  'alerta',
  'ocorrencia',
  'comentario',
  'mensagem_enviada',
  'sincronizacao',
  'aprovacao',
  'link_publico',
  'integracao',
] as const;

export type TipoAtividade = (typeof TIPO_ATIVIDADE)[number];

export const ORIGEM_ATIVIDADE = [
  'tela',
  'funcao_de_borda',
  'rotina',
  'gatilho',
  'fonte_externa',
  'link_publico',
  'integracao',
] as const;

export type OrigemAtividade = (typeof ORIGEM_ATIVIDADE)[number];

export const TIPO_LINK_PUBLICO = [
  'cotacao',
  'pedido',
  'processo',
  'despesa',
] as const;

export type TipoLinkPublico = (typeof TIPO_LINK_PUBLICO)[number];

export const SISTEMA_EXTERNO = [
  'supply',
  'gifts',
  'finance',
  'singu',
  'estoki',
  'loggi',
  'zapp',
  'dp',
  'logcomex',
  'rastreio',
  'portal_unico',
] as const;

export type SistemaExterno = (typeof SISTEMA_EXTERNO)[number];

export const TIPO_LOCAL_LOGISTICO = [
  'porto',
  'aeroporto',
  'terminal',
  'porto_seco',
  'clia',
  'armazem',
  'fabrica',
  'cidade',
] as const;

export type TipoLocalLogistico = (typeof TIPO_LOCAL_LOGISTICO)[number];

export const MODAL = [
  'maritimo_fcl',
  'maritimo_lcl',
  'aereo',
  'courier',
  'rodoviario',
] as const;

export type Modal = (typeof MODAL)[number];

export const ESFERA_TRIBUTO = [
  'federal',
  'estadual',
  'setorial',
] as const;

export type EsferaTributo = (typeof ESFERA_TRIBUTO)[number];

export const TIPO_ALIQUOTA = [
  'ad_valorem',
  'especifica',
  'mista',
] as const;

export type TipoAliquota = (typeof TIPO_ALIQUOTA)[number];

export const TIPO_EXIGENCIA = [
  'li',
  'lpco',
  'homologacao',
  'certificacao',
  'registro',
  'rotulagem',
  'laudo',
  'cadastro',
] as const;

export type TipoExigencia = (typeof TIPO_EXIGENCIA)[number];

export const MOMENTO_EXIGENCIA = [
  'antes_do_pedido',
  'antes_do_embarque',
  'antes_do_registro',
  'no_despacho',
  'apos_desembaraco',
] as const;

export type MomentoExigencia = (typeof MOMENTO_EXIGENCIA)[number];

export const TIPO_MEDIDA_DEFESA = [
  'antidumping',
  'compensatoria',
  'salvaguarda',
  'elevacao_temporaria_ii',
] as const;

export type TipoMedidaDefesa = (typeof TIPO_MEDIDA_DEFESA)[number];

export const TIPO_BENEFICIO_FISCAL = [
  'diferimento',
  'credito_presumido',
  'reducao_base',
  'diferimento_com_credito',
  'isencao',
  'financiamento',
  'quitacao_com_precatorio',
] as const;

export type TipoBeneficioFiscal = (typeof TIPO_BENEFICIO_FISCAL)[number];

export const PUBLICO_BENEFICIO = [
  'trading_no_estado',
  'filial_propria_no_estado',
  'filial_ou_trading_no_estado',
  'qualquer_importador',
  'industria',
] as const;

export type PublicoBeneficio = (typeof PUBLICO_BENEFICIO)[number];

export const GRUPO_CUSTO = [
  'mercadoria',
  'origem',
  'frete_internacional',
  'seguro',
  'porto_destino',
  'aduana',
  'tributos',
  'servicos',
  'transporte_interno',
  'financeiro',
  'qualidade',
  'extras',
] as const;

export type GrupoCusto = (typeof GRUPO_CUSTO)[number];

export const BASE_RATEIO = [
  'valor',
  'peso',
  'volume',
  'quantidade',
  'manual',
] as const;

export type BaseRateio = (typeof BASE_RATEIO)[number];

export const EMISSOR_DOCUMENTO = [
  'fornecedor',
  'agente_carga',
  'armador',
  'despachante',
  'trading',
  'banco',
  'seguradora',
  'inspetora',
  'orgao_publico',
  'empresa',
  'transportadora',
] as const;

export type EmissorDocumento = (typeof EMISSOR_DOCUMENTO)[number];

export const MODALIDADE_IMPORTACAO = [
  'direta',
  'conta_e_ordem',
  'encomenda',
] as const;

export type ModalidadeImportacao = (typeof MODALIDADE_IMPORTACAO)[number];

export const REGIME_EMPRESA = [
  'simples_nacional',
  'lucro_presumido',
  'lucro_real',
] as const;

export type RegimeEmpresa = (typeof REGIME_EMPRESA)[number];

export const RADAR_MODALIDADE = [
  'nao_habilitada',
  'expressa',
  'limitada',
  'ilimitada',
] as const;

export type RadarModalidade = (typeof RADAR_MODALIDADE)[number];

export const TIPO_HABILITACAO = [
  'radar',
  'anatel_cadastro',
  'inmetro_registro',
  'ibama_ctf',
  'anvisa_afe',
  'vinculo_adquirente',
  'procuracao_despachante',
  'certificado_digital',
] as const;

export type TipoHabilitacao = (typeof TIPO_HABILITACAO)[number];

export const TIPO_PARCEIRO = [
  'despachante',
  'agente_carga',
  'trading',
  'transportadora',
  'armador',
  'cia_aerea',
  'courier',
  'seguradora',
  'banco',
  'corretora_cambio',
  'inspetora',
  'laboratorio',
  'certificadora',
  'armazem',
  'terminal',
  'consultoria',
  'contador',
] as const;

export type TipoParceiro = (typeof TIPO_PARCEIRO)[number];

export const STATUS_CONFORMIDADE = [
  'nao_avaliado',
  'nao_exige',
  'a_iniciar',
  'em_andamento',
  'concluido',
  'vencido',
  'dispensado',
] as const;

export type StatusConformidade = (typeof STATUS_CONFORMIDADE)[number];

export const STATUS_PRODUTO = [
  'ideia',
  'em_estudo',
  'em_cotacao',
  'aprovado',
  'em_importacao',
  'ativo',
  'descontinuado',
] as const;

export type StatusProduto = (typeof STATUS_PRODUTO)[number];

export const SITUACAO_CATALOGO_PU = [
  'nao_iniciado',
  'rascunho',
  'em_revisao',
  'aprovado_interno',
  'transmitido',
  'ativado',
  'retificar',
] as const;

export type SituacaoCatalogoPu = (typeof SITUACAO_CATALOGO_PU)[number];

export const TIPO_FONTE = [
  'api',
  'arquivo',
  'manual',
  'dados_abertos',
  'conector_mcp',
  'raspagem_terceiro',
] as const;

export type TipoFonte = (typeof TIPO_FONTE)[number];

export const CATEGORIA_FONTE = [
  'embarques',
  'cadastro_empresa',
  'cambio',
  'tributos',
  'estatistica',
  'conformidade',
  'rastreio',
  'marketplace',
  'frete',
  'calendario',
  'ia',
  'logistica',
] as const;

export type CategoriaFonte = (typeof CATEGORIA_FONTE)[number];

export const STATUS_EXECUCAO = [
  'agendada',
  'em_andamento',
  'concluida',
  'concluida_com_avisos',
  'falhou',
  'cancelada',
] as const;

export type StatusExecucao = (typeof STATUS_EXECUCAO)[number];

export const PAPEL_IMPORTADOR = [
  'fornecedor_atual',
  'concorrente',
  'fornecedor_e_concorrente',
  'cliente',
  'outro',
] as const;

export type PapelImportador = (typeof PAPEL_IMPORTADOR)[number];

export const TIPO_BL = [
  'master',
  'house',
  'direto',
  'desconhecido',
] as const;

export type TipoBl = (typeof TIPO_BL)[number];

export const ORIGEM_VALOR = [
  'declarado',
  'estimado_pela_fonte',
  'calculado',
  'ausente',
] as const;

export type OrigemValor = (typeof ORIGEM_VALOR)[number];

export const STATUS_RESOLUCAO = [
  'pendente',
  'confirmado',
  'rejeitado',
  'criado_novo',
  'ignorado',
] as const;

export type StatusResolucao = (typeof STATUS_RESOLUCAO)[number];

export const CLASSE_FORNECEDOR = [
  'fabrica_confirmada',
  'fabrica_provavel',
  'indefinido',
  'trading_provavel',
  'trading_confirmada',
  'agente_de_carga',
] as const;

export type ClasseFornecedor = (typeof CLASSE_FORNECEDOR)[number];

export const TIPO_EVIDENCIA_CLASSE = [
  'registro_empresarial',
  'anatel_fabricante',
  'fabricante_declarado_no_embarque',
  'auditoria_presencial_marketplace',
  'selo_marketplace',
  'nome_razao_social',
  'variedade_de_ncm',
  'endereco',
  'porte',
  'site_proprio',
  'visita',
  'video_fabrica',
  'documento_fornecedor',
  'declaracao_do_fornecedor',
] as const;

export type TipoEvidenciaClasse = (typeof TIPO_EVIDENCIA_CLASSE)[number];

export const TIPO_MONITORAMENTO = [
  'importador',
  'fornecedor',
  'ncm',
  'palavra_chave',
  'par_importador_fornecedor',
] as const;

export type TipoMonitoramento = (typeof TIPO_MONITORAMENTO)[number];

export const TIPO_ACHADO = [
  'fornecedor_novo',
  'fornecedor_sumiu',
  'volume_subiu',
  'volume_caiu',
  'ncm_novo',
  'preco_caiu',
  'preco_subiu',
  'porto_novo',
  'primeira_homologacao',
] as const;

export type TipoAchado = (typeof TIPO_ACHADO)[number];

export const STATUS_IMPORTACAO_ARQUIVO = [
  'enviado',
  'mapeando',
  'validado',
  'processando',
  'concluido',
  'concluido_com_erros',
  'falhou',
  'desfeito',
] as const;

export type StatusImportacaoArquivo = (typeof STATUS_IMPORTACAO_ARQUIVO)[number];

export const TIPO_DECLARADO_FORNECEDOR = [
  'fabrica',
  'trading',
  'fabrica_com_trading',
  'agente',
  'nao_informado',
] as const;

export type TipoDeclaradoFornecedor = (typeof TIPO_DECLARADO_FORNECEDOR)[number];

export const STATUS_FORNECEDOR = [
  'prospecto',
  'em_avaliacao',
  'aprovado',
  'homologado',
  'em_observacao',
  'bloqueado',
  'inativo',
] as const;

export type StatusFornecedor = (typeof STATUS_FORNECEDOR)[number];

export const ORIGEM_FORNECEDOR = [
  'inteligencia_embarques',
  'anatel',
  'marketplace',
  'feira',
  'indicacao',
  'busca_web',
  'contato_recebido',
] as const;

export type OrigemFornecedor = (typeof ORIGEM_FORNECEDOR)[number];

export const PLATAFORMA_FORNECEDOR = [
  'alibaba',
  'made_in_china',
  'global_sources',
  'dhgate',
  'hktdc',
  'sourcing_hktdc',
  'c1688',
  'chinagoods',
  'indiamart',
  'tradeindia',
  'site_proprio',
  'linkedin',
  'outro',
] as const;

export type PlataformaFornecedor = (typeof PLATAFORMA_FORNECEDOR)[number];

export const CANAL_CONTATO = [
  'email',
  'whatsapp',
  'wechat',
  'alibaba_chat',
  'telefone',
  'video_chamada',
  'presencial',
  'plataforma',
] as const;

export type CanalContato = (typeof CANAL_CONTATO)[number];

export const RESPOSTA_CHECKLIST = [
  'ok',
  'alerta',
  'reprovado',
  'nao_se_aplica',
  'pendente',
] as const;

export type RespostaChecklist = (typeof RESPOSTA_CHECKLIST)[number];

export const STATUS_RFQ = [
  'rascunho',
  'enviado',
  'em_resposta',
  'em_comparacao',
  'concluido',
  'cancelado',
] as const;

export type StatusRfq = (typeof STATUS_RFQ)[number];

export const STATUS_CONVITE = [
  'pendente',
  'enviado',
  'visualizado',
  'respondido',
  'recusou',
  'sem_resposta',
] as const;

export type StatusConvite = (typeof STATUS_CONVITE)[number];

export const STATUS_COTACAO = [
  'recebida',
  'em_analise',
  'finalista',
  'aprovada',
  'rejeitada',
  'expirada',
] as const;

export type StatusCotacao = (typeof STATUS_COTACAO)[number];

export const TIPO_AMOSTRA = [
  'inicial',
  'contraprova',
  'pre_producao',
  'amostra_de_ouro',
  'producao',
  'personalizada',
] as const;

export type TipoAmostra = (typeof TIPO_AMOSTRA)[number];

export const STATUS_AMOSTRA = [
  'solicitada',
  'paga',
  'em_producao',
  'enviada',
  'em_transito',
  'retida_alfandega',
  'recebida',
  'avaliada',
  'cancelada',
] as const;

export type StatusAmostra = (typeof STATUS_AMOSTRA)[number];

export const RESULTADO_AVALIACAO = [
  'aprovada',
  'aprovada_com_ressalva',
  'reprovada',
  'pendente',
] as const;

export type ResultadoAvaliacao = (typeof RESULTADO_AVALIACAO)[number];

export const TIPO_INSPECAO = [
  'auditoria_fabrica',
  'inicial_de_producao',
  'durante_producao',
  'pre_embarque',
  'supervisao_carregamento',
  'teste_laboratorio',
] as const;

export type TipoInspecao = (typeof TIPO_INSPECAO)[number];

export const STATUS_INSPECAO = [
  'a_agendar',
  'agendada',
  'realizada',
  'relatorio_recebido',
  'aprovada',
  'aprovada_condicional',
  'reprovada',
  'cancelada',
] as const;

export type StatusInspecao = (typeof STATUS_INSPECAO)[number];

export const TIPO_CONTRATO_FORNECEDOR = [
  'pedido_contrato',
  'confidencialidade_nnn',
  'molde_ferramental',
  'exclusividade',
  'qualidade',
  'geral',
] as const;

export type TipoContratoFornecedor = (typeof TIPO_CONTRATO_FORNECEDOR)[number];

export const FINALIDADE_MENSAGEM = [
  'primeiro_contato',
  'pedido_cotacao',
  'cobranca_resposta',
  'pedido_amostra',
  'negociacao',
  'confirmacao_pedido',
  'confirmacao_dados_bancarios',
  'acompanhamento_producao',
  'reclamacao_qualidade',
  'cobranca_prazo',
  'agendamento_inspecao',
  'pedido_documentos',
] as const;

export type FinalidadeMensagem = (typeof FINALIDADE_MENSAGEM)[number];

export const MACROFASE = [
  'planejar',
  'comprar',
  'produzir',
  'embarcar',
  'transitar',
  'nacionalizar',
  'entregar',
  'encerrar',
] as const;

export type Macrofase = (typeof MACROFASE)[number];

export const STATUS_PROCESSO = [
  'rascunho',
  'ativo',
  'pausado',
  'concluido',
  'cancelado',
] as const;

export type StatusProcesso = (typeof STATUS_PROCESSO)[number];

export const SAUDE_PROCESSO = [
  'verde',
  'amarelo',
  'vermelho',
  'cinza',
] as const;

export type SaudeProcesso = (typeof SAUDE_PROCESSO)[number];

export const PRIORIDADE = [
  'baixa',
  'normal',
  'alta',
  'urgente',
] as const;

export type Prioridade = (typeof PRIORIDADE)[number];

export const TIPO_ITEM_CHECKLIST = [
  'manual',
  'documento',
  'pagamento',
  'campo_preenchido',
  'aprovacao',
  'automatico',
  'verificacao',
] as const;

export type TipoItemChecklist = (typeof TIPO_ITEM_CHECKLIST)[number];

export const STATUS_CHECKLIST = [
  'pendente',
  'feito',
  'dispensado',
  'bloqueado',
  'nao_se_aplica',
] as const;

export type StatusChecklist = (typeof STATUS_CHECKLIST)[number];

export const CONDICAO_ITEM_CHECKLIST = [
  'primeira_compra',
  'recompra',
  'primeira_compra_ou_personalizado',
  'tem_sinal',
  'tem_sinal_com_cambio',
  'saldo_contra_bl',
  'saldo_antes_do_embarque',
  'exige_inspecao',
  'inspecao_reprovada',
  'exige_licenca_antes_do_embarque',
  'tem_bateria',
] as const;

export type CondicaoItemChecklist = (typeof CONDICAO_ITEM_CHECKLIST)[number];

export const PAPEL_NO_PROCESSO = [
  'responsavel',
  'comprador',
  'financeiro',
  'fiscal',
  'observador',
  'despachante',
  'agente_carga',
  'trading',
  'fornecedor',
  'transportadora',
] as const;

export type PapelNoProcesso = (typeof PAPEL_NO_PROCESSO)[number];

export const STATUS_PEDIDO = [
  'rascunho',
  'enviado',
  'confirmado',
  'sinal_pago',
  'em_producao',
  'pronto',
  'parcialmente_embarcado',
  'embarcado',
  'concluido',
  'cancelado',
] as const;

export type StatusPedido = (typeof STATUS_PEDIDO)[number];

export const GATILHO_PAGAMENTO = [
  'na_confirmacao',
  'antes_da_producao',
  'antes_do_embarque',
  'contra_copia_do_bl',
  'dias_apos_bl',
  'na_chegada',
  'apos_inspecao',
] as const;

export type GatilhoPagamento = (typeof GATILHO_PAGAMENTO)[number];

export const MARCO_PRODUCAO = [
  'materia_prima_comprada',
  'producao_iniciada',
  'amostra_pre_producao_aprovada',
  'metade_produzida',
  'producao_concluida',
  'embalagem_concluida',
  'pronto_para_inspecao',
  'pronto_para_embarque',
] as const;

export type MarcoProducao = (typeof MARCO_PRODUCAO)[number];

export const TIPO_OCORRENCIA = [
  'atraso_producao',
  'reprovacao_qualidade',
  'divergencia_documental',
  'rolagem_de_embarque',
  'atraso_de_navio',
  'omissao_de_porto',
  'transbordo_demorado',
  'avaria',
  'falta',
  'extravio',
  'exigencia_fiscal',
  'canal_amarelo',
  'canal_vermelho',
  'canal_cinza',
  'licenca_pendente',
  'demurrage',
  'detention',
  'armazenagem_extra',
  'custo_extra',
  'variacao_cambial',
  'fornecedor_sem_resposta',
  'alteracao_dados_bancarios',
  'bloqueio_do_armador',
  'greve',
  'outro',
] as const;

export type TipoOcorrencia = (typeof TIPO_OCORRENCIA)[number];

export const SEVERIDADE = [
  'informativa',
  'baixa',
  'media',
  'alta',
  'critica',
] as const;

export type Severidade = (typeof SEVERIDADE)[number];

export const STATUS_OCORRENCIA = [
  'aberta',
  'em_tratamento',
  'aguardando_terceiro',
  'resolvida',
  'encerrada_sem_solucao',
] as const;

export type StatusOcorrencia = (typeof STATUS_OCORRENCIA)[number];

export const STATUS_RISCO = [
  'identificado',
  'em_mitigacao',
  'mitigado',
  'materializado',
  'aceito',
  'nao_se_aplica',
] as const;

export type StatusRisco = (typeof STATUS_RISCO)[number];

export const ORIGEM_MARCO = [
  'manual',
  'rastreio',
  'sistema',
  'parceiro',
  'estimativa',
] as const;

export type OrigemMarco = (typeof ORIGEM_MARCO)[number];

export const TIPO_CONHECIMENTO = [
  'bl_original',
  'telex_release',
  'sea_waybill',
  'awb',
  'courier',
] as const;

export type TipoConhecimento = (typeof TIPO_CONHECIMENTO)[number];

export const STATUS_EMBARQUE = [
  'a_reservar',
  'reservado',
  'carga_entregue_origem',
  'embarcado',
  'em_transito',
  'em_transbordo',
  'chegou',
  'descarregado',
  'presenca_de_carga',
  'liberado_armador',
  'retirado',
  'entregue',
  'cancelado',
] as const;

export type StatusEmbarque = (typeof STATUS_EMBARQUE)[number];

export const EVENTO_RASTREIO = [
  'reserva_confirmada',
  'vazio_retirado',
  'entrada_no_terminal_origem',
  'embarcado',
  'partida',
  'chegada_transbordo',
  'descarga_transbordo',
  'embarque_transbordo',
  'partida_transbordo',
  'chegada_destino',
  'atracado',
  'descarregado',
  'presenca_de_carga',
  'bloqueio',
  'desbloqueio',
  'liberado_pelo_armador',
  'saida_do_terminal',
  'entregue',
  'vazio_devolvido',
  'eta_alterada',
  'navio_alterado',
  'rolagem',
  'outro',
] as const;

export type EventoRastreio = (typeof EVENTO_RASTREIO)[number];

export const STATUS_CONTEINER = [
  'previsto',
  'vazio_retirado',
  'no_terminal_origem',
  'a_bordo',
  'em_transbordo',
  'descarregado',
  'bloqueado',
  'liberado',
  'fora_do_terminal',
  'entregue',
  'vazio_devolvido',
] as const;

export type StatusConteiner = (typeof STATUS_CONTEINER)[number];

export const TIPO_FRETE_PAGAMENTO = [
  'prepaid',
  'collect',
] as const;

export type TipoFretePagamento = (typeof TIPO_FRETE_PAGAMENTO)[number];

export const COBERTURA_SEGURO = [
  'icc_a',
  'icc_b',
  'icc_c',
  'all_risks',
  'outra',
] as const;

export type CoberturaSeguro = (typeof COBERTURA_SEGURO)[number];

export const STATUS_TRANSPORTE = [
  'a_contratar',
  'contratado',
  'coleta_agendada',
  'em_coleta',
  'em_transito',
  'entregue',
  'com_ocorrencia',
  'cancelado',
] as const;

export type StatusTransporte = (typeof STATUS_TRANSPORTE)[number];

export const STATUS_RECEBIMENTO = [
  'aguardando',
  'em_conferencia',
  'conferido',
  'conferido_com_divergencia',
] as const;

export type StatusRecebimento = (typeof STATUS_RECEBIMENTO)[number];

export const TIPO_COBRANCA_SOBREESTADIA = [
  'demurrage',
  'detention',
  'armazenagem',
] as const;

export type TipoCobrancaSobreestadia = (typeof TIPO_COBRANCA_SOBREESTADIA)[number];

export const TIPO_LICENCA = [
  'li',
  'lpco',
  'anuencia_previa',
  'homologacao',
  'registro',
] as const;

export type TipoLicenca = (typeof TIPO_LICENCA)[number];

export const STATUS_LICENCA = [
  'nao_requerida',
  'a_solicitar',
  'solicitada',
  'em_analise',
  'em_exigencia',
  'deferida',
  'indeferida',
  'vencida',
  'cancelada',
] as const;

export type StatusLicenca = (typeof STATUS_LICENCA)[number];

export const TIPO_DECLARACAO = [
  'di',
  'duimp',
  'dsi',
  'remessa_expressa',
] as const;

export type TipoDeclaracao = (typeof TIPO_DECLARACAO)[number];

export const CANAL_PARAMETRIZACAO = [
  'verde',
  'amarelo',
  'vermelho',
  'cinza',
] as const;

export type CanalParametrizacao = (typeof CANAL_PARAMETRIZACAO)[number];

export const STATUS_DECLARACAO = [
  'em_elaboracao',
  'aguardando_numerario',
  'pronta_para_registro',
  'registrada',
  'em_conferencia',
  'em_exigencia',
  'desembaracada',
  'entregue',
  'retificada',
  'cancelada',
] as const;

export type StatusDeclaracao = (typeof STATUS_DECLARACAO)[number];

export const STATUS_EXIGENCIA = [
  'aberta',
  'em_atendimento',
  'atendida',
  'prorrogada',
  'convertida_em_multa',
] as const;

export type StatusExigencia = (typeof STATUS_EXIGENCIA)[number];

export const TIPO_NOTA_FISCAL = [
  'entrada_importacao',
  'complementar',
  'filhote',
  'trading_remessa',
  'trading_venda',
  'trading_servico',
  'cte',
  'nota_servico',
] as const;

export type TipoNotaFiscal = (typeof TIPO_NOTA_FISCAL)[number];

export const STATUS_NUMERARIO = [
  'solicitado',
  'em_analise',
  'aprovado',
  'pago',
  'prestado_contas',
  'encerrado',
  'recusado',
] as const;

export type StatusNumerario = (typeof STATUS_NUMERARIO)[number];

export const STATUS_DESPESA = [
  'lancada',
  'em_aprovacao',
  'aprovada',
  'glosada',
  'paga',
] as const;

export type StatusDespesa = (typeof STATUS_DESPESA)[number];

export const TIPO_PAGAMENTO_EXTERIOR = [
  'sinal',
  'saldo',
  'parcela',
  'amostra',
  'molde',
  'inspecao',
  'frete',
  'seguro',
  'outro',
] as const;

export type TipoPagamentoExterior = (typeof TIPO_PAGAMENTO_EXTERIOR)[number];

export const STATUS_PAGAMENTO = [
  'previsto',
  'a_liberar',
  'aguardando_segunda_aprovacao',
  'liberado',
  'cambio_fechado',
  'enviado',
  'confirmado_pelo_fornecedor',
  'cancelado',
] as const;

export type StatusPagamento = (typeof STATUS_PAGAMENTO)[number];

export const MODALIDADE_PAGAMENTO_CAMBIO = [
  'antecipado',
  'a_vista',
  'a_prazo',
  'carta_de_credito',
  'cobranca',
] as const;

export type ModalidadePagamentoCambio = (typeof MODALIDADE_PAGAMENTO_CAMBIO)[number];

export const TIPO_CONTRATO_CAMBIO = [
  'pronto',
  'futuro',
  'trava',
  'ndf',
] as const;

export type TipoContratoCambio = (typeof TIPO_CONTRATO_CAMBIO)[number];

export const STATUS_CONTRATO_CAMBIO = [
  'cotado',
  'contratado',
  'liquidado',
  'cancelado',
] as const;

export type StatusContratoCambio = (typeof STATUS_CONTRATO_CAMBIO)[number];

export const TIPO_LANCAMENTO = [
  'previsto',
  'realizado',
] as const;

export type TipoLancamento = (typeof TIPO_LANCAMENTO)[number];

export const ORIGEM_LANCAMENTO = [
  'manual',
  'simulacao',
  'cotacao_frete',
  'declaracao',
  'prestacao_contas',
  'despesa_parceiro',
  'contrato_cambio',
  'sobreestadia',
  'importacao',
] as const;

export type OrigemLancamento = (typeof ORIGEM_LANCAMENTO)[number];

export const STATUS_SIMULACAO = [
  'rascunho',
  'calculada',
  'aprovada',
  'virou_processo',
  'descartada',
] as const;

export type StatusSimulacao = (typeof STATUS_SIMULACAO)[number];

export const TIPO_CENARIO = [
  'porto_e_estado',
  'modalidade',
  'modal',
  'incoterm',
  'fornecedor',
  'quantidade',
  'cambio',
  'regime_tributario',
] as const;

export type TipoCenario = (typeof TIPO_CENARIO)[number];

export const CATEGORIA_RISCO = [
  'fornecedor',
  'contrato',
  'pagamento_cambio',
  'producao',
  'qualidade',
  'embalagem_rotulagem',
  'embarque_frete',
  'documentos',
  'licencas',
  'despacho_aduaneiro',
  'tributos_fiscal',
  'logistica_interna',
  'pos_venda',
  'propriedade_intelectual',
  'reputacao',
  'planejamento',
] as const;

export type CategoriaRisco = (typeof CATEGORIA_RISCO)[number];

export const CATEGORIA_ARTIGO = [
  'manual_da_etapa',
  'guia',
  'tributos',
  'logistica',
  'fornecedores',
  'conformidade',
  'cambio',
  'negociacao',
  'modelo_de_documento',
  'perguntas_frequentes',
] as const;

export type CategoriaArtigo = (typeof CATEGORIA_ARTIGO)[number];

export const CATEGORIA_TERMO = [
  'documento',
  'logistica',
  'aduana',
  'tributos',
  'cambio',
  'qualidade',
  'negociacao',
  'sistema',
  'orgao',
] as const;

export type CategoriaTermo = (typeof CATEGORIA_TERMO)[number];

export const TIPO_REGRA_ALERTA = [
  'prazo',
  'permanencia_em_etapa',
  'documento_faltando',
  'divergencia',
  'mudanca_de_data',
  'limite',
  'vencimento',
  'evento_rastreio',
  'custo',
  'conformidade',
  'inteligencia',
  'seguranca',
] as const;

export type TipoRegraAlerta = (typeof TIPO_REGRA_ALERTA)[number];

export const STATUS_ALERTA = [
  'aberto',
  'reconhecido',
  'em_tratamento',
  'resolvido',
  'ignorado',
  'expirado',
] as const;

export type StatusAlerta = (typeof STATUS_ALERTA)[number];

export const DOMINIOS = {
  tipo_atividade: TIPO_ATIVIDADE,
  origem_atividade: ORIGEM_ATIVIDADE,
  tipo_link_publico: TIPO_LINK_PUBLICO,
  sistema_externo: SISTEMA_EXTERNO,
  tipo_local_logistico: TIPO_LOCAL_LOGISTICO,
  modal: MODAL,
  esfera_tributo: ESFERA_TRIBUTO,
  tipo_aliquota: TIPO_ALIQUOTA,
  tipo_exigencia: TIPO_EXIGENCIA,
  momento_exigencia: MOMENTO_EXIGENCIA,
  tipo_medida_defesa: TIPO_MEDIDA_DEFESA,
  tipo_beneficio_fiscal: TIPO_BENEFICIO_FISCAL,
  publico_beneficio: PUBLICO_BENEFICIO,
  grupo_custo: GRUPO_CUSTO,
  base_rateio: BASE_RATEIO,
  emissor_documento: EMISSOR_DOCUMENTO,
  modalidade_importacao: MODALIDADE_IMPORTACAO,
  regime_empresa: REGIME_EMPRESA,
  radar_modalidade: RADAR_MODALIDADE,
  tipo_habilitacao: TIPO_HABILITACAO,
  tipo_parceiro: TIPO_PARCEIRO,
  status_conformidade: STATUS_CONFORMIDADE,
  status_produto: STATUS_PRODUTO,
  situacao_catalogo_pu: SITUACAO_CATALOGO_PU,
  tipo_fonte: TIPO_FONTE,
  categoria_fonte: CATEGORIA_FONTE,
  status_execucao: STATUS_EXECUCAO,
  papel_importador: PAPEL_IMPORTADOR,
  tipo_bl: TIPO_BL,
  origem_valor: ORIGEM_VALOR,
  status_resolucao: STATUS_RESOLUCAO,
  classe_fornecedor: CLASSE_FORNECEDOR,
  tipo_evidencia_classe: TIPO_EVIDENCIA_CLASSE,
  tipo_monitoramento: TIPO_MONITORAMENTO,
  tipo_achado: TIPO_ACHADO,
  status_importacao_arquivo: STATUS_IMPORTACAO_ARQUIVO,
  tipo_declarado_fornecedor: TIPO_DECLARADO_FORNECEDOR,
  status_fornecedor: STATUS_FORNECEDOR,
  origem_fornecedor: ORIGEM_FORNECEDOR,
  plataforma_fornecedor: PLATAFORMA_FORNECEDOR,
  canal_contato: CANAL_CONTATO,
  resposta_checklist: RESPOSTA_CHECKLIST,
  status_rfq: STATUS_RFQ,
  status_convite: STATUS_CONVITE,
  status_cotacao: STATUS_COTACAO,
  tipo_amostra: TIPO_AMOSTRA,
  status_amostra: STATUS_AMOSTRA,
  resultado_avaliacao: RESULTADO_AVALIACAO,
  tipo_inspecao: TIPO_INSPECAO,
  status_inspecao: STATUS_INSPECAO,
  tipo_contrato_fornecedor: TIPO_CONTRATO_FORNECEDOR,
  finalidade_mensagem: FINALIDADE_MENSAGEM,
  macrofase: MACROFASE,
  status_processo: STATUS_PROCESSO,
  saude_processo: SAUDE_PROCESSO,
  prioridade: PRIORIDADE,
  tipo_item_checklist: TIPO_ITEM_CHECKLIST,
  status_checklist: STATUS_CHECKLIST,
  condicao_item_checklist: CONDICAO_ITEM_CHECKLIST,
  papel_no_processo: PAPEL_NO_PROCESSO,
  status_pedido: STATUS_PEDIDO,
  gatilho_pagamento: GATILHO_PAGAMENTO,
  marco_producao: MARCO_PRODUCAO,
  tipo_ocorrencia: TIPO_OCORRENCIA,
  severidade: SEVERIDADE,
  status_ocorrencia: STATUS_OCORRENCIA,
  status_risco: STATUS_RISCO,
  origem_marco: ORIGEM_MARCO,
  tipo_conhecimento: TIPO_CONHECIMENTO,
  status_embarque: STATUS_EMBARQUE,
  evento_rastreio: EVENTO_RASTREIO,
  status_conteiner: STATUS_CONTEINER,
  tipo_frete_pagamento: TIPO_FRETE_PAGAMENTO,
  cobertura_seguro: COBERTURA_SEGURO,
  status_transporte: STATUS_TRANSPORTE,
  status_recebimento: STATUS_RECEBIMENTO,
  tipo_cobranca_sobreestadia: TIPO_COBRANCA_SOBREESTADIA,
  tipo_licenca: TIPO_LICENCA,
  status_licenca: STATUS_LICENCA,
  tipo_declaracao: TIPO_DECLARACAO,
  canal_parametrizacao: CANAL_PARAMETRIZACAO,
  status_declaracao: STATUS_DECLARACAO,
  status_exigencia: STATUS_EXIGENCIA,
  tipo_nota_fiscal: TIPO_NOTA_FISCAL,
  status_numerario: STATUS_NUMERARIO,
  status_despesa: STATUS_DESPESA,
  tipo_pagamento_exterior: TIPO_PAGAMENTO_EXTERIOR,
  status_pagamento: STATUS_PAGAMENTO,
  modalidade_pagamento_cambio: MODALIDADE_PAGAMENTO_CAMBIO,
  tipo_contrato_cambio: TIPO_CONTRATO_CAMBIO,
  status_contrato_cambio: STATUS_CONTRATO_CAMBIO,
  tipo_lancamento: TIPO_LANCAMENTO,
  origem_lancamento: ORIGEM_LANCAMENTO,
  status_simulacao: STATUS_SIMULACAO,
  tipo_cenario: TIPO_CENARIO,
  categoria_risco: CATEGORIA_RISCO,
  categoria_artigo: CATEGORIA_ARTIGO,
  categoria_termo: CATEGORIA_TERMO,
  tipo_regra_alerta: TIPO_REGRA_ALERTA,
  status_alerta: STATUS_ALERTA,
} as const;

export type NomeDominio = keyof typeof DOMINIOS;

/** O valor pertence ao domínio? */
export function ehValorDe(dominio: NomeDominio, valor: string): boolean {
  return (DOMINIOS[dominio] as readonly string[]).includes(valor);
}
