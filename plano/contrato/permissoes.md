# Permissões — quem pode o quê

Fonte das políticas RLS de cada tabela. A etapa E025 transforma este arquivo em `docs/banco/matriz_de_permissoes.md` e nas funções de autorização; cada etapa de tabela cria as políticas do grupo a que a tabela pertence. Papéis e o valor do enum `app_role`: administrador (`admin`), diretor (`diretor`), coordenador (`coordinator`), comprador (`buyer`), financeiro (`finance`), assistente (`assistente`), leitor (`viewer`).

Regras gerais:
- Toda tabela com `tenant_id` tem a política restritiva de empresa `tenant_isolation_<tabela>`, antes de qualquer outra.
- "Cancela" quer dizer preencher `cancelado_em` com motivo. `DELETE` físico só onde este arquivo disser; fora disso, nenhuma política de `DELETE`.
- Nenhum acesso para `anon`. O que é público passa por função de borda com token.
- Tabela marcada **infra** tem RLS ligada e nenhuma política: só `service_role` e função `SECURITY DEFINER`.
- Função que grava confere o papel de novo, mesmo havendo política.
- O banco não esconde coluna. O que um papel não pode ver fica em tabela que ele não lê (grupos G05, G08, G19 e G20: condições comerciais, contas bancárias, pagamentos, câmbio, custos e simulações). Valores do processo e do pedido (preço do item, valor da mercadoria, frete) são dado de operação: todo papel com acesso ao processo consegue ler. A tela não mostra os cartões de valor a leitor e assistente, mas isso é apresentação, não segurança. Quem não pode ver preço de compra não recebe acesso ao Comex; o conferente do estoque trabalha no Estoki (decisão D-13 do dono, em `plano/00_VISAO_E_ARQUITETURA.md`).
- Na tela, um dado seguido de `[só papel, papel]` é carregado só para esses papéis; para os demais, o cartão não aparece.

## Grupos

| Grupo | Tabelas | Lê | Cria e altera | Cancela | Observação |
| --- | --- | --- | --- | --- | --- |
| G01 Referência | todas de `dados_02_referencia.md`; `marco_tipo` | todos os autenticados | administrador | administrador | Sem `tenant_id`. `cotacao_moeda`, `ncm`, `ncm_aliquota`, `feriado` também gravadas por conector (`service_role`) |
| G02 Parâmetros fiscais | `parametro_fiscal`, `regime_tributario`, `icms_uf`, `beneficio_fiscal_uf`, `ncm_exigencia`, `medida_defesa_comercial`, `custo_categoria` | todos os autenticados | administrador, financeiro | administrador | Alteração exige base legal; nunca apaga a vigência anterior |
| G03 Empresas | `empresa`, `empresa_habilitacao` | todos da empresa | administrador, diretor | administrador | |
| G04 Parceiros | `parceiro`, `parceiro_contato`, `parceiro_avaliacao` | todos da empresa | comprador, coordenador, administrador | coordenador, administrador | |
| G05 Condições comerciais | `parceiro_tabela_preco`, `trading_contrato` | comprador, coordenador, financeiro, diretor, administrador | coordenador, financeiro, administrador | administrador | Leitor e assistente não veem preço combinado |
| G06 Produtos | `produto`, `produto_conformidade`, `produto_catalogo_pu`, `produto_preco_historico`, `classificacao_fiscal_parecer` | todos da empresa | comprador, coordenador, administrador | coordenador, administrador | Campos espelhados do Gifts só mudam pela sincronização |
| G07 Fornecedores | `fornecedor_exterior`, `fornecedor_contato`, `fornecedor_perfil_plataforma`, `fornecedor_certificacao`, `fornecedor_avaliacao`, `fornecedor_oferta`, `fornecedor_classe_evidencia`, `fornecedor_alias`, `contrato_fornecedor`, `lista_sourcing`, `lista_sourcing_item`, `marketplace_catalogo`, `busca_plataforma`, `busca_plataforma_passo` | todos da empresa | comprador, coordenador, administrador | coordenador, administrador | Assistente cria contato, oferta e evidência |
| G08 Dados bancários | `fornecedor_dado_bancario` | financeiro, diretor, administrador, só pela função de leitura | financeiro, administrador; comprador e coordenador só incluem, pela função `propor_dado_bancario`, sem ler de volta | administrador | Comprador vê só se há conta verificada (`fornecedor_exterior.tem_conta_verificada`), nunca os dados. Verificar é ato de financeiro ou administrador diferente de quem incluiu e de quem alterou. Vale também para conta de parceiro pago por remessa |
| G09 Compra | `rfq`, `rfq_item`, `rfq_convite`, `cotacao_fornecedor`, `cotacao_fornecedor_item`, `amostra`, `inspecao`, `inspecao_item`, `interacao_fornecedor`, `modelo_mensagem`, `verificacao_execucao`, `verificacao_execucao_item` | todos da empresa | comprador, coordenador, administrador; assistente em `interacao_fornecedor`, `amostra`, `inspecao_item` | coordenador, administrador | Resposta por link público grava por função de borda |
| G10 Modelos e configuração | `verificacao_modelo`, `verificacao_modelo_item`, `kanban_etapa`, `kanban_etapa_item_modelo`, `regra_alerta`, `documento_tipo`, `configuracao_sistema`, `etiqueta` | todos da empresa (os sem `tenant_id`, todos os autenticados) | coordenador, administrador | administrador | `configuracao_sistema`: cada chave tem papel mínimo em `editavel_por` |
| G11 Inteligência | `importador_nacional`, `importador_cnpj`, `importador_alias`, `embarque_registro`, `relacao_comercial`, `homologacao_anatel`, `preco_referencia_ncm`, `monitoramento`, `monitoramento_achado`, `resolucao_entidade_fila`, `layout_importacao`, `importacao_arquivo`, `importacao_arquivo_erro`, `cobertura_fonte` | todos da empresa | comprador, coordenador, administrador | coordenador, administrador | `embarque_registro`, `relacao_comercial`, `homologacao_anatel`, `preco_referencia_ncm` e `cobertura_fonte` só gravadas por função ou conector |
| G12 Fontes | `fonte_dados`, `fonte_execucao`, `fonte_consumo` | coordenador, administrador | administrador | administrador | Os demais papéis leem só nome, situação e contagens pela visão com dono `vw_fonte_saude` |
| G13 Infra de dados | `fonte_item_bruto`, `integracao_chamada_log`, e as tabelas de infraestrutura do molde e do kit (`outbox`, `outbox_entregas`, `evento_destinos`, `evento_inbox`, `evento_inbox_erros`, `evento_publicacao_falha`, `contratos_produzidos`, `webhook_events`, `edge_function_calls`, `cron_heartbeats`, `codigo_sequencia`, `amostragem_aql`) | **infra** | **infra** | | |
| G14 Processo | `processo_importacao`, `processo_participante`, `processo_item`, `pedido_exterior`, `pedido_item`, `producao_acompanhamento`, `processo_documento`, `conferencia_cruzada`, `ocorrencia`, `processo_risco`, `reclamacao_fornecedor`, `processo_marco`, `processo_checklist_item` | todos da empresa | comprador, coordenador, administrador; assistente em `processo_documento`, `producao_acompanhamento`, `ocorrencia`, `processo_checklist_item`; financeiro em `processo_checklist_item` | coordenador, administrador | Mudança de etapa só pela função; forçar etapa: coordenador, diretor, administrador. Pausar: comprador, coordenador, administrador. Cancelar: coordenador, administrador. Tudo por função |
| G15 Histórico do processo | `processo_etapa_historico`, `atividade` | todos da empresa | só por função | ninguém | Só inserção |
| G16 Logística | `embarque`, `conteiner`, `rastreio_evento`, `sobreestadia`, `seguro_carga`, `transporte_interno`, `recebimento`, `recebimento_item`, `escala_navio`, `indice_frete` | todos da empresa | comprador, coordenador, administrador; assistente em `rastreio_evento` manual, `recebimento`, `recebimento_item` | coordenador, administrador | `rastreio_evento` de fonte grava por função |
| G17 Frete e cotações de frete | `cotacao_frete` | todos da empresa | comprador, coordenador, administrador | coordenador, administrador | |
| G18 Aduana | `licenca`, `declaracao_importacao`, `declaracao_adicao`, `declaracao_item`, `exigencia_fiscal`, `nota_fiscal`, `radar_movimento` | todos da empresa | comprador, coordenador, financeiro, administrador | coordenador, administrador | |
| G19 Financeiro | `pagamento_exterior`, `contrato_cambio`, `contrato_cambio_vinculo`, `cotacao_cambio_instituicao`, `exposicao_cambial`, `numerario`, `prestacao_contas`, `despesa_parceiro`, `custo_lancamento`, `custo_rateio`, `fechamento_processo` | comprador, coordenador, financeiro, diretor, administrador | financeiro, administrador; comprador e coordenador criam `custo_lancamento` previsto e `despesa_parceiro` | financeiro, administrador | Liberar pagamento: financeiro, diretor ou administrador; todo pagamento passa por segunda aprovação de diretor, pessoa diferente (D-14). Enviar: só por `registrar_envio_pagamento`. Aprovar numerário e despesa: só pelas funções. Leitor e assistente não leem |
| G20 Simulações e plano | `simulacao_custo`, `simulacao_item`, `simulacao_comparacao`, `plano_importacao` | comprador, coordenador, financeiro, diretor, administrador | os mesmos | quem criou, coordenador, administrador | |
| G21 Conhecimento | `conhecimento_artigo`, `glossario_termo`, `dica_contextual`, `risco_catalogo` | todos os autenticados | coordenador, administrador | administrador | Sem `tenant_id` |
| G22 Alertas e lições | `alerta`, `licao_aprendida`, `decisao_registro` | todos da empresa | `alerta` só por função; `licao_aprendida`: todos menos leitor; `decisao_registro`: coordenador, diretor, administrador | administrador | Reconhecer e resolver alerta por função |
| G23 Assistente | `assistente_consulta` | o próprio usuário; administrador vê todas | só por função de borda | ninguém | |
| G24 Colaboração (tirar etiqueta é `DELETE` permitido em `etiqueta_vinculo`) | `anexo`, `comentario`, `etiqueta_vinculo` | todos da empresa | todos menos leitor | autor, coordenador, administrador | Anexo de dado bancário e de câmbio segue G08 e G19 |
| G25 Pessoal | `visao_salva`, `preferencia_usuario` | o próprio usuário; `visao_salva` compartilhada, todos da empresa | o próprio usuário | o próprio usuário, com `DELETE` físico permitido | |
| G26 Acesso externo | `link_publico`, `excecao_exportacao`, `vinculo_externo` | coordenador, diretor, administrador; quem criou o `link_publico` lê o próprio | `link_publico`: comprador, coordenador, administrador, por função; `excecao_exportacao`: administrador e diretor; `vinculo_externo`: só por função | administrador | |

Tabelas do molde e do kit (`profiles`, `user_roles`, `tenants`, `tarefas` e demais) mantêm as políticas da origem.

## Funções de autorização

| Função | Verdadeiro para |
| --- | --- |
| `comex_papel_em(papeis app_role[])` | usuário com qualquer um dos papéis informados |
| `comex_ve_financeiro()` | comprador, coordenador, financeiro, diretor, administrador |
| `comex_edita_financeiro()` | financeiro, administrador |
| `comex_ve_dado_bancario()` | financeiro, diretor, administrador |
| `comex_pode_forcar_etapa()` | coordenador, diretor, administrador |
| `comex_pode_configurar()` | coordenador, administrador |
| `usuario_pode_exportar(escopo)` | quem tem exceção vigente em `excecao_exportacao` |
