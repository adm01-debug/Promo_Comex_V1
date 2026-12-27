# Roteiro das 500 etapas — parte 2 (F14 a F30: funções de borda, integrações, telas, testes, documentação e entrada em operação)

Formato das linhas igual ao da parte 1.

## F14 — Funções de borda: base comum e motor de cálculo (E221–E234)
Objetivo: a base que toda função de borda usa, no molde de `Promo_Supply_V2:supabase/functions/_shared`, e o motor de custo de importação com teste. Contrato: `integracoes.md` e `motor_de_custo.md`. Saída da fase: `deno test` verde e o motor reproduz todos os casos de referência.
```
E221 | F14 | borda | Criar a estrutura de supabase/functions e o _shared de CORS, cabeçalhos de segurança e resposta padrão |
E222 | F14 | borda | Criar o _shared de autenticação: usuário, papel, empresa, segredo de rotina e cliente de serviço |
E223 | F14 | borda | Criar o _shared de log estruturado, identificador de requisição e registro em integracao_chamada_log |
E224 | F14 | borda | Criar o _shared de HTTP: tempo limite, novas tentativas, disjuntor e limite de taxa |
E225 | F14 | borda | Criar o _shared de validação com zod, contrato único de erro e idempotência de entrada |
E226 | F14 | borda | Criar o executor de fonte: abre a execução, grava o bruto, conta, mede consumo e respeita o teto de gasto |
E227 | F14 | borda | Criar a função saude e a verificação das variáveis de ambiente | borda:saude
E228 | F14 | banco | Criar o agendamento: pg_cron chamando funções de borda com segredo, batimentos e vigia das rotinas |
E229 | F14 | motor | Criar o núcleo do motor de custo: tipos, arredondamento, conversão de moeda e memória de cálculo | doc:plano/contrato/motor_de_custo.md
E230 | F14 | motor | Implementar no motor o regime anterior à reforma: valor aduaneiro, II, IPI, PIS, COFINS, adicional, AFRMM, Taxa Siscomex e ICMS |
E231 | F14 | motor | Implementar no motor o regime de transição da reforma: CBS, IBS, IPI residual, Imposto Seletivo e as opções ligáveis |
E232 | F14 | motor | Implementar no motor os benefícios estaduais, as modalidades com trading, o antidumping, as despesas, o rateio e o calendário de desembolso |
E233 | F14 | teste | Criar os casos de referência do motor e publicar o pacote para o front e para o Deno |
E234 | F14 | borda | Criar as funções calcular-custo e comparar-cenarios | borda:calcular-custo, borda:comparar-cenarios
```

## F15 — Conectores de fontes abertas e oficiais (E235–E250)
Objetivo: trazer para o banco tudo o que é gratuito e tem API, arquivo aberto ou consulta pública. Contrato: `integracoes.md` e `pesquisa/07_fontes_gratuitas_e_apis.md`. Saída da fase: cada conector roda agendado, grava execução e tem teste com resposta gravada.
```
E235 | F15 | borda | Criar o conector de câmbio do Banco Central: PTAX, arquivo de fechamento para yuan, rúpia e dólar de Hong Kong, e câmbio de referência reserva | borda:fonte-bcb-ptax
E236 | F15 | borda | Criar o conector da tabela NCM pública do Portal Único | borda:fonte-siscomex-ncm
E237 | F15 | borda | Criar o conector dos atributos por NCM do Portal Único, que alimenta exigências e o catálogo de produtos | borda:fonte-siscomex-atributos
E238 | F15 | borda | Criar o conector das alíquotas por NCM: planilha da tarifa externa comum e planilha da TIPI | borda:fonte-aliquotas-ncm
E239 | F15 | borda | Criar o conector do Comex Stat para preço, frete e seguro médios por NCM | borda:fonte-comexstat
E240 | F15 | borda | Criar o conector do UN Comtrade para o preço de exportação declarado na origem | borda:fonte-comtrade
E241 | F15 | borda | Criar o conector de consulta de CNPJ com três provedores e alternância | borda:fonte-cnpj
E242 | F15 | borda | Criar o conector da base aberta de homologações da Anatel | borda:fonte-anatel
E243 | F15 | borda | Criar o conector de feriados do Brasil, da China e da Índia | borda:fonte-feriados
E244 | F15 | borda | Criar a carga de portos e aeroportos pelo UN/LOCODE | borda:fonte-unlocode
E245 | F15 | borda | Criar o conector das medidas de defesa comercial em vigor | borda:fonte-defesa-comercial
E246 | F15 | borda | Criar o conector de listas de sanções e a triagem de fornecedor | borda:fonte-sancoes
E247 | F15 | borda | Criar o conector de registro de empresas no exterior: Hong Kong e identificador LEI | borda:fonte-registro-empresa
E248 | F15 | borda | Criar o conector de índices de frete | borda:fonte-indice-frete
E249 | F15 | borda | Criar o conector autenticado do Portal Único: tratamento tributário e administrativo, situação da DUIMP e avisos | borda:fonte-portal-unico, borda:webhook-portal-unico
E250 | F15 | dados | Registrar todas as fontes em fonte_dados, inclusive as de consulta manual com link, agendar as rotinas e fazer a primeira carga | tabela:fonte_dados
```

## F16 — Conectores de fontes pagas, rastreio e arquivos (E251–E266)
Objetivo: as fontes assinadas entram por conector trocável; o que não tem API entra por arquivo. Contrato: `integracoes.md`, `pesquisa/01b_logcomex_api_referencia.md`. Saída da fase: um embarque de teste é rastreado de ponta a ponta e um arquivo de embarques é importado, deduplicado e consolidado.
```
E251 | F16 | borda | Criar o cliente da Logcomex: autenticação, token em memória, limites e erros |
E252 | F16 | borda | Criar o registro e a consulta de embarques no rastreio da Logcomex | borda:fonte-logcomex-rastreio
E253 | F16 | borda | Criar o receptor de avisos da Logcomex | borda:webhook-logcomex
E254 | F16 | borda | Ligar no rastreio da Logcomex os pedidos, as licenças, os embarques achados automaticamente e o saldo |
E255 | F16 | borda | Criar o conector de embarques por empresa da Logcomex | borda:fonte-logcomex-embarques
E256 | F16 | borda | Criar o conector de importações por NCM da Logcomex | borda:fonte-logcomex-ncm
E257 | F16 | borda | Criar o conector de agente da Logcomex | borda:fonte-logcomex-agente
E258 | F16 | borda | Criar o conector da Won.dev | borda:fonte-wondev
E259 | F16 | borda | Criar o conector da Trademo, desligado por padrão | borda:fonte-trademo
E260 | F16 | borda | Criar a importação de arquivo de embarques: leitura de CSV e XLSX e mapeamento de colunas | borda:importar-arquivo-embarques
E261 | F16 | borda | Completar a importação de arquivo: validação, gravação na camada bronze, relatório de erros e desfazer |
E262 | F16 | dados | Criar os layouts prontos de importação: 52wmb, Volza, Logcomex e genérico | tabela:layout_importacao
E263 | F16 | borda | Criar o rastreio por agregador: registrar embarque e consultar | borda:rastreio-registrar, borda:fonte-rastreio
E264 | F16 | borda | Criar o receptor de avisos do agregador e a rotina de atualização dos embarques ativos | borda:webhook-rastreio, borda:rastreio-atualizar
E265 | F16 | borda | Criar o conector de listas de fábricas em marketplaces | borda:fonte-marketplace
E266 | F16 | borda | Criar as rotinas de inteligência: processar bruto, consolidar e rodar monitoramentos | borda:processar-itens-brutos, borda:consolidar-inteligencia, borda:monitoramentos-rodar
```

## F16B — Busca de fornecedores nas plataformas de venda da China (E267–E273)
Objetivo: o sistema buscar fornecedor em tempo real nas nove plataformas de venda usadas para prospectar e validar fábrica — Global Sources (globalsources.com), Alibaba (alibaba.com), Made-in-China (made-in-china.com), DHgate (dhgate.com e pt.dhgate.com, mesma plataforma), HKTDC (60.hktdc.com e sourcing.hktdc.com, duas portas do mesmo conselho), 1688 (1688.com), China Goods (en.chinagoods.com) — inclusive quando a plataforma não publica API para comprador: leitura de página pública com o ritmo e o limite do catálogo, e API de parceiro quando existir e o dono liberar. Decisão do dono em 27/12/2026: usar leitura de página pública. Contrato: `integracoes.md` (bordas `marketplace-buscar`, `marketplace-perfil-ler` e `marketplace-conferir`), `dados_05_sourcing.md` (tabelas `marketplace_catalogo`, `busca_plataforma` e `busca_plataforma_passo`, domínio `plataforma_fornecedor`), `telas_2_inteligencia_fornecedores.md` (`/fornecedores/busca`), `pesquisa/07_fontes_gratuitas_e_apis.md` seção 7 e `pesquisa/09b_plataformas_chinesas_de_venda.md`. Saída da fase: uma busca por termo nas nove plataformas, com resultado gravado, item promovido a fornecedor e a leitura provada pela rotina de conferência.
```
E267 | F16B | banco | Criar o catálogo de leitura das plataformas chinesas de venda | tabela:marketplace_catalogo, tabela:busca_plataforma, tabela:busca_plataforma_passo, dominio:plataforma_fornecedor
E268 | F16B | borda | Criar o leitor de páginas públicas de marketplace |
E269 | F16B | borda | Criar a busca de fornecedor em tempo real nas plataformas | borda:marketplace-buscar
E270 | F16B | banco | Criar consolidar_busca_plataforma | funcao:consolidar_busca_plataforma
E271 | F16B | borda | Criar a leitura de perfil de fornecedor pela página da plataforma | borda:marketplace-perfil-ler
E272 | F16B | borda | Criar a rotina semanal que confere os seletores das plataformas | borda:marketplace-conferir
E273 | F16B | tela | Criar a tela de busca de fornecedor nas plataformas | tela:/fornecedores/busca
```

## F17 — Funções de negócio, avisos, IA e links públicos (E267–E291)
Objetivo: as automações que tiram trabalho manual. Saída da fase: alerta de free time chega por e-mail, um PDF de proforma vira processo revisável e um fornecedor responde cotação por link.
```
E267 | F17 | borda | Criar a rotina de alertas | borda:alertas-avaliar
E268 | F17 | borda | Criar o envio de notificações no sistema e por e-mail | borda:notificacoes-enviar
E269 | F17 | borda | Ligar o envio de avisos por WhatsApp pelo Zapp e os avisos a contatos externos |
E270 | F17 | borda | Criar o resumo diário por pessoa | borda:resumo-diario
E271 | F17 | borda | Criar o _shared de IA: provedor configurável, registro de consumo e teto de gasto |
E272 | F17 | borda | Criar a leitura de documento: texto do PDF e extração de campos por tipo | borda:documento-extrair
E273 | F17 | borda | Criar a conferência cruzada de documentos | borda:documento-conferir
E281 | F17 | borda | Criar a abertura de processo a partir de documento | borda:processo-criar-de-documento
E282 | F17 | borda | Criar a sugestão de NCM | borda:ia-sugerir-ncm
E283 | F17 | borda | Criar a coleta automática de evidências de fábrica ou trading | borda:ia-classificar-fornecedor
E284 | F17 | borda | Criar a redação de mensagens em inglês e chinês | borda:ia-redigir-mensagem
E285 | F17 | borda | Criar o assistente com fontes internas | borda:ia-assistente
E286 | F17 | borda | Criar a resposta de cotação por link | borda:cotacao-publica
E287 | F17 | borda | Criar o andamento do pedido por link | borda:pedido-publico
E288 | F17 | borda | Criar o acompanhamento do processo e o lançamento de despesa por link | borda:processo-publico, borda:despesa-publica
E289 | F17 | borda | Criar a exportação de tabelas e relatórios, com limite e registro | borda:exportar-relatorio
E290 | F17 | borda | Criar a geração de PDF: dossiê do processo, pedido de compra em inglês e simulação | borda:gerar-pdf
E291 | F17 | borda | Criar a administração de usuários | borda:admin-usuarios
```

## F18 — Integração com o ecossistema (E292–E301)
Objetivo: o Comex conversa com os outros sistemas só pelo barramento de eventos e por leitura autorizada, respeitando quem é dono de cada dado. Contrato: `integracoes.md`, seção de eventos. Saída da fase: teste de rota aprovado com cada destino e um ciclo completo de pedido de pagamento provado em homologação.
```
E292 | F18 | integracao | Registrar no kit os tipos de evento do Comex: linha no registro, esquema e exemplos (PR no repositório do kit) |
E293 | F18 | banco | Criar os gatilhos que publicam os eventos do Comex com chave de negócio |
E294 | F18 | integracao | Cadastrar os destinos, ligar as rotas e aprovar o teste de rota de cada uma |
E295 | F18 | banco | Criar o tratador dos eventos recebidos pelo Comex | funcao:eventos_tratador_do_sistema
E296 | F18 | integracao | Integrar com o Gifts: espelho de produto e NCM, proposta de revisão de NCM e custo importado | borda:sincronizar-produtos-gifts
E297 | F18 | integracao | Integrar com o Finance: empresas, pedido de pagamento em moeda estrangeira, numerário, despesas e a volta do pagamento |
E298 | F18 | integracao | Integrar com o Singu: chave do fornecedor nacional e proposta de cadastro do fornecedor estrangeiro |
E299 | F18 | integracao | Integrar com o Estoki: chegada prevista e espelho do recebimento conferido |
E300 | F18 | integracao | Integrar com Supply, Loggi e Zapp: pedido espelhado, coleta rodoviária e avisos |
E301 | F18 | integracao | Criar as regras de tarefa do Comex e o painel de saúde das integrações | tabela:regras_tarefa
```

## F19 — Front: fundação (E302–E323)
Objetivo: o esqueleto do front no molde do Supply e os componentes que todas as telas reutilizam. Saída da fase: todas as rotas do contrato existem e abrem uma página com os três estados padrão.
```
E302 | F19 | front | Alinhar dependências, versões e scripts do front com o molde do Supply |
E303 | F19 | front | Configurar Tailwind, shadcn/ui, os tokens de design e os temas claro e escuro |
E304 | F19 | front | Criar a estrutura de pastas por funcionalidade e o alias de importação |
E305 | F19 | front | Criar o cliente Supabase com sessão protegida e identificador de requisição, e ligar os tipos gerados |
E306 | F19 | front | Configurar o TanStack Query: chaves, erro padrão, invalidação e persistência |
E307 | F19 | front | Criar a autenticação: sessão, empresa atual, papéis e guarda de rota |
E308 | F19 | front | Criar o roteador com todas as rotas do contrato, carregadas sob demanda, e os papéis por rota |
E309 | F19 | front | Criar o layout: menu lateral por módulo, cabeçalho, trilha e comportamento em tela estreita |
E310 | F19 | front | Criar os componentes de estado: carregando, vazio, erro e sem permissão |
E311 | F19 | front | Criar a TabelaDados: paginação no servidor, ordenação, filtros na URL e seletor de colunas |
E312 | F19 | front | Criar a base de formulários e os campos padrão: moeda, data, NCM, CNPJ, contêiner, percentual e markdown |
E313 | F19 | front | Criar os seletores de entidade com busca: fornecedor, produto, parceiro, NCM, local, moeda e usuário |
E314 | F19 | front | Criar o envio de arquivos e os visualizadores de PDF e imagem |
E315 | F19 | front | Criar os componentes de comentário, linha de atividades e menção |
E316 | F19 | front | Criar etiquetas, visões salvas e preferências do usuário |
E317 | F19 | front | Criar as notificações em tempo real e os avisos na tela |
E318 | F19 | front | Criar a paleta de comandos e a busca global |
E319 | F19 | front | Criar as dicas contextuais e o glossário ao passar o mouse |
E320 | F19 | front | Configurar idiomas e formatação: português no sistema, inglês e chinês nas telas públicas |
E321 | F19 | front | Criar os componentes de gráfico e de indicador |
E322 | F19 | front | Criar o componente de mapa |
E323 | F19 | front | Criar o tratamento global de erros, o limite de erro por rota e a telemetria |
```

## F20 — Front: acesso, início e painel (E324–E335)
Contrato: `telas_1_acesso_inicio_processos.md`, seções Acesso e Início.
```
E324 | F20 | tela | Criar a tela de entrada | tela:/entrar
E325 | F20 | tela | Criar as telas de recuperar e de definir senha | tela:/recuperar-senha, tela:/definir-senha
E326 | F20 | tela | Criar as telas de sem acesso e de página não encontrada | tela:/sem-acesso, tela:/nao-encontrada
E327 | F20 | tela | Criar o painel: estrutura e faixa de contadores | tela:/
E328 | F20 | tela | Completar o painel: exceções, prazos, pagamentos e free time |
E329 | F20 | tela | Completar o painel: gráficos, mapa, Radar, achados e moedas |
E330 | F20 | tela | Criar o roteiro de primeiros passos do painel vazio |
E331 | F20 | tela | Criar a tela de exceções | tela:/excecoes
E332 | F20 | tela | Criar a tela de pendências | tela:/pendencias
E333 | F20 | tela | Ligar o módulo de tarefas do kit | tela:/tarefas
E334 | F20 | tela | Criar as telas de notificações e de busca | tela:/notificacoes, tela:/busca
E335 | F20 | tela | Criar a tela de conta do usuário | tela:/perfil
```

## F21 — Front: Kanban e visões de processos (E336–E357)
Contrato: `telas_1_acesso_inicio_processos.md`, seção Processos. Saída da fase: mover um cartão valida no banco, grava histórico e atualiza a tela dos outros usuários.
```
E336 | F21 | front | Criar os dados do Kanban: etapas, cartões, filtros e atualização em tempo real |
E337 | F21 | tela | Criar o quadro e as colunas do Kanban | tela:/processos
E338 | F21 | front | Criar o cartão do processo com semáforo, prazos e indicadores |
E339 | F21 | front | Criar o arrastar e soltar com validação no banco e desfazer |
E340 | F21 | front | Criar o diálogo de mudança de etapa: pendências, forçar e retroceder |
E341 | F21 | front | Criar filtros, busca e visões salvas do Kanban |
E342 | F21 | front | Criar raias, recolhimento por macrofase e aviso de limite da coluna |
E343 | F21 | front | Criar a gaveta de resumo do processo |
E344 | F21 | front | Criar o painel de orientação da etapa |
E345 | F21 | front | Criar as ações em lote e o uso do Kanban pelo teclado |
E346 | F21 | front | Criar a versão do Kanban para tela estreita |
E347 | F21 | tela | Criar a lista de processos | tela:/processos/lista
E348 | F21 | tela | Criar o calendário de processos | tela:/processos/calendario
E349 | F21 | tela | Criar a linha do tempo de processos | tela:/processos/linha-do-tempo
E350 | F21 | tela | Criar o mapa de embarques | tela:/processos/mapa
E351 | F21 | tela | Criar o assistente de novo processo: caminho do zero | tela:/processos/novo
E352 | F21 | tela | Completar o assistente: caminhos por cotação e por simulação |
E353 | F21 | tela | Completar o assistente: caminho por documento lido por IA |
E354 | F21 | tela | Criar a lista e o detalhe de pedidos de compra | tela:/pedidos, tela:/pedidos/:id
E355 | F21 | tela | Criar a lista de embarques e o cadastro em lote | tela:/embarques
E356 | F21 | tela | Criar o painel de free time e sobreestadia | tela:/conteineres
E357 | F21 | tela | Criar a central de documentos e a lista de ocorrências | tela:/documentos, tela:/ocorrencias
```

## F22 — Front: detalhe do processo (E358–E381)
Contrato: `telas_1_acesso_inicio_processos.md`, telas `/processos/:id` e abas.
```
E358 | F22 | tela | Criar a estrutura do detalhe: cabeçalho, trilha de etapas, faixa de prazos e abas | tela:/processos/:id
E359 | F22 | front | Criar as ações do cabeçalho: avançar, pausar, cancelar, duplicar, seguir e link público |
E360 | F22 | tela | Criar a aba Resumo | tela:/processos/:id/resumo
E361 | F22 | front | Criar a linha do tempo de marcos |
E362 | F22 | tela | Criar a aba Itens | tela:/processos/:id/itens
E363 | F22 | tela | Criar a aba Pedidos e produção | tela:/processos/:id/pedidos
E364 | F22 | tela | Criar a aba Embarque: cartão do embarque e cadastro | tela:/processos/:id/embarque
E365 | F22 | front | Completar a aba Embarque: contêineres, free time e sobreestadia |
E366 | F22 | front | Completar a aba Embarque: linha do tempo do rastreio e mapa da rota |
E367 | F22 | front | Completar a aba Embarque: cotações de frete, seguro e rascunho do BL |
E368 | F22 | tela | Criar a aba Documentos: grade, envio e visualizador | tela:/processos/:id/documentos
E369 | F22 | front | Completar a aba Documentos: leitura por IA e revisão dos campos |
E370 | F22 | front | Completar a aba Documentos: conferência cruzada |
E371 | F22 | tela | Criar a aba Aduana: licenças | tela:/processos/:id/aduana
E372 | F22 | front | Completar a aba Aduana: declaração, adições e exigências |
E373 | F22 | front | Completar a aba Aduana: notas fiscais e comparativo de tributos |
E374 | F22 | tela | Criar a aba Financeiro: pagamentos e liberação | tela:/processos/:id/financeiro
E375 | F22 | front | Completar a aba Financeiro: numerário, prestação de contas e despesas |
E376 | F22 | tela | Criar a aba Custos: lançamentos e previsto contra realizado | tela:/processos/:id/custos
E377 | F22 | front | Completar a aba Custos: rateio, custo por item e fechamento |
E378 | F22 | tela | Criar a aba Qualidade | tela:/processos/:id/qualidade
E379 | F22 | tela | Criar a aba Riscos e ocorrências | tela:/processos/:id/riscos
E380 | F22 | tela | Criar as abas Lista de verificação e Histórico | tela:/processos/:id/checklist, tela:/processos/:id/historico
E381 | F22 | tela | Criar a lista de recebimentos e a conferência no celular | tela:/recebimentos, tela:/recebimentos/:id
```

## F23 — Front: inteligência de mercado (E382–E401)
Contrato: `telas_2_inteligencia_fornecedores.md`, seção Inteligência.
```
E382 | F23 | front | Criar o aviso de cobertura e limites dos dados, usado em todas as telas de inteligência |
E383 | F23 | tela | Criar a visão geral da inteligência | tela:/inteligencia
E384 | F23 | tela | Criar a lista de importadores e o cadastro por CNPJ | tela:/inteligencia/importadores
E385 | F23 | tela | Criar o perfil do importador: cabeçalho, CNPJs e apelidos | tela:/inteligencia/importadores/:id
E386 | F23 | front | Completar o perfil do importador: fornecedores, série mensal, NCMs e portos |
E387 | F23 | front | Completar o perfil do importador: homologações, cobertura por fonte e atualização nas fontes |
E388 | F23 | tela | Criar a lista de exportadores mapeados | tela:/inteligencia/exportadores
E389 | F23 | tela | Criar o explorador de embarques: busca e filtros | tela:/inteligencia/embarques
E390 | F23 | front | Completar o explorador de embarques: colunas, selos e exportação |
E391 | F23 | tela | Criar a rede de fornecimento | tela:/inteligencia/rede
E392 | F23 | tela | Criar a matriz importador por exportador | tela:/inteligencia/matriz
E393 | F23 | tela | Criar a comparação de períodos | tela:/inteligencia/comparar-periodos
E394 | F23 | tela | Criar os preços de referência por NCM | tela:/inteligencia/precos
E395 | F23 | tela | Criar a tela de homologações da Anatel | tela:/inteligencia/anatel
E396 | F23 | tela | Criar os monitoramentos e o feed de achados | tela:/inteligencia/monitoramentos
E397 | F23 | tela | Criar a fila de nomes | tela:/inteligencia/deduplicacao
E398 | F23 | tela | Criar a importação de arquivo: envio, fonte e layout | tela:/inteligencia/importar
E399 | F23 | front | Completar a importação de arquivo: mapeamento, prévia, validação e resultado |
E400 | F23 | tela | Criar a tela de fontes: lista, gaveta e execução manual | tela:/inteligencia/fontes
E401 | F23 | front | Completar a tela de fontes: consumo, orçamento e erros |
```

## F24 — Front: fornecedores e compra (E402–E421)
Contrato: `telas_2_inteligencia_fornecedores.md`, seção Fornecedores e compra.
```
E402 | F24 | front | Criar o executor de listas de verificação, usado na diligência, na proforma e no BL |
E403 | F24 | tela | Criar o diretório de fornecedores | tela:/fornecedores
E404 | F24 | tela | Criar o perfil do fornecedor: estrutura, dados e contatos | tela:/fornecedores/:id
E405 | F24 | front | Completar o perfil: fábrica ou trading, com as evidências |
E406 | F24 | front | Completar o perfil: plataformas, certificações e diligência |
E407 | F24 | front | Completar o perfil: clientes, ofertas, cotações, pedidos e processos |
E408 | F24 | front | Completar o perfil: qualidade, conversas, avaliações e arquivos |
E409 | F24 | front | Completar o perfil: dados bancários com acesso restrito |
E410 | F24 | tela | Criar a comparação de fornecedores | tela:/fornecedores/comparar
E411 | F24 | tela | Criar as listas de busca e a importação de lista por arquivo | tela:/fornecedores/listas, tela:/fornecedores/listas/:id
E412 | F24 | tela | Criar a lista de pedidos de cotação | tela:/cotacoes
E413 | F24 | tela | Criar o assistente de nova cotação | tela:/cotacoes/nova
E414 | F24 | tela | Criar o detalhe da cotação: convites e respostas | tela:/cotacoes/:id
E415 | F24 | front | Completar o detalhe da cotação: comparador e decisão |
E416 | F24 | tela | Criar a lista e o detalhe de amostras | tela:/amostras, tela:/amostras/:id
E417 | F24 | tela | Criar a lista e a agenda de inspeções | tela:/inspecoes
E418 | F24 | tela | Criar o detalhe da inspeção, com amostragem e decisão | tela:/inspecoes/:id
E419 | F24 | tela | Criar a tela de mensagens para fornecedor | tela:/mensagens
E420 | F24 | tela | Criar a tela de contratos | tela:/contratos
E421 | F24 | front | Criar o registro de conversas e o lembrete de próxima ação com o fornecedor |
```

## F25 — Front: financeiro, simuladores e ferramentas (E422–E441)
Contrato: `telas_3_financeiro_simuladores_cadastros.md`, seções Financeiro e Simuladores.
```
E422 | F25 | tela | Criar a agenda de pagamentos ao exterior | tela:/financeiro/pagamentos
E423 | F25 | front | Criar o diálogo de liberação de pagamento, com as travas |
E424 | F25 | tela | Criar a tela de câmbio: contratos e vínculos | tela:/financeiro/cambio
E425 | F25 | front | Completar a tela de câmbio: taxas, cotações e exposição |
E426 | F25 | tela | Criar numerários e prestação de contas | tela:/financeiro/numerarios
E427 | F25 | tela | Criar a aprovação de despesas de parceiros | tela:/financeiro/despesas
E428 | F25 | tela | Criar os custos por processo | tela:/financeiro/custos
E429 | F25 | tela | Criar o fluxo de caixa das importações | tela:/financeiro/fluxo-de-caixa
E430 | F25 | tela | Criar o painel do limite do Radar | tela:/financeiro/radar
E431 | F25 | tela | Criar a lista de simulações e o início da nova simulação: itens e condições | tela:/simulador, tela:/simulador/nova
E432 | F25 | front | Completar a nova simulação: rota, modalidade, estados, benefício e despesas |
E433 | F25 | tela | Criar o resultado da simulação: resumo, cascata e tributos | tela:/simulador/:id
E434 | F25 | front | Completar o resultado: por item, memória de cálculo, desembolso e avisos |
E435 | F25 | tela | Criar o comparador de cenários: gerador | tela:/simulador/comparar/:id
E436 | F25 | front | Completar o comparador: lado a lado, recomendação e decisão |
E437 | F25 | tela | Criar a calculadora de contêiner | tela:/ferramentas/cubagem
E438 | F25 | tela | Criar o planejador de prazos | tela:/ferramentas/prazos
E439 | F25 | tela | Criar o verificador de NCM | tela:/ferramentas/ncm
E440 | F25 | tela | Criar a tabela de amostragem e o comparador de incoterms | tela:/ferramentas/aql, tela:/ferramentas/incoterms
E441 | F25 | tela | Criar o plano de importação | tela:/planejamento
```

## F26 — Front: conhecimento, cadastros, relatórios, configurações e telas públicas (E442–E463)
Contrato: `telas_3_financeiro_simuladores_cadastros.md` e as telas públicas de `telas_1_acesso_inicio_processos.md`.
```
E442 | F26 | tela | Criar o manual e o leitor de artigo | tela:/conhecimento, tela:/conhecimento/:slug
E443 | F26 | tela | Criar o glossário e a biblioteca de riscos | tela:/conhecimento/glossario, tela:/conhecimento/riscos
E444 | F26 | tela | Criar o assistente | tela:/conhecimento/assistente
E445 | F26 | tela | Criar as decisões registradas e as lições aprendidas | tela:/conhecimento/decisoes, tela:/conhecimento/licoes
E446 | F26 | tela | Criar a lista de produtos e a importação do catálogo | tela:/cadastros/produtos
E447 | F26 | tela | Criar a ficha do produto | tela:/cadastros/produtos/:id
E448 | F26 | tela | Criar o cadastro de NCM | tela:/cadastros/ncm
E449 | F26 | tela | Criar o cadastro de parceiros | tela:/cadastros/parceiros
E450 | F26 | tela | Criar empresas, habilitações e contratos com tradings | tela:/cadastros/empresas, tela:/cadastros/tradings
E451 | F26 | tela | Criar portos, terminais e rotas | tela:/cadastros/locais
E452 | F26 | tela | Criar as tabelas de apoio | tela:/cadastros/tabelas
E453 | F26 | tela | Criar os parâmetros fiscais | tela:/cadastros/fiscal
E454 | F26 | tela | Criar o catálogo de relatórios e a estrutura de relatório | tela:/relatorios, tela:/relatorios/:codigo
E455 | F26 | front | Criar os relatórios de prazo, fornecedor e operação |
E456 | F26 | front | Criar os relatórios de custo, câmbio, economia e consumo de fontes |
E457 | F26 | tela | Criar a configuração do Kanban | tela:/config/kanban
E458 | F26 | tela | Criar a configuração de alertas | tela:/config/alertas
E459 | F26 | tela | Criar as configurações de documentos, custos e listas de verificação | tela:/config/documentos, tela:/config/custos, tela:/config/verificacoes
E460 | F26 | tela | Criar usuários e parâmetros do sistema | tela:/config/usuarios, tela:/config/sistema
E461 | F26 | tela | Criar integrações e auditoria | tela:/config/integracoes, tela:/config/auditoria
E462 | F26 | tela | Criar a tela pública de resposta de cotação | tela:/publico/cotacao/:token
E463 | F26 | tela | Criar as telas públicas de pedido, processo e despesa | tela:/publico/pedido/:token, tela:/publico/processo/:token, tela:/publico/despesa/:token
```

## F27 — Testes e qualidade (E464–E477)
Saída da fase: a integração contínua barra qualquer PR que quebre o contrato, o motor de custo ou uma jornada principal.
```
E464 | F27 | teste | Testar os utilitários e as validações: CNPJ, contêiner, NCM, moeda e datas |
E465 | F27 | teste | Ligar os casos de referência do motor de custo na integração contínua |
E466 | F27 | teste | Testar as funções de borda com fontes simuladas |
E467 | F27 | teste | Testar os conectores contra respostas gravadas (teste de contrato) |
E468 | F27 | teste | Testar os componentes principais: Kanban, tabela e formulários |
E469 | F27 | teste | Teste de ponta a ponta: entrar e mover cartão no Kanban |
E470 | F27 | teste | Teste de ponta a ponta: um processo do planejamento ao encerramento |
E471 | F27 | teste | Teste de ponta a ponta: cotação por link público e comparador |
E472 | F27 | teste | Teste de ponta a ponta: importar arquivo de embarques e resolver nomes |
E473 | F27 | teste | Teste de ponta a ponta: pagamento travado por troca de conta bancária |
E474 | F27 | teste | Medir acessibilidade e desempenho e corrigir o que passar do limite |
E475 | F27 | infra | Completar a integração contínua: lint, tipos, testes, build, banco limpo, auditoria de RLS e kit |
E476 | F27 | teste | Ligar o verificar-contrato na integração contínua: toda tabela, tela e função do contrato existe no código |
E477 | F27 | teste | Revisar a segurança: políticas, funções, links públicos, webhooks e segredos no pacote do front |
```

## F28 — Documentação (E478–E487)
```
E478 | F28 | doc | Escrever o README do sistema e o guia de instalação local |
E479 | F28 | doc | Escrever AGENTS.md, CLAUDE.md e a pasta docs/agentes no molde do Supply |
E480 | F28 | doc | Escrever docs/arquitetura: visão, diagramas e registro de decisões |
E481 | F28 | doc | Gerar docs/banco: dicionário de dados, diagrama e matriz de permissões |
E482 | F28 | doc | Escrever docs/funcoes: referência das funções de borda e das funções do banco |
E483 | F28 | doc | Escrever docs/integracoes: fontes, webhooks, eventos e variáveis de ambiente |
E484 | F28 | doc | Escrever docs/operacao: rotinas, alertas, reprocessamento e restauração |
E485 | F28 | doc | Escrever o manual do usuário por papel |
E486 | F28 | doc | Escrever o guia da primeira importação |
E487 | F28 | doc | Registrar o Comex no manual do ecossistema (PR no Promo_Ecossistema) |
```

## F29 — Segurança, publicação e operação (E488–E497)
Tudo o que toca produção exige aprovação do dono na PR.
```
E488 | F29 | infra | Definir e gravar as variáveis de ambiente e os segredos de cada ambiente |
E489 | F29 | infra | Criar os ambientes de desenvolvimento, homologação e produção |
E490 | F29 | infra | Publicar o front na Vercel no molde do Supply |
E491 | F29 | infra | Criar o fluxo de publicação das funções de borda e de aplicação das migrações |
E492 | F29 | infra | Configurar cópia de segurança e provar uma restauração |
E493 | F29 | infra | Ligar o monitoramento: erros do front, logs das funções, batimentos e alertas ao time |
E494 | F29 | infra | Proteger as rotas públicas e os webhooks: limite de taxa, assinatura e tamanho de corpo |
E495 | F29 | infra | Revisar privacidade e retenção: dados bancários, anexos, logs e exportações |
E496 | F29 | teste | Fazer o teste de carga leve e ajustar índices |
E497 | F29 | preparo | Cumprir a lista de entrada em produção |
```

## F30 — Carga real e primeira importação assistida (E498–E507)
Objetivo: o sistema sai do desenvolvimento com os dados já levantados no estudo e com um processo piloto conferido pelo dono.
```
E498 | F30 | dados | Carregar a empresa, as habilitações e os parceiros reais |
E499 | F30 | dados | Carregar os seis importadores nacionais, seus CNPJs e os exportadores já apurados no estudo |
E500 | F30 | dados | Carregar a lista de 100 fábricas auditadas de mochila do repositório |
E501 | F30 | dados | Carregar os produtos piloto com o preço pago hoje ao fornecedor nacional |
E502 | F30 | dados | Ligar as fontes abertas e conferir as primeiras execuções |
E503 | F30 | dados | Ligar a fonte paga escolhida e importar os embarques da XBZ |
E504 | F30 | dados | Rodar a simulação real de mochila escolar em três cenários de porto, estado e modalidade |
E505 | F30 | preparo | Conduzir um processo piloto de ponta a ponta e revisar com o dono |
E506 | F30 | preparo | Treinar o time e ajustar etapas, listas de verificação e regras de alerta |
E507 | F30 | preparo | Fazer o aceite do sistema e registrar o plano de evolução |
```
