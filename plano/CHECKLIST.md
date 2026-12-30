# Lista de verificação das 507 etapas

Marque a caixa na mesma PR que conclui a etapa. Gerado de `ROTEIRO_parte1.md` e `ROTEIRO_parte2.md`.


## F00

- [x] **E001** Ler o plano, os contratos e as regras do executor; conferir os pré-requisitos da máquina
- [x] **E002** Criar a estrutura de pastas do repositório, .gitignore, .editorconfig e .gitattributes
- [x] **E003** Gravar as regras de trabalho do executor: branch, commit, PR e modelo de PR
- [x] **E004** Fixar versões de Node e do gerenciador de pacotes; criar package.json com os scripts padrão
- [x] **E005** Instalar e configurar o Supabase CLI local (supabase/config.toml)
- [x] **E006** Criar o esqueleto Vite + React + TypeScript que compila e mostra uma página de estado
- [x] **E007** Configurar TypeScript estrito, ESLint e Prettier com as regras do ecossistema
- [x] **E008** Configurar Vitest e Testing Library com um teste de exemplo
- [x] **E009** Configurar Deno para as funções de borda: deno.json, lint, fmt e teste de exemplo
- [x] **E010** Configurar testes de banco com pgTAP e o script npm run teste:banco
- [x] **E011** Criar a integração contínua inicial: lint, tipos, testes, build e banco limpo
- [x] **E012** Criar .env.example com todas as variáveis do contrato e o validador de ambiente
- [x] **E013** Criar o script verificar-contrato, que lista o que o contrato pede e o código ainda não tem
- [x] **E014** Criar PROGRESSO.md e a rotina de marcar etapas concluídas com evidência

## F01

- [ ] **E015** Criar o projeto Supabase do Promo Comex e registrar o ref oficial (exige aprovação do dono: custo)
- [x] **E016** Habilitar as extensões: pgcrypto, pg_trgm, unaccent, pg_cron, pg_net, pgtap e supabase_vault
- [x] **E017** Criar o padrão de migração (modelo com prova e reversão) e os gatilhos padrão de updated_at e autoria
- [x] **E018** Criar a base multiempresa no molde do Supply: organizations, tenants, user_tenants, user_organizations e funções
- [x] **E019** Criar perfis e papéis no molde do Supply: profiles, user_roles, app_role, permissions, role_permissions e funções
- [x] **E020** Instalar o kit promo-tarefas pelo sincronizador, gravar a trava de versão e ligar a conferência na integração contínua
- [x] **E021** Aplicar o modelo de acessos do kit
- [x] **E022** Aplicar o modelo de eventos do kit e registrar o sistema comex
- [x] **E023** Aplicar o modelo de tarefas do kit e criar o quadro Importação
- [x] **E024** Aplicar o modelo de chaves mestras do kit
- [x] **E025** Escrever a matriz de permissões por papel e tabela e criar as funções de autorização do Comex
- [x] **E026** Criar a trilha de auditoria e o registro de segurança no molde do Supply
- [x] **E027** Criar notificações no molde do Supply
- [x] **E028** Criar a observabilidade no molde do Supply: batimentos, alertas de sistema, saúde de dependências e idempotência de webhook
- [x] **E029** Configurar o cofre de segredos do banco e a cifragem dos dados bancários
- [ ] **E030** Configurar o Auth (e-mail, convites, senha, URLs) e criar os buckets do Storage
- [ ] **E031** Criar o script de geração de tipos do banco e as sementes de desenvolvimento (grupo, empresa, um usuário por papel)
- [ ] **E032** Testar a base: papéis, isolamento por empresa, auditoria, gatilhos padrão e rota de eventos

## F02

- [x] **E033** Criar configuracao_sistema, com os parâmetros iniciais, e excecao_exportacao
- [x] **E034** Criar link_publico (token com hash, validade e revogação)
- [x] **E035** Criar anexo, com versão, hash e ligação a qualquer entidade
- [x] **E036** Criar comentario e atividade
- [x] **E037** Criar etiqueta, etiqueta_vinculo, visao_salva e preferencia_usuario
- [x] **E038** Criar o gerador de constantes de domínio: lê os domínios do contrato e grava src/dominio/valores.ts
- [x] **E039** Criar vinculo_externo e integracao_chamada_log
- [ ] **E040** Criar o gerador de fks_tardias.md e do dicionário de dados a partir do contrato

## F03

- [x] **E041** Criar pais e uf, com carga de países (ISO) e das 27 unidades da federação
- [x] **E042** Criar moeda e cotacao_moeda, com carga das moedas USD, CNY, INR, EUR e BRL
- [x] **E043** Criar incoterm, com carga dos 11 termos de 2020 e a matriz de responsabilidades
- [x] **E044** Criar unidade_medida, com carga
- [x] **E045** Criar local_logistico, com índices de busca
- [x] **E046** Criar tipo_conteiner, com carga das medidas úteis
- [x] **E047** Criar rota_logistica
- [x] **E048** Criar tarifa_local
- [x] **E049** Criar feriado
- [x] **E050** Criar ncm, com busca textual
- [x] **E051** Criar tributo, com carga dos tributos da importação
- [x] **E052** Criar ncm_aliquota, com vigência
- [x] **E053** Criar icms_uf
- [x] **E054** Criar parametro_fiscal e a função parametro_fiscal_vigente
- [x] **E055** Criar regime_tributario
- [x] **E056** Criar orgao_anuente e ncm_exigencia
- [x] **E057** Criar medida_defesa_comercial
- [x] **E058** Criar beneficio_fiscal_uf
- [x] **E059** Criar documento_tipo
- [x] **E060** Criar custo_categoria

## F04

- [x] **E061** Criar a função validar_cnpj e a tabela empresa
- [x] **E062** Criar empresa_habilitacao
- [x] **E063** Criar parceiro
- [x] **E064** Criar parceiro_contato
- [x] **E065** Criar parceiro_tabela_preco
- [x] **E066** Criar parceiro_avaliacao
- [x] **E067** Criar trading_contrato
- [x] **E068** Criar produto, com cubagem calculada e busca
- [x] **E069** Criar produto_conformidade e produto_catalogo_pu
- [x] **E070** Criar produto_preco_historico

## F05

- [x] **E071** Criar fornecedor_exterior, com busca e índices de semelhança
- [x] **E072** Criar fornecedor_contato
- [x] **E073** Criar fornecedor_perfil_plataforma
- [x] **E074** Criar fornecedor_certificacao
- [x] **E075** Criar fornecedor_dado_bancario, com a conta cifrada e acesso restrito
- [x] **E076** Criar verificacao_modelo e verificacao_modelo_item
- [x] **E077** Criar verificacao_execucao e verificacao_execucao_item
- [x] **E078** Criar fornecedor_avaliacao
- [x] **E079** Criar fornecedor_oferta
- [x] **E080** Criar lista_sourcing e lista_sourcing_item
- [x] **E081** Criar rfq e rfq_item
- [x] **E082** Criar rfq_convite
- [x] **E083** Criar cotacao_fornecedor
- [x] **E084** Criar cotacao_fornecedor_item
- [x] **E085** Criar amostra
- [x] **E086** Criar interacao_fornecedor
- [x] **E087** Criar modelo_mensagem
- [x] **E088** Criar inspecao
- [x] **E089** Criar inspecao_item
- [ ] **E090** Criar contrato_fornecedor

## F06

- [ ] **E091** Criar fonte_dados
- [ ] **E092** Criar fonte_execucao
- [ ] **E093** Criar fonte_item_bruto (camada bronze)
- [ ] **E094** Criar fonte_consumo
- [ ] **E095** Criar importador_nacional
- [ ] **E096** Criar importador_cnpj
- [ ] **E097** Criar a função normalizar_nome_empresa, com testes de nomes reais
- [ ] **E098** Criar importador_alias e fornecedor_alias, com índices de semelhança
- [ ] **E099** Criar embarque_registro (camada prata), com todos os índices
- [ ] **E100** Criar resolucao_entidade_fila
- [ ] **E101** Criar relacao_comercial (camada ouro)
- [ ] **E102** Criar fornecedor_classe_evidencia
- [ ] **E103** Criar homologacao_anatel
- [ ] **E104** Criar preco_referencia_ncm
- [ ] **E105** Criar monitoramento e monitoramento_achado
- [ ] **E106** Criar layout_importacao
- [x] **E107** Criar importacao_arquivo e importacao_arquivo_erro
- [x] **E108** Criar cobertura_fonte

## F07

- [x] **E109** Criar kanban_etapa
- [x] **E110** Criar kanban_etapa_item_modelo
- [x] **E111** Criar marco_tipo
- [x] **E112** Criar processo_importacao, com todos os índices
- [x] **E113** Criar processo_participante
- [x] **E114** Criar processo_etapa_historico
- [x] **E115** Criar processo_checklist_item
- [x] **E116** Criar processo_marco
- [x] **E117** Criar pedido_exterior
- [x] **E118** Criar pedido_item
- [x] **E119** Criar processo_item
- [x] **E120** Criar producao_acompanhamento
- [x] **E121** Criar processo_documento
- [x] **E122** Criar conferencia_cruzada
- [x] **E123** Criar ocorrencia
- [x] **E124** Criar processo_risco
- [x] **E125** Criar reclamacao_fornecedor
- [x] **E126** Publicar no Realtime as tabelas que as telas acompanham ao vivo

## F08

- [x] **E127** Criar embarque
- [x] **E128** Criar conteiner e a função validar_numero_conteiner
- [x] **E129** Criar rastreio_evento, com gravação idempotente
- [x] **E130** Criar sobreestadia
- [x] **E131** Criar cotacao_frete
- [x] **E132** Criar seguro_carga
- [x] **E133** Criar transporte_interno
- [x] **E134** Criar recebimento e recebimento_item
- [x] **E135** Criar indice_frete
- [x] **E136** Criar escala_navio

## F09

- [x] (**E137**) Criar licenca
- [x] (**E138**) Criar declaracao_importacao
- [x] (**E139**) Criar declaracao_adicao e declaracao_item
- [x] (**E140**) Criar exigencia_fiscal
- [x] (**E141**) Criar nota_fiscal
- [x] (**E142**) Criar numerario
- [x] (**E143**) Criar prestacao_contas
- [x] (**E144**) Criar despesa_parceiro
- [x] (**E145**) Criar radar_movimento
- [x] (**E146**) Criar classificacao_fiscal_parecer

## F10

- [x] **E147** Criar pagamento_exterior
- [x] **E148** Criar contrato_cambio, com as colunas calculadas
- [x] **E149** Criar contrato_cambio_vinculo
- [x] **E150** Criar cotacao_cambio_instituicao
- [x] **E151** Criar exposicao_cambial
- [x] **E152** Criar custo_lancamento
- [x] **E153** Criar custo_rateio
- [x] **E154** Criar fechamento_processo
- [x] **E155** Criar simulacao_comparacao
- [x] **E156** Criar simulacao_custo
- [x] **E157** Criar simulacao_item
- [x] **E158** Criar plano_importacao

## F11

- [x] **E159** Criar risco_catalogo
- [x] **E160** Criar conhecimento_artigo, com busca textual
- [x] **E161** Criar glossario_termo, com busca textual
- [x] **E162** Criar dica_contextual
- [x] **E163** Criar regra_alerta
- [x] **E164** Criar alerta, com chave de deduplicação
- [x] **E165** Criar licao_aprendida e decisao_registro
- [x] **E166** Criar assistente_consulta
- [x] **E166a** Marca de etapa aplicada (provas idempotentes entre etapas)

## F12

- [x] **E167** Criar as chaves estrangeiras tardias listadas em fks_tardias.md
- [ ] **E168** Criar gerar_codigo e os gatilhos de código automático nas tabelas com coluna codigo
- [ ] **E169** Criar registrar_atividade e os gatilhos de atividade nas tabelas principais
- [ ] **E170** Criar instanciar_checklist_etapa e marcar_checklist_item
- [ ] **E171** Criar validar_saida_etapa
- [ ] **E172** Criar mover_processo_etapa e avancar_processo_por_evento
- [ ] **E173** Criar registrar_marco e recalcular_previsoes_processo
- [ ] **E174** Criar calcular_saude_processo, rotina_fechar_dia, pausar_processo e retomar_processo
- [ ] **E175** Criar criar_processo, duplicar_processo e cancelar_processo
- [ ] **E176** Criar criar_processo_de_cotacao e criar_processo_de_simulacao
- [ ] **E177** Criar alocar_item_pedido, cancelar_pedido, gerar_parcelas_pedido, recalcular_saldo_pedido e os gatilhos de saldo do pedido
- [ ] **E178** Criar registrar_evento_rastreio e calcular_free_time
- [ ] **E179** Criar executar_conferencia_cruzada e confirmar_recebimento
- [ ] **E180** Criar verificar_conformidade_produto e verificar_conformidade_processo
- [ ] **E181** Criar sugerir_riscos_processo e decidir_inspecao
- [ ] **E182** Criar o gatilho registrar_alteracao_dado_bancario e as funções propor_dado_bancario, verificar_dado_bancario, fornecedor_dado_bancario_ler, liberar_pagamento e registrar_envio_pagamento
- [ ] **E183** Criar vincular_cambio_pagamento, aprovar_numerario, aprovar_despesa_parceiro e os gatilhos de saldo do contrato de câmbio
- [ ] **E184** Criar ratear_custos_processo e fechar_processo
- [ ] **E185** Criar gravar_resultado_simulacao, radar_saldo e registrar_declaracao
- [ ] **E186** Criar processar_itens_brutos
- [ ] **E187** Criar resolver_entidade, desfazer_resolucao e mesclar_fornecedores
- [ ] **E188** Criar consolidar_relacoes_comerciais e comparar_periodos_importador
- [ ] **E189** Criar recalcular_classe_fornecedor e gerar_evidencias_automaticas
- [ ] **E190** Criar promover_item_lista, pontuar_cotacoes e tamanho_amostra_aql
- [ ] **E191** Criar rotina_avaliar_alertas, reconhecer_alerta, resolver_alerta, rotina_atualizar_exposicao_cambial e rotina_limpar_infra
- [ ] **E192** Criar criar_link_publico, validar_link_publico e usuario_pode_exportar
- [ ] **E193** Criar busca_global e painel_indicadores
- [ ] **E194** Criar as visões de processo e de início
- [ ] **E195** Criar as visões de operação e de financeiro
- [ ] **E196** Criar as visões de inteligência, fornecedores e indicadores

## F13

- [ ] **E197** Criar a auditoria de RLS no molde do Supply e confrontar pg_policies com a matriz de permissões
- [ ] **E198** Testar por papel as permissões de referência, empresas, parceiros e produtos
- [ ] **E199** Testar por papel as permissões de fornecedores e compra, inclusive o acesso restrito aos dados bancários
- [ ] **E200** Testar por papel as permissões da inteligência
- [ ] **E201** Testar por papel as permissões de processo, logística e aduana
- [ ] **E202** Testar por papel as permissões de financeiro, custos e simulações
- [ ] **E203** Testar por papel as permissões de conhecimento, alertas e tabelas transversais, e o isolamento entre empresas
- [ ] **E204** Criar as políticas do Storage por bucket e testá-las
- [ ] **E205** Ligar a trilha de auditoria nas tabelas sensíveis
- [ ] **E206** Rodar os assessores de segurança e de desempenho do Supabase e corrigir cada apontamento
- [ ] **E207** Testar no banco as funções do processo: criar, mover etapa, checklist, marcos e saúde
- [ ] **E208** Testar no banco as funções financeiras: liberar pagamento, câmbio, rateio, fechamento e Radar
- [ ] **E209** Testar no banco as funções de inteligência: normalização, resolução de nomes, consolidação e classe
- [ ] **E210** Carregar portos, terminais, tarifas e rotas com tempo de trânsito (Brasil, China e Índia)
- [ ] **E211** Carregar parâmetros fiscais e regimes tributários com vigência e base legal
- [ ] **E212** Carregar ICMS por estado e benefícios fiscais estaduais
- [ ] **E213** Carregar órgãos anuentes, exigências por NCM de brindes e medidas de defesa comercial
- [ ] **E214** Carregar os tipos de documento com os campos de conferência
- [ ] **E215** Carregar as categorias de custo
- [ ] **E216** Carregar as etapas do Kanban, os marcos e a lista de verificação de cada etapa
- [ ] **E217** Carregar a biblioteca de riscos e as regras de alerta
- [ ] **E218** Carregar o glossário, os artigos do manual e as dicas contextuais
- [ ] **E219** Carregar os modelos de lista de verificação e os modelos de mensagem em inglês e chinês
- [ ] **E220** Carregar feriados e paradas de 2027 e os dados de demonstração para desenvolvimento

## F14

- [x] **E221** Criar a estrutura de supabase/functions e o _shared de CORS, cabeçalhos de segurança e resposta padrão
- [x] **E222** Criar o _shared de autenticação: usuário, papel, empresa, segredo de rotina e cliente de serviço
- [x] **E223** Criar o _shared de log estruturado, identificador de requisição e registro em integracao_chamada_log
- [ ] **E224** Criar o _shared de HTTP: tempo limite, novas tentativas, disjuntor e limite de taxa
- [ ] **E225** Criar o _shared de validação com zod, contrato único de erro e idempotência de entrada
- [ ] **E226** Criar o executor de fonte: abre a execução, grava o bruto, conta, mede consumo e respeita o teto de gasto
- [ ] **E227** Criar a função saude e a verificação das variáveis de ambiente
- [ ] **E228** Criar o agendamento: pg_cron chamando funções de borda com segredo, batimentos e vigia das rotinas
- [ ] **E229** Criar o núcleo do motor de custo: tipos, arredondamento, conversão de moeda e memória de cálculo
- [ ] **E230** Implementar no motor o regime anterior à reforma: valor aduaneiro, II, IPI, PIS, COFINS, adicional, AFRMM, Taxa Siscomex e ICMS
- [ ] **E231** Implementar no motor o regime de transição da reforma: CBS, IBS, IPI residual, Imposto Seletivo e as opções ligáveis
- [ ] **E232** Implementar no motor os benefícios estaduais, as modalidades com trading, o antidumping, as despesas, o rateio e o calendário de desembolso
- [ ] **E233** Criar os casos de referência do motor e publicar o pacote para o front e para o Deno
- [ ] **E234** Criar as funções calcular-custo e comparar-cenarios

## F15

- [ ] **E235** Criar o conector de câmbio do Banco Central: PTAX, arquivo de fechamento para yuan, rúpia e dólar de Hong Kong, e câmbio de referência reserva
- [ ] **E236** Criar o conector da tabela NCM pública do Portal Único
- [ ] **E237** Criar o conector dos atributos por NCM do Portal Único, que alimenta exigências e o catálogo de produtos
- [ ] **E238** Criar o conector das alíquotas por NCM: planilha da tarifa externa comum e planilha da TIPI
- [ ] **E239** Criar o conector do Comex Stat para preço, frete e seguro médios por NCM
- [ ] **E240** Criar o conector do UN Comtrade para o preço de exportação declarado na origem
- [ ] **E241** Criar o conector de consulta de CNPJ com três provedores e alternância
- [ ] **E242** Criar o conector da base aberta de homologações da Anatel
- [ ] **E243** Criar o conector de feriados do Brasil, da China e da Índia
- [ ] **E244** Criar a carga de portos e aeroportos pelo UN/LOCODE
- [ ] **E245** Criar o conector das medidas de defesa comercial em vigor
- [ ] **E246** Criar o conector de listas de sanções e a triagem de fornecedor
- [ ] **E247** Criar o conector de registro de empresas no exterior: Hong Kong e identificador LEI
- [ ] **E248** Criar o conector de índices de frete
- [ ] **E249** Criar o conector autenticado do Portal Único: tratamento tributário e administrativo, situação da DUIMP e avisos
- [ ] **E250** Registrar todas as fontes em fonte_dados, inclusive as de consulta manual com link, agendar as rotinas e fazer a primeira carga

## F16

- [ ] **E251** Criar o cliente da Logcomex: autenticação, token em memória, limites e erros
- [ ] **E252** Criar o registro e a consulta de embarques no rastreio da Logcomex
- [ ] **E253** Criar o receptor de avisos da Logcomex
- [ ] **E254** Ligar no rastreio da Logcomex os pedidos, as licenças, os embarques achados automaticamente e o saldo
- [ ] **E255** Criar o conector de embarques por empresa da Logcomex
- [ ] **E256** Criar o conector de importações por NCM da Logcomex
- [ ] **E257** Criar o conector de agente da Logcomex
- [ ] **E258** Criar o conector da Won.dev
- [ ] **E259** Criar o conector da Trademo, desligado por padrão
- [ ] **E260** Criar a importação de arquivo de embarques: leitura de CSV e XLSX e mapeamento de colunas
- [ ] **E261** Completar a importação de arquivo: validação, gravação na camada bronze, relatório de erros e desfazer
- [ ] **E262** Criar os layouts prontos de importação: 52wmb, Volza, Logcomex e genérico
- [ ] **E263** Criar o rastreio por agregador: registrar embarque e consultar
- [ ] **E264** Criar o receptor de avisos do agregador e a rotina de atualização dos embarques ativos
- [ ] **E265** Criar o conector de listas de fábricas em marketplaces
- [ ] **E266** Criar as rotinas de inteligência: processar bruto, consolidar e rodar monitoramentos

## F16B

- [x] **E267** Criar o catálogo de leitura das plataformas chinesas de venda
- [x] **E268** Criar o leitor de páginas públicas de marketplace
- [ ] **E269** Criar a busca de fornecedor em tempo real nas plataformas
- [ ] **E270** Criar consolidar_busca_plataforma
- [ ] **E271** Criar a leitura de perfil de fornecedor pela página da plataforma
- [ ] **E272** Criar a rotina semanal que confere os seletores das plataformas
- [ ] **E273** Criar a tela de busca de fornecedor nas plataformas

## F17

- [ ] **E274** Criar a rotina de alertas
- [ ] **E275** Criar o envio de notificações no sistema e por e-mail
- [ ] **E276** Ligar o envio de avisos por WhatsApp pelo Zapp e os avisos a contatos externos
- [ ] **E277** Criar o resumo diário por pessoa
- [ ] **E278** Criar o _shared de IA: provedor configurável, registro de consumo e teto de gasto
- [ ] **E279** Criar a leitura de documento: texto do PDF e extração de campos por tipo
- [ ] **E280** Criar a conferência cruzada de documentos
- [ ] **E281** Criar a abertura de processo a partir de documento
- [ ] **E282** Criar a sugestão de NCM
- [ ] **E283** Criar a coleta automática de evidências de fábrica ou trading
- [ ] **E284** Criar a redação de mensagens em inglês e chinês
- [ ] **E285** Criar o assistente com fontes internas
- [ ] **E286** Criar a resposta de cotação por link
- [ ] **E287** Criar o andamento do pedido por link
- [ ] **E288** Criar o acompanhamento do processo e o lançamento de despesa por link
- [ ] **E289** Criar a exportação de tabelas e relatórios, com limite e registro
- [ ] **E290** Criar a geração de PDF: dossiê do processo, pedido de compra em inglês e simulação
- [ ] **E291** Criar a administração de usuários

## F18

- [ ] **E292** Registrar no kit os tipos de evento do Comex: linha no registro, esquema e exemplos (PR no repositório do kit)
- [ ] **E293** Criar os gatilhos que publicam os eventos do Comex com chave de negócio
- [ ] **E294** Cadastrar os destinos, ligar as rotas e aprovar o teste de rota de cada uma
- [ ] **E295** Criar o tratador dos eventos recebidos pelo Comex
- [ ] **E296** Integrar com o Gifts: espelho de produto e NCM, proposta de revisão de NCM e custo importado
- [ ] **E297** Integrar com o Finance: empresas, pedido de pagamento em moeda estrangeira, numerário, despesas e a volta do pagamento
- [ ] **E298** Integrar com o Singu: chave do fornecedor nacional e proposta de cadastro do fornecedor estrangeiro
- [ ] **E299** Integrar com o Estoki: chegada prevista e espelho do recebimento conferido
- [ ] **E300** Integrar com Supply, Loggi e Zapp: pedido espelhado, coleta rodoviária e avisos
- [ ] **E301** Criar as regras de tarefa do Comex e o painel de saúde das integrações

## F19

- [ ] **E302** Alinhar dependências, versões e scripts do front com o molde do Supply
- [ ] **E303** Configurar Tailwind, shadcn/ui, os tokens de design e os temas claro e escuro
- [ ] **E304** Criar a estrutura de pastas por funcionalidade e o alias de importação
- [ ] **E305** Criar o cliente Supabase com sessão protegida e identificador de requisição, e ligar os tipos gerados
- [ ] **E306** Configurar o TanStack Query: chaves, erro padrão, invalidação e persistência
- [ ] **E307** Criar a autenticação: sessão, empresa atual, papéis e guarda de rota
- [ ] **E308** Criar o roteador com todas as rotas do contrato, carregadas sob demanda, e os papéis por rota
- [ ] **E309** Criar o layout: menu lateral por módulo, cabeçalho, trilha e comportamento em tela estreita
- [ ] **E310** Criar os componentes de estado: carregando, vazio, erro e sem permissão
- [ ] **E311** Criar a TabelaDados: paginação no servidor, ordenação, filtros na URL e seletor de colunas
- [ ] **E312** Criar a base de formulários e os campos padrão: moeda, data, NCM, CNPJ, contêiner, percentual e markdown
- [ ] **E313** Criar os seletores de entidade com busca: fornecedor, produto, parceiro, NCM, local, moeda e usuário
- [ ] **E314** Criar o envio de arquivos e os visualizadores de PDF e imagem
- [ ] **E315** Criar os componentes de comentário, linha de atividades e menção
- [ ] **E316** Criar etiquetas, visões salvas e preferências do usuário
- [ ] **E317** Criar as notificações em tempo real e os avisos na tela
- [ ] **E318** Criar a paleta de comandos e a busca global
- [ ] **E319** Criar as dicas contextuais e o glossário ao passar o mouse
- [ ] **E320** Configurar idiomas e formatação: português no sistema, inglês e chinês nas telas públicas
- [ ] **E321** Criar os componentes de gráfico e de indicador
- [ ] **E322** Criar o componente de mapa
- [ ] **E323** Criar o tratamento global de erros, o limite de erro por rota e a telemetria

## F20

- [ ] **E324** Criar a tela de entrada
- [ ] **E325** Criar as telas de recuperar e de definir senha
- [ ] **E326** Criar as telas de sem acesso e de página não encontrada
- [ ] **E327** Criar o painel: estrutura e faixa de contadores
- [ ] **E328** Completar o painel: exceções, prazos, pagamentos e free time
- [ ] **E329** Completar o painel: gráficos, mapa, Radar, achados e moedas
- [ ] **E330** Criar o roteiro de primeiros passos do painel vazio
- [ ] **E331** Criar a tela de exceções
- [ ] **E332** Criar a tela de pendências
- [ ] **E333** Ligar o módulo de tarefas do kit
- [ ] **E334** Criar as telas de notificações e de busca
- [ ] **E335** Criar a tela de conta do usuário

## F21

- [ ] **E336** Criar os dados do Kanban: etapas, cartões, filtros e atualização em tempo real
- [ ] **E337** Criar o quadro e as colunas do Kanban
- [ ] **E338** Criar o cartão do processo com semáforo, prazos e indicadores
- [ ] **E339** Criar o arrastar e soltar com validação no banco e desfazer
- [ ] **E340** Criar o diálogo de mudança de etapa: pendências, forçar e retroceder
- [ ] **E341** Criar filtros, busca e visões salvas do Kanban
- [ ] **E342** Criar raias, recolhimento por macrofase e aviso de limite da coluna
- [ ] **E343** Criar a gaveta de resumo do processo
- [ ] **E344** Criar o painel de orientação da etapa
- [ ] **E345** Criar as ações em lote e o uso do Kanban pelo teclado
- [ ] **E346** Criar a versão do Kanban para tela estreita
- [ ] **E347** Criar a lista de processos
- [ ] **E348** Criar o calendário de processos
- [ ] **E349** Criar a linha do tempo de processos
- [ ] **E350** Criar o mapa de embarques
- [ ] **E351** Criar o assistente de novo processo: caminho do zero
- [ ] **E352** Completar o assistente: caminhos por cotação e por simulação
- [ ] **E353** Completar o assistente: caminho por documento lido por IA
- [ ] **E354** Criar a lista e o detalhe de pedidos de compra
- [ ] **E355** Criar a lista de embarques e o cadastro em lote
- [ ] **E356** Criar o painel de free time e sobreestadia
- [ ] **E357** Criar a central de documentos e a lista de ocorrências

## F22

- [ ] **E358** Criar a estrutura do detalhe: cabeçalho, trilha de etapas, faixa de prazos e abas
- [ ] **E359** Criar as ações do cabeçalho: avançar, pausar, cancelar, duplicar, seguir e link público
- [ ] **E360** Criar a aba Resumo
- [ ] **E361** Criar a linha do tempo de marcos
- [ ] **E362** Criar a aba Itens
- [ ] **E363** Criar a aba Pedidos e produção
- [ ] **E364** Criar a aba Embarque: cartão do embarque e cadastro
- [ ] **E365** Completar a aba Embarque: contêineres, free time e sobreestadia
- [ ] **E366** Completar a aba Embarque: linha do tempo do rastreio e mapa da rota
- [ ] **E367** Completar a aba Embarque: cotações de frete, seguro e rascunho do BL
- [ ] **E368** Criar a aba Documentos: grade, envio e visualizador
- [ ] **E369** Completar a aba Documentos: leitura por IA e revisão dos campos
- [ ] **E370** Completar a aba Documentos: conferência cruzada
- [ ] **E371** Criar a aba Aduana: licenças
- [ ] **E372** Completar a aba Aduana: declaração, adições e exigências
- [ ] **E373** Completar a aba Aduana: notas fiscais e comparativo de tributos
- [ ] **E374** Criar a aba Financeiro: pagamentos e liberação
- [ ] **E375** Completar a aba Financeiro: numerário, prestação de contas e despesas
- [ ] **E376** Criar a aba Custos: lançamentos e previsto contra realizado
- [ ] **E377** Completar a aba Custos: rateio, custo por item e fechamento
- [ ] **E378** Criar a aba Qualidade
- [ ] **E379** Criar a aba Riscos e ocorrências
- [ ] **E380** Criar as abas Lista de verificação e Histórico
- [ ] **E381** Criar a lista de recebimentos e a conferência no celular

## F23

- [ ] **E382** Criar o aviso de cobertura e limites dos dados, usado em todas as telas de inteligência
- [ ] **E383** Criar a visão geral da inteligência
- [ ] **E384** Criar a lista de importadores e o cadastro por CNPJ
- [ ] **E385** Criar o perfil do importador: cabeçalho, CNPJs e apelidos
- [ ] **E386** Completar o perfil do importador: fornecedores, série mensal, NCMs e portos
- [ ] **E387** Completar o perfil do importador: homologações, cobertura por fonte e atualização nas fontes
- [ ] **E388** Criar a lista de exportadores mapeados
- [ ] **E389** Criar o explorador de embarques: busca e filtros
- [ ] **E390** Completar o explorador de embarques: colunas, selos e exportação
- [ ] **E391** Criar a rede de fornecimento
- [ ] **E392** Criar a matriz importador por exportador
- [ ] **E393** Criar a comparação de períodos
- [ ] **E394** Criar os preços de referência por NCM
- [ ] **E395** Criar a tela de homologações da Anatel
- [ ] **E396** Criar os monitoramentos e o feed de achados
- [ ] **E397** Criar a fila de nomes
- [ ] **E398** Criar a importação de arquivo: envio, fonte e layout
- [ ] **E399** Completar a importação de arquivo: mapeamento, prévia, validação e resultado
- [ ] **E400** Criar a tela de fontes: lista, gaveta e execução manual
- [ ] **E401** Completar a tela de fontes: consumo, orçamento e erros

## F24

- [ ] **E402** Criar o executor de listas de verificação, usado na diligência, na proforma e no BL
- [ ] **E403** Criar o diretório de fornecedores
- [ ] **E404** Criar o perfil do fornecedor: estrutura, dados e contatos
- [ ] **E405** Completar o perfil: fábrica ou trading, com as evidências
- [ ] **E406** Completar o perfil: plataformas, certificações e diligência
- [ ] **E407** Completar o perfil: clientes, ofertas, cotações, pedidos e processos
- [ ] **E408** Completar o perfil: qualidade, conversas, avaliações e arquivos
- [ ] **E409** Completar o perfil: dados bancários com acesso restrito
- [ ] **E410** Criar a comparação de fornecedores
- [ ] **E411** Criar as listas de busca e a importação de lista por arquivo
- [ ] **E412** Criar a lista de pedidos de cotação
- [ ] **E413** Criar o assistente de nova cotação
- [ ] **E414** Criar o detalhe da cotação: convites e respostas
- [ ] **E415** Completar o detalhe da cotação: comparador e decisão
- [ ] **E416** Criar a lista e o detalhe de amostras
- [ ] **E417** Criar a lista e a agenda de inspeções
- [ ] **E418** Criar o detalhe da inspeção, com amostragem e decisão
- [ ] **E419** Criar a tela de mensagens para fornecedor
- [ ] **E420** Criar a tela de contratos
- [ ] **E421** Criar o registro de conversas e o lembrete de próxima ação com o fornecedor

## F25

- [ ] **E422** Criar a agenda de pagamentos ao exterior
- [ ] **E423** Criar o diálogo de liberação de pagamento, com as travas
- [ ] **E424** Criar a tela de câmbio: contratos e vínculos
- [ ] **E425** Completar a tela de câmbio: taxas, cotações e exposição
- [ ] **E426** Criar numerários e prestação de contas
- [ ] **E427** Criar a aprovação de despesas de parceiros
- [ ] **E428** Criar os custos por processo
- [ ] **E429** Criar o fluxo de caixa das importações
- [ ] **E430** Criar o painel do limite do Radar
- [ ] **E431** Criar a lista de simulações e o início da nova simulação: itens e condições
- [ ] **E432** Completar a nova simulação: rota, modalidade, estados, benefício e despesas
- [ ] **E433** Criar o resultado da simulação: resumo, cascata e tributos
- [ ] **E434** Completar o resultado: por item, memória de cálculo, desembolso e avisos
- [ ] **E435** Criar o comparador de cenários: gerador
- [ ] **E436** Completar o comparador: lado a lado, recomendação e decisão
- [ ] **E437** Criar a calculadora de contêiner
- [ ] **E438** Criar o planejador de prazos
- [ ] **E439** Criar o verificador de NCM
- [ ] **E440** Criar a tabela de amostragem e o comparador de incoterms
- [ ] **E441** Criar o plano de importação

## F26

- [ ] **E442** Criar o manual e o leitor de artigo
- [ ] **E443** Criar o glossário e a biblioteca de riscos
- [ ] **E444** Criar o assistente
- [ ] **E445** Criar as decisões registradas e as lições aprendidas
- [ ] **E446** Criar a lista de produtos e a importação do catálogo
- [ ] **E447** Criar a ficha do produto
- [ ] **E448** Criar o cadastro de NCM
- [ ] **E449** Criar o cadastro de parceiros
- [ ] **E450** Criar empresas, habilitações e contratos com tradings
- [ ] **E451** Criar portos, terminais e rotas
- [ ] **E452** Criar as tabelas de apoio
- [ ] **E453** Criar os parâmetros fiscais
- [ ] **E454** Criar o catálogo de relatórios e a estrutura de relatório
- [ ] **E455** Criar os relatórios de prazo, fornecedor e operação
- [ ] **E456** Criar os relatórios de custo, câmbio, economia e consumo de fontes
- [ ] **E457** Criar a configuração do Kanban
- [ ] **E458** Criar a configuração de alertas
- [ ] **E459** Criar as configurações de documentos, custos e listas de verificação
- [ ] **E460** Criar usuários e parâmetros do sistema
- [ ] **E461** Criar integrações e auditoria
- [ ] **E462** Criar a tela pública de resposta de cotação
- [ ] **E463** Criar as telas públicas de pedido, processo e despesa

## F27

- [ ] **E464** Testar os utilitários e as validações: CNPJ, contêiner, NCM, moeda e datas
- [ ] **E465** Ligar os casos de referência do motor de custo na integração contínua
- [ ] **E466** Testar as funções de borda com fontes simuladas
- [ ] **E467** Testar os conectores contra respostas gravadas (teste de contrato)
- [ ] **E468** Testar os componentes principais: Kanban, tabela e formulários
- [ ] **E469** Teste de ponta a ponta: entrar e mover cartão no Kanban
- [ ] **E470** Teste de ponta a ponta: um processo do planejamento ao encerramento
- [ ] **E471** Teste de ponta a ponta: cotação por link público e comparador
- [ ] **E472** Teste de ponta a ponta: importar arquivo de embarques e resolver nomes
- [ ] **E473** Teste de ponta a ponta: pagamento travado por troca de conta bancária
- [ ] **E474** Medir acessibilidade e desempenho e corrigir o que passar do limite
- [ ] **E475** Completar a integração contínua: lint, tipos, testes, build, banco limpo, auditoria de RLS e kit
- [ ] **E476** Ligar o verificar-contrato na integração contínua: toda tabela, tela e função do contrato existe no código
- [ ] **E477** Revisar a segurança: políticas, funções, links públicos, webhooks e segredos no pacote do front

## F28

- [ ] **E478** Escrever o README do sistema e o guia de instalação local
- [ ] **E479** Escrever AGENTS.md, CLAUDE.md e a pasta docs/agentes no molde do Supply
- [ ] **E480** Escrever docs/arquitetura: visão, diagramas e registro de decisões
- [ ] **E481** Gerar docs/banco: dicionário de dados, diagrama e matriz de permissões
- [ ] **E482** Escrever docs/funcoes: referência das funções de borda e das funções do banco
- [ ] **E483** Escrever docs/integracoes: fontes, webhooks, eventos e variáveis de ambiente
- [ ] **E484** Escrever docs/operacao: rotinas, alertas, reprocessamento e restauração
- [ ] **E485** Escrever o manual do usuário por papel
- [ ] **E486** Escrever o guia da primeira importação
- [ ] **E487** Registrar o Comex no manual do ecossistema (PR no Promo_Ecossistema)

## F29

- [ ] **E488** Definir e gravar as variáveis de ambiente e os segredos de cada ambiente
- [ ] **E489** Criar os ambientes de desenvolvimento, homologação e produção
- [ ] **E490** Publicar o front na Vercel no molde do Supply
- [ ] **E491** Criar o fluxo de publicação das funções de borda e de aplicação das migrações
- [ ] **E492** Configurar cópia de segurança e provar uma restauração
- [ ] **E493** Ligar o monitoramento: erros do front, logs das funções, batimentos e alertas ao time
- [ ] **E494** Proteger as rotas públicas e os webhooks: limite de taxa, assinatura e tamanho de corpo
- [ ] **E495** Revisar privacidade e retenção: dados bancários, anexos, logs e exportações
- [ ] **E496** Fazer o teste de carga leve e ajustar índices
- [ ] **E497** Cumprir a lista de entrada em produção

## F30

- [ ] **E498** Carregar a empresa, as habilitações e os parceiros reais
- [ ] **E499** Carregar os seis importadores nacionais, seus CNPJs e os exportadores já apurados no estudo
- [ ] **E500** Carregar a lista de 100 fábricas auditadas de mochila do repositório
- [ ] **E501** Carregar os produtos piloto com o preço pago hoje ao fornecedor nacional
- [ ] **E502** Ligar as fontes abertas e conferir as primeiras execuções
- [ ] **E503** Ligar a fonte paga escolhida e importar os embarques da XBZ
- [ ] **E504** Rodar a simulação real de mochila escolar em três cenários de porto, estado e modalidade
- [ ] **E505** Conduzir um processo piloto de ponta a ponta e revisar com o dono
- [ ] **E506** Treinar o time e ajustar etapas, listas de verificação e regras de alerta
- [ ] **E507** Fazer o aceite do sistema e registrar o plano de evolução
