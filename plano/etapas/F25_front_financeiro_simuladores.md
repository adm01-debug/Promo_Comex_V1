# F25 — Front: financeiro, simuladores e ferramentas

Objetivo da fase: entregar as telas do financeiro (pagamentos ao exterior com a liberação travada, câmbio, numerários, despesas de parceiros, custos, fluxo de caixa e limite do Radar), o simulador de custo de importação com o comparador de porto, estado e modalidade, as ferramentas (cubagem, prazos, NCM, amostragem e incoterms) e o plano de importação. Antes desta fase precisam estar prontos: o banco com as tabelas de aduana e de financeiro (F09 e F10), as funções `liberar_pagamento`, `vincular_cambio_pagamento`, `gravar_resultado_simulacao` e `radar_saldo` e as visões financeiras (F12); o motor de custo e as funções de borda `calcular-custo` e `comparar-cenarios` (F14); a fundação do front (F19); e as abas Financeiro e Custos do processo (E367 a E370). No fim da fase: o financeiro só libera pagamento quando as travas caem, e vê o motivo escrito enquanto elas existem; qualquer comprador calcula quanto custa trazer um produto, lê a memória de cálculo com a base legal e compara cenários sempre contra o cenário de referência. Como conferir a fase inteira: `supabase db reset && npm run verificar` verde; como financeiro, abrir `/financeiro/pagamentos` e tentar liberar um pagamento de fornecedor com conta não verificada (botão travado, motivo escrito); como comprador, criar uma simulação em `/simulador/nova`, abrir o resultado, gerar uma comparação de porto e estado e ver o cenário de referência na primeira coluna.

Contrato desta fase: `plano/contrato/telas_3_financeiro_simuladores_cadastros.md` (seções Financeiro e Simuladores e ferramentas), `plano/contrato/telas_1_acesso_inicio_processos.md` (regras válidas para todas as telas), `plano/contrato/motor_de_custo.md`, `plano/contrato/dados_09_financeiro_custos.md`, `plano/contrato/dados_08_aduana_fiscal.md`, `plano/contrato/dados_02_referencia.md`, `plano/contrato/dados_03_empresas_parceiros_produtos.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/integracoes.md`, `plano/contrato/permissoes.md` e `plano/05_MANUAL_DA_IMPORTACAO.md` (seções 1 e 7). Pesquisa: `pesquisa/05_portos_estados_incentivos.md` (seção 7), `pesquisa/09_tributos_reforma_e_apis_oficiais.md` (seções 5 e 11) e `pesquisa/04_plataformas_globais.md` (seção C).

## Regras comuns da fase

Valem para todas as etapas deste arquivo. Cada etapa cita esta seção na linha "Contrato".

1. **Nomes vêm dos tipos gerados.** Coluna de visão e de tabela e argumento de função são os de `src/integrations/supabase/types.ts`. Chave de JSON devolvido por função de borda é a do `schema.ts` da função. O contrato descreve as visões em texto: se faltar na visão um campo que a tela precisa, pare, registre em `PROGRESSO.md` (seção "Achados") e não crie visão, coluna nem função.
2. **A casca da página já existe.** A E301 criou uma página para cada rota do contrato. Os caminhos de página citados aqui seguem o padrão `src/pages/<rota>/<Nome>.tsx`; se a casca estiver em outro caminho, edite a que existe, mantenha a linha da rota em `src/routes/AppRoutes.tsx` e não crie arquivo duplicado.
3. **Reutilize a fundação.** Estados de carregando, vazio, erro e sem permissão (E303); `TabelaDados` (E304); formulário e campos de moeda, data, NCM, CNPJ, percentual e markdown (E305); seletores de fornecedor, produto, parceiro, NCM, local, moeda e usuário (E306); envio de arquivo e visualizadores (E307); dicas e glossário (E312); gráficos e indicadores (E314). O nome de cada peça é o que está no código da etapa citada.
4. **Componentes.** Componente com nome no contrato fica em `src/features/<domínio>/components/<Nome>.tsx`. Diálogo ou formulário que o contrato não nomeia fica dentro do arquivo do componente que o abre, com o esquema zod em `schemas/`. Não crie componente de nome novo fora disso.
5. **Papéis.** Use os valores do enum `app_role`: `admin` (administrador), `diretor`, `coordinator` (coordenador), `buyer` (comprador), `finance` (financeiro), `assistente`, `viewer` (leitor). A tela só esconde o que o papel não pode; quem decide é o banco. Erro de permissão do banco vira mensagem.
6. **Regra de negócio fica no banco e no motor.** A tela não recalcula o que a visão, a função ou o motor de custo já devolve. Conta feita na tela só para exibir é dita na etapa.
7. **Exportar.** Nenhum botão de exportar, baixar em lote ou imprimir, salvo onde a etapa disser, e sempre atrás de `usuario_pode_exportar('<rota da tela>')`.
8. **Nada é apagado.** Nenhuma tela chama `delete`. "Excluir" é cancelar com motivo.
9. **Parâmetro fiscal velho.** Alíquota, tarifa, benefício ou parâmetro com `conferido_em` vazio ou com mais de 90 dias aparece em amarelo, com a dica "sem conferência recente".
10. **Textos, domínios e testes.** Textos em `src/locales/pt/<módulo>.json`; valores de domínio de `src/dominio/valores.ts`; testes em pastas `__tests__`, com o cliente Supabase simulado; cada tela testa o fluxo principal e o estado de erro.
11. **Verificação manual.** `supabase db reset`, `npm run dev` e entrada com o usuário do papel indicado, das sementes da E031.

### E415 — Criar a agenda de pagamentos ao exterior
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E147, E182, E195, E301, E303, E304, E307
- **Contrato:** tela `/financeiro/pagamentos` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); visão `vw_pagamento_agenda` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `pagamento_exterior` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/financeiro/pagamentos/Pagamentos.tsx`, `src/features/financeiro/components/AgendaPagamentos.tsx`, `src/features/financeiro/components/TabelaPagamentos.tsx`, `src/features/financeiro/components/SeloTrava.tsx`, `src/features/financeiro/hooks/usePagamentosAgenda.ts`, `src/features/financeiro/hooks/useRegistrarEnvioPagamento.ts`, `src/features/financeiro/schemas/pagamento.ts` (criado na E367), `src/locales/pt/financeiro.json`, `src/routes/papeisPorRota.ts`, `src/features/financeiro/__tests__/AgendaPagamentos.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Fluxo novo: `gerar_parcelas_pedido`, `recalcular_saldo_pedido` pela invoice, `liberar_pagamento`, segunda aprovação em `aguardando_segunda_aprovacao` e `registrar_envio_pagamento`, que confere a conta de novo. Nada de `update` direto. Os códigos das travas estão em `plano/contrato/regras_complementares.md`.

**O que fazer**
1. Em `src/routes/papeisPorRota.ts`, confira que `/financeiro/pagamentos` aceita só `finance`, `coordinator`, `diretor` e `admin`.
2. Crie `usePagamentosAgenda(filtros)`: lê `vw_pagamento_agenda`, com paginação no servidor e filtros na URL: `de` e `ate` (vencimento), `status`, `moeda`, `fornecedor`, `processo` e `so_travados`.
3. Crie `SeloTrava`: recebe o código da trava e mostra ícone e texto. Quatro tipos: conta não verificada, condição não cumprida, inspeção reprovada e sem aprovação (falta o segundo aprovador). Os códigos são os que a visão e a função `liberar_pagamento` devolvem; confira no teste pgTAP da E182.
4. Crie `AgendaPagamentos`: agrupa os pagamentos por semana do vencimento, com os vencidos em um grupo no topo. Cada semana mostra o total por moeda e o total em reais pela taxa do dia, que a visão já traz.
5. Crie `TabelaPagamentos` sobre a `TabelaDados`: código, processo (ligação para `/processos/:id/financeiro`), favorecido, tipo, valor e moeda, valor em reais, vencimento, status e os selos de trava.
6. Ações por linha: "Liberar" (nesta etapa o botão só existe, desabilitado quando há trava, com o motivo escrito ao lado; o diálogo é da E416); "Pedir cotação de câmbio" (navega para `/financeiro/cambio?pagamento=<id>&acao=cotar`) e "Vincular contrato" (navega para `/financeiro/cambio?pagamento=<id>&acao=vincular`); "Anexar comprovante"; "Registrar confirmação do fornecedor".
7. "Anexar comprovante" (`useRegistrarEnvioPagamento`): envia o arquivo pelo componente da E307 (bucket `documentos`, `entidade_tipo = 'pagamento_exterior'`) e grava em `pagamento_exterior` `swift_anexo_id`, `pago_em` e `status = 'enviado'`. "Registrar confirmação" grava `confirmado_em` e `status = 'confirmado_pelo_fornecedor'`.
8. Monte a página com alternância entre agenda e tabela (`?visao=agenda|tabela`) e os estados da E303.
9. Escreva o teste de componente.

**Detalhes que não podem faltar**
- Vazio: "Nenhum pagamento em aberto. Os pagamentos nascem das parcelas do pedido, na aba Financeiro do processo.", com o botão "Ir para processos".
- Só `finance` e `admin` veem "Anexar comprovante" e "Registrar confirmação" (G19). `coordinator` e `diretor` leem.
- "Anexar comprovante" só aparece com status `liberado` ou `cambio_fechado`; "Registrar confirmação", com status `enviado`. Pagamento `cancelado` não tem ação.
- O motivo da trava fica escrito na linha, não só em dica ao passar o mouse.
- A tela não soma moedas diferentes: total por moeda e total em reais.
- Pagamento em `a_liberar` com `liberado_por` preenchido já tem a primeira aprovação e espera a segunda (regra da E147 e da E182): mostre o selo "sem aprovação" com o texto "falta o segundo aprovador".
- Erro de gravação mostra a mensagem do banco e mantém a linha como estava.
- O contrato não tem função para registrar envio e confirmação: a gravação é `update` direto, que o G19 permite a financeiro e administrador.

**Pronto quando**
- [ ] A agenda mostra os pagamentos por semana, com total por moeda e em reais.
- [ ] Pagamento com trava mostra o `SeloTrava` certo e o botão "Liberar" desabilitado, com o motivo escrito.
- [ ] Os filtros ficam na URL e o endereço copiado abre a mesma lista.
- [ ] Usuário `buyer`, `assistente` ou `viewer` cai no estado sem permissão.
- [ ] Anexar comprovante muda o status para `enviado` e a linha mostra o novo status sem recarregar a página.
- [ ] O teste cobre agenda com dados, lista vazia e erro da consulta.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/AgendaPagamentos.test.tsx` verde e `npm run typecheck` sem erro. Roteiro, como financeiro: abrir `/financeiro/pagamentos`; marcar "só travados"; copiar o endereço para outra aba e ver a mesma lista; anexar um comprovante em um pagamento liberado. Conferência: `select status, swift_anexo_id is not null from pagamento_exterior where codigo = '<código>';` devolve `enviado | t`.

**Não fazer**
- Não implementar a liberação nem a conferência contra a proforma: é a E416.
- Não criar cotação nem vínculo de câmbio aqui: são a E417 e a E418.
- Não chamar `fornecedor_dado_bancario_ler` na lista: cada leitura é auditada e só acontece dentro do diálogo.

### E416 — Criar o diálogo de liberação de pagamento, com as travas
- **Fase:** F25 · **Tipo:** front
- **Depende de:** E075, E121, E182, E272, E299, E307, E367, E415
- **Contrato:** componente `DialogoLiberarPagamento` e regra da tela `/financeiro/pagamentos` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); funções `liberar_pagamento` e `fornecedor_dado_bancario_ler` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `fornecedor_dado_bancario` (`plano/contrato/dados_05_sourcing.md`); grupos G08 e G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/financeiro/components/DialogoLiberarPagamento.tsx`, `src/features/financeiro/hooks/useLiberarPagamento.ts` (criado na E367), `src/features/financeiro/hooks/useDadoBancarioParaConferencia.ts`, `src/features/financeiro/lib/conferenciaProforma.ts`, `src/features/financeiro/components/TabelaPagamentos.tsx`, `src/features/financeiro/components/CartaoPagamento.tsx` (criado na E367), `src/features/financeiro/__tests__/DialogoLiberarPagamento.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Fluxo novo: `gerar_parcelas_pedido`, `recalcular_saldo_pedido` pela invoice, `liberar_pagamento`, segunda aprovação em `aguardando_segunda_aprovacao` e `registrar_envio_pagamento`, que confere a conta de novo. Nada de `update` direto. Os códigos das travas estão em `plano/contrato/regras_complementares.md`.

**O que fazer**
1. `useDadoBancarioParaConferencia(dadoBancarioId)`: chama a função `fornecedor_dado_bancario_ler` só quando o diálogo abre. Sem cache: `staleTime: 0`, `gcTime: 0` e fora da persistência configurada na E299.
2. Monte o diálogo em três blocos. Bloco "Pagamento": código, processo, favorecido, tipo, valor, moeda, vencimento, gatilho e a evidência da condição (`condicao_evidencia_id`, com ligação para o documento).
3. Bloco "Conferência contra a proforma": à esquerda, a conta cadastrada (beneficiário, banco, SWIFT, país do banco, conta mascarada com o botão "Mostrar", quem verificou, quando e por qual método); à direita, o PDF da proforma do pedido (o `processo_documento` de tipo `PI`), no visualizador da E307.
4. `conferenciaProforma.ts`: função pura que compara, sem diferença de maiúsculas, acentos e espaços, o beneficiário com `cabecalho.exportador_nome` e o valor do pagamento com `cabecalho.valor_total` vezes o `percentual`, lidos de `processo_documento.dados_extraidos` (formato da E272). Devolve `igual`, `diferente` ou `sem_dado` para cada um.
5. Quatro caixas de marcação obrigatórias, uma por linha: beneficiário, banco, SWIFT e valor. Beneficiário e valor mostram o resultado da comparação automática; banco e SWIFT são conferidos pela pessoa, lendo o PDF ao lado.
6. Bloco "Travas": uma linha por trava, com o motivo e a ligação para resolver: conta não verificada ("A conta do favorecido não está verificada. Quem verifica é um financeiro diferente de quem cadastrou.", aba Banco do fornecedor); condição não cumprida (cita o gatilho; aba Documentos do processo); inspeção reprovada sem decisão (tela da inspeção); falta de segundo aprovador ("Valor acima da alçada: falta a aprovação de um diretor.").
7. Quando é o primeiro pagamento ao fornecedor, ou a conta mudou desde o último pagamento enviado, mostre o aviso correspondente e exija mais uma caixa: "Confirmei estes dados por outro canal (ligação para número já conhecido ou videochamada)".
8. Liberação: use o `useLiberarPagamento` que a E367 criou (não crie outro), que chama `liberar_pagamento(pagamento_id)`. Se a resposta trouxer travas, mostre-as no diálogo, sem fechar. Se liberar, feche, avise "Pagamento liberado" e invalide as consultas de `vw_pagamento_agenda`, dos pagamentos do processo, de `vw_minhas_pendencias` e de `vw_painel_contadores`.
9. Ligue o diálogo ao botão "Liberar" da `TabelaPagamentos` e troque por ele a confirmação simples do `CartaoPagamento` da aba Financeiro (E367), para existir um só caminho de liberação.
10. Escreva os testes.

**Detalhes que não podem faltar**
- O botão "Liberar pagamento" fica desabilitado enquanto houver trava ou caixa desmarcada, e o motivo aparece por extenso abaixo dele. Marque os dois com `data-testid="botao-liberar-pagamento"` e `data-testid="motivo-trava"`: o teste de ponta a ponta da E466 usa.
- A tela não decide a liberação: quem decide é `liberar_pagamento`. A tela só antecipa o motivo.
- A leitura de documento por IA não extrai dado bancário (regra da F17). Por isso banco e SWIFT não têm comparação automática. Sem `dados_extraidos`, as quatro linhas ficam só com a conferência visual.
- `coordinator` abre o diálogo, vê pagamento e travas, não vê dados bancários (G08) e não libera: "Liberar é ato do financeiro".
- `diretor` usa o mesmo diálogo para dar a segunda aprovação de pagamento acima de `alcada_pagamento_usd`. Nesse caso o bloco "Pagamento" mostra quem deu a primeira aprovação e quando (`liberado_por` e `liberado_em`, com o status ainda em `a_liberar`).
- Sem botão de copiar tudo e sem impressão. Dado bancário nunca vai para `console`, telemetria ou armazenamento do navegador.
- Erro da função aparece como veio, em português, com o código `CX`.
- Sem proforma anexada ao pedido: mostre "Pedido sem proforma anexada" e mantenha o botão travado com esse motivo.

**Pronto quando**
- [ ] Com conta não verificada, o botão fica travado e o motivo aparece escrito.
- [ ] Beneficiário diferente do exportador da proforma aparece destacado, e a caixa da linha começa desmarcada.
- [ ] No primeiro pagamento ao fornecedor e depois de troca de conta, a caixa de confirmação por outro canal é obrigatória.
- [ ] Resposta de `liberar_pagamento` com travas mantém o diálogo aberto e lista as travas.
- [ ] Liberação feita atualiza a agenda e a aba Financeiro sem recarregar.
- [ ] Fechar o diálogo tira os dados bancários do cache do TanStack Query.
- [ ] A aba Financeiro do processo abre este mesmo diálogo.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/DialogoLiberarPagamento.test.tsx` verde, com os casos: travado por conta, travado por condição, beneficiário divergente, primeiro pagamento, liberação feita e recusa do banco. No banco local: `update fornecedor_dado_bancario set verificado = false where id = (select dado_bancario_id from pagamento_exterior where status = 'a_liberar' limit 1);`. Como financeiro, abrir esse pagamento: botão travado, com "A conta do favorecido não está verificada".

**Não fazer**
- Não reescrever na tela as regras de `liberar_pagamento`.
- Não verificar a conta por este diálogo: a verificação é da aba Banco do fornecedor (E402).
- Não mostrar dados bancários a quem `comex_ve_dado_bancario()` nega.
- Não pedir à IA a leitura de banco, SWIFT ou conta.

### E417 — Criar a tela de câmbio: contratos e vínculos
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E148, E149, E168, E183, E301, E303, E304, E305, E306, E307, E415
- **Contrato:** tela `/financeiro/cambio` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `contrato_cambio` e `contrato_cambio_vinculo` (`plano/contrato/dados_09_financeiro_custos.md`); função `vincular_cambio_pagamento` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/financeiro/cambio/Cambio.tsx`, `src/features/financeiro/components/TabelaContratosCambio.tsx`, `src/features/financeiro/components/SaldoAVincular.tsx`, `src/features/financeiro/hooks/useContratosCambio.ts`, `src/features/financeiro/hooks/useVincularCambio.ts`, `src/features/financeiro/schemas/contratoCambio.ts`, `src/routes/papeisPorRota.ts`, `src/features/financeiro/__tests__/TabelaContratosCambio.test.tsx`

**O que fazer**
1. Confira os papéis da rota: `finance`, `diretor` e `admin`.
2. `useContratosCambio(filtros)`: lê `contrato_cambio` com instituição e moeda, paginação no servidor e filtros na URL: `empresa`, `moeda`, `status`, `instituicao` e período de `data_contratacao`.
3. `TabelaContratosCambio`: código, instituição, número, tipo, moeda, valor na moeda, taxa, PTAX do dia, diferença percentual (`spread_pct`), custo efetivo (`vet`), valor em reais, IOF, tarifas, contratação, liquidação, status e saldo a vincular.
4. Botão "Registrar contrato": formulário em diálogo, no arquivo da tabela, com `empresa_id`, `instituicao_id` (parceiro de tipo `banco` ou `corretora_cambio`), `numero`, `tipo`, `modalidade`, `moeda_id`, `valor_moeda`, `taxa`, `iof_brl`, `tarifas_brl`, `data_contratacao`, `data_liquidacao` e `natureza`. Grava por `insert`.
5. `SaldoAVincular`: para o contrato escolhido na tabela, mostra `saldo_a_vincular`, os vínculos já feitos (`contrato_cambio_vinculo`, com o código do pagamento e o valor) e o botão "Vincular a pagamento".
6. "Vincular a pagamento": diálogo com os pagamentos da mesma moeda em status `liberado`, lidos de `vw_pagamento_agenda`, e o campo de valor. Confirma por `vincular_cambio_pagamento(contrato_id, pagamento_id, valor)`.
7. Com `?pagamento=<id>&acao=vincular` na URL, abra o diálogo de vínculo com o pagamento já escolhido.
8. "Anexar contrato" e "Anexar comprovante": componente da E307, `entidade_tipo = 'contrato_cambio'`, gravando `contrato_anexo_id` ou `swift_anexo_id`.
9. Escreva o teste de componente.

**Detalhes que não podem faltar**
- `codigo`, `valor_brl`, `spread_pct`, `ptax_do_dia`, `vet` e `saldo_a_vincular` não são enviados pela tela: o banco gera ou preenche (E148, E168 e E183). `spread_pct` já vem em percentual: 1,25 quer dizer 1,25%.
- O formulário mostra, só para conferência, a prévia do custo efetivo: (valor na moeda × taxa + IOF + tarifas) ÷ valor na moeda.
- Contrato sem PTAX gravada na data mostra "sem PTAX do dia" no lugar da diferença.
- Erro de `vincular_cambio_pagamento` (saldo insuficiente, moeda diferente) e do gatilho da E148 (instituição que não é banco nem corretora) aparece no diálogo com a mensagem do banco.
- Cancelar contrato, só para `finance` e `admin`: grava `status = 'cancelado'`, `cancelado_em`, `cancelado_por` e `motivo_cancelamento` no mesmo `update`. Contrato com vínculo não é cancelado pela tela.
- `diretor` lê; não registra, não vincula e não anexa.
- Vazio: "Nenhum contrato de câmbio. Registre o primeiro fechamento.", com o botão.

**Pronto quando**
- [ ] Contrato registrado aparece na tabela com código gerado e saldo igual ao valor.
- [ ] Vincular parte do contrato reduz o saldo mostrado.
- [ ] Vincular acima do saldo mostra o erro do banco e não muda nada.
- [ ] `?pagamento=<id>&acao=vincular` abre o vínculo com o pagamento escolhido.
- [ ] `diretor` não vê os botões de registrar, vincular e anexar.
- [ ] O teste cobre a tabela, o formulário com erro por campo e o estado de erro.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/TabelaContratosCambio.test.tsx` verde. Roteiro, como financeiro: registrar um contrato de US$ 10.000,00; vincular US$ 3.000,00 a um pagamento liberado. Conferência: `select saldo_a_vincular from contrato_cambio where codigo = '<código>';` devolve `7000.00`.

**Não fazer**
- Não criar o gráfico de PTAX, o comparador de cotações nem o cartão de exposição: são da E418.
- Não calcular diferença contra a PTAX nem saldo na tela.
- Não apagar vínculo nem contrato.

### E418 — Completar a tela de câmbio: taxas, cotações e exposição
- **Fase:** F25 · **Tipo:** front
- **Depende de:** E042, E054, E150, E151, E195, E314, E417
- **Contrato:** componentes `GraficoPTAX`, `ComparadorCotacoesCambio` e `CartaoExposicao` da tela `/financeiro/cambio` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `cotacao_cambio_instituicao` e `exposicao_cambial` (`plano/contrato/dados_09_financeiro_custos.md`); tabela `cotacao_moeda` (`plano/contrato/dados_02_referencia.md`); visão `vw_exposicao_cambial_atual` (`plano/contrato/dados_11_visoes_e_funcoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/financeiro/components/GraficoPTAX.tsx`, `src/features/financeiro/components/ComparadorCotacoesCambio.tsx`, `src/features/financeiro/components/CartaoExposicao.tsx`, `src/features/financeiro/hooks/useCotacoesMoeda.ts`, `src/features/financeiro/hooks/useCotacoesCambio.ts`, `src/features/financeiro/hooks/useExposicaoCambial.ts`, `src/features/financeiro/schemas/cotacaoCambio.ts`, `src/pages/financeiro/cambio/Cambio.tsx`, `src/features/financeiro/__tests__/CambioCotacoesExposicao.test.tsx`

**O que fazer**
1. `GraficoPTAX`: linha da `taxa_venda` por dia, de `cotacao_moeda`, para as moedas de código USD, CNY, INR e EUR, um painel por moeda, com seletor de período de 30, 90, 180 e 365 dias (`?periodo=`).
2. `useCotacoesCambio(pagamentoId?)`: lê `cotacao_cambio_instituicao` com a instituição.
3. `ComparadorCotacoesCambio`: agrupa as cotações por pagamento. Colunas: instituição, valor na moeda, taxa ofertada, tarifas, IOF, custo efetivo (`vet`), PTAX de referência, diferença contra a PTAX em percentual, total em reais, cotada em e válida até. Destaque a de menor custo efetivo.
4. "Registrar cotação": diálogo no arquivo do comparador, com `instituicao_id`, `moeda_id`, `valor_moeda`, `taxa_ofertada`, `tarifas_brl`, `iof_brl`, `cotada_em`, `valida_ate` e `pagamento_id`. Não envie `vet` nem `ptax_referencia`: o gatilho da E150 preenche os dois. O formulário mostra a prévia do custo efetivo: (valor × taxa + tarifas + IOF) ÷ valor.
5. "Escolher": marca `escolhida = true` na cotação e `false` nas outras do mesmo pagamento. "Virar contrato": abre o formulário de contrato da E417 com instituição, moeda, valor, taxa, tarifas e IOF preenchidos.
6. `CartaoExposicao`: um cartão por moeda de `vw_exposicao_cambial_atual`, com valor em aberto, valor protegido (câmbio fechado), taxa média orçada, taxa do dia, variação em reais e a frase "cada R$ 0,10 de variação custa R$ X", com X = (em aberto − protegido) × 0,10. Abaixo, a série dos últimos 30 dias de `exposicao_cambial`.
7. Com `?pagamento=<id>&acao=cotar` na URL, abra "Registrar cotação" com o pagamento escolhido: é assim que chega a ação "Pedir cotação de câmbio" da E415.
8. Monte a página na ordem: exposição, gráfico, comparador e contratos (E417).
9. Escreva o teste.

**Detalhes que não podem faltar**
- Pagamento com menos de duas cotações mostra o aviso: "Cote em pelo menos duas instituições e compare pelo custo efetivo, não pela taxa." (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa Sinal e seção 7).
- O IOF sugerido no formulário vem do parâmetro `IOF_CAMBIO_IMPORTACAO_PCT`, lido pela função `parametro_fiscal_vigente` (E054). Parâmetro sem conferência recente leva o selo "a conferir".
- Cotação com `valida_ate` no passado fica esmaecida e não pode ser escolhida.
- O gráfico mostra a fonte da taxa quando `fonte` não é `bcb_ptax`.
- Sem taxa gravada no período: "Sem taxas gravadas. A rotina `fonte-bcb-ptax` grava as taxas nos dias úteis."
- A conta dos dez centavos é só de exibição. A tela não grava em `exposicao_cambial`.
- `diretor` só lê.

**Pronto quando**
- [ ] O gráfico mostra as quatro moedas e troca de período pela URL.
- [ ] Duas cotações do mesmo pagamento aparecem lado a lado, com a de menor custo efetivo destacada.
- [ ] Escolher uma cotação desmarca as outras do mesmo pagamento.
- [ ] "Virar contrato" abre o formulário da E417 preenchido.
- [ ] O cartão de exposição calcula o efeito dos dez centavos sobre o valor não protegido.
- [ ] O teste cobre comparador, exposição, estado vazio e estado de erro.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/CambioCotacoesExposicao.test.tsx` verde. Roteiro, como financeiro: em `/financeiro/pagamentos`, clicar "Pedir cotação de câmbio" em um pagamento; registrar duas cotações de instituições diferentes; ver a de menor custo efetivo destacada; clicar "Escolher" na outra. Conferência: `select count(*) from cotacao_cambio_instituicao where pagamento_id = '<id>' and escolhida;` devolve `1`.

**Não fazer**
- Não chamar serviço de câmbio pelo navegador: a taxa vem de `cotacao_moeda`.
- Não gravar `exposicao_cambial`: é da rotina `rotina_atualizar_exposicao_cambial`.
- Não fechar câmbio: o sistema registra o que foi fechado no banco ou na corretora.

### E419 — Criar numerários e prestação de contas
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E142, E143, E144, E301, E303, E304, E307, E368
- **Contrato:** tela `/financeiro/numerarios` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `numerario`, `prestacao_contas` e `despesa_parceiro` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/financeiro/numerarios/Numerarios.tsx`, `src/features/financeiro/components/TabelaNumerarios.tsx`, `src/features/financeiro/components/ConferenciaPrestacao.tsx`, `src/features/financeiro/components/SaldoPrestacao.tsx`, `src/features/financeiro/hooks/useNumerarios.ts` e `src/features/financeiro/hooks/usePrestacaoContas.ts` (criados na E368), `src/features/financeiro/hooks/useDecidirNumerario.ts`, `src/features/financeiro/hooks/useDecidirDespesaParceiro.ts`, `src/routes/papeisPorRota.ts`, `src/features/financeiro/__tests__/Numerarios.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Use `aprovar_numerario`, `registrar_pagamento_numerario`, `conferir_prestacao_contas` e `aprovar_despesa_parceiro`, que cria o custo realizado.

**O que fazer**
1. Confira os papéis da rota: `finance`, `coordinator` e `admin`.
2. `useNumerarios` e `usePrestacaoContas` já existem (E368) e leem por processo: acrescente a eles o modo de lista geral, com filtros e paginação no servidor, sem mudar o uso na aba Financeiro. Se as gravações de aprovar, recusar, registrar pagamento, aprovar despesa e glosar já estiverem nos hooks da E368, use-as; só crie `useDecidirNumerario` e `useDecidirDespesaParceiro` para o que faltar.
3. `TabelaNumerarios`: código, processo, parceiro e tipo do parceiro, solicitado em, valor solicitado, valor estimado pelo sistema, diferença percentual (`diferenca_pct`), vencimento, status e aprovado por. A linha abre os itens de `previsao_itens`.
4. Ações do numerário (`useDecidirNumerario`): "Aprovar" (`status = 'aprovado'`, `aprovado_por`, `aprovado_em`); "Recusar" (`status = 'recusado'`, motivo em `observacao`); "Registrar pagamento" (`pago_em`, `valor_pago`, `comprovante_anexo_id` pelo envio da E307, `status = 'pago'`).
5. `ConferenciaPrestacao`: para uma `prestacao_contas`, o cabeçalho (recebida em, total de despesas informado, soma das despesas ligadas, com a diferença destacada, e total adiantado) e a lista das `despesa_parceiro` com aquele `prestacao_id`: descrição, categoria, valor, data, documento, comprovante (visualizador da E307), valor da tabela do parceiro e a marca de acima da tabela.
6. Por despesa (`useDecidirDespesaParceiro`): "Aprovar" (`status = 'aprovada'`, `aprovada_por`, `aprovada_em`) e "Contestar item" (`status = 'glosada'`, `motivo_glosa`). Na prestação: "Iniciar conferência" (`em_conferencia`), "Aprovar prestação" (`aprovada`, `conferida_por`, `conferida_em`) e "Contestar prestação" (`contestada`, `contestacao_md`).
7. `SaldoPrestacao`: mostra `saldo` com o sentido escrito ("a devolver pelo parceiro" quando positivo, "a complementar" quando negativo) e o botão "Registrar devolução ou complemento", que grava `saldo_liquidado_em` e `status = 'encerrada'`.
8. Página com duas abas na URL (`?aba=numerarios|prestacoes`) e filtros por processo, parceiro, status e vencimento.
9. Escreva o teste.

**Detalhes que não podem faltar**
- Só `finance` e `admin` gravam (G19). `coordinator` vê tudo e não tem botão de decisão.
- Numerário com `finance_conta_pagar_id` preenchido é pago pelo Finance: esconda "Registrar pagamento" e mostre "Pagamento a cargo do Finance".
- Destaque a linha quando `diferenca_pct` passa do limite da regra `NUMERARIO_ACIMA_DO_PREVISTO`, lido de `regra_alerta.parametros` (chave `limite_pct` na carga E217).
- "Aprovar prestação" só habilita com todas as despesas decididas.
- Ao aprovar uma despesa, o lançamento em `custo_lancamento` é do banco. Confira que `custo_lancamento_id` voltou preenchido; se não voltar, pare e registre em `PROGRESSO.md`. A tela não cria o lançamento.
- Glosa, recusa e contestação exigem motivo de 10 caracteres ou mais.
- Não há criação de numerário nesta tela: ele nasce na aba Financeiro do processo (E368).
- Em conta e ordem e em encomenda o numerário é o pagamento principal à trading: por isso a coluna do tipo do parceiro.

**Pronto quando**
- [ ] A tabela mostra solicitado, estimado e a diferença, com destaque acima do limite da regra.
- [ ] Aprovar numerário grava quem aprovou e quando, e o status muda na tela.
- [ ] Prestação com despesa pendente não pode ser aprovada.
- [ ] O saldo mostra o sentido por escrito.
- [ ] `coordinator` não vê botão de decisão.
- [ ] O teste cobre a tabela, a conferência com glosa e o estado de erro.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/Numerarios.test.tsx` verde. Roteiro, como financeiro: aprovar um numerário solicitado. Conferência: `select status, aprovado_por is not null, aprovado_em is not null from numerario where codigo = '<código>';` devolve `aprovado | t | t`.

**Não fazer**
- Não pagar pelo sistema: o Comex aprova e registra; quem paga é o Finance.
- Não publicar evento pela tela: `numerario.aprovado` sai por gatilho (E286).
- Não criar a fila geral de despesas: é da E420.

### E420 — Criar a aprovação de despesas de parceiros
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E144, E301, E303, E304, E307, E419
- **Contrato:** tela `/financeiro/despesas` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabela `despesa_parceiro` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/financeiro/despesas/Despesas.tsx`, `src/features/financeiro/components/FilaDespesasParaAprovar.tsx`, `src/features/financeiro/components/SeloAcimaDaTabela.tsx`, `src/features/financeiro/hooks/useDespesasParceiro.ts` (criado na E368), `src/routes/papeisPorRota.ts`, `src/features/financeiro/__tests__/FilaDespesasParaAprovar.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Use `aprovar_numerario`, `registrar_pagamento_numerario`, `conferir_prestacao_contas` e `aprovar_despesa_parceiro`, que cria o custo realizado.

**O que fazer**
1. Confira os papéis da rota: `finance`, `coordinator` e `admin`.
2. `useDespesasParceiro` já existe (E368) e lê as despesas de um processo: acrescente o modo de lista geral, que lê `despesa_parceiro` com processo, parceiro, categoria e moeda, com paginação no servidor e filtros na URL: `status` (padrão `lancada` e `em_aprovacao`), `processo`, `parceiro`, `categoria`, `acima_da_tabela` e período de `data`.
3. `SeloAcimaDaTabela`: aparece quando `acima_da_tabela` é verdadeiro. O texto traz o valor da tabela e a diferença em reais e em percentual.
4. `FilaDespesasParaAprovar`, sobre a `TabelaDados`, com seleção de linhas: processo (ligação para `/processos/:id/financeiro`), parceiro, categoria, descrição, valor e moeda, data, documento, comprovante (abre no visualizador da E307), valor da tabela, selo, status e origem (link público quando `created_by` é nulo; usuário nos demais).
5. Ações por linha, com o `useDecidirDespesaParceiro` da E419: "Aprovar" e "Glosar" (motivo obrigatório).
6. "Aprovar em lote": a confirmação mostra a quantidade, a soma por moeda e, se houver, quantas despesas estão acima da tabela e a soma da diferença. Nesse caso exige marcar "Estou ciente das despesas acima da tabela".
7. O lote é processado uma despesa por vez, com o andamento na tela. No fim, mostre quantas foram aprovadas e quais falharam, com o motivo de cada falha.
8. Ligue os estados da E303 e escreva o teste.

**Detalhes que não podem faltar**
- Só `finance` e `admin` decidem (G19). `coordinator` lê a fila, sem botão de decisão.
- Despesa sem comprovante (`anexo_id` nulo) não entra em lote: pede decisão individual e mostra o aviso "sem comprovante".
- Glosa: `status = 'glosada'`, com `motivo_glosa` de 10 caracteres ou mais.
- Despesa `aprovada`, `glosada` ou `paga` não tem ação.
- O lançamento em `custo_lancamento` é do banco (ver o detalhe da E419). A tela não cria lançamento de custo.
- Vazio: "Nenhuma despesa aguardando aprovação."
- Falha no meio do lote não desfaz as aprovações já gravadas: o resumo final diz exatamente o que ficou.

**Pronto quando**
- [ ] A fila abre com as despesas `lancada` e `em_aprovacao` e os filtros ficam na URL.
- [ ] Despesa acima da tabela mostra o selo com a diferença.
- [ ] Glosar sem motivo é recusado, com a mensagem no campo.
- [ ] O lote com despesa acima da tabela só confirma com a caixa marcada.
- [ ] Despesa sem comprovante fica fora do lote.
- [ ] O teste cobre a fila, a glosa, o lote com falha parcial e o estado de erro.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/FilaDespesasParaAprovar.test.tsx` verde. Roteiro, como financeiro: abrir `/financeiro/despesas`, marcar duas despesas e aprovar em lote. Conferência: `select status, aprovada_por is not null from despesa_parceiro where id in ('<id1>','<id2>');` devolve duas linhas `aprovada | t`.

**Não fazer**
- Não criar a tela pública de lançamento de despesa: é da E456.
- Não alterar `valor_tabela` nem `acima_da_tabela` na aprovação: o primeiro vem de quem lançou e o segundo é calculado pelo gatilho da E144.
- Não registrar pagamento de despesa aqui.

### E421 — Criar os custos por processo
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E112, E152, E154, E163, E195, E301, E303, E304, E314
- **Contrato:** tela `/financeiro/custos` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); visão `vw_custo_previsto_realizado` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `fechamento_processo` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/financeiro/custos/Custos.tsx`, `src/features/custos/components/TabelaCustosProcessos.tsx`, `src/features/custos/components/GraficoVariacaoPorCategoria.tsx`, `src/features/custos/hooks/useCustosProcessos.ts`, `src/features/custos/hooks/useCustoPorCategoria.ts`, `src/locales/pt/custos.json`, `src/routes/papeisPorRota.ts`, `src/features/custos/__tests__/TabelaCustosProcessos.test.tsx`

**O que fazer**
1. Confira os papéis da rota: `finance`, `coordinator`, `diretor` e `admin`.
2. `useCustosProcessos(filtros)`: busca a página de processos em `processo_importacao` (`id`, `codigo`, `titulo`, `status`, `custo_previsto_brl`, `custo_realizado_brl`), com paginação no servidor e filtros na URL: `status`, `fornecedor`, período de `data_pedido` e `so_fechados`.
3. Para os processos da página, busque em uma consulta as linhas de `vw_custo_previsto_realizado` (filtro `in` pelos ids) e, em outra, as de `fechamento_processo`.
4. `TabelaCustosProcessos`: processo, status, previsto, realizado, variação em reais e em percentual, fator de nacionalização, custos extras e economia contra o nacional. A linha leva a `/processos/:id/custos`.
5. `GraficoVariacaoPorCategoria` (`useCustoPorCategoria`): barras de previsto e realizado por categoria de custo do processo selecionado na tabela, com as linhas da visão.
6. Rodapé com os totais da página visível, com o texto "Totais desta página".
7. Ligue os estados da E303 e escreva o teste.

**Detalhes que não podem faltar**
- Variação percentual = (realizado − previsto) ÷ previsto × 100 (`pesquisa/04_plataformas_globais.md`, seção C, item 19). Use a coluna da visão; não recalcule.
- Destaque a variação acima do limite da regra `CUSTO_ACIMA_DO_PREVISTO`, lido de `regra_alerta.parametros` (chave `limite_pct` na carga E217).
- Fator de nacionalização e economia só existem em processo fechado (`fechamento_processo`). Nos demais, mostre "—" com a dica "calculado no fechamento".
- Custos extras: em processo fechado, `custos_extras_brl`; em processo aberto, o total do grupo `extras` da visão.
- Processo sem previsto mostra "sem previsão" no lugar da variação; nunca divida por zero.
- Vazio: "Nenhum processo com custo lançado."
- Sem botão de exportar.

**Pronto quando**
- [ ] A tabela lista os processos com previsto, realizado e variação.
- [ ] Processo fechado mostra fator de nacionalização e economia; aberto mostra "—".
- [ ] Clicar em uma linha troca o gráfico para as categorias daquele processo.
- [ ] Os filtros ficam na URL e a paginação é feita no servidor.
- [ ] `buyer`, `assistente` e `viewer` caem em sem permissão.
- [ ] O teste cobre tabela com dados, processo sem previsto e estado de erro.

**Como verificar**
`npm run test -- src/features/custos/__tests__/TabelaCustosProcessos.test.tsx` verde. Roteiro, como financeiro: abrir `/financeiro/custos`; os números de um processo batem com `select sum(valor_brl) filter (where tipo = 'previsto'), sum(valor_brl) filter (where tipo = 'realizado') from custo_lancamento where processo_id = '<id>';`.

**Não fazer**
- Não lançar custo, ratear nem fechar processo aqui: é da aba Custos (E369 e E370).
- Não somar na tela valores de todas as páginas.
- Não criar relatório de custo: é da E449.

### E422 — Criar o fluxo de caixa das importações
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E042, E195, E301, E303, E304, E314
- **Contrato:** tela `/financeiro/fluxo-de-caixa` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); visão `vw_fluxo_caixa_previsto` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `cotacao_moeda` (`plano/contrato/dados_02_referencia.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/financeiro/fluxo-de-caixa/FluxoDeCaixa.tsx`, `src/features/financeiro/components/GraficoDesembolsoSemanal.tsx`, `src/features/financeiro/components/TabelaDesembolsos.tsx`, `src/features/financeiro/components/SeletorDeTaxaDeCambio.tsx`, `src/features/financeiro/hooks/useFluxoCaixa.ts`, `src/features/financeiro/lib/simularTaxa.ts`, `src/routes/papeisPorRota.ts`, `src/features/financeiro/__tests__/FluxoDeCaixa.test.tsx`

**O que fazer**
1. Confira os papéis da rota: `finance`, `diretor` e `admin`.
2. `useFluxoCaixa(filtros)`: lê `vw_fluxo_caixa_previsto` (os próximos 120 dias), com filtros na URL: `empresa`, `tipo` e `processo`.
3. `simularTaxa.ts`: função pura. Para cada linha em moeda estrangeira, valor simulado = valor em reais × (taxa escolhida ÷ taxa do dia da moeda). Linha em reais não muda.
4. `SeletorDeTaxaDeCambio`: um campo por moeda presente no fluxo, começando na `taxa_venda` mais recente de `cotacao_moeda`, e o botão "Voltar à taxa do dia". As taxas escolhidas ficam na URL (por exemplo `?usd=5.80`).
5. `GraficoDesembolsoSemanal`: barras empilhadas por semana e por tipo de desembolso (sinal, saldo, frete, tributos, despesas e numerário, conforme a visão devolver) e a linha do acumulado. Com taxa simulada, mostre as duas séries: taxa do dia e simulada.
6. `TabelaDesembolsos`: semana, data, tipo, processo, descrição, valor na moeda, valor em reais e valor simulado, com subtotal por semana.
7. Monte a página: seletor, gráfico e tabela. Com taxa diferente da do dia, mostre a faixa fixa "Simulação: não altera nenhum dado".
8. Escreva os testes de `simularTaxa.ts` e da tela.

**Detalhes que não podem faltar**
- A taxa simulada nunca é gravada.
- Os tipos de desembolso são os que a visão devolve; não crie categoria na tela.
- Tributos e despesas são estimativas vindas das simulações e dos lançamentos previstos: mostre a dica com ligação para `/simulador`.
- Desembolso com data no passado e ainda não pago aparece em um grupo "Atrasado", antes da primeira semana.
- Se a visão não trouxer a moeda de origem de cada linha, o seletor não tem como recalcular: pare e registre em `PROGRESSO.md` (a lacuna está listada no fim deste arquivo).
- Vazio: "Sem desembolso previsto nos próximos 120 dias."
- Sem botão de exportar.

**Pronto quando**
- [ ] O gráfico mostra o desembolso por semana e por tipo, com o acumulado.
- [ ] Mudar a taxa do dólar recalcula só as linhas em dólar e mostra as duas séries.
- [ ] "Voltar à taxa do dia" limpa a URL e some com a faixa de simulação.
- [ ] O subtotal por semana da tabela bate com a barra do gráfico.
- [ ] `coordinator` e `buyer` caem em sem permissão.
- [ ] `simularTaxa.ts` tem teste com linha em reais, linha em dólar e moeda sem taxa do dia.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/FluxoDeCaixa.test.tsx` verde. Roteiro, como financeiro: abrir `/financeiro/fluxo-de-caixa`, anotar o total; trocar a taxa do dólar para 10% acima da do dia; o total das linhas em dólar sobe 10% e as linhas em reais não mudam. Conferência: `select count(*) from cotacao_moeda where data > current_date - 1;` não muda depois da simulação.

**Não fazer**
- Não gravar taxa, cenário nem projeção no banco.
- Não buscar taxa de câmbio fora de `cotacao_moeda`.
- Não incluir contas que não são de importação: a visão é o limite.

### E423 — Criar o painel do limite do Radar
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E061, E145, E163, E185, E195, E301, E303, E304, E322
- **Contrato:** tela `/financeiro/radar` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); visão `vw_radar_uso` e função `radar_saldo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `radar_movimento` (`plano/contrato/dados_08_aduana_fiscal.md`); tabela `empresa` e domínio `radar_modalidade` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 5; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/financeiro/radar/Radar.tsx`, `src/features/financeiro/components/LinhaDoTempoJanelaMovel.tsx`, `src/features/financeiro/components/TabelaMovimentos.tsx`, `src/features/financeiro/components/SimuladorNovoPedido.tsx`, o `MedidorRadar` criado na E322, `src/features/financeiro/hooks/useRadarUso.ts`, `src/features/financeiro/hooks/useRadarSaldo.ts`, `src/features/financeiro/hooks/useRadarMovimentos.ts`, `src/routes/papeisPorRota.ts`, `src/features/financeiro/__tests__/PainelRadar.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- O limite conta pelo valor aduaneiro, soma matriz e filiais e inclui a encomenda. Mostre a margem `radar_margem_seguranca_pct`.

**O que fazer**
1. Confira os papéis da rota: `finance`, `coordinator`, `diretor` e `admin`.
2. Seletor de empresa (`?empresa=`), com as empresas que o usuário alcança; padrão, a empresa atual.
3. `MedidorRadar`: use o componente da E322, sem criar outro. Ele mostra limite, usado na janela de seis meses, comprometido e saldo, lidos de `vw_radar_uso`. Se o componente só aceitar o formato do painel, acrescente propriedades opcionais, sem mudar o uso no painel.
4. `LinhaDoTempoJanelaMovel`: eixo dos seis meses passados aos seis meses seguintes; cada `radar_movimento` como barra na `data_referencia` (previsto e registrado com estilos diferentes); a janela de seis meses marcada; e a curva do saldo no primeiro dia de cada um dos próximos seis meses, obtida por `radar_saldo(empresa_id, na_data)`.
5. `TabelaMovimentos`: `radar_movimento` paginado no servidor: data, processo, declaração, valor em dólar, previsto ou registrado, "sai da janela em" (a data mais seis meses) e observação.
6. `SimuladorNovoPedido`: campos de valor aduaneiro estimado em dólar e de data prevista do registro. Chama `radar_saldo` na data: saldo maior ou igual ao valor mostra "Cabe"; menor, "Não cabe". Para dizer quando passa a caber, chama `radar_saldo` nas datas em que os movimentos saem da janela, em ordem, até 12 chamadas.
7. Bloco "Como funciona o limite", com o texto de `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seções 5.1 a 5.3: modalidades expressa, limitada (faixas de US$ 50 mil e de US$ 150 mil a cada seis meses) e ilimitada; o limite conta pelo valor aduaneiro; quando cabe pedir revisão de estimativa; queda da habilitação depois de 12 meses sem operação.
8. Escreva o teste.

**Detalhes que não podem faltar**
- Modalidade `ilimitada` ou `expressa`: no lugar do medidor, "Sem limite de valor". Modalidade `nao_habilitada`: aviso "Empresa sem habilitação: não registra declaração", com ligação para `/cadastros/empresas`.
- Uso a partir do percentual da regra `RADAR_PERTO_DO_LIMITE` (`regra_alerta.parametros`, chave `limite_pct` na carga E217) fica em alerta; 100% ou mais, em vermelho.
- Texto fixo: "Em conta e ordem a operação conta no limite do adquirente. Na encomenda, conta no do importador e no do encomendante."
- Texto fixo: "Estimativa do sistema. O saldo oficial é o do Portal Único."
- Valor maior que o limite inteiro: "Não cabe na habilitação atual: peça revisão de estimativa", com o endereço do serviço citado na seção 5.3 da pesquisa.
- Antes de publicar o texto das modalidades, conferir a IN RFB 1.984/2020 no portal de normas da Receita: a pesquisa leu uma reprodução.
- Nenhum limite numérico fica no código: o medidor usa `empresa.radar_limite_usd`; as faixas aparecem só no texto de explicação, em `src/locales/pt/financeiro.json`.
- A tela só lê. Movimento do Radar é gravado pelas funções do processo.

**Pronto quando**
- [ ] O medidor mostra limite, usado, comprometido e saldo da empresa escolhida.
- [ ] A linha do tempo mostra os movimentos e a curva do saldo dos próximos seis meses.
- [ ] O simulador responde "Cabe" ou "Não cabe" e, quando não cabe, a data em que passa a caber.
- [ ] Empresa `ilimitada` mostra "Sem limite de valor" e não desenha o medidor.
- [ ] O bloco de explicação cita a regra de conta e ordem e a de encomenda.
- [ ] O teste cobre os três resultados do simulador, a empresa sem limite e o estado de erro.

**Como verificar**
`npm run test -- src/features/financeiro/__tests__/PainelRadar.test.tsx` verde. Roteiro, como financeiro: abrir `/financeiro/radar`; o saldo do medidor é igual ao de `select radar_saldo('<empresa_id>', current_date);`. No simulador, informar um valor maior que o saldo e menor que o limite: aparece "Não cabe" e uma data.

**Não fazer**
- Não calcular a janela de seis meses na tela: use `vw_radar_uso` e `radar_saldo`.
- Não gravar `radar_movimento` por esta tela.
- Não editar o limite aqui: é do cadastro da empresa (E443).

### E424 — Criar a lista de simulações e o início da nova simulação: itens e condições
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E042, E043, E050, E052, E056, E057, E068, E083, E084, E155, E156, E157, E234, E301, E303, E304, E305, E306
- **Contrato:** telas `/simulador` e `/simulador/nova` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `simulacao_custo` e `simulacao_item` (`plano/contrato/dados_09_financeiro_custos.md`); tabelas `ncm_aliquota`, `ncm_exigencia`, `medida_defesa_comercial`, `incoterm` e `cotacao_moeda` (`plano/contrato/dados_02_referencia.md`); função de borda `comparar-cenarios` (`plano/contrato/integracoes.md`); grupo G20 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/simulador/Simulador.tsx`, `src/pages/simulador/NovaSimulacao.tsx`, `src/features/simulador/components/TabelaSimulacoes.tsx`, `src/features/simulador/components/BotaoNovaSimulacao.tsx`, `src/features/simulador/components/BotaoCompararSelecionadas.tsx`, `src/features/simulador/components/FormularioSimulacao.tsx`, `src/features/simulador/components/formulario/BlocoItens.tsx`, `src/features/simulador/components/formulario/BlocoCondicoes.tsx`, `src/features/simulador/hooks/useSimulacoes.ts`, `src/features/simulador/hooks/useNcmTratamento.ts`, `src/features/simulador/schemas/simulacao.ts`, `src/locales/pt/simulador.json`, `src/features/simulador/__tests__/ListaENovaSimulacao.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- A data de referência nasce com a data prevista do registro da declaração. Cada valor tem a sua moeda; preço CIF pede o frete real. Quantidade zero é recusada; peso líquido é obrigatório com direito por quilo. Guarde tudo em `entradas`.

**O que fazer**
1. Rotas `/simulador` e `/simulador/nova`: abertas a todos, como diz o contrato das telas. O G20 só dá leitura e gravação a `buyer`, `coordinator`, `finance`, `diretor` e `admin`: para `assistente` e `viewer`, a página mostra o estado sem permissão. Relate a divergência na PR.
2. `TabelaSimulacoes` (lê `simulacao_custo`, paginação no servidor, seleção de linhas): código, nome, status, modalidade, modal, incoterm, origem e destino, estado de desembaraço, data de referência, custo total, fator de nacionalização, prazo total e criada em. Filtros na URL: `status`, `modalidade`, `fornecedor`, período e `q`.
3. `BotaoNovaSimulacao` leva a `/simulador/nova`. `BotaoCompararSelecionadas` habilita com uma a cinco simulações marcadas, chama a função de borda `comparar-cenarios` com os ids, no formato de `supabase/functions/comparar-cenarios/schema.ts` (E234), e navega para `/simulador/comparar/<id devolvido>`.
4. Ações da linha: abrir, duplicar (`/simulador/nova?duplicar=<id>`) e descartar. Descartar pede o motivo e grava `status = 'descartada'`, `cancelado_em`, `cancelado_por` e `motivo_cancelamento` no mesmo `update`.
5. `FormularioSimulacao`: um formulário só (react-hook-form, com o esquema zod de `schemas/simulacao.ts`), em blocos numerados que abrem e fecham. Esta etapa cria o campo do nome da simulação, o bloco 1 (itens) e o bloco 2 (condições). A E425 cria os outros.
6. `BlocoItens`: linhas com produto (seletor da E306, opcional), descrição, NCM, quantidade, preço unitário na moeda da simulação, peso bruto total (kg), volume total (m³), preço nacional de referência (R$) e preço de venda sugerido (R$). Escolher o produto preenche descrição, NCM e preço nacional e, pela embalagem do cadastro, peso e volume: caixas = quantidade ÷ `unidades_por_caixa`, arredondado para cima; peso = caixas × `caixa_peso_bruto_kg`; volume = caixas × `caixa_cbm`.
7. `useNcmTratamento(ncmCodigo, dataReferencia)`: devolve as linhas vigentes de `ncm_aliquota` por tributo, as de `ncm_exigencia` e as de `medida_defesa_comercial` ativas e vigentes. Exigência e medida casam por prefixo: consulte `ncm_prefixo` contra a lista dos prefixos do código, de 8 a 2 dígitos.
8. Ao informar o NCM de um item, mostre abaixo da linha o painel com: alíquotas (tributo, percentual, vigência e fonte); licenças e exigências (órgão, tipo, momento e se bloqueia o embarque); antidumping (país, direito, unidade e ato).
9. `BlocoCondicoes`: incoterm (marca os de `recomendado` e mostra `orientacao_md`), moeda (padrão USD) e taxa de câmbio (padrão: `taxa_venda` mais recente de `cotacao_moeda`, com a data ao lado; editável). Botão "Copiar de cotação": escolhe uma `cotacao_fornecedor` e preenche itens, moeda, incoterm e fornecedor, a partir de `cotacao_fornecedor_item` e de `rfq_item`.
10. Aceite na URL `?cotacao=<id>`, `?produto=<id>`, `?ncm=<código>` e `?duplicar=<id>` para abrir o formulário já preenchido. Escreva o teste.

**Detalhes que não podem faltar**
- NCM sem alíquota vigente na data: aviso "Sem alíquota cadastrada para este NCM na data. Cadastre em Cadastros > NCM." O botão de calcular fica travado enquanto houver item assim.
- Item com antidumping por quilo pede o peso líquido (kg). O campo vai no corpo do cálculo; `simulacao_item` não tem coluna para ele (lacuna no fim do arquivo).
- Taxa de câmbio com mais de três dias mostra "taxa de dd/mm: confira".
- O painel do NCM é informação: as alíquotas usadas no cálculo são buscadas pela função `calcular-custo`.
- Nada é gravado no banco nesta etapa. O rascunho do formulário fica em `sessionStorage`.
- `?duplicar=<id>` preenche o que `simulacao_custo` e `simulacao_item` guardam; o que não tem coluna volta ao padrão.
- Vazio da lista: "Nenhuma simulação. Simule antes de comprar.", com o botão de nova simulação.
- Quantidade e preço maiores que zero; ao menos um item.

**Pronto quando**
- [ ] A lista abre com filtros na URL e paginação no servidor.
- [ ] `assistente` e `viewer` veem o estado sem permissão nas duas rotas.
- [ ] Informar um NCM mostra alíquotas, exigências e antidumping do código.
- [ ] Escolher um produto preenche descrição, NCM, peso e volume.
- [ ] "Copiar de cotação" preenche itens, moeda e incoterm.
- [ ] `BotaoCompararSelecionadas` chama `comparar-cenarios` e abre a comparação devolvida.
- [ ] O teste cobre a lista, o painel do NCM, o NCM sem alíquota e o estado de erro.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/ListaENovaSimulacao.test.tsx` verde. Roteiro, como comprador: abrir `/simulador/nova`, informar um NCM que tenha linha em `ncm_exigencia` (por exemplo, um com exigência da carga E213): o painel mostra o órgão e o momento. Conferência do que o painel deve mostrar: `select t.codigo, a.aliquota_pct from ncm_aliquota a join tributo t on t.id = a.tributo_id join ncm n on n.id = a.ncm_id where n.codigo = '<código>' and a.vigencia_inicio <= current_date and (a.vigencia_fim is null or a.vigencia_fim >= current_date);`.

**Não fazer**
- Não criar os blocos de rota, modalidade, despesas e data de referência nem o botão de calcular: são da E425.
- Não calcular tributo na tela.
- Não gravar `simulacao_custo` em rascunho por `insert`: quem grava é a função `calcular-custo`.

### E425 — Completar a nova simulação: rota, modalidade, estados, benefício e despesas
- **Fase:** F25 · **Tipo:** front
- **Depende de:** E033, E046, E047, E048, E053, E055, E058, E060, E061, E065, E067, E109, E233, E234, E424
- **Contrato:** tela `/simulador/nova` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); entradas, ICMS por estado, modalidades e despesas do motor (`plano/contrato/motor_de_custo.md`, seções 2, 3.4, 3.5 e 3.6); função de borda `calcular-custo` (`plano/contrato/integracoes.md`); tabelas `rota_logistica`, `tarifa_local`, `tipo_conteiner`, `icms_uf`, `beneficio_fiscal_uf`, `regime_tributario` e `custo_categoria` (`plano/contrato/dados_02_referencia.md`); tabelas `parceiro_tabela_preco`, `trading_contrato` e `empresa` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/simulador/components/formulario/BlocoRota.tsx`, `src/features/simulador/components/formulario/BlocoModalidade.tsx`, `src/features/simulador/components/formulario/BlocoDespesas.tsx`, `src/features/simulador/components/formulario/BlocoDataReferencia.tsx`, `src/features/simulador/components/FormularioSimulacao.tsx`, `src/features/simulador/lib/ocupacao.ts`, `src/features/simulador/lib/preencherDespesas.ts`, `src/features/simulador/lib/montarCenario.ts`, `src/features/simulador/hooks/useCalcularCusto.ts`, `src/features/simulador/__tests__/FormularioSimulacao.test.tsx`, `src/features/simulador/__tests__/libSimulador.test.ts`

**Correções das simulações (valem sobre o texto abaixo)**
- A data de referência nasce com a data prevista do registro da declaração. Cada valor tem a sua moeda; preço CIF pede o frete real. Quantidade zero é recusada; peso líquido é obrigatório com direito por quilo. Guarde tudo em `entradas`.

**O que fazer**
1. `BlocoRota` (bloco 3): modal (`maritimo_fcl`, `maritimo_lcl`, `aereo` ou `courier`), origem e destino (seletor de local da E306), tipo e quantidade de contêiner no FCL, frete internacional, seguro internacional e despesas no exterior até o destino, na moeda da simulação. Mostre o trânsito de `rota_logistica` (mínimo, típico, máximo e `conferido_em`).
2. `ocupacao.ts`: função pura que soma peso e volume dos itens e devolve, por contêiner, a ocupação em volume (contra `volume_util_m3`) e em peso (contra `carga_max_kg`). O bloco mostra as duas barras; abaixo de 70% sugere avaliar carga fracionada; acima de 100% avisa que não cabe.
3. Incoterm com `frete_por_conta = 'vendedor'` zera e trava o frete; com `seguro_por_conta = 'vendedor'`, zera e trava o seguro. Nos outros casos o seguro pode ficar vazio: o motor estima pelo parâmetro e avisa.
4. No mesmo bloco, o calendário: data do pedido, percentual de sinal, prazo de produção, trânsito (da rota) e despacho (padrão: `sla_dias` da etapa `despacho` em `kanban_etapa`), todos editáveis.
5. `BlocoModalidade` (bloco 4): empresa; modalidade (`direta`, `conta_e_ordem` ou `encomenda`), com o quadro comparativo de `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1; contrato de trading vigente, quando a modalidade não é direta; estado de desembaraço (padrão: o do porto de destino); estado de destino (padrão: `estado_sede` de `configuracao_sistema`; se a chave estiver vazia, o estado da empresa); benefício fiscal (`beneficio_fiscal_uf` ativo e vigente). Ao lado do estado do importador de registro, mostre a alíquota interna e o FCP vigentes de `icms_uf`.
6. `BlocoDespesas` (bloco 5): a lista padrão da seção 3.6 do motor, uma linha por despesa: categoria (`custo_categoria`), valor, moeda, base de rateio, "entra na base do ICMS" e "recuperável". `preencherDespesas.ts` preenche o que tiver tabela: `tarifa_local` vigente do destino (capatazia, armazenagem, escaneamento e liberação) e `parceiro_tabela_preco` vigente do despachante, da transportadora e da trading escolhidos no bloco. Cada linha mostra de onde veio o valor e a data de conferência. Tudo é editável.
7. `BlocoDataReferencia` (bloco 6): data (padrão hoje; botão "usar a data prevista do registro" = pedido + produção + trânsito), o regime de `regime_tributario` que vale na data e as opções do motor: "CBS e IBS na base do ICMS" (padrão desligado), IPI residual por item e agrupar adições (padrão ligado).
8. `montarCenario.ts`: converte o formulário no corpo completo do cenário, com os tipos de entrada exportados por `packages/motor-custo` e no formato de `supabase/functions/calcular-custo/schema.ts`.
9. Botão "Calcular" (`useCalcularCusto`): valida, chama `calcular-custo` e navega para `/simulador/<id devolvido>`. Erro 422 marca os campos listados em `fields`; outro erro mostra a mensagem e o `requestId`.
10. Escreva os testes das três funções de `lib/` e do fluxo do formulário.

**Detalhes que não podem faltar**
- Texto fixo no bloco 4: "O porto não define o ICMS. Na importação direta o ICMS é do estado da empresa em qualquer porto; na conta e ordem, do estado do adquirente; na encomenda, do estado da trading." (`plano/contrato/motor_de_custo.md`, seção 3.4).
- O benefício só fica habilitado quando o importador de registro está no estado do benefício: empresa do próprio estado na direta, ou trading do estado na encomenda. Na conta e ordem, mostre "Incentivo do estado da trading não vale na conta e ordem." Com benefício escolhido, mostre `requisitos_md` e `riscos_md`.
- Empresa com regime `simples_nacional` e benefício escolhido: aviso de que o regime estadual pode não se aplicar (`pesquisa/05_portos_estados_incentivos.md`, seção 7, variável 1).
- Quando o regime da data de referência é diferente do regime de hoje, aviso em destaque, montado com as datas de `regime_tributario`: "A data cai em outro regime tributário: até <fim do regime anterior> valem PIS, COFINS e IPI; a partir de <início do seguinte>, CBS e IBS." Com a carga da E211, as datas são 28/02/2027 e 01/03/2027.
- Despesa sem tabela fica vazia, com o texto "sem tabela: informe o valor". Nunca preencher com número de exemplo.
- "Entra na base do ICMS" nasce desligado, com a dica "confirme com o contador".
- Armazenagem por percentual do CIF: para os dias informados, some por período `max(CIF em reais × valor ÷ 100, minimo)`, na ordem de `ordem_periodo`.
- Cada despesa vai no corpo com `categoria`, `valor`, `moeda`, `base_rateio`, `entra_na_base_icms` e `recuperavel`.

**Pronto quando**
- [ ] Os seis blocos aparecem na ordem do contrato: itens, condições, rota e modal, modalidade e estados, despesas e data de referência.
- [ ] Escolher o contêiner mostra a ocupação em volume e em peso.
- [ ] Incoterm CIF zera e trava frete e seguro.
- [ ] Despesas com tabela vêm preenchidas com a origem ao lado; as sem tabela ficam vazias.
- [ ] Data de referência em outro regime mostra o aviso com as duas datas.
- [ ] Benefício fiscal fica desabilitado na conta e ordem com trading de outro estado.
- [ ] "Calcular" grava pela função e abre `/simulador/<id>`.
- [ ] `ocupacao.ts`, `preencherDespesas.ts` e `montarCenario.ts` têm teste.

**Como verificar**
`npm run test -- src/features/simulador/__tests__` verde. Roteiro, como comprador: preencher uma simulação de um item, FOB, marítimo FCL, importação direta, e calcular. Conferência: `select status, versao_motor, custo_total_brl is not null from simulacao_custo order by created_at desc limit 1;` devolve `calculada | <versão> | t`, e `select count(*) from simulacao_item where simulacao_id = '<id>';` devolve `1`. Trocar a data de referência para o dia seguinte ao fim do regime atual: aparece o aviso de regime.

**Não fazer**
- Não escrever fórmula de tributo na tela: o cálculo é do motor, pela função `calcular-custo`.
- Não inventar valor padrão de despesa, de frete ou de seguro.
- Não criar a tela de resultado: é da E426.
- Não ler alíquota de ICMS para calcular: `icms_uf` aparece só como informação do estado escolhido.

### E426 — Criar o resultado da simulação: resumo, cascata e tributos
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E051, E156, E157, E192, E233, E234, E283, E301, E303, E314, E345, E406, E425
- **Contrato:** tela `/simulador/:id` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); saída do motor e tributos recuperáveis (`plano/contrato/motor_de_custo.md`, seções 3.7 e 4); tabela `simulacao_custo` e domínio `status_simulacao` (`plano/contrato/dados_09_financeiro_custos.md`); funções de borda `calcular-custo` e `gerar-pdf` (`plano/contrato/integracoes.md`); função `usuario_pode_exportar` (`plano/contrato/dados_11_visoes_e_funcoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/simulador/SimulacaoResultado.tsx`, `src/features/simulador/components/ResumoCusto.tsx`, `src/features/simulador/components/CascataDeCusto.tsx`, `src/features/simulador/components/TabelaTributos.tsx`, `src/features/simulador/hooks/useSimulacao.ts`, `src/features/simulador/hooks/useAcoesSimulacao.ts`, `src/locales/pt/simulador.json`, `src/features/simulador/__tests__/ResultadoSimulacao.test.tsx`

**O que fazer**
1. `useSimulacao(id)`: lê `simulacao_custo` com empresa, incoterm, locais, estados, benefício e regime, e os `simulacao_item`.
2. Cabeçalho: código, nome, status, regime, data de referência, versão do motor, modalidade e rota. Logo abaixo, o aviso fixo: "Estimativa para decisão de compra. O valor devido é o da declaração registrada pelo despachante."
3. `ResumoCusto`: desembolso total, tributos recuperáveis, custo líquido total, custo por unidade e custo líquido por unidade (com um item só; com vários, a ligação "ver por item"), fator de nacionalização e prazo total em dias. Os números vêm de `totais`, `custo_total_brl`, `fator_nacionalizacao` e `prazo_total_dias`.
4. `CascataDeCusto`: gráfico em cascata, do preço na origem ao custo no estoque, nesta ordem: mercadoria, frete, seguro, valor aduaneiro (subtotal), II, IPI, PIS e COFINS ou CBS e IBS, Imposto Seletivo, antidumping, Taxa Siscomex, AFRMM, ICMS e FCP, despesas, taxa da trading, ganho fiscal repassado (negativo), desembolso (subtotal), recuperáveis (negativo) e custo líquido. Só desenhe barra com valor diferente de zero.
5. `TabelaTributos`: uma linha por tributo e taxa do regime, com base de cálculo, alíquota, valor, se é recuperável para o regime da empresa e a base legal de `tributo`. Rodapé com o total de tributos e taxas.
6. Ações (`useAcoesSimulacao`): "Duplicar com outro cenário" (`/simulador/nova?duplicar=<id>`); "Aprovar" (`status = 'aprovada'`, com confirmação); "Abrir cotação" (vai para `/cotacoes/nova`, com o parâmetro que a E406 definiu); "Abrir processo" (só com status `aprovada`; vai para `/processos/novo?simulacao=<id>`, caminho da E345); "Recalcular" (chama `calcular-custo` com `{ simulacao_id }`).
7. "Exportar em PDF": o botão só é desenhado quando `usuario_pode_exportar('/simulador/:id')` devolve verdadeiro. Chama `gerar-pdf` com `{ tipo: 'simulacao', id }` e abre o endereço devolvido.
8. Organize a página em seções, com a seção aberta na URL (`?secao=resumo|cascata|tributos`). A E427 acrescenta as outras. Escreva o teste.

**Detalhes que não podem faltar**
- Mostre sempre os dois custos: desembolso e custo líquido (seção 3.7 do motor).
- Simulação com trading ou com benefício fiscal leva a faixa: "Modelo de comparação, não apuração fiscal: validar com o contador antes de decidir."
- Status `rascunho`: sem resultado. Mostre "Simulação ainda não calculada" e o botão "Calcular".
- "Recalcular" some em `aprovada` e em `virou_processo`: resultado aprovado não muda.
- Com `processo_id` preenchido, mostre a ligação para o processo no lugar de "Abrir processo".
- As chaves de `totais` são as da seção 4 de `plano/contrato/motor_de_custo.md`; use os tipos exportados por `packages/motor-custo`.
- `assistente` e `viewer` não leem simulação (G20): estado sem permissão.
- Id inexistente: "Simulação não encontrada", com ligação para a lista.

**Pronto quando**
- [ ] O resumo mostra desembolso, recuperáveis e custo líquido lado a lado.
- [ ] A cascata termina no custo líquido e não desenha barra zerada.
- [ ] A tabela de tributos muda conforme o regime: PIS e COFINS no anterior à reforma; CBS e IBS na transição.
- [ ] "Abrir processo" só aparece em simulação aprovada e leva o id na URL.
- [ ] Sem exceção de exportação, o botão "Exportar em PDF" não existe na tela.
- [ ] Simulação com trading mostra a faixa de validar com o contador.
- [ ] O teste cobre os dois regimes, o status `rascunho` e o estado de erro.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/ResultadoSimulacao.test.tsx` verde. Roteiro, como comprador: abrir a simulação criada na E425. O desembolso da tela é igual a `select totais->>'desembolso_total' from simulacao_custo where id = '<id>';`. Aprovar e conferir: `select status from simulacao_custo where id = '<id>';` devolve `aprovada`.

**Não fazer**
- Não somar nem recalcular tributo na tela: os números são os gravados pelo motor.
- Não criar a tabela por item, a memória, o calendário e os avisos: são da E427.
- Não gerar PDF no navegador.

### E427 — Completar o resultado: por item, memória de cálculo, desembolso e avisos
- **Fase:** F25 · **Tipo:** front
- **Depende de:** E233, E370, E426
- **Contrato:** componentes `TabelaPorItem`, `MemoriaDeCalculo`, `CalendarioDesembolso` e `ListaAvisos` da tela `/simulador/:id` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); `plano/contrato/motor_de_custo.md`, seções 1 (item 4), 3.8, 3.9 e 3.10; tabela `simulacao_item` e colunas `memoria`, `desembolso_caixa` e `avisos` de `simulacao_custo` (`plano/contrato/dados_09_financeiro_custos.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/simulador/components/TabelaPorItem.tsx`, `src/features/simulador/components/CalendarioDesembolso.tsx`, `src/features/simulador/components/ListaAvisos.tsx`, `src/features/custos/components/MemoriaDeCalculo.tsx` (criado na E370), `src/pages/simulador/SimulacaoResultado.tsx`, `src/features/simulador/__tests__/ResultadoDetalhes.test.tsx`

**O que fazer**
1. `TabelaPorItem` (lê `simulacao_item`): descrição, NCM, quantidade, preço unitário, valor aduaneiro, cada tributo do regime, despesas rateadas, custo total, custo por unidade, custo líquido por unidade, preço nacional de referência, economia, preço de venda sugerido e margem. Esconda as colunas de tributo que o regime não tem.
2. No cabeçalho das colunas, a fórmula em dica: economia = (preço nacional − custo líquido por unidade) ÷ preço nacional; margem = (preço de venda − custo líquido por unidade) ÷ preço de venda (seção 3.8 do motor).
3. `MemoriaDeCalculo`: use o componente da E370, sem criar outro. Ele recebe só `memoria` e não busca dados; passe `simulacao_custo.memoria`. Cada linha mostra descrição, fórmula escrita, valores usados, resultado, parâmetro de origem com a vigência e a base legal.
4. O componente já tem busca e recolhe por bloco. Acrescente o filtro por tributo, por propriedade opcional, sem mudar o uso na aba Custos do processo.
5. `CalendarioDesembolso` (lê `desembolso_caixa`): linha do tempo e tabela com data, descrição e valor, mais o acumulado. A ordem esperada: sinal na data do pedido; saldo na cópia do conhecimento; frete e seguro no embarque; tributos e Taxa Siscomex no registro; ICMS no desembaraço; despesas de destino e transporte na retirada.
6. `ListaAvisos` (lê `avisos`): um cartão por aviso, com gravidade e a ligação para agir: exigência de órgão e antidumping (`/ferramentas/ncm?codigo=<ncm>`); Radar (`/financeiro/radar`); parâmetro sem conferência (`/cadastros/fiscal`); ocupação do contêiner (`/ferramentas/cubagem`); regime diferente do atual; opção "CBS e IBS na base do ICMS" que muda o resultado em mais de 1%; seguro estimado; benefício com risco.
7. Acrescente as seções à página (`?secao=itens|memoria|desembolso|avisos`) e, no topo do resumo, o contador de avisos com ligação para a seção.
8. Escreva o teste.

**Detalhes que não podem faltar**
- Economia negativa aparece em vermelho, com o texto "importar sai mais caro que comprar no Brasil".
- Item sem preço nacional ou sem preço de venda mostra "—", não zero.
- Aviso de benefício com risco traz o texto de `beneficio_fiscal_uf.riscos_md` e a frase "validar com o contador antes de decidir".
- Linha da memória sem base legal aparece marcada "sem base legal cadastrada".
- Os tipos de aviso e as chaves de cada linha da memória são os exportados por `packages/motor-custo`: não redigite.
- O calendário mostra o maior valor acumulado ("pico de caixa") e a taxa de câmbio usada.
- Vazio de avisos: "Nenhum aviso para esta simulação."

**Pronto quando**
- [ ] A tabela por item mostra custo por unidade, custo líquido, economia e margem.
- [ ] A memória lista cada passo com fórmula, valores e base legal.
- [ ] A busca na memória acha uma linha pelo nome do tributo.
- [ ] O calendário mostra as saídas em ordem de data, com acumulado e pico.
- [ ] Cada aviso tem ligação para a tela onde se resolve.
- [ ] A aba Custos do processo continua funcionando com o mesmo `MemoriaDeCalculo`.
- [ ] O teste cobre item sem preço nacional, memória sem base legal e lista de avisos vazia.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/ResultadoDetalhes.test.tsx src/features/custos` verde. Roteiro, como comprador: abrir uma simulação com data de referência no regime seguinte ao atual; a seção de avisos mostra o aviso de regime. Conferência: `select memoria <> '{}'::jsonb and memoria <> '[]'::jsonb as tem_memoria, jsonb_array_length(avisos) as avisos, jsonb_array_length(desembolso_caixa) as desembolsos from simulacao_custo where id = '<id>';` devolve `t` e os mesmos números de avisos e de desembolsos que a tela mostra.

**Não fazer**
- Não criar outro componente de memória de cálculo.
- Não reordenar nem agrupar desembolsos de um jeito que mude as datas devolvidas pelo motor.
- Não esconder aviso: todo aviso devolvido aparece.

### E428 — Criar o comparador de cenários: gerador
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E033, E058, E067, E155, E156, E234, E301, E303, E424, E426
- **Contrato:** tela `/simulador/comparar/:id` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabela `simulacao_comparacao` e domínio `tipo_cenario` (`plano/contrato/dados_09_financeiro_custos.md`); função de borda `comparar-cenarios` (`plano/contrato/integracoes.md`); `plano/contrato/motor_de_custo.md`, seções 3.4 e 3.5; `pesquisa/05_portos_estados_incentivos.md`, seção 7; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/simulador/CompararCenarios.tsx`, `src/features/simulador/components/GeradorDeCenarios.tsx`, `src/features/simulador/hooks/useComparacao.ts`, `src/features/simulador/hooks/useGerarCenarios.ts`, `src/features/simulador/schemas/gerarCenarios.ts`, `src/features/simulador/__tests__/GeradorDeCenarios.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- A margem de empate é `margem_erro_cenarios_pct`. A escolha é gravada por `registrar_decisao`. Variando mais de uma dimensão, `tipo` guarda a principal.

**O que fazer**
1. Rota aberta a todos, com o estado sem permissão para `assistente` e `viewer`, como na E424.
2. `useComparacao(id)`: lê `simulacao_comparacao` e as `simulacao_custo` com `comparacao_id = id`.
3. Cabeçalho: código, nome, tipo, critério e, se houver, quem decidiu e quando.
4. `GeradorDeCenarios`: escolhe a simulação base, entre as da comparação, e o que variar: porto e estado, modalidade, modal, incoterm, quantidade, câmbio ou data. A primeira dimensão escolhida grava em `tipo`; aceita uma segunda.
5. Valores por dimensão: porto e estado (portos de `local_logistico` e, quando houver, o benefício de `beneficio_fiscal_uf`); modalidade (direta, conta e ordem e encomenda, com o `trading_contrato`); modal; incoterm; quantidade (lista de quantidades); câmbio (lista de taxas); data (lista de datas de referência).
6. O cenário de referência aparece como primeira linha, fixa e sem botão de remover: importação direta, desembaraço no estado da sede (`estado_sede` de `configuracao_sistema`), sem trading e sem benefício de outro estado.
7. Campos da comparação: nome, descrição e critério (`menor_custo`, `menor_prazo`, `menor_caixa` ou `equilibrado`).
8. "Gerar cenários" (`useGerarCenarios`): chama `comparar-cenarios` no formato do `schema.ts` da função (E234), mostra o andamento e, ao terminar, recarrega a comparação. Abaixo, a lista simples dos cenários gerados, com ligação para cada resultado (`/simulador/:id`).
9. Escreva o teste.

**Detalhes que não podem faltar**
- Texto fixo no topo do gerador: "O porto não define o ICMS. Na importação direta o ICMS é do estado da empresa em qualquer porto: escolhe-se o porto por custo total e prazo."
- Limite de oito cenários por comparação, contando o de referência. Acima disso o botão trava, com o motivo escrito.
- Avisos ao montar: benefício fiscal com conta e ordem ("o ICMS é do estado do adquirente"); benefício sem estabelecimento no estado e sem trading por encomenda; empresa do Simples Nacional com regime estadual.
- Volume da simulação base abaixo de 10 m³: sugestão de comparar carga fracionada e aéreo (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.2).
- Se a função já inclui o cenário de referência por conta própria, não o envie de novo.
- Com `estado_sede` vazio em `configuracao_sistema`, o cenário de referência não tem estado: trave "Gerar cenários" com o motivo "Informe o estado da sede em Configurações > Sistema".
- Erro da função mantém o que estava na tela e mostra a mensagem com o `requestId`. Comparação inexistente mostra o estado vazio, com ligação para `/simulador`.
- O gerador não calcula nada: toda variação é calculada pela função, com o mesmo motor.

**Pronto quando**
- [ ] O cenário de referência aparece primeiro e não pode ser removido.
- [ ] Escolher "porto e estado" e dois portos gera dois cenários além do de referência.
- [ ] Com oito cenários, "Gerar cenários" fica travado, com o motivo.
- [ ] Benefício fiscal com conta e ordem mostra o aviso do ICMS do adquirente.
- [ ] Depois de gerar, cada cenário tem ligação para o próprio resultado.
- [ ] O teste cobre o gerador, o limite, o erro da função e a comparação inexistente.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/GeradorDeCenarios.test.tsx` verde. Roteiro, como comprador: em `/simulador`, marcar uma simulação e clicar em comparar; no gerador, variar porto e estado com dois portos e gerar. Conferência: `select count(*) from simulacao_custo where comparacao_id = '<id>';` devolve 3 ou mais, e uma delas tem `modalidade = 'direta'` e `uf_desembaraco_id` igual ao estado da sede.

**Não fazer**
- Não criar a tabela lado a lado, o gráfico, a recomendação nem o registro de decisão: são da E429.
- Não duplicar simulação por `insert` na tela: quem cria cenário é `comparar-cenarios`.
- Não permitir comparação sem o cenário de referência.

### E429 — Completar o comparador: lado a lado, recomendação e decisão
- **Fase:** F25 · **Tipo:** front
- **Depende de:** E165, E168, E314, E428
- **Contrato:** componentes `TabelaCenariosLadoALado`, `GraficoComparativo`, `TextoRecomendacao` e `RegistrarDecisao` e regras da tela `/simulador/comparar/:id` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabela `simulacao_comparacao` (`plano/contrato/dados_09_financeiro_custos.md`); tabela `decisao_registro` (`plano/contrato/dados_10_conhecimento_riscos.md`); grupos G20 e G22 (`plano/contrato/permissoes.md`); `plano/contrato/motor_de_custo.md`, seção 3.5; `pesquisa/05_portos_estados_incentivos.md`, seção 7; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/simulador/components/TabelaCenariosLadoALado.tsx`, `src/features/simulador/components/GraficoComparativo.tsx`, `src/features/simulador/components/TextoRecomendacao.tsx`, `src/features/simulador/components/RegistrarDecisao.tsx`, `src/features/simulador/hooks/useRegistrarDecisao.ts`, `src/locales/pt/simulador.json`, `src/features/simulador/__tests__/ComparadorCenarios.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- A margem de empate é `margem_erro_cenarios_pct`. A escolha é gravada por `registrar_decisao`. Variando mais de uma dimensão, `tipo` guarda a principal.

**O que fazer**
1. `TabelaCenariosLadoALado`: uma coluna por cenário, a de referência primeiro e marcada. Linhas: modalidade; porto e estado de desembaraço; benefício; regime; desembolso total; custo líquido total; custo líquido por unidade; diferença contra a referência, em reais e em percentual; prazo total; ICMS pago no desembaraço; pico de caixa (o maior acumulado de `desembolso_caixa`); tributos recuperáveis; taxa da trading; ganho fiscal repassado; riscos (avisos do cenário e `riscos_md` do benefício).
2. Em cada linha, destaque o melhor valor conforme o `criterio` da comparação.
3. Campo "Margem de erro das premissas (%)", guardado na URL (`?margem=`). Com ele preenchido, diferença contra a referência menor que a margem recebe o selo "diferença dentro da margem de erro".
4. `GraficoComparativo`: barras empilhadas por cenário (mercadoria, frete e seguro, tributos federais, ICMS, despesas e trading), com um marcador no custo líquido.
5. `TextoRecomendacao`: mostra `recomendacao_md` e `riscos_md` da comparação e, abaixo, dois blocos fixos, "Riscos de decidir só pelo benefício fiscal" e "Árvore de decisão", com os textos de `pesquisa/05_portos_estados_incentivos.md`, seção 7. Fecha com a frase: "Validar com o contador antes de decidir."
6. `RegistrarDecisao` (`useRegistrarDecisao`): escolhe o cenário vencedor e pede a justificativa. Grava um `decisao_registro` (`tipo = 'fiscal'`, `titulo`, `contexto_md` com o código da comparação, `opcoes_md` com os cenários, `decisao_md` com a justificativa, `decidida_por` com o nome do usuário, `decidida_em` de hoje, `entidade_tipo = 'simulacao_comparacao'` e `entidade_id`) e, em seguida, `vencedora_id`, `decidida_por` e `decidida_em` na comparação.
7. Depois de decidida, a página mostra a faixa "Decidido por <nome> em <data>: <cenário>", com ligação para a decisão em `/conhecimento/decisoes`.
8. Escreva o teste.

**Detalhes que não podem faltar**
- Os riscos fixos, um por linha: autuação do estado de destino, com glosa de crédito; benefício em queda de 2029 a 2032 e extinto em 2033, sem compensação; suspensão do regime por atraso em fundo ou por falta de operação real; tributação federal do benefício; frete rodoviário, prazo e sobreestadia maiores que o imposto poupado; encomenda requalificada como conta e ordem se a empresa adiantar recursos.
- `RegistrarDecisao` aparece para `coordinator`, `diretor` e `admin`, que são os que gravam `decisao_registro` (G22). Os demais leem: "A decisão é registrada por coordenador, diretor ou administrador."
- Se a segunda gravação falhar, mostre o erro e o botão "Concluir registro", que repete só a atualização da comparação. Não crie outro `decisao_registro`.
- Nova decisão sobre comparação já decidida cria `decisao_registro` com `substitui_id` apontando para a anterior.
- Sem margem informada não há selo; a tela mostra a dica "Informe a margem de erro para destacar empates".
- Sem cenário de referência na comparação, a tabela mostra o aviso e esconde a linha de diferença.
- Justificativa de 20 caracteres ou mais. Sem botão de exportar.

**Pronto quando**
- [ ] O cenário de referência é a primeira coluna e as diferenças são calculadas contra ele.
- [ ] O melhor valor de cada linha fica destacado conforme o critério.
- [ ] Com margem de 2%, cenário 1,5% mais barato que a referência recebe o selo de margem de erro.
- [ ] Os dois blocos fixos e a frase do contador aparecem em toda comparação.
- [ ] Registrar a decisão grava `decisao_registro` e `vencedora_id`, e a faixa aparece.
- [ ] `buyer` e `finance` não veem o botão de registrar decisão.
- [ ] O teste cobre a tabela, o selo de margem, a decisão feita e a falha na segunda gravação.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/ComparadorCenarios.test.tsx` verde. Roteiro, como coordenador: abrir a comparação da E428, registrar a decisão. Conferência: `select c.vencedora_id is not null, d.codigo from simulacao_comparacao c join decisao_registro d on d.entidade_id = c.id and d.entidade_tipo = 'simulacao_comparacao' where c.id = '<id>';` devolve `t` e um código `DEC-`.

**Não fazer**
- Não escrever a recomendação na tela: o texto vem de `recomendacao_md`, gerado por `comparar-cenarios`.
- Não esconder o cenário de referência nem a frase de validar com o contador.
- Não tratar o comparador como apuração fiscal: é modelo de comparação.

### E430 — Criar a calculadora de contêiner
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E046, E068, E301, E303, E305, E306, E425
- **Contrato:** tela `/ferramentas/cubagem` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabela `tipo_conteiner` (`plano/contrato/dados_02_referencia.md`); tabela `produto`, colunas de embalagem (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); `pesquisa/05_portos_estados_incentivos.md`, seções 5 e 6; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/ferramentas/cubagem/Cubagem.tsx`, `src/features/simulador/components/ferramentas/FormularioCaixas.tsx`, `src/features/simulador/components/ferramentas/ResultadoPorConteiner.tsx`, `src/features/simulador/components/ferramentas/ComparativoLCLxFCL.tsx`, `src/features/simulador/lib/ocupacao.ts`, `src/features/simulador/lib/cubagem.ts`, `src/locales/pt/simulador.json`, `src/features/simulador/__tests__/Cubagem.test.tsx`

**O que fazer**
1. Rota aberta a todos os papéis.
2. `cubagem.ts`: funções puras. `calcularCarga(linhas)` devolve, por linha e no total: caixas = quantidade ÷ unidades por caixa, arredondado para cima; volume = comprimento × largura × altura ÷ 1.000.000 × caixas (m³); peso = caixas × peso bruto da caixa. `pesoTaxavelAereo(volumeM3, pesoKg)` devolve o maior entre o peso real e o volumétrico (cm³ ÷ 6.000).
3. `FormularioCaixas`: linhas com produto (opcional; preenche embalagem pelo cadastro), descrição, quantidade de unidades, unidades por caixa, comprimento, largura e altura da caixa (cm) e peso bruto da caixa (kg). Campo opcional "folga de arrumação (%)", padrão zero.
4. `ResultadoPorConteiner`: para cada linha de `tipo_conteiner` com `volume_util_m3`, use `ocupacao.ts` (E425) e mostre ocupação em volume e em peso, qual limite estoura primeiro, quantos contêineres são precisos, quanto sobra em m³ e em kg e, com uma linha só, quantas caixas cabem em um contêiner.
5. Recomendação: o menor tipo em que as duas ocupações ficam em 100% ou menos. Abaixo de 70% de ocupação, mostre "avaliar carga fracionada".
6. `ComparativoLCLxFCL`: campos de frete do contêiner cheio, taxas de destino do contêiner cheio, frete da carga fracionada por m³ e taxas de destino da fracionada. Resultado: custo de cada opção para o volume informado e o ponto de equilíbrio em m³ = custo total do contêiner ÷ custo total da fracionada por m³.
7. Para o modal aéreo, mostre o peso taxável de `pesoTaxavelAereo`.
8. Escreva os testes de `cubagem.ts` e da tela.

**Detalhes que não podem faltar**
- As medidas úteis vêm de `tipo_conteiner`; nenhum volume ou peso de contêiner fica no código.
- A tela não grava nada. O que foi digitado fica em `sessionStorage`.
- Texto de apoio do comparativo: "Abaixo de 8 a 10 m³, compare carga fracionada e aéreo." e "Na carga fracionada, erro de documento de outro embarcador segura o lote inteiro." (`pesquisa/05_portos_estados_incentivos.md`, seções 2 e 6). São referências de mercado: marque como indicativas.
- Sem frete informado, o comparativo mostra só os volumes e pede os valores; não sugira preço de frete.
- Medidas e pesos maiores que zero; unidades por caixa inteiro e maior que zero.
- Carga que estoura o peso antes do volume leva o aviso "limite de peso atingido antes do volume".
- Funciona em 360 px: os resultados viram cartões empilhados.

**Pronto quando**
- [ ] Informar caixas e quantidades mostra a ocupação por tipo de contêiner, em volume e em peso.
- [ ] O resultado diz qual limite estoura primeiro.
- [ ] Escolher um produto preenche as medidas da caixa.
- [ ] O comparativo mostra o custo das duas opções e o ponto de equilíbrio.
- [ ] `cubagem.ts` tem teste de arredondamento de caixas, de volume e de peso taxável aéreo.
- [ ] Nenhuma requisição de gravação sai da tela.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/Cubagem.test.tsx` verde. Roteiro, com qualquer papel: abrir `/ferramentas/cubagem`; informar 1.000 unidades, 20 por caixa, caixa de 60 × 40 × 50 cm e 12 kg: 50 caixas, 6,000 m³ e 600 kg. A ocupação de cada tipo é 6 ÷ `volume_util_m3` da linha em `select codigo, volume_util_m3, carga_max_kg from tipo_conteiner;`.

**Não fazer**
- Não desenhar arrumação de caixas em três dimensões: a conta é por volume e por peso.
- Não buscar frete em `cotacao_frete`: a ferramenta é aberta a papéis que não leem essa tabela.
- Não duplicar a função de ocupação criada na E425.

### E431 — Criar o planejador de prazos
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E047, E049, E109, E196, E301, E303, E305, E306
- **Contrato:** tela `/ferramentas/prazos` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `rota_logistica` e `feriado` (`plano/contrato/dados_02_referencia.md`); visão `vw_lead_time_etapa` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `kanban_etapa` (`plano/contrato/dados_06_processo.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/ferramentas/prazos/Prazos.tsx`, `src/features/simulador/components/ferramentas/LinhaDoTempoReversa.tsx`, `src/features/simulador/components/ferramentas/AvisoFeriados.tsx`, `src/features/simulador/components/ferramentas/FolgaDeSeguranca.tsx`, `src/features/simulador/hooks/usePrazosBase.ts`, `src/features/simulador/lib/prazos.ts`, `src/features/simulador/__tests__/PlanejadorPrazos.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Dias de fábrica parada não contam como produção e aparecem como trecho próprio. "Usar no processo" grava `data_necessidade` e `data_limite_pedido`.

**O que fazer**
1. Rota aberta a todos os papéis. Entradas na URL: `modo` (`necessidade` ou `pedido`), `data`, `origem`, `destino`, `modal`, `producao` (dias) e `folga` (dias).
2. `usePrazosBase(origem, destino, modal)`: lê o trânsito em `rota_logistica` (mínimo, típico e máximo) e a duração de cada etapa. A duração vem de `vw_lead_time_etapa` (mediana); etapa sem histórico usa `sla_dias` de `kanban_etapa`. Mostre de onde veio cada número.
3. `prazos.ts`: funções puras. `planejarDeTrasParaFrente(dataNecessidade, duracoes, paradas, folga)` devolve início e fim de cada etapa, andando da data de necessidade para trás: recebimento, transporte, liberação, despacho, chegada, trânsito, embarque, inspeção, produção, sinal e pedido. `planejarParaFrente(dataPedido, ...)` faz o caminho inverso e devolve a chegada no estoque, com a faixa pelo trânsito mínimo e máximo.
4. `LinhaDoTempoReversa`: uma barra por etapa, com datas de início e fim, e os dias de cada etapa editáveis na própria barra. Em destaque: "Faça o pedido até <data>" e, antes dela, "Comece a cotar até <data>" (duração das etapas de cotação e de pedido).
5. `AvisoFeriados`: lê `feriado` do país de origem e do Brasil no intervalo planejado. Parada de fábrica ou feriado que cai na produção ou no embarque gera aviso com o nome, as datas e o `impacto_md`. Caixa "somar a parada ao prazo de produção", ligada por padrão.
6. `FolgaDeSeguranca`: campo de dias de folga. Sugestão inicial: trânsito máximo menos trânsito típico da rota. Rota com transbordo mostra a dica de que o transbordo aumenta a variação.
7. Resumo: no modo `necessidade`, "Para ter a mercadoria em <data>, faça o pedido até <data>"; no modo `pedido`, "Chegada no estoque entre <data> e <data>". Botão "Levar para o plano de importação" (`/planejamento?data_necessidade=<data>`).
8. Escreva os testes de `prazos.ts` e da tela.

**Detalhes que não podem faltar**
- Nenhuma duração e nenhum feriado fica no código: tudo vem de `rota_logistica`, `vw_lead_time_etapa`, `kanban_etapa` e `feriado`.
- Rota sem linha em `rota_logistica`: o campo de trânsito fica vazio, com "sem rota cadastrada: informe os dias", e a ligação para `/cadastros/locais`.
- Parada de fábrica (`tipo = 'parada_fabrica'`) soma só os dias que caem dentro da produção.
- Data limite do pedido no passado: aviso "A data de necessidade não é mais atingível por este modal", com a sugestão de simular o aéreo.
- Rota com `conferido_em` vazio ou antigo segue a regra 9 do topo deste arquivo.
- A tela não grava nada.
- As etapas do planejador são as de `kanban_etapa` ativas; etapa que não se aplica ao modal (`aplica_modais`) fica fora.

**Pronto quando**
- [ ] No modo `necessidade`, a tela mostra a data limite do pedido.
- [ ] No modo `pedido`, a tela mostra a faixa de chegada.
- [ ] Produção que cruza uma parada de fábrica mostra o aviso e soma os dias.
- [ ] Mudar os dias de uma etapa recalcula as datas das anteriores.
- [ ] As entradas ficam na URL e o endereço copiado abre o mesmo plano.
- [ ] `prazos.ts` tem teste dos dois sentidos, com e sem parada, e de data limite no passado.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/PlanejadorPrazos.test.tsx` verde. Roteiro, com qualquer papel: abrir `/ferramentas/prazos`, escolher uma rota da carga E210 e uma data de necessidade logo depois da maior parada de fábrica em `select nome, data_inicio, data_fim from feriado where tipo = 'parada_fabrica' order by data_inicio;`. A tela mostra o aviso com o nome da parada e a data limite do pedido recua pelos dias da parada.

**Não fazer**
- Não gravar o plano: quem guarda item planejado é a tela `/planejamento` (E434).
- Não calcular dia útil por conta própria: use só as datas de `feriado`.
- Não fixar "30 dias de trânsito" nem outro número de exemplo.

### E432 — Criar o verificador de NCM
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E050, E052, E056, E057, E104, E275, E301, E303, E387, E424
- **Contrato:** tela `/ferramentas/ncm` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `ncm`, `ncm_aliquota`, `ncm_exigencia` e `medida_defesa_comercial` (`plano/contrato/dados_02_referencia.md`); tabela `preco_referencia_ncm` (`plano/contrato/dados_04_inteligencia.md`); função de borda `ia-sugerir-ncm` (`plano/contrato/integracoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/ferramentas/ncm/VerificadorNcm.tsx`, `src/features/cadastros/components/ncm/FichaNCM.tsx`, `src/features/cadastros/components/ncm/SugestaoDeNCM.tsx`, `src/components/BuscaNCM.tsx` (criado na E387), `src/features/cadastros/hooks/useNcm.ts`, `src/features/cadastros/hooks/useSugerirNcm.ts`, `src/locales/pt/cadastros.json`, `src/features/cadastros/__tests__/VerificadorNCM.test.tsx`

**O que fazer**
1. Rota aberta a todos os papéis. O código escolhido fica na URL (`?codigo=<8 dígitos>&data=<AAAA-MM-DD>`).
2. `BuscaNCM`: use o componente da E387 (`src/components/BuscaNCM.tsx`), sem criar outro. Ele busca por código ou por descrição e devolve o código de 8 dígitos.
3. `FichaNCM`, com as propriedades `ncmCodigo`, `dataReferencia` e `modo` (`leitura` ou `edicao`; a edição é ligada na E441). Dados pelo `useNcmTratamento` da E424.
4. Seção "Identificação": código no formato `0000.00.00`, descrição, capítulo, posição, subposição, unidade estatística, vigência e se está ativo.
5. Seção "Alíquotas": por tributo, a alíquota vigente na data, com tipo, `ex_codigo`, vigência, fonte e conferência; abaixo, o histórico das vigências anteriores. Mostre o regime de `regime_tributario` que vale na data.
6. Seção "Exigências de órgãos": órgão, tipo, descrição, condição, momento, prazo e custo típicos, se bloqueia o embarque e a base legal. Seção "Antidumping e defesa comercial": tipo, país, produto, direito e unidade, exceções por exportador, ato e vigência.
7. Seção "Preço médio de mercado": de `preco_referencia_ncm`, os últimos 12 meses por país de origem (preço médio por quilo e por unidade), com ligação para `/inteligencia/precos?ncm=<código>`.
8. `SugestaoDeNCM` (`useSugerirNcm`): campos descrição (de 10 a 2.000 caracteres), material e uso; chama `ia-sugerir-ncm` e mostra até três sugestões, com justificativa, confiança e códigos descartados. Clicar em uma sugestão abre a ficha.
9. Botão "Simular custo com este NCM" (`/simulador/nova?ncm=<código>`). Escreva o teste.

**Detalhes que não podem faltar**
- A sugestão mostra sempre o aviso devolvido pela função: "Sugestão. Valide a classificação com o despachante antes de usar."
- Resposta 503 com `IA_NAO_CONFIGURADA`: o bloco de sugestão mostra "Sugestão por IA não configurada"; a busca e a ficha seguem funcionando. Resposta 429: "Limite de sugestões atingido. Tente mais tarde."
- NCM sem exigência: "Nenhuma exigência cadastrada para este código. Confirme com o despachante." Sem medida de defesa: "Nenhuma medida de defesa comercial cadastrada."
- Texto fixo da ficha: "A classificação fiscal é responsabilidade do importador." e, em dica, os riscos da etapa Despacho de `plano/05_MANUAL_DA_IMPORTACAO.md`.
- A sugestão só roda ao clicar no botão; não dispare a cada tecla.
- `preco_referencia_ncm` usa `ncm_codigo` em texto: consulte pelo código de 8 dígitos.
- Código inexistente na URL: "NCM não encontrado", com a busca aberta.

**Pronto quando**
- [ ] Buscar por descrição e escolher um código abre a ficha e grava o código na URL.
- [ ] A ficha mostra alíquotas vigentes, histórico, exigências, medidas e preço médio.
- [ ] Mudar a data de referência muda as alíquotas mostradas.
- [ ] A sugestão por IA mostra o aviso e abre a ficha ao clicar.
- [ ] Sem IA configurada, a tela continua utilizável.
- [ ] O teste cobre a ficha completa, o NCM sem exigência, a IA não configurada e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/VerificadorNCM.test.tsx` verde. Roteiro, com qualquer papel: abrir `/ferramentas/ncm`, buscar um NCM da carga E213 que tenha medida de defesa comercial; a ficha lista a medida com país e ato. Conferência: `select tipo, valor, unidade, ato_normativo from medida_defesa_comercial where '<código>' like ncm_prefixo || '%' and ativo;` devolve as mesmas linhas.

**Não fazer**
- Não gravar NCM em produto nem criar parecer de classificação: é da ficha do produto (E440).
- Não editar alíquota aqui: é da E441.
- Não mostrar alíquota vinda da IA: alíquota só de `ncm_aliquota`.

### E433 — Criar a tabela de amostragem e o comparador de incoterms
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E043, E161, E190, E301, E303, E411
- **Contrato:** telas `/ferramentas/aql` e `/ferramentas/incoterms` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); função `tamanho_amostra_aql` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `incoterm` (`plano/contrato/dados_02_referencia.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, etapas Pedido e Inspeção; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/ferramentas/aql/Aql.tsx`, `src/pages/ferramentas/incoterms/Incoterms.tsx`, o `CalculadoraAQL` criado na E411, `src/features/simulador/components/ferramentas/ExplicacaoAQL.tsx`, `src/features/simulador/components/ferramentas/MatrizResponsabilidades.tsx`, `src/features/simulador/components/ferramentas/RecomendacaoIncoterm.tsx`, `src/features/simulador/hooks/useIncoterms.ts`, `src/locales/pt/simulador.json`, `src/features/simulador/__tests__/AqlEIncoterms.test.tsx`

**O que fazer**
1. As duas rotas são abertas a todos os papéis.
2. `/ferramentas/aql`: use o `CalculadoraAQL` da E411, sem criar outro. Campos: tamanho do lote, nível de inspeção (padrão II) e os limites crítico (padrão 0), maior (padrão 2,5) e menor (padrão 4,0). Resultado, por `tamanho_amostra_aql(lote, nivel, aql)`: letra de código, tamanho da amostra e números de aceite e de rejeição de cada classe.
3. Se o `CalculadoraAQL` depender de uma inspeção, acrescente um modo avulso por propriedade opcional, sem mudar o uso em `/inspecoes/:id`.
4. `ExplicacaoAQL`: texto que explica o que é a amostragem, as três classes de defeito, como ler aceite e rejeição e quando inspecionar (produção concluída e 80% embalada). Traz a definição do termo AQL de `glossario_termo` e a ligação para o artigo do termo.
5. `/ferramentas/incoterms`: `useIncoterms` lê `incoterm`, ordenado por `ordem`.
6. `MatrizResponsabilidades`: uma coluna por incoterm escolhido (de dois a quatro; padrão, os de `recomendado` mais CIF) e uma linha por trecho de `responsabilidades`, mais as linhas de frete, seguro, desembaraço de exportação e transferência de risco. Cada célula diz "vendedor" ou "comprador", com texto e ícone, não só cor.
7. `RecomendacaoIncoterm`: filtro por modal (marítimo ou aéreo). No aéreo, esconda os termos com `so_aquaviario`. Mostre os termos de `recomendado` com o `orientacao_md` de cada um.
8. Escreva o teste das duas telas.

**Detalhes que não podem faltar**
- Os padrões de nível e de limites são os da etapa Inspeção do manual e os padrões das colunas de `inspecao`; o usuário pode mudar.
- Erro de `tamanho_amostra_aql` (lote zero, nível inválido) mostra a mensagem do banco no campo.
- Texto fixo na calculadora: "Inspeção reprovada trava o pagamento do saldo até a decisão registrada."
- Texto fixo na recomendação: "Para começar, FOB, com frete e seguro contratados pela empresa." (etapa Pedido do manual). No simulador, termo com frete por conta do vendedor zera o frete informado.
- Os trechos da matriz são as chaves de `incoterm.responsabilidades` como a E043 carregou; não redigite a lista.
- Nenhuma das duas telas grava dado.
- A matriz rola na horizontal em 360 px, com a primeira coluna fixa.

**Pronto quando**
- [ ] A calculadora devolve letra, amostra, aceite e rejeição para as três classes.
- [ ] O `CalculadoraAQL` é o mesmo arquivo usado em `/inspecoes/:id`.
- [ ] A explicação mostra a definição do glossário.
- [ ] A matriz compara de dois a quatro incoterms, linha a linha.
- [ ] No aéreo, a recomendação não mostra termo só aquaviário.
- [ ] O teste cobre a calculadora com erro do banco, a matriz e o filtro por modal.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/AqlEIncoterms.test.tsx` verde. Roteiro, com qualquer papel: em `/ferramentas/aql`, informar lote 5.000, nível II e limite 2,5; o resultado é igual a `select tamanho_amostra_aql(5000, 'II', 2.5);`. Em `/ferramentas/incoterms`, escolher FOB e CIF: a linha de frete mostra "comprador" no FOB e "vendedor" no CIF.

**Não fazer**
- Não guardar tabela de amostragem no front: o número vem da função.
- Não criar outro componente de calculadora.
- Não editar `incoterm` aqui: é da tela `/cadastros/tabelas` (E445).

### E434 — Criar o plano de importação
- **Fase:** F25 · **Tipo:** tela
- **Depende de:** E042, E049, E158, E163, E185, E195, E301, E303, E304, E305, E306, E406, E431
- **Contrato:** tela `/planejamento` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabela `plano_importacao` (`plano/contrato/dados_09_financeiro_custos.md`); visão `vw_radar_uso` e função `radar_saldo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `feriado` (`plano/contrato/dados_02_referencia.md`); grupo G20 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/planejamento/Planejamento.tsx`, `src/features/simulador/components/planejamento/CalendarioAnualCompras.tsx`, `src/features/simulador/components/planejamento/BarraVerbaERadarPorMes.tsx`, `src/features/simulador/components/planejamento/ListaItensPlanejados.tsx`, `src/features/simulador/hooks/usePlanoImportacao.ts`, `src/features/simulador/hooks/useRadarPorMes.ts`, `src/features/simulador/schemas/planoImportacao.ts`, `src/routes/papeisPorRota.ts`, `src/features/simulador/__tests__/PlanoImportacao.test.tsx`

**O que fazer**
1. Confira os papéis da rota: `buyer`, `coordinator`, `diretor`, `finance` e `admin`.
2. `usePlanoImportacao(empresa, ano)`: lê `plano_importacao` do ano e dos cinco últimos meses do ano anterior (para a janela de seis meses), com produto e processo. Empresa e ano ficam na URL.
3. `ListaItensPlanejados`: produto ou descrição, quantidade, valor estimado em dólar, verba em reais, mês, data de necessidade, data limite do pedido, status e processo (ligação). Selo "sai nesta semana" quando a data limite está a sete dias ou menos; "atrasado" quando já passou.
4. "Planejar item": formulário em diálogo, no arquivo da lista, com `empresa_id`, `ano`, `mes`, `produto_id` ou `descricao`, `quantidade`, `valor_usd_estimado`, `verba_brl` e `data_necessidade`. Grava por `insert`. Editar usa o mesmo formulário.
5. `CalendarioAnualCompras`: grade de 12 meses. Cada item aparece no mês planejado, com marcas na data limite do pedido e na data de necessidade. Os períodos de `feriado` do país de origem com `tipo` igual a `parada_fabrica` ou `alta_temporada` aparecem sombreados, com o nome.
6. `BarraVerbaERadarPorMes` (`useRadarPorMes`): por mês, duas barras. Verba: soma de `valor_usd_estimado` convertida pela `taxa_venda` mais recente do dólar em `cotacao_moeda`, contra a soma de `verba_brl`. Radar: soma planejada na janela de seis meses que termina no mês (só itens `planejado` e `em_cotacao`, sem `processo_id`), contra o saldo de `radar_saldo(empresa_id, último dia do mês)`.
7. "Transformar em cotação": confirma, grava `status = 'em_cotacao'` e navega para `/cotacoes/nova`, com o produto no parâmetro que a E406 definiu. "Cancelar item" pede o motivo e grava `status = 'cancelado'`, `cancelado_em`, `cancelado_por` e `motivo_cancelamento` no mesmo `update`.
8. Com `?data_necessidade=<data>` na URL (vindo da E431), abra "Planejar item" com a data preenchida. Escreva o teste.

**Detalhes que não podem faltar**
- `data_limite_pedido` é mantida pelo gatilho da E158 (data de necessidade menos o prazo total da simulação mais recente do produto): a tela não envia. Item sem data limite mostra "—" e a ligação "calcular no planejador de prazos" (`/ferramentas/prazos`).
- O mês em que a soma planejada passa do saldo do Radar fica em vermelho, com o texto "passa do limite do Radar em US$ X".
- Os dias do selo "sai nesta semana" vêm da regra `DATA_LIMITE_PEDIDO`: o maior valor de `dias_antes` em `regra_alerta.parametros` (sete, na carga E217).
- Item com `processo_id` não entra na conta do Radar da barra: o processo já está no comprometido.
- Cancelar item: quem criou, `coordinator` ou `admin` (G20).
- Empresa com Radar `ilimitada` ou `expressa`: a barra do Radar não é desenhada.
- Vazio: "Nenhuma compra planejada para <ano>.", com o botão "Planejar item".
- Mês de 1 a 12; quantidade e valores maiores que zero; produto ou descrição obrigatório.

**Pronto quando**
- [ ] O calendário mostra os itens do ano e as paradas de fábrica sombreadas.
- [ ] A barra do mês compara o planejado com a verba e com o saldo do Radar.
- [ ] Mês que passa do saldo do Radar fica marcado, com o valor.
- [ ] Item com data limite em até sete dias mostra "sai nesta semana".
- [ ] "Transformar em cotação" muda o status e abre a nova cotação com o produto.
- [ ] `assistente` e `viewer` caem em sem permissão.
- [ ] O teste cobre a lista, a barra com estouro do Radar, o formulário com erro e o estado de erro.

**Como verificar**
`npm run test -- src/features/simulador/__tests__/PlanoImportacao.test.tsx` verde. Roteiro, como comprador: planejar um item para o mês seguinte, com valor em dólar maior que o saldo do Radar da empresa; a barra do mês fica vermelha. Conferência: `select status, data_limite_pedido from plano_importacao order by created_at desc limit 1;` devolve `planejado` e a data gerada pelo banco, ou nulo.

**Não fazer**
- Não calcular `data_limite_pedido` na tela.
- Não gravar movimento do Radar a partir do plano: o Radar só conta processo.
- Não criar pedido de cotação aqui: a tela só leva ao assistente da E406.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- F25 inteira: a lista de pastas de `src/features/` em `plano/00_VISAO_E_ARQUITETURA.md`, seção 6, não tem pasta para ferramentas nem para planejamento. As etapas usam `src/features/simulador/`, e a ficha do NCM fica em `src/features/cadastros/`.
- E415: não há função para registrar o envio (comprovante) e a confirmação do fornecedor em `pagamento_exterior`. A etapa grava por `update` direto, permitido pelo G19.
- E415 e E416: o contrato não lista os códigos de trava devolvidos por `vw_pagamento_agenda` e por `liberar_pagamento`, nem diz onde fica a primeira aprovação quando o valor passa da alçada. As etapas seguem o que a E147 e a E182 fixaram (`a_liberar` com `liberado_por` preenchido).
- E416: o contrato diz que o diálogo confere beneficiário, banco, SWIFT e valor contra a proforma, mas a leitura por IA não extrai dado bancário (regra da F17). A etapa compara beneficiário e valor de forma automática e deixa banco e SWIFT para conferência visual no PDF.
- E417: não há função para cancelar contrato de câmbio que já tem vínculo nem para desfazer vínculo.
- E419 e E420: não há função para aprovar, recusar e registrar pagamento de `numerario`, conferir `prestacao_contas` e aprovar ou glosar `despesa_parceiro`. O contrato diz que a despesa aprovada vira `custo_lancamento` realizado e não diz quem cria o lançamento (função ou gatilho).
- E421: `vw_custo_previsto_realizado` é por processo e categoria, sem lista de colunas e sem linha de total por processo. A etapa pagina por `processo_importacao`, que não está na linha "Dados" da tela.
- E422: `vw_fluxo_caixa_previsto` é descrita "em reais". O `SeletorDeTaxaDeCambio` precisa da moeda de origem de cada linha, que o contrato não garante.
- E423: o texto que explica as modalidades de habilitação não tem lugar no banco (artigo ou dica com chave definida). A etapa o deixa em `src/locales/pt/financeiro.json`.
- E424 a E429: as telas do simulador dizem "Papéis: todos", e o G20 só dá leitura e gravação a comprador, coordenador, financeiro, diretor e administrador.
- E424: `simulacao_item` não tem `peso_liquido_kg`, que o motor usa no antidumping específico por quilo líquido.
- E424: o contrato de `comparar-cenarios` não diz se a função aceita simulações já existentes, o que o `BotaoCompararSelecionadas` exige.
- E425: `simulacao_custo` não tem coluna para despesas no exterior até o destino, para as entradas do calendário (data do pedido, percentual de sinal e prazos), para as opções do motor nem para os parceiros escolhidos. Ao duplicar ou reabrir, a tela não recupera esses dados.
- E425: o formato documentado de `simulacao_custo.despesas` (`categoria`, `valor`, `moeda`, `base_rateio`) não tem `entra_na_base_icms` nem `recuperavel`, que o motor exige; e `custo_categoria` não diz se a despesa entra na base do ICMS.
- E428: `simulacao_comparacao.tipo` aceita um valor só, e o gerador pode variar mais de uma dimensão. O domínio `tipo_cenario` tem `fornecedor`, que o `GeradorDeCenarios` não lista.
- E429: a regra "destaca quando a diferença é menor que a margem de erro das premissas" não tem parâmetro no contrato. A etapa pede a margem na tela.
- E429: não há função para registrar a decisão em `simulacao_comparacao` e em `decisao_registro` de uma vez.
- E431: `kanban_etapa` não está na linha "Dados" da tela de prazos, mas é a única origem de duração enquanto `vw_lead_time_etapa` não tem histórico.
- E434: `plano_importacao.data_limite_pedido` é "gerada: necessidade − prazo total da rota", mas a tabela não tem rota nem prazo (a E158 usa o prazo da simulação mais recente do produto). Também não há coluna que ligue o item do plano ao pedido de cotação.
