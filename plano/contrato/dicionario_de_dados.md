# Dicion?rio de dados

Gerado por `plano/ferramentas/validar_plano.py --gerar-dicionario`. N?o editar ? m?o.

Cada se??o ? uma tabela do contrato, com a etapa que a cria, as colunas, o tipo, se aceita nulo, o dom?nio (quando declarado por `dom(...)`), a chave estrangeira (quando `FK?` ou `FK!`) e as restri??es de linha (`UQ`, `IDX`, `CK`, `DF`). `FK?` ? chave tardia: a restri??o nasce na E167.

| Tabelas | Vis?es | Fun??es | Dom?nios | Telas |
| --- | --- | --- | --- | --- |
| 190 | 28 | 101 | 100 | 116 |

## `acesso_auditoria`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E021

_Tabela sem colunas declaradas no contrato._

## `acesso_delegacao`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E021

_Tabela sem colunas declaradas no contrato._

## `acesso_papeis`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E021

_Tabela sem colunas declaradas no contrato._

## `acesso_usuario`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E021

_Tabela sem colunas declaradas no contrato._

## `alerta`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E164

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `regra_id` | `uuid` | n?o |  |  |  |
| `entidade_tipo` | `text` | n?o |  |  |  |
| `entidade_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `severidade` | `text` | n?o | severidade |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `mensagem` | `text` | n?o |  |  |  |
| `dados` | `jsonb` | n?o |  |  | DF='{}' |
| `chave_dedup` | `text` | n?o |  |  |  |
| `status` | `text` | n?o | status_alerta |  | DF='aberto' |
| `responsavel_id` | `uuid` | sim |  |  |  |
| `vence_em` | `timestamptz` | sim |  |  |  |
| `renovado_em` | `timestamptz` | sim |  |  |  |
| `reconhecido_por` | `uuid` | sim |  |  |  |
| `reconhecido_em` | `timestamptz` | sim |  |  |  |
| `resolvido_em` | `timestamptz` | sim |  |  |  |
| `resolucao` | `text` | sim |  |  |  |
| `ocorrencia_id` | `uuid` | sim |  |  |  |
| `adiado_ate` | `date` | sim |  |  |  |
| `motivo_adiamento` | `text` | sim |  |  |  |
| `IDX` | `(status,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (status, severidade) · IDX (processo_id) · IDX (responsavel_id, status)`

## `amostra`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E085

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `rfq_id` | `uuid` | sim |  |  |  |
| `cotacao_id` | `uuid` | sim |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_amostra |  |  |
| `quantidade` | `integer` | n?o |  |  | DF=1 |
| `custo` | `numeric(12,2)` | sim |  |  |  |
| `custo_frete` | `numeric(12,2)` | sim |  |  |  |
| `moeda_id` | `uuid` | sim |  |  |  |
| `reembolsavel` | `boolean` | sim |  |  |  |
| `courier_parceiro_id` | `uuid` | sim |  |  |  |
| `codigo_rastreio` | `text` | sim |  |  |  |
| `valor_declarado_usd` | `numeric(12,2)` | sim |  |  |  |
| `tributos_pagos_brl` | `numeric(12,2)` | sim |  |  |  |
| `solicitada_em` | `date` | n?o |  |  |  |
| `enviada_em` | `date` | sim |  |  |  |
| `recebida_em` | `date` | sim |  |  |  |
| `status` | `text` | n?o | status_amostra |  | DF='solicitada' |
| `resultado` | `text` | n?o | resultado_avaliacao |  | DF='pendente' |
| `avaliacao` | `jsonb` | n?o |  |  | DF='{}' |
| `avaliacao_md` | `text` | sim |  |  |  |
| `avaliada_por` | `uuid` | sim |  |  |  |
| `avaliada_em` | `timestamptz` | sim |  |  |  |
| `guardada_em` | `text` | sim |  |  |  |
| `lacrada_e_assinada` | `boolean` | n?o |  |  | DF=false |
| `IDX` | `(fornecedor_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (fornecedor_id) · IDX (status)`

## `anexo`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E035

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `entidade_tipo` | `text` | n?o |  |  |  |
| `entidade_id` | `uuid` | n?o |  |  |  |
| `bucket` | `text` | n?o |  |  |  |
| `caminho` | `text` | n?o |  |  |  |
| `nome_arquivo` | `text` | n?o |  |  |  |
| `tipo_mime` | `text` | n?o |  |  |  |
| `tamanho_bytes` | `bigint` | n?o |  |  |  |
| `hash_sha256` | `text` | n?o |  |  |  |
| `categoria` | `text` | sim |  |  |  |
| `descricao` | `text` | sim |  |  |  |
| `versao` | `smallint` | n?o |  |  | DF=1 |
| `substitui_id` | `uuid` | sim |  |  |  |
| `compartilhavel` | `boolean` | n?o |  |  | DF=false |
| `enviado_por` | `uuid` | sim |  |  |  |
| `enviado_por_link_id` | `uuid` | sim |  |  |  |
| `cancelado_em` | `timestamptz` | sim |  |  |  |
| `IDX` | `(entidade_tipo,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (entidade_tipo, entidade_id) · UQ (bucket, caminho)`

## `assistente_consulta`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E166

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `usuario_id` | `uuid` | n?o |  |  |  |
| `pergunta` | `text` | n?o |  |  |  |
| `contexto_tipo` | `text` | sim |  |  |  |
| `contexto_id` | `uuid` | sim |  |  |  |
| `resposta_md` | `text` | sim |  |  |  |
| `fontes` | `jsonb` | n?o |  |  | DF='[]' |
| `modelo` | `text` | sim |  |  |  |
| `tokens_entrada` | `integer` | sim |  |  |  |
| `tokens_saida` | `integer` | sim |  |  |  |
| `custo_usd` | `numeric(10,6)` | sim |  |  |  |
| `avaliacao` | `smallint` | sim |  |  |  |
| `IDX` | `(usuario_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (usuario_id, created_at desc)`

## `atividade`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E036

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `entidade_tipo` | `text` | n?o |  |  |  |
| `entidade_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_atividade |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `detalhe` | `jsonb` | n?o |  |  | DF='{}' |
| `ator_id` | `uuid` | sim |  |  |  |
| `ator_externo` | `text` | sim |  |  |  |
| `origem` | `text` | n?o | origem_atividade |  | DF='tela' |
| `ocorrido_em` | `timestamptz` | n?o |  |  | DF=now() |
| `IDX` | `(entidade_tipo,` | sim |  |  |  |
| `[SEM` | `PADRAO:` | sim |  |  |  |

**Restri??es de linha**

- `IDX (entidade_tipo, entidade_id, ocorrido_em desc) · IDX (processo_id, ocorrido_em desc)`

## `audit_logs`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E026

_Tabela sem colunas declaradas no contrato._

## `beneficio_fiscal_uf`

- Arquivo: `dados_02_referencia.md`
- Criada em: E058

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `uf_id` | `uuid` | n?o |  |  |  |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_beneficio_fiscal |  |  |
| `publico` | `text` | n?o | publico_beneficio |  |  |
| `carga_efetiva_interna_pct` | `numeric(6,2)` | sim |  |  |  |
| `carga_efetiva_interestadual_pct` | `numeric(6,2)` | sim |  |  |  |
| `antecipacao_pct` | `numeric(6,2)` | sim |  |  |  |
| `taxa_fundo_pct` | `numeric(6,2)` | sim |  |  |  |
| `aliquota_destacada_interna_pct` | `numeric(6,3)` | sim |  |  |  |
| `exige_garantia` | `boolean` | sim |  |  |  |
| `requisitos_md` | `text` | sim |  |  |  |
| `riscos_md` | `text` | sim |  |  |  |
| `base_legal` | `text` | sim |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `vigencia_inicio` | `date` | sim |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `UQ` | `(codigo,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (codigo, vigencia_inicio)`

## `busca_plataforma`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E267

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `plataforma` | `text` | n?o | plataforma_fornecedor |  |  |
| `termo` | `text` | n?o |  |  |  |
| `termo_normalizado` | `text` | n?o |  |  |  |
| `filtros` | `jsonb` | n?o |  |  | DF='{}' |
| `url_busca` | `text` | sim |  |  |  |
| `estado` | `text` | n?o |  |  | DF='enfileirada' |
| `execucao_id` | `uuid` | sim |  |  |  |
| `buscado_por_id` | `uuid` | sim |  |  |  |
| `lista_id` | `uuid` | sim |  |  |  |
| `itens_encontrados` | `integer` | n?o |  |  | DF=0 |
| `itens_lidos` | `integer` | n?o |  |  | DF=0 |
| `duracao_ms` | `integer` | sim |  |  |  |
| `motivo_falha_md` | `text` | sim |  |  |  |
| `termos_uso_md` | `text` | sim |  |  |  |
| `executada_em` | `timestamptz` | n?o |  |  | DF=now() |
| `concluida_em` | `timestamptz` | sim |  |  |  |
| `IDX` | `(plataforma,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (plataforma, termo_normalizado), IDX (executada_em)`

## `busca_plataforma_passo`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E267

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `busca_id` | `uuid` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `etapa` | `text` | n?o |  |  |  |
| `url` | `text` | sim |  |  |  |
| `situacao` | `text` | n?o |  |  | DF='ok' |
| `http_status` | `smallint` | sim |  |  |  |
| `itens_vistos` | `integer` | n?o |  |  | DF=0 |
| `duracao_ms` | `integer` | sim |  |  |  |
| `detalhe_md` | `text` | sim |  |  |  |
| `IDX` | `(busca_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (busca_id, ordem)`

## `chave_mestra_alvo`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E024

_Tabela sem colunas declaradas no contrato._

## `chave_mestra_registro`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E024

_Tabela sem colunas declaradas no contrato._

## `classificacao_fiscal_parecer`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E146

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `produto_id` | `uuid` | n?o |  |  |  |
| `ncm_id` | `uuid` | n?o |  |  |  |
| `ncm_alternativas` | `text[]` | sim |  |  | DF='{}' |
| `fundamento_md` | `text` | n?o |  |  |  |
| `consulta_formal_numero` | `text` | sim |  |  |  |
| `validado_por_parceiro_id` | `uuid` | sim |  |  |  |
| `validado_em` | `date` | sim |  |  |  |
| `risco` | `text` | sim | severidade |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `vigente` | `boolean` | n?o |  |  | DF=true |

## `cobertura_fonte`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E108

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fonte_id` | `uuid` | n?o |  |  |  |
| `importador_id` | `uuid` | sim |  |  |  |
| `periodo_inicio` | `date` | sim |  |  |  |
| `periodo_fim` | `date` | sim |  |  |  |
| `data_corte` | `date` | sim |  |  |  |
| `registros` | `integer` | n?o |  |  | DF=0 |
| `fornecedores_distintos` | `integer` | sim |  |  |  |
| `pct_com_valor` | `numeric(5,2)` | sim |  |  |  |
| `pct_com_exportador` | `numeric(5,2)` | sim |  |  |  |
| `pct_com_ncm8` | `numeric(5,2)` | sim |  |  |  |
| `cobre_aereo` | `boolean` | sim |  |  |  |
| `calculada_em` | `timestamptz` | n?o |  |  | DF=now() |
| `UQ` | `(fonte_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (fonte_id, importador_id)`

## `comentario`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E036

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `entidade_tipo` | `text` | n?o |  |  |  |
| `entidade_id` | `uuid` | n?o |  |  |  |
| `texto` | `text` | n?o |  |  |  |
| `mencoes` | `uuid[]` | n?o |  |  | DF='{}' |
| `autor_id` | `uuid` | n?o |  |  |  |
| `respondendo_a_id` | `uuid` | sim |  |  |  |
| `fixado` | `boolean` | n?o |  |  | DF=false |
| `editado_em` | `timestamptz` | sim |  |  |  |
| `cancelado_em` | `timestamptz` | sim |  |  |  |
| `IDX` | `(entidade_tipo,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (entidade_tipo, entidade_id, created_at)`

## `conferencia_cruzada`

- Arquivo: `dados_06_processo.md`
- Criada em: E122

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `executada_em` | `timestamptz` | n?o |  |  | DF=now() |
| `executada_por` | `uuid` | sim |  |  |  |
| `campo` | `text` | n?o |  |  |  |
| `item_ref` | `text` | sim |  |  |  |
| `valor_pedido` | `text` | sim |  |  |  |
| `valor_proforma` | `text` | sim |  |  |  |
| `valor_invoice` | `text` | sim |  |  |  |
| `valor_packing` | `text` | sim |  |  |  |
| `valor_bl` | `text` | sim |  |  |  |
| `valor_declaracao` | `text` | sim |  |  |  |
| `valor_pago` | `text` | sim |  |  |  |
| `confere` | `boolean` | n?o |  |  |  |
| `tolerancia_aplicada` | `text` | sim |  |  |  |
| `gravidade` | `text` | sim | severidade |  |  |
| `resolvido` | `boolean` | n?o |  |  | DF=false |
| `resolucao` | `text` | sim |  |  |  |
| `IDX` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id, confere)`

## `configuracao_sistema`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E033

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `chave` | `text` | n?o |  |  |  |
| `valor` | `jsonb` | n?o |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `tipo_valor` | `text` | n?o |  |  |  |
| `editavel_por` | `text` | n?o |  |  | DF='admin' |
| `UQ` | `(tenant_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (tenant_id, chave)`

## `conhecimento_artigo`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E160

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `slug` | `text` | n?o |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `categoria` | `text` | n?o | categoria_artigo |  |  |
| `resumo` | `text` | sim |  |  |  |
| `corpo_md` | `text` | n?o |  |  |  |
| `etapa_codigo` | `text` | sim |  |  |  |
| `aplica_modalidades` | `text[]` | sim |  |  | DF='{}' |
| `tags` | `text[]` | sim |  |  | DF='{}' |
| `ordem` | `smallint` | sim |  |  |  |
| `fontes` | `jsonb` | n?o |  |  | DF='[]' |
| `publicado` | `boolean` | n?o |  |  | DF=true |
| `revisado_em` | `date` | sim |  |  |  |
| `revisado_por` | `uuid` | sim |  |  |  |
| `busca` | `tsvector` | sim |  |  |  |
| `IDX` | `gin` | sim |  |  |  |

**Restri??es de linha**

- `IDX gin (busca) · IDX (categoria, ordem)`

## `conteiner`

- Arquivo: `dados_07_logistica.md`
- Criada em: E128

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `embarque_id` | `uuid` | n?o |  |  |  |
| `numero` | `text` | n?o |  |  |  |
| `tipo_conteiner_id` | `uuid` | n?o |  |  |  |
| `lacre` | `text` | sim |  |  |  |
| `peso_bruto_kg` | `numeric(12,2)` | sim |  |  |  |
| `vgm_kg` | `numeric(12,2)` | sim |  |  |  |
| `volumes` | `integer` | sim |  |  |  |
| `status` | `text` | n?o | status_conteiner |  | DF='previsto' |
| `data_descarga` | `date` | sim |  |  |  |
| `data_saida_terminal` | `date` | sim |  |  |  |
| `data_entrega` | `date` | sim |  |  |  |
| `data_devolucao_vazio` | `date` | sim |  |  |  |
| `free_time_fim` | `date` | sim |  |  |  |
| `dias_excedidos` | `integer` | sim |  |  |  |
| `tarifa_dia` | `numeric(12,2)` | sim |  |  |  |
| `tarifa_moeda_id` | `uuid` | sim |  |  |  |
| `avariado` | `boolean` | n?o |  |  | DF=false |
| `UQ` | `(embarque_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (embarque_id, numero) · IDX (numero) · IDX (free_time_fim) where data_devolucao_vazio is null`

## `contrato_cambio`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E148

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `instituicao_id` | `uuid` | n?o |  |  |  |
| `numero` | `text` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_contrato_cambio |  | DF='pronto' |
| `modalidade` | `text` | n?o | modalidade_pagamento_cambio |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `valor_moeda` | `numeric(18,2)` | n?o |  |  |  |
| `taxa` | `numeric(14,6)` | n?o |  |  |  |
| `valor_brl` | `numeric(18,2)` | sim |  |  |  |
| `ptax_do_dia` | `numeric(14,6)` | sim |  |  |  |
| `spread_pct` | `numeric(8,4)` | sim |  |  |  |
| `iof_brl` | `numeric(14,2)` | sim |  |  |  |
| `tarifas_brl` | `numeric(14,2)` | sim |  |  |  |
| `vet` | `numeric(14,6)` | sim |  |  |  |
| `data_contratacao` | `date` | n?o |  |  |  |
| `data_liquidacao` | `date` | sim |  |  |  |
| `natureza` | `text` | sim |  |  |  |
| `status` | `text` | n?o | status_contrato_cambio |  | DF='contratado' |
| `saldo_a_vincular` | `numeric(18,2)` | sim |  |  |  |
| `contrato_anexo_id` | `uuid` | sim |  |  |  |
| `swift_anexo_id` | `uuid` | sim |  |  |  |
| `IDX` | `(empresa_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (empresa_id, data_contratacao desc)`

## `contrato_cambio_vinculo`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E149

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `contrato_id` | `uuid` | n?o |  |  |  |
| `pagamento_id` | `uuid` | n?o |  |  |  |
| `valor_moeda` | `numeric(18,2)` | n?o |  |  |  |
| `UQ` | `(contrato_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (contrato_id, pagamento_id)`

## `contrato_fornecedor`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E090

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_contrato_fornecedor |  |  |
| `numero` | `text` | sim |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `assinado_em` | `date` | sim |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `idiomas` | `text[]` | sim |  |  | DF='{en}' |
| `lei_aplicavel` | `text` | sim |  |  |  |
| `foro` | `text` | sim |  |  |  |
| `multa_atraso_pct_dia` | `numeric(5,3)` | sim |  |  |  |
| `multa_atraso_teto_pct` | `numeric(5,2)` | sim |  |  |  |
| `tolerancia_quantidade_pct` | `numeric(5,2)` | sim |  |  |  |
| `garantia_meses` | `smallint` | sim |  |  |  |
| `clausulas_md` | `text` | sim |  |  |  |
| `tem_carimbo_empresa` | `boolean` | n?o |  |  | DF=false |
| `assinado_por` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |

## `contratos_produzidos`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E022

_Tabela sem colunas declaradas no contrato._

## `cotacao_cambio_instituicao`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E150

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `instituicao_id` | `uuid` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `valor_moeda` | `numeric(18,2)` | n?o |  |  |  |
| `taxa_ofertada` | `numeric(14,6)` | n?o |  |  |  |
| `tarifas_brl` | `numeric(14,2)` | sim |  |  |  |
| `iof_brl` | `numeric(14,2)` | sim |  |  |  |
| `vet` | `numeric(14,6)` | sim |  |  |  |
| `ptax_referencia` | `numeric(14,6)` | sim |  |  |  |
| `cotada_em` | `timestamptz` | n?o |  |  |  |
| `valida_ate` | `timestamptz` | sim |  |  |  |
| `pagamento_id` | `uuid` | sim |  |  |  |
| `escolhida` | `boolean` | n?o |  |  | DF=false |

## `cotacao_fornecedor`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E083

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `rfq_id` | `uuid` | n?o |  |  |  |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `recebida_em` | `timestamptz` | n?o |  |  |  |
| `valida_ate` | `date` | sim |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `incoterm_id` | `uuid` | sim |  |  |  |
| `porto_embarque_id` | `uuid` | sim |  |  |  |
| `prazo_producao_dias` | `smallint` | sim |  |  |  |
| `prazo_amostra_dias` | `smallint` | sim |  |  |  |
| `condicao_pagamento` | `text` | sim |  |  |  |
| `pct_sinal` | `numeric(5,2)` | sim |  |  |  |
| `custo_molde` | `numeric(14,2)` | sim |  |  |  |
| `custo_amostra` | `numeric(14,2)` | sim |  |  |  |
| `amostra_reembolsavel` | `boolean` | sim |  |  |  |
| `garantia_md` | `text` | sim |  |  |  |
| `observacao_md` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `origem_resposta` | `text` | n?o |  |  |  |
| `status` | `text` | n?o | status_cotacao |  | DF='recebida' |
| `pontuacao` | `numeric(5,2)` | sim |  |  |  |
| `UQ` | `(rfq_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (rfq_id, fornecedor_id, recebida_em)`

## `cotacao_fornecedor_item`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E084

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `cotacao_id` | `uuid` | n?o |  |  |  |
| `rfq_item_id` | `uuid` | n?o |  |  |  |
| `quantidade` | `integer` | n?o |  |  |  |
| `preco_unitario` | `numeric(14,4)` | n?o |  |  |  |
| `moq` | `integer` | sim |  |  |  |
| `material_ofertado` | `text` | sim |  |  |  |
| `unidades_por_caixa` | `integer` | sim |  |  |  |
| `caixa_comprimento_cm` | `numeric(8,2)` | sim |  |  |  |
| `caixa_largura_cm` | `numeric(8,2)` | sim |  |  |  |
| `caixa_altura_cm` | `numeric(8,2)` | sim |  |  |  |
| `caixa_peso_bruto_kg` | `numeric(8,2)` | sim |  |  |  |
| `desvio_especificacao_md` | `text` | sim |  |  |  |
| `custo_nacionalizado_unit_brl` | `numeric(14,4)` | sim |  |  |  |
| `UQ` | `(cotacao_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (cotacao_id, rfq_item_id, quantidade)`

## `cotacao_frete`

- Arquivo: `dados_07_logistica.md`
- Criada em: E131

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `simulacao_id` | `uuid` | sim |  |  |  |
| `parceiro_id` | `uuid` | n?o |  |  |  |
| `modal` | `text` | n?o | modal |  |  |
| `origem_id` | `uuid` | n?o |  |  |  |
| `destino_id` | `uuid` | n?o |  |  |  |
| `incoterm_id` | `uuid` | sim |  |  |  |
| `tipo_conteiner_id` | `uuid` | sim |  |  |  |
| `quantidade_conteineres` | `smallint` | sim |  |  |  |
| `cbm` | `numeric(10,3)` | sim |  |  |  |
| `peso_kg` | `numeric(12,2)` | sim |  |  |  |
| `frete_valor` | `numeric(14,2)` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `taxas_origem` | `jsonb` | n?o |  |  | DF='[]' |
| `taxas_destino` | `jsonb` | n?o |  |  | DF='[]' |
| `total_usd` | `numeric(14,2)` | sim |  |  |  |
| `armador_id` | `uuid` | sim |  |  |  |
| `servico` | `text` | sim |  |  |  |
| `transit_time_dias` | `smallint` | sim |  |  |  |
| `com_transbordo` | `boolean` | sim |  |  |  |
| `free_time_dias` | `smallint` | sim |  |  |  |
| `frete_pagamento` | `text` | sim | tipo_frete_pagamento |  |  |
| `inclui_seguro` | `boolean` | n?o |  |  | DF=false |
| `valida_ate` | `date` | sim |  |  |  |
| `recebida_em` | `date` | n?o |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `escolhida` | `boolean` | n?o |  |  | DF=false |
| `motivo_escolha` | `text` | sim |  |  |  |
| `IDX` | `(processo_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id) · IDX (origem_id, destino_id, recebida_em desc)`

## `cotacao_moeda`

- Arquivo: `dados_02_referencia.md`
- Criada em: E042

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `data` | `date` | n?o |  |  |  |
| `taxa_compra` | `numeric(14,6)` | n?o |  |  |  |
| `taxa_venda` | `numeric(14,6)` | n?o |  |  |  |
| `tipo_boletim` | `text` | n?o |  |  | DF='fechamento' |
| `fonte` | `text` | n?o |  |  | DF='bcb_ptax' |
| `UQ` | `(moeda_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (moeda_id, data, fonte, tipo_boletim) · IDX (data desc)`

## `cron_heartbeats`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E028

_Tabela sem colunas declaradas no contrato._

## `custo_categoria`

- Arquivo: `dados_02_referencia.md`
- Criada em: E060

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `grupo` | `text` | n?o | grupo_custo |  |  |
| `compoe_valor_aduaneiro` | `boolean` | n?o |  |  | DF=false |
| `tributo_id` | `uuid` | sim |  |  |  |
| `base_rateio_padrao` | `text` | n?o | base_rateio |  | DF='valor' |
| `recuperavel` | `boolean` | n?o |  |  | DF=false |
| `ordem` | `smallint` | n?o |  |  |  |
| `ajuda_md` | `text` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `entra_na_base_icms` | `boolean` | n?o |  |  | DF=false |

## `custo_lancamento`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E152

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `categoria_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_lancamento |  |  |
| `descricao` | `text` | sim |  |  |  |
| `valor` | `numeric(18,2)` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `taxa_cambio` | `numeric(14,6)` | n?o |  |  | DF=1 |
| `valor_brl` | `numeric(18,2)` | sim |  |  |  |
| `data_competencia` | `date` | n?o |  |  |  |
| `parceiro_id` | `uuid` | sim |  |  |  |
| `origem` | `text` | n?o | origem_lancamento |  | DF='manual' |
| `origem_id` | `uuid` | sim |  |  |  |
| `base_rateio` | `text` | sim | base_rateio |  |  |
| `processo_item_id` | `uuid` | sim |  |  |  |
| `compoe_valor_aduaneiro` | `boolean` | n?o |  |  | DF=false |
| `recuperavel` | `boolean` | n?o |  |  | DF=false |
| `pago` | `boolean` | n?o |  |  | DF=false |
| `pago_em` | `date` | sim |  |  |  |
| `documento_numero` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `finance_conta_pagar_id` | `uuid` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `IDX` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id, tipo, categoria_id)`

## `custo_rateio`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E153

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `processo_item_id` | `uuid` | n?o |  |  |  |
| `categoria_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_lancamento |  |  |
| `base_usada` | `text` | n?o | base_rateio |  |  |
| `valor_brl` | `numeric(18,4)` | n?o |  |  |  |
| `calculado_em` | `timestamptz` | n?o |  |  | DF=now() |
| `UQ` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (processo_id, processo_item_id, categoria_id, tipo)`

## `decisao_registro`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E165

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `contexto_md` | `text` | n?o |  |  |  |
| `opcoes_md` | `text` | n?o |  |  |  |
| `decisao_md` | `text` | n?o |  |  |  |
| `consequencias_md` | `text` | sim |  |  |  |
| `decidida_por` | `text` | n?o |  |  |  |
| `decidida_em` | `date` | n?o |  |  |  |
| `revisar_em` | `date` | sim |  |  |  |
| `substitui_id` | `uuid` | sim |  |  |  |
| `entidade_tipo` | `text` | sim |  |  |  |
| `entidade_id` | `uuid` | sim |  |  |  |
| `status` | `text` | n?o |  |  | DF='vigente' |

## `declaracao_adicao`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E139

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `declaracao_id` | `uuid` | n?o |  |  |  |
| `numero` | `smallint` | n?o |  |  |  |
| `ncm_id` | `uuid` | n?o |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `fabricante_fornecedor_id` | `uuid` | sim |  |  |  |
| `pais_origem_id` | `uuid` | sim |  |  |  |
| `incoterm_codigo` | `text` | sim |  |  |  |
| `quantidade_estatistica` | `numeric(18,4)` | sim |  |  |  |
| `peso_liquido_kg` | `numeric(14,3)` | sim |  |  |  |
| `valor_aduaneiro_brl` | `numeric(18,2)` | sim |  |  |  |
| `regime_ii` | `text` | sim |  |  |  |
| `aliq_ii` | `numeric(8,4)` | sim |  |  |  |
| `valor_ii` | `numeric(18,2)` | sim |  |  |  |
| `aliq_ipi` | `numeric(8,4)` | sim |  |  |  |
| `valor_ipi` | `numeric(18,2)` | sim |  |  |  |
| `aliq_pis` | `numeric(8,4)` | sim |  |  |  |
| `valor_pis` | `numeric(18,2)` | sim |  |  |  |
| `aliq_cofins` | `numeric(8,4)` | sim |  |  |  |
| `valor_cofins` | `numeric(18,2)` | sim |  |  |  |
| `valor_antidumping` | `numeric(18,2)` | sim |  |  |  |
| `aliq_icms` | `numeric(8,4)` | sim |  |  |  |
| `valor_icms` | `numeric(18,2)` | sim |  |  |  |
| `valor_cbs` | `numeric(18,2)` | sim |  |  |  |
| `valor_ibs` | `numeric(18,2)` | sim |  |  |  |
| `licenca_id` | `uuid` | sim |  |  |  |
| `UQ` | `(declaracao_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (declaracao_id, numero)`

## `declaracao_importacao`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E138

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_declaracao |  |  |
| `numero` | `text` | sim |  |  |  |
| `versao` | `smallint` | n?o |  |  | DF=1 |
| `importador_cnpj` | `text` | n?o |  |  |  |
| `adquirente_cnpj` | `text` | sim |  |  |  |
| `encomendante_cnpj` | `text` | sim |  |  |  |
| `despachante_id` | `uuid` | sim |  |  |  |
| `urf_despacho` | `text` | sim |  |  |  |
| `urf_entrada` | `text` | sim |  |  |  |
| `recinto_id` | `uuid` | sim |  |  |  |
| `data_registro` | `timestamptz` | sim |  |  |  |
| `canal` | `text` | sim | canal_parametrizacao |  |  |
| `data_canal` | `timestamptz` | sim |  |  |  |
| `data_desembaraco` | `timestamptz` | sim |  |  |  |
| `numero_comprovante` | `text` | sim |  |  |  |
| `status` | `text` | n?o | status_declaracao |  | DF='em_elaboracao' |
| `taxas_cambio` | `jsonb` | n?o |  |  | DF='{}' |
| `valor_mercadoria_local_embarque_brl` | `numeric(18,2)` | sim |  |  |  |
| `frete_brl` | `numeric(18,2)` | sim |  |  |  |
| `seguro_brl` | `numeric(18,2)` | sim |  |  |  |
| `valor_aduaneiro_brl` | `numeric(18,2)` | sim |  |  |  |
| `total_ii` | `numeric(18,2)` | sim |  |  |  |
| `total_ipi` | `numeric(18,2)` | sim |  |  |  |
| `total_pis` | `numeric(18,2)` | sim |  |  |  |
| `total_cofins` | `numeric(18,2)` | sim |  |  |  |
| `total_antidumping` | `numeric(18,2)` | sim |  |  |  |
| `total_cbs` | `numeric(18,2)` | sim |  |  |  |
| `total_ibs` | `numeric(18,2)` | sim |  |  |  |
| `total_is` | `numeric(18,2)` | sim |  |  |  |
| `taxa_siscomex` | `numeric(18,2)` | sim |  |  |  |
| `afrmm` | `numeric(18,2)` | sim |  |  |  |
| `base_icms` | `numeric(18,2)` | sim |  |  |  |
| `total_icms` | `numeric(18,2)` | sim |  |  |  |
| `icms_diferido` | `numeric(18,2)` | sim |  |  |  |
| `icms_forma` | `text` | sim |  |  |  |
| `multas` | `numeric(18,2)` | sim |  |  |  |
| `juros` | `numeric(18,2)` | sim |  |  |  |
| `retificacoes` | `smallint` | n?o |  |  | DF=0 |
| `xml_anexo_id` | `uuid` | sim |  |  |  |
| `extrato_anexo_id` | `uuid` | sim |  |  |  |
| `consultada_fonte_em` | `timestamptz` | sim |  |  |  |
| `observacao_md` | `text` | sim |  |  |  |
| `IDX` | `(processo_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id) · IDX (data_registro) · IDX (canal)`

## `declaracao_item`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E139

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `adicao_id` | `uuid` | n?o |  |  |  |
| `processo_item_id` | `uuid` | sim |  |  |  |
| `sequencia` | `smallint` | n?o |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `codigo_catalogo` | `text` | sim |  |  |  |
| `quantidade` | `numeric(14,3)` | n?o |  |  |  |
| `unidade_id` | `uuid` | sim |  |  |  |
| `valor_unitario` | `numeric(18,6)` | sim |  |  |  |
| `valor_total_moeda` | `numeric(18,2)` | sim |  |  |  |
| `UQ` | `(adicao_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (adicao_id, sequencia)`

## `dependency_health`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E028

_Tabela sem colunas declaradas no contrato._

## `despesa_parceiro`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E144

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `parceiro_id` | `uuid` | n?o |  |  |  |
| `prestacao_id` | `uuid` | sim |  |  |  |
| `custo_categoria_id` | `uuid` | n?o |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `valor` | `numeric(14,2)` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `data` | `date` | n?o |  |  |  |
| `documento_numero` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `valor_tabela` | `numeric(14,2)` | sim |  |  |  |
| `acima_da_tabela` | `boolean` | n?o |  |  | DF=false |
| `status` | `text` | n?o | status_despesa |  | DF='lancada' |
| `aprovada_por` | `uuid` | sim |  |  |  |
| `aprovada_em` | `timestamptz` | sim |  |  |  |
| `motivo_glosa` | `text` | sim |  |  |  |
| `custo_lancamento_id` | `uuid` | sim |  |  |  |
| `IDX` | `(processo_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id) · IDX (status)`

## `dica_contextual`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E162

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `chave` | `text` | n?o |  |  |  |
| `titulo` | `text` | sim |  |  |  |
| `texto_md` | `text` | n?o |  |  |  |
| `artigo_id` | `uuid` | sim |  |  |  |
| `glossario_termo_id` | `uuid` | sim |  |  |  |
| `gravidade` | `text` | sim | severidade |  | DF='informativa' |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `documento_tipo`

- Arquivo: `dados_02_referencia.md`
- Criada em: E059

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `nome_en` | `text` | sim |  |  |  |
| `descricao_md` | `text` | n?o |  |  |  |
| `emissor` | `text` | n?o | emissor_documento |  |  |
| `etapa_exigida_codigo` | `text` | sim |  |  |  |
| `aplica_modais` | `text[]` | sim |  |  | DF='{}' |
| `aplica_modalidades` | `text[]` | sim |  |  | DF='{}' |
| `campos_conferencia` | `jsonb` | n?o |  |  | DF='[]' |
| `original_fisico` | `boolean` | n?o |  |  | DF=false |
| `ordem` | `smallint` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `edge_function_calls`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E028

_Tabela sem colunas declaradas no contrato._

## `embarque`

- Arquivo: `dados_07_logistica.md`
- Criada em: E127

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `sequencia` | `smallint` | n?o |  |  | DF=1 |
| `modal` | `text` | n?o | modal |  |  |
| `tipo_conhecimento` | `text` | sim | tipo_conhecimento |  |  |
| `numero_reserva` | `text` | sim |  |  |  |
| `bl_master` | `text` | sim |  |  |  |
| `bl_house` | `text` | sim |  |  |  |
| `awb` | `text` | sim |  |  |  |
| `codigo_rastreio_courier` | `text` | sim |  |  |  |
| `armador_id` | `uuid` | sim |  |  |  |
| `agente_carga_id` | `uuid` | sim |  |  |  |
| `navio` | `text` | sim |  |  |  |
| `viagem` | `text` | sim |  |  |  |
| `imo` | `text` | sim |  |  |  |
| `origem_id` | `uuid` | sim |  |  |  |
| `transbordo_id` | `uuid` | sim |  |  |  |
| `destino_id` | `uuid` | sim |  |  |  |
| `terminal_destino_id` | `uuid` | sim |  |  |  |
| `data_limite_carga` | `timestamptz` | sim |  |  |  |
| `data_limite_documentos` | `timestamptz` | sim |  |  |  |
| `etd` | `date` | sim |  |  |  |
| `atd` | `date` | sim |  |  |  |
| `eta_original` | `date` | sim |  |  |  |
| `eta` | `date` | sim |  |  |  |
| `eta_avisada` | `date` | sim |  |  |  |
| `ata` | `date` | sim |  |  |  |
| `data_descarga` | `date` | sim |  |  |  |
| `data_presenca_carga` | `date` | sim |  |  |  |
| `ce_mercante` | `text` | sim |  |  |  |
| `afrmm_pago` | `boolean` | sim |  |  |  |
| `afrmm_pago_em` | `date` | sim |  |  |  |
| `frete_valor` | `numeric(14,2)` | sim |  |  |  |
| `frete_moeda_id` | `uuid` | sim |  |  |  |
| `frete_pagamento` | `text` | sim | tipo_frete_pagamento |  |  |
| `cotacao_frete_id` | `uuid` | sim |  |  |  |
| `free_time_dias` | `smallint` | sim |  |  |  |
| `free_time_contado_de` | `text` | sim |  |  | DF='descarga' |
| `free_time_conta_dia_base` | `boolean` | n?o |  |  | DF=true |
| `free_time_fim` | `date` | sim |  |  |  |
| `local_devolucao_vazio` | `text` | sim |  |  |  |
| `armazenagem_periodo_fim` | `date` | sim |  |  |  |
| `volumes` | `integer` | sim |  |  |  |
| `peso_bruto_kg` | `numeric(14,3)` | sim |  |  |  |
| `cbm` | `numeric(10,3)` | sim |  |  |  |
| `status` | `text` | n?o | status_embarque |  | DF='a_reservar' |
| `bl_rascunho_aprovado` | `boolean` | n?o |  |  | DF=false |
| `bl_rascunho_aprovado_por` | `uuid` | sim |  |  |  |
| `bl_liberado` | `boolean` | n?o |  |  | DF=false |
| `bl_liberado_em` | `date` | sim |  |  |  |
| `rastreio_ativo` | `boolean` | n?o |  |  | DF=false |
| `rastreio_fonte_id` | `uuid` | sim |  |  |  |
| `rastreio_id_externo` | `text` | sim |  |  |  |
| `rastreio_ultima_consulta` | `timestamptz` | sim |  |  |  |
| `rastreio_ultima_mudanca` | `timestamptz` | sim |  |  |  |
| `ultima_latitude` | `numeric(9,6)` | sim |  |  |  |
| `ultima_longitude` | `numeric(9,6)` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `rastreio_situacao` | `text` | n?o |  |  | DF='desligado' |
| `rastreio_ativado_em` | `timestamptz` | sim |  |  |  |
| `UQ` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (processo_id, sequencia) · IDX (bl_master) · IDX (bl_house) · IDX (eta) · IDX (rastreio_ativo) where rastreio_ativo`

## `embarque_registro`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E099

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fonte_id` | `uuid` | n?o |  |  |  |
| `execucao_id` | `uuid` | sim |  |  |  |
| `item_bruto_id` | `uuid` | sim |  |  |  |
| `id_externo` | `text` | sim |  |  |  |
| `hash_dedup` | `text` | n?o |  |  |  |
| `pais_reportante_id` | `uuid` | sim |  |  |  |
| `dado_espelho` | `boolean` | n?o |  |  | DF=false |
| `data_embarque` | `date` | sim |  |  |  |
| `data_chegada` | `date` | sim |  |  |  |
| `data_registro` | `date` | n?o |  |  |  |
| `importador_nome_bruto` | `text` | n?o |  |  |  |
| `importador_cnpj` | `text` | sim |  |  |  |
| `importador_id` | `uuid` | sim |  |  |  |
| `exportador_nome_bruto` | `text` | sim |  |  |  |
| `exportador_endereco` | `text` | sim |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `fabricante_nome_bruto` | `text` | sim |  |  |  |
| `notify_nome_bruto` | `text` | sim |  |  |  |
| `agente_carga_nome_bruto` | `text` | sim |  |  |  |
| `consignatario_e_agente` | `boolean` | n?o |  |  | DF=false |
| `tipo_bl` | `text` | n?o | tipo_bl |  | DF='desconhecido' |
| `bl_numero` | `text` | sim |  |  |  |
| `bl_pai_numero` | `text` | sim |  |  |  |
| `pais_origem_id` | `uuid` | sim |  |  |  |
| `porto_origem_bruto` | `text` | sim |  |  |  |
| `porto_origem_id` | `uuid` | sim |  |  |  |
| `porto_destino_bruto` | `text` | sim |  |  |  |
| `porto_destino_id` | `uuid` | sim |  |  |  |
| `modal` | `text` | sim | modal |  |  |
| `navio` | `text` | sim |  |  |  |
| `viagem` | `text` | sim |  |  |  |
| `armador_bruto` | `text` | sim |  |  |  |
| `codigo_hs` | `text` | sim |  |  |  |
| `ncm_codigo` | `text` | sim |  |  |  |
| `ncm_digitos` | `smallint` | sim |  |  |  |
| `descricao_produto` | `text` | sim |  |  |  |
| `quantidade` | `numeric(18,4)` | sim |  |  |  |
| `unidade_bruta` | `text` | sim |  |  |  |
| `volumes` | `integer` | sim |  |  |  |
| `peso_bruto_kg` | `numeric(14,3)` | sim |  |  |  |
| `peso_liquido_kg` | `numeric(14,3)` | sim |  |  |  |
| `conteineres` | `text[]` | sim |  |  | DF='{}' |
| `tipo_conteiner` | `text` | sim |  |  |  |
| `teus` | `numeric(8,2)` | sim |  |  |  |
| `fcl_lcl` | `text` | sim |  |  |  |
| `valor_total` | `numeric(18,2)` | sim |  |  |  |
| `moeda_codigo` | `text` | sim |  |  |  |
| `valor_usd` | `numeric(18,2)` | sim |  |  |  |
| `origem_valor` | `text` | n?o | origem_valor |  | DF='ausente' |
| `preco_por_kg_usd` | `numeric(14,4)` | sim |  |  |  |
| `incoterm_codigo` | `text` | sim |  |  |  |
| `frete_usd` | `numeric(14,2)` | sim |  |  |  |
| `campos_ausentes` | `text[]` | sim |  |  | DF='{}' |
| `UQ` | `(fonte_id,` | sim |  |  |  |
| `IDX` | `(importador_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (fonte_id, id_externo) where id_externo is not null -- quando a fonte dá identificador, ele é a chave: reenvio corrige a linha, não duplica`
- `IDX (importador_id, data_registro desc) · IDX (fornecedor_id, data_registro desc) · IDX (ncm_codigo) · IDX (data_registro) · IDX gin (to_tsvector descricao_produto)`

## `empresa`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E061

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `empresa_tenant_id` | `uuid` | n?o |  |  |  |
| `finance_empresa_id` | `uuid` | sim |  |  |  |
| `razao_social` | `text` | n?o |  |  |  |
| `nome_fantasia` | `text` | sim |  |  |  |
| `cnpj` | `text` | n?o |  |  |  |
| `inscricao_estadual` | `text` | sim |  |  |  |
| `regime` | `text` | n?o | regime_empresa |  |  |
| `uf_id` | `uuid` | n?o |  |  |  |
| `cidade` | `text` | n?o |  |  |  |
| `endereco` | `text` | sim |  |  |  |
| `cep` | `text` | sim |  |  |  |
| `cnae_principal` | `text` | sim |  |  |  |
| `matriz_id` | `uuid` | sim |  |  |  |
| `radar_modalidade` | `text` | n?o | radar_modalidade |  | DF='nao_habilitada' |
| `radar_limite_usd` | `numeric(14,2)` | sim |  |  |  |
| `radar_valido_ate` | `date` | sim |  |  |  |
| `contribuinte_icms` | `boolean` | n?o |  |  | DF=true |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `empresa_habilitacao`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E062

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_habilitacao |  |  |
| `numero` | `text` | sim |  |  |  |
| `orgao_id` | `uuid` | sim |  |  |  |
| `parceiro_id` | `uuid` | sim |  |  |  |
| `emitido_em` | `date` | sim |  |  |  |
| `valido_ate` | `date` | sim |  |  |  |
| `situacao` | `text` | n?o |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `IDX` | `(empresa_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (empresa_id, tipo) · IDX (valido_ate)`

## `escala_navio`

- Arquivo: `dados_07_logistica.md`
- Criada em: E136

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `local_id` | `uuid` | n?o |  |  |  |
| `navio` | `text` | n?o |  |  |  |
| `viagem` | `text` | sim |  |  |  |
| `armador_bruto` | `text` | sim |  |  |  |
| `imo` | `text` | sim |  |  |  |
| `chegada_prevista` | `timestamptz` | sim |  |  |  |
| `atracacao_prevista` | `timestamptz` | sim |  |  |  |
| `atracacao_real` | `timestamptz` | sim |  |  |  |
| `saida_prevista` | `timestamptz` | sim |  |  |  |
| `situacao` | `text` | sim |  |  |  |
| `fonte_id` | `uuid` | sim |  |  |  |
| `coletado_em` | `timestamptz` | n?o |  |  | DF=now() |
| `UQ` | `(local_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (local_id, navio, viagem)`

## `etiqueta`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E037

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `nome` | `text` | n?o |  |  |  |
| `cor` | `text` | n?o |  |  |  |
| `escopo` | `text` | n?o |  |  | DF='geral' |
| `UQ` | `(tenant_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (tenant_id, escopo, nome)`

## `etiqueta_vinculo`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E037

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `etiqueta_id` | `uuid` | n?o |  |  |  |
| `entidade_tipo` | `text` | n?o |  |  |  |
| `entidade_id` | `uuid` | n?o |  |  |  |
| `UQ` | `(etiqueta_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (etiqueta_id, entidade_tipo, entidade_id) · IDX (entidade_tipo, entidade_id)`

## `evento_destinos`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E022

_Tabela sem colunas declaradas no contrato._

## `evento_inbox`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E022

_Tabela sem colunas declaradas no contrato._

## `evento_inbox_erros`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E022

_Tabela sem colunas declaradas no contrato._

## `evento_publicacao_falha`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E022

_Tabela sem colunas declaradas no contrato._

## `excecao_exportacao`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E033

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `usuario_id` | `uuid` | n?o |  |  |  |
| `escopo` | `text` | n?o |  |  |  |
| `motivo` | `text` | n?o |  |  |  |
| `autorizada_por` | `text` | n?o |  |  |  |
| `evidencia_anexo_id` | `uuid` | sim |  |  |  |
| `valida_de` | `timestamptz` | n?o |  |  | DF=now() |
| `valida_ate` | `timestamptz` | n?o |  |  |  |
| `revogada_em` | `timestamptz` | sim |  |  |  |
| `revogada_por` | `uuid` | sim |  |  |  |
| `IDX` | `(usuario_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (usuario_id, valida_ate)`

## `exigencia_fiscal`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E140

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `declaracao_id` | `uuid` | n?o |  |  |  |
| `aberta_em` | `timestamptz` | n?o |  |  |  |
| `descricao_md` | `text` | n?o |  |  |  |
| `tipo` | `text` | sim |  |  |  |
| `prazo` | `date` | sim |  |  |  |
| `status` | `text` | n?o | status_exigencia |  | DF='aberta' |
| `resposta_md` | `text` | sim |  |  |  |
| `atendida_em` | `timestamptz` | sim |  |  |  |
| `multa_brl` | `numeric(14,2)` | sim |  |  |  |
| `ocorrencia_id` | `uuid` | sim |  |  |  |
| `IDX` | `(declaracao_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (declaracao_id) · IDX (status, prazo)`

## `exposicao_cambial`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E151

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `data` | `date` | n?o |  |  |  |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `valor_em_aberto` | `numeric(18,2)` | n?o |  |  |  |
| `valor_protegido` | `numeric(18,2)` | n?o |  |  | DF=0 |
| `taxa_media_orcada` | `numeric(14,6)` | sim |  |  |  |
| `taxa_do_dia` | `numeric(14,6)` | sim |  |  |  |
| `variacao_brl` | `numeric(18,2)` | sim |  |  |  |
| `UQ` | `(data,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (data, empresa_id, moeda_id)`

## `fechamento_processo`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E154

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `fechado_em` | `timestamptz` | n?o |  |  | DF=now() |
| `fechado_por` | `uuid` | n?o |  |  |  |
| `custo_previsto_brl` | `numeric(18,2)` | sim |  |  |  |
| `custo_realizado_brl` | `numeric(18,2)` | sim |  |  |  |
| `variacao_pct` | `numeric(8,2)` | sim |  |  |  |
| `taxa_cambio_media` | `numeric(14,6)` | sim |  |  |  |
| `fator_nacionalizacao` | `numeric(8,4)` | sim |  |  |  |
| `tributos_brl` | `numeric(18,2)` | sim |  |  |  |
| `tributos_recuperaveis_brl` | `numeric(18,2)` | sim |  |  |  |
| `custo_logistico_brl` | `numeric(18,2)` | sim |  |  |  |
| `custos_extras_brl` | `numeric(18,2)` | sim |  |  |  |
| `economia_vs_nacional_brl` | `numeric(18,2)` | sim |  |  |  |
| `economia_vs_nacional_pct` | `numeric(8,2)` | sim |  |  |  |
| `lead_time_total_dias` | `integer` | sim |  |  |  |
| `lead_time_por_etapa` | `jsonb` | n?o |  |  | DF='{}' |
| `memoria` | `jsonb` | n?o |  |  | DF='{}' |
| `licoes_md` | `text` | sim |  |  |  |

## `feriado`

- Arquivo: `dados_02_referencia.md`
- Criada em: E049

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `pais_id` | `uuid` | n?o |  |  |  |
| `uf_id` | `uuid` | sim |  |  |  |
| `data_inicio` | `date` | n?o |  |  |  |
| `data_fim` | `date` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o |  |  |  |
| `impacto_md` | `text` | sim |  |  |  |
| `fonte` | `text` | sim |  |  |  |
| `UQ` | `(pais_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (pais_id, data_inicio, nome)`

## `fonte_consumo`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E094

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fonte_id` | `uuid` | n?o |  |  |  |
| `execucao_id` | `uuid` | sim |  |  |  |
| `operacao` | `text` | n?o |  |  |  |
| `descricao` | `text` | sim |  |  |  |
| `creditos` | `numeric(14,2)` | sim |  |  |  |
| `custo_usd` | `numeric(12,6)` | sim |  |  |  |
| `resultados` | `integer` | sim |  |  |  |
| `usuario_id` | `uuid` | sim |  |  |  |
| `ocorrido_em` | `timestamptz` | n?o |  |  | DF=now() |
| `IDX` | `(fonte_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (fonte_id, ocorrido_em desc)`

## `fonte_dados`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E091

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `prioridade` | `smallint` | n?o |  |  | DF=100 |
| `nome` | `text` | n?o |  |  |  |
| `categoria` | `text` | n?o | categoria_fonte |  |  |
| `tipo` | `text` | n?o | tipo_fonte |  |  |
| `paga` | `boolean` | n?o |  |  | DF=false |
| `url_base` | `text` | sim |  |  |  |
| `url_documentacao` | `text` | sim |  |  |  |
| `variavel_segredo` | `text` | sim |  |  |  |
| `configuracao` | `jsonb` | n?o |  |  | DF='{}' |
| `frequencia_cron` | `text` | sim |  |  |  |
| `limite_requisicoes` | `text` | sim |  |  |  |
| `custo_por_consulta_usd` | `numeric(12,6)` | sim |  |  |  |
| `orcamento_mensal_usd` | `numeric(12,2)` | sim |  |  |  |
| `cobertura_md` | `text` | sim |  |  |  |
| `termos_uso_md` | `text` | sim |  |  |  |
| `ativa` | `boolean` | n?o |  |  | DF=false |
| `ultima_execucao_em` | `timestamptz` | sim |  |  |  |
| `ultima_situacao` | `text` | sim | status_execucao |  |  |

## `fonte_execucao`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E092

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fonte_id` | `uuid` | n?o |  |  |  |
| `gatilho` | `text` | n?o |  |  |  |
| `parametros` | `jsonb` | n?o |  |  | DF='{}' |
| `iniciada_em` | `timestamptz` | n?o |  |  | DF=now() |
| `concluida_em` | `timestamptz` | sim |  |  |  |
| `situacao` | `text` | n?o | status_execucao |  | DF='em_andamento' |
| `itens_lidos` | `integer` | n?o |  |  | DF=0 |
| `itens_novos` | `integer` | n?o |  |  | DF=0 |
| `itens_atualizados` | `integer` | n?o |  |  | DF=0 |
| `itens_duplicados` | `integer` | n?o |  |  | DF=0 |
| `itens_com_erro` | `integer` | n?o |  |  | DF=0 |
| `creditos_consumidos` | `numeric(14,2)` | sim |  |  |  |
| `custo_usd` | `numeric(12,4)` | sim |  |  |  |
| `erro_resumo` | `text` | sim |  |  |  |
| `solicitada_por` | `uuid` | sim |  |  |  |
| `correlacao_id` | `uuid` | n?o |  |  | DF=gen_random_uuid() |
| `IDX` | `(fonte_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (fonte_id, iniciada_em desc)`

## `fonte_item_bruto`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E093

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fonte_id` | `uuid` | n?o |  |  |  |
| `execucao_id` | `uuid` | n?o |  |  |  |
| `tipo_item` | `text` | n?o |  |  |  |
| `id_externo` | `text` | sim |  |  |  |
| `hash_conteudo` | `text` | n?o |  |  |  |
| `payload` | `jsonb` | n?o |  |  |  |
| `recebido_em` | `timestamptz` | n?o |  |  | DF=now() |
| `processado_em` | `timestamptz` | sim |  |  |  |
| `erro_processamento` | `text` | sim |  |  |  |
| `UQ` | `(fonte_id,` | sim |  |  |  |
| `[SEM` | `PADRAO:` | sim |  |  |  |

**Restri??es de linha**

- `UQ (fonte_id, tipo_item, hash_conteudo) · IDX (execucao_id) · IDX (processado_em) where processado_em is null`

## `fornecedor_alias`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E098

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `nome_bruto` | `text` | n?o |  |  |  |
| `nome_normalizado` | `text` | n?o |  |  |  |
| `idioma` | `text` | sim |  |  | DF='en' |
| `fonte_id` | `uuid` | sim |  |  |  |
| `confirmado` | `boolean` | n?o |  |  | DF=false |
| `UQ` | `(nome_normalizado,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (nome_normalizado, fornecedor_id) · IDX gin (nome_normalizado gin_trgm_ops)`

## `fornecedor_avaliacao`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E078

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `nota_qualidade` | `smallint` | sim |  |  |  |
| `nota_prazo` | `smallint` | sim |  |  |  |
| `nota_comunicacao` | `smallint` | sim |  |  |  |
| `nota_preco` | `smallint` | sim |  |  |  |
| `nota_documentos` | `smallint` | sim |  |  |  |
| `nota_flexibilidade` | `smallint` | sim |  |  |  |
| `compraria_de_novo` | `boolean` | sim |  |  |  |
| `comentario` | `text` | sim |  |  |  |
| `avaliado_por` | `uuid` | n?o |  |  |  |

## `fornecedor_certificacao`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E074

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o |  |  |  |
| `numero` | `text` | sim |  |  |  |
| `emissor` | `text` | sim |  |  |  |
| `emitido_em` | `date` | sim |  |  |  |
| `valido_ate` | `date` | sim |  |  |  |
| `verificado` | `boolean` | n?o |  |  | DF=false |
| `verificado_como` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `IDX` | `(valido_ate)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (valido_ate)`

## `fornecedor_classe_evidencia`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E102

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_evidencia_classe |  |  |
| `aponta_para` | `text` | n?o |  |  |  |
| `peso` | `smallint` | n?o |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `fonte_id` | `uuid` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `observado_em` | `date` | n?o |  |  |  |
| `registrado_por` | `uuid` | sim |  |  |  |
| `automatica` | `boolean` | n?o |  |  | DF=false |
| `IDX` | `(fornecedor_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (fornecedor_id)`

## `fornecedor_contato`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E072

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `cargo` | `text` | sim |  |  |  |
| `email` | `text` | sim |  |  |  |
| `telefone` | `text` | sim |  |  |  |
| `whatsapp` | `text` | sim |  |  |  |
| `wechat_id` | `text` | sim |  |  |  |
| `plataforma_id` | `text` | sim |  |  |  |
| `idioma` | `text` | sim |  |  | DF='en' |
| `fuso_horario` | `text` | sim |  |  | DF='Asia/Shanghai' |
| `principal` | `boolean` | n?o |  |  | DF=false |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `observacao` | `text` | sim |  |  |  |

## `fornecedor_dado_bancario`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E075

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `parceiro_id` | `uuid` | sim |  |  |  |
| `beneficiario` | `text` | n?o |  |  |  |
| `beneficiario_confere_razao_social` | `boolean` | n?o |  |  |  |
| `banco` | `text` | n?o |  |  |  |
| `swift` | `text` | n?o |  |  |  |
| `pais_banco_id` | `uuid` | n?o |  |  |  |
| `conta` | `text` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `endereco_banco` | `text` | sim |  |  |  |
| `verificado` | `boolean` | n?o |  |  | DF=false |
| `verificado_por` | `uuid` | sim |  |  |  |
| `verificado_em` | `timestamptz` | sim |  |  |  |
| `metodo_verificacao` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `substitui_id` | `uuid` | sim |  |  |  |
| `alterado_por` | `uuid` | n?o |  |  |  |
| `excecao_titular_por` | `uuid` | sim |  |  |  |
| `excecao_titular_motivo` | `text` | sim |  |  |  |
| `CK` | `(exatamente` | sim |  |  |  |

**Restri??es de linha**

- `CK (exatamente um entre fornecedor_id e parceiro_id)`

## `fornecedor_exterior`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E071

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome_en` | `text` | n?o |  |  |  |
| `nome_local` | `text` | sim |  |  |  |
| `nome_curto` | `text` | sim |  |  |  |
| `tipo_declarado` | `text` | n?o | tipo_declarado_fornecedor |  | DF='nao_informado' |
| `classe` | `text` | n?o | classe_fornecedor |  | DF='indefinido' |
| `classe_pontuacao` | `smallint` | n?o |  |  | DF=0 |
| `classe_revisada_por` | `uuid` | sim |  |  |  |
| `classe_revisada_em` | `timestamptz` | sim |  |  |  |
| `pais_id` | `uuid` | n?o |  |  |  |
| `provincia` | `text` | sim |  |  |  |
| `cidade` | `text` | sim |  |  |  |
| `endereco` | `text` | sim |  |  |  |
| `endereco_fabrica` | `text` | sim |  |  |  |
| `codigo_registro` | `text` | sim |  |  |  |
| `data_fundacao` | `date` | sim |  |  |  |
| `capital_registrado` | `text` | sim |  |  |  |
| `escopo_registrado` | `text` | sim |  |  |  |
| `funcionarios` | `integer` | sim |  |  |  |
| `capacidade_mensal` | `text` | sim |  |  |  |
| `area_m2` | `integer` | sim |  |  |  |
| `faturamento_declarado` | `text` | sim |  |  |  |
| `mercados` | `text[]` | sim |  |  | DF='{}' |
| `certificacoes` | `text[]` | sim |  |  | DF='{}' |
| `produtos_principais` | `text[]` | sim |  |  | DF='{}' |
| `categorias` | `text[]` | sim |  |  | DF='{}' |
| `site` | `text` | sim |  |  |  |
| `email_geral` | `text` | sim |  |  |  |
| `telefone` | `text` | sim |  |  |  |
| `grupo_id` | `uuid` | sim |  |  |  |
| `singu_fornecedor_id` | `uuid` | sim |  |  |  |
| `status` | `text` | n?o | status_fornecedor |  | DF='prospecto' |
| `origem` | `text` | n?o | origem_fornecedor |  |  |
| `origem_detalhe` | `text` | sim |  |  |  |
| `exporta_direto` | `boolean` | sim |  |  |  |
| `porto_embarque_id` | `uuid` | sim |  |  |  |
| `incoterm_usual` | `text` | sim |  |  |  |
| `moq_usual` | `text` | sim |  |  |  |
| `prazo_producao_dias` | `smallint` | sim |  |  |  |
| `condicao_pagamento_usual` | `text` | sim |  |  |  |
| `aceita_inspecao_terceiro` | `boolean` | sim |  |  |  |
| `aceita_trade_assurance` | `boolean` | sim |  |  |  |
| `tem_conta_verificada` | `boolean` | n?o |  |  | DF=false |
| `sancao_triado_em` | `timestamptz` | sim |  |  |  |
| `sancao_resultado` | `text` | n?o |  |  | DF='nao_triado' |
| `nota_geral` | `numeric(3,1)` | sim |  |  |  |
| `motivo_bloqueio` | `text` | sim |  |  |  |
| `observacao_md` | `text` | sim |  |  |  |
| `busca` | `tsvector` | sim |  |  |  |
| `IDX` | `(classe)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (classe) · IDX (status) · IDX (pais_id, cidade) · IDX gin (busca) · IDX gin (nome_en gin_trgm_ops)`

## `fornecedor_oferta`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E079

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `referencia_fornecedor` | `text` | sim |  |  |  |
| `tipo_produto` | `text` | sim |  |  |  |
| `preco_min` | `numeric(14,4)` | sim |  |  |  |
| `preco_max` | `numeric(14,4)` | sim |  |  |  |
| `moeda_id` | `uuid` | sim |  |  |  |
| `moq` | `integer` | sim |  |  |  |
| `unidade_id` | `uuid` | sim |  |  |  |
| `prazo_producao_dias` | `smallint` | sim |  |  |  |
| `url` | `text` | sim |  |  |  |
| `foto_url` | `text` | sim |  |  |  |
| `origem` | `text` | n?o |  |  |  |
| `coletado_em` | `date` | n?o |  |  |  |
| `IDX` | `(fornecedor_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (fornecedor_id) · IDX (produto_id)`

## `fornecedor_perfil_plataforma`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E073

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `plataforma` | `text` | n?o | plataforma_fornecedor |  |  |
| `url` | `text` | n?o |  |  |  |
| `id_externo` | `text` | sim |  |  |  |
| `tipo_empresa_declarado` | `text` | sim |  |  |  |
| `auditada` | `boolean` | n?o |  |  | DF=false |
| `auditora` | `text` | sim |  |  |  |
| `selos` | `text[]` | sim |  |  | DF='{}' |
| `anos_na_plataforma` | `smallint` | sim |  |  |  |
| `tempo_resposta_h` | `numeric(5,1)` | sim |  |  |  |
| `nota` | `numeric(3,1)` | sim |  |  |  |
| `funcionarios` | `integer` | sim |  |  |  |
| `area_m2` | `integer` | sim |  |  |  |
| `dados` | `jsonb` | n?o |  |  | DF='{}' |
| `relatorio_auditoria_anexo_id` | `uuid` | sim |  |  |  |
| `coletado_em` | `date` | n?o |  |  |  |
| `UQ` | `(fornecedor_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (fornecedor_id, plataforma)`

## `glossario_termo`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E161

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `termo` | `text` | n?o |  |  |  |
| `sigla` | `text` | sim |  |  |  |
| `termo_en` | `text` | sim |  |  |  |
| `termo_zh` | `text` | sim |  |  |  |
| `definicao` | `text` | n?o |  |  |  |
| `exemplo` | `text` | sim |  |  |  |
| `categoria` | `text` | n?o | categoria_termo |  |  |
| `ver_tambem` | `text[]` | sim |  |  | DF='{}' |
| `artigo_id` | `uuid` | sim |  |  |  |
| `busca` | `tsvector` | sim |  |  |  |
| `IDX` | `gin` | sim |  |  |  |

**Restri??es de linha**

- `IDX gin (busca) · IDX (sigla)`

## `homologacao_anatel`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E103

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `numero_homologacao` | `text` | n?o |  |  |  |
| `data_homologacao` | `date` | sim |  |  |  |
| `validade` | `date` | sim |  |  |  |
| `solicitante_cnpj` | `text` | n?o |  |  |  |
| `solicitante_nome` | `text` | sim |  |  |  |
| `fabricante_nome` | `text` | n?o |  |  |  |
| `fabricante_pais` | `text` | sim |  |  |  |
| `modelo` | `text` | sim |  |  |  |
| `nome_comercial` | `text` | sim |  |  |  |
| `tipo_produto` | `text` | sim |  |  |  |
| `categoria` | `text` | sim |  |  |  |
| `importador_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `execucao_id` | `uuid` | sim |  |  |  |
| `IDX` | `(solicitante_cnpj)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (solicitante_cnpj) · IDX (fornecedor_id) · IDX gin (fabricante_nome gin_trgm_ops)`

## `icms_uf`

- Arquivo: `dados_02_referencia.md`
- Criada em: E053

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `uf_id` | `uuid` | n?o |  |  |  |
| `aliquota_interna_pct` | `numeric(6,2)` | n?o |  |  |  |
| `fcp_pct` | `numeric(6,2)` | n?o |  |  | DF=0 |
| `aliquota_interestadual_importado_pct` | `numeric(6,2)` | n?o |  |  | DF=4 |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `base_legal` | `text` | sim |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `UQ` | `(uf_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (uf_id, vigencia_inicio)`

## `importacao_arquivo`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E107

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fonte_id` | `uuid` | n?o |  |  |  |
| `layout_id` | `uuid` | sim |  |  |  |
| `execucao_id` | `uuid` | sim |  |  |  |
| `anexo_id` | `uuid` | n?o |  |  |  |
| `nome_arquivo` | `text` | n?o |  |  |  |
| `hash_arquivo` | `text` | n?o |  |  |  |
| `alvo_importador_id` | `uuid` | sim |  |  |  |
| `periodo_inicio` | `date` | sim |  |  |  |
| `periodo_fim` | `date` | sim |  |  |  |
| `status` | `text` | n?o | status_importacao_arquivo |  | DF='enviado' |
| `linhas_total` | `integer` | sim |  |  |  |
| `linhas_ok` | `integer` | sim |  |  |  |
| `linhas_duplicadas` | `integer` | sim |  |  |  |
| `linhas_com_erro` | `integer` | sim |  |  |  |
| `enviado_por` | `uuid` | n?o |  |  |  |
| `concluido_em` | `timestamptz` | sim |  |  |  |
| `UQ` | `(fonte_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (fonte_id, hash_arquivo) where status <> 'desfeito'`

## `importacao_arquivo_erro`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E107

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `importacao_id` | `uuid` | n?o |  |  |  |
| `linha` | `integer` | n?o |  |  |  |
| `coluna` | `text` | sim |  |  |  |
| `valor` | `text` | sim |  |  |  |
| `mensagem` | `text` | n?o |  |  |  |
| `[SEM` | `PADRAO:` | sim |  |  |  |

## `importador_alias`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E098

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `importador_id` | `uuid` | n?o |  |  |  |
| `nome_bruto` | `text` | n?o |  |  |  |
| `nome_normalizado` | `text` | n?o |  |  |  |
| `fonte_id` | `uuid` | sim |  |  |  |
| `confirmado` | `boolean` | n?o |  |  | DF=false |
| `UQ` | `(nome_normalizado,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (nome_normalizado, importador_id) · IDX gin (nome_normalizado gin_trgm_ops)`

## `importador_cnpj`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E096

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `importador_id` | `uuid` | n?o |  |  |  |
| `cnpj` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o |  |  |  |
| `razao_social` | `text` | sim |  |  |  |
| `nome_fantasia` | `text` | sim |  |  |  |
| `uf_id` | `uuid` | sim |  |  |  |
| `cidade` | `text` | sim |  |  |  |
| `endereco` | `text` | sim |  |  |  |
| `data_abertura` | `date` | sim |  |  |  |
| `situacao_cadastral` | `text` | sim |  |  |  |
| `cnae_principal` | `text` | sim |  |  |  |
| `radar_situacao` | `text` | sim |  |  |  |
| `radar_modalidade` | `text` | sim |  |  |  |
| `radar_consultado_em` | `date` | sim |  |  |  |
| `vinculo_evidencia` | `text` | sim |  |  |  |
| `consultado_em` | `timestamptz` | sim |  |  |  |
| `fonte_id` | `uuid` | sim |  |  |  |
| `IDX` | `(importador_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (importador_id)`

## `importador_nacional`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E095

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome_comercial` | `text` | n?o |  |  |  |
| `razao_social_principal` | `text` | sim |  |  |  |
| `papel` | `text` | n?o | papel_importador |  |  |
| `grupo_economico` | `text` | sim |  |  |  |
| `site` | `text` | sim |  |  |  |
| `segmento` | `text` | sim |  |  |  |
| `monitorado` | `boolean` | n?o |  |  | DF=true |
| `prioridade` | `smallint` | n?o |  |  | DF=3 |
| `singu_fornecedor_id` | `uuid` | sim |  |  |  |
| `observacao_md` | `text` | sim |  |  |  |

## `incoterm`

- Arquivo: `dados_02_referencia.md`
- Criada em: E043

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `versao` | `text` | n?o |  |  | DF='2020' |
| `so_aquaviario` | `boolean` | n?o |  |  | DF=false |
| `frete_por_conta` | `text` | n?o |  |  |  |
| `seguro_por_conta` | `text` | n?o |  |  |  |
| `desembaraco_exportacao` | `text` | n?o |  |  |  |
| `transferencia_risco` | `text` | n?o |  |  |  |
| `responsabilidades` | `jsonb` | n?o |  |  | DF='{}' |
| `recomendado` | `boolean` | n?o |  |  | DF=false |
| `orientacao_md` | `text` | sim |  |  |  |
| `ordem` | `smallint` | sim |  |  |  |

## `indice_frete`

- Arquivo: `dados_07_logistica.md`
- Criada em: E135

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `data` | `date` | n?o |  |  |  |
| `valor` | `numeric(14,2)` | n?o |  |  |  |
| `unidade` | `text` | n?o |  |  |  |
| `rota` | `text` | sim |  |  |  |
| `fonte_id` | `uuid` | sim |  |  |  |
| `UQ` | `(codigo,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (codigo, data)`

## `inspecao`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E088

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `pedido_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_inspecao |  |  |
| `parceiro_id` | `uuid` | sim |  |  |  |
| `data_agendada` | `date` | sim |  |  |  |
| `data_realizada` | `date` | sim |  |  |  |
| `local` | `text` | sim |  |  |  |
| `aql_nivel_inspecao` | `text` | sim |  |  | DF='II' |
| `aql_critico` | `numeric(4,2)` | sim |  |  | DF=0 |
| `aql_maior` | `numeric(4,2)` | sim |  |  | DF=2.5 |
| `aql_menor` | `numeric(4,2)` | sim |  |  | DF=4.0 |
| `tamanho_lote` | `integer` | sim |  |  |  |
| `tamanho_amostra` | `integer` | sim |  |  |  |
| `aceite_maior` | `integer` | sim |  |  |  |
| `aceite_menor` | `integer` | sim |  |  |  |
| `defeitos_criticos` | `integer` | sim |  |  |  |
| `defeitos_maiores` | `integer` | sim |  |  |  |
| `defeitos_menores` | `integer` | sim |  |  |  |
| `pct_produzido` | `numeric(5,2)` | sim |  |  |  |
| `pct_embalado` | `numeric(5,2)` | sim |  |  |  |
| `status` | `text` | n?o | status_inspecao |  | DF='a_agendar' |
| `custo` | `numeric(12,2)` | sim |  |  |  |
| `moeda_id` | `uuid` | sim |  |  |  |
| `relatorio_anexo_id` | `uuid` | sim |  |  |  |
| `parecer_md` | `text` | sim |  |  |  |
| `acao_corretiva_md` | `text` | sim |  |  |  |
| `reinspecao_de_id` | `uuid` | sim |  |  |  |
| `libera_embarque` | `boolean` | sim |  |  |  |
| `decidido_por` | `uuid` | sim |  |  |  |
| `decidido_em` | `timestamptz` | sim |  |  |  |
| `excecao_agendamento_md` | `text` | sim |  |  |  |

## `inspecao_item`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E089

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `inspecao_id` | `uuid` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `grupo` | `text` | sim |  |  |  |
| `criterio` | `text` | n?o |  |  |  |
| `especificado` | `text` | sim |  |  |  |
| `encontrado` | `text` | sim |  |  |  |
| `resultado` | `text` | n?o | resposta_checklist |  | DF='pendente' |
| `gravidade` | `text` | sim |  |  |  |
| `foto_anexo_id` | `uuid` | sim |  |  |  |

## `integracao_chamada_log`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E039

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `destino` | `text` | n?o |  |  |  |
| `operacao` | `text` | n?o |  |  |  |
| `metodo` | `text` | n?o |  |  |  |
| `url_sem_segredo` | `text` | n?o |  |  |  |
| `status_http` | `integer` | sim |  |  |  |
| `duracao_ms` | `integer` | sim |  |  |  |
| `tentativa` | `smallint` | n?o |  |  | DF=1 |
| `erro` | `text` | sim |  |  |  |
| `correlacao_id` | `uuid` | sim |  |  |  |
| `execucao_id` | `uuid` | sim |  |  |  |
| `ocorrido_em` | `timestamptz` | n?o |  |  | DF=now() |
| `IDX` | `(destino,` | sim |  |  |  |
| `[SEM` | `PADRAO:` | sim |  |  |  |

**Restri??es de linha**

- `IDX (destino, ocorrido_em desc) · IDX (correlacao_id)`

## `interacao_fornecedor`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E086

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `contato_id` | `uuid` | sim |  |  |  |
| `canal` | `text` | n?o | canal_contato |  |  |
| `direcao` | `text` | n?o |  |  |  |
| `assunto` | `text` | sim |  |  |  |
| `resumo` | `text` | n?o |  |  |  |
| `texto` | `text` | sim |  |  |  |
| `ocorrida_em` | `timestamptz` | n?o |  |  | DF=now() |
| `entidade_tipo` | `text` | sim |  |  |  |
| `entidade_id` | `uuid` | sim |  |  |  |
| `compromisso_assumido` | `text` | sim |  |  |  |
| `proxima_acao` | `text` | sim |  |  |  |
| `proxima_acao_em` | `date` | sim |  |  |  |
| `usuario_id` | `uuid` | sim |  |  |  |
| `proxima_acao_feita_em` | `timestamptz` | sim |  |  |  |
| `IDX` | `(fornecedor_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (fornecedor_id, ocorrida_em desc) · IDX (proxima_acao_em) where proxima_acao_em is not null`

## `kanban_etapa`

- Arquivo: `dados_06_processo.md`
- Criada em: E109

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `nome_curto` | `text` | sim |  |  |  |
| `macrofase` | `text` | n?o | macrofase |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `cor` | `text` | sim |  |  |  |
| `sla_dias` | `smallint` | sim |  |  |  |
| `sla_critico_dias` | `smallint` | sim |  |  |  |
| `sla_origem` | `text` | n?o |  |  | DF='fixo' |
| `limite_wip` | `smallint` | sim |  |  |  |
| `aplica_modais` | `text[]` | sim |  |  | DF='{}' |
| `aplica_modalidades` | `text[]` | sim |  |  | DF='{}' |
| `orientacao_md` | `text` | sim |  |  |  |
| `artigo_id` | `uuid` | sim |  |  |  |
| `marco_entrada_codigo` | `text` | sim |  |  |  |
| `marco_saida_codigo` | `text` | sim |  |  |  |
| `terminal` | `boolean` | n?o |  |  | DF=false |
| `sistema` | `boolean` | n?o |  |  | DF=false |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `UQ` | `(ordem)` | sim |  |  |  |

**Restri??es de linha**

- `UQ (ordem) where ativo`

## `kanban_etapa_item_modelo`

- Arquivo: `dados_06_processo.md`
- Criada em: E110

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `etapa_id` | `uuid` | n?o |  |  |  |
| `codigo` | `text` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `ajuda_md` | `text` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_item_checklist |  | DF='manual' |
| `obrigatorio` | `boolean` | n?o |  |  | DF=true |
| `documento_tipo_id` | `uuid` | sim |  |  |  |
| `campo_referencia` | `text` | sim |  |  |  |
| `verificacao_modelo_id` | `uuid` | sim |  |  |  |
| `papel_responsavel` | `text` | sim | papel_no_processo |  |  |
| `prazo_dias_na_etapa` | `smallint` | sim |  |  |  |
| `aplica_modais` | `text[]` | sim |  |  | DF='{}' |
| `aplica_modalidades` | `text[]` | sim |  |  | DF='{}' |
| `condicao` | `text` | sim | condicao_item_checklist |  |  |
| `risco_catalogo_id` | `uuid` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `UQ` | `(etapa_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (etapa_id, codigo)`

## `layout_importacao`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E106

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `fonte_id` | `uuid` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `formato` | `text` | n?o |  |  |  |
| `separador` | `text` | sim |  |  |  |
| `codificacao` | `text` | sim |  |  | DF='utf-8' |
| `linha_cabecalho` | `smallint` | n?o |  |  | DF=1 |
| `formato_data` | `text` | sim |  |  |  |
| `separador_decimal` | `text` | sim |  |  | DF='.' |
| `mapeamento` | `jsonb` | n?o |  |  |  |
| `transformacoes` | `jsonb` | n?o |  |  | DF='{}' |
| `padrao` | `boolean` | n?o |  |  | DF=false |
| `UQ` | `(fonte_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (fonte_id, nome)`

## `licao_aprendida`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E165

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | sim |  |  |  |
| `ocorrencia_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `categoria` | `text` | n?o | categoria_risco |  |  |
| `o_que_aconteceu_md` | `text` | n?o |  |  |  |
| `o_que_fazer_diferente_md` | `text` | n?o |  |  |  |
| `virou_item_de_checklist` | `boolean` | n?o |  |  | DF=false |
| `kanban_item_modelo_id` | `uuid` | sim |  |  |  |
| `registrada_por` | `uuid` | n?o |  |  |  |

## `licenca`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E137

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `processo_item_id` | `uuid` | sim |  |  |  |
| `ncm_exigencia_id` | `uuid` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_licenca |  |  |
| `orgao_id` | `uuid` | n?o |  |  |  |
| `numero` | `text` | sim |  |  |  |
| `solicitada_em` | `date` | sim |  |  |  |
| `deferida_em` | `date` | sim |  |  |  |
| `valida_ate` | `date` | sim |  |  |  |
| `valida_para_embarque_ate` | `date` | sim |  |  |  |
| `status` | `text` | n?o | status_licenca |  | DF='a_solicitar' |
| `bloqueia_embarque` | `boolean` | n?o |  |  | DF=false |
| `custo_brl` | `numeric(12,2)` | sim |  |  |  |
| `exigencia_md` | `text` | sim |  |  |  |
| `responsavel_parceiro_id` | `uuid` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `IDX` | `(processo_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id) · IDX (status) · IDX (valida_ate)`

## `link_publico`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E034

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `tipo` | `text` | n?o | tipo_link_publico |  |  |
| `entidade_tipo` | `text` | n?o |  |  |  |
| `entidade_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `token_hash` | `text` | n?o |  |  |  |
| `destinatario_nome` | `text` | sim |  |  |  |
| `destinatario_email` | `text` | sim |  |  |  |
| `idioma` | `text` | n?o |  |  | DF='pt' |
| `expira_em` | `timestamptz` | n?o |  |  |  |
| `revogado_em` | `timestamptz` | sim |  |  |  |
| `revogado_por` | `uuid` | sim |  |  |  |
| `acessos` | `integer` | n?o |  |  | DF=0 |
| `ultimo_acesso_em` | `timestamptz` | sim |  |  |  |
| `IDX` | `(entidade_tipo,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (entidade_tipo, entidade_id)`

## `lista_sourcing`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E080

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `nome` | `text` | n?o |  |  |  |
| `produto_buscado` | `text` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `plataforma` | `text` | n?o | plataforma_fornecedor |  |  |
| `criterios_md` | `text` | sim |  |  |  |
| `url_busca` | `text` | sim |  |  |  |
| `coletada_em` | `date` | n?o |  |  |  |
| `total_na_fonte` | `integer` | sim |  |  |  |
| `total_coletado` | `integer` | sim |  |  |  |
| `limites_md` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `responsavel_id` | `uuid` | sim |  |  |  |

## `lista_sourcing_item`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E080

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `lista_id` | `uuid` | n?o |  |  |  |
| `posicao` | `integer` | sim |  |  |  |
| `nome_bruto` | `text` | n?o |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `url_perfil` | `text` | sim |  |  |  |
| `funcionarios` | `integer` | sim |  |  |  |
| `area_m2` | `integer` | sim |  |  |  |
| `anos_plataforma` | `smallint` | sim |  |  |  |
| `auditora` | `text` | sim |  |  |  |
| `selos` | `text[]` | sim |  |  | DF='{}' |
| `tempo_resposta_h` | `numeric(5,1)` | sim |  |  |  |
| `menor_preco_usd` | `numeric(14,4)` | sim |  |  |  |
| `menor_moq` | `integer` | sim |  |  |  |
| `exemplos` | `jsonb` | n?o |  |  | DF='[]' |
| `tem_trading_no_nome` | `boolean` | n?o |  |  | DF=false |
| `status` | `text` | n?o |  |  | DF='novo' |
| `motivo` | `text` | sim |  |  |  |
| `IDX` | `(lista_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (lista_id, posicao)`

## `local_logistico`

- Arquivo: `dados_02_referencia.md`
- Criada em: E045

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `tipo` | `text` | n?o | tipo_local_logistico |  |  |
| `unlocode` | `text` | sim |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `nome_alternativos` | `text[]` | sim |  |  | DF='{}' |
| `cidade` | `text` | sim |  |  |  |
| `uf_id` | `uuid` | sim |  |  |  |
| `pais_id` | `uuid` | n?o |  |  |  |
| `pai_id` | `uuid` | sim |  |  |  |
| `operador` | `text` | sim |  |  |  |
| `codigo_urf` | `text` | sim |  |  |  |
| `codigo_recinto` | `text` | sim |  |  |  |
| `latitude` | `numeric(9,6)` | sim |  |  |  |
| `longitude` | `numeric(9,6)` | sim |  |  |  |
| `site` | `text` | sim |  |  |  |
| `url_programacao_navios` | `text` | sim |  |  |  |
| `recebe_asia_direto` | `boolean` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `IDX` | `(pais_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (pais_id, tipo) · IDX gin (nome_alternativos)`

## `marco_tipo`

- Arquivo: `dados_06_processo.md`
- Criada em: E111

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `nome_en` | `text` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `etapa_codigo` | `text` | n?o |  |  |  |
| `vem_do_rastreio` | `boolean` | n?o |  |  | DF=false |
| `evento_rastreio_codigo` | `text` | sim |  |  |  |
| `obrigatorio` | `boolean` | n?o |  |  | DF=true |
| `aplica_modais` | `text[]` | sim |  |  | DF='{}' |

## `marketplace_catalogo`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E267

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `plataforma` | `text` | n?o | plataforma_fornecedor |  |  |
| `nome` | `text` | n?o |  |  |  |
| `pais` | `text` | n?o |  |  | DF='CN' |
| `url_base` | `text` | n?o |  |  |  |
| `idiomas` | `text[]` | n?o |  |  | DF='{en}' |
| `url_busca_padrao` | `text` | sim |  |  |  |
| `parametros` | `jsonb` | n?o |  |  | DF='{}' |
| `seletores` | `jsonb` | n?o |  |  | DF='{}' |
| `paginas_por_busca` | `smallint` | n?o |  |  | DF=5 |
| `intervalo_ms` | `integer` | n?o |  |  | DF=3000 |
| `respeita_robots` | `boolean` | n?o |  |  | DF=true |
| `termos_uso_md` | `text` | sim |  |  |  |
| `modo` | `text` | n?o |  |  | DF='manual' |
| `api_url` | `text` | sim |  |  |  |
| `api_variavel_segredo` | `text` | sim |  |  |  |
| `liberado_por_id` | `uuid` | sim |  |  |  |
| `liberado_em` | `timestamptz` | sim |  |  |  |
| `nota_liberacao_md` | `text` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `conferido_estado` | `text` | sim |  |  |  |

## `medida_defesa_comercial`

- Arquivo: `dados_02_referencia.md`
- Criada em: E057

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `tipo` | `text` | n?o | tipo_medida_defesa |  |  |
| `ncm_prefixo` | `text` | n?o |  |  |  |
| `produto_descricao` | `text` | n?o |  |  |  |
| `pais_origem_id` | `uuid` | n?o |  |  |  |
| `tipo_direito` | `text` | n?o | tipo_aliquota |  |  |
| `valor` | `numeric(14,4)` | n?o |  |  |  |
| `unidade` | `text` | n?o |  |  |  |
| `excecoes` | `jsonb` | sim |  |  | DF='[]' |
| `ato_normativo` | `text` | n?o |  |  |  |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `IDX` | `(ncm_prefixo` | sim |  |  |  |

**Restri??es de linha**

- `IDX (ncm_prefixo text_pattern_ops, pais_origem_id)`

## `modelo_mensagem`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E087

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `finalidade` | `text` | n?o | finalidade_mensagem |  |  |
| `idioma` | `text` | n?o |  |  |  |
| `assunto` | `text` | sim |  |  |  |
| `corpo` | `text` | n?o |  |  |  |
| `variaveis` | `text[]` | n?o |  |  | DF='{}' |
| `orientacao_md` | `text` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `moeda`

- Arquivo: `dados_02_referencia.md`
- Criada em: E042

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `simbolo` | `text` | sim |  |  |  |
| `codigo_bcb` | `text` | sim |  |  |  |
| `casas_decimais` | `smallint` | n?o |  |  | DF=2 |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `monitoramento`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E105

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `nome` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_monitoramento |  |  |
| `importador_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `ncm_codigo` | `text` | sim |  |  |  |
| `palavra_chave` | `text` | sim |  |  |  |
| `fontes` | `uuid[]` | n?o |  |  | DF='{}' |
| `frequencia_cron` | `text` | n?o |  |  | DF='0 |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `notificar_usuarios` | `uuid[]` | sim |  |  | DF='{}' |
| `ultima_rodada_em` | `timestamptz` | sim |  |  |  |
| `resumo_ultima_rodada` | `jsonb` | sim |  |  |  |

## `monitoramento_achado`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E105

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `monitoramento_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_achado |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `descricao` | `text` | sim |  |  |  |
| `dados` | `jsonb` | n?o |  |  | DF='{}' |
| `importador_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `detectado_em` | `timestamptz` | n?o |  |  | DF=now() |
| `visto_por` | `uuid` | sim |  |  |  |
| `visto_em` | `timestamptz` | sim |  |  |  |
| `acao_tomada` | `text` | sim |  |  |  |
| `IDX` | `(monitoramento_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (monitoramento_id, detectado_em desc)`

## `ncm`

- Arquivo: `dados_02_referencia.md`
- Criada em: E050

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `descricao_completa` | `text` | sim |  |  |  |
| `capitulo` | `text` | n?o |  |  |  |
| `posicao` | `text` | n?o |  |  |  |
| `subposicao` | `text` | n?o |  |  |  |
| `unidade_estatistica` | `text` | sim |  |  |  |
| `vigencia_inicio` | `date` | sim |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `gifts_ncm_id` | `uuid` | sim |  |  |  |
| `busca` | `tsvector` | sim |  |  |  |
| `IDX` | `(capitulo)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (capitulo) · IDX gin (busca)`

## `ncm_aliquota`

- Arquivo: `dados_02_referencia.md`
- Criada em: E052

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `ncm_id` | `uuid` | n?o |  |  |  |
| `tributo_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_aliquota |  | DF='ad_valorem' |
| `aliquota_pct` | `numeric(8,4)` | sim |  |  |  |
| `valor_especifico` | `numeric(14,4)` | sim |  |  |  |
| `unidade_especifica` | `text` | sim |  |  |  |
| `ex_codigo` | `text` | sim |  |  |  |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `fonte` | `text` | n?o |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `UQ` | `(ncm_id,` | sim |  |  |  |
| `IDX` | `(ncm_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (ncm_id, tributo_id, ex_codigo, vigencia_inicio) nulls not distinct`
- `IDX (ncm_id, tributo_id, vigencia_inicio desc)`

## `ncm_exigencia`

- Arquivo: `dados_02_referencia.md`
- Criada em: E056

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `ncm_prefixo` | `text` | n?o |  |  |  |
| `orgao_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_exigencia |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `condicao` | `text` | sim |  |  |  |
| `momento` | `text` | n?o | momento_exigencia |  |  |
| `prazo_tipico_dias` | `smallint` | sim |  |  |  |
| `custo_tipico_brl` | `numeric(12,2)` | sim |  |  |  |
| `bloqueia_embarque` | `boolean` | n?o |  |  | DF=false |
| `base_legal` | `text` | sim |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `vigencia_inicio` | `date` | sim |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `UQ` | `(ncm_prefixo,` | sim |  |  |  |
| `IDX` | `(ncm_prefixo` | sim |  |  |  |

**Restri??es de linha**

- `UQ (ncm_prefixo, orgao_id, tipo, fonte_url) nulls not distinct`
- `IDX (ncm_prefixo text_pattern_ops)`

## `nota_fiscal`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E141

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_nota_fiscal |  |  |
| `numero` | `text` | n?o |  |  |  |
| `serie` | `text` | sim |  |  |  |
| `chave_acesso` | `text` | sim |  |  |  |
| `data_emissao` | `date` | n?o |  |  |  |
| `emitente_cnpj` | `text` | n?o |  |  |  |
| `emitente_nome` | `text` | sim |  |  |  |
| `destinatario_cnpj` | `text` | sim |  |  |  |
| `cfop` | `text` | sim |  |  |  |
| `valor_produtos` | `numeric(18,2)` | sim |  |  |  |
| `valor_total` | `numeric(18,2)` | n?o |  |  |  |
| `valor_icms` | `numeric(18,2)` | sim |  |  |  |
| `valor_ipi` | `numeric(18,2)` | sim |  |  |  |
| `conferida` | `boolean` | n?o |  |  | DF=false |
| `divergencias_md` | `text` | sim |  |  |  |
| `xml_anexo_id` | `uuid` | sim |  |  |  |
| `pdf_anexo_id` | `uuid` | sim |  |  |  |
| `finance_documento_id` | `uuid` | sim |  |  |  |
| `IDX` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id, tipo)`

## `notification_preferences`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E027

_Tabela sem colunas declaradas no contrato._

## `notifications`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E027

_Tabela sem colunas declaradas no contrato._

## `numerario`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E142

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `processo_id` | `uuid` | n?o |  |  |  |
| `parceiro_id` | `uuid` | n?o |  |  |  |
| `solicitado_em` | `date` | n?o |  |  |  |
| `valor_solicitado` | `numeric(18,2)` | n?o |  |  |  |
| `previsao_itens` | `jsonb` | n?o |  |  | DF='[]' |
| `valor_estimado_sistema` | `numeric(18,2)` | sim |  |  |  |
| `diferenca_pct` | `numeric(6,2)` | sim |  |  |  |
| `vencimento` | `date` | sim |  |  |  |
| `status` | `text` | n?o | status_numerario |  | DF='solicitado' |
| `aprovado_por` | `uuid` | sim |  |  |  |
| `aprovado_em` | `timestamptz` | sim |  |  |  |
| `pago_em` | `date` | sim |  |  |  |
| `valor_pago` | `numeric(18,2)` | sim |  |  |  |
| `comprovante_anexo_id` | `uuid` | sim |  |  |  |
| `finance_conta_pagar_id` | `uuid` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `IDX` | `(processo_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id) · IDX (status, vencimento)`

## `ocorrencia`

- Arquivo: `dados_06_processo.md`
- Criada em: E123

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `processo_id` | `uuid` | n?o |  |  |  |
| `embarque_id` | `uuid` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_ocorrencia |  |  |
| `severidade` | `text` | n?o | severidade |  | DF='media' |
| `titulo` | `text` | n?o |  |  |  |
| `descricao_md` | `text` | sim |  |  |  |
| `aberta_em` | `timestamptz` | n?o |  |  | DF=now() |
| `detectada_por` | `text` | n?o |  |  | DF='pessoa' |
| `responsavel_id` | `uuid` | sim |  |  |  |
| `parceiro_id` | `uuid` | sim |  |  |  |
| `impacto_dias` | `integer` | sim |  |  |  |
| `impacto_custo_brl` | `numeric(14,2)` | sim |  |  |  |
| `status` | `text` | n?o | status_ocorrencia |  | DF='aberta' |
| `plano_acao_md` | `text` | sim |  |  |  |
| `prazo_solucao` | `date` | sim |  |  |  |
| `solucao_md` | `text` | sim |  |  |  |
| `causa_raiz` | `text` | sim |  |  |  |
| `encerrada_em` | `timestamptz` | sim |  |  |  |
| `risco_catalogo_id` | `uuid` | sim |  |  |  |
| `IDX` | `(processo_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id) · IDX (status, severidade)`

## `organizations`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E018

_Tabela sem colunas declaradas no contrato._

## `orgao_anuente`

- Arquivo: `dados_02_referencia.md`
- Criada em: E056

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `sigla` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `site` | `text` | sim |  |  |  |
| `sistema_licenca` | `text` | sim |  |  |  |
| `orientacao_md` | `text` | sim |  |  |  |

## `outbox`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E022

_Tabela sem colunas declaradas no contrato._

## `outbox_entregas`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E022

_Tabela sem colunas declaradas no contrato._

## `pagamento_exterior`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E147

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `pedido_id` | `uuid` | sim |  |  |  |
| `embarque_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `parceiro_id` | `uuid` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_pagamento_exterior |  |  |
| `modalidade` | `text` | n?o | modalidade_pagamento_cambio |  | DF='antecipado' |
| `percentual` | `numeric(5,2)` | sim |  |  |  |
| `valor` | `numeric(18,2)` | n?o |  |  |  |
| `valor_base_invoice` | `numeric(18,2)` | sim |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `gatilho` | `text` | sim | gatilho_pagamento |  |  |
| `vencimento_previsto` | `date` | sim |  |  |  |
| `dado_bancario_id` | `uuid` | sim |  |  |  |
| `status` | `text` | n?o | status_pagamento |  | DF='previsto' |
| `condicao_cumprida` | `boolean` | n?o |  |  | DF=false |
| `condicao_evidencia_id` | `uuid` | sim |  |  |  |
| `liberado_por` | `uuid` | sim |  |  |  |
| `liberado_em` | `timestamptz` | sim |  |  |  |
| `segundo_aprovador_id` | `uuid` | sim |  |  |  |
| `segundo_aprovado_em` | `timestamptz` | sim |  |  |  |
| `conta_conferida_no_envio_em` | `timestamptz` | sim |  |  |  |
| `contrato_cambio_id` | `uuid` | sim |  |  |  |
| `pago_em` | `date` | sim |  |  |  |
| `swift_anexo_id` | `uuid` | sim |  |  |  |
| `confirmado_em` | `date` | sim |  |  |  |
| `evento_solicitacao_id` | `uuid` | sim |  |  |  |
| `finance_conta_pagar_id` | `uuid` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `CK` | `(fornecedor_id` | sim |  |  |  |
| `IDX` | `(processo_id)` | sim |  |  |  |

**Restri??es de linha**

- `CK (fornecedor_id is not null or parceiro_id is not null)`
- `IDX (processo_id) · IDX (status, vencimento_previsto)`

## `pais`

- Arquivo: `dados_02_referencia.md`
- Criada em: E041

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo_iso2` | `text` | n?o |  |  |  |
| `codigo_iso3` | `text` | n?o |  |  |  |
| `codigo_bacen` | `text` | sim |  |  |  |
| `nome_pt` | `text` | n?o |  |  |  |
| `nome_en` | `text` | n?o |  |  |  |
| `nome_local` | `text` | sim |  |  |  |
| `acordo_preferencial` | `boolean` | n?o |  |  | DF=false |
| `observacao` | `text` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `parametro_fiscal`

- Arquivo: `dados_02_referencia.md`
- Criada em: E054

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `chave` | `text` | n?o |  |  |  |
| `valor_numero` | `numeric(18,6)` | sim |  |  |  |
| `valor_json` | `jsonb` | sim |  |  |  |
| `unidade` | `text` | sim |  |  |  |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `base_legal` | `text` | n?o |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `conferido_por` | `uuid` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `UQ` | `(chave,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (chave, vigencia_inicio)`

## `parceiro`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E063

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `tipo` | `text` | n?o | tipo_parceiro |  |  |
| `razao_social` | `text` | n?o |  |  |  |
| `nome_fantasia` | `text` | sim |  |  |  |
| `documento` | `text` | sim |  |  |  |
| `singu_fornecedor_id` | `uuid` | sim |  |  |  |
| `singu_transportadora_id` | `uuid` | sim |  |  |  |
| `pais_id` | `uuid` | n?o |  |  |  |
| `uf_id` | `uuid` | sim |  |  |  |
| `cidade` | `text` | sim |  |  |  |
| `endereco` | `text` | sim |  |  |  |
| `site` | `text` | sim |  |  |  |
| `scac` | `text` | sim |  |  |  |
| `prefixos_conteiner` | `text[]` | sim |  |  | DF='{}' |
| `iata` | `text` | sim |  |  |  |
| `atende_locais` | `uuid[]` | sim |  |  | DF='{}' |
| `nota` | `numeric(3,1)` | sim |  |  |  |
| `condicoes_md` | `text` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `IDX` | `(tipo,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (tipo, ativo)`

## `parceiro_avaliacao`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E066

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `parceiro_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `nota_prazo` | `smallint` | sim |  |  |  |
| `nota_comunicacao` | `smallint` | sim |  |  |  |
| `nota_custo` | `smallint` | sim |  |  |  |
| `nota_qualidade` | `smallint` | sim |  |  |  |
| `comentario` | `text` | sim |  |  |  |
| `avaliado_por` | `uuid` | n?o |  |  |  |

## `parceiro_contato`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E064

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `parceiro_id` | `uuid` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `cargo` | `text` | sim |  |  |  |
| `email` | `text` | sim |  |  |  |
| `telefone` | `text` | sim |  |  |  |
| `whatsapp` | `text` | sim |  |  |  |
| `idioma` | `text` | sim |  |  | DF='pt' |
| `principal` | `boolean` | n?o |  |  | DF=false |
| `recebe_alertas` | `boolean` | n?o |  |  | DF=false |
| `papeis_alerta` | `text[]` | sim |  |  | DF='{}' |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `parceiro_tabela_preco`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E065

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `parceiro_id` | `uuid` | n?o |  |  |  |
| `servico` | `text` | n?o |  |  |  |
| `custo_categoria_id` | `uuid` | sim |  |  |  |
| `base` | `text` | n?o |  |  |  |
| `valor` | `numeric(14,4)` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `minimo` | `numeric(14,2)` | sim |  |  |  |
| `maximo` | `numeric(14,2)` | sim |  |  |  |
| `condicao` | `text` | sim |  |  |  |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |

## `pedido_exterior`

- Arquivo: `dados_06_processo.md`
- Criada em: E117

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `contato_id` | `uuid` | sim |  |  |  |
| `cotacao_id` | `uuid` | sim |  |  |  |
| `contrato_id` | `uuid` | sim |  |  |  |
| `data_pedido` | `date` | n?o |  |  |  |
| `numero_proforma` | `text` | sim |  |  |  |
| `data_proforma` | `date` | sim |  |  |  |
| `proforma_conferida` | `boolean` | n?o |  |  | DF=false |
| `proforma_divergencias_md` | `text` | sim |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `incoterm_id` | `uuid` | n?o |  |  |  |
| `local_incoterm` | `text` | sim |  |  |  |
| `valor_total` | `numeric(18,2)` | n?o |  |  |  |
| `pct_sinal` | `numeric(5,2)` | n?o |  |  | DF=30 |
| `gatilho_sinal` | `text` | n?o | gatilho_pagamento |  | DF='na_confirmacao' |
| `gatilho_saldo` | `text` | n?o | gatilho_pagamento |  | DF='contra_copia_do_bl' |
| `dias_apos_bl` | `smallint` | sim |  |  |  |
| `prazo_producao_dias` | `smallint` | sim |  |  |  |
| `data_carga_pronta_prometida` | `date` | sim |  |  |  |
| `data_carga_pronta_atual` | `date` | sim |  |  |  |
| `tolerancia_quantidade_pct` | `numeric(5,2)` | sim |  |  | DF=0 |
| `multa_atraso_pct_dia` | `numeric(5,3)` | sim |  |  |  |
| `prazo_reclamacao_dias` | `smallint` | sim |  |  | DF=30 |
| `exige_inspecao` | `boolean` | n?o |  |  | DF=true |
| `amostra_de_ouro_id` | `uuid` | sim |  |  |  |
| `embalagem_md` | `text` | sim |  |  |  |
| `marcacao_caixas_md` | `text` | sim |  |  |  |
| `status` | `text` | n?o | status_pedido |  | DF='rascunho' |
| `supply_pedido_compra_id` | `uuid` | sim |  |  |  |
| `observacao_md` | `text` | sim |  |  |  |
| `IDX` | `(fornecedor_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (fornecedor_id, data_pedido desc) · IDX (status)`

## `pedido_item`

- Arquivo: `dados_06_processo.md`
- Criada em: E118

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `pedido_id` | `uuid` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `descricao_en` | `text` | n?o |  |  |  |
| `referencia_fornecedor` | `text` | sim |  |  |  |
| `ncm_id` | `uuid` | sim |  |  |  |
| `hs_fornecedor` | `text` | sim |  |  |  |
| `quantidade` | `numeric(14,3)` | n?o |  |  |  |
| `unidade_id` | `uuid` | n?o |  |  |  |
| `preco_unitario` | `numeric(14,4)` | n?o |  |  |  |
| `valor_total` | `numeric(18,2)` | sim |  |  |  |
| `personalizacao_md` | `text` | sim |  |  |  |
| `especificacao_md` | `text` | sim |  |  |  |
| `unidades_por_caixa` | `integer` | sim |  |  |  |
| `caixa_cbm` | `numeric(8,4)` | sim |  |  |  |
| `caixa_peso_bruto_kg` | `numeric(8,2)` | sim |  |  |  |
| `peso_liquido_unit_kg` | `numeric(10,4)` | sim |  |  |  |
| `quantidade_alocada` | `numeric(14,3)` | n?o |  |  | DF=0 |
| `quantidade_recebida` | `numeric(14,3)` | n?o |  |  | DF=0 |

## `permissions`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E019

_Tabela sem colunas declaradas no contrato._

## `plano_importacao`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E158

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `ano` | `smallint` | n?o |  |  |  |
| `mes` | `smallint` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `descricao` | `text` | sim |  |  |  |
| `quantidade` | `numeric(14,3)` | sim |  |  |  |
| `valor_usd_estimado` | `numeric(18,2)` | sim |  |  |  |
| `verba_brl` | `numeric(18,2)` | sim |  |  |  |
| `data_necessidade` | `date` | sim |  |  |  |
| `data_limite_pedido` | `date` | sim |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `status` | `text` | n?o |  |  | DF='planejado' |
| `prazo_total_dias` | `integer` | sim |  |  |  |
| `rfq_id` | `uuid` | sim |  |  |  |
| `IDX` | `(empresa_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (empresa_id, ano, mes)`

## `preco_referencia_ncm`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E104

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `ncm_codigo` | `text` | n?o |  |  |  |
| `pais_origem_id` | `uuid` | n?o |  |  |  |
| `ano_mes` | `date` | n?o |  |  |  |
| `via` | `text` | sim |  |  |  |
| `uf_id` | `uuid` | sim |  |  |  |
| `urf` | `text` | sim |  |  |  |
| `valor_fob_usd` | `numeric(18,2)` | sim |  |  |  |
| `frete_usd` | `numeric(18,2)` | sim |  |  |  |
| `seguro_usd` | `numeric(18,2)` | sim |  |  |  |
| `peso_liquido_kg` | `numeric(18,3)` | sim |  |  |  |
| `quantidade_estatistica` | `numeric(18,3)` | sim |  |  |  |
| `preco_medio_kg_usd` | `numeric(14,4)` | sim |  |  |  |
| `preco_medio_unid_usd` | `numeric(14,4)` | sim |  |  |  |
| `origem` | `text` | n?o |  |  |  |
| `fonte_id` | `uuid` | sim |  |  |  |
| `UQ` | `(ncm_codigo,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (ncm_codigo, pais_origem_id, ano_mes, via, uf_id, urf, origem)`

## `preferencia_usuario`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E037

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `usuario_id` | `uuid` | n?o |  |  |  |
| `chave` | `text` | n?o |  |  |  |
| `valor` | `jsonb` | n?o |  |  |  |
| `UQ` | `(usuario_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (usuario_id, chave)`

## `prestacao_contas`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E143

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `numerario_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | n?o |  |  |  |
| `recebida_em` | `date` | n?o |  |  |  |
| `total_despesas` | `numeric(18,2)` | n?o |  |  |  |
| `total_adiantado` | `numeric(18,2)` | n?o |  |  |  |
| `saldo` | `numeric(18,2)` | sim |  |  |  |
| `saldo_liquidado_em` | `date` | sim |  |  |  |
| `status` | `text` | n?o |  |  | DF='recebida' |
| `conferida_por` | `uuid` | sim |  |  |  |
| `conferida_em` | `timestamptz` | sim |  |  |  |
| `contestacao_md` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |

## `processo_checklist_item`

- Arquivo: `dados_06_processo.md`
- Criada em: E115

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `etapa_id` | `uuid` | n?o |  |  |  |
| `modelo_item_id` | `uuid` | sim |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_item_checklist |  |  |
| `obrigatorio` | `boolean` | n?o |  |  |  |
| `status` | `text` | n?o | status_checklist |  | DF='pendente' |
| `responsavel_id` | `uuid` | sim |  |  |  |
| `papel_responsavel` | `text` | sim | papel_no_processo |  |  |
| `prazo` | `date` | sim |  |  |  |
| `feito_por` | `uuid` | sim |  |  |  |
| `feito_em` | `timestamptz` | sim |  |  |  |
| `documento_id` | `uuid` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `motivo_dispensa` | `text` | sim |  |  |  |
| `codigo` | `text` | sim |  |  |  |
| `UQ` | `(processo_id,` | sim |  |  |  |
| `IDX` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (processo_id, etapa_id, modelo_item_id) where modelo_item_id is not null -- voltar e avançar de novo nunca duplica item`
- `IDX (processo_id, etapa_id, ordem) · IDX (prazo) where status='pendente'`

## `processo_documento`

- Arquivo: `dados_06_processo.md`
- Criada em: E121

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `documento_tipo_id` | `uuid` | n?o |  |  |  |
| `embarque_id` | `uuid` | sim |  |  |  |
| `pedido_id` | `uuid` | sim |  |  |  |
| `numero` | `text` | sim |  |  |  |
| `data_emissao` | `date` | sim |  |  |  |
| `emitido_por` | `text` | sim |  |  |  |
| `situacao` | `text` | n?o |  |  | DF='pendente' |
| `versao` | `smallint` | n?o |  |  | DF=1 |
| `anexo_id` | `uuid` | sim |  |  |  |
| `original_recebido` | `boolean` | n?o |  |  | DF=false |
| `original_recebido_em` | `date` | sim |  |  |  |
| `dados_extraidos` | `jsonb` | sim |  |  |  |
| `extraido_por` | `text` | sim |  |  |  |
| `divergencias` | `jsonb` | n?o |  |  | DF='[]' |
| `conferido_por` | `uuid` | sim |  |  |  |
| `conferido_em` | `timestamptz` | sim |  |  |  |
| `prazo` | `date` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `IDX` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id, documento_tipo_id) · IDX (situacao)`

## `processo_etapa_historico`

- Arquivo: `dados_06_processo.md`
- Criada em: E114

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `de_etapa_id` | `uuid` | sim |  |  |  |
| `para_etapa_id` | `uuid` | n?o |  |  |  |
| `movido_por` | `uuid` | sim |  |  |  |
| `movido_em` | `timestamptz` | n?o |  |  | DF=now() |
| `permanencia_horas` | `numeric(10,1)` | sim |  |  |  |
| `retrocesso` | `boolean` | n?o |  |  | DF=false |
| `forcado` | `boolean` | n?o |  |  | DF=false |
| `justificativa` | `text` | sim |  |  |  |
| `origem` | `text` | n?o |  |  | DF='arrastar' |
| `IDX` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id, movido_em)`

## `processo_importacao`

- Arquivo: `dados_06_processo.md`
- Criada em: E112

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `modalidade` | `text` | n?o | modalidade_importacao |  |  |
| `tipo_compra` | `text` | n?o |  |  | DF='primeira_compra' |
| `cobertura_cambial` | `boolean` | n?o |  |  | DF=true |
| `processo_origem_id` | `uuid` | sim |  |  |  |
| `importador_registro_parceiro_id` | `uuid` | sim |  |  |  |
| `trading_contrato_id` | `uuid` | sim |  |  |  |
| `fornecedor_principal_id` | `uuid` | sim |  |  |  |
| `pais_origem_id` | `uuid` | n?o |  |  |  |
| `modal` | `text` | n?o | modal |  |  |
| `incoterm_id` | `uuid` | n?o |  |  |  |
| `local_incoterm` | `text` | sim |  |  |  |
| `origem_id` | `uuid` | sim |  |  |  |
| `destino_id` | `uuid` | sim |  |  |  |
| `recinto_id` | `uuid` | sim |  |  |  |
| `uf_desembaraco_id` | `uuid` | sim |  |  |  |
| `uf_destino_id` | `uuid` | sim |  |  |  |
| `beneficio_fiscal_id` | `uuid` | sim |  |  |  |
| `despachante_id` | `uuid` | sim |  |  |  |
| `agente_carga_id` | `uuid` | sim |  |  |  |
| `seguradora_id` | `uuid` | sim |  |  |  |
| `transportadora_id` | `uuid` | sim |  |  |  |
| `etapa_id` | `uuid` | n?o |  |  |  |
| `etapa_desde` | `timestamptz` | n?o |  |  | DF=now() |
| `ordem_na_coluna` | `numeric` | sim |  |  |  |
| `status` | `text` | n?o | status_processo |  | DF='rascunho' |
| `saude` | `text` | n?o | saude_processo |  | DF='verde' |
| `saude_motivos` | `text[]` | sim |  |  | DF='{}' |
| `prioridade` | `text` | n?o | prioridade |  | DF='normal' |
| `responsavel_id` | `uuid` | sim |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `valor_mercadoria` | `numeric(18,2)` | sim |  |  |  |
| `frete_internacional` | `numeric(18,2)` | sim |  |  |  |
| `seguro_internacional` | `numeric(18,2)` | sim |  |  |  |
| `valor_cif_usd` | `numeric(18,2)` | sim |  |  |  |
| `taxa_cambio_prevista` | `numeric(14,6)` | sim |  |  |  |
| `custo_previsto_brl` | `numeric(18,2)` | sim |  |  |  |
| `custo_realizado_brl` | `numeric(18,2)` | sim |  |  |  |
| `regime_tributario_id` | `uuid` | sim |  |  |  |
| `data_pedido` | `date` | sim |  |  |  |
| `data_necessidade` | `date` | sim |  |  |  |
| `data_limite_pedido` | `date` | sim |  |  |  |
| `data_carga_pronta_prevista` | `date` | sim |  |  |  |
| `etd` | `date` | sim |  |  |  |
| `eta` | `date` | sim |  |  |  |
| `eta_original` | `date` | sim |  |  |  |
| `data_chegada` | `date` | sim |  |  |  |
| `data_registro_declaracao` | `date` | sim |  |  |  |
| `data_desembaraco` | `date` | sim |  |  |  |
| `data_entrega` | `date` | sim |  |  |  |
| `free_time_fim` | `date` | sim |  |  |  |
| `dias_atraso_eta` | `integer` | sim |  |  |  |
| `numero_declaracao` | `text` | sim |  |  |  |
| `canal` | `text` | sim |  |  |  |
| `bl_principal` | `text` | sim |  |  |  |
| `rfq_id` | `uuid` | sim |  |  |  |
| `simulacao_id` | `uuid` | sim |  |  |  |
| `consome_radar` | `boolean` | n?o |  |  | DF=true |
| `nivel_risco` | `smallint` | sim |  |  |  |
| `pendencias_abertas` | `smallint` | n?o |  |  | DF=0 |
| `alertas_abertos` | `smallint` | n?o |  |  | DF=0 |
| `referencia_interna` | `text` | sim |  |  |  |
| `observacao_md` | `text` | sim |  |  |  |
| `motivo_pausa` | `text` | sim |  |  |  |
| `pausado_em` | `timestamptz` | sim |  |  |  |
| `dias_pausado` | `integer` | n?o |  |  | DF=0 |
| `motivo_cancelamento` | `text` | sim |  |  |  |
| `concluido_em` | `timestamptz` | sim |  |  |  |
| `IDX` | `(etapa_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (etapa_id, ordem_na_coluna) · IDX (status) · IDX (eta) · IDX (responsavel_id) · IDX (fornecedor_principal_id) · IDX (free_time_fim)`

## `processo_item`

- Arquivo: `dados_06_processo.md`
- Criada em: E119

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `pedido_item_id` | `uuid` | sim |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `descricao_en` | `text` | sim |  |  |  |
| `ncm_id` | `uuid` | n?o |  |  |  |
| `fabricante_fornecedor_id` | `uuid` | sim |  |  |  |
| `pais_origem_id` | `uuid` | sim |  |  |  |
| `quantidade` | `numeric(14,3)` | n?o |  |  |  |
| `unidade_id` | `uuid` | n?o |  |  |  |
| `preco_unitario` | `numeric(14,4)` | n?o |  |  |  |
| `valor_total` | `numeric(18,2)` | sim |  |  |  |
| `caixas` | `integer` | sim |  |  |  |
| `peso_liquido_kg` | `numeric(14,3)` | sim |  |  |  |
| `peso_bruto_kg` | `numeric(14,3)` | sim |  |  |  |
| `cbm` | `numeric(10,4)` | sim |  |  |  |
| `conteiner_id` | `uuid` | sim |  |  |  |
| `exige_licenca` | `boolean` | n?o |  |  | DF=false |
| `tem_antidumping` | `boolean` | n?o |  |  | DF=false |
| `custo_unit_previsto_brl` | `numeric(14,4)` | sim |  |  |  |
| `custo_unit_realizado_brl` | `numeric(14,4)` | sim |  |  |  |
| `custo_unit_liquido_previsto_brl` | `numeric(14,4)` | sim |  |  |  |
| `custo_unit_liquido_realizado_brl` | `numeric(14,4)` | sim |  |  |  |
| `preco_nacional_ref_brl` | `numeric(14,4)` | sim |  |  |  |
| `economia_pct` | `numeric(6,2)` | sim |  |  |  |
| `quantidade_recebida` | `numeric(14,3)` | sim |  |  |  |
| `IDX` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (processo_id, ordem) · IDX (produto_id) · IDX (pedido_item_id)`

## `processo_marco`

- Arquivo: `dados_06_processo.md`
- Criada em: E116

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `marco_tipo_id` | `uuid` | n?o |  |  |  |
| `previsto_original` | `timestamptz` | sim |  |  |  |
| `previsto_atual` | `timestamptz` | sim |  |  |  |
| `realizado_em` | `timestamptz` | sim |  |  |  |
| `realizado_rastreio_em` | `timestamptz` | sim |  |  |  |
| `origem` | `text` | n?o | origem_marco |  | DF='estimativa' |
| `observacao` | `text` | sim |  |  |  |
| `UQ` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (processo_id, marco_tipo_id)`

## `processo_participante`

- Arquivo: `dados_06_processo.md`
- Criada em: E113

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `usuario_id` | `uuid` | sim |  |  |  |
| `parceiro_contato_id` | `uuid` | sim |  |  |  |
| `fornecedor_contato_id` | `uuid` | sim |  |  |  |
| `papel` | `text` | n?o | papel_no_processo |  |  |
| `recebe_alertas` | `boolean` | n?o |  |  | DF=true |
| `tipos_alerta` | `text[]` | sim |  |  | DF='{}' |
| `CK` | `(exatamente` | sim |  |  |  |

**Restri??es de linha**

- `CK (exatamente um entre usuario_id, parceiro_contato_id, fornecedor_contato_id)`

## `processo_risco`

- Arquivo: `dados_06_processo.md`
- Criada em: E124

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `risco_catalogo_id` | `uuid` | n?o |  |  |  |
| `probabilidade` | `smallint` | n?o |  |  |  |
| `impacto` | `smallint` | n?o |  |  |  |
| `pontuacao` | `smallint` | sim |  |  |  |
| `motivo_md` | `text` | sim |  |  |  |
| `mitigacao_md` | `text` | sim |  |  |  |
| `responsavel_id` | `uuid` | sim |  |  |  |
| `status` | `text` | n?o | status_risco |  | DF='identificado' |
| `ocorrencia_id` | `uuid` | sim |  |  |  |
| `revisado_em` | `timestamptz` | sim |  |  |  |
| `UQ` | `(processo_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (processo_id, risco_catalogo_id)`

## `producao_acompanhamento`

- Arquivo: `dados_06_processo.md`
- Criada em: E120

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `pedido_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `informado_em` | `date` | n?o |  |  |  |
| `marco` | `text` | sim | marco_producao |  |  |
| `pct_concluido` | `numeric(5,2)` | sim |  |  |  |
| `descricao` | `text` | sim |  |  |  |
| `data_pronta_informada` | `date` | sim |  |  |  |
| `atraso_dias` | `integer` | sim |  |  |  |
| `fonte` | `text` | sim | canal_contato |  |  |
| `interacao_id` | `uuid` | sim |  |  |  |
| `registrado_por` | `uuid` | sim |  |  |  |
| `IDX` | `(pedido_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (pedido_id, informado_em desc)`

## `produto`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E068

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `gifts_produto_id` | `uuid` | sim |  |  |  |
| `gifts_variante_id` | `uuid` | sim |  |  |  |
| `sku_promo` | `text` | sim |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `nome_en` | `text` | sim |  |  |  |
| `nome_zh` | `text` | sim |  |  |  |
| `descricao` | `text` | sim |  |  |  |
| `descricao_tecnica_md` | `text` | sim |  |  |  |
| `categoria` | `text` | sim |  |  |  |
| `ncm_id` | `uuid` | sim |  |  |  |
| `ncm_confianca` | `text` | sim |  |  |  |
| `unidade_id` | `uuid` | sim |  |  |  |
| `material` | `text` | sim |  |  |  |
| `especificacoes` | `jsonb` | n?o |  |  | DF='{}' |
| `peso_unit_g` | `numeric(10,2)` | sim |  |  |  |
| `comprimento_cm` | `numeric(8,2)` | sim |  |  |  |
| `largura_cm` | `numeric(8,2)` | sim |  |  |  |
| `altura_cm` | `numeric(8,2)` | sim |  |  |  |
| `unidades_por_caixa` | `integer` | sim |  |  |  |
| `caixa_comprimento_cm` | `numeric(8,2)` | sim |  |  |  |
| `caixa_largura_cm` | `numeric(8,2)` | sim |  |  |  |
| `caixa_altura_cm` | `numeric(8,2)` | sim |  |  |  |
| `caixa_peso_bruto_kg` | `numeric(8,2)` | sim |  |  |  |
| `caixa_cbm` | `numeric(8,4)` | sim |  |  |  |
| `tem_bateria` | `boolean` | n?o |  |  | DF=false |
| `tem_radiofrequencia` | `boolean` | n?o |  |  | DF=false |
| `contato_alimento` | `boolean` | n?o |  |  | DF=false |
| `uso_infantil` | `boolean` | n?o |  |  | DF=false |
| `marca_terceiro` | `boolean` | n?o |  |  | DF=false |
| `foto_url` | `text` | sim |  |  |  |
| `status` | `text` | n?o | status_produto |  | DF='ideia' |
| `fornecedor_nacional_id` | `uuid` | sim |  |  |  |
| `preco_nacional_brl` | `numeric(12,4)` | sim |  |  |  |
| `preco_nacional_em` | `date` | sim |  |  |  |
| `preco_alvo_usd` | `numeric(12,4)` | sim |  |  |  |
| `volume_anual_estimado` | `integer` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `busca` | `tsvector` | sim |  |  |  |
| `IDX` | `(ncm_id)` | sim |  |  |  |

**Restri??es de linha**

- `IDX (ncm_id) · IDX (status) · IDX gin (busca)`

## `produto_catalogo_pu`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E069

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `produto_id` | `uuid` | n?o |  |  |  |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `codigo_catalogo` | `text` | sim |  |  |  |
| `versao` | `integer` | sim |  |  |  |
| `denominacao` | `text` | n?o |  |  |  |
| `descricao_detalhada` | `text` | n?o |  |  |  |
| `ncm_id` | `uuid` | n?o |  |  |  |
| `atributos` | `jsonb` | n?o |  |  | DF='{}' |
| `fabricante_fornecedor_id` | `uuid` | sim |  |  |  |
| `codigo_operador_estrangeiro` | `text` | sim |  |  |  |
| `situacao` | `text` | n?o | situacao_catalogo_pu |  | DF='nao_iniciado' |
| `revisado_por` | `uuid` | sim |  |  |  |
| `transmitido_em` | `timestamptz` | sim |  |  |  |
| `UQ` | `(produto_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (produto_id, empresa_id)`

## `produto_conformidade`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E069

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `produto_id` | `uuid` | n?o |  |  |  |
| `ncm_exigencia_id` | `uuid` | sim |  |  |  |
| `orgao_id` | `uuid` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_exigencia |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `status` | `text` | n?o | status_conformidade |  | DF='nao_avaliado' |
| `numero_certificado` | `text` | sim |  |  |  |
| `titular` | `text` | sim |  |  |  |
| `valido_ate` | `date` | sim |  |  |  |
| `parceiro_id` | `uuid` | sim |  |  |  |
| `custo_brl` | `numeric(12,2)` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `UQ` | `(produto_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (produto_id, orgao_id, tipo, descricao)`

## `produto_preco_historico`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E070

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `produto_id` | `uuid` | n?o |  |  |  |
| `origem` | `text` | n?o |  |  |  |
| `fornecedor_exterior_id` | `uuid` | sim |  |  |  |
| `importador_nacional_id` | `uuid` | sim |  |  |  |
| `data` | `date` | n?o |  |  |  |
| `quantidade` | `integer` | sim |  |  |  |
| `preco_unitario` | `numeric(14,4)` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `custo_unitario_brl` | `numeric(14,4)` | sim |  |  |  |
| `referencia_tipo` | `text` | sim |  |  |  |
| `referencia_id` | `uuid` | sim |  |  |  |
| `IDX` | `(produto_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (produto_id, data desc)`

## `profiles`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E019

_Tabela sem colunas declaradas no contrato._

## `radar_movimento`

- Arquivo: `dados_08_aduana_fiscal.md`
- Criada em: E145

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |
| `declaracao_id` | `uuid` | sim |  |  |  |
| `data_referencia` | `date` | n?o |  |  |  |
| `valor_usd` | `numeric(18,2)` | n?o |  |  |  |
| `previsto` | `boolean` | n?o |  |  | DF=true |
| `observacao` | `text` | sim |  |  |  |
| `IDX` | `(empresa_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (empresa_id, data_referencia)`

## `rastreio_evento`

- Arquivo: `dados_07_logistica.md`
- Criada em: E129

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `embarque_id` | `uuid` | n?o |  |  |  |
| `conteiner_id` | `uuid` | sim |  |  |  |
| `codigo` | `text` | n?o | evento_rastreio |  |  |
| `descricao_original` | `text` | sim |  |  |  |
| `local_bruto` | `text` | sim |  |  |  |
| `local_id` | `uuid` | sim |  |  |  |
| `navio` | `text` | sim |  |  |  |
| `viagem` | `text` | sim |  |  |  |
| `ocorrido_em` | `timestamptz` | n?o |  |  |  |
| `e_previsao` | `boolean` | n?o |  |  | DF=false |
| `fonte_id` | `uuid` | sim |  |  |  |
| `item_bruto_id` | `uuid` | sim |  |  |  |
| `id_externo` | `text` | sim |  |  |  |
| `hash_evento` | `text` | n?o |  |  |  |
| `digitado_por` | `uuid` | sim |  |  |  |
| `recebido_em` | `timestamptz` | n?o |  |  | DF=now() |
| `IDX` | `(embarque_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (embarque_id, ocorrido_em)`

## `recebimento`

- Arquivo: `dados_07_logistica.md`
- Criada em: E134

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `transporte_id` | `uuid` | sim |  |  |  |
| `recebido_em` | `timestamptz` | sim |  |  |  |
| `local` | `text` | sim |  |  |  |
| `conferente_id` | `uuid` | sim |  |  |  |
| `lacre_conferido` | `boolean` | sim |  |  |  |
| `lacre_integro` | `boolean` | sim |  |  |  |
| `status` | `text` | n?o | status_recebimento |  | DF='aguardando' |
| `observacao_md` | `text` | sim |  |  |  |
| `fotos_anexo_ids` | `uuid[]` | sim |  |  | DF='{}' |
| `entrada_estoque_em` | `timestamptz` | sim |  |  |  |
| `estoki_recebimento_id` | `uuid` | sim |  |  |  |
| `origem` | `text` | n?o |  |  | DF='manual' |

## `recebimento_item`

- Arquivo: `dados_07_logistica.md`
- Criada em: E134

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `recebimento_id` | `uuid` | n?o |  |  |  |
| `processo_item_id` | `uuid` | n?o |  |  |  |
| `quantidade_esperada` | `numeric(14,3)` | n?o |  |  |  |
| `quantidade_recebida` | `numeric(14,3)` | sim |  |  |  |
| `quantidade_avariada` | `numeric(14,3)` | sim |  |  | DF=0 |
| `quantidade_fora_especificacao` | `numeric(14,3)` | sim |  |  | DF=0 |
| `divergencia` | `numeric(14,3)` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |
| `foto_anexo_id` | `uuid` | sim |  |  |  |
| `UQ` | `(recebimento_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (recebimento_id, processo_item_id)`

## `reclamacao_fornecedor`

- Arquivo: `dados_06_processo.md`
- Criada em: E125

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `processo_id` | `uuid` | n?o |  |  |  |
| `pedido_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `ocorrencia_id` | `uuid` | sim |  |  |  |
| `motivo` | `text` | n?o |  |  |  |
| `descricao_md` | `text` | n?o |  |  |  |
| `quantidade_afetada` | `numeric(14,3)` | sim |  |  |  |
| `valor_pleiteado` | `numeric(14,2)` | sim |  |  |  |
| `moeda_id` | `uuid` | sim |  |  |  |
| `aberta_em` | `date` | n?o |  |  |  |
| `status` | `text` | n?o |  |  | DF='aberta' |
| `acordo_tipo` | `text` | sim |  |  |  |
| `valor_acordado` | `numeric(14,2)` | sim |  |  |  |
| `acordo_cumprido` | `boolean` | sim |  |  |  |
| `encerrada_em` | `date` | sim |  |  |  |

## `regime_tributario`

- Arquivo: `dados_02_referencia.md`
- Criada em: E055

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `tributos_aplicaveis` | `text[]` | n?o |  |  |  |
| `versao_formula` | `text` | n?o |  |  |  |
| `descricao_md` | `text` | sim |  |  |  |
| `base_legal` | `text` | sim |  |  |  |

## `regra_alerta`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E163

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `descricao_md` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_regra_alerta |  |  |
| `gatilho` | `text` | n?o |  |  |  |
| `evento_origem` | `text` | sim |  |  |  |
| `parametros` | `jsonb` | n?o |  |  | DF='{}' |
| `severidade` | `text` | n?o | severidade |  |  |
| `canais` | `text[]` | n?o |  |  | DF='{sistema}' |
| `papeis_destino` | `text[]` | n?o |  |  | DF='{responsavel}' |
| `avisa_externos` | `boolean` | n?o |  |  | DF=false |
| `cria_ocorrencia` | `boolean` | n?o |  |  | DF=false |
| `cria_tarefa` | `boolean` | n?o |  |  | DF=false |
| `orientacao_md` | `text` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `regras_tarefa`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E023

_Tabela sem colunas declaradas no contrato._

## `relacao_comercial`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E101

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `importador_id` | `uuid` | n?o |  |  |  |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `primeiro_embarque` | `date` | sim |  |  |  |
| `ultimo_embarque` | `date` | sim |  |  |  |
| `qtd_embarques` | `integer` | n?o |  |  | DF=0 |
| `peso_total_kg` | `numeric(18,3)` | sim |  |  |  |
| `valor_total_usd` | `numeric(18,2)` | sim |  |  |  |
| `participacao_embarques_pct` | `numeric(6,2)` | sim |  |  |  |
| `participacao_valor_pct` | `numeric(6,2)` | sim |  |  |  |
| `ncms_principais` | `jsonb` | n?o |  |  | DF='[]' |
| `portos_origem` | `jsonb` | n?o |  |  | DF='[]' |
| `serie_mensal` | `jsonb` | n?o |  |  | DF='[]' |
| `fontes` | `text[]` | n?o |  |  | DF='{}' |
| `fonte_principal_id` | `uuid` | sim |  |  |  |
| `contagem_por_fonte` | `jsonb` | n?o |  |  | DF='{}' |
| `ativa_ultimos_12m` | `boolean` | n?o |  |  | DF=false |
| `recalculada_em` | `timestamptz` | n?o |  |  | DF=now() |
| `UQ` | `(importador_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (importador_id, fornecedor_id)`

## `resolucao_entidade_fila`

- Arquivo: `dados_04_inteligencia.md`
- Criada em: E100

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `tipo` | `text` | n?o |  |  |  |
| `nome_bruto` | `text` | n?o |  |  |  |
| `nome_normalizado` | `text` | n?o |  |  |  |
| `fonte_id` | `uuid` | sim |  |  |  |
| `sugestao_id` | `uuid` | sim |  |  |  |
| `similaridade` | `numeric(5,4)` | sim |  |  |  |
| `registros_afetados` | `integer` | n?o |  |  | DF=0 |
| `status` | `text` | n?o | status_resolucao |  | DF='pendente' |
| `resolvido_id` | `uuid` | sim |  |  |  |
| `resolvido_por` | `uuid` | sim |  |  |  |
| `resolvido_em` | `timestamptz` | sim |  |  |  |
| `desfeito_em` | `timestamptz` | sim |  |  |  |
| `UQ` | `(tipo,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (tipo, nome_normalizado, fonte_id) · IDX (status, registros_afetados desc)`

## `rfq`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E081

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `descricao_md` | `text` | sim |  |  |  |
| `empresa_id` | `uuid` | sim |  |  |  |
| `incoterm_id` | `uuid` | sim |  |  |  |
| `porto_embarque_id` | `uuid` | sim |  |  |  |
| `destino_id` | `uuid` | sim |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `prazo_resposta` | `date` | sim |  |  |  |
| `prazo_entrega_desejado` | `date` | sim |  |  |  |
| `exige_amostra` | `boolean` | n?o |  |  | DF=true |
| `exige_inspecao` | `boolean` | n?o |  |  | DF=true |
| `condicao_pagamento_desejada` | `text` | sim |  |  |  |
| `status` | `text` | n?o | status_rfq |  | DF='rascunho' |
| `responsavel_id` | `uuid` | sim |  |  |  |
| `cotacao_vencedora_id` | `uuid` | sim |  |  |  |
| `decisao_md` | `text` | sim |  |  |  |
| `processo_id` | `uuid` | sim |  |  |  |

## `rfq_convite`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E082

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `rfq_id` | `uuid` | n?o |  |  |  |
| `fornecedor_id` | `uuid` | n?o |  |  |  |
| `contato_id` | `uuid` | sim |  |  |  |
| `canal` | `text` | n?o | canal_contato |  |  |
| `modelo_mensagem_id` | `uuid` | sim |  |  |  |
| `enviado_em` | `timestamptz` | sim |  |  |  |
| `status` | `text` | n?o | status_convite |  | DF='pendente' |
| `link_publico_id` | `uuid` | sim |  |  |  |
| `lembretes_enviados` | `smallint` | n?o |  |  | DF=0 |
| `ultimo_lembrete_em` | `timestamptz` | sim |  |  |  |
| `motivo_recusa` | `text` | sim |  |  |  |
| `UQ` | `(rfq_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (rfq_id, fornecedor_id)`

## `rfq_item`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E081

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `rfq_id` | `uuid` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `especificacao_md` | `text` | n?o |  |  |  |
| `quantidades` | `integer[]` | n?o |  |  |  |
| `preco_alvo` | `numeric(14,4)` | sim |  |  |  |
| `personalizacao_md` | `text` | sim |  |  |  |
| `embalagem_md` | `text` | sim |  |  |  |
| `norma_exigida` | `text` | sim |  |  |  |
| `foto_referencia_anexo_id` | `uuid` | sim |  |  |  |

## `risco_catalogo`

- Arquivo: `dados_10_conhecimento_riscos.md`
- Criada em: E159

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `categoria` | `text` | n?o | categoria_risco |  |  |
| `etapa_codigo` | `text` | sim |  |  |  |
| `titulo` | `text` | n?o |  |  |  |
| `como_acontece_md` | `text` | n?o |  |  |  |
| `sinal_de_alerta_md` | `text` | n?o |  |  |  |
| `mitigacao_md` | `text` | n?o |  |  |  |
| `controle_no_sistema_md` | `text` | sim |  |  |  |
| `probabilidade_padrao` | `smallint` | n?o |  |  |  |
| `impacto_padrao` | `smallint` | n?o |  |  |  |
| `aplica_modais` | `text[]` | sim |  |  | DF='{}' |
| `aplica_modalidades` | `text[]` | sim |  |  | DF='{}' |
| `aplica_quando` | `jsonb` | n?o |  |  | DF='{}' |
| `regra_alerta_id` | `uuid` | sim |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `role_permissions`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E019

_Tabela sem colunas declaradas no contrato._

## `rota_logistica`

- Arquivo: `dados_02_referencia.md`
- Criada em: E047

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `origem_id` | `uuid` | n?o |  |  |  |
| `destino_id` | `uuid` | n?o |  |  |  |
| `modal` | `text` | n?o | modal |  |  |
| `transit_min_dias` | `smallint` | sim |  |  |  |
| `transit_tipico_dias` | `smallint` | n?o |  |  |  |
| `transit_max_dias` | `smallint` | sim |  |  |  |
| `com_transbordo` | `boolean` | sim |  |  |  |
| `armador_parceiro_id` | `uuid` | sim |  |  |  |
| `servico` | `text` | sim |  |  |  |
| `frequencia` | `text` | sim |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `UQ` | `(origem_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (origem_id, destino_id, modal, armador_parceiro_id, servico)`

## `security_logs`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E026

_Tabela sem colunas declaradas no contrato._

## `seguro_carga`

- Arquivo: `dados_07_logistica.md`
- Criada em: E132

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `seguradora_id` | `uuid` | sim |  |  |  |
| `contratado_por` | `text` | n?o |  |  |  |
| `apolice` | `text` | sim |  |  |  |
| `averbacao` | `text` | sim |  |  |  |
| `cobertura` | `text` | sim | cobertura_seguro |  |  |
| `valor_segurado` | `numeric(18,2)` | sim |  |  |  |
| `moeda_id` | `uuid` | sim |  |  |  |
| `premio` | `numeric(14,2)` | sim |  |  |  |
| `vigencia_inicio` | `date` | sim |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `cobre_porta_a_porta` | `boolean` | sim |  |  |  |
| `franquia_md` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `sinistro_aberto` | `boolean` | n?o |  |  | DF=false |

## `simulacao_comparacao`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E155

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o | tipo_cenario |  |  |
| `descricao_md` | `text` | sim |  |  |  |
| `criterio` | `text` | n?o |  |  | DF='menor_custo' |
| `vencedora_id` | `uuid` | sim |  |  |  |
| `recomendacao_md` | `text` | sim |  |  |  |
| `riscos_md` | `text` | sim |  |  |  |
| `decidida_por` | `uuid` | sim |  |  |  |
| `decidida_em` | `timestamptz` | sim |  |  |  |

## `simulacao_custo`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E156

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `comparacao_id` | `uuid` | sim |  |  |  |
| `empresa_id` | `uuid` | sim |  |  |  |
| `modalidade` | `text` | n?o | modalidade_importacao |  |  |
| `trading_contrato_id` | `uuid` | sim |  |  |  |
| `fornecedor_id` | `uuid` | sim |  |  |  |
| `cotacao_id` | `uuid` | sim |  |  |  |
| `modal` | `text` | n?o | modal |  |  |
| `incoterm_id` | `uuid` | n?o |  |  |  |
| `origem_id` | `uuid` | sim |  |  |  |
| `destino_id` | `uuid` | sim |  |  |  |
| `uf_desembaraco_id` | `uuid` | n?o |  |  |  |
| `uf_destino_id` | `uuid` | n?o |  |  |  |
| `beneficio_fiscal_id` | `uuid` | sim |  |  |  |
| `tipo_conteiner_id` | `uuid` | sim |  |  |  |
| `quantidade_conteineres` | `smallint` | sim |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `taxa_cambio` | `numeric(14,6)` | n?o |  |  |  |
| `data_referencia` | `date` | n?o |  |  |  |
| `regime_tributario_id` | `uuid` | n?o |  |  |  |
| `versao_motor` | `text` | n?o |  |  |  |
| `frete_internacional` | `numeric(18,2)` | sim |  |  |  |
| `seguro_internacional` | `numeric(18,2)` | sim |  |  |  |
| `despesas` | `jsonb` | n?o |  |  | DF='[]' |
| `premissas_md` | `text` | sim |  |  |  |
| `totais` | `jsonb` | n?o |  |  | DF='{}' |
| `memoria` | `jsonb` | n?o |  |  | DF='{}' |
| `custo_total_brl` | `numeric(18,2)` | sim |  |  |  |
| `fator_nacionalizacao` | `numeric(8,4)` | sim |  |  |  |
| `prazo_total_dias` | `integer` | sim |  |  |  |
| `desembolso_caixa` | `jsonb` | n?o |  |  | DF='[]' |
| `avisos` | `jsonb` | n?o |  |  | DF='[]' |
| `status` | `text` | n?o | status_simulacao |  | DF='rascunho' |
| `processo_id` | `uuid` | sim |  |  |  |
| `entradas` | `jsonb` | n?o |  |  | DF='{}' |

## `simulacao_item`

- Arquivo: `dados_09_financeiro_custos.md`
- Criada em: E157

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `simulacao_id` | `uuid` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `produto_id` | `uuid` | sim |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `ncm_id` | `uuid` | n?o |  |  |  |
| `quantidade` | `numeric(14,3)` | n?o |  |  |  |
| `preco_unitario` | `numeric(14,4)` | n?o |  |  |  |
| `peso_bruto_kg` | `numeric(14,3)` | sim |  |  |  |
| `cbm` | `numeric(10,4)` | sim |  |  |  |
| `valor_aduaneiro_brl` | `numeric(18,2)` | sim |  |  |  |
| `valor_ii` | `numeric(18,2)` | sim |  |  |  |
| `valor_ipi` | `numeric(18,2)` | sim |  |  |  |
| `valor_pis` | `numeric(18,2)` | sim |  |  |  |
| `valor_cofins` | `numeric(18,2)` | sim |  |  |  |
| `valor_antidumping` | `numeric(18,2)` | sim |  |  |  |
| `valor_icms` | `numeric(18,2)` | sim |  |  |  |
| `valor_cbs` | `numeric(18,2)` | sim |  |  |  |
| `valor_ibs` | `numeric(18,2)` | sim |  |  |  |
| `despesas_rateadas_brl` | `numeric(18,2)` | sim |  |  |  |
| `custo_total_brl` | `numeric(18,2)` | sim |  |  |  |
| `custo_unitario_brl` | `numeric(18,4)` | sim |  |  |  |
| `custo_unitario_liquido_brl` | `numeric(18,4)` | sim |  |  |  |
| `preco_nacional_ref_brl` | `numeric(14,4)` | sim |  |  |  |
| `economia_pct` | `numeric(8,2)` | sim |  |  |  |
| `preco_venda_sugerido_brl` | `numeric(14,4)` | sim |  |  |  |
| `margem_pct` | `numeric(8,2)` | sim |  |  |  |
| `peso_liquido_kg` | `numeric(14,3)` | sim |  |  |  |

## `sobreestadia`

- Arquivo: `dados_07_logistica.md`
- Criada em: E130

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `embarque_id` | `uuid` | sim |  |  |  |
| `conteiner_id` | `uuid` | sim |  |  |  |
| `tipo` | `text` | n?o | tipo_cobranca_sobreestadia |  |  |
| `inicio` | `date` | n?o |  |  |  |
| `fim` | `date` | sim |  |  |  |
| `dias` | `integer` | sim |  |  |  |
| `tarifa_dia` | `numeric(12,2)` | sim |  |  |  |
| `moeda_id` | `uuid` | sim |  |  |  |
| `valor_previsto` | `numeric(14,2)` | sim |  |  |  |
| `valor_cobrado` | `numeric(14,2)` | sim |  |  |  |
| `contestada` | `boolean` | n?o |  |  | DF=false |
| `motivo_md` | `text` | sim |  |  |  |
| `custo_lancamento_id` | `uuid` | sim |  |  |  |

## `system_alerts`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E028

_Tabela sem colunas declaradas no contrato._

## `tarefa_checklist`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E023

_Tabela sem colunas declaradas no contrato._

## `tarefa_colunas`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E023

_Tabela sem colunas declaradas no contrato._

## `tarefa_eventos`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E023

_Tabela sem colunas declaradas no contrato._

## `tarefa_inbox`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E023

_Tabela sem colunas declaradas no contrato._

## `tarefa_quadros`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E023

_Tabela sem colunas declaradas no contrato._

## `tarefas`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E023

_Tabela sem colunas declaradas no contrato._

## `tarifa_local`

- Arquivo: `dados_02_referencia.md`
- Criada em: E048

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `local_id` | `uuid` | n?o |  |  |  |
| `servico` | `text` | n?o |  |  |  |
| `base` | `text` | n?o |  |  |  |
| `valor` | `numeric(14,4)` | n?o |  |  |  |
| `moeda_id` | `uuid` | n?o |  |  |  |
| `periodo_dias` | `smallint` | sim |  |  |  |
| `ordem_periodo` | `smallint` | sim |  |  |  |
| `minimo` | `numeric(14,2)` | sim |  |  |  |
| `tipo_conteiner_id` | `uuid` | sim |  |  |  |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `fonte_url` | `text` | sim |  |  |  |
| `conferido_em` | `date` | sim |  |  |  |
| `IDX` | `(local_id,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (local_id, servico, vigencia_inicio desc)`

## `tenants`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E018

_Tabela sem colunas declaradas no contrato._

## `tipo_conteiner`

- Arquivo: `dados_02_referencia.md`
- Criada em: E046

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `descricao` | `text` | n?o |  |  |  |
| `volume_util_m3` | `numeric(6,2)` | sim |  |  |  |
| `carga_max_kg` | `numeric(8,0)` | sim |  |  |  |
| `tara_kg` | `numeric(8,0)` | sim |  |  |  |
| `comprimento_int_m` | `numeric(5,2)` | sim |  |  |  |
| `largura_int_m` | `numeric(5,2)` | sim |  |  |  |
| `altura_int_m` | `numeric(5,2)` | sim |  |  |  |
| `teu` | `numeric(3,1)` | sim |  |  |  |

## `trading_contrato`

- Arquivo: `dados_03_empresas_parceiros_produtos.md`
- Criada em: E067

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `parceiro_id` | `uuid` | n?o |  |  |  |
| `empresa_id` | `uuid` | n?o |  |  |  |
| `modalidade` | `text` | n?o | modalidade_importacao |  |  |
| `uf_desembaraco_id` | `uuid` | n?o |  |  |  |
| `beneficio_fiscal_id` | `uuid` | sim |  |  |  |
| `taxa_administracao_pct` | `numeric(6,3)` | sim |  |  |  |
| `taxa_minima_brl` | `numeric(12,2)` | sim |  |  |  |
| `base_taxa` | `text` | sim |  |  |  |
| `custos_inclusos_md` | `text` | sim |  |  |  |
| `repasse_beneficio_pct` | `numeric(6,2)` | sim |  |  |  |
| `prazo_pagamento_md` | `text` | sim |  |  |  |
| `pct_sinal_encomenda` | `numeric(5,2)` | sim |  |  |  |
| `vinculo_portal_unico_em` | `date` | sim |  |  |  |
| `vigencia_inicio` | `date` | n?o |  |  |  |
| `vigencia_fim` | `date` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `transporte_interno`

- Arquivo: `dados_07_logistica.md`
- Criada em: E133

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `processo_id` | `uuid` | n?o |  |  |  |
| `transportadora_id` | `uuid` | sim |  |  |  |
| `tipo` | `text` | n?o |  |  | DF='conteiner_cheio' |
| `origem_id` | `uuid` | sim |  |  |  |
| `destino_endereco` | `text` | n?o |  |  |  |
| `destino_uf_id` | `uuid` | sim |  |  |  |
| `coleta_agendada` | `timestamptz` | sim |  |  |  |
| `coleta_realizada` | `timestamptz` | sim |  |  |  |
| `entrega_prevista` | `timestamptz` | sim |  |  |  |
| `entrega_realizada` | `timestamptz` | sim |  |  |  |
| `cte_numero` | `text` | sim |  |  |  |
| `cte_chave` | `text` | sim |  |  |  |
| `valor` | `numeric(14,2)` | sim |  |  |  |
| `placa` | `text` | sim |  |  |  |
| `motorista` | `text` | sim |  |  |  |
| `seguro_transporte` | `boolean` | sim |  |  |  |
| `status` | `text` | n?o | status_transporte |  | DF='a_contratar' |
| `comprovante_anexo_id` | `uuid` | sim |  |  |  |
| `observacao` | `text` | sim |  |  |  |

## `tributo`

- Arquivo: `dados_02_referencia.md`
- Criada em: E051

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `esfera` | `text` | n?o | esfera_tributo |  |  |
| `base_legal` | `text` | sim |  |  |  |
| `recuperavel_lucro_real` | `boolean` | sim |  |  |  |
| `recuperavel_presumido` | `boolean` | sim |  |  |  |
| `ordem_calculo` | `smallint` | n?o |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |

## `uf`

- Arquivo: `dados_02_referencia.md`
- Criada em: E041

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `sigla` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `regiao` | `text` | n?o |  |  |  |
| `codigo_ibge` | `text` | n?o |  |  |  |

## `unidade_medida`

- Arquivo: `dados_02_referencia.md`
- Criada em: E044

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `tipo` | `text` | n?o |  |  |  |
| `codigo_siscomex` | `text` | sim |  |  |  |
| `fator_para_base` | `numeric(18,8)` | sim |  |  |  |

## `user_organizations`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E018

_Tabela sem colunas declaradas no contrato._

## `user_roles`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E019

_Tabela sem colunas declaradas no contrato._

## `user_tenants`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E018

_Tabela sem colunas declaradas no contrato._

## `verificacao_execucao`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E077

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `modelo_id` | `uuid` | n?o |  |  |  |
| `entidade_tipo` | `text` | n?o |  |  |  |
| `entidade_id` | `uuid` | n?o |  |  |  |
| `status` | `text` | n?o |  |  | DF='em_andamento' |
| `pontuacao` | `smallint` | sim |  |  |  |
| `pontuacao_maxima` | `smallint` | sim |  |  |  |
| `parecer_md` | `text` | sim |  |  |  |
| `responsavel_id` | `uuid` | sim |  |  |  |
| `concluida_em` | `timestamptz` | sim |  |  |  |
| `IDX` | `(entidade_tipo,` | sim |  |  |  |

**Restri??es de linha**

- `IDX (entidade_tipo, entidade_id)`

## `verificacao_execucao_item`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E077

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `execucao_id` | `uuid` | n?o |  |  |  |
| `modelo_item_id` | `uuid` | n?o |  |  |  |
| `resposta` | `text` | n?o | resposta_checklist |  | DF='pendente' |
| `observacao` | `text` | sim |  |  |  |
| `anexo_id` | `uuid` | sim |  |  |  |
| `respondido_por` | `uuid` | sim |  |  |  |
| `respondido_em` | `timestamptz` | sim |  |  |  |
| `UQ` | `(execucao_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (execucao_id, modelo_item_id)`

## `verificacao_modelo`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E076

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `codigo` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `finalidade` | `text` | n?o |  |  |  |
| `descricao_md` | `text` | sim |  |  |  |
| `pontuacao_minima` | `smallint` | sim |  |  |  |
| `ativo` | `boolean` | n?o |  |  | DF=true |
| `versao` | `smallint` | n?o |  |  | DF=1 |

## `verificacao_modelo_item`

- Arquivo: `dados_05_sourcing.md`
- Criada em: E076

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `modelo_id` | `uuid` | n?o |  |  |  |
| `ordem` | `smallint` | n?o |  |  |  |
| `grupo` | `text` | sim |  |  |  |
| `pergunta` | `text` | n?o |  |  |  |
| `ajuda_md` | `text` | sim |  |  |  |
| `peso` | `smallint` | n?o |  |  | DF=1 |
| `critico` | `boolean` | n?o |  |  | DF=false |
| `exige_evidencia` | `boolean` | n?o |  |  | DF=false |
| `risco_catalogo_id` | `uuid` | sim |  |  |  |

## `vinculo_externo`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E039

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `sistema` | `text` | n?o | sistema_externo |  |  |
| `entidade_local` | `text` | n?o |  |  |  |
| `id_local` | `uuid` | n?o |  |  |  |
| `entidade_externa` | `text` | n?o |  |  |  |
| `id_externo` | `text` | n?o |  |  |  |
| `direcao` | `text` | n?o |  |  |  |
| `ultimo_evento_id` | `uuid` | sim |  |  |  |
| `sincronizado_em` | `timestamptz` | sim |  |  |  |
| `situacao` | `text` | n?o |  |  | DF='pendente' |
| `ultimo_erro` | `text` | sim |  |  |  |
| `UQ` | `(sistema,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (sistema, entidade_local, id_local) · IDX (sistema, entidade_externa, id_externo)`

## `visao_salva`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E037

| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |
| --- | --- | --- | --- | --- | --- |
| `usuario_id` | `uuid` | n?o |  |  |  |
| `tela` | `text` | n?o |  |  |  |
| `nome` | `text` | n?o |  |  |  |
| `filtros` | `jsonb` | n?o |  |  | DF='{}' |
| `colunas` | `jsonb` | n?o |  |  | DF='[]' |
| `ordenacao` | `jsonb` | n?o |  |  | DF='[]' |
| `agrupamento` | `text` | sim |  |  |  |
| `padrao` | `boolean` | n?o |  |  | DF=false |
| `compartilhada` | `boolean` | n?o |  |  | DF=false |
| `UQ` | `(usuario_id,` | sim |  |  |  |

**Restri??es de linha**

- `UQ (usuario_id, tela, nome)`

## `webhook_events`

- Arquivo: `dados_01_base_e_transversais.md`
- Criada em: E028

_Tabela sem colunas declaradas no contrato._


Total: 190 tabelas, 2374 linhas de coluna no contrato.
