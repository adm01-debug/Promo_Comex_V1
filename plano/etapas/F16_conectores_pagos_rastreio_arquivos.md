# F16 — Conectores de fontes pagas, rastreio e arquivos

Objetivo da fase: as fontes assinadas (Logcomex, Won.dev, Trademo, agregador de rastreio, serviço de marketplace) entram por conector trocável; o que não tem API (52wmb, Volza, exportação de tela da Logcomex) entra por arquivo enviado pelo usuário; e as rotinas de inteligência levam o dado bruto até o par importador e fornecedor. Precisa existir antes: a base das funções de borda (E221 a E228), o catálogo de fontes (E250), as tabelas de inteligência e de logística (F06 e F08) e as funções `registrar_evento_rastreio` (E178), `processar_itens_brutos` (E186), `consolidar_relacoes_comerciais` (E188) e `recalcular_classe_fornecedor` (E189). No fim da fase existem 16 funções de borda, todas com teste por resposta gravada; as pagas estão prontas e desligadas. Para conferir a fase inteira no banco local, sem nenhuma fonte paga: importar o arquivo de exemplo do layout genérico pela `importar-arquivo-embarques`, chamar `processar-itens-brutos` e `consolidar-inteligencia` e ver linhas em `embarque_registro` e em `relacao_comercial`; depois mandar a `webhook-rastreio` a fixture de aviso de um embarque de teste e ver os eventos em `rastreio_evento`. `deno test supabase/functions/` fica verde.

Contrato desta fase: `plano/contrato/integracoes.md` (seções 1, 2.3, 3, 4 e 6), `plano/contrato/dados_04_inteligencia.md`, `plano/contrato/dados_07_logistica.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/permissoes.md`. Pesquisa: `pesquisa/01b_logcomex_api_referencia.md`, `pesquisa/01_logcomex_e_52wmb.md`, `pesquisa/03_plataformas_de_dados_de_comercio.md` e `pesquisa/09_tributos_reforma_e_apis_oficiais.md` (seção 9).

## Regras comuns dos conectores desta fase

Valem as regras comuns do topo de `plano/etapas/F15_conectores_fontes_abertas.md` (arquivos da função, executor de fonte, autenticação, idempotência, rotina sem usuário, registro de chamada, teste sem rede). Além delas:

1. **Fonte paga nasce desligada.** A linha de `fonte_dados` tem `ativa = false` e `orcamento_mensal_usd = 0` (E250). Ligar depende de contratação: é a decisão D-11 do dono (`plano/00_VISAO_E_ARQUITETURA.md`, seção 8) e acontece na E496. Com a fonte desligada ou sem a variável de ambiente, a função responde 409 `FONTE_DESLIGADA` ou `FONTE_NAO_CONFIGURADA` antes de qualquer chamada externa, e a tela de fontes mostra "não configurada".
2. **Chamada real de conferência.** É o primeiro passo de toda etapa. A conta atual da Logcomex não tem a API liberada e as outras fontes pagas não têm conta: nesses casos a etapa é desenvolvida contra respostas montadas da especificação citada, cada fixture começa com o comentário "montada da especificação, não de chamada real", e a conferência real fica registrada em `PROGRESSO.md`, seção "Decisões pendentes do dono", para a E496. Havendo chave, vale a resposta real, e a divergência vai para a PR.
3. **Teto de gasto.** Toda consulta paga grava `fonte_consumo` (operação, créditos, custo, resultados, usuário). O executor de fonte para a execução quando o gasto do mês alcança `orcamento_mensal_usd`, e a função responde 402 `TETO_DA_FONTE_ATINGIDO`.
4. **Item bruto de embarque.** Toda fonte de embarques grava em `fonte_item_bruto` com `tipo_item = 'embarque'` e `payload = { "original": <registro como veio>, "mapeado": <campos com o nome das colunas de `embarque_registro`> }`, e nada além dessas duas chaves. `mapeado` só leva nome de coluna que existe. O `hash_conteudo` é o sha256 do `mapeado` com as chaves em ordem alfabética, informado ao executor em `ItemBruto.hash_conteudo` (E226). Nome de importador ou de exportador que a fonte só infere entra em `campos_ausentes` como `provavel_importador` ou `provavel_exportador`: é o que a tela usa para o selo "provável". Quem leva para `embarque_registro` é `processar_itens_brutos` (E186), que lê só `mapeado`. O texto bruto nunca é sobrescrito.
5. **Evento de rastreio.** Só por `registrar_evento_rastreio(evento jsonb)` (E178), no formato de `plano/contrato/regras_complementares.md`: `embarque_id`, `conteiner_id?`, `codigo` (domínio `evento_rastreio`), `descricao_original?`, `local_bruto?`, `local_id?`, `navio?`, `viagem?`, `ocorrido_em`, `e_previsao`, `eta?`, `fonte_id?`, `item_bruto_id?` e `id_externo?`. `fonte_id` vai sempre, porque a data do marco depende da prioridade da fonte. O conector resolve antes o contêiner (número dentro do embarque) e o local (`unlocode` em `local_logistico`); o que não achar vai só em `descricao_original` e `local_bruto`. O hash é do banco. Em `eta_alterada`, a nova data vai na chave `eta` e `ocorrido_em` é o instante em que a fonte informou a mudança: assim a previsão que volta a uma data já avisada não é descartada como repetida. Confira na migração da E178 que a função lê `eta`.
   **Situação do rastreio** (`embarque.rastreio_situacao`): registrar grava `verificando` e `rastreio_ativado_em = now()`; o primeiro evento leva a `ativo` e o fim da viagem a `concluido`, pela própria `registrar_evento_rastreio`; `nao_encontrado` é da rotina (E264).
6. **Segredo fora do log.** Token, chave e segredo de caminho nunca entram em log, resposta ou `integracao_chamada_log` (`url_sem_segredo`).
7. **Erros da fonte paga:** 401 ou 403: não repetir; `falhou` com "credencial recusada ou produto não contratado". 402 ou código de cota do provedor: não repetir; `concluida_com_avisos` com o que já foi gravado e "cota do plano esgotada". 429 de taxa: esperar e repetir até 3 vezes. 5xx: uma nova tentativa e, persistindo, `falhou`; a próxima rodada tenta de novo.

### E251 — Criar o cliente da Logcomex: autenticação, token em memória, limites e erros
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E091, E094, E221, E222, E223, E224, E225, E226, E250
- **Contrato:** regras de toda função de borda e variáveis `LOGCOMEX_LOGMANAGER_BASE_URL`, `LOGCOMEX_LOGMANAGER_CLIENT_SECRET`, `LOGCOMEX_BI_API_KEY`, `LOGCOMEX_BI_PRODUCT_SIGNATURE`, `LOGCOMEX_NCM_API_KEY` (`plano/contrato/integracoes.md`, seções 1 e 6); referência em `pesquisa/01b_logcomex_api_referencia.md`, seções 1, 2.1, 2.2, 3.1, 3.2, 4.1 e 4.4
- **Arquivos:** `supabase/functions/_shared/logcomex.ts`, `supabase/functions/_shared/logcomex.test.ts`, `supabase/functions/_shared/fixtures/logcomex/authorize_200.json`, `supabase/functions/_shared/fixtures/logcomex/erro_401.json`, `supabase/functions/_shared/fixtures/logcomex/erro_409_duplicado.json`, `supabase/functions/_shared/fixtures/logcomex/bi_erro_opa_003.json`, `supabase/functions/_shared/fixtures/logcomex/ncm_erro_sx0013.json`

**O que fazer**
1. Conferência: a conta atual não tem a API liberada. Montar as cinco fixtures com os exemplos da especificação e registrar a pendência da conferência real (regra comum 2).
2. Criar `supabase/functions/_shared/logcomex.ts` com três clientes: `logmanager` (rastreio), `shipmentIntel` (embarques por empresa) e `ncmIntel` (importações por NCM). Cada um expõe `chamar({ metodo, caminho, corpo?, consulta? })` e devolve `{ status, dados }` ou lança erro normalizado.
3. `logmanager`: endereço base em `LOGCOMEX_LOGMANAGER_BASE_URL` (a especificação não declara servidor; a documentação é servida por `https://api-prd-logmanager.logcomex.io` e os caminhos começam em `/api/`). Autenticar com `POST /api/authorize`, corpo `{"clientSecret": "<LOGCOMEX_LOGMANAGER_CLIENT_SECRET>"}`; a resposta traz `token_type`, `expires_in` e `access_token`. Mandar `Authorization: Bearer <access_token>` nas demais chamadas.
4. Guardar o token só em memória do processo, com a hora de expiração (`expires_in` menos 5 minutos). Não existe renovação: ao expirar ou ao receber 401, autenticar de novo uma vez e repetir a chamada; segundo 401 vira erro `LOGCOMEX_NAO_AUTORIZADO`.
5. `shipmentIntel`: base `https://bi-api.logcomex.io/api/v1`; cabeçalhos `x-api-key` (`LOGCOMEX_BI_API_KEY`), `product-signature` (`LOGCOMEX_BI_PRODUCT_SIGNATURE`) e `Content-Type: application/json`.
6. `ncmIntel`: base `https://api-prd-ncm-intel.Logcomex.io`; cabeçalho `x-api-key` (`LOGCOMEX_NCM_API_KEY`). O endpoint `GET /details` exige corpo JSON (passo detalhado abaixo).
7. Limitar a taxa por cliente e normalizar os erros (tabela abaixo). Toda chamada passa pelo `_shared/http` e grava `integracao_chamada_log`.
8. Criar `garantirFonteLigada(codigo)`: lê `fonte_dados` e as variáveis; desligada ou sem variável, lança o erro da regra comum 1 sem tocar na rede.
9. Escrever `logcomex.test.ts`.

**Detalhes que não podem faltar**
- A Logcomex é paga e a conta atual não tem API. Tudo aqui fica desligado, e a ativação depende de contratação (decisão D-11 do dono). A PR diz isso no texto.
- Token: nunca em tabela, nunca em log. O exemplo da especificação traz `expires_in` de 31.536.000 segundos (365 dias); usar o valor que vier.
- Limites por minuto: Shipment Intel 60; NCM Intel 200 por IP; LogManager não informa: usar 30, em `fonte_dados.configuracao.limite_por_minuto`, marcado "a conferir".
- `GET` com corpo: o `fetch` do Deno recusa corpo em `GET`. Na contratação, conferir se a API aceita `POST /details`; se não aceitar, mandar o `GET` com corpo por `node:https`. Deixar as duas formas atrás de uma opção do cliente, com teste.
- Erros do LogManager (corpo `{"message": ...}`): 400 e 422 validação; 401 `Access denied`; 404 `Token not found.`; 406 dado incorreto; 409 embarque duplicado, com o token existente em `data.token` (devolver como `{ duplicado: true, token }`, não como falha); 500 erro interno.
- Erros do Shipment Intel (corpo `trace`, `code`, `message`, `reason`): 401 com `AUT-001`, `AUT-009` ou `AUT-012`; 406 com `OPA-017`; 422 com `OPA-008` a `OPA-012`, `OPA-018`, `OPA-026` e `OPA-027`; 429 com `OPA-003` ou `OPA-013` significa pesquisas mensais esgotadas (cota, não taxa: não repetir); `OPA-023` é o limite de linhas do plano.
- Erros do NCM Intel: 402 com `SX0013` (pesquisas esgotadas), `SX0019` (usos de filtro esgotados), `SX0023` (filtro não contratado) ou `SX0078` (página além do plano); 406 com `SX0001`, `SX0004`, `SX0007`, `SX0009`, `SX0018`, `SX0020`, `SX0047` ou `SX0048`; 429 quando passa de 200 por minuto.
- 5xx: a central de ajuda diz que costuma ser fonte do governo fora do ar e manda esperar de 5 a 10 minutos (`pesquisa/01_logcomex_e_52wmb.md`, "Erros, LogTools e Logcomex.ai"). Uma nova tentativa; depois, deixar para a próxima rodada. Erro normalizado: `{ codigo, status, mensagem, tentar_de_novo, cota_esgotada, codigo_da_fonte }`.

**Pronto quando**
- [ ] As fixtures trazem o comentário "montada da especificação" e `PROGRESSO.md` registra a conferência real pendente.
- [ ] Teste: duas chamadas seguidas ao LogManager fazem uma autenticação só.
- [ ] Teste: 401 no meio provoca uma reautenticação e uma repetição; segundo 401 lança `LOGCOMEX_NAO_AUTORIZADO`.
- [ ] Teste: 409 devolve `{ duplicado: true, token }`.
- [ ] Teste: `OPA-003` e `SX0013` saem com `cota_esgotada = true` e `tentar_de_novo = false`.
- [ ] Teste: com `fonte_dados.ativa = false`, `garantirFonteLigada` lança o erro sem nenhuma chamada HTTP.
- [ ] O token não aparece em nenhuma linha de log do teste.

**Como verificar**
`deno test supabase/functions/_shared/logcomex.test.ts` passa. `grep -rn "access_token" supabase/functions/_shared/logcomex.ts` só mostra a leitura da resposta e o uso no cabeçalho, sem gravação em banco nem em log.

**Não fazer**
- Não criar aqui nenhuma função de borda nem operação de negócio: são das E252 a E257.
- Não guardar o token no banco, no cofre nem em arquivo.
- Não usar o Export Intel: cobre só exportação do Brasil.
- Não chamar a API real em teste.

### E252 — Criar o registro e a consulta de embarques no rastreio da Logcomex
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E063, E093, E094, E127, E128, E129, E178, E250, E251
- **Contrato:** borda `fonte-logcomex-rastreio` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `embarque`, `conteiner`, `rastreio_evento` e domínio `evento_rastreio` (`plano/contrato/dados_07_logistica.md`); funções `registrar_evento_rastreio` e `calcular_free_time` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/functions/fonte-logcomex-rastreio/index.ts`, `supabase/functions/fonte-logcomex-rastreio/schema.ts`, `supabase/functions/fonte-logcomex-rastreio/index.test.ts`, `supabase/functions/fonte-logcomex-rastreio/fixtures/shipment_maritimo.json`, `fixtures/shipment_maritimo_conteineres_em_lista.json`, `fixtures/criar_mbl_200.json`, `fixtures/criar_409.json`, `fixtures/shipments_status.json`, `fixtures/shipowners.json`, `supabase/functions/_shared/logcomex_eventos.ts`, `supabase/functions/_shared/logcomex_eventos.test.ts`, `supabase/config.toml`

**O que fazer**
1. Conferência: regra comum 2. Montar as fixtures com os esquemas de `pesquisa/01b_logcomex_api_referencia.md`, seções 2.3, 2.4, 2.10, 2.13, 2.14 e 2.15; `shipments_status.json` traz os 66 status da seção 2.15.
2. Em `schema.ts`, entrada com `operacao` em `registrar`, `consultar`, `listar_status` ou `ler_duimp`, mais `embarque_id` (e `armador_slug` opcional em `registrar`).
3. `registrar`: ler o `embarque` e escolher o endpoint pela chave que ele tem: `POST /api/v3/maritime/mbl` (`internationalLogisticDocument` = `bl_master`, `shipowner`, `transportDocument` = `bl_house` quando houver); `POST /api/v3/maritime/hbl` (`transportDocument` = `bl_house`); `POST /api/v3/maritime/bl` (`transportDocument`, `shipowner`); `POST /api/v3/maritime/container` (`internationalLogisticDocument` = número do contêiner, `modality`); `POST /api/v3/maritime/booking` (`internationalLogisticDocument` = `numero_reserva`, `shipowner`, `modality`); `POST /api/v3/aerial/awb` (`transportDocument` = `awb`). Mandar também `reference` = código do processo, `consigneeCode` = CNPJ de quem registra a declaração, `freeTime` = `free_time_dias` e `modality = 'importation'`.
4. Com a resposta `{ token }` (ou o 409 com o token existente), gravar `rastreio_id_externo`, `rastreio_fonte_id`, `rastreio_ativo = true`, `rastreio_situacao = 'verificando'`, e `rastreio_ativado_em`, `rastreio_ultima_consulta` e `rastreio_ultima_mudanca` com a hora atual. Gravar `fonte_consumo` (`operacao = 'registrar_embarque'`, `creditos = 1`), só quando não for duplicado.
5. `consultar`: `GET /api/v3/shipments/{token}`; gravar a resposta em `fonte_item_bruto` (`tipo_item = 'embarque_rastreado'`, `id_externo` = token, `processado_em = now()`) e aplicar pelo módulo do passo 6.
6. Criar `supabase/functions/_shared/logcomex_eventos.ts`, com a tabela de tradução (abaixo) e a função `aplicarEmbarqueLogcomex`, que recebe o embarque no formato da consulta ou do aviso (E253), chama `registrar_evento_rastreio` para cada evento, atualiza os contêineres e chama `calcular_free_time` quando a data de descarga mudar.
7. `listar_status`: `GET /api/v3/shipments/status`, sem gravar. `ler_duimp`: `GET /api/v3/shipments/{token}/duimp`, devolvendo `code`, `version`, `situation`, `channel`, `registrationDate` e `payments`, sem gravar.
8. Declarar a função em `supabase/config.toml` (`verify_jwt = false`; aceita usuário ou rotina) e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `logcomex_rastreio`. Paga, desligada, ativação por contratação (D-11). Variáveis: `LOGCOMEX_LOGMANAGER_BASE_URL` e `LOGCOMEX_LOGMANAGER_CLIENT_SECRET`. Papéis: comprador, coordenador ou administrador (grupo G16), ou rotina.
- `shipowner` é o slug de `GET /api/v3/shipowners` (por exemplo `maersk-line`). Achar pelo nome do parceiro armador do embarque; sem correspondência única, responder 422 `ARMADOR_NAO_RECONHECIDO` com as opções, e a tela reenvia com `armador_slug`. Armador é obrigatório para BL, MBL e reserva. Reserva não aceita BL junto. Só carga em contêiner é rastreada.
- Tradução de `multimodalStatusId` (e de `statusId`) para `evento_rastreio`: `reserva_confirmada` 37; `vazio_retirado` 23; `entrada_no_terminal_origem` 25 e 38; `embarcado` 15; `partida` 16 e 40; `chegada_transbordo` 30 e 41; `descarga_transbordo` 17; `embarque_transbordo` 18; `partida_transbordo` 29 e 43; `chegada_destino` 19, 12 e 44; `descarregado` 20 e 48; `presenca_de_carga` 8; `saida_do_terminal` 1 e 26; `vazio_devolvido` 27; `outro`, guardando o nome original em `descricao_original`: 24, 22, 31, 28, 66, 65, 39, 42, 45, 9, 7, 6, 5, 4, 3, 2, 62, 53, 60, 59, 54, 61, 57, 55, 56, 52, 58, 63, 64 e 51. Não viram evento (controle do cadastro): 47, 11, 21, 13, 14, 49, 50 e 10. Ignorados (rodoviário e exportação): 46, 32, 33, 34, 35 e 36. As linhas 1, 26, 38 e 48 são leitura deste plano: conferir com a primeira resposta real.
- Tradução por `eventSlug`, usada nos eventos de contêiner (a chave é o slug, nunca o `eventId`): `container_empty_to_shipper` → `vazio_retirado`; `container_arrival_at_first_port` → `entrada_no_terminal_origem`; `loaded_on_board` → `embarcado`; `discharged_in_transshipment` → `descarga_transbordo`; `discharged_in_final_port` → `descarregado`; `vessel_arrival` e `vessel_arrived` → `chegada_destino`. Slug desconhecido → `outro`, com aviso no log para ampliar a tabela (a especificação só mostra 21 slugs).
- Eventos derivados: `effectiveDateDocking` → `atracado`; `estimatedDateDocking` → `atracado` com `e_previsao = true`; `eta` diferente de `embarque.eta` → `eta_alterada` com a nova data na chave `eta`; `vessel` diferente do navio gravado depois de `embarcado` → `navio_alterado`; `ceBlock` passando a verdadeiro → `bloqueio`, e voltando a falso → `desbloqueio`. Cada evento: `ocorrido_em` = `dateTime` ou `eventDate`; `e_previsao` = `hasOccurred` falso; `local_bruto` = `location`; `local_id` = o local cujo `unlocode` é `locationCode` ou `locode`; `fonte_id` = a fonte `logcomex_rastreio`; `item_bruto_id` = o item gravado no passo 5.
- A especificação se contradiz: aceitar `containers` como lista ou como objeto com o número na chave; `customsClearanceDate` e `customsClearenceDate`; `historic[].status` booleano ou texto.
- Contêiner (blocos `movement` e `volume`): achar pelo número dentro do embarque. Preencher só coluna vazia de `lacre` (`seal`) e `peso_bruto_kg` (`grossWeight`); gravar `data_descarga` (`unloadDate`) e `data_devolucao_vazio` (`devolutionDate`). Não criar contêiner que não está no cadastro e não tocar em `free_time_fim` nem em `tarifa_dia`. Erros da Logcomex: 401, uma reautenticação e depois `falhou`; 404 `Token not found.`, responder 404 `EMBARQUE_NAO_ENCONTRADO_NA_FONTE` sem alterar o embarque; 406 e 422, devolver 422 com a mensagem; 429, esperar 60 segundos e repetir até 3 vezes; 500, uma nova tentativa e deixar para a próxima rodada.
- No `embarque`, o conector grava direto só as colunas de controle do rastreio, a última posição (`ultima_latitude`, `ultima_longitude`) e, quando vazias, `navio`, `viagem`, `imo`, `ce_mercante`, `etd` e `eta_original` (`firstEta`). Datas realizadas entram pelos eventos. Idempotência: consultar duas vezes o mesmo estado não cria evento (a função do banco confere o hash).

**Pronto quando**
- [ ] As fixtures trazem o comentário "montada da especificação".
- [ ] Teste: os 66 ids de `shipments_status.json` têm destino na tabela (evento, `outro`, controle ou ignorado); nenhum fica de fora.
- [ ] Teste: embarque com `bl_master` e armador chama `POST /api/v3/maritime/mbl` e grava o token em `rastreio_id_externo`.
- [ ] Teste: `registrar` deixa `rastreio_situacao = 'verificando'` e `rastreio_ativado_em` preenchido, e todo evento vai com `fonte_id`.
- [ ] Teste: `eta` que vai de 10 para 12 e volta para 10 gera dois eventos e termina em 10.
- [ ] Teste: resposta 409 usa o token existente e não grava `fonte_consumo`.
- [ ] Teste: a consulta com `containers` em objeto e em lista produz os mesmos eventos.
- [ ] Teste: mudança de `eta` gera um evento `eta_alterada`; consultar de novo não gera outro.
- [ ] Teste: com a fonte desligada, toda operação responde 409 sem chamada HTTP.
- [ ] Papel leitor recebe 403.

**Como verificar**
`deno test supabase/functions/fonte-logcomex-rastreio` e `deno test supabase/functions/_shared/logcomex_eventos.test.ts` passam. No banco local, com a fonte ligada só no teste e a fixture servida: `select codigo, e_previsao, ocorrido_em from rastreio_evento where embarque_id = '<id>' order by ocorrido_em;` mostra os eventos traduzidos; `select rastreio_ativo, rastreio_id_externo is not null from embarque where id = '<id>';` devolve `t | t`, e `rastreio_situacao` é `ativo` depois do primeiro evento.

**Não fazer**
- Não tratar os avisos da Logcomex: é da E253.
- Não tratar pedido, licença, embarques achados automaticamente nem saldo: são da E254.
- Não gravar dados da DUIMP em `declaracao_importacao`: fora do contrato desta função.
- Não ligar a fonte nem dar orçamento.

### E253 — Criar o receptor de avisos da Logcomex
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E028, E127, E129, E178, E250, E252
- **Contrato:** borda `webhook-logcomex` e tabela de webhooks de entrada (`plano/contrato/integracoes.md`, seções 2.3 e 4); tabela `webhook_events` (`plano/contrato/dados_01_base_e_transversais.md`); tabela `rastreio_evento` (`plano/contrato/dados_07_logistica.md`); variável `LOGCOMEX_WEBHOOK_SECRET`
- **Arquivos:** `supabase/functions/webhook-logcomex/index.ts`, `supabase/functions/webhook-logcomex/schema.ts`, `supabase/functions/webhook-logcomex/index.test.ts`, `supabase/functions/webhook-logcomex/fixtures/aviso_maritimo.json`, `fixtures/aviso_aereo.json`, `fixtures/aviso_rodoviario.json`, `supabase/config.toml`

**O que fazer**
1. Conferência: regra comum 2. Montar as fixtures com o corpo descrito em `pesquisa/01b_logcomex_api_referencia.md`, seção 2.8: `modal` (1 marítimo, 2 aéreo, 3 rodoviário), `token`, `common` e `custom`.
2. **Confirmar com a Logcomex, na contratação, três pontos que a documentação não informa:** como se cadastra a URL do receptor, se o aviso vem assinado (cabeçalho e algoritmo) e se há reenvio em caso de falha. Registrar a pergunta em `PROGRESSO.md`, "Decisões pendentes do dono". Ao ter a resposta, trocar a proteção provisória abaixo pela oficial.
3. Proteção provisória: aceitar o segredo `LOGCOMEX_WEBHOOK_SECRET` no cabeçalho `x-webhook-secret` ou como último trecho do caminho (`/functions/v1/webhook-logcomex/<segredo>`), comparado em tempo constante. Sem segredo, com segredo errado ou sem a variável configurada: 401, sem gravar. Preferir sempre o cabeçalho: o registro de chamadas da própria plataforma guarda o caminho da URL, e com ele o segredo. O caminho só fica ligado se a Logcomex não permitir cabeçalho próprio; nesse caso, o segredo é trocado na revisão de segurança (E487).
4. Validar o corpo com zod (`modal`, `token` e `common` obrigatórios) e limitar o tamanho a 2 MB (413 acima disso).
5. Validar o token contra o banco: tem de existir um `embarque` com `rastreio_id_externo` igual ao `token` e `rastreio_fonte_id` da fonte `logcomex_rastreio`.
6. Idempotência com `withIdempotency` em `webhook_events`: chave = sha256 de `token`, `common.multimodalStatusId`, `common.lastStatusUpdatedAt`, `common.eta`, `common.etd` e `common.updatedAt`.
7. Responder 200 logo depois de gravar em `webhook_events`; processar em seguida com `aplicarEmbarqueLogcomex` (E252).
8. Declarar em `supabase/config.toml` com `verify_jwt = false` e o comentário "webhook da Logcomex; segredo no cabeçalho ou no caminho; assinatura oficial a confirmar". Escrever os testes.

**Detalhes que não podem faltar**
- Fonte `logcomex_rastreio`: paga, desligada, ativação por contratação (D-11). Com a fonte desligada, o receptor confere o segredo, responde 200 e não processa.
- O aviso não diz qual evento o disparou: o processamento compara `statusSlug`, `eta` e `etd` com o que está gravado, pela mesma função da consulta.
- Formato dos eventos no aviso: `common.followUps[]` (`description`, `date_time`, `event_slug`, `has_occurred`, `location`, `vessel_name`, `port_locode`, `voyage`, `event_multimodal_status_id`) e `common.containerEvents[]` (`container` e `events[]` com `eventSlug`, `eventDate`, `locode`, `vesselName`, `voyage`, `hasOccurred`). Contêineres em `custom.loadInformationBlock.movementDetails.tableInformation[]` (`container`, `unloadDate`, `devolutionDate`) e `volumeDetails.tableInformation[]` (`container`, `seal`, `grossWeight`). A tradução para `evento_rastreio` é a da E252.
- Do `common` vêm também `eta`, `etd`, `firstEta`, `ata`, `atd`, `internationalLogisticVessel`, a posição do navio, `ceNumber` e `warehouseReceiptDate`: aplicar pelas mesmas regras da E252. Os eventos seguem a regra comum 5, com `fonte_id` da fonte `logcomex_rastreio` e sem `item_bruto_id`: o aviso não é gravado em `fonte_item_bruto`.
- Token desconhecido: responder 200 com `{ recebido: true }`, gravar em `webhook_events` como ignorado e em `security_logs`, e não processar. Assim a Logcomex não fica reenviando e quem sonda a rota não descobre quais tokens existem.
- `modal = 3` (rodoviário): responder 200 e ignorar; frete rodoviário nacional não é deste sistema.
- O caminho com o segredo nunca vai para o log: registrar a rota sem o último trecho. Limite de taxa por IP pelo `_shared` de limite; acima do limite, 429.
- Erro no processamento depois do 200: gravar a situação de erro em `webhook_events` (que não guarda o corpo) e em `system_alerts`; a rotina `rastreio-atualizar` (E264) recupera o embarque na próxima consulta.

**Pronto quando**
- [ ] `PROGRESSO.md` registra as três perguntas para a Logcomex (cadastro da URL, assinatura, reenvio).
- [ ] Teste: aviso sem segredo, com segredo errado e com `LOGCOMEX_WEBHOOK_SECRET` vazia recebem 401 e nada é gravado.
- [ ] Teste: segredo no cabeçalho e segredo no caminho são aceitos.
- [ ] Teste: token que não existe em `embarque` recebe 200, fica em `webhook_events` como ignorado e não cria evento.
- [ ] Teste: o mesmo aviso enviado duas vezes cria os eventos uma vez só.
- [ ] Teste: o aviso marítimo da fixture cria os eventos de `followUps` e de `containerEvents` traduzidos.
- [ ] Teste: `modal = 3` recebe 200 e não cria evento.
- [ ] O segredo não aparece em log nem em `webhook_events`.

**Como verificar**
`deno test supabase/functions/webhook-logcomex` passa. No banco local, com um embarque de teste com `rastreio_id_externo = 'tok-teste'`: `curl -X POST http://127.0.0.1:54321/functions/v1/webhook-logcomex -H "x-webhook-secret: $LOGCOMEX_WEBHOOK_SECRET" -H "content-type: application/json" --data @supabase/functions/webhook-logcomex/fixtures/aviso_maritimo.json` responde 200; `select count(*) from rastreio_evento where embarque_id = '<id>';` é maior que zero e não muda ao reenviar.

**Não fazer**
- Não inventar esquema de assinatura: usar o segredo combinado até a Logcomex responder.
- Não criar embarque a partir de aviso com token desconhecido.
- Não devolver erro diferente de 200 para aviso com segredo certo: a regra de reenvio da Logcomex não é conhecida.

### E254 — Ligar no rastreio da Logcomex os pedidos, as licenças, os embarques achados automaticamente e o saldo
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E039, E093, E117, E118, E127, E137, E250, E251, E252
- **Contrato:** borda `fonte-logcomex-rastreio` (`plano/contrato/integracoes.md`, seção 2.3: operações de pedidos, licenças, embarques achados automaticamente e saldo); tabelas `embarque` (`plano/contrato/dados_07_logistica.md`) e `vinculo_externo` (`plano/contrato/dados_01_base_e_transversais.md`); leitura de `pedido_exterior`, `pedido_item` (`plano/contrato/dados_06_processo.md`) e `licenca` (`plano/contrato/dados_08_aduana_fiscal.md`)
- **Arquivos:** `supabase/functions/fonte-logcomex-rastreio/index.ts`, `supabase/functions/fonte-logcomex-rastreio/schema.ts`, `supabase/functions/fonte-logcomex-rastreio/operacoes_extras.ts`, `supabase/functions/fonte-logcomex-rastreio/operacoes_extras.test.ts`, `supabase/functions/fonte-logcomex-rastreio/fixtures/balance.json`, `fixtures/auto_pilot_lista.json`, `fixtures/purchase_order_detalhe.json`, `fixtures/import_license_detalhe.json`

**O que fazer**
1. Conferência: regra comum 2. Montar as fixtures com `pesquisa/01b_logcomex_api_referencia.md`, seção 2.7.
2. Acrescentar a `schema.ts` as operações `saldo`, `autopilot_listar`, `autopilot_aceitar`, `autopilot_rejeitar`, `pedido_enviar`, `pedido_consultar`, `licenca_registrar` e `licenca_consultar`.
3. `saldo`: `GET /api/v3/balance`; devolve `{ registrados: data.registered, total: data.total, restante }`. Chamar também antes de todo `registrar` da E252: com `restante` igual a zero, responder 409 `FRANQUIA_ESGOTADA`.
4. `autopilot_listar`: `GET /api/v3/auto-pilot-shipment` com `limit`, `offset`, `orderField` e `orderDirection`; devolve `token`, `ceNumber`, `document`, `documentType`, `consigneeCode`, `consigneeName`, `modal`, `origin`, `status` e `createdAt`; grava cada registro em `fonte_item_bruto` (`tipo_item = 'autopilot_manifesto'`, `processado_em = now()`).
5. `autopilot_aceitar`, entrada `{ itens: [{ token, processo_id }] }`: `PUT /api/v3/auto-pilot-shipment/register` com `tokens`; achar o token do embarque por `GET /api/v3/shipments/tokens?transportDocument=<document>`; criar o `embarque` no processo indicado (próxima `sequencia`, `modal`, BL do `document`, `rastreio_ativo = true`, `rastreio_situacao = 'verificando'`, `rastreio_ativado_em`, `rastreio_fonte_id`, `rastreio_id_externo`). `autopilot_rejeitar`: `PUT /api/v3/auto-pilot-shipment/reject`.
6. `pedido_enviar`, entrada `{ pedido_id }`: `POST /api/v3/purchase-order` (ou `PUT /api/v3/purchase-order/{orderNumber}` se já enviado) e gravar a ligação em `vinculo_externo`. `pedido_consultar`: `GET /api/v3/purchase-order/{orderNumber}`.
7. `licenca_registrar`, entrada `{ licenca_id }`: `POST /api/v3/import-license` com `document` = `licenca.numero`, `consigneeCode`, `consigneeName` e `reference`; gravar o token em `vinculo_externo`. `licenca_consultar`: `GET /api/v3/import-license/{token}`.
8. Na operação `registrar` da E252, mandar `licenseImportLinked` e `purchaseOrderItemLinked` quando o processo tiver licença ou pedido já ligados. Escrever os testes.

**Detalhes que não podem faltar**
- Fonte `logcomex_rastreio`: paga, desligada, ativação por contratação (D-11). Papéis: comprador, coordenador ou administrador.
- Corpo do pedido: `orderNumber` = `pedido_exterior.codigo`; `consigneeCode` e `consigneeName` = CNPJ e razão social da empresa; `supplier` = `fornecedor_exterior.nome_en`; `orderDate` = `data_pedido`; `totalValue` = `valor_total`; `incoterm` e `currency` = códigos; `items[]` com `partNumber` = `referencia_fornecedor` ou, na falta, o código do produto; `ncm`; `description` = `descricao_en`; `quantity` (inteiro; quantidade fracionada responde 422); `unitaryValue` = `preco_unitario`; `totalItemValue` = `valor_total`; `expectedDeliveryDate` = `data_carga_pronta_atual`.
- Enviar pedido manda preço a um terceiro. Só é permitido com `fonte_dados.configuracao.enviar_pedidos = true`, que nasce falso e é decisão do dono; desligado, a operação responde 409 `ENVIO_DE_PEDIDO_DESLIGADO`.
- `vinculo_externo`: `sistema = 'logcomex'`; `entidade_local` = `pedido_exterior` ou `licenca`; `id_local`; `entidade_externa` = `purchase-order` ou `import-license`; `id_externo` = `orderNumber` ou token; `direcao = 'envia'`; `situacao = 'ok'`.
- As consultas de pedido e de licença só devolvem dados: a situação da Logcomex não é gravada em `pedido_exterior` nem em `licenca`, porque o contrato desta função não lista essas tabelas. Para a licença, devolver a situação já traduzida para o domínio `status_licenca`: `for-analysis` → `solicitada`; `under-analysis` e `processing` → `em_analise`; `in-demand` → `em_exigencia`; `rejected` → `indeferida`; `granted`, `judicially-granted`, `extended-grant` e `judicially-granted-extended` → `deferida`; `canceled` → `cancelada`; `not-enable` → sem tradução, com aviso. A tela oferece "aplicar".
- A API de licença da Logcomex é de LI. O registro de DI foi desligado em 11/12/2026 e a licença hoje é LPCO: conferir na contratação se o endpoint acompanha LPCO; até lá, só aceitar `licenca.tipo = 'li'`.
- Embarques achados automaticamente dependem de certificado digital e de habilitação do consignatário na Logcomex (`pesquisa/01_logcomex_e_52wmb.md`, "Integrações"). Sem isso a lista vem vazia: devolver lista vazia, sem erro.
- Aceitar consome franquia: conferir o saldo antes e gravar `fonte_consumo` (`operacao = 'autopilot_aceitar'`, `creditos` = quantidade aceita). Erros da Logcomex: os mesmos da E252 (401, 404, 406, 409, 422, 429 e 500), pelo cliente da E251. A lista de pedidos da especificação declara `limit` e `offset` como parâmetros de caminho, mas eles vão na consulta.

**Pronto quando**
- [ ] As fixtures trazem o comentário "montada da especificação".
- [ ] Teste: `saldo` com `registered = total` faz o `registrar` da E252 responder 409 `FRANQUIA_ESGOTADA`.
- [ ] Teste: `autopilot_aceitar` cria um `embarque` no processo indicado, com `rastreio_ativo = true` e o token gravado.
- [ ] Teste: `pedido_enviar` com `enviar_pedidos = false` responde 409 e não chama a Logcomex.
- [ ] Teste: `pedido_enviar` duas vezes para o mesmo pedido usa `POST` na primeira e `PUT` na segunda, e há uma linha só em `vinculo_externo`.
- [ ] Teste: `licenca_consultar` devolve `deferida` para `granted` e não altera `licenca`.
- [ ] Teste: lista de embarques achados vazia devolve `[]` com status 200.

**Como verificar**
`deno test supabase/functions/fonte-logcomex-rastreio` passa, com os testes novos de `operacoes_extras.test.ts`. No banco local, depois do teste de `pedido_enviar` com o envio ligado: `select entidade_local, entidade_externa, id_externo, situacao from vinculo_externo where sistema = 'logcomex';` devolve a linha do pedido.

**Não fazer**
- Não alterar `pedido_exterior`, `pedido_item` nem `licenca`.
- Não ligar `enviar_pedidos`: é decisão do dono.
- Não usar colunas personalizadas, envolvidos nem programação de navios da Logcomex.
- Não criar tela: o bloco "Achados automaticamente" é da E348.

### E255 — Criar o conector de embarques por empresa da Logcomex
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E093, E094, E095, E096, E099, E186, E250, E251
- **Contrato:** borda `fonte-logcomex-embarques` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `fonte_item_bruto`, `fonte_consumo` e `embarque_registro` (`plano/contrato/dados_04_inteligencia.md`); função `processar_itens_brutos` (`plano/contrato/dados_11_visoes_e_funcoes.md`); variáveis `LOGCOMEX_BI_API_KEY` e `LOGCOMEX_BI_PRODUCT_SIGNATURE`
- **Arquivos:** `supabase/functions/fonte-logcomex-embarques/index.ts`, `supabase/functions/fonte-logcomex-embarques/schema.ts`, `supabase/functions/fonte-logcomex-embarques/mapa.ts`, `supabase/functions/fonte-logcomex-embarques/index.test.ts`, `supabase/functions/fonte-logcomex-embarques/fixtures/details_maritimo.json`, `fixtures/details_maritimo_com_exportador.json`, `fixtures/details_aereo.json`, `fixtures/filters.json`, `fixtures/erro_opa_003.json`, `supabase/functions/_shared/embarque_bruto.ts`, `supabase/functions/_shared/embarque_bruto.test.ts`, `supabase/config.toml`

**O que fazer**
1. Conferência: regra comum 2. Montar as fixtures com `pesquisa/01b_logcomex_api_referencia.md`, seções 3.1, 3.2 e 3.5. Quando houver chave, a primeira chamada real é `GET /filters` (não consome o plano) e uma `POST /details` de um mês, para conferir os nomes dos filtros e se algum campo de exportador vem na resposta.
2. Criar `supabase/functions/_shared/embarque_bruto.ts`: recebe `{ original, mapeado }`, normaliza datas (`AAAA-MM-DD`), números, código HS (só dígitos; `ncm_digitos` = tamanho; `ncm_codigo` quando tem 8), calcula `campos_ausentes` (`exportador`, `valor`, `ncm8`, `peso`, `bl`, `data_embarque`, mais os que o conector informar, como `provavel_exportador`) e o `hash_conteudo`, e devolve o item pronto para o executor de fonte. As E256, E258, E259 e E261 reutilizam.
3. Em `schema.ts`, entrada `{ importador_id, de: 'AAAA-MM-DD', ate: 'AAAA-MM-DD', produto?: 'bi-importacao'|'importacao-aerea-brasil', exportador_nome?: string }`.
4. Descobrir os filtros: `GET /filters` devolve, por filtro, `fields.dataset_bind`, `rule`, `rule_type` e `elastic_rule`. Guardar em `fonte_dados.configuracao.filtros` e reler uma vez por dia. Usar o filtro de período (`data_operacao`) e o do CNPJ do consignatário.
5. Consultar `POST /details` com `{ filters, page, size }`, um pedido por CNPJ de `importador_cnpj` do importador, paginando até `meta.last_page`.
6. Para cada registro, montar `mapeado` em `mapa.ts` e gravar o item bruto (regra comum 4).
7. Gravar `fonte_consumo` por pesquisa e o bloco `quotas` em `fonte_execucao.parametros`.
8. Declarar a função em `supabase/config.toml` (usuário ou rotina) e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `logcomex`. Paga, desligada, ativação por contratação (D-11). Papéis: comprador, coordenador ou administrador (grupo G11), ou a rotina `monitoramentos-rodar` (E266).
- **Aviso: a documentação não lista campo de exportador nos dados marítimos de importação do Brasil.** Os 35 campos de `bi-importacao` (seção 3.5 da pesquisa) não têm exportador, embarcador nem parte a notificar; só existe o filtro legado `shipper`, ligado ao campo `nome_exportador` da base (seção 6 da pesquisa). Sem esse campo, esta fonte não responde "de quem o importador compra". Confirmar com a Logcomex antes de contratar, e conferir com `GET /filters`, com uma chamada real e com `useFieldsAlias = true`. O conector grava `exportador_nome_bruto` nulo e `exportador` em `campos_ausentes` quando o campo não vier, e a PR repete este aviso.
- Se `GET /filters` trouxer filtro de embarcador, a entrada `exportador_nome` consulta por ele e grava esse nome em `exportador_nome_bruto` dos registros devolvidos, com `provavel_exportador` em `campos_ausentes`. Só serve para confirmar exportador já conhecido.
- Mapeamento de `bi-importacao`: `ID` → `id_externo`; `ETS` → `data_embarque`; `ETA` → `data_chegada`; `data_registro` = `ETA`, senão `ETS`, senão o primeiro dia de `ANO/MÊS`; `CONSIGNATÁRIO` → `importador_nome_bruto`; `CNPJ CONSIGNATÁRIO` → `importador_cnpj`; `PAÍS ORIGEM` → `pais_origem_id` (pelo nome); `PORTO ORIGEM` → `porto_origem_bruto`; `PORTO DESTINO` → `porto_destino_bruto`; o código de `PORTO ORIGEM COM CÓDIGO` e de `PORTO DESTINO COM CÓDIGO` → `porto_origem_id` e `porto_destino_id`, quando bater com `local_logistico.unlocode`; `AGENTE DE CARGA` → `agente_carga_nome_bruto`; `ARMADOR` → `armador_bruto`; `HS CODE` → `codigo_hs`; `MERCADORIA` → `descricao_produto`; `TIPO CONTAINER` → `tipo_conteiner`; `TEUS` → `teus`; `VOLUMES` → `volumes`; `PESO BRUTO` → `peso_bruto_kg`; `EMBARQUE` → `tipo_bl`, quando o valor for reconhecido, senão `desconhecido`. Fixos: `pais_reportante_id` = Brasil; `dado_espelho = false`; `origem_valor = 'ausente'`. `EMAIL`, `TELEFONE` e os dados de cadastro do consignatário ficam só em `original`. Mapeamento de `importacao-aerea-brasil`: igual no que couber, mais `PROVÁVEL EXPORTADOR` → `exportador_nome_bruto`, com `provavel_exportador` em `campos_ausentes`, e `modal = 'aereo'`.
- Paginação e limites: `size` 1.000 (máximo 5.000); 60 requisições por minuto; parar em `links.next_page_url` nulo, em `quotas.remaining` igual a zero ou em `OPA-023`. Se `meta.total_results` for maior que `meta.total`, o plano cortou o resultado: fechar `concluida_com_avisos` e gravar os dois números.
- Consumo: `operacao = 'shipment_intel_details'`, `creditos = 1` por pesquisa, `resultados` = linhas recebidas.
- O mês fechado só é confiável a partir do dia 20 do mês seguinte (`pesquisa/01_logcomex_e_52wmb.md`, "Shipment Intel"): a rotina não consulta mês aberto.
- Erros (códigos na E251): 401 ou 403, não repetir e fechar `falhou`; 429 com `OPA-003` ou `OPA-013` (pesquisas esgotadas), não repetir até virar o mês; 429 sem esses códigos, esperar 60 segundos e repetir até 3 vezes; 502 ou 5xx, uma nova tentativa e depois `falhou`. O conector não grava em `embarque_registro`: quem grava é `processar_itens_brutos`.

**Pronto quando**
- [ ] A PR e o topo de `index.ts` trazem o aviso sobre a falta do campo de exportador.
- [ ] Teste: a fixture marítima gera itens com `exportador_nome_bruto` nulo e `exportador` em `campos_ausentes`.
- [ ] Teste: a fixture com campo de exportador preenche `exportador_nome_bruto`.
- [ ] Teste: a fixture aérea usa `PROVÁVEL EXPORTADOR` e traz `provavel_exportador` em `campos_ausentes`.
- [ ] Teste: duas páginas são lidas até `last_page`; a mesma resposta duas vezes conta tudo como duplicado.
- [ ] Teste: `OPA-003` fecha a execução sem nova tentativa e com "cota do plano esgotada".
- [ ] Teste: uma linha de `fonte_consumo` por pesquisa.
- [ ] Com a fonte desligada, 409 sem chamada HTTP.

**Como verificar**
`deno test supabase/functions/fonte-logcomex-embarques` e `deno test supabase/functions/_shared/embarque_bruto.test.ts` passam. No banco local, com a fonte ligada só no teste: `select count(*), count(*) filter (where payload->'mapeado'->>'exportador_nome_bruto' is null) from fonte_item_bruto b join fonte_dados f on f.id = b.fonte_id where f.codigo = 'logcomex' and b.tipo_item = 'embarque';` mostra os itens e quantos vieram sem exportador.

**Não fazer**
- Não gravar direto em `embarque_registro` nem em `relacao_comercial`.
- Não contornar o limite de linhas do plano com consultas fatiadas além do pedido.
- Não usar o autocomplete de filtros para listar exportadores em massa.
- Não ligar a fonte nem dar orçamento: é da E496.

### E256 — Criar o conector de importações por NCM da Logcomex
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E093, E094, E095, E096, E099, E186, E250, E251, E255
- **Contrato:** borda `fonte-logcomex-ncm` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `fonte_item_bruto` e `fonte_consumo` (`plano/contrato/dados_04_inteligencia.md`); variável `LOGCOMEX_NCM_API_KEY`
- **Arquivos:** `supabase/functions/fonte-logcomex-ncm/index.ts`, `supabase/functions/fonte-logcomex-ncm/schema.ts`, `supabase/functions/fonte-logcomex-ncm/mapa.ts`, `supabase/functions/fonte-logcomex-ncm/index.test.ts`, `supabase/functions/fonte-logcomex-ncm/fixtures/details_pagina_1.json`, `fixtures/details_pagina_2.json`, `fixtures/erro_sx0078.json`, `supabase/config.toml`

**O que fazer**
1. Conferência: regra comum 2. Montar as fixtures com `pesquisa/01b_logcomex_api_referencia.md`, seções 4.1 a 4.4. Um registro da fixture traz `exportador_nome` preenchido, outro vazio e outro com um campo `BLOCKED_VALUE`.
2. Em `schema.ts`, entrada `{ modo: 'ncm'|'empresa', periodo_de: 'AAAAMM', periodo_ate: 'AAAAMM', ncms?: string[], importador_id?, exportador_nome?, pais_origem? }`.
3. Montar o corpo de `GET /details`: `filters[]` com `name` e `value`. `period` é obrigatório, com mais um filtro pelo menos. Modo `ncm`: `typeOfSearch = 'ncm'` e filtros `ncm`, `originCountry`, `possibleImporter`, `possibleExporter`. Modo `empresa`: `typeOfSearch = 'advanced'`, só com `period`, `filterImportadorCnpj` (os CNPJ do importador), `possibleImporter` e `possibleExporter`.
4. Paginar com `scroller` (`page`, `size`) até `lastPage`. Nunca pedir página além dela.
5. Montar `mapeado` em `mapa.ts`, passar por `_shared/embarque_bruto.ts` e gravar o item bruto.
6. Gravar `fonte_consumo`: uma pesquisa por requisição; a paginação não consome.
7. Declarar a função em `supabase/config.toml` (usuário ou rotina) e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `logcomex_ncm`. Paga, desligada, ativação por contratação (D-11). Papéis: comprador, coordenador ou administrador, ou rotina.
- Aqui existe exportador: o campo `exportador_nome` é o exportador provável, e o importador também é provável. São inferências da Logcomex, não declaração. Gravar `provavel_importador` e `provavel_exportador` em `campos_ausentes`, sempre que o nome vier.
- Mapeamento: `id` → `id_externo`; `anomes` → `data_registro` (primeiro dia do mês); `importador_nome` → `importador_nome_bruto`; `importador_cnpj` → `importador_cnpj`; `exportador_nome` → `exportador_nome_bruto`; `nm_pais_origem` → `pais_origem_id`; `cdncm_compl` → `ncm_codigo` (e `codigo_hs` com os 6 primeiros dígitos, `ncm_digitos = 8`); `desc_prodt` → `descricao_produto`; `qtd_estat` → `quantidade`; `desc_unid_estat` → `unidade_bruta`; `val_peso_liq_subitem` → `peso_liquido_kg`; `val_vmle_us_subitem` (FOB total) → `valor_usd` e `valor_total`, com `moeda_codigo = 'USD'` e `origem_valor = 'declarado'`; `val_frete_us_subitem` → `frete_usd`; `incoterm` → `incoterm_codigo`; `nome_unid_desembaraco` → `porto_destino_bruto`; `via_transp` → `modal` só quando for aéreo ou rodoviário (marítimo fica nulo, porque a fonte não diz se é contêiner cheio ou carga fracionada). Fixos: `pais_reportante_id` = Brasil; `dado_espelho = false`; `tipo_bl = 'desconhecido'`.
- `BLOCKED_VALUE` é campo fora do plano: gravar nulo e acrescentar o nome do campo em `campos_ausentes`.
- A especificação troca "total" e "unitário" nas descrições de frete e chama o seguro de frete por engano: conferir com resposta real antes de confiar em `val_frete_un_us` e `val_seg_*`; por isso só o frete total é mapeado.
- A especificação usa `source` no texto e `scroller` no exemplo, e cita 30 e 500 como tamanho padrão de página: mandar sempre `size` explícito (500) e aceitar os dois nomes na leitura. `GET` com corpo: usar a forma preparada no cliente da E251. Limite: 200 requisições por minuto por IP. 204 significa sem resultado: fechar `concluida` com zero.
- Erros: 401 ou 403, não repetir e fechar `falhou`; 402 de cota (`SX0013`, `SX0019`, `SX0023` ou `SX0078`), parar e fechar `concluida_com_avisos`; 406, devolver 422 ao chamador com a mensagem; 429, esperar o minuto seguinte e repetir até 3 vezes; 5xx, uma nova tentativa e depois `falhou`. Os filtros `possibleImporter` e `possibleExporter` têm cota própria: dizer em `fonte_consumo.descricao` quando foram usados.
- No modo `ncm`, a NCM tem de estar entre as contratadas; sem `ncms`, a API usa a lista contratada inteira.

**Pronto quando**
- [ ] As fixtures trazem o comentário "montada da especificação".
- [ ] Teste: duas páginas viram itens brutos e a leitura para em `lastPage`.
- [ ] Teste: registro com `exportador_nome` vazio fica com `exportador` em `campos_ausentes`.
- [ ] Teste: registro com os dois nomes traz `provavel_importador` e `provavel_exportador` em `campos_ausentes`.
- [ ] Teste: `BLOCKED_VALUE` vira nulo e aparece em `campos_ausentes`.
- [ ] Teste: `SX0078` fecha `concluida_com_avisos` e mantém o que já foi gravado.
- [ ] Teste: modo `empresa` com filtro `ncm` é recusado com 422 antes de chamar a API.
- [ ] Teste: uma linha de `fonte_consumo` por pesquisa, nenhuma por página.

**Como verificar**
`deno test supabase/functions/fonte-logcomex-ncm` passa. No banco local, depois do teste: `select payload->'mapeado'->>'ncm_codigo' ncm, payload->'mapeado'->>'exportador_nome_bruto' exportador from fonte_item_bruto b join fonte_dados f on f.id = b.fonte_id where f.codigo = 'logcomex_ncm' limit 5;` mostra os campos mapeados.

**Não fazer**
- Não tratar o exportador provável como fato: a tela mostra o selo de estimado (E383).
- Não gravar em `preco_referencia_ncm`.
- Não usar os produtos de outros países nem o Export Intel.

### E257 — Criar o conector de agente da Logcomex
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E093, E094, E221, E222, E223, E224, E225, E226, E250, E251
- **Contrato:** borda `fonte-logcomex-agente` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `fonte_item_bruto` e `fonte_consumo` (`plano/contrato/dados_04_inteligencia.md`); variáveis `LOGCOMEX_AGENTE_API_KEY` e `LOGCOMEX_AGENTE_ID`
- **Arquivos:** `supabase/functions/fonte-logcomex-agente/index.ts`, `supabase/functions/fonte-logcomex-agente/schema.ts`, `supabase/functions/fonte-logcomex-agente/adaptador.ts`, `supabase/functions/fonte-logcomex-agente/index.test.ts`, `supabase/functions/fonte-logcomex-agente/fixtures/missao_resposta_provisoria.json`

**O que fazer**
1. Conferência: a pesquisa não achou documentação oficial da API da plataforma de IA da Logcomex; ela é citada só por terceiro (`pesquisa/01_logcomex_e_52wmb.md`, "Erros, LogTools e Logcomex.ai"). Endereço, cabeçalhos, corpo e resposta estão NÃO VERIFICADOS. Registrar em `PROGRESSO.md`, "Decisões pendentes do dono", o pedido da documentação à Logcomex.
2. Em `schema.ts`, entrada `{ instrucao: string (de 10 a 2000 caracteres), contexto?: { importador_id?, ncm?, periodo_de?, periodo_ate? } }` e saída `{ execucao_id, item_bruto_id, resposta_texto, situacao }`.
3. Em `adaptador.ts`, isolar tudo o que depende da API em uma função `executarMissao({ urlBase, chave, agenteId, instrucao, contexto })`, com o comentário "A CONFERIR com a documentação da Logcomex" em cada ponto: caminho, nome do cabeçalho da chave, formato do corpo e campo da resposta com o texto.
4. O endereço base vem de `fonte_dados.url_base` da fonte `logcomex_agente`, que nasce vazio. Vazio, desligada ou sem as duas variáveis: 409 `FONTE_NAO_CONFIGURADA`.
5. Gravar a resposta em `fonte_item_bruto` (`tipo_item = 'resposta_agente'`, `payload = { instrucao, contexto, resposta }`, `processado_em = now()`).
6. Gravar `fonte_consumo` (`operacao = 'agente_missao'`, `creditos` = o que a resposta informar, senão nulo) e respeitar o teto.
7. Escrever os testes com a fixture provisória, que começa com o comentário "formato provisório, não vem de especificação".

**Detalhes que não podem faltar**
- Código da fonte: `logcomex_agente`. Paga, desligada, ativação por contratação (D-11). Autenticação da função: usuário comprador, coordenador ou administrador; fica com `verify_jwt = true`.
- Para que serve: executar a missão publicada de um agente (por exemplo o de inteligência competitiva, que diz de quem os concorrentes compram) e guardar a resposta para uma pessoa ler. A resposta é texto: não vira `embarque_registro` nem evidência sem revisão humana.
- O que pode ir na instrução: nome e CNPJ de importador, NCM e período. Nunca mandar preço de compra, cotação, dado bancário nem nome de fornecedor nosso que não seja público. O `contexto` é montado no servidor, a partir dos identificadores, e o texto livre do usuário passa por limite de tamanho.
- A plataforma cobra por créditos (`pesquisa/01_logcomex_e_52wmb.md`, "O que o site vende hoje"): sem preço publicado. `custo_usd` fica nulo até haver contrato.
- Se a API for assíncrona (devolve um identificador e pede consulta depois), esperar até 60 segundos consultando; passado isso, responder 202 com `execucao_id` e `situacao = 'em_andamento'`, e uma nova chamada com o mesmo `execucao_id` busca o resultado.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou` ("credencial recusada ou produto não contratado"); 402 ou cota do plano, não repetir e fechar `concluida_com_avisos`; 429 de taxa, esperar e repetir até 3 vezes; 5xx, uma nova tentativa e depois `falhou`. Tempo limite de 90 segundos.
- Enquanto o passo 1 não for resolvido, a função existe, passa nos testes e responde 409 em qualquer ambiente.

**Pronto quando**
- [ ] `PROGRESSO.md` registra que endereço e formato da API estão NÃO VERIFICADOS e que falta a documentação da Logcomex.
- [ ] Todo ponto dependente da API está em `adaptador.ts`, marcado "A CONFERIR".
- [ ] Teste: com `url_base` vazio a função responde 409 `FONTE_NAO_CONFIGURADA` sem chamada HTTP.
- [ ] Teste: com o adaptador simulado, a resposta vira um item `resposta_agente` já processado e uma linha de `fonte_consumo`.
- [ ] Teste: instrução com mais de 2000 caracteres recebe 422.
- [ ] Papel leitor recebe 403.

**Como verificar**
`deno test supabase/functions/fonte-logcomex-agente` passa. `grep -n "A CONFERIR" supabase/functions/fonte-logcomex-agente/adaptador.ts` lista os pontos pendentes. No banco local: `select ativa, url_base from fonte_dados where codigo = 'logcomex_agente';` devolve `f` e nulo.

**Não fazer**
- Não inventar endereço nem campo da API: fica vazio até a documentação chegar.
- Não transformar a resposta do agente em dado estruturado.
- Não chamar o agente por rotina: só por pedido de usuário.

### E258 — Criar o conector da Won.dev
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E093, E094, E095, E099, E186, E221, E222, E223, E224, E225, E226, E250, E255
- **Contrato:** borda `fonte-wondev` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `fonte_item_bruto` e `fonte_consumo` (`plano/contrato/dados_04_inteligencia.md`); variável `WONDEV_API_KEY`
- **Arquivos:** `supabase/functions/fonte-wondev/index.ts`, `supabase/functions/fonte-wondev/schema.ts`, `supabase/functions/fonte-wondev/mapa.ts`, `supabase/functions/fonte-wondev/index.test.ts`, `supabase/functions/fonte-wondev/fixtures/coverage.json`, `fixtures/companies_search.json`, `fixtures/shipments_search_pagina_1.json`, `fixtures/shipments_search_pagina_2.json`, `supabase/config.toml`

**O que fazer**
1. Conferência: baixar a especificação pública `https://api.won.dev/v1/openapi.json` (não pede chave) e conferir endereço base, esquema de autenticação e o corpo de `POST /trade/shipments/search`. A pesquisa (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção "Won.dev" e seção 3) traz os caminhos e os campos, mas não o cabeçalho da chave nem os nomes dos filtros: tirar da especificação e anotar na PR. Com o crédito grátis de US$ 1 citado em `HISTORICO.md`, se o dono criar a conta, gravar fixtures reais; senão, montar da especificação.
2. Em `schema.ts`, entrada `{ importador_id, de, ate, custo_maximo_usd?: number, limite?: number }`.
3. Cobertura primeiro: `GET /trade/coverage`. Ler a linha do Brasil (`records`, `values`, `earliest`, `latest`, `note`, `value_check`) e guardar em `fonte_execucao.parametros.cobertura`. Brasil sem registros no período pedido: fechar `concluida_com_avisos` com "sem cobertura", sem consultar embarques.
4. Achar a empresa: `POST /trade/companies/search` (ou `GET /trade/companies/lookup`) com a razão social do importador; usar o identificador de prefixo `co_`.
5. Simular o custo: `POST /trade/shipments/search` com `dry_run = true`. Se o custo estimado passar de `custo_maximo_usd` (padrão 5) ou do saldo do orçamento mensal, responder 402 sem consultar, com `custo_estimado_usd`, `custo_maximo_usd` e `saldo_orcamento_usd` no corpo, que a tela mostra.
6. Consultar de verdade com `max_cost`, `limit` e `cursor`, e o cabeçalho `Idempotency-Key` igual a `<correlacao_id>-<página>`.
7. Mapear, passar por `_shared/embarque_bruto.ts`, gravar o item bruto e `fonte_consumo`.
8. Declarar em `supabase/config.toml` (usuário ou rotina) e testar.

**Detalhes que não podem faltar**
- Código da fonte: `wondev`. Paga por resultado, desligada, ativação por decisão do dono (D-11). Preço da pesquisa: US$ 0,008 por registro de embarque; chamada vazia não é cobrada. `custo_usd` = linhas recebidas vezes `fonte_dados.custo_por_consulta_usd`, ou o custo que a resposta informar.
- Campos do embarque: `id`, `date`, `importer` (`id`, `name`, `country`), `exporter` (`id`, `name`, `country`), `hs_code`, `description`, `description_full`, `quantity`, `quantity_unit`, `weight_kg`, `value_usd`, `origin_country`, `loading_port`, `unloading_port`, `transport`, `reported_by` (`country`, `flow`), `unit_price_usd`, `incoterm`, `brand`, `bill_of_lading`.
- Mapeamento: `id` → `id_externo`; `date` → `data_registro`; `importer.name` → `importador_nome_bruto`; `exporter.name` → `exportador_nome_bruto`; `origin_country` → `pais_origem_id`; `hs_code` → `codigo_hs` (e `ncm_codigo` se tiver 8 dígitos); `description_full`, ou `description` na falta → `descricao_produto`; `quantity` → `quantidade`; `quantity_unit` → `unidade_bruta`; `weight_kg` → `peso_bruto_kg`; `value_usd` → `valor_usd`; `loading_port` → `porto_origem_bruto`; `unloading_port` → `porto_destino_bruto`; `transport` → `modal`, quando reconhecido; `incoterm` → `incoterm_codigo`; `bill_of_lading` → `bl_numero`; `reported_by.country` → `pais_reportante_id`; `dado_espelho` = verdadeiro quando o país que reportou não é o Brasil.
- `origem_valor`: `declarado` quando a cobertura do país que reportou disser que o valor é registrado; senão `estimado_pela_fonte`; sem valor, `ausente`.
- Cobertura do Brasil e nome do exportador nos registros do Brasil são NÃO VERIFICADOS (`pesquisa/03`, "Won.dev"; `HISTORICO.md` diz que os registros nomeiam o importador): por isso o passo 3 e o `campos_ausentes`.
- A resposta traz `query.data_through`, a data do registro mais novo: guardar em `fonte_execucao.parametros`.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou` ("credencial recusada ou produto não contratado"); 402 ou cota do plano, não repetir e fechar `concluida_com_avisos`; 429 de taxa, esperar e repetir até 3 vezes; 5xx, uma nova tentativa e depois `falhou`. Em 5xx, repetir com a mesma `Idempotency-Key`, para não pagar duas vezes.
- Papéis: comprador, coordenador ou administrador, ou a rotina `monitoramentos-rodar`.

**Pronto quando**
- [ ] A PR traz o endereço base, o cabeçalho da chave e os nomes dos filtros lidos na especificação pública.
- [ ] Teste: cobertura sem Brasil no período encerra sem chamar `shipments/search`.
- [ ] Teste: `dry_run` com custo acima do máximo responde 402 e não faz a consulta paga.
- [ ] Teste: duas páginas por `cursor` viram itens brutos; a consulta paga leva `Idempotency-Key`.
- [ ] Teste: registro reportado por outro país fica com `dado_espelho = true`.
- [ ] Teste: `fonte_consumo` traz `resultados` e `custo_usd` calculados.
- [ ] Com a fonte desligada, 409 sem chamada HTTP.

**Como verificar**
`deno test supabase/functions/fonte-wondev` passa. No banco local, depois do teste: `select operacao, resultados, custo_usd from fonte_consumo c join fonte_dados f on f.id = c.fonte_id where f.codigo = 'wondev';` devolve a linha com o custo esperado (linhas da fixture vezes 0,008).

**Não fazer**
- Não usar os endpoints de contatos, leads nem e-mails verificados.
- Não consultar sem `dry_run` antes.
- Não ligar a fonte nem dar orçamento.

### E259 — Criar o conector da Trademo, desligado por padrão
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E093, E094, E095, E099, E186, E221, E222, E223, E224, E225, E226, E250, E255
- **Contrato:** borda `fonte-trademo` (`plano/contrato/integracoes.md`, seção 2.3); tabela `fonte_item_bruto` (`plano/contrato/dados_04_inteligencia.md`); variável `TRADEMO_API_KEY`
- **Arquivos:** `supabase/functions/fonte-trademo/index.ts`, `supabase/functions/fonte-trademo/schema.ts`, `supabase/functions/fonte-trademo/adaptador.ts`, `supabase/functions/fonte-trademo/mapa.ts`, `supabase/functions/fonte-trademo/index.test.ts`, `supabase/functions/fonte-trademo/fixtures/embarques.json`, `fixtures/perfil.json`

**O que fazer**
1. Conferência: a pesquisa (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção "Trademo" e seção 3) traz os campos das respostas e os filtros aceitos, mas não o endereço base, a autenticação nem os caminhos: só existem atrás de contrato. Registrar em `PROGRESSO.md` que faltam, e montar as fixtures com os nomes de campo da pesquisa, com o comentário "montada da lista de campos publicada".
2. Em `schema.ts`, entrada `{ operacao: 'embarques'|'perfil', importador_id, de?, ate? }`.
3. Em `adaptador.ts`, isolar endereço, cabeçalho da chave, paginação e nomes dos filtros (por embarcador, consignatário, países, portos, produto, HS e período), marcados "A CONFERIR com a documentação da Trademo". O endereço base vem de `fonte_dados.url_base`, que nasce vazio.
4. `embarques`: consultar por consignatário e período, paginar, mapear, passar por `_shared/embarque_bruto.ts` e gravar item bruto `embarque`.
5. `perfil`: gravar o perfil da empresa em `fonte_item_bruto` (`tipo_item = 'empresa'`, `id_externo` = `companyID`, `processado_em = now()`).
6. Gravar `fonte_consumo` por consulta e respeitar o teto. Escrever os testes. A função fica com `verify_jwt = true`.

**Detalhes que não podem faltar**
- Código da fonte: `trademo`. Paga, desligada por padrão; preço sob consulta; ativação por decisão do dono (D-11). Autenticação da função: usuário comprador, coordenador ou administrador.
- Campos do embarque: `identifier`, `parentDocumentNumber`, `documentNumber`, `shipmentDate`, `consigneeName`, `consigneeReportedName`, `consigneeId`, `consigneeCountry`, `shipperName`, `shipperReportedName`, `shipperId`, `shipperCountry`, `hsCode`, `productDescription`, `shipmentWeight`, `shipmentValue`, `portOfLading`, `portOfUnlading`, `modeOfTransportation`, `countryOfImport`, `countryOfExport`, `shipperRegistrationNumber`, `consigneeRegistrationNumber`, `shipmentQuantity`, `shipmentQuantityUnit`.
- Mapeamento: `identifier` → `id_externo`; `documentNumber` → `bl_numero`; `parentDocumentNumber` → `bl_pai_numero`, e `tipo_bl = 'house'` quando preenchido (leitura da pesquisa, a conferir); `shipmentDate` → `data_embarque` e `data_registro`; `consigneeReportedName` → `importador_nome_bruto`; `consigneeRegistrationNumber` → `importador_cnpj`, quando tiver 14 posições; `shipperReportedName` → `exportador_nome_bruto`; `countryOfExport` → `pais_origem_id`; `hsCode` → `codigo_hs`; `productDescription` → `descricao_produto`; `shipmentWeight` → `peso_bruto_kg`; `shipmentValue` → `valor_usd`; `portOfLading` → `porto_origem_bruto`; `portOfUnlading` → `porto_destino_bruto`; `modeOfTransportation` → `modal`, quando reconhecido; `shipmentQuantity` → `quantidade`; `shipmentQuantityUnit` → `unidade_bruta`.
- Nome bruto é o nome reportado (`...ReportedName`). O nome padronizado da Trademo (`consigneeName`, `shipperName`) e os identificadores ficam em `original`; nunca substituem o bruto.
- `origem_valor = 'estimado_pela_fonte'` sempre: a Trademo diz que completa HS e valor que faltam (`pesquisa/03`, "Trademo").
- A unidade de `shipmentWeight` e a moeda de `shipmentValue` não estão na pesquisa: conferir antes de ligar.
- Enquanto o endereço não existir, toda chamada responde 409 `FONTE_NAO_CONFIGURADA`.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou` ("credencial recusada ou produto não contratado"); 402 ou cota do plano, não repetir e fechar `concluida_com_avisos`; 429 de taxa, esperar e repetir até 3 vezes; 5xx, uma nova tentativa e depois `falhou`.

**Pronto quando**
- [ ] `PROGRESSO.md` registra que endereço, autenticação e caminhos da Trademo faltam.
- [ ] Todo ponto dependente da API está em `adaptador.ts`, marcado "A CONFERIR".
- [ ] Teste: com `url_base` vazio, 409 sem chamada HTTP.
- [ ] Teste: com o adaptador simulado, a fixture vira itens `embarque` com `origem_valor = 'estimado_pela_fonte'` e o nome reportado em `importador_nome_bruto`.
- [ ] Teste: `parentDocumentNumber` preenchido resulta em `tipo_bl = 'house'`.
- [ ] Teste: o perfil vira item `empresa` já processado.

**Como verificar**
`deno test supabase/functions/fonte-trademo` passa. No banco local: `select ativa, url_base, orcamento_mensal_usd from fonte_dados where codigo = 'trademo';` devolve `f`, nulo e `0.00`.

**Não fazer**
- Não usar o mapa de cadeia em N camadas nem o conector MCP da Trademo.
- Não inventar endereço de API.
- Não chamar por rotina: o contrato só prevê usuário.

### E260 — Criar a importação de arquivo de embarques: leitura de CSV e XLSX e mapeamento de colunas
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E030, E035, E091, E095, E099, E106, E107, E221, E222, E223, E224, E225, E226, E238, E250, E255
- **Contrato:** borda `importar-arquivo-embarques` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `importacao_arquivo`, `layout_importacao` e domínio `status_importacao_arquivo` (`plano/contrato/dados_04_inteligencia.md`); tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`); tela `/inteligencia/importar` (`plano/contrato/telas_2_inteligencia_fornecedores.md`)
- **Arquivos:** `supabase/functions/importar-arquivo-embarques/index.ts`, `supabase/functions/importar-arquivo-embarques/schema.ts`, `supabase/functions/importar-arquivo-embarques/leitura.ts`, `supabase/functions/importar-arquivo-embarques/mapeamento.ts`, `supabase/functions/importar-arquivo-embarques/campos_destino.ts`, `supabase/functions/importar-arquivo-embarques/index.test.ts`, `supabase/functions/importar-arquivo-embarques/fixtures/generico_virgula_utf8.csv`, `fixtures/ponto_e_virgula_latin1.csv`, `fixtures/cabecalho_na_linha_3.xlsx`

**O que fazer**
1. Conferência: o 52wmb não tem API e a entrada é arquivo exportado pelo usuário. Não há chamada externa nesta etapa. Montar as três fixtures com dados fictícios.
2. Em `campos_destino.ts`, exportar a lista fechada dos campos que um arquivo pode preencher (abaixo), com tipo e obrigatoriedade. A E262 e a tela E392 leem daqui.
3. Em `schema.ts`, as ações desta etapa: `analisar` e `mapear`.
4. `analisar`, entrada `{ anexo_id, fonte_id, layout_id?, alvo_importador_id?, periodo_inicio?, periodo_fim? }`: baixar o arquivo do bucket `importacoes` pelo `anexo`; conferir o hash; criar `importacao_arquivo` com `status = 'enviado'`; ler o arquivo; passar a `status = 'mapeando'`; devolver `{ importacao_id, formato, colunas, amostra (20 linhas), layout_sugerido, campos_destino }`.
5. Em `leitura.ts`: CSV com separador detectado (`;`, `,` ou tabulação), codificação UTF-8 ou Latin-1 e linha de cabeçalho configurável; XLSX pelo `_shared/planilha.ts` (E238); JSON como lista de objetos. Devolver cabeçalho e linhas como texto.
6. Sugestão de layout: o `layout_id` pedido; senão o layout `padrao = true` da fonte; senão o layout da fonte cujo `mapeamento` cobre mais colunas do cabeçalho.
7. `mapear`, entrada `{ importacao_id, mapeamento, separador?, codificacao?, linha_cabecalho?, transformacoes?, salvar_layout?: { nome, padrao? } }`: validar; gravar `layout_importacao` quando pedido e `importacao_arquivo.layout_id`; devolver as 20 primeiras linhas já transformadas.
8. Escrever os testes. A função fica com `verify_jwt = true`.

**Detalhes que não podem faltar**
- Papéis: comprador, coordenador ou administrador (grupo G11). O `anexo` tem de ser da empresa do usuário e do bucket `importacoes`.
- Arquivo repetido: `hash_arquivo` igual ao de outra importação da mesma fonte com `status` diferente de `desfeito` responde 409 `ARQUIVO_JA_IMPORTADO`, com o `importacao_id` anterior. Se a anterior está `desfeito`, reutilizar a mesma linha, voltando a `enviado`.
- Campos de destino (nomes de coluna de `embarque_registro`): `id_externo`, `data_registro`, `data_embarque`, `data_chegada`, `importador_nome_bruto`, `importador_cnpj`, `exportador_nome_bruto`, `exportador_endereco`, `fabricante_nome_bruto`, `notify_nome_bruto`, `agente_carga_nome_bruto`, `tipo_bl`, `bl_numero`, `bl_pai_numero`, `porto_origem_bruto`, `porto_destino_bruto`, `modal`, `navio`, `viagem`, `armador_bruto`, `codigo_hs`, `descricao_produto`, `quantidade`, `unidade_bruta`, `volumes`, `peso_bruto_kg`, `peso_liquido_kg`, `conteineres`, `tipo_conteiner`, `teus`, `fcl_lcl`, `valor_total`, `moeda_codigo`, `valor_usd`, `origem_valor`, `incoterm_codigo`, `frete_usd`, `dado_espelho`; e dois campos que a função resolve para o identificador: `pais_origem` e `pais_reportante` (nome ou código de 2 letras).
- Obrigatórios para aceitar o mapeamento: uma data (`data_registro`, `data_embarque` ou `data_chegada`) e `importador_nome_bruto` (dispensado quando a importação tem `alvo_importador_id`: o nome vem do cadastro). Faltou: 422 com `fields`.
- `mapeamento` é `{ "coluna do arquivo": "campo de destino" }`. Duas colunas no mesmo campo: 422. Coluna sem destino fica só em `original`. O item bruto que sai deste mapeamento (E261) tem `payload` igual a `{ original, mapeado }`, e `mapeado` usa os nomes de coluna de `embarque_registro`; `pais_origem` e `pais_reportante` já entram resolvidos, como `pais_origem_id` e `pais_reportante_id`.
- `transformacoes`, por campo: `{ "tipo": "data", "formato": "DD/MM/AAAA" }`; `{ "tipo": "numero", "separador_decimal": ",", "multiplicar": 1000 }`; `{ "tipo": "lista", "separador": "," }`; `{ "tipo": "mapa", "valores": { "SEA": "maritimo_fcl" } }`; e `{ "valor_fixo": ... }` para campo sem coluna (por exemplo `dado_espelho`, `origem_valor`, `moeda_codigo`). Outro tipo: 422.
- Limites: arquivo de até 20 MB e 200.000 linhas; acima, 413 `ARQUIVO_GRANDE_DEMAIS`. Linha toda vazia é pulada. Nada vai para `fonte_item_bruto` nesta etapa: só leitura, prévia e layout.
- Erros no contrato único: 404 `ANEXO_NAO_ENCONTRADO`; 415 `FORMATO_NAO_SUPORTADO`; 422 `ARQUIVO_ILEGIVEL`, com a linha em que a leitura parou.

**Pronto quando**
- [ ] Teste: CSV com vírgula em UTF-8 e CSV com ponto e vírgula em Latin-1 devolvem o mesmo cabeçalho e as mesmas 20 linhas.
- [ ] Teste: XLSX com cabeçalho na linha 3 é lido com `linha_cabecalho = 3`.
- [ ] Teste: o mesmo arquivo enviado de novo para a mesma fonte recebe 409 `ARQUIVO_JA_IMPORTADO`.
- [ ] Teste: mapeamento sem data ou sem importador recebe 422 com `fields`.
- [ ] Teste: `salvar_layout` cria uma linha em `layout_importacao` e a segunda chamada com o mesmo nome atualiza, sem duplicar.
- [ ] Teste: `importacao_arquivo.status` vai de `enviado` a `mapeando`.
- [ ] Papel leitor e papel assistente recebem 403.

**Como verificar**
`deno test supabase/functions/importar-arquivo-embarques` passa. No banco local, depois de `analisar` e `mapear` com a fixture genérica: `select status, layout_id is not null, hash_arquivo is not null from importacao_arquivo order by created_at desc limit 1;` devolve `mapeando | t | t`.

**Não fazer**
- Não validar linha a linha nem gravar na camada bronze: é da E261.
- Não criar os layouts prontos: é da E262.
- Não aceitar endereço de arquivo fora do Storage.
- Não criar tela: são as E391 e E392.

### E261 — Completar a importação de arquivo: validação, gravação na camada bronze, relatório de erros e desfazer
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E092, E093, E099, E107, E169, E186, E188, E226, E255, E260
- **Contrato:** borda `importar-arquivo-embarques` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `importacao_arquivo`, `importacao_arquivo_erro`, `fonte_item_bruto`, `fonte_execucao` (`plano/contrato/dados_04_inteligencia.md`); funções `registrar_atividade` e `consolidar_relacoes_comerciais` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/functions/importar-arquivo-embarques/index.ts`, `supabase/functions/importar-arquivo-embarques/schema.ts`, `supabase/functions/importar-arquivo-embarques/validacao.ts`, `supabase/functions/importar-arquivo-embarques/gravacao.ts`, `supabase/functions/importar-arquivo-embarques/desfazer.ts`, `supabase/functions/importar-arquivo-embarques/importar.test.ts`, `supabase/functions/importar-arquivo-embarques/fixtures/doze_linhas.csv`

**O que fazer**
1. Montar `fixtures/doze_linhas.csv` no layout genérico: 10 linhas boas, 1 linha igual a outra e 1 com data inválida.
2. Acrescentar a `schema.ts` as ações `validar`, `importar`, `erros` e `desfazer`.
3. `validar`, entrada `{ importacao_id }`: aplicar mapeamento e transformações a todas as linhas e conferir as regras de `validacao.ts`. Não grava erro em tabela: devolve `{ linhas_total, linhas_validas, linhas_com_erro, erros: [até 200] }`, grava `linhas_total` e passa o `status` a `validado`.
4. `importar`, entrada `{ importacao_id, a_partir_da_linha? }`: só com `status` em `validado`, `processando` ou `falhou` (repetir não duplica). Abrir a execução pelo executor de fonte (`gatilho = 'arquivo'`, `parametros` com `importacao_id`, `layout_id` e `nome_arquivo`) e gravar `execucao_id` e `status = 'processando'`.
5. Para cada linha válida, montar `payload = { original, mapeado }` (o número da linha vai dentro de `original`, na chave `_linha`; a importação é achada por `execucao_id`), passar por `_shared/embarque_bruto.ts` e inserir em `fonte_item_bruto` com `ON CONFLICT (fonte_id, tipo_item, hash_conteudo) DO NOTHING`, em lotes de 500. Conflito conta como duplicada. Linha inválida vira uma linha de `importacao_arquivo_erro` (`linha`, `coluna`, `valor`, `mensagem`).
6. Se o tempo da função estiver acabando, devolver `{ proxima_linha }` para a tela chamar de novo. No fim, gravar `linhas_ok`, `linhas_duplicadas`, `linhas_com_erro`, `concluido_em` e o `status` final, e fechar a execução.
7. `erros`, entrada `{ importacao_id, formato: 'json'|'csv' }`: devolver as linhas com erro, com as colunas do arquivo original mais `linha`, `coluna` e `mensagem`.
8. `desfazer`, entrada `{ importacao_id, motivo }`: regras abaixo. Escrever os testes.

**Detalhes que não podem faltar**
- Papéis: `validar`, `importar` e `erros`: comprador, coordenador ou administrador. `desfazer`: coordenador ou administrador (coluna "Cancela" do grupo G11).
- Regras de validação, com mensagem em português por coluna: data ilegível ou no futuro ("Data inválida: <valor>"); número ilegível ou negativo em quantidade, peso, volumes, valor e frete; `codigo_hs` com 2 a 10 dígitos; `modal`, `tipo_bl`, `fcl_lcl` e `origem_valor` dentro do domínio; `moeda_codigo` com 3 letras; `importador_cnpj` com 14 posições; importador ausente quando não há `alvo_importador_id`.
- O `hash_conteudo` é o sha256 só de `mapeado`. Assim a mesma linha repetida no arquivo, ou vinda em outro arquivo da mesma fonte, conta como duplicada e não entra duas vezes.
- Significado dos contadores: `linhas_ok` = linhas gravadas na camada bronze; `linhas_duplicadas` = válidas que já existiam; `linhas_com_erro` = inválidas. Para o arquivo de 12 linhas: 10, 1 e 1.
- `status` final: `concluido` sem erro; `concluido_com_erros` com pelo menos uma linha inválida; `falhou` se a execução parar por erro interno (o que já foi gravado fica, e repetir `importar` continua sem duplicar). Quem leva a linha para `embarque_registro` é a rotina `processar-itens-brutos` (E266), em até 10 minutos. A resposta de `importar` diz "aguardando processamento".
- `erros` devolve só linhas do arquivo que o próprio usuário enviou: não é exportação de dado do sistema e não passa por `excecao_exportacao`.
- **Desfazer:** exige `motivo` com 10 caracteres ou mais. Remove só o que a importação derivou: primeiro as linhas de `embarque_registro` cujo `item_bruto_id` é item desta execução, depois os itens de `fonte_item_bruto` da execução, tudo em uma transação só, pela conexão de `SUPABASE_DB_URL`. O arquivo (`anexo`), a linha de `importacao_arquivo`, os erros e a `fonte_execucao` ficam; `importacao_arquivo.status` passa a `desfeito` e `fonte_execucao.situacao` a `cancelada`. Depois chamar `consolidar_relacoes_comerciais(importador_id)` para cada importador atingido e `registrar_atividade('importacao_arquivo', id, 'cancelado', 'Importação desfeita', { motivo, linhas })`. O mesmo arquivo pode entrar de novo: a E260 reaproveita a linha `desfeito`.
- Registro com `id_externo` que outra importação da mesma fonte também trouxe: ao apagar a linha de `embarque_registro`, limpar `processado_em` do item bruto mais recente da outra importação, para `processar_itens_brutos` refazer a linha a partir dele.
- Desfazer apaga linha derivada, refeita a qualquer hora a partir do arquivo guardado: é exceção prevista em `plano/contrato/regras_complementares.md`. Pela regra 5 do executor (`plano/README.md`, seção 3), a PR com exclusão de dado fica aberta para o dono. Linha de `embarque_registro` que veio de item bruto de outra importação (duplicada nesta) não é removida.

**Pronto quando**
- [ ] Teste: o arquivo de 12 linhas termina com `linhas_total = 12`, `linhas_ok = 10`, `linhas_duplicadas = 1`, `linhas_com_erro = 1` e `status = 'concluido_com_erros'`.
- [ ] Teste: `importacao_arquivo_erro` tem uma linha, com o número da linha e a mensagem da data.
- [ ] Teste: repetir `importar` depois de concluído não cria item bruto.
- [ ] Teste: `importar` interrompido devolve `proxima_linha` e a segunda chamada termina sem duplicar.
- [ ] Teste: `erros` em CSV devolve só a linha inválida, com as colunas originais.
- [ ] Teste: `desfazer` sem motivo recebe 422; com motivo, remove as linhas de `embarque_registro` e os itens brutos da execução, deixa `status = 'desfeito'`, mantém o anexo e os erros e grava a atividade.
- [ ] Teste: depois de desfeito, o mesmo arquivo é aceito e importado de novo.
- [ ] Teste: comprador recebe 403 em `desfazer`.
- [ ] `fonte_execucao` da importação fecha com as mesmas contagens.

**Como verificar**
`deno test supabase/functions/importar-arquivo-embarques` passa. No banco local, depois de importar a fixture: `select status, linhas_total, linhas_ok, linhas_duplicadas, linhas_com_erro from importacao_arquivo order by created_at desc limit 1;` devolve `concluido_com_erros | 12 | 10 | 1 | 1`; `select count(*) from fonte_item_bruto where execucao_id = '<execucao_id>';` devolve 10; depois de `desfazer`, devolve 0 e o `status` é `desfeito`.

**Não fazer**
- Não gravar direto em `embarque_registro`.
- Não apagar o arquivo, a linha da importação nem os erros ao desfazer.
- Não resolver nomes de importador e de fornecedor: é de `processar_itens_brutos` e da fila de nomes.
- Não chamar `processar_itens_brutos` dentro da importação.

### E262 — Criar os layouts prontos de importação: 52wmb, Volza, Logcomex e genérico
- **Fase:** F16 · **Tipo:** dados
- **Depende de:** E106, E250, E255, E260, E261
- **Contrato:** tabela `layout_importacao` (`plano/contrato/dados_04_inteligencia.md`); campos de destino da E260; colunas publicadas em `pesquisa/01b_logcomex_api_referencia.md` (seção 3.5), `pesquisa/03_plataformas_de_dados_de_comercio.md` (seção 3) e `pesquisa/01_logcomex_e_52wmb.md` (seção "52wmb: API e exportação")
- **Arquivos:** `supabase/seeds/layout_importacao.sql`, `supabase/tests/layout_importacao_carga.test.sql`, `supabase/functions/importar-arquivo-embarques/layouts.test.ts`, `supabase/functions/importar-arquivo-embarques/fixtures/layout_logcomex_maritimo.csv`, `fixtures/layout_volza_padrao.csv`, `fixtures/layout_generico.csv`

**O que fazer**
1. Criar `supabase/seeds/layout_importacao.sql` com 6 layouts, por `INSERT ... ON CONFLICT (fonte_id, nome) DO UPDATE`, achando `fonte_id` pelo `codigo` da fonte. Incluir o arquivo nas sementes configuradas na E031.
2. **Genérico** (fonte `arquivo_generico`, `padrao = true`, CSV, UTF-8, data `AAAA-MM-DD`, decimal `.`): o cabeçalho do arquivo usa os próprios nomes dos campos de destino da E260; o `mapeamento` é a identidade.
3. **Logcomex, importação marítima** (fonte `logcomex`, `padrao = true`, XLSX): mapeamento dos 35 campos de `bi-importacao`, igual ao da E255.
4. **Logcomex, importação aérea** (fonte `logcomex`, XLSX): os 38 campos de `importacao-aerea-brasil`, com `PROVÁVEL EXPORTADOR` → `exportador_nome_bruto` e `modal` fixo `aereo`.
5. **Volza, visão padrão** e **Volza, visão BL** (fonte `volza`): mapeamentos abaixo.
6. **52wmb** (fonte `wmb52`): rascunho, com `mapeamento = '{}'`.
7. Escrever o teste de banco e `layouts.test.ts`, que roda `analisar` com cada fixture e confere que o layout sugerido é o esperado.

**Detalhes que não podem faltar**
- Contagem esperada: 6 linhas em `layout_importacao` (1 de `arquivo_generico`, 2 de `logcomex`, 2 de `volza`, 1 de `wmb52`). Todo valor de `mapeamento` tem de estar na lista de `campos_destino.ts` (E260); o teste confere.
- Como marcar o que é "a conferir": `layout_importacao` não tem coluna de situação. Usar em `transformacoes` as chaves `_a_conferir` (verdadeiro) e `_observacao` (texto dizendo de onde vieram os nomes das colunas), e o sufixo " (a conferir com arquivo real)" no `nome`. Só o genérico nasce sem essa marca.
- Logcomex: os nomes vêm dos esquemas da API (`pesquisa/01b`, seção 3.5); a pesquisa não viu um arquivo exportado da tela, e os nomes podem mudar com o plano. O layout marítimo não tem coluna de exportador: é o mesmo aviso da E255.
- Volza, visão padrão (`pesquisa/03`, seção 3): `Date` → `data_registro`; `HSN Code` → `codigo_hs`; `Quantity` → `quantidade`; `Quantity Unit` → `unidade_bruta`; `Value FC` → `valor_total`; `Value` → `valor_usd`; `Exporter` → `exportador_nome_bruto`; `Importer` → `importador_nome_bruto`. `HSN Description` fica sem destino.
- Volza, visão BL: `Reporting Country` → `pais_reportante`; `Product Description` → `descricao_produto`; `Shipper` → `exportador_nome_bruto`; `Consignee` → `importador_nome_bruto`; `Shipper Country` → `pais_origem`; `Std. Unit` → `unidade_bruta`; `Std. Quantity` → `quantidade`; `Estimated FOB Value $` → `valor_usd`; `Currency` → `moeda_codigo`. Valores fixos: `origem_valor = 'estimado_pela_fonte'` e `dado_espelho = true` (para o Brasil, a Volza entrega registro reportado por outros países).
- A Volza fala em 72 campos e a pesquisa lista só estes; formato do arquivo e moeda de `Value` são "a conferir". Os dois layouts nascem com `padrao = false` e `_a_conferir`.
- 52wmb: a pesquisa não publica os nomes das colunas do arquivo exportado nem o formato (Excel ou CSV está NÃO VERIFICADO). O layout nasce como rascunho, com `mapeamento` vazio, `padrao = false` e `_observacao` = "Ajustar com o primeiro arquivo real; a tela mostra data, fornecedor, porto, peso, valor e NCM". Não inventar nome de coluna. Com o rascunho, a tela obriga o passo de mapeamento, e o usuário salva o layout verdadeiro na E496.
- Carga repetível: rodar duas vezes mantém 6 linhas. O conflito não sobrescreve layout que o usuário editou e salvou com outro nome.

**Pronto quando**
- [ ] `layout_importacao` tem 6 linhas depois de `supabase db reset`.
- [ ] Só o layout genérico e o marítimo da Logcomex têm `padrao = true`.
- [ ] O layout do 52wmb tem `mapeamento = '{}'` e `_a_conferir` verdadeiro.
- [ ] O teste de banco confirma que todo campo de destino usado existe na lista da E260.
- [ ] `layouts.test.ts`: arquivo com o cabeçalho dos 35 campos da Logcomex recebe a sugestão do layout marítimo, com todos os campos mapeáveis preenchidos.
- [ ] `layouts.test.ts`: arquivo com o cabeçalho genérico é importado de ponta a ponta sem passar pelo mapeamento manual.

**Como verificar**
`supabase db reset` e `npm run teste:banco` passam; `deno test supabase/functions/importar-arquivo-embarques` passa. No banco local: `select f.codigo, l.nome, l.padrao, l.transformacoes ? '_a_conferir' as a_conferir from layout_importacao l join fonte_dados f on f.id = l.fonte_id order by 1, 2;` devolve as 6 linhas, com `a_conferir` falso só no genérico.

**Não fazer**
- Não inventar colunas do 52wmb nem os 72 campos da Volza.
- Não criar layout para Trademo ou Won.dev: entram por API.
- Não marcar como conferido um layout que nenhum arquivo real validou.

### E263 — Criar o rastreio por agregador: registrar embarque e consultar
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E063, E093, E094, E127, E128, E129, E178, E221, E222, E223, E224, E225, E226, E250, E252
- **Contrato:** bordas `rastreio-registrar` e `fonte-rastreio` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `embarque`, `conteiner`, `rastreio_evento` (`plano/contrato/dados_07_logistica.md`); funções `validar_numero_conteiner` e `registrar_evento_rastreio` (`plano/contrato/dados_11_visoes_e_funcoes.md`); variáveis `RASTREIO_BASE_URL` e `RASTREIO_API_KEY`
- **Arquivos:** `supabase/functions/_shared/rastreio/tipos.ts`, `supabase/functions/_shared/rastreio/provedor.ts`, `supabase/functions/_shared/rastreio/shipsgo.ts`, `supabase/functions/_shared/rastreio/logcomex.ts`, `supabase/functions/_shared/rastreio/provedor.test.ts`, `supabase/functions/_shared/rastreio/fixtures/shipsgo_criar.json`, `supabase/functions/_shared/rastreio/fixtures/shipsgo_consultar.json`, `supabase/functions/rastreio-registrar/index.ts`, `supabase/functions/rastreio-registrar/schema.ts`, `supabase/functions/rastreio-registrar/index.test.ts`, `supabase/functions/fonte-rastreio/index.ts`, `supabase/functions/fonte-rastreio/schema.ts`, `supabase/functions/fonte-rastreio/index.test.ts`, `supabase/config.toml`

**O que fazer**
1. Conferência: a pesquisa recomenda começar pelo ShipsGo (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 9) e confirma só que `api.shipsgo.com/v2` existe e pede chave (devolveu 401). Caminhos, cabeçalho da chave, campos e códigos de marco não estão na pesquisa: ler a documentação do provedor (`https://shipsgo.com/ocean/container-tracking-api`) e anotar na PR. Se o dono criar a conta (3 créditos grátis no cadastro), gravar fixtures reais; senão, montar da documentação, com o comentário de costume.
2. Em `tipos.ts`, definir a interface comum `ProvedorRastreio`: `registrar(dados)` → `{ idExterno }`; `consultar(idExterno)` → `EmbarqueRastreado`; `validarAssinatura(cabecalhos, corpoBruto, segredo)` → booleano; `interpretarAviso(cabecalhos, corpo)` → `{ idExterno, idEvento, embarque: EmbarqueRastreado }`. `EmbarqueRastreado` = `{ situacao: 'verificando'|'ativo'|'nao_encontrado'|'concluido', eta?, navio?, viagem?, imo?, posicao?, eventos[], conteineres[] }`, com cada evento já nas chaves da regra comum 5.
3. Em `shipsgo.ts`, implementar a interface para o ShipsGo, com a tabela de marcos do provedor para `evento_rastreio`. Em `logcomex.ts`, implementar a mesma interface chamando o cliente e a tradução das E251 e E252.
4. Em `provedor.ts`, a escolha: ler as fontes de `fonte_dados` com `categoria = 'rastreio'` e `ativa = true`; `logcomex_rastreio` usa `logcomex.ts`; `rastreio_agregador` usa o módulo indicado em `configuracao.provedor` (`shipsgo`). Mais de uma ativa: a de menor `fonte_dados.prioridade`. Nenhuma: erro 409 `RASTREIO_SEM_FONTE_ATIVA`.
5. `rastreio-registrar`, entrada `{ embarque_id, armador_parceiro_id? }`: validar, escolher o provedor, registrar e gravar em `embarque` `rastreio_ativo = true`, `rastreio_fonte_id`, `rastreio_id_externo`, `rastreio_situacao = 'verificando'` e `rastreio_ativado_em`, `rastreio_ultima_consulta` e `rastreio_ultima_mudanca` com a hora atual. Responder `{ situacao: 'verificando', fonte }`.
6. `fonte-rastreio`, entrada `{ embarque_ids: [] }`: para cada embarque, `consultar` no provedor da fonte gravada, guardar a resposta em `fonte_item_bruto` (`tipo_item = 'embarque_rastreado'`, `processado_em = now()`), chamar `registrar_evento_rastreio` para cada evento e atualizar `rastreio_ultima_consulta`.
7. Declarar `fonte-rastreio` em `supabase/config.toml` (`verify_jwt = false`, rotina). `rastreio-registrar` fica com `verify_jwt = true`. Escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte do agregador: `rastreio_agregador`, com `configuracao.provedor = 'shipsgo'`. Paga, desligada, ativação por decisão do dono (D-11). Trocar de provedor é criar outro arquivo que implemente `ProvedorRastreio` e mudar `configuracao.provedor`: nada mais muda, nem as variáveis `RASTREIO_*`.
- `rastreio-registrar`: papéis comprador, coordenador ou administrador (grupo G16). Validações: número de contêiner por `validar_numero_conteiner` (422 "Número de contêiner inválido (dígito verificador)"); armador obrigatório para BL, MBL e reserva (422 `ARMADOR_OBRIGATORIO`); embarque sem nenhuma chave de rastreio (422 `EMBARQUE_SEM_CHAVE`).
- Chave preferida: BL master, depois reserva, depois contêiner, depois AWB. No ShipsGo um embarque custa um crédito mesmo com vários contêineres no mesmo conhecimento; registrar contêiner por contêiner gastaria um crédito cada.
- Idempotência: embarque que já tem `rastreio_id_externo` da mesma fonte devolve o existente e só religa `rastreio_ativo`, com `rastreio_situacao = 'verificando'` e novo `rastreio_ativado_em`, sem novo registro e sem novo crédito. É o que o botão "Tentar de novo" da tela usa; trocar o armador faz registro novo.
- Consumo: `fonte_consumo` com `operacao = 'registrar_embarque'`, `creditos = 1` e `custo_usd` = `fonte_dados.custo_por_consulta_usd`. Consulta e aviso não gastam crédito no ShipsGo (seção 9 da pesquisa). Teto: regra comum 3.
- Marcos do ShipsGo citados na pesquisa e o destino previsto: reservado → `reserva_confirmada`; embarcado → `embarcado`; navegando → `partida`; chegou → `chegada_destino`; descarregado → `descarregado`; saída do portão → `saida_do_terminal`; não liberado → `bloqueio`. Os códigos reais vêm da documentação; o teste exige que todo código conhecido tenha destino, e código desconhecido vira `outro`.
- Preço e limites na pesquisa: 500 créditos por US$ 1.000, com validade de um ano, e uma taxa única de API de valor não publicado; limite de requisições NÃO VERIFICADO. Usar 30 chamadas por minuto, em `fonte_dados.configuracao`, "a conferir".
- Sem fonte de rastreio ativa o sistema continua: o usuário digita os eventos, e a tela desliga o botão (E348). Erros da fonte: 401 ou 403, não repetir e fechar `falhou` ("credencial recusada ou produto não contratado"); 402 ou cota do plano, não repetir e fechar `concluida_com_avisos`; 429 de taxa, esperar e repetir até 3 vezes; 5xx, uma nova tentativa e depois `falhou`.

**Pronto quando**
- [ ] A PR traz os caminhos, o cabeçalho da chave e os códigos de marco lidos na documentação do provedor.
- [ ] `rastreio-registrar` e `fonte-rastreio` só importam `provedor.ts` e `tipos.ts`; nenhum nome de provedor aparece nelas.
- [ ] Teste: com `logcomex_rastreio` ativa a escolha usa `logcomex.ts`; com `rastreio_agregador` ativa, `shipsgo.ts`; sem nenhuma, 409 `RASTREIO_SEM_FONTE_ATIVA`.
- [ ] Teste: contêiner com dígito errado recebe 422 e não chama o provedor.
- [ ] Teste: registrar duas vezes o mesmo embarque faz um registro só e grava uma linha de `fonte_consumo`.
- [ ] Teste: `fonte-rastreio` transforma a fixture de consulta em chamadas a `registrar_evento_rastreio` com códigos do domínio.
- [ ] Teste: um provedor falso que implementa a interface funciona sem mudar as duas funções.

**Como verificar**
`deno test supabase/functions/_shared/rastreio`, `deno test supabase/functions/rastreio-registrar` e `deno test supabase/functions/fonte-rastreio` passam. `grep -rn "shipsgo" supabase/functions/rastreio-registrar supabase/functions/fonte-rastreio` não devolve nada. No banco local, depois do teste de registro: `select rastreio_ativo, rastreio_id_externo is not null, rastreio_situacao from embarque where id = '<id>';` devolve `t | t | verificando`.

**Não fazer**
- Não escrever chamada de provedor fora de `supabase/functions/_shared/rastreio/`.
- Não tratar aviso nem criar a rotina de atualização: são da E264.
- Não integrar portal de armador, Terminal49 nem Vizion nesta etapa.
- Não contratar nem ligar o provedor.

### E264 — Criar o receptor de avisos do agregador e a rotina de atualização dos embarques ativos
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E028, E127, E128, E129, E169, E178, E228, E250, E252, E263
- **Contrato:** bordas `webhook-rastreio` e `rastreio-atualizar` (`plano/contrato/integracoes.md`, seções 2.3, 3 e 4); tabelas `webhook_events` (`plano/contrato/dados_01_base_e_transversais.md`), `embarque`, `conteiner` e `rastreio_evento` (`plano/contrato/dados_07_logistica.md`); variável `RASTREIO_WEBHOOK_SECRET`
- **Arquivos:** `supabase/functions/webhook-rastreio/index.ts`, `supabase/functions/webhook-rastreio/schema.ts`, `supabase/functions/webhook-rastreio/index.test.ts`, `supabase/functions/webhook-rastreio/fixtures/aviso_shipsgo.json`, `supabase/functions/rastreio-atualizar/index.ts`, `supabase/functions/rastreio-atualizar/schema.ts`, `supabase/functions/rastreio-atualizar/index.test.ts`, `supabase/migrations/<carimbo>_agendar_rastreio_atualizar.sql`, `supabase/rollbacks/<carimbo>_revert_agendar_rastreio_atualizar.sql`, `supabase/config.toml`

**O que fazer**
1. Conferência: ler na documentação do provedor como o aviso é assinado (cabeçalho e algoritmo), o identificador do evento e o corpo, e anotar na PR. Montar a fixture com o corpo da documentação, ou com aviso real se houver conta.
2. `webhook-rastreio`: ler o corpo bruto (limite de 1 MB), achar o provedor da fonte `rastreio_agregador` por `provedor.ts` e conferir a assinatura com `validarAssinatura` e `RASTREIO_WEBHOOK_SECRET`, sobre o corpo bruto e em tempo constante. Inválida, ausente ou sem a variável configurada: 401. Se o provedor assina também a hora do envio, recusar aviso com mais de 5 minutos.
3. Chamar `interpretarAviso`; gravar com `withIdempotency` em `webhook_events`, pela chave `rastreio:<idEvento>`; responder 200.
4. Achar o `embarque` por `rastreio_id_externo` e `rastreio_fonte_id`; para cada evento, `registrar_evento_rastreio`; atualizar `rastreio_ultima_consulta`.
5. `rastreio-atualizar` (rotina): escolher os embarques com `rastreio_ativo = true`, `rastreio_ultima_consulta` há mais de 2 horas e sem aviso nas últimas 6 horas, até 50 por rodada, os mais antigos primeiro; consultar cada um pelo provedor da sua fonte, pela mesma lógica de `fonte-rastreio`.
6. Tratar os estados "verificando", "não encontrado" e "concluído" (regras abaixo).
7. Gravar o batimento `rastreio-atualizar` com `recordCronHeartbeat` e criar a migração que liga o job `comex-rastreio-atualizar` (`0 */2 * * *`), já criado desligado pela E228, com `cron.alter_job(..., active := true)`. Não criar outro job; a reversão desliga.
8. Declarar as duas funções em `supabase/config.toml` com `verify_jwt = false` e comentário (aviso assinado; rotina com `x-cron-secret`). Escrever os testes.

**Detalhes que não podem faltar**
- Se o provedor não assinar o aviso, usar a mesma proteção da E253: segredo no cabeçalho ou no último trecho do caminho, comparado em tempo constante. A forma escolhida fica dentro de `validarAssinatura` do provedor, não na função. Aviso de embarque desconhecido, ou com a fonte desligada: 200, registro em `webhook_events` como ignorado, sem processar.
- **Verificando:** `rastreio_situacao = 'verificando'`: rastreio ligado e nenhum evento de fonte. Dura até 10 dias contados de `rastreio_ativado_em` (`pesquisa/01_logcomex_e_52wmb.md`, "Atualização").
- **Não encontrado:** passados os 10 dias sem evento, gravar `rastreio_situacao = 'nao_encontrado'` e `rastreio_ativo = false`, manter `rastreio_id_externo` e chamar `registrar_atividade('embarque', id, 'evento_rastreio', 'Embarque não encontrado na fonte de rastreio', { fonte, dias: 10 })`. A tela mostra "não encontrado" e oferece nova tentativa com outro armador (E348).
- **Concluído:** quando todos os contêineres têm `data_devolucao_vazio`, ou passados 90 dias de `embarque.data_descarga`, gravar `rastreio_situacao = 'concluido'`, `rastreio_ativo = false` e a atividade "Rastreio concluído". Até lá o embarque é seguido atrás da devolução do vazio.
- A situação mora em `embarque.rastreio_situacao`, que a tela e `vw_embarque_rastreio` leem. A passagem de `verificando` para `ativo` é de `registrar_evento_rastreio`; a rotina só grava `nao_encontrado` e o `concluido` por prazo.
- `rastreio_ultima_mudanca` só muda quando chega evento novo ou muda ETA, navio ou posição: é ela que diz "sem aviso nas últimas horas".
- A rotina respeita o limite de chamadas do provedor e para ao bater o teto da fonte; o que sobrar fica para a rodada seguinte. Fonte desligada: batimento gravado, zero consultas.
- Falha em um embarque não derruba a rodada: registrar e seguir. A migração de agenda é infraestrutura: em produção só por PR aprovada pelo dono.

**Pronto quando**
- [ ] A PR traz o esquema de assinatura lido na documentação do provedor, ou diz que o provedor não assina e que vale o segredo combinado.
- [ ] Teste: assinatura inválida, ausente e variável de segredo vazia recebem 401 e nada é gravado.
- [ ] Teste: o mesmo aviso duas vezes cria os eventos uma vez só.
- [ ] Teste: embarque ativado há 11 dias e sem evento fica com `rastreio_situacao = 'nao_encontrado'` e `rastreio_ativo = false` e ganha a atividade "não encontrado".
- [ ] Teste: embarque descarregado há 91 dias deixa de ser consultado; com 30 dias e contêiner sem devolução, continua.
- [ ] Teste: embarque que recebeu aviso há 1 hora não é consultado pela rotina.
- [ ] Teste: a rodada consulta no máximo 50 embarques e grava o batimento.
- [ ] `select schedule, active from cron.job where jobname = 'comex-rastreio-atualizar';` devolve `0 */2 * * * | t`, e nenhum outro job chama `rastreio-atualizar`.

**Como verificar**
`deno test supabase/functions/webhook-rastreio` e `deno test supabase/functions/rastreio-atualizar` passam; `supabase db reset` aplica a agenda. Saída da fase, no banco local: criar um embarque de teste com `rastreio_id_externo` igual ao da fixture, enviar `aviso_shipsgo.json` ao receptor com a assinatura certa e rodar `select codigo, ocorrido_em from rastreio_evento where embarque_id = '<id>' order by ocorrido_em;`: os eventos aparecem, e reenviar o aviso não muda a contagem.

**Não fazer**
- Não registrar embarque novo na rotina: registro é da `rastreio-registrar`.
- Não abrir alerta de atraso, de ETA ou de free time aqui: `registrar_evento_rastreio` e a rotina de alertas (E267) cuidam disso.
- Não calcular free time: é de `calcular_free_time`.

### E265 — Criar o conector de listas de fábricas em marketplaces
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E030, E035, E080, E094, E221, E222, E223, E224, E225, E226, E238, E250
- **Contrato:** borda `fonte-marketplace` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `lista_sourcing` e `lista_sourcing_item`, domínio `plataforma_fornecedor` (`plano/contrato/dados_05_sourcing.md`); variável `APIFY_TOKEN`; termos de uso em `pesquisa/07_fontes_gratuitas_e_apis.md`, seção 7
- **Arquivos:** `supabase/functions/fonte-marketplace/index.ts`, `supabase/functions/fonte-marketplace/schema.ts`, `supabase/functions/fonte-marketplace/arquivo.ts`, `supabase/functions/fonte-marketplace/servico.ts`, `supabase/functions/fonte-marketplace/index.test.ts`, `supabase/functions/fonte-marketplace/fixtures/fabricas_recorte.csv`

**O que fazer**
1. Conferência: a entrada padrão é arquivo, sem chamada externa. Ler o cabeçalho de `dados/fabricas_mochila_made_in_china.csv` (18 colunas, 100 fábricas) e copiar o cabeçalho e as 5 primeiras linhas para `fixtures/fabricas_recorte.csv`.
2. Em `schema.ts`, entrada com `origem` em `arquivo` ou `servico`. Para `arquivo`: `{ anexo_id, lista: { nome, produto_buscado, plataforma, coletada_em, criterios_md?, url_busca?, total_na_fonte?, produto_id? } }`.
3. Em `arquivo.ts`: ler o CSV pelo `_shared/planilha.ts` (E238), conferir as 18 colunas pelo nome e montar os itens.
4. Gravar `lista_sourcing` (com `anexo_id`, `total_coletado` = linhas lidas, `responsavel_id` = o usuário e `limites_md`) e os `lista_sourcing_item`, todos com `status = 'novo'`. Abrir a execução pelo executor de fonte.
5. Em `servico.ts`, o caminho pelo serviço de terceiro, que fica desligado: guarda da fonte `apify_marketplace`, lista de plataformas liberadas, estimativa de custo, chamada e conversão dos resultados para o mesmo formato de item.
6. Escrever os testes. A função fica com `verify_jwt = true`.

**Detalhes que não podem faltar**
- Papéis: comprador, coordenador ou administrador (grupo G07).
- Mapeamento do CSV para `lista_sourcing_item`: `Ordem no site` → `posicao`; `Fábrica` → `nome_bruto`; `Menor preço visto (US$)` → `menor_preco_usd`; `Menor pedido mínimo` → `menor_moq`; `Funcionários` → `funcionarios`; `Área da fábrica (m²)` → `area_m2`; `Anos no site` → `anos_plataforma`; `Auditoria feita por` → `auditora`; `Selos verificados` (é uma quantidade) → `selos` com um texto só, `selos_verificados:<n>`; `Resposta média (h)` → `tempo_resposta_h`; `Loja no Made-in-China` → `url_perfil`.
- `exemplos`: um objeto para `Exemplo 1` e outro para `Exemplo 2`, com `produto`, `preco_min`, `preco_max` e `moq`. O preço vem como `7.89-8.92` (mínimo e máximo) ou `3.00` (os dois iguais); o pedido mínimo vem como `200 Pieces` (ficar com o número). `tipo` = `Tipo do exemplo mais barato`, só no exemplo cujo `preco_min` é igual ao menor preço da linha.
- `tem_trading_no_nome` = verdadeiro quando o nome contém `Trading`, `Import & Export`, `Imp. & Exp.` ou `Supply Chain`, sem diferenciar maiúsculas. É sinal de peso baixo, não classificação (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção C). `limites_md` padrão: "Dados de vitrine, declarados pelo fornecedor no marketplace. Não provam que é fábrica."
- Arquivo repetido: `lista_sourcing` que já usa o mesmo `anexo_id`, ou anexo com o mesmo `hash_sha256`, responde 409 `LISTA_JA_IMPORTADA`. Coluna obrigatória faltando: 422 com o nome da coluna. Linha sem `Fábrica`: pulada e contada.
- **Serviço de terceiro, desligado por padrão.** Fonte `apify_marketplace`, paga por resultado, com `APIFY_TOKEN`. Só atende plataforma listada em `fonte_dados.configuracao.plataformas_liberadas`, que nasce vazia: a coleta sistemática contraria os termos de pelo menos Alibaba (cláusula 3.2) e IndiaMART (seção VI), e a pesquisa recomenda raspagem só pontual e depois de decisão do dono (`pesquisa/07`, seção 7). Plataforma fora da lista: 403 `PLATAFORMA_NAO_LIBERADA`. Fonte desligada: 409.
- O endereço da API do serviço, o identificador do robô de cada plataforma e os campos que ele devolve não estão na pesquisa: ficam em `fonte_dados.url_base` e em `configuracao.robos`, vazios e marcados "a conferir"; `servico.ts` isola esses pontos. Preço anunciado por resultado, de US$ 0,0009 a US$ 0,012 conforme o robô (`pesquisa/07`, seção 7): estimar o custo por `max_resultados` (padrão 100) antes de chamar e respeitar o teto. Erros do serviço: 401 ou 403, não repetir e fechar `falhou`; 402, cota ou fatura em aberto, `falhou` com a mensagem; 429, esperar e repetir até 3 vezes; 5xx, uma nova tentativa.
- O conector não cria `fornecedor_exterior`: quem promove item é `promover_item_lista` (E190), por decisão de pessoa.

**Pronto quando**
- [ ] Teste: a fixture gera 5 itens, com `posicao`, `nome_bruto`, `menor_preco_usd`, `menor_moq`, `auditora` e `url_perfil` certos.
- [ ] Teste: `7.89-8.92` vira `preco_min = 7.89` e `preco_max = 8.92`; `200 Pieces` vira `moq = 200`.
- [ ] Teste: `Selos verificados` igual a 20 vira `selos = {selos_verificados:20}`.
- [ ] Teste: um nome com `Trading` fica com `tem_trading_no_nome = true`; "Changrun Bag & Case Manufacture Co., Ltd." fica falso.
- [ ] Teste: o mesmo arquivo duas vezes recebe 409 `LISTA_JA_IMPORTADA`.
- [ ] Teste: `origem = 'servico'` com a fonte desligada recebe 409, e com plataforma fora da lista liberada recebe 403, sem chamada HTTP.
- [ ] Papel leitor recebe 403.

**Como verificar**
`deno test supabase/functions/fonte-marketplace` passa. No banco local, enviando o arquivo inteiro de `dados/` como comprador: `select l.nome, l.total_coletado, count(i.*) from lista_sourcing l join lista_sourcing_item i on i.lista_id = l.id group by 1, 2;` devolve 100 e 100; `select nome_bruto, menor_preco_usd, menor_moq, auditora from lista_sourcing_item order by posicao limit 1;` devolve `Shenzhen Lebon Handbags Luggage Co., Ltd | 7.8900 | 200 | SGS`.

**Não fazer**
- Não ligar o serviço de terceiro nem liberar plataforma: é decisão do dono.
- Não raspar marketplace direto da função.
- Não criar fornecedor, perfil de plataforma nem oferta a partir dos itens.
- Não fazer a carga real da lista de 100 fábricas: é da E493.

### E266 — Criar as rotinas de inteligência: processar bruto, consolidar e rodar monitoramentos
- **Fase:** F16 · **Tipo:** borda
- **Depende de:** E093, E099, E101, E103, E105, E163, E164, E186, E188, E189, E217, E228, E239, E250, E255, E256, E258
- **Contrato:** bordas `processar-itens-brutos`, `consolidar-inteligencia` e `monitoramentos-rodar` (`plano/contrato/integracoes.md`, seções 2.3 e 3); funções `processar_itens_brutos`, `consolidar_relacoes_comerciais`, `gerar_evidencias_automaticas` e `recalcular_classe_fornecedor` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `monitoramento`, `monitoramento_achado` e domínios `tipo_monitoramento` e `tipo_achado` (`plano/contrato/dados_04_inteligencia.md`); tabela `alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`)
- **Arquivos:** `supabase/functions/processar-itens-brutos/index.ts`, `supabase/functions/processar-itens-brutos/schema.ts`, `supabase/functions/processar-itens-brutos/index.test.ts`, `supabase/functions/consolidar-inteligencia/index.ts`, `supabase/functions/consolidar-inteligencia/schema.ts`, `supabase/functions/consolidar-inteligencia/index.test.ts`, `supabase/functions/monitoramentos-rodar/index.ts`, `supabase/functions/monitoramentos-rodar/schema.ts`, `supabase/functions/monitoramentos-rodar/retrato.ts`, `supabase/functions/monitoramentos-rodar/comparar.ts`, `supabase/functions/monitoramentos-rodar/index.test.ts`, `supabase/functions/monitoramentos-rodar/fixtures/retrato_anterior.json`, `supabase/functions/monitoramentos-rodar/fixtures/retrato_atual.json`, `supabase/migrations/<carimbo>_agendar_rotinas_inteligencia.sql`, `supabase/rollbacks/<carimbo>_revert_agendar_rotinas_inteligencia.sql`, `supabase/config.toml`

**O que fazer**
1. `processar-itens-brutos`: para cada fonte com item pendente (`processado_em` nulo) em `fonte_item_bruto`, chamar `processar_itens_brutos(fonte_id, 500)` e repetir enquanto a função devolver itens processados, uma fonte de cada vez, até 50 segundos de trabalho. Somar o retorno e gravar o batimento.
2. `consolidar-inteligencia`: achar o que mudou desde o último batimento com sucesso: importadores com `embarque_registro` criado ou alterado, e fornecedores com embarque, homologação ou evidência nova. Chamar `consolidar_relacoes_comerciais(importador_id)` para cada importador; para cada fornecedor, `gerar_evidencias_automaticas(fornecedor_id)` e depois `recalcular_classe_fornecedor(fornecedor_id)`.
3. Na primeira execução (sem batimento anterior), chamar `consolidar_relacoes_comerciais(null)`, que recalcula todos.
4. `monitoramentos-rodar`: escolher os monitoramentos com `ativo = true` cuja próxima ocorrência de `frequencia_cron` depois de `ultima_rodada_em` já passou.
5. Para cada um: chamar os conectores das fontes de `monitoramento.fontes` que estiverem ativas, configuradas e dentro do teto (`fonte-logcomex-embarques`, `fonte-logcomex-ncm`, `fonte-wondev`; para tipo `ncm`, também `fonte-comexstat`), pedindo os 3 últimos meses fechados; depois chamar `processar_itens_brutos` para essas fontes.
6. Em `retrato.ts`, montar o retrato atual do alvo a partir de `embarque_registro` e de `homologacao_anatel`; em `comparar.ts`, comparar com `monitoramento.resumo_ultima_rodada` e gerar os achados.
7. Gravar `monitoramento_achado`, o retrato novo em `resumo_ultima_rodada` e `ultima_rodada_em`; abrir alerta para fornecedor novo.
8. Criar a migração que liga os três jobs que a E228 criou desligados (expressões abaixo), declarar as três funções em `supabase/config.toml` com `verify_jwt = false` (rotina) e escrever os testes.

**Detalhes que não podem faltar**
- Autenticação das três: rotina (`x-cron-secret`). Jobs, em UTC: `comex-processar-itens-brutos` `*/10 * * * *`; `comex-consolidar-inteligencia` `0 6 * * *` (3h de Brasília); `comex-monitoramentos-rodar` `0 * * * *`. Ligar com `cron.alter_job(..., active := true)`, sem criar outro job. Batimento com o nome da função em toda execução, com sucesso ou com erro. A migração de agenda em produção só entra por PR aprovada pelo dono.
- `processar-itens-brutos`: fontes em série, para duas voltas não disputarem os mesmos itens. Erro em uma fonte não impede as outras. Resposta `{ fontes, processados, com_erro, restantes }`.
- Próxima ocorrência do cron: usar uma biblioteca de cron com versão fixada em `deno.json`, registrada na PR; não escrever interpretador próprio. `frequencia_cron` inválida: pular o monitoramento e gravar o motivo em `resumo_ultima_rodada.erro`.
- Alvo do retrato por `tipo`: `importador` (embarques do `importador_id`); `fornecedor` (do `fornecedor_id`); `ncm` (por `ncm_codigo`, como prefixo); `palavra_chave` (busca em `descricao_produto`); `par_importador_fornecedor` (os dois). Conteúdo do retrato, na janela dos 3 últimos meses fechados: lista de fornecedores (pelo `fornecedor_id` ou, sem vínculo, pelo nome normalizado), contagem de embarques e peso por mês, lista de NCM, lista de portos de origem, preço médio por quilo e números de homologação.
- Achados, com os valores do domínio `tipo_achado`: `fornecedor_novo` e `fornecedor_sumiu` (entrou ou saiu da lista); `volume_subiu` e `volume_caiu` (variação de embarques acima de 30%); `ncm_novo`; `porto_novo`; `preco_caiu` e `preco_subiu` (variação do preço médio por quilo acima de 15%); `primeira_homologacao`. Os limiares ficam como constantes em `schema.ts`. A primeira rodada de um monitoramento só grava o retrato: sem retrato anterior, tudo pareceria novo.
- `monitoramento_achado` não tem chave única: antes de inserir, conferir se já existe achado do mesmo monitoramento, tipo e `dados->>'chave'` (fornecedor, NCM ou porto) sem `visto_em`; se existir, não repetir.
- Alerta: só para `fornecedor_novo`, pela regra `FORNECEDOR_NOVO_DETECTADO` (carga E217): `entidade_tipo = 'monitoramento_achado'`, `entidade_id` = o achado, `tenant_id` do monitoramento, `chave_dedup = 'FORNECEDOR_NOVO_DETECTADO|monitoramento:<id>|<chave do fornecedor>'`. Os outros achados aparecem no feed da tela (E389). Entregar notificação é da E268.
- Fonte paga desligada, sem variável ou no teto: pular e listar em `resumo_ultima_rodada.fontes_puladas`. O monitoramento continua, comparando o que já está em `embarque_registro` (por exemplo, o que entrou por arquivo). Não consultar mês aberto nas fontes pagas: o mês fechado só é confiável depois do dia 20 do mês seguinte. Limite por rodada: 20 monitoramentos; o resto fica para a hora seguinte.

**Pronto quando**
- [ ] Teste: `processar-itens-brutos` chama a função do banco até ela devolver zero e para aos 50 segundos, com batimento gravado.
- [ ] Teste: erro em uma fonte não impede o processamento da seguinte.
- [ ] Teste: `consolidar-inteligencia` sem batimento anterior chama `consolidar_relacoes_comerciais(null)`; com batimento, só os importadores que mudaram.
- [ ] Teste: para cada fornecedor atingido, `gerar_evidencias_automaticas` é chamada antes de `recalcular_classe_fornecedor`.
- [ ] Teste: com os dois retratos gravados, a comparação devolve um `fornecedor_novo`, um `volume_caiu` e um `ncm_novo`, e nada mais.
- [ ] Teste: a primeira rodada grava o retrato e nenhum achado.
- [ ] Teste: `fornecedor_novo` abre um alerta com a regra `FORNECEDOR_NOVO_DETECTADO`; rodar de novo não repete o achado nem o alerta.
- [ ] `select jobname, schedule, active from cron.job where jobname in ('comex-processar-itens-brutos','comex-consolidar-inteligencia','comex-monitoramentos-rodar') order by 1;` devolve as três linhas ativas, com as expressões acima.

**Como verificar**
`deno test supabase/functions/processar-itens-brutos`, `deno test supabase/functions/consolidar-inteligencia` e `deno test supabase/functions/monitoramentos-rodar` passam; `supabase db reset` aplica a agenda. Saída da fase, no banco local: depois de importar `fixtures/doze_linhas.csv` (E261) para um importador com apelido confirmado, chamar `processar-itens-brutos` e `consolidar-inteligencia` com o `x-cron-secret`; `select count(*) from embarque_registro;` devolve 10 e `select count(*) from relacao_comercial;` é maior que zero quando há fornecedor resolvido.

**Não fazer**
- Não reescrever em TypeScript a regra de `processar_itens_brutos`, de consolidação ou de classe: as funções de borda só chamam o banco.
- Não enviar e-mail nem WhatsApp: é da E268.
- Não criar monitoramento nem tela: são da E389.
- Não ligar fonte paga para o monitoramento rodar.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E253: `webhook-logcomex` depende de três respostas da Logcomex que a documentação não dá (cadastro da URL, assinatura e reenvio). Até lá vale o segredo no cabeçalho ou no caminho.
- E254: a ficha de `fonte-logcomex-rastreio` cita pedidos, licenças e embarques achados automaticamente, mas "Grava" só lista `embarque`, `conteiner` e `rastreio_evento`. A etapa guarda os identificadores externos em `vinculo_externo` e não grava situação em `pedido_exterior` nem em `licenca`. Os embarques achados automaticamente não têm tabela: ficam em `fonte_item_bruto`.
- E255 e E256: `embarque_registro` não tem valor de `modal` para marítimo sem saber se é contêiner cheio ou carga fracionada.
- E257 e E259: não há variável nem coluna própria para o endereço base da API do agente da Logcomex e da Trademo; as etapas usam `fonte_dados.url_base`.
- E258: o domínio `sistema_externo` não tem valor para Won.dev nem para Trademo, então o identificador da empresa nessas fontes não cabe em `vinculo_externo`.
- E261: linha igual que vem em dois arquivos fica só no primeiro item bruto; desfazer o primeiro arquivo tira a linha, mesmo que o segundo também a traga. Quem desfaz precisa reenviar o segundo.
- E262: `layout_importacao` não tem coluna de situação (rascunho, a conferir, conferido); a etapa marca em `transformacoes`.
- E264: não há regra de alerta para "embarque não encontrado na fonte de rastreio"; a etapa grava só atividade.
- E265: `lista_sourcing_item.selos` é lista de nomes, mas o arquivo de fábricas traz só a quantidade de selos; `lista_sourcing` não tem ligação com `fonte_execucao`.
- E266: `monitoramento_achado` não tem chave de deduplicação; só o achado `fornecedor_novo` tem regra de alerta na lista do manual (`FORNECEDOR_NOVO_DETECTADO`).
