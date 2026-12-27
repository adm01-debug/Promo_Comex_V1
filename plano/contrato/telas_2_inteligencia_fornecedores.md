# Mapa de telas 2 — Inteligência de mercado, fornecedores e compra

Regras gerais de tela em `telas_1_acesso_inicio_processos.md`.

## Inteligência

### tela: /inteligencia
Nome: Visão geral da inteligência · Módulo: inteligência · Papéis: todos
Objetivo: resumo dos importadores acompanhados, achados recentes e saúde das fontes.
Dados: `vw_importador_resumo`, `monitoramento_achado`, `vw_fonte_saude`, `cobertura_fonte`.
Componentes: `CartoesImportadores` (fornecedores conhecidos, embarques em 12 meses, último dado), `ListaAchadosRecentes`, `FaixaSaudeFontes`, `AvisoDeCobertura` (o que os dados não cobrem: carga aérea, data de corte, nomes que podem ser de trading).

### tela: /inteligencia/importadores
Nome: Importadores nacionais · Módulo: inteligência · Papéis: todos (edição: comprador, coordenador, administrador)
Dados: `vw_importador_resumo`, `importador_nacional`.
Componentes: `TabelaImportadores`, `DialogoNovoImportador` (busca o CNPJ e preenche razão social, endereço e filiais).
Ações: cadastrar por CNPJ; marcar como monitorado; definir papel (fornecedor atual, concorrente).

### tela: /inteligencia/importadores/:id
Nome: Perfil do importador · Módulo: inteligência
Objetivo: responder de quem esse importador compra lá fora, quanto, o quê e desde quando.
Dados: `importador_nacional`, `importador_cnpj`, `importador_alias`, `vw_importador_fornecedores`, `embarque_registro`, `homologacao_anatel`, `cobertura_fonte`.
Componentes: `CabecalhoImportador`, `ListaCNPJs` (situação, Radar, vínculo), `TabelaFornecedoresDoImportador` (participação em embarques e em valor, classe fábrica ou trading, primeiro e último embarque, contagem por fonte lado a lado), `GraficoSerieMensal`, `TabelaNCMs`, `TabelaPortos`, `ListaHomologacoesAnatel`, `ListaApelidos`, `PainelCoberturaPorFonte`, `BotaoAtualizarNasFontes`.
Ações: atualizar agora (mostra o custo estimado antes); adicionar apelido; ligar outro CNPJ ao grupo com a evidência; promover exportador a candidato de contato; exportar.
Regras: quando as fontes divergem na contagem de fornecedores, mostra os números de cada fonte e não soma; avisa quando o exportador mais frequente tem classe trading.

### tela: /inteligencia/exportadores
Nome: Exportadores mapeados · Módulo: inteligência · Papéis: todos
Objetivo: todos os exportadores estrangeiros vistos nos dados, com a quem vendem e a classe.
Dados: `vw_fornecedor_resumo` filtrada por origem de inteligência, `relacao_comercial`.
Componentes: `TabelaExportadores` (país, cidade, classe, pontuação, importadores atendidos, embarques, NCMs), `FiltroClasse`.
Ações: abrir perfil do fornecedor; marcar para diligência; mesclar duplicados.

### tela: /inteligencia/embarques
Nome: Explorador de embarques · Módulo: inteligência · Papéis: todos
Objetivo: busca livre nos registros de embarque, com colunas escolhidas pelo usuário.
Dados: `embarque_registro` com paginação no servidor.
Componentes: `BuscaEmbarques` (texto em todos os campos), `PainelFiltros` (período, importador, exportador, NCM, porto, país, fonte, com ou sem valor, tipo de BL), `SeletorDeColunas`, `TabelaEmbarques`, `SeloTipoBL` (master ou house), `SeloOrigemValor` (declarado ou estimado), `ExportarVisiveis`.
Regras: período obrigatório; avisa quando o consignatário é agente de carga; registro de dado espelho leva selo.

### tela: /inteligencia/rede
Nome: Rede de fornecimento · Módulo: inteligência · Papéis: todos
Objetivo: grafo em três colunas: importadores, exportadores e fabricantes, com a espessura da linha proporcional aos embarques.
Dados: `relacao_comercial`, `fornecedor_classe_evidencia`.
Componentes: `GrafoTresColunas`, `ControleTopN` (5, 10, 20), `FiltrosRede` (produto, país, período).
Ações: clicar em um nó destaca as ligações; abrir perfil.

### tela: /inteligencia/matriz
Nome: Matriz importador × exportador · Módulo: inteligência · Papéis: todos
Objetivo: achar exportadores que atendem mais de um importador nacional.
Dados: `vw_matriz_importador_fornecedor`.
Componentes: `MatrizCalor`, `FiltroMinimoCompartilhado`.

### tela: /inteligencia/comparar-periodos
Nome: Comparar períodos · Módulo: inteligência · Papéis: todos
Objetivo: para um importador, ver fornecedores que entraram, saíram, cresceram ou caíram entre dois períodos.
Dados: `comparar_periodos_importador(importador_id, p1, p2)`.
Componentes: `SeletorDoisPeriodos`, `TabelaVariacao`, `SeloNovoOuSumiu`.

### tela: /inteligencia/precos
Nome: Preços de referência por NCM · Módulo: inteligência · Papéis: todos
Objetivo: preço médio por quilo e por unidade de cada NCM, por país e mês, da estatística oficial e dos embarques.
Dados: `vw_preco_ncm_comparado`, `preco_referencia_ncm`.
Componentes: `BuscaNCM`, `GraficoPrecoNoTempo`, `TabelaPorPais`, `FaixaEPontosFora`.
Regras: explica que valor declarado pode estar abaixo do real e que a estatística oficial é agregada.

### tela: /inteligencia/anatel
Nome: Homologações da Anatel · Módulo: inteligência · Papéis: todos
Objetivo: ver, por CNPJ solicitante, qual fabricante estrangeiro aparece em cada homologação.
Dados: `homologacao_anatel`.
Componentes: `TabelaHomologacoes`, `BuscaPorCNPJouFabricante`, `BotaoVincularFornecedor`.

### tela: /inteligencia/monitoramentos
Nome: Monitoramentos · Módulo: inteligência · Papéis: comprador, coordenador, administrador
Dados: `monitoramento`, `monitoramento_achado`.
Componentes: `ListaMonitoramentos`, `FormularioMonitoramento`, `FeedDeAchados`.
Ações: criar por importador, fornecedor, NCM ou palavra; escolher fontes e frequência; marcar achado como visto e registrar a ação tomada.

### tela: /inteligencia/deduplicacao
Nome: Fila de nomes · Módulo: inteligência · Papéis: comprador, coordenador, administrador
Objetivo: ligar cada nome bruto ao cadastro certo.
Dados: `resolucao_entidade_fila`, `resolver_entidade`, `desfazer_resolucao`.
Componentes: `FilaDeNomes` (nome bruto, sugestão, semelhança, registros afetados), `PainelComparacao` (bruto contra canônico), `AcoesResolucao`.
Ações: confirmar sugestão; escolher outro cadastro; criar cadastro novo; ignorar; desfazer.
Regras: ordena por registros afetados; confirmar refaz a consolidação só dos registros atingidos.

### tela: /inteligencia/importar
Nome: Importar arquivo de embarques · Módulo: inteligência · Papéis: comprador, coordenador, administrador
Objetivo: trazer para o sistema um arquivo exportado de uma fonte assinada.
Dados: `importacao_arquivo`, `layout_importacao`, função de borda `importar-arquivo-embarques`.
Componentes: `AssistenteImportacao` em passos: enviar arquivo → escolher fonte e layout → mapear colunas → pré-visualizar 20 linhas → validar → importar → resultado.
Regras: recusa arquivo já importado (mesmo hash); mostra linhas com erro e deixa baixar só elas; permite desfazer uma importação inteira.

### tela: /inteligencia/fontes
Nome: Fontes de dados · Módulo: inteligência · Papéis: coordenador, administrador
Objetivo: ver e operar todas as fontes: situação, última execução, cobertura, gasto e orçamento.
Dados: `fonte_dados`, `fonte_execucao`, `fonte_consumo`, `vw_fonte_saude`.
Componentes: `TabelaFontes`, `GavetaFonte` (configuração, execuções, erros, consumo no mês contra o teto), `BotaoExecutarAgora`, `GraficoConsumo`.
Regras: nunca mostra segredo, só o nome da variável e se ela está configurada; fonte paga para sozinha ao bater o teto mensal. Câmbio, NCM, atributos, Anatel, feriados, defesa comercial e índice de frete têm "Executar agora" só para administrador.

## Fornecedores e compra

### tela: /fornecedores
Nome: Fornecedores no exterior · Módulo: fornecedores · Papéis: todos (edição: comprador, coordenador, administrador)
Dados: `vw_fornecedor_resumo`.
Componentes: `TabelaFornecedores`, `FiltrosFornecedor` (país, cidade, classe, situação, categoria, auditado, origem), `AlternarCartoesOuTabela`.
Ações: novo fornecedor; importar de lista; comparar selecionados; exportar.

### tela: /fornecedores/:id
Nome: Perfil do fornecedor · Módulo: fornecedores
Objetivo: tudo sobre um fornecedor: quem é, se é fábrica, o que oferece, como se saiu.
Dados: `fornecedor_exterior` e tabelas ligadas; `vw_fornecedor_placar`; `vw_fornecedor_credito`; `recalcular_classe_fornecedor`; `propor_dado_bancario`; `verificar_dado_bancario`; `fornecedor_dado_bancario_ler`.
Componentes: `CabecalhoFornecedor` (classe com pontuação, situação, nota), abas: `Dados` (registro, endereço, porte, certificações), `Contatos`, `FabricaOuTrading` (evidências com peso, quem aponta para quê, adicionar evidência), `Plataformas` (perfis em marketplaces), `Diligencia` (listas de verificação aplicadas), `Clientes` (importadores nacionais que atende, vindo da inteligência), `Ofertas`, `Cotacoes`, `Pedidos e processos`, `Qualidade` (amostras, inspeções, reclamações), `Conversas` (interações), `Banco` (dados bancários, só financeiro), `Avaliacoes`, `Arquivos`.
Ações: mudar situação com motivo; iniciar diligência; registrar conversa; gerar mensagem; convidar para cotação; bloquear.
Regras: a aba Banco mostra histórico de alterações e exige nova verificação a cada mudança. O comprador vê na aba só o botão "propor conta" e o selo "conta verificada" ou "conta a verificar"; os dados da conta só aparecem para financeiro, diretor e administrador. O botão "verificar" fica desligado para quem incluiu ou alterou a conta, com o motivo escrito: a conferência é de outra pessoa, por outro canal. Titular diferente da razão social trava o pagamento até exceção escrita de diretor. O cabeçalho mostra a data e o resultado da triagem em listas de sanções e o crédito em aberto de reclamações.

### tela: /fornecedores/comparar
Nome: Comparar fornecedores · Módulo: fornecedores · Papéis: todos
Objetivo: dois a quatro fornecedores lado a lado: classe, porte, auditoria, preço, pedido mínimo, prazo, nota, riscos.
Dados: `vw_fornecedor_placar`.

### tela: /fornecedores/listas
Nome: Listas de busca · Módulo: fornecedores · Papéis: todos
Objetivo: coletas de candidatos feitas em marketplaces.
Dados: `lista_sourcing`.
Ações: nova lista por arquivo (CSV da coleta) ou pela fonte automática quando ativa.

### tela: /fornecedores/busca
Nome: Buscar fornecedor nas plataformas · Módulo: fornecedores · Papéis: todos (buscar: comprador, coordenador, administrador)
Objetivo: buscar em tempo real nas plataformas de venda da China, escolher plataformas e ver o que voltou de cada uma, com o endereço pronto quando a leitura não é permitida.
Dados: `marketplace_catalogo`, `busca_plataforma`, `busca_plataforma_passo`, `lista_sourcing_item`.
Componentes: `CartaoPlataforma` (nome, disponibilidade, termos de uso resumidos, endereço), `ResultadoPorPlataforma`, `HistoricoDeBuscas`.
Ações: buscar agora; abrir o endereço no site; ver perfil e criar rascunho de fornecedor; abrir a lista gerada.

### tela: /fornecedores/listas/:id
Nome: Itens da lista · Módulo: fornecedores
Dados: `lista_sourcing_item`, `promover_item_lista`.
Componentes: `TabelaItensLista` (posição, nome, funcionários, área, auditora, menor preço, menor pedido mínimo, exemplos), `FiltrosLista`, `SeloTradingNoNome`.
Ações: promover a fornecedor; descartar com motivo; comparar; convidar selecionados para cotação.

### tela: /cotacoes
Nome: Pedidos de cotação · Módulo: compra · Papéis: todos (edição: comprador, coordenador, administrador)
Dados: `rfq`, contagens de convites e respostas.
Componentes: `TabelaCotacoes`, `QuadroPorSituacao`.

### tela: /cotacoes/nova
Nome: Nova cotação · Módulo: compra
Componentes: `AssistenteCotacao` em passos: itens e especificação → quantidades e preço alvo → condições (incoterm, porto, prazo, amostra, inspeção) → fornecedores convidados → mensagem → revisão.
Regras: ao escolher o item, roda o verificador de NCM e avisa de licença e antidumping; sugere fornecedores pela categoria e pela classe; gera a mensagem em inglês e chinês a partir do modelo.

### tela: /cotacoes/:id
Nome: Cotação e comparador · Módulo: compra
Objetivo: acompanhar convites e comparar as respostas pelo custo final, não só pelo preço.
Dados: `rfq`, `rfq_item`, `rfq_convite`, `cotacao_fornecedor`, `cotacao_fornecedor_item`, `vw_cotacao_comparativo`, `pontuar_cotacoes`.
Componentes: `ResumoCotacao`, `TabelaConvites` (situação, lembretes), `ComparadorCotacoes` (colunas por fornecedor; linhas: preço por faixa, pedido mínimo, prazo, pagamento, molde, amostra, embalagem, classe, auditoria, custo nacionalizado por unidade, desvios de especificação), `DigitarResposta`, `LerRespostaComIA`.
Ações: enviar lembrete; digitar ou importar resposta; simular custo de cada proposta; marcar finalistas; escolher vencedora com justificativa; abrir processo.

### tela: /amostras
Nome: Amostras · Módulo: compra · Papéis: todos
Dados: `amostra`.
Componentes: `QuadroAmostras` por situação, `TabelaAmostras`.

### tela: /amostras/:id
Nome: Detalhe da amostra · Módulo: compra
Componentes: `DadosAmostra`, `RastreioCourier`, `AvaliacaoPorCriterio` com fotos, `ParecerAmostra`, `LocalDeGuarda`.
Regras: amostra de ouro aprovada pode ser ligada ao pedido; reprovação pede o motivo e sugere nova amostra.

### tela: /inspecoes
Nome: Inspeções · Módulo: compra · Papéis: todos
Dados: `inspecao`.
Componentes: `AgendaInspecoes`, `TabelaInspecoes`.

### tela: /inspecoes/:id
Nome: Detalhe da inspeção · Módulo: compra
Dados: `inspecao`, `inspecao_item`, `tamanho_amostra_aql`.
Componentes: `DadosInspecao`, `CalculadoraAQL` (lote, nível, limites, tamanho da amostra, aceite e rejeição), `ListaCriterios`, `ContagemDefeitos`, `RelatorioAnexo`, `DecisaoDeEmbarque`.
Regras: reprovada trava o pagamento do saldo e o avanço para embarque, até decisão registrada; só agenda inspeção pré-embarque com produção concluída e ao menos 80% embalado, ou registra a exceção.

### tela: /mensagens
Nome: Mensagens para fornecedor · Módulo: compra · Papéis: comprador, coordenador, administrador
Objetivo: escrever para o fornecedor em inglês ou chinês a partir de modelos, com os dados do pedido já preenchidos.
Dados: `modelo_mensagem`, função de borda `ia-redigir-mensagem`.
Componentes: `ListaModelos`, `EditorMensagem` com variáveis, `PreviaDoisIdiomas`, `CopiarOuEnviar`.
Regras: a mensagem enviada vira registro em `interacao_fornecedor`.

### tela: /contratos
Nome: Contratos com fornecedores · Módulo: compra · Papéis: comprador, coordenador, diretor, administrador
Dados: `contrato_fornecedor`.
Componentes: `TabelaContratos`, `ModelosDeClausula`.
