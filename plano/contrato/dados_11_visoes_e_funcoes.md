# Modelo de dados 11 — Visões e funções do banco

Visões que as telas leem e funções (RPC) que concentram as regras de negócio. Regra: toda gravação que envolve mais de uma tabela ou uma regra de negócio passa por função; a tela nunca monta a regra. Leia antes `dados_00_convencoes.md`.

Padrões:
- Visões são criadas com `security_invoker = true`, para respeitar o RLS de quem consulta. Exceções, as visões com dono `vw_fonte_saude` e `vw_ncm_atributos`, descritas nos seus blocos; a auditoria da E197 confere que não existe outra.
- O banco não esconde coluna: o que um papel não pode ver fica em tabela que ele não lê. Por isso nenhuma visão junta, como parte principal, tabela de grupo mais restrito do que o público da tela; o trecho restrito entra por junção opcional e volta vazio para quem não pode ler.
- Funções que gravam são `SECURITY DEFINER` com `SET search_path = public, pg_temp`, conferem o papel de quem chama logo no início e gravam atividade.
- Toda função devolve `jsonb` ou linha tipada e levanta erro com código próprio (`CX001`...) e mensagem em português.
- Função que confere saldo, quantidade ou situação antes de gravar trava a linha conferida (`SELECT ... FOR UPDATE`) na mesma transação: duas pessoas ao mesmo tempo não passam pela mesma conferência.
- Função agendada tem nome começado por `rotina_`.

## Visões

### visao: vw_kanban_processo
Uma linha por processo, de qualquer situação (a tela filtra por `status`; o quadro mostra rascunhos com selo, ativos e pausados), com tudo o que o cartão mostra, inclusive `pendencias_herdadas jsonb` (`etapa_codigo`, `etapa_nome`, `quantidade`): código, título, etapa, ordem, saúde e motivos, prioridade, fornecedor, modal, modalidade, ETA, primeira ETA, desvio, dias na etapa, SLA da etapa, BL, declaração, canal, fim do free time, valor, pendências obrigatórias da etapa, alertas abertos, responsável, etiquetas.

### visao: vw_processo_resumo
Cabeçalho do detalhe do processo: dados do processo com nomes das partes, rota por extenso, totais de itens (quantidade, peso, volume, caixas), custo previsto e realizado, custo médio por unidade, próximo marco.

### visao: vw_processo_publico
Recorte seguro para o link público: código, título, etapa, marcos e datas, embarque e documentos marcados como compartilháveis. Sem preço, custo, margem ou dado bancário.

### visao: vw_processo_prazos
Todos os prazos futuros e vencidos de todos os processos em uma lista só: itens de checklist com prazo, corte de carga e de documentos, ETD, ETA, fim de free time, vencimento de pagamento, validade de licença, prazo de exigência, vencimento de numerário. Colunas: processo, tipo, descrição, data, dias restantes, responsável.

### visao: vw_painel_contadores
Contadores do painel: processos ativos, por macrofase, embarques em trânsito, cargas no porto, em despacho, licenças pendentes, exigências abertas, alertas críticos, pagamentos da semana, contêineres com free time vencendo.

### visao: vw_excecoes
União de alertas abertos e ocorrências abertas, com severidade, idade, processo, responsável e orientação.

### visao: vw_minhas_pendencias
Para o usuário atual: itens de checklist atribuídos a ele ou ao papel dele, documentos a conferir, pagamentos a liberar, despesas a aprovar, numerários a aprovar, nomes a resolver, alertas atribuídos. Inclui pagamento em `aguardando_segunda_aprovacao` para todo diretor diferente de `liberado_por`.

### visao: vw_pedido_saldo
Por pedido e por item: quantidade pedida, alocada em processos, embarcada, recebida e saldo; situação da produção; próxima data.

### visao: vw_embarque_rastreio
Por embarque: dados do conhecimento, último evento, situação do rastreio (ativo, verificando, não encontrado, concluído), ETA atual, primeira ETA, desvio, última posição, contêineres.

### visao: vw_conteiner_free_time
Por contêiner não devolvido: descarga, fim do free time, dias restantes, faixa (folga, atenção, vencendo, vencido), diária, valor acumulado estimado.

### visao: vw_documento_pendente
Documentos exigidos pela etapa atual ou por etapa anterior e ainda não aprovados, com prazo e quem deve fornecer.

### visao: vw_pagamento_agenda
Pagamentos ao exterior não concluídos, com vencimento, valor em moeda e em reais pela taxa do dia, travas (conta não verificada, condição não cumprida, inspeção reprovada, falta a segunda aprovação) e processo. A trava de conta vem de `fornecedor_exterior.tem_conta_verificada` e do pagamento, nunca da tabela de contas, que quem consulta não lê.

### visao: vw_fluxo_caixa_previsto
Desembolsos previstos por semana nos próximos 120 dias: pagamentos ao exterior, numerários, tributos estimados, fretes e despesas previstas, em reais.

### visao: vw_custo_previsto_realizado
Por processo e categoria: previsto, realizado, variação em reais e em percentual; totais por grupo de custo.

### visao: vw_radar_uso
Por empresa: modalidade, limite, usado na janela de seis meses (declarações registradas), comprometido (todos os processos em andamento; em `radar_saldo`, só os que caem na janela até a data), saldo, data em que o próximo valor sai da janela.

### visao: vw_exposicao_cambial_atual
Por moeda: valor em aberto, valor com câmbio fechado, taxa média orçada, taxa do dia, variação em reais.

### visao: vw_importador_resumo
Por importador nacional: CNPJs, fornecedores conhecidos, embarques em 12 meses, valor em 12 meses, último dado, fontes, achados não vistos.

### visao: vw_importador_fornecedores
`relacao_comercial` com nome, país, cidade, classe e pontuação do fornecedor, e se já é fornecedor nosso.

### visao: vw_matriz_importador_fornecedor
Matriz de embarques por par importador–fornecedor, só fornecedores que atendem dois ou mais importadores.

### visao: vw_fornecedor_resumo
Por fornecedor: dados principais, classe, situação, contatos, perfis em plataformas, importadores que atende, cotações, pedidos, processos, nota.

### visao: vw_fornecedor_placar
Indicadores por fornecedor: pontualidade de carga pronta, atraso médio, tempo de confirmação, taxa de reprovação em inspeção, reclamações, tempo de resposta, nota média, volume comprado.

### visao: vw_cotacao_comparativo
Por pedido de cotação: uma linha por fornecedor e item, com preço por faixa, pedido mínimo, prazo, embalagem, custo nacionalizado por unidade, classe e auditoria do fornecedor.

### visao: vw_preco_ncm_comparado
Por NCM, país e mês: preço médio por quilo da estatística oficial ao lado do preço médio dos embarques registrados.

### visao: vw_fonte_saude
Por fonte: ativa, última execução, situação, erros nas últimas 24 horas, itens na fila de processamento, consumo no mês contra o teto. Visão com dono: criada com `security_invoker = false`, porque conta linhas de `fonte_item_bruto`, tabela de infraestrutura sem política de leitura. Só devolve nome, situação e contagens, nunca configuração nem conteúdo bruto, e filtra por `auth.uid() is not null`. As colunas de consumo e teto só saem para coordenador e administrador (`comex_pode_configurar()`).

### visao: vw_fornecedor_credito
Por fornecedor: reclamações com acordo de crédito, desconto no próximo pedido ou reposição ainda não cumprido (`acordo_cumprido` falso), com valor e moeda. A tela de novo pedido mostra o crédito em aberto do fornecedor escolhido.

### visao: vw_lead_time_etapa
Tempo médio, mediano e máximo em cada etapa, por período, modal e fornecedor, a partir de `processo_etapa_historico`.

### visao: vw_economia_importacao
Por produto e por processo fechado: custo por unidade importado contra o preço nacional de referência, economia em reais e em percentual.

## Funções

### funcao: gerar_codigo(prefixo text) → text
Gera o próximo código do tipo `PREFIXO-AAAA-NNNN`, sem lacuna por concorrência, usando sequência por prefixo e ano.

### funcao: perfil_atual() → jsonb
Devolve o perfil, os papéis e as empresas do usuário autenticado.

### funcao: criar_processo(dados jsonb) → uuid
Cria o processo com itens, grava a etapa inicial, instancia o checklist, cria os marcos previstos pelas durações da rota, roda `verificar_conformidade_processo` e `sugerir_riscos_processo`, registra o movimento previsto do Radar. Define `tipo_compra` (recompra quando o fornecedor está homologado e já houve processo encerrado dele com o mesmo produto) e `consome_radar` (falso só sem cobertura cambial). Aceita em `dados` a chave `etapa_inicial_codigo`, para o processo que nasce adiantado: segundo embarque de um pedido já em produção, ou carga já embarcada que entra no sistema. Nesse caso exige justificativa, grava `processo_origem_id`, instancia só a lista da etapa inicial e copia do pedido os marcos já realizados (pedido confirmado, sinal pago, produção). Item com `pedido_item_id` é criado por `alocar_item_pedido`, com a mesma trava e a mesma recusa `CX050`. Processo que nasce `ativo` publica `importacao.aberta`.

### funcao: criar_processo_de_cotacao(cotacao_id uuid, dados jsonb) → uuid
Abre pedido e processo a partir da cotação vencedora, copiando itens, preços, embalagem e condições. `dados.itens` traz o `cotacao_fornecedor_item_id` escolhido de cada item, porque a proposta tem várias faixas de quantidade.

### funcao: criar_processo_de_simulacao(simulacao_id uuid, dados jsonb DEFAULT '{}') → uuid
Abre o processo a partir de uma simulação aprovada e grava os custos previstos. `dados` aceita cobertura cambial, data de necessidade e título.

### funcao: validar_saida_etapa(processo_id uuid) → jsonb
Lista o que impede o processo de sair da etapa atual: itens obrigatórios pendentes da etapa atual e das etapas anteriores (pendência que seguiu com o cartão), documentos obrigatórios não aprovados, pagamento condicionado, inspeção reprovada sem decisão, licença que bloqueia embarque. Devolve cada impedimento com etapa de origem, item, responsável e o que fazer.

### funcao: mover_processo_etapa(processo_id uuid, de_etapa_id uuid, para_etapa_id uuid, forcar boolean, justificativa text, origem text DEFAULT 'arrastar') → jsonb
Valida, grava o histórico com a permanência, atualiza a etapa, grava os marcos de saída e de entrada, instancia o checklist da nova etapa, recalcula a saúde e publica o evento de domínio. Com pendência obrigatória, só passa com `forcar` e papel autorizado. Regras: recusa com erro próprio quando o cartão já não está em `de_etapa_id` (outra pessoa moveu antes; a tela recarrega o quadro); o avanço normal vai só para a próxima etapa que se aplica ao modal do processo; pular etapa exige `forcar`, e os itens obrigatórios das etapas puladas são instanciados e ficam como pendência; retrocesso exige justificativa, não apaga marco nem item já feito; processo pausado, concluído ou cancelado não se move. Entrar em `encerramento` é movimento normal; dali em diante só `fechar_processo` conclui.

### funcao: avancar_processo_por_evento(processo_id uuid, marco_codigo text) → jsonb
Chamada por `registrar_marco` quando um fato físico acontece (embarcado, chegada, descarregado, presença de carga, entregue, vazio devolvido) e o marco é o de saída da etapa atual ou de etapa adiante. O navio chega com ou sem documento: a função move o cartão até a etapa do marco mesmo com item obrigatório pendente, grava o histórico com origem `rastreio` e `forcado`, mantém cada pendência na etapa em que nasceu e abre o alerta `EMBARCOU_COM_PENDENCIA` quando a pendência é seguro, inspeção, licença ou saldo. Nunca move para trás e nunca passa de `despacho` em diante sem pessoa: desembaraço, retirada e fechamento são sempre confirmados por alguém.

### funcao: instanciar_checklist_etapa(processo_id uuid, etapa_id uuid) → integer
Copia para o processo os itens do modelo que se aplicam ao modal, à modalidade e à condição do item (`condicao`). Nunca duplica: item que já existe para o processo e a etapa fica como está. Pode ser chamada de novo quando o processo muda (modal, condição de pagamento, exigência de licença, resultado de inspeção): item cuja condição passou a valer entra; item pendente cuja condição deixou de valer vira `nao_se_aplica`. Um gatilho em `processo_importacao` a chama quando muda o modal, a modalidade ou o tipo de compra.

### funcao: marcar_checklist_item(item_id uuid, status text, observacao text, anexo_id uuid) → void
Conclui, dispensa ou reabre um item; dispensar item obrigatório exige motivo.

### funcao: registrar_marco(processo_id uuid, marco_codigo text, data timestamptz, origem text) → void
Grava o realizado de um marco sem sobrescrever dado digitado quando a origem é rastreio; atualiza as datas-resumo do processo. Quando há mais de um evento para o mesmo marco, vale o evento real recebido por último da fonte de menor prioridade numérica (`fonte_dados.prioridade`); previsão nunca vira realizado. Marco físico chama `avancar_processo_por_evento`.

### funcao: recalcular_previsoes_processo(processo_id uuid) → void
Recalcula em cascata as datas previstas dos marcos seguintes quando uma data muda. Junto: move a data do movimento previsto do Radar (`radar_movimento`), recalcula vencimentos de pagamento ligados a marco, confere de novo a validade das licenças e a parada de fábrica contra as datas novas, e reavalia os alertas de prazo do processo. Previsão replanejada por pessoa (`origem = 'manual'`) é respeitada e vira base dos marcos seguintes.

### funcao: calcular_saude_processo(processo_id uuid) → text
Regra do semáforo: vermelho com alerta crítico aberto, free time vencido, etapa acima do SLA crítico ou pagamento vencido; amarelo com alerta alto, etapa acima do SLA, ETA atrasada além da tolerância ou pendência obrigatória vencida; cinza quando pausado; verde no resto. Grava os motivos. Alerta aberto é o que está em `aberto`, `reconhecido` ou `em_tratamento`. Na etapa com `sla_origem = marco_saida`, o prazo é a data prevista atual do marco de saída e o crítico é sete dias depois dela. Os dias de pausa são descontados da permanência.

### funcao: alocar_item_pedido(pedido_item_id uuid, processo_id uuid, quantidade numeric) → uuid
Cria ou ajusta o item do processo e atualiza o saldo do pedido; recusa quantidade acima do saldo mais a tolerância. Trava a linha do item do pedido antes de conferir o saldo.

### funcao: cancelar_pedido(pedido_id uuid, motivo text) → void
Cancela o pedido com motivo: recusa se houver pagamento já enviado sem tratamento registrado; devolve as quantidades alocadas em processos ainda não embarcados; cancela as parcelas não pagas; grava atividade.

### funcao: gerar_parcelas_pedido(pedido_id uuid) → integer
Cria em `pagamento_exterior` o sinal e o saldo do pedido, a partir de `pct_sinal`, `gatilho_sinal`, `gatilho_saldo` e `dias_apos_bl`. Sem sinal, cria só o saldo; com sinal de 100%, só o sinal. Não duplica: chamada de novo, ajusta as parcelas ainda previstas. Quem pode: comprador, coordenador, financeiro e administrador; quem confirma o pedido e aprova a invoice é o comprador, e a parcela nasce só como `previsto`.

### funcao: recalcular_saldo_pedido(pedido_id uuid, embarque_id uuid) → jsonb
Chamada ao aprovar a invoice de um embarque. Saldo do embarque = valor da invoice menos a parte do sinal proporcional ao valor embarcado; no último embarque, o saldo fecha o total das invoices menos todo o sinal pago. Grava `valor_base_invoice`. Diferença entre a invoice e o pedido acima de `tolerancia_quantidade_pct` abre divergência e não altera a parcela. Quem pode: comprador, coordenador, financeiro e administrador; quem confirma o pedido e aprova a invoice é o comprador, e a parcela nasce só como `previsto`.

### funcao: registrar_evento_rastreio(evento jsonb) → uuid
Grava o evento de forma idempotente pelo hash, que inclui a fonte; atualiza embarque e contêiner; chama `registrar_marco` quando o evento corresponde a marco; e dispara as regras de alerta por evento. Evento `eta_alterada` atualiza `embarque.eta`; o alerta `ETA_MUDOU` compara a nova previsão com `embarque.eta_avisada` e, ao avisar, grava ali a nova. Troca de navio ou de viagem, vinda da fonte ou digitada, dispara `CARGA_ROLADA`.

### funcao: calcular_free_time(embarque_id uuid) → void
Calcula o fim do free time por contêiner e o do embarque, respeitando `free_time_contado_de` e `free_time_conta_dia_base`; gera ou atualiza a previsão de sobreestadia. Para todos os modais, calcula `armazenagem_periodo_fim` pela tarifa do terminal (`tarifa_local.periodo_dias`), base do alerta `ARMAZENAGEM_MUDA_DE_PERIODO`.

### funcao: validar_numero_conteiner(numero text) → boolean
Confere o dígito verificador pela ISO 6346.

### funcao: executar_conferencia_cruzada(processo_id uuid) → jsonb
Compara pedido, proforma, invoice, packing list, BL e declaração campo a campo, com as tolerâncias do sistema; grava `conferencia_cruzada` e devolve o resumo. No campo valor, inclui a soma dos pagamentos ao exterior do pedido: valor pago, invoice e declaração têm de fechar.

### funcao: verificar_conformidade_produto(produto_id uuid) → jsonb
A partir do NCM e das marcações do produto (bateria, radiofrequência, contato com alimento, uso infantil, marca de terceiro), cria ou atualiza `produto_conformidade` e devolve exigências, medidas de defesa comercial e alíquotas.

### funcao: verificar_conformidade_processo(processo_id uuid) → jsonb
Roda a verificação em todos os itens; cria as linhas de `licenca`; marca `exige_licenca` e `tem_antidumping`.

### funcao: sugerir_riscos_processo(processo_id uuid) → integer
Insere em `processo_risco` os riscos da biblioteca cujas condições batem com o processo (modal, modalidade, primeira compra do fornecedor, fornecedor sem auditoria, produto com bateria, valor, rota com transbordo).

### funcao: liberar_pagamento(pagamento_id uuid) → jsonb
Só libera se: a conta do favorecido está verificada e ativa; o titular da conta é a empresa do contrato (`beneficiario_confere_razao_social`) ou há exceção escrita de diretor; a condição do pagamento está cumprida; não há inspeção reprovada sem decisão; quem chama tem papel financeiro, diretor ou administrador. Acima da alçada (`alcada_pagamento_usd`, com o valor convertido pela cotação do dia), a primeira chamada deixa o pagamento em `aguardando_segunda_aprovacao` e a liberação só acontece com a chamada de uma segunda pessoa, diferente da primeira, com papel diretor; os dois ficam gravados. `alcada_pagamento_usd` igual a 0, o padrão, pede a segunda aprovação em todo pagamento; vazio desliga. Sem duas pessoas habilitadas, uma delas diretor, nenhum pagamento é liberado, e a trava `FALTA_SEGUNDA_APROVACAO` explica quem falta. Devolve a lista de travas quando recusa. Ao entrar em `aguardando_segunda_aprovacao`, cria notificação para todo diretor diferente de quem liberou.

### funcao: propor_dado_bancario(dados jsonb) → uuid
Inclui conta de fornecedor ou de parceiro. Quem pode: comprador, coordenador, financeiro e administrador. Grava não verificada, com `alterado_por`; o comprador não lê a conta de volta. Dispara a triagem de sanções do banco.

### funcao: verificar_dado_bancario(dado_bancario_id uuid, metodo text, anexo_id uuid) → void
Marca a conta como verificada. Quem pode: financeiro ou administrador que não seja quem incluiu nem quem alterou a linha (`created_by`, `alterado_por`). Exige o método de conferência por outro canal e a evidência anexada. Atualiza `fornecedor_exterior.tem_conta_verificada`, resolve o alerta e destrava os pagamentos. O sistema exige, portanto, duas pessoas para pagar ao exterior.

### funcao: registrar_excecao_titular(dado_bancario_id uuid, motivo text) → void
O diretor aceita, por escrito, conta cujo titular não é a empresa do contrato (`beneficiario_confere_razao_social` falso). Só papel diretor, diferente de quem incluiu ou alterou a conta; motivo obrigatório. Grava `excecao_titular_por` e `excecao_titular_motivo`, registra atividade e tira a trava `TITULAR_DIVERGENTE`. Não substitui a verificação da conta.

### funcao: desativar_dado_bancario(dado_bancario_id uuid, motivo text) → void
Tira a conta de uso na hora, sem precisar de outra no lugar: é a resposta à suspeita de fraude. Quem pode: financeiro, diretor e administrador, com motivo. Põe `ativo` falso, atualiza `tem_conta_verificada`, devolve para `a_liberar` os pagamentos ainda não enviados, abre alerta crítico e registra atividade.

### funcao: registrar_envio_pagamento(pagamento_id uuid, pago_em date, swift_anexo_id uuid) → void
Único caminho para a situação `enviado`. Confere de novo, na hora, que a conta do pagamento está ativa e verificada; se não estiver, recusa com `CX084` e não grava nada. Quem devolve o pagamento para `a_liberar` é o gatilho `registrar_alteracao_dado_bancario`, na hora em que a conta muda. Grava `conta_conferida_no_envio_em` e o comprovante.

### funcao: cumprir_condicao_pagamento(pagamento_id uuid, documento_id uuid) → void
Marca a condição como cumprida, com a evidência (cópia do BL, inspeção aprovada, pedido confirmado), e passa o pagamento de `previsto` para `a_liberar`. Quem pode: comprador, coordenador, financeiro e administrador. O sistema a chama sozinho quando o documento ou o marco do gatilho acontece.

### funcao: confirmar_pagamento_fornecedor(pagamento_id uuid, confirmado_em date) → void
De `enviado` para `confirmado_pelo_fornecedor`. Quem pode: comprador, coordenador, financeiro e administrador.

### funcao: cancelar_pagamento(pagamento_id uuid, motivo text) → void
Só antes do envio. Quem pode: financeiro e administrador. Se estava liberado, publica `pagamento_exterior.suspenso`.

### funcao: vincular_cambio_pagamento(contrato_id uuid, pagamento_id uuid, valor numeric) → void
Vincula parte do contrato de câmbio ao pagamento, confere saldo e moeda, grava o custo de câmbio no processo.

### funcao: desfazer_vinculo_cambio(vinculo_id uuid, motivo text) → void
Conserta câmbio ligado ao pagamento errado. Só financeiro e administrador, com motivo. Cancela o vínculo (nunca apaga), devolve o valor a `contrato_cambio.saldo_a_vincular`, cancela os lançamentos de custo que o vínculo criou (tarifa, diferença de taxa e IOF) e, se o pagamento ficar sem nenhum câmbio, volta de `cambio_fechado` para `liberado`, com as duas aprovações mantidas. Recusa se o pagamento já foi enviado ou se o processo já foi fechado. Registra atividade.

### funcao: registrar_alteracao_dado_bancario() → trigger
Ao inserir conta em `fornecedor_dado_bancario`, ou ao tentar alterar uma existente: a alteração vira linha nova, com a anterior inativa; a conta nasce não verificada; abre alerta crítico; e todo pagamento do favorecido ainda não enviado (`previsto`, `a_liberar`, `aguardando_segunda_aprovacao`, `liberado`, `cambio_fechado`) volta para `a_liberar`, com as aprovações apagadas; o que já estava liberado publica `pagamento_exterior.suspenso`. Atualiza `fornecedor_exterior.tem_conta_verificada`.

### funcao: aprovar_numerario(numerario_id uuid, decisao text, observacao text) → void
Aprova ou recusa o numerário. Quem pode: financeiro e administrador, uma pessoa só: a alçada vale para pagamento ao exterior, não para numerário. Grava quem aprovou, compara com o estimado e publica o evento para o Finance quando a integração está ligada.

### funcao: aprovar_despesa_parceiro(despesa_id uuid, decisao text, motivo text) → uuid
Aprova ou glosa a despesa; a glosa exige motivo. Aprovada, cria o `custo_lancamento` realizado e devolve o id dele. Não aprova duas vezes.

### funcao: ratear_custos_processo(processo_id uuid, tipo text) → void
Distribui cada lançamento pelos itens conforme a base de rateio (valor, peso, volume, quantidade) e grava `custo_rateio` e, em `processo_item`, o custo por unidade total e o líquido (sem lançamentos com `recuperavel`), previsto ou realizado conforme `tipo`. Ordem de reserva quando falta a medida da base em algum item: a base indicada, depois valor, depois quantidade. Base `manual` é o lançamento ligado a um item só (`processo_item_id`). Resíduo: cada parte é arredondada a centavos e o centavo que sobra ou falta vai para o item de maior valor; a soma das partes é sempre igual ao lançamento. É a mesma regra do motor de custo.

### funcao: fechar_processo(processo_id uuid) → uuid
Confere se não há custo previsto sem realizado nem pendência; rateia o realizado; grava `fechamento_processo` com a memória; grava o preço em `produto_preco_historico`; publica o evento de fechamento. Exige o processo em `encerramento` com a lista da etapa completa; é a única função que muda o status para `concluido`.

### funcao: gravar_resultado_simulacao(simulacao_id uuid, resultado jsonb) → void
Grava totais, itens e memória devolvidos pelo motor de cálculo.

### funcao: registrar_declaracao(processo_id uuid, dados jsonb) → uuid
Grava número, data de registro, canal e totais da declaração. Troca o movimento previsto do Radar pelo realizado, com o valor aduaneiro em dólar e a data do registro. Grava os marcos `declaracao_registrada` e `canal_definido` e as datas-resumo do processo. Chamada de novo com o mesmo número no mesmo processo, atualiza (o canal costuma sair depois do registro); `CX095` só para número de outro processo.

### funcao: confirmar_recebimento(recebimento_id uuid) → jsonb
Fecha a conferência: soma o recebido em `processo_item.quantidade_recebida` e em `pedido_item.quantidade_recebida`, grava o marco `conferido` e, havendo falta, avaria ou item fora da especificação, abre a ocorrência e a reclamação ao fornecedor com o prazo de `pedido_exterior.prazo_reclamacao_dias`. Com a integração do Estoki ligada, é chamada pelo tratador do evento `recebimento.conferido`.

### funcao: radar_saldo(empresa_id uuid, na_data date) → jsonb
Calcula usado, comprometido e saldo do limite na janela de seis meses de calendário que termina na data (de `na_data` menos seis meses, exclusive, até `na_data`). Soma o valor aduaneiro em dólar dos movimentos da empresa, da matriz e das filiais dela. Conta importação direta, por conta e ordem e por encomenda; não conta processo sem cobertura cambial. Devolve também a data em que o próximo valor sai da janela e a margem de segurança configurada (`radar_margem_seguranca_pct`).

### funcao: normalizar_nome_empresa(nome text) → text
Função imutável: maiúsculas, sem acento, sem pontuação, sem texto entre parênteses e sem as palavras de forma societária e de atividade genérica: LTDA, S.A., EIRELI, ME, CO, COMPANY, LTD, LIMITED, INC, CORP, CORPORATION, LLC, GMBH, IMPORT AND EXPORT, IMPORT & EXPORT, IMP AND EXP, IMP & EXP, I/E, CITY. TRADING, TECHNOLOGY e INDUSTRIAL ficam, porque distinguem empresas. Usada nos índices de semelhança.

### funcao: processar_itens_brutos(fonte_id uuid, limite integer) → jsonb
Lê itens de `fonte_item_bruto` ainda não processados e grava na camada prata conforme o tipo; resolve importador e fornecedor por apelido confirmado; o que não resolver vai para `resolucao_entidade_fila`. Nunca junta sozinha dois nomes: nome igual depois de normalizado ou com semelhança alta entra na fila como sugestão, para confirmação em lote. Nome com 35 caracteres ou menos que seja começo de outro já conhecido entra com o aviso de nome cortado. Registro com `id_externo` é atualizado pela chave da fonte; sem ele, pela `hash_dedup`.

### funcao: resolver_entidade(fila_id uuid, acao text, alvo_id uuid) → integer
Confirma, rejeita ou cria cadastro novo para um nome bruto; atualiza os registros afetados; grava o apelido; manda reconsolidar os pares atingidos.

### funcao: desfazer_resolucao(fila_id uuid) → integer
Desfaz uma resolução, limpando os vínculos gravados por ela.

### funcao: mesclar_fornecedores(manter_id uuid, remover_id uuid) → void
Une dois cadastros duplicados, movendo vínculos, apelidos e evidências.

### funcao: consolidar_relacoes_comerciais(importador_id uuid) → integer
Recalcula `relacao_comercial` e `cobertura_fonte` para um importador ou para todos. Conta por fonte em `contagem_por_fonte`; escolhe como `fonte_principal_id` a fonte com mais registros do par no período e tira só dela `qtd_embarques`, peso e valor. Nunca soma fontes diferentes.

### funcao: comparar_periodos_importador(importador_id uuid, p1_inicio date, p1_fim date, p2_inicio date, p2_fim date) → table
Devolve por fornecedor os números dos dois períodos e a classificação: novo, sumiu, cresceu, caiu, estável.

### funcao: recalcular_classe_fornecedor(fornecedor_id uuid) → text
Soma os pesos das evidências e define a classe; classes "confirmada" só com evidência forte (auditoria presencial, Anatel, visita, registro com escopo de fabricação).

### funcao: gerar_evidencias_automaticas(fornecedor_id uuid) → integer
Cria evidências por regra: termo no nome, variedade de capítulos de NCM, quantidade de compradores, selo de marketplace, fabricante em homologação da Anatel.

### funcao: decidir_inspecao(inspecao_id uuid, decisao text, parecer text) → void
Registra a decisão depois do relatório: `liberar`, `liberar_com_ressalva` ou `barrar`. Liberar com ressalva depois de reprovação exige coordenador, diretor ou administrador e parecer. Grava `libera_embarque`, quem decidiu e quando; a reprovação abre ocorrência e mantém travados o saldo e o embarque; a liberação destrava e reavalia a lista de verificação.

### funcao: promover_item_lista(item_id uuid) → uuid
Cria ou liga o fornecedor a partir de um item de lista, com perfil de plataforma e ofertas.

### funcao: pontuar_cotacoes(rfq_id uuid, pesos jsonb) → void
Calcula a nota de cada proposta por custo nacionalizado, prazo, pedido mínimo, classe do fornecedor e desvios de especificação.

### funcao: tamanho_amostra_aql(lote integer, nivel text, aql numeric) → jsonb
Devolve letra de código, tamanho da amostra e números de aceite e rejeição pela tabela de amostragem.

### funcao: busca_global(termo text) → table
Busca por código, BL, contêiner, declaração, nome de fornecedor, importador, produto, NCM, artigo e termo; devolve tipo, id, título, subtítulo e rota.

### funcao: painel_indicadores(inicio date, fim date) → jsonb
Calcula os indicadores do painel e dos relatórios para o período.

### funcao: rotina_avaliar_alertas() → integer
Percorre as regras agendadas, cria alertas novos com chave de deduplicação, expira os que perderam o sentido e enfileira as notificações. Regra com vários limiares cria um alerta por limiar; regra diária não cria linha nova, renova `renovado_em` e os dados. As notificações do mesmo processo no mesmo dia saem agrupadas, uma por pessoa.

### funcao: reconhecer_alerta(alerta_id uuid) → void
### funcao: resolver_alerta(alerta_id uuid, resolucao text) → void

### funcao: rotina_atualizar_exposicao_cambial() → void
Grava a fotografia diária de `exposicao_cambial`.

### funcao: pausar_processo(processo_id uuid, motivo text) → void
Quem pode: comprador, coordenador e administrador. Muda o status para `pausado`, grava motivo e `pausado_em`; o semáforo fica cinza, a contagem de prazo de etapa para e os alertas de permanência não disparam. Prazos externos (free time, exigência, vencimento de pagamento) continuam.

### funcao: retomar_processo(processo_id uuid) → void
Volta o status para `ativo`, soma os dias em `dias_pausado`, limpa `pausado_em`, chama `recalcular_previsoes_processo` e recalcula a saúde.

### funcao: cancelar_processo(processo_id uuid, motivo text) → jsonb
Quem pode: coordenador e administrador. Recusa quando há pagamento enviado sem tratamento registrado (reembolso, crédito com o fornecedor ou perda assumida) ou carga já embarcada. Devolve ao pedido as quantidades alocadas, cancela os pagamentos ainda não enviados, cancela o movimento previsto do Radar, expira os alertas abertos, mantém documentos e histórico, muda o status para `cancelado` e publica o evento `importacao.cancelada`; cada pagamento que estava liberado gera `pagamento_exterior.suspenso`.

### funcao: duplicar_processo(processo_id uuid, dados jsonb) → uuid
Recompra: cria processo novo com as partes, a rota, a modalidade e os itens do original, como `recompra`, com `processo_origem_id`. Não copia datas, pagamentos, documentos, embarque nem custos realizados. Recusa se o fornecedor não está homologado ou se a cotação de origem está vencida, e avisa do crédito em aberto com o fornecedor.

### funcao: rotina_fechar_dia() → void
Recalcula a saúde de todos os processos ativos, o free time e as pendências; grava o batimento da rotina.

### funcao: rotina_limpar_infra() → jsonb
Apaga, em lotes, o dado de infraestrutura vencido: `fonte_item_bruto` processado, `integracao_chamada_log`, `edge_function_calls` e `webhook_events` com mais de 180 dias. Nunca apaga o item mais novo de cada `(fonte_id, tipo_item, id_externo)` de `fonte_item_bruto`: ele é a cópia vigente de sanções, atributos de NCM e medidas de defesa. Nunca toca em tabela de negócio. Devolve quantas linhas saíram de cada tabela e grava o batimento.

### funcao: registrar_atividade(entidade_tipo text, entidade_id uuid, tipo text, titulo text, detalhe jsonb) → void
Ponto único para gravar a linha do tempo.

### funcao: criar_link_publico(tipo text, entidade_id uuid, validade_dias integer) → text
Gera token aleatório, guarda só o hash, devolve o token uma vez. Em `tipo = 'cotacao'`, revoga o link anterior do convite e grava o novo em `rfq_convite.link_publico_id`.

### funcao: validar_link_publico(tipo text, token text) → uuid
Confere hash, validade e revogação; registra o acesso.

### funcao: eventos_tratador_do_sistema(evento_id uuid) → jsonb
Ponto de entrada que o kit de eventos chama para cada evento recebido em `evento_inbox`. Encaminha por tipo: `recebimento.conferido` grava o espelho do recebimento; `pagamento.efetuado` e `pagamento.estornado` atualizam o pagamento; `empresa.criada` e `empresa.atualizada` atualizam as chaves do Singu; o que não tiver tratamento devolve `sem_tratador`, sem erro. Idempotente por `evento_id`.

### funcao: fornecedor_dado_bancario_ler(dado_bancario_id uuid) → jsonb
Devolve os dados bancários de um fornecedor para quem tem papel financeiro, diretor ou administrador, e grava a leitura em `audit_logs`. É o único caminho de leitura da conta.

### funcao: usuario_pode_exportar(escopo text) → boolean
Diz se o usuário atual tem exceção vigente em `excecao_exportacao` para o escopo pedido. Usada pela tela para mostrar o botão e pela função de exportação para autorizar.

## Funções de apoio às telas

Cada uma confere o papel pelo grupo da tabela que grava (`permissoes.md`), roda em uma transação e grava atividade.

### funcao: parametro_fiscal_vigente(chave text, na_data date) → parametro_fiscal
Devolve a linha vigente na data; levanta erro quando não há.

### funcao: validar_cnpj(cnpj text) → boolean
Imutável. Aceita máscara e o CNPJ alfanumérico de 14 posições; confere os dois dígitos verificadores.

### funcao: registrar_nova_vigencia(tabela text, linha_atual_id uuid, dados jsonb) → uuid
Fecha a vigência atual no dia anterior e insere a linha nova. Só aceita `ncm_aliquota`, `ncm_exigencia`, `medida_defesa_comercial`, `parametro_fiscal`, `icms_uf`, `beneficio_fiscal_uf`, `tarifa_local` e `parceiro_tabela_preco`. Exige base legal nas fiscais.

### funcao: seguir_processo(processo_id uuid, seguir boolean) → void
Qualquer papel entra ou sai como `observador`, só para si.

### funcao: adicionar_item_checklist(processo_id uuid, etapa_id uuid, dados jsonb) → uuid
Item avulso, só daquele processo.

### funcao: atribuir_item_checklist(item_id uuid, responsavel_id uuid, prazo date) → void
Muda responsável e prazo do item.

### funcao: licao_virar_item(licao_id uuid, etapa_id uuid, dados jsonb) → uuid
Cria o item em `kanban_etapa_item_modelo` e marca a lição. Quem pode: coordenador e administrador.

### funcao: criar_pedido(dados jsonb) → uuid
Cria pedido e itens juntos, avulso ou a partir da cotação vencedora.

### funcao: criar_embarque(processo_id uuid, dados jsonb) → uuid
Cria embarque e contêineres juntos, validando o número de cada contêiner.

### funcao: conferir_prestacao_contas(prestacao_id uuid, decisao text, observacao text) → void
Aprova ou contesta; aprovada, encerra o numerário e registra o saldo.

### funcao: registrar_pagamento_numerario(numerario_id uuid, pago_em date, valor numeric, anexo_id uuid) → void
Só para numerário aprovado. Quem pode: financeiro e administrador.

### funcao: importar_custos_simulacao(processo_id uuid, simulacao_id uuid) → integer
Grava os custos previstos da simulação no processo; chamada de novo, substitui os previstos de origem `simulacao`.

### funcao: registrar_decisao(dados jsonb) → uuid
Grava `decisao_registro` e, quando vier de comparação de cenários, a escolha em `simulacao_comparacao`; ao substituir decisão, liga as duas.

### funcao: aplicar_verificacao(modelo_id uuid, entidade_tipo text, entidade_id uuid) → uuid
Cria a execução com a cópia dos itens. `entidade_tipo` é sempre nome de tabela.

### funcao: concluir_verificacao(execucao_id uuid, parecer text) → jsonb
Calcula a pontuação (ok vale o peso inteiro, alerta metade, reprovado zero, não se aplica fica fora). Item crítico reprovado reprova a execução; evidência obrigatória sem anexo impede concluir.

### funcao: importar_lista_sourcing(dados jsonb) → uuid
Cria a lista e os itens de um arquivo já lido, em uma transação.

### funcao: enviar_rfq(rfq_id uuid) → jsonb
Cria um link por convidado, grava `link_publico_id`, muda as situações e devolve os links uma única vez.

### funcao: registrar_resposta_cotacao(dados jsonb) → uuid
Grava proposta e itens, digitados ou vindos do link público, e atualiza convite e pedido de cotação. Resposta corrigida atualiza a mesma proposta até o prazo.

### funcao: escolher_cotacao(cotacao_id uuid, justificativa text) → void
Aprova a vencedora, rejeita as demais e conclui o pedido de cotação. A justificativa é obrigatória.

### funcao: atribuir_alerta(alerta_id uuid, responsavel_id uuid) → void
Quem pode: todos menos leitor.

### funcao: adiar_alerta(alerta_id uuid, ate date, motivo text) → void
Alerta crítico só é adiado por coordenador, diretor ou administrador, e por no máximo 3 dias.

### funcao: converter_alerta_em_ocorrencia(alerta_id uuid) → uuid
Abre a ocorrência com os dados do alerta e liga as duas.

### funcao: testar_regra_alerta(regra_id uuid) → table
Avalia a regra e devolve o que dispararia hoje, sem gravar.

### funcao: revogar_link_publico(link_id uuid, motivo text) → void
Quem pode: quem criou o link, coordenador e administrador.

### funcao: reenviar_evento(outbox_id uuid) → void
Só administrador. Recoloca na fila um evento que esgotou as tentativas.

### visao: vw_ncm_atributos
Atributos exigidos por NCM no Portal Único, lidos do último item de `fonte-siscomex-atributos`. Visão com dono, só com o dado público, para a aba do catálogo do produto.

### funcao: consolidar_busca_plataforma(p_busca_id uuid)
Fecha a busca: lê os itens já gravados, marca as repetições do mesmo perfil dentro da busca, calcula o resumo por auditora e por faixa de preço, cria a lista em `lista_sourcing` com `limites_md` padrão da plataforma e grava `lista_id`, `itens_lidos` e `concluida_em`. Devolve o identificador da lista. Não cria fornecedor.
