# Modelo de dados 03 — Empresas, parceiros e produtos

Quem importa (as empresas do grupo), quem presta serviço (despachante, agente de carga, trading, transportadora, banco, inspetora) e o que é importado (produtos, com NCM e conformidade). Leia antes `dados_00_convencoes.md`. Legenda das colunas em `dados_02_referencia.md`.

## Domínios

### dominio: modalidade_importacao
direta | conta_e_ordem | encomenda

### dominio: regime_empresa
simples_nacional | lucro_presumido | lucro_real

### dominio: radar_modalidade
nao_habilitada | expressa | limitada | ilimitada

### dominio: tipo_habilitacao
radar | anatel_cadastro | inmetro_registro | ibama_ctf | anvisa_afe | vinculo_adquirente | procuracao_despachante | certificado_digital

### dominio: tipo_parceiro
despachante | agente_carga | trading | transportadora | armador | cia_aerea | courier | seguradora | banco | corretora_cambio | inspetora | laboratorio | certificadora | armazem | terminal | consultoria | contador

### dominio: status_conformidade
nao_avaliado | nao_exige | a_iniciar | em_andamento | concluido | vencido | dispensado

### dominio: status_produto
ideia | em_estudo | em_cotacao | aprovado | em_importacao | ativo | descontinuado

### dominio: situacao_catalogo_pu
nao_iniciado | rascunho | em_revisao | aprovado_interno | transmitido | ativado | retificar

## Tabelas

### tabela: empresa
As empresas do grupo que podem figurar como importadora, adquirente ou encomendante. Cada linha estende um `tenants` com os dados de importação; o cadastro mestre é do Finance.
```
empresa_tenant_id  uuid NN UQ FK→tenants -- a empresa do grupo que esta linha detalha
finance_empresa_id uuid UQ             -- chave da empresa no Finance, dono do cadastro
razao_social       text NN
nome_fantasia      text
cnpj               text NN UQ          -- 14 posições, aceitar alfanumérico; validar dígito verificador
inscricao_estadual text
regime             text NN CK dom(regime_empresa)
uf_id              uuid NN FK→uf
cidade             text NN
endereco           text
cep                text
cnae_principal     text
matriz_id          uuid FK→empresa
radar_modalidade   text NN CK dom(radar_modalidade) DF='nao_habilitada'
radar_limite_usd   numeric(14,2)       -- limite por seis meses consecutivos, em valor aduaneiro; a filial usa o limite e o saldo da matriz
radar_valido_ate   date
contribuinte_icms  boolean NN DF=true
ativo              boolean NN DF=true
```

### tabela: empresa_habilitacao
Habilitações e cadastros que a empresa precisa manter para importar. Cada linha tem validade e gera alerta antes de vencer.
```
empresa_id         uuid NN FK→empresa
tipo               text NN CK dom(tipo_habilitacao)
numero             text
orgao_id           uuid FK→orgao_anuente
parceiro_id        uuid FK→parceiro    -- trading ou despachante vinculado
emitido_em         date
valido_ate         date
situacao           text NN CK in ('ativa','em_andamento','vencida','suspensa','nao_possui')
observacao         text
anexo_id           uuid FK→anexo
IDX (empresa_id, tipo) · IDX (valido_ate)
```

### tabela: parceiro
Prestadores de serviço da cadeia. Um armador e uma corretora de câmbio são parceiros de tipos diferentes.
```
tipo               text NN CK dom(tipo_parceiro)
razao_social       text NN
nome_fantasia      text
documento          text                -- CNPJ ou registro estrangeiro
singu_fornecedor_id uuid               -- chave no Singu, quando o parceiro é fornecedor cadastrado lá
singu_transportadora_id uuid
pais_id            uuid NN FK→pais
uf_id              uuid FK→uf
cidade             text
endereco           text
site               text
scac               text                -- código do armador (COSU, MAEU, MSCU...)
prefixos_conteiner text[] DF='{}'      -- prefixos de contêiner do armador
iata               text                -- cia aérea
atende_locais      uuid[] DF='{}'      -- local_logistico em que opera
nota               numeric(3,1)        -- média das avaliações
condicoes_md       text                -- tabela de preço resumida, prazos
observacao         text
ativo              boolean NN DF=true
IDX (tipo, ativo)
```

### tabela: parceiro_contato
```
parceiro_id        uuid NN FK→parceiro
nome               text NN
cargo              text
email              text
telefone           text
whatsapp           text
idioma             text DF='pt'
principal          boolean NN DF=false
recebe_alertas     boolean NN DF=false -- contato externo recebe avisos sem login
papeis_alerta      text[] DF='{}'      -- quais tipos de aviso recebe
ativo              boolean NN DF=true
```

### tabela: parceiro_tabela_preco
Preços combinados com cada parceiro, para estimar e auditar despesas.
```
parceiro_id        uuid NN FK→parceiro
servico            text NN             -- honorario_despacho, sda, frete_rodoviario, taxa_administracao...
custo_categoria_id uuid FK→custo_categoria
base               text NN CK in ('fixo','pct_cif','pct_fob','por_conteiner','por_processo','por_kg','por_m3','por_dia')
valor              numeric(14,4) NN
moeda_id           uuid NN FK→moeda
minimo             numeric(14,2)
maximo             numeric(14,2)
condicao           text
vigencia_inicio    date NN
vigencia_fim       date
anexo_id           uuid FK→anexo
```

### tabela: parceiro_avaliacao
```
parceiro_id        uuid NN FK→parceiro
processo_id        uuid FK→processo_importacao
nota_prazo         smallint CK 1..5
nota_comunicacao   smallint CK 1..5
nota_custo         smallint CK 1..5
nota_qualidade     smallint CK 1..5
comentario         text
avaliado_por       uuid NN
```

### tabela: trading_contrato
Contrato com a trading: modalidade, estado de desembaraço, benefício fiscal que ela usa e o que cobra.
```
parceiro_id        uuid NN FK→parceiro
empresa_id         uuid NN FK→empresa
modalidade         text NN CK dom(modalidade_importacao) -- conta_e_ordem ou encomenda
uf_desembaraco_id  uuid NN FK→uf
beneficio_fiscal_id uuid FK→beneficio_fiscal_uf
taxa_administracao_pct numeric(6,3)
taxa_minima_brl    numeric(12,2)
base_taxa          text CK in ('cif','fob','valor_nf','custo_total')
custos_inclusos_md text
repasse_beneficio_pct numeric(6,2)     -- quanto do benefício fiscal volta para a empresa
prazo_pagamento_md text
pct_sinal_encomenda numeric(5,2)        -- na encomenda: o máximo que a empresa adianta à trading; acima disso dispara ADIANTAMENTO_NA_ENCOMENDA
vinculo_portal_unico_em date           -- data do vínculo adquirente/encomendante
vigencia_inicio    date NN
vigencia_fim       date
anexo_id           uuid FK→anexo
ativo              boolean NN DF=true
```

### tabela: produto
Produto do ponto de vista da importação. Espelha o cadastro mestre do Gestão de Produtos quando o item já existe lá.
```
codigo             text NN UQ          -- PRD-000123
gifts_produto_id   uuid UQ             -- chave do produto no Gifts (Gestão de Produtos), dono do cadastro
gifts_variante_id  uuid
sku_promo          text
nome               text NN
nome_en            text                -- nome para cotação com fornecedor
nome_zh            text
descricao          text
descricao_tecnica_md text              -- especificação que vai no pedido
categoria          text
ncm_id             uuid FK→ncm
ncm_confianca      text CK in ('sugerida','conferida','consulta_formal')
unidade_id         uuid FK→unidade_medida
material           text
especificacoes     jsonb NN DF='{}'
peso_unit_g        numeric(10,2)
comprimento_cm     numeric(8,2)
largura_cm         numeric(8,2)
altura_cm          numeric(8,2)
unidades_por_caixa integer
caixa_comprimento_cm numeric(8,2)
caixa_largura_cm   numeric(8,2)
caixa_altura_cm    numeric(8,2)
caixa_peso_bruto_kg numeric(8,2)
caixa_cbm          numeric(8,4)        -- gerada: C×L×A/1.000.000
tem_bateria        boolean NN DF=false
tem_radiofrequencia boolean NN DF=false -- bluetooth, wi-fi, carregamento indutivo
contato_alimento   boolean NN DF=false
uso_infantil       boolean NN DF=false
marca_terceiro     boolean NN DF=false -- usa marca ou personagem licenciado
foto_url           text
status             text NN CK dom(status_produto) DF='ideia'
fornecedor_nacional_id uuid FK→importador_nacional -- de quem compramos hoje no Brasil
preco_nacional_brl numeric(12,4)       -- quanto pagamos hoje
preco_nacional_em  date
preco_alvo_usd     numeric(12,4)
volume_anual_estimado integer
observacao         text
busca              tsvector            -- mantida por gatilho, com unaccent
IDX (ncm_id) · IDX (status) · IDX gin (busca)
```

### tabela: produto_conformidade
Situação de cada exigência regulatória de um produto. Criada automaticamente pelo verificador a partir de `ncm_exigencia` e das marcações do produto.
```
produto_id         uuid NN FK→produto
ncm_exigencia_id   uuid FK→ncm_exigencia
orgao_id           uuid NN FK→orgao_anuente
tipo               text NN CK dom(tipo_exigencia)
descricao          text NN
status             text NN CK dom(status_conformidade) DF='nao_avaliado'
numero_certificado text
titular            text                -- em nome de quem está a homologação
valido_ate         date
parceiro_id        uuid FK→parceiro    -- certificadora ou laboratório
custo_brl          numeric(12,2)
anexo_id           uuid FK→anexo
observacao         text
UQ (produto_id, orgao_id, tipo, descricao)
```

### tabela: produto_catalogo_pu
Ficha do produto no Catálogo de Produtos do Portal Único, exigida para a DUIMP.
```
produto_id         uuid NN FK→produto
empresa_id         uuid NN FK→empresa
codigo_catalogo    text                -- código atribuído pelo Portal Único
versao             integer
denominacao        text NN
descricao_detalhada text NN
ncm_id             uuid NN FK→ncm
atributos          jsonb NN DF='{}'    -- atributos obrigatórios por NCM
fabricante_fornecedor_id uuid FK→fornecedor_exterior -- operador estrangeiro
codigo_operador_estrangeiro text       -- TIN/código do operador no Portal Único
situacao           text NN CK dom(situacao_catalogo_pu) DF='nao_iniciado'
revisado_por       uuid
transmitido_em     timestamptz
UQ (produto_id, empresa_id)
```

### tabela: produto_preco_historico
Histórico de preço do produto por origem, para medir a economia da importação.
```
produto_id         uuid NN FK→produto
origem             text NN CK in ('nacional','cotacao_exterior','importacao_realizada','simulacao')
fornecedor_exterior_id uuid FK→fornecedor_exterior
importador_nacional_id uuid FK→importador_nacional
data               date NN
quantidade         integer
preco_unitario     numeric(14,4) NN
moeda_id           uuid NN FK→moeda
custo_unitario_brl numeric(14,4)       -- já nacionalizado, quando houver
referencia_tipo    text
referencia_id      uuid
IDX (produto_id, data desc)
```
