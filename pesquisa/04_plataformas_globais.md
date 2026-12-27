# Plataformas globais de gestão de importação: telas e fluxos que vale copiar

Data da pesquisa: 27/12/2026. Fontes lidas nessa data: páginas de produto, documentação de API, centrais de ajuda e avaliações (G2, Capterra, GetApp). O que não teve fonte está marcado NÃO VERIFICADO. As seções A a E são síntese e recomendação desta pesquisa; a fonte aparece onde o item vem de uma plataforma.

## Resumo

- As melhores plataformas repetem cinco padrões: o pedido como objeto central, com data contratada e data real em cada marco; o fornecedor atualizando direto no sistema, com prazo para confirmar e registro de cada alteração; gestão por exceção, em que a tela inicial mostra só o que está atrasado ou em risco; documentos e conversa presos ao pedido ou ao embarque; e um relógio de free time por contêiner.
- Modelo de dados que elas sugerem: Pedido, Lote ou Embarque, Contêiner, com marcos, documentos, pagamentos, inspeções e exceções ligados a cada nível.
- Nenhuma fonte lida mostra cálculo dos tributos brasileiros nem os marcos da aduana brasileira. Isso precisa de pesquisa própria.
- Cofactr, Kinaxis e Portcast ficaram fora, como pedido.

## 1. Visibilidade e agenciamento digital

**Flexport.** Melhor referência de fluxo com fornecedor. Ele trabalha dentro da plataforma, tem prazo para confirmar o pedido e pode pedir mudança de data de carga pronta, quantidade e preço, com registro de quem mudou o quê. Há alerta automático de reserva atrasada e de data de carga pronta perdida, e um cartão de aprovação que aponta reserva divergente do pedido em destino, modal e quantidade (https://www.flexport.com/products/order-management/). O painel traz mapa de embarques, lista de tarefas por urgência, favoritos (Watchlist), área de exceções, calendário de chegadas por armazém, filtros por status, data, exceção, modal e responsável, e etiqueta de prioridade (https://www.flexport.com/blog/introducing-the-flexport-platform-experience-2-0-your-launchpad-for-greater/). Mensagens por embarque têm tradução em 11 idiomas (https://www.flexport.com/products/flexport-platform/). A central de ajuda lista cerca de 30 tipos de exceção (https://support.portal.flexport.com/hc/en-us/articles/16683537467415-Exception-Types-Tasks-and-Problems). A API expõe 13 posições de status e datas estimada e real para partida, chegada, coleta e entrega (https://apidocs.flexport.com/v3/tag/Shipment). Capterra: 3,4 de 5 em 21 avaliações; elogios ao painel visual e aos alertas de marco, críticas a atendimento, status desatualizado e envio manual de documentos (https://capterra.com/p/159808/Flexport/).

**Zencargo.** Visão por SKU, ETA por IA e painel único de exceções (https://zencargo.com/platform). Os guias mostram o que o fornecedor faz: dividir o pedido em lotes, atualizar quantidade e data de carga pronta, feed de atividade e chat por pedido e por embarque, envio de documentos (https://help.zencargo.com/en/collections/3821269-platform-how-to-guides-new). O fornecedor pede a reserva e o importador aprova em duas etapas; ao atualizar um marco, o fornecedor informa o motivo do atraso (https://www.zencargo.com/resources/understanding-the-why-behind-delays-with-our-platform/). O assistente Luca cobra fornecedores em vários idiomas, registra as respostas e lê documentos com conferência humana antes de gravar (https://www.zencargo.com/luca-supply-chain-copilot/).

**Beacon.** Uma tabela viva com pedidos, contêineres, faturas, documentos e comentários, colunas personalizadas e gasto estimado contra gasto real (https://www.beacon.com/solutions/live-visibility). Seis marcos por contêiner e relatório de desvio de ETA por mês, armador e agente (https://www.beacon.com/container-tracking). Alertas de mudança de ETA, atraso, chegada e contêiner parado três dias ou mais no cais, com resumo diário ou semanal por e-mail ou no aplicativo (https://www.beacon.com/solutions/automated-alerts). Mede o fornecedor comparando a data de carga pronta do pedido com a data real, e um quadro compartilhado (Live Board) dá a cada fornecedor a visão dos embarques dele (https://www.beacon.com/solutions/supplier-performance). Preço não publicado (https://beacon.com/pricing).

**Forto.** Cotação e reserva com tarifa negociada ou spot, notificações configuráveis na plataforma ou por e-mail, documentos e faturas em um lugar, relatórios com emissões e mais de 30 marcos via API (https://forto.com/en/solutions/platform/). Gestão de pedidos por SKU: NÃO VERIFICADO.

**project44.** ETA preditiva até a descarga, busca por embarque, pedido e SKU e leitura de documentos por IA (https://www.project44.com/platform/visibility/ocean/). No terminal, acompanha retenções, liberação aduaneira, disponibilidade para retirada e último dia livre, e calcula demurrage e detention a partir dos contratos do cliente (https://www.project44.com/platform/visibility/ports-terminals). A regra do relógio: período livre e depois faixas de diária crescente; demurrage até a saída do terminal, detention da saída até a devolução do vazio (https://developers.project44.com/guides/shippers/visibility/ocean/detention-and-demurrage-optimization/overview). Em março de 2026 lançou um agente que detecta risco de rolagem em transbordo, consulta armadores e deixa a decisão com o analista (https://www.project44.com/press-releases/project44-launches-ai-ocean-exceptions-agent-to-autonomously-resolve-rolled-container-disruptions).

**FourKites.** Painéis de exceção para contêineres que já pagam ou vão pagar demurrage e detention, alertas de rota alterada e de permanência, estimativa do impacto financeiro para priorizar a carga mais cara e central de documentos com alertas (https://www.ajot.com/news/fourkites-releases-powerful-new-capabilities-to-manage-runaway-demurrage-and-detention-fees).

**Shippeo.** Marcos padronizados entre modais e conferência da fatura de frete contra os eventos reais (https://shippeo.com/platform-overview). O módulo de demurrage e detention filtra por armador, porto e etiqueta e mostra a proporção de dias livres estourados e a média de dias em cobrança (https://shippeo.com/platform/products/detention-demurrage).

**Freightos e WebCargo.** No marketplace o importador informa origem, destino, carga e mercadoria, compara preço, prazo de trânsito, modal e nota do agente, reserva e acompanha documentos e mensagens no painel (https://www.freightos.com/marketplace/). GetApp: 4,3 de 5 em 54 avaliações; um avaliador relata três faturas por embarque: reserva, desembaraço e extras como demurrage (https://www.getapp.com/transportation-logistics-software/a/freightos). WebCargo virou Freightos for Forwarders, feito para agentes de carga e não para importadores (https://www.freightos.com/forwarders/).

**CargoWise, visão do importador.** O portal Neo é o que o agente de carga oferece ao cliente: rastreio com mapa e filtros, conversa por embarque, cotação e reserva, declarações, faturas e extratos; o módulo Order Manager trata exceções e aprovações (https://cargowise.com/solutions/cargowise-neo).

## 2. Gestão de pedidos e colaboração com fornecedores

**Anvyl, hoje Sage Supply Chain Intelligence.** O endereço anvyl.com leva ao site da Sage e o perfil no G2 tem o novo nome (https://www.g2.com/products/anvyl/features). Marcos personalizáveis do pedido até o armazém, lembretes automáticos de confirmação, mensagens e arquivos em espaço compartilhado, trilha de auditoria, nota do fornecedor, previsão de lead time, alerta de pedido em risco e pedido de cotação (https://www.sage.com/en-us/products/supply-chain-intelligence/). G2: 4,6 de 5 em 44 avaliações, planos a partir de US$ 500 por mês (https://www.g2.com/products/anvyl/reviews).

**SourceDay.** O fornecedor confirma o pedido ou propõe mudança de preço, quantidade ou data; o comprador aprova ou recusa. Avisos destacam pedidos não confirmados, atrasados ou perto de atrasar. A nota do fornecedor usa variação de preço, pontualidade e tempo de resposta. Arquivos ficam presos à linha do pedido, ao SKU ou ao fornecedor (https://sourceday.com/wp-content/uploads/2024/02/PO-Datasheet-jan2024.pdf). O painel agrupa pedidos em Pending, Risks, Late, In Progress e Completed (https://support.sourceday.com/hc/en-us/articles/38488132805268-Introduction-to-SourceDay-for-buyers).

**Infor Nexus.** Negociação de datas, quantidades e termos em vários pedidos de uma vez, com aprovação por regra; marcos de produção informados pelo fornecedor com alerta de atraso; plano de embalagem e embarque; aplicativo de qualidade na origem (https://www.infor.com/products/supply-chain-management/supply-management). O Control Center traz ETA preditiva e alerta de permanência em porto (https://infor.com/solutions/scm/visibility). Porte de grande empresa.

**Inspectorio, produção.** Modelos de cronograma por categoria, fábrica e tipo de pedido, motivo de atraso gravado como código de causa e aviso ao responsável antes de o prazo estourar (https://www.inspectorio.com/platform/production).

**Topo Solutions.** Plataforma de baixo código que cobre compra, desenvolvimento, pedido, produção, qualidade e conformidade (https://appsource.microsoft.com/en-us/product/web-apps/toposolutionslimited1677469700768.toposolutions1), com gestor de tarefas e aplicativo que funciona sem conexão (https://apps.apple.com/us/app/id863026259). Caminho crítico e aprovação de amostra: NÃO VERIFICADO.

**Pietra.** Busca de fornecedor com filtros de local, preço de amostra, pedido mínimo e capacidade; perfil com prazos e avaliações (https://help.pietrastudio.com/en/articles/10659041-quick-start-guide-how-to-source-products). Conversas, pedidos e códigos de rastreio em um lugar e pedido de proposta para mais de 1.300 fábricas (http://www.pietrastudio.com/platform/sourcing-and-production/products). Etapas de amostra e de produção: NÃO VERIFICADO.

**Sourcify.** Fábricas pré-avaliadas disputam o projeto; o comprador acompanha a produção, conversa, aprova a amostra e paga a fatura de produção e o saldo (https://www.sourcify.com/about-us/amp/). Demais detalhes: NÃO VERIFICADO.

**Referência extra, Settle.** Melhor modelo de marco encontrado: cada marco tem data contratada e data real, e o status sai sozinho (Planned, Reached, Delayed by N days, No actual date) (https://help.settle.com/en/articles/11582746-tracking-milestones-on-purchase-orders-and-work-orders).

## 3. Qualidade e inspeção

**QIMA.** Inspeções de início de produção, durante a produção, pré-embarque e carregamento do contêiner; amostragem ANSI/ASQ Z1.4; inspetor na fábrica em até 48 horas; relatório no mesmo dia com foto de cada defeito, resultado por item e resultado geral; preço não publicado (https://www.qima.com/consumer-products/product-inspections). A calculadora AQL pede quantidade, nível e limite por classe de defeito e devolve amostra e pontos de aceite e rejeição. Exemplo: lote de 4.000, nível II, AQL 2,5 dá amostra de 200 e aprova com até 10 defeitos maiores (https://www.qima.com/aql). O aplicativo reserva e paga, mostra calendário de inspeções, deixa aprovar ou rejeitar o embarque e traz painel com taxa de rejeição e nota do fornecedor (https://www.qima.com/mobile). O QIMAone tem construtor de checklist, ação corretiva com prazo e decisão de aprovar, rejeitar ou reagendar (https://www.qima.com/qimaone/features); GetApp 4,6 de 5 em 28 avaliações (https://www.getapp.com/operations-management-software/a/qimaone/reviews/).

**Inspectorio, qualidade.** O fornecedor agenda a inspeção a partir do pedido sincronizado; a inspeção guiada no celular grava foto, local e hora; o relatório sai ao fechar; há sugestão de ação corretiva, programa de autoinspeção e nota de risco da fábrica (https://inspectorio.com/platform/quality/). G2: 4,9 de 5 em 11 avaliações (https://www.g2.com/products/inspectorio/reviews).

**V-Trust.** US$ 268 por homem-dia com tudo incluído; pré-embarque com produção concluída e 80% embalado; padrão nível II, AQL 2,5 e 4,0; relatório em 24 horas (https://www.v-trust.com/QualityControl/PreShipmentInspection.aspx). Reserva com três dias de antecedência, pagamento antecipado, mais de 2.500 checklists e arquivo ordenado por fornecedor, pedido ou data (https://eng.v-trust.com/en/how-to-start).

**Pro QC.** Sem reserva de autoatendimento: gerente de conta, formulário enviado à fábrica, resultado informado à fábrica antes de o inspetor sair e relatório revisado por supervisor em 24 horas. Resultado retido ou rejeitado exige instrução do cliente (https://proqc.com/services/process/).

## 4. Sourcing

**Alibaba.** No pedido de cotação o comprador informa especificação, quantidade, termos de entrega e faixa de preço; recebe até 15 cotações, em média em seis horas, numa página de comparação (https://reads.alibaba.com/?p=114372). O selo Verified Supplier vem de SGS, TÜV Rheinland ou Intertek, com visita à fábrica e relatório para baixar no perfil (https://reads.alibaba.com/how-are-alibaba-com-suppliers-verified). No Trade Assurance o pagamento fica retido até a confirmação do recebimento e o reembolso pode ser pedido antes do embarque ou até 60 dias após a entrega; só vale conversa e pagamento dentro da plataforma (https://reads.alibaba.com/stay-on-platform-stay-protected-a-practical-guide-to-secure-your-trading-on-alibaba-com/). Um blog do próprio Alibaba cita 15 dias para reclamação de qualidade, então o prazo deve ser conferido em cada contrato (https://seller.alibaba.com/blogs/2026/southeast-asia/b2b-trade/trade-assurance-complete-guide-alibaba-secure-payment).

**Global Sources.** Verificação por agentes independentes com auditoria presencial, níveis Premier, Super, Advanced, Standard e Exhibitor, perfil com escopo da verificação e relatórios (https://www.globalsources.com/knowledge/what-is-a-verified-supplier-on-globalsources-com/) e comparação lado a lado (https://www.globalsources.com/knowledge/how-to-buy-and-source-from-global-sources-a-comprehensive-guide). Fluxo de pedido de cotação: NÃO VERIFICADO.

**Made-in-China.** Audited Supplier com SGS, Bureau Veritas, TÜV Rheinland e CTI; relatório gratuito em oito blocos: dados gerais, exportação, produção, serviço, qualidade, pesquisa e desenvolvimento, finanças e sustentabilidade (https://insights.made-in-china.com/Audited-Suppliers-on-Made-in-China-com_uaRGErPcWxHD.html).

**Jungle Scout.** Base de registros de importação dos EUA com busca por produto, empresa, fornecedor ou ASIN; mostra total de embarques, principais clientes, gráfico mensal e tabela com data, cliente, descrição, código HS, peso e quantidade (https://support.junglescout.com/hc/en-us/articles/360019317034). O Supplier Tracker cria um grupo por produto e uma ficha com contatos, cotações, amostras, pedidos e notas (https://support.junglescout.com/hc/en-us/articles/360020394834).

**ImportYeti.** Conhecimentos de embarque marítimo dos EUA, com variantes de nome unidas na mesma empresa (https://www.importyeti.com/features/how-it-works). Capterra: 4,9 de 5 em 217 avaliações; limites apontados: só importação marítima dos EUA e fornecedor duplicado (https://www.capterra.com/p/10006176/ImportYeti/reviews/).

## 5. Custo total de importação

**Zonos.** Calcula com preço do item, frete e destino; o código HS é opcional e melhora a precisão; a saída vem em impostos, tarifas e taxas; 217 países (https://zonos.com/docs/supply-chain/landed-cost/get-started). O Classify devolve código de seis dígitos ou nacional, nota de confiança e até cinco alternativas, um a um ou em lote (https://zonos.com/docs/supply-chain/classify/features).

**Avalara.** Calcula tarifas e impostos de importação com código HS de 6 ou 10 dígitos, ou estima a partir da descrição; a classificação tarifária é produto separado (https://www.avalara.com/us/en/products/global-commerce-offerings/avatax-cross-border.html).

**SimplyDuty.** Calculadora, consulta de código HS e de alíquota, API e cinco cálculos grátis por dia (https://www.test.simplyduty.com/). Campos e cobertura do Brasil: NÃO VERIFICADO.

**Freightos.** Fórmula por unidade: custo unitário mais frete rateado mais imposto. No exemplo, US$ 55 viram US$ 58 com três dias de retenção na alfândega (https://www.freightos.com/freight-resources/understanding-landed-cost-and-profitability/).

**Flexport.** O Tariff Simulator pede código HTS (tabela dos EUA), valor, origem e modal e devolve a alíquota por tipo de tarifa e o custo linha a linha; a versão Pro compara países e avisa por e-mail quando a alíquota muda (https://www.flexport.com/tariff-sim/). Relatório de custo total por SKU dentro da plataforma: NÃO VERIFICADO.

## A) Marcos de um pedido internacional

Chaves de fonte usadas em A, B e C:
FX = https://apidocs.flexport.com/v3/tag/Milestones · FXE = https://support.portal.flexport.com/hc/en-us/articles/16683537467415-Exception-Types-Tasks-and-Problems · FXO = https://www.flexport.com/products/order-management/ · BC = https://www.beacon.com/container-tracking · BCA = https://www.beacon.com/solutions/automated-alerts · P44 = https://developers.project44.com/guides/shippers/visibility/ocean/extended-ocean-vis · PDD = https://developers.project44.com/guides/shippers/visibility/ocean/detention-and-demurrage-optimization/overview · T49 = https://terminal49.com/docs/api-docs/webhooks/event-catalog.md · VZ = https://docs.vizionapi.com/docs/standardized-milestones · ST = https://help.settle.com/en/articles/11582746-tracking-milestones-on-purchase-orders-and-work-orders · SD = https://sourceday.com/wp-content/uploads/2024/02/PO-Datasheet-jan2024.pdf · SO = https://www.sourcify.com/about-us/amp/ · QI = https://www.qima.com/consumer-products/product-inspections · QO = https://www.qima.com/qimaone/features · ZC = https://www.zencargo.com/resources/understanding-the-why-behind-delays-with-our-platform/ · SH = https://shippeo.com/platform/products/detention-demurrage · NS = https://www.netsuite.com/portal/resource/articles/erp/supply-chain-kpis-metrics.shtml · FR = https://www.freightos.com/freight-resources/understanding-landed-cost-and-profitability/. T49, VZ, ST e NS são referências extras, fora da lista de plataformas.

Pedido e produção
1. PO Issued: pedido emitido (ST)
2. PO Acknowledged: pedido confirmado pelo fornecedor (ST, FX, SD)
3. Sample Approved: amostra aprovada (SO)
4. Production Invoice Paid: sinal pago (SO)
5. Production Started: produção iniciada (ST)
6. During Production Inspection: inspeção durante a produção (QI)
7. Pre-Shipment Inspection: inspeção pré-embarque (QI)
8. Cargo Ready: carga pronta (ST, FX)
9. Balance Paid: saldo pago (SO)

Reserva e origem
10. Booking Requested / Approved: reserva solicitada e aprovada (ZC, FXO)
11. Schedule Confirmed: programação de embarque confirmada (FX)
12. Gate Out Empty: contêiner vazio retirado (P44, T49)
13. Container Loading Check: carregamento do contêiner conferido (QI)
14. Gate In Full: contêiner cheio entregue no porto de origem (BC, P44)
15. Loaded on Vessel: embarcado no navio (BC, FX, T49)
16. Vessel Departed (ATD): navio partiu (FX, BC, T49)
17. House Bill of Lading Issued / Released: conhecimento de embarque emitido e liberado (P44, FXE)

Trânsito
18. Transshipment Arrived / Discharged / Loaded / Departed: chegada, descarga, embarque e partida no transbordo (T49)
19. ETA Updated: previsão de chegada atualizada (FX, T49)

Destino
20. Vessel Arrived (ATA) / Berthed: navio chegou e atracou (FX, T49)
21. Discharged: contêiner descarregado (BC, T49)
22. Import Filing Filed: declaração de importação registrada (FX)
23. Customs Hold / Hold Released: retenção aduaneira e liberação da retenção (VZ, FXE)
24. Customs Clearance: desembaraço aduaneiro (P44, VZ)
25. Available for Pickup: disponível para retirada (T49, FX, P44)
26. Last Free Day: último dia livre (T49, FX)
27. Gate Out Full: contêiner cheio saiu do terminal (BC, T49)
28. Delivery Appointment Scheduled: entrega agendada (FX)
29. Out for Delivery: saiu para entrega (FX)
30. Delivered in Full: entregue por completo (FX, P44)
31. Empty Returned: contêiner vazio devolvido (FX, T49, P44)
32. Arrived / Goods Received: mercadoria recebida e conferida no armazém (ST)
33. PO Complete: pedido encerrado (ST)

Os marcos da aduana brasileira (licença de importação, registro da declaração, canal de conferência, desembaraço, recolhimento do ICMS) não aparecem nas plataformas globais. NÃO VERIFICADO nesta pesquisa; devem entrar como marcos próprios entre o 21 e o 27.

## B) Exceções e alertas

Fornecedor e produção
1. Pedido não confirmado no prazo (FXO, SD)
2. Fornecedor pediu mudança de data, quantidade ou preço e aguarda aprovação (FXO, SD)
3. Data de carga pronta não confirmada, alterada ou perdida (FXE, FXO)
4. Marco de produção em risco ou atrasado, com motivo (https://www.inspectorio.com/platform/production)
5. Reserva atrasada em relação à data de carga pronta (FXO)
6. Reserva diverge do pedido em destino, modal ou quantidade (FXO)

Qualidade e quantidade
7. Inspeção reprovada ou pendente de decisão: aprovar, rejeitar ou reagendar (QO)
8. Ação corretiva com prazo vencido (QO)
9. Falta ou sobra de carga recebida na origem (FX)
10. Mercadoria danificada no recebimento (FXE)

Documentos e pagamento
11. Fatura comercial ou packing list faltando (FXE)
12. Revisão exigida: consignatário ou embarcador ausente, pouco claro ou divergente (FXE)
13. Documento aduaneiro faltando ou classificação fiscal pendente (FXE)
14. Documentos do fornecedor atrasados; entrada tardia no terminal (FX)
15. Liberação do conhecimento de embarque pendente, em geral à espera do pagamento ao fornecedor (FXE)
16. Pagamento atrasado, falho ou com vencimento alterado (FXE, FX)

Transporte
17. Previsão de partida ou de chegada alterada; atraso (BCA, FX, T49)
18. Carga rolada para outro navio (FXE, FX)
19. Atraso em transbordo (FX, VZ)
20. Navio atrasado por congestionamento, problema mecânico ou mudança de escala; atraso por clima (FX)
21. Rota alterada pelo armador ou terminal de destino alterado (FX, T49)

Destino
22. Retenção aduaneira, exame ou raio X; retenção pelo armador ou pelo terminal (FXE, VZ)
23. Free time prestes a expirar ou expirado; último dia livre mudou (FX, T49)
24. Contêiner parado três dias ou mais no cais (BCA)
25. Demurrage ou detention acumulando, com custo estimado (PDD, https://www.ajot.com/news/fourkites-releases-powerful-new-capabilities-to-manage-runaway-demurrage-and-detention-fees)
26. Contêiner vazio não devolvido (FXE)
27. Agendamento de entrega pendente, alterado ou sem vaga; atraso do caminhão; espera cobrada (FXE)
28. Embarque dividido ou pedido atendido em parte (FX, ZC)

Padrão de entrega dos alertas: no aplicativo e por e-mail, com resumo diário ou semanal por pessoa (BCA) e lista de tarefas ordenada por urgência (https://www.flexport.com/blog/introducing-the-flexport-platform-experience-2-0-your-launchpad-for-greater/).

## C) Indicadores e fórmulas

1. Lead time total = data de recebimento no armazém − data de emissão do pedido (NS).
2. Lead time por etapa = data real do marco seguinte − data real do marco anterior; mostrar média e pior caso (derivado das datas por marco de ST).
3. Pontualidade do fornecedor = pedidos com carga pronta real até a data contratada ÷ pedidos com carga pronta no período × 100 (https://www.beacon.com/solutions/supplier-performance).
4. Atraso médio do fornecedor = média de (carga pronta real − carga pronta contratada), em dias, nos pedidos atrasados (mesma fonte).
5. Tempo de confirmação = data de confirmação − data de emissão do pedido (SD).
6. Taxa de alteração de pedido = pedidos com mudança de data, quantidade ou preço ÷ pedidos emitidos × 100 (derivado de FXO e SD).
7. OTIF = pedidos entregues no prazo e completos ÷ pedidos entregues × 100 (NS, SD).
8. Taxa de reprovação em inspeção = inspeções reprovadas ÷ inspeções realizadas × 100 (https://www.qima.com/mobile).
9. Taxa de defeitos = unidades com defeito ÷ unidades amostradas × 100, por classe crítico, maior e menor (https://www.qima.com/aql).
10. Aprovação na primeira inspeção = lotes aprovados na primeira inspeção ÷ lotes inspecionados × 100 (derivado).
11. Dias de trânsito = chegada real − partida real (https://apidocs.flexport.com/v3/tag/Shipment).
12. Desvio de ETA = chegada real − primeira ETA, em dias; pontualidade de chegada = embarques dentro da tolerância ÷ embarques × 100 (BC).
13. Taxa de rolagem = contêineres rolados ÷ contêineres embarcados × 100 (derivado de FX).
14. Permanência no porto = saída do terminal − descarga, em dias (derivado dos marcos de BC e T49).
15. Tempo de desembaraço = data do desembaraço − data de registro da declaração (derivado de FX e P44).
16. Uso do free time = dias usados ÷ dias livres × 100; estouro = contêineres além do free time ÷ contêineres × 100 (SH).
17. Custo de demurrage e detention = soma de (dias em cada faixa após o período livre × diária da faixa) (PDD).
18. Custo total por unidade = (produto + frete + seguro + impostos e taxas + despesas de destino + inspeção) ÷ unidades recebidas (FR).
19. Previsto contra realizado = (custo real − custo previsto) ÷ custo previsto × 100, por pedido e por rubrica (https://www.beacon.com/solutions/live-visibility).
20. Variação de preço de compra = (preço pago − preço de referência) × quantidade (SD).
21. Frete por unidade = frete total ÷ unidades (NS).
22. Acerto da fatura de frete = faturas corretas ÷ faturas recebidas × 100 (NS).
23. Documentação em dia = embarques com todos os documentos corretos no prazo ÷ embarques × 100 (NS).
24. Exceções abertas por tipo e por idade; tempo médio de resolução = fechamento − abertura (derivado).

## D) 25 ideias para o nosso sistema, em ordem de valor

1. Quadro Kanban de importações com dez colunas e cartão com próxima data e cor de prazo. É a tela inicial.
2. Marcos com data contratada e data real, status calculado sozinho: previsto, cumprido, atrasado N dias, sem data real (Settle).
3. Caixa "precisa de mim hoje": exceções e tarefas ordenadas por urgência, com dono e prazo (Flexport, SourceDay).
4. Checklist de documentos por embarque (fatura, packing list, conhecimento, certificado de origem), com alerta de faltante e bloqueio de avanço (Flexport).
5. Calculadora de custo total por unidade com cenário previsto na cotação e fechamento com o custo real, mostrando a variação por rubrica (Freightos, Beacon).
6. Ficha do fornecedor com selo de verificação, certificadora, relatório de auditoria anexado e histórico de pedidos (Alibaba, Made-in-China, Global Sources).
7. Comparador de cotações lado a lado: preço, pedido mínimo, prazo, custo de amostra, termos e custo total estimado (Alibaba, Jungle Scout).
8. Conversa e arquivos presos ao pedido, com tradução automática e histórico que nunca se perde (Flexport, Zencargo).
9. Cronograma de pagamentos (sinal, saldo, frete, impostos) com alerta de vencimento e aviso de que a liberação do conhecimento depende do saldo (Flexport).
10. Aprovação de amostra com fotos, versão e parecer, obrigatória antes de liberar a produção (Sourcify, Jungle Scout).
11. Agendamento de inspeção a partir do pedido, com calculadora AQL embutida e regra de marcar com produção concluída e 80% embalado (QIMA, V-Trust).
12. Registro do relatório de inspeção com decisão de aprovar, rejeitar ou reinspecionar; rejeição trava o pagamento do saldo e a reserva (QIMAone, Pro QC).
13. Link para o fornecedor confirmar o pedido e atualizar marcos sem criar conta complexa (Settle, Beacon).
14. Prazo de confirmação do pedido com lembrete automático ao fornecedor no idioma dele (Flexport, Sage, Zencargo).
15. Pedido de alteração do fornecedor (data, quantidade, preço) com aprovação e registro de quem mudou o quê (Flexport, SourceDay).
16. Rastreio de contêiner por número, com marcos preenchidos por API de rastreio (Beacon, Terminal49).
17. Relógio de free time por contêiner: contagem regressiva, último dia livre e custo estimado por faixa de diária (project44, FourKites).
18. Resumo diário por e-mail com o que mudou em 24 horas: ETA, atrasos, chegadas, contêiner parado (Beacon).
19. Motivo de atraso obrigatório, escolhido em lista fechada, para medir causas depois (Inspectorio, Zencargo, Flexport).
20. Divisão do pedido em lotes e embarques parciais, cada um com seus marcos (Zencargo, Settle).
21. Conferência cruzada de pedido, fatura e packing list (quantidade, valor, consignatário), abrindo exceção quando diverge (Flexport).
22. Nota do fornecedor com pontualidade, atraso médio, reprovação em inspeção e tempo de resposta (SourceDay, Beacon, QIMA).
23. Leitura automática de fatura, packing list e conhecimento, com conferência humana antes de gravar (Zencargo, Beacon, project44).
24. Nota de risco por pedido: fornecedor novo, sem auditoria, sem inspeção marcada, pagamento fora de plataforma protegida, rota com transbordo (Inspectorio, Alibaba, project44).
25. Visões em lista, calendário, linha do tempo e mapa sobre os mesmos dados, mais lista de favoritos (Flexport, CargoWise Neo).

## E) Padrões de uso para o Kanban logístico

- **Colunas.** Fluxo curto e ordenado, com contagem e soma no cabeçalho (saasui: https://www.saasui.design/blog/saas-kanban-board-ux-patterns). Proposta: Cotação, Amostra, Pedido confirmado, Produção, Inspeção, Reserva e embarque, Em trânsito, Porto e desembaraço, Entrega, Encerrado. O marco atual aparece dentro do cartão, para não virar 30 colunas. Estados de espera ficam visíveis (https://businessmap.io/blog/kanban-best-practices).
- **Limites.** Contagem contra o máximo no cabeçalho, com aviso discreto ao estourar (saasui). Em logística o limite funciona como alerta de gargalo, por exemplo em Porto e desembaraço, e não como bloqueio. A Atlassian recomenda começar com um limite por coluna e ajustar pelo fluxo observado (https://www.atlassian.com/agile/kanban/boards).
- **Raias.** Por classe de serviço: urgente, data fixa e normal (https://businessmap.io/kanban-resources/kanban-software/kanban-swimlanes). Alternativas por fornecedor, país ou modal, com raias recolhíveis e vazias ocultas.
- **Cartão.** Pedido e produto, fornecedor, marco atual, próxima data com dias restantes, responsável, selo de exceção e ícones de documentos, inspeção e pagamento. O resto vai para o detalhe. Etiqueta de prioridade e referências livres como no Flexport.
- **Cores de prazo.** Verde no prazo, amarelo perto do vencimento, vermelho vencido, com parcimônia para o vermelho significar algo. Cartão sem atualização ganha marca de parado há X dias; o Shortcut desbota o cartão com 1, 2 e 4 semanas sem atividade (https://www.shortcut.com/help/fields-and-features/card-aging/).
- **Bloqueio.** Cartão bloqueado mostra o motivo no próprio quadro (Businessmap).
- **Arrastar com validação.** Destacar colunas válidas, mostrar onde o cartão vai cair, gravar na hora e devolver o cartão com explicação se a regra falhar; oferecer também a ação mover para, pelo teclado (saasui). Regras por coluna, escritas: sem amostra aprovada e sinal pago não entra em Produção; sem inspeção aprovada não entra em Reserva e embarque; ao soltar, pedir a data real do marco.
- **Visões alternativas.** Quadro e lista são duas lentes sobre o mesmo dado, com filtros e busca compartilhados (saasui). Lista com colunas personalizadas (Beacon), calendário de chegadas por armazém e mapa de rotas com exceções (Flexport), linha do tempo por pedido.
- **Métricas do quadro.** Lead time, tempo por coluna e vazão semanal (Atlassian, Businessmap).

## Pontos NÃO VERIFICADO

Forto por SKU; caminho crítico do Topo; etapas de amostra e produção do Pietra e do Sourcify; pedido de cotação do Global Sources; campos do SimplyDuty e cobertura do Brasil; custo total por SKU no Flexport; preço do QIMA e do Beacon; marcos e tributos da importação brasileira. Sites de avaliação mostraram nota e contagem, mas quase nenhum texto de avaliador sem login.
