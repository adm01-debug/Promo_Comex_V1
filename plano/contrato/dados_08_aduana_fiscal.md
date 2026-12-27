# Modelo de dados 08 — Aduana, licenças e fiscal

Licenças, declaração de importação (DI e DUIMP), exigências, notas fiscais, numerário e prestação de contas, e o controle do limite do Radar. A DUIMP é o padrão: o registro de DI e de DSI foi desligado em 11/12/2026 (Notícia Siscomex Importação 113/2026). O tipo `di` fica no domínio só para guardar declaração antiga. Leia antes `dados_00_convencoes.md`. Legenda em `dados_02_referencia.md`.

## Domínios

### dominio: tipo_licenca
li | lpco | anuencia_previa | homologacao | registro

### dominio: status_licenca
nao_requerida | a_solicitar | solicitada | em_analise | em_exigencia | deferida | indeferida | vencida | cancelada

### dominio: tipo_declaracao
di | duimp | dsi | remessa_expressa

### dominio: canal_parametrizacao
verde | amarelo | vermelho | cinza

### dominio: status_declaracao
em_elaboracao | aguardando_numerario | pronta_para_registro | registrada | em_conferencia | em_exigencia | desembaracada | entregue | retificada | cancelada

### dominio: status_exigencia
aberta | em_atendimento | atendida | prorrogada | convertida_em_multa

### dominio: tipo_nota_fiscal
entrada_importacao | complementar | filhote | trading_remessa | trading_venda | trading_servico | cte | nota_servico

### dominio: status_numerario
solicitado | em_analise | aprovado | pago | prestado_contas | encerrado | recusado

### dominio: status_despesa
lancada | em_aprovacao | aprovada | glosada | paga

## Tabelas

### tabela: licenca
Licenças e anuências de um processo. O verificador de conformidade cria as linhas a partir de `ncm_exigencia`; ninguém precisa lembrar.
```
processo_id        uuid NN FK→processo_importacao
processo_item_id   uuid FK→processo_item
ncm_exigencia_id   uuid FK→ncm_exigencia
tipo               text NN CK dom(tipo_licenca)
orgao_id           uuid NN FK→orgao_anuente
numero             text
solicitada_em      date
deferida_em        date
valida_ate         date
valida_para_embarque_ate date         -- licença que precisa existir antes do embarque
status             text NN CK dom(status_licenca) DF='a_solicitar'
bloqueia_embarque  boolean NN DF=false
custo_brl          numeric(12,2)
exigencia_md       text
responsavel_parceiro_id uuid FK→parceiro
anexo_id           uuid FK→anexo
IDX (processo_id) · IDX (status) · IDX (valida_ate)
```

### tabela: declaracao_importacao
A DI ou a DUIMP do processo, com os totais de tributos efetivamente recolhidos.
```
processo_id        uuid NN FK→processo_importacao
tipo               text NN CK dom(tipo_declaracao)
numero             text UQ
versao             smallint NN DF=1
importador_cnpj    text NN             -- quem registra: a empresa ou a trading
adquirente_cnpj    text                -- em conta e ordem
encomendante_cnpj  text                -- em encomenda
despachante_id     uuid FK→parceiro
urf_despacho       text
urf_entrada        text
recinto_id         uuid FK→local_logistico
data_registro      timestamptz
canal              text CK dom(canal_parametrizacao)
data_canal         timestamptz
data_desembaraco   timestamptz
numero_comprovante text                -- comprovante de importação
status             text NN CK dom(status_declaracao) DF='em_elaboracao'
taxas_cambio       jsonb NN DF='{}'    -- {moeda: taxa usada na declaração}
valor_mercadoria_local_embarque_brl numeric(18,2)
frete_brl          numeric(18,2)
seguro_brl         numeric(18,2)
valor_aduaneiro_brl numeric(18,2)
total_ii           numeric(18,2)
total_ipi          numeric(18,2)
total_pis          numeric(18,2)
total_cofins       numeric(18,2)
total_antidumping  numeric(18,2)
total_cbs          numeric(18,2)
total_ibs          numeric(18,2)
total_is           numeric(18,2)
taxa_siscomex      numeric(18,2)
afrmm              numeric(18,2)
base_icms          numeric(18,2)
total_icms         numeric(18,2)
icms_diferido      numeric(18,2)
icms_forma         text CK in ('recolhido','diferido','exonerado','credito_presumido')
multas             numeric(18,2)
juros              numeric(18,2)
retificacoes       smallint NN DF=0
xml_anexo_id       uuid FK→anexo
extrato_anexo_id   uuid FK→anexo
consultada_fonte_em timestamptz        -- última leitura automática da situação
observacao_md      text
IDX (processo_id) · IDX (data_registro) · IDX (canal)
```

### tabela: declaracao_adicao
Adições da DI ou itens da DUIMP agrupados por NCM e regime.
```
declaracao_id      uuid NN FK→declaracao_importacao
numero             smallint NN
ncm_id             uuid NN FK→ncm
fornecedor_id      uuid FK→fornecedor_exterior
fabricante_fornecedor_id uuid FK→fornecedor_exterior
pais_origem_id     uuid FK→pais
incoterm_codigo    text
quantidade_estatistica numeric(18,4)
peso_liquido_kg    numeric(14,3)
valor_aduaneiro_brl numeric(18,2)
regime_ii          text                -- recolhimento integral, ex-tarifário, redução, suspensão
aliq_ii            numeric(8,4)
valor_ii           numeric(18,2)
aliq_ipi           numeric(8,4)
valor_ipi          numeric(18,2)
aliq_pis           numeric(8,4)
valor_pis          numeric(18,2)
aliq_cofins        numeric(8,4)
valor_cofins       numeric(18,2)
valor_antidumping  numeric(18,2)
aliq_icms          numeric(8,4)
valor_icms         numeric(18,2)
valor_cbs          numeric(18,2)
valor_ibs          numeric(18,2)
licenca_id         uuid FK→licenca
UQ (declaracao_id, numero)
```

### tabela: declaracao_item
```
adicao_id          uuid NN FK→declaracao_adicao
processo_item_id   uuid FK→processo_item
sequencia          smallint NN
descricao          text NN
codigo_catalogo    text                -- código do produto no Catálogo do Portal Único
quantidade         numeric(14,3) NN
unidade_id         uuid FK→unidade_medida
valor_unitario     numeric(18,6)
valor_total_moeda  numeric(18,2)
UQ (adicao_id, sequencia)
```

### tabela: exigencia_fiscal
Exigências feitas pela fiscalização durante o despacho.
```
declaracao_id      uuid NN FK→declaracao_importacao
aberta_em          timestamptz NN
descricao_md       text NN
tipo               text CK in ('documento','classificacao','valoracao','origem','licenca','conferencia_fisica','laudo','outro')
prazo              date
status             text NN CK dom(status_exigencia) DF='aberta'
resposta_md        text
atendida_em        timestamptz
multa_brl          numeric(14,2)
ocorrencia_id      uuid FK→ocorrencia
IDX (declaracao_id) · IDX (status, prazo)
```

### tabela: nota_fiscal
Notas ligadas ao processo: a de entrada da importação, as da trading e o conhecimento de transporte.
```
processo_id        uuid NN FK→processo_importacao
tipo               text NN CK dom(tipo_nota_fiscal)
numero             text NN
serie              text
chave_acesso       text UQ
data_emissao       date NN
emitente_cnpj      text NN
emitente_nome      text
destinatario_cnpj  text
cfop               text
valor_produtos     numeric(18,2)
valor_total        numeric(18,2) NN
valor_icms         numeric(18,2)
valor_ipi          numeric(18,2)
conferida          boolean NN DF=false -- bate com a declaração e com o rateio
divergencias_md    text
xml_anexo_id       uuid FK→anexo
pdf_anexo_id       uuid FK→anexo
finance_documento_id uuid              -- id no Promo Finance
IDX (processo_id, tipo)
```

### tabela: numerario
Adiantamento pedido pelo despachante ou pela trading para pagar tributos e despesas do processo.
```
codigo             text NN UQ          -- NUM-2027-0001
processo_id        uuid NN FK→processo_importacao
parceiro_id        uuid NN FK→parceiro
solicitado_em      date NN
valor_solicitado   numeric(18,2) NN
previsao_itens     jsonb NN DF='[]'    -- [{categoria, valor}]
valor_estimado_sistema numeric(18,2)   -- o que o simulador previa
diferenca_pct      numeric(6,2)        -- gerada: solicitado contra estimado
vencimento         date
status             text NN CK dom(status_numerario) DF='solicitado'
aprovado_por       uuid
aprovado_em        timestamptz
pago_em            date
valor_pago         numeric(18,2)
comprovante_anexo_id uuid FK→anexo
finance_conta_pagar_id uuid            -- conta a pagar no Promo Finance
observacao         text
IDX (processo_id) · IDX (status, vencimento)
```

### tabela: prestacao_contas
Fechamento do numerário: o que foi gasto de fato, com comprovante, e o saldo a devolver ou a complementar.
```
numerario_id       uuid NN FK→numerario
processo_id        uuid NN FK→processo_importacao
recebida_em        date NN
total_despesas     numeric(18,2) NN
total_adiantado    numeric(18,2) NN
saldo              numeric(18,2)       -- gerada: adiantado − despesas (positivo = devolver)
saldo_liquidado_em date
status             text NN CK in ('recebida','em_conferencia','aprovada','contestada','encerrada') DF='recebida'
conferida_por      uuid
conferida_em       timestamptz
contestacao_md     text
anexo_id           uuid FK→anexo
```

### tabela: despesa_parceiro
Despesa lançada por um prestador (despachante, agente, transportadora) para aprovação, por link ou pelo usuário. Aprovada, vira `custo_lancamento` realizado.
```
processo_id        uuid NN FK→processo_importacao
parceiro_id        uuid NN FK→parceiro
prestacao_id       uuid FK→prestacao_contas
custo_categoria_id uuid NN FK→custo_categoria
descricao          text NN
valor              numeric(14,2) NN
moeda_id           uuid NN FK→moeda
data               date NN
documento_numero   text
anexo_id           uuid FK→anexo
valor_tabela       numeric(14,2)       -- o que a tabela do parceiro previa
acima_da_tabela    boolean NN DF=false -- auditoria automática contra a tabela de preço
status             text NN CK dom(status_despesa) DF='lancada'
aprovada_por       uuid
aprovada_em        timestamptz
motivo_glosa       text
custo_lancamento_id uuid FK→custo_lancamento
IDX (processo_id) · IDX (status)
```

### tabela: radar_movimento
Consumo do limite do Radar por operação, na janela móvel de seis meses de calendário. Regra da IN RFB 1.984/2020, art. 17: conta o valor aduaneiro em dólar das declarações registradas; vale para a empresa na importação direta, para o adquirente na conta e ordem e para o encomendante na encomenda; importação sem cobertura cambial não conta. O limite é da pessoa jurídica: matriz e filiais somam (a pesquisa não trata de filial; regra adotada por prudência, a conferir com o despachante). Alimenta o medidor de limite e avisa do pedido que estouraria.
```
empresa_id         uuid NN FK→empresa
processo_id        uuid FK→processo_importacao
declaracao_id      uuid FK→declaracao_importacao
data_referencia    date NN             -- data do registro da declaração; enquanto previsto, a data prevista do registro, que anda junto com a previsão de chegada
valor_usd          numeric(18,2) NN    -- valor aduaneiro em dólar (mercadoria + frete + seguro até o destino), não o valor da mercadoria na origem
previsto           boolean NN DF=true  -- false depois de registrada a declaração
observacao         text
IDX (empresa_id, data_referencia)
```

### tabela: classificacao_fiscal_parecer
Registro de como se chegou à NCM de um produto: regra aplicada, alternativas descartadas e quem validou. Protege em caso de questionamento.
```
produto_id         uuid NN FK→produto
ncm_id             uuid NN FK→ncm
ncm_alternativas   text[] DF='{}'
fundamento_md      text NN             -- regras gerais de interpretação, notas de seção e capítulo
consulta_formal_numero text            -- solução de consulta, se houver
validado_por_parceiro_id uuid FK→parceiro
validado_em        date
risco              text CK dom(severidade)
anexo_id           uuid FK→anexo
vigente            boolean NN DF=true
```
