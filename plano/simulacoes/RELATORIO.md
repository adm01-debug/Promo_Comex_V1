# Simulações de cenários do dia a dia — relatório

Antes de o plano ir para o repositório, o contrato (banco, funções, telas, integrações), o manual e o motor de custo passaram por uma bateria de simulações. Cada simulador monta situações do dia a dia de uma importadora, aplica as regras como estão escritas no plano e procura falha, lacuna e regra com duas leituras. O que apareceu foi corrigido no plano, e a bateria rodou de novo.

O sistema ainda não existe: o que se simula aqui é o projeto dele. Cada simulador lê as regras direto dos arquivos do plano, então muda junto com o plano. As frequências usadas para sortear os cenários são premissas, escritas em cada seção; servem para achar as situações, não para medir o mercado.

## Resultado

| | Rodada 1: plano como estava | Rodada 2: plano corrigido |
| --- | --- | --- |
| Cenários rodados | 100.019 | 105.178 |
| Verificações feitas | 1.252.250 | 1.351.173 |
| Regras que o contrato definia, das 40 que as simulações cobraram | 0 | 40 |
| Achados | 54 (4 de bloqueio, 38 de gravidade alta, 11 média, 1 baixa) | 2 (0 em aberto, 2 aceitos com justificativa) |

## Os simuladores

| Código | Simulador | Cenários | Verificações | Achados na rodada 1 | Em aberto no fim |
| --- | --- | --- | --- | --- | --- |
| S01 | Acesso: cada papel em cada tela | 621 | 1.951 | 6 | 0 |
| S02 | Cobertura: riscos, alertas e ações de tela | 125 | 302 | 6 | 0 |
| S03 | Motor de custo | 51.284 | 104.859 | 6 | 0 |
| S04 | Pagamento ao exterior e troca de conta bancária | 48 | 2.682 | 4 | 0 |
| S05 | Ciclo de vida do processo no Kanban | 10.000 | 547.157 | 9 | 0 |
| S06 | Rastreio, datas e free time | 6.000 | 84.328 | 4 | 0 |
| S07 | Limite do Radar | 4.000 | 337.638 | 6 | 0 |
| S08 | Inteligência: nomes de fornecedor e registros de embarque | 8.843 | 13.713 | 4 | 0 |
| S09 | Pedido, alocação, embarque parcial e uso simultâneo | 8.098 | 8.099 | 4 | 0 |
| S10 | Prazos: da necessidade no estoque à data limite do pedido | 5.000 | 10.002 | 2 | 0 |
| S11 | Eventos entre sistemas | 6.000 | 141.519 | 3 | 0 |

Para rodar de novo: `python3 plano/ferramentas/simulador/rodar.py --rodada N` e depois `python3 plano/ferramentas/simulador/relatorio.py`. O executor roda a bateria sempre que mexer no contrato: achado de bloqueio ou de gravidade alta em aberto faz o comando sair com erro.

## Achados, por simulador

### S01 — Acesso: cada papel em cada tela

Premissas:
- Visões são `security_invoker = true`: valem as políticas das tabelas de base.
- As tabelas de base de cada visão vêm da descrição da visão no contrato.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| telas com login avaliadas | 107 | 107 |
| papéis | 7 | 7 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| A01 | alta | 23 | Papel admitido na tela não pode ler o dado principal dela: a tela abre vazia | /: assistente não lê pagamento_exterior (G19) via vw_pagamento_agenda | Papéis das telas e grupos de permissão alinhados; dado restrito marcado na tela. | corrigido |
| A03 | alta | 1 | Visão lê tabela de infraestrutura, que ninguém pode ler: o trecho volta sempre vazio | vw_fonte_saude lê fonte_item_bruto (G13) | tirar a tabela da visão e trazer o número por função, ou declarar a visão como exceção com dono definido | corrigido |
| A05 | alta | 8 | O contrato diz que leitor e assistente não recebem preço nem custo, mas não diz como o banco esconde as colunas | leitor lê processo_importacao inteira pela política do grupo G14; visão `security_invoker` não esconde coluna | Regra escrita: o banco não esconde coluna; quem não pode ver preço não recebe acesso (decisão D-13 do dono). | corrigido |
| A07 | alta | 1 | A agenda de pagamentos mostra a trava 'conta não verificada', mas quem a consulta não pode ler a tabela de contas | vw_pagamento_agenda precisa de fornecedor_dado_bancario (G08), fechada para comprador e coordenador | coluna espelho em fornecedor_exterior, mantida por gatilho, dizendo só se há conta verificada e ativa | corrigido |
| A04 | média | 18 | Tela esconde de um papel o que a regra do banco deixa esse papel ler | /processos/:id/financeiro: comprador ficam fora da tela, mas leem pagamento_exterior (G19) | decidir quem está certo e igualar os dois lados | corrigido |
| A02 | baixa | 28 | Papel admitido na tela não lê uma parte opcional do que a visão junta | /: assistente não lê pagamento_exterior (G19) via vw_painel_contadores | aceitável se a tela disser o que cada papel deixa de ver | aceito: Por desenho: a visão junta trechos de grupos mais restritos por junção opcional; quem não pode ler recebe o trecho vazio (pagamentos e numerários somem do painel, do calendário e das pendências de leitor e assistente). Está na regra geral de dados_11. |

### S02 — Cobertura: riscos, alertas e ações de tela

Premissas:
- Riscos: os 77 do catálogo da pesquisa 06.
- Controle esperado por risco: definido na tabela CONTROLES deste arquivo, a partir da coluna 'dado ou controle no sistema' da pesquisa.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| riscos avaliados | 77 | 77 |
| regras de alerta avaliadas | 34 | 49 |
| ações de tela avaliadas | 14 | 14 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| C01 | alta | 3 | Risco do catálogo sem nenhum controle no sistema | Falta origem ou importador (Embalagem e rotulagem): falta item:Arte do rótulo | Itens novos no manual: arte do rótulo, marca IPPC, rascunho da declaração conferido. | corrigido |
| C03 | alta | 3 | Regra de alerta sem o dado de que precisa para disparar | DATA_LIMITE_PEDIDO: falta coluna:processo_importacao.data_limite_pedido | Colunas `data_limite_pedido`, `eta_avisada` e triagem de sanções. | corrigido |
| C04 | alta | 1 | Etapa com prazo 'conforme o pedido' ou 'conforme a rota' não tem como virar prazo do cartão | etapas producao, transito: `kanban_etapa.sla_dias` é fixo; produção e trânsito variam por processo | prazo da etapa vindo da data prevista do marco de saída | corrigido |
| C05 | alta | 14 | Ação de tela que mexe em mais de uma tabela não tem função no contrato | pausar o processo: esperava `pausar_processo` (muda status, congela prazos e alertas, grava motivo) | criar a função e dizer a etapa que a implementa | corrigido |
| C02 | média | 18 | Risco coberto em parte: falta um controle que a pesquisa pede | Capacidade ou escopo incompatível: falta coluna:fornecedor_exterior.capacidade_mensal | Quinze regras de alerta novas, colunas e visão de crédito com fornecedor. | corrigido |
| C06 | média | 3 | O mesmo item tem nomes diferentes no contrato e no manual | regra de alerta: `RISCO_PERDIMENTO` no contrato e `RISCO_ABANDONO` no manual | usar um nome só | corrigido |

### S03 — Motor de custo

Premissas:
- Cálculo escrito a partir de plano/contrato/motor_de_custo.md, com decimal e arredondamento por adição.
- 20000 entradas sorteadas: 1 a 12 itens, 1 a 8 NCM, preço de US$ 0,30 a US$ 60, câmbio de 4,80 a 6,60, quatro modais, três regimes da empresa.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| virada do regime em 01/03/2027: variação mediana do desembolso | -5.9% | -6.0% |
| virada do regime: faixa de 90% dos casos | -12.7% a -3.6% | -12.7% a -3.6% |
| casos em que CBS e IBS dentro da base do ICMS mudam o desembolso em mais de 1% | 100% | 100% |
| entradas recusadas na validação, com mensagem (quantidade zero ou falta de peso líquido) | 0 | 1774 |
| simulações que o cálculo recusa por falta de peso | 3421 | 0 |
| simulações com quantidade zero | 201 | 0 |
| simulações com antidumping por quilo sem peso líquido | 741 | 0 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| M03 | alta | 6.325 | O rateio de um tributo pelos itens sobra ou falta centavo: a soma dos itens não fecha com o total da adição | 6325 de 15637 simulações (40%) | regra de resíduo: o centavo que sobra vai para o item de maior valor aduaneiro; mesma regra no motor e no banco | corrigido |
| M04 | alta | 3.421 | Rateio do frete por peso quebra quando nenhum item tem peso informado | 11 item(ns), modal maritimo_lcl, pesos em branco | ordem de reserva da base de rateio: a indicada, depois valor, depois quantidade | corrigido |
| M06 | alta | 741 | Antidumping por quilo sem peso líquido do item: o cálculo não tem como seguir | item de NCM com direito específico por quilo e peso líquido em branco | peso líquido obrigatório quando o NCM tem direito por quilo; aviso na tela antes de calcular | corrigido |
| M07 | alta | 1.831 | Preço CIF: o contrato manda informar frete zero, e o AFRMM (8% do frete) some da conta | 1831 simulações marítimas com preço CIF; custo subestimado em R$ 1876.87 por simulação, em média | entrada `preco_inclui_frete`: o frete real é sempre informado; só não soma de novo no valor aduaneiro | corrigido |
| M08 | alta | 1.268 | Uma taxa de câmbio só para tudo: mercadoria em yuan ou euro com frete em dólar sai errada | 1268 simulações com duas moedas; erro médio de 7.0% na soma de mercadoria e frete | entrada `taxas_cambio` por moeda; cada valor com a sua moeda | corrigido |
| M05 | média | 201 | Item com quantidade ou valor zero (amostra sem valor comercial) quebra a divisão do custo | 11 item(ns), um com quantidade zero | recusar na entrada com mensagem clara, ou tratar amostra como caso próprio | corrigido |

### S04 — Pagamento ao exterior e troca de conta bancária

Premissas:
- Seis composições de equipe, com e sem valor acima da alçada.
- Leituras percorridas quando o contrato não fecha a regra: alteração de conta cria linha nova ou altera a existente; a trava de pagamentos pendentes alcança ou não o pagamento já liberado.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| estados percorridos | 2682 | 656 |
| leituras do contrato percorridas | 4 | 1 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| P01 | bloqueio | 8 | Dinheiro enviado para conta não verificada: a conta mudou depois da liberação e o envio seguiu | equipe 'dono (administrador e diretor), comprador, financeiro': dono cadastra a conta → fin verifica a conta → condição cumprida e pedido de liberação → dono libera → dono altera a conta → dono fecha o câmbio → dono envia | Conta alterada devolve para "a liberar" todo pagamento não enviado, e o envio confere a conta de novo (`registrar_envio_pagamento`). | corrigido |
| P02 | bloqueio | 8 | A mesma pessoa altera a conta e verifica a própria alteração | equipe 'dono (administrador e diretor), comprador, financeiro': dono cadastra a conta → fin altera a conta → fin verifica a conta → condição cumprida e pedido de liberação → dono libera → dono fecha o câmbio → dono envia | Quem verifica tem de ser diferente de quem incluiu e de quem alterou (`verificar_dado_bancario`). | corrigido |
| P03 | alta | 8 | Pagamento acima da alçada sai com uma aprovação só: não há onde guardar o segundo aprovador | equipe 'dono (administrador e diretor), comprador, financeiro': dono cadastra a conta → fin verifica a conta → condição cumprida e pedido de liberação → dono libera → dono fecha o câmbio → dono envia | Situação `aguardando_segunda_aprovacao` e colunas do segundo aprovador. | corrigido |
| P04 | alta | 40 | Equipe que não consegue pagar: nenhuma sequência permitida chega ao envio com as travas atendidas | equipe 'dono (administrador e diretor), comprador, financeiro', valor acima da alçada | Comprador propõe a conta sem lê-la; financeiro ou administrador verifica. Mínimo de duas pessoas. | aceito: Empresa de uma pessoa só não paga ao exterior pelo sistema: a regra de duas pessoas (uma inclui a conta, outra verifica) é a defesa contra o golpe da troca de conta e não tem exceção. Fica escrito na decisão D-14 e no manual, seção 7. |

### S05 — Ciclo de vida do processo no Kanban

Premissas:
- 10000 importações sorteadas. Modalidade: 60% direta, 20% conta e ordem, 20% encomenda. Modal: 55% contêiner cheio, 22% carga fracionada, 18% aéreo, 5% courier.
- Sinal de 0%, 30%, 50% ou 100%; 85% com inspeção; 15% com licença; 45% recompra de fornecedor já homologado.
- Linha do tempo: 30% com atraso de produção (40% deles sem aviso do fornecedor), 12% com rolagem, canal verde em 85%; original do conhecimento atrasado em 12%, numerário em 15% e saldo em 10% dos processos.
- As frequências são premissas do gerador, não estatística do setor; servem para achar as situações, não para medir o mercado.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| processos que precisam de dispensa manual | 100% | 0% |
| dispensas manuais por processo (média) | 7.54 | 0 |
| itens do manual com condição marcada | 0 | 41 |
| processos com a carga à frente do cartão | 25% | 0% |
| problemas reais ocorridos | 28441 | 28441 |
| problemas reais avisados por alguma regra | 60% | 100% |
| alertas por processo (média e máximo) | 8.5 e 100 | 8.5 e 100 |
| pausas, cancelamentos, embarques parciais, voltas de etapa | 414, 280, 1027, 612 | 414, 280, 1027, 612 |
| processos com pagamento a parceiro | 5339 | 5339 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| K01 | alta | 9.985 | Itens obrigatórios que não se aplicam ao processo travam a etapa e precisam ser dispensados à mão, um por um | 100% dos processos; média de 7.5 dispensas por processo; máximo 33 | condição por item (tem sinal, exige inspeção, modal, primeira compra...) avaliada ao copiar a lista para o processo | corrigido |
| K02 | alta | 2.535 | A carga chega e o cartão fica preso em 'em trânsito', porque um item obrigatório ainda está pendente | 25% dos processos; cartão atrasado em média 3.0 dias em relação à carga | evento físico move o cartão e leva a pendência junto: ela continua visível e trava a saída seguinte | corrigido |
| K03 | alta | 11.468 | Problema real que nenhuma regra de alerta avisa | armazenagem virou de período no terminal: 3497 casos | criar a regra de alerta | corrigido |
| K05 | alta | 414 | Pausar e retomar um processo não têm regra: prazos, alertas e semáforo continuam correndo | processo pausado à espera de decisão do cliente | funções pausar_processo e retomar_processo | corrigido |
| K06 | alta | 280 | Cancelar um processo não tem regra: a quantidade continua alocada no pedido, o valor continua previsto no Radar e os pagamentos previstos ficam na agenda | cancelamento com sinal de 100% e valor de US$ 9000 | função cancelar_processo | corrigido |
| K07 | alta | 1.027 | Segundo embarque de um pedido já em produção nasce na etapa de planejamento, com os itens de cotação e sinal de novo | embarque parcial 2 de um pedido com sinal já pago | criar_processo aceita etapa inicial e herda do pedido o que já foi feito | corrigido |
| K08 | alta | 1.027 | Embarque parcial: não há regra para dividir o sinal pago e calcular o saldo de cada embarque | pedido com sinal de 30% saindo em dois embarques | saldo do embarque = valor da invoice do embarque menos a parte do sinal proporcional ao valor embarcado | corrigido |
| K10 | alta | 5.339 | Pagamento a parceiro (trading na encomenda, inspetora no exterior) esbarra na trava de conta verificada: só fornecedor tem cadastro de conta | modalidade direta, inspeção paga por remessa | conta bancária também para parceiro; pagamento em reais a parceiro nacional segue pelo Finance, sem a trava | corrigido |
| K09 | média | 612 | Voltar uma etapa e avançar de novo: o contrato não diz se a lista de verificação é copiada outra vez nem o que acontece com o marco já gravado | reinspeção: o cartão volta de 'embarque' para 'inspeção' e avança de novo | ao reentrar, reabrir só os itens marcados e nunca duplicar; o marco de saída guarda a última data | corrigido |

### S06 — Rastreio, datas e free time

Premissas:
- 6000 embarques marítimos. 35% rastreados por duas fontes. Em 25% a fonte corrige o horário de um evento já enviado; em 30% reenvia o mesmo evento.
- Previsão de chegada: de 0 a 8 mudanças por embarque, de 1 ou 2 dias cada.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| embarques com o mesmo marco gravado em mais de um horário | 62% | 62% |
| embarques em que o dia do marco muda conforme a leitura da regra | 20% | 20% |
| descargas em que a data em UTC difere da data no porto | 12.2% | 12.2% |
| embarques com mudança de previsão | 4010 | 4010 |
| contêineres com um dia de diferença no free time conforme a leitura | 3445 | 3445 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | alta | 1.224 | Quando o mesmo marco chega com horários diferentes (correção da fonte ou segunda fonte), o contrato não diz qual vale | 1224 de 6000 embarques: o dia de atracação ou de descarga muda conforme se use o último recebido, o mais tarde ou o primeiro | vale o evento real mais recente recebido da fonte de maior prioridade; os demais ficam na linha do tempo | corrigido |
| R02 | alta | 727 | Alerta de mudança de previsão de chegada: o contrato não diz contra o que comparar | em 4010 embarques com mudança: comparando com a previsão anterior, 87 embarques escorregaram 5 dias ou mais sem nenhum aviso; comparando com a primeira previsão, 640 avisaram uma vez e ficaram calados enquanto o atraso crescia; comparando com a última previsão avisada, 6505 avisos no total, sem silêncio | comparar com a última previsão avisada, guardada em coluna própria | corrigido |
| R03 | alta | 3.445 | Free time: o contrato não diz se o dia da descarga conta como primeiro dia | 3445 de 6000 contêineres devolvidos depois do prazo têm um dia de diferença na cobrança; em média US$ 130 por contêiner | campo dizendo se o dia base conta; padrão: conta, que é a leitura mais cara, e o usuário ajusta pelo contrato do armador | corrigido |
| R04 | alta | 735 | O contrato não diz em que fuso se tira a data de um evento: tirando do instante em UTC, a descarga cai no dia seguinte e o free time conta errado | 735 de 6000 descargas (12.2%) acontecem entre 21h e meia-noite no porto, quando em UTC já é o dia seguinte | regra única: campo `date` guarda a data local do lugar do fato; hora fica em `timestamptz`; tela em horário de Brasília | corrigido |

### S07 — Limite do Radar

Premissas:
- 4000 empresas simuladas, 24 meses, de 6 a 22 compras cada. 70% das compras diretas, 15% conta e ordem, 15% encomenda; 5% são amostras sem cobertura cambial.
- Valor aduaneiro de 12% a 30% acima do valor da mercadoria na origem.
- Regra da norma: conta o valor aduaneiro das declarações registradas em seis meses consecutivos; vale para o adquirente na conta e ordem e para o encomendante na encomenda; importação sem cobertura cambial não conta.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| compras avaliadas | 56273 | 56273 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| D02 | bloqueio | 3.843 | Radar: o manual diz que na encomenda só é preciso estar habilitado; a norma diz que o limite também vale para o encomendante | 3843 de 56273 compras (6.8%) mudam de resposta se a encomenda não for contada | Manual e função corrigidos: a encomenda consome o limite do encomendante (IN RFB 1.984/2020, art. 17, § 3º). | corrigido |
| D01 | alta | 4.488 | Radar: o contrato não diz que o limite conta pelo valor aduaneiro; contando pelo valor da mercadoria, a resposta 'cabe' sai errada | 4488 de 56273 compras (8.0%) | valor aduaneiro em dólar, como manda o art. 17, §1º | corrigido |
| D05 | alta | 1.567 | Radar: a habilitação é da empresa inteira; com filial cadastrada como outra linha, cada uma mostra um saldo próprio e a soma estoura | 1567 de 56273 compras (2.8%) | radar_saldo soma matriz e filiais | corrigido |
| D03 | média | 247 | Radar: 'seis meses' pode ser lido como seis meses de calendário ou 180 dias; a resposta muda na borda da janela | 247 de 56273 compras (0.4%) | seis meses de calendário contados para trás da data, e margem de segurança configurável | corrigido |
| D04 | média | 925 | Radar: amostra sem cobertura cambial não conta no limite, mas nada no contrato desmarca `consome_radar` nesse caso | 925 de 56273 compras (1.6%) | campo de cobertura cambial no processo; sem cobertura, não consome | corrigido |
| D06 | média | 2.105 | Radar: a compra entra na janela pela data do registro da declaração; a data prevista escorrega e o valor muda de janela | 2105 de 56273 compras (3.7%) mudam de resposta entre a data prevista e a data real do registro | ao mudar a previsão de chegada, mover a data prevista do movimento; ao registrar, trocar pelo valor e pela data reais | corrigido |

### S08 — Inteligência: nomes de fornecedor e registros de embarque

Premissas:
- Nomes reais: os fornecedores apurados no estudo (HISTORICO.md) e as fábricas de dados/fabricas_mochila_made_in_china.csv.
- 8000 embarques sorteados; 40% chegam por duas fontes. Entre fontes: peso arredondado em 50%, data diferente em 30%, NCM de 6 dígitos em 35%, BL ausente em 45%.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| nomes reais usados | 106 | 106 |
| grafias geradas | 843 | 843 |
| nomes distintos depois da normalização do contrato | 550 | 550 |
| nomes distintos com a normalização ampliada | 252 | 252 |
| embarques reais | 8000 | 8000 |
| linhas gravadas | 11639 | 12027 |
| embarques contados duas vezes por virem de duas fontes | 2806 | 3194 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| I01 | alta | 298 | A lista de sufixos do contrato deixa a mesma empresa com vários nomes: cada grafia vira um item na fila de conferência manual | 106 empresas viram 550 nomes; com a lista ampliada (Import and Export, Company, Limited, cidade entre parênteses) viram 252 | ampliar a lista de equivalências e sugerir a junção por semelhança, com confirmação em lote | corrigido |
| I03 | alta | 2.806 | O mesmo embarque visto por duas fontes vira duas linhas, e `relacao_comercial.qtd_embarques` não diz como contar | 2806 de 8000 embarques ficam em dobro (35%); somar as fontes incha o número de embarques de cada fornecedor | chave com a fonte; contagem por fonte lado a lado; número principal = o da fonte com mais registros no período | corrigido |
| I04 | média | 388 | Chave de deduplicação sem a fonte: quando duas fontes trazem o registro idêntico, a segunda é recusada e o sistema deixa de saber que ela também viu | 388 registros recusados | incluir a fonte na chave | corrigido |
| I05 | média | 833 | Quando a fonte reenvia o mesmo registro com o peso corrigido, a chave muda e o embarque duplica dentro da mesma fonte | 833 duplicatas | quando a fonte dá identificador próprio, ele é a chave; a chave calculada fica para fonte sem identificador | corrigido |

### S09 — Pedido, alocação, embarque parcial e uso simultâneo

Premissas:
- 8000 pedidos: tolerância de quantidade de 0%, 3%, 5% ou 10%; 25% saem em dois ou três embarques; quantidade embarcada varia dentro da tolerância.
- Uso simultâneo: todas as ordens possíveis de 'ler saldo' e 'gravar' entre duas sessões; e dois usuários movendo o mesmo cartão.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| pedidos com embarque parcial | 1976 | 1976 |
| ordens de leitura e gravação percorridas | 54 | 54 |
| combinações de dois usuários no mesmo cartão | 44 | 44 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| E01 | alta | 5.962 | As parcelas nascem do valor do pedido; a quantidade embarcada varia dentro da tolerância e o saldo a pagar é o da invoice | 5962 de 8000 pedidos (75%); diferença média de US$ 808.73 entre o saldo gerado e o devido | ao aprovar a invoice, recalcular o saldo: invoice menos sinal já pago; diferença acima da tolerância abre divergência | corrigido |
| E02 | alta | 32 | Duas pessoas alocando o mesmo item do pedido ao mesmo tempo passam do saldo: a função lê o saldo e grava sem travar a linha | 32 de 54 ordens possíveis terminam com mais quantidade alocada do que pedida | travar a linha do item do pedido antes de conferir o saldo | corrigido |
| E03 | alta | 44 | Dois usuários movem o mesmo cartão: o pedido do segundo, feito com o quadro desatualizado, é executado a partir de outra etapa | 44 de 44 combinações têm efeito diferente do pretendido; em 22 o cartão anda duas etapas de uma vez (A volta de 'sinal' para 'pedido', B, que ainda via 'sinal', avança para 'produção': o cartão sai de 'pedido' direto para 'produção') | a função recebe a etapa de onde o usuário viu o cartão e recusa se já mudou | corrigido |
| E04 | média | 1 | Mover o cartão mais de uma etapa de uma vez: o contrato não diz se pode, nem o que acontece com os itens obrigatórios das etapas puladas | arrastar de 'pedido' direto para 'produção', sem passar por 'sinal' | avanço normal só para a próxima etapa que se aplica; pular exige forçar, e os itens das etapas puladas entram como pendência | corrigido |

### S10 — Prazos: da necessidade no estoque à data limite do pedido

Premissas:
- 5000 datas de necessidade entre março de 2027 e fevereiro de 2028; produção de 25 a 60 dias; trânsito de 35 a 55 dias (marítimo) ou 5 a 9 (aéreo).
- Parada de fábrica considerada: de 25/01 a 21/02/2027 (Ano Novo Chinês em 06/02/2027) e de 01 a 07/10/2027.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| cenários em que a parada de fábrica muda a data limite do pedido | 31% | 31% |
| dias de erro de quem planeja sem a parada (média e máximo) | 16 e 28 | 16 e 28 |
| necessidades de 2027 cuja data limite do pedido já passou em 27/12/2026 | 21% | 21% |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| Z01 | alta | 1 | O processo não tem onde guardar a data de necessidade nem a data limite do pedido: o item da etapa de planejamento e o alerta DATA_LIMITE_PEDIDO ficam sem dado | as duas datas só existem em `plano_importacao`, que é o plano de compras do mês | duas colunas no processo, preenchidas pelo planejador de prazos | corrigido |
| Z02 | alta | 1.547 | O contrato não diz que os dias de fábrica parada não contam como dias de produção: a data limite do pedido sai tarde demais | 1547 de 5000 cenários; erro médio de 16 dias | o planejador pula os períodos de `feriado` com tipo parada de fábrica ao contar a produção | corrigido |

### S11 — Eventos entre sistemas

Premissas:
- 6000 processos. Cada um: de 3 a 14 mudanças de etapa (8% voltam etapa), de 0 a 6 mudanças de previsão de chegada (25% voltam para uma data já avisada), um pagamento liberado (5% travados por troca de conta e liberados de novo), 3% cancelados.
- Entrega: cada evento chega de uma a três vezes e 20% fora de ordem; o destino descarta chave de negócio repetida.

| Medida | Rodada 1 | Rodada final |
| --- | --- | --- |
| tipos de evento com chave lidos do contrato | 9 | 11 |

| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| V03 | bloqueio | 294 | Pagamento liberado, travado por troca de conta e liberado de novo: o Finance não fica sabendo da trava nem da segunda liberação e paga pela primeira | 294 de 6000 processos (todos os que tiveram a conta trocada depois da liberação) | evento novo `pagamento_exterior.suspenso` e chave do pedido de pagamento com o número da liberação | corrigido |
| V01 | alta | 688 | A previsão de chegada volta para uma data já avisada e o evento é descartado como repetido: o destino fica com a data errada | 688 de 6000 processos terminam com o Estoki esperando a carga em outra data | chave de negócio com a sequência do aviso, não só com a data | corrigido |
| V04 | alta | 152 | Processo cancelado sem evento: o Estoki continua com a previsão de recebimento e as tarefas continuam abertas | 152 de 6000 processos cancelados | evento novo `importacao.cancelada` | corrigido |

## O que a simulação não cobre

- O código, que ainda não foi escrito. Os testes de cada etapa cobrem o código; os cenários deste relatório viram casos de teste nas etapas E457 a E470.
- A resposta real das fontes externas (Logcomex, 52wmb, Portal Único, agregador de rastreio). Cada conector tem a sua chamada de conferência na própria etapa.
- A regra fiscal em si. O motor confere a conta contra os casos de referência; a alíquota e a base legal vêm da pesquisa e são conferidas pelo contador antes do primeiro uso.
- Desempenho com muito dado e comportamento de tela (toque, leitor de tela, tela estreita). São cobertos pelas etapas de teste e de acessibilidade.
