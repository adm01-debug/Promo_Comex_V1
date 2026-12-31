# Chaves estrangeiras tardias

Gerado por `plano/ferramentas/validar_plano.py --gerar-fks`. Não editar à mão.

Cada linha é uma coluna que aponta para uma tabela criada em etapa posterior. A coluna nasce sem a restrição, na etapa da tabela de origem; a restrição é criada na etapa E167, nesta ordem.

| Tabela | Coluna | Aponta para | Tabela criada em | Alvo criado em |
| --- | --- | --- | --- | --- |
| `amostra` | `processo_id` | `processo_importacao` | E085 | E112 |
| `cotacao_frete` | `simulacao_id` | `simulacao_custo` | E131 | E156 |
| `despesa_parceiro` | `custo_lancamento_id` | `custo_lancamento` | E144 | E152 |
| `embarque` | `cotacao_frete_id` | `cotacao_frete` | E127 | E131 |
| `empresa_habilitacao` | `parceiro_id` | `parceiro` | E062 | E063 |
| `excecao_exportacao` | `evidencia_anexo_id` | `anexo` | E033 | E035 |
| `fornecedor_avaliacao` | `processo_id` | `processo_importacao` | E078 | E112 |
| `inspecao` | `pedido_id` | `pedido_exterior` | E088 | E117 |
| `inspecao` | `processo_id` | `processo_importacao` | E088 | E112 |
| `integracao_chamada_log` | `execucao_id` | `fonte_execucao` | E039 | E092 |
| `kanban_etapa` | `artigo_id` | `conhecimento_artigo` | E109 | E160 |
| `kanban_etapa_item_modelo` | `risco_catalogo_id` | `risco_catalogo` | E110 | E159 |
| `ocorrencia` | `embarque_id` | `embarque` | E123 | E127 |
| `ocorrencia` | `risco_catalogo_id` | `risco_catalogo` | E123 | E159 |
| `pagamento_exterior` | `contrato_cambio_id` | `contrato_cambio` | E147 | E148 |
| `parceiro_avaliacao` | `processo_id` | `processo_importacao` | E066 | E112 |
| `processo_checklist_item` | `documento_id` | `processo_documento` | E115 | E121 |
| `processo_documento` | `embarque_id` | `embarque` | E121 | E127 |
| `processo_importacao` | `simulacao_id` | `simulacao_custo` | E112 | E156 |
| `processo_item` | `conteiner_id` | `conteiner` | E119 | E128 |
| `processo_risco` | `risco_catalogo_id` | `risco_catalogo` | E124 | E159 |
| `produto` | `fornecedor_nacional_id` | `importador_nacional` | E068 | E095 |
| `produto_catalogo_pu` | `fabricante_fornecedor_id` | `fornecedor_exterior` | E069 | E071 |
| `produto_preco_historico` | `fornecedor_exterior_id` | `fornecedor_exterior` | E070 | E071 |
| `produto_preco_historico` | `importador_nacional_id` | `importador_nacional` | E070 | E095 |
| `rfq` | `cotacao_vencedora_id` | `cotacao_fornecedor` | E081 | E083 |
| `rfq` | `processo_id` | `processo_importacao` | E081 | E112 |
| `rfq_convite` | `modelo_mensagem_id` | `modelo_mensagem` | E082 | E087 |
| `risco_catalogo` | `regra_alerta_id` | `regra_alerta` | E159 | E163 |
| `rota_logistica` | `armador_parceiro_id` | `parceiro` | E047 | E063 |
| `simulacao_comparacao` | `vencedora_id` | `simulacao_custo` | E155 | E156 |
| `sobreestadia` | `custo_lancamento_id` | `custo_lancamento` | E130 | E152 |
| `verificacao_modelo_item` | `risco_catalogo_id` | `risco_catalogo` | E076 | E159 |

Total: 33 restrições.
