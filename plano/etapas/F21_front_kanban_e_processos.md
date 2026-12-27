# F21 — Front: Kanban e visões de processos

Objetivo da fase: entregar a tela que o dono mais usa, o Kanban de processos de importação, e as outras lentes sobre os mesmos processos (lista, calendário, linha do tempo e mapa), o assistente de novo processo e as listas de pedidos, embarques, contêineres, documentos e ocorrências. Antes desta fase precisam estar prontos: o banco inteiro (F02 a F13), com as funções `validar_saida_etapa`, `mover_processo_etapa` e `criar_processo`, as visões `vw_kanban_processo`, `vw_processo_resumo` e `vw_processo_prazos` e a publicação de `processo_importacao` no Realtime (E126); as funções de borda `processo-criar-de-documento`, `documento-extrair`, `rastreio-registrar`, `gerar-pdf` e `exportar-relatorio` (F16 e F17); e a fundação do front (F19). No fim da fase: mover um cartão valida no banco, grava o histórico e atualiza a tela dos outros usuários; um processo pode ser aberto pelos quatro caminhos do contrato; e as listas de apoio abrem com busca, filtros na URL e paginação no servidor. Como conferir a fase inteira: `supabase db reset && npm run verificar` verde; com dois navegadores em `/processos` (usuário comprador e usuário coordenador das sementes da E031), arrastar um cartão em um e ver o cartão mudar no outro em até 3 segundos; depois, `select para_etapa_id, movido_por, origem from processo_etapa_historico order by movido_em desc limit 1;` devolve a linha do movimento.

Contrato desta fase: `plano/contrato/telas_1_acesso_inicio_processos.md` (regras gerais e seção Processos), `plano/contrato/dados_06_processo.md`, `plano/contrato/dados_07_logistica.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/dados_01_base_e_transversais.md` (parte B), `plano/contrato/integracoes.md`, `plano/contrato/permissoes.md` e `plano/05_MANUAL_DA_IMPORTACAO.md`. Padrões de uso do Kanban: `pesquisa/04_plataformas_globais.md`, seção E. Molde do arrastar: `pesquisa/08_padroes_do_ecossistema.md`, seções 4.5 e 9.9.

## Regras comuns da fase

Valem para todas as etapas deste arquivo. Cada etapa cita esta seção na linha "Contrato".

1. **Nomes vêm dos tipos gerados.** Coluna de visão e de tabela e argumento de função são os de `src/integrations/supabase/types.ts` (`Database['public']['Views']`, `['Tables']`, `['Functions']`). O contrato descreve as visões em texto; se faltar na visão um campo que a tela precisa, pare, registre em `PROGRESSO.md` (seção "Achados") e não crie visão, coluna nem função.
2. **A casca da página já existe.** A E308 criou uma página para cada rota do contrato. Os caminhos de página citados aqui seguem o molde (`Promo_Supply_V2:src/pages/pedidos/Pedidos.tsx`); se a casca estiver em outro caminho, edite a casca existente e mantenha a linha da rota em `src/routes/AppRoutes.tsx`. Não crie arquivo duplicado.
3. **Reutilize a fundação.** Estados de carregando, vazio, erro e sem permissão (E310); `TabelaDados` (E311); campos de moeda, data, NCM, CNPJ, contêiner, percentual e markdown (E312); seletores de fornecedor, produto, parceiro, NCM, local, moeda e usuário (E313); envio de arquivo e visualizadores (E314); comentário e linha de atividades (E315); etiquetas, visões salvas e preferências (E316); dicas e glossário (E319); gráficos (E321); mapa (E322). Não recrie nenhum deles.
4. **Papéis.** Na tela, use os valores do enum `app_role`: `admin` (administrador), `diretor`, `coordinator` (coordenador), `buyer` (comprador), `finance` (financeiro), `assistente`, `viewer` (leitor). A tela só esconde o que o papel não pode; quem decide é o banco (RLS e funções). Erro de permissão do banco vira mensagem, nunca tela quebrada.
5. **Valores financeiros.** A tela não mostra valores a leitor e assistente. É apresentação, não segurança: o banco deixa todo papel com acesso ao Comex ler preço de item, valor da mercadoria e frete (decisão D-13); o que é restrito de verdade está em tabela que eles não leem (G19 e G20). Pergunte `usePermissoes().veFinanceiro` (E307) e, quando for falso, monte o `select` sem as colunas de valor e mostre "—" com a dica "Seu papel não vê valores".
6. **Exportar e link público.** Botão de exportar só aparece quando `usuario_pode_exportar('<rota da tela>')` devolve verdadeiro; a exportação é feita pela função de borda `exportar-relatorio`, nunca montada no navegador. Link público de acompanhamento de processo e de lançamento de despesa nasce desligado em `configuracao_sistema`.
7. **Nada é apagado.** Nenhuma tela chama `delete`, salvo em `visao_salva` e `preferencia_usuario` do próprio usuário e em `etiqueta_vinculo` (tirar etiqueta). "Excluir" é cancelar com motivo.
8. **Textos e domínios.** Textos em `src/locales/pt/<módulo>.json`; valores de domínio de `src/dominio/valores.ts`; rótulos de domínio em `src/locales/pt/dominios.json`.
9. **Testes.** Em pastas `__tests__` ao lado do código (`components/__tests__`, `hooks/__tests__`, `src/lib/**/__tests__`), com o cliente Supabase simulado. Cada etapa de tela testa o fluxo principal e o estado de erro.

### E336 — Criar os dados do Kanban: etapas, cartões, filtros e atualização em tempo real
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E109, E112, E126, E194, E305, E306, E307, E317
- **Contrato:** tela `/processos`, linha "Dados" (`plano/contrato/telas_1_acesso_inicio_processos.md`); visão `vw_kanban_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `kanban_etapa` (`plano/contrato/dados_06_processo.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/types/kanban.ts`, `src/features/processos/schemas/filtrosProcesso.ts`, `src/features/processos/hooks/useFiltrosProcesso.ts`, `src/features/processos/hooks/useKanbanEtapas.ts`, `src/features/processos/hooks/useKanbanProcessos.ts`, `src/features/processos/hooks/useKanbanTempoReal.ts`, `src/lib/processos/agruparKanban.ts`, `src/stores/kanbanStore.ts`, `src/features/processos/hooks/__tests__/dadosKanban.test.ts`

**O que fazer**
1. Em `types/kanban.ts`, declare `EtapaKanban` (linha de `kanban_etapa`) e `CartaoKanban` (linha de `vw_kanban_processo`), os dois tirados de `Database`. Não redigite campos.
2. Em `schemas/filtrosProcesso.ts`, crie o esquema zod `filtrosProcessoSchema`: `q` (texto), `responsavel` (uuid ou `eu`), `fornecedor` (uuid), `modal[]`, `modalidade[]`, `prioridade[]`, `saude[]`, `macrofase[]`, `etapa[]` (códigos de `kanban_etapa`), `situacao[]` (domínio `status_processo`), `etiqueta[]` (uuid), `com_alerta` e `com_pendencia` (booleanos), `eta_de`, `eta_ate` e `free_time_ate` (datas), `raia` (`sem`, `fornecedor`, `modal`, `responsavel`, `prioridade`) e `recolhidas[]` (macrofases). As listas vêm de `src/dominio/valores.ts`.
3. Em `useFiltrosProcesso.ts`, leia e grave esses filtros na URL com `useSearchParams`. Valor inválido é descartado em silêncio. Sem `situacao` na URL, valem `rascunho`, `ativo` e `pausado`. No quadro só esses três valores são aceitos; a lista (E347) aceita os cinco.
4. Em `useKanbanEtapas.ts`, busque `kanban_etapa` com `ativo = true`, ordenado por `ordem`. Chave `['processos','etapas']`, validade de 5 minutos.
5. Em `useKanbanProcessos.ts`, busque `vw_kanban_processo` com os filtros aplicados no servidor (`eq`, `in`, `gte`, `lte`; `q` em `or` com `ilike` sobre código, título, fornecedor, BL e número da declaração, escapando vírgula e parênteses do termo). `situacao` filtra por `status`, porque a visão traz todas as situações; `macrofase` e `etapa` viram a lista de ids das etapas de `useKanbanEtapas`. Ordene pela ordem na coluna e, em empate, pelo tempo na etapa. Limite de 500 linhas. Chave `['processos','kanban', filtros]`. No mesmo arquivo, crie `useContagemPorEtapa`: busca só a coluna da etapa dos processos em rascunho, ativos e pausados, sem os outros filtros, em páginas de 1.000 linhas até acabar (o PostgREST corta a resposta no limite dele), e devolve o total por etapa. A pendência que veio de etapa anterior já vem na visão, em `pendencias_herdadas` (lista de `{ etapa_codigo, etapa_nome, quantidade }`): declare o tipo com zod em `types/kanban.ts` e não faça segunda consulta.
6. Em `agruparKanban.ts`, escreva funções puras: `agruparPorEtapa(cartoes, etapas)`, `agruparPorRaia(cartoes, raia)` e `totaisDaColuna(cartoes)` (contagem e soma do valor em dólar).
7. Em `kanbanStore.ts` (zustand), guarde `arrastandoId`, `movimentosPendentes` (conjunto de ids), `selecionados` (conjunto de ids) e `tempoRealLigado`.
8. Em `useKanbanTempoReal.ts`, use `useTempoReal` (E317) em `processo_importacao`, com `INSERT` e `UPDATE`. Para cada id avisado: ignore se está em `movimentosPendentes`; se é o `arrastandoId`, guarde para tratar ao soltar (E339); nos demais, rebusque essas linhas em `vw_kanban_processo` e troque-as no cache de todas as chaves `['processos','kanban', *]`. Se a etapa do cartão mudou, devolva o evento `{ id, codigo, etapaAnterior, etapaNova }` para a tela avisar.
9. Escreva os testes.

**Detalhes que não podem faltar**
- O corpo do aviso do Realtime serve só de sinal (o id). O dado mostrado vem sempre da visão, nunca do corpo do aviso.
- Quando `useTempoReal` devolver `ligado = false`, grave `tempoRealLigado = false` e ligue `refetchInterval` de 60 segundos nas consultas; quando voltar a `true`, invalide `['processos','kanban']` uma vez e desligue o intervalo.
- Linha que saiu da visão (processo concluído, cancelado ou fora do filtro) some do cache; linha nova entra na etapa dela.
- Se a consulta devolver 500 linhas, exponha `limiteAtingido = true`.
- Nada de saúde, prazo ou pendência é calculado aqui: os campos já vêm prontos da visão (regra de `calcular_saude_processo`).
- A visão respeita o RLS: não mande filtro de empresa.

**Pronto quando**
- [ ] Os filtros vão para a URL e voltam dela iguais (teste de ida e volta com todos os campos).
- [ ] `useKanbanProcessos` monta a consulta certa para cada filtro (teste com o cliente simulado).
- [ ] Um aviso simulado do canal troca só o cartão avisado e devolve o evento de mudança de etapa.
- [ ] Aviso de cartão em `movimentosPendentes` é ignorado; aviso do cartão em arrasto fica guardado.
- [ ] Com o canal fechado, o intervalo de 60 s liga; ao reconectar, desliga.
- [ ] `agruparPorEtapa`, `agruparPorRaia` e `totaisDaColuna` têm teste com cartões de exemplo.
- [ ] `pendencias_herdadas` da visão chega ao cartão com a etapa de origem; lista vazia ou nula não quebra (teste).

**Como verificar**
`npm run test -- src/features/processos/hooks/__tests__/dadosKanban.test.ts` verde e `npm run typecheck` sem erro. No banco local, depois de `supabase db reset`: `select count(*) from vw_kanban_processo where status in ('rascunho','ativo','pausado');` devolve número maior que zero (processos de demonstração da E220) e `select count(*) from kanban_etapa where ativo;` devolve 14.

**Não fazer**
- Não desenhar componente de tela (E337, E338) nem a mutação de mover (E339).
- Não criar visão, coluna ou função.
- Não assinar outras tabelas neste gancho.

### E337 — Criar o quadro e as colunas do Kanban
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E216, E308, E309, E310, E316, E336
- **Contrato:** tela `/processos` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `QuadroKanban`, `ColunaEtapa`, `SeletorDeVisao`; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/Processos.tsx`, `src/features/processos/components/QuadroKanban.tsx`, `src/features/processos/components/ColunaEtapa.tsx`, `src/features/processos/components/SeletorDeVisao.tsx`, `src/locales/pt/processos.json`, `src/routes/papeisPorRota.ts`, `src/features/processos/components/__tests__/QuadroKanban.test.tsx`

**O que fazer**
1. Em `Processos.tsx`, monte a página: título "Processos", `SeletorDeVisao`, botão "Novo processo" (só para `buyer`, `coordinator` e `admin`; leva a `/processos/novo`), o espaço da barra de filtros (E341) e o `QuadroKanban`. Ligue `useKanbanEtapas`, `useKanbanProcessos`, `useContagemPorEtapa` e `useKanbanTempoReal`.
2. `SeletorDeVisao`: cinco opções (kanban, lista, calendário, linha do tempo, mapa) que navegam para `/processos`, `/processos/lista`, `/processos/calendario`, `/processos/linha-do-tempo` e `/processos/mapa`, levando junto os parâmetros de filtro da URL. Marca a opção da rota atual.
3. `QuadroKanban`: recebe etapas e cartões e desenha uma `ColunaEtapa` por etapa ativa, na ordem de `ordem`, em faixa com rolagem horizontal. Cada coluna tem 300 px de largura, cabeçalho fixo e rolagem vertical própria.
4. `ColunaEtapa`: cabeçalho com a `cor` da etapa, o `nome` (ou `nome_curto` quando faltar espaço), a contagem de cartões e a soma em dólar; corpo com a lista de cartões. Nesta etapa o cartão é um bloco provisório com código e título; a E338 troca pelo `CartaoProcesso`.
5. Contagem: "N" sem filtro e "N de T" com filtro (T vem de `useContagemPorEtapa`).
6. Estados: carregando = esqueleto de colunas (variante `kanban` do esqueleto de rota do molde); erro = mensagem com "Tentar de novo"; vazio sem filtro = colunas visíveis e convite com dois botões, "Criar o primeiro processo" (`/processos/novo`) e "Simular antes de comprar" (`/simulador/nova`); vazio com filtro = "Nenhum processo com esses filtros" e "Limpar filtros".
7. Ao receber o evento de mudança de etapa do `useKanbanTempoReal`, mostre o aviso "IMP-… foi movido para <etapa>" (sonner) e destaque o cartão por 3 segundos.
8. Com `tempoRealLigado = false`, mostre no canto do quadro "Atualização ao vivo desligada; atualizando a cada minuto".
9. Confira em `src/routes/papeisPorRota.ts` que `/processos` está aberta a todos os papéis. Escreva os testes.

**Detalhes que não podem faltar**
- A soma em dólar só aparece para quem `comex_ve_financeiro()` é verdadeiro. Formato curto (`US$ 12,3 mil`), com o valor inteiro na dica.
- Etapa com `terminal = true` fica por último; etapa inativa não aparece.
- Com `limiteAtingido`, mostre a faixa "O quadro mostra 500 processos; use os filtros ou a lista".
- Preferência `visao_inicial_processos` (`preferencia_usuario`): ao entrar em `/processos` pelo menu, se a preferência apontar outra visão, redirecione para ela. Troca feita no `SeletorDeVisao` não é redirecionada de volta.
- Acessibilidade: o quadro é uma região com o nome "Quadro de processos"; cada coluna é uma lista com o nome "<etapa>, N processos".
- O quadro mostra rascunhos, ativos e pausados. Processo novo nasce em `rascunho`, na coluna Planejamento, e vira `ativo` ao avançar a primeira etapa.
- A coluna mantém a posição de rolagem quando chega atualização.

**Pronto quando**
- [ ] As 14 etapas da carga aparecem como colunas, na ordem de `ordem`.
- [ ] O cabeçalho mostra nome, contagem e soma; o leitor não vê a soma.
- [ ] Os estados carregando, erro, vazio sem filtro e vazio com filtro têm teste.
- [ ] O vazio sem filtro mostra as colunas e os dois botões com os destinos certos.
- [ ] O `SeletorDeVisao` preserva os filtros ao trocar de rota.
- [ ] Processo em `rascunho` aparece na coluna Planejamento e entra na contagem.
- [ ] O aviso de movimento por outro usuário aparece e o cartão fica destacado.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/QuadroKanban.test.tsx` verde. Roteiro: `supabase db reset`, `npm run dev`, entrar com o usuário comprador, abrir `/processos`: 14 colunas de Planejamento a Encerramento, com contagem e soma. Entrar com o usuário leitor: mesmas colunas, sem soma e sem o botão "Novo processo".

**Não fazer**
- Não ligar o arrastar (E339) nem desenhar o cartão completo (E338).
- Não criar a barra de filtros (E341), raias, recolhimento e limite (E342) nem a versão de tela estreita (E346).

### E338 — Criar o cartão do processo com semáforo, prazos e indicadores
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E316, E319, E336, E337
- **Contrato:** tela `/processos`, linha "Cartão mostra" e componente `CartaoProcesso` (`plano/contrato/telas_1_acesso_inicio_processos.md`); função `calcular_saude_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/CartaoProcesso.tsx`, `src/features/processos/components/ColunaEtapa.tsx`, `src/locales/pt/processos.json`, `src/features/processos/components/__tests__/CartaoProcesso.test.tsx`

**O que fazer**
1. Crie `CartaoProcesso` como componente de apresentação: recebe `processo` (`CartaoKanban`), `etapa` (`EtapaKanban`) e as marcas `selecionado`, `destacado` e `emArrasto`. Não busca dados.
2. Desenhe, nesta ordem, os campos do contrato: código (ligação para `/processos/:id`); título (até duas linhas); fornecedor; ícone do modal com rótulo na dica; semáforo de saúde; ETA com o desvio em dias; dias na etapa contra o SLA; BL; número da declaração e canal; fim do free time; pendências obrigatórias; alertas; avatar do responsável; etiquetas.
3. Semáforo: cor pelo campo de saúde (`verde`, `amarelo`, `vermelho`, `cinza`), sempre com ícone e texto para leitor de tela ("No prazo", "Atenção", "Em risco", "Pausado"). Ao passar o mouse ou focar, a dica lista os motivos gravados em `saude_motivos`, um por linha. Cada motivo já vem do banco como texto pronto: mostre como está, sem traduzir.
4. ETA: data no formato `dd/MM`; ao lado, o desvio contra a primeira ETA: "+N d" em vermelho, "−N d" em verde, nada quando é zero. Na dica: "Primeira previsão: dd/MM/aaaa".
5. Dias na etapa: "N d de SLA M d", com barra fina; âmbar acima de `sla_dias`, vermelha acima de `sla_critico_dias`. Sem SLA na etapa, só "N d".
6. Free time: "Free time até dd/MM (faltam N d)"; "vencido há N d" em vermelho quando passou; âmbar com 7 dias ou menos e vermelho com 3 ou menos (os degraus da regra `FREE_TIME_VENCENDO` em `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5).
7. Canal: selo com o nome e a cor do canal (verde, amarelo, vermelho, cinza), ao lado do número da declaração.
8. Pendências e alertas: ícone com o número (`pendencias_abertas` já soma a etapa atual e as anteriores); some quando é zero. Processo em `rascunho` leva o selo "Rascunho". Pendência herdada (`pendencias_herdadas`) ganha linha própria, uma por etapa de origem: "N de <etapa de origem>", com ligação para `/processos/:id/checklist?etapa=<código da etapa de origem>`. Prioridade `alta` ou `urgente` ganha marca no canto. Etiquetas: até três, depois "+N" (componente da E316).
9. Troque o bloco provisório da `ColunaEtapa` pelo `CartaoProcesso` e escreva os testes.

**Detalhes que não podem faltar**
- Campo sem valor não ocupa espaço: processo sem BL, sem declaração ou sem free time não mostra a linha.
- O cartão não mostra valor em dinheiro para ninguém; valor fica na soma da coluna e na gaveta.
- A cor nunca é o único sinal: saúde, canal e prazo têm texto ou ícone junto.
- O cartão inteiro tem um nome acessível montado: "Processo <código>, <título>, etapa <nome>, saúde <rótulo>, <N> pendências".
- Clicar no cartão dispara `aoAbrir(id)` (a gaveta é da E343); clicar no código com Ctrl abre o detalhe em nova aba.
- A preferência `densidade` (`preferencia_usuario`) em modo compacto esconde BL, declaração e etiquetas.
- Vermelho só para o que está vencido ou em risco, para o vermelho continuar dizendo algo (`pesquisa/04_plataformas_globais.md`, seção E, "Cores de prazo").

**Pronto quando**
- [ ] Os 14 campos do contrato aparecem com um processo completo de exemplo.
- [ ] Processo em Chegada com item obrigatório pendente em Trânsito mostra "1 de Em trânsito", com a ligação para essa etapa.
- [ ] Processo sem BL, sem declaração e sem free time não deixa linha vazia.
- [ ] A dica do semáforo lista todos os motivos.
- [ ] Desvio de ETA positivo, negativo e zero têm teste.
- [ ] Barra do SLA muda de cor nos dois limites.
- [ ] O teste de acessibilidade (`vitest-axe`) do cartão passa.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/CartaoProcesso.test.tsx` verde. Roteiro: em `/processos`, escolher um cartão amarelo ou vermelho dos dados de demonstração, passar o mouse no semáforo e ler os motivos; conferir os valores com `select codigo, saude, saude_motivos, dias_atraso_eta, pendencias_abertas, alertas_abertos from processo_importacao where codigo = '<código do cartão>';`.

**Não fazer**
- Não calcular saúde na tela: ela vem do banco.
- Não ligar arrastar (E339), menu "Mover para" nem seleção em lote (E345).

### E339 — Criar o arrastar e soltar com validação no banco e desfazer
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E171, E172, E302, E336, E337, E338
- **Contrato:** tela `/processos`, linha "Regras"; funções `validar_saida_etapa` e `mover_processo_etapa` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `processo_etapa_historico` (`plano/contrato/dados_06_processo.md`); molde em `pesquisa/08_padroes_do_ecossistema.md`, seção 4.5; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/QuadroKanban.tsx`, `src/features/processos/components/ColunaEtapa.tsx`, `src/features/processos/hooks/useMoverProcesso.ts`, `src/features/processos/hooks/useReordenarNaColuna.ts`, `src/features/processos/schemas/validacaoEtapa.ts`, `src/lib/processos/resolverSoltura.ts`, `src/lib/processos/__tests__/resolverSoltura.test.ts`, `src/features/processos/components/__tests__/arrastarKanban.test.tsx`

**O que fazer**
1. Abra o molde `Promo_Supply_V2:src/components/compras/SolicitacaoKanban.tsx` e copie a montagem: `DndContext` com `closestCorners`, um `SortableContext` por coluna (`verticalListSortingStrategy`) e `DragOverlay` com o `CartaoProcesso`.
2. Sensores: `PointerSensor` com distância de ativação de 6 px e `TouchSensor` com atraso de 200 ms. O sensor de teclado entra na E345.
3. Em `schemas/validacaoEtapa.ts`, tipifique com zod os dois retornos (`plano/contrato/regras_complementares.md`): `validar_saida_etapa` devolve `{ pode_sair, pendencias: [{ tipo, etapa_codigo, item_id, titulo, responsavel_id, o_que_fazer }] }`; `mover_processo_etapa` devolve `{ processo_id, de, para, forcado, pendencias_levadas }`. As pendências são de cinco grupos: item obrigatório, documento não aprovado, pagamento condicionado, inspeção reprovada e licença que bloqueia embarque; os valores de `tipo` são `checklist`, `documento`, `pagamento`, `inspecao` e `licenca`.
4. Em `resolverSoltura.ts`, escreva a função pura que recebe o cartão, as etapas ativas, a etapa de origem, a de destino e a posição, e devolve uma decisão:
   - `invalido`: mesma posição; etapa que não se aplica ao modal ou à modalidade do processo (`aplica_modais`, `aplica_modalidades`; vazio quer dizer todos); ou cartão que não está `ativo` nem `rascunho`.
   - `reordenar`: mesma coluna, outra posição.
   - `retroceder`: destino com `ordem` menor.
   - `avancar`: destino é a próxima etapa que se aplica ao processo. Etapa que não se aplica e fica no meio do caminho não conta como pulada.
   - `pular`: destino adiante da próxima etapa aplicável. Devolve também a lista das etapas puladas.
5. Em `useMoverProcesso.ts`, crie a mutação que chama `supabase.rpc('mover_processo_etapa', { processo_id, de_etapa_id, para_etapa_id, forcar, justificativa, origem })`. `origem` é `arrastar` no arrasto (mouse, toque ou teclado) e `botao` no menu "Mover para…", no lote, na gaveta e no cabeçalho do processo. `de_etapa_id` é a etapa em que a pessoa viu o cartão, guardada no início do arrasto ou na abertura do diálogo; nunca a leia do cache na hora de chamar, porque o tempo real pode já ter trocado o valor. Em `onMutate`: ponha o id em `movimentosPendentes`, guarde a cópia do cache e mova o cartão para a etapa e a posição de destino. Em `onError`: devolva o cache guardado e mostre a mensagem do banco; com `CX021`, feche o diálogo, avise "Este cartão já foi movido por outra pessoa" e invalide `['processos','kanban']` em vez de devolver a cópia velha. Em `onSettled`: tire o id de `movimentosPendentes` e rebusque o cartão na visão.
6. Ao soltar em outra coluna com decisão `avancar`: chame `validar_saida_etapa(processo_id)`. Sem pendência, dispare `useMoverProcesso` com `forcar = false`. Com pendência, devolva o cartão à origem e abra o `DialogoMoverEtapa` (E340) com a lista. Com decisão `retroceder`, abra o mesmo diálogo pedindo a justificativa. Com decisão `pular`, abra o diálogo no modo `pular`, sem mover o cartão.
7. Ao soltar na mesma coluna (`reordenar`): em `useReordenarNaColuna.ts`, calcule a nova `ordem_na_coluna` como o ponto médio entre os vizinhos (primeiro: menor − 1; último: maior + 1). Se algum vizinho não tem ordem, numere antes a coluna inteira, na ordem mostrada, de 1.000 em 1.000. Grave com `update` só dessa coluna em `processo_importacao`, com cache otimista e volta em caso de erro. Depois de um `avancar` aceito, grave a posição do mesmo jeito.
8. Durante o arrasto, destaque as colunas de destino válidas e esmaeça as inválidas (coluna que não se aplica ao modal não aceita o cartão); mostre na coluna o lugar onde o cartão vai cair.
9. Habilite o arrasto só para `buyer`, `coordinator` e `admin`; para os demais, o cartão continua clicável e não se move. Cartão pausado aparece cinza e não se arrasta, para ninguém. O diretor não arrasta: quando a trava pede decisão dele, ele força pelo diálogo, aberto na gaveta (E343) ou no cabeçalho do processo (E359).
10. Escreva os testes.

**Detalhes que não podem faltar**
- A tela antecipa a regra para orientar; quem decide é o banco, que confere de novo pausa, etapa pulada, origem e papel. Se `mover_processo_etapa` recusar, o cartão volta e a mensagem do banco aparece inteira, com o código do erro.
- Enquanto a validação roda, o cartão fica no destino com aparência de "validando" e não pode ser arrastado de novo.
- Corrida com outro usuário: se chegou aviso do Realtime para o cartão em arrasto, ao soltar rebusque o cartão. Se a etapa dele mudou, cancele o movimento, aplique o estado novo e avise "Este cartão já foi movido por outra pessoa". Se mudou só outra coisa (prioridade, saúde, ordem), aplique a mudança e siga com o movimento. O aviso pode não chegar a tempo: a garantia é o `de_etapa_id`, que faz o banco recusar com `CX021`.
- Movimento aceito mostra "Movido para <etapa>". Não há "desfazer" depois do aceite: voltar é retrocesso e pede justificativa. Entrar em Encerramento é movimento normal. Dali em diante só o fechamento conclui o processo: com `CX025`, mostre a mensagem com a ligação para `/processos/:id/custos`.
- `Esc` durante o arrasto cancela sem chamar o banco.
- O histórico grava a `origem` enviada: `arrastar` ou `botao`.

**Pronto quando**
- [ ] Soltar em coluna seguinte sem pendência chama `validar_saida_etapa` e depois `mover_processo_etapa`, nessa ordem.
- [ ] Erro em `mover_processo_etapa` devolve o cartão à coluna e à posição de origem e mostra a mensagem.
- [ ] Com pendência, `mover_processo_etapa` não é chamada e o diálogo abre.
- [ ] Soltar em coluna anterior abre o pedido de justificativa.
- [ ] Soltar duas etapas adiante abre o modo `pular` e não chama `mover_processo_etapa`; num processo por courier, soltar de Produção em Trânsito é `avancar`, porque Inspeção e Embarque não se aplicam.
- [ ] Dois usuários movem o mesmo cartão: o segundo recebe `CX021`, vê o aviso, e o quadro mostra a etapa gravada pelo primeiro (teste com o cliente simulado).
- [ ] A chamada leva o `de_etapa_id` do início do arrasto, mesmo que o cache tenha mudado no meio (teste).
- [ ] Cartão pausado não se arrasta, e coluna que não se aplica ao modal não aceita o cartão.
- [ ] Reordenar na mesma coluna grava só `ordem_na_coluna`.
- [ ] Leitor, assistente, financeiro e diretor não conseguem arrastar.
- [ ] `resolverSoltura` tem teste para os cinco resultados.

**Como verificar**
`npm run test -- src/lib/processos/__tests__/resolverSoltura.test.ts src/features/processos/components/__tests__/arrastarKanban.test.tsx` verde. Roteiro: como comprador, arrastar um cartão sem pendência para a etapa seguinte; conferir com `select para_etapa_id, forcado, retrocesso, origem from processo_etapa_historico order by movido_em desc limit 1;` (uma linha, `forcado = false`, `origem = 'arrastar'`). Arrastar um cartão com item obrigatório pendente: o cartão volta e o diálogo abre.

**Não fazer**
- Não escrever o conteúdo do `DialogoMoverEtapa` (E340).
- Não alterar `etapa_id` com `update`: mudança de etapa é só pela função.
- Não ligar teclado nem lote (E345).

### E340 — Criar o diálogo de mudança de etapa: pendências, forçar e retroceder
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E025, E170, E171, E172, E339
- **Contrato:** componente `DialogoMoverEtapa` e linha "Regras" da tela `/processos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); funções `validar_saida_etapa`, `mover_processo_etapa` e `marcar_checklist_item` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função `comex_pode_forcar_etapa()` (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/DialogoMoverEtapa.tsx`, `src/features/processos/hooks/usePodeForcarEtapa.ts`, `src/features/processos/schemas/moverEtapa.ts`, `src/locales/pt/processos.json`, `src/features/processos/components/__tests__/DialogoMoverEtapa.test.tsx`

**O que fazer**
1. Crie `usePodeForcarEtapa`: chama `supabase.rpc('comex_pode_forcar_etapa')` uma vez por sessão e guarda em cache. Se a E307 já expõe esse resultado, reutilize.
2. Crie `DialogoMoverEtapa` com as propriedades `processo`, `etapaOrigem`, `etapaDestino`, `modo` (`pendencias`, `retroceder` ou `pular`), `etapasPuladas` e `pendencias`. `etapaOrigem` é a que a pessoa viu ao abrir: vai como `de_etapa_id` em toda chamada.
3. Modo `pendencias`: título "Faltam itens para sair de <etapa de origem>". Liste as pendências nos cinco grupos do contrato, cada linha com o título, o responsável, o que fazer (`o_que_fazer`) e a ligação para onde se resolve: lista de verificação (`/processos/:id/checklist`), documentos (`/processos/:id/documentos`), financeiro (`/processos/:id/financeiro`), qualidade (`/processos/:id/qualidade`) e aduana (`/processos/:id/aduana`). Pendência com `etapa_codigo` diferente da etapa de origem vem primeiro, com a marca "veio da etapa <nome>", e a ligação leva àquela etapa da lista de verificação.
4. Item de lista de verificação do tipo `manual` (leia o `tipo` em `processo_checklist_item` pelo `item_id`) pode ser concluído ali mesmo, com `marcar_checklist_item(item_id, 'feito', observacao, null)`. Depois de cada conclusão, chame de novo `validar_saida_etapa`; ficando sem pendência, o botão principal vira "Mover para <etapa de destino>".
5. Bloco "Forçar mudança": só para quem `usePodeForcarEtapa` devolve verdadeiro. Campo "Justificativa" obrigatório, com 20 caracteres no mínimo, e o aviso "A mudança forçada fica gravada no histórico com o seu nome". O botão chama `useMoverProcesso` com `forcar = true` e a justificativa.
6. As pendências forçadas não somem: seguem com o cartão, na etapa em que nasceram, e travam a próxima saída. Diga isso no bloco. Para quem não pode forçar, mostre no lugar do bloco: "Só coordenador, diretor ou administrador pode forçar a mudança. Resolva as pendências ou peça a um deles."
7. Modo `retroceder`: título "Voltar de <origem> para <destino>". Campo "Por que o processo está voltando?" obrigatório (20 caracteres). Chama `useMoverProcesso` com `forcar = false` e a justificativa.
8. Modo `pular`: usado quando o destino fica além da próxima etapa aplicável. Pular só existe com forçar. Para quem `usePodeForcarEtapa` devolve verdadeiro, liste as etapas puladas, avise "Os itens obrigatórios delas entram como pendência do processo", peça a justificativa e chame `useMoverProcesso` com `forcar = true`. Para os demais, mostre "Só é possível avançar uma etapa por vez" e o botão "Mover para <próxima etapa>", que segue o caminho normal.
9. Valide os campos com react-hook-form e zod (`schemas/moverEtapa.ts`) e escreva os testes.

**Detalhes que não podem faltar**
- A regra é do banco: mesmo que o botão apareça por engano, `mover_processo_etapa` confere o papel de novo. Recusa do banco aparece dentro do diálogo, que não fecha, salvo `CX021`: o cartão já foi movido por outra pessoa, e o diálogo fecha, avisa e recarrega o quadro.
- Fechar o diálogo sem confirmar deixa o cartão na etapa de origem.
- Enquanto a mutação roda, os botões ficam desabilitados e o diálogo não fecha por `Esc`.
- Depois de forçar, o histórico fica com `forcado = true` e `justificativa` preenchida; depois de retroceder, com `retrocesso = true`.
- O foco entra no título, a lista de pendências é lida como lista e o primeiro erro de campo recebe o foco.
- O diretor chega a este diálogo pela gaveta e pelo cabeçalho do processo, só quando há pendência, e só pode forçar: para ele o botão de mover sem forçar não aparece.
- O diálogo é reutilizado pelo botão de avançar do cabeçalho (E359), pelo menu "Mover para" e pelo lote (E345): não ponha nele nada que dependa do arrasto.

**Pronto quando**
- [ ] As pendências aparecem agrupadas, cada uma com a ligação certa.
- [ ] Concluir um item manual revalida e, sem pendência, libera o botão de mover.
- [ ] O bloco de forçar não aparece para comprador, financeiro, assistente e leitor; aparece para coordenador, diretor e administrador.
- [ ] No modo `pular`, o comprador não consegue forçar, e o coordenador só segue com justificativa.
- [ ] Pendência de etapa anterior aparece primeiro, com a etapa de origem.
- [ ] `CX021` fecha o diálogo, avisa e recarrega o quadro.
- [ ] Forçar sem justificativa ou com menos de 20 caracteres mostra erro no campo e não chama o banco.
- [ ] Retroceder sem justificativa não chama o banco.
- [ ] Erro devolvido pelo banco aparece no diálogo e o cartão fica na origem.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/DialogoMoverEtapa.test.tsx` verde. Roteiro: como coordenador, arrastar um cartão com pendência, escrever a justificativa e forçar; conferir com `select forcado, justificativa, movido_por from processo_etapa_historico order by movido_em desc limit 1;` (`forcado = true`). Como comprador, repetir: o bloco de forçar não aparece. Arrastar um cartão para trás e conferir `retrocesso = true`.

**Não fazer**
- Não gravar em `processo_etapa_historico` pela tela: quem grava é a função.
- Não permitir forçar em lote (E345 trata o lote sem forçar).
- Não criar papel nem regra de quem força: a lista é a de `comex_pode_forcar_etapa()`.

### E341 — Criar filtros, busca e visões salvas do Kanban
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E037, E313, E316, E336, E337
- **Contrato:** componente `BarraFiltrosProcesso` e ações "filtrar" e "salvar visão" da tela `/processos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabela `visao_salva` (`plano/contrato/dados_01_base_e_transversais.md`); grupo G25 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/BarraFiltrosProcesso.tsx`, `src/pages/processos/Processos.tsx`, `src/locales/pt/processos.json`, `src/features/processos/components/__tests__/BarraFiltrosProcesso.test.tsx`

**O que fazer**
1. Crie `BarraFiltrosProcesso`, ligada a `useFiltrosProcesso` (E336). Ela é usada no Kanban, na lista, no calendário, na linha do tempo e no mapa: por isso não recebe nada específico do quadro.
2. Campo de busca: procura por código, título, fornecedor, BL e número da declaração; espera 300 ms depois da última tecla; tem botão de limpar.
3. Filtros em menus: responsável (seletor de usuário da E313, com a opção "Eu"), fornecedor (seletor da E313), macrofase, etapa, modal, modalidade, prioridade, saúde, situação e etiqueta (listas de múltipla escolha; no quadro, situação oferece só rascunho, ativo e pausado), ETA de e até, free time até.
4. Atalhos de um clique, como botões de alternar: "Meus processos" (`responsavel = eu`), "Em risco" (`saude` em amarelo e vermelho), "Com pendência" (`com_pendencia`), "Com alerta" (`com_alerta`) e "Free time em 7 dias" (`free_time_ate` = hoje, em Brasília, + 7).
5. Abaixo da barra, mostre uma ficha para cada filtro ativo, com "x" para tirar, o total de processos encontrados e "Limpar filtros".
6. Ligue as visões salvas com o componente da E316, usando `tela = '/processos'`: "Salvar visão" grava em `visao_salva` o nome, `filtros` (o objeto de `filtrosProcessoSchema` sem `raia`), `agrupamento` (a raia) e as marcas `padrao` e `compartilhada`; a lista de visões aplica a escolhida trocando os parâmetros da URL.
7. Ao abrir `/processos` sem nenhum parâmetro, aplique a visão do usuário marcada como `padrao`, se houver.
8. Ponha a barra na página do Kanban, no espaço deixado pela E337, e escreva os testes.

**Detalhes que não podem faltar**
- Todo filtro mora na URL: copiar o endereço e abrir em outra sessão mostra o mesmo quadro.
- Visão compartilhada aparece para todos da empresa, com o nome de quem criou; só o dono altera ou apaga. Apagar a própria visão é `delete` físico, permitido pelo G25.
- Nome repetido para o mesmo usuário e a mesma tela é recusado pelo banco (`UQ (usuario_id, tela, nome)`): mostre "Você já tem uma visão com esse nome" e ofereça substituir.
- Uma visão salva nunca guarda dado de processo, só os filtros.
- As listas de modal, modalidade, prioridade e saúde vêm de `src/dominio/valores.ts`, com rótulo de `src/locales/pt/dominios.json`.
- Trocar filtro não desmonta o quadro: os cartões antigos ficam na tela, esmaecidos, até a resposta chegar (`placeholderData` do TanStack Query).

**Pronto quando**
- [ ] Cada filtro da barra muda a URL e a consulta.
- [ ] A busca só dispara depois de 300 ms sem digitar.
- [ ] Os cinco atalhos ligam e desligam o filtro correspondente.
- [ ] Salvar, aplicar, marcar como padrão, compartilhar e apagar uma visão têm teste.
- [ ] Abrir `/processos` sem parâmetros aplica a visão padrão.
- [ ] Nome repetido mostra a mensagem e não quebra a tela.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/BarraFiltrosProcesso.test.tsx` verde. Roteiro: filtrar por "Em risco", salvar como "Atenção da semana", marcar como padrão, sair e entrar de novo em `/processos`: o filtro volta aplicado. Conferência: `select nome, tela, padrao, compartilhada, agrupamento from visao_salva where tela = '/processos';` mostra a linha.

**Não fazer**
- Não filtrar no navegador o que a consulta já filtra no servidor.
- Não criar tabela de filtro: use `visao_salva`.
- Não pôr o seletor de raias aqui (E342).

### E342 — Criar raias, recolhimento por macrofase e aviso de limite da coluna
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E337, E339, E341
- **Contrato:** componente `SeletorDeRaias`, `ColunaEtapa` ("aviso de limite") e ação "recolher colunas por macrofase" da tela `/processos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); colunas `macrofase` e `limite_wip` de `kanban_etapa` (`plano/contrato/dados_06_processo.md`); padrões em `pesquisa/04_plataformas_globais.md`, seção E; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/SeletorDeRaias.tsx`, `src/features/processos/components/QuadroKanban.tsx`, `src/features/processos/components/ColunaEtapa.tsx`, `src/features/processos/components/__tests__/raiasKanban.test.tsx`

**O que fazer**
1. Crie `SeletorDeRaias` com as cinco opções do contrato: sem raia, fornecedor, modal, responsável e prioridade. A escolha grava o filtro `raia` na URL (E336).
2. No `QuadroKanban`, com raia diferente de `sem`, use `agruparPorRaia` e desenhe uma faixa horizontal por valor. Cada faixa tem cabeçalho com o nome (nome do fornecedor, rótulo do modal, nome do responsável ou rótulo da prioridade), a contagem e o botão de recolher. Dentro da faixa, as mesmas colunas.
3. Ordem das faixas: prioridade na ordem `urgente`, `alta`, `normal`, `baixa`; as demais em ordem alfabética, com "Sem responsável" ou "Sem fornecedor" por último. Faixa sem cartão não aparece.
4. O cabeçalho das colunas fica fixo no topo ao rolar entre as faixas.
5. Recolhimento por macrofase: acima dos cabeçalhos, desenhe uma linha com as oito macrofases (`planejar`, `comprar`, `produzir`, `embarcar`, `transitar`, `nacionalizar`, `entregar`, `encerrar`), cada uma cobrindo as colunas dela. Clicar recolhe a macrofase em uma coluna estreita, com o nome na vertical, a contagem e a soma. A lista de recolhidas grava o filtro `recolhidas` na URL.
6. Durante um arrasto, parar 800 ms sobre uma macrofase recolhida abre a macrofase.
7. Aviso de limite: quando a etapa tem `limite_wip` e o total de processos na etapa (o total de rascunhos, ativos e pausados, de `useContagemPorEtapa`) passa dele, o cabeçalho mostra "T/limite" em âmbar com ícone e a dica "Acima do limite de N processos nesta etapa: possível gargalo".
8. Escreva os testes.

**Detalhes que não podem faltar**
- O limite avisa e não bloqueia: soltar cartão em coluna acima do limite funciona como em qualquer outra (`pesquisa/04_plataformas_globais.md`, seção E, "Limites").
- Arrastar entre faixas muda só a etapa. O cartão volta para a faixa dele, porque fornecedor, modal, responsável e prioridade não são trocados pelo arrasto.
- Raia e macrofases recolhidas entram na visão salva (`agrupamento` e `filtros.recolhidas`).
- Com filtro ativo, a contagem mostra "N de T" e o aviso de limite continua olhando para T.
- Macrofase recolhida não some: continua mostrando contagem e soma (a soma só para quem vê valores).
- Recolher faixa de raia é estado da sessão; não vai para a URL.

**Pronto quando**
- [ ] As cinco opções de raia redesenham o quadro e mudam a URL.
- [ ] Faixa vazia não aparece; "Sem responsável" fica por último.
- [ ] Recolher e abrir macrofase funciona pelo clique e pelo teclado (`Enter` e espaço).
- [ ] Coluna acima do limite mostra o aviso; coluna sem `limite_wip` não mostra nada.
- [ ] Soltar cartão em coluna acima do limite chama a mesma validação de sempre.
- [ ] Soltar em outra faixa muda só a etapa.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/raiasKanban.test.tsx` verde. Roteiro: no banco local, `update kanban_etapa set limite_wip = 1 where codigo = 'producao';`; abrir `/processos` com dois processos em Produção: o cabeçalho mostra "2/1" em âmbar. Escolher raia "modal": aparecem as faixas dos modais presentes. Recolher "encerrar": a coluna fica estreita e a URL ganha `recolhidas=encerrar`.

**Não fazer**
- Não transformar o limite em bloqueio.
- Não alterar responsável, prioridade, fornecedor ou modal pelo arrasto entre faixas.
- Não editar `limite_wip` aqui: a edição é da tela `/config/kanban` (E457).

### E343 — Criar a gaveta de resumo do processo
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E164, E170, E191, E194, E315, E337, E338
- **Contrato:** componente `GavetaProcesso` da tela `/processos` e componentes `ChecklistDaEtapaAtual` e `AlertasDoProcesso` da aba Resumo (`plano/contrato/telas_1_acesso_inicio_processos.md`); visões `vw_processo_resumo` e `vw_processo_prazos`; funções `marcar_checklist_item`, `reconhecer_alerta` e `resolver_alerta` (`plano/contrato/dados_11_visoes_e_funcoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/GavetaProcesso.tsx`, `src/features/processos/components/ChecklistDaEtapaAtual.tsx`, `src/features/processos/components/AlertasDoProcesso.tsx`, `src/features/processos/hooks/useProcessoResumo.ts`, `src/features/processos/hooks/useChecklistProcesso.ts`, `src/features/processos/hooks/useAlertasProcesso.ts`, `src/features/processos/components/__tests__/GavetaProcesso.test.tsx`

**O que fazer**
1. Crie `useProcessoResumo(id)`: lê a linha do processo em `vw_processo_resumo`. Chave `['processo', id, 'resumo']`.
2. Crie `useChecklistProcesso(id, etapaId)`: lê `processo_checklist_item` do processo na etapa atual, ordenado por `ordem`, e os obrigatórios `pendente` ou `bloqueado` das etapas anteriores; não traz item `nao_se_aplica`; expõe a mutação que chama `marcar_checklist_item(item_id, status, observacao, anexo_id)`.
3. Crie `useAlertasProcesso(id)`: lê `alerta` com `processo_id = id` e `status` em `aberto`, `reconhecido` e `em_tratamento`, sem os adiados para depois de hoje (`adiado_ate`), do mais grave para o menos grave; expõe as mutações `reconhecer_alerta(alerta_id)` e `resolver_alerta(alerta_id, resolucao)`.
4. Crie `ChecklistDaEtapaAtual`: lista os itens da etapa atual com título, marca de obrigatório, responsável e prazo; caixa para concluir; item obrigatório pendente em destaque; rodapé "N de M feitos". A pendência herdada vem no topo, em bloco próprio, marcada "veio da etapa <nome>".
5. Crie `AlertasDoProcesso`: lista os alertas com severidade, título, mensagem e idade; botões "Reconhecer" e "Resolver" (resolver pede um texto).
6. Crie `GavetaProcesso` com o `Sheet` do shadcn, à direita, 480 px. Blocos, nesta ordem: cabeçalho (código, título, semáforo com os motivos por extenso, etapa e tempo nela, responsável); partes e rota (fornecedor, modalidade, modal, incoterm, origem e destino, despachante e agente); próximos três prazos (`vw_processo_prazos` do processo, por data); `ChecklistDaEtapaAtual`; `AlertasDoProcesso`; últimas cinco atividades (linha de atividades da E315, filtrada por `processo_id`).
7. Rodapé fixo com "Abrir processo" (`/processos/:id`) e "Mover para…" (abre o `DialogoMoverEtapa` da E340 depois de escolher a etapa; para `buyer`, `coordinator` e `admin`, e só em processo ativo ou rascunho). Para `diretor`, no lugar dele, "Decidir avanço": só aparece quando `validar_saida_etapa` devolve `pode_sair = false` e abre o diálogo para forçar a próxima etapa.
8. A gaveta abre pelo parâmetro `processo=<id>` na URL: clicar no cartão põe o parâmetro, fechar tira, e o botão de voltar do navegador fecha. Ligue o `aoAbrir` do `CartaoProcesso`.
9. Escreva os testes.

**Detalhes que não podem faltar**
- A gaveta não tira o usuário do quadro: o Kanban continua atrás, com filtros e rolagem iguais.
- Valores (mercadoria, custo previsto e realizado) só entram no bloco de partes para quem `comex_ve_financeiro()` é verdadeiro.
- Cada bloco carrega sozinho e falha sozinho: erro em alertas não esconde a lista de verificação.
- Concluir item pela gaveta invalida `['processos','kanban']`, porque muda o número de pendências do cartão.
- Leitor vê tudo sem os botões de concluir, reconhecer, resolver e mover. Assistente conclui item de lista de verificação (G14) e não vê "Mover para…". O financeiro também conclui item (G14); o diretor não.
- Dispensar item obrigatório exige motivo (regra de `marcar_checklist_item`): a ação "Dispensar" abre campo de motivo.
- Processo que o usuário não pode ver, ou id inexistente: a gaveta mostra "Processo não encontrado" e o botão de fechar.

**Pronto quando**
- [ ] Clicar em um cartão abre a gaveta e põe `processo=<id>` na URL; voltar no navegador fecha.
- [ ] Os seis blocos aparecem com um processo de exemplo.
- [ ] Pendência de etapa anterior aparece no topo, com a etapa de origem.
- [ ] O diretor só vê "Decidir avanço" quando há pendência.
- [ ] Concluir um item chama `marcar_checklist_item` e atualiza o contador do cartão.
- [ ] Reconhecer e resolver alerta chamam as funções certas.
- [ ] Leitor não vê botões de ação; papel sem acesso a valores não vê o bloco de valores.
- [ ] Erro em um bloco não derruba os outros (teste com uma consulta falhando).

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/GavetaProcesso.test.tsx` verde. Roteiro: em `/processos`, clicar em um cartão com pendência, concluir um item na gaveta e ver o número de pendências do cartão cair. Conferência: `select status, feito_por, feito_em from processo_checklist_item where id = '<id do item>';` devolve `feito`.

**Não fazer**
- Não repetir as abas do detalhe: a gaveta é resumo.
- Não escrever a orientação da etapa aqui (E344).
- Não atualizar `processo_checklist_item` nem `alerta` com `update`: use as funções.

### E344 — Criar o painel de orientação da etapa
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E109, E110, E159, E160, E216, E217, E218, E312, E319, E337, E343
- **Contrato:** componente `PainelOrientacaoEtapa` da tela `/processos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `kanban_etapa` e `kanban_etapa_item_modelo` (`plano/contrato/dados_06_processo.md`); tabelas `risco_catalogo` e `conhecimento_artigo` (`plano/contrato/dados_10_conhecimento_riscos.md`); conteúdo em `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/PainelOrientacaoEtapa.tsx`, `src/features/processos/hooks/useOrientacaoEtapa.ts`, `src/features/processos/components/ColunaEtapa.tsx`, `src/features/processos/components/GavetaProcesso.tsx`, `src/features/processos/components/__tests__/PainelOrientacaoEtapa.test.tsx`

**O que fazer**
1. Crie `useOrientacaoEtapa(etapaId, contexto?)`. Busca: a etapa em `kanban_etapa` (`nome`, `macrofase`, `sla_dias`, `sla_critico_dias`, `orientacao_md`, `artigo_id`, `marco_entrada_codigo`, `marco_saida_codigo`); os itens ativos de `kanban_etapa_item_modelo` da etapa, por `ordem`; os riscos ativos de `risco_catalogo` com `etapa_codigo` igual ao `codigo` da etapa; e o `slug` e o `titulo` do artigo em `conhecimento_artigo`, quando houver `artigo_id`.
2. Quando vier `contexto` (modal e modalidade de um processo), filtre itens e riscos por `aplica_modais` e `aplica_modalidades`; lista vazia nesses campos quer dizer "vale para todos".
3. Crie `PainelOrientacaoEtapa`, em painel lateral, com as seções: "O que fazer nesta etapa" (`orientacao_md` desenhado pelo componente de markdown da E312); "Prazo esperado" (`sla_dias` e `sla_critico_dias`: "o cartão amarela depois de N dias e fica vermelho depois de M"); "Lista de verificação da etapa" (itens com a marca "obrigatório: trava a saída" ou "avisa", e a `ajuda_md` que abre ao clicar); "O que costuma dar errado" (cada risco com `titulo`, `sinal_de_alerta_md` e `mitigacao_md`); "Marcos" (marco de entrada e de saída); e a ligação "Ler o artigo completo", para `/conhecimento/<slug>`.
4. Abra o painel de dois lugares: o ícone "?" no cabeçalho de cada `ColunaEtapa` (sem contexto) e o botão "Orientação da etapa" no cabeçalho da `GavetaProcesso` (com o contexto do processo).
5. Os termos do glossário dentro do markdown ganham a dica da E319.
6. Escreva os testes.

**Detalhes que não podem faltar**
- Etapa sem `orientacao_md`: mostre "Esta etapa ainda não tem orientação escrita". Para quem `comex_pode_configurar()` é verdadeiro, mostre também a ligação "Escrever em Configurações > Kanban" (`/config/kanban`).
- O markdown é desenhado sem HTML cru: o texto vem do banco e é editável por usuário.
- O conteúdo vem das cargas E216, E217 e E218: não escreva texto de orientação no código.
- Em conta e ordem e encomenda, nas etapas `despacho` e `liberacao`, mostre no topo a nota do manual (seção 3): "Nesta modalidade a trading executa esta etapa; os itens são informação recebida da trading."
- No modal aéreo, mostre a nota "Sem AFRMM, sem contêiner e sem free time de contêiner; a armazenagem conta por dia desde a chegada" nas etapas `embarque`, `transito` e `chegada` (mesma seção do manual).
- Todos os papéis leem o painel; ele não tem ação que grava.

**Pronto quando**
- [ ] O painel abre pelo cabeçalho da coluna e pela gaveta.
- [ ] As seções aparecem com os dados da etapa `producao` da carga.
- [ ] Com contexto de modal `aereo`, itens marcados só para marítimo não aparecem.
- [ ] Etapa sem orientação mostra a mensagem e, para coordenador, a ligação de configuração.
- [ ] A ligação do artigo aponta para o `slug` certo.
- [ ] Texto com marcação HTML no `orientacao_md` aparece como texto, não é executado.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/PainelOrientacaoEtapa.test.tsx` verde. Roteiro: em `/processos`, clicar no "?" da coluna Despacho aduaneiro: o painel lista os itens da etapa 10 do manual e os riscos típicos. Conferência: `select count(*) from kanban_etapa_item_modelo m join kanban_etapa e on e.id = m.etapa_id where e.codigo = 'despacho' and m.ativo;` devolve o mesmo número de itens mostrados.

**Não fazer**
- Não editar orientação, itens ou riscos aqui (E457 e E443).
- Não copiar o texto do manual para arquivo de tradução.

### E345 — Criar as ações em lote e o uso do Kanban pelo teclado
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E313, E316, E339, E340, E341
- **Contrato:** ação "mover em lote" e regra "arrastar funciona por teclado" da tela `/processos`; ação em lote da tela `/processos/lista` (`plano/contrato/telas_1_acesso_inicio_processos.md`); grupos G14 e G24 (`plano/contrato/permissoes.md`); padrão "Arrastar com validação" em `pesquisa/04_plataformas_globais.md`, seção E; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/QuadroKanban.tsx`, `src/features/processos/components/CartaoProcesso.tsx`, `src/features/processos/components/BarraAcoesEmLote.tsx` (interno), `src/features/processos/hooks/useAcoesEmLote.ts`, `src/features/processos/hooks/useAtalhosKanban.ts`, `src/locales/pt/processos.json`, `src/features/processos/components/__tests__/loteETeclado.test.tsx`

**O que fazer**
1. Seleção: caixa de marcar no canto do cartão (aparece ao passar o mouse, ao focar ou quando já há seleção); `Shift` + clique marca o intervalo na mesma coluna; o menu do cabeçalho da coluna tem "Selecionar todos". Os ids ficam em `selecionados` no `kanbanStore`.
2. Com um ou mais selecionados, mostre a barra de ações em lote, fixa no rodapé: "N selecionados", "Mover para…", "Atribuir responsável", "Etiquetar" e "Limpar seleção".
3. "Mover para…" em lote (`useAcoesEmLote`): depois de escolher a etapa, percorra os cartões um a um, em sequência: passe por `resolverSoltura` (E339); só `avancar` segue. Chame `validar_saida_etapa`; sem pendência, chame `mover_processo_etapa` com `forcar = false`, `origem = 'botao'` e, em `de_etapa_id`, a etapa em que o cartão estava quando foi selecionado; com pendência ou erro, pule. No fim, mostre o resultado: "X movidos, Y não movidos", com a lista dos não movidos e o motivo de cada um.
4. "Atribuir responsável": escolha no seletor de usuário (E313) e grave `responsavel_id` com `update` em `processo_importacao`, um cartão por vez.
5. "Etiquetar": escolha etiquetas de escopo `processo` (componente da E316) e insira em `etiqueta_vinculo` com `entidade_tipo = 'processo_importacao'`; vínculo que já existe é ignorado.
6. Menu "Mover para…" no cartão (ícone de três pontos e tecla `M`): lista as etapas ativas e segue o mesmo caminho do arrasto (`resolverSoltura`, validação e `DialogoMoverEtapa`). É a alternativa ao arrasto para quem não usa mouse.
7. Arrasto por teclado: acrescente o `KeyboardSensor` do `@dnd-kit` com `sortableKeyboardCoordinates`. Espaço ou `Enter` pega o cartão, setas movem entre posições e colunas, espaço solta e `Esc` cancela.
8. Escreva em português os textos de `accessibility.announcements` e `screenReaderInstructions` do `DndContext`: "Você pegou o processo <código>", "Sobre a coluna <etapa>, posição N de M", "Processo solto em <etapa>", "Movimento cancelado".
9. Atalhos (`useAtalhosKanban`): setas andam entre cartões e colunas; `Enter` abre a gaveta; `M` abre "Mover para…"; `X` marca ou desmarca; `/` leva o foco para a busca; `?` abre a lista de atalhos.
10. Escreva os testes.

**Detalhes que não podem faltar**
- Lote nunca força: cartão com pendência fica onde está e aparece no resultado com a ligação "Abrir", para ser tratado sozinho.
- Retrocesso em lote não existe: se a etapa escolhida fica antes da etapa de algum cartão, esse cartão entra em "não movidos" com o motivo "Voltar etapa pede justificativa individual". Do mesmo jeito: destino além da próxima etapa ("Pular etapa pede justificativa individual"), cartão pausado ("Processo pausado não muda de etapa"), etapa que não se aplica ao modal e `CX021` ("Já foi movido por outra pessoa").
- Mover em lote aparece para `buyer`, `coordinator` e `admin`. Atribuir aparece para os mesmos (G14). Etiquetar aparece para todos menos `viewer` (G24).
- A execução é sequencial, com "3 de 8" na barra; o botão "Parar" interrompe antes do próximo cartão.
- Os atalhos não disparam com o foco em campo de texto, seletor ou diálogo aberto.
- A ordem de tabulação segue colunas e cartões; o foco volta para o cartão movido, já na coluna nova.

**Pronto quando**
- [ ] Selecionar por caixa, por `Shift` + clique e por "Selecionar todos" funciona.
- [ ] Mover 3 cartões, um deles com pendência, resulta em 2 movidos e 1 listado com o motivo; cartão pausado e cartão a duas etapas do destino entram nos não movidos, cada um com o seu motivo.
- [ ] Atribuir responsável e etiquetar em lote gravam e atualizam os cartões.
- [ ] Um cartão é movido de coluna só com o teclado, e os anúncios em português são emitidos.
- [ ] O menu "Mover para…" leva ao mesmo diálogo do arrasto quando há pendência.
- [ ] Os atalhos não disparam dentro do campo de busca.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/loteETeclado.test.tsx` verde. Roteiro sem mouse: `Tab` até um cartão, espaço, seta para a direita, espaço: o cartão muda de coluna e o histórico ganha uma linha (`select count(*) from processo_etapa_historico where movido_em > now() - interval '1 minute';` devolve 1).

**Não fazer**
- Não chamar as funções em paralelo.
- Não criar função nova de lote no banco: o lote usa as funções do contrato, uma por cartão.
- Não permitir forçar nem retroceder em lote.

### E346 — Criar a versão do Kanban para tela estreita
- **Fase:** F21 · **Tipo:** front
- **Depende de:** E309, E337, E338, E340, E341, E343, E345
- **Contrato:** regra "em tela estreita vira lista por etapa" da tela `/processos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); critério geral de largura de 360 px (`plano/README.md`, seção 5); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/QuadroKanban.tsx`, `src/features/processos/components/ListaPorEtapa.tsx` (interno do `QuadroKanban`), `src/features/processos/components/BarraFiltrosProcesso.tsx`, `src/features/processos/components/GavetaProcesso.tsx`, `src/features/processos/components/__tests__/kanbanTelaEstreita.test.tsx`

**O que fazer**
1. Use o ponto de quebra de tela estreita definido no layout (E309). Se o layout não expuser um gancho para isso, crie `src/hooks/useTelaEstreita.ts`, com `matchMedia('(max-width: 767px)')`.
2. Em tela estreita, o `QuadroKanban` desenha a lista por etapa no lugar das colunas: um acordeão (`Accordion` do shadcn) com um item por etapa ativa, na ordem, e separadores com o nome da macrofase.
3. Cabeçalho de cada item: cor e nome da etapa, contagem, aviso de limite (E342) e a soma em dólar para quem vê valores.
4. Dentro do item, os `CartaoProcesso` em uma coluna só, com a largura da tela.
5. Sem arrasto: os sensores ficam desligados. Cada cartão ganha o botão "Mover para…", que abre uma folha inferior com as etapas e segue o caminho da E345 (validação e `DialogoMoverEtapa`).
6. A etapa aberta fica na URL (`aberta=<codigo>`; `etapa` é filtro e não serve para isso). Sem o parâmetro, abre a primeira etapa que tem cartão.
7. A `BarraFiltrosProcesso` vira o botão "Filtros", com o número de filtros ativos, que abre os mesmos campos em folha de tela cheia; a busca fica fixa no topo.
8. A `GavetaProcesso` e o `DialogoMoverEtapa` abrem em tela cheia. O `SeletorDeVisao` vira um menu.
9. Raias são ignoradas em tela estreita (o parâmetro continua na URL e volta a valer em tela larga). A seleção em lote fica desligada.
10. Escreva os testes.

**Detalhes que não podem faltar**
- Em 360 px de largura não pode haver rolagem horizontal em nenhum estado: carregando, vazio, erro ou com cartões.
- Alvos de toque com 44 px de altura no mínimo: botões do cartão, cabeçalhos do acordeão, fichas de filtro.
- O aviso de movimento por outro usuário (Realtime) continua valendo. Se o cartão estiver em etapa fechada, o cabeçalho dessa etapa ganha um ponto de destaque.
- Girar o aparelho ou alargar a janela troca de lista para colunas sem perder filtros nem a gaveta aberta.
- A regra de quem pode mover é a mesma: o botão "Mover para…" só aparece para `buyer`, `coordinator` e `admin`.
- O estado vazio mantém os dois convites ("Criar o primeiro processo" e "Simular antes de comprar"), empilhados.

**Pronto quando**
- [ ] A 360 px, a página mostra o acordeão por etapa e não tem rolagem horizontal.
- [ ] "Mover para…" em um cartão chama a validação e a função de mover.
- [ ] A etapa aberta vai para a URL e volta ao recarregar.
- [ ] O botão "Filtros" mostra o número de filtros ativos e aplica os mesmos filtros da barra larga.
- [ ] A gaveta abre em tela cheia e fecha pelo botão de voltar.
- [ ] Alargar a janela para 1.280 px volta às colunas com o mesmo filtro.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/kanbanTelaEstreita.test.tsx` verde. Roteiro: nas ferramentas do navegador, escolher largura de 360 px, abrir `/processos`, abrir a etapa Produção, tocar em "Mover para…" de um cartão, escolher Inspeção e confirmar; conferir a linha nova em `processo_etapa_historico`.

**Não fazer**
- Não manter um segundo conjunto de consultas para a tela estreita: os dados são os da E336.
- Não esconder campo do cartão em tela estreita além do que o modo compacto (E338) já esconde.

### E347 — Criar a lista de processos
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E192, E194, E289, E311, E316, E336, E341, E345
- **Contrato:** tela `/processos/lista` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaProcessos`, `SeletorDeColunas`, `VisoesSalvas`, `ExportarTabela`; visões `vw_kanban_processo` e `vw_processo_resumo`; função `usuario_pode_exportar` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `exportar-relatorio` (`plano/contrato/integracoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/ProcessosLista.tsx`, `src/features/processos/components/TabelaProcessos.tsx`, `src/features/processos/components/ExportarTabela.tsx`, `src/features/processos/hooks/useListaProcessos.ts`, `src/features/processos/types/colunasProcesso.ts`, `src/features/processos/components/__tests__/TabelaProcessos.test.tsx`

**O que fazer**
1. Em `colunasProcesso.ts`, declare as colunas do contrato, cada uma com chave, rótulo, de onde vem e se ordena: código, título, etapa, saúde, fornecedor, modalidade, modal, incoterm, origem, destino, ETD, ETA, primeira ETA, desvio, chegada, BL, contêineres, declaração, canal, desembaraço, free time, valor em dólar, custo previsto, custo realizado, responsável, despachante, agente, dias na etapa, pendências, alertas.
2. Em `useListaProcessos.ts`, busque `vw_kanban_processo` com os filtros da E336 (inclusive `macrofase` e `etapa`, usados pelos contadores do painel) e a paginação e a ordenação da E311, com `count: 'exact'`. O filtro `situacao` aceita os cinco valores de `status_processo`; sem ele, vêm rascunhos, ativos e pausados. A visão traz também origem, destino, ETD, chegada, contêineres, desembaraço, despachante e agente (E194). Para as que não existem nela (incoterm, custo previsto e custo realizado), faça uma segunda consulta em `vw_processo_resumo` com `id in (<ids da página>)` e junte por id. Essas colunas não ordenam.
3. Crie `TabelaProcessos` sobre a `TabelaDados` (E311), com o `SeletorDeColunas` dela. Colunas visíveis no primeiro uso: código, título, etapa, saúde, fornecedor, modal, ETA, desvio, BL, declaração, canal, free time, responsável, dias na etapa, pendências e alertas.
4. Células: saúde e canal com o mesmo selo do cartão (E338); desvio com sinal e cor; free time com dias restantes; código como ligação para `/processos/:id`.
5. Agrupar: opção por etapa, fornecedor, responsável, modal ou modalidade, com linhas de cabeçalho de grupo dentro da página; a escolha vai para a URL (`agrupar`).
6. Monte `ProcessosLista.tsx` com `SeletorDeVisao`, `BarraFiltrosProcesso` e as `VisoesSalvas` da E316 com `tela = '/processos/lista'`, guardando `filtros`, `colunas`, `ordenacao` e `agrupamento`.
7. Crie `ExportarTabela` como configuração do `BotaoExportar` da E311, o único componente de exportar: ele só desenha o botão quando `usuario_pode_exportar('/processos/lista')` devolve verdadeiro e, ao clicar, chama `exportar-relatorio` com `escopo = '/processos/lista'`, o `formato` escolhido, os `filtros`, a `ordenacao` e as chaves das `colunas` visíveis, conforme o `schema.ts` da função (E289); mostra a ligação do arquivo devolvido (`url`) e o número de linhas.
8. Ação em lote: seleção de linhas com as ações "Atribuir responsável" e "Etiquetar" de `useAcoesEmLote` (E345).
9. Escreva os testes.

**Detalhes que não podem faltar**
- Valor em dólar, custo previsto e custo realizado não entram no seletor de colunas para quem `comex_ve_financeiro()` é falso.
- A exportação leva só as colunas visíveis e é feita no servidor, que registra quem exportou. Resposta 403 (`EXPORTACAO_DESLIGADA`) mostra a mensagem da função; resposta 422 de limite de linhas mostra "Filtre mais: a exportação tem limite de linhas". Coluna que vem de `vw_processo_resumo` não entra na exportação, porque a função só aceita as colunas da origem do escopo.
- Sem exceção vigente, o botão não existe na página: nem desabilitado.
- Estados: carregando (esqueleto de tabela), vazio ("Nenhum processo encontrado" e "Limpar filtros") e erro com "Tentar de novo".
- Coluna do contrato que não existir em nenhuma das duas visões fica fora do seletor e é registrada em `PROGRESSO.md`.
- Página, ordenação, colunas e agrupamento ficam na URL.

**Pronto quando**
- [ ] `/processos/lista?situacao=ativo&macrofase=produzir` abre filtrada, e `?situacao=rascunho` mostra os rascunhos.
- [ ] As colunas do contrato disponíveis nas visões aparecem no seletor.
- [ ] Ordenar por ETA e trocar de página fazem nova consulta ao servidor.
- [ ] Uma visão salva devolve filtros, colunas, ordenação e agrupamento.
- [ ] Sem exceção de exportação, o botão não existe; com exceção, a função é chamada com as colunas visíveis.
- [ ] O leitor não encontra as três colunas de valor.
- [ ] Atribuir responsável em lote atualiza as linhas.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/TabelaProcessos.test.tsx` verde. Roteiro: abrir `/processos/lista` como comprador: sem botão de exportar. No banco local, `insert into excecao_exportacao (usuario_id, escopo, motivo, autorizada_por, valida_ate) values ('<id do comprador>', '/processos/lista', 'teste local', 'dono', now() + interval '1 day');`, recarregar: o botão aparece.

**Não fazer**
- Não montar CSV no navegador.
- Não criar visão nova para as colunas que faltam.
- Não editar processo em linha nesta tela.

### E348 — Criar o calendário de processos
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E049, E194, E220, E336, E341, E343
- **Contrato:** tela `/processos/calendario` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `CalendarioMensal`, `LegendaDeEventos`, `FiltroTipoEvento`; visão `vw_processo_prazos` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `feriado` (`plano/contrato/dados_02_referencia.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/ProcessosCalendario.tsx`, `src/features/processos/components/CalendarioMensal.tsx`, `src/features/processos/components/LegendaDeEventos.tsx`, `src/features/processos/components/FiltroTipoEvento.tsx`, `src/features/processos/hooks/useCalendarioProcessos.ts`, `src/features/processos/components/__tests__/CalendarioMensal.test.tsx`

**O que fazer**
1. Em `useCalendarioProcessos(mes)`, busque em `vw_processo_prazos` os prazos com data entre o primeiro e o último dia desenhados (o mês e os dias vizinhos que completam as semanas). Busque em `feriado` as linhas cujo intervalo `data_inicio`–`data_fim` cruza o mesmo período.
2. Crie `CalendarioMensal` com grade CSS de sete colunas e `date-fns` com a localidade `ptBR`, semana começando na segunda-feira. Não acrescente biblioteca de calendário.
3. Em cada dia, mostre os eventos como fichas com ícone e cor por tipo e o código do processo. Com mais de três, mostre "+N", que abre a lista do dia.
4. Feriados e paradas: faixa de fundo cobrindo o intervalo, com o nome. Mostre os da China por padrão; chaves para ligar Brasil e Índia. Os tipos de `feriado` (`feriado`, `parada_fabrica`, `alta_temporada`, `porto_fechado`) têm tons diferentes.
5. Crie `FiltroTipoEvento`: lista os valores de `vw_processo_prazos.tipo_prazo` (E194). Ligados por padrão: `etd`, `eta`, `free_time` e `pagamento`. Disponíveis, desligados: `item`, `corte_carga`, `corte_documentos`, `licenca`, `exigencia` e `numerario`. A escolha vai para a URL (`tipos`).
6. Crie `LegendaDeEventos` com cor, ícone e nome de cada tipo e dos tipos de feriado.
7. Navegação: mês anterior, próximo e "Hoje"; o mês fica na URL (`mes=AAAA-MM`). Clicar em um evento abre a `GavetaProcesso` (E343).
8. Monte a página com `SeletorDeVisao` e `BarraFiltrosProcesso`: os filtros de processo restringem os prazos pelos ids dos processos filtrados.
9. Escreva os testes.

**Detalhes que não podem faltar**
- Prazo vencido e não cumprido aparece em vermelho no dia dele; hoje tem destaque.
- Para quem `comex_ve_financeiro()` é falso, os tipos pagamento e numerário não aparecem no filtro nem na grade.
- Evento que cai dentro de parada de fábrica na China ganha um aviso na ficha: "cai em <nome da parada>". O texto de `impacto_md` aparece na dica do feriado.
- Em tela estreita, a grade vira agenda: lista de dias com eventos, em ordem, com os mesmos filtros.
- Teclado: setas andam entre os dias, `Enter` abre a lista do dia, `PageUp` e `PageDown` trocam de mês.
- Mês sem prazo: a grade aparece com a frase "Nenhum prazo neste mês" e os feriados continuam visíveis.

**Pronto quando**
- [ ] O mês mostra ETD, ETA, free time e pagamentos dos processos de demonstração.
- [ ] Ano Novo Chinês e Golden Week da carga E220 aparecem como faixa de vários dias.
- [ ] Desligar um tipo tira as fichas dele e muda a URL.
- [ ] Clicar em um evento abre a gaveta do processo.
- [ ] O leitor não vê pagamentos.
- [ ] A 360 px, a tela mostra a agenda sem rolagem horizontal.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/CalendarioMensal.test.tsx` verde. Roteiro: no banco local, `select f.nome, f.data_inicio, f.data_fim from feriado f join pais p on p.id = f.pais_id where p.codigo_iso2 = 'CN' and f.tipo = 'parada_fabrica' order by f.data_inicio limit 1;` devolve uma parada da carga E220; abrir `/processos/calendario?mes=<ano-mês dessa data>` e ver a faixa com o mesmo nome, cobrindo de `data_inicio` a `data_fim`.

**Não fazer**
- Não editar datas pelo calendário.
- Não calcular prazo na tela: os prazos vêm prontos de `vw_processo_prazos`.

### E349 — Criar a linha do tempo de processos
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E109, E111, E114, E116, E336, E341
- **Contrato:** tela `/processos/linha-do-tempo` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `GraficoGantt` e `ZoomDeEscala`; tabelas `processo_marco`, `marco_tipo`, `processo_etapa_historico` e `kanban_etapa` (`plano/contrato/dados_06_processo.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/ProcessosLinhaDoTempo.tsx`, `src/features/processos/components/GraficoGantt.tsx`, `src/features/processos/components/ZoomDeEscala.tsx`, `src/features/processos/hooks/useLinhaDoTempoProcessos.ts`, `src/lib/processos/segmentosGantt.ts`, `src/lib/processos/__tests__/segmentosGantt.test.ts`

**O que fazer**
1. Em `useLinhaDoTempoProcessos`, busque a página de processos em `vw_kanban_processo` (filtros da E336, 20 por página, ordenado por ETA). Com os ids da página, busque `processo_marco` junto com `marco_tipo` (`codigo`, `nome`, `ordem`, `etapa_codigo`) e `processo_etapa_historico` (`de_etapa_id`, `para_etapa_id`, `movido_em`).
2. Em `segmentosGantt.ts`, escreva funções puras. `segmentosRealizados(historico, etapas)`: para cada passagem por etapa, início e fim (o fim da etapa atual é agora), somados por macrofase. `segmentosPrevistos(marcos, etapas)`: usa `previsto_original` dos marcos de saída de cada etapa (`kanban_etapa.marco_saida_codigo`) para montar os trechos por macrofase, do marco `pedido_confirmado` ao marco `entregue`.
3. Crie `GraficoGantt` em SVG, sem biblioteca nova: uma linha por processo, com código e título à esquerda. Em cada linha, duas barras: a de cima, só contorno, é o previsto; a de baixo, cheia, é o realizado. As duas são divididas por macrofase, com as cores das macrofases.
4. Desenhe a linha vertical de hoje e o eixo de datas no topo.
5. Crie `ZoomDeEscala` com três escalas (semana, mês, trimestre), gravadas na URL (`escala`). A área do gráfico rola na horizontal; a coluna de nomes fica fixa.
6. Dica em cada trecho: macrofase, início e fim previstos, início e fim realizados e o desvio em dias.
7. Monte a página com `SeletorDeVisao`, `BarraFiltrosProcesso`, legenda das macrofases e paginação. Clicar na linha leva a `/processos/:id`.
8. Escreva os testes das funções puras e um teste de desenho do gráfico.

**Detalhes que não podem faltar**
- Processo sem `previsto_original` nos marcos mostra só a barra do realizado e a nota "sem previsão registrada".
- Retrocesso de etapa aparece como novo trecho da macrofase anterior; não apague o trecho antigo.
- Marco com `realizado_em` e `realizado_rastreio_em` diferentes usa `realizado_em` (o dado digitado vale); a divergência aparece na dica.
- A barra do realizado para em hoje (dia de Brasília); nunca desenhe realizado no futuro.
- Estados: carregando (esqueleto de barras), vazio ("Nenhum processo para mostrar") e erro.
- Em tela estreita, a coluna de nomes mostra só o código, e a rolagem horizontal fica dentro do gráfico, não na página.

**Pronto quando**
- [ ] Um processo de demonstração com histórico mostra as duas barras divididas por macrofase.
- [ ] `segmentosRealizados` e `segmentosPrevistos` têm teste com histórico simples, com retrocesso e sem previsão.
- [ ] As três escalas mudam a largura do dia e a URL.
- [ ] A dica mostra o desvio em dias.
- [ ] A linha de hoje aparece e o realizado não passa dela.
- [ ] O gráfico tem descrição textual para leitor de tela (por linha: "previsto de … a …, realizado até …").

**Como verificar**
`npm run test -- src/lib/processos/__tests__/segmentosGantt.test.ts` verde. Roteiro: abrir `/processos/linha-do-tempo`, trocar para "trimestre" e passar o mouse em um trecho. Conferência: `select count(*) from processo_etapa_historico where processo_id = '<id>';` é igual ao número de passagens somadas na barra do realizado.

**Não fazer**
- Não editar marcos por arrasto no gráfico.
- Não acrescentar biblioteca de Gantt.

### E350 — Criar o mapa de embarques
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E045, E195, E322, E336, E341
- **Contrato:** tela `/processos/mapa` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `MapaEmbarques`, `MarcadorEmbarque`, `PainelLateralEmbarque`; visão `vw_embarque_rastreio` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `local_logistico` (`plano/contrato/dados_02_referencia.md`); variável `VITE_MAPA_ESTILO_URL` (`plano/contrato/integracoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/ProcessosMapa.tsx`, `src/features/embarques/components/MapaEmbarques.tsx`, `src/features/embarques/components/MarcadorEmbarque.tsx`, `src/features/embarques/components/PainelLateralEmbarque.tsx`, `src/features/embarques/hooks/useEmbarquesNoMapa.ts`, `src/lib/embarques/posicaoNoMapa.ts`, `src/lib/embarques/__tests__/posicaoNoMapa.test.ts`

**O que fazer**
1. Em `useEmbarquesNoMapa`, busque em `vw_embarque_rastreio` os embarques em trânsito (situações `embarcado`, `em_transito`, `em_transbordo` e `chegou` do domínio `status_embarque`) e, em `local_logistico`, latitude e longitude da origem, do transbordo e do destino de cada um.
2. Em `posicaoNoMapa.ts`, escreva a função pura `posicaoDoEmbarque(embarque, locais)`: devolve a última posição conhecida (latitude e longitude do embarque); sem posição, as coordenadas do local do último evento; sem evento com local, as da origem. Devolve também `exata` (verdadeiro só no primeiro caso).
3. Crie `MapaEmbarques` sobre o componente de mapa da E322 (MapLibre, estilo de `VITE_MAPA_ESTILO_URL`). Um `MarcadorEmbarque` por embarque e uma linha ligando origem, transbordo (quando houver) e destino.
4. `MarcadorEmbarque`: ícone do modal; cor pelo desvio de ETA (no prazo, atrasado); contorno tracejado quando a posição não é exata. Marcadores próximos se agrupam com o número.
5. Clicar no marcador abre o `PainelLateralEmbarque`: processo (código, título e ligação), conhecimento, navio e viagem, origem e destino, ETD, ETA atual, primeira ETA e desvio, último evento com data e local, contêineres e situação do rastreio.
6. Monte a página com `SeletorDeVisao`, `BarraFiltrosProcesso` (restringe pelos processos filtrados) e a legenda. Ao lado do mapa, a lista dos embarques sem coordenada nenhuma, com o motivo.
7. Escreva os testes.

**Detalhes que não podem faltar**
- Regra do contrato: sem posição conhecida, o embarque aparece no último porto com evento. O painel diz "Posição aproximada: último evento em <local>, em <data>".
- A linha entre os portos é reta e ilustrativa. A legenda diz: "A linha liga os portos; não é a rota real do navio."
- Sem `VITE_MAPA_ESTILO_URL` configurada, ou se o mapa não carregar, mostre a mensagem do erro e a lista de embarques no lugar; a tela não quebra.
- O mapa não pede a localização do usuário.
- Teclado: a lista ao lado do mapa permite chegar a qualquer embarque sem usar o mapa; `Enter` em um item abre o painel.
- Vazio: "Nenhuma carga em trânsito agora", com ligação para `/embarques`.

**Pronto quando**
- [ ] Os embarques em trânsito dos dados de demonstração aparecem como marcadores.
- [ ] Embarque sem posição aparece no porto do último evento, com contorno tracejado.
- [ ] O painel lateral mostra os campos do passo 5 e a ligação para o processo.
- [ ] Sem estilo de mapa configurado, a lista aparece no lugar do mapa.
- [ ] `posicaoDoEmbarque` tem teste para os três casos.
- [ ] O filtro por fornecedor reduz os marcadores.

**Como verificar**
`npm run test -- src/lib/embarques/__tests__/posicaoNoMapa.test.ts` verde. Roteiro: abrir `/processos/mapa`, clicar em um marcador e conferir a ETA com `select eta, eta_original, ultima_latitude, ultima_longitude from embarque where id = '<id>';`.

**Não fazer**
- Não chamar serviço de posição de navio pelo navegador: a posição é a que o rastreio gravou.
- Não criar o mapa da rota de um embarque só (E366).

### E351 — Criar o assistente de novo processo: caminho do zero
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E049, E061, E063, E067, E175, E180, E181, E185, E308, E312, E313
- **Contrato:** tela `/processos/novo` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componente `AssistenteNovoProcesso`; funções `criar_processo`, `verificar_conformidade_produto` e `radar_saldo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `processo_importacao` e `processo_item` (`plano/contrato/dados_06_processo.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/ProcessoNovo.tsx`, `src/features/processos/components/AssistenteNovoProcesso.tsx`, `src/features/processos/schemas/novoProcesso.ts`, `src/features/processos/hooks/useCriarProcesso.ts`, `src/features/processos/hooks/useConformidadeItem.ts`, `src/features/processos/hooks/useRadarSaldo.ts`, `src/routes/papeisPorRota.ts`, `src/features/processos/components/__tests__/AssistenteNovoProcesso.test.tsx`

**O que fazer**
1. Em `papeisPorRota.ts`, confira que `/processos/novo` aceita só `buyer`, `coordinator` e `admin`.
2. Crie `AssistenteNovoProcesso` com os seis passos do contrato, o passo atual na URL (`passo`) e o rascunho guardado em `sessionStorage`: origem → empresa e modalidade → fornecedor e itens → rota e incoterm → parceiros → revisão.
3. Passo "origem": quatro cartões de escolha (do zero; de uma cotação aprovada; de uma simulação aprovada; de um documento). Nesta etapa só "do zero" funciona; os outros três aparecem desligados e são ligados na E352 e na E353. Abaixo dos cartões, duas ligações: "É uma recompra? Abra o processo anterior e use Duplicar para recompra" (`/processos/lista?situacao=concluido`; a recompra nasce por `duplicar_processo`, na E359) e "É mais um embarque de um pedido?" (`/pedidos`; o segundo embarque é aberto pelo pedido, na E354).
4. Passo "empresa e modalidade": `empresa_id`, `titulo`, `prioridade`, `responsavel_id`, `referencia_interna`, `data_necessidade` ("Quando a mercadoria precisa estar no estoque?") e `modalidade`. Ao lado da modalidade, mostre a tabela comparativa de direta, conta e ordem e encomenda do manual (seção 1.1): quem compra, quem registra a declaração, quem fecha o câmbio, de qual estado é o ICMS, que nota a empresa recebe. Fora da direta, peça `importador_registro_parceiro_id` (parceiro do tipo `trading`) e `trading_contrato_id` (contrato vigente dessa trading com a empresa e a modalidade).
5. Passo "fornecedor e itens": `fornecedor_principal_id`, `pais_origem_id` (sugerido pelo país do fornecedor), `moeda_id` e a tabela de itens com as colunas de `processo_item`: produto (opcional), descrição, descrição em inglês, NCM, quantidade, unidade, preço unitário, caixas, peso líquido, peso bruto, volume e preço nacional de referência.
6. Para cada item, `useConformidadeItem` mostra licenças, antidumping e alíquotas: com produto, chame `verificar_conformidade_produto(produto_id)`; sem produto, leia `ncm_exigencia` e `medida_defesa_comercial` pelos prefixos do NCM (e o país de origem) e `ncm_aliquota` vigente.
7. Passo "rota e incoterm": `modal`, `incoterm_id` (com a marca de recomendado e a orientação de `incoterm`), `local_incoterm`, `origem_id`, `destino_id`, `recinto_id`, `uf_desembaraco_id`, `uf_destino_id`, `beneficio_fiscal_id`, `frete_internacional`, `seguro_internacional`, `taxa_cambio_prevista`, `data_pedido`, `data_carga_pronta_prevista`, `etd`, `eta` e `cobertura_cambial` ("Haverá pagamento ao exterior por esta mercadoria?", ligado por padrão; desligado só para amostra ou reposição sem pagamento). Sugira a ETA somando ao ETD o `transit_tipico_dias` de `rota_logistica`.
8. Passo "parceiros": `despachante_id`, `agente_carga_id`, `seguradora_id` e `transportadora_id`, cada um com o seletor de parceiro (E313) filtrado pelo tipo.
9. Passo "revisão": resumo de tudo, avisos e o botão "Criar processo", que chama `criar_processo(dados)` (`useCriarProcesso`). Depois de criado, mostre o código, as licenças criadas (`licenca` do processo) e os riscos sugeridos (`processo_risco` com o título de `risco_catalogo`), com os botões "Abrir processo" e "Ver no Kanban". Diga que ele nasceu como rascunho, na coluna Planejamento, e vira ativo ao avançar a primeira etapa.
10. Valide cada passo com zod (`schemas/novoProcesso.ts`) e escreva os testes.

**Detalhes que não podem faltar**
- As chaves de `dados` são os nomes das colunas de `processo_importacao` e, em `itens`, os de `processo_item`. Confira com o comentário da função na migração da E175; se divergir, vale a migração. A tela não manda `tipo_compra` nem `consome_radar`: quem define é a função.
- Radar: `useRadarSaldo` chama `radar_saldo(empresa_id, na_data)` com a data prevista de chegada. Se o valor do processo em dólar passar do saldo, mostre o aviso "Este processo estoura o limite do Radar em US$ X" no passo de rota e na revisão. É aviso; quem registra o movimento previsto é `criar_processo`.
- O valor consome o limite do Radar nas três modalidades, menos quando não há cobertura cambial. Em conta e ordem conta para a empresa como adquirente e, em encomenda, como encomendante, além do limite da trading (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1): mostre essa frase ao lado do campo de cobertura cambial.
- Carga pronta ou ETD dentro de parada de fábrica (`feriado` da China, tipo `parada_fabrica`) gera aviso com o nome da parada.
- Avisos do manual ao escolher a modalidade: contrato e vínculo no Portal Único antes do registro; incentivo do estado da trading não vale na conta e ordem; adiantar dinheiro além do sinal na encomenda pode requalificar a operação.
- Item com licença antes do embarque ou com antidumping fica marcado na tabela e entra na lista de avisos da revisão.
- Erro de `criar_processo` aparece na revisão com o código; o rascunho não é perdido.

**Pronto quando**
- [ ] Os seis passos avançam e voltam sem perder dados, e recarregar a página mantém o rascunho.
- [ ] A tabela comparativa das modalidades aparece ao lado do campo.
- [ ] Item com NCM que tem exigência ou antidumping mostra o aviso antes de criar.
- [ ] O aviso do Radar aparece quando o valor passa do saldo.
- [ ] "Criar processo" chama `criar_processo` uma vez e mostra código, licenças e riscos; os dados levam `cobertura_cambial` e `data_necessidade`.
- [ ] Assistente, financeiro, diretor e leitor não abrem a rota.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AssistenteNovoProcesso.test.tsx` verde. Roteiro: como comprador, criar um processo do zero com um item; conferir `select codigo, status, modalidade from processo_importacao order by created_at desc limit 1;` (`rascunho`) e `select count(*) from processo_checklist_item where processo_id = '<id>';` (maior que zero) e `select count(*) from processo_marco where processo_id = '<id>';` (maior que zero).

**Não fazer**
- Não inserir em `processo_importacao` nem em `processo_item` com `insert`: a criação é só por `criar_processo`.
- Não ligar os caminhos de cotação, simulação e documento (E352, E353).
- Não gravar a conformidade na tela: `criar_processo` roda `verificar_conformidade_processo`.

### E352 — Completar o assistente: caminhos por cotação e por simulação
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E081, E083, E084, E156, E157, E176, E351
- **Contrato:** tela `/processos/novo` (`plano/contrato/telas_1_acesso_inicio_processos.md`); funções `criar_processo_de_cotacao` e `criar_processo_de_simulacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `rfq`, `cotacao_fornecedor` e `cotacao_fornecedor_item` (`plano/contrato/dados_05_sourcing.md`); tabelas `simulacao_custo` e `simulacao_item` (`plano/contrato/dados_09_financeiro_custos.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/AssistenteNovoProcesso.tsx`, `src/features/processos/schemas/novoProcesso.ts`, `src/features/processos/hooks/useCriarProcesso.ts`, `src/features/processos/hooks/useOrigensDeProcesso.ts`, `src/features/processos/components/__tests__/AssistenteCotacaoSimulacao.test.tsx`

**O que fazer**
1. Em `useOrigensDeProcesso`, crie duas consultas. Cotações: `rfq` com `cotacao_vencedora_id` preenchida e `processo_id` nulo, `status` da cotação igual a `aprovada`, junto com a `cotacao_fornecedor` vencedora e o fornecedor. Simulações: `simulacao_custo` com `status = 'aprovada'` e `processo_id` nulo.
2. No passo "origem", ligue o cartão "De uma cotação aprovada": ao escolher, abre a lista de cotações (código do pedido de cotação, título, fornecedor, data, validade). Aceite também a entrada direta por `?cotacao=<id da cotacao_fornecedor>` na URL.
3. Caminho por cotação: preencha os passos seguintes com o que a cotação traz. Fornecedor, moeda, incoterm, porto de embarque e percentual de sinal ficam travados (vêm de `cotacao_fornecedor`). Os itens vêm de `cotacao_fornecedor_item`: para cada item, o usuário escolhe a faixa de quantidade cotada e o preço acompanha a faixa. Empresa, modalidade, data de necessidade, cobertura cambial, rota e parceiros são preenchidos como no caminho do zero.
4. Na revisão do caminho por cotação, chame `criar_processo_de_cotacao(cotacao_id, dados)`, com os dados complementares em `dados`. Preço, moeda e quantidade são lidos da cotação pela função, não do que a tela mandar: a tela manda só a faixa escolhida de cada item, em `dados.itens`, com o `cotacao_fornecedor_item_id`. Depois de criado, mostre o código do processo e o código do pedido (`pedido_exterior`) aberto junto.
5. Ligue o cartão "De uma simulação aprovada": lista de simulações (código, nome, fornecedor, custo total, data de referência). Aceite também `?simulacao=<id>`.
6. Caminho por simulação: a função aceita como complemento só o título, a cobertura cambial e a data de necessidade; peça os três. Mostre os passos dois a quatro em modo leitura, com o que a simulação define (empresa, modalidade, fornecedor, itens, modal, incoterm, origem, destino, estados e benefício), e o passo de parceiros com a nota "Os parceiros são informados no processo, depois de criado".
7. Na revisão do caminho por simulação, chame `criar_processo_de_simulacao(simulacao_id, dados)`, com `dados` levando título, cobertura cambial e data de necessidade. Depois de criado, mostre o código e o custo previsto gravado.
8. A conformidade dos itens (E351, passo 6) e o aviso do Radar aparecem nos dois caminhos.
9. Estenda `useCriarProcesso` para escolher a função pelo caminho e escreva os testes.

**Detalhes que não podem faltar**
- Cotação com `valida_ate` no passado aparece na lista com o selo "vencida" e não pode ser escolhida (`CX045`): ofereça a ligação para a cotação, com "Peça a atualização ao fornecedor".
- Só aparece o que ainda não virou processo. Se a função recusar porque outro usuário criou antes, mostre a mensagem do banco e a ligação para o processo existente.
- As chaves aceitas em `dados` por `criar_processo_de_cotacao` são as da migração da E176; confira antes de montar o objeto.
- Simulação com data de referência em regime tributário diferente do atual mostra o aviso da simulação (campo `avisos`) na revisão.
- Campo travado mostra de onde veio ("da cotação <código>", "da simulação <código>") e não pode ser editado.
- As listas vazias dizem o que fazer: "Nenhuma cotação com vencedora escolhida. Abra uma cotação em /cotacoes" e "Nenhuma simulação aprovada. Faça uma em /simulador/nova".

**Pronto quando**
- [ ] Os dois cartões do passo "origem" estão ligados e as listas carregam.
- [ ] `?cotacao=<id>` e `?simulacao=<id>` abrem o assistente já no caminho certo.
- [ ] No caminho por cotação, trocar a faixa de quantidade troca o preço do item.
- [ ] A revisão chama `criar_processo_de_cotacao` com `cotacao_id` e `dados`, uma vez.
- [ ] A revisão do caminho por simulação chama `criar_processo_de_simulacao` com o id e só os três complementos.
- [ ] Cotação ou simulação que já virou processo não aparece na lista; cotação vencida não abre o assistente.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AssistenteCotacaoSimulacao.test.tsx` verde. Roteiro: com a simulação aprovada dos dados de demonstração, abrir `/processos/novo?simulacao=<id>` e criar. Conferência: `select status, processo_id from simulacao_custo where id = '<id>';` devolve `virou_processo` e o id; `select count(*) from custo_lancamento where processo_id = '<id do processo>' and tipo = 'previsto';` é maior que zero.

**Não fazer**
- Não copiar itens e preços na tela para depois chamar `criar_processo`: nestes caminhos a cópia é feita pelas funções.
- Não aprovar cotação nem simulação aqui (E415 e E433).

### E353 — Completar o assistente: caminho por documento lido por IA
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E035, E204, E271, E272, E281, E314, E351
- **Contrato:** tela `/processos/novo`, regra "no caminho por documento" (`plano/contrato/telas_1_acesso_inicio_processos.md`); função de borda `processo-criar-de-documento` (`plano/contrato/integracoes.md`, seção 2.4); tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`); decisão DEC-13 (`plano/00_VISAO_E_ARQUITETURA.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/AssistenteNovoProcesso.tsx`, `src/features/processos/components/RevisaoCamposLidos.tsx` (interno do assistente), `src/features/processos/schemas/processoDeDocumento.ts`, `src/features/processos/hooks/useProcessoDeDocumento.ts`, `src/features/processos/components/__tests__/AssistenteDocumento.test.tsx`

**O que fazer**
1. Leia `supabase/functions/processo-criar-de-documento/schema.ts` (E281) e espelhe a entrada e a saída das duas ações, `propor` e `confirmar`, em `schemas/processoDeDocumento.ts`. Não invente campo.
2. No passo "origem", ligue o cartão "De um documento". Ao escolher, mostre o envio de arquivos (E314): de um a cinco PDFs de pedido, proforma ou invoice, com o tipo de cada um escolhido pelo usuário (códigos de `documento_tipo`). Aviso fixo: "Envie juntos todos os documentos da mesma compra."
3. Em `useProcessoDeDocumento`, envie os arquivos ao bucket `documentos` e grave cada `anexo` com `entidade_tipo = 'processo_importacao'` e um `entidade_id` provisório (uuid gerado pela tela), igual para todos os arquivos do rascunho. Quem liga os arquivos ao processo criado é a ação `confirmar` da E281; a tela não altera a linha de `anexo`. Depois, chame `supabase.functions.invoke('processo-criar-de-documento', { body: { acao: 'propor', anexos: [{ anexo_id, documento_tipo_codigo }] } })`.
4. Enquanto a função trabalha, mostre o progresso ("lendo 2 documentos…") e o botão "Cancelar".
5. Com a resposta (`proposta`, `campos_incertos`, `divergencias_entre_documentos`, `candidatos`), abra a revisão dos campos lidos: o PDF de um lado (visualizador da E314) e os campos do outro, agrupados nos passos do assistente (empresa e modalidade; fornecedor e itens; rota e incoterm).
6. Cada campo mostra o valor lido, a confiança em percentual (a função devolve de 0 a 1) e o documento de origem. Campo listado em `campos_incertos` fica em destaque e precisa ser corrigido ou marcado "conferido". Campo que a função não achou aparece vazio, com a marca "não encontrado".
7. Cada item de `divergencias_entre_documentos` mostra os dois valores, lado a lado, com o documento de cada um; o usuário escolhe um ou digita outro. O fornecedor é escolhido entre os `candidatos.fornecedor`; sem candidato, o campo fica vazio para o seletor da E313.
8. Revisão humana obrigatória: o botão "Usar estes dados" só libera quando todo campo incerto foi tratado, toda divergência foi resolvida e o usuário marcou a caixa "Conferi os dados com os documentos".
9. Depois da revisão, siga os passos normais do assistente, preenchidos e editáveis, com as mesmas verificações (conformidade, Radar, feriados). Na revisão final, chame a função com `acao: 'confirmar'`, `dados` (no formato de `criar_processo`), os `anexos` com os `dados_extraidos` revisados e `revisado: true`. Mostre o processo criado (`codigo`) e os documentos ligados.
10. Escreva os testes com as respostas da função simuladas.

**Detalhes que não podem faltar**
- Nada é gravado em `processo_importacao` antes da confirmação do usuário (regra do contrato: "só cria depois da confirmação"). Quem cria é a ação `confirmar`; a tela não chama `criar_processo` neste caminho.
- IA não configurada (resposta 503, `IA_NAO_CONFIGURADA`) ou teto de gasto atingido: o cartão "De um documento" mostra a mensagem devolvida e a ligação "Criar do zero".
- PDF sem texto (digitalizado): a proposta vem sem aquele documento, com o aviso `DOCUMENTO_SEM_TEXTO`. Mostre "Este arquivo não tem texto legível; preencha os campos à mão" e mantenha o arquivo anexado.
- Arquivo que não é PDF, ou acima do limite de tamanho do envio, é recusado antes de chamar a função.
- Se a resposta de `confirmar` trouxer `documentos_pendentes`, mostre quais documentos não foram ligados e o botão "Tentar ligar de novo", que repete `confirmar` com o `processo_id` devolvido.
- Erro ou tempo esgotado em `propor`: mostre o que falhou, mantenha os arquivos enviados e ofereça "Tentar de novo" e "Preencher à mão".
- Sair do assistente depois do envio deixa anexos de rascunho sem processo: avise antes de sair. Nada é apagado pela tela.
- Nunca preencha campo com palpite: o que a função não devolveu fica vazio.

**Pronto quando**
- [ ] Enviar dois PDFs grava dois anexos de rascunho e chama `propor` uma vez, com os dois.
- [ ] Cada campo lido mostra valor, confiança e documento de origem.
- [ ] Com campo incerto sem conferir ou divergência sem escolha, o botão "Usar estes dados" fica desligado.
- [ ] Sem marcar a caixa de conferência, não é possível seguir.
- [ ] `confirmar` é chamada uma vez, com `revisado: true`, só na revisão final.
- [ ] Com a função respondendo `IA_NAO_CONFIGURADA`, o cartão mostra a mensagem e não abre o envio.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AssistenteDocumento.test.tsx` verde. Roteiro, com a chave de IA configurada no ambiente local: enviar uma proforma em PDF, corrigir um campo, confirmar e criar. Conferência: `select extraido_por, situacao from processo_documento where processo_id = '<id>';` devolve `ia_revisada` e `recebido`. Sem a chave: o cartão mostra "Leitura por IA não configurada".

**Não fazer**
- Não chamar provedor de IA pelo navegador: só a função de borda.
- Não pular a revisão humana, mesmo com confiança de 100%.
- Não criar fornecedor, produto ou NCM a partir do documento.

### E354 — Criar a lista e o detalhe de pedidos de compra
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E117, E118, E120, E147, E177, E192, E195, E290, E311, E314, E351
- **Contrato:** telas `/pedidos` e `/pedidos/:id` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaPedidos`, `BarraSaldoPedido`, `CabecalhoPedido`, `TabelaItensPedido`, `AlocacaoEmProcessos`, `LinhaProducao`, `GerarDocumentoPedido`, e `BotaoLinkFornecedor` da aba Pedidos; visão `vw_pedido_saldo`; visão `vw_fornecedor_credito`; funções `criar_processo`, `alocar_item_pedido`, `gerar_parcelas_pedido`, `cancelar_pedido` e `criar_link_publico` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `gerar-pdf` (`plano/contrato/integracoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/pedidos/Pedidos.tsx`, `src/pages/pedidos/PedidoDetalhe.tsx`, `src/features/pedidos/components/TabelaPedidos.tsx`, `src/features/pedidos/components/BarraSaldoPedido.tsx`, `src/features/pedidos/components/CabecalhoPedido.tsx`, `src/features/pedidos/components/TabelaItensPedido.tsx`, `src/features/pedidos/components/AlocacaoEmProcessos.tsx`, `src/features/pedidos/components/LinhaProducao.tsx`, `src/features/pedidos/components/GerarDocumentoPedido.tsx`, `src/features/pedidos/components/BotaoLinkFornecedor.tsx`, `src/features/pedidos/hooks/usePedidos.ts`, `src/features/pedidos/hooks/usePedido.ts`, `src/features/processos/components/AssistenteNovoProcesso.tsx`, `src/locales/pt/pedidos.json`, `src/features/pedidos/components/__tests__/pedidos.test.tsx`

**O que fazer**
1. `/pedidos`: `TabelaPedidos` sobre a `TabelaDados`, lendo `vw_pedido_saldo` com paginação no servidor. Uma linha por pedido, que se abre para mostrar os itens. Colunas: código, fornecedor, data, situação, situação da produção, próxima data e a `BarraSaldoPedido`. Filtros na URL: busca, fornecedor, situação (`status_pedido`), período e "com saldo a embarcar".
2. `BarraSaldoPedido`: barra em quatro partes (pedido, alocado, embarcado, recebido), com os números na dica e em texto para leitor de tela.
3. `/pedidos/:id`: `CabecalhoPedido` (código, fornecedor, situação, datas do pedido e da proforma, incoterm e local, condição de pagamento com `pct_sinal`, `gatilho_sinal` e `gatilho_saldo`, carga pronta prometida e atual) e as ações. Havendo linha em `vw_fornecedor_credito` para o fornecedor, mostre a faixa "Crédito em aberto com este fornecedor", com o motivo e, para quem vê valores, o valor.
4. `TabelaItensPedido`: itens de `pedido_item`, com descrição, descrição em inglês, referência do fornecedor, NCM, quantidade, unidade, embalagem, quantidade alocada e recebida, e saldo.
5. `AlocacaoEmProcessos`: lista os processos que embarcam o pedido (`processo_item` ligado aos itens, com código e etapa do processo). Ação "Alocar em processo": escolher os itens e as quantidades e (a) um processo existente, chamando `alocar_item_pedido(pedido_item_id, processo_id, quantidade)` para cada item, ou (b) "processo novo", que leva a `/processos/novo?pedido=<id>`, também para embarque parcial.
6. No `AssistenteNovoProcesso`, aceite `?pedido=<id>`: preencha fornecedor, moeda e incoterm com os do pedido e liste os itens com a quantidade a embarcar (padrão: o saldo). Cada item vai em `dados.itens` com o `pedido_item_id`: `criar_processo` cria os itens e liga ao pedido na mesma transação. Não chame `alocar_item_pedido` depois, senão o item entra duas vezes. Quando a carga já andou (segundo embarque de um pedido em produção, por exemplo), pergunte em que etapa ela está, exija a justificativa e mande `etapa_inicial_codigo`: o processo nasce ativo nessa etapa, com os marcos já feitos copiados do pedido.
7. `LinhaProducao`: linha do tempo de `producao_acompanhamento` do pedido (data, marco do domínio `marco_producao`, percentual, descrição, nova data de carga pronta, atraso em dias, fonte) com as fotos anexadas. Formulário "Registrar andamento" para quem pode gravar.
8. `GerarDocumentoPedido`: chama `gerar-pdf` com `{ tipo: 'pedido_compra', id }` (formato do `schema.ts` da E290) e abre o endereço devolvido; pedido em rascunho sai com a marca "DRAFT". `BotaoLinkFornecedor`: chama `criar_link_publico('pedido', pedido_id, validade_dias)` e mostra o endereço `/publico/pedido/<token>` uma única vez, com "Copiar".
9. Ações de situação: "Enviar ao fornecedor" (grava `status = 'enviado'`) e "Registrar confirmação" (pede `numero_proforma`, `data_proforma` e `data_carga_pronta_prometida`; grava `status = 'confirmado'` e, em seguida, chama `gerar_parcelas_pedido(pedido_id)`, que cria o sinal e o saldo). Se a geração falhar, a confirmação fica gravada: mostre o erro e o botão "Gerar parcelas", que repete só a função. "Cancelar pedido", para `coordinator` e `admin`: motivo obrigatório e `cancelar_pedido(pedido_id, motivo)`, que recusa com `CX052` quando há pagamento enviado sem tratamento; antes, mostre o que será desfeito (alocações em processos não embarcados e parcelas não pagas).
10. Mostre os pagamentos do pedido (`pagamento_exterior` com `pedido_id`), só para comprador, coordenador, financeiro, diretor e administrador (G19): para os demais a consulta não é feita. Escreva os testes.

**Detalhes que não podem faltar**
- Preço unitário e valor total só aparecem para quem `comex_ve_financeiro()` é verdadeiro; para os demais, monte o `select` sem essas colunas.
- `alocar_item_pedido` recusa quantidade acima do saldo mais a tolerância: mostre a mensagem do banco na linha do item.
- O PDF do pedido e o link do fornecedor são documento operacional para terceiro: não dependem de exceção de exportação (`plano/contrato/dados_00_convencoes.md`, seção 3).
- O token aparece uma vez; depois, só validade e número de acessos, para quem lê `link_publico` (coordenador, diretor, administrador).
- Assistente registra andamento de produção (G14) e não muda a situação do pedido.
- Atraso: quando `data_pronta_informada` passa da data prometida, a linha de produção mostra "atraso de N dias" em vermelho.
- No passo 6 é tudo ou nada: se um item passar do saldo, a função recusa e nenhum processo é criado. Mostre a mensagem do banco e mantenha o rascunho do assistente.

**Pronto quando**
- [ ] A lista pagina no servidor e a linha abre os itens com o saldo.
- [ ] A barra de saldo mostra as quatro quantidades.
- [ ] Registrar confirmação chama `gerar_parcelas_pedido` uma vez, e repetir não duplica parcela.
- [ ] "Cancelar pedido" chama `cancelar_pedido` e não aparece para o comprador.
- [ ] Processo aberto com `?pedido=` leva `pedido_item_id` nos itens e não chama `alocar_item_pedido`; com a etapa informada, leva `etapa_inicial_codigo` e a justificativa.
- [ ] Alocar em processo existente chama `alocar_item_pedido` por item e atualiza o saldo.
- [ ] Alocar acima do saldo mostra o erro do banco.
- [ ] "Gerar link" mostra o endereço uma vez e o botão de copiar.
- [ ] O leitor não vê preço nem valor.

**Como verificar**
`npm run test -- src/features/pedidos/components/__tests__/pedidos.test.tsx` verde. Roteiro: abrir um pedido de demonstração, alocar parte de um item em um processo; conferir `select quantidade, quantidade_alocada from pedido_item where id = '<id>';` e a linha nova em `processo_item` com `pedido_item_id` igual.

**Não fazer**
- Não atualizar `quantidade_alocada` com `update`: quem mantém o saldo é `alocar_item_pedido` e os gatilhos.
- Não criar a tela pública do fornecedor (E463).
- Não criar pedido novo aqui: a criação fica na aba Pedidos do processo (E363).

### E355 — Criar a lista de embarques e o cadastro em lote
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E127, E128, E178, E195, E254, E263, E272, E311, E312, E313, E314
- **Contrato:** tela `/embarques` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaEmbarques`, `FiltroSituacaoRastreio`, `DialogoNovoEmbarque`; visão `vw_embarque_rastreio`; funções `criar_embarque` e `validar_numero_conteiner` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `embarque` e `conteiner` (`plano/contrato/dados_07_logistica.md`); funções de borda `rastreio-registrar`, `documento-extrair` e `fonte-logcomex-rastreio` (`plano/contrato/integracoes.md`); `pesquisa/01_logcomex_e_52wmb.md`, seções "Cadastro de embarque" e "Atualização"; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/embarques/Embarques.tsx`, `src/features/embarques/components/TabelaEmbarques.tsx`, `src/features/embarques/components/FiltroSituacaoRastreio.tsx`, `src/features/embarques/components/DialogoNovoEmbarque.tsx`, `src/features/embarques/hooks/useEmbarques.ts`, `src/features/embarques/hooks/useCadastrarEmbarque.ts`, `src/features/embarques/schemas/embarque.ts`, `src/lib/planilhaCsv.ts`, `public/modelos/embarques.csv`, `src/locales/pt/embarques.json`, `src/features/embarques/components/__tests__/embarques.test.tsx`, `src/lib/__tests__/planilhaCsv.test.ts`

**O que fazer**
1. `TabelaEmbarques` sobre a `TabelaDados`, lendo `vw_embarque_rastreio` com paginação no servidor. Colunas: processo, conhecimento (BL ou AWB), armador, navio e viagem, origem e destino, ETD, ETA atual, primeira ETA, desvio, último evento com data, situação do rastreio, contêineres e situação do embarque.
2. `FiltroSituacaoRastreio`: ativo, verificando, não encontrado e concluído. Mais os filtros de busca, modal, armador, destino e período de ETA, todos na URL.
3. `DialogoNovoEmbarque` com três vias, em abas: digitação, PDF do BL e planilha. Recebe `processoId` opcional; sem ele, pede o processo.
4. Via digitação: `modal`; uma chave entre `bl_master`, `bl_house`, `numero_reserva`, contêiner, `awb` e `codigo_rastreio_courier`; `armador_id` (parceiro do tipo `armador` ou `cia_aerea`); `navio`, `viagem`, `origem_id`, `destino_id`, `etd`, `eta`, `free_time_dias` e a lista de contêineres (número e tipo). Valide com zod (`schemas/embarque.ts`).
5. Via PDF do BL: envie o arquivo (E314), chame `documento-extrair` com `{ anexo_id, documento_tipo_codigo: 'BL' }` (formato do `schema.ts` da E272) e preencha o formulário da via digitação com o cabeçalho lido (`numero_bl`, `navio`, `viagem`, portos, pesos, volumes e contêineres), mostrando a confiança de cada campo. O usuário revisa e salva. PDF sem texto devolve `DOCUMENTO_SEM_TEXTO`: mostre a mensagem e deixe o formulário para digitação.
6. Via planilha: crie `planilhaCsv.ts` com `lerCsv(arquivo)`, que devolve cabeçalho e linhas, aceita separador `;` ou `,` e aspas. Publique o modelo `public/modelos/embarques.csv` com as colunas `processo_codigo`, `modal`, `bl_master`, `bl_house`, `numero_reserva`, `awb`, `conteineres` (separados por `|`), `armador_scac`, `navio`, `viagem`, `origem_unlocode`, `destino_unlocode`, `etd`, `eta` e `free_time_dias`. Mostre a prévia com a validação por linha e grave só as linhas válidas.
7. `useCadastrarEmbarque`: chama `criar_embarque(processo_id, dados)`, que grava embarque e contêineres juntos e valida o número de cada um. É tudo ou nada: com um contêiner inválido (`CX060`) nada é gravado, e o formulário fica como estava, para correção. Na planilha, uma chamada por linha.
8. Ações da linha: "Ativar rastreio" (chama `rastreio-registrar` com o embarque) e "Desativar rastreio" (grava `rastreio_ativo = false` e `rastreio_situacao = 'desligado'`).
9. Bloco "Achados automaticamente", só quando a fonte de rastreio ativa em `fonte_dados` é a Logcomex e está configurada: lista os embarques achados pela operação correspondente de `fonte-logcomex-rastreio` (E254), com "Aceitar" (pede o processo e registra) e "Rejeitar".
10. Escreva os testes.

**Detalhes que não podem faltar**
- Número de contêiner: quatro letras e sete dígitos, com dígito verificador conferido por `validar_numero_conteiner`; inválido mostra "Número de contêiner inválido (dígito verificador)" e não grava.
- Para ativar rastreio por BL, MBL ou reserva, o armador é obrigatório (`pesquisa/01_logcomex_e_52wmb.md`, "Cadastro de embarque").
- Depois de ativar, a situação fica "verificando" por até 10 dias; a linha mostra há quantos dias e o botão "Tentar de novo". Passado o prazo, "não encontrado", com a orientação de conferir armador e número.
- Planilha: até 1.000 linhas por arquivo; linha com processo inexistente, contêiner inválido ou sem chave fica fora e aparece na lista de erros com o número da linha. Reenviar o mesmo arquivo não duplica: embarque com o mesmo processo e o mesmo BL ou a mesma reserva é pulado, com aviso.
- Cadastro e rastreio: comprador, coordenador e administrador (G16). Os demais papéis só leem.
- Fonte de rastreio não configurada: o botão "Ativar rastreio" fica desligado, com a dica "Nenhuma fonte de rastreio configurada", e o cadastro manual continua funcionando.

**Pronto quando**
- [ ] A lista filtra pelas quatro situações de rastreio, pela URL.
- [ ] Cadastrar por digitação chama `criar_embarque` uma vez e grava o embarque e os contêineres.
- [ ] Contêiner com dígito errado é recusado na tela e pelo banco.
- [ ] A via PDF preenche o formulário e exige salvar à mão.
- [ ] A planilha modelo com três linhas, uma errada, grava duas e lista um erro.
- [ ] "Ativar rastreio" chama `rastreio-registrar` e a linha passa a "verificando".

**Como verificar**
`npm run test -- src/lib/__tests__/planilhaCsv.test.ts src/features/embarques/components/__tests__/embarques.test.tsx` verde. Roteiro: cadastrar um embarque com o contêiner `CSQU3054383` (dígito verificador certo): grava. Tentar com `CSQU3054384`: a tela recusa. Conferência: `select validar_numero_conteiner('CSQU3054383'), validar_numero_conteiner('CSQU3054384');` devolve verdadeiro e falso; `select count(*) from conteiner where numero = 'CSQU3054383';` devolve 1.

**Não fazer**
- Não chamar a API da Logcomex nem de agregador pelo navegador.
- Não acrescentar biblioteca de planilha: nesta etapa a planilha é CSV.
- Não inserir em `embarque` nem em `conteiner` com `insert`: a gravação é por `criar_embarque`.
- Não gravar evento de rastreio aqui (E366).

### E356 — Criar o painel de free time e sobreestadia
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E128, E130, E178, E195, E311, E314, E316
- **Contrato:** tela `/conteineres` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaFreeTime` e `ResumoSobreestadia`; visão `vw_conteiner_free_time`; funções `registrar_evento_rastreio` e `calcular_free_time` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `sobreestadia` (`plano/contrato/dados_07_logistica.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/conteineres/Conteineres.tsx`, `src/features/embarques/components/TabelaFreeTime.tsx`, `src/features/embarques/components/ResumoSobreestadia.tsx`, `src/features/embarques/hooks/useFreeTime.ts`, `src/features/embarques/hooks/useRegistrarDevolucaoVazio.ts`, `src/features/embarques/components/__tests__/freeTime.test.tsx`

**O que fazer**
1. Em `useFreeTime`, leia `vw_conteiner_free_time` com paginação no servidor, ordenado por dias restantes, do menor para o maior.
2. `TabelaFreeTime` sobre a `TabelaDados`. Colunas: contêiner, tipo, processo, armador, porto ou terminal, descarga, fim do free time, dias restantes, faixa, diária e valor acumulado estimado.
3. A faixa vem pronta da visão (folga, atenção, vencendo, vencido). Mostre como selo com cor e texto; a linha vencida mostra "vencido há N dias".
4. Filtros na URL: situação (as quatro faixas), armador, porto e período de chegada. Acima da tabela, quatro contadores, um por faixa, que filtram ao clicar.
5. "Salvar como visão": use as visões salvas da E316 com `tela = '/conteineres'`.
6. Ação "Registrar devolução do vazio": diálogo com data e hora, local e comprovante (envio da E314). Em `useRegistrarDevolucaoVazio`, chame `registrar_evento_rastreio` com `embarque_id`, `conteiner_id`, `codigo = 'vazio_devolvido'`, `ocorrido_em`, `e_previsao = false` e `local_bruto` (quem digitou é gravado pelo banco); depois, `calcular_free_time(embarque_id)`.
7. Mostre em cada linha como o prazo é contado: "o dia da descarga conta como primeiro dia" ou "conta a partir do dia seguinte" (`embarque.free_time_conta_dia_base`). Ação "Ajustar contagem", para `buyer`, `coordinator` e `admin`: muda a marca conforme o contrato do armador, grava em `embarque` e chama `calcular_free_time(embarque_id)`.
8. `ResumoSobreestadia`: lê `sobreestadia` e mostra, por tipo (`demurrage`, `detention`, `armazenagem`), o total previsto, o total cobrado e o contestado, e a lista das cobranças abertas com a ligação para o processo.
9. Escreva os testes.

**Detalhes que não podem faltar**
- Diária, valor acumulado e o `ResumoSobreestadia` só aparecem para quem `comex_ve_financeiro()` é verdadeiro. Os demais veem datas, dias e faixa.
- Contêiner devolvido sai da visão (ela lista só os não devolvidos): depois do registro, a linha some e o aviso confirma "Devolução registrada".
- Registrar devolução: comprador, coordenador e administrador; o assistente também, porque lança evento manual de rastreio (G16).
- A data da devolução não pode ser futura nem anterior à descarga; mostre o erro no campo.
- Free time sem dias informados aparece com "sem free time informado" e a ligação para a aba Embarque do processo.
- Os termos demurrage e detention ganham a dica do glossário (E319).
- A tela não recalcula valor: o valor estimado vem de `calcular_free_time`, no banco.

**Pronto quando**
- [ ] A tabela mostra os contêineres de demonstração ordenados por dias restantes.
- [ ] Os quatro contadores somam o total e filtram ao clicar.
- [ ] Registrar devolução chama `registrar_evento_rastreio` e depois `calcular_free_time`.
- [ ] Data futura ou anterior à descarga é recusada.
- [ ] Desligar "o dia da descarga conta" empurra o fim do free time em um dia, depois de `calcular_free_time`.
- [ ] O leitor não vê diária, valor nem o resumo.
- [ ] O filtro "vencido" pode ser salvo como visão.

**Como verificar**
`npm run test -- src/features/embarques/components/__tests__/freeTime.test.tsx` verde. Roteiro: registrar a devolução de um contêiner; conferir `select status, data_devolucao_vazio from conteiner where id = '<id>';` (`vazio_devolvido` e a data) e `select count(*) from rastreio_evento where conteiner_id = '<id>' and codigo = 'vazio_devolvido';` devolve 1. Repetir o mesmo registro não cria segunda linha (gravação idempotente pelo hash).

**Não fazer**
- Não gravar `data_devolucao_vazio` com `update`: use `registrar_evento_rastreio`.
- Não calcular demurrage na tela.

### E357 — Criar a central de documentos e a lista de ocorrências
- **Fase:** F21 · **Tipo:** tela
- **Depende de:** E123, E195, E311, E321
- **Contrato:** telas `/documentos` e `/ocorrencias` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaDocumentosPendentes`, `FiltroTipoDocumento`, `TabelaOcorrencias`, `QuadroPorStatus`, `GraficoPorTipo`; visão `vw_documento_pendente` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `ocorrencia` (`plano/contrato/dados_06_processo.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/documentos/Documentos.tsx`, `src/features/documentos/components/TabelaDocumentosPendentes.tsx`, `src/features/documentos/components/FiltroTipoDocumento.tsx`, `src/features/documentos/hooks/useDocumentosPendentes.ts`, `src/pages/ocorrencias/Ocorrencias.tsx`, `src/features/processos/components/TabelaOcorrencias.tsx`, `src/features/processos/components/QuadroPorStatus.tsx`, `src/features/processos/components/GraficoPorTipo.tsx`, `src/features/processos/hooks/useOcorrencias.ts`, `src/features/documentos/components/__tests__/documentosPendentes.test.tsx`, `src/features/processos/components/__tests__/ocorrencias.test.tsx`

**O que fazer**
1. `/documentos`: em `useDocumentosPendentes`, leia `vw_documento_pendente` com paginação no servidor, ordenado por prazo.
2. `TabelaDocumentosPendentes` sobre a `TabelaDados`. Colunas: processo, tipo de documento, situação, etapa que exige, prazo, dias de atraso e quem deve fornecer. Clicar na linha leva a `/processos/:id/documentos`.
3. `FiltroTipoDocumento`: múltipla escolha com os tipos ativos de `documento_tipo`, por `ordem`. Mais os filtros de situação (`pendente`, `solicitado`, `recebido`, `em_conferencia`, `com_divergencia`), processo e emissor (domínio `emissor_documento`). Todos na URL.
4. Acima da tabela, três contadores que filtram ao clicar: pendentes, em conferência e com divergência.
5. `/ocorrencias`: em `useOcorrencias`, leia `ocorrencia` com o código e o título do processo, com paginação no servidor e filtros na URL: busca, tipo (`tipo_ocorrencia`), severidade, situação (`status_ocorrencia`), responsável e período de abertura.
6. `TabelaOcorrencias`: código, processo, tipo, severidade, título, aberta em, responsável, parceiro, impacto em dias, impacto em reais, situação e prazo de solução.
7. `QuadroPorStatus`: os mesmos dados em colunas, uma por valor de `status_ocorrencia`, com cartões (código, título, severidade, processo, idade). Sem arrasto. A troca entre tabela e quadro vai para a URL (`visao`).
8. `GraficoPorTipo`: barras com a contagem por tipo no período filtrado, com o componente de gráfico da E321.
9. Clicar em uma ocorrência leva a `/processos/:id/riscos`. Escreva os testes das duas telas.

**Detalhes que não podem faltar**
- As duas telas são de consulta: enviar documento, conferir e abrir ou encerrar ocorrência acontecem dentro do processo (E368 e E379).
- `impacto_custo_brl` só aparece para quem `comex_ve_financeiro()` é verdadeiro.
- Documento com prazo vencido aparece em vermelho, com "N dias de atraso". Ocorrência `critica` ou `alta` aberta fica no topo quando a ordenação é a padrão.
- Estados das duas telas: carregando, erro com "Tentar de novo" e vazio. O vazio de documentos diz "Nenhum documento pendente. Os documentos exigidos por etapa aparecem aqui"; o de ocorrências diz "Nenhuma ocorrência registrada".
- O gráfico tem tabela equivalente para leitor de tela.
- Os tipos e situações vêm de `src/dominio/valores.ts`, com rótulos de `src/locales/pt/dominios.json`.

**Pronto quando**
- [ ] `/documentos` lista os documentos pendentes de demonstração e filtra por tipo e situação.
- [ ] Os contadores de documentos filtram ao clicar.
- [ ] `/ocorrencias` mostra tabela e quadro com os mesmos registros.
- [ ] O gráfico por tipo soma o mesmo total da tabela filtrada.
- [ ] O leitor não vê o impacto em reais.
- [ ] As ligações levam à aba certa do processo.

**Como verificar**
`npm run test -- src/features/documentos/components/__tests__/documentosPendentes.test.tsx src/features/processos/components/__tests__/ocorrencias.test.tsx` verde. Conferência: `select count(*) from vw_documento_pendente;` é igual ao total mostrado em `/documentos` sem filtro; `select status, count(*) from ocorrencia group by status;` bate com as colunas do quadro.

**Não fazer**
- Não permitir envio, aprovação ou edição nestas telas.
- Não mover ocorrência de situação por arrasto.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

Pontos ainda abertos. O executor relata na PR o que encontrar.

- E355: "planilha" não tem formato definido; adotado CSV. Os "embarques achados automaticamente" não têm tabela: a tela depende da operação de `fonte-logcomex-rastreio` (E254).

