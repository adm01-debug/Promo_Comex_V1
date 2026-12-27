# Modelo de dados 05 — Fornecedores no exterior e compra

Cadastro de fornecedores estrangeiros, verificação de quem é fábrica, listas de busca, pedidos de cotação, comparação de propostas, amostras, inspeções e contratos. Leia antes `dados_00_convencoes.md`. Legenda em `dados_02_referencia.md`.

## Domínios

### dominio: tipo_declarado_fornecedor
fabrica | trading | fabrica_com_trading | agente | nao_informado

### dominio: status_fornecedor
prospecto | em_avaliacao | aprovado | homologado | em_observacao | bloqueado | inativo

### dominio: origem_fornecedor
inteligencia_embarques | anatel | marketplace | feira | indicacao | busca_web | contato_recebido

### dominio: plataforma_fornecedor
alibaba | made_in_china | global_sources | dhgate | hktdc | sourcing_hktdc | c1688 | chinagoods | indiamart | tradeindia | site_proprio | linkedin | outro

-- os seis primeiros e o chinagoods sao plataformas chinesas de busca de fornecedor; hktdc e sourcing_hktdc sao duas portas do mesmo conselho de Hong Kong e por isso aparecem separadas

### dominio: canal_contato
email | whatsapp | wechat | alibaba_chat | telefone | video_chamada | presencial | plataforma

### dominio: resposta_checklist
ok | alerta | reprovado | nao_se_aplica | pendente

### dominio: status_rfq
rascunho | enviado | em_resposta | em_comparacao | concluido | cancelado

### dominio: status_convite
pendente | enviado | visualizado | respondido | recusou | sem_resposta

### dominio: status_cotacao
recebida | em_analise | finalista | aprovada | rejeitada | expirada

### dominio: tipo_amostra
inicial | contraprova | pre_producao | amostra_de_ouro | producao | personalizada

### dominio: status_amostra
solicitada | paga | em_producao | enviada | em_transito | retida_alfandega | recebida | avaliada | cancelada

### dominio: resultado_avaliacao
aprovada | aprovada_com_ressalva | reprovada | pendente

### dominio: tipo_inspecao
auditoria_fabrica | inicial_de_producao | durante_producao | pre_embarque | supervisao_carregamento | teste_laboratorio

### dominio: status_inspecao
a_agendar | agendada | realizada | relatorio_recebido | aprovada | aprovada_condicional | reprovada | cancelada

### dominio: tipo_contrato_fornecedor
pedido_contrato | confidencialidade_nnn | molde_ferramental | exclusividade | qualidade | geral

### dominio: finalidade_mensagem
primeiro_contato | pedido_cotacao | cobranca_resposta | pedido_amostra | negociacao | confirmacao_pedido | confirmacao_dados_bancarios | acompanhamento_producao | reclamacao_qualidade | cobranca_prazo | agendamento_inspecao | pedido_documentos

## Tabelas

### tabela: fornecedor_exterior
Cadastro mestre de empresas estrangeiras: as que vendem para os importadores nacionais e as candidatas a vender para nós.
```
codigo             text NN UQ          -- FOR-000123
nome_en            text NN             -- razão social em inglês como consta em documento
nome_local         text                -- razão social em chinês ou no idioma local
nome_curto         text
tipo_declarado     text NN CK dom(tipo_declarado_fornecedor) DF='nao_informado'
classe             text NN CK dom(classe_fornecedor) DF='indefinido'
classe_pontuacao   smallint NN DF=0    -- soma dos pesos das evidências
classe_revisada_por uuid
classe_revisada_em timestamptz
pais_id            uuid NN FK→pais
provincia          text
cidade             text
endereco           text
endereco_fabrica   text                -- quando difere do escritório
codigo_registro    text                -- código de crédito social unificado (China), IEC/GSTIN (Índia)
data_fundacao      date
capital_registrado text
escopo_registrado  text                -- atividade no registro empresarial
funcionarios       integer
capacidade_mensal  text                -- capacidade declarada por mês, com a unidade
area_m2            integer
faturamento_declarado text
mercados           text[] DF='{}'
certificacoes      text[] DF='{}'
produtos_principais text[] DF='{}'
categorias         text[] DF='{}'
site               text
email_geral        text
telefone           text
grupo_id           uuid FK→fornecedor_exterior -- controladora ou empresa-irmã
singu_fornecedor_id uuid               -- chave no Singu, se o dono decidir espelhar o cadastro lá
status             text NN CK dom(status_fornecedor) DF='prospecto'
origem             text NN CK dom(origem_fornecedor)
origem_detalhe     text
exporta_direto     boolean             -- tem registro de exportador próprio
porto_embarque_id  uuid FK→local_logistico
incoterm_usual     text
moq_usual          text
prazo_producao_dias smallint
condicao_pagamento_usual text
aceita_inspecao_terceiro boolean
aceita_trade_assurance boolean
tem_conta_verificada boolean NN DF=false -- espelho mantido por gatilho: há conta bancária ativa e verificada; não revela a conta
sancao_triado_em   timestamptz         -- última triagem em listas de sanções
sancao_resultado   text NN CK in ('nao_triado','limpo','achado') DF='nao_triado' -- só o conector de sanções grava
nota_geral         numeric(3,1)
motivo_bloqueio    text
observacao_md      text
busca              tsvector
IDX (classe) · IDX (status) · IDX (pais_id, cidade) · IDX gin (busca) · IDX gin (nome_en gin_trgm_ops)
```

### tabela: fornecedor_contato
```
fornecedor_id      uuid NN FK→fornecedor_exterior
nome               text NN
cargo              text
email              text
telefone           text
whatsapp           text
wechat_id          text
plataforma_id      text                -- usuário no Alibaba, Made-in-China
idioma             text DF='en'
fuso_horario       text DF='Asia/Shanghai'
principal          boolean NN DF=false
ativo              boolean NN DF=true
observacao         text
```

### tabela: fornecedor_perfil_plataforma
O perfil do fornecedor em cada marketplace, com o que o site declara e o que foi auditado.
```
fornecedor_id      uuid NN FK→fornecedor_exterior
plataforma         text NN CK dom(plataforma_fornecedor)
url                text NN
id_externo         text
tipo_empresa_declarado text
auditada           boolean NN DF=false
auditora           text                -- SGS, Bureau Veritas, TÜV Rheinland, CTI
selos              text[] DF='{}'
anos_na_plataforma smallint
tempo_resposta_h   numeric(5,1)
nota               numeric(3,1)
funcionarios       integer
area_m2            integer
dados              jsonb NN DF='{}'
relatorio_auditoria_anexo_id uuid FK→anexo
coletado_em        date NN
UQ (fornecedor_id, plataforma)
```

### tabela: fornecedor_certificacao
```
fornecedor_id      uuid NN FK→fornecedor_exterior
tipo               text NN             -- licenca_comercial, registro_exportador, BSCI, SEDEX_SMETA, ISO_9001, ISO_14001, FSC, relatorio_auditoria, laudo_produto
numero             text
emissor            text
emitido_em         date
valido_ate         date
verificado         boolean NN DF=false
verificado_como    text                -- consulta no site do emissor, documento com carimbo
anexo_id           uuid FK→anexo
IDX (valido_ate)
```

### tabela: fornecedor_dado_bancario
Conta para pagamento, de fornecedor estrangeiro ou de parceiro pago por remessa ao exterior (inspetora, laboratório). Cada alteração é uma linha nova: a anterior fica inativa e a nova aponta para ela em `substitui_id`. Qualquer inclusão ou alteração gera alerta crítico e bloqueia pagamento até nova verificação por outro canal: é a defesa contra o golpe da troca de conta por e-mail. O comprador propõe a conta pela função `propor_dado_bancario` e não a lê de volta; quem verifica é financeiro ou administrador diferente de quem incluiu ou alterou. Leitura só pela função `fornecedor_dado_bancario_ler`.
```
fornecedor_id      uuid FK→fornecedor_exterior
parceiro_id        uuid FK→parceiro    -- conta de parceiro pago por remessa ao exterior
beneficiario       text NN
beneficiario_confere_razao_social boolean NN -- o titular da conta é a mesma empresa do contrato
banco              text NN
swift              text NN
pais_banco_id      uuid NN FK→pais
conta              text NN             -- guardar cifrada
moeda_id           uuid NN FK→moeda
endereco_banco     text
verificado         boolean NN DF=false
verificado_por     uuid
verificado_em      timestamptz
metodo_verificacao text                -- video_chamada, documento_carimbado, ligacao_numero_conhecido
anexo_id           uuid FK→anexo       -- carta bancária ou proforma carimbada
ativo              boolean NN DF=true
substitui_id       uuid FK→fornecedor_dado_bancario
alterado_por       uuid NN             -- quem incluiu ou alterou esta linha; não pode ser quem verifica
excecao_titular_por uuid               -- diretor que aceitou, por escrito, titular diferente da razão social
excecao_titular_motivo text
CK (exatamente um entre fornecedor_id e parceiro_id)
```

### tabela: verificacao_modelo
Modelos de lista de verificação reutilizáveis: diligência de fornecedor, conferência de proforma, conferência de rascunho de BL, primeira importação.
```
codigo             text NN UQ
nome               text NN
finalidade         text NN CK in ('due_diligence_fornecedor','conferencia_proforma','conferencia_invoice_packing','conferencia_bl','pre_embarque','primeira_importacao','recebimento','encerramento','outro')
descricao_md       text
pontuacao_minima   smallint
ativo              boolean NN DF=true
versao             smallint NN DF=1
```

### tabela: verificacao_modelo_item
```
modelo_id          uuid NN FK→verificacao_modelo
ordem              smallint NN
grupo              text
pergunta           text NN
ajuda_md           text                -- como conferir e onde
peso               smallint NN DF=1
critico            boolean NN DF=false -- reprovação aqui reprova o conjunto
exige_evidencia    boolean NN DF=false
risco_catalogo_id  uuid FK→risco_catalogo
```

### tabela: verificacao_execucao
Uma aplicação de um modelo a um fornecedor, pedido, embarque ou processo.
```
modelo_id          uuid NN FK→verificacao_modelo
entidade_tipo      text NN
entidade_id        uuid NN
status             text NN CK in ('em_andamento','concluida','reprovada','cancelada') DF='em_andamento'
pontuacao          smallint
pontuacao_maxima   smallint
parecer_md         text
responsavel_id     uuid
concluida_em       timestamptz
IDX (entidade_tipo, entidade_id)
```

### tabela: verificacao_execucao_item
```
execucao_id        uuid NN FK→verificacao_execucao
modelo_item_id     uuid NN FK→verificacao_modelo_item
resposta           text NN CK dom(resposta_checklist) DF='pendente'
observacao         text
anexo_id           uuid FK→anexo
respondido_por     uuid
respondido_em      timestamptz
UQ (execucao_id, modelo_item_id)
```

### tabela: fornecedor_avaliacao
Nota do fornecedor depois de cada processo. Alimenta o placar de fornecedores.
```
fornecedor_id      uuid NN FK→fornecedor_exterior
processo_id        uuid FK→processo_importacao
nota_qualidade     smallint CK 1..5
nota_prazo         smallint CK 1..5
nota_comunicacao   smallint CK 1..5
nota_preco         smallint CK 1..5
nota_documentos    smallint CK 1..5
nota_flexibilidade smallint CK 1..5
compraria_de_novo  boolean
comentario         text
avaliado_por       uuid NN
```

### tabela: fornecedor_oferta
Produtos que um fornecedor oferece, com preço e pedido mínimo de vitrine ou de cotação.
```
fornecedor_id      uuid NN FK→fornecedor_exterior
produto_id         uuid FK→produto
descricao          text NN
referencia_fornecedor text
tipo_produto       text
preco_min          numeric(14,4)
preco_max          numeric(14,4)
moeda_id           uuid FK→moeda
moq                integer
unidade_id         uuid FK→unidade_medida
prazo_producao_dias smallint
url                text
foto_url           text
origem             text NN CK in ('vitrine','cotacao','catalogo','feira')
coletado_em        date NN
IDX (fornecedor_id) · IDX (produto_id)
```

### tabela: lista_sourcing
Uma coleta de candidatos feita em um marketplace ou em outra fonte, como a lista de 100 fábricas auditadas de mochila.
```
nome               text NN
produto_buscado    text NN
produto_id         uuid FK→produto
plataforma         text NN CK dom(plataforma_fornecedor)
criterios_md       text                -- filtros usados na coleta
url_busca          text
coletada_em        date NN
total_na_fonte     integer             -- quantos existiam (ex.: 252)
total_coletado     integer
limites_md         text                -- o que o dado não garante
anexo_id           uuid FK→anexo       -- arquivo de origem
responsavel_id     uuid
```

### tabela: lista_sourcing_item
```
lista_id           uuid NN FK→lista_sourcing
posicao            integer
nome_bruto         text NN
fornecedor_id      uuid FK→fornecedor_exterior
url_perfil         text
funcionarios       integer
area_m2            integer
anos_plataforma    smallint
auditora           text
selos              text[] DF='{}'
tempo_resposta_h   numeric(5,1)
menor_preco_usd    numeric(14,4)
menor_moq          integer
exemplos           jsonb NN DF='[]'    -- [{produto, tipo, preco_min, preco_max, moq}]
tem_trading_no_nome boolean NN DF=false
status             text NN CK in ('novo','em_analise','promovido','descartado') DF='novo'
motivo             text
IDX (lista_id, posicao)
```

### tabela: busca_plataforma
Cada busca de fornecedor feita pelo sistema em uma plataforma de venda, com o resultado de cada passo. É o que permite responder "o que já buscamos, quando, em qual plataforma e o que achamos".
```
codigo             text NN UQ          -- BSP-000123
plataforma         text NN CK dom(plataforma_fornecedor)
termo              text NN             -- o termo como foi digitado
termo_normalizado  text NN             -- sem acento, minúsculo; é a chave da reutilização descrita em 2.1
filtros            jsonb NN DF='{}'    -- categoria, auditoria, faixa de preço, pedido mínimo
url_busca          text                -- endereço aberto para a pessoa completar o que não foi possível ler
estado             text NN CK in ('enfileirada','buscando','lendo','concluida','concluida_com_avisos','falhou','bloqueada_por_termos','cancelada') DF='enfileirada'
execucao_id        uuid FK→fonte_execucao
buscado_por_id     uuid                -- nulo quando veio de rotina
lista_id           uuid FK→lista_sourcing   -- lista gerada por esta busca
itens_encontrados  integer NN DF=0
itens_lidos        integer NN DF=0
duracao_ms        integer
motivo_falha_md   text
termos_uso_md      text                -- o que os termos da plataforma permitem, copiado de fonte_dados
executada_em       timestamptz NN DF=now()
concluida_em       timestamptz
IDX (plataforma, termo_normalizado), IDX (executada_em)
```

### tabela: busca_plataforma_passo
Um passo da busca: abrir a página, ler a lista, abrir o perfil. Guarda o que deu errado em cada um.
```
busca_id           uuid NN FK→busca_plataforma
ordem              smallint NN
etapa              text NN CK in ('abrir','buscar','listar','paginar','ler_perfil','encerrar')
url                text
situacao           text NN CK in ('ok','nao_encontrado','bloqueio_do_site','fora_do_padrao','erro') DF='ok'
http_status        smallint
itens_vistos       integer NN DF=0
duracao_ms        integer
detalhe_md        text                -- o que a leitura viu: seletor quebrado, captcha, página vazia
IDX (busca_id, ordem)
```

### tabela: marketplace_catalogo
O catálogo de leitura de cada plataforma: endereço, como o site se organiza e quando a leitura foi conferida. É a configuração que permite ler sem código novo quando o site muda.
```
plataforma         text NN UQ CK dom(plataforma_fornecedor)
nome               text NN
pais               text NN DF='CN'
url_base           text NN
idiomas            text[] NN DF='{en}'
url_busca_padrao   text                -- com {termo}, {pagina} e {filtros}
parametros         jsonb NN DF='{}'    -- categoria, auditoria, ordenação, itens por página
seletores          jsonb NN DF='{}'    -- {lista, item, nome, url_perfil, preco, moq, ...}
paginas_por_busca  smallint NN DF=5    -- limite por busca, para não parecer varredura do site
intervalo_ms       integer NN DF=3000  -- espera entre requisições
respeita_robots    boolean NN DF=true
termos_uso_md      text
modo               text NN CK in ('manual','leitura_publica','api_parceiro','nao_liberado') DF='manual'
api_url            text                -- quando existir API de parceiro
api_variavel_segredo text
liberado_por_id    uuid                -- quem liberou o modo, decisão do dono registrada
liberado_em        timestamptz
nota_liberacao_md  text                -- motivo e base da decisão
conferido_em       date                -- último teste de leitura
conferido_estado   text CK in ('ok','seletor_quebrado','bloqueio','nao_verificado')
```
### tabela: rfq
Pedido de cotação enviado a vários fornecedores para os mesmos itens.
```
codigo             text NN UQ          -- RFQ-2027-0001
titulo             text NN
descricao_md       text
empresa_id         uuid FK→empresa
incoterm_id        uuid FK→incoterm
porto_embarque_id  uuid FK→local_logistico
destino_id         uuid FK→local_logistico
moeda_id           uuid NN FK→moeda
prazo_resposta     date
prazo_entrega_desejado date
exige_amostra      boolean NN DF=true
exige_inspecao     boolean NN DF=true
condicao_pagamento_desejada text
status             text NN CK dom(status_rfq) DF='rascunho'
responsavel_id     uuid
cotacao_vencedora_id uuid FK→cotacao_fornecedor
decisao_md         text                -- por que essa venceu
processo_id        uuid FK→processo_importacao -- processo aberto a partir da cotação
```

### tabela: rfq_item
```
rfq_id             uuid NN FK→rfq
ordem              smallint NN
produto_id         uuid FK→produto
descricao          text NN
especificacao_md   text NN
quantidades        integer[] NN        -- faixas para cotar (ex.: 500, 1000, 3000)
preco_alvo         numeric(14,4)
personalizacao_md  text                -- técnica de gravação, cores, posição
embalagem_md       text
norma_exigida      text                -- certificação que o item precisa atender
foto_referencia_anexo_id uuid FK→anexo
```

### tabela: rfq_convite
```
rfq_id             uuid NN FK→rfq
fornecedor_id      uuid NN FK→fornecedor_exterior
contato_id         uuid FK→fornecedor_contato
canal              text NN CK dom(canal_contato)
modelo_mensagem_id uuid FK→modelo_mensagem
enviado_em         timestamptz
status             text NN CK dom(status_convite) DF='pendente'
link_publico_id    uuid FK→link_publico -- link de resposta sem login, um por fornecedor convidado
lembretes_enviados smallint NN DF=0
ultimo_lembrete_em timestamptz
motivo_recusa      text
UQ (rfq_id, fornecedor_id)
```

### tabela: cotacao_fornecedor
Proposta de um fornecedor para um pedido de cotação.
```
rfq_id             uuid NN FK→rfq
fornecedor_id      uuid NN FK→fornecedor_exterior
recebida_em        timestamptz NN
valida_ate         date
moeda_id           uuid NN FK→moeda
incoterm_id        uuid FK→incoterm
porto_embarque_id  uuid FK→local_logistico
prazo_producao_dias smallint
prazo_amostra_dias smallint
condicao_pagamento text
pct_sinal          numeric(5,2)
custo_molde        numeric(14,2)
custo_amostra      numeric(14,2)
amostra_reembolsavel boolean
garantia_md        text
observacao_md      text
anexo_id           uuid FK→anexo
origem_resposta    text NN CK in ('link_publico','digitada','lida_por_ia','importada')
status             text NN CK dom(status_cotacao) DF='recebida'
pontuacao          numeric(5,2)        -- nota ponderada do comparador
UQ (rfq_id, fornecedor_id, recebida_em)
```

### tabela: cotacao_fornecedor_item
```
cotacao_id         uuid NN FK→cotacao_fornecedor
rfq_item_id        uuid NN FK→rfq_item
quantidade         integer NN
preco_unitario     numeric(14,4) NN
moq                integer
material_ofertado  text
unidades_por_caixa integer
caixa_comprimento_cm numeric(8,2)
caixa_largura_cm   numeric(8,2)
caixa_altura_cm    numeric(8,2)
caixa_peso_bruto_kg numeric(8,2)
desvio_especificacao_md text           -- o que o fornecedor mudou em relação ao pedido
custo_nacionalizado_unit_brl numeric(14,4) -- preenchido pelo simulador
UQ (cotacao_id, rfq_item_id, quantidade)
```

### tabela: amostra
```
codigo             text NN UQ          -- AMO-2027-0001
fornecedor_id      uuid NN FK→fornecedor_exterior
produto_id         uuid FK→produto
rfq_id             uuid FK→rfq
cotacao_id         uuid FK→cotacao_fornecedor
processo_id        uuid FK→processo_importacao
tipo               text NN CK dom(tipo_amostra)
quantidade         integer NN DF=1
custo              numeric(12,2)
custo_frete        numeric(12,2)
moeda_id           uuid FK→moeda
reembolsavel       boolean
courier_parceiro_id uuid FK→parceiro
codigo_rastreio    text
valor_declarado_usd numeric(12,2)
tributos_pagos_brl numeric(12,2)
solicitada_em      date NN
enviada_em         date
recebida_em        date
status             text NN CK dom(status_amostra) DF='solicitada'
resultado          text NN CK dom(resultado_avaliacao) DF='pendente'
avaliacao          jsonb NN DF='{}'    -- critério → nota e observação
avaliacao_md       text
avaliada_por       uuid
avaliada_em        timestamptz
guardada_em        text                -- onde a amostra de ouro está fisicamente
lacrada_e_assinada boolean NN DF=false -- contraprova assinada pelas duas partes
IDX (fornecedor_id) · IDX (status)
```

### tabela: interacao_fornecedor
Histórico de conversa com o fornecedor, em qualquer canal. É a memória da negociação.
```
fornecedor_id      uuid NN FK→fornecedor_exterior
contato_id         uuid FK→fornecedor_contato
canal              text NN CK dom(canal_contato)
direcao            text NN CK in ('enviada','recebida','interna')
assunto            text
resumo             text NN
texto              text
ocorrida_em        timestamptz NN DF=now()
entidade_tipo      text                -- rfq, cotacao, pedido, processo, amostra
entidade_id        uuid
compromisso_assumido text              -- o que o fornecedor prometeu
proxima_acao       text
proxima_acao_em    date
usuario_id         uuid
proxima_acao_feita_em timestamptz      -- vazio e vencida = aparece em vw_minhas_pendencias
IDX (fornecedor_id, ocorrida_em desc) · IDX (proxima_acao_em) where proxima_acao_em is not null
```

### tabela: modelo_mensagem
Textos prontos para falar com fornecedor, em inglês e chinês, com variáveis.
```
codigo             text NN UQ
nome               text NN
finalidade         text NN CK dom(finalidade_mensagem)
idioma             text NN CK in ('en','zh','pt','es')
assunto            text
corpo              text NN             -- usa {{variavel}}
variaveis          text[] NN DF='{}'
orientacao_md      text                -- quando usar, o que nunca dizer
ativo              boolean NN DF=true
```

### tabela: inspecao
```
codigo             text NN UQ          -- INS-2027-0001
processo_id        uuid FK→processo_importacao
pedido_id          uuid FK→pedido_exterior
fornecedor_id      uuid NN FK→fornecedor_exterior
tipo               text NN CK dom(tipo_inspecao)
parceiro_id        uuid FK→parceiro
data_agendada      date
data_realizada     date
local              text
aql_nivel_inspecao text DF='II'
aql_critico        numeric(4,2) DF=0
aql_maior          numeric(4,2) DF=2.5
aql_menor          numeric(4,2) DF=4.0
tamanho_lote       integer
tamanho_amostra    integer             -- calculado pela tabela de amostragem
aceite_maior       integer
aceite_menor       integer
defeitos_criticos  integer
defeitos_maiores   integer
defeitos_menores   integer
pct_produzido      numeric(5,2)
pct_embalado       numeric(5,2)
status             text NN CK dom(status_inspecao) DF='a_agendar'
custo              numeric(12,2)
moeda_id           uuid FK→moeda
relatorio_anexo_id uuid FK→anexo
parecer_md         text
acao_corretiva_md  text
reinspecao_de_id   uuid FK→inspecao
libera_embarque    boolean             -- decisão final de quem aprovou
decidido_por       uuid
decidido_em        timestamptz
excecao_agendamento_md text            -- por que foi agendada com menos de 80% embalado
```

### tabela: inspecao_item
```
inspecao_id        uuid NN FK→inspecao
ordem              smallint NN
grupo              text                -- quantidade, embalagem, marcação, aparência, função, medidas, teste
criterio           text NN
especificado       text
encontrado         text
resultado          text NN CK dom(resposta_checklist) DF='pendente'
gravidade          text CK in ('critico','maior','menor')
foto_anexo_id      uuid FK→anexo
```

### tabela: contrato_fornecedor
```
fornecedor_id      uuid NN FK→fornecedor_exterior
tipo               text NN CK dom(tipo_contrato_fornecedor)
numero             text
titulo             text NN
assinado_em        date
vigencia_fim       date
idiomas            text[] DF='{en}'
lei_aplicavel      text
foro               text
multa_atraso_pct_dia numeric(5,3)
multa_atraso_teto_pct numeric(5,2)
tolerancia_quantidade_pct numeric(5,2)
garantia_meses     smallint
clausulas_md       text
tem_carimbo_empresa boolean NN DF=false
assinado_por       text
anexo_id           uuid FK→anexo
```
