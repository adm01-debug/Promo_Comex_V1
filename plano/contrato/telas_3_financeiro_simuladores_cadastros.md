# Mapa de telas 3 — Financeiro, simuladores, conhecimento, cadastros, relatórios e configurações

Regras gerais de tela em `telas_1_acesso_inicio_processos.md`.

## Financeiro

### tela: /financeiro/pagamentos
Nome: Pagamentos ao exterior · Módulo: financeiro · Papéis: financeiro, coordenador, diretor, administrador, comprador (comprador só lê)
Objetivo: agenda de tudo o que há para pagar lá fora e o que trava cada pagamento.
Dados: `vw_pagamento_agenda`, `liberar_pagamento`.
Componentes: `AgendaPagamentos` (por semana), `TabelaPagamentos`, `SeloTrava` (conta não verificada, condição não cumprida, inspeção reprovada, sem aprovação), `DialogoLiberarPagamento` (confere beneficiário, banco, SWIFT e valor contra a proforma).
Ações: liberar; pedir cotação de câmbio; vincular contrato; anexar comprovante; registrar confirmação do fornecedor.
Regras: liberar exige dupla conferência dos dados bancários quando é o primeiro pagamento ao fornecedor ou quando a conta mudou.

### tela: /financeiro/cambio
Nome: Câmbio · Módulo: financeiro · Papéis: financeiro, diretor, administrador, comprador, coordenador (os dois últimos só leem)
Dados: `contrato_cambio`, `contrato_cambio_vinculo`, `cotacao_cambio_instituicao`, `cotacao_moeda`, `vw_exposicao_cambial_atual`.
Componentes: `GraficoPTAX` (dólar, yuan, rúpia e euro), `TabelaContratosCambio` (taxa, PTAX do dia, diferença percentual, custo efetivo), `ComparadorCotacoesCambio`, `CartaoExposicao` (em aberto, protegido, efeito de cada dez centavos de variação), `SaldoAVincular`.
Ações: registrar cotação; registrar contrato; vincular a pagamentos; anexar contrato e comprovante.

### tela: /financeiro/numerarios
Nome: Numerários e prestação de contas · Módulo: financeiro · Papéis: financeiro, coordenador, diretor, administrador, comprador (comprador só lê)
Dados: `numerario`, `prestacao_contas`, `despesa_parceiro`.
Componentes: `TabelaNumerarios` (solicitado contra estimado pelo sistema), `ConferenciaPrestacao` (cada despesa com comprovante e a comparação com a tabela do parceiro), `SaldoPrestacao`.
Ações: aprovar numerário; pagar; conferir prestação; contestar item; registrar devolução ou complemento.

### tela: /financeiro/despesas
Nome: Despesas de parceiros · Módulo: financeiro · Papéis: financeiro, coordenador, diretor, administrador, comprador (comprador só lê e lança)
Dados: `despesa_parceiro`.
Componentes: `FilaDespesasParaAprovar`, `SeloAcimaDaTabela`.
Ações: aprovar, glosar com motivo, aprovar em lote.

### tela: /financeiro/custos
Nome: Custos por processo · Módulo: financeiro · Papéis: financeiro, coordenador, diretor, administrador, comprador (comprador só lê)
Dados: `vw_custo_previsto_realizado`, `fechamento_processo`.
Componentes: `TabelaCustosProcessos` (previsto, realizado, variação, fator de nacionalização, custos extras), `GraficoVariacaoPorCategoria`.

### tela: /financeiro/fluxo-de-caixa
Nome: Fluxo de caixa das importações · Módulo: financeiro · Papéis: financeiro, diretor, administrador
Objetivo: quanto sai por semana nos próximos 120 dias: sinal, saldo, frete, tributos, despesas.
Dados: `vw_fluxo_caixa_previsto`.
Componentes: `GraficoDesembolsoSemanal`, `TabelaDesembolsos`, `SeletorDeTaxaDeCambio` (simular com outra taxa).

### tela: /financeiro/radar
Nome: Limite do Radar · Módulo: financeiro · Papéis: financeiro, coordenador, diretor, administrador
Objetivo: mostrar o limite da habilitação, o que já foi usado na janela de seis meses e o que está comprometido.
Dados: `vw_radar_uso`, `radar_movimento`, `radar_saldo`.
Componentes: `MedidorRadar`, `LinhaDoTempoJanelaMovel`, `TabelaMovimentos`, `SimuladorNovoPedido` (cabe ou não cabe, e em que data passa a caber).
Regras: explica as modalidades de habilitação e quando pedir revisão de limite; em conta e ordem a operação conta para o adquirente.

## Simuladores e ferramentas

### tela: /simulador
Nome: Simulações de custo · Módulo: simulador · Papéis: comprador, coordenador, financeiro, diretor, administrador
Dados: `simulacao_custo`.
Componentes: `TabelaSimulacoes`, `BotaoNovaSimulacao`, `BotaoCompararSelecionadas`.

### tela: /simulador/nova
Nome: Nova simulação · Módulo: simulador · Papéis: comprador, coordenador, financeiro, diretor, administrador
Objetivo: calcular quanto custa trazer um produto, por unidade, antes de comprar.
Dados: função de borda `calcular-custo`; `ncm_aliquota`, `parametro_fiscal`, `icms_uf`, `beneficio_fiscal_uf`, `cotacao_moeda`, `rota_logistica`, `tarifa_local`.
Componentes: `FormularioSimulacao` em blocos: itens (produto, NCM, quantidade, preço, peso, volume) → condições (incoterm, moeda, taxa) → rota e modal (origem, destino, contêiner; calcula a ocupação) → modalidade, estado de desembaraço, estado de destino e benefício fiscal → despesas (preenchidas por padrão e editáveis) → data de referência (define o regime tributário).
Regras: ao informar o NCM, mostra alíquotas, licenças e antidumping; despesas vêm pré-preenchidas das tabelas de parceiros e de terminais; avisa quando a data cai em regime tributário diferente do atual; permite copiar de uma cotação de fornecedor. A data de referência nasce preenchida com a data prevista do registro da declaração (hoje mais produção, trânsito e despacho), não com a data de hoje: compra feita em dezembro de 2026 é tributada pela regra de quando a carga chega. Cada valor tem a sua moeda (mercadoria em dólar, yuan ou euro; frete em dólar; despesas em reais) e a tela traz a cotação do dia de cada uma. Preço CIF ou CFR: a tela pede o frete real mesmo assim, marca que ele já está no preço e explica que o AFRMM incide sobre ele. Recusa quantidade zero e, em NCM com direito por quilo, exige o peso líquido, com mensagem dizendo o que falta. Item sem peso bruto: o frete é rateado por valor, e a tela avisa.

### tela: /simulador/:id
Nome: Resultado da simulação · Módulo: simulador
Componentes: `ResumoCusto` (custo total, custo por unidade, fator de nacionalização, prazo total), `CascataDeCusto` (do preço na origem ao custo no estoque), `TabelaTributos`, `TabelaPorItem` (com economia contra o preço nacional e margem pelo preço de venda), `MemoriaDeCalculo` (linha a linha, com a base legal de cada parâmetro), `CalendarioDesembolso`, `ListaAvisos` (licença, antidumping, Radar, benefício com risco).
Ações: duplicar com outro cenário; aprovar; abrir cotação; abrir processo; exportar em PDF.

### tela: /simulador/comparar/:id
Nome: Comparador de cenários · Módulo: simulador · Papéis: comprador, coordenador, financeiro, diretor, administrador
Objetivo: responder por qual porto, por qual estado e em qual modalidade a mesma compra sai melhor.
Dados: `simulacao_comparacao`, `simulacao_custo`, função de borda `comparar-cenarios`.
Componentes: `GeradorDeCenarios` (escolhe o que variar: porto e estado, modalidade, modal, incoterm, quantidade, câmbio, data), `TabelaCenariosLadoALado` (custo, prazo, caixa, tributo recuperável, riscos), `GraficoComparativo`, `TextoRecomendacao` (explica a escolha e os riscos de decidir só pelo benefício fiscal), `RegistrarDecisao`.
Regras: sempre inclui o cenário de referência (desembaraço no estado da sede, importação direta); destaca quando a diferença é menor que a margem de erro das premissas.

### tela: /ferramentas/cubagem
Nome: Calculadora de contêiner · Módulo: ferramentas · Papéis: todos
Objetivo: quantas caixas cabem em cada tipo de contêiner, por volume e por peso, e quanto sobra.
Dados: `tipo_conteiner`.
Componentes: `FormularioCaixas`, `ResultadoPorConteiner` (ocupação em volume e em peso, limite que estoura primeiro), `ComparativoLCLxFCL`.

### tela: /ferramentas/prazos
Nome: Planejador de prazos · Módulo: ferramentas · Papéis: todos
Objetivo: a partir da data em que a mercadoria precisa estar no estoque, dizer até quando fazer o pedido; ou, a partir do pedido, quando chega.
Dados: `rota_logistica`, `feriado`, `vw_lead_time_etapa`.
Componentes: `LinhaDoTempoReversa`, `AvisoFeriados` (Ano Novo Chinês, Golden Week), `FolgaDeSeguranca`.
Regras: os dias de parada de fábrica (`feriado` com tipo `parada_fabrica`) não contam como dias de produção; a linha do tempo mostra a parada como um trecho próprio. Quando a data limite do pedido já passou, a tela diz a data mais cedo em que a mercadoria chega e oferece o modal aéreo como comparação. "Usar no processo" grava `data_necessidade` e `data_limite_pedido` no processo.

### tela: /ferramentas/ncm
Nome: Verificador de NCM · Módulo: ferramentas · Papéis: todos
Objetivo: para um NCM, tudo o que importa: alíquotas por tributo e vigência, exigências de órgãos, antidumping por país, preço médio de mercado.
Dados: `ncm`, `ncm_aliquota`, `ncm_exigencia`, `medida_defesa_comercial`, `preco_referencia_ncm`, função de borda `ia-sugerir-ncm`.
Componentes: `BuscaNCM` (por código ou descrição), `FichaNCM`, `SugestaoDeNCM` (por descrição do produto, com aviso de que é sugestão).

### tela: /ferramentas/aql
Nome: Tabela de amostragem · Módulo: ferramentas · Papéis: todos
Dados: `tamanho_amostra_aql`.
Componentes: `CalculadoraAQL`, `ExplicacaoAQL`.

### tela: /ferramentas/incoterms
Nome: Comparador de incoterms · Módulo: ferramentas · Papéis: todos
Dados: `incoterm`.
Componentes: `MatrizResponsabilidades` (quem paga e quem responde em cada trecho), `RecomendacaoIncoterm`.

### tela: /planejamento
Nome: Plano de importação · Módulo: planejamento · Papéis: comprador, coordenador, diretor, financeiro, administrador
Objetivo: calendário de compras do ano contra a verba, o limite do Radar e os feriados da China.
Dados: `plano_importacao`, `vw_radar_uso`, `feriado`.
Componentes: `CalendarioAnualCompras`, `BarraVerbaERadarPorMes`, `ListaItensPlanejados` (data de necessidade e data limite do pedido).
Ações: planejar item; transformar em cotação; avisos de pedido que precisa sair nesta semana.

## Conhecimento

### tela: /conhecimento
Nome: Manual da importação · Módulo: conhecimento · Papéis: todos (edição: coordenador, administrador)
Dados: `conhecimento_artigo`.
Componentes: `IndicePorCategoria`, `TrilhaPrimeiraImportacao` (passo a passo com o que já foi feito), `BuscaConhecimento`.

### tela: /conhecimento/:slug
Nome: Artigo · Módulo: conhecimento
Componentes: `LeitorMarkdown`, `FontesDoArtigo`, `TermosRelacionados`, `EditorArtigo` (para quem pode editar).

### tela: /conhecimento/glossario
Nome: Glossário · Módulo: conhecimento · Papéis: todos
Dados: `glossario_termo`.
Componentes: `ListaAlfabetica`, `BuscaTermo`, `CartaoTermo` (sigla, inglês, definição, exemplo).
Regras: termos do glossário viram dica ao passar o mouse em qualquer tela do sistema.

### tela: /conhecimento/riscos
Nome: Biblioteca de riscos · Módulo: conhecimento · Papéis: todos (edição: coordenador, administrador)
Dados: `risco_catalogo`.
Componentes: `TabelaRiscos` por categoria e etapa, `FichaRisco` (como acontece, sinal, mitigação, controle no sistema).

### tela: /conhecimento/assistente
Nome: Assistente · Módulo: conhecimento · Papéis: todos
Objetivo: perguntar em linguagem comum e receber resposta com as fontes do próprio sistema (manual, glossário, riscos, dados do processo).
Dados: função de borda `ia-assistente`, `assistente_consulta`.
Componentes: `ConversaAssistente`, `FontesDaResposta`, `AvaliarResposta`.
Regras: a resposta cita de onde tirou cada afirmação; sem fonte, diz que não sabe; nunca substitui despachante ou contador em decisão fiscal e diz isso quando a pergunta é desse tipo.

### tela: /conhecimento/decisoes
Nome: Decisões registradas · Módulo: conhecimento · Papéis: todos (edição: coordenador, diretor, administrador)
Dados: `decisao_registro`.

### tela: /conhecimento/licoes
Nome: Lições aprendidas · Módulo: conhecimento · Papéis: todos
Dados: `licao_aprendida`.
Ações: transformar lição em item de lista de verificação da etapa.

## Cadastros

### tela: /cadastros/produtos
Nome: Produtos · Módulo: cadastros · Papéis: todos (edição: comprador, coordenador, administrador)
Dados: `produto`, sincronização com o Gestão de Produtos.
Componentes: `TabelaProdutos`, `DialogoImportarDoCatalogo` (traz do Gestão de Produtos).

### tela: /cadastros/produtos/:id
Nome: Ficha do produto · Módulo: cadastros
Componentes: abas `Dados`, `Especificacao`, `Embalagem` (cubagem), `NCM e tributos` (com parecer de classificação), `Conformidade` (exigências e situação), `Catalogo do Portal Unico` (atributos por NCM), `Precos` (nacional, cotações, importações), `Fornecedores`, `Arquivos`.
Ações: verificar conformidade; simular custo; abrir cotação.

### tela: /cadastros/ncm
Nome: NCM · Módulo: cadastros · Papéis: todos (edição: administrador)
Dados: `ncm`, `ncm_aliquota`, `ncm_exigencia`, `medida_defesa_comercial`.
Componentes: `ArvoreNCM` (capítulo, posição, subposição), `FichaNCM`, `EditorAliquota` com vigência.

### tela: /cadastros/parceiros
Nome: Parceiros · Módulo: cadastros · Papéis: todos (edição: coordenador, administrador)
Dados: `parceiro`, `parceiro_contato`, `parceiro_tabela_preco` [só comprador, coordenador, financeiro, diretor, administrador], `parceiro_avaliacao`.
Componentes: `TabelaParceiros` por tipo, `FichaParceiro` (contatos, tabela de preço, processos, avaliações).

### tela: /cadastros/empresas
Nome: Empresas e habilitações · Módulo: cadastros · Papéis: administrador, diretor
Dados: `empresa`, `empresa_habilitacao`.
Componentes: `ListaEmpresas`, `FichaEmpresa`, `TabelaHabilitacoes` com validade.

### tela: /cadastros/tradings
Nome: Contratos com tradings · Módulo: cadastros · Papéis: coordenador, diretor, financeiro, administrador, comprador (comprador só lê)
Dados: `trading_contrato`.
Componentes: `TabelaContratosTrading`, `ComparativoTradings` (taxa, estado, benefício, repasse).

### tela: /cadastros/locais
Nome: Portos, terminais e rotas · Módulo: cadastros · Papéis: todos (edição: coordenador, administrador)
Dados: `local_logistico`, `rota_logistica`, `tarifa_local`, `escala_navio`.
Componentes: `MapaLocais`, `FichaLocal` (terminais, tarifas, rotas, programação de navios), `TabelaRotas`.

### tela: /cadastros/tabelas
Nome: Tabelas de apoio · Módulo: cadastros · Papéis: administrador
Dados: `pais`, `uf`, `moeda`, `incoterm`, `unidade_medida`, `tipo_conteiner`, `feriado`.
Componentes: `SeletorDeTabela`, `EditorTabelaGenerico`.

### tela: /cadastros/fiscal
Nome: Parâmetros fiscais · Módulo: cadastros · Papéis: administrador, financeiro
Dados: `tributo`, `parametro_fiscal`, `regime_tributario`, `icms_uf`, `beneficio_fiscal_uf`, `orgao_anuente`.
Componentes: `LinhaDoTempoRegimes`, `TabelaParametros` com vigência, fonte e data da última conferência, `TabelaICMSporUF`, `TabelaBeneficios`.
Regras: parâmetro sem conferência há mais de 90 dias aparece em amarelo; alterar parâmetro exige a base legal e não apaga a linha anterior.

## Relatórios

### tela: /relatorios
Nome: Relatórios · Módulo: relatórios · Papéis: todos, conforme o relatório
Dados: `vw_lead_time_etapa`, `vw_fornecedor_placar`, `vw_custo_previsto_realizado` [só comprador, coordenador, financeiro, diretor, administrador], `vw_economia_importacao` [só comprador, coordenador, financeiro, diretor, administrador], `painel_indicadores`.
Componentes: `CatalogoRelatorios`.
Relatórios: tempo por etapa; pontualidade e atraso médio do fornecedor; tempo de confirmação do pedido; reprovação em inspeção; dias de trânsito e desvio de ETA; permanência no porto; tempo de desembaraço; uso e estouro de free time; custo de sobreestadia; custo por unidade; previsto contra realizado por categoria; diferença do câmbio contra a PTAX; economia contra a compra nacional; desempenho de parceiros; documentação em dia; exceções por tipo e tempo de resolução; consumo das fontes pagas.

### tela: /relatorios/:codigo
Nome: Relatório · Módulo: relatórios
Componentes: `FiltrosRelatorio`, `GraficoRelatorio`, `TabelaRelatorio`, `ExportarRelatorio` (planilha e PDF), `AgendarEnvio`.

## Configurações

### tela: /config/kanban
Nome: Etapas do Kanban · Módulo: configurações · Papéis: administrador, coordenador
Dados: `kanban_etapa`, `kanban_etapa_item_modelo`, `marco_tipo`.
Componentes: `OrdenadorDeEtapas`, `EditorEtapa` (nome, cor, prazo, limite, orientação), `EditorChecklistModelo`.
Regras: as 14 etapas do manual (`sistema` verdadeiro) mudam de nome, cor, prazo e orientação, mas não são apagadas, desativadas nem reordenadas, porque marcos, alertas e funções dependem delas; etapa criada pela empresa entra entre duas etapas do manual e só pode ser desativada sem processo dentro. O editor do item da lista pede o código, a condição (`condicao_item_checklist`), o modal e a modalidade.

### tela: /config/alertas
Nome: Regras de alerta · Módulo: configurações · Papéis: administrador, coordenador
Dados: `regra_alerta`.
Componentes: `TabelaRegras`, `EditorRegra` (parâmetros, severidade, canais, destinatários), `TestarRegra` (mostra o que dispararia hoje).

### tela: /config/documentos
Nome: Tipos de documento · Módulo: configurações · Papéis: administrador, coordenador
Dados: `documento_tipo`.

### tela: /config/custos
Nome: Categorias de custo · Módulo: configurações · Papéis: administrador, financeiro
Dados: `custo_categoria`.

### tela: /config/verificacoes
Nome: Modelos de lista de verificação · Módulo: configurações · Papéis: administrador, coordenador
Dados: `verificacao_modelo`, `verificacao_modelo_item`.

### tela: /config/usuarios
Nome: Usuários e papéis · Módulo: configurações · Papéis: administrador
Dados: tabelas de perfil e papel do ecossistema; função de borda `admin-usuarios`.
Ações: convidar, definir papel, desativar.

### tela: /config/integracoes
Nome: Integrações · Módulo: configurações · Papéis: administrador
Objetivo: saúde das ligações com os outros sistemas da empresa e com serviços externos.
Dados: tabelas do barramento de eventos, `vinculo_externo`, `webhook_events`, `integracao_chamada_log`, função de borda `saude`.
Componentes: `PainelSaudeIntegracoes`, `FilaDeEventos` (pendentes, com erro, reenviar), `TabelaWebhooksRecebidos`, `ListaVariaveisDeAmbiente` (nome e se está configurada, nunca o valor).

### tela: /config/auditoria
Nome: Trilha de auditoria · Módulo: configurações · Papéis: administrador, diretor
Dados: trilha de auditoria.
Componentes: `TabelaAuditoria` (quem, quando, o quê, antes e depois), `FiltrosAuditoria`.

### tela: /config/sistema
Nome: Parâmetros do sistema · Módulo: configurações · Papéis: administrador
Dados: `configuracao_sistema`.
Componentes: `FormularioParametros` (numeração, moeda padrão, estado da sede, tolerâncias da conferência cruzada, remetente de e-mail, teto de gasto com IA, alçada de pagamento, margem de segurança do Radar).
Regras: a alçada nasce em 0 (segunda aprovação em todo pagamento). A tela diz quem está habilitado a aprovar e avisa, em destaque, quando não há duas pessoas, uma delas diretor, porque nesse caso nenhum pagamento sai. Mudar o valor pede motivo e fica na auditoria.

### tela: /perfil
Nome: Minha conta · Módulo: configurações · Papéis: todos
Componentes: `DadosPessoais`, `PreferenciasNotificacao` (por tipo e canal, resumo diário), `PreferenciasDeTela` (tema, densidade, visão inicial).
