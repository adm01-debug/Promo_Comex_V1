# Revisão independente do plano

Feita em 27/12/2026 por cinco leitores que não escreveram as etapas. Revisão de texto contra o contrato; nada foi executado em banco. As 190 correções das simulações foram embutidas no texto das etapas.

## Em aberto

- `processo_item.economia_pct` usa o custo com todos os tributos; o fechamento e o motor usam o custo líquido. Vale o líquido como número oficial até a coluna ser ajustada na E112.
- `tipo_beneficio_fiscal` e `publico_beneficio` não têm valor para financiamento (FUNDAP), precatório (Alagoas) nem "filial ou trading"; a E212 explica como carregar.
- A conferir com o contador: benefício estadual (motor, 3.4, 3.5 e caso H), ICMS e fundo por estado, despesas na base do ICMS.
- A conferir na construção: feriados da Índia, tabela de amostragem AQL, tabelas do molde e do kit.

## O que foi corrigido nas etapas

### F00 a F06: achados de bloqueio e gravidade alta

- Bloqueio — F10 (regra comum 12) e F11 (regra comum 11) — "A PR fica aberta para o dono, sem mesclar". Pela E014, dependência "aguardando dono" trava a seguinte: o banco pararia na primeira etapa dessas fases. Contraria a E017 — Usar o texto da F05 e da F06: até a E484, a PR de migração segue o caminho normal; depois, fica para o dono
- Alta — F08 E129, `rastreio_evento.item_bruto_id` — `rotina_limpar_infra` apaga `fonte_item_bruto` com mais de 180 dias, mas a chave estrangeira é `RESTRICT`: a limpeza falha assim que houver evento ligado — `ON DELETE SET NULL`, como fiz na E099. Escrever a exceção na seção 7 de `dados_00_convencoes.md`
- Alta — `dados_11` (`rotina_limpar_infra`) e F12 E191 — A limpeza apaga também dado que ainda é a cópia vigente: atributos por NCM (lidos por `vw_ncm_atributos`), listas de sanções e medidas de defesa, gravados já com `processado_em`. Conteúdo que não muda não é regravado (o hash é único), então some e só volta na rodada seguinte; até lá a triagem de sanções daria "limpo" — Limpar só `tipo_item` ligado a embarque e rastreio, ou manter sempre o item mais novo de cada `(fonte_id, tipo_item, id_externo)`
- Alta — F13 E199 — Passos 5 e 6 esperam que financeiro e administrador gravem direto em `fornecedor_dado_bancario`. O contrato diz que só as funções gravam — Testar a recusa direta dos sete papéis e a gravação por `propor_dado_bancario` e `verificar_dado_bancario`
- Alta — F29 E481 — Linha 31 diz que `DADOS_BANCARIOS_CHAVE` "nunca vai para o cofre" e a linha 28 a lista como segredo de função; linhas 22, 37 e 40 falam em 50 nomes no `.env.example` — As duas chaves são só do cofre; `.env.example` tem 48 nomes
- Bloqueio — E029 — Mandava cifrar em função de borda e proibia `pgcrypto`, contra o contrato — Reescrita: `cifrar_conta` e `decifrar_conta` no banco, chave no Vault, sem acesso nem para `service_role`; segredos locais gerados na hora por semente
- Bloqueio — E075 — Dava `INSERT` e `UPDATE` direto e leitura a comprador; faltavam conta de parceiro, exceção de titular e `alterado_por` — Reescrita: só as funções da E182 gravam; exatamente um favorecido; quem inclui ou altera não verifica
- Bloqueio — F05 e F06 — PR de toda migração ficava aberta sem mesclar, travando as dependentes — Alinhado à E017
- Bloqueio — E099 — A chave para o item bruto impediria a limpeza de 180 dias — `ON DELETE SET NULL`
- Alta — E033 — Nove parâmetros em vez de 14; alçada — `alcada_pagamento_usd` nasce 0 (D-14): segunda aprovação em todo pagamento; `null` a desligaria. `empresa_padrao_rotinas` igual em todo o grupo
- Alta — E099 — Hash sem a fonte; faltava a unicidade por identificador da fonte — Fórmula nova, índice parcial e exemplo recalculado
- Alta — E088 — Comprador liberaria inspeção reprovada alterando a tabela — Gatilho recusa gravação direta da decisão; só `decidir_inspecao`
- Alta — E071 — `tem_conta_verificada` podia ser alterada à mão — Gatilho de trava, sem `SECURITY DEFINER`, para enxergar quem chama
- Alta — E061 — Cadastrar a segunda empresa gravaria `tenant_id` da empresa de quem cadastra — Gatilho e restrição que igualam as duas colunas
- Alta — E093, E107 — Proibiam apagar e reenviar, contra a regra de desfazer importação — `DELETE` só para a chave de serviço; índice único parcial
- Alta — E097 — Só tirava sufixo do fim do nome — Lista do contrato em qualquer posição, texto entre parênteses e 5 nomes reais a mais no teste

### F07 a F13: achados de bloqueio e gravidade alta

- Bloqueio — F10 e F11 (regra "Fecho") — PR de migração aberta sem mesclar travava as dependentes — Texto da F05/F06 (até a E484, caminho normal)
- Bloqueio — E172, E184, E216 — O processo nunca fecharia: `encerramento` só era alcançado pelo fechamento, e o item "Processo fechado" exigia o próprio fechamento — Entrada normal vinda da etapa anterior; item `automatico` marcado por `fechar_processo`
- Bloqueio — E216 e E219 — A E110 recusa item `verificacao` sem modelo, e os modelos só chegam na E219: a carga falharia — Entram como `manual`; a E219 troca tipo e modelo juntos
- Bloqueio — E207 — Mandava desativar as etapas do manual, o que a E109 recusa (`CX134`), e usava códigos que as funções não procuram — Empresa própria do teste, com os códigos do manual
- Bloqueio — E129, E191 — Chave para o item bruto impediria a limpeza; a limpeza apagaria a cópia vigente de sanções e atributos — `ON DELETE SET NULL`; nunca apaga o item mais novo de cada identificador
- Bloqueio — F12 (E167 a E196) — Funções que chamam outra criada depois; assinaturas, retornos, papéis e chaves em aberto — Regras comuns 1 a 11, tabela de funções provisórias, tabela função → papéis, dependências, formatos e colunas de todas as visões
- Alta — E214 — `LAUDO`, `HBL`, `CO` e `CTE` com etapa exigida travariam toda carga que não os tem; courier seria cobrado de numerário, DUIMP e prestação de contas — Sem etapa exigida; `aplica_modais` sem courier
- Alta — E216 — 71 itens e 53 obrigatórios; o manual tem 80 e 62 — Tabela completa dos 80 itens, com código, tipo, condição e papel
- Alta — E217 — 34 regras; o manual tem 49. Chaves de parâmetro que a E191 não lê — 49 regras (34 agendadas, 15 de evento), chaves da E163, origem e destinatários
- Alta — E147, E182, E183, E195, E202, E208 — Alçada tratada como teto — D-14: 0 = todo pagamento; positivo = acima; `null` = nunca; numerário, uma pessoa
- Alta — E182 — Condição, confirmação, cancelamento, exceção de titular e desativação de conta sem função — As cinco funções, a guarda da tabela e os testes
- Alta — E142 a E144, E147 — Situação financeira mudava por gravação direta — Gatilho de guarda; só as funções trocam
- Alta — E199 — Esperava gravação direta de conta bancária — Recusa direta aos sete papéis; gravação só por função
- Alta — E198 a E203 — `DELETE` como "zero linhas", máscara de coluna, papéis antigos — `42501`; sem máscara (D-13); grupos atuais (`custo_categoria` no G02)
- Alta — E208, E209 — Faltavam segunda aprovação, conta trocada, invoice, resíduo, filial, encomenda, amostra; ações antigas da fila — Casos escritos com números; ações do contrato

### F14 a F18: achados de bloqueio e gravidade alta

- Bloqueio — E228, E250, E264, E266, E267, E268, E270 — A E228 criava os jobs com prefixo `comex-` e as outras criavam de novo sem prefixo: toda rotina rodaria em dobro — A E228 cria todos; as outras só ligam o job. E250 cria apenas `comex-fonte-comtrade`
- Bloqueio — E274, E281 — Mandavam trocar `entidade_tipo` e `entidade_id` de `anexo`, o que o gatilho da E035 recusa — E274 liga por `processo_documento.anexo_id`; E281 gera o id da despesa antes do envio
- Bloqueio — E227 — `saude` exigia `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`, que estão no cofre: `ok` seria sempre falso — Fora da lista de `ambiente.ts`
- Bloqueio — E286 — Gatilhos repetiam eventos que as funções da F12 já publicam — Sete tipos por função, quatro por gatilho; tabelas separadas
- Alta — E290, E287 — Ligar o destino do Finance e republicar em bloco criaria segunda conta a pagar de pagamento já lançado à mão — Só republica pagamento `liberado`, sem conta e sem `pago_em`
- Alta — E285, E286, E287 — Dois tipos faltavam em esquema, destinos e testes; chaves sem `{sequencia}` — 11 tipos completos; regra de cálculo e de ordem da sequência
- Alta — E225 — Trabalho que falha ou função que cai no meio travava a chave de idempotência; código `CX` era procurado no lugar errado; falta de papel virava 422 — Nova tentativa e retomada; leitura em `details`; 403 e 409 nos códigos certos
- Alta — E222, E249, E253, E264 — Variável de segredo vazia podia aceitar aviso com cabeçalho vazio; segredo no caminho fica no registro da plataforma — Recusa explícita e teste; cabeçalho é a forma preferida
- Alta — E246 — Nada disparava a triagem na hora; usuário podia pedir triagem de fornecedor de outra empresa pela conexão de serviço — Dois gatilhos e leitura prévia com o cliente do usuário (regra comum 10 da F15)
- Alta — E228 — NCM e atributos rodariam às 2h de Brasília, na parada diária do Portal Único — Horários da E250
- Alta — E234 — A tela espera `simulacao_id`, mas o modo de corpo não gravava; margem de empate de 1% em vez de 3% — `salvar: { nome }`; `margem_erro_cenarios_pct`; comparação de simulações existentes
- Alta — E229 a E233 — Uma só taxa de câmbio, resíduo pelo maior resto, preço CIF somado duas vezes no calendário, faltavam os casos E, F e G — Reescrito pelo contrato; 15 variantes
- Alta — E232 — Benefício de trading aceito na conta e ordem, contra a pesquisa 05 (Tema 520) — Recusado com erro próprio
- Alta — E288, E292 — O tratador gravava o marco por conta própria; o Estoki manda só o total, sem itens — Fecha por `confirmar_recebimento`; com mais de um item, conferência no Comex
- Alta — E279 a E281 — Limite de 6 gravações por minuto barrava envio de 10 fotos; tipos, tamanho e gravação fora do contrato; tamanho do corpo só pelo cabeçalho — Envio em lista; limites do contrato; `registrar_resposta_cotacao`
- Alta — `motor_de_custo.md`, 3.4, 3.5 e 3.7 — A carga efetiva entra como custo no cenário com benefício, mas sem benefício o ICMS é todo recuperado e o ICMS da saída não aparece em nenhum. Com o caso A, lucro real, carga de 2,6% mais 0,4%: líquido de 87.058,37 com benefício contra 84.064,23 sem. O comparador recomendaria sempre o estado sem benefício — Definir com o contador a mesma base para os dois (por exemplo, ganho = ICMS destacado na saída − carga − fundos) e criar um caso H conferido. Até lá, não decidir estado pela E497. A E232 segue o contrato, com aviso
- Alta — `regras_complementares.md`, `registrar_evento_rastreio` — Falta a chave `eta`; e, se a nova data fosse em `ocorrido_em`, a previsão que volta a uma data anterior seria descartada pelo hash — Acrescentar `eta?`, com `ocorrido_em` igual ao instante da mudança; ajustar a E178
- Alta — `motor_de_custo.md`, seção 2 — `parametros` não tem o ICMS interestadual de importado que a 3.5 usa; a E232 para sem ele — Acrescentar `icms_interestadual_importado_pct`
- Alta — E346 (F21) — Grava `anexo` com `entidade_tipo = 'rascunho_processo'`, que não é tabela — `processo_importacao` com id provisório, como na E274
- Alta — E425 (F25) — Precisa mandar `salvar: { nome }` para receber o id; incoterm CIF "zera e trava o frete" e o AFRMM sai zero — Mandar `salvar`; exigir o frete real
- Alta — E408 (F24) — "Frete: zero quando o incoterm é do vendedor": mesmo erro do AFRMM — Mandar o frete real e a marca de preço incluído

### F19 a F22: achados de bloqueio e gravidade alta

- bloqueio — `contrato/dados_11` (`mover_processo_etapa`, `fechar_processo`), `codigos_de_erro.md` CX025, F12 E172 e E184 — Trava circular: `mover_processo_etapa` recusa entrar em etapa terminal ("só é alcançada por `fechar_processo`"), e a E184 manda `fechar_processo` conferir que o processo **já está** em `encerramento`, com a lista dela completa. Nenhum processo chega ao fim. — Entrar em `encerramento` é movimento normal, por `mover_processo_etapa`; `fechar_processo` é o único que muda o status para `concluido`. Trocar "etapa terminal só é alcançada por" por "processo só é concluído por"; na E172, tirar "ou se o destino for terminal"; CX025 fica para tentativa de avançar para depois do encerramento.
- alta — `contrato/regras_complementares.md` (Telas), `dados_11` (`criar_processo`), F12 E175 — Processo novo nasce `rascunho`, e o quadro só mostra ativos e pausados: a pessoa cria e o cartão não aparece; a coluna Planejamento fica vazia. — Preferível: o quadro mostra também os rascunhos, com selo. Alternativa: `criar_processo` nasce `ativo`. Enquanto isso, a E330 mostra "N rascunhos fora do quadro".
- alta — `dados_11` (`vw_minhas_pendencias`), F12 E191 e E194 — Com D-14 em 0, todo pagamento espera um diretor, mas nada garante que ele seja avisado: a visão só diz "pagamentos a liberar" e não há regra de alerta. — Incluir na visão `aguardando_segunda_aprovacao` para diretor diferente de `liberado_por`, e criar notificação ou regra `PAGAMENTO_AGUARDA_DIRETOR`.
- alta — F02 E035 contra F17 E274 e E281 — O gatilho `trg_anexo_protecao` proíbe mudar `entidade_tipo` e `entidade_id`, mas a E274 (rascunho de processo) e a E281 (comprovante de despesa) mandam mudar os dois. A abertura por documento falha ao ligar os arquivos. Além disso, `rascunho_processo` não é nome de tabela, contra `regras_complementares.md`. — Permitir no gatilho a troca única quando a entidade de origem é provisória (`rascunho_processo`, `link_publico`) e citar essa exceção em `regras_complementares.md`.
- alta — `dados_11` e `permissoes.md` (`gerar_parcelas_pedido`, `recalcular_saldo_pedido`) — Quem confirma o pedido e aprova a invoice é o comprador, mas as funções gravam em `pagamento_exterior` (G19: só financeiro e administrador). O papel não está dito; se conferirem pelo G19, a confirmação do comprador não gera parcela. — Escrever: "Quem pode: comprador, coordenador, financeiro e administrador" nas duas.
- bloqueio — E367 — O botão só ficava ativo sem nenhuma trava; com D-14 em 0, `FALTA_SEGUNDA_APROVACAO` travaria todo pagamento para sempre. — Fluxo reescrito em duas aprovações; essa trava não bloqueia o botão; critérios de teste novos.
- alta — E367 — O diretor não tinha botão de aprovar, e a tela inseria parcelas e gravava `enviado` direto. — Papéis certos (financeiro, diretor, administrador) e gravação só pelas funções.
- alta — E301, E302, E351 — Rotas com papéis antigos. — Tabela refeita e conferida por script contra os três arquivos de telas: as 92 rotas com linha "Papéis" batem; as 23 sem linha herdam da tela-mãe ou da lista de edição (`/cotacoes/nova`).
- alta — E329 a E339 — Sem `de_etapa_id`; pular etapa só pedia confirmação; qualquer aviso do Realtime cancelava o arrasto. — `de_etapa_id` guardado no início do arrasto, `CX021` tratado, pular só com forçar, e o arrasto só é cancelado se a etapa mudou.
- alta — E333, E336, E352 — O diretor podia forçar, mas não tinha por onde abrir o diálogo. — "Decidir avanço", só com pendência.
- alta — E331, E336, E373 — Pendência herdada não aparecia. — Mostrada com a etapa de origem no cartão, na gaveta e na lista de verificação.
- alta — E352, E347, E348, E356, E357, E365, E368 a E374 — Gravação direta onde há função no contrato. — Trocadas pelas funções.
- alta — E347 — Criar o processo e depois alocar duplicaria o item. — O item vai com `pedido_item_id` em `criar_processo`; segundo embarque usa `etapa_inicial_codigo`.

### F23 a F30: achados de bloqueio e gravidade alta

- Bloqueio — E402, E415, E416, E466 — Alçada de pagamento descrita por valor; `FALTA_SEGUNDA_APROVACAO` travaria a primeira aprovação — Segunda aprovação de diretor em todo pagamento (D-14); a trava não desabilita a primeira; teste com conta trocada depois da liberação, exceção de titular e conta desativada
- Bloqueio — E481, E485 — `DADOS_BANCARIOS_CHAVE` "nunca vai para o cofre" e listada como segredo de função — As duas chaves só no Vault; `.env.example` com 48 nomes; prova de restauração pelo cofre
- Alta — E408, E425 — Frete CIF zerado: AFRMM saía zero — Frete real obrigatório, com a marca de preço incluído
- Alta — E425 — A tela gravava a simulação em chamadas soltas — `calcular-custo` com `salvar: { nome }`
- Alta — E425 a E429, E458, E497 — Regra nova do benefício estadual — Ganho fiscal diminui o custo líquido; caso H nos testes; empate pela margem de 3%
- Alta — E415, E416 — Situação do pagamento gravada por `update` — `cumprir_condicao_pagamento`, `confirmar_pagamento_fornecedor`, `cancelar_pagamento`; comprador em leitura
- Alta — E438, E441, E442, E444, E446 — Duas gravações em sequência, sem transação — `licao_virar_item`, `registrar_decisao`, `registrar_nova_vigencia`
- Alta — E450 — Reordenava e desativava etapa do manual — Só etapa da empresa; `mover_processo_etapa` com `de_etapa_id`; `CX134`
- Alta — E455, E456, E487 — Anexo por multipart, 10 MB, 403 para link desligado — Dois passos, 20 MB, 404 único, fotos em lista, 6 gravações por minuto
- Alta — E466, E470 — Conferiam cifra começada por `v1:`, que a E029 não gera — Texto cifrado com 60 caracteres ou mais
- Alta — E490 — Conferia 34 regras de alerta — 49
- Alta — E486, E490, E500 — Pediam 21 rotinas com batimento em um dia, impossível para semanal e mensal — Batimento dentro do intervalo de cada rotina (24 nomes)
- Alta — `motor_de_custo.md`, seção 2, e E234 — A entrada de `calcular-custo` não tem país nem porto de origem, preciso para achar o antidumping — Acrescentar `origem_local_id` ou `pais_origem_id`
- Alta — `dados_06`, `telas_3` (`/config/kanban`), E109, E216 — `kanban_etapa.ordem` é inteira, vai de 1 a 14 e as etapas do manual não se movem: etapa da empresa não cabe entre duas — Carregar a ordem de 10 em 10. A E450 trava a ação se não houver número livre
