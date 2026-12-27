# Códigos de erro

Código devolvido em `DETAIL`; a mensagem vai para a tela. Função nova acrescenta aqui os seus.

| Código | Função | Mensagem |
| --- | --- | --- |
| `CX000` | `todas` | Seu papel não permite esta ação. |
| `CX001` | `gerar_codigo` | Prefixo de código desconhecido. |
| `CX002` | `registrar_atividade` | Tipo de entidade não reconhecido. |
| `CX010` | `marcar_checklist_item` | Item obrigatório só pode ser dispensado com motivo. |
| `CX011` | `marcar_checklist_item` | Falta a evidência deste item: documento aprovado ou pagamento enviado. |
| `CX012` | `validar_saida_etapa` | Processo não encontrado. |
| `CX020` | `mover_processo_etapa` | Há itens obrigatórios pendentes nesta etapa. |
| `CX021` | `mover_processo_etapa` | Este cartão já foi movido por outra pessoa. Atualize o quadro. |
| `CX022` | `mover_processo_etapa` | Só coordenador, diretor ou administrador pode forçar a etapa. |
| `CX023` | `mover_processo_etapa` | Escreva a justificativa. |
| `CX024` | `mover_processo_etapa` | Processo pausado, concluído ou cancelado não muda de etapa. |
| `CX025` | `mover_processo_etapa` | Não dá para pular para o encerramento: avance a partir da etapa anterior. |
| `CX030` | `registrar_marco` | Marco desconhecido. |
| `CX031` | `registrar_marco` | A data do marco não pode estar no futuro. |
| `CX032` | `pausar_processo` | Informe o motivo da pausa. |
| `CX033` | `retomar_processo` | Este processo não está pausado. |
| `CX040` | `criar_processo` | Faltam dados obrigatórios para abrir o processo. |
| `CX041` | `criar_processo` | Esta modalidade exige trading com contrato vigente. |
| `CX042` | `cancelar_processo` | Há pagamento já enviado sem tratamento registrado. |
| `CX043` | `cancelar_processo` | Carga embarcada não pode ser cancelada. |
| `CX044` | `duplicar_processo` | O fornecedor não está homologado ou a cotação venceu. |
| `CX045` | `criar_processo_de_cotacao` | A cotação não está aprovada ou já venceu. |
| `CX046` | `criar_processo_de_simulacao` | A simulação não está aprovada ou já virou processo. |
| `CX050` | `alocar_item_pedido` | A quantidade passa do saldo do pedido. |
| `CX051` | `alocar_item_pedido` | Este item já embarcou. |
| `CX052` | `cancelar_pedido` | O pedido tem pagamento enviado sem tratamento registrado. |
| `CX053` | `criar_pedido` | O pedido precisa de fornecedor, moeda, incoterm e ao menos um item. |
| `CX060` | `criar_embarque` | Número de contêiner inválido: confira o dígito. |
| `CX061` | `registrar_evento_rastreio` | Embarque não encontrado para este evento. |
| `CX062` | `executar_conferencia_cruzada` | Não há ao menos dois documentos com dados lidos para comparar. |
| `CX063` | `confirmar_recebimento` | Este recebimento já foi confirmado. |
| `CX064` | `confirmar_recebimento` | O recebimento é conferido no Estoki. |
| `CX070` | `verificar_conformidade_produto` | Informe o NCM do produto antes de verificar. |
| `CX071` | `decidir_inspecao` | O relatório da inspeção ainda não foi registrado. |
| `CX072` | `decidir_inspecao` | Liberar inspeção reprovada exige coordenador, diretor ou administrador, com parecer. |
| `CX080` | `verificar_dado_bancario` | Quem incluiu ou alterou a conta não pode verificá-la. |
| `CX081` | `verificar_dado_bancario` | Informe como a conta foi conferida e anexe a evidência. |
| `CX082` | `fornecedor_dado_bancario_ler` | Seu papel não permite ver dados bancários. |
| `CX083` | `liberar_pagamento` | O pagamento tem travas pendentes. |
| `CX084` | `registrar_envio_pagamento` | A conta mudou ou não está verificada. O pagamento precisa ser liberado de novo. |
| `CX085` | `vincular_cambio_pagamento` | O valor passa do saldo do contrato de câmbio. |
| `CX086` | `vincular_cambio_pagamento` | A moeda do contrato é diferente da moeda do pagamento. |
| `CX087` | `aprovar_numerario` | Este numerário já foi decidido. |
| `CX088` | `aprovar_despesa_parceiro` | A glosa exige motivo. |
| `CX089` | `registrar_excecao_titular`, `desativar_dado_bancario` | Seu papel não permite, ou falta o motivo. |
| `CX090` | `ratear_custos_processo` | O processo não tem itens para ratear. |
| `CX091` | `fechar_processo` | Ainda há pendências para fechar o processo. |
| `CX092` | `fechar_processo` | Este processo já foi fechado. |
| `CX093` | `gravar_resultado_simulacao` | Simulação aprovada não pode ser recalculada. Duplique. |
| `CX094` | `radar_saldo` | Informe a modalidade de habilitação da empresa. |
| `CX095` | `registrar_declaracao` | Já existe declaração com este número. |
| `CX096` | `registrar_nova_vigencia` | Informe a base legal da mudança. |
| `CX097` | `cancelar_pagamento` | Pagamento já enviado não é cancelado. |
| `CX098` | `confirmar_pagamento_fornecedor` | Só pagamento enviado pode ser confirmado. |
| `CX099` | `cumprir_condicao_pagamento` | A condição deste pagamento ainda não aconteceu ou falta a evidência. |
| `CX100` | `processar_itens_brutos` | Fonte desconhecida ou desligada. |
| `CX101` | `resolver_entidade` | Este nome já foi resolvido. |
| `CX102` | `mesclar_fornecedores` | O cadastro a remover tem pagamento em aberto. |
| `CX103` | `comparar_periodos_importador` | Os períodos se sobrepõem ou estão invertidos. |
| `CX104` | `recalcular_classe_fornecedor` | Fornecedor não encontrado. |
| `CX105` | `enviar_rfq` | Convide ao menos um fornecedor. |
| `CX106` | `registrar_resposta_cotacao` | O prazo desta cotação terminou. |
| `CX107` | `escolher_cotacao` | Justifique a escolha. |
| `CX108` | `concluir_verificacao` | Há item sem resposta ou sem a evidência obrigatória. |
| `CX109` | `tamanho_amostra_aql` | Lote, nível ou limite de defeito fora da tabela. |
| `CX110` | `resolver_alerta` | Escreva como o alerta foi resolvido. |
| `CX111` | `resolver_alerta` | Este alerta só se resolve com a verificação da conta. |
| `CX112` | `adiar_alerta` | Informe a data e o motivo; alerta crítico adia no máximo 3 dias. |
| `CX113` | `desfazer_vinculo_cambio` | O pagamento já foi enviado ou o processo já foi fechado: este câmbio não pode ser desfeito. |
| `CX114` | `desfazer_vinculo_cambio` | Informe o motivo. |
| `CX115` | `contrato_cambio_conferir_cancelamento` | Desfaça os vínculos antes de cancelar o contrato de câmbio. |
| `CX120` | `criar_link_publico` | Este tipo de link está desligado nas configurações. |
| `CX121` | `reenviar_evento` | Só o administrador reenvia eventos. |
| `CX122` | `painel_indicadores` | O período é inválido. |
| `CX130` | `processo_marco_proteger` | O previsto original não muda; replaneje em previsto_atual. |
| `CX131` | `processo_marco_proteger` | Data digitada por pessoa não é sobrescrita pelo rastreio. |
| `CX132` | `rastreio_evento_congelar` | Evento de rastreio não muda; cancele e lance outro. |
| `CX133` | `declaracao_importacao_preparar` | Importador, adquirente e encomendante não batem com a modalidade do processo. |
| `CX134` | `kanban_etapa_proteger_sistema` | Esta etapa é do manual: muda nome, cor, prazo e orientação, mas não sai do lugar nem é desativada. |
| `CX135` | `kanban_etapa_conferir_uso` | Há processos nesta etapa. Mova-os antes de desativar. |
