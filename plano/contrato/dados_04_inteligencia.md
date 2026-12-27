# Modelo de dados 04 — Inteligência de mercado

Responde à pergunta que originou o projeto: quem são os exportadores estrangeiros de cada importador nacional. Os dados chegam de fontes assinadas (Logcomex, 52wmb, outras) e de fontes abertas, passam por três camadas (bruto, normalizado, consolidado) e nunca são digitados direto na camada consolidada. Leia antes `dados_00_convencoes.md`. Legenda em `dados_02_referencia.md`.

Camadas: **bronze** = `fonte_item_bruto` (o que a fonte mandou, intacto); **prata** = `embarque_registro`, `homologacao_anatel`, `preco_referencia_ncm` (normalizado, um registro por fato); **ouro** = `relacao_comercial` (consolidado por par importador–fornecedor).

## Domínios

### dominio: tipo_fonte
api | arquivo | manual | dados_abertos | conector_mcp | raspagem_terceiro

### dominio: categoria_fonte
embarques | cadastro_empresa | cambio | tributos | estatistica | conformidade | rastreio | marketplace | frete | calendario | ia | logistica

### dominio: status_execucao
agendada | em_andamento | concluida | concluida_com_avisos | falhou | cancelada

### dominio: papel_importador
fornecedor_atual | concorrente | fornecedor_e_concorrente | cliente | outro

### dominio: tipo_bl
master | house | direto | desconhecido

### dominio: origem_valor
declarado | estimado_pela_fonte | calculado | ausente

### dominio: status_resolucao
pendente | confirmado | rejeitado | criado_novo | ignorado

### dominio: classe_fornecedor
fabrica_confirmada | fabrica_provavel | indefinido | trading_provavel | trading_confirmada | agente_de_carga

### dominio: tipo_evidencia_classe
registro_empresarial | anatel_fabricante | fabricante_declarado_no_embarque | auditoria_presencial_marketplace | selo_marketplace | nome_razao_social | variedade_de_ncm | endereco | porte | site_proprio | visita | video_fabrica | documento_fornecedor | declaracao_do_fornecedor

### dominio: tipo_monitoramento
importador | fornecedor | ncm | palavra_chave | par_importador_fornecedor

### dominio: tipo_achado
fornecedor_novo | fornecedor_sumiu | volume_subiu | volume_caiu | ncm_novo | preco_caiu | preco_subiu | porto_novo | primeira_homologacao

### dominio: status_importacao_arquivo
enviado | mapeando | validado | processando | concluido | concluido_com_erros | falhou | desfeito

## Tabelas

### tabela: fonte_dados
Catálogo de todas as fontes externas, pagas e gratuitas. Segredos nunca ficam aqui: só o nome da variável de ambiente.
```
codigo             text NN UQ          -- logcomex, wmb52, wondev, trademo, comexstat, bcb_ptax, anatel, brasilapi_cnpj, siscomex_ncm...
prioridade         smallint NN DF=100  -- menor vence quando duas fontes trazem o mesmo marco de rastreio
nome               text NN
categoria          text NN CK dom(categoria_fonte)
tipo               text NN CK dom(tipo_fonte)
paga               boolean NN DF=false
url_base           text
url_documentacao   text
variavel_segredo   text                -- nome da variável de ambiente com a credencial
configuracao       jsonb NN DF='{}'    -- parâmetros não sensíveis
frequencia_cron    text                -- expressão cron, quando sincroniza sozinha
limite_requisicoes text
custo_por_consulta_usd numeric(12,6)
orcamento_mensal_usd numeric(12,2)     -- teto de gasto; ao atingir, a fonte para
cobertura_md       text                -- países, período, modais cobertos e lacunas
termos_uso_md      text
ativa              boolean NN DF=false
ultima_execucao_em timestamptz
ultima_situacao    text CK dom(status_execucao)
```

### tabela: fonte_execucao
Cada rodada de sincronização ou importação de uma fonte.
```
fonte_id           uuid NN FK→fonte_dados
gatilho            text NN CK in ('cron','manual','webhook','arquivo','evento')
parametros         jsonb NN DF='{}'
iniciada_em        timestamptz NN DF=now()
concluida_em       timestamptz
situacao           text NN CK dom(status_execucao) DF='em_andamento'
itens_lidos        integer NN DF=0
itens_novos        integer NN DF=0
itens_atualizados  integer NN DF=0
itens_duplicados   integer NN DF=0
itens_com_erro     integer NN DF=0
creditos_consumidos numeric(14,2)
custo_usd          numeric(12,4)
erro_resumo        text
solicitada_por     uuid
correlacao_id      uuid NN DF=gen_random_uuid()
IDX (fonte_id, iniciada_em desc)
```

### tabela: fonte_item_bruto
Camada bronze: a resposta da fonte exatamente como veio. Permite reprocessar sem pagar de novo.
```
fonte_id           uuid NN FK→fonte_dados
execucao_id        uuid NN FK→fonte_execucao
tipo_item          text NN             -- embarque, empresa, cotacao, evento_rastreio...
id_externo         text
hash_conteudo      text NN             -- sha256(payload.mapeado) no embarque; do payload inteiro nos demais tipos
payload            jsonb NN
recebido_em        timestamptz NN DF=now()
processado_em      timestamptz
erro_processamento text
UQ (fonte_id, tipo_item, hash_conteudo) · IDX (execucao_id) · IDX (processado_em) where processado_em is null
[SEM PADRAO: só id, organization_id e recebido_em]
```

### tabela: fonte_consumo
Gasto por consulta em fonte paga, para o painel de orçamento.
```
fonte_id           uuid NN FK→fonte_dados
execucao_id        uuid FK→fonte_execucao
operacao           text NN
descricao          text
creditos           numeric(14,2)
custo_usd          numeric(12,6)
resultados         integer
usuario_id         uuid
ocorrido_em        timestamptz NN DF=now()
IDX (fonte_id, ocorrido_em desc)
```

### tabela: importador_nacional
Empresas brasileiras que importam e que acompanhamos: fornecedores atuais (XBZ, Asia Import, Stricker, 88 Brindes, Artfacas, HWJ) e concorrentes.
```
codigo             text NN UQ          -- IMPN-0001
nome_comercial     text NN
razao_social_principal text
papel              text NN CK dom(papel_importador)
grupo_economico    text
site               text
segmento           text
monitorado         boolean NN DF=true
prioridade         smallint NN DF=3
singu_fornecedor_id uuid               -- chave do fornecedor no Singu, dono do cadastro de fornecedor nacional
observacao_md      text
```

### tabela: importador_cnpj
Todos os CNPJs de um importador nacional (matriz, filiais, empresas ligadas). Enriquecido por consulta pública de CNPJ.
```
importador_id      uuid NN FK→importador_nacional
cnpj               text NN UQ
tipo               text NN CK in ('matriz','filial','ligada')
razao_social       text
nome_fantasia      text
uf_id              uuid FK→uf
cidade             text
endereco           text
data_abertura      date
situacao_cadastral text
cnae_principal     text
radar_situacao     text                -- resultado da consulta pública de habilitação
radar_modalidade   text
radar_consultado_em date
vinculo_evidencia  text                -- por que foi ligado ao grupo (endereço, telefone, sócio)
consultado_em      timestamptz
fonte_id           uuid FK→fonte_dados
IDX (importador_id)
```

### tabela: importador_alias
Como o importador aparece escrito nas bases de embarque. A busca nas fontes é por razão social, não por CNPJ.
```
importador_id      uuid NN FK→importador_nacional
nome_bruto         text NN
nome_normalizado   text NN             -- maiúsculas, sem acento, sem pontuação, sem sufixo societário
fonte_id           uuid FK→fonte_dados
confirmado         boolean NN DF=false
UQ (nome_normalizado, importador_id) · IDX gin (nome_normalizado gin_trgm_ops)
```

### tabela: fornecedor_alias
Como um fornecedor estrangeiro aparece escrito nas fontes. Liga o nome bruto ao cadastro em `fornecedor_exterior`.
```
fornecedor_id      uuid NN FK→fornecedor_exterior
nome_bruto         text NN
nome_normalizado   text NN
idioma             text DF='en'
fonte_id           uuid FK→fonte_dados
confirmado         boolean NN DF=false
UQ (nome_normalizado, fornecedor_id) · IDX gin (nome_normalizado gin_trgm_ops)
```

### tabela: embarque_registro
Camada prata: um registro por embarque observado em uma fonte. Guarda sempre o nome bruto e, quando resolvido, o vínculo com os cadastros. O mesmo embarque visto por duas fontes fica em duas linhas, uma por fonte; as contagens nunca somam fontes diferentes.
```
fonte_id           uuid NN FK→fonte_dados
execucao_id        uuid FK→fonte_execucao
item_bruto_id      uuid FK→fonte_item_bruto ON DELETE SET NULL
id_externo         text
hash_dedup         text NN UQ          -- sha256(fonte|data|importador_norm|exportador_norm|ncm|peso|bl); com id_externo, sha256(fonte|id|id_externo)
pais_reportante_id uuid FK→pais        -- país cuja alfândega gerou o registro
dado_espelho       boolean NN DF=false -- registro reportado por outro país, não pelo Brasil
data_embarque      date
data_chegada       date
data_registro      date NN             -- a melhor data disponível, usada nos filtros
importador_nome_bruto text NN
importador_cnpj    text
importador_id      uuid FK→importador_nacional
exportador_nome_bruto text
exportador_endereco text
fornecedor_id      uuid FK→fornecedor_exterior
fabricante_nome_bruto text
notify_nome_bruto  text
agente_carga_nome_bruto text
consignatario_e_agente boolean NN DF=false -- alerta: o consignatário é um agente de carga
tipo_bl            text NN CK dom(tipo_bl) DF='desconhecido'
bl_numero          text
bl_pai_numero      text
pais_origem_id     uuid FK→pais
porto_origem_bruto text
porto_origem_id    uuid FK→local_logistico
porto_destino_bruto text
porto_destino_id   uuid FK→local_logistico
modal              text CK dom(modal)
navio              text
viagem             text
armador_bruto      text
codigo_hs          text
ncm_codigo         text
ncm_digitos        smallint
descricao_produto  text
quantidade         numeric(18,4)
unidade_bruta      text
volumes            integer
peso_bruto_kg      numeric(14,3)
peso_liquido_kg    numeric(14,3)
conteineres        text[] DF='{}'
tipo_conteiner     text
teus               numeric(8,2)
fcl_lcl            text CK in ('fcl','lcl')
valor_total        numeric(18,2)
moeda_codigo       text
valor_usd          numeric(18,2)
origem_valor       text NN CK dom(origem_valor) DF='ausente'
preco_por_kg_usd   numeric(14,4)       -- gerada quando há valor e peso
incoterm_codigo    text
frete_usd          numeric(14,2)
campos_ausentes    text[] DF='{}'      -- qualidade do registro
UQ (fonte_id, id_externo) where id_externo is not null -- quando a fonte dá identificador, ele é a chave: reenvio corrige a linha, não duplica
IDX (importador_id, data_registro desc) · IDX (fornecedor_id, data_registro desc) · IDX (ncm_codigo) · IDX (data_registro) · IDX gin (to_tsvector descricao_produto)
```

### tabela: resolucao_entidade_fila
Fila de deduplicação: nomes brutos ainda não ligados a um cadastro, com a melhor sugestão. Uma pessoa confirma, rejeita, cria cadastro novo ou desfaz.
```
tipo               text NN CK in ('importador','fornecedor','porto','parceiro')
nome_bruto         text NN
nome_normalizado   text NN
fonte_id           uuid FK→fonte_dados
sugestao_id        uuid                -- id do cadastro sugerido
similaridade       numeric(5,4)
registros_afetados integer NN DF=0
status             text NN CK dom(status_resolucao) DF='pendente'
resolvido_id       uuid
resolvido_por      uuid
resolvido_em       timestamptz
desfeito_em        timestamptz
UQ (tipo, nome_normalizado, fonte_id) · IDX (status, registros_afetados desc)
```

### tabela: relacao_comercial
Camada ouro: o resumo de cada par importador nacional–fornecedor estrangeiro. Recalculada por `consolidar_relacoes_comerciais()`; ninguém edita à mão.
```
importador_id      uuid NN FK→importador_nacional
fornecedor_id      uuid NN FK→fornecedor_exterior
primeiro_embarque  date
ultimo_embarque    date
qtd_embarques      integer NN DF=0
peso_total_kg      numeric(18,3)
valor_total_usd    numeric(18,2)
participacao_embarques_pct numeric(6,2)
participacao_valor_pct numeric(6,2)
ncms_principais    jsonb NN DF='[]'    -- [{ncm, embarques, peso, valor}]
portos_origem      jsonb NN DF='[]'
serie_mensal       jsonb NN DF='[]'    -- [{mes, embarques, peso, valor}]
fontes             text[] NN DF='{}'
fonte_principal_id uuid FK→fonte_dados -- a fonte com mais registros do par no período; qtd_embarques, peso e valor vêm só dela
contagem_por_fonte jsonb NN DF='{}'    -- as fontes divergem; mostrar lado a lado
ativa_ultimos_12m  boolean NN DF=false
recalculada_em     timestamptz NN DF=now()
UQ (importador_id, fornecedor_id)
```

### tabela: fornecedor_classe_evidencia
Evidências que sustentam a classificação fábrica ou trading. A classificação final em `fornecedor_exterior.classe` é a soma ponderada destas linhas; nenhum sinal isolado decide.
```
fornecedor_id      uuid NN FK→fornecedor_exterior
tipo               text NN CK dom(tipo_evidencia_classe)
aponta_para        text NN CK in ('fabrica','trading','agente_de_carga','neutro')
peso               smallint NN CK -5..5
descricao          text NN
fonte_url          text
fonte_id           uuid FK→fonte_dados
anexo_id           uuid FK→anexo
observado_em       date NN
registrado_por     uuid
automatica         boolean NN DF=false -- gerada por regra, não por pessoa
IDX (fornecedor_id)
```

### tabela: homologacao_anatel
Base aberta de produtos homologados da Anatel. Cada linha liga um solicitante brasileiro (CNPJ) a um fabricante estrangeiro: é evidência oficial de fábrica.
```
numero_homologacao text NN UQ
data_homologacao   date
validade           date
solicitante_cnpj   text NN
solicitante_nome   text
fabricante_nome    text NN
fabricante_pais    text
modelo             text
nome_comercial     text
tipo_produto       text
categoria          text
importador_id      uuid FK→importador_nacional
fornecedor_id      uuid FK→fornecedor_exterior
execucao_id        uuid FK→fonte_execucao
IDX (solicitante_cnpj) · IDX (fornecedor_id) · IDX gin (fabricante_nome gin_trgm_ops)
```

### tabela: preco_referencia_ncm
Preço médio por NCM, país de origem e mês. Fonte oficial agregada (Comex Stat) ou calculado dos embarques. Serve para medir mercado e desconfiar de preço fora da curva.
```
ncm_codigo         text NN
pais_origem_id     uuid NN FK→pais
ano_mes            date NN             -- primeiro dia do mês
via                text
uf_id              uuid FK→uf
urf                text
valor_fob_usd      numeric(18,2)
frete_usd          numeric(18,2)
seguro_usd         numeric(18,2)
peso_liquido_kg    numeric(18,3)
quantidade_estatistica numeric(18,3)
preco_medio_kg_usd numeric(14,4)
preco_medio_unid_usd numeric(14,4)
origem             text NN CK in ('comexstat','comtrade','embarques','outro')
fonte_id           uuid FK→fonte_dados
UQ (ncm_codigo, pais_origem_id, ano_mes, via, uf_id, urf, origem)
```

### tabela: monitoramento
O que vigiar e com que frequência. Cada rodada compara com a anterior e gera achados.
```
nome               text NN
tipo               text NN CK dom(tipo_monitoramento)
importador_id      uuid FK→importador_nacional
fornecedor_id      uuid FK→fornecedor_exterior
ncm_codigo         text
palavra_chave      text
fontes             uuid[] NN DF='{}'
frequencia_cron    text NN DF='0 6 * * 1'
ativo              boolean NN DF=true
notificar_usuarios uuid[] DF='{}'
ultima_rodada_em   timestamptz
resumo_ultima_rodada jsonb
```

### tabela: monitoramento_achado
```
monitoramento_id   uuid NN FK→monitoramento
tipo               text NN CK dom(tipo_achado)
titulo             text NN
descricao          text
dados              jsonb NN DF='{}'
importador_id      uuid FK→importador_nacional
fornecedor_id      uuid FK→fornecedor_exterior
detectado_em       timestamptz NN DF=now()
visto_por          uuid
visto_em           timestamptz
acao_tomada        text                -- virou cotação, descartado...
IDX (monitoramento_id, detectado_em desc)
```

### tabela: layout_importacao
Mapeamento salvo das colunas de um arquivo exportado de uma fonte para os campos de `embarque_registro`.
```
fonte_id           uuid NN FK→fonte_dados
nome               text NN
formato            text NN CK in ('csv','xlsx','json')
separador          text
codificacao        text DF='utf-8'
linha_cabecalho    smallint NN DF=1
formato_data       text
separador_decimal  text DF='.'
mapeamento         jsonb NN            -- {coluna_arquivo: campo_destino}
transformacoes     jsonb NN DF='{}'    -- regras por campo
padrao             boolean NN DF=false
UQ (fonte_id, nome)
```

### tabela: importacao_arquivo
Cada arquivo de embarques enviado pela tela de importação.
```
fonte_id           uuid NN FK→fonte_dados
layout_id          uuid FK→layout_importacao
execucao_id        uuid FK→fonte_execucao
anexo_id           uuid NN FK→anexo
nome_arquivo       text NN
hash_arquivo       text NN             -- impede enviar o mesmo arquivo duas vezes
alvo_importador_id uuid FK→importador_nacional -- quando o arquivo é de um importador só
periodo_inicio     date
periodo_fim        date
status             text NN CK dom(status_importacao_arquivo) DF='enviado'
linhas_total       integer
linhas_ok          integer
linhas_duplicadas  integer
linhas_com_erro    integer
enviado_por        uuid NN
concluido_em       timestamptz
UQ (fonte_id, hash_arquivo) where status <> 'desfeito'
```

### tabela: importacao_arquivo_erro
```
importacao_id      uuid NN FK→importacao_arquivo
linha              integer NN
coluna             text
valor              text
mensagem           text NN
[SEM PADRAO: só id e created_at]
```

### tabela: cobertura_fonte
Retrato do que cada fonte cobre para cada importador: período, data de corte, quantos registros têm valor. Mostra as lacunas antes que alguém conclua errado.
```
fonte_id           uuid NN FK→fonte_dados
importador_id      uuid FK→importador_nacional
periodo_inicio     date
periodo_fim        date
data_corte         date                -- último dado que a fonte tinha
registros          integer NN DF=0
fornecedores_distintos integer
pct_com_valor      numeric(5,2)
pct_com_exportador numeric(5,2)
pct_com_ncm8       numeric(5,2)
cobre_aereo        boolean
calculada_em       timestamptz NN DF=now()
UQ (fonte_id, importador_id)
```
