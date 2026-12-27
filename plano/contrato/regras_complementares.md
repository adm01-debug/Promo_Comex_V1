# Regras complementares

Respostas únicas para pontos que os outros arquivos deixavam em aberto. Quando este arquivo e uma etapa divergirem, vale este arquivo.

## Banco

- **Empresa em gravação de rotina.** Rotina e conector sem usuário gravam com a empresa de `configuracao_sistema`, chave `empresa_padrao_rotinas` (a matriz importadora). `organization_id` é o grupo dessa empresa.
- **Código único por empresa.** Em tabela com `tenant_id`, `codigo` é único por empresa: `UQ (tenant_id, codigo)`, e não no banco inteiro. Vale também para `UQ (ordem) where ativo` de `kanban_etapa`.
- **Formato do código.** Cadastro (fornecedor, produto, risco) usa `PREFIXO-000123`; documento e processo usam `PREFIXO-AAAA-0001`. `gerar_codigo` atende aos dois: sem ano para `FOR`, `PRD`, `RSC`, `DEC` e `IMPN`.
- **Erros.** Código e mensagem ficam em `plano/contrato/codigos_de_erro.md`. A tela mostra a mensagem; o teste confere o código.
- **`entidade_tipo`** é sempre nome de tabela do contrato.
- **Cópias mantidas por gatilho:** `processo_importacao.bl_principal` (embarque de menor sequência), `numero_declaracao` e `canal` (declaração), `nivel_risco` (maior risco aberto), `pedido_exterior.data_carga_pronta_atual` e `producao_acompanhamento.atraso_dias` (último andamento), `fornecedor_exterior.nota_geral` e `parceiro.nota` (média das avaliações), `cotacao_frete.total_usd` (soma convertida pela cotação do dia do recebimento).
- **Previsão de chegada.** A fonte é `embarque.eta`; o processo e o marco são cópias, atualizadas por `recalcular_previsoes_processo`.
- **`conteiner.dias_excedidos`** é gravado na devolução do vazio; antes disso, a conta do dia sai de `vw_conteiner_free_time`.
- **Desfazer importação de arquivo** apaga as linhas de `embarque_registro` e `fonte_item_bruto` daquele arquivo: são dado derivado, refeito do arquivo, que fica guardado. O mesmo arquivo pode entrar de novo se a importação anterior foi desfeita. É a única exceção, com a limpeza de infraestrutura, à regra de não apagar.
- **IPI depois de 01/03/2027.** Item continua com IPI só se houver linha de IPI em `ncm_aliquota` vigente nessa data, incluída por pessoa com a base legal. Sem linha, IPI é zero e o simulador avisa que a lista está a conferir.
- **Peso no preço por quilo:** líquido; na falta, bruto.
- **Sinal do peso da evidência:** positivo aponta para fábrica; negativo, para trading ou agente.
- **Ausência em `embarque_registro` de certeza sobre a parte** (importador ou exportador "provável" da Logcomex): gravar `provavel_importador` ou `provavel_exportador` em `campos_ausentes` e mostrar o selo "provável" na tela.
- **`empresa.tenant_id`** é igual a `empresa.empresa_tenant_id`.
- **Apagar sem permissão** devolve erro `42501`, porque não há `GRANT DELETE`; os testes esperam o erro, não "zero linhas".
- **Nome de política:** `<tabela>_leitura`, `<tabela>_insercao`, `<tabela>_alteracao` e `tenant_isolation_<tabela>`. Os testes conferem comportamento, não nome.
- **Órgãos anuentes:** a carga é da E056; a E213 só acrescenta os que faltarem. A sigla é a de `orgao_anuente`; o conector E237 converte a do arquivo (`MIN.DEFESA` vira `MIN_DEFESA`).
- **CBS em 2027:** 10,4%. É a alíquota de referência de 10,5% menos o 0,1 ponto cobrado como IBS.

## Parâmetros em `configuracao_sistema`

| Chave | Padrão | Uso |
| --- | --- | --- |
| `empresa_padrao_rotinas` | matriz | gravação de rotina |
| `recebimento_modo` | `comex` | `comex` lança aqui; `estoki` só espelha |
| `link_publico_processo_ativo` | falso | decisão D-08 |
| `link_publico_despesa_ativo` | falso | decisão D-08 |
| `alcada_pagamento_usd` | 0 | decisão D-14: 0 quer dizer segunda aprovação em todo pagamento; valor positivo, só acima dele; vazio, nunca |
| `estado_sede` | vazio (a tela pede) | comparador e simulador |
| `moeda_padrao` | `USD` | formulários |
| `remetente_email` | vazio (e-mail não sai) | avisos e convites |
| `tolerancia_conferencia_peso_pct` | 0 | conferência cruzada |
| `tolerancia_conferencia_valor_pct` | 0 | conferência cruzada |
| `radar_margem_seguranca_pct` | 5 | aviso antes do limite |
| `tolerancia_eta_dias` | 2 | alerta `ETA_MUDOU` |
| `margem_erro_cenarios_pct` | 3 | comparador: diferença menor é empate |
| `teto_ia_usd_mes` | 0 (IA desligada) | consumo de IA |

## Limites das rotas públicas e dos arquivos

- Leitura: 30 por minuto por token. Gravação: 6 por minuto. Corpo: 200 kB.
- Anexo: PDF, JPG, PNG, WEBP, XLSX e DOCX, até 20 MB. Token inválido, vencido ou desligado: mesma resposta 404.

## Telas

- **Diretor** não move cartão pela tela; força etapa só quando a trava pede decisão dele, pelo diálogo.
- **Simulador**: só os cinco papéis que leem simulação; leitor e assistente não veem o item no menu.
- **Papéis de tela e de tabela divergem?** Vale `permissoes.md`.
- **Exportar** usa um componente só, `BotaoExportar`; `ExportarTabela`, `ExportarVisiveis` e `ExportarRelatorio` são configurações dele.
- **Lista de processos** aceita na URL os filtros `macrofase` e `etapa`, usados pelos contadores do painel, e mostra rascunhos, pausados, concluídos e cancelados por filtro de situação. O quadro mostra rascunhos (com selo), ativos e pausados.
- **Realtime** publica `processo_importacao`, `processo_checklist_item`, `rastreio_evento`, `alerta`, `ocorrencia` e `notifications`.
- **Resumo diário** desligado: `preferencia_usuario`, chave `resumo_diario_hora`, valor `desligado`.
- **Exceção de exportação** é concedida e revogada em `/config/usuarios`, com motivo e prazo.
- **Agendar envio de relatório** fica para depois da primeira importação: o botão não é criado.
- **Link de fornecedor** abre em inglês, com alternância para chinês; link de parceiro abre em português.

## Exceções e listas

- **Anexo** nunca muda de entidade. Quando o registro ainda não existe, a tela gera o id antes do envio: despesa por link usa o id que a despesa terá; abertura por documento usa o id que o processo terá, e a ligação sai de `processo_documento.anexo_id`.
- **Menção** em `comentario`: um gatilho cria a notificação de cada pessoa citada.
- **`/config/custos`**: vale a tela; `custo_categoria` é gravada por administrador e financeiro.
- **Data digitada** não é sobrescrita pelo rastreio quando é data **realizada**; `embarque.eta` é previsão e acompanha a fonte.
- **Quem criou um link público** lê e revoga o próprio link.
- **`tipo` em `validar_saida_etapa`:** `checklist`, `documento`, `pagamento`, `inspecao`, `licenca`.
- **`decisao`:** numerário `aprovar` ou `recusar`; prestação `aprovar` ou `contestar`; despesa `aprovar` ou `glosar`.

## Formatos trocados entre funções

- `perfil_atual()`: `{ usuario_id, nome, email, papeis[], tenant_id, empresas: [{ tenant_id, nome }] }`.
- `validar_saida_etapa()`: `{ pode_sair, pendencias: [{ tipo, etapa_codigo, item_id, titulo, responsavel_id, o_que_fazer }] }`.
- `mover_processo_etapa()`: `{ processo_id, de, para, forcado, pendencias_levadas }`.
- `liberar_pagamento()`: `{ liberado, situacao, travas: [{ codigo, mensagem }] }`, com os códigos `CONTA_NAO_VERIFICADA`, `TITULAR_DIVERGENTE`, `CONDICAO_NAO_CUMPRIDA`, `INSPECAO_REPROVADA`, `FALTA_SEGUNDA_APROVACAO`. Papel errado levanta `CX000`.
- `validar_link_publico()` devolve o `id` do link; quem chama lê a entidade por ele.
- Argumento `evento` de `registrar_evento_rastreio`: `{ embarque_id, conteiner_id?, codigo, descricao_original?, local_bruto?, local_id?, navio?, viagem?, ocorrido_em, e_previsao, eta?, fonte_id?, item_bruto_id?, id_externo? }`; o hash é calculado no banco. Em `eta_alterada`, `eta` traz a nova previsão e `ocorrido_em` é o instante da mudança: assim, previsão que volta a uma data anterior não é descartada como repetida.
- `fonte_item_bruto.payload`: `{ original, mapeado }`; `processar_itens_brutos` lê só `mapeado`, com os nomes de coluna da tabela de destino.
- `processo_documento.dados_extraidos`: `{ campos: { nome: { valor, confianca } }, itens: [...] }`.
- `resolver_entidade`, `acao`: `confirmar`, `escolher_outro`, `criar_novo`, `ignorar`.
