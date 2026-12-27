# Integrações — funções de borda, rotinas, webhooks, eventos e variáveis de ambiente

Contrato de tudo o que roda fora do banco e de tudo o que entra ou sai do sistema. Os detalhes de cada fonte externa (endereços, campos, limites) estão em `pesquisa/01b_logcomex_api_referencia.md`, `pesquisa/07_fontes_gratuitas_e_apis.md` e `pesquisa/09_tributos_reforma_e_apis_oficiais.md`. Antes de codificar um conector, o executor relê a pesquisa e faz uma chamada real de conferência; se a resposta divergir, vale a resposta real, e a divergência entra na PR.

## 1. Regras de toda função de borda

- Molde: `Promo_Supply_V2:supabase/functions/_shared`. Esqueleto: `Deno.serve` → CORS por lista → `OPTIONS` → log com identificador de requisição → limite de taxa → autenticação → validação com zod → trabalho → resposta com cabeçalhos de segurança.
- `verify_jwt = true` é o padrão. As exceções ficam declaradas em `supabase/config.toml`, com comentário dizendo como a função se autentica: rotina (segredo no cabeçalho `x-cron-secret`), webhook (assinatura HMAC), link público (token com hash) ou barramento do kit.
- Erro em formato único: `{ code, message, fields?, requestId }`, com o status HTTP correto. Validação recusada é sempre 422.
- Entrada que grava é idempotente: chave de idempotência em `webhook_events` ou hash no destino.
- Nenhum segredo em código, log ou resposta. Só `Deno.env.get`. A função `saude` informa quais variáveis estão configuradas, nunca o valor.
- Toda chamada de saída passa pelo `_shared/http` (tempo limite, novas tentativas com espera crescente, disjuntor) e grava `integracao_chamada_log`.
- Conector de fonte usa o executor comum (`_shared/fonte`): abre `fonte_execucao`, grava o bruto em `fonte_item_bruto`, conta, grava `fonte_consumo` e para se a fonte bateu o teto mensal.
- Rotina agendada grava batimento em `cron_heartbeats`.
- Execução manual de fonte, pelo botão "Executar agora" de `/inteligencia/fontes`: usa o usuário logado, nunca o segredo da rotina. Uma execução por vez em cada fonte (409 `JA_EM_ANDAMENTO`) e intervalo de 10 minutos entre duas manuais da mesma fonte (429). Não muda a agenda da rotina.
- Cada função tem `index.ts`, `schema.ts` (zod de entrada e saída) e `index.test.ts`.

## 2. Funções de borda

Legenda: **Aut.** = como autentica · **Grava** = tabelas que escreve · **Segredos** = nomes das variáveis.

### 2.1 Base e cálculo

### borda: saude
Diz se o sistema está de pé: banco, variáveis de ambiente, última execução de cada rotina e de cada fonte. Aut.: GET público devolve só `ok` e versão; POST com papel administrador devolve o detalhe. Grava: `dependency_health`.

### borda: calcular-custo
Roda o motor de custo para uma simulação ou para um processo. Entrada: `{ simulacao_id }` ou o corpo completo do cenário. Busca alíquotas, parâmetros com vigência, benefício e câmbio; chama o motor (`packages/motor-custo`); devolve totais, itens, memória e avisos. Aut.: usuário. Grava: `simulacao_custo`, `simulacao_item` por `gravar_resultado_simulacao`.

### borda: comparar-cenarios
Gera as variações pedidas (porto e estado, modalidade, modal, incoterm, quantidade, câmbio, data), calcula cada uma e escreve a recomendação com os riscos. Aut.: usuário. Grava: `simulacao_comparacao`, `simulacao_custo`.

### 2.2 Fontes abertas e oficiais

### borda: fonte-bcb-ptax
Câmbio oficial diário. Dólar e euro pela API da PTAX; yuan, rúpia e dólar de Hong Kong pelo arquivo diário de fechamento do Banco Central; serviço público de referência como reserva quando o oficial falhar, marcado com fonte própria. Aut.: rotina e manual (administrador). Agenda: dias úteis, 13h30 e 19h. Grava: `cotacao_moeda`. Segredos: nenhum.

### borda: fonte-siscomex-ncm
Baixa a tabela NCM pública em JSON e atualiza `ncm`, fechando vigência do que saiu. Aut.: rotina e manual (administrador). Agenda: semanal. Grava: `ncm`.

### borda: fonte-siscomex-atributos
Baixa os atributos exigidos por NCM. Atualiza `ncm_exigencia` (qual órgão pede atributo para qual NCM) e guarda o dicionário de atributos usado em `produto_catalogo_pu`. Aut.: rotina e manual (administrador). Agenda: semanal. Grava: `ncm_exigencia`, `fonte_item_bruto`.

### borda: fonte-aliquotas-ncm
Lê a planilha vigente da tarifa externa comum (imposto de importação) e a planilha da TIPI (IPI), e grava `ncm_aliquota` com vigência, sem apagar a linha anterior. O endereço da planilha da tarifa muda de nome a cada atualização: a função lê o endereço na página oficial. Aut.: rotina e manual. Agenda: mensal. Grava: `ncm_aliquota`.

### borda: fonte-comexstat
Consulta a estatística oficial por NCM, país, via e mês e grava preço, frete e seguro médios. Aut.: rotina e manual. Agenda: mensal, depois do dia 20. Grava: `preco_referencia_ncm`.

### borda: fonte-comtrade
Consulta o UN Comtrade para o preço de exportação declarado pelo país de origem. Aut.: rotina e manual. Grava: `preco_referencia_ncm` com origem própria. Segredos: `COMTRADE_API_KEY` (opcional; sem ela vale o limite público).

### borda: fonte-cnpj
Consulta um CNPJ em três provedores públicos, com alternância quando um falha ou limita. Preenche razão social, endereço, situação, atividade e filiais. Aut.: usuário e rotina. Grava: `importador_cnpj`, `parceiro`, `empresa`.

### borda: fonte-anatel
Baixa o arquivo aberto de produtos homologados, lê em fluxo e grava as homologações. Liga solicitante a importador nacional pelo CNPJ e fabricante a fornecedor por semelhança de nome; o que não ligar vai para a fila de nomes. Cria evidência de fábrica. Aut.: rotina e manual (administrador). Agenda: semanal. Grava: `homologacao_anatel`, `fornecedor_classe_evidencia`, `resolucao_entidade_fila`.

### borda: fonte-feriados
Feriados do Brasil, da China (com os dias de compensação) e da Índia. Aut.: rotina e manual (administrador). Agenda: mensal. Grava: `feriado`.

### borda: fonte-unlocode
Carga dos portos e aeroportos do Brasil, da China, da Índia e de Hong Kong. Aut.: manual. Grava: `local_logistico`.

### borda: fonte-defesa-comercial
Lê a página oficial de medidas em vigor e atualiza antidumping e medidas parecidas por NCM e país. Mudança detectada abre alerta para revisão humana antes de valer no cálculo. Aut.: rotina e manual (administrador). Agenda: semanal. Grava: `medida_defesa_comercial`, `fonte_item_bruto`.

### borda: fonte-sancoes
Baixa as listas públicas de sanções e confere fornecedores e bancos de fornecedor por nome. Achado abre alerta crítico. Além da rodada semanal, confere na hora o fornecedor novo e o banco de toda conta incluída por `propor_dado_bancario`. Grava em `fornecedor_exterior` a data e o resultado da triagem (`sancao_triado_em`, `sancao_resultado`): triagem limpa também fica registrada e é a evidência do item de diligência. Aut.: rotina e manual. Agenda: semanal. Grava: `fonte_item_bruto`, `alerta`, `fornecedor_exterior`.

### borda: fonte-registro-empresa
Consulta o registro de empresas de Hong Kong e o identificador LEI para confirmar existência, data e situação de um fornecedor. Aut.: usuário. Grava: `fornecedor_exterior`, `fornecedor_classe_evidencia`.

### borda: fonte-indice-frete
Série dos índices públicos de frete. Aut.: rotina e manual (administrador). Agenda: semanal. Grava: `indice_frete`.

### borda: fonte-portal-unico
Conector autenticado do Portal Único, desligado até a empresa ter chave de acesso: tratamento tributário e administrativo por NCM, simulação de tratamento administrativo, situação e valores calculados da DUIMP. Aut.: rotina e usuário. Grava: `ncm_exigencia`, `declaracao_importacao`. Segredos: `PORTAL_UNICO_CLIENT_ID`, `PORTAL_UNICO_CLIENT_SECRET`, `PORTAL_UNICO_ROLE_TYPE`, `PORTAL_UNICO_AMBIENTE`.

### borda: webhook-portal-unico
Recebe os avisos do Portal Único sobre a DUIMP (situação, registro, diagnóstico, retificação, ICMS) e sobre produto desativado no catálogo. Responde em menos de 3,5 segundos: grava e processa depois. Aut.: webhook, conforme a documentação oficial. Grava: `webhook_events`, `declaracao_importacao`, `alerta`.

### 2.3 Fontes pagas, rastreio e arquivos

### borda: fonte-logcomex-rastreio
Cliente do rastreio da Logcomex (LogManager v3). Operações: registrar embarque por BL, MBL, HBL, contêiner, reserva ou AWB; consultar embarque; listar status; ler DUIMP; pedidos; licenças; embarques achados automaticamente; saldo. Aut.: usuário e rotina. Grava: `embarque`, `conteiner`, `rastreio_evento` por `registrar_evento_rastreio`. Segredos: `LOGCOMEX_LOGMANAGER_CLIENT_SECRET`, `LOGCOMEX_LOGMANAGER_BASE_URL`.

### borda: webhook-logcomex
Recebe os avisos de mudança de status e de datas. Confere a origem, grava idempotente, traduz o status da Logcomex para o domínio `evento_rastreio` e chama `registrar_evento_rastreio`. Aut.: webhook. Grava: `webhook_events`, `rastreio_evento`. Segredos: `LOGCOMEX_WEBHOOK_SECRET`.

### borda: fonte-logcomex-embarques
Embarques por empresa (Shipment Intel). Consulta por consignatário e período, pagina, grava o bruto. Aut.: usuário e rotina de monitoramento. Grava: `fonte_item_bruto`. Segredos: `LOGCOMEX_BI_API_KEY`, `LOGCOMEX_BI_PRODUCT_SIGNATURE`. Atenção: nos dados marítimos de importação do Brasil a documentação não lista campo de exportador; conferir com a Logcomex antes de contratar.

### borda: fonte-logcomex-ncm
Importações por NCM (NCM Intel), com provável importador e exportador. Aut.: usuário e rotina. Grava: `fonte_item_bruto`. Segredos: `LOGCOMEX_NCM_API_KEY`.

### borda: fonte-logcomex-agente
Executa uma missão publicada de um agente da plataforma de IA da Logcomex e grava a resposta como item bruto. Aut.: usuário. Grava: `fonte_item_bruto`, `fonte_consumo`. Segredos: `LOGCOMEX_AGENTE_API_KEY`, `LOGCOMEX_AGENTE_ID`.

### borda: fonte-wondev
Embarques pela API da Won.dev, paga por resultado. Confere a cobertura do país antes de consultar. Aut.: usuário e rotina. Grava: `fonte_item_bruto`, `fonte_consumo`. Segredos: `WONDEV_API_KEY`.

### borda: fonte-trademo
Embarques e perfis pela API da Trademo. Desligada por padrão. Aut.: usuário. Grava: `fonte_item_bruto`. Segredos: `TRADEMO_API_KEY`.

### borda: importar-arquivo-embarques
Importa arquivo exportado de uma fonte assinada (52wmb, Volza, Logcomex e outras): lê CSV ou XLSX, aplica o layout, valida, grava o bruto, relata erros por linha e permite desfazer a importação. Aut.: usuário. Grava: `importacao_arquivo`, `importacao_arquivo_erro`, `fonte_item_bruto`.

### borda: rastreio-registrar
Liga o rastreio de um embarque na fonte de rastreio ativa (Logcomex ou agregador), conforme `fonte_dados`. Valida o número do contêiner e o armador. Aut.: usuário. Grava: `embarque`.

### borda: fonte-rastreio
Cliente do agregador de rastreio de contêiner. Aut.: rotina. Grava: `rastreio_evento`. Segredos: `RASTREIO_API_KEY`, `RASTREIO_BASE_URL`.

### borda: webhook-rastreio
Recebe os avisos do agregador. Aut.: webhook. Grava: `webhook_events`, `rastreio_evento`. Segredos: `RASTREIO_WEBHOOK_SECRET`.

### borda: rastreio-atualizar
Rotina que consulta os embarques com rastreio ativo que não receberam aviso nas últimas horas; trata os estados "verificando" (até 10 dias) e "não encontrado"; segue o embarque até a devolução do vazio, por até 90 dias depois da descarga. Aut.: rotina. Agenda: a cada 2 horas.

### borda: fonte-marketplace
Lista de fábricas em marketplaces por serviço de terceiro pago por resultado. Desligada por padrão; a entrada padrão é arquivo. Aut.: usuário. Grava: `lista_sourcing`, `lista_sourcing_item`. Segredos: `APIFY_TOKEN`.

### borda: marketplace-buscar
Busca de fornecedor em uma plataforma de venda, por leitura de página pública ou por API de parceiro quando liberada. Escolhe a plataforma, aplica o ritmo e o limite de páginas do `marketplace_catalogo`, grava os achados em `lista_sourcing` e `lista_sourcing_item` e cada passo em `busca_plataforma_passo`. Aut.: usuário (comprador, coordenador, administrador) ou rotina. Grava: `busca_plataforma`, `busca_plataforma_passo`, `lista_sourcing`, `lista_sourcing_item`. Plataforma sem `modo` diferente de `manual` responde 403 `PLATAFORMA_NAO_LIBERADA`.

### borda: marketplace-perfil-ler
Abre o endereço de um perfil escolhido pela pessoa e preenche o que estiver na página: nome, país, província, cidade, funcionários, área, anos na plataforma, auditora, selos e exemplos. Grava o rascunho em `fornecedor_exterior` e `fornecedor_perfil_plataforma` com `origem = 'marketplace'`, sem publicar. Aut.: usuário. Grava: `fornecedor_exterior`, `fornecedor_perfil_plataforma`.

### borda: marketplace-conferir
Rotina que confere o catálogo de leitura: abre a página de busca padrão de cada plataforma e prova se os seletores ainda funcionam. Grava `conferido_em` e `conferido_estado` e abre alerta quando o seletor quebra. Aut.: rotina e administrador. Agenda: semanal.

### borda: processar-itens-brutos
Chama `processar_itens_brutos` em lotes, por fonte, até esvaziar a fila. Aut.: rotina. Agenda: a cada 10 minutos.

### borda: consolidar-inteligencia
Chama `consolidar_relacoes_comerciais`, `gerar_evidencias_automaticas` e `recalcular_classe_fornecedor` para o que mudou. Aut.: rotina. Agenda: diária, de madrugada.

### borda: monitoramentos-rodar
Para cada monitoramento vencido: consulta as fontes escolhidas, compara com a rodada anterior e grava achados (fornecedor novo, volume, NCM, preço). Aut.: rotina. Agenda: a cada hora, respeitando a frequência de cada monitoramento.

### 2.4 Negócio, avisos, IA e links públicos

### borda: alertas-avaliar
Chama `rotina_avaliar_alertas` e enfileira as notificações. Aut.: rotina. Agenda: a cada 30 minutos.

### borda: notificacoes-enviar
Entrega notificações pendentes: no sistema; por e-mail, pelo Resend, como no molde; e por WhatsApp a colaborador ou grupo de trabalho, chamando a função `external-send-message` do Zapp com `project = promo_comex`. Para contato externo com telefone brasileiro, gera o link que abre a conversa no Zapp para uma pessoa revisar e enviar; para fornecedor estrangeiro, entrega o texto pronto para copiar. Respeita as preferências de cada pessoa. Aut.: rotina. Agenda: a cada 5 minutos. Segredos: `RESEND_API_KEY`, `ALERT_EMAIL_FROM`, `ZAPP_MENSAGENS_URL`, `ZAPP_MENSAGENS_SECRET`, `ZAPP_GRUPO_COMEX`.

### borda: resumo-diario
Monta e envia a cada pessoa o resumo do que mudou em 24 horas e do que vence nos próximos dias. Aut.: rotina. Agenda: dias úteis, 7h30.

### borda: documento-extrair
Extrai o texto de um PDF e, com o modelo de IA, os campos do tipo de documento (proforma, invoice, packing list, BL, AWB), com confiança por campo. Nunca grava direto no processo: grava em `processo_documento.dados_extraidos` para revisão. Aut.: usuário. Segredos: os de IA.

### borda: documento-conferir
Chama `executar_conferencia_cruzada` e devolve o resumo das divergências. Aut.: usuário.

### borda: processo-criar-de-documento
Recebe um ou mais PDFs (pedido, proforma, invoice), extrai, propõe o processo preenchido e devolve para revisão; só cria depois da confirmação do usuário. Aut.: usuário.

### borda: ia-sugerir-ncm
Sugere até três NCMs para uma descrição de produto, com a justificativa e as alternativas. A resposta é sempre sugestão, com aviso para validar com o despachante. Aut.: usuário.

### borda: ia-classificar-fornecedor
Lê o que o sistema tem de um fornecedor (registro, nome, variedade de NCM, compradores, plataformas) e propõe evidências de fábrica ou trading para a pessoa confirmar. Aut.: usuário e rotina.

### borda: ia-redigir-mensagem
Preenche um modelo de mensagem com os dados do pedido e redige em inglês e em chinês. Aut.: usuário.

### borda: ia-assistente
Responde perguntas com base no manual, no glossário, na biblioteca de riscos e nos dados que o usuário pode ver. Cita a fonte de cada afirmação; sem fonte, diz que não sabe. Aut.: usuário. Grava: `assistente_consulta`.

### borda: cotacao-publica
Página de resposta de cotação para o fornecedor. GET devolve o pedido; POST grava a proposta. Aut.: token de `link_publico` + limite de taxa. Grava: `cotacao_fornecedor`, `cotacao_fornecedor_item`, `anexo`.

### borda: pedido-publico
Fornecedor informa andamento, anexa fotos e documentos. Aut.: token. Grava: `producao_acompanhamento`, `processo_documento`, `anexo`.

### borda: processo-publico
Leitura do acompanhamento por `vw_processo_publico`. Aut.: token.

### borda: despesa-publica
Prestador lança despesa com comprovante. Aut.: token. Grava: `despesa_parceiro`, `anexo`.

### borda: exportar-relatorio
Gera planilha ou CSV de uma lista filtrada ou de um relatório. Exportação é desligada por padrão no ecossistema (decisões DD-07 e DD-97): a função só atende quem tem linha vigente em `excecao_exportacao`, dada pelo dono por escrito e com prazo; recusa os demais com 403. Aplica limite de linhas e registra quem exportou o quê em `audit_logs`. Aut.: usuário com exceção vigente. Grava: `anexo` no bucket `relatorios`.

### borda: gerar-pdf
Gera o dossiê do processo, o pedido de compra em inglês e o relatório da simulação. Aut.: usuário.

### borda: admin-usuarios
Convida, altera papel e desativa usuário. Aut.: administrador.

### 2.5 Ecossistema

### borda: eventos-despachante
Vem do kit. Envia os eventos da `outbox` aos destinos, com assinatura.

### borda: eventos-inbox
Vem do kit. Recebe eventos de outros sistemas, confere a assinatura e grava em `evento_inbox`.

### borda: tarefas-inbox
Vem do kit. Recebe eventos que viram tarefa pelas regras.

### borda: tarefas-api
Vem do kit. Lista e atualiza tarefas para outros sistemas.

### borda: sincronizar-produtos-gifts
Mantém o espelho local dos produtos de catálogo lidos do Gifts por credencial de leitura própria, nunca por chave de serviço de outro sistema. Aut.: rotina. Grava: `produto` (só os campos espelhados).

## 3. Rotinas agendadas

| Rotina | Frequência | O que faz |
| --- | --- | --- |
| `eventos-despachante` | 1 min | Entrega eventos pendentes |
| `notificacoes-enviar` | 5 min | Entrega notificações |
| `processar-itens-brutos` | 10 min | Camada bronze para prata |
| `alertas-avaliar` | 30 min | Avalia as regras de alerta |
| `monitoramentos-rodar` | 1 h | Roda monitoramentos vencidos |
| `rastreio-atualizar` | 2 h | Atualiza embarques ativos |
| `fonte-bcb-ptax` | dias úteis, 13h30 e 19h | Câmbio do dia |
| `rotina_fechar_dia` (banco) | diária, 1h | Saúde dos processos, free time, pendências |
| `fonte-comtrade` | mensal | Preço declarado na origem |
| `sincronizar-produtos-gifts` | diária | Espelho de produtos do Gifts |
| `rotina_limpar_infra` (banco) | semanal, domingo, 3h | Apaga dado de infraestrutura com mais de 180 dias |
| `rotina_atualizar_exposicao_cambial` (banco) | diária, 19h30 | Fotografia da exposição |
| `consolidar-inteligencia` | diária, 3h | Pares importador e fornecedor, classe |
| `resumo-diario` | dias úteis, 7h30 | Resumo por pessoa |
| `fonte-siscomex-ncm`, `fonte-siscomex-atributos`, `fonte-anatel`, `fonte-defesa-comercial`, `fonte-sancoes`, `fonte-indice-frete` | semanal | Atualiza as bases de referência |
| `fonte-aliquotas-ncm`, `fonte-comexstat`, `fonte-feriados` | mensal | Atualiza alíquotas, preços e feriados |
| `cron_watchdog` (banco) | 15 min | Avisa rotina sem batimento |

## 4. Webhooks de entrada

| Rota | Origem | Como confere | Idempotência |
| --- | --- | --- | --- |
| `webhook-logcomex` | Logcomex | Segredo combinado; conferir na contratação como a Logcomex assina | `webhook_events` por token do embarque e data |
| `webhook-rastreio` | Agregador de rastreio | Assinatura HMAC do provedor | `webhook_events` por identificador do evento |
| `webhook-portal-unico` | Portal Único | Conforme a documentação oficial | `webhook_events` |
| `eventos-inbox` | Outros sistemas da empresa | `x-webhook-signature: sha256=HMAC("${x-timestamp}.${corpo}")`, janela de 5 minutos | `evento_inbox.evento_id` |

## 5. Eventos do ecossistema

Nome curto do sistema: `comex`. Convenção do kit: tipo em minúsculas, português, `<entidade>.<fato no particípio>`; chave de negócio obrigatória; `ids` com chaves universais; `dados` só com identificadores, datas, números e códigos. Tipo novo só passa a existir depois de PR no kit com registro, esquema e exemplos (etapa E292). Antes de criar um tipo, conferir se já existe um equivalente registrado e reutilizar.

### 5.1 Três níveis de integração

A cadeia de compra do ecossistema é toda amarrada ao pedido de compra do Supply (`supply_pedido_compra_id`), e o Finance hoje só aceita pedido de pagamento vindo do Supply, com favorecido que tenha CNPJ. Fornecedor estrangeiro e moeda estrangeira não passam nesse caminho. Por isso a integração entra em três níveis, e o sistema funciona completo já no nível 0.

| Nível | O que liga | Depende de |
| --- | --- | --- |
| 0 | Nada. O Comex registra pagamentos, câmbio, custos e recebimento por conta própria; o Finance lança as contas à mão | Só do Comex |
| 1 | Kit instalado; teste de rota; quadro de tarefas; avisos a colaboradores pelo Zapp; espelho de leitura dos produtos do Gifts | Credencial de leitura do Gifts; cadastro do `promo_comex` no Zapp |
| 2 | Eventos novos do Comex e tratadores nos outros sistemas: pagamento em moeda estrangeira no Finance, chegada prevista no Estoki, cadastro de fornecedor estrangeiro no Singu, revisão de NCM e custo no Gifts | Decisão do dono e PR em cada repositório |

### 5.2 Tipos já registrados no kit que o Comex reutiliza

| Tipo | Dono | Uso no Comex |
| --- | --- | --- |
| `recebimento.conferido` | Estoki | Recebe: grava o espelho em `recebimento`. Exige `supply_pedido_compra_id`: só chega se a importação tiver pedido espelhado no Supply |
| `pagamento.efetuado`, `pagamento.estornado` | Finance | Recebe, quando o pagamento saiu pela cadeia do Supply |
| `tarefa.solicitada`, `tarefa.aviso` | Qualquer sistema | Publica e recebe, pelo kit |
| `colaborador.*`, `acesso.provisionar`, `acesso.revogar` | Departamento Pessoal | Recebe, pelo módulo de acessos do kit |
| `empresa.criada`, `empresa.atualizada` | Singu | Recebe: mantém `singu_fornecedor_id` de importadores e parceiros |
| `kit.rota.teste` | Kit | Prova de rota |

### 5.3 Tipos novos propostos pelo Comex

Não existe no kit tipo para câmbio, NCM, custo de compra, nota de importação, frete internacional nem cadastro de fornecedor novo. Os tipos abaixo são proposta deste plano; o nome final é o aprovado na PR do kit (etapa E292), com entrada em `contratos/registro.json`, esquema em `contratos/eventos/<tipo>/v1.json` e exemplo.

| Tipo proposto | Quando | Chave de negócio | Destino | Para quê |
| --- | --- | --- | --- | --- |
| `importacao.aberta` | Processo sai de rascunho | `importacao:{comex_processo_id}:aberta` | Comex (própria `tarefas-inbox`) | Tarefas da primeira etapa |
| `importacao.etapa_alterada` | Cada mudança de etapa | `importacao:{comex_processo_id}:etapa:{codigo}:{sequencia}` | Comex | Tarefas da etapa nova |
| `importacao.chegada_prevista` | Previsão de chegada definida ou alterada além da tolerância | `importacao:{comex_processo_id}:chegada:{sequencia}:{data}` | Estoki | Previsão de recebimento |
| `importacao.desembaracada` | Desembaraço registrado | `importacao:{comex_processo_id}:desembaracada` | Estoki, Finance | Programar retirada e recebimento |
| `importacao.encerrada` | Fechamento do processo | `importacao:{comex_processo_id}:encerrada` | Gifts | Custo de importação por produto |
| `pagamento_exterior.solicitado` | Pagamento ao exterior liberado | `pagamento_exterior:{comex_pagamento_id}:solicitado:{sequencia}` | Finance | Conta a pagar em moeda estrangeira |
| `pagamento_exterior.suspenso` | Pagamento liberado voltou para "a liberar" (conta do favorecido alterada, ou cancelamento) | `pagamento_exterior:{comex_pagamento_id}:suspenso:{sequencia}` | Finance | Segurar a conta a pagar até nova liberação |
| `importacao.cancelada` | Processo cancelado | `importacao:{comex_processo_id}:cancelada` | Comex, Estoki, Finance | Fechar tarefas, tirar a previsão de recebimento, segurar o que estava programado |
| `numerario.aprovado` | Numerário aprovado | `numerario:{comex_numerario_id}:aprovado` | Finance | Conta a pagar ao despachante ou à trading |
| `fornecedor_exterior.homologado` | Fornecedor passa a homologado | `fornecedor_exterior:{comex_fornecedor_id}:homologado` | Singu | Propor cadastro no mestre |
| `produto.ncm_revisao_proposta` | Parecer de classificação diverge do NCM do catálogo | `produto:{gifts_produto_id}:ncm:{ncm}` | Gifts | O dono do dado decide |

A `{sequencia}` é o número de ordem do fato no próprio registro (a enésima mudança de etapa, o enésimo aviso de previsão, a enésima liberação do pagamento). Sem ela, o fato que se repete com o mesmo valor (a previsão que volta para uma data já avisada, o pagamento liberado de novo depois de travado) seria descartado como repetido, e o destino ficaria com a informação velha. A sequência sai da contagem de fatos daquele tipo já registrados em `atividade` para o registro, mais um. Quem recebe guarda a maior sequência já tratada e ignora a que chegar atrasada.

Regras de publicação: sempre por `eventos_publicar(p_tipo, 'comex', p_dados, p_ids, p_chave_unica, p_versao)`, em função do banco ou em gatilho `SECURITY DEFINER`, nunca nos dois para o mesmo tipo, na transação do fato; uma linha por tipo em `contratos_produzidos`; destino cadastrado por `eventos_destino_salvar`; rota provada por `eventos_rota_testar('comex', '<destino>')`. Evento do próprio Comex que aciona regra de tarefa do Comex usa destino apontando para a própria `tarefas-inbox`.

### 5.4 Caminho alternativo já possível para pagar favorecido nacional

Pagamento a trading, despachante ou transportadora, que têm CNPJ, pode sair pela cadeia que já existe: pedido de compra no Supply, evento `pagamento.solicitado` do Supply e conta a pagar no Finance. É decisão do dono usar esse caminho (ver `plano/00_VISAO_E_ARQUITETURA.md`); o Comex guarda `supply_pedido_compra_id` e `finance_conta_pagar_id` para ligar as pontas.

## 6. Variáveis de ambiente

Públicas, no front (prefixo `VITE_`, vão para o navegador): `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `VITE_APP_NAME`, `VITE_APP_ENV`, `VITE_SENTRY_DSN`, `VITE_ENABLE_DEBUG`, `VITE_MAPA_ESTILO_URL`.

De servidor, em `supabase secrets` ou em segredo do GitHub. As duas exceções são `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`, que ficam só no cofre do banco (Vault):

| Variável | Para quê | Obrigatória |
| --- | --- | --- |
| `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_URL` | Acesso de serviço das funções | Sim |
| `ALLOWED_ORIGINS` | Lista de origens do CORS | Sim |
| `CRON_SECRET` | Portão das rotinas | Sim |
| `APP_URL` | Montar links em e-mail e link público | Sim |
| `LINK_PUBLICO_PEPPER` | Sal do hash dos tokens públicos (HMAC-SHA256). Fica no cofre do banco, lido por `criar_link_publico` e `validar_link_publico` | Sim |
| `PROMO_EVENTOS_CRON_SECRET`, `PROMO_EVENTOS_WEBHOOK_SECRETS`, `PROMO_EVENTOS_<DESTINO>`, `PROMO_TAREFAS_WEBHOOK_SECRETS`, `PROMO_EVENTOS_CONTRATO`, `PROMO_EVENTOS_ENVELOPE` | Barramento do kit | Sim |
| `RESEND_API_KEY`, `ALERT_EMAIL_FROM` | Envio de e-mail pelo Resend, como no molde | Sim |
| `ZAPP_MENSAGENS_URL`, `ZAPP_MENSAGENS_SECRET`, `ZAPP_GRUPO_COMEX` | Aviso por WhatsApp a colaborador ou grupo, pelo Zapp | Não |
| `DADOS_BANCARIOS_CHAVE` | Chave de cifragem dos dados bancários de fornecedor. Fica no cofre do banco, não nas funções de borda | Sim |
| `DEEPSEEK_API_KEY`, `IA_MODELO_TEXTO`, `IA_TETO_USD_MES` | Funções de IA, pelo `_shared/ai_gateway.ts` do molde; modelo padrão `deepseek-flash` | Não: sem a chave as funções de IA respondem "não configurado" |
| `LOGCOMEX_LOGMANAGER_BASE_URL`, `LOGCOMEX_LOGMANAGER_CLIENT_SECRET`, `LOGCOMEX_WEBHOOK_SECRET` | Rastreio da Logcomex | Não |
| `LOGCOMEX_BI_API_KEY`, `LOGCOMEX_BI_PRODUCT_SIGNATURE`, `LOGCOMEX_NCM_API_KEY` | Dados da Logcomex | Não |
| `LOGCOMEX_AGENTE_API_KEY`, `LOGCOMEX_AGENTE_ID` | Agente da Logcomex | Não |
| `WONDEV_API_KEY`, `TRADEMO_API_KEY` | Outras fontes de embarques | Não |
| `RASTREIO_BASE_URL`, `RASTREIO_API_KEY`, `RASTREIO_WEBHOOK_SECRET` | Agregador de rastreio | Não |
| `PORTAL_UNICO_AMBIENTE`, `PORTAL_UNICO_CLIENT_ID`, `PORTAL_UNICO_CLIENT_SECRET`, `PORTAL_UNICO_ROLE_TYPE` | Portal Único autenticado | Não |
| `COMTRADE_API_KEY`, `APIFY_TOKEN` | Fontes opcionais | Não |
| `GIFTS_LEITURA_URL`, `GIFTS_LEITURA_KEY` | Leitura do catálogo no Gifts com credencial própria | Não, até a integração |
| `SENTRY_DSN_EDGE` | Erros das funções | Não |

Regra: fonte sem variável configurada aparece na tela de fontes como "não configurada" e o resto do sistema funciona sem ela.
