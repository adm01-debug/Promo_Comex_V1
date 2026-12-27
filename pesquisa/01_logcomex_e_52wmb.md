# Pesquisa 01 — Logcomex e 52wmb: inventário funcional

Pesquisa feita em 27/12/2026 em fontes públicas (site, central de ajuda, documentação de API). O que não foi confirmado está marcado como NÃO VERIFICADO.

**Achado principal.** As colunas do Kanban e os campos do cartão da Logcomex não estão em nenhuma fonte pública. Em compensação, a especificação OpenAPI do LogManager é aberta e traz o que interessa para o banco: 66 status de embarque, os eventos de rastreio, o esquema completo de embarque e contêiner e o corpo do webhook. A 52wmb não documenta API; a exportação de registros de embarque parece restrita ao plano mais caro.

**Limites.** Só foram lidas páginas públicas, sem login. As páginas da central de ajuda vieram de cópias armazenadas entre outubro e dezembro de 2026. As telas da Logcomex.ai carregam por JavaScript e não foram lidas. A referência técnica das APIs, campo a campo, está em `01b_logcomex_api_referencia.md`.

---

## Produtos e módulos

### O que o site vende hoje

O site mostra três frentes: **Logcomex.ai** (IA agêntica), **Conta Global** (conta internacional e câmbio) e **LogDespachante**. Há login separado para a "Plataforma" (`plataforma.logcomex.io`) e para o UX Comex ([site](https://www.logcomex.com/)).

A Logcomex.ai foi anunciada em 13/04/2026 com o mote "Comex by Command": o usuário dá uma instrução, a IA executa o processo e uma pessoa aprova as ações críticas ([Mundo Logística](https://mundologistica.com.br/noticias/logcomex-inteligencia-artificial-operacoes-comercio-exterior)). Ela começa com 5.000 créditos grátis ([logcomex.ai](https://logcomex.ai/)). Um comparativo de terceiros cita os planos Start, Pro, Advanced e Ultimate, cobrados por usuários, agentes e créditos, sem preço público ([won.dev](https://won.dev/pt-BR/blog/customs-data-api-comparison)).

Agentes mostrados na home ([site](https://www.logcomex.com/)):

| Agente | Para quem | O que faz |
|---|---|---|
| Prospecção | Tradings, exportadores, agentes de carga | Aponta quem compra o que a empresa vende e ainda não é cliente |
| Compras internacionais | Importadores, tradings | Compara países e fornecedores por preço médio, volume e regularidade de embarque |
| Inteligência competitiva | Todos | Mostra quem ganhou mercado e de quem os concorrentes compram |

A home mostra ainda uma conferência de DUIMP com contagem de itens cruzados ("31 / 31", "100% conforme"), avisos do Autopilot ("Navio atracou em Santos", "Mercante atualizado", "3 de 7 dias livres restantes") e logotipos de n8n, Zapier, Claude, ChatGPT, TOTVS, SAP, HubSpot, Apollo.io, WhatsApp e Teams ([site](https://www.logcomex.com/)).

### Módulos com nome próprio

Na central de ajuda e nas APIs os módulos seguem com estes nomes ([categorias](https://suporte.logcomex.com/knowledge/logtools)):

| Módulo | O que faz | Fonte |
|---|---|---|
| LogManager | Rastreio marítimo, aéreo e rodoviário com fase aduaneira, PO, LI, Auto Pilot, notificações, aplicativo móvel | [spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json), [App Store](https://apps.apple.com/us/app/logmanager/id6499059261) |
| LogOS | Processos em workflow do pedido ao desembaraço, Torre de Controle, gestão de PO, "Interface Kanban", registro de DUIMP, gestão de custos, leitura de documentos por IA, e-mail integrado | [página](https://conteudo.logcomex.com/log-os) |
| LogDespachante | Torre de Controle, follow-up, conferência com IA, DUIMP, LPCO, Autopilot, devolução de contêiner, aviso por WhatsApp | [página](https://logcomex.com/produtos/logdespachante) |
| Shipment Intel | Embarques por empresa: Brasil, EUA, Peru, Equador, Panamá, Colômbia e México; marítimo, aéreo e cabotagem | [doc](https://bi-api.logcomex.io/public/api/documentation) |
| NCM Intel e NCM Intel PRO | Importações por NCM, com provável importador e exportador; assistente LIA | [doc](https://api-prd-ncm-intel.logcomex.io/public/api/documentation), [ajuda](https://suporte.logcomex.com/knowledge/ncm-intel) |
| Export Intel | Exportações brasileiras por NCM e por embarque | [doc](https://api-prd-export-intel.logcomex.io/api/documentation) |
| Trading Intel 2.0 | Módulos "Sourcing" (compras) e "Inteligência Comercial" (vendas); exige certificado A1 | [ajuda](https://suporte.logcomex.com/knowledge/primeiros-passos-no-trading-intel-certificado-digital-e-permiss%C3%B5es) |
| Catálogo de Produtos | Monta o catálogo exigido pela DUIMP; a IA preenche mais de 80% dos atributos | [página](https://en.logcomex.com/solucoes) |
| LogTools | Central de APIs; hoje só a consulta de DUIMP | [ajuda](https://suporte.logcomex.com/knowledge/como-o-logtools-funciona) |
| Import México, Export México, México Import Logistic, México Export Logistic | Dados do México | [categorias](https://suporte.logcomex.com/knowledge/logtools) |

O LogOS anuncia três agentes: um que acompanha a DUIMP e aponta pendências antes do registro, um de revisão fiscal e um de inteligência de mercado ([página](https://conteudo.logcomex.com/log-os)).

Os títulos dos 36 artigos do Catálogo de Produtos indicam: status por produto, percentual de atributos preenchidos, operadores estrangeiros, publicação e sincronização com o Portal Único, carga por planilha, histórico de alterações e aviso quando a Receita muda atributos ([ajuda](https://suporte.logcomex.com/knowledge/cat%C3%A1logo-de-produtos)).

Atenção: `ajuda.logmanager.com.br` é de outro produto homônimo (TMS de última milha), não da Logcomex ([página](https://ajuda.logmanager.com.br/docs/como-utilizar-a-tela-de-status-canal/)).

---

## Operação: telas, Kanban e rastreio

### Telas e menus conhecidos do LogManager

| Tela ou menu | O que tem | Fonte |
|---|---|---|
| Workspace (tela inicial) | Blocos "Embarques em andamento", "Pedidos de Compra (OC/PO)" e gestão de LI | [ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-um-embarque) |
| "Meus embarques" | Lista com filtros, visões salvas, colunas personalizadas, lápis de edição, seta que abre o detalhe em nova aba, menu de três pontos com download | [ajuda](https://suporte.logcomex.com/knowledge/como-edito-um-embarque-j%C3%A1-cadastrado) |
| "Adicionar embarque" | Modal de cadastro | [ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-um-embarque) |
| Detalhe do embarque | Botão "Editar embarque"; LIs vinculadas | [ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-uma-li) |
| "Embarques arquivados" | No bloco do Workspace e no menu lateral | [ajuda](https://suporte.logcomex.com/knowledge/onde-encontro-meus-embarques-arquivados) |
| "Meus pedidos" | Lista de POs, botão "Cadastrar PO", coluna "Embarque vinculado" | [ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-uma-po/oc-na-plataforma) |
| "Minhas licenças" | Lista de LIs, botão "Cadastrar LI", status e PDF | [ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-uma-li) |
| "Auto Pilot" (menu lateral) | Ativação por consignatário e lista de manifestos encontrados | [ajuda](https://suporte.logcomex.com/knowledge/o-que-%C3%A9-o-auto-pilot-e-como-ele-funciona) |
| "Notificações" (sino) | Regras de aviso | [ajuda](https://suporte.logcomex.com/knowledge/como-configurar-notifica%C3%A7%C3%B5es-de-embarque-individuais-ou-agrupadas) |
| Painel "Informações de Consumo" | Franquia usada | [ajuda](https://suporte.logcomex.com/knowledge/como-acompanho-meu-consumo-de-franquia-embarques-no-produto-logmanager) |
| Central do Cliente | "Usuários e permissões", "Documentações e API", "Relatórios" | [ajuda](https://suporte.logcomex.com/knowledge/como-configurar-permiss%C3%B5es-para-usu%C3%A1rios-na-plataforma) |
| Chat | Assistente "SIA", com passagem para atendente | [ajuda](https://suporte.logcomex.com/knowledge/por-que-meu-embarque-n%C3%A3o-est%C3%A1-atualizando) |

### Cadastro de embarque

- Caminho: Workspace → "Embarques em andamento" → "Meus embarques" → "Adicionar embarque". Escolhe-se importação, exportação ou nacional ([ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-um-embarque)).
- Quatro vias: digitação em tela, PDF do BL (só MBL), planilha XLS (até 1.000 linhas por arquivo) e API ([ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-um-embarque)).
- Chaves aceitas: Booking, BL/HBL, MBL e contêiner no marítimo; AWB no aéreo; origem e destino no rodoviário. Armador é obrigatório para BL, MBL e Booking; CNPJ do consignatário é sugerido para contêiner e HBL em importação ([ajuda](https://suporte.logcomex.com/knowledge/quais-informa%C3%A7%C3%B5es-s%C3%A3o-obrigat%C3%B3rias-para-cadastrar-um-embarque)).
- Cadastro por Booking não aceita BL junto; por contêiner ou MBL, o campo "BL / HBL" fica disponível ([ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-um-embarque)).
- Existe pré-embarque, só com referência e modalidade, ao qual se vinculam PO e LI ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json), [ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-a-vincula%C3%A7%C3%A3o-de-po/oc-nos-meus-embarques)).
- Só carga conteinerizada é rastreada; granel não ([ajuda](https://suporte.logcomex.com/knowledge/%C3%A9-poss%C3%ADvel-ter-o-rastreamento-de-cargas-a-granel-no-logmanager)).
- Edição: em embarque já validado só mudam "Referência interna", "Analista", "Free time", PO e LI; em embarque ainda sem status mudam também o documento e o armador. Campo travado aparece em cinza ([ajuda](https://suporte.logcomex.com/knowledge/como-edito-um-embarque-j%C3%A1-cadastrado)).

### Atualização

- As fontes respondem entre 15 minutos e 24 horas, conforme o armador e o tipo de evento; não há SLA por armador ([ajuda](https://suporte.logcomex.com/knowledge/como-ocorre-a-atualiza%C3%A7%C3%A3o-dos-embarques-no-logmanager)).
- Embarque novo fica em "Verificando embarque" por até 10 dias; sem retorno do armador, vira "Embarque não encontrado" e a busca para. Trocar o armador e voltar reinicia a contagem ([ajuda](https://suporte.logcomex.com/knowledge/por-que-meu-embarque-n%C3%A3o-est%C3%A1-atualizando)).
- Depois da descarga, a busca continua por 90 dias atrás da devolução do contêiner vazio; depois disso, só com reprocessamento pedido ao suporte ([ajuda](https://suporte.logcomex.com/knowledge/o-embarque-pode-ser-atualizado-at%C3%A9-quanto-tempo-depois-da-descarga)).
- O nome do navio só aparece quando o evento atual o traz; em "Reserva Confirmada" costuma faltar ([ajuda](https://suporte.logcomex.com/knowledge/por-que-o-embarque-cadastrado-no-logmanager-n%C3%A3o-trouxe-o-nome-do-navio)).
- Arquivar pausa a atualização e tira o embarque da lista; não existe exclusão definitiva ([ajuda](https://suporte.logcomex.com/knowledge/como-remover-excluir-ou-arquivar-um-embarque)).

### Integrações

- Dados aduaneiros exigem certificado e-CPF A1 (.pfx) de um representante do consignatário, com acesso a Portal Único, Siscomex Web Importação, Mercante, Siscomex Carga e Trânsito Aduaneiro ([ajuda](https://suporte.logcomex.com/knowledge/por-qual-motivo-%C3%A9-necess%C3%A1rio-o-uso-de-um-certificado-digital)). O LogDespachante pede e-CNPJ A1 ([página](https://logcomex.com/produtos/logdespachante)).
- Constam 177 armadores ([lista](https://suporte.logcomex.com/knowledge/com-quais-armadores-o-logmanager-possui-integra%C3%A7%C3%A3o)) e 75 companhias aéreas ([lista](https://suporte.logcomex.com/knowledge/com-quais-companhias-a%C3%A9reas-o-logmanager-possui-integra%C3%A7%C3%A3o)).
- O Auto Pilot varre o Siscomex Carga por CNPJ do consignatário e lista manifestos ainda sem embarque; o usuário escolhe quais entram. Requer certificado válido e habilitação como importador, exportador, despachante ou NVOCC ([ajuda](https://suporte.logcomex.com/knowledge/o-que-%C3%A9-o-auto-pilot-e-como-ele-funciona)).
- A Logcomex.ai cita armadores, AIS, terminais, Portal Único e CCT como fontes ([blog](https://blog.logcomex.com/artigo/como-acompanhar-carga-internacional-com-inteligencia-artificial)). A API devolve o terminal de descarga do embarque ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)). Quais terminais são integrados: NÃO VERIFICADO.
- ERPs: a página do LogOS fala em "ERPs e sistemas legados", sem nomes ([LogOS](https://conteudo.logcomex.com/log-os)); a home mostra logotipos de TOTVS e SAP ([site](https://www.logcomex.com/)); a API de PO tem um campo para tipo de processo do SAP ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)). Conectores prontos: NÃO VERIFICADO.

### Status de embarque

A especificação da API lista 66 status. O agrupamento abaixo é meu, pelos nomes; os ids estão em `01b_logcomex_api_referencia.md` ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).

| Grupo | Status |
|---|---|
| Controle do cadastro | Pré-embarque; Verificando Embarque; Embarque não encontrado; Não Autorizado; Expirado; Processando documento; Falha no processamento do documento; Logística Internacional |
| Marítimo, na origem | Container Vazio Retirado; Container Coletado na Origem; Chegada Porto de Carregamento; Aguardando Carregamento do Navio; Carregado a bordo; Saída do Navio |
| Marítimo, transbordo | Chegada Porto Transbordo; Descarregado no Porto de Transbordo; Transbordo Navio; Atraso no Transbordo; Carregado no Porto de Transbordo; Saída Porto Transbordo |
| Marítimo, no destino | Chegada do Navio; Chegada; Descarregado no Porto de Destino; Transito Terrestre; Container Desovado; Devolução Parcial; Container Vazio Devolvido |
| Aéreo | Reserva confirmada; Reserva Alterada; Entregue para Cia Aérea; Voo Confirmado; Saída Aeroporto Origem; Chegada Conexão; Voo Confirmado na Conexão; Saída Conexão; Chegada Aeroporto Destino; Entregue pela Cia Aérea |
| Rodoviário | Aguardando Coleta; Trânsito rodoviário iniciado; Trânsito rodoviário finalizado |
| Aduana, DI e DTA | Manifestada; Registro Presença de Carga; Registro DTA; DTA Concluída; Registro DI; Aguardando desembaraço; DI Desembaraçada; Liberado pra carregamento; Entregue para Transporte |
| Aduana, DUIMP | Registrada; Carga vinculada; Documentos recepcionados; Distribuída para conferência; Com exigência; Liberação da conferência; Desembaraço autorizado; Desembaraçada; Desembaraçada, carga entregue; Carga entregue antecipada; Despacho interrompido; Retificação deferida; Retificada; Cancelada |
| Aduana, exportação | Verificando DUE; DUE desembaraçada; DUE averbada |

### Eventos e dados do rastreio

- Cada evento da linha do tempo traz nome, data, local, navio, viagem, se já ocorreu, se é aduaneiro ou logístico e um marcador: ocorrido (`checked`), atual (`current`), pendente (`pending`) ou previsto (`estimated`) ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- Eventos de DI vistos nos exemplos: registro; aguardando parametrização; aguardando entrega de documentos pelo importador; aguardando análise fiscal; com exigência fiscal; desembaraçada com entrega autorizada; liberado para carregamento ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- Por contêiner há eventos próprios (vazio retirado, chegada ao porto de carregamento, carregado a bordo, descarga em transbordo), com tradução em português, inglês e espanhol ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- O embarque guarda primeira ETA, ETA atual, ETA preditiva e ATA; primeira ETD, ETD atual e ATD; atracação prevista e efetiva; canal ("Verde" no exemplo); DI ou DUIMP; CE Mercante com bloqueio e pendência de AFRMM; embarcador (shipper), notify, agente de carga e agência marítima; posição do navio e rota ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- Documentos vêm anexados ao embarque; os exemplos mostram "PDF da DI", "XML da DI" e "PDF da CI" ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- A ETA preditiva usa histórico, satélite e AIS; a página antiga cita ainda programação de navios ("Ship Schedule") e "Insight Demurrage" ([LogManager](https://en.logcomex.com/solucoes/logmanager-old-4)).
- No aéreo, o acompanhamento pelo AWB vai da reserva à chegada, com conexões, cancelamentos e mudanças de data ([Tecnologística](https://www.tecnologistica.com.br/noticias/lancamento-de-produtos/17341/logmanager-passa-a-oferecer-tracking-aereo-internacional-em-tempo-real/)).
- Mapa: a API devolve endereço de mapa e um indicador de mapa disponível para embarque marítimo, além da rota do navio ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)). A tela de mapa em si: NÃO VERIFICADO.

### Alertas

- Regra de aviso: em Notificações → "Criar notificação" define-se o tipo de operação (Importação, Exportação, Nacional ou Não Informar), o disparo ("Quando o evento acontecer" ou "Agrupada", com horário de início e cadência), o evento (exemplos: "Alteração de Status", "Mudança de ETA"), filtros por consignatário, importador, exportador ou status, e os e-mails de destino. O resumo agrupado chega com [AGRUPADA] no assunto ([ajuda](https://suporte.logcomex.com/knowledge/como-configurar-notifica%C3%A7%C3%B5es-de-embarque-individuais-ou-agrupadas)).
- A página do produto promete mais de 25 alertas preventivos e uma central de notificações ligada ao lead time, sem listá-los ([LogManager](https://en.logcomex.com/solucoes/logmanager)).
- Limiares publicados na página antiga de rastreio: DI desembaraçada há 6 dias sem entrega; carga presente há 6 dias sem DI; DI registrada há 11 dias sem desembaraço; risco de perdimento em 60 ou 75 dias ([LogTracking](https://en.logcomex.com/solucoes/logtracking)).
- LogDespachante: licenças (LPCO, LI, LSI) com aviso em D-30, D-15 e D-7; aviso de atraso e de desvio de rota; aviso de manifestação por WhatsApp ([página](https://logcomex.com/produtos/logdespachante)).
- Logcomex.ai: gatilhos citados são ETA fora da tolerância, risco de demurrage (free time combinado com ETA preditiva) e escala extra ([blog](https://blog.logcomex.com/artigo/como-acompanhar-carga-internacional-com-inteligencia-artificial)).
- WhatsApp no LogManager: citado na imprensa em 2022 ([Mundo Logística](https://mundologistica.com.br/noticias/empresa-lanca-ferramenta-para-facilitar-gestao-de-embarques-ao-mercado-maritimo)); a central de ajuda só descreve e-mail.

### Free time e demurrage

- Filtro por situação do free time (vencido ou demurrage em curso), combinável com modal, armador, porto de destino e data de chegada, e salvável como "visualização personalizada" ([ajuda](https://suporte.logcomex.com/knowledge/como-consulto-os-embarques-com-free-time-vencido)).
- Por contêiner a API devolve data de descarga, data de devolução, dias no porto, dias livres, diária informada, valor calculado, dias excedidos e uma situação de demurrage ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- Dias livres e diária são informados pelo usuário no cadastro do embarque ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- Glossário da casa: demurrage é a sobrestadia do contêiner vazio no destino; detention, a do contêiner cheio na origem ([ajuda](https://suporte.logcomex.com/knowledge/gloss%C3%A1rio)).

### Lista de embarques

- Colunas personalizadas de Texto, Número ou Data, privadas (só o criador e administradores) ou públicas; aparecem na lista, no cadastro e na planilha ([ajuda](https://suporte.logcomex.com/knowledge/como-criar-configurar-e-editar-colunas-personalizadas-no-logmanager)).
- Download de todos os embarques ou só dos filtrados na tela ([ajuda](https://suporte.logcomex.com/knowledge/%C3%A9-poss%C3%ADvel-realizar-o-download-dos-produtos-em-tela-0)).
- Compartilhamento por embarque com colega, cliente ou parceiro externo cadastrado, com permissão de ver ou editar, filtrável por tipo de operação, empresa e modal ([ajuda](https://suporte.logcomex.com/knowledge/%C3%A9-poss%C3%ADvel-compartilhar-meus-embarques-com-outros-usu%C3%A1rios)).
- Franquia anual de embarques, exibida como "1102 de 5000 embarques" no exemplo ([ajuda](https://suporte.logcomex.com/knowledge/como-acompanho-meu-consumo-de-franquia-embarques-no-produto-logmanager)).
- Perfis: "Administrador", "Usuário" e "Permissões Customizadas" ([ajuda](https://suporte.logcomex.com/knowledge/como-configurar-permiss%C3%B5es-para-usu%C3%A1rios-na-plataforma)).

### PO e LI

- PO: "Pedidos de Compra (OC/PO)" → "Meus pedidos" → "Cadastrar PO". Campos citados: número, importador, data de emissão e incoterm ([ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-uma-po/oc-na-plataforma)). Pela API, a PO tem fornecedor, moeda, condição de pagamento e itens com part number, NCM, quantidade, quantidade disponível, valores, entrega prevista e centro de custo ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- Vínculo: pelo lápis do embarque, na seção "Ordens de Compra (PO)", ou pela coluna "Embarque vinculado" da lista de POs, criando um embarque novo ou usando um existente. Um embarque aceita várias POs ([ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-a-vincula%C3%A7%C3%A3o-de-po/oc-nos-meus-embarques)). O vínculo é por item e quantidade ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- Situações da PO: criada, pronta para transporte, em trânsito, entregue, entregue ao destino final ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).
- LI: "Minhas licenças" → "Cadastrar LI", com número da LI e CNPJ do consignatário; a plataforma acompanha o status e baixa o PDF ([ajuda](https://suporte.logcomex.com/knowledge/como-fa%C3%A7o-o-cadastro-de-uma-li)). São 11 situações e uma lista de anuências por órgão ([spec](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)).

### LogOS (gestão de processos)

- A aba "Início" lista os workflows. O "+" de um workflow cria processo de três formas: planilha em massa, leitura de documentos por IA ou preenchimento manual ([ajuda](https://suporte.logcomex.com/knowledge/quais-s%C3%A3o-as-formas-de-criar-novos-processos-no-logos)).
- No manual, "Referência" e "Cliente" são obrigatórios; preenchendo "Tracking Via" e "Tracking ID", o sistema cria o embarque no LogManager ([ajuda](https://suporte.logcomex.com/knowledge/quais-s%C3%A3o-as-formas-de-criar-novos-processos-no-logos)).
- Por IA: enviam-se BL, AWB, invoice e packing list ([ajuda](https://suporte.logcomex.com/knowledge/quais-s%C3%A3o-as-formas-de-criar-novos-processos-no-logos)); todos os documentos do mesmo processo vão juntos, senão cada um vira um processo ([ajuda](https://suporte.logcomex.com/knowledge/como-criar-um-processo-usando-a-leitura-de-documentos-com-ia)). A aba "Documentos" do fluxo mostra o que a IA extraiu de cada arquivo, para correção ([ajuda](https://suporte.logcomex.com/knowledge/como-validar-as-informa%C3%A7%C3%B5es-do-processo-criado-via-ia)).
- Por e-mail: cada usuário tem um endereço @logcomex.net; ao receber anexos, a IA pergunta se deve "Criar um novo processo" ou "Atualizar um processo existente" ([ajuda](https://suporte.logcomex.com/knowledge/como-transformar-e-mails-e-anexos-em-processos-com-ia-integra%C3%A7%C3%A3o-e-mail)).
- Por planilha: o "Modelo de Planilha" guarda nome do modelo, nome da aba, linha do cabeçalho, linha inicial dos dados, arquivo (.xlsx ou .csv) e workflow de destino ([ajuda](https://suporte.logcomex.com/knowledge/como-configurar-um-modelo-de-planilha-para-importar-processos-no-logos)).
- Há um "Quadro" com cartões; "Processos Vinculados" (por exemplo, uma LI que gera processos filhos) aparecem no cartão e no "link público" ([ajuda](https://suporte.logcomex.com/knowledge/como-utilizar-a-funcionalidade-de-processos-vinculados)).
- Torre de Controle: painel único de pedidos, embarques e alertas; "Configurar Painel" agrupa por pedido, embarque ou cliente; cada visão exporta para Excel com escolha de colunas ([ajuda](https://suporte.logcomex.com/knowledge/o-que-%C3%A9-e-como-utilizar-a-torre-de-controle-para-gest%C3%A3o-log%C3%ADstica-no-logos)).
- Custos: "Centro de Custos" em Cadastros; cada serviço e cada despesa do processo é alocada a um centro ([ajuda](https://suporte.logcomex.com/knowledge/para-que-serve-e-como-acessar-o-centro-de-custos-no-logos)). A página de vendas fala em registrar entradas e saídas por embarque ([LogOS](https://conteudo.logcomex.com/log-os)).
- Permissões: em Configurações → "Usuários e Perfis" → "Perfis de Acesso", por módulo (Ver, Criar/Editar, Excluir, Exportar) e por campo ("Visível e Editável", "Apenas Leitura", "Oculto"). O exemplo dado é um perfil de fornecedor que edita a data de embarque e não vê o valor total ([ajuda](https://suporte.logcomex.com/knowledge/como-configurar-perfis-de-acesso-e-permiss%C3%B5es-por-campo-no-logos)).
- Consumo em LogTokens, com saldo no menu lateral e "Histórico de Transações" ([ajuda](https://suporte.logcomex.com/knowledge/como-acompanho-o-relat%C3%B3rio-de-consumo-de-logtokens-no-logos)):

| Ação | LogTokens |
|---|---|
| Cadastros de empresa ou pessoa; criar workflows; tracking aduaneiro | 0 |
| Criar processo; pesquisa Bigdata | 1 |
| Pacote de documentos analisados por IA | 6 |
| Tracking de logística internacional | 20 |
| Company Insights | 50 |

### LogDespachante

A página mostra ([página](https://logcomex.com/produtos/logdespachante)):

- Torre de Controle com contadores "Em trânsito", "No porto", "Em desembaraço" e "Alertas", e lista de embarques com selo "No prazo" ou "Chegando".
- Linha do tempo com os marcos carregado a bordo, transbordo, manifestada e chegada prevista.
- Conferência com IA entre invoice, BL, packing list e NCM, com "Itens cruzados" e "Análise de divergências".
- Rascunho de DUIMP com "Preenchimento", lista de itens com NCM, edição em lote e botão "Transmitir DUIMP".
- Painel de licenças por importador, com início e fim de vigência.
- Autopilot que sincroniza embarques, CE Mercante, catálogo e LPCO por consignatário.
- Acompanhamento até a devolução do contêiner vazio.

### Logcomex.ai (operação)

O blog descreve: rastreio de contêiner, BL ou booking por comando em linguagem natural; workflow ligado ao rastreio, com etapas, responsáveis e prazos; caixa de entrada única, vinculada ao processo, com classificação automática; leitura e validação cruzada de invoice, packing list e BL; painéis automáticos por NCM, fornecedor, porto e canal ([blog](https://blog.logcomex.com/artigo/processo-de-importacao-em-planilha-ainda-veja-o-que-voce-esta-perdendo-em-prazo-visibilidade-e-controle), [blog](https://blog.logcomex.com/artigo/como-acompanhar-carga-internacional-com-inteligencia-artificial)). Outro artigo fala em "workflow kanban" e "cards por embarque" ([blog](https://blog.logcomex.com/artigo/software-de-rastreamento-multimodal-de-embarque-no-brasil)).

### Kanban

Colunas e campos do cartão: NÃO VERIFICADO. O que existe em fonte:

- "Interface Kanban" para POs e SKUs, com prazos, cronogramas e custos, em workflows customizáveis ([LogOS](https://conteudo.logcomex.com/log-os)).
- "Quadro" com cartões no LogOS ([ajuda](https://suporte.logcomex.com/knowledge/como-utilizar-a-funcionalidade-de-processos-vinculados)).
- "workflow kanban" e "cards por embarque" na Logcomex.ai ([blog](https://blog.logcomex.com/artigo/software-de-rastreamento-multimodal-de-embarque-no-brasil)).
- Contadores "Em trânsito", "No porto", "Em desembaraço" e "Alertas" no LogDespachante ([página](https://logcomex.com/produtos/logdespachante)).
- Uma sugestão genérica do blog (pedido, pré-embarque, embarque, trânsito, chegada, desembaraço, nacionalização, entrega), que não é a lista do produto ([blog](https://blog.logcomex.com/artigo/processo-de-importacao-em-planilha-ainda-veja-o-que-voce-esta-perdendo-em-prazo-visibilidade-e-controle)).

Como os workflows são customizáveis, é provável que não exista uma lista fixa de colunas. Visão de calendário: NÃO VERIFICADO.

---

## Inteligência de dados

### Shipment Intel

- Abas "Dashboard" (rankings, gráficos e totais) e "Detalhes" (uma linha por operação, com colunas escolhíveis) ([ajuda](https://suporte.logcomex.com/knowledge/aba-dashboard-e-detalhes)).
- Filtro de data obrigatório e teto de 70 filtros simultâneos ([ajuda](https://suporte.logcomex.com/knowledge/qual-%C3%A9-o-limite-m%C3%A1ximo-de-filtros-simult%C3%A2neos-no-shipment-intel-brasil-e-latam)).
- "Coleções": listas de empresas com categoria "Empresas de Interesse", "Clientes", "Concorrentes" ou "Outros"; exportam para Excel sem gastar a cota mensal ([ajuda](https://suporte.logcomex.com/knowledge/o-que-s%C3%A3o-e-como-utilizar-as-cole%C3%A7%C3%B5es-no-shipment-intel)).
- Exportação em PDF (retrato dos gráficos) ou Excel (linhas). Acima do limite de linhas do plano sai uma amostra aleatória; o limite vale por arquivo. O arquivo chega por e-mail e fica 5 dias em Central do Cliente → "Relatórios" ([ajuda](https://suporte.logcomex.com/knowledge/shipment-intel-como-exportar-relat%C3%B3rios-em-excel-ou-pdf)).
- Campo fora do plano aparece com cadeado ([ajuda](https://suporte.logcomex.com/knowledge/dados-com-cadeado)).
- Atualização diária, semanal ou mensal conforme o plano; o mês fechado só é confiável a partir do dia 20 do mês seguinte ([ajuda](https://suporte.logcomex.com/knowledge/atualiza%C3%A7%C3%A3o-de-dados-quando-%C3%A9-e-como-funciona)).
- Os títulos dos artigos indicam ainda ranking de importadores, filtro por tipo de embarque, por tipo de contêiner, por cidade e UF do consignatário, busca por mercadoria e tabela dinâmica ([ajuda](https://suporte.logcomex.com/knowledge/shipment-intel)).

Campos por embarque na importação marítima do Brasil (35): datas (ETS, ETA, transit time), país e porto de origem, país de procedência, porto de descarga e de destino, consignatário com CNPJ, cidade, UF e atividade, e-mail, telefone, agente de carga, armador, HS code, mercadoria, tipo e quantidade de contêiner, TEUs, volumes e peso bruto ([doc](https://bi-api.logcomex.io/public/api/documentation)).

**Não há campo de exportador ou embarcador entre esses 35.** O endpoint legado aceita um filtro de shipper ligado ao campo de nome do exportador da base, então o dado existe, mas a documentação não o mostra na resposta. Na importação aérea do Brasil há o campo "PROVÁVEL EXPORTADOR" ([doc](https://bi-api.logcomex.io/public/api/documentation)).

### NCM Intel

- Abas "Produtos" (item a item, por atributos) e "Operações" (origem, destino, importador, exportador, URF de entrada, produtos) ([ajuda](https://suporte.logcomex.com/knowledge/qual-a-diferen%C3%A7a-entre-a-aba-de-produtos-e-opera%C3%A7%C3%B5es)).
- "Provável Importador" por CNPJ (só números) e "Provável Exportador" por nome, em inglês ou no idioma de origem ([ajuda](https://suporte.logcomex.com/knowledge/%C3%A9-poss%C3%ADvel-pesquisar-prov%C3%A1vel-exportador-ou-importador-por-cnpj-no-ncm-intel-import)).
- A API devolve por operação: NCM completo, descrição, palavras-chave, importador provável (nome, CNPJ, endereço, cidade, UF, CNAE, porte), adquirente, exportador provável, país de origem e de aquisição, modal, unidade de desembaraço, incoterm, FOB e CIF unitário e total, frete, seguro, peso líquido, quantidades e antidumping ([doc](https://api-prd-ncm-intel.logcomex.io/public/api/documentation)).
- Duas formas de pesquisa: por NCM contratado, com todos os filtros, ou por perfil de empresa, só com período, importador e exportador ([doc](https://api-prd-ncm-intel.logcomex.io/public/api/documentation)).
- Os títulos dos artigos indicam: assistente LIA com manual de prompts, relatório estratégico em PDF, filtros salvos, dados preliminares em beta, aba de ex-tarifário e, no PRO, tabelas e colunas geradas por IA ([ajuda](https://suporte.logcomex.com/knowledge/ncm-intel)).

### Trading Intel e perfis de empresa

- "Sourcing": busca em linguagem natural (exemplo: "peças de motor") que lista exportadores que embarcaram o item para o Brasil nos últimos 12 meses ([ajuda](https://suporte.logcomex.com/knowledge/como-encontrar-fornecedores-com-o-sourcing-inteligente)).
- "Dossiê do Exportador": tempo de mercado, volume histórico exportado para o Brasil e os outros importadores brasileiros que compram dele ([ajuda](https://suporte.logcomex.com/knowledge/como-encontrar-fornecedores-com-o-sourcing-inteligente)).
- O certificado A1 serve para cruzar os dados de mercado com as operações da própria empresa ([ajuda](https://suporte.logcomex.com/knowledge/primeiros-passos-no-trading-intel-certificado-digital-e-permiss%C3%B5es)).

### Limites

O plano define pesquisas mensais, linhas por exportação e campos visíveis, e o mesmo contador vale para tela e API; o exemplo dado é de 1.000 pesquisas mensais ([ajuda](https://suporte.logcomex.com/knowledge/existe-diferen%C3%A7a-nos-dados-plataforma-api)). Números por plano: NÃO VERIFICADO.

---

## API e webhooks

Lista oficial das documentações: [ajuda](https://suporte.logcomex.com/knowledge/que-tipo-de-api-possu%C3%ADmos). A chave fica em Central do Cliente → "Documentações e API", visível só para Administrador ([ajuda](https://suporte.logcomex.com/knowledge/onde-encontro-minha-chave-api)). O detalhe campo a campo está em `01b_logcomex_api_referencia.md`.

### LogManager v3

[Swagger](https://api-prd-logmanager.logcomex.io/api/documentation) e [JSON](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json). `POST /api/authorize` troca `clientSecret` por um Bearer JWT; respostas em JSON; limite de requisições não publicado. Endpoints:

- `GET /api/v3/shipments`, `/shipments/{token}`, `/shipments/status`, `/shipments/tokens`, `/shipments/{token}/duimp`, `/shipments/{token}/duimp/history`
- `POST /api/v3/shipments/archive` e `/unarchive`
- `POST` e `PUT /api/v3/maritime/bl`, `/mbl`, `/hbl`, `/container`, `/booking`, `/pre-shipment`; `PATCH /api/v3/maritime/transport-document`
- `POST` e `PUT /api/v3/aerial/awb`, `/hawb`, `/pre-shipment`
- `GET` e `POST /api/v3/road`; `GET /api/v3/road/{token}`
- `GET /api/v3/auto-pilot-shipment`; `PUT .../register` e `.../reject`
- `GET` e `POST /api/v3/purchase-order`; `GET` e `PUT /api/v3/purchase-order/{orderNumber}`
- `GET` e `POST /api/v3/import-license`; `GET /api/v3/import-license/{token}`
- `GET` e `POST /api/v3/custom-columns`; `PATCH` e `DELETE /api/v3/custom-columns/{customColumnId}`
- `POST /api/v3/involved`; `GET /api/v3/shipowners`, `/balance`, `/vessel-schedule`

**Webhook:** a Logcomex faz `POST` na URL do cliente quando mudam status, ETD ou ETA. O corpo traz `modal` (1 marítimo, 2 aéreo, 3 rodoviário), `token`, `common` (status, datas, DI e DUIMP, linha do tempo, eventos por contêiner, documentos, colunas personalizadas) e `custom` (dados do modal); espera resposta 200 ([JSON](https://api-prd-logmanager.logcomex.io/docs?api-docs-v3.json)). Cadastro da URL, assinatura e reenvio: NÃO VERIFICADO.

### APIs de inteligência

- **Shipment Intel** (base `https://bi-api.logcomex.io/api/v1`): cabeçalhos `x-api-key` e `product-signature`; 60 requisições por minuto; até 5.000 itens por página; `GET` e `POST /details`, `GET /filters`, `GET /filters/{filterField}/{filterValue}`, `GET /big-data/details` (legado); resposta com `data`, `meta`, `links` e `quotas` ([doc](https://bi-api.logcomex.io/public/api/documentation)).
- **NCM Intel:** `GET /details` com corpo JSON, `x-api-key`, 200 requisições por minuto por IP ([doc](https://api-prd-ncm-intel.logcomex.io/public/api/documentation)).
- **Export Intel:** `POST /details` e `/shipments`, mais `/filters`, `/columns`, `/autocomplete` e `/metadata`; 60 requisições por minuto ([doc](https://api-prd-export-intel.logcomex.io/api/documentation)).
- Nas APIs de consulta, vários valores no mesmo filtro vão repetindo o parâmetro com `[]` ([ajuda](https://suporte.logcomex.com/knowledge/como-filtrar-por-m%C3%BAltiplos-valores-nas-apis-de-consulta-array/lista)).

### Erros, LogTools e Logcomex.ai

- 429 indica limite do plano ou de requisições estourado; 5xx costuma vir de fonte do governo fora do ar (Portal Único, Mercante, Sefaz): esperar de 5 a 10 minutos e tentar de novo ([ajuda](https://suporte.logcomex.com/knowledge/guia-de-erros-de-api-como-identificar-e-resolver-400-vs-500)).
- LogTools ([portal](https://logtools.logcomex.io/)): hoje só consulta DUIMP, com uma consulta grátis por dia e mais dez após cadastro ([ajuda](https://suporte.logcomex.com/knowledge/como-o-logtools-funciona)). Lançado em janeiro de 2025 com chave de API e previsão de relatórios em PDF, XML e JSON ([Mundo Logística](https://mundologistica.com.br/noticias/logcomex-lanca-plataforma-para-centralizar-apis)).
- API e conector MCP da Logcomex.ai: citados só por terceiro ([won.dev](https://won.dev/pt-BR/blog/customs-data-api-comparison)); documentação oficial NÃO VERIFICADA.

---

## 52wmb: API e exportação

- **Quem opera:** Shanghai WMB Network Technology Co., Ltd., fundada em 2010; dados atualizados mensalmente segundo a página institucional ([sobre](https://en.52wmb.com/help/aboutus)); semanalmente segundo a ficha do serviço no 52by ([52by](https://www.52by.com/serve/7)).
- **API:** nenhuma página consultada menciona API ([preços](https://en.52wmb.com/loft_HD), [sobre](https://en.52wmb.com/help/aboutus), [52by](https://www.52by.com/serve/7)). NÃO VERIFICADO que exista; o plano de topo traz só "Exclusive Customization" na linha de plataforma.
- **Planos em dólar:** Blue Diamond Monthly US$ 45,90 por 30 dias (só na primeira compra); Blue Diamond US$ 539,90 por ano; Diamond Pro 2026 US$ 1.069 por ano; 41 países; 1 conta principal e 4 subcontas; relatórios de empresa com contato ilimitados ([preços](https://en.52wmb.com/loft_HD)).
- **Planos em yuan (site chinês):** 蓝钻月卡 299; 蓝钻年付 2.999; 黄钻PRO2026 a partir de 6.999 por ano ([preços CN](https://www.52wmb.com/loft_hd)).
- **Exportação:** a tabela de planos tem a seção "Data export", com "Original Customs Data Export" e "Company Directory Export", e traço em duas das três colunas ([preços](https://en.52wmb.com/loft_HD)). A ficha no 52by atribui a exportação de dados aduaneiros originais e de diretório de empresas ao PRO 2026 e, aos planos azuis, só a exportação de contatos ([52by](https://www.52by.com/serve/7)). A página de um pacote diz que a assinatura amarela inclui exportação de contatos, diretórios e dados de comércio, e que o download de dados é suportado ([pacote](https://www.52wmb.com/san-jian-ke)). Leitura provável: registros de embarque só saem no plano de topo.
- **Limites e formato:** cota atual e tipo de arquivo (Excel ou CSV): NÃO VERIFICADO. Única referência, de 2016, em resposta de funcionário num fórum: 100, 500 ou 2.000 registros de transação por dia e 100, 200 ou 1.000 contatos por dia, conforme o plano da época; um usuário relata que era preciso seguir a empresa antes de exportar ([fórum](https://www.52by.com/faq/70801)).
- **Campos:** variam por país. Seleção da tabela oficial, que tem 30 linhas de países ou regiões ([tabela](https://www.52wmb.com/new/20)):

| País | Campos disponíveis |
|---|---|
| EUA, Paquistão | Número do BL, quantidade, peso, parceiro comercial, exportador |
| Índia, Peru, Colômbia, Equador, Bolívia, Rússia | HS, quantidade, peso, valor, parceiro comercial, exportador |
| México, Argentina, Filipinas, Panamá, Paraguai, Uzbequistão | HS, quantidade, peso, valor, exportador |
| Vietnã | HS, quantidade, valor, parceiro comercial, exportador |
| Chile, Uruguai | HS, quantidade, peso, valor, exportador; do parceiro, só o país |
| Coreia do Sul, Taiwan | HS, exportador |
| Reino Unido | Só HS |

  Um artigo da empresa cita ainda porto de importação, país de origem, modal e histórico de compras, e fala em 39 países, incluindo o Brasil ([artigo](https://www.52wmb.com/new/1071)).
- **Acesso automatizado:** o site responde com desafio anti-robô do Aliyun WAF ([home](https://en.52wmb.com/)); não tentei contornar.

---

## 20 ideias concretas de tela ou função para copiar

1. Cadastro de embarque em quatro vias: digitação, PDF do BL, planilha, API.
2. Estado "Verificando" com prazo de 10 dias, queda para "Não encontrado" e botão de nova tentativa.
3. Linha do tempo com marcador ocorrido, atual, pendente ou previsto, separando evento logístico de aduaneiro.
4. Cartão com primeira ETA, ETA atual, ETA preditiva e ATA, mostrando o desvio em dias.
5. Painel de free time por contêiner: descarga, devolução, dias no porto, diária, valor calculado e dias excedidos.
6. Acompanhamento até a devolução do vazio, com janela de 90 dias.
7. Caixa de entrada do Auto Pilot: manifestos achados por CNPJ, com aceitar ou rejeitar.
8. Regras de notificação por operação, evento e filtro, imediatas ou em resumo agrupado.
9. Alertas de prazo parado (6 dias sem DI, 11 sem desembaraço, perdimento) e de licença (D-30, D-15, D-7).
10. Colunas personalizadas, privadas ou públicas.
11. Visões salvas de filtro, como "free time vencido".
12. PO com itens (part number, NCM, quantidade) vinculados parcialmente a embarques, com quantidade disponível.
13. LI ou LPCO com situação e anuências por órgão, ligadas ao embarque.
14. Processo criado por IA a partir de BL, invoice e packing list enviados juntos, com contagem de divergências.
15. E-mail dedicado que cria ou atualiza processo pelos anexos.
16. Processos vinculados (pai e filho) visíveis no cartão.
17. Link público de acompanhamento para despachante ou agente de carga.
18. Torre de Controle com contadores, agrupamento configurável e exportação.
19. Perfis por módulo e por campo (editável, leitura, oculto).
20. Dossiê do fornecedor e coleções de empresas, alimentados pelos dados de embarque.

Proposta minha (não é a lista da Logcomex) de colunas, derivada dos 66 status reais: pré-embarque → reserva confirmada → na origem (coleta e carregamento) → em trânsito → em transbordo → chegou ao porto → descarregado e com presença de carga → declaração registrada (DI ou DUIMP) → em conferência ou exigência → desembaraçado → entregue → vazio devolvido. "Verificando" e "Não encontrado" ficam como selo do cartão, não como coluna.

---

## O que não consegui verificar

- Colunas do Kanban, campos do cartão, visão de calendário e a lista dos mais de 25 alertas preventivos prometidos ([LogManager](https://en.logcomex.com/solucoes/logmanager)); as telas da Logcomex.ai carregam por JavaScript e não foram lidas.
- A tela de mapa (a API indica que existe mapa do embarque marítimo, mas não vi a tela).
- No LogManager: cadastro e assinatura do webhook, limite de requisições, valores aceitos de ordenação e a lista completa de identificadores de evento (a especificação mostra 21).
- Quais terminais e quais ERPs são integrados; limites numéricos de exportação e de pesquisas por plano; preços.
- Se o nome do exportador sai na resposta do Shipment Intel de importação marítima em algum plano (a documentação lista 35 campos, nenhum de exportador).
- Avaliações: o G2 não tem nenhuma ([G2](https://www.g2.com/products/logcomex/reviews)); no Capterra e no B2B Stack não achei página da Logcomex.
- 52wmb: API, formato e cota de exportação; a central de ajuda e as páginas de empresa devolveram só o desafio anti-robô. O repositório `huangwwqq/wmb` no GitHub não foi lido por limite do serviço de busca, não do site.
- Documentações não lidas: Product Search (fora do ar) e as publicadas em Apiary (NCM Intel de outros países, Product Intel, México, Port Shipment Intel).
