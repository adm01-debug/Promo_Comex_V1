# Mapa de telas 1 — Acesso, início e processos

Cada tela tem rota, objetivo, dados, componentes, ações e estados. O executor não inventa tela nem rota: usa as daqui. Nomes de visões (`vw_`) e funções estão em `dados_11_visoes_e_funcoes.md`; nomes de funções de borda em `integracoes.md`.

Regras válidas para todas as telas:
- Três estados obrigatórios: **carregando** (esqueleto com o formato do conteúdo), **vazio** (frase dizendo o que aparece ali e botão da primeira ação) e **erro** (mensagem do que falhou e botão "Tentar de novo").
- Toda lista tem busca, filtros na URL (dá para copiar o link do filtro), ordenação e paginação no servidor.
- Exportar, baixar em lote e imprimir relatório são desligados por padrão, por decisão do ecossistema. Onde uma tela diz "exportar", o botão só aparece para quem tem exceção vigente em `excecao_exportacao`, e toda exportação fica registrada.
- Link público para parceiro (acompanhamento do processo e lançamento de despesa) nasce desligado em `configuracao_sistema` e só liga por decisão do dono; os links de cotação e de andamento do pedido, que servem para receber dado do fornecedor, ficam ligados.
- Toda ação que grava mostra confirmação de sucesso ou o motivo da falha. Ação destrutiva pede confirmação.
- Permissão conferida no servidor (RLS e funções); a tela só esconde o que o papel não pode.
- Papéis citados: administrador, diretor, coordenador, comprador, financeiro, assistente, leitor. O mapeamento para o enum do ecossistema está em `dados_00_convencoes.md`.

## Acesso

### tela: /entrar
Nome: Entrar · Módulo: acesso · Papéis: público
Objetivo: autenticar o usuário com e-mail e senha no Supabase Auth.
Dados: `supabase.auth.signInWithPassword`; após entrar, `perfil_atual()`.
Componentes: `FormularioEntrar`, `LogoSistema`.
Ações: entrar; ir para recuperar senha.
Regras: usuário sem papel vai para `/sem-acesso`; mensagem de erro não revela se o e-mail existe; redireciona para a rota pedida antes do login.

### tela: /recuperar-senha
Nome: Recuperar senha · Módulo: acesso · Papéis: público
Objetivo: enviar o link de redefinição.
Dados: `supabase.auth.resetPasswordForEmail`.
Regras: sempre mostra a mesma mensagem, exista ou não o e-mail.

### tela: /definir-senha
Nome: Definir senha · Módulo: acesso · Papéis: usuário com link válido
Objetivo: gravar a nova senha (convite ou recuperação).
Dados: `supabase.auth.updateUser`.
Regras: mínimo de 10 caracteres; link vencido mostra como pedir outro.

### tela: /sem-acesso
Nome: Sem acesso · Módulo: acesso · Papéis: autenticado sem papel
Objetivo: explicar que falta liberação e a quem pedir.

### tela: /nao-encontrada
Nome: Página não encontrada · Módulo: acesso · Papéis: todos
Objetivo: rota inexistente; oferece voltar ao painel e a busca global.

### tela: /publico/cotacao/:token
Nome: Resposta de cotação (fornecedor) · Módulo: público · Papéis: sem login, por token
Objetivo: o fornecedor estrangeiro vê o pedido de cotação e responde preço, pedido mínimo, prazo e embalagem, sem conta no sistema.
Dados: função de borda `cotacao-publica` (GET lê `rfq` e `rfq_item`; POST grava `cotacao_fornecedor` e itens).
Componentes: `CabecalhoPublico` (idioma inglês e chinês), `TabelaItensCotacao`, `FormularioRespostaCotacao`, `EnvioAnexo`.
Ações: preencher preço por faixa de quantidade; informar embalagem (unidades por caixa, medidas, peso); anexar proforma; enviar; reabrir enquanto o prazo não venceu.
Estados: token inválido ou vencido; já respondida (mostra a resposta e permite corrigir até o prazo).
Regras: interface em inglês com alternância para chinês; nenhum dado de outro fornecedor aparece; limite de requisições por token.

### tela: /publico/pedido/:token
Nome: Andamento do pedido (fornecedor) · Módulo: público · Papéis: sem login, por token
Objetivo: o fornecedor informa o andamento da produção, anexa fotos e envia documentos do embarque.
Dados: função de borda `pedido-publico` (lê `pedido_exterior` e itens; grava `producao_acompanhamento`, `processo_documento` e anexos).
Componentes: `LinhaProducao`, `FormularioAndamento`, `EnvioFotos`, `ListaDocumentosPedidos`.
Ações: marcar marco de produção; informar nova data de carga pronta com motivo; anexar fotos; enviar rascunho de BL, invoice e packing list.

### tela: /publico/processo/:token
Nome: Acompanhamento do processo (link público) · Módulo: público · Papéis: sem login, por token
Objetivo: despachante, agente de carga ou cliente interno acompanha um processo em modo leitura.
Dados: função de borda `processo-publico` (lê `vw_processo_publico`).
Componentes: `LinhaDoTempoMarcos`, `ResumoEmbarque`, `ListaDocumentos` (só os marcados como compartilháveis).
Regras: nunca mostra preço, custo, margem nem dado bancário; o dono do processo pode revogar o link.

### tela: /publico/despesa/:token
Nome: Lançar despesa (parceiro) · Módulo: público · Papéis: sem login, por token
Objetivo: o prestador lança as próprias despesas do processo, com comprovante, para aprovação.
Dados: função de borda `despesa-publica` (grava `despesa_parceiro`).
Componentes: `FormularioDespesa`, `EnvioAnexo`, `ListaDespesasEnviadas`.

## Início

### tela: /
Nome: Painel (torre de controle) · Módulo: início · Papéis: todos
Objetivo: mostrar em uma tela o que exige atenção hoje.
Dados: `painel_indicadores(periodo)`, `vw_painel_contadores`, `vw_excecoes`, `vw_processo_prazos`, `vw_pagamento_agenda` [só comprador, coordenador, financeiro, diretor, administrador], `vw_conteiner_free_time`, `vw_radar_uso`, `monitoramento_achado`.
Componentes: `FaixaContadores` (processos ativos; em produção; em trânsito; no porto; em despacho; licenças pendentes; exigências abertas; alertas críticos), `ListaExcecoes`, `ProximosPrazos`, `PagamentosDaSemana`, `FreeTimeEmRisco`, `GraficoProcessosPorEtapa`, `MiniMapaEmbarques`, `MedidorRadar`, `AchadosInteligencia`, `CotacaoMoedas` (dólar e yuan do dia).
Ações: clicar em contador abre a lista já filtrada; reconhecer alerta; abrir processo.
Estados: vazio = roteiro "primeiros passos" (cadastrar empresa, importar fornecedores, fazer a primeira simulação).
Regras: contadores e exceções atualizam por Realtime; cada cartão do painel carrega sozinho e falha sozinho.

### tela: /excecoes
Nome: Exceções · Módulo: início · Papéis: todos
Objetivo: gestão por exceção: só o que está atrasado, em risco ou parado.
Dados: `vw_excecoes` (alertas abertos e ocorrências abertas), `reconhecer_alerta`, `resolver_alerta`.
Componentes: `TabelaExcecoes` agrupável por processo, severidade, tipo ou responsável; `PainelOrientacao` (o que fazer, vindo de `regra_alerta.orientacao_md`).
Ações: reconhecer, atribuir, resolver com nota, converter em ocorrência, adiar com motivo.

### tela: /pendencias
Nome: Minhas pendências · Módulo: início · Papéis: todos
Objetivo: lista do que está na mão do usuário: itens de checklist, aprovações, tarefas e documentos a conferir.
Dados: `vw_minhas_pendencias`.
Componentes: `ListaPendencias` agrupada por prazo (vencidas, hoje, esta semana, depois).
Ações: concluir, dispensar com motivo, abrir o processo no ponto certo.

### tela: /tarefas
Nome: Tarefas · Módulo: início · Papéis: todos
Objetivo: quadro de tarefas do time de importação, no componente compartilhado do ecossistema. As tarefas nascem de regras ligadas aos eventos do processo (etapa iniciada, documento pendente, pagamento a liberar) e de pedidos manuais.
Dados: tabelas `tarefas`, `tarefa_quadros`, `tarefa_colunas` e `regras_tarefa` do kit, pelo adaptador do sistema `comex`.
Componentes: `TasksModule` do kit `promo-tarefas`, sem alteração, com os modos quadro, lista e agenda.
Regras: a cópia do kit em `src/vendor/promo-tarefas/` não é editada; o que faltar vira pedido de mudança no kit.

### tela: /notificacoes
Nome: Notificações · Módulo: início · Papéis: todos
Dados: `notifications` e `notification_preferences`; Realtime.
Ações: marcar como lida, marcar todas, filtrar por tipo, ir para preferências.

### tela: /busca
Nome: Busca global · Módulo: início · Papéis: todos
Objetivo: achar qualquer coisa por código, BL, contêiner, número de declaração, fornecedor, produto, NCM ou termo do glossário. Abre também pelo atalho Ctrl+K.
Dados: `busca_global(termo)`.
Componentes: `PaletaDeComandos`, `ResultadosAgrupados`.

## Processos

### tela: /processos
Nome: Kanban de processos · Módulo: processos · Papéis: todos (mover cartão: comprador, coordenador, administrador)
Objetivo: ver em que etapa está cada importação e mover de etapa com validação.
Dados: `kanban_etapa`, `vw_kanban_processo`, `mover_processo_etapa`, `validar_saida_etapa`; Realtime em `processo_importacao`.
Pendência herdada: o cartão mostra, além das pendências da etapa atual, as que vieram de etapas anteriores quando a carga andou antes do papel (`avancar_processo_por_evento`); cada uma leva à etapa onde nasceu.
Componentes: `QuadroKanban`, `ColunaEtapa` (nome, contagem, soma em dólar, aviso de limite), `CartaoProcesso`, `BarraFiltrosProcesso`, `SeletorDeVisao` (kanban, lista, calendário, linha do tempo, mapa), `SeletorDeRaias` (sem raia, fornecedor, modal, responsável, prioridade), `DialogoMoverEtapa`, `GavetaProcesso` (resumo rápido sem sair do quadro), `PainelOrientacaoEtapa`.
Cartão mostra: código; título; fornecedor; modal (ícone); semáforo de saúde com o motivo ao passar o mouse; ETA com desvio em dias; dias na etapa contra o SLA; BL; número da declaração e canal; fim do free time; pendências obrigatórias; alertas; avatar do responsável; etiquetas.
Ações: arrastar para outra etapa; abrir gaveta; filtrar; salvar visão; recolher colunas por macrofase; criar processo; mover em lote.
Regras: ao soltar em outra coluna, chama `validar_saida_etapa`; com item obrigatório pendente, abre `DialogoMoverEtapa` listando o que falta e só deixa forçar quem tem papel para isso, com justificativa gravada; retrocesso pede justificativa; atualização otimista com desfazer em caso de erro; arrastar funciona por teclado; em tela estreita vira lista por etapa. A chamada de `mover_processo_etapa` manda a etapa em que o usuário viu o cartão (`de_etapa_id`); se outra pessoa moveu antes, a função recusa, a tela avisa "este cartão já foi movido" e recarrega. Soltar duas ou mais etapas adiante é pular etapa: só com forçar. Coluna de etapa que não se aplica ao modal do cartão não aceita o cartão. Processo pausado aparece cinza e não se move.
Estados: vazio = colunas visíveis com convite "Criar o primeiro processo" e "Simular antes de comprar".

### tela: /processos/lista
Nome: Lista de processos · Módulo: processos · Papéis: todos
Objetivo: a mesma informação do Kanban em tabela, com colunas escolhidas pelo usuário.
Dados: `vw_kanban_processo` com paginação no servidor; `visao_salva`.
Componentes: `TabelaProcessos`, `SeletorDeColunas`, `VisoesSalvas`, `ExportarTabela`.
Colunas disponíveis: código, título, etapa, saúde, fornecedor, modalidade, modal, incoterm, origem, destino, ETD, ETA, primeira ETA, desvio, chegada, BL, contêineres, declaração, canal, desembaraço, free time, valor em dólar, custo previsto, custo realizado, responsável, despachante, agente, dias na etapa, pendências, alertas.
Ações: ordenar, filtrar, agrupar, exportar só as colunas visíveis, ação em lote (atribuir responsável, etiquetar).

### tela: /processos/calendario
Nome: Calendário de processos · Módulo: processos · Papéis: todos
Objetivo: ver no mês os embarques, chegadas, vencimentos de free time, pagamentos e feriados da China.
Dados: `vw_processo_prazos`, `feriado`.
Componentes: `CalendarioMensal`, `LegendaDeEventos`, `FiltroTipoEvento`.

### tela: /processos/linha-do-tempo
Nome: Linha do tempo · Módulo: processos · Papéis: todos
Objetivo: barras por processo, da data do pedido à entrega, com previsto contra realizado por macrofase.
Dados: `processo_marco`, `processo_etapa_historico`.
Componentes: `GraficoGantt`, `ZoomDeEscala`.

### tela: /processos/mapa
Nome: Mapa de embarques · Módulo: processos · Papéis: todos
Objetivo: ver no mapa onde está cada carga em trânsito e a rota até o destino.
Dados: `vw_embarque_rastreio` (última posição), `local_logistico`.
Componentes: `MapaEmbarques` (MapLibre), `MarcadorEmbarque`, `PainelLateralEmbarque`.
Regras: sem posição conhecida, mostra o embarque no último porto com evento.

### tela: /processos/novo
Nome: Novo processo · Módulo: processos · Papéis: comprador, coordenador, administrador
Objetivo: abrir um processo por quatro caminhos: do zero, de uma cotação aprovada, de uma simulação aprovada ou de um documento (PO, proforma ou invoice em PDF lido por IA).
Dados: `criar_processo`, `criar_processo_de_cotacao`, `criar_processo_de_simulacao`, função de borda `processo-criar-de-documento`.
Componentes: `AssistenteNovoProcesso` em passos: origem → empresa e modalidade → fornecedor e itens → rota e incoterm → parceiros → revisão.
Regras: ao escolher a modalidade, mostra a diferença entre direta, conta e ordem e encomenda; ao informar itens, roda o verificador de conformidade e mostra licenças, antidumping e alíquotas; confere o saldo do Radar e avisa se estoura; sugere os riscos do processo; no caminho por documento, mostra os campos lidos com o nível de confiança e exige revisão humana antes de gravar.

### tela: /processos/:id
Nome: Detalhe do processo · Módulo: processos · Papéis: todos (edição conforme papel)
Objetivo: tudo sobre uma importação em um lugar.
Dados: `vw_processo_resumo` e as tabelas de cada aba.
Componentes fixos: `CabecalhoProcesso` (código, título, etapa com botão de avançar, saúde, responsável, ações), `TrilhaDeEtapas` (as etapas com a atual destacada e o tempo em cada uma), `FaixaDePrazos` (próximos três prazos), `AbasProcesso`.
Ações do cabeçalho: avançar etapa, pausar e retomar (`pausar_processo`, `retomar_processo`), cancelar com motivo (`cancelar_processo`), duplicar para recompra (`duplicar_processo`), gerar dossiê em PDF, criar link público, seguir. Cancelar mostra antes o que será desfeito (alocação no pedido, pagamentos não enviados, valor previsto no Radar) e o que impede (pagamento já enviado sem tratamento, carga embarcada).
Abas, cada uma com rota própria `/processos/:id/<aba>`:

### tela: /processos/:id/resumo
Nome: Aba Resumo · Módulo: processos
Componentes: `CartaoPartes` (empresa, fornecedor, trading, despachante, agente, transportadora), `CartaoRota`, `CartaoValores` (mercadoria, frete, seguro, custo previsto e realizado, custo por unidade), `LinhaDoTempoMarcos` (previsto, atual e realizado; marcador ocorrido, atual, pendente ou estimado), `ChecklistDaEtapaAtual`, `AlertasDoProcesso`, `OrientacaoDaEtapa`.

### tela: /processos/:id/itens
Nome: Aba Itens · Módulo: processos
Dados: `processo_item`, `alocar_item_pedido`, `verificar_conformidade_processo`.
Componentes: `TabelaItensProcesso` (edição em linha), `SeloConformidadeItem` (licença, antidumping), `TotaisDeCarga` (peso, volume, caixas, ocupação do contêiner).
Ações: adicionar item do cadastro, do pedido ou digitado; importar de planilha; reclassificar NCM com parecer.

### tela: /processos/:id/pedidos
Nome: Aba Pedidos e produção · Módulo: processos
Dados: `pedido_exterior`, `pedido_item`, `producao_acompanhamento`, `vw_fornecedor_credito`.
Componentes: `ListaPedidosDoProcesso`, `ConferenciaProforma` (lista de verificação), `LinhaProducao` com fotos, `BotaoLinkFornecedor`.
Ações: criar pedido; registrar proforma; conferir proforma contra o pedido; registrar andamento; cobrar o fornecedor com mensagem pronta.

### tela: /processos/:id/embarque
Nome: Aba Embarque e rastreio · Módulo: processos
Dados: `embarque`, `conteiner`, `rastreio_evento`, `cotacao_frete`, `seguro_carga`, `sobreestadia`, `transporte_interno`, função de borda `rastreio-registrar`.
Componentes: `CartaoEmbarque`, `ComparadorCotacoesFrete`, `TabelaConteineres` (descarga, saída, devolução, dias no porto, diária, valor calculado), `LinhaDoTempoRastreio` (separa evento logístico de aduaneiro), `MapaRota`, `CartaoSeguro`, `ConferenciaRascunhoBL`.
Ações: cadastrar embarque por BL, contêiner, reserva ou AWB; ativar rastreio; lançar evento manual; aprovar rascunho do BL; registrar liberação do BL; registrar devolução do vazio.
Regras: valida o dígito verificador do contêiner; estado "verificando" por até 10 dias depois de ativar o rastreio, com botão de nova tentativa; data digitada não é sobrescrita pelo rastreio: a divergência aparece ao lado.

### tela: /processos/:id/documentos
Nome: Aba Documentos · Módulo: processos
Dados: `processo_documento`, `anexo`, `conferencia_cruzada`, funções de borda `documento-extrair` e `documento-conferir`.
Componentes: `GradeDocumentos` (um cartão por tipo exigido, com situação), `EnvioArrastarSoltar`, `VisualizadorPDF`, `PainelCamposExtraidos`, `TabelaConferenciaCruzada`.
Ações: enviar arquivo; ler com IA; revisar campos; rodar conferência entre pedido, proforma, invoice, packing list e BL; marcar original recebido; pedir documento ao parceiro com mensagem pronta; marcar como compartilhável no link público.

### tela: /processos/:id/aduana
Nome: Aba Aduana e fiscal · Módulo: processos
Dados: `licenca`, `declaracao_importacao`, `declaracao_adicao`, `exigencia_fiscal`, `nota_fiscal`, `radar_movimento`.
Componentes: `ListaLicencas`, `TrilhaDeclaracao` (em elaboração → registrada → canal → exigência → desembaraçada → entregue), `TabelaAdicoes`, `ListaExigencias`, `ListaNotasFiscais`, `ComparativoTributos` (simulado contra recolhido).
Ações: registrar número, data e canal (`registrar_declaracao`, que troca o valor previsto do Radar pelo realizado); importar XML da DI ou extrato da DUIMP; lançar exigência e resposta; anexar nota; conferir nota contra declaração e rateio.
Regras: em conta e ordem e encomenda, mostra quem é o importador de registro e pede os dados que a trading informar.

### tela: /processos/:id/financeiro
Nome: Aba Financeiro · Módulo: processos · Papéis: comprador, financeiro, coordenador, diretor, administrador (comprador e coordenador só leem e lançam despesa)
Dados: `pagamento_exterior`, `contrato_cambio`, `contrato_cambio_vinculo`, `numerario`, `prestacao_contas`, `despesa_parceiro`, `liberar_pagamento`, `gerar_parcelas_pedido`, `recalcular_saldo_pedido`, `registrar_envio_pagamento`, `aprovar_numerario`, `aprovar_despesa_parceiro`.
Componentes: `AgendaPagamentosProcesso`, `CartaoPagamento` (condição cumprida, conta verificada, câmbio), `ListaNumerarios`, `PrestacaoDeContas`, `DespesasParaAprovar`.
Ações: gerar parcelas pela condição do pedido; liberar pagamento; vincular contrato de câmbio; anexar comprovante; aprovar numerário; conferir prestação de contas.
Regras: o botão de liberar fica travado, com o motivo escrito, se a conta bancária do favorecido não estiver verificada, se o titular da conta não for a empresa do contrato, se a condição do pagamento não estiver cumprida ou se houver inspeção reprovada sem decisão. Depois da primeira aprovação, mostra "aguardando segunda aprovação" e quem já aprovou. Marcar como enviado passa por `registrar_envio_pagamento`, que confere a conta de novo. O saldo mostra o valor do pedido e o valor recalculado pela invoice. Pagamento em reais a parceiro nacional não aparece aqui: está em numerário e despesas.

### tela: /processos/:id/custos
Nome: Aba Custos · Módulo: processos · Papéis: comprador, financeiro, coordenador, diretor, administrador (comprador só lê e lança custo previsto)
Dados: `custo_lancamento`, `custo_rateio`, `vw_custo_previsto_realizado`, `ratear_custos_processo`, `fechar_processo`, `fechamento_processo`.
Componentes: `TabelaCustosPorCategoria` (previsto, realizado, variação), `GraficoComposicaoCusto`, `TabelaCustoPorItem` (custo por unidade, economia contra o preço nacional), `MemoriaDeCalculo`, `BotaoFecharProcesso`.
Ações: lançar custo; importar do simulador; ratear; fechar o processo.

### tela: /processos/:id/qualidade
Nome: Aba Qualidade · Módulo: processos
Dados: `amostra`, `inspecao`, `inspecao_item`, `reclamacao_fornecedor`, `decidir_inspecao`.
Componentes: `ListaAmostrasDoProcesso`, `ListaInspecoes`, `ResumoAQL`, `DecisaoDeEmbarque`, `ListaReclamacoes`.
Ações: pedir inspeção; registrar resultado; liberar, liberar com ressalva ou barrar o embarque (`decidir_inspecao`; ressalva depois de reprovação só coordenador, diretor ou administrador); abrir reclamação.

### tela: /processos/:id/riscos
Nome: Aba Riscos e ocorrências · Módulo: processos
Dados: `processo_risco`, `ocorrencia`, `sugerir_riscos_processo`.
Componentes: `MatrizDeRiscos` (probabilidade × impacto), `ListaRiscos`, `ListaOcorrencias`, `FormularioOcorrencia`.
Ações: aceitar riscos sugeridos; definir mitigação e responsável; abrir e encerrar ocorrência com causa e lição.

### tela: /processos/:id/checklist
Nome: Aba Lista de verificação · Módulo: processos
Dados: `processo_checklist_item`, `marcar_checklist_item`.
Componentes: `ChecklistPorEtapa` (todas as etapas, a atual aberta), `ItemChecklist` (com ajuda, responsável, prazo, evidência).
Ações: concluir, dispensar com motivo, anexar evidência, atribuir, adicionar item avulso.
Regras: a lista traz só os itens cuja condição vale para o processo; item que não se aplica não aparece para ser dispensado. Pendência de etapa anterior aparece no topo, marcada "veio da etapa X".

### tela: /processos/:id/historico
Nome: Aba Histórico · Módulo: processos
Dados: `atividade`, `comentario`, `processo_etapa_historico`, trilha de auditoria.
Componentes: `LinhaDeAtividades` (filtro por tipo), `CaixaDeComentario` com menção, `TabelaTempoPorEtapa`.

### tela: /pedidos
Nome: Pedidos de compra · Módulo: processos · Papéis: todos
Objetivo: todos os pedidos ao exterior, com o saldo ainda não embarcado.
Dados: `vw_pedido_saldo`.
Componentes: `TabelaPedidos`, `BarraSaldoPedido` (pedido, alocado, embarcado, recebido).

### tela: /pedidos/:id
Nome: Detalhe do pedido · Módulo: processos
Dados: `pedido_exterior`, `pedido_item`, `producao_acompanhamento`, `pagamento_exterior` [só comprador, coordenador, financeiro, diretor, administrador], `vw_fornecedor_credito`, `gerar_parcelas_pedido`, `cancelar_pedido`, processos que embarcam o pedido.
Componentes: `CabecalhoPedido`, `TabelaItensPedido`, `AlocacaoEmProcessos`, `LinhaProducao`, `GerarDocumentoPedido` (PDF do pedido em inglês).
Ações: enviar ao fornecedor; registrar confirmação (gera as parcelas); alocar itens em processo novo ou existente; abrir embarque parcial (processo que nasce na etapa em que a carga está); cancelar com motivo; gerar link do fornecedor.
Regras: ao escolher o fornecedor, mostra o crédito em aberto de reclamações anteriores.

### tela: /embarques
Nome: Embarques · Módulo: processos · Papéis: todos
Objetivo: todos os embarques com situação de rastreio e prazos.
Dados: `vw_embarque_rastreio`.
Componentes: `TabelaEmbarques`, `FiltroSituacaoRastreio`, `DialogoNovoEmbarque` (digitação, PDF do BL, planilha).
Ações: cadastrar em lote por planilha; ativar ou desativar rastreio; aceitar embarque achado automaticamente.

### tela: /conteineres
Nome: Free time e sobreestadia · Módulo: processos · Papéis: todos
Objetivo: painel por contêiner: dias restantes de free time, diária e valor já acumulado.
Dados: `vw_conteiner_free_time`, `sobreestadia`.
Componentes: `TabelaFreeTime` (faixas: folga, atenção, vencendo, vencido), `ResumoSobreestadia`.
Ações: filtrar por situação, armador, porto e chegada; salvar como visão; registrar devolução do vazio.

### tela: /documentos
Nome: Central de documentos · Módulo: processos · Papéis: todos
Objetivo: todos os documentos pendentes, em conferência ou com divergência, de todos os processos.
Dados: `vw_documento_pendente`.
Componentes: `TabelaDocumentosPendentes`, `FiltroTipoDocumento`.

### tela: /ocorrencias
Nome: Ocorrências · Módulo: processos · Papéis: todos
Dados: `ocorrencia`.
Componentes: `TabelaOcorrencias`, `QuadroPorStatus`, `GraficoPorTipo`.

### tela: /recebimentos
Nome: Recebimentos · Módulo: processos · Papéis: todos
Objetivo: cargas a receber e recebidas, com a conferência.
Dados: `recebimento`, `recebimento_item`.
Componentes: `TabelaRecebimentos`.

### tela: /recebimentos/:id
Nome: Conferência de recebimento · Módulo: processos
Objetivo: conferir item a item o que chegou contra o que foi embarcado, com foto das divergências. Pensada para uso no celular, no armazém.
Dados: `recebimento`, `recebimento_item`, `confirmar_recebimento`. Com a integração do Estoki ligada, a tela é só leitura do que o Estoki conferiu; sem ela, a conferência é lançada aqui.
Componentes: `ChecagemLacre`, `ListaConferenciaItens` (esperado, recebido, avariado), `CameraAnexo`, `ResumoDivergencias`.
Ações: conferir; fotografar; concluir (`confirmar_recebimento`, que abre a reclamação com o prazo do contrato quando há divergência).
