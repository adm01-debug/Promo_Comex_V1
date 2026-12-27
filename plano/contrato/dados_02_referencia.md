# Modelo de dados 02 — Tabelas de referência

Tabelas que quase não mudam e que dão ao sistema o conhecimento do setor: países, moedas, portos, NCM, tributos, exigências, defesa comercial, benefícios estaduais, tipos de documento e categorias de custo. Leia antes `dados_00_convencoes.md`.

Legenda das colunas: `NN` obrigatória · `UQ` única · `FK→t` chave estrangeira para `t(id)` · `DF=x` valor padrão · `CK dom(x)` valor restrito ao domínio `x` · `IDX` criar índice. Toda tabela recebe as colunas padrão `[PADRAO]` definidas nas convenções, salvo indicação `[SEM PADRAO]`.

## Domínios

### dominio: tipo_local_logistico
porto | aeroporto | terminal | porto_seco | clia | armazem | fabrica | cidade

### dominio: modal
maritimo_fcl | maritimo_lcl | aereo | courier | rodoviario

### dominio: esfera_tributo
federal | estadual | setorial

### dominio: tipo_aliquota
ad_valorem | especifica | mista

### dominio: tipo_exigencia
li | lpco | homologacao | certificacao | registro | rotulagem | laudo | cadastro

### dominio: momento_exigencia
antes_do_pedido | antes_do_embarque | antes_do_registro | no_despacho | apos_desembaraco

### dominio: tipo_medida_defesa
antidumping | compensatoria | salvaguarda | elevacao_temporaria_ii

### dominio: tipo_beneficio_fiscal
diferimento | credito_presumido | reducao_base | diferimento_com_credito | isencao | financiamento | quitacao_com_precatorio

### dominio: publico_beneficio
trading_no_estado | filial_propria_no_estado | filial_ou_trading_no_estado | qualquer_importador | industria

### dominio: grupo_custo
mercadoria | origem | frete_internacional | seguro | porto_destino | aduana | tributos | servicos | transporte_interno | financeiro | qualidade | extras

### dominio: base_rateio
valor | peso | volume | quantidade | manual

### dominio: emissor_documento
fornecedor | agente_carga | armador | despachante | trading | banco | seguradora | inspetora | orgao_publico | empresa | transportadora

## Tabelas

### tabela: pais
Países, com os códigos usados nos documentos e na declaração de importação.
```
codigo_iso2        text NN UQ          -- CN, IN, BR
codigo_iso3        text NN UQ          -- CHN
codigo_bacen       text                -- código de país do Banco Central/Siscomex
nome_pt            text NN
nome_en            text NN
nome_local         text                -- 中国
acordo_preferencial boolean NN DF=false -- há preferência tarifária com o Brasil
observacao         text
ativo              boolean NN DF=true
```

### tabela: uf
Unidades da federação.
```
sigla              text NN UQ          -- SP
nome               text NN
regiao             text NN
codigo_ibge        text NN UQ
```

### tabela: moeda
```
codigo             text NN UQ          -- USD, CNY, INR, EUR, BRL
nome               text NN
simbolo            text
codigo_bcb         text                -- código da moeda na PTAX
casas_decimais     smallint NN DF=2
ativo              boolean NN DF=true
```

### tabela: cotacao_moeda
Taxa diária de cada moeda contra o real. Alimentada pelo conector da PTAX.
```
moeda_id           uuid NN FK→moeda
data               date NN
taxa_compra        numeric(14,6) NN
taxa_venda         numeric(14,6) NN
tipo_boletim       text NN DF='fechamento'
fonte              text NN DF='bcb_ptax'
UQ (moeda_id, data, fonte, tipo_boletim) · IDX (data desc)
```

### tabela: incoterm
Incoterms 2020 com a divisão de responsabilidades, usada nas dicas e no simulador.
```
codigo             text NN UQ          -- EXW, FCA, FOB, CFR, CIF, CPT, CIP, DAP, DPU, DDP
nome               text NN
versao             text NN DF='2020'
so_aquaviario      boolean NN DF=false
frete_por_conta    text NN CK in ('vendedor','comprador')
seguro_por_conta   text NN CK in ('vendedor','comprador','nenhum_obrigado')
desembaraco_exportacao text NN CK in ('vendedor','comprador')
transferencia_risco text NN         -- onde o risco passa ao comprador
responsabilidades  jsonb NN DF='{}'    -- matriz etapa → quem paga
recomendado        boolean NN DF=false -- FOB e FCA marcados como recomendados para iniciantes
orientacao_md      text                -- quando usar, armadilhas
ordem              smallint
```

### tabela: unidade_medida
```
codigo             text NN UQ          -- UN, KG, M3, CX, PAR, DZ
nome               text NN
tipo               text NN CK in ('quantidade','peso','volume','comprimento')
codigo_siscomex    text                -- unidade estatística/comercializada
fator_para_base    numeric(18,8)       -- conversão para a base do tipo
```

### tabela: local_logistico
Portos, aeroportos, terminais, portos secos e cidades de origem. Um terminal aponta para o porto pai.
```
tipo               text NN CK dom(tipo_local_logistico)
unlocode           text UQ             -- CNNGB, BRSSZ
nome               text NN
nome_alternativos  text[] DF='{}'      -- como aparece em BL e bases de embarque
cidade             text
uf_id              uuid FK→uf
pais_id            uuid NN FK→pais
pai_id             uuid FK→local_logistico
operador           text                -- BTP, Santos Brasil, TCP, Portonave
codigo_urf         text                -- unidade da Receita Federal
codigo_recinto     text                -- recinto alfandegado
latitude           numeric(9,6)
longitude          numeric(9,6)
site               text
url_programacao_navios text            -- página pública de escalas
recebe_asia_direto boolean
observacao         text
ativo              boolean NN DF=true
IDX (pais_id, tipo) · IDX gin (nome_alternativos)
```

### tabela: tipo_conteiner
```
codigo             text NN UQ          -- 20DV, 40DV, 40HC, 40RF, LCL
descricao          text NN
volume_util_m3     numeric(6,2)
carga_max_kg       numeric(8,0)
tara_kg            numeric(8,0)
comprimento_int_m  numeric(5,2)
largura_int_m      numeric(5,2)
altura_int_m       numeric(5,2)
teu                numeric(3,1)
```

### tabela: rota_logistica
Tempo de trânsito típico entre origem e destino, por modal. Base do simulador de prazos.
```
origem_id          uuid NN FK→local_logistico
destino_id         uuid NN FK→local_logistico
modal              text NN CK dom(modal)
transit_min_dias   smallint
transit_tipico_dias smallint NN
transit_max_dias   smallint
com_transbordo     boolean
armador_parceiro_id uuid FK→parceiro
servico            text                -- nome do serviço/joint service
frequencia         text
fonte_url          text
conferido_em       date
UQ (origem_id, destino_id, modal, armador_parceiro_id, servico)
```

### tabela: tarifa_local
Tarifas públicas de terminais e recintos, para estimar custo no destino.
```
local_id           uuid NN FK→local_logistico
servico            text NN             -- armazenagem, capatazia, escaneamento, posicionamento, pesagem, liberacao
base               text NN CK in ('pct_cif','por_conteiner','por_tonelada','por_m3','fixo')
valor              numeric(14,4) NN
moeda_id           uuid NN FK→moeda
periodo_dias       smallint            -- tamanho do período de armazenagem
ordem_periodo      smallint            -- 1º período, 2º período...
minimo             numeric(14,2)
tipo_conteiner_id  uuid FK→tipo_conteiner
vigencia_inicio    date NN
vigencia_fim       date
fonte_url          text
conferido_em       date
IDX (local_id, servico, vigencia_inicio desc)
```

### tabela: feriado
Feriados e paradas de fábrica. O Ano Novo Chinês e a Golden Week entram aqui com o período de parada.
```
pais_id            uuid NN FK→pais
uf_id              uuid FK→uf
data_inicio        date NN
data_fim           date NN
nome               text NN
tipo               text NN CK in ('feriado','parada_fabrica','alta_temporada','porto_fechado')
impacto_md         text                -- o que muda no planejamento
fonte              text
UQ (pais_id, data_inicio, nome)
```

### tabela: ncm
Nomenclatura Comum do Mercosul, sincronizada da tabela oficial.
```
codigo             text NN UQ          -- 8 dígitos, sem pontos
descricao          text NN
descricao_completa text                -- com a hierarquia
capitulo           text NN             -- 2 dígitos
posicao            text NN             -- 4 dígitos
subposicao         text NN             -- 6 dígitos
unidade_estatistica text
vigencia_inicio    date
vigencia_fim       date
ativo              boolean NN DF=true
gifts_ncm_id       uuid                -- id em ncm_codes do Gifts, dono do NCM de produto de catálogo
busca              tsvector            -- descrição para busca textual
IDX (capitulo) · IDX gin (busca)
```

### tabela: tributo
```
codigo             text NN UQ          -- II, IPI, PIS_IMP, COFINS_IMP, ICMS, FCP, AFRMM, TUS, ANTIDUMPING, CBS, IBS, IS
nome               text NN
esfera             text NN CK dom(esfera_tributo)
base_legal         text
recuperavel_lucro_real boolean         -- gera crédito no lucro real
recuperavel_presumido boolean
ordem_calculo      smallint NN
ativo              boolean NN DF=true
```

### tabela: ncm_aliquota
Alíquota de cada tributo por NCM, com vigência. Nunca apagar: fechar a vigência e inserir nova linha.
```
ncm_id             uuid NN FK→ncm
tributo_id         uuid NN FK→tributo
tipo               text NN CK dom(tipo_aliquota) DF='ad_valorem'
aliquota_pct       numeric(8,4)
valor_especifico   numeric(14,4)
unidade_especifica text                -- USD/kg, USD/un
ex_codigo          text                -- destaque ou ex-tarifário
vigencia_inicio    date NN
vigencia_fim       date
fonte              text NN             -- tec, tipi, lc214, manual
fonte_url          text
conferido_em       date
UQ (ncm_id, tributo_id, ex_codigo, vigencia_inicio) nulls not distinct
IDX (ncm_id, tributo_id, vigencia_inicio desc)
```

### tabela: icms_uf
```
uf_id              uuid NN FK→uf
aliquota_interna_pct numeric(6,2) NN
fcp_pct            numeric(6,2) NN DF=0
aliquota_interestadual_importado_pct numeric(6,2) NN DF=4
vigencia_inicio    date NN
vigencia_fim       date
base_legal         text
fonte_url          text
conferido_em       date                -- vazio = a conferir; o simulador avisa
UQ (uf_id, vigencia_inicio)
```

### tabela: parametro_fiscal
Parâmetros de cálculo com vigência: AFRMM, Taxa Siscomex, alíquotas gerais de PIS e COFINS na importação, CBS, IBS, IOF do câmbio, seguro padrão. O motor de cálculo lê daqui e nunca tem número fixo no código.
```
chave              text NN             -- as chaves são as da tabela 6 de motor_de_custo.md: PIS_IMP_PCT, COFINS_IMP_PCT, TUS_BASE, TUS_FAIXAS, SEGURO_PADRAO_PCT...
valor_numero       numeric(18,6)
valor_json         jsonb               -- faixas, tabelas
unidade            text                -- pct, BRL, USD
vigencia_inicio    date NN
vigencia_fim       date
base_legal         text NN
fonte_url          text
conferido_em       date
conferido_por      uuid
observacao         text
UQ (chave, vigencia_inicio)
```

### tabela: regime_tributario
Conjunto de tributos e versão de fórmula válidos em um período. Existe porque a reforma tributária muda a conta a partir de 2027.
```
codigo             text NN UQ          -- PRE_REFORMA, TRANSICAO_2027, TRANSICAO_2029_2032, POS_2033
nome               text NN
vigencia_inicio    date NN
vigencia_fim       date
tributos_aplicaveis text[] NN          -- códigos de tributo
versao_formula     text NN             -- versão do motor de cálculo a usar
descricao_md       text
base_legal         text
```

### tabela: orgao_anuente
```
sigla              text NN UQ          -- ANATEL, INMETRO, ANVISA, IBAMA, MAPA, DECEX
nome               text NN
site               text
sistema_licenca    text                -- LPCO no Portal Único, sistema próprio
orientacao_md      text
```

### tabela: ncm_exigencia
O que cada NCM, ou faixa de NCM, exige de licença, homologação ou certificação. Alimenta o verificador de conformidade.
```
ncm_prefixo        text NN             -- 8 dígitos ou prefixo (ex.: 8504, 950300)
orgao_id           uuid NN FK→orgao_anuente
tipo               text NN CK dom(tipo_exigencia)
descricao          text NN
condicao           text                -- quando se aplica (ex.: só com bluetooth)
momento            text NN CK dom(momento_exigencia)
prazo_tipico_dias  smallint
custo_tipico_brl   numeric(12,2)
bloqueia_embarque  boolean NN DF=false
base_legal         text
fonte_url          text
vigencia_inicio    date
vigencia_fim       date
conferido_em       date
UQ (ncm_prefixo, orgao_id, tipo, fonte_url) nulls not distinct
IDX (ncm_prefixo text_pattern_ops)
```

### tabela: medida_defesa_comercial
Antidumping e medidas parecidas em vigor, por NCM e país de origem.
```
tipo               text NN CK dom(tipo_medida_defesa)
ncm_prefixo        text NN
produto_descricao  text NN
pais_origem_id     uuid NN FK→pais
tipo_direito       text NN CK dom(tipo_aliquota)
valor              numeric(14,4) NN
unidade            text NN             -- USD/kg, USD/un, pct
excecoes           jsonb DF='[]'       -- exportadores com direito diferente
ato_normativo      text NN
vigencia_inicio    date NN
vigencia_fim       date
fonte_url          text
conferido_em       date
ativo              boolean NN DF=true
IDX (ncm_prefixo text_pattern_ops, pais_origem_id)
```

### tabela: beneficio_fiscal_uf
Regimes estaduais de ICMS na importação. Base do comparador de porto e estado.
```
uf_id              uuid NN FK→uf
codigo             text NN             -- SC_TTD_409, ES_FUNDAP...
nome               text NN
tipo               text NN CK dom(tipo_beneficio_fiscal)
publico            text NN CK dom(publico_beneficio)
carga_efetiva_interna_pct numeric(6,2)
carga_efetiva_interestadual_pct numeric(6,2)
antecipacao_pct    numeric(6,2)
taxa_fundo_pct     numeric(6,2)
aliquota_destacada_interna_pct numeric(6,3) -- o que o regime manda destacar na saída interna; vazia = sem ganho calculado
exige_garantia     boolean
requisitos_md      text
riscos_md          text
base_legal         text
fonte_url          text
vigencia_inicio    date
vigencia_fim       date
conferido_em       date
ativo              boolean NN DF=true
UQ (codigo, vigencia_inicio)
```

### tabela: documento_tipo
Catálogo de documentos da importação, com o que conferir em cada um.
```
codigo             text NN UQ          -- PO, PI, CI, PL, BL_DRAFT, BL, HBL, AWB, CO, LI, LPCO, DI, DUIMP, CI_RFB, NF_ENTRADA, NF_TRADING, CTE, CAMBIO, SWIFT, APOLICE, REL_INSPECAO, LAUDO, MSDS, UN38_3, NUMERARIO, PREST_CONTAS, PROCURACAO, CONTRATO...
nome               text NN
nome_en            text
descricao_md       text NN
emissor            text NN CK dom(emissor_documento)
etapa_exigida_codigo text              -- código da etapa do Kanban em que passa a ser cobrado
aplica_modais      text[] DF='{}'
aplica_modalidades text[] DF='{}'
campos_conferencia jsonb NN DF='[]'    -- lista de itens a conferir, com dica
original_fisico    boolean NN DF=false
ordem              smallint
ativo              boolean NN DF=true
```

### tabela: custo_categoria
```
codigo             text NN UQ          -- MERCADORIA, FRETE_INT, SEGURO, THC_ORIGEM, THC_DESTINO, ARMAZENAGEM, AFRMM, TUS, II, IPI, PIS, COFINS, ICMS, ANTIDUMPING, DESPACHANTE, SDA, LIBERACAO_BL, DESCONSOLIDACAO, DEMURRAGE, TRANSPORTE_INTERNO, INSPECAO, AMOSTRA, CAMBIO_TARIFA, IOF, TAXA_TRADING...
nome               text NN
grupo              text NN CK dom(grupo_custo)
compoe_valor_aduaneiro boolean NN DF=false
tributo_id         uuid FK→tributo
base_rateio_padrao text NN CK dom(base_rateio) DF='valor'
recuperavel        boolean NN DF=false
ordem              smallint NN
ajuda_md           text
ativo              boolean NN DF=true
entra_na_base_icms boolean NN DF=false -- padrão da despesa; conferir com o contador
```
