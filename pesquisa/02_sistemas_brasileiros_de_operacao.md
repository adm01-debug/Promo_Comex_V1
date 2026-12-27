# Pesquisa 02 — Sistemas brasileiros de operação de importação

Pesquisa feita em 27/12/2026. Fonte: páginas públicas dos fornecedores; o que não foi confirmado está marcado como NÃO VERIFICADO.

**Limites.** Só foram lidas páginas públicas, várias em cópia armazenada de out–dez/2026. Nenhum dos sete sistemas publica colunas ou campos de cartão da tela principal, e nenhum chama de "Kanban" a tela de processos. Avaliações são raras: o Mainô tem uma no B2B Stack (4,0) e uma no Capterra (5,0, de agosto de 2023; elogia a facilidade de uso e a NF-e pelo XML da DI, critica os relatórios) — https://www.b2bstack.com.br/product/maino · https://www.capterra.com/p/202465/Maino/. A Kestraa não tem nenhuma avaliação escrita — https://softwarereview.com/s/kestraa-po-management. As telas reais (colunas, cartões) só aparecem em demonstração ou com login.

Sistemas pesquisados: Narwal, Fazcomex (FComex), TheOper, Mainô, Conexos Cloud, Kestraa e Gett.

---

## 1. Sistemas

### 1.1 Narwal

- **Escopo.** Vai do PO ao desembaraço; simula custo antes da compra e concilia com o custo real no fechamento; torre de controle com semáforo por etapa e travas em vermelho; tracking com ETD, ATD, ETA preditivo, ATA, rota, marcos, transit time e mapa do trajeto; painéis de indicadores por operação — https://www.narwalsistemas.com.br/
- **Integrações.** ERPs: SAP (S/4HANA, Business One, ECC), TOTVS, Senior e Sankhya. Governo e mercado: Siscomex/PUCOMEX, Siscarga, Inttra e Bacen — https://www.narwalsistemas.com.br/
- **Painel de importação (imagem ilustrativa).** Contadores de processos pendentes, embarques ativos, LIs pendentes, DUIMPs emitidas e exigências; status "Em trânsito", "Despacho" e "Concluído"; rotas de exemplo como Xangai → Santos; medição de lead time por etapa; auditoria de despesas a partir dos contratos de fornecedores; "robôs integradores" falam com o Siscomex/PUCOMEX; promessa de automatizar até 80% do processo — https://www.narwalsistemas.com.br/importacao/
- **IA de documentos.** Fluxo em quatro passos: o documento (invoice, BL ou AWB) entra no Controle de Documentos; a IA extrai os dados; o usuário escolhe o nível de revisão e confirma; o processo é criado ou atualizado. Cada leitura fica registrada no GED — https://www.narwalsistemas.com.br/inteligenciaartificial/
- **Logística internacional.** Cotação de frete criada arrastando invoice, PO ou proforma; propostas de agentes de carga comparadas por frete all-in, total e transit time, com destaque para a melhor; cadastro de agentes, duplicação de cotações e chat de negociação; gestão de embarques e demurrage (sem detalhe de cálculo) — https://www.narwalsistemas.com.br/logisticainternacional/
- **DUIMP.** Catálogo de Produtos montado com IA, sob o CNPJ do importador e reutilizável; LPCO vinculado automaticamente à DUIMP; declaração montada com os dados do embarque já cadastrados; trilha visual com as etapas catálogo validado → DUIMP registrada → análise aduaneira (canal e exigências) → desembaraço, visível para importador e despachante; custos e tributos seguem para o ERP sem redigitação — https://www.narwalsistemas.com.br/duimp/
- **LPCO.** Cinco capacidades descritas: identifica os órgãos anuentes pela NCM, descrição e atributos do catálogo, já no cadastro e antes do PO; pré-preenche o pedido de LPCO com fornecedor, produto, quantidade, valor, NCM e país de origem; vincula o LPCO deferido à DUIMP e alerta divergências; mostra em tela, por LPCO pendente, órgão, data de protocolo, prazo estimado e situação; usa o histórico de prazos por órgão e tipo de produto para decidir quando protocolar. Órgãos citados: Anvisa, Mapa, Exército, Ibama, Inmetro, ANP e CNEN — https://www.narwalsistemas.com.br/blog/lpco-integrado-automacao-licenca-importacao/
- **Integração com ERP.** A integração com SAP é apresentada como a mais completa, do pedido de compra internacional à contabilização de custos por processo; o sistema também pode ser usado sem ERP — https://www.narwalsistemas.com.br/erp/
- **Cronograma de desligamento LI/DI citado pela Narwal** (a própria página recomenda confirmar no Portal Único) — https://www.narwalsistemas.com.br/duimp/

| Data | Fase |
|---|---|
| 17/11/2025 | Operações sem controle administrativo (sem LI) |
| 15/12/2025 | Primeiros órgãos anuentes (Anvisa, Mapa, Exército, Decex, Repetro etc.) |
| 19/01/2026 | Modal marítimo sem fundamento, Inmetro, ANP, CNEN e outros |
| 23/02/2026 | Drawback isenção, autopeças, Suframa (parcial), Ibama |
| 23/03/2026 | Inmetro por família e demais operações pendentes |
| 01/12/2026 | Fase final: Depósito Especial, ZFM e regimes especiais |

- **Fase final da DUIMP.** O enquadramento segue a data de registro da declaração, não a da compra nem a do embarque; o Catálogo de Produtos é pré-requisito da DUIMP; operações da Zona Franca de Manaus e empresas com Radar Limitado continuam fora da DUIMP, sem data definida — https://www.narwalsistemas.com.br/blog/duimp-fase-final-desligamento-di-dezembro-2026/
- **Componentes de custo (artigo de blog, não funcionalidade).** Cinco blocos: mercadoria, custos internacionais conforme o Incoterm, tributos de importação, custos aduaneiros e logísticos locais e custos financeiros. O artigo também trata da transição tributária de 2027 (CBS, IBS, fim do PIS/Cofins) — https://www.narwalsistemas.com.br/blog/simulacao-custo-total-importacao-ibs-cbs/
- **NÃO VERIFICADO:** numerário e prestação de contas com despachante, câmbio e pagamentos ao exterior, emissão de NF-e, rateio de custo por item, drawback próprio (aparece só como serviço da Becomex), portal do cliente, aplicativo, integração com WhatsApp, e-mail, armadores e bancos comerciais.

### 1.2 Fazcomex (plataforma FComex)

- **Módulos para o importador.** Importação (planejamento ao desembaraço, com DUIMP, LPCO, documentos e financeiro), Catálogo de Produtos (produtos, NCM, atributos e operadores estrangeiros), Tracking, Faturamento e Financeiro, Drawback. O processo é localizado por DUIMP, invoice, pedido de compra ou embarque, com status e eventos; há controle de custos, numerário e prestação de contas por processo, apoio à NF-e de importação e às notas filhotes, e integração com Portal Único, CCT e PCCE — https://www.fazcomex.com.br/plataforma/software-para-importador/
- **Sistema de importação.** Cadastro e acompanhamento por DUIMP, LI, DI, invoice, PO ou embarque; validações automáticas e alertas de inconsistência antes da transmissão; regimes especiais com saldos; relatórios e dashboards exportáveis em Excel/CSV; histórico centralizado de documentos — https://www.fazcomex.com.br/sistemas/sistema-importacao/
- **Torre de Controle.** Visão dos processos em andamento com deadlines, redestinações e embarques; priorização visual de tarefas críticas; alertas visuais; redistribuição de demandas na equipe; indicada para operações de grande volume — https://www.fazcomex.com.br/sistemas/sistema-torre-controle
- **Tracking.** Marítimo e aéreo em um painel; ETA atualizado; alertas de atraso, mudança de rota e liberação antecipada; foco em evitar demurrage e detention; compartilhamento automático com clientes; dashboards gerenciais. A home fala em busca por BL, contêiner ou booking — https://www.fazcomex.com.br/sistemas/sistema-tracking · https://fazcomex.com.br/
- **Dashboard de Cliente.** KPIs, SLAs e status dos processos em tempo real, com visão ajustada ao perfil de cada usuário; consolida dados de Importação, Exportação, Drawback e Tracking — https://www.fazcomex.com.br/sistemas/sistema-dashboard-cliente
- **GenIA.** Leitura, preenchimento e conferência de NF-e, invoice, packing list, DU-E, DUIMP e DI; aponta inconsistências e sugere correções antes do envio aos órgãos — https://www.fazcomex.com.br/sistemas/sistema-genia
- **Agente de IA no WhatsApp.** O cliente final consulta o status dos processos 24h, sem entrar na plataforma; recebe alertas e notificações automáticas — https://www.fazcomex.com.br/sistemas/sistema-whatsapp-ia
- **Extrator Siscomex.** Extração em massa de DU-E, DUIMP, DI e LI para CSV, voltada a auditoria e relatórios — https://fazcomex.com.br/
- **Catálogo de Produtos.** Atributos, NCM, unidades e tratamentos administrativos; controle documental de operadores estrangeiros; verificação antes do envio ao Portal Único; fluxo interno de revisão e aprovação — https://www.fazcomex.com.br/sistemas/sistema-catalogo-produtos
- **Faturamento/Financeiro.** Custos e receitas por operação, rentabilidade por cliente ou serviço, cobranças automáticas, conciliação, NFS-e e integração contábil (módulo com perfil de comissária de despacho) — https://www.fazcomex.com.br/sistemas/sistema-faturamento
- **Drawback.** Atos concessórios de suspensão e isenção, saldos, vinculações e cálculo de economia tributária — https://fazcomex.com.br/
- **NÃO VERIFICADO:** PO como módulo próprio, câmbio, rateio por item, Kanban, aplicativo, integração com ERPs e armadores, campos extraídos pela GenIA.

### 1.3 TheOper

- **O que o site mostra hoje.** Cinco "skills" de IA — https://www.theoper.com.br/
  1. Supply Internacional (PO): lê o PDF do pedido, analisa a carga e sugere o regime aduaneiro.
  2. Classificação (NCM): classifica o produto e verifica anuências de Anvisa, Mapa, Ibama e Inmetro antes do embarque.
  3. Cotação de Frete: consulta agentes e armadores, compara preço, prazo e rota e recomenda uma opção.
  4. Auditoria de Documentos: cruza PO, invoice, BL, NCM e pesos contra o Siscomex e lista divergências; apoia a aprovação da DUIMP.
  5. Workflow & Tracking: orquestra as demais, cobra as partes, lê as respostas e mantém o processo rastreado.
- **Ciclo.** Conecta (pedidos, documentos e agentes num fluxo) → executa (skills) → orquestra (cobranças) → o humano aprova a recomendação. Números de marketing: triplo do volume com a mesma equipe, cotação 80% mais rápida, 100% dos embarques rastreáveis — https://www.theoper.com.br/
- **NÃO VERIFICADO:** Kanban, follow-up em tela, numerário, câmbio, custo, NF-e, LPCO como módulo, relatórios, portal, aplicativo, canais usados para cobrar as partes, preços e a relação com o LogX (aparece só como link de "ecossistema").

### 1.4 Mainô (o mais documentado)

- **Controle do processo.** Etapas criadas, renomeadas, excluídas e reordenadas pelo usuário; listagem em tabela com etapa, responsável, BL, DI ou DUIMP, canal, ETD, ETA e free time; cadastro por PDF de até 12 MB (PO, proforma ou invoice) em que a IA preenche incoterm, portos, datas, navio e BL e anexa o arquivo; aba de produtos com ordem de compra, NCM e conferência de quantidade; anexos sem limite; alertas de ETD, ETA e free time por e-mail, sistema ou WhatsApp com antecedência configurável; contato externo cadastrado por papel recebe avisos por e-mail sem login; impostos da DI/DUIMP viram pagamentos do processo; PDF de pago × pendente; extrato de prestação de contas; Numerário mostra quanto o cliente precisa adiantar — https://www.maino.com.br/funcionalidades/controle-de-processos
- **Monitoramento aduaneiro.** Ligado dentro do processo ao informar o contêiner; atualização a cada 20 minutos de status, navio, ETA e posição no mapa; eventos de carga (embarque, atracação, devolução do vazio, mudança de ETA), de retirada (pendência de AFRMM, bloqueio, liberação pelo armador, lidos do CE-Mercante) e de despacho (registro, canal, desembaraço — só para DI marítima); carga e despacho na mesma linha do tempo; free time e tarifa informados geram o vencimento e a demurrage na devolução; BL, portos, datas e pesos preenchidos automaticamente, sem sobrescrever o que o usuário digitou; carga aérea localizada pelo AWB; cobrança por crédito por contêiner — https://www.maino.com.br/funcionalidades/monitoramento-aduaneiro
- **NF-e de importação.** Busca a DUIMP no Portal Único pelo número (exige e-CPF válido e importador vinculado; consome crédito) ou lê o XML da DI; NCM, CFOP e impostos vêm da declaração; frete, seguro, taxas e despesas entram rateados por item e formam o custo de estoque; campos de IBS e CBS; diferimento, redução de base, benefício fiscal, drawback, admissão temporária e conta e ordem; uma nota por fornecedor quando a declaração tem vários, ou extração de itens para outra nota; prévia da DANFE e validador antes da SEFAZ — https://www.maino.com.br/funcionalidades/nf-importacao
- **Fluxo de compras.** Solicitação → cotação (fornecedor preenche por link, sem login; moeda e câmbio por fornecedor) → comparação lado a lado com tributos de importação calculados pela NCM → ordem de compra por fornecedor com sinal e parcelas que viram contas a pagar → itens alocados a um ou mais processos de importação → vínculo com notas e contagem de recebido × pendente; estoque só entra com a nota; quadro com cards de solicitações, cotações, ordens e compras; reposição a partir do estoque — https://www.maino.com.br/funcionalidades/fluxo-de-compras
- **Pré-custo e preço.** Soma mercadoria, frete, seguro, impostos pela NCM e despesas aduaneiras; resumo em dólar e em reais; markup ou margem por produto ou geral; margem de contribuição com tributos de saída conforme o regime; comparação com a última compra e a última venda; simulação por fornecedor e para produto ainda não cadastrado; exporta PDF; a página avisa que é previsão e que o custo real vem da DI/DUIMP — https://www.maino.com.br/funcionalidades/pre-custo
- **Câmbio.** Simulação com taxa comercial, VET e custo total em reais; documentos exigidos conforme o valor (nada até US$ 10 mil; acima, invoice e, conforme o caso, conhecimento de embarque ou DI/DUIMP); contrato com valor total, valor já vinculado e saldo em aberto; um contrato paga várias declarações ou invoices; contratos de outros bancos podem ser cadastrados; o câmbio vira conta paga no processo; contratação via Ebury (cadastro analisado em até 5 dias úteis; liquidação no mesmo dia ou em um ou dois dias úteis) — https://www.maino.com.br/funcionalidades/cambio
- **Catálogo de Produtos.** Projetos com prazo e papéis (preenche, revisa, transmite); atributos por NCM em colunas, com dependências que bloqueiam e limpam campos; preenchimento em massa e sugestão por IA; status de Não iniciado a Transmitido, passando por Aguardando revisão e Aprovado; erro do Portal Único devolvido com o motivo; convite por e-mail a quem está fora da conta (por exemplo, o despachante); histórico de quem alterou cada atributo — https://www.maino.com.br/funcionalidades/catalogo-de-produtos
- **Outros.** Impostos da declaração viram contas a pagar; DRE; estoque com alertas de mínimo e crítico; MCP para consultar e operar o sistema pelo ChatGPT ou Claude; agente de ajuda "MAI"; planos Xpert, Operação, Gestão e Comando — https://www.maino.com.br/
- **NÃO VERIFICADO:** LPCO, aplicativo, portal do cliente com login, visão Kanban dos processos de importação, checklists, nota complementar e nota filhote.

### 1.5 Conexos Cloud (NTT DATA)

- **Módulos.** Importação, Exportação, Despacho Aduaneiro, Drawback, Robôs, Follow-up Web, NF-e, Faturamento, Contratos e Procurações, Planilha de Custos e Trade Finance; IA "Guepardo AI Scan" lê BL, AWB e CRT (invoice e packing list em desenvolvimento); aplicativo; integrações por API com ERPs e com Siscomex, Portal Único, Siscarga e CCT — https://conexoscloud.com.br/
- **Importação.** PO com proforma; embarques totais, parciais ou agrupados; invoices geradas a partir de planilhas; checkpoints; lead time operacional, financeiro e de trânsito aduaneiro; registro de LI, DI e outras declarações, com extratos em PDF no GED; numerário, solicitação de pagamento, prestação de contas, fechamento e demonstrativo de composição do custo; comissões e incentivos fiscais; cotações de frete, seguro e serviços; acompanhamento por contêiner/NCM; free time e demurrage; e-mails de alerta; atende todos os regimes, incluindo admissão temporária, drawback e entreposto — https://conexoscloud.com.br/modulos/modulo-comercio-exterior-importacao/
- **Follow-up Web (portal do cliente).** Visões por status: a embarcar; embarcado, aguardando chegada; em registro de DI; aguardando CI; faturado; em fechamento ou fechado. Acesso por empresa e por usuário; follow-up e checkpoint em visão rápida; lead time; documentos digitalizados; notificações ao analista; variante para tradings em que o representante vê as operações dos clientes e a própria comissão — https://conexoscloud.com.br/modulos/modulo-follow-up-web/
- **Robôs.** Descobrem carga nova no Siscarga (sugestão: a cada 3 horas), gravam o conhecimento de transporte e avisam o analista; acompanham parametrização e desembaraço da DI, CI, presença de carga, pendências de retirada, mudança de navio ou de previsão, e LI nos anuentes; salvam extratos em PDF no GED; registram DI e LI só com autorização do usuário; atualizam taxas de moedas e índices — https://conexoscloud.com.br/modulos/modulo-robos/
- **Central DUIMP.** Plataforma pronta para a DUIMP, faturamento a partir dela, mais de 70 robôs, integração ao PUCOMEX, apuração automática de tributos e acesso para parceiros terceirizados — https://conexoscloud.com.br/central-duimp/
- **Planilha de Custos.** Estimativa por NCM ou global antes de abrir o processo; aprovada, abre o processo automaticamente; gera proposta comercial; comparação de cenários — https://conexoscloud.com.br/modulos/modulo-planilha-de-custos/
- **Trade Finance.** Contratos de câmbio; fechamento antecipado, à vista ou parcelado; FINIMP, REFINIMP e carta de crédito; hedge; variação cambial integrada à contabilidade; saldos em aberto; contas em moeda estrangeira ligadas às invoices; histórico de cotações com corretoras — https://conexoscloud.com.br/modulos/modulo-trade-finance/
- **NF triangular (venda à ordem).** O pedido marcado como venda à ordem gera duas intenções de faturamento vinculadas (venda e simples remessa); o sistema bloqueia a transmissão da remessa enquanto a nota-mãe não estiver finalizada — https://conexoscloud.com.br/automacao-nota-fiscal-triangular-conexos-cloud/
- **Aplicativo.** Notificação a cada etapa, do licenciamento ao desembaraço; pasta completa do processo (GED); notas fiscais e produtos; comparação de lead time entre etapas; TEC; para clientes, clientes dos clientes e áreas internas (compras, produção, vendas); App Store e Google Play — https://conexoscloud.com.br/aplicativo-para-comercio-exterior/
- **NÃO VERIFICADO:** rateio por item, catálogo de produtos como módulo, LPCO, WhatsApp, conta e ordem e encomenda citadas pelo nome, fluxo de aprovação no aplicativo.

### 1.6 Kestraa

- **Módulos e ideias centrais.** Import Full, Export, PO Management, Shipment Management, Analytics e Payment Documents; gestão por exceção; tracking de carga por item; monitoramento e alertas de eventos; previsão de recebimento desde a colocação do pedido; gestão do risco de ruptura de estoque; custeio automático do produto — https://www.kestraa.com.br/
- **PO Management.** Pedidos de importação de ponta a ponta; previsão dinâmica de recebimento por item; "cockpit de alertas operacionais"; conexão com mais de 100 armadores; colaboração com parceiros — https://www.kestraa.com.br/solucao-kestraa-po-management/
- **Import Full.** Do pedido ao recebimento no destino; status de cada etapa e jornada do contêiner; custos, despesas e impostos; chega aos lançamentos financeiros e contábeis no ERP (SAP e outros); integra armadores, agentes de carga e sistemas da Receita; uso em computador, tablet ou celular — https://www.kestraa.com.br/solucao-kestraa-import-full/
- **Shipment Management.** Do booking à chegada ao destino final; presença de carga e desembaraço; cockpit de alertas — https://www.kestraa.com.br/solucao-kestraa-shipment-management/
- **Payment Documents.** Entrada única de despesas: os prestadores lançam as próprias notas para aprovação; recebimento, aprovação e pagamento num só lugar; monitoramento de despesas e faturamentos atrasados; integração com ERP — https://www.kestraa.com.br/solucao-kestraa-payment-documents/
- **Analytics.** Dashboards, relatórios sob demanda, exportação e análise histórica — https://www.kestraa.com.br/solucao-kestraa-analytics/
- **NÃO VERIFICADO:** telas e campos, câmbio, NF-e, DUIMP, catálogo, LPCO, numerário, IA, etapas do ciclo do pedido.

### 1.7 Gett (Gett Pro e Gett One)

- **Módulos.** Pré-custo de importação, TEC Avançada, Controle de importação, Controle de exportação, Faturamento, Estoque, Pedido de venda nacional, Expedição, Cobrança, Financeiro, Analytics e Catálogo de Produtos; integra ERP, e-commerce, marketplaces e WMS; emite NF-e de importação, inclusive via DUIMP, e importa dados da DI — https://www.gett.com.br/
- **Controle de Importação.** Faturas geradas a partir do pedido; fechamento de câmbio dos valores antecipados e controle de contratos; embarques por status com atualização automática; volumes por embarque e distribuição de produtos entre eles; documentos (couriers); etapas de nacionalização; adiantamentos; despesas e fechamento do processo; relatórios de solicitação de numerário, demonstrativo de numerário/prestação de contas, follow-up, fechamento do desembaraço e free time/demurrage; follow-up por e-mail — https://gett.com.br/modulos/controledeimportacao/
- **Pré-custo.** Simulação por alíquotas de NCM atualizadas diariamente; custo unitário; estudo de viabilidade; PO em PDF, XLS ou HTML enviado ao fornecedor; fatura e desembaraço gerados a partir do pedido; relatórios de custo de nacionalização e memória de cálculo; estoque futuro; cadastros importados por planilha — https://gett.com.br/modulos/pre-custo-de-importacao/
- **Cálculo fiscal e classificação.** II, IPI, PIS, COFINS, ICMS, ICMS-ST e DIFAL; TEC Avançada com NCM, exceções, notas e acordos internacionais — https://www.gett.com.br/
- **Financeiro.** Contas a pagar e a receber normais, recorrentes, parceladas ou ligadas a um embarque; custos de importação lançados automaticamente; conciliação por extrato importado; fluxo de caixa; centros de custo e projetos; DRE; controle do dinheiro próprio e de terceiros; cobrança com boletos e baixa por retorno bancário — https://gett.com.br/modulos/financeiro/ · https://www.gett.com.br/
- **Tradings.** Simulação de custos, controle dos embarques dos clientes, NF de entrada e de saída por conta e ordem; atende também encomenda — https://gett.com.br/trading-companies/
- **Catálogo de Produtos.** Planilhas dinâmicas de atributos, IA para preencher atributos, importação por planilha ou do Gett Pro, logs de validação — https://gett.com.br/modulos/catalogo-de-produtos/
- **Controle financeiro (artigo).** Defende vincular cada despesa ao processo, separar custo previsto do realizado e manter critério consistente de rateio — https://gett.com.br/controle-financeiro-da-importacao/
- **NÃO VERIFICADO:** LPCO, drawback, portal do cliente, aplicativo, transmissão do catálogo ao Portal Único, critério de rateio.

---

## A) Funções consolidadas de um sistema de gestão de importação

† = acréscimo do pesquisador, não visto nos sete sistemas.

- **Planejamento e compra:** cadastro de fornecedor e fabricante; produto com NCM e atributos; solicitação → cotação por link → comparação → PO; proforma; sinal e parcelas; pré-custo por NCM e por fornecedor; checagem de anuência antes do PO; saldo de PO com embarques parciais ou agrupados; previsão de recebimento por item; amostra e inspeção de qualidade†.
- **Embarque e logística:** cotação e comparação de frete; booking; embarque com contêineres, volumes e itens; tracking (ETD/ATD/ETA/ATA, atracação, devolução do vazio); CE-Mercante, AFRMM e bloqueios; free time, demurrage e detention; seguro; transporte porto–armazém†.
- **Documentos:** GED por processo; checklist por etapa†; leitura por IA com revisão humana; auditoria cruzada PO × invoice × packing × BL; histórico; extratos oficiais em PDF; compartilhamento externo.
- **Aduana e licenças:** modalidade (direta, conta e ordem, encomenda) e vínculo adquirente/encomendante; limite e saldo do Radar†; catálogo e operador estrangeiro; LPCO/LI com prazo por órgão; DI e DUIMP (número, registro, canal, exigências, desembaraço, CI); consulta automática ao Portal Único; regimes especiais.
- **Financeiro e câmbio:** numerário (solicitação, adiantamento, saldo, prestação de contas); despesas por processo com aprovação; contrato de câmbio (simulação, VET, saldo, vínculo a invoices); FINIMP e carta de crédito; variação cambial; contas a pagar; conciliação; fluxo de caixa.
- **Custos:** previsto × realizado; rateio por item de frete, seguro, taxas e despesas; custo unitário nacionalizado; memória de cálculo; preço e margem; fechamento do processo.
- **Fiscal:** NF-e de entrada a partir da DI/DUIMP; nota por fornecedor, filhote e complementar; remessa (conta e ordem) e venda (encomenda); IBS/CBS; benefícios; validador; SPED.
- **Recebimento:** agendamento†; conferência por item contra o PO; entrada no estoque com custo; avaria e falta†; devolução do contêiner.
- **Relatórios:** follow-up; lead time por etapa; custo de nacionalização; demurrage; numerário; desempenho de fornecedor e parceiro; exportação Excel/CSV/PDF.
- **Administração:** perfis e permissões; acesso externo (despachante, trading, fornecedor); etapas configuráveis; notificações por e-mail, WhatsApp e sistema; trilha de auditoria; API e webhooks; certificado e-CPF; tabelas (NCM, alíquotas, moedas, portos, incoterms).

---

## B) Importação marítima China → Brasil: etapas, documentos e prazos

| Etapa | Documentos | Prazo típico |
|---|---|---|
| 1. Habilitação e modalidade | Radar; contrato com a trading | * |
| 2. NCM, anuências, pré-custo | ficha do produto, catálogo | dias* |
| 3. Negociação e PO | proforma, PO | 1–3 semanas* |
| 4. Sinal (≈30%) | contrato de câmbio, swift | 1–3 dias* |
| 5. Produção e inspeção | laudo, fotos | 30–45 dias* |
| 6. Booking, embarque e saldo (≈70%) contra cópia do BL | invoice, packing list, BL, apólice | 1–2 semanas* |
| 7. Trânsito | CE-Mercante, LPCO se houver, numerário | 35–45 dias |
| 8. Chegada | presença de carga, AFRMM | 1–3 dias* |
| 9. Registro da DI/DUIMP e tributos | declaração, comprovantes | antes ou logo após atracar |
| 10. Canal e desembaraço | CI | 1–3 dias úteis no verde |
| 11. NF-e de entrada, retirada, transporte | NF-e, CT-e | 1–3 dias* |
| 12. Recebimento e devolução do vazio | conferência | dentro do free time (7–21 dias*) |
| 13. Fechamento | prestação de contas, custo final | até 30 dias* |

\* prática de mercado, NÃO VERIFICADO em fonte.

Com fonte (Guelcos): sinal de 30% e 70% contra cópia do BL; 35–45 dias de trânsito marítimo (5–10 no aéreo); registro da DUIMP antes da atracação; 1–3 dias úteis no canal verde; canais verde, amarelo, vermelho e cinza; cerca de 55–75 dias do pagamento ao desembaraço — https://guelcos.com.br/conteudo/importacao/como-importar-da-china-tudo-o-que-voce-precisa-saber/

Faixas de custo sobre o FOB citadas pela mesma fonte, como ordem de grandeza: frete e seguro 5–15%; II 10–20%; IPI 0–15%; PIS/COFINS perto de 11,75%; ICMS 4–18%; despesas portuárias e de desembaraço 3–6%; despachante 1–2%; total entre 80% e 150% do FOB.

**Direta (CNPJ próprio).** A empresa precisa de Radar: Expressa até US$ 50 mil por semestre, Limitada até US$ 150 mil, Ilimitada acima — https://www.fazcomex.com.br/siscomex/habilitacao-radar-como-habilitar/. Ela fecha o câmbio, contrata o despachante, mantém o catálogo, registra a declaração, paga os tributos e emite a NF-e de entrada. As 13 etapas são dela.

**Conta e ordem.** A trading despacha em nome próprio com dinheiro do adquirente. Antes do registro da declaração, ela anexa o contrato em dossiê no Portal Único e o adquirente registra o vínculo — https://www.gov.br/pt-br/servicos/vincular-importador-ao-adquirente-ou-encomendante. As duas partes precisam de Radar e o vínculo vem antes do início da operação — https://www.remessaonline.com.br/blog/importacao-por-conta-e-ordem/. O que muda: a trading executa as etapas 9 a 11; o numerário vira o fluxo financeiro principal; a empresa recebe nota de remessa e nota de serviço da trading (conhecimento geral, validar com o contador).

**Encomenda.** A trading compra com recursos próprios e revende ao encomendante (mesma página do gov.br). O que muda: a empresa não fecha câmbio nem paga tributos de importação; o custo é o preço da nota de venda; o acompanhamento depende do que a trading informar. O Guelcos cita 3–8% sobre o CIF como remuneração da trading.

**Efeito no modelo de dados.** Empresas com Radar Limitado seguem fora da DUIMP, sem data definida, segundo a Narwal — https://www.narwalsistemas.com.br/blog/duimp-fase-final-desligamento-di-dezembro-2026/. O sistema precisa aceitar DI e DUIMP e separar "importador de registro" de "adquirente/encomendante". O Mainô mostra o mesmo corte no monitoramento: registro, canal e desembaraço só chegam automaticamente para DI — https://www.maino.com.br/funcionalidades/monitoramento-aduaneiro

---

## C) 15 ideias de tela ou função para copiar

1. Colunas do Kanban a partir das visões do Conexos (a embarcar → aguardando chegada → em registro → aguardando CI → faturado → fechado), com etapas editáveis como no Mainô.
2. Cartão com etapa, responsável, BL, DI/DUIMP, canal, ETD, ETA e free time (Mainô), mais semáforo com trava em vermelho (Narwal).
3. Contadores no topo: pendentes, embarques ativos, licenças pendentes, declarações, exigências (Narwal).
4. Cockpit de exceções, só com o que está atrasado ou em risco (Kestraa, Fazcomex).
5. Criar o processo arrastando o PDF do PO, da proforma ou da invoice, com nível de revisão escolhido (Mainô, Narwal).
6. Linha do tempo única de carga e despacho, sem sobrescrever o que foi digitado (Mainô).
7. Free time + tarifa → data de vencimento e demurrage calculada (Mainô, Gett).
8. Alertas com antecedência configurável e contato externo por papel, sem login (Mainô).
9. Numerário: quanto adiantar, extrato e PDF de pago × pendente (Mainô, Gett).
10. Prestador lança a própria despesa para aprovação (Kestraa).
11. Contrato de câmbio com saldo e vínculo a vários processos; documentos exigidos conforme o valor (Mainô).
12. Pré-custo por fornecedor com margem e comparação com a última compra; aprovado, abre PO e processo (Mainô, Gett, Conexos).
13. Quadro de compras com itens do PO alocados em vários processos e recebido × pendente (Mainô).
14. Catálogo em projetos com revisão e histórico por atributo (Mainô) e painel de LPCO com órgão, protocolo e prazo (Narwal).
15. Auditoria cruzada PO × invoice × BL × NCM × pesos, com lista de divergências (TheOper, Fazcomex).
