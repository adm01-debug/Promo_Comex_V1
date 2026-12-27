# Manual da importação bem feita

A experiência do setor que o sistema carrega: como uma importação da China ou da Índia acontece, etapa por etapa, o que conferir em cada uma, o que costuma dar errado e como evitar. Este manual é a fonte das cargas iniciais de `kanban_etapa`, `kanban_etapa_item_modelo`, `marco_tipo`, `regra_alerta`, `verificacao_modelo` e `conhecimento_artigo`. O catálogo de riscos (77), o glossário (144 termos) e as fontes de cada afirmação estão em `pesquisa/06_riscos_conformidade_glossario.md`; portos, estados e incentivos em `pesquisa/05_portos_estados_incentivos.md`; tributos em `pesquisa/09_tributos_reforma_e_apis_oficiais.md`.

Regra do manual: o que aqui é regra fiscal ou aduaneira vem com a fonte na pesquisa; antes de decidir com dinheiro, confirmar com o despachante e com o contador.

## 1. Três decisões antes de comprar

### 1.1 Modalidade: CNPJ próprio, conta e ordem ou encomenda

| | Direta (CNPJ próprio) | Conta e ordem | Encomenda |
| --- | --- | --- | --- |
| Quem compra do fornecedor | A empresa | A empresa, com a trading prestando serviço | A trading, com recursos dela, e revende |
| Quem registra a declaração | A empresa | A trading | A trading |
| Quem fecha o câmbio | A empresa | A empresa | A trading |
| Habilitação (Radar) | Precisa, e o valor conta no limite | Precisa, e o valor conta no limite do adquirente | Precisa, e o valor conta no limite do encomendante e no da trading |
| ICMS da importação é do estado | Da empresa | Da empresa (adquirente) | Da trading |
| Nota que a empresa recebe | A própria nota de entrada | Nota de saída da trading e nota de serviço | Nota de venda da trading |
| O que a empresa controla | Tudo | Compra e pagamento; a trading cuida do despacho | Só o pedido à trading |
| Quando faz sentido | Volume recorrente e time preparado | Começar sem estrutura de despacho | Não imobilizar caixa; aceitar depender da trading |

Pontos que o sistema lembra na hora da escolha:
- Conta e ordem e encomenda exigem contrato e vínculo no Portal Único antes do registro da declaração.
- Incentivo fiscal do estado da trading não vale para a empresa na conta e ordem: o ICMS é do estado do adquirente. São Paulo autuou adquirentes que fizeram o contrário.
- Na encomenda, se a empresa adiantar dinheiro à trading além do sinal, a operação pode ser requalificada como conta e ordem.
- A habilitação limitada permite importar até US$ 50 mil ou até US$ 150 mil a cada seis meses consecutivos, conforme a capacidade financeira estimada; a ilimitada vem com capacidade acima disso. Sem operação por 12 meses, a habilitação cai.
- O limite conta pelo valor aduaneiro (mercadoria mais frete e seguro até o destino), não pelo valor da mercadoria na origem. Vale para o adquirente na conta e ordem e para o encomendante na encomenda (IN RFB 1.984/2020, art. 17, §§ 1º e 3º, em `pesquisa/09`, seção 5): comprar por trading não é saída para quem está perto do limite. Importação sem cobertura cambial, como amostra grátis, não conta. Quem vai passar do limite pede antes a revisão da estimativa.

### 1.2 Porto e estado

- O porto não define o ICMS. Na importação direta, o ICMS é do estado da empresa em qualquer porto. Escolhe-se o porto por custo total e prazo.
- Comparação que o sistema faz por cenário: frete + seguro + tributos + ICMS efetivo + taxas do terminal + armazenagem pelos dias previstos + risco de conferência + sobreestadia provável + transporte até o estoque + custo do dinheiro parado + custo da estrutura ou taxa da trading.
- Santos aparece em todos os serviços diretos da Ásia, com fila e taxas de terminal maiores. Itapoá, Navegantes, Itajaí e Rio de Janeiro têm taxa de terminal menor. O Nordeste tem trânsito mais longo e só compensa para cliente da região.
- Abaixo de 8 a 10 metros cúbicos por embarque, comparar carga fracionada e aéreo; incentivo estadual não paga estrutura.
- Incentivo estadual (Santa Catarina, Espírito Santo, Rondônia, Goiás e outros) só entra na conta com estabelecimento real no estado ou com trading por encomenda. O ganho bruto estimado fica entre 1% e 3% do valor da saída, mais o alívio de caixa.
- Todo incentivo de comércio cai para 90%, 80%, 70% e 60% de 2029 a 2032 e acaba em 2033. Estrutura montada por causa dele precisa se pagar em cerca de cinco anos.
- Venda de brinde para consumidor final em outro estado tem diferencial de alíquota; o crédito de 4% não vale nada para esse cliente.
- Riscos de escolher só pelo benefício: autuação no estado de destino, suspensão do regime, custo logístico maior que o imposto poupado.

### 1.3 Produto piloto

A primeira importação deve ser de item sem bateria, sem radiofrequência, sem contato com alimento, sem uso infantil e sem marca de terceiro. Mochila, bolsa e caderno costumam atender. Para qualquer item, o verificador de NCM mostra antes da compra: alíquotas, exigência de órgão, antidumping e atributos do catálogo.

Antidumping em vigor contra a China que atinge brindes, em dezembro de 2026: louça e canecas de cerâmica, canetas esferográficas, lápis, escovas de cabelo, alto-falantes, cadeados, calçados, ventiladores de mesa e espelhos. Conferir a lista oficial antes de cada compra, porque ela muda.

## 2. As 14 etapas do Kanban

Cada etapa abaixo vira uma coluna. Os itens marcados **[obrigatório]** travam a saída da etapa; os demais avisam. O prazo é a permanência esperada; passou dele, o cartão amarela; passou do dobro, fica vermelho. Nas etapas de prazo "conforme o pedido" e "conforme a rota", o prazo do cartão é a data prevista do marco de saída (`kanban_etapa.sla_origem = marco_saida`). As etapas são configuráveis na tela `/config/kanban`.

Item com condição entre chaves só entra na lista do processo quando a condição vale para ele; as condições são as do domínio `condicao_item_checklist` (`dados_06_processo.md`). As marcas de modal (`maritimo`, `conteiner_cheio`, `nao_courier`, `courier`) viram `aplica_modais` no item; as de modalidade (`declaracao_propria`, que é a importação direta, e `encomenda`) viram `aplica_modalidades`; as demais viram `condicao`. Um item pode ter uma marca de cada tipo, e precisa de todas para entrar. Assim, processo aéreo não recebe item de contêiner, recompra não recebe item de primeira compra e pedido sem sinal não recebe item de sinal: ninguém dispensa item à mão por ele não se aplicar. Etapa marcada "Não se aplica ao modal" é pulada pelo cartão.

Quando o fato físico acontece (o navio sai, a carga chega), o cartão anda sozinho mesmo com item obrigatório pendente: a pendência continua na etapa em que nasceu, aparece no cartão e trava a saída seguinte. O cartão nunca fica atrás da carga. Do despacho em diante, toda mudança de etapa é confirmada por uma pessoa.

### Etapa 1 — `planejamento` · Planejamento · macrofase planejar · prazo 7 dias
Quem faz: compras e financeiro. Marco de saída: `planejamento_aprovado`.
- [obrigatório] Produto com NCM definido e parecer de classificação.
- [obrigatório] Verificação de conformidade rodada: licenças, órgãos, antidumping.
- [obrigatório] Simulação de custo aprovada, com economia contra o preço nacional.
- [obrigatório] Modalidade escolhida e, se houver trading, contrato vigente.
- [obrigatório] Saldo do Radar suficiente para o valor previsto.
- Data de necessidade informada e data limite do pedido calculada, com os feriados da China.
- Riscos do processo revisados.
Riscos típicos: comprar item que exige certificação sem saber; estourar o limite do Radar; margem que some com o imposto.

### Etapa 2 — `cotacao` · Cotação · macrofase comprar · prazo 14 dias
Quem faz: compras. Marco de saída: `fornecedor_escolhido`.
- [obrigatório] Pedido de cotação enviado a pelo menos três fornecedores. {primeira_compra}
- [obrigatório] Diligência do fornecedor escolhido aprovada: registro empresarial, escopo de fabricação, endereço de fábrica, auditoria, triagem em listas de sanções. {primeira_compra}
- [obrigatório] Classe do fornecedor registrada com evidências (fábrica, trading ou indefinido). {primeira_compra}
- [obrigatório] Amostra aprovada e guardada como amostra de ouro. {primeira_compra}
- [obrigatório] Cotação vencedora escolhida pelo custo nacionalizado, com a justificativa.
- [obrigatório] Recompra: fornecedor homologado, amostra de ouro guardada e cotação atualizada, com validade vigente. {recompra}
- Cotações de frete pedidas a dois ou mais agentes de carga.
Riscos típicos: trading que se apresenta como fábrica; amostra perfeita e lote ruim; preço bom com especificação trocada.

### Etapa 3 — `pedido` · Pedido e proforma · macrofase comprar · prazo 5 dias
Quem faz: compras. Marco de saída: `pedido_confirmado`.
- [obrigatório] Pedido de compra enviado com especificação, tolerâncias, embalagem, marcação das caixas, prazo, multa por atraso e direito de inspeção.
- [obrigatório] Proforma recebida e conferida contra o pedido: razão social, itens, preços, incoterm, porto, prazo, dados bancários.
- [obrigatório] Contrato ou pedido com carimbo da empresa do fornecedor.
- [obrigatório] Dados bancários do fornecedor verificados por outro canal; o titular da conta é a mesma empresa do contrato.
- [obrigatório] Arte do rótulo e da etiqueta aprovada antes de produzir: texto em português, país de origem, importador com CNPJ e, em têxtil, composição e cuidados.
- [obrigatório] Bateria: relatório UN 38.3 e ficha de segurança recebidos antes de fechar o pedido. {tem_bateria}
- Incoterm recomendado para começar: FOB, com frete e seguro contratados pela empresa.
- Cadastro do produto no Catálogo do Portal Único iniciado; licença pedida, se o item exigir licença antes do embarque.
Riscos típicos: golpe da troca de conta por e-mail; pedido sem especificação escrita; licença que precisava existir antes do embarque.

### Etapa 4 — `sinal` · Sinal · macrofase comprar · prazo 3 dias
Quem faz: financeiro. Marco de saída: `sinal_pago`.
- [obrigatório] Pagamento do sinal liberado no sistema, com as travas atendidas. {tem_sinal}
- [obrigatório] Câmbio fechado e comprovante da remessa anexado. {tem_sinal_com_cambio}
- [obrigatório] Confirmação de recebimento pelo fornecedor. {tem_sinal}
- [obrigatório] Encomenda: adiantamento à trading dentro do sinal do contrato; valor acima dele pode fazer a operação ser tratada como conta e ordem. {encomenda}
- Cotação de câmbio em pelo menos duas instituições, comparando o custo efetivo contra a taxa oficial do dia.
Riscos típicos: pagar para conta errada; diferença de taxa alta por não cotar.

### Etapa 5 — `producao` · Produção · macrofase produzir · prazo conforme o pedido
Quem faz: compras. Marco de saída: `producao_concluida`.
- [obrigatório] Amostra de pré-produção aprovada antes da produção em massa. {primeira_compra_ou_personalizado}
- [obrigatório] Data de carga pronta confirmada pelo fornecedor.
- Acompanhamento semanal com foto: matéria-prima, início, metade, acabamento, embalagem.
- Inspeção durante a produção no primeiro pedido de um fornecedor, quando o valor justificar.
- Inspeção pré-embarque agendada para quando a produção estiver concluída e 80% embalada.
- Reserva de frete pedida duas a três semanas antes da carga pronta.
Riscos típicos: atraso descoberto só no fim; parada de fábrica no Ano Novo Chinês; material trocado.

### Etapa 6 — `inspecao` · Inspeção · macrofase produzir · prazo 5 dias
Quem faz: compras, com empresa de inspeção. Marco de saída: `inspecao_aprovada`.
Não se aplica ao modal: courier
- [obrigatório] Inspeção pré-embarque realizada por terceiro, com amostragem definida (nível II; crítico 0; maior 2,5; menor 4,0, salvo outro acordo). {exige_inspecao}
- [obrigatório] Relatório recebido e decisão registrada: liberar, liberar com ressalva ou barrar. {exige_inspecao}
- [obrigatório] Reprovação tratada: retrabalho e nova inspeção antes de qualquer saldo. {inspecao_reprovada}
- Conferência de quantidade, embalagem, marcação das caixas e rótulo em português.
Riscos típicos: embarcar lote reprovado por pressa; pagar o saldo antes do relatório.

### Etapa 7 — `embarque` · Reserva e embarque · macrofase embarcar · prazo 10 dias
Quem faz: compras e agente de carga. Marco de saída: `embarcado`.
Não se aplica ao modal: courier
- [obrigatório] Reserva confirmada, com navio, data limite de entrega da carga e data limite dos documentos. {nao_courier}
- [obrigatório] Seguro internacional contratado antes do embarque. {nao_courier}
- [obrigatório] Rascunhos de invoice, packing list e BL conferidos entre si e contra o pedido: consignatário com CNPJ, descrição, NCM, quantidades, pesos, volumes, incoterm, portos.
- [obrigatório] Rascunho do BL aprovado por escrito. {maritimo}
- [obrigatório] Licença deferida, se o item exige licença antes do embarque. {exige_licenca_antes_do_embarque}
- [obrigatório] Saldo pago antes do embarque, com a inspeção aprovada. {saldo_antes_do_embarque}
- [obrigatório] Embalagem de madeira com marca IPPC, ou palete sem madeira bruta, confirmada pelo fornecedor. {nao_courier}
- Free time negociado e registrado; supervisão de carregamento quando o valor justificar.
Riscos típicos: BL com erro, que custa caro para corrigir depois; carga rolada para outro navio; embarcar sem licença.

### Etapa 8 — `transito` · Em trânsito · macrofase transitar · prazo conforme a rota
Quem faz: financeiro, compras e despachante. Marco de saída: `chegada`.
- [obrigatório] BL emitido e cópia recebida. {nao_courier}
- [obrigatório] Saldo pago contra cópia do BL e relatório de inspeção aprovado. {saldo_contra_bl}
- [obrigatório] BL original recebido ou liberação eletrônica confirmada. {maritimo}
- [obrigatório] Documentos enviados ao despachante: invoice, packing list, BL, certificados. {nao_courier}
- [obrigatório] Numerário estimado e aprovado. {nao_courier}
- Rastreio ativo; mudança de previsão de chegada acompanhada.
- [obrigatório] Rascunho da declaração conferido contra invoice, packing list e catálogo; produto ativo no Catálogo do Portal Único. {declaracao_propria} {nao_courier}
Riscos típicos: chegar sem documento original; previsão de chegada que muda e ninguém vê; numerário pedido em cima da hora.

### Etapa 9 — `chegada` · Chegada · macrofase nacionalizar · prazo 3 dias
Quem faz: despachante e agente de carga. Marco de saída: `presenca_de_carga`.
Não se aplica ao modal: courier
- [obrigatório] Atracação e descarga registradas; início do free time registrado. {nao_courier}
- [obrigatório] AFRMM pago e conhecimento eletrônico regular. {maritimo}
- [obrigatório] Presença de carga informada pelo terminal. {nao_courier}
- Taxas do agente no destino conferidas contra a cotação.
Riscos típicos: free time correndo sem ninguém contar; taxa de destino fora do combinado.

### Etapa 10 — `despacho` · Despacho aduaneiro · macrofase nacionalizar · prazo 5 dias
Quem faz: despachante. Marco de saída: `desembaracado`.
- [obrigatório] Declaração registrada (DUIMP) e número informado. {nao_courier}
- [obrigatório] Tributos recolhidos; comprovantes anexados. {nao_courier}
- [obrigatório] Canal informado; exigências respondidas no prazo. {nao_courier}
- [obrigatório] ICMS recolhido ou exonerado, conforme o caso. {nao_courier}
- [obrigatório] Desembaraço registrado, com o comprovante. {nao_courier}
- [obrigatório] Tributos da remessa expressa pagos ao courier, com o comprovante. {courier}
- Tributos recolhidos comparados com a simulação.
Riscos típicos: classificação contestada (multa de 1% do valor aduaneiro); licença faltando (multa de 30%); valor contestado; carga parada: sem declaração em 90 dias vira abandono.

### Etapa 11 — `liberacao` · Liberação e retirada · macrofase entregar · prazo 3 dias
Quem faz: despachante e transportadora. Marco de saída: `retirada`.
Não se aplica ao modal: courier
- [obrigatório] Armazenagem e taxas do terminal pagas. {nao_courier}
- [obrigatório] Carga liberada pelo armador. {maritimo}
- [obrigatório] Nota fiscal de entrada emitida e conferida contra a declaração (ou nota da trading recebida).
- [obrigatório] Transporte contratado, com seguro. {nao_courier}
Riscos típicos: armazenagem que dobra por atraso de um dia; nota com valor errado.

### Etapa 12 — `transporte` · Transporte interno · macrofase entregar · prazo 3 dias
Quem faz: transportadora. Marco de saída: `entregue`.
Não se aplica ao modal: courier
- [obrigatório] Coleta realizada e entrega confirmada.
- [obrigatório] Contêiner vazio devolvido dentro do prazo, com comprovante. {conteiner_cheio}
Riscos típicos: cobrança de sobreestadia por devolução tardia do vazio.

### Etapa 13 — `recebimento` · Recebimento · macrofase entregar · prazo 2 dias
Quem faz: estoque. Marco de saída: `conferido`.
- [obrigatório] Lacre conferido. {conteiner_cheio}
- [obrigatório] Itens contados contra o packing list.
- [obrigatório] Avarias e faltas fotografadas e registradas.
- [obrigatório] Entrada no estoque feita.
- Reclamação ao fornecedor aberta, se houver divergência, dentro do prazo de reclamação do contrato.
Riscos típicos: descobrir falta depois de perder o prazo de reclamação.

### Etapa 14 — `encerramento` · Encerramento · macrofase encerrar · prazo 15 dias
Quem faz: financeiro e compras. Marco de saída: `encerrado`.
- [obrigatório] Prestação de contas do despachante recebida e conferida. {nao_courier}
- [obrigatório] Todos os custos realizados lançados; rateio feito.
- [obrigatório] Processo fechado: custo por unidade, previsto contra realizado, economia contra o nacional.
- [obrigatório] Fornecedor e parceiros avaliados.
- Lições aprendidas registradas; o que virou regra entra na lista de verificação da etapa.
- Dossiê do processo arquivado.

## 3. O que muda por modalidade e por modal

- **Conta e ordem e encomenda**: as etapas 10 e 11 são executadas pela trading; os itens viram "informação recebida da trading" e o numerário é o fluxo financeiro principal. Na encomenda, as etapas 4 e 8 não têm câmbio da empresa: há o pagamento à trading conforme o contrato.
- **Aéreo**: sem AFRMM, sem contêiner e sem free time de contêiner; a armazenagem no aeroporto conta por dia desde a chegada. As etapas 7 a 9 levam dias, não semanas.
- **Carga fracionada**: entra a desconsolidação na chegada; a taxa do agente no destino pesa mais.
- **Courier (amostras e pequeno volume)**: processo simplificado. O cartão pula inspeção, embarque, chegada, liberação e transporte; no despacho, vale o item de tributos pagos ao courier. Amostra grátis entra sem cobertura cambial e não consome o limite do Radar.
- **Recompra**: o processo nasce por "duplicar" a partir de um processo encerrado do mesmo fornecedor; a etapa de cotação pede só a cotação atualizada.
- **Embarque parcial**: o segundo embarque de um pedido nasce na etapa em que a carga está, herda do pedido o que já foi feito, e o saldo é calculado pela invoice de cada embarque, descontada a parte proporcional do sinal.

## 4. Marcos

Na ordem: `planejamento_aprovado`, `fornecedor_escolhido`, `amostra_aprovada`, `pedido_confirmado`, `sinal_pago`, `producao_iniciada`, `amostra_pre_producao_aprovada`, `producao_concluida`, `inspecao_aprovada`, `reserva_confirmada`, `carga_entregue_no_porto`, `embarcado`, `bl_emitido`, `saldo_pago`, `documentos_originais_recebidos`, `transbordo`, `chegada`, `atracado`, `descarregado`, `presenca_de_carga`, `declaracao_registrada`, `canal_definido`, `desembaracado`, `icms_recolhido`, `carga_liberada_pelo_armador`, `retirada`, `entregue`, `vazio_devolvido`, `conferido`, `encerrado`. Os marcos de `embarcado` a `vazio_devolvido` podem vir do rastreio; os demais são gravados pelo sistema ou por pessoa.

## 5. Regras de alerta iniciais

| Código | Dispara quando | Padrão | Severidade |
| --- | --- | --- | --- |
| `PARADO_NA_ETAPA` | Permanência acima do prazo da etapa; na etapa de prazo dinâmico, depois da data prevista do marco de saída | prazo e dobro do prazo; data prevista e sete dias depois | média e alta |
| `DATA_LIMITE_PEDIDO` | Falta pouco para a data limite do pedido | 7 e 2 dias antes | média |
| `PRODUCAO_ATRASADA` | Nova data de carga pronta além da prometida | qualquer atraso | alta |
| `FERIADO_CHINA` | Produção ou embarque cai em parada de fábrica | 45 dias antes | média |
| `INSPECAO_REPROVADA` | Resultado reprovado | imediato | crítica |
| `DOC_OBRIGATORIO_FALTANDO` | Documento exigido pela etapa não aprovado | 3 dias na etapa | alta |
| `CORTE_DOCUMENTOS` | Data limite dos documentos do embarque | 3 e 1 dia antes | alta |
| `ETA_MUDOU` | Previsão de chegada mudou além da tolerância, comparada com a última previsão avisada | 2 dias | média |
| `CARGA_ROLADA` | Navio ou viagem mudou depois da reserva, pelo rastreio ou por alteração digitada | imediato | alta |
| `SALDO_SEM_CONDICAO` | Tentativa de pagar saldo sem cópia do BL ou sem inspeção aprovada | imediato | crítica |
| `DADO_BANCARIO_ALTERADO` | Conta do fornecedor incluída ou alterada | imediato | crítica |
| `PAGAMENTO_VENCENDO` | Vencimento de pagamento ao exterior | 5 e 1 dia antes | alta |
| `ORIGINAL_NAO_RECEBIDO` | Chegada próxima sem BL original nem liberação eletrônica | 7 dias antes da chegada | alta |
| `NUMERARIO_NAO_APROVADO` | Chegada próxima sem numerário aprovado | 5 dias antes | alta |
| `NUMERARIO_ACIMA_DO_PREVISTO` | Numerário pedido maior que o estimado | 10% | média |
| `FREE_TIME_VENCENDO` | Fim do free time do contêiner | 7, 3 e 1 dia antes | alta e crítica |
| `FREE_TIME_VENCIDO` | Contêiner não devolvido depois do free time | um alerta, renovado todo dia com os dias e o valor acumulado | crítica |
| `CARGA_SEM_DECLARACAO` | Presença de carga sem declaração registrada | 6 dias | alta |
| `DECLARACAO_SEM_DESEMBARACO` | Declaração registrada sem desembaraço | 11 dias | alta |
| `DESEMBARACO_SEM_RETIRADA` | Desembaraço sem retirada | 6 dias | alta |
| `RISCO_ABANDONO` | Carga sem declaração perto do prazo de abandono | 60 e 75 dias | crítica |
| `EXIGENCIA_VENCENDO` | Prazo de exigência fiscal | 2 dias antes | crítica |
| `LICENCA_VENCENDO` | Validade de licença ou certificação | 30, 15 e 7 dias antes | alta |
| `HABILITACAO_VENCENDO` | Validade de habilitação da empresa | 60 e 30 dias antes | alta |
| `RADAR_PERTO_DO_LIMITE` | Uso do limite na janela de seis meses | 80% | alta |
| `CUSTO_ACIMA_DO_PREVISTO` | Realizado acima do previsto por categoria | 10% | média |
| `DESPESA_ACIMA_DA_TABELA` | Despesa de parceiro acima da tabela combinada | qualquer valor | média |
| `DIVERGENCIA_DOCUMENTAL` | Conferência cruzada achou diferença | imediato | alta |
| `ANTIDUMPING_NO_ITEM` | Item com medida de defesa comercial | na criação | alta |
| `FORNECEDOR_EM_SANCAO` | Nome do fornecedor ou do banco em lista de sanções | imediato | crítica |
| `FORNECEDOR_NOVO_DETECTADO` | Monitoramento achou fornecedor novo de um importador | na rodada | informativa |
| `PARAMETRO_FISCAL_SEM_CONFERENCIA` | Parâmetro sem conferência recente | 90 dias | baixa |
| `FONTE_FALHANDO` | Fonte de dados com erro seguido | 3 execuções | média |
| `FONTE_PERTO_DO_TETO` | Gasto da fonte paga perto do teto mensal | 80% | média |
| `CARGA_PRONTA_VENCIDA` | Data de carga pronta passou sem o marco de produção concluída | 1 e 5 dias depois | alta |
| `PRODUCAO_SEM_NOTICIA` | Pedido em produção sem registro de andamento | 10 dias | média |
| `COTACAO_VENCENDO` | Validade da cotação do fornecedor escolhido ou da cotação de frete escolhida | 5 e 1 dia antes | média |
| `LICENCA_PENDENTE` | Licença que bloqueia o embarque ainda não deferida perto da data de carga pronta | 21 e 7 dias antes | alta |
| `EMBARCOU_COM_PENDENCIA` | Carga embarcou com seguro, inspeção, licença ou saldo pendente | imediato | crítica |
| `CATALOGO_PENDENTE` | Produto ainda não ativo no Catálogo do Portal Único perto da chegada | 15 e 7 dias antes | alta |
| `ARMAZENAGEM_MUDA_DE_PERIODO` | Carga no terminal perto do fim do período de armazenagem em curso | 2 dias antes | alta |
| `CAMBIO_ACIMA_DO_ORCADO` | Taxa do dia acima da taxa orçada, com parcela em aberto | 5% | média |
| `ANTECIPADO_SEM_EMBARQUE` | Pagamento antecipado sem embarque, perto do limite de 360 dias | 300 e 340 dias | crítica |
| `ADIANTAMENTO_NA_ENCOMENDA` | Pagamento à trading acima do sinal do contrato antes da nota de venda | imediato | alta |
| `PRAZO_DE_RECLAMACAO_VENCENDO` | Falta ou avaria no recebimento sem reclamação aberta, perto do prazo do contrato | 5 dias antes | alta |
| `PRECO_ABAIXO_DA_REFERENCIA` | Preço por quilo do item muito abaixo da estatística oficial do NCM | 40% abaixo | média |
| `PRODUTO_COM_FORNECEDOR_UNICO` | Produto ativo com um só fornecedor homologado | rodada mensal | informativa |
| `RADAR_SEM_OPERACAO` | Habilitação perto de cair por 12 meses sem operação | 60 e 30 dias antes | alta |
| `CANAL_NAO_VERDE` | Declaração caiu em canal amarelo, vermelho ou cinza: abre ocorrência e refaz as previsões | imediato | alta |

Volume de avisos: regra com vários limiares gera um alerta por limiar; regra diária renova o mesmo alerta, sem criar outro; os alertas do mesmo processo no mesmo dia saem em um aviso só para cada pessoa.

## 6. Modelos de lista de verificação iniciais

- **Diligência de fornecedor**: registro e código empresarial conferidos; escopo com fabricação; endereço de fábrica diferente de sala comercial; fotos ou vídeo ao vivo da linha; auditoria por terceiro; certificados conferidos no emissor; referências de clientes; exportador próprio; nome fora das listas de sanções; conta bancária em nome da mesma empresa.
- **Conferência de proforma**: razão social e endereço; itens, quantidades e preços; incoterm e porto; prazo de produção; condição de pagamento; validade; dados bancários; carimbo.
- **Conferência de invoice e packing list**: importador com CNPJ; descrição igual à do pedido; NCM; quantidades; preços; pesos bruto e líquido; volumes; marcação; país de origem; fabricante.
- **Conferência do rascunho de BL**: embarcador; consignatário com CNPJ; parte a notificar; portos; descrição; NCM; volumes; peso; contêiner e lacre; frete pago ou a pagar; tipo de liberação.
- **Pré-embarque**: inspeção aprovada; licença deferida; seguro contratado; documentos conferidos; free time registrado; saldo programado.
- **Primeira importação**: os 23 passos da lista mestra da pesquisa 06, na ordem.
- **Recebimento**: lacre; contagem; avarias; fotos; prazo de reclamação.
- **Encerramento**: prestação de contas; custos; rateio; avaliações; lições; dossiê.

## 7. Câmbio e pagamento

- Condição mais comum com fábrica chinesa: 30% de sinal e 70% contra cópia do BL. O sistema gera as parcelas a partir do pedido e só libera o saldo com a condição cumprida.
- O saldo é o da invoice, não o do pedido: a quantidade embarcada varia dentro da tolerância combinada. Ao aprovar a invoice, o sistema recalcula o saldo; diferença acima da tolerância vira divergência.
- Pagar ao exterior exige duas pessoas: uma inclui ou altera a conta do fornecedor, outra confere por outro canal. A conta é conferida de novo na hora do envio. Todo pagamento pede também uma segunda aprovação, de um diretor diferente de quem liberou (decisão do dono, D-14).
- O valor pago ao exterior tem de fechar com a invoice e com a declaração. Desconto "por fora" e invoice menor que o pago não entram no sistema.
- Pagamento antecipado é permitido até 360 dias antes do embarque.
- O imposto sobre operação de câmbio no pagamento de mercadoria importada está isento segundo a pesquisa; o parâmetro fica em `parametro_fiscal` para conferência.
- Comparar instituições pelo custo efetivo total, não pela taxa: o sistema mostra a diferença contra a taxa oficial do dia.
- A exposição em moeda estrangeira aparece todo dia: quanto está em aberto e quanto custa cada dez centavos de variação.

## 8. Linguajar

O glossário completo, com 144 termos e siglas em português e inglês, é carregado de `pesquisa/06_riscos_conformidade_glossario.md` para `glossario_termo` e aparece como dica ao passar o mouse em qualquer tela.
