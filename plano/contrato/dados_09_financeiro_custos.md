# Modelo de dados 09 — Financeiro, câmbio, custos e simulações

Pagamentos ao exterior, contratos de câmbio, lançamentos de custo previstos e realizados, rateio por item, simulador de custo de importação e comparador de cenários (porto, estado, modalidade). Leia antes `dados_00_convencoes.md`. Legenda em `dados_02_referencia.md`.

Regra central: o motor de cálculo é uma função pura, versionada, que recebe os itens, os parâmetros com vigência e o regime tributário da data de referência, e devolve a memória de cálculo linha a linha. A mesma função roda no simulador (antes da compra) e no fechamento (depois do desembaraço).

## Domínios

### dominio: tipo_pagamento_exterior
sinal | saldo | parcela | amostra | molde | inspecao | frete | seguro | outro

### dominio: status_pagamento
previsto | a_liberar | aguardando_segunda_aprovacao | liberado | cambio_fechado | enviado | confirmado_pelo_fornecedor | cancelado

### dominio: modalidade_pagamento_cambio
antecipado | a_vista | a_prazo | carta_de_credito | cobranca

### dominio: tipo_contrato_cambio
pronto | futuro | trava | ndf

### dominio: status_contrato_cambio
cotado | contratado | liquidado | cancelado

### dominio: tipo_lancamento
previsto | realizado

### dominio: origem_lancamento
manual | simulacao | cotacao_frete | declaracao | prestacao_contas | despesa_parceiro | contrato_cambio | sobreestadia | importacao

### dominio: status_simulacao
rascunho | calculada | aprovada | virou_processo | descartada

### dominio: tipo_cenario
porto_e_estado | modalidade | modal | incoterm | fornecedor | quantidade | cambio | regime_tributario

## Tabelas

### tabela: pagamento_exterior
Cada remessa devida ao fornecedor ou a um prestador no exterior. Só pode ser liberada se a conta bancária do favorecido estiver verificada, e a conta é conferida de novo na hora do envio. As parcelas nascem do pedido (`gerar_parcelas_pedido`); o saldo é recalculado pela invoice de cada embarque (`recalcular_saldo_pedido`). Pagamento em reais a parceiro nacional (trading, despachante, transportadora) não passa por aqui: segue por numerário ou despesa de parceiro, pelo Finance.
```
codigo             text NN UQ          -- PAG-2027-0001
processo_id        uuid FK→processo_importacao
pedido_id          uuid FK→pedido_exterior
embarque_id        uuid FK→embarque    -- saldo de um embarque, quando o pedido sai em mais de um
fornecedor_id      uuid FK→fornecedor_exterior
parceiro_id        uuid FK→parceiro
tipo               text NN CK dom(tipo_pagamento_exterior)
modalidade         text NN CK dom(modalidade_pagamento_cambio) DF='antecipado'
percentual         numeric(5,2)
valor              numeric(18,2) NN
valor_base_invoice numeric(18,2)       -- valor da invoice que serviu de base ao saldo recalculado
moeda_id           uuid NN FK→moeda
gatilho            text CK dom(gatilho_pagamento)
vencimento_previsto date
dado_bancario_id   uuid FK→fornecedor_dado_bancario
status             text NN CK dom(status_pagamento) DF='previsto'
condicao_cumprida  boolean NN DF=false -- ex.: cópia do BL recebida, inspeção aprovada
condicao_evidencia_id uuid FK→processo_documento
liberado_por       uuid
liberado_em        timestamptz
segundo_aprovador_id uuid              -- em todo pagamento (D-14): segunda pessoa, diferente de quem liberou, com papel diretor
segundo_aprovado_em timestamptz
conta_conferida_no_envio_em timestamptz -- gravada por registrar_envio_pagamento
contrato_cambio_id uuid FK→contrato_cambio
pago_em            date
swift_anexo_id     uuid FK→anexo
confirmado_em      date                -- fornecedor confirmou o crédito
evento_solicitacao_id uuid             -- evento de pedido de pagamento enviado ao Finance
finance_conta_pagar_id uuid            -- conta a pagar criada pelo Finance
observacao         text
CK (fornecedor_id is not null or parceiro_id is not null)
IDX (processo_id) · IDX (status, vencimento_previsto)
```

### tabela: contrato_cambio
Fechamento de câmbio. Um contrato pode liquidar pagamentos de vários processos.
```
codigo             text NN UQ          -- CAM-2027-0001
empresa_id         uuid NN FK→empresa
instituicao_id     uuid NN FK→parceiro -- banco ou corretora
numero             text
tipo               text NN CK dom(tipo_contrato_cambio) DF='pronto'
modalidade         text NN CK dom(modalidade_pagamento_cambio)
moeda_id           uuid NN FK→moeda
valor_moeda        numeric(18,2) NN
taxa               numeric(14,6) NN
valor_brl          numeric(18,2)       -- gerada
ptax_do_dia        numeric(14,6)       -- copiada de cotacao_moeda na data
spread_pct         numeric(8,4)        -- gerada: (taxa − ptax) / ptax × 100
iof_brl            numeric(14,2)
tarifas_brl        numeric(14,2)
vet                numeric(14,6)       -- valor efetivo total por unidade de moeda
data_contratacao   date NN
data_liquidacao    date
natureza           text
status             text NN CK dom(status_contrato_cambio) DF='contratado'
saldo_a_vincular   numeric(18,2)       -- valor ainda não ligado a pagamentos
contrato_anexo_id  uuid FK→anexo
swift_anexo_id     uuid FK→anexo
IDX (empresa_id, data_contratacao desc)
```

### tabela: contrato_cambio_vinculo
```
contrato_id        uuid NN FK→contrato_cambio
pagamento_id       uuid NN FK→pagamento_exterior
valor_moeda        numeric(18,2) NN
UQ (contrato_id, pagamento_id)
```

### tabela: cotacao_cambio_instituicao
Cotações pedidas a bancos e corretoras antes de fechar, para comparar o custo efetivo.
```
instituicao_id     uuid NN FK→parceiro
moeda_id           uuid NN FK→moeda
valor_moeda        numeric(18,2) NN
taxa_ofertada      numeric(14,6) NN
tarifas_brl        numeric(14,2)
iof_brl            numeric(14,2)
vet                numeric(14,6)
ptax_referencia    numeric(14,6)
cotada_em          timestamptz NN
valida_ate         timestamptz
pagamento_id       uuid FK→pagamento_exterior
escolhida          boolean NN DF=false
```

### tabela: exposicao_cambial
Fotografia diária do quanto a empresa deve em moeda estrangeira e a que taxa cada parcela foi orçada. Mostra o efeito de cada centavo de variação.
```
data               date NN
empresa_id         uuid NN FK→empresa
moeda_id           uuid NN FK→moeda
valor_em_aberto    numeric(18,2) NN
valor_protegido    numeric(18,2) NN DF=0
taxa_media_orcada  numeric(14,6)
taxa_do_dia        numeric(14,6)
variacao_brl       numeric(18,2)       -- gerada
UQ (data, empresa_id, moeda_id)
```

### tabela: custo_lancamento
Toda linha de custo de um processo, prevista ou realizada, na moeda original e em reais.
```
processo_id        uuid NN FK→processo_importacao
categoria_id       uuid NN FK→custo_categoria
tipo               text NN CK dom(tipo_lancamento)
descricao          text
valor              numeric(18,2) NN
moeda_id           uuid NN FK→moeda
taxa_cambio        numeric(14,6) NN DF=1
valor_brl          numeric(18,2)       -- gerada
data_competencia   date NN
parceiro_id        uuid FK→parceiro
origem             text NN CK dom(origem_lancamento) DF='manual'
origem_id          uuid
base_rateio        text CK dom(base_rateio)
processo_item_id   uuid FK→processo_item -- quando o custo é de um item só
compoe_valor_aduaneiro boolean NN DF=false
recuperavel        boolean NN DF=false
pago               boolean NN DF=false
pago_em            date
documento_numero   text
anexo_id           uuid FK→anexo
finance_conta_pagar_id uuid
observacao         text
IDX (processo_id, tipo, categoria_id)
```

### tabela: custo_rateio
Resultado do rateio dos custos pelos itens do processo. Gerada por `ratear_custos_processo()`.
```
processo_id        uuid NN FK→processo_importacao
processo_item_id   uuid NN FK→processo_item
categoria_id       uuid NN FK→custo_categoria
tipo               text NN CK dom(tipo_lancamento)
base_usada         text NN CK dom(base_rateio)
valor_brl          numeric(18,4) NN
calculado_em       timestamptz NN DF=now()
UQ (processo_id, processo_item_id, categoria_id, tipo)
```

### tabela: fechamento_processo
Fotografia final do processo: custo total, custo por unidade, previsto contra realizado e economia contra a compra nacional.
```
processo_id        uuid NN UQ FK→processo_importacao
fechado_em         timestamptz NN DF=now()
fechado_por        uuid NN
custo_previsto_brl numeric(18,2)
custo_realizado_brl numeric(18,2)
variacao_pct       numeric(8,2)
taxa_cambio_media  numeric(14,6)
fator_nacionalizacao numeric(8,4)      -- custo final ÷ valor da mercadoria em reais
tributos_brl       numeric(18,2)
tributos_recuperaveis_brl numeric(18,2)
custo_logistico_brl numeric(18,2)
custos_extras_brl  numeric(18,2)       -- demurrage, armazenagem extra, multas
economia_vs_nacional_brl numeric(18,2)
economia_vs_nacional_pct numeric(8,2)
lead_time_total_dias integer
lead_time_por_etapa jsonb NN DF='{}'
memoria            jsonb NN DF='{}'    -- memória de cálculo completa
licoes_md          text
```

### tabela: simulacao_custo
Um cálculo de custo de importação antes da compra. Guarda as entradas, a versão do motor e a memória de cálculo.
```
codigo             text NN UQ          -- SIM-2027-0001
nome               text NN
comparacao_id      uuid FK→simulacao_comparacao
empresa_id         uuid FK→empresa
modalidade         text NN CK dom(modalidade_importacao)
trading_contrato_id uuid FK→trading_contrato
fornecedor_id      uuid FK→fornecedor_exterior
cotacao_id         uuid FK→cotacao_fornecedor
modal              text NN CK dom(modal)
incoterm_id        uuid NN FK→incoterm
origem_id          uuid FK→local_logistico
destino_id         uuid FK→local_logistico
uf_desembaraco_id  uuid NN FK→uf
uf_destino_id      uuid NN FK→uf
beneficio_fiscal_id uuid FK→beneficio_fiscal_uf
tipo_conteiner_id  uuid FK→tipo_conteiner
quantidade_conteineres smallint
moeda_id           uuid NN FK→moeda
taxa_cambio        numeric(14,6) NN
data_referencia    date NN             -- define o regime tributário e as alíquotas
regime_tributario_id uuid NN FK→regime_tributario
versao_motor       text NN
frete_internacional numeric(18,2)
seguro_internacional numeric(18,2)
despesas           jsonb NN DF='[]'    -- [{categoria, valor, moeda, base_rateio, entra_na_base_icms, recuperavel}]
premissas_md       text
totais             jsonb NN DF='{}'    -- valor aduaneiro, cada tributo, despesas, custo total
memoria            jsonb NN DF='{}'    -- passo a passo do cálculo
custo_total_brl    numeric(18,2)
fator_nacionalizacao numeric(8,4)
prazo_total_dias   integer             -- produção + trânsito + despacho
desembolso_caixa   jsonb NN DF='[]'    -- quando sai cada valor
avisos             jsonb NN DF='[]'    -- licença exigida, antidumping, limite do Radar
status             text NN CK dom(status_simulacao) DF='rascunho'
processo_id        uuid FK→processo_importacao
entradas           jsonb NN DF='{}'    -- entrada completa do motor, para reabrir e duplicar sem perder nada (moedas, calendário, opções, despesas no exterior, parceiros)
```

### tabela: simulacao_item
```
simulacao_id       uuid NN FK→simulacao_custo
ordem              smallint NN
produto_id         uuid FK→produto
descricao          text NN
ncm_id             uuid NN FK→ncm
quantidade         numeric(14,3) NN
preco_unitario     numeric(14,4) NN
peso_bruto_kg      numeric(14,3)
cbm                numeric(10,4)
valor_aduaneiro_brl numeric(18,2)
valor_ii           numeric(18,2)
valor_ipi          numeric(18,2)
valor_pis          numeric(18,2)
valor_cofins       numeric(18,2)
valor_antidumping  numeric(18,2)
valor_icms         numeric(18,2)
valor_cbs          numeric(18,2)
valor_ibs          numeric(18,2)
despesas_rateadas_brl numeric(18,2)
custo_total_brl    numeric(18,2)
custo_unitario_brl numeric(18,4)
custo_unitario_liquido_brl numeric(18,4) -- sem os tributos recuperáveis
preco_nacional_ref_brl numeric(14,4)
economia_pct       numeric(8,2)
preco_venda_sugerido_brl numeric(14,4)
margem_pct         numeric(8,2)
peso_liquido_kg    numeric(14,3)       -- obrigatório quando o NCM tem direito por quilo
```

### tabela: simulacao_comparacao
Conjunto de simulações da mesma compra em cenários diferentes. É o que responde por qual porto, por qual estado e em qual modalidade vale mais.
```
codigo             text NN UQ          -- CMP-2027-0001
nome               text NN
tipo               text NN CK dom(tipo_cenario)
descricao_md       text
criterio           text NN CK in ('menor_custo','menor_prazo','menor_caixa','equilibrado') DF='menor_custo'
vencedora_id       uuid FK→simulacao_custo
recomendacao_md    text                -- texto gerado explicando a escolha e os riscos
riscos_md          text
decidida_por       uuid
decidida_em        timestamptz
```

### tabela: plano_importacao
Planejamento de compras do período, contra a verba e contra o limite do Radar.
```
empresa_id         uuid NN FK→empresa
ano                smallint NN
mes                smallint NN CK 1..12
produto_id         uuid FK→produto
descricao          text
quantidade         numeric(14,3)
valor_usd_estimado numeric(18,2)
verba_brl          numeric(18,2)
data_necessidade   date                -- quando a mercadoria precisa estar no estoque
data_limite_pedido date                -- gerada: necessidade − prazo total da rota
processo_id        uuid FK→processo_importacao
status             text NN CK in ('planejado','em_cotacao','pedido_feito','cancelado') DF='planejado'
prazo_total_dias   integer             -- da simulação mais recente do produto ou do planejador de prazos
rfq_id             uuid FK→rfq
IDX (empresa_id, ano, mes)
```
