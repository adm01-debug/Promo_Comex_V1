# Pesquisa 03 — Plataformas de dados de comércio exterior

Pesquisa feita em 27/12/2026. Fonte: páginas públicas e documentação dos fornecedores; o que não foi confirmado está marcado como NÃO VERIFICADO.

**O que muda decisão:** para o Brasil, Volza entrega dado-espelho (BLs de outros países) e ImportGenius não lista o país; nenhuma das duas mostra China→concorrente brasileiro. As fontes com origem declarada são marítimas: Datamar (manifestos de armadores) e Panjiva. Nenhuma plataforma publica método para separar fábrica de trading. A 52wmb não estava na lista e não foi pesquisada. A URL da fonte vai ao lado de cada afirmação.

Convenções deste arquivo: "segundo o fornecedor" = afirmação de marketing não checada por terceiro; "leitura minha" ou "inferência minha" = conclusão do pesquisador, não está na fonte.

---

## 1. Plataformas

### Volza

- Busca por produto/HSN ou por empresa, com filtros de HS; o site recomenda buscar por código HSN em vez de nome de produto. Company Profiler com histórico de embarques, principais compradores e categorias (https://www.volza.com/global-trade-data/united-states-export-trade-data/).
- Busca com sugestão automática, múltiplos produtos e múltiplos HS na mesma consulta, "junk removal", 30 dashboards prontos e tabelas dinâmicas; cobertura anunciada de 209+ países (https://www.sourceforge.net/software/product/Volza).
- Planos anuais: Free (US$ 0), Startup (US$ 1.500, 2 usuários, 6.000 buscas, 360 mil créditos de download sem acúmulo, 75 workspaces, limite de 300 mil embarques, alertas por e-mail), SME (US$ 4.500, 1,04 milhão de créditos, 300 workspaces, CRM) e Corporate (US$ 9.600, 2,4 milhões de créditos, 600 workspaces). Um crédito de download nem sempre equivale a um registro. A API é produto à parte, cobrado por uso (https://volza.com/pricing/).
- Tipos de base por país, segundo a tabela de planos: "detailed", "mirror" e "one-side". No plano Startup: 15 países de exportação e 16 de importação com dado detalhado; 143 e 138 com dado-espelho (https://volza.com/pricing/).
- O concorrente ImportGenius afirma que a Volza usa sistema de pontos, com alguns países custando 10 pontos por embarque, e atualização mensal com atraso de 45–60 dias em alguns países — afirmação de concorrente (https://www.importgenius.com/comparison/volza).
- Grafo de rede: NÃO VERIFICADO. Deduplicação de nomes: NÃO VERIFICADO.
- **Brasil:** os registros são descritos como reportados por outros países que não o Brasil (dado-espelho de BLs globais), com atualização mensal. A página tem contagens que não batem entre si (15,7 milhões de importações num trecho, 69,7 milhões em outro) (https://www.volza.com/global-trade-data/brazil-export-import-trade-data/).

### Trademo

- A API de embarques filtra por shipper, consignee, países, portos, palavra-chave de produto, HS e período, com paginação e ordenação (https://trademo.com/apis/global-trade-shipments-api).
- O perfil de empresa via API devolve: identificação e endereço; países de origem com participação; parceiros comerciais com volume e participação; HS de 6 dígitos com participação; portos; palavras-chave de produto; contagem, peso e valor totais; peso médio por embarque e por mês; subsidiárias e dados da controladora (https://trademo.com/apis/global-buyer-supplier-profile-api).
- Mapa de cadeia em N camadas a partir de uma empresa "tier zero"; cada elo traz valor comercializado, HS, primeiro e último mês de comércio. Parâmetros: número de camadas, número de parceiros imediatos, capítulos HS e período (https://trademo.com/apis/nth-tier-supply-chain-mapping-api).
- O fornecedor anuncia 3 bilhões+ de registros, 15 milhões+ de perfis, resolução de entidades por ML, perfis enriquecidos (descrição, domínio, funcionários, setor, receita, concorrentes), API, integrações de CRM e conector MCP "Hermes" (https://trademo.com/intel/compare/panjiva).
- O concorrente ImportGenius afirma que downloads e contatos na Trademo consomem créditos de custo variável — afirmação de concorrente (https://www.importgenius.com/comparison/trademo).
- Alertas e limites numéricos de exportação: NÃO VERIFICADO.
- **Brasil:** dados de 2021 em diante, "30+ data points" por embarque, 100 mil+ compradores/fornecedores, 150 mil+ embarques novos por mês; o fornecedor diz enriquecer HS e valor faltantes, isto é, parte dos valores é preenchida pela plataforma (https://www.trademo.com/intel/trade-data/brazil).

### Tendata

- Análise de tendência por empresa, produto, transportadora, porto, país e modal; mais de 10 filtros para montar relatórios. O cadastro de empresa inclui nome, endereço, contato, tipo de negócio, receita, funcionários e subsidiárias. A plataforma diz observar e alertar sobre relações comerciais e avisar chegadas e partidas de embarques (https://www.tendata.com/special/ads/platform.html).
- Perfil de cliente com volume de compra, frequência, histórico de fornecedores, ciclo de compra e principais produtos; contatos de decisores; monitoramento de atividade de clientes (https://www.tendata.com/solutions/channel).
- Monitoramento de concorrentes: mercados, clientes principais, volumes, tendência de preço e frequência, com filtros por categoria, HS, mercado de destino, país e porto (https://www.tendata.com/blogs/provider/11106.html).
- Módulos do iTrader: T-info (monitoramento), T-discovery (prospecção), T-Insight (análises) e My Tendata (contas principal e subcontas) (https://slashdot.org/software/p/Tendata-iTrader/).
- A página de IA cita "Abnormal Signal Alerts", "Business Connections" e dados aduaneiros de 228 países e regiões (https://www.tendata.com/ai/).
- Grafo de rede com esse nome, limite de exportação em Excel e API: NÃO VERIFICADO. Deduplicação de nomes: NÃO VERIFICADO.
- **Brasil:** 92 campos (9 nomeados na página, ver seção 3), com nomes de comprador e fornecedor, descrito apenas como dado "de base aduaneira" (https://www.tendata.com/data/brazil_import_data.html).

### ImportGenius

- Campos pesquisáveis: produto, importador, shipper, endereço do shipper, porto, BL, HS, contêiner e transportadora, navio e país de origem. Os registros mostram datas de chegada, portos, números de contêiner, peso bruto, quantidade e armador; a maior parte das bases fora dos EUA traz valor declarado (https://www.importgenius.com/faq).
- Alerta por e-mail criado a partir de uma busca ("Create Email Alert"); buscas salvas. API oferecida a clientes empresariais, com integração a Salesforce e NetSuite (https://www.importgenius.com/faq).
- Planos: USA Essentials Flex (12 meses de dados, 25 buscas/dia), USA Pro Flex (dados desde 2006, 50 buscas/dia), Global Enterprise (limites sob medida) (https://www.importgenius.com/faq).
- Exporta .xlsx e .csv, incluindo resumo de empresa com conexões e atividade (https://www.importgenius.com/features/excel-integration).
- Relatórios: gráficos múltiplos, dashboard personalizável, exportação e "visual mapping", que diagrama relações entre importadores e shippers (https://support.importgenius.com/portal/en/kb/articles/what-kind-of-analytics-and-reporting-features-does-importgenius-offer).
- Até 1.000 downloads por mês em alguns planos e até 50.000 no faturamento anual, segundo o fornecedor (https://www.importgenius.com/comparison/volza).
- **Brasil:** não aparece na lista de países. A lista tem EUA, 8 países da Ásia, 12 da América Latina (Argentina, Bolívia, Chile, Colômbia, Costa Rica, Equador, México, Panamá, Paraguai, Peru, Uruguai, Venezuela), Rússia, Turquia, Ucrânia e Camarões (https://www.importgenius.com/how-it-works/additional-countries).

### Panjiva (S&P Global)

- Busca textual por produto, empresa ou qualquer palavra, casando com todos os campos do registro; antes escolhe-se país e tipo de registro (a "fonte"). Filtros na lateral, seletor de colunas, resumo com contagem, peso e TEU. Excel/CSV sai só com as colunas visíveis, e a configuração de colunas fica salva. Há histograma e mapa nas análises (https://pages.marketintelligence.spglobal.com/Panjiva-Jump-Start-Shipment-Search.html).
- Network View, na aba de parceiros do perfil: três colunas (empresa em foco, compradores, fornecedores), compradores em azul e fornecedores em amarelo, espessura da linha e tamanho do círculo proporcionais ao número de embarques, corte em top 5/10/20, filtros de produto, país e período, download como imagem. Há visão bidirecional e uma árvore de hierarquia societária (controladora, subsidiárias, coligadas) com destaque para as empresas que têm embarques (https://pages.marketintelligence.spglobal.com/Panjiva-Jump-Start-Visualization.html).
- API: embarques (busca, refinamentos, série temporal, rollup), empresas (busca, rollup, rede, lookup), jobs assíncronos em lote, busca de HS e metadados com o esquema de cada fonte. Fontes brasileiras: `bra-imports` e `bra-exports` (https://panjiva.com/api-guide/spec).
- Esquema de empresa na API: `ccn_id`, `name`, `country`, `profile_url`, `record_count`, `corporate_info`; identificadores `pid`, `capiq_id` e `ultimate_parent_capiq_id` (https://cn.panjiva.com/api-guide/data-schemas/companies).
- Alertas: citados apenas em página de concorrente (https://trademo.com/intel/compare/panjiva). Limites de download: NÃO VERIFICADO.
- **Brasil:** base só marítima, de julho de 2004 em diante, atualização mensal com 1–2 meses de atraso, cerca de 8,8 milhões de registros — números de um white paper cuja data não foi confirmada; o mesmo documento se contradiz sobre haver valor em dólar na base brasileira (https://spglobal.com/content/dam/spglobal/mi/en/documents/general/Ship-to-Shore-Mapping-the-Global-Supply-Chain-with-Panjiva-Shipping-Data-in-Xpressfeed.pdf). Lista exata de colunas da fonte brasileira: NÃO VERIFICADO (exige autenticação na API).

### Eximpedia

- Busca por comprador, vendedor, produto e HS; 20 tipos de dashboard; relatórios prontos; principais clientes e fornecedores; a página fala em 100+ países num trecho e 78 em outro (https://www.eximpedia.app/).
- Um diretório cita 130+ países e preço a partir de US$ 198 por trimestre (https://sourceforge.net/software/product/Eximpedia/).
- Campos do registro, exportação em Excel, alertas, API, grafo, deduplicação e detalhes de Brasil: NÃO VERIFICADO.

### Descartes Datamyne

- Alterna a visão entre lado comprador e lado vendedor; campos derivados TEU, tipo/tamanho de contêiner e marcador LCL/FCL; alertas por e-mail de embarques de entrada; dashboards de BI (https://www.descartes.com/sites/default/files/documents/pi_descartes_datamyne_comprehensive_0.pdf).
- Busca salva com aviso por e-mail quando chegam embarques novos; download de até 2.000 resultados por vez, visualização ilimitada; análise de participação por produto, país, transportadora ou NVOCC; resumo por consignee, shipper ou país de origem; 190+ países (https://www.datamyne.com/about-us/why-customers-choose-descartes-datamyne/).
- BL de importação dos EUA: nomes de importador e exportador, mercadoria e HS, portos, volumes e pesos, transportadora e navio (https://www.datamyne.com/us-import-data/).
- API: existe página de produto "Global Trade Data API", sem detalhes lidos. Grafo de rede: NÃO VERIFICADO.
- **Brasil:** duas bases, estatística agregada de fontes oficiais (1–2 meses após a divulgação) e uma base de declarações de importação e exportação, com HS de 8 dígitos, descrição detalhada e contatos; a página não confirma que nomes de empresa são campo, nem cita BL para o Brasil (https://www.datamyne.com/country/brazil-trade-data/).

### Market Inside

- Anuncia 195+ países, 6,13 bilhões+ de registros e 55 milhões+ de empresas; registros de BL, compradores, fornecedores, fluxos por HS e dados de porto; APIs de trade e de customs (https://marketinsidedata.com/en/platform).
- Um diretório lista alertas, análise de tendência, exportação Excel/CSV e API "pay-as-you-go" ou entrega em lote (https://slashdot.org/software/p/Market-Inside/).
- Campos do registro, conteúdo do perfil, grafo, deduplicação e Brasil: NÃO VERIFICADO.

### Topease

- Busca de compradores por produto, HS ou concorrente; monitoramento de concorrentes (embarques, entrada em mercados, mudanças de cadeia); comparação entre empresas por porte, constância, mix de produtos; assistentes de IA e CRM (https://en.topease.net/solutions.html).
- Perfil público combina dados cadastrais, atividade de comércio, produtos e HS, parceiros e cadeia; fontes citadas: dado aduaneiro, BL, registros de embarque e dado-espelho; 11 bilhões+ de registros, 232 países e regiões (https://en.topease.net/llms.txt).
- Campos declarados: nomes de importador e exportador, HS e descrição, especificação, preço, quantidade, países de origem e destino, datas, portos de embarque e descarga, transportadora e número de BL. Atualização de até T+1 conforme o país. O Brasil entrou recentemente como dado de declaração aduaneira, sem detalhe de campos ou período (https://en.topease.net/faq/data-coverage.html).
- Exportação, API e grafo: NÃO VERIFICADO.

### Datamar

- O DataLiner parte de manifestos de carga recebidos dos armadores e cobre todo o marítimo da costa leste da América do Sul; traz navio, portos, armadores, exportadores, importadores e volumes. A versão Lite é online, com histórico, buscas ilimitadas, download e atualização semanal (https://www.datamarnews.com/noticias/intermodal-2022-datamar-introduces-dataliner-lite/).
- Recursos adicionados: datas de escala no primeiro e no último porto da rota, terminais de atracação, dados do navio feeder (viagem, IMO, DWT, capacidade, tipo, armador, operador, agência), campos NOR e OOG, campo de afretador para navios tramp, atualização semanal (https://datamarnews.com/noticias/datamar-introduces-new-features-of-foreign-trade-intelligence-portal-at-intermodal/).
- Campo "Real Cargo Owner" (dono real da carga) (https://datamarnews.com/?p=51751).
- API, alertas, grafo e lista completa de campos: NÃO VERIFICADO.

### Won.dev

- API de dados aduaneiros e servidor MCP para desenvolvedores e agentes de IA, sem interface de tela descrita; 86 endpoints REST e 56 ferramentas MCP; cobrança por resultado (US$ 0,008 por registro de embarque, US$ 0,03 por e-mail verificado), chamadas vazias não são cobradas (https://won.dev/).
- Endpoints de comércio: `GET /trade/hs-codes`, `GET /trade/coverage`, `POST /trade/companies/search`, `POST /trade/shipments/search`, `GET /trade/companies/lookup`, `GET /trade/companies/{id}`, `/shipments`, `/partners`, `/contacts`, `POST /trade/leads/find`, `POST /trade/stats/query`, `POST /trade/markets/brief`. Convenções: `limit` e `cursor`, `dry_run` e `max_cost` para controlar custo, cabeçalho `Idempotency-Key`, IDs com prefixo (`co_`, `shp_`, `per_`), `query.data_through` com a data do registro mais novo. O fornecedor diz cobrir empresas de 240 países e territórios, dos quais 43 publicam registros próprios (https://won.dev/docs/trade).
- Cobertura do Brasil e método de deduplicação: NÃO VERIFICADO.

---

## 2. Nomes duplicados e exportador que não é a fábrica

### Deduplicação e empresa-mãe

- **Panjiva:** NLP funde as variantes de nome (às vezes milhares) em uma entidade por país, identificada por um Panjiva ID; uma tabela de correspondência liga essas entidades ao Capital IQ e outra sobe até a controladora final (cerca de 511 mil controladoras). O mesmo documento descreve correção de pesos, estimativa de TEU e inferência de HS a partir do texto (https://spglobal.com/content/dam/spglobal/mi/en/documents/general/Ship-to-Shore-Mapping-the-Global-Supply-Chain-with-Panjiva-Shipping-Data-in-Xpressfeed.pdf).
- **Trademo:** cada registro carrega nome padronizado, nome reportado e ID da empresa, para shipper e para consignee (https://trademo.com/apis/global-trade-shipments-api). No exemplo de perfil, o mesmo nome aparece sob vários IDs e países, sinal de fusão parcial; há opção `includeSubsidiaryCompanies` e objeto `parentCompanyDetails` (https://trademo.com/apis/global-buyer-supplier-profile-api).
- **ImportGenius:** campo "Importer Entity", nome padronizado por ML que cobre erros de grafia, disponível só nas importações dos EUA; fora dela, o usuário testa grafias alternativas (https://www.importgenius.com/faq).
- **Datamyne:** unifica nomes e endereços de importadores e shippers com dicionários próprios e com Dun & Bradstreet (https://www.descartes.com/sites/default/files/documents/pi_descartes_datamyne_comprehensive_0.pdf); o cruzamento com D&B vale para registros dos EUA (https://www.datamyne.com/about-us/why-customers-choose-descartes-datamyne/).
- **ImportYeti (fora da lista, dicionário público):** guarda nome completo e nome-base lado a lado (`company_name`/`company_basename`, `supplier_name`/`supplier_basename`) (https://www.importyeti.com/features/data-dictionary).
- Volza, Tendata, Eximpedia, Market Inside, Topease, Datamar, Won.dev: NÃO VERIFICADO.

### Agente de carga e trading no lugar da fábrica

- **Datamar:** mantém o campo "Real Cargo Owner"; o preenchimento subiu de 77,7% para 90,7% dos embarques de exportação em contêiner do Brasil (de 53% para 89% em madeira). Lado importação: NÃO VERIFICADO (https://datamarnews.com/?p=51751).
- **Trademo:** expõe `parentDocumentNumber` junto de `documentNumber` (leitura minha: master/house) (https://trademo.com/apis/global-trade-shipments-api).
- **ImportYeti (fora da lista):** publica `ssl_or_ff` (armador ou agente de carga), `internal_supplier` (fornecedor igual ao consignatário), `master_bol_number`, `house_bols_count`, `bol_bill_type` e links para a página do fornecedor no Alibaba quando detectada (https://www.importyeti.com/features/data-dictionary).
- **Fábrica versus trading:** tratamento em qualquer das plataformas pesquisadas: NÃO VERIFICADO.

---

## 3. Colunas publicadas

### Plataformas da lista

- **Volza:** Date, HSN Code, Quantity, Quantity Unit, Value FC, Value, HSN Description, Exporter, Importer. Visão BL: Reporting Country, Product Description, Product Category, Shipper, Shipper Code, Consignee, Shipper Country, Std. Unit, Std. Quantity, Estimated Unit Rate $, Estimated FOB Value $, Currency. A página fala em 72 campos sem listar o resto (https://www.volza.com/global-trade-data/united-states-export-trade-data/).
- **Trademo (API de embarques):** identifier, parentDocumentNumber, documentNumber, shipmentDate, consigneeName, consigneeReportedName, consigneeId, consigneeCountry, shipperName, shipperReportedName, shipperId, shipperCountry, hsCode, productDescription, shipmentWeight, shipmentValue, portOfLading, portOfUnlading, modeOfTransportation, countryOfImport, countryOfExport, shipperRegistrationNumber, consigneeRegistrationNumber, shipmentQuantity, shipmentQuantityUnit (https://trademo.com/apis/global-trade-shipments-api).
- **Trademo (API de perfil):** companyID, companyName, country, state, city, zipcode, address, stockTickers; countriesImportingFrom, importTradingPartnerCount, importTradingPartners (companyID, companyName, country, tradeVolume, percentageShare, tradeVolumeUnit), imported6DigitHsCodes, totalShipmentsImportedCount, portsOfUnlading, importedProductKeywords, totalShipmentsImportedWeight, totalShipmentValueImport, averageWeightPerImportShipment, averageWeightImportedPerMonth; os equivalentes do lado exportação; importingSubsidiaries, exportingSubsidiaries, parentCompanyDetails (https://trademo.com/apis/global-buyer-supplier-profile-api).
- **Trademo (mapa N camadas):** tierZeroCompanyID, tierZeroCompanyName, tierZeroCompanyCountry, tiers; tierLevel, tierLevelCompanyCount, nthTierCompanies; companyID, companyName, companyCountry; downstreamTierCompanyID, downstreamTierCompanyName, downstreamCompanyTradeValue, downstreamCompanyHSCodes, downstreamCompanyFirstTradeMonth, downstreamCompanyLatestTradeMonth (https://trademo.com/apis/nth-tier-supply-chain-mapping-api).
- **Won.dev (embarque):** id, date, importer (id, name, country), exporter (id, name, country), hs_code, description, description_truncated, description_full, quantity, quantity_unit, weight_kg, value_usd, origin_country, loading_port, unloading_port, transport, reported_by (country, flow), unit_price_usd, incoterm, brand, bill_of_lading (https://api.won.dev/v1/openapi.json).
- **Won.dev (perfil e parceiro):** perfil com id, name, country, type, website, address, channels, trade (shipments, suppliers, buyers, hs_codes, last_shipment), partners, recent_shipments, contacts; parceiro com id, name, role, country, shipments, recorded_value_usd, share, website, sample_product. Cobertura por país com records, values, earliest, latest, note e value_check (https://api.won.dev/v1/openapi.json).
- **Tendata Brasil (9 de 92):** Shipping Date, Importer Name, HS Code, HS Code Description, Commercial Description, Gross Weight, Net Weight, Total Value (USD), Country of Origin (https://www.tendata.com/data/brazil_import_data.html).
- **Panjiva (base comum):** record_id, data_source_country, trade_direction, description/items, shipper, consignee, port_of_lading, port_of_unlading; o resto varia por fonte e direção (https://panjiva.com/api-guide/data-schemas/shipments). Campos vistos em consultas do white paper: panjivaRecordId, conPanjivaId, conName, shpPanjivaId, shpName, arrivalDate, shpmtDate, volumeTEU, weightT, shpmtOrigin, hsCode, hsCodeDescription (https://spglobal.com/content/dam/spglobal/mi/en/documents/general/Ship-to-Shore-Mapping-the-Global-Supply-Chain-with-Panjiva-Shipping-Data-in-Xpressfeed.pdf).
- **ImportGenius:** shipper, consignee, descrição de produto, pesos, quantidades, portos e datas, sem lista nominal de colunas (https://www.importgenius.com/features/excel-integration).
- Eximpedia, Datamyne, Market Inside, Topease, Datamar: lista nominal de colunas NÃO VERIFICADO.

### Referências fora da lista (formato de dicionário e amostras do Brasil)

- **ImportYeti (EUA, 161 campos):** grupos de BL (`bol_number`, `master_bol_number`, `house_bols_count`, `bol_bill_type`, `arrival_date`, `voyage`, `place_of_receipt`, `teu`, `cif`), portos e navio (`port_of_entry`, `shipping_port`, `vessel_name`, `vessel_code`), importador e fornecedor (nome, nome-base, endereço, país, site, contatos, total de embarques, primeira data, TEU em 3/6/12 meses, `supplier_company_shipments_12m`, `supplier_company_yoy`), produto (`hs_code`, `product_description`, `product_description_raw`, `marks_&_numbers`, `quantity`, `quantity_unit`, `weight`), transporte (`carrier_scac_code`, `ssl_or_ff`, `lcl`), contêineres e notify party (https://www.importyeti.com/features/data-dictionary).
- **OEC (API de BL):** bill_of_lading, master_bill_of_lading, bill_type_code, manifest_no, estimate_arrival_date, actual_arrival_date, shipper_name, raw_shipper_name, consignee_name, raw_consignee_name, notify_party_name, product_desc, clean_product_desc, vessel_name, loading_port, unloading_port, container_id, hs_code, hs6_code, weight_in_kg, teu (https://oec.world/en/resources/api/records).
- **TradeData.pro, amostra Brasil:** Date, HS_Code, HS_Product, Importer, Country_of_Importers, Exporter, Country_of_Exporters, Billing_No, Weight(kg), Quantity, Unit_Qty, Value_USD, Gross_Weight, Product_Brand_Specification, Incoterms, Currency, Transport, Local_Port, Foreign_Port, Origin_Country, Industry, Subindustry, Vessel, method_of_payment, Customs_Value, Customs_Unit_Value, Price_Currency, Exchange_Rate, Economic_Zone, Declaration_No, Declaration_Date, Billing_Type, USD_Per_Qty, Importer_Ll, Address_Importer, Exporter_Local_Language, Address_Exporter, Actual_Detailed_Product_Ll, Value_Local_Currency, Trade_Method, Freight. A página avisa que a amostra é ilustrativa, que a disponibilidade de campos varia por país e que pode haver dado de navegação e dado-espelho (https://tradedata.pro/south-america-trade-data/brazil-import-export-data).
- **Tradeint, amostra Brasil:** B/L NO., Date, Shipper / Exporter Name, Consignee / Importer Name, endereços, Country of Origin, Country of Destination, Port of Loading, Port of Discharge, HS Code, Product Description, Quantity, Weight, Value; na amostra, quantidade vem zerada e porto de embarque como "N.A." (https://www.tradeint.com/profile/brazil/import-data).
- **Export Genius, Brasil:** mostra ranking por importador (Importer Name, Value, Share) e conta fornecedores estrangeiros sem exibir os nomes na página pública (https://www.exportgenius.in/export-import-trade-data/brazil-import).
- **Seair, Brasil:** lista nome de importador e de exportador como campos, mas as amostras da página não mostram nenhum dos dois (https://www.seair.co.in/global-trade-data/brazil-import-data.aspx).

---

## 4. Brasil: campos disponíveis e por que a base é mais limitada

### Base oficial sem empresa

- O Comex Stat traz NCM de 8 dígitos (e SH4/SH6), país e bloco, UF, via de transporte, URF, valor FOB em dólar, peso líquido em kg e quantidade estatística; na importação, também frete, seguro e CIF. Não identifica exportador nem importador (https://www.dhl.com/discover/pt-br/conselhos-de-logistica/comex-stat).
- O MDIC declara não publicar informação que revele ou permita inferir características negociais de empresas específicas; a base é estatística, não um catálogo de operações (https://toexceed.com.br/blog/?p=11389).
- Em recurso de acesso à informação, o governo negou até o cruzamento município × NCM de 8 dígitos por sigilo fiscal (arts. 198 e 199 do CTN, art. 22 da Lei 12.527/2011), alegando que permitiria reidentificar empresas; os dados por município só saem agregados em SH4 (https://www.gov.br/casacivil/pt-br/assuntos/colegiados/comissao-mista-de-reavaliacao-de-informacoes-cmri/decisoes-de-recurso-de-4a-instancia/2024/decisao-472-2024-nup-52016-000081-2024-58.pdf).
- A SECEX trabalha no máximo em NCM; o detalhe por NVE fica com a Receita Federal (https://www.gov.br/casacivil/pt-br/assuntos/colegiados/comissao-mista-de-reavaliacao-de-informacoes-cmri/decisoes-de-recurso-de-4a-instancia/2024/decisao-471-2024-nup-52016-000082-2024-01.pdf).

### O documento que carrega nomes: conhecimento marítimo

- Campos do Conhecimento Eletrônico (CE) no Siscomex Carga, conforme a IN RFB 800/2007: embarcador (texto livre, até 253 caracteres); consignatário (CNPJ ou CPF; passaporte e nome se estrangeiro; indicador "à ordem"); parte a notificar (texto livre, CNPJ/CPF opcional); descrição da mercadoria (texto livre, até 253 caracteres); portos de origem e destino por código; terminais; transbordo no exterior; país de procedência e destino final; UF de destino; peso bruto (soma dos itens); cubagem; frete (valor, moeda, pré-pago ou a pagar, componentes). Nos itens de carga: de 1 a 191 códigos NCM por item, com 4 ou 8 dígitos; contêiner com tipo, número, tara e lacres. Não há campo de valor da mercadoria nos anexos lidos (https://www.normasbrasil.com.br/norma/instrucao-normativa-800-2007_76572.html).
- Tipos de conhecimento: único (emitido pelo armador, consignatário não é desconsolidador), genérico ou master (consignatário é o desconsolidador) e agregado, house ou filhote (emitido pelo consolidador) (https://www.normasbrasil.com.br/norma/instrucao-normativa-800-2007_76572.html).
- Quem registra: escala, manifesto e CE pelo armador ou agência; o CE house pelo agente de carga consignatário do master, com o importador como consignatário; o importador não digita nada. Carga aérea corre em outro sistema (Mantra e, desde agosto de 2023, CCT Importação) (https://www.dhl.com/discover/pt-br/conselhos-de-logistica/siscomex-carga-e-mantra).

### De onde as plataformas tiram os nomes

- Datamar declara manifestos de carga recebidos dos armadores (https://www.datamarnews.com/noticias/intermodal-2022-datamar-introduces-dataliner-lite/).
- Panjiva descreve a base brasileira como só marítima (https://spglobal.com/content/dam/spglobal/mi/en/documents/general/Ship-to-Shore-Mapping-the-Global-Supply-Chain-with-Panjiva-Shipping-Data-in-Xpressfeed.pdf).
- Volza usa registros reportados por outros países (https://www.volza.com/global-trade-data/brazil-export-import-trade-data/).
- Topease diz recorrer a BL, registros de embarque e dado-espelho onde o dado aduaneiro é restrito (https://en.topease.net/faq/data-coverage.html).
- A Logcomex anuncia portos de origem e entrada, ranking de consignatários, volumes e tipos de contêiner, preço FOB, descrição, tributos e valor em dólar, sem declarar a fonte na página (https://conteudo.logcomex.com/brazil-data).
- Origem dos nomes em Trademo, Tendata, Datamyne, Market Inside, Eximpedia, Won.dev e Logcomex: NÃO VERIFICADO.

### Consequências para o nosso banco (inferência minha)

- O exportador chega como texto livre, sem identificador: a deduplicação é obrigatória.
- O importador tem CNPJ no CE, mas se a plataforma repassa esse CNPJ é NÃO VERIFICADO.
- A NCM pode vir com 4 dígitos; o campo precisa guardar o número de dígitos.
- O valor da mercadoria, quando aparece, tende a ser estimado ou enriquecido pela plataforma; precisa de marcador.
- No conhecimento master o consignatário é o agente de carga; só o house mostra o importador real.
- Carga aérea e rodoviária ficam fora das bases de origem marítima.

---

## A) Campos do registro de embarque

**Mínimo:** fonte; ID do registro na fonte; data; importador (nome bruto e CNPJ quando houver); exportador (nome bruto); país de origem; descrição; código HS/NCM com número de dígitos; peso bruto (kg); porto de embarque; porto de descarga; número do BL.

**Ideal, além do mínimo:** tipo de BL (master/house) e BL pai; notify; endereço do exportador; quantidade e unidade; contêineres (número, tipo, TEU); LCL/FCL; valor em USD com marcador declarado/estimado; incoterm; frete; navio e viagem; armador; agente de carga; transbordo; modal; país que reportou (espelho ou direto); IDs canônicos e nomes padronizados de importador e exportador; hash de deduplicação; lote de importação e data de corte da fonte.

Regra de modelagem tirada das plataformas: guardar sempre o nome reportado ao lado do nome padronizado e do ID canônico (Trademo, ImportYeti, OEC), e nunca sobrescrever o texto bruto.

---

## B) 15 ideias de tela ou função

1. Busca única com seletor de colunas e exportação apenas das colunas visíveis (Panjiva).
2. Perfil do concorrente: fornecedores com participação, NCMs, portos e curva mensal (Trademo).
3. Perfil do exportador: quais concorrentes atende e desde quando.
4. Grafo em três colunas, top 5/10/20, linha proporcional a embarques (Panjiva).
5. Comparação de dois períodos com fornecedores que entraram, saíram, cresceram ou caíram.
6. Alerta de fornecedor novo: primeiro mês de comércio de cada par (campo equivalente existe na Trademo).
7. Fila de deduplicação mostrando nome bruto e canônico, com fundir, separar e desfazer.
8. Painel fábrica versus trading, com pontuação e evidências anexadas.
9. Preço médio por kg por NCM, com faixa e outliers, rotulado declarado ou estimado.
10. Busca salva com alerta por e-mail (ImportGenius, Datamyne).
11. Watchlist de concorrentes com resumo semanal.
12. Selo master/house e aviso quando o consignatário é agente de carga.
13. Matriz concorrente × exportador para achar fornecedores compartilhados.
14. Tela de cobertura por fonte: período, data de corte, percentual com valor (Won.dev).
15. Exportador "candidato a contato", ligado ao cadastro de fornecedores do sistema.

---

## C) Regras para fábrica versus trading

Pontuação somada; nenhum sinal isolado decide (https://verisupplier-repo.pages.dev/factory-vs-trading-company — fonte de baixa autoridade).

- **Escopo no registro chinês:** termos de produção (生产), fabricação (制造) ou processamento (加工) indicam fábrica; só vendas (销售), atacado (批发) ou importação/exportação (进出口) indicam trading (https://verisupplier-repo.pages.dev/factory-vs-trading-company). O escopo de negócio (经营范围) da licença é o sinal central, e a consulta ao registro público se faz pelo nome chinês (https://www.chinacheckup.com/blog/china-trading-company-or-factory).
- **Registro oficial:** conferir nome legal chinês e código de crédito social unificado no GSXT; ele confirma a pessoa jurídica, não o local de produção. Qichacha e Tianyancha mostram sócios e vínculos (https://www.sourceready.com/blog/tools-to-tell-factory-from-trading-company).
- **Selos de marketplace:** o relatório Verified Supplier do Alibaba declara o tipo de negócio (trading, fabricante ou ambos) e lista maquinário e subcontratados; o Audited Supplier do Made-in-China combina análise documental e visita ao local (https://www.sourceready.com/blog/tools-to-tell-factory-from-trading-company).
- **Variedade:** catálogo com produtos sem relação sugere trading; fábrica costuma se concentrar em um ou poucos tipos (https://jingsourcing.com/verify-suppliers-are-factories-not-trading-companies/). Aplicação nossa: muitos capítulos NCM distintos para vários compradores.
- **Endereço e porte:** sala em prédio comercial e 1–10 funcionários com previdência paga sugerem trading; zona industrial e 30+ sugerem fábrica (https://verisupplier-repo.pages.dev/factory-vs-trading-company).
- **Região:** produto fora do polo industrial típico sugere trading (https://jingsourcing.com/verify-suppliers-are-factories-not-trading-companies/).
- **Sinais só obtidos em contato:** fatura de IVA no próprio nome, pedido mínimo alto e licença ambiental apontam para fábrica (https://jingsourcing.com/verify-suppliers-are-factories-not-trading-companies/ e https://verisupplier-repo.pages.dev/factory-vs-trading-company).
- **Nome com "Trading", "Import & Export" ou "Supply Chain":** heurística minha, sem fonte — peso baixo.
- **Não usar:** capital social (https://jingsourcing.com/verify-suppliers-are-factories-not-trading-companies/).
- **Limite:** o exportador do registro pode não ser quem fabrica; guardar a evidência e aceitar o estado "indefinido" (https://www.sourceready.com/blog/tools-to-tell-factory-from-trading-company).
