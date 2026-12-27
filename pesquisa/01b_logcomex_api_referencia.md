# Pesquisa 01b — Logcomex: referência técnica das APIs

Extraída em 27/12/2026 das especificações OpenAPI públicas da Logcomex, para um programador implementar conectores sem abrir o Swagger. Caminhos, nomes de campo e valores estão exatamente como na especificação; as explicações são minhas.

**Convenções**

- `NÃO CONSTA` = a especificação não informa.
- O tipo é o da especificação; entre parênteses vem o `format`. "só exemplo" = o campo aparece no exemplo de resposta, mas não no esquema.
- A especificação quase não descreve os campos. Onde há descrição oficial, a linha termina com "(spec)". Nas demais, o significado é a minha leitura do nome e do valor de exemplo: confirme com uma chamada real antes de depender dele.
- Nenhuma chave, segredo ou token foi copiado para este arquivo.

**Fontes**

| API | Tela Swagger | Arquivo da especificação |
|---|---|---|
| LogManager v3 ("API Logmanager" 3.0) | https://api-prd-logmanager.logcomex.io/api/documentation | https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json |
| Shipment Intel ("Plataforma BI API" 1.0) | https://bi-api.logcomex.io/public/api/documentation | https://bi-api.logcomex.io/public/docs |
| NCM Intel ("NCM Intel API") | https://api-prd-ncm-intel.logcomex.io/public/api/documentation | https://api-prd-ncm-intel.logcomex.io/public/docs?api-docs.json |
| Export Intel ("Export Intel API") | https://api-prd-export-intel.logcomex.io/api/documentation | https://api-prd-export-intel.logcomex.io/docs?api-docs.json |

Não entraram nesta referência (não foram baixadas): Product Search (`https://apisearchx.logcomex.io/public/api/documentation`, respondeu 503) e as documentações em Apiary (NCM Intel Import de outros países, NCM Intel Export, Product Intel, Produtos México e Port Shipment Intel). A lista oficial de documentações está em https://suporte.logcomex.com/knowledge/que-tipo-de-api-possu%C3%ADmos.

---

## 1. Resumo comparativo

| Item | LogManager v3 | Shipment Intel | NCM Intel | Export Intel |
|---|---|---|---|---|
| URL base | NÃO CONSTA (a especificação não tem `servers`). A documentação é servida por `https://api-prd-logmanager.logcomex.io` e os caminhos começam em `/api/` | `https://bi-api.logcomex.io/api/v1` | `https://api-prd-ncm-intel.Logcomex.io` | `https://api-prd-export-intel.logcomex.io/internal/v1` |
| Autenticação | Bearer JWT obtido em `POST /api/authorize` | Cabeçalhos `x-api-key` e `product-signature` | Cabeçalho `x-api-key` | Cabeçalhos `x-api-key` e `product-signature: export-intel` |
| Limite de requisições | NÃO CONSTA | 60 por minuto | 200 por minuto por IP | 60 por minuto |
| Itens por página | `limit` livre (máximo NÃO CONSTA) | `size` até 5000 | 30 por padrão na primeira requisição (`size`) | `limit` até 5000 |
| Consumo do plano | Franquia de embarques (`GET /api/v3/balance`) | Pesquisas mensais e limite de linhas (`quotas`) | Pesquisas mensais, usos dos filtros de possível importador/exportador e linhas | Pesquisas mensais e linhas |
| Formato | JSON | JSON | JSON | JSON |
| Webhook | Sim (status, ETD, ETA) | NÃO CONSTA | NÃO CONSTA | NÃO CONSTA |

Onde a chave é obtida, segundo a central de ajuda: Central do Cliente → "Documentações e API", só para o perfil Administrador (https://suporte.logcomex.com/knowledge/onde-encontro-minha-chave-api). As especificações de Shipment Intel e Export Intel dizem "Ajustes > Empresa > Configurações API > API KEY".

---

## 2. LogManager API v3

### 2.1 Autenticação, passo a passo

1. `POST /api/authorize` com `Content-Type: application/json` e corpo `{"clientSecret": "<client secret da empresa>"}`. O campo `clientSecret` é obrigatório.
2. Resposta 200 traz `token_type` (valor `Bearer`), `expires_in` (no exemplo, `31536000`, isto é, 365 dias em segundos) e `access_token` (JWT).
3. Em todas as outras chamadas, enviar `Authorization: Bearer <access_token>` (esquema `bearerAuth`, tipo `http`, `bearerFormat` JWT).
4. Renovação: NÃO CONSTA endpoint de refresh; repetir o passo 1 quando o token expirar.

Onde obter o `clientSecret`: NÃO CONSTA na especificação.

Oito operações não declaram `security` na especificação (provável omissão; trate como autenticadas): `GET /api/v3/auto-pilot-shipment`, `GET /api/v3/import-license`, `GET /api/v3/import-license/{token}`, `GET /api/v3/purchase-order`, `GET /api/v3/purchase-order/{orderNumber}`, `GET /api/v3/vessel-schedule`, além de `POST /api/authorize` e do webhook.

### 2.2 Limites, versões e erros

- Limite de requisições: NÃO CONSTA.
- Versões: a tela tem seletor V1, V2 e V3; os três arquivos baixados trazem o mesmo conteúdo (v3). Um exemplo da central de ajuda cita `POST https://api-prd-logmanager.logcomex.io/api/v1/search`, que não existe na especificação v3.
- Erros comuns (corpo `{"message": "..."}`):

| HTTP | Quando | Mensagem de exemplo |
|---|---|---|
| 400 | Validação em `GET /api/v3/shipments/tokens` | `The given data was invalid.` com objeto `errors` |
| 401 | Token ausente ou inválido | `Access denied` |
| 404 | Token de embarque, LI ou PO inexistente | `Token not found.` / `orderNumber not found.` |
| 405 | Método errado | `Method Not Allowed` |
| 406 | Campo obrigatório ausente, dado incorreto ou `orderDirection` inválido | `The data provided is incorrect.` |
| 409 | Embarque duplicado para o consignatário | `A shipment with these data already exists for the informed consignee.` e, nos `POST` de criação, `data.token` com o token já existente |
| 422 | `orderField` inválido; validação em colunas personalizadas | `Invalid orderField.` / `The given data was invalid.` |
| 500 | Erro interno | `Internal Error` |

### 2.3 Endpoints de consulta de embarques

**`GET /api/v3/shipments` — lista os embarques da conta.**

| Parâmetro (query) | Tipo | Obrigatório | Observação |
|---|---|---|---|
| `limit` | string | sim | Quantidade de registros |
| `offset` | string | sim | Posição inicial |
| `orderField` | string | sim | Campo de ordenação; valores aceitos NÃO CONSTAM |
| `orderDirection` | string | sim | Sentido; valores exatos NÃO CONSTAM |
| `reference` | string | não | Filtra pela referência do cliente |
| `archived` | boolean | não | Mostra ou esconde arquivados |

Resposta 200: `data` (lista de itens, esquema na seção 2.9), mais `unavailable_data` e `total_rows` (só exemplo).

**`GET /api/v3/shipments/{token}` — detalhe de um embarque.** Parâmetro de caminho `token` (string, obrigatório). A resposta muda conforme o modal: marítimo (2.10), aéreo (2.11) ou rodoviário (2.12).

**`GET /api/v3/shipments/status` — lista de status possíveis.** Sem parâmetros. Resposta: `data[]` com `id` (number) e `name` (string). O exemplo é genérico; a lista real de 66 status está na seção 2.15.

**`GET /api/v3/shipments/tokens` — descobre tokens a partir da referência ou do documento.**

| Parâmetro (query) | Tipo | Obrigatório | Observação |
|---|---|---|---|
| `reference` | string | um dos dois | Referência do embarque |
| `transportDocument` | string | um dos dois | Número do documento de transporte |
| `withArchived` | integer (padrão 0) | não | Inclui arquivados |

Resposta 200: `tokens` (lista de strings).

**`GET /api/v3/shipments/{token}/duimp` — dados da DUIMP vinculada.** Resposta `data` com:

| Campo | Tipo | Significado |
|---|---|---|
| `code` | string | Número da DUIMP |
| `version` | string | Versão da declaração |
| `situation` | string | Situação (exemplo: "Desembaraçada. Carga Entregue") |
| `channel` | string | Canal (exemplo: "Amarelo") |
| `loadControl` | string | Controle de carga (exemplo: "Carga entregue") |
| `responsible` | string | Documento do responsável |
| `creationDate`, `registrationDate` | string (date-time) | Criação e registro |
| `importer`, `importerType`, `importerCode`, `importerAddress` | string | Importador: nome, tipo, CNPJ e endereço |
| `rectificationStatus` | string | Situação de retificação |
| `dispatchUnit` | string | Unidade de despacho |
| `boardingDate` | string (time) | Data de embarque |
| `billOfLading` | string | Conhecimento de embarque |
| `loadWeight` | number | Peso da carga |
| `cargoArrivalDate` | string (date-time) | Chegada da carga |
| `cargoDestination` | string | Destino da carga |
| `customsEnclosure` | string | Recinto aduaneiro |
| `totalValue` | number | Valor total |
| `payments.payments[]` (`description`, `value`) e `payments.totalAmount` | object | Tributos pagos e total |
| `analysisResult` | string | Resultado da análise (exemplo: "Verde") |
| `licensingStatus` | string | Situação do licenciamento (exemplo: "Dispensado") |
| `customsClearanceInfo[]` (`organizationAbbreviation`, `taxAnalysisStaff`, `riskAnalysis`, `situation`, `judicialDecisionCustomsClearanceMessage`) | array | Conferência por órgão |

**`GET /api/v3/shipments/{token}/duimp/history` — histórico de eventos da DUIMP.** Resposta `data[]` com `event` (exemplo: "Declaração registrada"), `dateTime` (date-time), `responsible`, `organization` (nullable) e `additionalInformation` (nullable).

### 2.4 Endpoints de criação de embarque

Todos respondem 200 com `{"token": "<token do embarque>"}`. Em duplicidade respondem 409 (ver 2.2).

Campos opcionais comuns a todos (exceto onde indicado): `consigneeCode` (CNPJ do consignatário), `consigneeName`, `importerCode`, `importerName`, `exporterCode`, `exporterName`, `reference` (referência livre do cliente), `users` (lista de e-mails com quem compartilhar) e `responsibleAnalyst` (analista responsável). A especificação declara esses campos sem tipo simples (`oneOf`); os exemplos usam string.

| Endpoint | Para que serve | Obrigatórios | Opcionais específicos |
|---|---|---|---|
| `POST /api/v3/maritime/bl` | Cria embarque marítimo pelo BL | `transportDocument` (string), `shipowner` (string) | `freeTime` (integer), `portFee` (number), `licenseImportLinked`, `purchaseOrderItemLinked`, `forceRegister` (boolean) |
| `POST /api/v3/maritime/mbl` | Cria pelo MBL | `internationalLogisticDocument` (string), `shipowner` | `transportDocument` (número do HBL, para trazer dados aduaneiros), `freeTime`, `portFee`, `licenseImportLinked`, `purchaseOrderItemLinked`, `forceRegister` |
| `POST /api/v3/maritime/hbl` | Cria pelo HBL | `transportDocument` | `freeTime`, `portFee`, `licenseImportLinked`, `purchaseOrderItemLinked`, `forceRegister` (não há `shipowner`) |
| `POST /api/v3/maritime/container` | Cria pelo número do contêiner | `internationalLogisticDocument`, `modality` | `transportDocument` (HBL), `shipowner`, `cargoDestination` (endereço de entrega), `freeTime`, `portFee` (integer), `licenseImportLinked`, `purchaseOrderItemLinked`, `forceRegister` |
| `POST /api/v3/maritime/booking` | Cria pelo booking | `internationalLogisticDocument`, `shipowner`, `modality` | `freeTime`, `portFee`, `licenseImportLinked`, `purchaseOrderItemLinked`, `forceRegister` (não há `transportDocument`) |
| `POST /api/v3/maritime/pre-shipment` | Cria pré-embarque marítimo, ainda sem documento | `reference`, `modality` | `freeTime`, `portFee` |
| `POST /api/v3/aerial/awb` | Cria rastreio aéreo pelo AWB | `transportDocument` (string) | `modality` (enum), `licenseImportLinked`, `purchaseOrderItemLinked`, `forceRegister` |
| `POST /api/v3/aerial/hawb` | Cria rastreio aéreo pelo HAWB | `transportDocument` (objeto com `house` e `master`) | `modality` (enum), `licenseImportLinked`, `purchaseOrderItemLinked`, `forceRegister` |
| `POST /api/v3/aerial/pre-shipment` | Cria pré-embarque aéreo | `reference`, `modality` | — |
| `POST /api/v3/road` | Cria embarque rodoviário | `origin`, `destination`, `loadType` | `transportDocument`, `transporter`, `reference`, `consigneeCode`, `consigneeName`, `responsibleAnalyst` (o exemplo também envia `users`; não há campos de importador e exportador) |

Detalhes dos campos:

| Campo | Tipo | Significado |
|---|---|---|
| `transportDocument` | string | Documento usado para buscar os dados aduaneiros (spec) |
| `internationalLogisticDocument` | string | Documento usado para buscar a logística internacional: MBL, contêiner ou booking (spec) |
| `shipowner` | string | Slug do armador, como devolvido por `GET /api/v3/shipowners` (exemplo: `maersk-line`) |
| `modality` | string | `importation` ou `exportation` (enum declarado nos endpoints aéreos; os demais usam os mesmos valores nos exemplos) |
| `freeTime` | integer | Dias livres informados pelo cliente |
| `portFee` | number (float) | Valor da diária informado pelo cliente |
| `licenseImportLinked` | array de string | Tokens das LIs a vincular (spec) |
| `purchaseOrderItemLinked` | array de objeto | Itens de PO a vincular: `poNumber` (string) e `items[]` com `partNumber` (string) e `quantity` (integer) (spec) |
| `forceRegister` | boolean | Força a criação mesmo que o embarque já exista (spec) |
| `cargoDestination` | string | Endereço de entrega do contêiner (spec) |
| `loadType` | string | `full`, `empty` ou `others` |
| `origin`, `destination` | string | Origem e destino da rota rodoviária (exemplo: "Rio de Janeiro, RJ, Brasil") |
| `transporter` | string | Nome da transportadora |

### 2.5 Endpoints de edição, arquivo e documento

| Endpoint | Para que serve | Obrigatórios |
|---|---|---|
| `PUT /api/v3/maritime/bl` | Edita embarque criado por BL | `token`, `shipowner`, `transportDocument` |
| `PUT /api/v3/maritime/mbl` | Edita embarque criado por MBL | `token`, `internationalLogisticDocument`, `shipowner` |
| `PUT /api/v3/maritime/hbl` | Edita embarque criado por HBL | `token`, `transportDocument` |
| `PUT /api/v3/maritime/container` | Edita embarque criado por contêiner | `token`, `internationalLogisticDocument` |
| `PUT /api/v3/maritime/booking` | Edita embarque criado por booking | `token`, `shipowner`, `internationalLogisticDocument` |
| `PUT /api/v3/maritime/pre-shipment` | Edita pré-embarque marítimo | `token`, `reference`, `modality` |
| `PUT /api/v3/aerial/awb` | Edita rastreio por AWB | `token`, `transportDocument` |
| `PUT /api/v3/aerial/hawb` | Edita rastreio por HAWB | `token`, `transportDocument` (objeto `house`/`master`) |
| `PUT /api/v3/aerial/pre-shipment` | Edita pré-embarque aéreo | `token`, `reference`, `modality` |
| `PATCH /api/v3/maritime/transport-document` | Preenche o documento de transporte de um embarque marítimo que ainda não tem | `token`, `transportDocument` |
| `POST /api/v3/shipments/archive` | Arquiva um ou mais embarques | `tokens` (lista) |
| `POST /api/v3/shipments/unarchive` | Desarquiva um ou mais embarques | `tokens` (lista) |

- Os `PUT` aceitam os mesmos opcionais da criação correspondente, sem `forceRegister`. O `token` é o do embarque a editar. Resposta 200 de exemplo: lista vazia.
- O `PATCH` responde 404 se o token não existir ou se o documento já estiver preenchido.
- Arquivar e desarquivar respondem `data.status` (exemplo: `success`), `data.msg` (integer) e `data.tokens` com as listas `updated` e `notUpdated`.

### 2.6 Rodoviário

**`GET /api/v3/road` — lista embarques rodoviários.** Query: `limit`, `offset`, `orderField`, `orderDirection` (todos string, obrigatórios) e `archived` (boolean, opcional). Cada item traz um subconjunto da lista geral: `token`, `modal`, `reference`, `informedShipmentType`, `transportDocument`, `shipment`, `origin`, `transitTime`, `destination`, `operator`, `eta`, `firstEta`, `transport`, `arrivalPlace`, `status`, `ce`, `warehouseReceiptDate`, `di`, `diRegisterDate`, `customsClearenceChannel`, `customsClearenceDate`, `operationDate`, `consignee`, `consigneeCode`, `freightForwarder`, `timeInPort`, `containerQty`, `shipmentModality`, `estimatedDeliveryDate`, `predictiveEta`, `ata` e `responsibleAnalyst`. O exemplo traz também `unavailable_data` e `total_rows`.

**`POST /api/v3/road` — cria embarque rodoviário.** Ver 2.4.

**`GET /api/v3/road/{token}` — detalhe do embarque rodoviário.** Ver 2.12.

### 2.7 Auto Pilot, PO, LI, colunas, envolvidos, armadores, saldo e navios

**Auto Pilot** (manifestos encontrados automaticamente para os consignatários ativados)

- `GET /api/v3/auto-pilot-shipment` — lista os embarques capturados. Query: `limit`, `offset`, `orderField`, `orderDirection` (string, obrigatórios) e `consignee[]` (array, opcional). Resposta: `data[]` e `totalRows` (integer).

| Campo de `data[]` | Tipo | Significado |
|---|---|---|
| `token` | string | Identificador do registro de Auto Pilot |
| `ceNumber` | string | Número do CE |
| `document` | string | Número do documento |
| `documentType` | string | Tipo do documento (exemplo: `bl`) |
| `consigneeCode` | string | CNPJ do consignatário, 14 caracteres alfanuméricos (spec) |
| `consigneeName` | string | Nome do consignatário |
| `modal` | integer | Modal (exemplo: 1) |
| `origin` | string | Origem (exemplo: "ITAPOÁ") |
| `status` | string | Situação (exemplo: `created`; demais valores NÃO CONSTAM) |
| `createdAt` | string | Data de captura |

- `PUT /api/v3/auto-pilot-shipment/register` — converte os registros em embarques. Corpo: `tokens` (lista, obrigatório). Resposta: `message`.
- `PUT /api/v3/auto-pilot-shipment/reject` — rejeita os registros. Corpo: `tokens` (lista, obrigatório). Resposta: `message`.

**Purchase Order (PO)**

- `GET /api/v3/purchase-order` — lista as POs. `limit` e `offset` (integer, obrigatórios) vão na query string, embora a especificação os declare como parâmetros de caminho. Resposta: `data[]` e `totalRows`.
- `GET /api/v3/purchase-order/{orderNumber}` — detalhe de uma PO.
- `POST /api/v3/purchase-order` — cria PO. Resposta: `message`.
- `PUT /api/v3/purchase-order/{orderNumber}` — edita PO. Resposta: `orderNumber`. Se o `partNumber` mudar, o item precisa ser vinculado de novo ao embarque (spec).

Corpo de criação e edição (a lista `required` da especificação cita `document`, que não existe entre as propriedades; o identificador é `orderNumber`):

| Campo | Tipo | Obrigatório | Significado |
|---|---|---|---|
| `orderNumber` | string | ver nota acima | Número da PO |
| `consigneeCode` | string | sim | CNPJ do consignatário (spec) |
| `consigneeName` | string | sim | Nome do consignatário |
| `supplier` | string, nullable | não | Fornecedor |
| `reference` | string, nullable | não | Referência livre |
| `orderDate` | string, nullable | não | Data do pedido (exemplo: `2024-01-01`) |
| `totalValue` | number (float) | sim | Valor total |
| `sapProcessType` | string, nullable | não | Tipo de processo no SAP (exemplo: `ZP01`) |
| `incoterm` | string, nullable | não | Incoterm |
| `currency` | string, nullable | não | Moeda |
| `payment` | string, nullable | não | Condição de pagamento (exemplo: `30D`) |
| `items[]` | array | sim | Itens |
| `items[].partNumber` | string | sim na edição | Código do item |
| `items[].ncm` | string, nullable | não | NCM |
| `items[].description` | string, nullable | não | Descrição |
| `items[].quantity` | integer | sim | Quantidade |
| `items[].availableQuantity` | integer | não | Quantidade ainda não vinculada |
| `items[].unitaryValue` | number (float) | sim na criação | Valor unitário |
| `items[].totalItemValue` | number (float) | sim na criação | Valor total do item |
| `items[].expectedDeliveryDate` | string, nullable | não | Entrega prevista |
| `items[].salesUnit` | string | não | Unidade de venda |
| `items[].costCenter` | string | não | Centro de custo |

Resposta da lista: `token`, `status`, `orderNumber`, `reference`, `orderDate`, `consigneeCode`, `consigneeName`, `supplier`, `totalValue`, `sapProcessType`, `incoterm`, `currency`, `payment` e `linkedItems[]` (`token`, `document`, `type` — exemplo `shipment` —, `statusId`).

Resposta do detalhe: os mesmos campos (com `issuanceDate` no lugar de `orderDate`) e `items[]` com os campos do corpo mais:

| Campo | Tipo | Significado |
|---|---|---|
| `items[].itemProgress.delivered` | integer | Quantidade entregue |
| `items[].itemProgress.actualLongitude` | integer | NÃO CONSTA (nome sugere posição; exemplo 0) |
| `items[].shipments[].token` | string | Token do embarque vinculado |
| `items[].shipments[].document` | string | Documento do embarque |
| `items[].shipments[].eta` | string | ETA do embarque |
| `items[].shipments[].quantity` | string | Quantidade do item nesse embarque |
| `items[].shipments[].status` | string | Status do embarque (exemplo: `vessel_arrived`) |
| `items[].shipments[].statusId` | string | Id do status (exemplo: 19) |

Situações da PO (enum `status`): `criada`, `pronta-para-transporte`, `em-transito`, `entregue`, `entregue-ao-destino-final`.

**Import License (LI)**

- `GET /api/v3/import-license` — lista as LIs. Parâmetros NÃO CONSTAM. Resposta: `data[]`, `unavailableRows` e `totalRows`.
- `POST /api/v3/import-license` — cadastra a LI e inicia a captura. Corpo: `document` (string, obrigatório, número da LI), `consigneeCode` (obrigatório), `consigneeName` (obrigatório) e `reference` (opcional). Resposta: `token`. Erro 409 em conflito.
- `GET /api/v3/import-license/{token}` — detalhe da LI.

| Campo | Tipo | Significado |
|---|---|---|
| `token` | string | Identificador da LI na Logcomex |
| `document` | string | Número da LI |
| `status` | string (enum) | Situação, ver abaixo |
| `statusId` | integer | Id da situação, de 1 a 11 (spec) |
| `consigneeCode`, `consigneeName` | string | Consignatário |
| `reference` | string | Referência livre |
| `shipmentValidation` | string | Validade para embarque |
| `customsValidation` | string | Validade para despacho |
| `registrationDate` | string | Data de registro |
| `shipmentRestrictionDate` | string | Data de restrição de embarque (só no detalhe) |
| `lastUpdateDate` | string | Última atualização na origem |
| `ncm` | string | NCM |
| `replacedDocument`, `replacementDocument` | string | LI substituída e LI substitutiva |
| `createdAt`, `updatedAt` | string | Datas do registro |
| `consents[]` | array | Anuências por órgão (só no detalhe) |
| `consents[].status`, `consents[].statusId` | string, integer | Situação da anuência (mesmo enum) |
| `consents[].consentingDepartment` | string | Órgão anuente (exemplos: INMETRO, ANVISA) |
| `consents[].situationDate` | string | Data da situação |
| `consents[].shipmentValidation`, `consents[].customsValidation`, `consents[].shipmentRestrictionDate` | string | Validades e restrição |
| `consents[].administrativeTreatmentName` | string | Tratamento administrativo |
| `consents[].consentText` | string | Texto da anuência |
| `consents[].createdAt`, `consents[].updatedAt` | string | Datas do registro |
| `linkedItems[]` (`type`, `document`, `token`, `status`) | array | Embarques vinculados |
| `documentFile.path`, `documentFile.dateTime` | string | Endereço do PDF da LI e data (só no detalhe) |

As 11 situações da LI (`statusId` — `status`):

| Id | Valor | Leitura |
|---|---|---|
| 1 | `for-analysis` | Para análise |
| 2 | `under-analysis` | Em análise |
| 3 | `in-demand` | Em exigência |
| 4 | `rejected` | Indeferida |
| 5 | `granted` | Deferida |
| 6 | `judicially-granted` | Deferida por decisão judicial |
| 7 | `extended-grant` | Deferida com prorrogação |
| 8 | `judicially-granted-extended` | Deferida judicialmente com prorrogação |
| 9 | `canceled` | Cancelada |
| 10 | `processing` | Em processamento |
| 11 | `not-enable` | Não habilitado |

**Colunas personalizadas**

- `GET /api/v3/custom-columns` — lista. Resposta: lista de `id` (integer), `slug`, `name`, `parameters` (object, nullable), `permission`, `type` e `editable` (boolean).
- `POST /api/v3/custom-columns` — cria. Corpo, todos obrigatórios: `name`, `type`, `permission`, `referenceColumnType`. Resposta: `id` e os mesmos campos.
- `PATCH /api/v3/custom-columns/{customColumnId}` — edita. Mesmo corpo.
- `DELETE /api/v3/custom-columns/{customColumnId}` — exclui. `customColumnId` é integer.

Enumerações: `type` = `text`, `date`, `number`; `permission` = `all`, `only-me`; `referenceColumnType` = `multimodal` (embarque), `import-license`, `purchase-order`.

**Envolvidos**

- `POST /api/v3/involved` — cadastra uma empresa envolvida. Corpo: `name` (string, obrigatório), `type` (string, obrigatório: `consignee`, `importer` ou `exporter`, conforme a descrição) e `document` (string, nullable). Resposta: `message`. Listagem de envolvidos: NÃO CONSTA.

**Armadores**

- `GET /api/v3/shipowners` — lista os armadores aceitos no campo `shipowner`. Resposta: `data[]` com `slug` e `name`. O exemplo traz 132 armadores; a central de ajuda lista 177.

**Saldo**

- `GET /api/v3/balance` — consumo da franquia. Resposta: `data.registered` (number, embarques já cadastrados) e `data.total` (number, limite do plano).

**Programação de navios**

- `GET /api/v3/vessel-schedule` — escalas encontradas pela captura da Logcomex.

| Parâmetro (query) | Tipo | Obrigatório | Observação |
|---|---|---|---|
| `limit`, `offset` | string | sim | Paginação |
| `orderField`, `orderDirection` | string | não | Ordenação |
| `period` | array de string | não | Intervalo de partidas previstas |
| `shipowner` | array de string | não | Armador |
| `vessel` | array de string | não | Navio |
| `departurePort` | array de string | não | Porto de partida |

| Campo de `data[]` | Tipo | Significado |
|---|---|---|
| `shipownerSlug`, `shipownerName` | string | Armador |
| `voyage` | string | Viagem |
| `vessel` | string | Navio |
| `portCode`, `portName` | string | Porto da escala (exemplo: `BRSSA`, Salvador) |
| `terminalCode`, `terminalName` | string | Terminal |
| `firstEta`, `previousEta`, `currentEta` | string | Primeira, anterior e atual previsão de chegada |
| `firstEtd`, `previousEtd`, `currentEtd` | string | Idem para a partida |
| `firstDraftDeadline`, `previousDraftDeadline`, `currentDraftDeadline` | string | Prazo de draft |
| `firstCargoDeadline`, `previousCargoDeadline`, `currentCargoDeadline` | string | Prazo de carga |
| `firstVgmDeadline`, `previousVgmDeadline`, `currentVgmDeadline` | string | Prazo de VGM |

Mais `totalRows` (integer).

### 2.8 Webhook

**`POST` para a URL configurada pelo cliente — aviso de mudança de status, ETD ou ETA.** A Logcomex envia o embarque inteiro; o receptor deve responder 200.

- Como cadastrar a URL: NÃO CONSTA.
- Assinatura, segredo ou cabeçalho de verificação: NÃO CONSTA.
- Reenvio em caso de falha: NÃO CONSTA.
- Campo que diga qual evento disparou o aviso: NÃO CONSTA. Compare `statusSlug`, `eta` e `etd` com o que já está gravado.

Corpo:

| Campo | Tipo | Obrigatório | Significado |
|---|---|---|---|
| `modal` | integer | sim | 1 = marítimo, 2 = aéreo, 3 = rodoviário (spec) |
| `token` | string | sim | Token do embarque (spec) |
| `common` | object | sim | Dados comuns a todos os modais |
| `custom` | object | não | Dados do modal; o formato depende de `modal` |

Campos de `common`:

| Grupo | Campos (tipo) |
|---|---|
| Identificação | `id` (integer), `token`, `shipmentToken`, `reference`, `transportDocument`, `informedDocument`, `informedShipmentType`, `customerId` (integer), `customer`, `userId` (integer), `userEmail`, `userName`, `userAccess` (array de integer), `priority` (integer), `visible` (boolean), `responsibleAnalyst` (nullable) |
| Modal e origem do dado | `multimodalModalId` (integer), `multimodalSourceId` (integer), `internationalLogisticToken`, `internationalLogisticCode`, `internationalLogisticType`, `internationalLogisticConsolidationSource`, `aduaneiroExpoToken` (nullable) |
| Status | `multimodalStatusId` (integer, id da seção 2.15), `statusName`, `statusSlug`, `lastStatusUpdatedAt` (date-time), `multimodalAdditionalStatusInformationId` (integer, nullable), `multimodalAdditionalStatusInformationSlug` (nullable), `cargoSituationSlug` (nullable), `internationalLogisticCompletedSlug` (nullable) |
| Partes | `consignee`, `consigneeCode`, `informedConsigneeCode`, `informedConsigneeName`, `importInvolvedCode`, `importInvolvedName`, `exportInvolvedCode`, `exportInvolvedName`, `freightForwarder` (todos nullable) |
| Rota | `originCountry`, `originCountryCode`, `destinationCountry`, `destinationCountryCode`, `loadingPort`, `destinationPort`, `arrivalPlace` (nullable), `cargoOrigin`, `cargoDestination` (nullable), `itinerary` (nullable), `transitTime` |
| Navio | `internationalLogisticShipowner`, `internationalLogisticVessel`, `nextTransport`, `finalTransport`, `internationalLogisticVesselLatitude`, `internationalLogisticVesselLongitude`, `internationalLogisticVesselRoutePath` (object) |
| Datas de viagem | `firstEtd`, `etd`, `atd`, `firstEta`, `eta` (nullable), `predictiveEta` (nullable), `ata` (nullable), `shipmentDate` (nullable), `arrivalDate` (nullable), `operationDate` (nullable) — todos date-time |
| Aduana | `ceNumber`, `diNumber`, `diChannel`, `diRegistrationDate`, `diCustomsClearanceDate`, `duimpNumber`, `duimpChannel`, `duimpRegistrationDate`, `duimpCustomsClearanceDate`, `hasDuimp` (boolean), `warehouseReceiptDate`, `customsBindedAt` (todos nullable, exceto `hasDuimp`) |
| Free time | `freeTime` (string, nullable), `portFee` (string, nullable) |
| Controle | `createdAt`, `updatedAt`, `deletedAt` (nullable), `multimodalCreatedAt`, `lastCapturedAt` (nullable), `internationalLogisticCaptationUpdatedAt`, `archivedAt` (nullable), `archivedSource` (nullable), `archiveRuleSlug` (nullable), `cooldownDaysToArchive` (integer, nullable) |
| Listas | `followUps[]` (2.14), `containerEvents[]` (2.14), `documents[]`, `customColumns[]`, `linkedItems[]` (objetos), `linkedPurchaseOrderItems[]` (objetos) |

`common.documents[]`: `name`, `url`, `responsible`, `createdAt` (date-time), `fileToken`, `folderToken`.

`common.customColumns[]`: `name`, `type`, `value` (object), `slug`, `userId` (integer), `customerId` (integer), `permission`, `parameters` (object), `referenceColumnType`.

`custom` quando `modal` = 1 (`MaritimeCustomDetails`):

| Campo | Tipo | Significado |
|---|---|---|
| `modal` | integer (1) | Identificador do modal (spec) |
| `duimpStatus`, `diStatus` | string | Situação da DUIMP e da DI (spec) |
| `shipmentModality` | string | Modalidade do embarque (spec) |
| `shipownerSlug`, `shipownerName` | string | Armador (spec) |
| `demurrage` | object | Dados de demurrage; estrutura NÃO CONSTA |
| `estimatedDate` | object | Data estimada; estrutura NÃO CONSTA |
| `originPortLocode`, `loadingPortLocode`, `destinationPortLocode` | string | LOCODE dos portos (spec) |
| `mapUrl` | string | Endereço do mapa (spec) |
| `mapAvailable` | boolean | Indica se há mapa (spec) |
| `loadInformationBlock.movementDetails.tableInformation[]` | array | Uma linha por contêiner, ver 2.13 |
| `loadInformationBlock.movementDetails.volumeDetails` | object | `cargoType`, `packing`, `volumesQuantity` (integer), `tableInformation[]` e `tableTotal`, ver 2.13 |
| `loadInformationBlock.roadInformationBlock` | object | Trecho rodoviário, quando houver: `origin`, `destination` e `cargoInformation[]` com `cargoCode`, `lastLatitude` (number), `lastLongitude` (number), `coordinateReceivedAt` (date-time), `eta`, `transitStartedAt` (date-time), `transitFinishedAt` (date-time), `currentLocation` |

`custom` quando `modal` = 2 (`AerialCustomDetails`): `modal` (2), `id`, `multimodalId`, `awb`, `hwb`, `originCountry`, `provenanceCountry`, `departureAirport`, `destinationCountry`, `urfPlace`, `freightType`, `freightCurrency`, `freightValue` (number), `entranceTerm`, `dtaNumber`, `dtaDestination`, `customsEnclosure`, `newEntranceTerm`, `diStatus`, `diType`, `dispatchModality`, `diConsignee`, `mantraConsignee`, `airline`, `warehouse`, `damages`, `volume` (number), `quantity` (integer), `documentWeight`, `mantraWeight`, `createdAt`, `updatedAt`, `deletedAt`, `shipmentType`, `deliveredToTransportationDate` (date-time), `documentEmissionDate` (date-time), `originAirport`, `destinationAirport`, `multimodalAerialFlightCompanyId` (integer), `flightNumber`, `customsCaptationSourceSlug`, `shipmentModalityId` (integer), `duimpStatus`, `flightCompanyName`, `shipmentModality`. Quase todos são nullable.

`custom` quando `modal` = 3 (`RoadCustomDetails`): `modal` (3), `truckPlate`, `driverName`, `route`, `origin`, `destination`, `estimatedArrivalDate` (date-time), `estimatedDepartureDate` (date-time), `cargoType`, `weight` (number), `volume` (number), `pieces` (integer), `currentLocation`, `lastUpdate` (date-time), `status`, `customsStatus`, `customsClearanceDate` (date-time).

### 2.9 Esquema do item da lista (`GET /api/v3/shipments`)

| Campo | Tipo | Significado |
|---|---|---|
| `token` | string | Identificador do embarque nas demais chamadas |
| `modal` | string | `Maritimo`, `Aereo` ou `Rodoviario` (valores dos exemplos) |
| `reference` | string | Referência do cliente |
| `informedShipmentType` | string | Tipo informado no cadastro (exemplo: `others`) |
| `transportDocument` | string | Documento de transporte |
| `shipment` | string | Número interno do embarque |
| `origin`, `destination` | string | Origem e destino |
| `transitTime` | string | Tempo de trânsito |
| `operator` | string | Armador ou transportador |
| `transport` | string | Navio ou veículo atual |
| `nextTransport` | string | Próximo navio (spec) |
| `finalTransport` | string | Último navio (spec) |
| `eta`, `firstEta` | string | Chegada prevista atual e primeira previsão |
| `etd`, `firstEtd` | string | Partida prevista atual e primeira previsão |
| `predictiveEta` | string (date) | Chegada prevista pelo modelo da Logcomex |
| `ata`, `atd` | string (date) | Chegada e partida reais |
| `estimatedDeliveryDate` | string | Entrega prevista |
| `arrivalPlace` | string | Local de chegada |
| `status` | string | Nome do status atual (seção 2.15) |
| `ce` | string | Número do CE Mercante |
| `warehouseReceiptDate` | string (date) | Data de armazenamento (presença de carga) |
| `di` | string | Número da DI |
| `diRegisterDate` | string (date) | Registro da DI |
| `customsClearenceChannel` | string | Canal de parametrização (exemplo: "Verde") |
| `customsClearenceDate` | string (date) | Data do desembaraço |
| `operationDate` | string (date) | Data da operação |
| `consignee`, `consigneeCode` | string | Consignatário e CNPJ |
| `importerCode`, `importerName` | string | Importador |
| `exporterCode`, `exporterName` | string | Exportador informado no cadastro |
| `freightForwarder` | string | Agente de carga |
| `timeInPort` | string | Dias no porto |
| `containers` | string | Números dos contêineres, separados por vírgula |
| `containerQty` | string | Quantidade de contêineres |
| `shipmentModality` | string | Importação, exportação ou nacional |
| `trackingCode` | string | Código de rastreio (rodoviário) |
| `loadType` | string | `full`, `empty` ou `others` (spec) |
| `responsibleAnalyst` | string | Analista responsável (spec) |
| `customColumnsValues[]` | array | Valores das colunas personalizadas (spec) |
| `weekNumber` | só exemplo | Semana do ano |

`customColumnsValues[]`: `id`, `custom_column_id`, `reference_columnable_type`, `reference_columnable_id`, `value` (array de string), `updated_by_user_id`, `created_at`, `updated_at`, `deleted_at` (nullable), `slug`, `name`, `parameters` (nullable), `permission`, `type`.

Cuidado: o esquema declara `data` como objeto, mas o exemplo devolve uma lista; e o exemplo traz a chave `loafType`, erro de digitação de `loadType`.

### 2.10 Esquema completo do embarque marítimo (`GET /api/v3/shipments/{token}`)

O esquema tem 97 propriedades; o exemplo traz seis que não estão nele.

**Identificação e status**

| Campo | Tipo | Significado |
|---|---|---|
| `modal` | string | `Maritimo` no exemplo |
| `shipment` | string | Número interno do embarque |
| `transportDocument` | string | Documento de transporte |
| `documentType` | string | Tipo do documento: `BL`, `HBL` (spec) |
| `house` | string | Número do house |
| `status` | string | Nome do status atual |
| `statusId` | integer | Id do status atual, seção 2.15 (spec) |
| `statusDate` | string (date) | Data do status atual |
| `shipmentModality` | string | Importação ou exportação |
| `operationType` | string | Tipo de operação |
| `responsibleAnalyst` | string | Analista responsável |
| `archivedAt`, `isArchived` | string (date), boolean | Arquivamento |

**Datas e previsões**

| Campo | Tipo | Significado |
|---|---|---|
| `etd`, `firstEtd` | string (date) | Partida prevista atual e primeira previsão |
| `atd` | string | Partida real |
| `eta`, `firstEta` | string (date) | Chegada prevista atual e primeira previsão |
| `predictiveEta` | string | Chegada prevista pelo modelo da Logcomex |
| `ata` | string | Chegada real |
| `estimatedDateDocking` | string (date), nullable | Atracação prevista, quando o navio ainda não atracou (spec) |
| `effectiveDateDocking` | string (date), nullable | Atracação efetiva, quando já atracou (spec) |
| `dockingPort` | string, nullable | Porto de atracação, por exemplo o LOCODE (spec) |
| `operationDate` | string (date) | Data da operação |
| `blEmissionDate` | string | Emissão do BL (spec) |
| `ceEmissionDate` | string | Emissão do CE |
| `datetimeManifestClosure` | string | Fechamento do manifesto (spec) |

**Partes**

| Campo | Tipo | Significado |
|---|---|---|
| `consignee` | string | Consignatário, com CNPJ no exemplo |
| `importerCode`, `importerName` | string | Importador |
| `exporterCode`, `exporterName` | string | Exportador informado no cadastro |
| `shipper` | string | Embarcador declarado no conhecimento |
| `notify` | string | Parte a notificar |
| `freightForwarder` | string | Agente de carga |
| `shippingAgency` | string | Agência marítima |
| `companyNvocc` | string | Código e nome da empresa de navegação ou NVOCC (spec) |

**Rota e navio**

| Campo | Tipo | Significado |
|---|---|---|
| `originCountry`, `destinationCountry` | string | Países de origem e destino |
| `loadingPort`, `loadingPortLocode` | string | Porto de carregamento e LOCODE |
| `originPortLocode` | string | LOCODE do porto de origem |
| `loadingPortName`, `loadingPortCode` | string | Nome e código do porto de carregamento (spec) |
| `destinationPort`, `destinationPortLocode` | string | Porto de destino e LOCODE |
| `dischargePortName`, `dischargePortCode` | string | Nome e código do porto de descarga (spec) |
| `dischargeTerminal`, `dischargeTerminalCode` | string | Terminal de descarga: nome e código (spec) |
| `arrivalPlace` | string | Local de chegada |
| `shipownerName`, `shipownerSlug` | string | Armador |
| `carrier` | string | Transportador |
| `vessel`, `vesselImo` | string | Navio e número IMO |
| `voyage` | string | Viagem |
| `internationalLogisticVesselLatitude`, `internationalLogisticVesselLongitude` | string | Posição atual do navio |
| `coordinates[].actualLatitude`, `coordinates[].actualLongitude` | string | Posição atual |
| `coordinates[].vesselRoute[].type` | string | Tipo do trecho (exemplo: `SEA`) |
| `coordinates[].vesselRoute[].coordenates[]` | array | Pontos da rota: `lat` e `long` no esquema, `lat` e `lng` no exemplo |

**CE Mercante e manifesto**

| Campo | Tipo | Significado |
|---|---|---|
| `ce` | string | Número do CE |
| `masterCE` | string | CE do master |
| `manifest` | string | Número do manifesto |
| `manifestObservations` | string | Observações do manifesto |
| `ceBlock` | boolean | CE com bloqueio (spec) |
| `afrmmReview` | boolean | AFRMM em revisão (spec) |
| `afrmmPendency` | boolean | Pendência de AFRMM (spec) |
| `pendingMaritimeTransit` | boolean | Trânsito marítimo pendente (spec) |
| `serviceBl` | boolean | BL de serviço (spec) |
| `rectificationPendingAnalysis` | boolean | Retificação aguardando análise (spec) |
| `trafficType` | string | Tipo de tráfego (spec) |
| `ceInclusionUpdates[]` | array | Quem incluiu ou alterou o CE: `name`, `cpf`, `document`, `type`, `typeCode`, `ip`, `dateTime` (spec) |

**Carga e frete**

| Campo | Tipo | Significado |
|---|---|---|
| `cargoType` | string | Tipo de carga (exemplo: `CONTAINER`) |
| `hsCode` | string | Códigos HS, separados por vírgula |
| `commodityDescription` | string | Descrição da mercadoria |
| `freightPrice` | string | Valor do frete |
| `freightCurrency`, `freightCurrencyCode` | string | Moeda do frete e código (spec para o código) |
| `typeOfPayment` | string | Modalidade de pagamento (exemplo: `COLLECT`) |
| `freightComponents[]` | array | Componentes do frete: `name`, `currencyCode`, `currencyDescription`, `value` (integer), `paymentType` (spec) |

**Aduana**

| Campo | Tipo | Significado |
|---|---|---|
| `dta`, `dtaStatus` | string | Número e situação da DTA |
| `dtaOrigin`, `dtaDestination`, `destinationCustomsOffice` | só exemplo | Origem e destino da DTA e unidade de destino |
| `warehouseReceiptDate` | só exemplo | Data de armazenamento (presença de carga) |
| `di`, `diStatus`, `diType` | string | Número, situação e tipo da DI (exemplo de tipo: `CONSUMO`) |
| `diRegisterDate` | string (date) | Registro da DI |
| `duimp`, `duimpStatus` | string | Número e situação da DUIMP |
| `duimpRegisterDate` | string (date) | Registro da DUIMP |
| `customsClearenceChannel` | string | Canal de parametrização (exemplo: "Verde") |
| `customsClearanceDate` | string (date) | Data do desembaraço; no exemplo a chave é `customsClearenceDate` |
| `customsNode` | string | No exemplo a chave é `customsMode` (valor "Normal") |

O conector deve aceitar as duas grafias de `customsClearanceDate`/`customsClearenceDate` e de `customsNode`/`customsMode`.

**Listas**

| Campo | Significado |
|---|---|
| `historic[]` | Linha do tempo do embarque, seção 2.14 |
| `containers[]` | Contêineres, seção 2.13 |
| `document[]` | Arquivos: `document` (nome, por exemplo "PDFdaDI", "XMLdaDI", "PDFdaCI"), `url`, `dateTime` |
| `linkedItems[]` | LIs vinculadas: `document`, `status`, `token`, `type` (`import-license`), `issuanceDate`, `authorizationDate`, `shipmentExpirationDate`, `customsExpirationDate`, `approvalDate`, `shipmentRestrictionDate` e `consents[]` com `status`, `consentingDepartment`, `situationDate`, `shipmentValidation`, `customsValidation`, `shipmentRestrictionDate`, `administrativeTreatmentName`, `consentText` (spec) |
| `linkedPurchaseOrderItems[]` | POs vinculadas: `token`, `status`, `orderNumber`, `reference`, `orderDate`, `consigneeCode`, `consigneeName`, `supplier`, `totalValue`, `sapProcessType`, `incoterm`, `currency`, `payment` e `items[]` com `partNumber`, `ncm`, `description`, `quantity`, `unitaryValue`, `totalItemValue`, `expectedDeliveryDate`, `salesUnit`, `costCenter` (spec) |

### 2.11 Esquema do embarque aéreo

| Grupo | Campos (tipo) |
|---|---|
| Identificação | `modal` (`Aereo` no exemplo), `reference`, `awb`, `hwb`, `customer`, `registerDate` (date), `lastCheck` (date), `shipmentModality`, `responsibleAnalyst`, `archivedAt` (date), `isArchived` (boolean) |
| Status | `status`, `statusId` (integer, seção 2.15), `statusDate` (date), `historic[]` |
| Datas | `eta`, `firstEta`, `etd`, `firstEtd` (date) |
| Partes | `consignee`, `importerCode`, `importerName`, `exporterCode`, `exporterName`, `diConsignee`, `duimpConsignee`, `airline`, `freightForwarder`; só exemplo: `mantraConsignee`, `flightCompanyName` |
| Rota | `originCountry`, `airportDeparture`, `destinationCountry`, `entrancePlace`, `arrivalPlace`; só exemplo: `originAirport`, `destinationAirport`, `flightNumber` |
| Posição | `coordinates.actualLatitude`, `coordinates.actualLongitude`, `coordinates.vesselRoute[]` com `type` e `coordenates[]` (`lat`, `lng`, number) |
| Frete e carga | `freightPrice`, `typeOfPayment`, `freightCurrency`, `volume` (number), `awbGrossWeight` (number), `mantraGrossWeight` (number), `warehouse`, `damages`; só exemplo: `quantity` |
| Aduana | `entranceTerm`, `newEntranceTerm`, `dta`, `dtaDestination`, `diStatus`, `diType`, `duimp`, `duimpStatus`; só exemplo: `di`, `customsClearenceChannel`, `customsMode` |
| Listas | `document[]` (`document`, `url`, `dateTime`), `linkedItems[]` (`document`, `status`, `token`, `type`) |

### 2.12 Esquema do embarque rodoviário (`GET /api/v3/road/{token}`)

| Campo | Tipo | Significado |
|---|---|---|
| `modal` | string | `Rodoviario` no exemplo |
| `transportDocument` | string | Documento de transporte |
| `reference` | string | Referência do cliente |
| `trackingCode` | string | Código de rastreio |
| `transporter` | string | Transportadora |
| `loadType` | string | `full`, `empty` ou `others` |
| `origin`, `destination` | string | Origem e destino |
| `eta`, `firstEta` | string (date) | Chegada prevista |
| `status` | string | Nome do status |
| `statusId` | integer | 46, 32 ou 33 (spec) |
| `statusDate` | string (date) | Data do status |
| `lastLatitude`, `lastLongitude` | string | Última posição |
| `consignee` | string | Consignatário |
| `responsibleAnalyst` | string | Analista responsável |
| `historic[]` | array | `description`, `dateTime` (date), `location`, `hasOccurred` (boolean), `status` |

Só no exemplo: `shipmentModality` ("Nacional"), `firstEtd`, `notify`, `archivedAt`, `isArchived`.

### 2.13 Esquema de contêiner, free time e taxas

No detalhe marítimo, `containers` é declarado como lista, mas o exemplo devolve um objeto cuja chave é o número do contêiner. Trate os dois formatos. Cada contêiner tem três blocos:

**`events[]`** — eventos logísticos do contêiner, seção 2.14.

**`movement`** — permanência e custos:

| Campo | Tipo | Significado |
|---|---|---|
| `container` | string | Número do contêiner |
| `lastEvent` | string | Último evento em texto (exemplo: "Container Vazio Devolvido Manaus (27/04/2023)") |
| `unloadDate` | string | Data de descarga |
| `devolutionDate` | string | Data de devolução do vazio |
| `timeInPort` | string | Dias no porto (número no exemplo) |
| `freeTime` | integer | Dias livres |
| `portFee` | number (float) | Diária informada |
| `calculatedPortFee` | number (float) | Valor calculado |
| `exceededDemurrageDays` | integer | Dias além do free time |

**`volume`** — dados físicos:

| Campo | Tipo | Significado |
|---|---|---|
| `container` | string | Número do contêiner |
| `volume` | number | Volume |
| `dangerousGoods` | string | Carga perigosa |
| `seal` | string | Lacre |
| `type` | string | Tipo (exemplo: "HIGH CUBE(40'/9'6)") |
| `grossWeight` | number | Peso bruto |
| `tare` | number | Tara |

No webhook, os mesmos dados vêm em `custom.loadInformationBlock.movementDetails`:

- `tableInformation[]`: `container`, `followUpDescription`, `followUpEvent`, `followUpDetails`, `unloadDate`, `devolutionDate`, `timeInPort` (integer), `freeTime`, `portFee`, `calculatedPortFee`, `exceededDemurrageDays` (integer), `demurrageStatus` (valores NÃO CONSTAM).
- `volumeDetails.tableInformation[]`: `container`, `seal`, `type`, `grossWeight`, `tara`, `volume`, `dangerousGood`.
- `volumeDetails.tableTotal`: `totalContainers` (integer), `totalTeus`, `totalGrossWeight`, `totalTara`, `totalVolume`.

Free time e diária entram pela criação ou edição do embarque (`freeTime`, `portFee`). Fórmula de `calculatedPortFee`: NÃO CONSTA.

### 2.14 Esquema de evento

Há quatro formatos de evento.

**a) `historic[]` — linha do tempo do embarque (detalhe marítimo, aéreo e rodoviário)**

| Campo | Tipo | Significado |
|---|---|---|
| `description` | string | Nome do evento em português |
| `eventSlug` | string | Identificador do evento; vem vazio em alguns eventos do exemplo |
| `dateTime` | string (date) | Data e hora (real ou prevista) |
| `locationCode`, `location` | string | Código e nome do local (marítimo) |
| `vessel`, `vesselImo`, `voyage` | string | Navio, IMO e viagem (marítimo) |
| `hasOccurred` | boolean | Verdadeiro se já aconteceu |
| `status` | boolean no esquema; string nos exemplos | Marcador da linha do tempo: `checked`, `current`, `pending` ou `estimated` |
| `statusId` | integer | No exemplo vale 1; significado NÃO CONSTA |
| `isCustoms` | boolean | Verdadeiro para evento aduaneiro, falso para logístico (marítimo) |
| `multimodalStatusId` | integer | Id de status da seção 2.15 (spec) |

**b) `containers[].events[]` — eventos por contêiner (detalhe marítimo)**

| Campo | Tipo | Significado |
|---|---|---|
| `type` | string | `sea` ou `land` (spec) |
| `locode` | string | LOCODE do local (spec) |
| `voyage` | string | Viagem (spec) |
| `eventId` | integer | Id do evento (spec); numeração própria, que não segue os ids de status da seção 2.15 |
| `eventDate` | string | Data do evento (spec) |
| `description` | string | Nome do evento (spec) |
| `eventSlug` | string | Identificador do evento (spec) |
| `vesselImo` | integer | IMO do navio (spec) |
| `vesselName` | string | Nome do navio (spec) |
| `hasOccurred` | boolean | Verdadeiro se já aconteceu (spec) |
| `translatedDescriptions` | `pt`, `en`, `es` | Nome do evento nos três idiomas (spec) |

**c) `common.followUps[]` — linha do tempo no webhook**

| Campo | Tipo | Significado |
|---|---|---|
| `id` | integer | Id do registro |
| `description` | string | Nome do evento |
| `date_time` | string (date-time) | Data e hora |
| `follow_up_order` | integer | Ordem na linha do tempo |
| `type` | integer | Tipo; valores NÃO CONSTAM |
| `event_slug` | string | Identificador do evento |
| `multimodal_follow_up_event_id` | integer | Id do evento |
| `has_occurred` | boolean | Verdadeiro se já aconteceu |
| `location` | string, nullable | Local |
| `vessel_name`, `vessel_imo` | string | Navio |
| `port_locode`, `port_name` | string | Porto |
| `voyage` | string | Viagem |
| `complement` | string, nullable | Complemento |
| `emailsToNotify` | array de string, nullable | E-mails avisados |
| `event_multimodal_status_id` | integer | Id de status da seção 2.15 |
| `status` | string (enum) | `checked`, `radarOff`, `radarOn`, `pending`, `current`, `estimated` |

**d) `common.containerEvents[]` — eventos por contêiner no webhook**

Cada item tem `container` (string) e `events[]` com `type`, `locode`, `voyage` (nullable), `eventId` (integer), `eventDate` (date-time), `eventSlug`, `vesselImo` (nullable), `vesselName` (nullable) e `hasOccurred` (boolean).

**Marcadores da linha do tempo** (único enum declarado para eles): `checked` (já ocorreu), `current` (etapa atual), `pending` (ainda não ocorreu), `estimated` (data prevista), `radarOff` e `radarOn` (significado NÃO CONSTA; um exemplo aéreo traz o evento "Representante nao habilitado no radar - Atualizaçao Indisponivel").

**Todos os identificadores de evento (`eventSlug`) que aparecem na especificação**

| `eventSlug` | Nome no exemplo | Modal | Tipo |
|---|---|---|---|
| `container_empty_to_shipper` | Container Vazio Retirado | Marítimo | Logístico (`type` `land`, `eventId` 23) |
| `container_arrival_at_first_port` | Chegada Porto de Carregamento | Marítimo | Logístico (`land`, `eventId` 21 no exemplo) |
| `loaded_on_board` | Carregado a bordo | Marítimo | Logístico (`sea`, `eventId` 20 no exemplo) |
| `discharged_in_transshipment` | Descarregado no Porto de Transbordo | Marítimo | Logístico |
| `discharged_in_final_port` | Descarregada | Marítimo | Logístico (`isCustoms` falso) |
| `vessel_arrival` | Chegada no destino final | Marítimo | Logístico (`isCustoms` falso) |
| `vessel_arrived` | aparece como `status` de embarque dentro da PO, com `statusId` 19 | Marítimo | Logístico |
| `manifested` | Manifestada | Marítimo | Aduaneiro (`isCustoms` verdadeiro) |
| `di_registered` | Registro DI | Marítimo e aéreo | Aduaneiro |
| `di_waiting_for_parameterization` | DI aguardando parametrização | Marítimo | Aduaneiro |
| `di_awaiting_delivery_of_documents_by_the_importer` | DI aguardando entrega de documentos pelo importador | Marítimo | Aduaneiro |
| `di_awaiting_tax_analysis` | DI aguardando analise fiscal | Marítimo | Aduaneiro |
| `di_with_tax_requirement` | DI com exigencia fiscal, consultar Siscomex | Marítimo | Aduaneiro |
| `di_cleared_delivery_authorized` | DI desembaraçada entrega autorizada | Marítimo | Aduaneiro |
| `delivered_to_transport` | Liberado pra carregamento | Marítimo | Aduaneiro |
| `dta_registered` | Registro DTA | Aéreo | Aduaneiro |
| `waiting_customs_clearance` | Aguardando Desembaraçado | Aéreo | Aduaneiro |
| `di_cleared` | DI Desembaraçada | Aéreo | Aduaneiro |
| `delivered_to_transportation` | Entregue para Transporte | Aéreo | Aduaneiro |
| `road_transit_started` | Trânsito rodoviário iniciado | Rodoviário | Logístico |
| `road_transit_concluded` | Trânsito rodoviário concluído | Rodoviário | Logístico |

Eventos do exemplo sem `eventSlug`: "Armazenada" (marítimo, aduaneiro), "Aguardando Chegada" e "Representante nao habilitado no radar - Atualizaçao Indisponivel" (aéreo).

Os `eventId` dos exemplos de resposta (23, 21 e 20) não seguem a tabela de status: nela, "Carregado a bordo" é 15 e "Chegada Porto de Carregamento" é 25. Só o 23 coincide. Use `eventSlug` como chave do evento, não `eventId`.

A lista completa de `eventSlug` NÃO CONSTA: a especificação só mostra os 21 acima. A lista completa de nomes vem pelos status da seção 2.15.

### 2.15 Todos os status de embarque (`statusId` e `multimodalStatusId`)

A especificação traz a lista plana de 66 ids na descrição de `statusId`. O agrupamento por modal e tipo abaixo é meu, feito pelos nomes; a grafia dos nomes é a da especificação.

**Controle do cadastro (qualquer modal)**

| Id | Nome |
|---|---|
| 47 | Pré-embarque |
| 11 | Verificando Embarque |
| 21 | Embarque não encontrado |
| 13 | Não Autorizado |
| 14 | Expirado |
| 49 | Processando documento |
| 50 | Falha no processamento do documento |
| 10 | Logística Internacional |

**Marítimo — logístico**

| Id | Nome |
|---|---|
| 23 | Container Vazio Retirado |
| 24 | Container Coletado na Origem |
| 25 | Chegada Porto de Carregamento |
| 22 | Aguardando Carregamento do Navio |
| 15 | Carregado a bordo |
| 16 | Saída do Navio |
| 30 | Chegada Porto Transbordo |
| 17 | Descarregado no Porto de Transbordo |
| 31 | Transbordo Navio |
| 28 | Atraso no Transbordo |
| 18 | Carregado no Porto de Transbordo |
| 29 | Saída Porto Transbordo |
| 19 | Chegada do Navio |
| 12 | Chegada |
| 20 | Descarregado no Porto de Destino |
| 26 | Transito Terrestre |
| 66 | Container Desovado |
| 65 | Devolução Parcial |
| 27 | Container Vazio Devolvido |

**Aéreo — logístico**

| Id | Nome |
|---|---|
| 37 | Reserva confirmada |
| 45 | Reserva Alterada |
| 38 | Entregue para Cia Aérea |
| 39 | Voo Confirmado |
| 40 | Saída Aeroporto Origem |
| 41 | Chegada Conexão |
| 42 | Voo Confirmado na Conexão |
| 43 | Saída Conexão |
| 44 | Chegada Aeroporto Destino |
| 48 | Entregue pela Cia Aérea |

A central de ajuda cita "Reserva Confirmada" também como etapa inicial de embarque marítimo, então o 37 pode valer para os dois modais.

**Rodoviário — logístico**

| Id | Nome |
|---|---|
| 46 | Aguardando Coleta |
| 32 | Trânsito rodoviário iniciado |
| 33 | Trânsito rodoviário finalizado |

**Aduaneiro — importação por DI e trânsito (DTA)**

| Id | Nome |
|---|---|
| 9 | Manifestada |
| 8 | Registro Presença de Carga |
| 7 | Registro DTA |
| 6 | DTA Concluída |
| 5 | Registro DI |
| 4 | Aguardando desembaraço |
| 3 | DI Desembaraçada |
| 2 | Liberado pra carregamento |
| 1 | Entregue para Transporte |

**Aduaneiro — importação por DUIMP**

| Id | Nome |
|---|---|
| 62 | DUIMP REGISTRADA |
| 53 | DUIMP CARGA VINCULADA |
| 60 | DUIMP DOCUMENTOS RECEPCIONADOS |
| 59 | DUIMP DISTRIBUÍDA PARA CONFERÊNCIA |
| 54 | DUIMP COM EXIGÊNCIA |
| 61 | DUIMP LIBERAÇÃO DA CONFERÊNCIA |
| 57 | DUIMP DESEMBARAÇO AUTORIZADO |
| 55 | DUIMP DESEMBARAÇADA |
| 56 | DUIMP DESEMBARAÇADA CARGA ENTREGUE |
| 52 | DUIMP CARGA ENTREGE ANTECIPADA |
| 58 | DUIMP DESPACHO INTERROMPIDO |
| 63 | DUIMP RETIFICAÇÃO DEFERIDA |
| 64 | DUIMP RETIFICADA |
| 51 | DUIMP CANCELADA |

**Aduaneiro — exportação (DUE)**

| Id | Nome |
|---|---|
| 34 | Verificando DUE |
| 35 | DUE desembaraçada |
| 36 | DUE averbada |

Nomes de status vistos nos exemplos, com a grafia do exemplo: "Manifestada", "DTA Concluída", "Aguardando Coleta", "DescarregadonoPortodeDestino" (com `statusId` 20), "RegistroDTA", "Trânsito rodoviário finalizado" (com `statusId` 33).

Outros valores de exemplo úteis: `customsClearenceChannel` = "Verde"; `channel` da DUIMP = "Amarelo"; `diStatus` = "DIdesembaraçada,entregaautorizada"; `diType` = "CONSUMO"; `customsMode` = "Normal"; `typeOfPayment` = "COLLECT". A lista completa de canais e de situações de DI NÃO CONSTA.

---

## 3. Shipment Intel ("Plataforma BI API")

### 3.1 Base, autenticação e limites

- URL base: `https://bi-api.logcomex.io/api/v1`.
- Cabeçalhos obrigatórios: `x-api-key` (chave única da empresa) e `product-signature` (produto consultado, tabela abaixo). Para corpo JSON: `Content-Type: application/json`.
- Cabeçalho opcional `language`: `pt` (padrão), `en` ou `es`.
- Não há etapa de token nem validade de sessão.
- Limite: 60 requisições por minuto, em qualquer módulo. `size` máximo de 5000 itens por página; valor maior é reduzido automaticamente ou devolve `OPA-026`.
- Cada pesquisa consome o plano (o mesmo contador da tela). `GET /filters` e o autocomplete não consomem.
- A especificação declara um segundo esquema de segurança, `x-infra-key`, descrito como de uso da equipe de desenvolvimento; nenhum endpoint o usa.

| Produto | `product-signature` |
|---|---|
| Shipment Intel Brazil Ocean Import | `bi-importacao` |
| Shipment Intel Brazil Ocean Export | `shipment-intel-ocean-export-brazil` |
| Shipment Intel Ocean Import USA | `bi-importacao-eua` |
| Shipment Intel Ocean Export USA | `eua-exportacao` |
| Shipment Intel Importação Aérea Brasil | `importacao-aerea-brasil` |
| Cabotagem | `shipment-intel-cabotagem` |
| Shipment Intel Ocean Import Peru | `shipment-search-ocean-import-peru` |
| Shipment Intel Air Import Peru | `shipment-intel-air-import-peru` |
| Shipment Intel Ocean Import Ecuador | `shipment-search-ocean-import-ecuador` |
| Shipment Intel Ocean Import Panama | `shipment-search-ocean-import-panama` |
| Shipment Intel Ocean Import Colombia | `shipment-search-ocean-import-colombia` |
| Shipment Intel Import Mexico | `logcomex-import-mexico` |
| Shipment Intel Export Mexico | `export-mexico` |
| Shipment Intel Import Logistic Mexico | `mexico-import-logistic` |
| Shipment Intel Export Logistic Mexico | `mexico-export-logistic` |

### 3.2 Endpoints

**`POST /details` — pesquisa registros do produto escolhido.** Corpo (`DetailsRequest`):

| Campo | Tipo | Obrigatório | Significado |
|---|---|---|---|
| `filters` | array de `FilterItem` | sim | Filtros; o de período é obrigatório |
| `page` | integer | sim | Página |
| `size` | integer | sim | Itens por página, até 5000 |
| `useFieldsAlias` | boolean (padrão false) | não | Se true, devolve os nomes de coluna da tela em vez dos nomes da base |
| `useLegacyAlias` | boolean (padrão false) | não | Com `useFieldsAlias` true, usa os nomes dos produtos legados V1 |

`FilterItem`:

| Campo | Tipo | Obrigatório | Significado |
|---|---|---|---|
| `field` | string | sim | Nome do campo, como devolvido em `GET /filters` (exemplo: `data_operacao`) |
| `value` | array de string | sim | Valores; para período, data inicial e final (um só valor se for um único mês) |
| `rule` | string (enum) | não | `date`, `date_range`, `contains`, `no_contains`, `between`, `number_range` |
| `rule_type` | string | não | Como devolvido em `GET /filters` (exemplos: `prefix`, `term`) |
| `elastic_rule` | string | não | Sufixo do campo, como devolvido em `GET /filters` (exemplo: `.keyword`) |

**`GET /details` — a mesma pesquisa por query string.** Parâmetros `filters` (formato `filters[0][field]=...`), `page`, `size`, `useFieldsAlias`, `useLegacyAlias`.

**`GET /filters` — lista os filtros do produto.** Resposta: `filters[]` (`FilterDefinition`) com `translation.title.pt`, `translation.title.en`, `type` (exemplo: `datepicker`) e `fields` com `dataset_bind` (nome a usar em `filters[].field`), `rule`, `rule_type`, `elastic_rule`.

**`GET /filters/{filterField}/{filterValue}` — autocomplete de um filtro.** `filterField` é o `dataset_bind`; `filterValue` é o texto procurado (opcional). Resposta: `options` (lista de até 10 strings).

**`GET /big-data/details` — pesquisa no formato da API V3 legada.** Ver 3.4.

**`GET /public/health-check` — verifica se o serviço está no ar.**

Resposta de `/details`:

| Bloco | Campos |
|---|---|
| `data` | Lista de registros; os campos dependem do produto (3.5) |
| `meta` | `current_page`, `from`, `last_page`, `per_page`, `to`, `total` (máximo de registros que o plano deixa ver), `total_results` (total encontrado, sem o limite do plano) |
| `links` | `path`, `first_page_url`, `last_page_url`, `next_page_url` (nullable), `prev_page_url` (nullable) |
| `quotas` | `total_queries`, `used`, `remaining`, `lines_limit` (limite de linhas do plano para a pesquisa) |

Erro: `trace`, `code`, `message`, `reason`. Códigos HTTP: 401 (`AUT-001`, `AUT-009`, `AUT-012`), 406 (alias não booleano ou `OPA-017`), 422 (validação: `OPA-008`, `OPA-009`, `OPA-010`, `OPA-018`, `OPA-026`, `OPA-027`), 429 (`OPA-003`, `OPA-013`), 502.

| Código | Significado |
|---|---|
| `OPA-001` | A requisição precisa autenticar no modo API |
| `OPA-002` | Faltou `product-signature` |
| `OPA-003`, `OPA-013` | Pesquisas mensais esgotadas |
| `OPA-008` a `OPA-012` | Período inválido, fora de ordem ou fora do plano |
| `OPA-017` | `product-signature` inválido |
| `OPA-018` | `filters` vazio |
| `OPA-021`, `OPA-022` | Filtro inexistente ou sem opções |
| `OPA-023` | Limite de linhas do plano atingido |
| `OPA-024`, `OPA-025` | `order_by` com direção ou campo inválido |
| `OPA-026` | `size` acima de 5000 |
| `OPA-027` | Filtro inválido ou fora do plano |
| `OPA-028`, `OPA-029` | Período inicial ou final sem dados |
| `OPA-030` | Tipo de produto inválido |
| `OPA-031` | Falha no autocomplete |
| `OPA-033` | Período fora do plano |
| `OPA-034` | Nome do campo de período inválido |
| `OPA-038` | Campo fora do formato esperado |
| `AUT-001`, `AUT-004`, `AUT-005`, `AUT-009`, `AUT-012` | Não autorizado; produto não contratado; produto inexistente; cliente sem plano; chave inválida |

### 3.3 Filtros aceitos na API v1

A especificação não enumera os filtros de cada produto: eles vêm de `GET /filters` em tempo de execução. Os únicos nomes de campo que aparecem nos exemplos são `data_operacao` (período) e `pais_origem`. Lista de filtros por produto na v1: NÃO CONSTA.

### 3.4 Endpoint legado e seus filtros

`GET /big-data/details` cobre só três produtos, escolhidos pelo parâmetro `type` (o cabeçalho `product-signature` é ignorado). Um artigo da central de ajuda mostra o endereço legado `https://api.logcomex.io/api/v3/inteligencia/big-data/detalhes`.

| Parâmetro (query) | Tipo | Obrigatório | Significado |
|---|---|---|---|
| `type` | string (enum) | sim | `importacao` (= `bi-importacao`), `aereo` (= `importacao-aerea-brasil`) ou `exportacao` (= `shipment-intel-ocean-export-brazil`) |
| `start_date`, `end_date` | string `YYYY-MM-DD` | sim | Período |
| `page` | integer (padrão 1) | não | Página |
| `per_page` | integer (padrão 15) | não | Itens por página, até 5000 |
| `order_by[]` | array | não | Dois valores, campo e direção; padrão `id`, `asc` |

Filtros opcionais, com o campo da base a que cada um corresponde. Filtro de outro `type` é ignorado sem erro.

`type=importacao` (importação marítima Brasil):

| Parâmetro | Campo da base |
|---|---|
| `consignee_name` | `consignatario` |
| `consignee_cnpj` | `cnpj_consignatario` |
| `consignatario_cidade` | `cidade` |
| `consignatario_uf` | `consignatario_uf` |
| `consignatario_atividade` | `atividade` |
| `consignatario_atividade_codigo` | `atv_principal_code` |
| `shipper` | `nome_exportador` |
| `notificado` | `txnotifypart` |
| `shipowner`, `nmempresanavegacao` | `armador` |
| `vessel`, `nmembarcacao` | `nmembarcacao` |
| `freight_forwarder`, `nmagtnavegmaster` | `agente_internacional` |
| `loading_agent` | `agente_de_carga` |
| `consolidador_nome` | `consolidador` |
| `origin_port` | `cod_nome_porto_origem` |
| `destination_port` | `cod_nome_porto_destino` |
| `discharge_terminal`, `nmterminalportuario` | `terminal_descarga` |
| `armazem_destino` | `armazem_destino` |
| `provenience_country` | `nm_pais_origem` |
| `nmpaisprocedencia` | `pais_de_procedencia` |
| `trade_origem` | `trade_lane_origem` |
| `itemcarga_cdncms` | `itemcarga_cdncms` |
| `load_type`, `tipo_carga` | `tipo_carga` |
| `boarding`, `embarque`, `tipoconhecimento` | `embarque` |

`type=aereo` (importação aérea Brasil): `aereoCidade` (`aereo_cidade`), `aereoUf` (`aereo_uf`), `aeroporto_chegada`, `aeroporto_destino`, `aeroporto_destino_house`, `aeroporto_embarque`, `aeroporto_origem`, `aeroporto_origem_house`, `airline_name`, `cod_moeda_frete`, `modalidade`, `pais_de_origem`, `trade_lane` (os demais mapeiam para o campo de mesmo nome).

`type=exportacao` (exportação marítima Brasil):

| Parâmetro | Campo da base |
|---|---|
| `exporter` | `nome_exportador` |
| `cnpjExportador` | `cnpj_exportador` |
| `realExporter` | `real_exportador_agrp` |
| `cidadeExportador` | `cidade` |
| `estadoExportador` | `uf` |
| `consignee` | `consignatario` |
| `shipowner` | `armador` |
| `hscode` | `itemcarga_cdncms` |
| `paisDeDestino` | `pais_de_destino` |
| `portoOrigem` | `cod_nome_porto_origem` |
| `portoDestino` | `cod_nome_porto_destino` |
| `terminalEmbarque` | `terminal_embarque` |
| `tipoCarga` | `tipo_carga` |
| `tipoConteiner` | `tipo_fcl` |
| `tipoEmbarque` | `embarque` |
| `provavelLcl` | `chk_possivel_lcl` |
| `pagamento` | `pagamento` |
| `period` | `data_operacao` |

Resposta legada (`LegacyBigDataResponse`): paginação na raiz (`current_page`, `data`, `first_page_url`, `from`, `next_page_url`, `path`, `last_page`, `last_page_url`, `per_page`, `prev_page_url`, `to`, `total`). Os nomes das colunas em `data` seguem a nomenclatura antiga e mudam com `type` e `language` (a descrição cita `ETA`, `CONSIGNATÁRIO`, `NAVIO`). Lista de colunas da resposta legada: NÃO CONSTA.

### 3.5 Campos devolvidos por produto

Os nomes abaixo são os dos esquemas de item da especificação. Todos os campos são string. Conforme `useFieldsAlias` e o plano, os nomes e a quantidade de colunas podem mudar.

**Importação marítima Brasil — `bi-importacao` (35 campos)**

`ID`, `EMBARQUE`, `ANO/MÊS`, `TIPO CARGA`, `ETS`, `ETA`, `TRANSIT-TIME`, `PAÍS ORIGEM`, `PAÍS ORIGEM EN`, `PAÍS DE PROCEDÊNCIA`, `PORTO ORIGEM`, `PORTO ORIGEM COM CÓDIGO`, `PORTO DESCARGA`, `PORTO DESTINO`, `PORTO DESTINO COM CÓDIGO`, `CONSIGNATÁRIO`, `CNPJ CONSIGNATÁRIO`, `UF CONSIGNATÁRIO`, `CIDADE DO CONSIGNATÁRIO`, `ATIVIDADE DO CONSIGNATARIO`, `EMAIL`, `TELEFONE`, `AGENTE DE CARGA`, `ARMADOR`, `HS CODE`, `MERCADORIA`, `MERCADORIA EN`, `TIPO CONTAINER`, `QTDE CONTAINER`, `TEUS`, `C20`, `C40`, `FCL PARCIAL`, `VOLUMES`, `PESO BRUTO`.

**Existe campo de exportador ou embarcador (shipper) na importação marítima do Brasil?** Entre os 35 campos de resposta documentados, **não**: não há coluna de exportador, shipper nem notify. O que existe é o filtro legado `shipper`, ligado ao campo `nome_exportador` da base, e o filtro `notificado` (`txnotifypart`). Ou seja, a base guarda o nome do exportador e permite filtrar por ele, mas a especificação não mostra esse nome sendo devolvido. Se ele sai na resposta em algum plano ou alias: NÃO CONSTA; confirme com `GET /filters` e uma chamada real.

**Importação aérea Brasil — `importacao-aerea-brasil` (38 campos)**

`ID`, `ANO/MÊS`, `ETS`, `ETA`, `TRANSIT TIME`, `TRADE LANE`, `TRADE LANE (EN)`, `TIPO DE EMBARQUE`, `TIPO DE EMBARQUE (EN)`, `LINHA AÉREA`, `VIAGEM`, `PAÍS DE ORIGEM`, `PAÍS DE ORGEM (EN)`, `PAÍS DE DESTINO`, `AEROPORTO DE ORIGEM`, `AEROPORTO DE EMBARQUE`, `AEROPORTO DE DESTINO`, `AEROPORTO DE DESTINO HOUSE`, `AEROPORTO DE CHEGADA`, `CONSIGNATÁRIO`, `CONSIGNATÁRIO CNPJ`, `CONSIGNATÁRIO FINAL`, `CIDADE DO CONSIGNATÁRIO`, `ESTADO DO CONSIGNATÁRIO`, `ESTADO-CIDADE DO CONSIGNATÁRIO`, `ATIVIDADE DO CONSIGNATÁRIO`, `AGENTE DE CARGA`, `PROVÁVEL EXPORTADOR`, `VOLUME`, `PESO TOTAL`, `EMBALAGENS`, `EMBALAGEM (EN)`, `MOEDA`, `TIPO DE PAGAMENTO`, `TRATAMENTO DE CARGA`, `TRATAMENTO DE CARGA (EN)`, `ARMAZEM DE DESTINO`, `PROVAVEL LOCAL DE LIBERAÇÃO`.

Aqui existe campo de exportador: `PROVÁVEL EXPORTADOR`.

**Exportação marítima Brasil — `shipment-intel-ocean-export-brazil` (35 campos)**

`ANO/MÊS`, `TIPO CARGA`, `DATA EMBARQUE`, `TIPO EMBARQUE`, `NAVIO`, `PAÍS DE PROCEDÊNCIA`, `PORTO DE ORIGEM`, `PORTO EMBARQUE`, `TERMINAL EMBARQUE`, `PORTO DESCARGA`, `PAÍS DE DESTINO`, `TRADE LANE`, `CNPJ EXPORTADOR`, `NOME EXPORTADOR`, `CNPJ PROVÁVEL REAL EXPORTADOR`, `PROVÁVEL REAL EXPORTADOR DETALHES`, `ATIVIDADE EXPORTADOR`, `CIDADE EXPORTADOR`, `ESTADO EXPORTADOR`, `CONSIGNATÁRIO`, `ARMADOR`, `PAGAMENTO`, `TIPO CONTEINER`, `PROVÁVEL LCL`, `HS CODE`, `MERCADORIA`, `QTDE CONTEINER`, `TEUS`, `C20`, `C40`, `VOLUMES`, `PESO BRUTO`, `MOEDA`, `QTDE VEÍCULOS`, `real_exportador`.

**Cabotagem — `shipment-intel-cabotagem` (38 campos)**

`year_month_partition`, `dt_embarque`, `nm_armador`, `nm_navio`, `nu_viagem`, `cod_porto_origem`, `nm_porto_origem`, `cod_porto_embarque`, `nm_porto_embarque`, `nm_terminal_embarque`, `cod_porto_descarga`, `nm_porto_descarga`, `nm_terminal_descarga`, `cod_porto_destino`, `nm_porto_destino`, `nm_pais_procedencia`, `nm_pais_destino`, `nm_remetente`, `nu_cnpj_remetente`, `desc_atividade_remetente`, `nm_cidade_remetente`, `nm_destinatario`, `nu_cnpj_destinatario`, `desc_atividade_destinatario`, `nm_cidade_destinatario`, `uf_consignatario`, `hs_code`, `desc_mercadoria`, `tp_carga`, `tp_container`, `tp_embarque`, `tp_pagamento`, `ps_bruto`, `volume_em_mcubico`, `c20_parcial`, `c40_parcial`, `teus_parcial`, `flag_efetivado`.

**Importação marítima EUA — `bi-importacao-eua` (18 campos)**

`Data de chegada`, `Estimate Date`, `CONSIGNATÁRIO`, `EXPORTADOR`, `AGENTE`, `PAÍS DE ORIGEM`, `PORTO DE ORIGEM`, `PORTO DE DESTINO`, `ARMADOR`, `NAVIO`, `TIPO DE EMBARQUE`, `HS CODE`, `MERCADORIA`, `QTDE CONTAINERS`, `c20`, `c40`, `QTDE TEUS`, `PESO (KG)`.

**Exportação marítima EUA — `eua-exportacao` (18 campos)**

Os mesmos da importação dos EUA, com `IMPORTADOR` no lugar de `EXPORTADOR`.

**Importação marítima Peru — `shipment-search-ocean-import-peru` (18 campos)**

`dt_arrival`, `nm_vessel`, `nm_transport_company`, `shipping_port`, `shipping_country`, `download_port`, `nm_consignee`, `nm_importer`, `nm_shipper`, `cargo_agency`, `desc_product`, `qtde_container_20`, `qtde_container_40`, `container_status`, `qtde_packages`, `tp_packages`, `weight_kg`, `incoterms`.

**Importação aérea Peru — `shipment-intel-air-import-peru` (12 campos)**

`dt_arrival`, `nm_port_of_destination`, `nm_airline`, `nu_of_flight`, `nm_importer`, `nm_shipper`, `nm_cargo_agency`, `nm_origin_country`, `cod_loading_port`, `desc_product`, `nu_of_packages`, `nu_weight_kg`.

**Importação marítima Equador — `shipment-search-ocean-import-ecuador` (22 campos)**

`dt_arrival`, `nm_ship`, `desc_travel`, `nm_port_embarq`, `nm_port_orig`, `nm_city_port_orig`, `nm_country_origin`, `nm_city_dest`, `nm_city_port_dest`, `nm_shiper`, `nm_exporter`, `nm_agent`, `nm_importer`, `id_importer`, `nm_city_importer`, `desc_product`, `tp_of_packages`, `qtde_container_20`, `qtde_container_40_45`, `nu_gross_kilos`, `nu_container`, `tp_of_container`.

**Importação marítima Panamá — `shipment-search-ocean-import-panama` (19 campos)**

`dt_arrival`, `nu_container`, `tp_container`, `status_container`, `nu_weight_container`, `container_20`, `container_40`, `nm_country_of_origin_cargo`, `desc_orig_port`, `nm_download_port`, `nm_port_of_destination`, `nm_final_destination`, `nm_vessel`, `nu_voyage`, `nm_carrier`, `desc_cargo`, `nm_consignee`, `desc_address_consignee`, `tp_bill_of_lading`.

**Importação marítima Colômbia — `shipment-search-ocean-import-colombia` (11 campos)**

`data_registro`, `nm_consignee`, `nm_city`, `nm_shipper`, `nm_origin_country`, `desc_product`, `hs_code`, `hs_code_description`, `nu_units_in_kg`, `quantity`, `desc_commercial_unit`.

**Importação México — `logcomex-import-mexico` (36 campos)**

`FECHA DE LLEGADA`, `IMPORTADOR`, `ID IMPORTADOR`, `DIRECCIÓN DEL CONSIGNATARIO PROBABLE`, `EXPORTADOR`, `DIRECCIÓN DEL PROBABLE EXPORTADOR`, `PAÍS DE ORIGEN`, `PAÍS DE PROCEDENCIA`, `FRACCION ARRANCELARIA | HS CODE`, `NICO`, `DESCRIPCIÓN CÓDIGO HS`, `MARCA DEL PRODUCTO`, `UNIDAD DE MEDIDA COMERCIALIZADA`, `UNIDAD DE MEDIDA ESTADÍSTICA`, `CANTIDAD ESTADÍSTICA`, `CANTIDAD COMERCIALIZADA`, `PESO (KG)`, `FOB (USD)`, `VALOR UNITARIO USD`, `VALOR DEL SEGURO USD`, `VALOR DE FLETE USD`, `VALOR TOTAL DEDUCCIONES MXN`, `VALOR TOTAL FLETE MXN`, `INCOTERM`, `ADUANA DE ENTRADA`, `ADUANA DE DESPACHO`, `ESTADO DE LA ADUANA DE DESPACHO`, `ID AGENTE ADUANERO`, `RÉGIMEN ADUANERO`, `TIPO DE DECLARACIÓN`, `MEDIO DE TRANSPORTE`, `NORMA 1`, `NORMA 2`, `NORMA 3`, `EXCEPCIÓN NORMA 1`, `EXCEPCIÓN NORMA 3`.

**Exportação México — `export-mexico` (42 campos)**

`ID`, `AÑO/MES`, `FECHA DE LLEGADA`, `NOMBRE DEL IMPORTADOR`, `NOMBRE DEL EXPORTADOR`, `DIRECCIÓN DEL EXPORTADOR`, `RFC`, `PAÍS DEL DESTINATÁRIO`, `PAÍS DE COMPRA`, `FRACCION ARRANCELARIA | HS CODE`, `HS CODE/NICO`, `NICO`, `DESCRIPCIÓN DEL NICO`, `DESCRIPCIÓN CÓDIGO HS`, `DESCRIPCIÓN COMPLETA DE LA MERCANCÍA`, `DESCRIPCIÓN DE LA MERCANCÍA`, `MARCA DEL PRODUCTO`, `MODELO DEL PRODUCTO`, `UNIDAD DE MEDIDA COMERCIALIZADA`, `UNIDAD DE MEDIDA ESTADÍSTICA`, `CANTIDAD ESTADÍSTICA`, `CANTIDAD COMERCIALIZADA`, `PESO (KG)`, `VALOR (USD)`, `VALOR UNITARIO USD`, `VALOR DEL SEGURO USD`, `VALOR DE FLETE USD`, `INCOTERM`, `ADUANA DE SALIDA`, `ADUANA DE DESPACHO`, `ESTADO DE LA ADUANA DE DESPACHO`, `PATENTE DEL AGENTE ADUANAL`, `RÉGIMEN ADUANERO`, `ID RÉGIMEN ADUANERO`, `PORCENTAJE DE IMPUESTOS DE EXPORTACIÓN`, `PORCENTAJE DE IMPUESTOS DE IMPORTACIÓN`, `MEDIO DE TRANSPORTE`, `NORMA 1`, `NORMA 2`, `NORMA 3`, `EXCEPCIÓN NORMA 1`, `EXCEPCIÓN NORMA 3`.

**Importação logística México — `mexico-import-logistic` (23 campos)**

`FECHA DE DESPACHO`, `IMPORTADOR`, `DIRECCIÓN DEL IMPORTADOR`, `RFC`, `EXPORTADOR`, `DIRECCIÓN DEL EXPORTADOR`, `PAÍS DE ORIGEN`, `PAÍS DE PROCEDENCIA`, `MEDIO DE TRANSPORTE (LLEGADA/SALIDA)`, `FRACCION ARRANCELARIA `, `PESO (KG)`, `FOB (USD)`, `VALOR DE SEGURO USD`, `VALOR DE FLETE USD`, `INCOTERM`, `ADUANA DE DESPACHO`, `ADUANA DE ENTRADA`, `ESTADO DE LA ADUANA DE DESPACHO`, `PATENTE DEL AGENTE ADUANAL`, `RÉGIMEN ADUANERO`, `ID RÉGIMEN ADUANERO`, `CLAVE DE PEDIMENTO`, `TIPO DE CONTENEDOR ESTANDARIZADO`.

**Exportação logística México — `mexico-export-logistic` (21 campos)**

`FECHA DE DESPACHO`, `IMPORTADOR`, `EXPORTADOR`, `RFC`, `PAÍS DE COMPRA`, `PAÍS DO DESTINATÁRIO`, `ADUANA DE SALIDA`, `ADUANA DE DESPACHO`, `ESTADO DE LA ADUANA DE DESPACHO`, `INCOTERM`, `TIPO DE CARGA`, `TIPO DE CARGA PADRONIZADO`, `PATENTE DEL AGENTE ADUANAL`, `RÉGIMEN ADUANERO`, `ID RÉGIMEN ADUANERO`, `CLASIFICACIÓN DEL RÉGIMEN`, `CLAVE DE PEDIMENTO`, `HS CODE | FRACTION AURICULARIA`, `VALOR (USD)`, `PESO (KG)`, `MEDIO DE TRANSPORTE`.

---

## 4. NCM Intel API

### 4.1 Base, autenticação e limites

- URL base: `https://api-prd-ncm-intel.Logcomex.io`.
- Cabeçalhos: `x-api-key` (chave gerada no sistema) e `Content-Type: application/json`. Não há `product-signature`.
- Limite: 200 requisições por minuto por IP; acima disso, HTTP 429 no mesmo minuto.
- Página: 30 linhas na primeira requisição; a seção de limites cita 500 como padrão quando o tamanho não é informado (a especificação se contradiz).
- O plano limita pesquisas mensais, usos dos filtros de possível importador e possível exportador, e linhas da resposta. Cada requisição consome uma pesquisa, exceto a paginação.
- Valores monetários em dólar.

### 4.2 Endpoint

**`GET /details` — lista as operações de importação filtradas.** A especificação declara o método `GET`, mas com corpo JSON obrigatório.

| Campo do corpo | Tipo | Obrigatório | Significado |
|---|---|---|---|
| `filters` | array | sim | `period` e pelo menos mais um filtro |
| `filters[].name` | string | sim | Nome do filtro (tabela abaixo) |
| `filters[].value` | array | sim | Valores |
| `filters[].valueLogicalOperator` | string | não | `and` ou `or`: relação entre os valores do mesmo filtro |
| `filters[].relationLogicalOperator` | string | não | `and` ou `not`: relação com os outros filtros |
| `typeOfSearch` | string | não | `ncm` (padrão) ou `advanced` (perfil de empresa) |
| `source` ou `scroller` | object | não | Paginação: `hash`, `size`, `page`, `sortBy`, `sortType`. O texto usa `source`; o exemplo de corpo usa `scroller` |

Filtros aceitos:

| `name` | Significado |
|---|---|
| `period` | Ano e mês no formato `YYYYMM`; um valor, ou dois para intervalo. Obrigatório |
| `ncm` | NCM completo, 8 dígitos; precisa estar entre os NCMs contratados |
| `incoterm` | Sigla do incoterm |
| `originCountry` | País de origem |
| `acquisitionCountry` | País de aquisição |
| `possibleImporter` | Possível importador (nome) |
| `filterImportadorCnpj` | CNPJ do possível importador (citado só na pesquisa por perfil de empresa) |
| `possibleExporter` | Possível exportador (nome) |
| `possibleNotified` | Possível notificado |
| `productDescription` | Descrição do produto |
| `clearanceUnitName` | Unidade de desembaraço |
| `staticUnit` | Unidade estatística |
| `transportRouteType` | Modal |

Tipos de pesquisa:

- `ncm`: aceita todos os filtros; sem NCM informado, a API usa a lista de NCMs contratados.
- `advanced`: pesquisa qualquer empresa, mas só com `period`, `possibleImporter`, `filterImportadorCnpj` e `possibleExporter`; os demais filtros são ignorados.

Ordenação: `sortType` = `asc` ou `desc`; `sortBy` = `val_vmle_us_subitem`, `val_fob_un_us`, `incoterm`, `via_transp` ou `anomes`.

Paginação da resposta: `scrollHash` (identifica a pesquisa; não é cursor), `scrollTimeout`, `itemsPerPage`, `totalItems` (total encontrado), `lastPage` (última página permitida pelo plano), `page`, `fromItem`, `toItem`. Pare em `lastPage`; pedir além dela devolve 402 com `SX0078`.

### 4.3 Campos devolvidos (`data[]`)

Campo não contratado vem com o valor `BLOCKED_VALUE`.

| Campo | Significado |
|---|---|
| `id` | Identificador único (hash) |
| `id_import` | Id da importação |
| `anomes` | Ano e mês |
| `cdncm_compl` | NCM completo |
| `desc_prodt` | Descrição do produto |
| `product` | Palavras-chave da descrição |
| `importador_nome`, `importador_cnpj`, `importador_endereco` | Importador provável: nome, CNPJ e endereço |
| `cidade_import`, `sgl_uf_import` | Cidade e UF do importador |
| `desc_cnae_import`, `cod_cnae_import` (só exemplo) | CNAE do importador |
| `porte_empresa_import` | Porte do importador |
| `nome_adquirente`, `adquirente_endereco` | Adquirente |
| `exportador_nome` | Nome do exportador provável |
| `nm_pais_origem` | País de origem |
| `nm_pais_aquis` | País de aquisição |
| `via_transp` | Modal |
| `nome_unid_desembaraco` | Unidade de desembaraço |
| `incoterm` (só exemplo) | Incoterm |
| `val_vmle_us_subitem` | FOB total |
| `val_fob_un_us` | FOB unitário |
| `val_vmld_us_subitem` | CIF total |
| `val_cif_un_us` | CIF unitário |
| `val_frete_us_subitem`, `val_frete_un_us` | Frete (a especificação troca "total" e "unitário" nas descrições) |
| `val_seg_us_subitem`, `val_seg_un_us` | Seguro (descritos na especificação como frete, por engano) |
| `val_peso_liq_subitem` | Peso líquido |
| `qtd_estat`, `desc_unid_estat` | Quantidade e unidade estatística |
| `qtd_comerc` (só exemplo), `tp_unid_comerc` | Quantidade e unidade comercializada |
| `num_item` | Quantidade estimada de operações |
| `num_ord`, `num_ord_cmpl`, `num_subitem` | Identificadores do registro de origem |
| `aliquota_antidump`, `val_base_calculo_antidump`, `val_devido_antidump`, `val_recolher_antidump` | Antidumping |

**Exportador na importação do Brasil:** sim, o NCM Intel devolve `exportador_nome` (exportador provável) e aceita o filtro `possibleExporter`. No exemplo da especificação o valor vem vazio.

### 4.4 Erros

| Token | HTTP | Significado |
|---|---|---|
| `SX0001` | 406 | Período inválido |
| `SX0002` | 404 | Filtro inexistente |
| `SX0004` | 406 | Período fora do formato `YYYYMM` |
| `SX0005` | 404 | Ano e mês inexistentes |
| `SX0007` | 406 | NCM não numérico |
| `SX0009` | 406 | Período precisa de duas datas |
| `SX0013` | 402 | Pesquisas mensais esgotadas |
| `SX0018` | 406 | Falta um segundo filtro além do período |
| `SX0019` | 402 | Usos dos filtros de possível importador ou exportador esgotados |
| `SX0020` | 406 | Período fora do plano |
| `SX0023` | 402 | Filtro não contratado |
| `SX0047` | 406 | Pesquisa por perfil de empresa com filtro não permitido |
| `SX0048` | 406 | NCM sem 8 caracteres |
| `SX0078` | 402 | Página além do limite de linhas do plano |

Outros códigos HTTP citados: 204, 401, 403, 405.

---

## 5. Export Intel API

### 5.1 Base, autenticação e limites

- URL base: `https://api-prd-export-intel.logcomex.io/internal/v1`.
- Cabeçalhos obrigatórios: `x-api-key` e `product-signature` com o valor `export-intel`. Opcional: `language` (`pt`, padrão, ou `en`).
- Limite: 60 requisições por minuto. `limit` máximo de 5000 (`EXPO_024` acima disso).
- A resposta ainda não traz os blocos `links` e `quotas`.

### 5.2 Endpoints

| Endpoint | Para que serve |
|---|---|
| `POST /details` | Operações de exportação detalhadas (índice `export_intel_ncm_detail`) |
| `POST /shipments` | Embarques de exportação marítima (índice `brazil_ocean_exports`) |
| `GET /filters`, `GET /filters/details`, `GET /filters/shipments` | Filtros disponíveis, de todos os módulos ou de um |
| `GET /columns`, `GET /columns/details`, `GET /columns/shipments` | Colunas disponíveis conforme o plano e o idioma |
| `GET /autocomplete` | Lista os campos com autocomplete |
| `POST /autocomplete` | Busca até 10 valores de um campo |
| `GET /metadata` | Versão, data de atualização, colunas e filtros por módulo |

Corpo de `POST /details` e `POST /shipments`:

| Campo | Tipo | Obrigatório | Significado |
|---|---|---|---|
| `filters` | object | sim | Chave = nome do filtro; valor = `{"value": [...]}` |
| `page` | integer (padrão 1) | não | Página |
| `limit` | integer (padrão 5000) | não | Itens por página, até 5000 |
| `offset` | integer (padrão 0) | não | Deslocamento |

Filtros aceitos (`filters`): `period` (obrigatório), `ncm`, `hscode`, `segment`, `importer`, `exporter`, `country`, `myClients`, `modal`.

- Em `/details`, `period` usa `YYYYMM` (exemplo: `202502`, `202504`); em `/shipments`, datas `YYYY-MM-DD`.
- Valores de `modal` no exemplo: `MARITIMA`, `RODOVIARIA`, `AEREA`, `OUTROS`.

Corpo de `POST /autocomplete`: `filter` (string, obrigatório), `value` (string, obrigatório) e `page` (opcional). Campos com autocomplete no exemplo: `importer`, `exporter`, `country`, `product_country`, `uf`, `city`. Resposta: lista de `label` e `value`.

Resposta de busca: `data` e `meta` (`current_page`, `from`, `last_page`, `per_page`, `to`, `total` — máximo que o plano deixa ver —, `total_results`). Sem resultado: HTTP 204.

Resposta de `GET /metadata`: `by`, `version`, `updated_at`, `autocomplete_columns` (lista), `fields.details` e `fields.shipment` (colunas por módulo), `filters.details` e `filters.shipment` (filtros por módulo, cada um com `value`).

Nota da própria especificação: em `GET /columns`, as chaves `details` e `shipment` vêm com o conteúdo trocado entre si.

### 5.3 Campos devolvidos

**`POST /details` (`DetailsItem`):** `ANO E MÊS`, `NÚMERO DA DUE`, `CÓDIGO HS`, `CÓDIGO NCM`, `FOB TOTAL`, `PESO TOTAL`, `FOB UNITÁRIO`, `PESO UNITÁRIO`, `IMPORTADOR`, `EXPORTADOR`, `UF EXPORTADOR`, `PAÍS DE DESTINO`, `MODAL DE TRANSPORTE`, `CÓDIGO DO SEGMENTO`, `PALAVRAS-CHAVE`.

**`POST /shipments` (`ShipmentItem`):** `DATA DA OPERAÇÃO`, `PESO TOTAL`, `VOLUME TOTAL`, `TOTAL DE TEUS`, `CÓDIGO HS`, `CONSIGNATÁRIO`, `EXPORTADOR REAL`, `UF EXPORTADOR`, `PAÍS DE DESTINO FINAL`, `AGENTE DE CARGA`, `ARMADOR`, `ROTA ORIGEM-DESTINO`.

Todos string e nullable. O Export Intel cobre exportações do Brasil: não traz dados de importação.

### 5.4 Erros

Formato: `code` e `message`. HTTP 401 (`AUT_001`, `AUT_009`, `AUT_012`), 422 (`EXPO_033`, `EXPO_024`, `EXPO_037`), 502 (`EXPO_034`, `EXPO_002`).

| Código | Significado |
|---|---|
| `AUT_001`, `AUT_004`, `AUT_005`, `AUT_009`, `AUT_012` | Não autorizado; produto não contratado; produto inexistente; cliente sem plano; chave inválida |
| `EXPO_002` | Erro do Elasticsearch |
| `EXPO_004` | Detalhes não encontrados |
| `EXPO_011` | A requisição precisa autenticar no modo API |
| `EXPO_012` | Pesquisas mensais esgotadas |
| `EXPO_013` a `EXPO_017`, `EXPO_030`, `EXPO_031` | Período inválido, fora de ordem ou fora do plano |
| `EXPO_018`, `EXPO_019` | `product-signature` ausente ou inválido |
| `EXPO_020`, `EXPO_033` | `filters` vazio ou inválido |
| `EXPO_021` | Limite de linhas do plano |
| `EXPO_022`, `EXPO_023` | `order_by` inválido |
| `EXPO_024` | `limit` acima de 5000 |
| `EXPO_025`, `EXPO_032` | Valor ou campo fora do formato |
| `EXPO_026`, `EXPO_027` | Período sem dados |
| `EXPO_028` | Tipo de produto inválido |
| `EXPO_029` | Falha no autocomplete |
| `EXPO_034`, `EXPO_035` | Índice inválido ou sem campos |
| `EXPO_036` | Erro desconhecido |
| `EXPO_037` | Filtro inválido ou fora do plano |

---

## 6. Onde está o nome do exportador nos dados de importação do Brasil

| Fonte | Campo | Situação |
|---|---|---|
| Shipment Intel, importação marítima (`bi-importacao`) | nenhum entre os 35 campos de resposta | Só como filtro legado `shipper` (campo `nome_exportador` da base) |
| Shipment Intel, importação aérea (`importacao-aerea-brasil`) | `PROVÁVEL EXPORTADOR` | Documentado |
| NCM Intel | `exportador_nome` e filtro `possibleExporter` | Documentado como exportador provável |
| LogManager, embarque próprio | `shipper`, `exporterName`, `exporterCode` | Do conhecimento do próprio embarque rastreado, não de terceiros |

## 7. Pontos em que a especificação se contradiz

- LogManager: `data` da lista é objeto no esquema e lista no exemplo; `containers` é lista no esquema e objeto no exemplo.
- LogManager: `customsClearanceDate` e `customsNode` no esquema; `customsClearenceDate` e `customsMode` no exemplo.
- LogManager: `historic[].status` é boolean no esquema e string nos exemplos.
- LogManager: os `eventId` dos exemplos não seguem a tabela de status (só o 23 coincide).
- LogManager: `limit` e `offset` da lista de PO são declarados como parâmetros de caminho; `required` da PO cita `document`.
- LogManager: `coordenates[]` usa `long` no esquema marítimo e `lng` no exemplo e no esquema aéreo.
- NCM Intel: método `GET` com corpo; `source` no texto e `scroller` no exemplo; 30 e 500 como tamanho padrão de página.
- Export Intel: chaves `details` e `shipment` trocadas em `GET /columns`.
