# Diagramas da arquitetura

Sete diagramas, um por assunto. Todo nome de tabela, de visão, de função do banco e de função de
borda que aparece aqui existe no contrato (`plano/contrato/`); nome que ainda não foi construído
está marcado como tal no texto do diagrama. Os diagramas abrem no visualizador do GitHub.

## (a) Contexto

Quem fala com o sistema, por qual porta, e quem é dono de cada dado.

```mermaid
flowchart LR
  subgraph navegador["Navegador"]
    usuario["Colaborador da Promo<br/>comprador, coordenador, financeiro,<br/>diretor, administrador"]
    publico["Despachante e agente de carga<br/>por link_público, quando o dono ligar (D-08)"]
  end

  subgraph comex["Supabase do Comex"]
    app["Front React + Vite<br/>leitura por visão, escrita por função do banco"]
    banco["Postgres<br/>tabelas, RLS, funções, gatilhos, pg_cron"]
    storage["Storage<br/>documentos, fotos, importações, relatórios"]
    auth["Auth"]
    borda["Funções de borda (Deno)<br/>conectores, automações, links públicos"]
  end

  subgraph fontes["Fontes externas"]
    abertas["Oficiais e abertas<br/>Banco Central, Portal Único, Comex Stat,<br/>Anatel, CNPJ, Comtrade, sanções"]
    pagas["Pagas e por arquivo<br/>Logcomex, 52wmb, Won.dev, rastreio"]
  end

  subgraph empresa["Outros sistemas da empresa"]
    finance["Finance<br/>paga e faz o câmbio"]
    estoki["Estoki<br/>recebimento e estoque"]
    gifts["Gifts<br/>produto e NCM de catálogo"]
    singu["Singu<br/>fornecedor nacional"]
    supply["Supply<br/>pedido de compra nacional"]
    zapp["Zapp<br/>conversa com terceiros"]
  end

  usuario --> app
  publico --> borda
  app --> auth
  app --> banco
  app --> storage
  borda --> banco
  borda --> storage
  banco -->|"fonte_dados, fonte_execucao,<br/>fonte_item_bruto"| abertas
  banco --> pagas
  borda --> abertas
  borda --> pagas
  banco -->|"eventos_publicar → outbox"| finance
  banco --> estoki
  banco --> gifts
  banco --> singu
  banco --> supply
  banco --> zapp
```

Leitura: o Finance, o Estoki, o Gifts, o Singu e o Supply são donos do dado deles; o Comex guarda
só a chave (`finance_conta_pagar_id`, `gifts_produto_id`, `singu_fornecedor_id`,
`supply_pedido_compra_id`) e o espelho de leitura. Fora isso, o sistema funciona completo.

## (b) Camadas do dado externo

```mermaid
flowchart TD
  fonte["fonte_dados<br/>catálogo de conector, teto de gasto, frequência"]
  execucao["fonte_execucao<br/>uma tentativa: status, linhas, custo, erro"]
  bruto["fonte_item_bruto<br/>o que a fonte mandou, sem tratamento, com hash_dedup"]
  importador["importador_nacional<br/>importador nacional resolvido"]
  fornecedor["fornecedor_exterior<br/>importador no exterior"]
  embarque["embarque_registro<br/>o embarque marítimo ou aéreo"]
  relacao["relacao_comercial<br/>quem compra de quem, com evidência e nota"]
  preco["preco_referencia_ncm<br/>faixa de preço por NCM e origem"]
  visao1["vw_importador_resumo"]
  visao2["vw_importador_fornecedores"]
  visao3["vw_matriz_importador_fornecedor"]
  visao4["vw_fornecedor_resumo"]
  visao5["vw_preco_ncm_comparado"]
  visao6["vw_fonte_saude"]

  fonte --> execucao
  execucao --> bruto
  bruto --> importador
  bruto --> fornecedor
  bruto --> embarque
  embarque --> relacao
  relacao --> preco
  importador --> visao1
  importador --> visao2
  fornecedor --> visao4
  visao2 --> visao3
  preco --> visao5
  fonte --> visao6
  execucao --> visao6
```

Regra: reprocessar é sempre subir de novo o bruto; nada é sobrescrito no consolidado sem gravar
de onde veio (`origem`, `fonte_execucao_id`). O que a fonte não entrega fica nulo, não zero.

## (c) Mudança de etapa

```mermaid
sequenceDiagram
  autonumber
  actor U as Quem arrasta o cartão
  participant T as Tela (Kanban)
  participant G as Guarda de papel<br/>comex_pode_forcar_etapa
  participant V as validar_saida_etapa
  participant M as mover_processo_etapa
  participant H as processo_etapa_historico
  participant C as processo_checklist_item
  participant K as processo_marco
  participant S as calcular_saude_processo
  participant E as eventos_publicar

  U->>T: arrasta o cartão de "aguardando inspeção" para "liberado para embarque"
  T->>G: confere o papel e se há pendência obrigatória
  alt tem pendência obrigatória e quem arrasta não pode forçar
    T-->>U: CX020 e a lista de pendências
  else pode seguir
    T->>V: valida a etapa de origem e a de destino
    V-->>T: ok, ou a lista do que falta
    T->>M: move com força justificada quando for o caso
    M->>H: grava a permanência na etapa anterior
    M->>C: instanciar_checklist_etapa
    M->>K: registra o marco de saída e o de entrada
    M->>S: recalcula a saúde do processo
    M->>E: publica o evento de domínio na mesma transação
    M-->>T: etapa nova, marcos e saúde
    T-->>U: cartão na etapa nova, com a linha do tempo atualizada
  end
```

Fato físico que chega por rastreio não passa pela tela: `registrar_evento_rastreio` chama
`registrar_marco`, que chama `avancar_processo_por_evento` — move o cartão até a etapa do marco
com origem `rastreio`, mantém as pendências na etapa em que nasceram e abre o alerta quando o que
ficou para trás é seguro, inspeção, licença ou saldo.

## (d) Pagamento ao exterior

```mermaid
sequenceDiagram
  autonumber
  participant P as pagamento_exterior (a parcela)
  participant L as liberar_pagamento
  actor A as Financeiro
  actor D as Diretor (segunda pessoa)
  participant CX as contrato_cambio
  participant RE as registrar_envio_pagamento
  actor F as Fornecedor

  A->>P: parcela em a_liberar, com a condição cumprida e a evidência
  A->>L: primeira liberação
  L->>L: confere a conta<br/>verificada e ativa, titular igual ao contrato
  alt conta não verificada, condição não cumprida ou inspeção reprovada
    L-->>A: CX083 e a lista de travas
  else acima da alçada (ou alçada zero, o padrão)
    L->>P: aguardando_segunda_aprovacao
    L->>D: notificação para todo diretor diferente de quem liberou
    D->>L: segunda liberação, pessoa diferente
    L->>P: liberado, com liberado_por e segundo_aprovador_id
  end
  A->>CX: contrato de câmbio fechado
  CX->>P: cambio_fechado
  A->>RE: registra o envio, com data e o SWIFT anexado
  RE->>P: confere de novo a conta (conta_conferida_no_envio_em)
  RE->>P: enviado
  F->>P: confirmar_pagamento_fornecedor
  P->>P: confirmado_pelo_fornecedor
```

Toda parcela — sinal, saldo, parcela, amostra, molde, inspeção, frete, seguro, outro — é uma linha
de `pagamento_exterior`, gerada por `gerar_parcelas_pedido` e ajustada por
`recalcular_saldo_pedido`. A segunda aprovação vale para **todo** pagamento (D-14,
`alcada_pagamento_usd = 0`).

## (e) Troca de conta

```mermaid
sequenceDiagram
  autonumber
  actor C as Comprador
  participant PB as propor_dado_bancario
  participant T as fornecedor_dado_bancario
  participant G as registrar_alteracao_dado_bancario (gatilho)
  participant PG as pagamento_exterior
  participant AL as system_alerts
  actor FI as Financeiro, outra pessoa
  participant VD as verificar_dado_bancario

  C->>PB: inclui a conta nova, com o método que usou
  PB->>T: grava como não verificada, alterado_por preenchido
  T->>G: o gatilho trata como alteração
  G->>T: a linha anterior fica inativa
  G->>AL: alerta crítico, com quem incluiu e quando
  G->>PG: todo pagamento ainda não enviado volta para a_liberar
  G->>PG: aprovações apagadas (liberado_por, segundo_aprovador_id)
  G->>PG: o que já estava liberado publica pagamento_exterior.suspenso
  FI->>VD: confere por outro canal, com a evidência anexada
  alt quem incluiu ou alterou tenta verificar
    VD-->>FI: CX080 — quem incluiu ou alterou não verifica
  else outra pessoa
    VD->>T: verificada, com o método e o anexo
    VD->>AL: resolve o alerta
    VD->>PG: pagamentos podem ser liberados de novo, um por um
  end
```

`desativar_dado_bancario` é a saída rápida em caso de suspeita de fraude: tira a conta de uso na
hora e devolve os pagamentos ainda não enviados. `registrar_envio_pagamento` confere a conta de
novo no momento do envio; se a conta mudou, recusa com CX084 e não grava nada.

## (f) Evento para outro sistema

```mermaid
sequenceDiagram
  autonumber
  participant B as Função do banco ou gatilho
  participant P as eventos_publicar
  participant O as outbox
  participant D as eventos-despachante
  actor X as Sistema externo (Finance, Estoki, Gifts, Singu, Supply, Zapp)
  participant I as eventos-inbox do destino
  participant L as evento_inbox_erros

  B->>P: publica na mesma transação do fato
  P->>O: grava a linha com a chave de negócio e o ids
  O->>D: o despachante pega o lote e reserva
  D->>X: envia o evento, com o tipo e a chave
  alt o destino confirma
    X->>I: trata e grava
    I-->>D: confirmado
    D->>O: marca como enviado
  else o destino recusa ou não responde
    D->>O: reagenda com espera crescente
    X->>L: quando o destino guarda o erro, grava o motivo
  end
```

Tipo de evento novo só passa a existir depois de PR no kit (E292). Enquanto o outro sistema não
tiver tratador, o evento não é publicado: `evento_destinos` diz para onde cada tipo vai.

## (g) Simulação de custo

```mermaid
sequenceDiagram
  autonumber
  actor U as Comprador ou coordenador
  participant S as simulacao_custo
  participant B as calcular-custo (borda)
  participant M as Motor de custo (TypeScript puro)
  participant R as gravar_resultado_simulacao
  participant I as simulacao_item
  participant C as simulacao_comparacao

  U->>S: preenche origem, modal, incoterm, quantidade, fornecedor, regime e câmbio
  U->>B: pede o cálculo
  B->>B: escolhe o antidumping pelo país de origem
  B->>M: entrega os parâmetros e o regime vigente na data
  M->>M: valor aduaneiro, tributos, despesas, custo final por unidade
  M-->>B: totais, itens e memória
  B->>R: grava o resultado
  R->>S: calculada
  R->>I: um item por produto, com tributo e origem do valor
  U->>C: compara dois cenários
  C->>C: diferença por tributo e por unidade
```

O motor é uma função pura, sem banco e sem rede, usada no navegador e na borda. O regime tributário
que entra é o que estava em vigor na data do cálculo (`regime_tributario`). Simulação aprovada não
é recalculada: recusa com CX093, o certo é duplicar.
