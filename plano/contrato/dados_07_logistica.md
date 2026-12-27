# Modelo de dados 07 — Logística, embarque e rastreio

Embarques, contêineres, eventos de rastreio, cotações de frete, seguro, transporte interno e recebimento. Leia antes `dados_00_convencoes.md`. Legenda em `dados_02_referencia.md`.

## Domínios

### dominio: tipo_conhecimento
bl_original | telex_release | sea_waybill | awb | courier

### dominio: status_embarque
a_reservar | reservado | carga_entregue_origem | embarcado | em_transito | em_transbordo | chegou | descarregado | presenca_de_carga | liberado_armador | retirado | entregue | cancelado

### dominio: evento_rastreio
reserva_confirmada | vazio_retirado | entrada_no_terminal_origem | embarcado | partida | chegada_transbordo | descarga_transbordo | embarque_transbordo | partida_transbordo | chegada_destino | atracado | descarregado | presenca_de_carga | bloqueio | desbloqueio | liberado_pelo_armador | saida_do_terminal | entregue | vazio_devolvido | eta_alterada | navio_alterado | rolagem | outro

### dominio: status_conteiner
previsto | vazio_retirado | no_terminal_origem | a_bordo | em_transbordo | descarregado | bloqueado | liberado | fora_do_terminal | entregue | vazio_devolvido

### dominio: tipo_frete_pagamento
prepaid | collect

### dominio: cobertura_seguro
icc_a | icc_b | icc_c | all_risks | outra

### dominio: status_transporte
a_contratar | contratado | coleta_agendada | em_coleta | em_transito | entregue | com_ocorrencia | cancelado

### dominio: status_recebimento
aguardando | em_conferencia | conferido | conferido_com_divergencia

### dominio: tipo_cobranca_sobreestadia
demurrage | detention | armazenagem

## Tabelas

### tabela: embarque
Um conhecimento de embarque. Um processo costuma ter um embarque; pode ter mais em embarques parciais.
```
processo_id        uuid NN FK→processo_importacao
sequencia          smallint NN DF=1
modal              text NN CK dom(modal)
tipo_conhecimento  text CK dom(tipo_conhecimento)
numero_reserva     text                -- booking
bl_master          text
bl_house           text
awb                text
codigo_rastreio_courier text
armador_id         uuid FK→parceiro
agente_carga_id    uuid FK→parceiro
navio              text
viagem             text
imo                text
origem_id          uuid FK→local_logistico
transbordo_id      uuid FK→local_logistico
destino_id         uuid FK→local_logistico
terminal_destino_id uuid FK→local_logistico
data_limite_carga  timestamptz         -- cut-off de entrega no terminal de origem
data_limite_documentos timestamptz     -- cut-off de instruções do BL (draft)
etd                date
atd                date
eta_original       date
eta                date
eta_avisada        date                -- última previsão que gerou aviso; base de comparação do alerta ETA_MUDOU
ata                date
data_descarga      date
data_presenca_carga date
ce_mercante        text
afrmm_pago         boolean
afrmm_pago_em      date
frete_valor        numeric(14,2)
frete_moeda_id     uuid FK→moeda
frete_pagamento    text CK dom(tipo_frete_pagamento)
cotacao_frete_id   uuid FK→cotacao_frete
free_time_dias     smallint
free_time_contado_de text CK in ('descarga','atracacao','saida_do_terminal') DF='descarga'
free_time_conta_dia_base boolean NN DF=true -- o dia da descarga conta como primeiro dia do prazo; conferir no contrato do armador
free_time_fim      date                -- calculada: data base + free_time_dias − 1 quando o dia base conta; data base + free_time_dias quando não conta
local_devolucao_vazio text
armazenagem_periodo_fim date           -- fim do período de armazenagem em curso no terminal, pela tarifa do terminal; vale para todos os modais
volumes            integer
peso_bruto_kg      numeric(14,3)
cbm                numeric(10,3)
status             text NN CK dom(status_embarque) DF='a_reservar'
bl_rascunho_aprovado boolean NN DF=false
bl_rascunho_aprovado_por uuid
bl_liberado        boolean NN DF=false -- original entregue ou telex confirmado
bl_liberado_em     date
rastreio_ativo     boolean NN DF=false
rastreio_fonte_id  uuid FK→fonte_dados
rastreio_id_externo text
rastreio_ultima_consulta timestamptz
rastreio_ultima_mudanca timestamptz
ultima_latitude    numeric(9,6)
ultima_longitude   numeric(9,6)
observacao         text
rastreio_situacao  text NN CK in ('desligado','verificando','ativo','nao_encontrado','concluido') DF='desligado'
rastreio_ativado_em timestamptz         -- 10 dias em 'verificando' sem evento viram 'nao_encontrado'
UQ (processo_id, sequencia) · IDX (bl_master) · IDX (bl_house) · IDX (eta) · IDX (rastreio_ativo) where rastreio_ativo
```

### tabela: conteiner
```
embarque_id        uuid NN FK→embarque
numero             text NN             -- 4 letras + 7 dígitos, validar dígito verificador (ISO 6346)
tipo_conteiner_id  uuid NN FK→tipo_conteiner
lacre              text
peso_bruto_kg      numeric(12,2)
vgm_kg             numeric(12,2)       -- massa bruta verificada
volumes            integer
status             text NN CK dom(status_conteiner) DF='previsto'
data_descarga      date
data_saida_terminal date
data_entrega       date
data_devolucao_vazio date
free_time_fim      date
dias_excedidos     integer             -- gerada
tarifa_dia         numeric(12,2)
tarifa_moeda_id    uuid FK→moeda
avariado           boolean NN DF=false
UQ (embarque_id, numero) · IDX (numero) · IDX (free_time_fim) where data_devolucao_vazio is null
```

### tabela: rastreio_evento
Eventos de rastreio vindos de fonte externa ou digitados. Gravação idempotente pelo hash. Todos os eventos ficam na linha do tempo. Para a data de um marco vale um evento só: o evento real (não previsão) recebido por último da fonte de menor `fonte_dados.prioridade`; data digitada por pessoa vale sobre qualquer fonte.
```
embarque_id        uuid NN FK→embarque
conteiner_id       uuid FK→conteiner
codigo             text NN CK dom(evento_rastreio)
descricao_original text
local_bruto        text
local_id           uuid FK→local_logistico
navio              text
viagem             text
ocorrido_em        timestamptz NN
e_previsao         boolean NN DF=false -- evento futuro estimado pela fonte
fonte_id           uuid FK→fonte_dados
item_bruto_id      uuid FK→fonte_item_bruto ON DELETE SET NULL
id_externo         text
hash_evento        text NN UQ          -- sha256(fonte|embarque|conteiner|codigo|ocorrido_em|local); evento digitado usa a fonte 'manual'
digitado_por       uuid
recebido_em        timestamptz NN DF=now()
IDX (embarque_id, ocorrido_em)
```

### tabela: sobreestadia
Cobranças de demurrage, detention e armazenagem, previstas e efetivas, por contêiner ou por embarque.
```
processo_id        uuid NN FK→processo_importacao
embarque_id        uuid FK→embarque
conteiner_id       uuid FK→conteiner
tipo               text NN CK dom(tipo_cobranca_sobreestadia)
inicio             date NN
fim                date
dias               integer
tarifa_dia         numeric(12,2)
moeda_id           uuid FK→moeda
valor_previsto     numeric(14,2)
valor_cobrado      numeric(14,2)
contestada         boolean NN DF=false
motivo_md          text
custo_lancamento_id uuid FK→custo_lancamento
```

### tabela: cotacao_frete
Proposta de frete de um agente de carga. Várias propostas para a mesma rota são comparadas lado a lado pelo total.
```
codigo             text NN UQ          -- FRT-2027-0001
processo_id        uuid FK→processo_importacao
simulacao_id       uuid FK→simulacao_custo
parceiro_id        uuid NN FK→parceiro
modal              text NN CK dom(modal)
origem_id          uuid NN FK→local_logistico
destino_id         uuid NN FK→local_logistico
incoterm_id        uuid FK→incoterm
tipo_conteiner_id  uuid FK→tipo_conteiner
quantidade_conteineres smallint
cbm                numeric(10,3)
peso_kg            numeric(12,2)
frete_valor        numeric(14,2) NN
moeda_id           uuid NN FK→moeda
taxas_origem       jsonb NN DF='[]'    -- [{nome, valor, moeda, base}]
taxas_destino      jsonb NN DF='[]'    -- capatazia, liberação de BL, desconsolidação, ISPS...
total_usd          numeric(14,2)       -- frete + taxas convertidas
armador_id         uuid FK→parceiro
servico            text
transit_time_dias  smallint
com_transbordo     boolean
free_time_dias     smallint
frete_pagamento    text CK dom(tipo_frete_pagamento)
inclui_seguro      boolean NN DF=false
valida_ate         date
recebida_em        date NN
anexo_id           uuid FK→anexo
escolhida          boolean NN DF=false
motivo_escolha     text
IDX (processo_id) · IDX (origem_id, destino_id, recebida_em desc)
```

### tabela: seguro_carga
```
processo_id        uuid NN FK→processo_importacao
seguradora_id      uuid FK→parceiro
contratado_por     text NN CK in ('empresa','fornecedor','agente_carga','trading')
apolice            text
averbacao          text
cobertura          text CK dom(cobertura_seguro)
valor_segurado     numeric(18,2)
moeda_id           uuid FK→moeda
premio             numeric(14,2)
vigencia_inicio    date
vigencia_fim       date
cobre_porta_a_porta boolean
franquia_md        text
anexo_id           uuid FK→anexo
sinistro_aberto    boolean NN DF=false
```

### tabela: transporte_interno
Registro do transporte do porto ao armazém. O frete rodoviário nacional é do Loggi: quando a integração existir, este registro espelha a coleta de lá.
```
processo_id        uuid NN FK→processo_importacao
transportadora_id  uuid FK→parceiro
tipo               text NN CK in ('conteiner_cheio','carga_solta','transito_aduaneiro','aereo_nacional') DF='conteiner_cheio'
origem_id          uuid FK→local_logistico
destino_endereco   text NN
destino_uf_id      uuid FK→uf
coleta_agendada    timestamptz
coleta_realizada   timestamptz
entrega_prevista   timestamptz
entrega_realizada  timestamptz
cte_numero         text
cte_chave          text
valor              numeric(14,2)
placa              text
motorista          text
seguro_transporte  boolean
status             text NN CK dom(status_transporte) DF='a_contratar'
comprovante_anexo_id uuid FK→anexo
observacao         text
```

### tabela: recebimento
Espelho da conferência física. O recebimento é do Estoki: o Comex avisa a chegada prevista por evento e grava aqui o que o Estoki devolver. Enquanto a integração não estiver ligada, a conferência é lançada na tela do Comex (parâmetro `recebimento_modo`).
```
processo_id        uuid NN FK→processo_importacao
transporte_id      uuid FK→transporte_interno
recebido_em        timestamptz
local              text
conferente_id      uuid
lacre_conferido    boolean
lacre_integro      boolean
status             text NN CK dom(status_recebimento) DF='aguardando'
observacao_md      text
fotos_anexo_ids    uuid[] DF='{}'
entrada_estoque_em timestamptz
estoki_recebimento_id uuid             -- chave do recebimento no Estoki
origem             text NN CK in ('manual','estoki') DF='manual'
```

### tabela: recebimento_item
```
recebimento_id     uuid NN FK→recebimento
processo_item_id   uuid NN FK→processo_item
quantidade_esperada numeric(14,3) NN
quantidade_recebida numeric(14,3)
quantidade_avariada numeric(14,3) DF=0
quantidade_fora_especificacao numeric(14,3) DF=0
divergencia        numeric(14,3)       -- gerada
observacao         text
foto_anexo_id      uuid FK→anexo
UQ (recebimento_id, processo_item_id)
```

### tabela: indice_frete
Série histórica de índices públicos de frete, para saber se o momento é caro ou barato para embarcar.
```
codigo             text NN             -- SCFI_SANTOS, CCFI, FBX_GLOBAL, WCI...
data               date NN
valor              numeric(14,2) NN
unidade            text NN             -- USD/TEU, USD/FEU, pontos
rota               text
fonte_id           uuid FK→fonte_dados
UQ (codigo, data)
```

### tabela: escala_navio
Programação pública de navios nos portos de destino, quando o terminal divulga.
```
local_id           uuid NN FK→local_logistico
navio              text NN
viagem             text
armador_bruto      text
imo                text
chegada_prevista   timestamptz
atracacao_prevista timestamptz
atracacao_real     timestamptz
saida_prevista     timestamptz
situacao           text
fonte_id           uuid FK→fonte_dados
coletado_em        timestamptz NN DF=now()
UQ (local_id, navio, viagem)
```
