# Análise dos sistemas de referência

O que cada sistema do mercado faz, o que o Promo Comex copia de cada um e onde isso entra no nosso sistema. Os relatórios completos, com a fonte de cada afirmação, estão na pasta `pesquisa/`. Pesquisa feita em 27/12/2026, em fontes públicas; telas internas que só aparecem com login ou em demonstração estão marcadas como NÃO VERIFICADO.

## 1. Logcomex

Relatórios: `pesquisa/01_logcomex_e_52wmb.md` e `pesquisa/01b_logcomex_api_referencia.md`.

A Logcomex vende hoje três frentes: a plataforma de agentes de IA (logcomex.ai), a Conta Global e o LogDespachante. Por baixo, os módulos continuam com nome próprio na central de ajuda e nas APIs.

| Módulo | O que faz | O que copiamos | Onde entra |
| --- | --- | --- | --- |
| LogManager | Rastreio marítimo, aéreo e rodoviário, com a fase aduaneira, pedidos, licenças e notificações | Cadastro de embarque em quatro vias (digitação, PDF do BL, planilha, API); estado "verificando" por 10 dias; linha do tempo com marcador ocorrido, atual, pendente ou estimado; separação entre evento logístico e aduaneiro; primeira ETA, ETA atual e desvio; painel de free time por contêiner; acompanhamento até a devolução do vazio; colunas personalizadas; visões salvas; link de compartilhamento | Telas `/embarques`, `/conteineres`, `/processos/:id/embarque`; tabelas `embarque`, `conteiner`, `rastreio_evento`, `processo_marco`, `visao_salva` |
| LogOS | Processos em fluxo de trabalho, torre de controle, quadro com cartões, leitura de documentos por IA, e-mail que vira processo, processos vinculados, link público, perfis por campo | Quadro Kanban com etapas configuráveis; torre de controle com contadores e agrupamento; processo criado a partir de documento com contagem de divergências; link público | Telas `/`, `/processos`, `/processos/novo`, `/publico/processo/:token`; funções `processo-criar-de-documento`, `documento-conferir` |
| LogDespachante | Follow-up, conferência com IA, DUIMP, LPCO, devolução de contêiner, aviso por WhatsApp | Contadores "em trânsito", "no porto", "em desembaraço", "alertas"; alertas de licença em 30, 15 e 7 dias | `vw_painel_contadores`, `regra_alerta` |
| Shipment Intel | Embarques por empresa em sete países | Abas "painel" e "detalhes"; coleções de empresas; período obrigatório; exportação das linhas | Telas `/inteligencia/importadores/:id`, `/inteligencia/embarques` |
| NCM Intel | Importações por NCM com provável importador e exportador | Busca por NCM com preço FOB e CIF por unidade | Tela `/inteligencia/precos`, tabela `preco_referencia_ncm` |
| Dossiê do exportador | Tempo de mercado, volume para o Brasil e quem mais compra dele | Aba "Clientes" no perfil do fornecedor | Tela `/fornecedores/:id` |

Limiares de alerta que a Logcomex publica e que adotamos como padrão das nossas regras: carga presente há 6 dias sem declaração; declaração registrada há 11 dias sem desembaraço; desembaraço há 6 dias sem entrega; risco de perdimento em 60 e 75 dias; licença vencendo em 30, 15 e 7 dias.

API: a especificação do LogManager v3 é pública. Autentica com `POST /api/authorize` e devolve um token; registra embarque por BL, MBL, HBL, contêiner, reserva ou AWB; consulta embarques, DUIMP, pedidos e licenças; e avisa mudanças de status e de datas por webhook na URL do cliente. O Shipment Intel e o NCM Intel têm API própria, com chave por cabeçalho e limite por minuto. Conector previsto: `fonte-logcomex-logmanager`, `fonte-logcomex-shipment-intel`, `fonte-logcomex-ncm-intel` e `webhook-logcomex`.

NÃO VERIFICADO: as colunas do Kanban e os campos do cartão da Logcomex não estão em fonte pública. As colunas do nosso Kanban saem do manual de importação (`plano/05_MANUAL_DA_IMPORTACAO.md`) e das visões do Conexos e do Mainô, e são configuráveis. Também não está confirmado se o Shipment Intel devolve o nome do exportador nas importações do Brasil, nem como o webhook é assinado; as etapas do conector mandam conferir isso antes de codificar.

## 2. 52wmb

Mostrou na tela, com conta grátis, os cinco maiores fornecedores da XBZ. Não documenta API. A exportação dos registros de embarque parece existir só no plano mais caro (NÃO VERIFICADO: formato e cota). O site tem proteção contra robôs, que o sistema não tenta contornar. Decisão: a entrada do 52wmb é por arquivo exportado ou por digitação assistida, na tela `/inteligencia/importar`, com layout salvo em `layout_importacao`.

## 3. Sistemas brasileiros de operação

Relatório: `pesquisa/02_sistemas_brasileiros_de_operacao.md`. Nenhum publica as colunas da tela principal e nenhum chama a tela de processos de Kanban. O Mainô é a referência pública mais detalhada.

| Sistema | O que faz de melhor | O que copiamos | Onde entra |
| --- | --- | --- | --- |
| Mainô | Processo com etapas que o usuário cria e reordena; lista com etapa, responsável, BL, declaração, canal, ETD, ETA e free time; cadastro por PDF lido por IA; alerta com antecedência configurável; contato externo recebe aviso sem login; numerário; câmbio com custo efetivo; cotação por link sem login; pré-custo com margem | Etapas editáveis; campos do cartão; contato externo com aviso; cotação por link; câmbio com custo efetivo e saldo do contrato; pré-custo com comparação com a última compra | `kanban_etapa`, `vw_kanban_processo`, `parceiro_contato.recebe_alertas`, `/publico/cotacao/:token`, `contrato_cambio`, `/simulador` |
| Narwal | Torre de controle com semáforo e trava em vermelho; contadores; leitura de documento com nível de revisão; cotação de frete comparando agentes pelo total; trilha da DUIMP; detecção de anuência pelo NCM antes do pedido | Semáforo do cartão; contadores; comparador de frete pelo total; trilha da declaração; verificador de conformidade antes do pedido | `calcular_saude_processo`, `cotacao_frete`, `TrilhaDeclaracao`, `verificar_conformidade_produto` |
| Conexos | Visões de acompanhamento por fase; robôs que descobrem carga nova e acompanham parametrização; planilha de custos que, aprovada, abre o processo; câmbio antecipado, à vista e parcelado | Macrofases do Kanban; simulação aprovada abre processo; embarque achado automaticamente para aceitar | `kanban_etapa.macrofase`, `criar_processo_de_simulacao`, tela `/embarques` |
| Kestraa | Gestão por exceção; prestador lança a própria despesa para aprovação | Tela de exceções; despesa do parceiro por link | `/excecoes`, `/publico/despesa/:token`, `despesa_parceiro` |
| Fazcomex | Torre de controle com prazos; rastreio com envio automático ao cliente; IA que aponta inconsistência entre documentos; catálogo com revisão interna antes do envio | Conferência cruzada; catálogo com situação e revisão | `conferencia_cruzada`, `produto_catalogo_pu` |
| TheOper | Cinco habilidades de IA: lê pedido, sugere NCM e anuência, cota frete, audita documentos, cobra as partes | Auditoria de pedido contra invoice, BL, NCM e pesos; cobrança das partes com mensagem pronta | `executar_conferencia_cruzada`, `modelo_mensagem` |
| Gett | Pré-custo com alíquotas por NCM atualizadas; relatórios de numerário, prestação de contas e free time | Memória de cálculo; relatórios de follow-up e fechamento | `simulacao_custo.memoria`, `/relatorios` |

Consequência de modelo de dados vinda dessa pesquisa: separar "importador de registro" de "adquirente" e "encomendante", porque em conta e ordem e em encomenda quem registra a declaração é a trading.

## 4. Plataformas de dados de comércio

Relatório: `pesquisa/03_plataformas_de_dados_de_comercio.md`.

| Plataforma | O que copiamos | Onde entra |
| --- | --- | --- |
| Panjiva | Busca em todos os campos com seletor de colunas; exportar só o visível; rede em três colunas com corte dos 5, 10 ou 20 maiores e linha proporcional aos embarques; fusão de variantes de nome em uma entidade | `/inteligencia/embarques`, `/inteligencia/rede`, `resolucao_entidade_fila` |
| Trademo | Nome padronizado ao lado do nome reportado; perfil com parceiros, participação, portos e série; primeiro e último mês de comércio por par | `embarque_registro` (nome bruto e vínculo), `relacao_comercial` |
| ImportGenius | Alerta criado a partir de uma busca salva | `monitoramento` |
| Descartes Datamyne | Campos derivados: TEU, tipo de contêiner, carga solta ou contêiner cheio | `embarque_registro.teus`, `fcl_lcl` |
| Datamar | Campo de dono real da carga, separado do agente | `consignatario_e_agente`, `tipo_bl` |
| Won.dev | API paga por resultado, com tela de cobertura por país | `fonte-wondev`, `cobertura_fonte`, tela `/inteligencia/fontes` |
| Tendata, Topease, Volza | Monitoramento de concorrentes; comparação entre empresas | `monitoramento_achado`, `/inteligencia/comparar-periodos` |

Limites dos dados do Brasil que o sistema mostra ao usuário em vez de esconder: a estatística oficial não identifica empresa; os nomes vêm do conhecimento marítimo, em que o exportador é texto livre; no conhecimento master o consignatário é o agente de carga; o valor costuma ser estimado; a carga aérea fica fora. Por isso todo registro guarda o nome bruto, o tipo de BL, a origem do valor e a fonte, e a tela de cobertura mostra o período e a data de corte de cada fonte.

Nenhuma plataforma publica método para separar fábrica de trading. O nosso é próprio: pontuação por evidências, em `fornecedor_classe_evidencia`, com o estado "indefinido" aceito.

## 5. Plataformas globais

Relatório: `pesquisa/04_plataformas_globais.md`.

| Plataforma | O que copiamos | Onde entra |
| --- | --- | --- |
| Flexport | Marcos com data contratada e real; lista de tarefas por urgência; exceções com tipo; documentos faltando travam o avanço; liberação do BL ligada ao pagamento do saldo | `processo_marco`, `/pendencias`, `ocorrencia`, `validar_saida_etapa`, `pagamento_exterior.condicao_cumprida` |
| Beacon | Resumo diário por pessoa; contêiner parado três dias no cais; placar de fornecedor | `resumo-diario`, `regra_alerta`, `vw_fornecedor_placar` |
| project44, FourKites, Shippeo | Relógio de free time com custo estimado por faixa de diária | `vw_conteiner_free_time`, `sobreestadia` |
| Zencargo, Settle | Pedido dividido em lotes e embarques parciais; motivo de atraso em lista fechada | `pedido_item` alocado em `processo_item`; domínio `tipo_ocorrencia` |
| SourceDay, Anvyl | Fornecedor confirma o pedido e pede alteração por link; prazo de confirmação com lembrete | `/publico/pedido/:token`, `rfq_convite.lembretes_enviados` |
| QIMA, Inspectorio, V-Trust | Agendamento de inspeção com calculadora de amostragem; decisão de aprovar, rejeitar ou reinspecionar; reprovação trava o saldo | `inspecao`, `tamanho_amostra_aql`, `liberar_pagamento` |
| Alibaba, Made-in-China, Global Sources | Ficha com selo de verificação, certificadora e relatório de auditoria; comparador de cotações | `fornecedor_perfil_plataforma`, `/cotacoes/:id` |
| Freightos, Zonos | Custo total por unidade antes da compra e fechamento com o real | `simulacao_custo`, `fechamento_processo` |

Marcos, exceções e indicadores levantados nessas plataformas viraram, respectivamente, a carga inicial de `marco_tipo`, o domínio `tipo_ocorrencia` com as regras de `regra_alerta`, e a lista de relatórios da tela `/relatorios`. Os marcos da aduana brasileira não existem nas plataformas globais e foram acrescentados por nós.

## 6. O que nenhum deles faz e o Promo Comex faz

- Junta em um sistema só a inteligência (quem compra de quem), a busca e verificação de fábrica, a compra e a operação da importação.
- Classifica fábrica ou trading por evidências com peso, usando inclusive a base aberta da Anatel.
- Compara porto, estado e modalidade pelo custo total, com os benefícios estaduais e a transição da reforma tributária.
- Mede a economia de cada item contra o preço pago hoje ao fornecedor nacional.
- Trava pagamento quando a conta bancária do fornecedor muda.
- Carrega um manual, um glossário e uma biblioteca de riscos ligados a cada etapa.
- Controla o gasto com as fontes pagas, com teto mensal por fonte.

## 7. O que não copiamos, e por quê

- Emissão de nota fiscal de importação e transmissão da DUIMP: ficam com o despachante, a trading ou o sistema fiscal. O Promo Comex guarda número, valores e arquivos, e confere. Motivo: é obrigação fiscal com risco alto e baixo ganho de fazer em casa no começo. O plano deixa a integração com o Portal Único como fase opcional, depois da primeira importação.
- Drawback, admissão temporária e outros regimes especiais: fora do escopo de brindes.
- Cobrança por crédito a cada consulta: não se aplica a sistema próprio; em troca, há o teto de gasto por fonte.
