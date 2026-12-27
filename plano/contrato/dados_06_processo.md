# Modelo de dados 06 — Processo de importação (núcleo do Kanban)

O processo de importação é o cartão do Kanban: uma carga, do planejamento ao encerramento. Um pedido de compra (PO) pode sair em vários processos (embarques parciais) e um processo pode juntar itens de vários pedidos (consolidação). Leia antes `dados_00_convencoes.md`. Legenda em `dados_02_referencia.md`.

## Domínios

### dominio: macrofase
planejar | comprar | produzir | embarcar | transitar | nacionalizar | entregar | encerrar

### dominio: status_processo
rascunho | ativo | pausado | concluido | cancelado

### dominio: saude_processo
verde | amarelo | vermelho | cinza

### dominio: prioridade
baixa | normal | alta | urgente

### dominio: tipo_item_checklist
manual | documento | pagamento | campo_preenchido | aprovacao | automatico | verificacao

### dominio: status_checklist
pendente | feito | dispensado | bloqueado | nao_se_aplica

### dominio: condicao_item_checklist
primeira_compra | recompra | primeira_compra_ou_personalizado | tem_sinal | tem_sinal_com_cambio | saldo_contra_bl | saldo_antes_do_embarque | exige_inspecao | inspecao_reprovada | exige_licenca_antes_do_embarque | tem_bateria

Condição de um item da lista de verificação. O item só entra na lista do processo quando valem, juntos, o modal (`aplica_modais`), a modalidade (`aplica_modalidades`) e a condição (`condicao`). Como cada condição se avalia: `primeira_compra` e `recompra` vêm de `processo_importacao.tipo_compra`; `primeira_compra_ou_personalizado` vale na primeira compra ou quando algum item tem personalização; `tem_sinal` quando algum pedido do processo tem `pct_sinal` maior que zero; `tem_sinal_com_cambio` é `tem_sinal` fora da encomenda; `saldo_contra_bl` quando o saldo existe e o gatilho é `contra_copia_do_bl`, `dias_apos_bl` ou `na_chegada`; `saldo_antes_do_embarque` quando o saldo existe e o gatilho é `antes_do_embarque`, `antes_da_producao` ou `apos_inspecao`; `exige_inspecao` quando algum pedido tem `exige_inspecao`; `inspecao_reprovada` quando há inspeção do processo com situação `reprovada`; `exige_licenca_antes_do_embarque` quando há `licenca` do processo com `bloqueia_embarque`; `tem_bateria` quando algum produto do processo tem `tem_bateria`. As marcas do manual `maritimo` (modais `maritimo_fcl` e `maritimo_lcl`), `conteiner_cheio` (`maritimo_fcl`), `nao_courier` e `courier` são gravadas em `aplica_modais`; `declaracao_propria` (modalidade `direta`) e `encomenda`, em `aplica_modalidades`.

### dominio: papel_no_processo
responsavel | comprador | financeiro | fiscal | observador | despachante | agente_carga | trading | fornecedor | transportadora

### dominio: status_pedido
rascunho | enviado | confirmado | sinal_pago | em_producao | pronto | parcialmente_embarcado | embarcado | concluido | cancelado

### dominio: gatilho_pagamento
na_confirmacao | antes_da_producao | antes_do_embarque | contra_copia_do_bl | dias_apos_bl | na_chegada | apos_inspecao

### dominio: marco_producao
materia_prima_comprada | producao_iniciada | amostra_pre_producao_aprovada | metade_produzida | producao_concluida | embalagem_concluida | pronto_para_inspecao | pronto_para_embarque

### dominio: tipo_ocorrencia
atraso_producao | reprovacao_qualidade | divergencia_documental | rolagem_de_embarque | atraso_de_navio | omissao_de_porto | transbordo_demorado | avaria | falta | extravio | exigencia_fiscal | canal_amarelo | canal_vermelho | canal_cinza | licenca_pendente | demurrage | detention | armazenagem_extra | custo_extra | variacao_cambial | fornecedor_sem_resposta | alteracao_dados_bancarios | bloqueio_do_armador | greve | outro

### dominio: severidade
informativa | baixa | media | alta | critica

### dominio: status_ocorrencia
aberta | em_tratamento | aguardando_terceiro | resolvida | encerrada_sem_solucao

### dominio: status_risco
identificado | em_mitigacao | mitigado | materializado | aceito | nao_se_aplica

### dominio: origem_marco
manual | rastreio | sistema | parceiro | estimativa

## Tabelas

### tabela: kanban_etapa
Colunas do Kanban. Configuráveis pela empresa: criar, renomear, reordenar e desativar. A carga inicial traz as 14 etapas do manual de importação. Cada etapa carrega a orientação do que fazer nela. Etapa criada pela empresa só pode ser desativada sem processo dentro. A etapa que não se aplica a um modal (`aplica_modais`) é pulada: o cartão vai para a próxima que se aplica.
```
codigo             text NN UQ          -- planejamento, cotacao, pedido, sinal, producao, inspecao, embarque, transito, chegada, despacho, liberacao, transporte, recebimento, encerramento
nome               text NN
nome_curto         text
macrofase          text NN CK dom(macrofase)
ordem              smallint NN         -- as do manual entram de 10 em 10 (10 a 140), para caber etapa da empresa entre elas
cor                text
sla_dias           smallint            -- permanência esperada; acima disso o cartão amarela
sla_critico_dias   smallint            -- acima disso o cartão fica vermelho
sla_origem         text NN CK in ('fixo','marco_saida') DF='fixo' -- marco_saida: o prazo do cartão é a data prevista do marco de saída (produção, trânsito)
limite_wip         smallint            -- aviso de excesso de cartões na coluna
aplica_modais      text[] DF='{}'      -- vazio = todos
aplica_modalidades text[] DF='{}'
orientacao_md      text                -- o que fazer, quem faz, armadilhas da etapa
artigo_id          uuid FK→conhecimento_artigo
marco_entrada_codigo text              -- marco gravado ao entrar
marco_saida_codigo text                -- marco gravado ao sair
terminal           boolean NN DF=false -- etapa final (encerramento)
sistema            boolean NN DF=false -- etapa do manual: muda nome, cor, prazo e orientação; não é apagada, desativada nem reordenada
ativo              boolean NN DF=true
UQ (ordem) where ativo
```

### tabela: kanban_etapa_item_modelo
Lista de verificação padrão de cada etapa. Ao entrar na etapa, o processo recebe uma cópia destes itens.
```
etapa_id           uuid NN FK→kanban_etapa
codigo             text NN             -- nome fixo do item dentro da etapa, ex.: sinal_cambio_fechado
ordem              smallint NN
titulo             text NN
ajuda_md           text
tipo               text NN CK dom(tipo_item_checklist) DF='manual'
obrigatorio        boolean NN DF=true  -- trava a saída da etapa
documento_tipo_id  uuid FK→documento_tipo -- quando tipo = documento
campo_referencia   text                -- quando tipo = campo_preenchido (ex.: embarque.bl_master)
verificacao_modelo_id uuid FK→verificacao_modelo
papel_responsavel  text CK dom(papel_no_processo)
prazo_dias_na_etapa smallint
aplica_modais      text[] DF='{}'
aplica_modalidades text[] DF='{}'
condicao           text CK dom(condicao_item_checklist) -- vazio = vale sempre
risco_catalogo_id  uuid FK→risco_catalogo -- risco que este item mitiga
ativo              boolean NN DF=true
UQ (etapa_id, codigo)
```

### tabela: marco_tipo
Catálogo dos marcos (milestones) de uma importação, em português e inglês, na ordem em que acontecem.
```
codigo             text NN UQ          -- pedido_confirmado, sinal_pago, producao_concluida, inspecao_aprovada, carga_entregue_no_porto, embarcado, bl_emitido, saldo_pago, chegada, atracado, descarregado, presenca_de_carga, declaracao_registrada, canal_definido, desembaracado, carga_liberada_pelo_armador, retirada, entregue, vazio_devolvido, conferido, encerrado: a lista completa e a ordem estão na seção 4 do manual
nome               text NN
nome_en            text NN
ordem              smallint NN
etapa_codigo       text NN
vem_do_rastreio    boolean NN DF=false
evento_rastreio_codigo text
obrigatorio        boolean NN DF=true
aplica_modais      text[] DF='{}'
```

### tabela: processo_importacao
O cartão do Kanban. Guarda as partes, a rota, a modalidade, os valores e as datas principais. As datas completas ficam em `processo_marco`.
```
codigo             text NN UQ          -- IMP-2027-0001, gerado por gerar_codigo('IMP')
titulo             text NN             -- ex.: Mochilas escolares — Quanzhou Xinwang
empresa_id         uuid NN FK→empresa  -- adquirente, encomendante ou importadora
modalidade         text NN CK dom(modalidade_importacao)
tipo_compra        text NN CK in ('primeira_compra','recompra') DF='primeira_compra' -- recompra: fornecedor homologado e produto já importado dele
cobertura_cambial  boolean NN DF=true  -- false para amostra ou reposição sem pagamento: não consome o limite do Radar
processo_origem_id uuid FK→processo_importacao -- de qual processo este foi duplicado, ou o primeiro embarque do mesmo pedido
importador_registro_parceiro_id uuid FK→parceiro -- a trading, quando não é importação direta
trading_contrato_id uuid FK→trading_contrato
fornecedor_principal_id uuid FK→fornecedor_exterior
pais_origem_id     uuid NN FK→pais
modal              text NN CK dom(modal)
incoterm_id        uuid NN FK→incoterm
local_incoterm     text
origem_id          uuid FK→local_logistico  -- porto ou aeroporto de embarque
destino_id         uuid FK→local_logistico  -- porto ou aeroporto de descarga
recinto_id         uuid FK→local_logistico  -- onde desembaraça
uf_desembaraco_id  uuid FK→uf
uf_destino_id      uuid FK→uf
beneficio_fiscal_id uuid FK→beneficio_fiscal_uf
despachante_id     uuid FK→parceiro
agente_carga_id    uuid FK→parceiro
seguradora_id      uuid FK→parceiro
transportadora_id  uuid FK→parceiro
etapa_id           uuid NN FK→kanban_etapa
etapa_desde        timestamptz NN DF=now()
ordem_na_coluna    numeric             -- posição do cartão na coluna
status             text NN CK dom(status_processo) DF='rascunho'
saude              text NN CK dom(saude_processo) DF='verde' -- calculada por calcular_saude_processo()
saude_motivos      text[] DF='{}'
prioridade         text NN CK dom(prioridade) DF='normal'
responsavel_id     uuid
moeda_id           uuid NN FK→moeda
valor_mercadoria   numeric(18,2)       -- soma dos itens na condição do incoterm
frete_internacional numeric(18,2)
seguro_internacional numeric(18,2)
valor_cif_usd      numeric(18,2)
taxa_cambio_prevista numeric(14,6)
custo_previsto_brl numeric(18,2)
custo_realizado_brl numeric(18,2)
regime_tributario_id uuid FK→regime_tributario
data_pedido        date
data_necessidade   date                -- quando a mercadoria precisa estar no estoque
data_limite_pedido date                -- calculada pelo planejador de prazos, de trás para frente, pulando a fábrica parada
data_carga_pronta_prevista date
etd                date
eta                date
eta_original       date
data_chegada       date
data_registro_declaracao date
data_desembaraco   date
data_entrega       date
free_time_fim      date                -- menor fim de free time entre os contêineres
dias_atraso_eta    integer             -- eta − eta_original
numero_declaracao  text                -- cópia para busca e para o cartão
canal              text CK in ('verde','amarelo','vermelho','cinza')
bl_principal       text
rfq_id             uuid FK→rfq
simulacao_id       uuid FK→simulacao_custo
consome_radar      boolean NN DF=true  -- gerada pela regra: verdadeiro nas três modalidades quando há cobertura cambial; falso sem cobertura cambial
nivel_risco        smallint            -- maior pontuação entre os riscos abertos
pendencias_abertas smallint NN DF=0    -- itens obrigatórios pendentes na etapa
alertas_abertos    smallint NN DF=0
referencia_interna text
observacao_md      text
motivo_pausa       text
pausado_em         timestamptz         -- preenchido enquanto o status é pausado
dias_pausado       integer NN DF=0     -- soma das pausas; descontada dos prazos de etapa
motivo_cancelamento text
concluido_em       timestamptz
IDX (etapa_id, ordem_na_coluna) · IDX (status) · IDX (eta) · IDX (responsavel_id) · IDX (fornecedor_principal_id) · IDX (free_time_fim)
```

### tabela: processo_participante
Quem acompanha o processo, interno ou externo. Contato externo recebe aviso sem precisar de login.
```
processo_id        uuid NN FK→processo_importacao
usuario_id         uuid
parceiro_contato_id uuid FK→parceiro_contato
fornecedor_contato_id uuid FK→fornecedor_contato
papel              text NN CK dom(papel_no_processo)
recebe_alertas     boolean NN DF=true
tipos_alerta       text[] DF='{}'
CK (exatamente um entre usuario_id, parceiro_contato_id, fornecedor_contato_id)
```

### tabela: processo_etapa_historico
Cada mudança de coluna, com quem moveu e quanto tempo ficou. Base do lead time por etapa.
```
processo_id        uuid NN FK→processo_importacao
de_etapa_id        uuid FK→kanban_etapa
para_etapa_id      uuid NN FK→kanban_etapa
movido_por         uuid
movido_em          timestamptz NN DF=now()
permanencia_horas  numeric(10,1)       -- tempo na etapa anterior
retrocesso         boolean NN DF=false
forcado            boolean NN DF=false -- passou por cima de item obrigatório
justificativa      text                -- obrigatória quando forcado ou retrocesso
origem             text NN CK in ('arrastar','botao','automacao','rastreio','importacao') DF='arrastar'
IDX (processo_id, movido_em)
```

### tabela: processo_checklist_item
Cópia viva da lista de verificação da etapa para um processo. Item obrigatório que ficou pendente quando o cartão avançou por evento físico continua na etapa em que nasceu e trava a próxima saída.
```
processo_id        uuid NN FK→processo_importacao
etapa_id           uuid NN FK→kanban_etapa
modelo_item_id     uuid FK→kanban_etapa_item_modelo
ordem              smallint NN
titulo             text NN
tipo               text NN CK dom(tipo_item_checklist)
obrigatorio        boolean NN
status             text NN CK dom(status_checklist) DF='pendente'
responsavel_id     uuid
papel_responsavel  text CK dom(papel_no_processo)
prazo              date
feito_por          uuid
feito_em           timestamptz
documento_id       uuid FK→processo_documento
anexo_id           uuid FK→anexo
observacao         text
motivo_dispensa    text
codigo             text                -- cópia do código do modelo
UQ (processo_id, etapa_id, modelo_item_id) where modelo_item_id is not null -- voltar e avançar de novo nunca duplica item
IDX (processo_id, etapa_id, ordem) · IDX (prazo) where status='pendente'
```

### tabela: processo_marco
Linha do tempo do processo: previsto, replanejado e realizado de cada marco. Dado digitado por pessoa nunca é sobrescrito pelo rastreio; o rastreio grava em campo próprio e o sistema mostra a divergência.
```
processo_id        uuid NN FK→processo_importacao
marco_tipo_id      uuid NN FK→marco_tipo
previsto_original  timestamptz
previsto_atual     timestamptz
realizado_em       timestamptz
realizado_rastreio_em timestamptz      -- o que a fonte de rastreio informou
origem             text NN CK dom(origem_marco) DF='estimativa'
observacao         text
UQ (processo_id, marco_tipo_id)
```

### tabela: pedido_exterior
Pedido de compra feito ao fornecedor estrangeiro e a proforma que o confirma.
```
codigo             text NN UQ          -- PO-2027-0001
empresa_id         uuid NN FK→empresa
fornecedor_id      uuid NN FK→fornecedor_exterior
contato_id         uuid FK→fornecedor_contato
cotacao_id         uuid FK→cotacao_fornecedor
contrato_id        uuid FK→contrato_fornecedor
data_pedido        date NN
numero_proforma    text
data_proforma      date
proforma_conferida boolean NN DF=false
proforma_divergencias_md text
moeda_id           uuid NN FK→moeda
incoterm_id        uuid NN FK→incoterm
local_incoterm     text
valor_total        numeric(18,2) NN
pct_sinal          numeric(5,2) NN DF=30
gatilho_sinal      text NN CK dom(gatilho_pagamento) DF='na_confirmacao'
gatilho_saldo      text NN CK dom(gatilho_pagamento) DF='contra_copia_do_bl'
dias_apos_bl       smallint
prazo_producao_dias smallint
data_carga_pronta_prometida date
data_carga_pronta_atual date
tolerancia_quantidade_pct numeric(5,2) DF=0
multa_atraso_pct_dia numeric(5,3)
prazo_reclamacao_dias smallint DF=30    -- dias, a contar do recebimento, para reclamar de falta ou defeito; vem do contrato
exige_inspecao     boolean NN DF=true
amostra_de_ouro_id uuid FK→amostra
embalagem_md       text
marcacao_caixas_md text                -- shipping marks
status             text NN CK dom(status_pedido) DF='rascunho'
supply_pedido_compra_id uuid           -- chave do pedido no Supply, se o dono decidir espelhar lá
observacao_md      text
IDX (fornecedor_id, data_pedido desc) · IDX (status)
```

### tabela: pedido_item
```
pedido_id          uuid NN FK→pedido_exterior
ordem              smallint NN
produto_id         uuid FK→produto
descricao          text NN
descricao_en       text NN             -- como vai na proforma e na invoice
referencia_fornecedor text
ncm_id             uuid FK→ncm
hs_fornecedor      text                -- código HS que o fornecedor usa
quantidade         numeric(14,3) NN
unidade_id         uuid NN FK→unidade_medida
preco_unitario     numeric(14,4) NN
valor_total        numeric(18,2)       -- gerada
personalizacao_md  text
especificacao_md   text
unidades_por_caixa integer
caixa_cbm          numeric(8,4)
caixa_peso_bruto_kg numeric(8,2)
peso_liquido_unit_kg numeric(10,4)
quantidade_alocada numeric(14,3) NN DF=0  -- soma em processo_item
quantidade_recebida numeric(14,3) NN DF=0
```

### tabela: processo_item
Itens que viajam neste processo. Cada linha aloca parte ou todo de um item de pedido.
```
processo_id        uuid NN FK→processo_importacao
pedido_item_id     uuid FK→pedido_item
ordem              smallint NN
produto_id         uuid FK→produto
descricao          text NN
descricao_en       text
ncm_id             uuid NN FK→ncm
fabricante_fornecedor_id uuid FK→fornecedor_exterior -- fabricante real, quando difere do exportador
pais_origem_id     uuid FK→pais
quantidade         numeric(14,3) NN
unidade_id         uuid NN FK→unidade_medida
preco_unitario     numeric(14,4) NN
valor_total        numeric(18,2)
caixas             integer
peso_liquido_kg    numeric(14,3)
peso_bruto_kg      numeric(14,3)
cbm                numeric(10,4)
conteiner_id       uuid FK→conteiner
exige_licenca      boolean NN DF=false -- preenchido pelo verificador de conformidade
tem_antidumping    boolean NN DF=false
custo_unit_previsto_brl numeric(14,4)
custo_unit_realizado_brl numeric(14,4)
custo_unit_liquido_previsto_brl numeric(14,4)  -- sem os tributos recuperáveis
custo_unit_liquido_realizado_brl numeric(14,4) -- sem os tributos recuperáveis
preco_nacional_ref_brl numeric(14,4)   -- quanto custa comprar no Brasil
economia_pct       numeric(6,2)        -- gerada, sobre o custo líquido (realizado; na falta, previsto)
quantidade_recebida numeric(14,3)
IDX (processo_id, ordem) · IDX (produto_id) · IDX (pedido_item_id)
```

### tabela: producao_acompanhamento
Registro do andamento da produção informado pelo fornecedor, com foto.
```
pedido_id          uuid NN FK→pedido_exterior
processo_id        uuid FK→processo_importacao
informado_em       date NN
marco              text CK dom(marco_producao)
pct_concluido      numeric(5,2)
descricao          text
data_pronta_informada date            -- nova previsão dada pelo fornecedor
atraso_dias        integer             -- contra a data prometida
fonte              text CK dom(canal_contato)
interacao_id       uuid FK→interacao_fornecedor
registrado_por     uuid
IDX (pedido_id, informado_em desc)
```

### tabela: processo_documento
Documentos do processo, por tipo, com situação e versão. O arquivo fica em `anexo`.
```
processo_id        uuid NN FK→processo_importacao
documento_tipo_id  uuid NN FK→documento_tipo
embarque_id        uuid FK→embarque
pedido_id          uuid FK→pedido_exterior
numero             text
data_emissao       date
emitido_por        text
situacao           text NN CK in ('pendente','solicitado','recebido','em_conferencia','com_divergencia','aprovado','substituido','nao_se_aplica') DF='pendente'
versao             smallint NN DF=1
anexo_id           uuid FK→anexo
original_recebido  boolean NN DF=false
original_recebido_em date
dados_extraidos    jsonb               -- campos lidos do documento, por pessoa ou por IA
extraido_por       text CK in ('pessoa','ia','ia_revisada')
divergencias       jsonb NN DF='[]'    -- resultado da conferência cruzada
conferido_por      uuid
conferido_em       timestamptz
prazo              date
observacao         text
IDX (processo_id, documento_tipo_id) · IDX (situacao)
```

### tabela: conferencia_cruzada
Resultado da auditoria entre pedido, proforma, invoice, packing list, BL, declaração e pagamentos: um registro por campo comparado. O valor pago ao exterior tem de fechar com a invoice e com a declaração; diferença é divergência de gravidade alta.
```
processo_id        uuid NN FK→processo_importacao
executada_em       timestamptz NN DF=now()
executada_por      uuid
campo              text NN             -- quantidade, valor, peso bruto, volumes, NCM, descrição, consignatário, incoterm, porto...
item_ref           text                -- item do pedido, quando o campo é por item
valor_pedido       text
valor_proforma     text
valor_invoice      text
valor_packing      text
valor_bl           text
valor_declaracao   text
valor_pago         text                -- soma dos pagamentos ao exterior do pedido, para o campo valor
confere            boolean NN
tolerancia_aplicada text
gravidade          text CK dom(severidade)
resolvido          boolean NN DF=false
resolucao          text
IDX (processo_id, confere)
```

### tabela: ocorrencia
Tudo o que sai do previsto. Cada ocorrência tem impacto em dias e em dinheiro e, ao encerrar, uma lição.
```
codigo             text NN UQ          -- OCO-2027-0001
processo_id        uuid NN FK→processo_importacao
embarque_id        uuid FK→embarque
tipo               text NN CK dom(tipo_ocorrencia)
severidade         text NN CK dom(severidade) DF='media'
titulo             text NN
descricao_md       text
aberta_em          timestamptz NN DF=now()
detectada_por      text NN CK in ('pessoa','rastreio','regra','parceiro') DF='pessoa'
responsavel_id     uuid
parceiro_id        uuid FK→parceiro    -- quem precisa agir
impacto_dias       integer
impacto_custo_brl  numeric(14,2)
status             text NN CK dom(status_ocorrencia) DF='aberta'
plano_acao_md      text
prazo_solucao      date
solucao_md         text
causa_raiz         text
encerrada_em       timestamptz
risco_catalogo_id  uuid FK→risco_catalogo -- risco que se materializou
IDX (processo_id) · IDX (status, severidade)
```

### tabela: processo_risco
Registro de riscos de um processo. Nasce da biblioteca de riscos conforme modal, modalidade, produto e fornecedor.
```
processo_id        uuid NN FK→processo_importacao
risco_catalogo_id  uuid NN FK→risco_catalogo
probabilidade      smallint NN CK 1..5
impacto            smallint NN CK 1..5
pontuacao          smallint            -- gerada: probabilidade × impacto
motivo_md          text                -- por que entrou neste processo
mitigacao_md       text
responsavel_id     uuid
status             text NN CK dom(status_risco) DF='identificado'
ocorrencia_id      uuid FK→ocorrencia
revisado_em        timestamptz
UQ (processo_id, risco_catalogo_id)
```

### tabela: reclamacao_fornecedor
Pleito contra o fornecedor por qualidade, falta ou atraso, com o acordo obtido.
```
codigo             text NN UQ          -- REC-2027-0001
processo_id        uuid NN FK→processo_importacao
pedido_id          uuid FK→pedido_exterior
fornecedor_id      uuid NN FK→fornecedor_exterior
ocorrencia_id      uuid FK→ocorrencia
motivo             text NN CK in ('qualidade','falta','atraso','divergencia_especificacao','embalagem','documento','outro')
descricao_md       text NN
quantidade_afetada numeric(14,3)
valor_pleiteado    numeric(14,2)
moeda_id           uuid FK→moeda
aberta_em          date NN
status             text NN CK in ('aberta','em_negociacao','acordo','recusada','encerrada') DF='aberta'
acordo_tipo        text CK in ('reembolso','desconto_proximo_pedido','reposicao','credito','nenhum')
valor_acordado     numeric(14,2)
acordo_cumprido    boolean
encerrada_em       date
```
