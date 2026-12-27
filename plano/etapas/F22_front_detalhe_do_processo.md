# F22 — Front: detalhe do processo

Objetivo da fase: entregar a página `/processos/:id`, com tudo sobre uma importação em um lugar: cabeçalho com as ações, trilha de etapas, faixa de prazos e as doze abas do contrato (resumo, itens, pedidos e produção, embarque e rastreio, documentos, aduana e fiscal, financeiro, custos, qualidade, riscos e ocorrências, lista de verificação e histórico), mais a lista de recebimentos e a conferência no celular. Antes desta fase precisam estar prontos: o banco inteiro (F02 a F13); as funções de borda `documento-extrair`, `documento-conferir`, `rastreio-registrar` e `gerar-pdf` (F16 e F17); a fundação do front (F19); e a F21, de onde vêm o `CartaoProcesso`, o `DialogoMoverEtapa`, a `GavetaProcesso`, o `PainelOrientacaoEtapa`, o `AssistenteNovoProcesso`, o `DialogoNovoEmbarque`, a `LinhaProducao` e o leitor de CSV. No fim da fase, um processo pode ser conduzido do planejamento ao encerramento só pela tela. Como conferir a fase inteira: `supabase db reset && npm run verificar` verde; abrir um processo de demonstração com o usuário coordenador das sementes da E031 e passar pelas doze abas, todas carregando; repetir com o usuário leitor: as abas Financeiro e Custos não aparecem e nenhuma outra mostra cartão de valor. Repetir com o comprador: as doze abas aparecem, e em Financeiro ele não tem botão de liberar.

Contrato desta fase: `plano/contrato/telas_1_acesso_inicio_processos.md` (regras gerais, tela `/processos/:id` e as abas, telas `/recebimentos` e `/recebimentos/:id`), `plano/contrato/dados_06_processo.md`, `plano/contrato/dados_07_logistica.md`, `plano/contrato/dados_08_aduana_fiscal.md`, `plano/contrato/dados_09_financeiro_custos.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/dados_01_base_e_transversais.md` (parte B), `plano/contrato/integracoes.md`, `plano/contrato/permissoes.md` e `plano/05_MANUAL_DA_IMPORTACAO.md`.

## Regras comuns da fase

Valem para todas as etapas deste arquivo. Cada etapa cita esta seção na linha "Contrato".

1. **Nomes vêm dos tipos gerados.** Coluna de visão e de tabela e argumento de função são os de `src/integrations/supabase/types.ts`. Se faltar um campo que a tela precisa, pare, registre em `PROGRESSO.md` (seção "Achados") e não crie visão, coluna nem função.
2. **A casca da página já existe.** A E308 criou uma página para cada rota do contrato, inclusive para cada aba. Os caminhos citados aqui seguem o molde; se a casca estiver em outro caminho, edite a casca existente e não crie arquivo duplicado.
3. **Reutilize a fundação e a F21.** Estados (E310), `TabelaDados` (E311), campos (E312), seletores (E313), envio de arquivo e visualizadores (E314), comentário e atividades (E315), etiquetas e visões salvas (E316), dicas (E319), gráficos (E321), mapa (E322). Não recrie.
4. **Papéis.** Use os valores do enum `app_role`: `admin`, `diretor`, `coordinator`, `buyer`, `finance`, `assistente`, `viewer`. Quem grava em cada tabela é o que diz o grupo da tabela em `plano/contrato/permissoes.md` (G14 processo, G16 logística, G17 frete, G18 aduana, G19 financeiro, G09 compra, G24 colaboração). A tela esconde o botão de quem não pode; o banco decide. Erro de permissão do banco vira mensagem.
5. **Valores financeiros.** A tela não mostra valores a leitor e assistente. É apresentação, não segurança: o banco deixa todo papel com acesso ao Comex ler preço de item, valor da mercadoria e frete (decisão D-13); o que é restrito de verdade está em tabela que eles não leem (G05, G08, G19 e G20). Pergunte `usePermissoes().veFinanceiro` (E307) e, quando for falso, monte o `select` sem as colunas de valor e mostre "—" com a dica "Seu papel não vê valores". As abas Financeiro e Custos só abrem para `buyer`, `finance`, `coordinator`, `diretor` e `admin`; o que cada um grava nelas está nas E374 a E377. Documento não é escondido por conter preço: quem lê o processo lê a invoice.
6. **Modalidade.** Em conta e ordem e em encomenda, a tela mostra quem é o importador de registro (a trading de `importador_registro_parceiro_id`) e trata como "informado pela trading" o que a trading executa (`plano/05_MANUAL_DA_IMPORTACAO.md`, seções 1.1 e 3).
7. **Cada aba carrega sozinha.** A aba é rota filha de `/processos/:id`; os dados dela só são buscados quando ela abre, com chave `['processo', id, '<aba>']`. Toda gravação mostra sucesso ou o motivo da falha e invalida as chaves afetadas.
8. **Exportar e link público** nascem desligados. **Nada é apagado:** nenhuma tela chama `delete`, salvo para tirar etiqueta (`etiqueta_vinculo`); "excluir" é cancelar com motivo.
9. **Textos** em `src/locales/pt/<módulo>.json`; **domínios** de `src/dominio/valores.ts`, com rótulos de `src/locales/pt/dominios.json`.
10. **Testes** em pastas `__tests__` ao lado do código, com o cliente Supabase simulado: fluxo principal, estado de erro e o que cada papel vê.

### E358 — Criar a estrutura do detalhe: cabeçalho, trilha de etapas, faixa de prazos e abas
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E114, E126, E194, E308, E309, E310, E338, E343
- **Contrato:** tela `/processos/:id` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `CabecalhoProcesso`, `TrilhaDeEtapas`, `FaixaDePrazos` e `AbasProcesso`; visões `vw_processo_resumo` e `vw_processo_prazos` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `processo_etapa_historico` (`plano/contrato/dados_06_processo.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/ProcessoDetalhe.tsx`, `src/features/processos/components/CabecalhoProcesso.tsx`, `src/features/processos/components/TrilhaDeEtapas.tsx`, `src/features/processos/components/FaixaDePrazos.tsx`, `src/features/processos/components/AbasProcesso.tsx`, `src/features/processos/hooks/useProcessoContexto.tsx`, `src/features/processos/hooks/useTempoPorEtapa.ts`, `src/routes/AppRoutes.tsx`, `src/routes/papeisPorRota.ts`, `src/features/processos/components/__tests__/ProcessoDetalhe.test.tsx`

**O que fazer**
1. Em `AppRoutes.tsx`, deixe as doze rotas de aba como filhas de `/processos/:id`, com `ProcessoDetalhe` como moldura (`<Outlet />`). Caminhos, sem mudar: `resumo`, `itens`, `pedidos`, `embarque`, `documentos`, `aduana`, `financeiro`, `custos`, `qualidade`, `riscos`, `checklist` e `historico`. A rota `/processos/:id` sem aba redireciona para `resumo`.
2. Em `papeisPorRota.ts`, restrinja `/processos/:id/financeiro` e `/processos/:id/custos` a `buyer`, `finance`, `coordinator`, `diretor` e `admin` (a lista `ROLES_VALORES` da E308).
3. Em `ProcessoDetalhe`, carregue `useProcessoResumo(id)` (E343) e entregue o processo às abas por contexto (`useProcessoContexto`). Assine o Realtime de `processo_importacao` com o filtro `id=eq.<id>` e, a cada aviso, invalide `['processo', id]`.
4. `CabecalhoProcesso`: código, título, selo da etapa atual, semáforo de saúde com os motivos (o mesmo do `CartaoProcesso`), responsável, modalidade, modal e prioridade. Mostre a situação quando for `rascunho`, `pausado` (com `motivo_pausa`), `cancelado` (com `motivo_cancelamento`) ou `concluido`. Reserve à direita o espaço das ações (E359).
5. Em conta e ordem e em encomenda, o cabeçalho ganha a linha "Importador de registro: <nome da trading>" e o papel da empresa ("adquirente" ou "encomendante").
6. `TrilhaDeEtapas`: as etapas ativas que se aplicam ao modal e à modalidade do processo, na ordem. Etapa já percorrida mostra o tempo que o processo ficou nela; a atual fica destacada, com "há N dias" e a cor contra o SLA; as futuras ficam esmaecidas. O tempo vem de `useTempoPorEtapa(id)`, que soma `permanencia_horas` (já sem os dias de pausa) de `processo_etapa_historico` por etapa.
7. `FaixaDePrazos`: os três próximos prazos do processo em `vw_processo_prazos` (vencidos primeiro, depois por data), cada um com tipo, descrição, data e "faltam N dias" ou "vencido há N dias". Clicar leva à aba onde o prazo se resolve.
8. `AbasProcesso`: as doze abas como ligações de rota, com contador em Lista de verificação (`pendencias_abertas`) e em Riscos e ocorrências (`alertas_abertos`). Financeiro e Custos só aparecem para os cinco papéis do passo 2.
9. Estados da moldura: carregando (esqueleto do cabeçalho e das abas), erro com "Tentar de novo" e "Processo não encontrado", com ligação para `/processos`, quando o id não existe ou o usuário não pode ver.
10. Escreva os testes.

**Detalhes que não podem faltar**
- Trocar de aba não recarrega o cabeçalho nem a trilha; cada aba busca só os dados dela.
- Etapa visitada mais de uma vez (retrocesso) mostra o tempo somado e a marca "2 passagens".
- Se outro usuário mover o processo com a página aberta, cabeçalho e trilha se atualizam e aparece o aviso "Este processo foi movido para <etapa>".
- Tela estreita: as abas viram faixa com rolagem horizontal própria (a página não rola de lado); a trilha recolhe para "Etapa N de M: <nome>", com botão de abrir.
- O título da página no navegador é "<código> · <título>" e a trilha de navegação do layout mostra "Processos > <código>".
- Digitar no endereço uma aba que o papel não pode abrir leva ao estado sem permissão (E310), não a erro.

**Pronto quando**
- [ ] `/processos/:id` redireciona para `/processos/:id/resumo`.
- [ ] As doze abas aparecem para o coordenador e para o comprador, e dez para o leitor e para o assistente.
- [ ] A trilha destaca a etapa atual e mostra o tempo das anteriores.
- [ ] A faixa mostra três prazos, com o vencido em primeiro.
- [ ] Processo em conta e ordem mostra a linha do importador de registro.
- [ ] Id inexistente mostra "Processo não encontrado".
- [ ] Um aviso simulado do Realtime atualiza o cabeçalho.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/ProcessoDetalhe.test.tsx` verde. Roteiro: abrir `/processos/<id de demonstração>`; conferir a trilha com `select e.nome, sum(h.permanencia_horas) from processo_etapa_historico h join kanban_etapa e on e.id = h.de_etapa_id where h.processo_id = '<id>' group by e.nome, e.ordem order by e.ordem;`.

**Não fazer**
- Não escrever conteúdo de aba (E360 em diante) nem as ações do cabeçalho (E359).
- Não buscar no carregamento da moldura os dados de todas as abas.

### E359 — Criar as ações do cabeçalho: avançar, pausar, cancelar, duplicar, seguir e link público
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E033, E113, E174, E175, E192, E195, E288, E290, E339, E340, E351, E358
- **Contrato:** linha "Ações do cabeçalho" da tela `/processos/:id` (`plano/contrato/telas_1_acesso_inicio_processos.md`); funções `validar_saida_etapa`, `mover_processo_etapa`, `pausar_processo`, `retomar_processo`, `cancelar_processo`, `duplicar_processo`, `seguir_processo`, `criar_link_publico`, `revogar_link_publico` e `usuario_pode_exportar` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `gerar-pdf` (`plano/contrato/integracoes.md`); visão `vw_fornecedor_credito`; tabelas `processo_importacao` e `processo_participante` (`plano/contrato/dados_06_processo.md`), `link_publico` e `configuracao_sistema` (`plano/contrato/dados_01_base_e_transversais.md`); grupos G14 e G26 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/CabecalhoProcesso.tsx`, `src/features/processos/components/AcoesProcesso.tsx` (interno do cabeçalho), `src/features/processos/hooks/useAcoesProcesso.ts`, `src/features/processos/schemas/acoesProcesso.ts`, `src/features/processos/components/DialogoCancelarProcesso.tsx` (interno do cabeçalho), `src/features/processos/components/DialogoDuplicarProcesso.tsx` (interno do cabeçalho), `src/features/processos/components/__tests__/AcoesProcesso.test.tsx`

**O que fazer**
1. "Avançar etapa": botão ao lado do selo da etapa, com o nome da próxima etapa aplicável ("Avançar para Inspeção"). Chama `validar_saida_etapa`; sem pendência, pede confirmação e usa `useMoverProcesso` (E339); com pendência, abre o `DialogoMoverEtapa` (E340). A chamada manda `origem = 'botao'` e, em `de_etapa_id`, a etapa mostrada na tela; `CX021` avisa que outra pessoa já moveu e recarrega. Ao lado, o menu "Mover para outra etapa…", com as etapas que se aplicam ao processo (voltar pede justificativa; pular só com forçar), pelo mesmo `resolverSoltura` da E339. Visível para `buyer`, `coordinator` e `admin`. Para `diretor`, no lugar dos dois, "Decidir avanço": só aparece quando `validar_saida_etapa` devolve `pode_sair = false` e abre o diálogo para forçar a próxima etapa.
2. Processo em `rascunho` não tem botão de ativar: ele vira `ativo` ao avançar a primeira etapa. Mostre no cabeçalho o selo "Rascunho", o mesmo do cartão.
3. "Pausar": diálogo com o motivo obrigatório; chama `pausar_processo(processo_id, motivo)`. "Retomar": chama `retomar_processo(processo_id)`. As duas para `buyer`, `coordinator` e `admin`. O diálogo de pausar avisa: "A contagem da etapa para; free time, exigência e vencimento de pagamento continuam correndo."
4. "Cancelar": só `coordinator` e `admin`. O diálogo mostra primeiro o que será desfeito (quantidades que voltam ao pedido, pagamentos ainda não enviados, valor previsto no Radar) e o que impede (pagamento já enviado sem tratamento registrado, carga embarcada). Sem impedimento, pede o motivo (20 caracteres no mínimo) e a digitação do código do processo, e chama `cancelar_processo(processo_id, motivo)`. As recusas `CX042` e `CX043` aparecem no diálogo.
5. "Duplicar para recompra", para `buyer`, `coordinator` e `admin`: diálogo com título (sugerido: "Recompra de <título>"), data de necessidade e cobertura cambial ("Haverá pagamento ao exterior?", ligado por padrão). Havendo crédito em aberto do fornecedor em `vw_fornecedor_credito`, mostre antes de confirmar. Chama `duplicar_processo(processo_id, dados)` e abre o processo novo, onde quantidades e datas são ajustadas. A recusa `CX044` (fornecedor não homologado ou cotação vencida) aparece no diálogo. Diga o que não é copiado: datas, pagamentos, documentos, embarque e custos realizados.
6. "Seguir" e "Deixar de seguir", para todos os papéis, inclusive leitor: chama `seguir_processo(processo_id, seguir)`, só para a própria pessoa. A situação atual vem de `processo_participante`.
7. "Gerar dossiê em PDF": só é desenhado quando `usuario_pode_exportar('/processos/:id')` devolve verdadeiro. Chama `gerar-pdf` com `{ tipo: 'dossie_processo', id }` e abre o endereço devolvido.
8. "Criar link público": só aparece quando a chave `link_publico_processo_ativo` de `configuracao_sistema` está verdadeira e o papel é `buyer`, `coordinator` ou `admin`. Diálogo com validade em dias (padrão 30, máximo 90); chama `criar_link_publico('processo', processo_id, validade_dias)` e mostra uma única vez o endereço `/publico/processo/<token>`, com "Copiar".
9. Para `coordinator`, `diretor` e `admin`, e para quem criou algum link (que lê só os próprios), liste os links do processo (`link_publico`): quem criou, validade, acessos, último acesso e se foi revogado. "Revogar" pede o motivo e chama `revogar_link_publico(link_id, motivo)`; aparece para `coordinator`, `admin` e para quem criou o link.
10. Valide os formulários com zod (`schemas/acoesProcesso.ts`) e escreva os testes.

**Detalhes que não podem faltar**
- Toda ação mostra sucesso ou o motivo da falha; pausar, cancelar e revogar pedem confirmação. Depois de cada ação, invalide `['processo', id]` e `['processos','kanban']`.
- Cancelar não apaga: o processo sai do quadro, os alertas abertos expiram e ele continua aberto pelo endereço, em modo leitura, com o motivo no cabeçalho.
- Processo pausado mostra "Pausado: <motivo>" e o semáforo cinza, que vem do banco.
- O diálogo do link público avisa: "O link nunca mostra preço, custo, margem nem dado bancário; só os documentos marcados como compartilháveis."
- Com a chave do link desligada, a ação não aparece para ninguém (decisão D-08: quem liga é o dono).
- O dossiê é exportação: sem exceção vigente, o botão não existe. A função `gerar-pdf` confere de novo e registra a geração.
- Ações que o papel não pode fazer não aparecem; se o banco recusar mesmo assim, a mensagem do banco é mostrada.

**Pronto quando**
- [ ] "Avançar etapa" sem pendência move o processo; com pendência abre o diálogo.
- [ ] Pausar e cancelar sem motivo não chamam a função. Nenhuma ação do cabeçalho grava `status` com `update` (teste confere as chamadas).
- [ ] O diálogo de cancelar mostra o que será desfeito e, com carga embarcada, o impedimento, sem deixar confirmar.
- [ ] Cancelar só aparece para coordenador e administrador.
- [ ] "Duplicar para recompra" chama `duplicar_processo` uma vez e abre o processo novo; `CX044` aparece no diálogo.
- [ ] Sem exceção de exportação, não há botão de dossiê.
- [ ] Com a chave do link desligada, não há "Criar link público"; ligada, o endereço aparece uma vez.
- [ ] "Seguir" e "Deixar de seguir" chamam `seguir_processo`, e o leitor consegue seguir.
- [ ] O diretor só vê "Decidir avanço" quando há pendência.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AcoesProcesso.test.tsx` verde. Roteiro: pausar um processo com o motivo "aguardando fornecedor"; conferir `select status, motivo_pausa, saude from processo_importacao where id = '<id>';` (`pausado`, o motivo e `cinza`). Retomar e conferir `status = 'ativo'`. Conferência da chave: `select chave, valor from configuracao_sistema where chave like 'link_publico%';`.

**Não fazer**
- Não mudar `etapa_id` nem `status` com `update`.
- Não criar as telas públicas (E463).
- Não ligar a chave do link público por código ou por carga.

### E360 — Criar a aba Resumo
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E194, E313, E343, E344, E358
- **Contrato:** tela `/processos/:id/resumo` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `CartaoPartes`, `CartaoRota`, `CartaoValores`, `ChecklistDaEtapaAtual`, `AlertasDoProcesso` e `OrientacaoDaEtapa`; visão `vw_processo_resumo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `processo_importacao` (`plano/contrato/dados_06_processo.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaResumo.tsx`, `src/features/processos/components/CartaoPartes.tsx`, `src/features/processos/components/CartaoRota.tsx`, `src/features/processos/components/CartaoValores.tsx`, `src/features/processos/components/OrientacaoDaEtapa.tsx`, `src/features/processos/hooks/useAtualizarProcesso.ts`, `src/features/processos/components/__tests__/AbaResumo.test.tsx`

**O que fazer**
1. Monte `AbaResumo` em duas colunas (uma em tela estreita). Esquerda: `CartaoPartes`, `CartaoRota`, `CartaoValores` e o espaço da `LinhaDoTempoMarcos` (E361). Direita: `OrientacaoDaEtapa`, `ChecklistDaEtapaAtual` e `AlertasDoProcesso` (os dois últimos são os da E343).
2. `CartaoPartes`: empresa, com o papel dela pela modalidade (importadora, adquirente ou encomendante); fornecedor, com ligação para `/fornecedores/:id`; trading e contrato, quando a modalidade não é direta, com o rótulo "importador de registro"; despachante; agente de carga; seguradora; transportadora; responsável.
3. Parte ainda sem cadastro mostra "não definido" e, para quem edita, o botão "Definir", com o seletor de parceiro (E313) filtrado pelo tipo.
4. `CartaoRota`: modal; incoterm e local; origem e destino; recinto; estado de desembaraço e estado de destino; benefício fiscal. Abaixo, as datas principais: pedido, carga pronta prevista, ETD, ETA (com a primeira ETA e o desvio), chegada, registro da declaração, desembaraço e entrega.
5. `CartaoValores`, só para quem `comex_ve_financeiro()` é verdadeiro: mercadoria (na moeda), frete, seguro, CIF em dólar, taxa de câmbio prevista, custo previsto, custo realizado e custo médio por unidade. Para todos os papéis, os totais da carga que a visão traz: quantidade, peso, volume e caixas.
6. `OrientacaoDaEtapa`: o primeiro bloco da orientação da etapa atual (`kanban_etapa.orientacao_md`) e o botão "Ver orientação completa", que abre o `PainelOrientacaoEtapa` (E344) com o contexto do processo.
7. Mostre no topo da coluna direita o próximo marco que a visão informa.
8. Em `useAtualizarProcesso`, crie a mutação que grava uma coluna por vez em `processo_importacao` (parceiros e campos de rota), com volta em caso de erro. Quando o modal mudar, um gatilho do banco refaz a lista de verificação: não chame `instanciar_checklist_etapa` pela tela; só rebusque a lista e avise "A lista de verificação foi ajustada ao novo modal". Edição só para `buyer`, `coordinator` e `admin`.
9. Escreva os testes.

**Detalhes que não podem faltar**
- Empresa, modalidade e fornecedor aparecem em modo leitura: a lista de verificação, as licenças e o movimento do Radar nasceram deles em `criar_processo`.
- As datas do `CartaoRota` não são editadas aqui: têm a ligação "editar na linha do tempo" (E361), porque a fonte delas são os marcos.
- Cada cartão carrega e falha sozinho.
- Em conta e ordem e em encomenda, sem `trading_contrato_id` (a coluna do processo; os termos do contrato, em `trading_contrato`, só são lidos por quem o G05 deixa), mostre o aviso do manual: "Conta e ordem e encomenda exigem contrato e vínculo no Portal Único antes do registro da declaração."
- Benefício fiscal escolhido mostra o texto de riscos do benefício (`beneficio_fiscal_uf.riscos_md`) em dica.
- Leitor e assistente veem partes, rota, totais da carga, orientação, lista de verificação e alertas, sem valores.

**Pronto quando**
- [ ] Os seis componentes aparecem com um processo de demonstração.
- [ ] O `CartaoValores` não mostra dinheiro para leitor e assistente.
- [ ] "Definir" grava o despachante e o cartão passa a mostrar o nome.
- [ ] Em conta e ordem, a trading aparece como importador de registro.
- [ ] Erro ao buscar os alertas não esconde os outros cartões.
- [ ] O comprador edita o local do incoterm; o financeiro não vê o botão de editar.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AbaResumo.test.tsx` verde. Roteiro: definir o agente de carga pela tela e conferir `select agente_carga_id, updated_by from processo_importacao where id = '<id>';`.

**Não fazer**
- Não desenhar a linha do tempo de marcos (E361).
- Não permitir trocar modalidade, empresa ou fornecedor aqui.
- Não gravar várias colunas em uma chamada sem necessidade: uma mudança, uma gravação.

### E361 — Criar a linha do tempo de marcos
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E111, E116, E173, E216, E360
- **Contrato:** componente `LinhaDoTempoMarcos` da aba Resumo e da tela `/publico/processo/:token` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `processo_marco` e `marco_tipo` (`plano/contrato/dados_06_processo.md`); funções `registrar_marco` e `recalcular_previsoes_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); marcadores em `pesquisa/01_logcomex_e_52wmb.md`, "Eventos e dados do rastreio"; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/processos/components/LinhaDoTempoMarcos.tsx`, `src/features/processos/hooks/useMarcosProcesso.ts`, `src/lib/processos/situacaoMarco.ts`, `src/lib/processos/__tests__/situacaoMarco.test.ts`, `src/pages/processos/abas/AbaResumo.tsx`, `src/features/processos/components/__tests__/LinhaDoTempoMarcos.test.tsx`

**O que fazer**
1. Em `useMarcosProcesso(id)`, leia `processo_marco` com `marco_tipo` (`codigo`, `nome`, `nome_en`, `ordem`, `etapa_codigo`, `vem_do_rastreio`, `aplica_modais`), ordenado por `marco_tipo.ordem`. Exponha duas mutações: `registrar_marco(processo_id, marco_codigo, data, 'manual')` e a de replanejar, que grava `previsto_atual`, `observacao` e `origem = 'manual'` em `processo_marco` e depois chama `recalcular_previsoes_processo(processo_id)`.
2. Em `situacaoMarco.ts`, escreva a função pura que devolve o marcador e o texto de cada marco. Marcadores: `ocorrido` (tem data realizada), `atual` (o primeiro sem data realizada depois do último ocorrido), `pendente` (futuro, com previsão) e `estimado` (`origem = 'estimativa'`, sem previsão confirmada). Textos: "cumprido em dd/MM", "cumprido com N dias de atraso", "previsto para dd/MM", "atrasado N dias" (sem realizado e com a previsão atual no passado) e "sem data".
3. Crie `LinhaDoTempoMarcos` como componente de apresentação, com as propriedades `marcos`, `modo` (`edicao` ou `leitura`) e `idioma` (`pt` usa `nome`; `en` usa `nome_en`). Lista vertical agrupada pela etapa (`etapa_codigo`). Cada linha: marcador com ícone e texto, nome do marco, três datas (previsto, atual e realizado) e o selo de origem (`manual`, `rastreio`, `sistema`, `parceiro`, `estimativa`).
4. A coluna "atual" só aparece quando `previsto_atual` difere de `previsto_original`, com a diferença em dias.
5. Divergência com o rastreio: quando `realizado_em` e `realizado_rastreio_em` existem e caem em dias diferentes, mostre as duas datas lado a lado: a digitada e "Rastreio informa dd/MM (N dias de diferença)" e, no modo `edicao`, a ação "Usar a data do rastreio", que pede confirmação e chama `registrar_marco` com essa data e origem `manual`. Quando só existe `realizado_rastreio_em`, mostre essa data como realizada, com o selo "rastreio".
6. No modo `edicao`, para `buyer`, `coordinator` e `admin`: "Registrar" (data e hora, padrão agora) e "Replanejar" (nova previsão e motivo obrigatório, gravado em `observacao`). A previsão do marco `chegada` não se replaneja aqui: a fonte é `embarque.eta`, e o processo e o marco são cópias. No lugar do botão, a ligação "Alterar a ETA no embarque", para `/processos/:id/embarque`.
7. Encaixe o componente na `AbaResumo`, no modo `edicao`, com os dados de `useMarcosProcesso`.
8. Escreva os testes.

**Detalhes que não podem faltar**
- Regra do contrato: data digitada por pessoa nunca é sobrescrita pelo rastreio. A tela nunca grava `realizado_rastreio_em` e sempre mostra as duas datas quando divergem.
- `previsto_original` não é editável em nenhum modo.
- Data realizada no futuro é recusada no campo ("A data realizada não pode ser futura").
- Marco que não se aplica ao modal do processo (`aplica_modais`) não aparece.
- Depois de registrar ou replanejar, invalide `['processo', id]`, os prazos e `['processos','kanban']`: as datas-resumo do processo e a ETA do cartão mudam. Marco físico (embarcado, chegada, descarregado e os demais que vêm do rastreio) pode mover o cartão de etapa mesmo com pendência: rebusque o processo e, se a etapa mudou, avise "O processo avançou para <etapa>; as pendências seguem com ele".
- O componente não busca dados: é reutilizado na tela pública (E463), em modo `leitura` e com o idioma do link.
- A lista usa lista ordenada (`ol`); o marcador nunca depende só da cor.

**Pronto quando**
- [ ] Os marcos do processo de demonstração aparecem na ordem de `marco_tipo.ordem`, agrupados por etapa.
- [ ] `situacaoMarco` tem teste para cumprido, cumprido com atraso, previsto, atrasado, estimado e sem data.
- [ ] Marco com as duas datas diferentes mostra a divergência e a ação de usar a data do rastreio.
- [ ] "Registrar" chama `registrar_marco` com origem `manual`.
- [ ] "Replanejar" grava a nova previsão e chama `recalcular_previsoes_processo`; no marco `chegada` aparece a ligação para o embarque, e não o botão.
- [ ] No modo `leitura`, nenhum botão aparece.

**Como verificar**
`npm run test -- src/lib/processos/__tests__/situacaoMarco.test.ts src/features/processos/components/__tests__/LinhaDoTempoMarcos.test.tsx` verde. Roteiro: registrar o marco `embarcado` com a data de ontem; conferir `select m.realizado_em, m.origem, m.realizado_rastreio_em from processo_marco m join marco_tipo t on t.id = m.marco_tipo_id where m.processo_id = '<id>' and t.codigo = 'embarcado';` (`origem = 'manual'`; `realizado_rastreio_em` continua como estava).

**Não fazer**
- Não gravar `realizado_em` com `update`: use `registrar_marco`.
- Não criar marco fora do catálogo `marco_tipo`.
- Não recalcular previsões na tela.

### E362 — Criar a aba Itens
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E046, E057, E119, E146, E177, E180, E312, E313, E355, E358
- **Contrato:** tela `/processos/:id/itens` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaItensProcesso`, `SeloConformidadeItem` e `TotaisDeCarga`; tabela `processo_item` (`plano/contrato/dados_06_processo.md`); tabela `classificacao_fiscal_parecer` (`plano/contrato/dados_08_aduana_fiscal.md`); funções `alocar_item_pedido` e `verificar_conformidade_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); avisos de ocupação em `plano/contrato/motor_de_custo.md`, seção 3.10; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaItens.tsx`, `src/features/processos/components/TabelaItensProcesso.tsx`, `src/features/processos/components/SeloConformidadeItem.tsx`, `src/features/processos/components/TotaisDeCarga.tsx`, `src/features/processos/hooks/useItensProcesso.ts`, `src/features/processos/schemas/itemProcesso.ts`, `public/modelos/itens_processo.csv`, `src/features/processos/components/__tests__/AbaItens.test.tsx`

**O que fazer**
1. Em `useItensProcesso(id)`, leia `processo_item` por `ordem`, com produto (código e nome), NCM (código e descrição), unidade, código do pedido de origem e número do contêiner. Sem as colunas de valor para quem não as vê.
2. `TabelaItensProcesso` com edição em linha para `buyer`, `coordinator` e `admin`: descrição, descrição em inglês, quantidade, unidade, preço unitário, caixas, peso líquido, peso bruto, volume, contêiner, fabricante, país de origem e preço nacional de referência. Cada célula grava ao sair dela, com validação zod (`schemas/itemProcesso.ts`) e volta em caso de erro.
3. `SeloConformidadeItem`: selo "Licença" quando `exige_licenca` (ligação para a aba Aduana) e selo "Antidumping" quando `tem_antidumping` (a dica mostra a medida de `medida_defesa_comercial` para o NCM e o país); sem nenhum dos dois, "Sem exigência".
4. Menu "Adicionar item" com as três origens do contrato. Do cadastro: seletor de produto (E313), que traz descrição, NCM, unidade e embalagem de `produto`. Do pedido: escolha do pedido e do item com saldo, chamando `alocar_item_pedido(pedido_item_id, processo_id, quantidade)`. Digitado: linha em branco. Nas origens "cadastro" e "digitado", insira em `processo_item` com a próxima `ordem`.
5. "Importar de planilha": use `lerCsv` (E355) e publique o modelo `public/modelos/itens_processo.csv`, com as colunas `descricao`, `descricao_en`, `ncm`, `quantidade`, `unidade`, `preco_unitario`, `caixas`, `peso_liquido_kg`, `peso_bruto_kg` e `cbm`. Mostre a prévia com o erro de cada linha (NCM que não existe em `ncm`, unidade que não existe, número inválido) e grave só as linhas válidas.
6. Depois de adicionar item ou de mudar NCM ou país de origem, chame `verificar_conformidade_processo(processo_id)` e atualize os selos.
7. "Reclassificar NCM com parecer", para item com produto: diálogo com o novo NCM, `fundamento_md` (obrigatório), `ncm_alternativas`, `consulta_formal_numero`, `validado_por_parceiro_id`, `validado_em`, `risco` e anexo. Grave o novo `classificacao_fiscal_parecer` com `vigente = true`, marque `vigente = false` no parecer anterior do produto, atualize `processo_item.ncm_id` e rode a verificação do passo 6.
8. `TotaisDeCarga`: soma de quantidade, caixas, peso bruto, peso líquido e volume. Ocupação do contêiner: seletor de `tipo_conteiner` (padrão: o tipo dos contêineres do embarque, se houver) e os percentuais de volume (`volume_util_m3`) e de peso (`carga_max_kg`), dizendo qual limite estoura primeiro.
9. "Remover item", para `coordinator` e `admin`: pede o motivo e cancela a linha (`cancelado_em`, `cancelado_por`, `motivo_cancelamento`). Item que veio de pedido devolve antes a quantidade ao saldo, com `alocar_item_pedido` e quantidade zero; se a carga já embarcou, a função recusa (`CX051`) e nada é cancelado.
10. Escreva os testes.

**Detalhes que não podem faltar**
- Item que veio de pedido: quantidade só muda por `alocar_item_pedido`, que recusa acima do saldo mais a tolerância. Item já embarcado não muda de quantidade (`CX051`). A mensagem do banco aparece na linha.
- `valor_total` e `economia_pct` são colunas geradas: nunca envie.
- Item com produto e parecer vigente não deixa editar o NCM na célula: só por "Reclassificar". Item digitado, sem produto, tem NCM editável; para reclassificar com parecer é preciso antes ligar um produto.
- Ocupação abaixo de 70% mostra "Avaliar carga fracionada"; acima de 100%, "A carga não cabe neste contêiner" (os mesmos avisos do motor de custo).
- Leitor e assistente leem a tabela sem preço, valor e preço nacional de referência.
- O evento de revisão de NCM para o Gifts é publicado pelo banco (gatilho da E293). A tela não publica evento.
- Vazio: "Nenhum item neste processo", com as três opções de adicionar.

**Pronto quando**
- [ ] As três formas de adicionar item gravam e aparecem na tabela.
- [ ] Editar a quantidade de um item digitado grava ao sair da célula.
- [ ] Alocar acima do saldo do pedido mostra o erro do banco.
- [ ] A planilha modelo com uma linha errada grava as outras e lista o erro.
- [ ] Reclassificar grava o parecer, troca o NCM do item e atualiza os selos.
- [ ] Os totais e a ocupação batem com a soma dos itens.
- [ ] O leitor não vê colunas de valor.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AbaItens.test.tsx` verde. Roteiro: adicionar um item do cadastro e conferir `select count(*) from processo_item where processo_id = '<id>';` e, para item com exigência, `select count(*) from licenca where processo_id = '<id>';` maior que zero depois da verificação.

**Não fazer**
- Não gravar `quantidade_alocada` do pedido pela tela.
- Não marcar `exige_licenca` nem `tem_antidumping` pela tela: quem marca é `verificar_conformidade_processo`.
- Não ler XLSX: a planilha é CSV, como na E355.

### E363 — Criar a aba Pedidos e produção
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E076, E077, E085, E117, E118, E120, E177, E190, E192, E195, E219, E313, E314, E354, E358
- **Contrato:** tela `/processos/:id/pedidos` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `ListaPedidosDoProcesso`, `ConferenciaProforma`, `LinhaProducao` e `BotaoLinkFornecedor`; visão `vw_fornecedor_credito`; funções `criar_pedido`, `alocar_item_pedido`, `aplicar_verificacao` e `concluir_verificacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `pedido_exterior`, `pedido_item` e `producao_acompanhamento` (`plano/contrato/dados_06_processo.md`); tabelas `verificacao_modelo`, `verificacao_modelo_item`, `verificacao_execucao` e `verificacao_execucao_item` (`plano/contrato/dados_05_sourcing.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seções 2 (etapas 3 e 5), 6 e 7; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaPedidos.tsx`, `src/features/pedidos/components/ListaPedidosDoProcesso.tsx`, `src/features/pedidos/components/ConferenciaProforma.tsx`, `src/features/pedidos/hooks/usePedidosDoProcesso.ts`, `src/features/pedidos/hooks/useCriarPedido.ts`, `src/features/pedidos/schemas/pedido.ts`, `src/features/processos/hooks/useVerificacaoExecucao.ts`, `src/features/pedidos/components/__tests__/AbaPedidos.test.tsx`

**O que fazer**
1. Em `usePedidosDoProcesso(id)`, ache os pedidos do processo pelos itens (`processo_item.pedido_item_id` → `pedido_item.pedido_id`) e pelos registros de `producao_acompanhamento` com `processo_id`. Leia `pedido_exterior` e o saldo em `vw_pedido_saldo`.
2. `ListaPedidosDoProcesso`: um cartão por pedido, com código (ligação para `/pedidos/:id`), fornecedor, situação, proforma (número, data e se foi conferida), carga pronta prometida e atual (com o atraso em dias), a `BarraSaldoPedido` (E354) e as ações.
3. "Criar pedido": formulário (`schemas/pedido.ts`) com empresa (padrão: a do processo), fornecedor (padrão: o principal), contato, data, moeda, incoterm e local, `pct_sinal` (padrão 30), `gatilho_sinal`, `gatilho_saldo`, `dias_apos_bl` (só quando o gatilho é `dias_apos_bl`), `prazo_producao_dias`, `data_carga_pronta_prometida`, `tolerancia_quantidade_pct`, `multa_atraso_pct_dia`, `exige_inspecao`, `amostra_de_ouro_id` (amostras aprovadas do fornecedor), `embalagem_md`, `marcacao_caixas_md` `prazo_reclamacao_dias` (padrão 30) e os itens (colunas de `pedido_item`). Ao escolher o fornecedor, mostre o crédito em aberto dele em `vw_fornecedor_credito`, com motivo e valor.
4. Em `useCriarPedido`, chame `criar_pedido(dados)`, com o cabeçalho e os `itens` juntos: é tudo ou nada, e a recusa `CX053` diz o que falta. Com o pedido criado, ofereça "Alocar tudo neste processo", que chama `alocar_item_pedido` para cada item.
5. "Registrar proforma": `numero_proforma`, `data_proforma` e o PDF. Envie o arquivo (E314) e grave `anexo` e `processo_documento` do tipo `PI`, com `pedido_id` e `situacao = 'recebido'`.
6. Crie `useVerificacaoExecucao(entidadeTipo, entidadeId, finalidade)`: carrega o `verificacao_modelo` ativo da finalidade com os itens; na primeira resposta, chama `aplicar_verificacao(modelo_id, entidade_tipo, entidade_id)`, que cria a execução com os itens; grava cada resposta em `verificacao_execucao_item` (`resposta` do domínio `resposta_checklist`, observação e anexo); conclui com `concluir_verificacao(execucao_id, parecer)`, que calcula a pontuação e reprova a execução quando há item `critico` reprovado. Item sem resposta ou sem a evidência obrigatória é recusado com `CX108`.
7. `ConferenciaProforma`: usa o gancho com `('pedido_exterior', pedidoId, 'conferencia_proforma')` e mostra cada pergunta do modelo com a ajuda e as respostas. Ao concluir sem reprovação, grave `proforma_conferida = true`; grave em `proforma_divergencias_md` os itens respondidos `alerta` ou `reprovado`.
8. Para cada pedido, a `LinhaProducao` (E354) e o formulário "Registrar andamento" (`informado_em`, `marco`, `pct_concluido`, `descricao`, `data_pronta_informada`, `fonte` e fotos), gravando `processo_id`. E o `BotaoLinkFornecedor` (E354).
9. "Cobrar o fornecedor": botão que leva a `/mensagens?fornecedor=<id>&pedido=<id>&finalidade=cobranca_prazo`, a tela de mensagens prontas do contrato.
10. Escreva os testes.

**Detalhes que não podem faltar**
- As perguntas da conferência vêm da carga E219 (modelo "Conferência de proforma" do manual, seção 6): razão social e endereço; itens, quantidades e preços; incoterm e porto; prazo de produção; condição de pagamento; validade; dados bancários; carimbo. Não escreva perguntas no código.
- A E402 troca o miolo da `ConferenciaProforma` pelo executor genérico. Mantenha as propriedades `{ entidadeTipo, entidadeId, finalidade, aoConcluir }`.
- Condição padrão do manual (seção 7): 30% de sinal e 70% contra cópia do BL. É o padrão do formulário, editável.
- Criar pedido, registrar e conferir proforma: `buyer`, `coordinator` e `admin`. Registrar andamento: também `assistente` (G14).
- Preço e valor total só aparecem para quem vê valores.
- Em "Registrar andamento", quando a nova data de carga pronta passa da prometida, mostre "atraso de N dias" em vermelho, lido de `atraso_dias`. Quem grava `atraso_dias` e `pedido_exterior.data_carga_pronta_atual` é o gatilho do banco. O alerta `PRODUCAO_ATRASADA` é criado pela regra, não pela tela.
- A situação do pedido (enviado, confirmado, cancelado) muda em `/pedidos/:id` (E354): confirmar gera as parcelas por `gerar_parcelas_pedido`, e cancelar é `cancelar_pedido`. Aqui ela só aparece.

**Pronto quando**
- [ ] Os pedidos do processo aparecem com saldo e situação da proforma.
- [ ] Criar pedido chama `criar_pedido` uma vez; falha em um item não deixa pedido pela metade.
- [ ] Escolher fornecedor com reclamação em aberto mostra o crédito.
- [ ] Registrar proforma cria o documento do tipo `PI` ligado ao pedido.
- [ ] Concluir a conferência grava `proforma_conferida` e as divergências.
- [ ] Item crítico reprovado faz `concluir_verificacao` deixar a conferência `reprovada` e não marca a proforma como conferida.
- [ ] O assistente registra andamento com foto e não vê "Criar pedido".
- [ ] "Cobrar o fornecedor" abre `/mensagens` com os três parâmetros.

**Como verificar**
`npm run test -- src/features/pedidos/components/__tests__/AbaPedidos.test.tsx` verde. Roteiro: conferir a proforma de um pedido de demonstração e consultar `select proforma_conferida, proforma_divergencias_md from pedido_exterior where id = '<id>';` e `select status, count(i.*) from verificacao_execucao e join verificacao_execucao_item i on i.execucao_id = e.id where e.entidade_id = '<id>' group by status;`.

**Não fazer**
- Não criar o editor de mensagens (E419) nem o executor genérico de listas (E402).
- Não gerar pagamentos aqui: as parcelas nascem na confirmação do pedido (E354) e aparecem na aba Financeiro (E374).
- Não mostrar dado bancário do fornecedor.

### E364 — Criar a aba Embarque: cartão do embarque e cadastro
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E116, E127, E128, E129, E133, E173, E178, E195, E263, E355, E358, E361
- **Contrato:** tela `/processos/:id/embarque` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componente `CartaoEmbarque`, ações "cadastrar embarque por BL, contêiner, reserva ou AWB" e "ativar rastreio", e a linha "Regras"; tabela `embarque` (`plano/contrato/dados_07_logistica.md`); visão `vw_embarque_rastreio`; tabela `transporte_interno` (`plano/contrato/dados_07_logistica.md`); funções `criar_embarque`, `registrar_marco` e `recalcular_previsoes_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `rastreio-registrar` (`plano/contrato/integracoes.md`); `pesquisa/01_logcomex_e_52wmb.md`, seção "Atualização"; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaEmbarque.tsx`, `src/features/embarques/components/CartaoEmbarque.tsx`, `src/features/embarques/components/BlocoTransporteInterno.tsx` (interno da aba), `src/features/embarques/hooks/useTransporteInterno.ts`, `src/features/embarques/hooks/useEmbarquesDoProcesso.ts`, `src/features/embarques/hooks/useAtualizarEmbarque.ts`, `src/features/embarques/schemas/embarque.ts`, `src/features/embarques/components/__tests__/AbaEmbarque.test.tsx`

**O que fazer**
1. Em `useEmbarquesDoProcesso(id)`, leia os `embarque` do processo por `sequencia`, com os nomes de armador, agente e locais, e a linha de cada um em `vw_embarque_rastreio` (situação do rastreio, último evento e desvio).
2. Monte `AbaEmbarque`: com mais de um embarque, uma sub-aba por embarque ("Embarque 1", "Embarque 2"). Em cada embarque, as seções nesta ordem: `CartaoEmbarque`; contêineres e free time (E365); rastreio e mapa (E366); cotações de frete, seguro e rascunho do BL (E367). Deixe os espaços das três últimas. Abaixo dos embarques, uma vez por processo, o `BlocoTransporteInterno`.
3. Vazio: "Nenhum embarque cadastrado", o botão "Cadastrar embarque", que abre o `DialogoNovoEmbarque` (E355) com o processo já fixado e grava por `criar_embarque`, e a dica do manual (etapa 5): "Peça a reserva de frete duas a três semanas antes da carga pronta."
4. `CartaoEmbarque`, em blocos: conhecimento (`tipo_conhecimento`, `bl_master`, `bl_house`, `awb`, `codigo_rastreio_courier`, `numero_reserva`); transporte (armador, agente de carga, navio, viagem, IMO); rota (origem, transbordo, destino, terminal); prazos de corte (`data_limite_carga` e `data_limite_documentos`, com contagem regressiva); datas (ETD e ATD; primeira ETA, ETA e ATA, com o desvio; descarga; presença de carga); carga (volumes, peso bruto, volume); Mercante (`ce_mercante`, `afrmm_pago`, `afrmm_pago_em`); frete (`frete_valor`, moeda e `frete_pagamento`); situação do embarque e do rastreio (fonte, última consulta, última mudança).
5. "Editar embarque": formulário com esses campos, para `buyer`, `coordinator` e `admin`, gravado por `useAtualizarEmbarque`. Depois de gravar data, chame `recalcular_previsoes_processo(processo_id)`.
6. Rastreio: "Ativar rastreio" chama `rastreio-registrar` com o embarque. Em situação "verificando", mostre "Verificando há N dias (até 10)" e o botão "Tentar de novo", que chama a função outra vez. Em "não encontrado", mostre "Confira o armador e o número do conhecimento e tente de novo". "Desativar rastreio" grava `rastreio_ativo = false` e `rastreio_situacao = 'desligado'`.
7. Divergência entre data digitada e rastreio, nas datas realizadas: para ATD (marco `embarcado`), ATA (marco `atracado`), descarga (marco `descarregado`) e presença de carga (marco `presenca_de_carga`), leia `processo_marco` com `useMarcosProcesso` (E361). Quando `realizado_em` e `realizado_rastreio_em` caem em dias diferentes, mostre ao lado da data "Rastreio informa dd/MM" e a ação "Usar a data do rastreio" (confirmação e `registrar_marco` com origem `manual`).
8. Divergência na ETA: compare a `eta` do embarque com o último `rastreio_evento` de previsão (`e_previsao = true`, códigos `chegada_destino` ou `eta_alterada`). Se diferem, mostre "Rastreio prevê dd/MM" ao lado, sem trocar o campo na tela. ETA é previsão, não data realizada: o evento `eta_alterada` da fonte atualiza `embarque.eta` no banco, e o cartão mostra sempre a primeira ETA ao lado da atual.
9. `BlocoTransporteInterno` (`useTransporteInterno`): lê e grava `transporte_interno`, do porto ao armazém: tipo, transportadora, origem, endereço e estado de destino, coleta agendada e realizada, entrega prevista e realizada, CT-e (número e chave), valor, placa, motorista, se tem seguro, situação (`status_transporte`), comprovante e observação. Criar e editar: `buyer`, `coordinator` e `admin` (G16). Quando a coleta ou a entrega realizada é preenchida, chame `registrar_marco` com `retirada` ou `entregue`, origem `manual`.
10. Escreva os testes.

**Detalhes que não podem faltar**
- Regra do contrato: data digitada não é sobrescrita pelo rastreio; a divergência aparece ao lado. A tela nunca copia sozinha a data do rastreio para o campo digitado.
- `eta_original` é gravada junto com a primeira `eta` e depois fica só para leitura.
- Modal `aereo`: esconda Mercante, contêineres e free time e mostre o AWB; modal `courier`: só o código de rastreio (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 3).
- O bloco de frete e o valor do transporte interno só aparece para quem `comex_ve_financeiro()` é verdadeiro.
- O número do contêiner é validado no `DialogoNovoEmbarque` e pelo banco (`validar_numero_conteiner`).
- Prazo de corte a 3 dias ou menos aparece em âmbar e vencido em vermelho (degraus da regra `CORTE_DOCUMENTOS` do manual, seção 5).
- Sem fonte de rastreio configurada, "Ativar rastreio" fica desligado, com a dica; todo o resto funciona com digitação.

**Pronto quando**
- [ ] Processo sem embarque mostra o vazio e abre o cadastro com o processo fixado.
- [ ] O cartão mostra os blocos do passo 4 com um embarque de demonstração.
- [ ] Embarque aéreo não mostra Mercante nem contêiner.
- [ ] Marco com data digitada diferente da do rastreio mostra a divergência; a data digitada continua igual.
- [ ] "Usar a data do rastreio" chama `registrar_marco` só depois da confirmação.
- [ ] Situação "verificando" mostra os dias e o botão de nova tentativa.
- [ ] Leitor e assistente não veem o bloco de frete nem o valor do transporte.
- [ ] Preencher a entrega realizada do transporte interno chama `registrar_marco` com `entregue`.

**Como verificar**
`npm run test -- src/features/embarques/components/__tests__/AbaEmbarque.test.tsx` verde. Roteiro: no banco local, gravar uma divergência de teste com `update processo_marco set realizado_rastreio_em = realizado_em + interval '2 days' where id = '<id de um marco realizado>';`; abrir a aba: a data digitada aparece e, ao lado, "Rastreio informa …". Conferir depois que `realizado_em` não mudou.

**Não fazer**
- Não gravar eventos de rastreio aqui (E366).
- Não inserir em `embarque` com `insert`: a criação é por `criar_embarque`.
- Não chamar API de armador ou de rastreio pelo navegador.
- Não sobrescrever campo digitado com dado do rastreio.

### E365 — Completar a aba Embarque: contêineres, free time e sobreestadia
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E128, E130, E178, E195, E356, E364
- **Contrato:** componente `TabelaConteineres` e ação "registrar devolução do vazio" da tela `/processos/:id/embarque` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `conteiner` e `sobreestadia` e colunas de free time de `embarque` (`plano/contrato/dados_07_logistica.md`); visão `vw_conteiner_free_time`; funções `calcular_free_time`, `validar_numero_conteiner` e `registrar_evento_rastreio` (`plano/contrato/dados_11_visoes_e_funcoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/embarques/components/TabelaConteineres.tsx`, `src/features/embarques/hooks/useConteineres.ts`, `src/features/embarques/schemas/conteiner.ts`, `src/pages/processos/abas/AbaEmbarque.tsx`, `src/features/embarques/components/__tests__/TabelaConteineres.test.tsx`

**O que fazer**
1. Em `useConteineres(embarqueId)`, leia `conteiner` com o tipo, a linha de cada contêiner não devolvido em `vw_conteiner_free_time` (dias restantes, faixa e valor acumulado) e as `sobreestadia` do embarque.
2. `TabelaConteineres`, com as colunas do contrato e as de identificação: número, tipo, lacre, peso bruto, VGM, volumes, situação (`status_conteiner`), descarga, saída do terminal, devolução do vazio, dias no porto, fim do free time, dias restantes ou excedidos, diária e valor calculado.
3. "Adicionar contêiner" e "Editar": número, `tipo_conteiner_id`, lacre, `peso_bruto_kg`, `vgm_kg`, volumes, `tarifa_dia`, `tarifa_moeda_id` e `avariado`. Valide o número com o campo de contêiner da E312 e com `validar_numero_conteiner` antes de gravar.
4. Bloco "Free time" do embarque: `free_time_dias`, `free_time_contado_de` (`descarga`, `atracacao` ou `saida_do_terminal`), a chave "O dia-base conta como primeiro dia" (`free_time_conta_dia_base`, ligada por padrão, com a dica "Confira no contrato do armador") e `local_devolucao_vazio`. Ao salvar, grave em `embarque` e chame `calcular_free_time(embarque_id)`; mostre o fim do free time calculado.
5. "Registrar devolução do vazio", por contêiner: reutilize `useRegistrarDevolucaoVazio` (E356), que chama `registrar_evento_rastreio` com o código `vazio_devolvido` e depois `calcular_free_time`.
6. Bloco "Sobreestadia": lista de `sobreestadia` com tipo (`demurrage`, `detention`, `armazenagem`), início, fim, dias, diária, valor previsto, valor cobrado, se foi contestada e se já virou custo (`custo_lancamento_id`). Ações para `buyer`, `coordinator` e `admin`: registrar o valor cobrado; marcar como contestada, com o motivo (`motivo_md`).
7. Encaixe a seção na `AbaEmbarque`, no espaço deixado pela E364, e escreva os testes.

**Detalhes que não podem faltar**
- As faixas (folga, atenção, vencendo, vencido) e o valor estimado vêm da visão e de `calcular_free_time`: a tela não calcula demurrage.
- Diária, valor calculado e os valores da sobreestadia só aparecem para quem vê valores.
- Dias no porto é só exibição: da descarga até a saída do terminal ou, sem saída, até hoje.
- `conteiner.dias_excedidos` (gravado na devolução do vazio) e `free_time_fim` do embarque e do contêiner são do banco: nunca envie.
- Número repetido no mesmo embarque é recusado pelo banco (`UQ (embarque_id, numero)`): mostre "Este contêiner já está neste embarque".
- Modal `aereo`: a seção não aparece e, no lugar, vai a nota "Sem contêiner: a armazenagem no aeroporto conta por dia desde a chegada". Modal `maritimo_lcl`: a tabela pode ficar vazia, com a nota "Carga fracionada: sem contêiner próprio".
- Contêiner descarregado e ainda não devolvido mostra "O rastreio segue por até 90 dias depois da descarga" (rotina `rastreio-atualizar`, em `plano/contrato/integracoes.md`).
- Os termos demurrage e detention usam a dica do glossário (E319); não escreva definição no código.

**Pronto quando**
- [ ] Adicionar contêiner com dígito verificador errado é recusado.
- [ ] Salvar o free time chama `calcular_free_time` e mostra a data do fim; desligar o dia-base empurra o fim em um dia.
- [ ] A tabela mostra faixa e dias restantes iguais aos de `/conteineres`.
- [ ] Registrar a devolução tira o contêiner da faixa de risco.
- [ ] Embarque aéreo mostra a nota e não a tabela.
- [ ] O leitor não vê diária nem valores.

**Como verificar**
`npm run test -- src/features/embarques/components/__tests__/TabelaConteineres.test.tsx` verde. Roteiro: informar 14 dias de free time contados da descarga em um embarque com `data_descarga` preenchida; conferir `select data_descarga, free_time_dias, free_time_fim from embarque where id = '<id>';` (com o dia-base contando, o fim é a descarga mais 13 dias: descarga em 10/03 termina em 23/03; desligando a chave, 24/03) e `select numero, free_time_fim from conteiner where embarque_id = '<id>';`.

**Não fazer**
- Não lançar custo de sobreestadia aqui: o custo é lançado na aba Custos (E376).
- Não gravar `data_devolucao_vazio` com `update`.

### E366 — Completar a aba Embarque: linha do tempo do rastreio e mapa da rota
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E045, E116, E129, E178, E322, E350, E361, E364
- **Contrato:** componentes `LinhaDoTempoRastreio` e `MapaRota` e ação "lançar evento manual" da tela `/processos/:id/embarque` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabela `rastreio_evento` e domínio `evento_rastreio` (`plano/contrato/dados_07_logistica.md`); função `registrar_evento_rastreio` (`plano/contrato/dados_11_visoes_e_funcoes.md`); `pesquisa/01_logcomex_e_52wmb.md`, "Eventos e dados do rastreio"; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/embarques/components/LinhaDoTempoRastreio.tsx`, `src/features/embarques/components/MapaRota.tsx`, `src/features/embarques/hooks/useRastreioEventos.ts`, `src/features/embarques/schemas/eventoRastreio.ts`, `src/lib/embarques/classificarEvento.ts`, `src/lib/embarques/__tests__/classificarEvento.test.ts`, `src/pages/processos/abas/AbaEmbarque.tsx`, `src/features/embarques/components/__tests__/LinhaDoTempoRastreio.test.tsx`

**O que fazer**
1. Em `useRastreioEventos(embarqueId)`, leia `rastreio_evento` por `ocorrido_em`, com o nome do local, o número do contêiner e o nome da fonte. Leia também, pelo `useMarcosProcesso` (E361), os marcos aduaneiros do processo: `presenca_de_carga`, `declaracao_registrada`, `canal_definido`, `desembaracado`, `icms_recolhido` e `carga_liberada_pelo_armador`.
2. Em `classificarEvento.ts`, escreva a constante que classifica cada código do domínio `evento_rastreio` como `logistico` ou `aduaneiro` (aduaneiros: `presenca_de_carga`, `bloqueio` e `desbloqueio`; os demais, logísticos) e a função que dá o marcador de cada linha: `ocorrido`, `atual` (o último ocorrido), `estimado` (`e_previsao = true`) e `pendente` (marco com `vem_do_rastreio` ainda sem data realizada).
3. `LinhaDoTempoRastreio`: lista vertical, do mais recente para o mais antigo, com a chave "Tudo | Logística | Aduana". Os eventos aduaneiros ficam em faixa visual própria. Cada linha: marcador, rótulo do evento (de `src/locales/pt/dominios.json`), data e hora, local, navio e viagem, contêiner e a origem (nome da fonte ou "digitado por <nome>"). A `descricao_original` aparece na dica.
4. Destaque os eventos `eta_alterada`, `navio_alterado`, `rolagem` e `bloqueio`.
5. "Lançar evento manual": formulário (`schemas/eventoRastreio.ts`) com código (lista do domínio), data e hora, local (seletor da E313 ou texto), contêiner (opcional), navio, viagem e a marca "é previsão". Grave com `registrar_evento_rastreio`, enviando `embarque_id`, `conteiner_id`, `codigo`, `ocorrido_em`, `local_id` ou `local_bruto`, `navio`, `viagem` e `e_previsao`, e, no código `eta_alterada`, também `eta` com a nova previsão, campo obrigatório nesse caso (as chaves aceitas estão em `plano/contrato/regras_complementares.md`; quem digitou é gravado pelo banco). Para `buyer`, `coordinator`, `admin` e `assistente` (G16).
6. `MapaRota`: com o componente de mapa da E322, mostre origem, transbordo e destino, a linha entre eles e a posição do embarque calculada por `posicaoDoEmbarque` (E350), com o contorno tracejado quando a posição é aproximada.
7. Encaixe as duas peças na `AbaEmbarque`, lado a lado em tela larga e empilhadas em tela estreita. Escreva os testes.

**Detalhes que não podem faltar**
- A gravação é idempotente pelo hash: lançar o mesmo evento duas vezes não duplica. A função devolve o id do evento existente: se ele já estava na lista carregada, mostre "Este evento já estava registrado".
- Evento que corresponde a marco atualiza o marco pela função do banco (`registrar_marco`), sem sobrescrever data digitada. A tela não grava marco aqui. Marco físico pode mover o cartão de etapa: depois de lançar, rebusque o processo e avise se a etapa mudou.
- Evento de fonte não é editado. Evento digitado errado é cancelado com motivo por `coordinator` ou `admin`.
- Data realizada no futuro só é aceita com a marca "é previsão".
- Sem evento: "Nenhum evento ainda", com os botões "Ativar rastreio" e "Lançar evento manual".
- A lista se atualiza ao voltar o foco para a janela e a cada 5 minutos enquanto a aba está aberta.
- A linha do mapa é ilustrativa, com a mesma legenda da E350; sem estilo de mapa configurado, mostre a lista de portos no lugar.
- Datas e horas aparecem em horário de Brasília, com o fuso indicado.

**Pronto quando**
- [ ] Os eventos de demonstração aparecem em ordem, com os aduaneiros em faixa própria.
- [ ] A chave "Aduana" mostra só eventos e marcos aduaneiros.
- [ ] Lançar evento manual chama `registrar_evento_rastreio` com as chaves do contrato, e a linha aparece com "digitado por <nome>".
- [ ] Lançar o mesmo evento de novo mostra o aviso de já registrado.
- [ ] `classificarEvento` cobre todos os códigos do domínio (o teste percorre `src/dominio/valores.ts`).
- [ ] O mapa mostra origem, destino e a posição; sem posição, o último porto com evento.
- [ ] O assistente lança evento; o leitor não vê o botão.

**Como verificar**
`npm run test -- src/lib/embarques/__tests__/classificarEvento.test.ts src/features/embarques/components/__tests__/LinhaDoTempoRastreio.test.tsx` verde. Roteiro: lançar o evento `atracado` com a data de hoje; conferir `select codigo, ocorrido_em, digitado_por is not null from rastreio_evento where embarque_id = '<id>' order by recebido_em desc limit 1;` e que o marco `atracado` do processo ganhou data.

**Não fazer**
- Não inserir em `rastreio_evento` com `insert`: use a função.
- Não criar coluna para marcar evento aduaneiro: a classificação é a constante desta etapa.

### E367 — Completar a aba Embarque: cotações de frete, seguro e rascunho do BL
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E042, E043, E131, E132, E219, E313, E314, E363, E364
- **Contrato:** componentes `ComparadorCotacoesFrete`, `CartaoSeguro` e `ConferenciaRascunhoBL` e ações "aprovar rascunho do BL" e "registrar liberação do BL" da tela `/processos/:id/embarque` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `cotacao_frete`, `seguro_carga` e `embarque` (`plano/contrato/dados_07_logistica.md`); grupos G16 e G17 (`plano/contrato/permissoes.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 7 e seção 6; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/embarques/components/ComparadorCotacoesFrete.tsx`, `src/features/embarques/components/CartaoSeguro.tsx`, `src/features/embarques/components/ConferenciaRascunhoBL.tsx`, `src/features/embarques/hooks/useCotacoesFrete.ts`, `src/features/embarques/hooks/useSeguroCarga.ts`, `src/features/embarques/schemas/cotacaoFrete.ts`, `src/pages/processos/abas/AbaEmbarque.tsx`, `src/features/embarques/components/__tests__/freteSeguroBL.test.tsx`

**O que fazer**
1. Em `useCotacoesFrete(processoId)`, leia `cotacao_frete` do processo, com agente, armador, locais e moeda.
2. `ComparadorCotacoesFrete`: uma coluna por proposta e uma linha por atributo: agente; armador e serviço; origem e destino; contêiner (tipo e quantidade) ou volume e peso; frete na moeda; taxas de origem; taxas de destino (capatazia, liberação de BL, desconsolidação e as demais de `taxas_destino`); total em dólar; tempo de trânsito; transbordo; free time; forma de pagamento do frete; se inclui seguro; validade; anexo. Destaque o menor total, o menor trânsito e o maior free time. Proposta com `valida_ate` no passado fica esmaecida, com o selo "vencida".
3. "Nova cotação de frete": formulário (`schemas/cotacaoFrete.ts`) com os campos de `cotacao_frete`; `taxas_origem` e `taxas_destino` como linhas repetíveis de nome, valor, moeda e base. Calcule `total_usd` somando frete e taxas convertidos pela `cotacao_moeda` do dia (taxa de venda) e mostre as taxas de câmbio usadas.
4. "Escolher": pede `motivo_escolha` (obrigatório), grava `escolhida = true` na proposta, desmarca as outras do processo e grava `cotacao_frete_id` no embarque. Pergunte se quer copiar o `free_time_dias` da proposta para o embarque.
5. Em `useSeguroCarga(processoId)`, leia e grave `seguro_carga`. `CartaoSeguro`: quem contratou, seguradora, apólice, averbação, cobertura (domínio `cobertura_seguro`), valor segurado e moeda, prêmio, vigência, se cobre porta a porta, franquia, anexo e sinistro aberto. Formulário de criar e editar.
6. `ConferenciaRascunhoBL`: use `useVerificacaoExecucao('embarque', embarqueId, 'conferencia_bl')` (E363). Quem conclui e reprova é `concluir_verificacao`. Ao concluir sem reprovação, libere o botão "Aprovar rascunho do BL", que grava `bl_rascunho_aprovado = true` e `bl_rascunho_aprovado_por`.
7. "Registrar liberação do BL": escolha `tipo_conhecimento` (`bl_original`, `telex_release` ou `sea_waybill`) e a data; grave `bl_liberado = true` e `bl_liberado_em`.
8. Encaixe as três peças na `AbaEmbarque` e escreva os testes.

**Detalhes que não podem faltar**
- Leitor e assistente não veem o comparador, porque ele é todo de valores: no lugar, mostre "Seu papel não vê valores". É apresentação: o banco deixa todos lerem `cotacao_frete` (G17). Criar e escolher: `buyer`, `coordinator` e `admin`. No `CartaoSeguro`, eles não veem valor segurado nem prêmio.
- Quando o incoterm do processo deixa o seguro por conta do vendedor (`incoterm.seguro_por_conta = 'vendedor'`), o `CartaoSeguro` mostra: "Pelo incoterm, o seguro é contratado pelo fornecedor. Peça a apólice."
- Sem seguro registrado e com o processo na etapa `embarque` ou depois, mostre o aviso "Sem seguro registrado" (item obrigatório da etapa 7 do manual). É aviso; quem trava a saída da etapa é o banco.
- As perguntas da conferência do BL vêm da carga E219 (modelo "Conferência do rascunho de BL" do manual, seção 6). Item crítico reprovado impede aprovar e mostra o que pedir ao agente para corrigir.
- Ao lado da conferência, mostre a contagem regressiva de `data_limite_documentos`: "faltam N dias para o corte de documentos".
- A E402 troca o miolo da `ConferenciaRascunhoBL` pelo executor genérico; mantenha as propriedades `{ entidadeTipo, entidadeId, finalidade, aoConcluir }`.
- A cotação escolhida não vira custo sozinha: o lançamento previsto do frete é feito na aba Custos (E376).

**Pronto quando**
- [ ] Três propostas aparecem lado a lado, com o menor total destacado.
- [ ] Escolher sem motivo não grava; com motivo, só uma proposta fica escolhida.
- [ ] Proposta vencida aparece com o selo.
- [ ] O `CartaoSeguro` cria e edita o seguro; com incoterm CIF, mostra a nota do fornecedor.
- [ ] Aprovar o rascunho do BL só é possível com a conferência concluída sem reprovação.
- [ ] Registrar a liberação grava `bl_liberado` e a data.
- [ ] Leitor e assistente não veem o comparador.

**Como verificar**
`npm run test -- src/features/embarques/components/__tests__/freteSeguroBL.test.tsx` verde. Roteiro: cadastrar duas cotações, escolher a mais barata e conferir `select codigo, escolhida, motivo_escolha from cotacao_frete where processo_id = '<id>';` (uma com `escolhida = true`) e `select cotacao_frete_id, bl_rascunho_aprovado from embarque where processo_id = '<id>';`.

**Não fazer**
- Não criar `custo_lancamento` ao escolher a cotação.
- Não pedir cotação a agente por e-mail ou mensagem daqui.
- Não criar o executor genérico de listas (E402).

### E368 — Criar a aba Documentos: grade, envio e visualizador
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E035, E059, E087, E121, E177, E195, E204, E214, E219, E314, E358
- **Contrato:** tela `/processos/:id/documentos` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `GradeDocumentos`, `EnvioArrastarSoltar` e `VisualizadorPDF`; ações "enviar arquivo", "marcar original recebido", "pedir documento ao parceiro com mensagem pronta" e "marcar como compartilhável no link público"; tabelas `processo_documento` (`plano/contrato/dados_06_processo.md`), `anexo` (`plano/contrato/dados_01_base_e_transversais.md`), `documento_tipo` (`plano/contrato/dados_02_referencia.md`) e `modelo_mensagem` (`plano/contrato/dados_05_sourcing.md`); grupos G14 e G24 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaDocumentos.tsx`, `src/features/documentos/components/GradeDocumentos.tsx`, `src/features/documentos/components/EnvioArrastarSoltar.tsx`, `src/features/documentos/components/VisualizadorPDF.tsx`, `src/features/documentos/hooks/useDocumentosProcesso.ts`, `src/features/documentos/hooks/useEnviarDocumento.ts`, `src/locales/pt/documentos.json`, `src/features/documentos/components/__tests__/AbaDocumentos.test.tsx`

**O que fazer**
1. Em `useDocumentosProcesso(id)`, leia os `documento_tipo` ativos que se aplicam ao modal e à modalidade do processo (`aplica_modais`, `aplica_modalidades`), por `ordem`, e os `processo_documento` do processo, com o `anexo` (nome, tamanho, tipo e `compartilhavel`).
2. `GradeDocumentos`: um cartão por tipo de documento. No cartão: nome e nome em inglês; emissor; a etapa a partir da qual é exigido (`etapa_exigida_codigo`), com destaque "exigido agora" quando o processo já está nessa etapa ou depois e o documento não está aprovado; selo da situação; número, data de emissão, versão e prazo; e, quando `original_fisico` é verdadeiro, a marca de original físico com a situação do recebimento.
3. `EnvioArrastarSoltar` e `VisualizadorPDF`: se a E314 já criou componentes com esses nomes, use-os; se criou com outro nome, crie os dois em `src/features/documentos/components/` como invólucros finos dos componentes da E314.
4. Enviar arquivo (`useEnviarDocumento`): soltar o arquivo no cartão do tipo, ou na área geral e escolher o tipo. Envie ao bucket `documentos` no caminho `<tenant_id>/processo_documento/<id do documento>/<uuid>-<nome>`; grave `anexo` (`entidade_tipo = 'processo_documento'`, `hash_sha256`, `tamanho_bytes`, `tipo_mime`, `categoria = 'documento'`); crie ou atualize o `processo_documento` com `anexo_id`, `situacao = 'recebido'` e, se informados, `numero`, `data_emissao`, `emitido_por`, `embarque_id` e `pedido_id`.
5. Nova versão: quando o tipo já tem documento, a linha antiga passa a `situacao = 'substituido'`, a nova nasce com `versao` seguinte e o `anexo` novo aponta o antigo em `substitui_id`.
6. `VisualizadorPDF`: abre o arquivo em painel lateral, por endereço assinado do Storage; imagens abrem no visualizador de imagem. O parâmetro `doc=<id>` na URL abre direto o documento.
7. Ações do cartão: "Marcar original recebido" (`original_recebido` e `original_recebido_em`); "Aprovar" (`situacao = 'aprovado'`, `conferido_por`, `conferido_em`); ao aprovar a invoice (`CI`) de um pedido com embarque, chame em seguida `recalcular_saldo_pedido(pedido_id, embarque_id)` e mostre o saldo recalculado ou a divergência que a função devolver; "Não se aplica" (com observação); "Compartilhável no link público" (alterna `anexo.compartilhavel`).
8. "Pedir ao parceiro": diálogo que carrega o `modelo_mensagem` de `finalidade = 'pedido_documentos'` no idioma escolhido, troca as variáveis pelos dados do processo e mostra o texto com "Copiar". Ao confirmar, grave `situacao = 'solicitado'` e o `prazo`.
9. No topo, quatro contadores que filtram a grade: exigidos agora, pendentes, com divergência e aprovados. Deixe os espaços de "Ler com IA" (E369) e da conferência cruzada (E370).
10. Escreva os testes.

**Detalhes que não podem faltar**
- Enviar, marcar original e pedir ao parceiro: `buyer`, `coordinator`, `admin` e `assistente` (G14). Aprovar e "Não se aplica": só `buyer`, `coordinator` e `admin`; o assistente lança, não aprova. O leitor só vê e abre os arquivos.
- Documentos de câmbio (tipos `CAMBIO` e `SWIFT`) seguem o G19: para quem não vê financeiro, o cartão mostra "restrito ao financeiro", sem envio e sem arquivo, e não oferece "compartilhável".
- Arquivo repetido (mesmo `hash_sha256` no processo) gera o aviso "Este arquivo já foi enviado como <tipo>" e pede confirmação.
- Nada é apagado: não há botão de excluir. Arquivo errado é substituído por nova versão ou marcado "Não se aplica".
- Abrir um documento na tela não é exportação; baixar vários de uma vez não existe.
- O modelo de mensagem vem da carga E219; sem modelo para a finalidade, o diálogo mostra só o nome do documento e o prazo, para copiar.
- O texto da ação "Compartilhável" avisa: "aparece para quem tiver o link público do processo".

**Pronto quando**
- [ ] A grade mostra um cartão por tipo aplicável ao modal e à modalidade do processo.
- [ ] Enviar um PDF grava `anexo` e `processo_documento` e o cartão passa a "recebido".
- [ ] Aprovar a invoice de um embarque chama `recalcular_saldo_pedido` uma vez; aprovar outro tipo não chama.
- [ ] Enviar de novo para o mesmo tipo cria a versão 2 e marca a anterior como substituída.
- [ ] O assistente envia e não vê "Aprovar"; o leitor só visualiza.
- [ ] O cartão do tipo `SWIFT` aparece como restrito para o assistente e para o leitor.
- [ ] "Pedir ao parceiro" muda a situação para "solicitado" e mostra o texto para copiar.
- [ ] `?doc=<id>` abre o visualizador.

**Como verificar**
`npm run test -- src/features/documentos/components/__tests__/AbaDocumentos.test.tsx` verde. Roteiro: enviar duas vezes um PDF para o tipo `CI`; conferir `select versao, situacao from processo_documento d join documento_tipo t on t.id = d.documento_tipo_id where d.processo_id = '<id>' and t.codigo = 'CI' order by versao;` (versão 1 `substituido`, versão 2 `recebido`) e `select count(*) from anexo where entidade_tipo = 'processo_documento' and substitui_id is not null;` (1).

**Não fazer**
- Não ler o documento com IA (E369) nem comparar documentos (E370).
- Não enviar mensagem a parceiro pela tela: o texto é para copiar.
- Não criar tipo de documento aqui (E459).

### E369 — Completar a aba Documentos: leitura por IA e revisão dos campos
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E214, E271, E272, E353, E355, E368
- **Contrato:** componente `PainelCamposExtraidos` e ações "ler com IA" e "revisar campos" da tela `/processos/:id/documentos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); função de borda `documento-extrair` (`plano/contrato/integracoes.md`, seção 2.4); colunas `dados_extraidos` e `extraido_por` de `processo_documento` (`plano/contrato/dados_06_processo.md`); coluna `campos_conferencia` de `documento_tipo` (`plano/contrato/dados_02_referencia.md`); decisão DEC-13 (`plano/00_VISAO_E_ARQUITETURA.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/documentos/components/PainelCamposExtraidos.tsx`, `src/features/documentos/hooks/useExtrairDocumento.ts`, `src/features/documentos/schemas/camposExtraidos.ts`, `src/features/documentos/components/GradeDocumentos.tsx`, `src/features/documentos/components/__tests__/PainelCamposExtraidos.test.tsx`

**O que fazer**
1. Leia `supabase/functions/documento-extrair/schema.ts` (E272) e espelhe a entrada, a saída e o formato de `dados_extraidos` em `schemas/camposExtraidos.ts`. O formato de `dados_extraidos` é `{ campos: { nome: { valor, confianca } }, itens: [...] }` (`plano/contrato/regras_complementares.md`), com a confiança de 0 a 1.
2. No cartão do documento, a ação "Ler com IA" aparece quando há PDF anexado e o tipo é um dos atendidos pela função (proforma, invoice, packing list, BL e AWB, pelos códigos da carga E214). Em `useExtrairDocumento`, chame `supabase.functions.invoke('documento-extrair', { body: { processo_documento_id } })`, mostre o progresso e, na volta, rebusque o documento.
3. `PainelCamposExtraidos`: abre ao lado do `VisualizadorPDF`. Campos em grupos: cabeçalho (número, data, exportador, importador, incoterm, moeda, valor total, portos, pesos, volumes, BL, navio, contêineres) e tabela de itens (descrição, referência, NCM ou HS, quantidade, unidade, preço, valor, caixas, pesos, volume).
4. Cada campo mostra o valor (editável), a confiança em percentual e, ao clicar, o trecho do documento, quando a função o devolver. Use para o destaque de campo incerto o mesmo limite e o mesmo componente de revisão da E353.
5. Campo que está em `documento_tipo.campos_conferencia` e não foi lido aparece vazio, com a marca "não encontrado" e a dica do item de conferência.
6. Revisão: o usuário corrige e marca como conferido cada campo incerto. "Salvar revisão" grava em `processo_documento` os `dados_extraidos` revisados, `extraido_por = 'ia_revisada'` e `situacao = 'em_conferencia'`, e copia `numero`, `data_emissao` e `emitido_por` para as colunas do documento.
7. Sem IA: a ação "Preencher campos à mão" abre o mesmo painel, com os campos do tipo vazios, e grava com `extraido_por = 'pessoa'`.
8. Documento lido e ainda não revisado (`extraido_por = 'ia'`) mostra no cartão o selo "revisão pendente" e, no painel, a faixa "Lido por IA: confira com o documento antes de usar".
9. Em documento de BL revisado, a ação "Usar no embarque" abre o `DialogoNovoEmbarque` (E355), ou o formulário de edição do embarque, preenchido com os campos revisados; quem grava é o usuário.
10. Escreva os testes com a resposta da função simulada.

**Detalhes que não podem faltar**
- Regra do contrato: a IA nunca grava direto no processo. A função grava só em `processo_documento.dados_extraidos`, e a tela só leva dado para outra tabela por ação explícita do usuário.
- Resposta 503 (`IA_NAO_CONFIGURADA`) ou teto de gasto atingido: o botão "Ler com IA" fica desligado, com a mensagem da função; "Preencher campos à mão" continua disponível.
- Resposta 422 `DOCUMENTO_SEM_TEXTO` (PDF digitalizado): mostre "Documento sem texto legível; digite os campos" e abra o painel no modo à mão.
- Ler de novo um documento já revisado pede confirmação ("A revisão atual será substituída") e envia `forcar`.
- Quem grava: `buyer`, `coordinator`, `admin` e `assistente`. O leitor vê os campos em modo leitura.
- Preço e valor aparecem no painel para todos os papéis: valor em documento não é escondido (decisão D-13).
- Número, data e moeda são validados no campo antes de salvar; contêiner passa pelo campo de contêiner da E312.

**Pronto quando**
- [ ] "Ler com IA" chama a função com o id do documento e mostra os campos com a confiança.
- [ ] Campo incerto sem conferir impede "Salvar revisão".
- [ ] Salvar grava `extraido_por = 'ia_revisada'` e a situação `em_conferencia`.
- [ ] Sem IA configurada, o botão fica desligado e o preenchimento à mão grava `extraido_por = 'pessoa'`.
- [ ] `DOCUMENTO_SEM_TEXTO` abre o modo à mão com a mensagem.
- [ ] Nenhuma tabela além de `processo_documento` é gravada pela leitura e pela revisão (teste confere as chamadas).

**Como verificar**
`npm run test -- src/features/documentos/components/__tests__/PainelCamposExtraidos.test.tsx` verde. Roteiro com a chave de IA no ambiente local: ler uma invoice, corrigir um campo e salvar; conferir `select extraido_por, situacao, dados_extraidos->'campos'->'numero'->>'valor' from processo_documento where id = '<id>';` (`ia_revisada`, `em_conferencia` e o número da invoice).

**Não fazer**
- Não chamar provedor de IA pelo navegador.
- Não atualizar `processo_item`, `embarque` ou `pedido_exterior` com o que foi lido, sem ação do usuário.
- Não rodar a conferência cruzada aqui (E370).

### E370 — Completar a aba Documentos: conferência cruzada
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E033, E122, E123, E179, E273, E368, E369
- **Contrato:** componente `TabelaConferenciaCruzada` e ação "rodar conferência entre pedido, proforma, invoice, packing list e BL" da tela `/processos/:id/documentos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); função de borda `documento-conferir` (`plano/contrato/integracoes.md`, seção 2.4); função `executar_conferencia_cruzada` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `conferencia_cruzada` e `ocorrencia` (`plano/contrato/dados_06_processo.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/documentos/components/TabelaConferenciaCruzada.tsx`, `src/features/documentos/hooks/useConferenciaCruzada.ts`, `src/pages/processos/abas/AbaDocumentos.tsx`, `src/features/documentos/components/__tests__/TabelaConferenciaCruzada.test.tsx`

**O que fazer**
1. Em `useConferenciaCruzada(processoId)`, leia `conferencia_cruzada` do processo, agrupando por `executada_em` (cada data é uma execução; a mais recente é a padrão). Crie a mutação que chama `supabase.functions.invoke('documento-conferir', { body: { processo_id } })`.
2. Antes de rodar, mostre o que entra na comparação: pedido, proforma, invoice, packing list, BL e declaração, cada um com "lido" ou "sem dados" (documento com `dados_extraidos`). O botão "Rodar conferência" aparece para `buyer`, `coordinator` e `admin`.
3. `TabelaConferenciaCruzada`: uma linha por campo comparado (e por `item_ref`, quando o campo é por item). Colunas: campo, item, pedido, proforma, invoice, packing list, BL, declaração, valor pago (`valor_pago`, a soma dos pagamentos ao exterior do pedido, preenchida só no campo valor), confere, tolerância aplicada, gravidade e resolvido. Destaque as células que divergem. O filtro "só divergências" vem ligado. Agrupe por item.
4. Resumo no topo: campos comparados, divergentes por gravidade, quem rodou e quando. Com mais de uma execução, um seletor permite ver as anteriores.
5. "Resolver": pede o texto da resolução (obrigatório) e grava `resolvido = true` e `resolucao`.
6. "Abrir ocorrência": cria `ocorrencia` com `tipo = 'divergencia_documental'`, a severidade igual à gravidade da linha, o título "Divergência em <campo>" e, na descrição, os valores de cada documento.
7. Mostre as tolerâncias em uso, lidas de `configuracao_sistema` (`tolerancia_conferencia_peso_pct` e `tolerancia_conferencia_valor_pct`): "Tolerâncias: peso X%, valor Y%". Para `admin`, com ligação para `/config/sistema`.
8. Encaixe a seção na `AbaDocumentos` e escreva os testes.

**Detalhes que não podem faltar**
- A comparação é toda de `executar_conferencia_cruzada`, no banco. A tela não compara valor nenhum.
- Resposta 422 `SEM_DOCUMENTOS_LIDOS` (no banco, `CX062`): mostre quais tipos faltam ler (vêm em `fields`) e a ligação para a grade.
- Rodar de novo não apaga a execução anterior: ela fica no seletor.
- As linhas de valor e preço aparecem para todos os papéis: valor em documento não é escondido (decisão D-13). Valor pago diferente da invoice é sempre gravidade alta.
- O alerta `DIVERGENCIA_DOCUMENTAL` e a situação "com divergência" dos documentos são gravados pelo banco. A tela só mostra.
- Divergência de gravidade `critica` ou `alta` ainda não resolvida aparece primeiro e em destaque.
- Vazio: "A conferência ainda não foi rodada. Ela compara quantidade, valor, pesos, volumes, NCM, descrição, consignatário, incoterm e portos entre os documentos."

**Pronto quando**
- [ ] "Rodar conferência" chama a função uma vez e mostra o resumo.
- [ ] Linha com `confere = false` aparece destacada e, com o filtro ligado, só as divergentes ficam.
- [ ] Resolver sem texto não grava.
- [ ] "Abrir ocorrência" cria a ocorrência do tipo certo, ligada ao processo.
- [ ] `SEM_DOCUMENTOS_LIDOS` mostra os tipos que faltam.
- [ ] O leitor vê todas as linhas e não vê o botão de rodar.
- [ ] A linha do campo valor mostra a coluna do valor pago.
- [ ] O seletor mostra a execução anterior depois de rodar de novo.

**Como verificar**
`npm run test -- src/features/documentos/components/__tests__/TabelaConferenciaCruzada.test.tsx` verde. Roteiro: com invoice e packing list lidos e pesos diferentes além da tolerância, rodar a conferência; conferir `select campo, valor_invoice, valor_packing, confere, gravidade from conferencia_cruzada where processo_id = '<id>' and not confere order by executada_em desc;` (pelo menos a linha do peso).

**Não fazer**
- Não reescrever a regra de comparação nem as tolerâncias na tela.
- Não criar alerta pela tela.

### E371 — Criar a aba Aduana: licenças
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E056, E067, E137, E180, E313, E314, E358
- **Contrato:** tela `/processos/:id/aduana` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componente `ListaLicencas` e a linha "Regras" (importador de registro); tabela `licenca` (`plano/contrato/dados_08_aduana_fiscal.md`); tabelas `orgao_anuente` e `ncm_exigencia` (`plano/contrato/dados_02_referencia.md`); tabela `trading_contrato` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); função `verificar_conformidade_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G18 (`plano/contrato/permissoes.md`); `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 6; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaAduana.tsx`, `src/features/aduana/components/ListaLicencas.tsx`, `src/features/aduana/hooks/useLicencas.ts`, `src/features/aduana/schemas/licenca.ts`, `src/locales/pt/aduana.json`, `src/features/aduana/components/__tests__/ListaLicencas.test.tsx`

**O que fazer**
1. Monte `AbaAduana` com as seções nesta ordem: faixa "Quem registra a declaração"; `ListaLicencas`; declaração, adições e exigências (E372); notas fiscais e comparativo de tributos (E373). Deixe os espaços das duas últimas.
2. Faixa "Quem registra a declaração", pela `modalidade` do processo. Direta: "A própria empresa registra: <razão social>, CNPJ <cnpj>". Conta e ordem: "A trading <nome> registra em nome próprio; a empresa é a adquirente". Encomenda: "A trading <nome> compra e revende; a empresa é a encomendante". A trading vem de `importador_registro_parceiro_id`.
3. Fora da direta, para comprador, coordenador, financeiro, diretor e administrador (G05: leitor e assistente não leem `trading_contrato`, e para eles a consulta não é feita), mostre na faixa o contrato (`trading_contrato`) com a data de `vinculo_portal_unico_em`. Sem data: aviso "Vínculo no Portal Único não registrado. Ele é exigido antes do registro da declaração". E os campos desta aba ganham o rótulo "informado pela trading".
4. Em `useLicencas(processoId)`, leia `licenca` com o órgão (sigla e nome), o item do processo (descrição e NCM), a exigência de origem (`ncm_exigencia`: descrição, momento, prazo típico e base legal) e o parceiro responsável.
5. `ListaLicencas`: uma linha por licença, com tipo (`li`, `lpco`, `anuencia_previa`, `homologacao`, `registro`), órgão, item e NCM, selo da situação (`status_licenca`), número, solicitada em, deferida em, válida até, válida para embarque até, a marca "bloqueia embarque", custo, responsável e anexo.
6. Ações, para `buyer`, `coordinator`, `finance` e `admin` (G18): "Registrar solicitação" (número e data; situação `solicitada`); "Mudar situação" (`em_analise`; `em_exigencia`, com `exigencia_md`; `deferida`, com `deferida_em` e `valida_ate`; `indeferida`); "Definir responsável" (parceiro); "Anexar"; "Não requerida", com justificativa; e "Adicionar licença" manual (tipo, órgão e item).
7. "Verificar conformidade de novo": chama `verificar_conformidade_processo(processo_id)`, recarrega a lista e mostra quantas exigências foram achadas.
8. Valide com zod (`schemas/licenca.ts`) e escreva os testes.

**Detalhes que não podem faltar**
- As licenças nascem do verificador de conformidade a partir de `ncm_exigencia`: ninguém precisa lembrar. A inclusão manual existe para o que o verificador não cobre.
- Licença com `bloqueia_embarque` e situação diferente de `deferida`: faixa vermelha "Esta licença precisa estar deferida antes do embarque". Quem trava a saída da etapa é o banco (`validar_saida_etapa`).
- `valida_ate` a 30 dias ou menos fica em âmbar e a 7 ou menos em vermelho (degraus da regra `LICENCA_VENCENDO` do manual, seção 5).
- Tipo padrão de licença nova: `lpco`. O tipo `li` fica para registro antigo: a DUIMP é o padrão desde o desligamento da DI (DEC-05).
- `custo_brl` só aparece para `buyer`, `coordinator`, `finance`, `diretor` e `admin`; leitor e assistente leem a lista sem custo e sem ações.
- Nada é apagado: licença aberta por engano passa a `cancelada`, com o motivo.
- Vazio: "Nenhuma licença exigida para os itens deste processo", com o botão "Verificar conformidade de novo".

**Pronto quando**
- [ ] A faixa mostra o texto certo nas três modalidades.
- [ ] Conta e ordem sem data de vínculo mostra o aviso.
- [ ] As licenças criadas pelo verificador aparecem com órgão, item e situação.
- [ ] Marcar como deferida exige a data do deferimento.
- [ ] Licença que bloqueia embarque e não está deferida mostra a faixa vermelha.
- [ ] "Verificar conformidade de novo" chama a função e recarrega.
- [ ] O leitor não vê custo nem botões.

**Como verificar**
`npm run test -- src/features/aduana/components/__tests__/ListaLicencas.test.tsx` verde. Roteiro: em um processo com item de NCM que tem exigência na carga E213, abrir a aba e conferir com `select l.tipo, l.status, o.sigla, l.bloqueia_embarque from licenca l join orgao_anuente o on o.id = l.orgao_id where l.processo_id = '<id>';`.

**Não fazer**
- Não marcar `exige_licenca` no item pela tela.
- Não consultar o Portal Único pelo navegador.
- Não escrever a declaração nem as notas (E372, E373).

### E372 — Completar a aba Aduana: declaração, adições e exigências
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E138, E139, E140, E145, E173, E185, E249, E314, E371
- **Contrato:** componentes `TrilhaDeclaracao`, `TabelaAdicoes` e `ListaExigencias` e ações "registrar número e canal", "importar XML da DI ou extrato da DUIMP" e "lançar exigência e resposta" da tela `/processos/:id/aduana` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `declaracao_importacao`, `declaracao_adicao`, `declaracao_item`, `exigencia_fiscal` e `radar_movimento` (`plano/contrato/dados_08_aduana_fiscal.md`); função `registrar_declaracao` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `fonte-portal-unico` (`plano/contrato/integracoes.md`); número e estados da DUIMP em `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.5; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/aduana/components/TrilhaDeclaracao.tsx`, `src/features/aduana/components/TabelaAdicoes.tsx`, `src/features/aduana/components/ListaExigencias.tsx`, `src/features/aduana/hooks/useDeclaracao.ts`, `src/features/aduana/schemas/declaracao.ts`, `src/pages/processos/abas/AbaAduana.tsx`, `src/features/aduana/components/__tests__/declaracao.test.tsx`

**O que fazer**
1. Em `useDeclaracao(processoId)`, leia a `declaracao_importacao` do processo (a de maior `versao`), as `declaracao_adicao` com os `declaracao_item`, as `exigencia_fiscal` e o `radar_movimento` do processo.
2. "Abrir declaração": formulário (`schemas/declaracao.ts`) com `tipo` (padrão `duimp`), `importador_cnpj`, `adquirente_cnpj` (conta e ordem), `encomendante_cnpj` (encomenda), despachante, `urf_despacho`, `urf_entrada` e recinto. Sugira os CNPJs pela modalidade: na direta, o da empresa como importador; na conta e ordem, o documento da trading como importador e o da empresa como adquirente; na encomenda, o da trading como importador e o da empresa como encomendante.
3. `TrilhaDeclaracao`: passos "em elaboração → registrada → canal → exigência → desembaraçada → entregue", montados de `status` (domínio `status_declaracao`), `canal`, `data_registro`, `data_canal` e `data_desembaraco`. O passo atual fica destacado; o passo "exigência" só aparece quando há exigência; o canal aparece com cor e nome.
4. "Registrar número e canal": número, `data_registro`, canal, `data_canal` e os totais já conhecidos, gravados por `registrar_declaracao(processo_id, dados)`. A função troca o valor previsto do Radar pelo realizado e grava os marcos `declaracao_registrada` e `canal_definido`: não chame `registrar_marco` para eles. Se o canal sair depois do registro, chame a função de novo com o mesmo número e o canal: ela atualiza. `CX095` quer dizer que o número é de outro processo. "Registrar desembaraço": grave `data_desembaraco`, `numero_comprovante` e `status = 'desembaracada'` e chame `registrar_marco` para `desembaracado`, com origem `manual`.
5. Bloco de totais, editável: valor aduaneiro, II, IPI, PIS, COFINS, antidumping, CBS, IBS, Imposto Seletivo, Taxa Siscomex, AFRMM, base e total do ICMS, ICMS diferido, forma do ICMS, multas, juros e as taxas de câmbio da declaração.
6. "Importar XML da DI ou extrato da DUIMP": anexe o arquivo (E314) em `xml_anexo_id` (XML) ou `extrato_anexo_id` (extrato) e abra o bloco de totais para digitação. Com `fonte-portal-unico` configurada, mostre também "Atualizar pelo Portal Único", que chama o conector para a declaração e, na volta, recarrega os dados; mostre `consultada_fonte_em`.
7. `TabelaAdicoes`: linhas de `declaracao_adicao` (número, NCM, fornecedor e fabricante, país, incoterm, quantidade estatística, peso líquido, valor aduaneiro, regime do II, alíquotas e valores de cada tributo e licença), com os `declaracao_item` ao expandir. Permite incluir e editar. O rodapé soma as adições e avisa quando a soma difere dos totais da declaração.
8. `ListaExigencias`: `exigencia_fiscal` com abertura, tipo, descrição, prazo com contagem regressiva, situação (`status_exigencia`), resposta, data de atendimento e multa. Ações: "Lançar exigência"; "Registrar resposta" (`resposta_md`; situação `em_atendimento` ou `atendida`, com `atendida_em`); "Prorrogar"; "Converter em multa" (`multa_brl`); "Abrir ocorrência", que liga `ocorrencia_id`.
9. Cartão "Radar": valor em dólar, data de referência e se o movimento é previsto ou realizado, com ligação para `/financeiro/radar`, para os papéis dessa rota.
10. Escreva os testes.

**Detalhes que não podem faltar**
- Número da DUIMP: 15 caracteres (dois dígitos do ano, `BR`, dez dígitos e o dígito final). Aceite com ou sem hífen e grave sem (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.5). O tipo `di` só serve para declaração antiga (DEC-05).
- A pesquisa não traz o leiaute do XML da DI nem do extrato da DUIMP. Por isso esta etapa não lê o arquivo: anexa, e os valores entram por digitação ou pelo conector. Registre em `PROGRESSO.md` como "a conferir".
- Valores de tributo só aparecem para `buyer`, `coordinator`, `finance`, `diretor` e `admin`. Leitor e assistente veem número, canal, datas, trilha e exigências, sem valores e sem multa.
- Em conta e ordem e em encomenda, os campos levam o rótulo "informado pela trading" (regra do contrato).
- Canal `amarelo`, `vermelho` ou `cinza` abre ocorrência sozinho, no banco (regra `CANAL_NAO_VERDE`), e refaz as previsões. A tela mostra a ligação para a ocorrência criada e não cria outra.
- Exigência com prazo a 2 dias ou menos fica em vermelho (regra `EXIGENCIA_VENCENDO` do manual, seção 5).
- Número repetido é recusado pelo banco (`numero` é único): mostre "Esta declaração já está cadastrada".
- Depois de registrar número, canal e desembaraço, confira se o cartão do Kanban mostra a declaração e o canal. As cópias em `processo_importacao` são mantidas por gatilho; a tela não as grava.

**Pronto quando**
- [ ] A trilha mostra o passo certo para cada situação e o canal com cor e nome.
- [ ] Registrar número com 14 caracteres é recusado; com 15, com ou sem hífen, grava sem hífen.
- [ ] Registrar número chama `registrar_declaracao`, e o cartão "Radar" passa de previsto a realizado.
- [ ] Canal amarelo mostra a ocorrência aberta pelo banco, e só uma.
- [ ] Registrar o desembaraço chama `registrar_marco` para `desembaracado`.
- [ ] Anexar o extrato grava `extrato_anexo_id`.
- [ ] A soma das adições diferente do total mostra o aviso.
- [ ] Exigência lançada aparece com a contagem do prazo; a resposta muda a situação.
- [ ] Leitor e assistente não veem tributos nem multa.

**Como verificar**
`npm run test -- src/features/aduana/components/__tests__/declaracao.test.tsx` verde. Roteiro: registrar o número `27BR0000000001-1`, o canal verde e o desembaraço; conferir `select numero, canal, status, data_desembaraco from declaracao_importacao where processo_id = '<id>';` (número sem hífen) e `select t.codigo, m.realizado_em from processo_marco m join marco_tipo t on t.id = m.marco_tipo_id where m.processo_id = '<id>' and t.codigo in ('declaracao_registrada','canal_definido','desembaracado');` (três datas).

**Não fazer**
- Não gravar número, registro nem canal com `insert` ou `update`: use `registrar_declaracao`.
- Não transmitir nem registrar declaração no Portal Único: o sistema guarda e confere (`plano/00_VISAO_E_ARQUITETURA.md`, seção 2).
- Não inventar leitura de XML sem arquivo real conferido.
- Não calcular tributo na tela.

### E373 — Completar a aba Aduana: notas fiscais e comparativo de tributos
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E138, E141, E152, E153, E156, E314, E372
- **Contrato:** componentes `ListaNotasFiscais` e `ComparativoTributos` e ações "anexar nota" e "conferir nota contra declaração e rateio" da tela `/processos/:id/aduana` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabela `nota_fiscal` e domínio `tipo_nota_fiscal` (`plano/contrato/dados_08_aduana_fiscal.md`); tabelas `simulacao_custo`, `custo_lancamento` e `custo_rateio` (`plano/contrato/dados_09_financeiro_custos.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1 e etapa 10; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/aduana/components/ListaNotasFiscais.tsx`, `src/features/aduana/components/ComparativoTributos.tsx`, `src/features/aduana/hooks/useNotasFiscais.ts`, `src/features/aduana/hooks/useComparativoTributos.ts`, `src/features/aduana/schemas/notaFiscal.ts`, `src/lib/aduana/compararTributos.ts`, `src/lib/aduana/__tests__/compararTributos.test.ts`, `src/pages/processos/abas/AbaAduana.tsx`, `src/features/aduana/components/__tests__/notasFiscais.test.tsx`

**O que fazer**
1. Em `useNotasFiscais(processoId)`, leia `nota_fiscal` do processo por `data_emissao`.
2. `ListaNotasFiscais`: tipo, número e série, emissão, emitente (CNPJ e nome), destinatário, CFOP, valor dos produtos, valor total, ICMS, IPI, se foi conferida e os arquivos (XML e PDF).
3. Acima da lista, mostre as notas esperadas pela modalidade e quais faltam. Direta: `entrada_importacao`. Conta e ordem: `trading_remessa` (a nota de saída da trading) e `trading_servico`. Encomenda: `trading_venda`. Em todas: `cte`, do transporte.
4. "Anexar nota": formulário (`schemas/notaFiscal.ts`) com os campos de `nota_fiscal` e o envio do XML e do PDF (E314), gravando os dois `anexo` e a nota.
5. "Conferir nota": painel de comparação, só de leitura. Nota contra declaração: valor total da nota ao lado do valor aduaneiro mais os tributos da declaração; ICMS da nota ao lado de `total_icms`; IPI da nota ao lado de `total_ipi`. Nota contra rateio: valor dos produtos ao lado da soma de `custo_rateio` realizado dos itens, quando o rateio já foi feito. O usuário escreve `divergencias_md`, se houver, e marca `conferida = true`.
6. Em `compararTributos.ts`, escreva a função pura que monta as linhas do comparativo: II, IPI, PIS, COFINS, antidumping, CBS, IBS, Imposto Seletivo, Taxa Siscomex, AFRMM e ICMS, cada uma com simulado, recolhido, diferença em reais e em percentual.
7. Em `useComparativoTributos(processoId)`: o simulado vem de `simulacao_custo.totais` da simulação do processo (`simulacao_id`); sem simulação, da soma de `custo_lancamento` com `tipo = 'previsto'` nas categorias que têm `tributo_id`. O recolhido vem dos totais de `declaracao_importacao`.
8. `ComparativoTributos`: tabela com as linhas do passo 6 e o total. Diferença acima de 10% em destaque (limite da regra `CUSTO_ACIMA_DO_PREVISTO` do manual, seção 5). Linha zerada dos dois lados não aparece.
9. Encaixe na `AbaAduana` e escreva os testes.

**Detalhes que não podem faltar**
- A conferência da nota é decisão de pessoa: a tela mostra os números lado a lado e nunca marca `conferida` sozinha.
- O XML da nota não é lido pela tela (a pesquisa não traz o leiaute): fica anexado e os campos são digitados.
- `chave_acesso` é única: repetida, mostre "Esta nota já foi lançada neste ou em outro processo".
- Valores só aparecem para `buyer`, `coordinator`, `finance`, `diretor` e `admin`. Leitor e assistente veem tipo, número, data e emitente; o comparativo não aparece para eles.
- `finance_documento_id` é só leitura: vem da integração com o Finance.
- Sem declaração registrada, o comparativo mostra só a coluna do simulado e a frase "Sem tributos recolhidos ainda".
- Antes de 01/03/2027 as linhas são as de PIS, COFINS e IPI; a partir dessa data, as de CBS e IBS (DEC-06). O filtro de linha zerada cuida disso sem regra de data na tela.
- "Tributos recolhidos comparados com a simulação" é item da etapa 10 do manual: a aba Lista de verificação aponta para cá.

**Pronto quando**
- [ ] Em conta e ordem, a faixa mostra que faltam `trading_remessa` e `trading_servico` até serem anexadas.
- [ ] Anexar nota grava a linha e os dois arquivos.
- [ ] O painel de conferência mostra os três pares de valores e só marca `conferida` por ação do usuário.
- [ ] `compararTributos` tem teste com simulação, sem simulação e sem declaração.
- [ ] Diferença de 12% em um tributo aparece destacada.
- [ ] Leitor e assistente não veem valores nem o comparativo.

**Como verificar**
`npm run test -- src/lib/aduana/__tests__/compararTributos.test.ts src/features/aduana/components/__tests__/notasFiscais.test.tsx` verde. Roteiro: em um processo com simulação e declaração de demonstração, comparar a linha do II da tela com `select (s.totais->>'ii')::numeric as simulado, d.total_ii as recolhido from processo_importacao p join simulacao_custo s on s.id = p.simulacao_id join declaracao_importacao d on d.processo_id = p.id where p.id = '<id>';`.

**Não fazer**
- Não emitir nota fiscal: o sistema guarda e confere.
- Não lançar custo realizado a partir da declaração aqui (aba Custos, E376).

### E374 — Criar a aba Financeiro: pagamentos e liberação
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E025, E147, E148, E149, E177, E182, E183, E195, E314, E358
- **Contrato:** tela `/processos/:id/financeiro` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `AgendaPagamentosProcesso` e `CartaoPagamento`, ações "gerar parcelas pela condição do pedido", "liberar pagamento", "vincular contrato de câmbio" e "anexar comprovante", e a linha "Regras"; tabelas `pagamento_exterior`, `contrato_cambio` e `contrato_cambio_vinculo` (`plano/contrato/dados_09_financeiro_custos.md`); visão `vw_pagamento_agenda`; funções `gerar_parcelas_pedido`, `recalcular_saldo_pedido`, `liberar_pagamento`, `registrar_envio_pagamento`, `vincular_cambio_pagamento`, `cumprir_condicao_pagamento`, `confirmar_pagamento_fornecedor` e `cancelar_pagamento` (`plano/contrato/dados_11_visoes_e_funcoes.md`); códigos das travas e parâmetro `alcada_pagamento_usd` (`plano/contrato/regras_complementares.md`); decisão D-14 (`plano/00_VISAO_E_ARQUITETURA.md`); grupos G08 e G19 (`plano/contrato/permissoes.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 7; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaFinanceiro.tsx`, `src/features/financeiro/components/AgendaPagamentosProcesso.tsx`, `src/features/financeiro/components/CartaoPagamento.tsx`, `src/features/financeiro/hooks/usePagamentosProcesso.ts`, `src/features/financeiro/hooks/useLiberarPagamento.ts`, `src/features/financeiro/schemas/pagamento.ts`, `src/lib/financeiro/situacaoLiberacao.ts`, `src/lib/financeiro/__tests__/situacaoLiberacao.test.ts`, `src/locales/pt/financeiro.json`, `src/features/financeiro/components/__tests__/AbaFinanceiro.test.tsx`

**O que fazer**
1. A aba abre para `buyer`, `finance`, `coordinator`, `diretor` e `admin` (rota restrita na E358). Quem faz o quê: gerar parcelas, recalcular saldo, cumprir condição e confirmar o crédito são de `buyer`, `coordinator`, `finance` e `admin`; vincular câmbio, registrar envio e cancelar são de `finance` e `admin` (`comex_edita_financeiro()`); liberar é de `finance`, `diretor` e `admin`; a segunda aprovação é só de `diretor`. Comprador e coordenador não aprovam.
2. Em `usePagamentosProcesso(id)`, leia `pagamento_exterior` do processo e, pelos mesmos ids, as linhas de `vw_pagamento_agenda` (valor em reais pela taxa do dia e as travas).
3. `AgendaPagamentosProcesso`: os pagamentos por `vencimento_previsto`, com totais por situação (previsto, aguardando segunda aprovação, liberado, enviado, confirmado), na moeda e em reais.
4. `CartaoPagamento`: código, tipo, favorecido (fornecedor ou parceiro), percentual, valor e moeda, valor em reais, gatilho, vencimento e situação (`status_pagamento`). E os três indicadores do contrato: "Condição cumprida" (`condicao_cumprida`, com ligação para o documento de `condicao_evidencia_id`); "Conta verificada" (sim ou não, pela trava da visão); "Câmbio" (contrato vinculado, com código e taxa, ou "sem câmbio"). No saldo, mostre o valor do pedido e o valor recalculado pela invoice (`valor_base_invoice`). Mostre também o andamento das aprovações: "1ª aprovação: <nome>, dd/MM" e "2ª aprovação (diretor): <nome>, dd/MM" ou "aguardando".
5. Liberar é sempre em dois passos, por duas pessoas (decisão D-14: `alcada_pagamento_usd = 0`, segunda aprovação em todo pagamento ao exterior). Escreva em `situacaoLiberacao.ts` a função pura que recebe o pagamento, as travas, o usuário e os papéis e devolve o que mostrar:
   - **Primeira aprovação** (`previsto` ou `a_liberar`): botão "Aprovar pagamento (1ª de 2)" para `finance`, `diretor` e `admin`.
   - **Segunda aprovação** (`aguardando_segunda_aprovacao`): faixa "Aguardando a aprovação de um diretor", com quem deu a primeira e quando. Botão "Aprovar como diretor (2ª de 2)" só para `diretor` diferente de `liberado_por`. Quem deu a primeira vê "Outra pessoa, com papel de diretor, precisa aprovar".
   - **Travas que bloqueiam o botão**, com o motivo escrito logo abaixo, um por linha: `CONTA_NAO_VERIFICADA` ("Conta bancária do favorecido não verificada"), `TITULAR_DIVERGENTE` ("O titular da conta não é a empresa do contrato"), `CONDICAO_NAO_CUMPRIDA` ("Condição do pagamento não cumprida: <gatilho>"), `INSPECAO_REPROVADA` ("Inspeção reprovada sem decisão") e `SEM_PAPEL`. `FALTA_SEGUNDA_APROVACAO` **não** bloqueia o botão: é o estado normal até o diretor aprovar.
   - As duas aprovações chamam a mesma função, `liberar_pagamento(pagamento_id)` (`useLiberarPagamento`), depois de uma confirmação com o resumo. Resposta com `situacao = 'aguardando_segunda_aprovacao'` é sucesso: avise "Primeira aprovação registrada. Falta um diretor." Resposta com `liberado = true`: avise "Pagamento liberado". Outras travas aparecem como no item anterior.
   - Sem duas pessoas habilitadas, uma delas diretor, nenhum pagamento é liberado: mostre a mensagem da trava, que diz quem falta, e, para `admin`, a ligação para `/config/usuarios`.
6. "Gerar parcelas pela condição do pedido": escolha um pedido confirmado do processo e chame `gerar_parcelas_pedido(pedido_id)`, que cria sinal e saldo em `pagamento_exterior`. Normalmente elas já nasceram na confirmação do pedido (E354); chamar de novo só ajusta as ainda previstas. "Recalcular saldo pela invoice": escolha o embarque e chame `recalcular_saldo_pedido(pedido_id, embarque_id)`; mostre a divergência que ela devolver.
7. "Vincular contrato de câmbio": escolha um `contrato_cambio` da mesma moeda com `saldo_a_vincular` maior que zero, informe o valor e chame `vincular_cambio_pagamento(contrato_id, pagamento_id, valor)`.
8. "Marcar condição cumprida": escolha o documento que prova (cópia do BL, relatório de inspeção) e chame `cumprir_condicao_pagamento(pagamento_id, documento_id)`, que passa o pagamento de `previsto` para `a_liberar`. O sistema também a chama sozinho quando o documento ou o marco do gatilho acontece. Nada em `pagamento_exterior` é gravado com `update` pela tela.
9. "Registrar envio", em pagamento `liberado` ou `cambio_fechado`: data e comprovante da remessa (E314), por `registrar_envio_pagamento(pagamento_id, pago_em, swift_anexo_id)`, que confere a conta de novo. Se ela recusar com `CX084`, avise em destaque "A conta mudou ou não está verificada. O pagamento voltou para liberação" e recarregue: as duas aprovações recomeçam. "Registrar confirmação do fornecedor", em pagamento `enviado`: data, por `confirmar_pagamento_fornecedor(pagamento_id, confirmado_em)`.
10. Escreva os testes.

**Detalhes que não podem faltar**
- Regra do contrato: o botão de liberar fica travado, com o motivo escrito, se a conta do favorecido não estiver verificada, se o titular não for a empresa do contrato, se a condição não estiver cumprida ou se houver inspeção reprovada sem decisão. Dica em ícone não basta: o texto fica visível.
- A aba nunca mostra dado bancário: só "verificada" ou "não verificada". A leitura da conta é feita no perfil do fornecedor (E409), por `fornecedor_dado_bancario_ler`.
- A confirmação simples do passo 5 é trocada na E423 pelo `DialogoLiberarPagamento`, que confere beneficiário, banco, SWIFT e valor contra a proforma. Deixe a chamada isolada em `useLiberarPagamento` e a regra de exibição em `situacaoLiberacao`, para a E423 usar as mesmas.
- O sinal também passa pelas duas aprovações: não há valor mínimo. Mudar isso é decisão do dono, em `/config/sistema`; valor positivo na alçada pede a segunda aprovação só acima dele, e a tela obedece à `situacao` que a função devolve, sem ler o parâmetro.
- Se a empresa tem um diretor só, a primeira aprovação deve ser do financeiro ou do administrador. Quando um diretor for dar a primeira, avise: "A segunda aprovação terá de ser de outro diretor."
- Sinal de 0% gera só o saldo, e de 100%, só o sinal: a conta é da função. A tela não calcula nem insere parcela.
- Condição padrão do manual: 30% de sinal e 70% contra cópia do BL; o saldo só é liberado com a condição cumprida (regra `SALDO_SEM_CONDICAO`).
- Em encomenda, mostre no topo "Nesta modalidade a trading fecha o câmbio; os pagamentos da empresa são à trading, pelo numerário" e esconda "Vincular contrato de câmbio" (manual, seção 3).
- O pedido de pagamento ao Finance é evento publicado pelo banco só depois da segunda aprovação; a tela só mostra `finance_conta_pagar_id` quando ele chegar.
- Conta trocada depois da aprovação devolve o pagamento a `a_liberar` e apaga as duas aprovações: mostre "Aprovações anuladas: a conta do favorecido mudou".
- Cancelar pagamento, só `finance` e `admin` e só antes do envio: motivo obrigatório, por `cancelar_pagamento(pagamento_id, motivo)`. Se já estava liberado, a função avisa o Finance.
- Ao receber a primeira aprovação, o banco notifica os diretores e põe o pagamento nas pendências deles; a tela não cria aviso.

**Pronto quando**
- [ ] Assistente e leitor não abrem a aba; o comprador abre e não tem botão de aprovar.
- [ ] Pagamento com conta não verificada mostra o botão desabilitado e o motivo escrito.
- [ ] Pagamento de qualquer valor, sem trava, aprovado pelo financeiro fica em `aguardando_segunda_aprovacao`, com aviso de sucesso, e não em `liberado`.
- [ ] Com `travas = ['FALTA_SEGUNDA_APROVACAO']`, o botão da vez continua ativo (teste de `situacaoLiberacao`).
- [ ] O diretor que não deu a primeira aprovação libera; quem deu a primeira não vê o botão da segunda, mesmo sendo diretor.
- [ ] `CX084` no envio mostra o aviso, e o pagamento aparece de novo na primeira aprovação.
- [ ] Travas devolvidas pela função aparecem na tela e o pagamento não muda de situação.
- [ ] "Gerar parcelas" chama `gerar_parcelas_pedido` e a tela não insere em `pagamento_exterior` (teste confere as chamadas).
- [ ] Gerar parcelas duas vezes para o mesmo pedido não duplica.
- [ ] Cumprir condição, confirmar crédito e cancelar chamam cada um a sua função.
- [ ] Comprador e coordenador não têm botão de aprovar, de enviar nem de cancelar; o diretor só tem os de aprovar.

**Como verificar**
`npm run test -- src/lib/financeiro/__tests__/situacaoLiberacao.test.ts src/features/financeiro/components/__tests__/AbaFinanceiro.test.tsx` verde. Roteiro como financeiro: gerar as parcelas de um pedido e conferir `select tipo, percentual, valor, status from pagamento_exterior where pedido_id = '<id>' order by tipo;`. Tentar liberar o saldo sem cópia do BL: o botão está travado; conferir `select codigo, status from pagamento_exterior where id = '<id>';` (não mudou). Aprovar o sinal como financeiro e conferir `select status, liberado_por, segundo_aprovador_id from pagamento_exterior where id = '<id>';` (`aguardando_segunda_aprovacao`, o financeiro e nulo); aprovar como diretor e conferir de novo (`liberado`, com as duas pessoas diferentes).

**Não fazer**
- Não ler nem mostrar conta, SWIFT ou banco do fornecedor.
- Não mudar `status` para `liberado` nem para `enviado` com `update`: só por `liberar_pagamento` e por `registrar_envio_pagamento`.
- Não oferecer atalho para uma pessoa dar as duas aprovações.
- Não criar o `DialogoLiberarPagamento` (E423) nem a tela de câmbio (E424).

### E375 — Completar a aba Financeiro: numerário, prestação de contas e despesas
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E060, E142, E143, E144, E183, E195, E314, E374
- **Contrato:** componentes `ListaNumerarios`, `PrestacaoDeContas` e `DespesasParaAprovar` e ações "aprovar numerário" e "conferir prestação de contas" da tela `/processos/:id/financeiro` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `numerario`, `prestacao_contas` e `despesa_parceiro` (`plano/contrato/dados_08_aduana_fiscal.md`); funções `aprovar_numerario`, `registrar_pagamento_numerario`, `conferir_prestacao_contas` e `aprovar_despesa_parceiro` e visão `vw_custo_previsto_realizado` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/financeiro/components/ListaNumerarios.tsx`, `src/features/financeiro/components/PrestacaoDeContas.tsx`, `src/features/financeiro/components/DespesasParaAprovar.tsx`, `src/features/financeiro/hooks/useNumerarios.ts`, `src/features/financeiro/hooks/usePrestacaoContas.ts`, `src/features/financeiro/hooks/useDespesasParceiro.ts`, `src/features/financeiro/schemas/numerario.ts`, `src/pages/processos/abas/AbaFinanceiro.tsx`, `src/features/financeiro/components/__tests__/numerarioDespesas.test.tsx`

**O que fazer**
1. `ListaNumerarios` (`useNumerarios`): os `numerario` do processo, com código, parceiro, solicitado em, valor solicitado, valor estimado pelo sistema, diferença em percentual, vencimento, situação (`status_numerario`), quem aprovou e quando, pago em, valor pago, comprovante e `finance_conta_pagar_id`.
2. Ao abrir um numerário, mostre os itens de `previsao_itens` (categoria e valor) ao lado do previsto da mesma categoria em `vw_custo_previsto_realizado`, para ver onde o pedido passa da estimativa.
3. "Registrar numerário": formulário (`schemas/numerario.ts`) com parceiro (despachante ou trading), `solicitado_em`, `valor_solicitado`, `previsao_itens` (linhas de categoria e valor), `vencimento` e observação. Grave `valor_estimado_sistema` com a soma do previsto das categorias informadas.
4. Ações do numerário, para `finance` e `admin`: "Aprovar" e "Recusar", por `aprovar_numerario(numerario_id, decisao, observacao)` com `aprovar` ou `recusar` (recusar exige o motivo); "Registrar pagamento", só para numerário aprovado, por `registrar_pagamento_numerario(numerario_id, pago_em, valor, anexo_id)`. Uma pessoa só aprova: a segunda aprovação de diretor vale para pagamento ao exterior, não para numerário.
5. `PrestacaoDeContas` (`usePrestacaoContas`), por numerário: a `prestacao_contas` (recebida em, total de despesas, total adiantado, saldo, situação e anexo) e as `despesa_parceiro` ligadas a ela. Ações: "Registrar prestação" (data, totais e anexo); "Aprovar" e "Contestar", por `conferir_prestacao_contas(prestacao_id, decisao, observacao)`, com `aprovar` ou `contestar` (contestar exige o texto; aprovada, a função encerra o numerário e registra o saldo); "Registrar liquidação do saldo" (`saldo_liquidado_em`).
6. `DespesasParaAprovar` (`useDespesasParceiro`): as `despesa_parceiro` do processo em `lancada` ou `em_aprovacao`, com parceiro, categoria, descrição, valor e moeda, data, documento, comprovante, o valor da tabela do parceiro e o selo "acima da tabela" quando `acima_da_tabela`. Ações, por `aprovar_despesa_parceiro(despesa_id, decisao, motivo)`, com `aprovar` ou `glosar`: "Aprovar", que cria o custo realizado, e "Glosar", com motivo obrigatório (`CX088`). Em despesa acima da tabela, mostre a diferença antes de aprovar.
7. "Lançar despesa", para `buyer`, `coordinator`, `finance` e `admin`, para quando o parceiro não usou o link: formulário com parceiro, categoria, descrição, valor, moeda, data, número do documento e comprovante; grava `despesa_parceiro` com `status = 'lancada'`.
8. Encaixe os três blocos na `AbaFinanceiro`, abaixo dos pagamentos, e escreva os testes.

**Detalhes que não podem faltar**
- Em conta e ordem e em encomenda, o numerário é o fluxo financeiro principal (manual, seção 3): nessas modalidades os blocos desta etapa aparecem antes dos pagamentos ao exterior.
- Aprovar numerário com diferença acima de 10% sobre o estimado (limite da regra `NUMERARIO_ACIMA_DO_PREVISTO`) exige justificativa em `observacao`.
- O saldo da prestação é coluna gerada (adiantado menos despesas): positivo quer dizer "a devolver"; negativo, "a complementar". Mostre o rótulo junto do número.
- O custo realizado de uma despesa aprovada é criado por `aprovar_despesa_parceiro`, que devolve o id do lançamento. Mostre a ligação para ele; não crie o custo pela tela.
- A situação do numerário só avança na ordem `solicitado → em_analise → aprovado → pago → prestado_contas → encerrado`, ou vai para `recusado`: a tela só oferece o próximo passo válido.
- Aprovar, recusar, pagar, conferir e glosar: `finance` e `admin`. Registrar numerário e prestação também. Comprador e coordenador lançam despesa e leem; o diretor lê.
- O evento `numerario.aprovado` é publicado pelo banco; a tela não publica.

**Pronto quando**
- [ ] A lista mostra solicitado, estimado e a diferença de cada numerário.
- [ ] Aprovar com diferença de 15% sem justificativa não grava.
- [ ] Registrar pagamento exige data e valor e muda a situação para `pago`.
- [ ] A prestação mostra o saldo com o rótulo "a devolver" ou "a complementar".
- [ ] Aprovar numerário, pagar, conferir prestação e aprovar despesa chamam cada um a sua função, e nenhum grava `status` com `update` (teste confere as chamadas).
- [ ] Glosar sem motivo não chama a função; com motivo, a despesa sai da fila.
- [ ] Despesa acima da tabela aparece com o selo.
- [ ] Comprador e coordenador lançam despesa e não veem "Aprovar".

**Como verificar**
`npm run test -- src/features/financeiro/components/__tests__/numerarioDespesas.test.tsx` verde. Roteiro como financeiro: registrar um numerário, aprovar e conferir `select codigo, status, aprovado_por is not null, diferenca_pct from numerario where processo_id = '<id>';`. Aprovar uma despesa e conferir `select status, custo_lancamento_id from despesa_parceiro where id = '<id>';`.

**Não fazer**
- Não criar `custo_lancamento` pela tela ao aprovar despesa.
- Não criar link público de despesa aqui (E463).
- Não pagar: o sistema aprova e pede o pagamento; quem paga é o Finance.

### E376 — Criar a aba Custos: lançamentos e previsto contra realizado
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E042, E060, E131, E152, E156, E184, E195, E215, E312, E314, E321, E358
- **Contrato:** tela `/processos/:id/custos` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaCustosPorCategoria` e `GraficoComposicaoCusto` e ações "lançar custo" e "importar do simulador"; tabela `custo_lancamento` e domínios `tipo_lancamento` e `origem_lancamento` (`plano/contrato/dados_09_financeiro_custos.md`); tabela `custo_categoria` e domínio `grupo_custo` (`plano/contrato/dados_02_referencia.md`); função `importar_custos_simulacao` e visão `vw_custo_previsto_realizado` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaCustos.tsx`, `src/features/custos/components/TabelaCustosPorCategoria.tsx`, `src/features/custos/components/GraficoComposicaoCusto.tsx`, `src/features/custos/hooks/useCustosProcesso.ts`, `src/features/custos/hooks/useLancarCusto.ts`, `src/features/custos/schemas/custoLancamento.ts`, `src/locales/pt/custos.json`, `src/features/custos/components/__tests__/AbaCustos.test.tsx`

**O que fazer**
1. A aba abre só para `buyer`, `finance`, `coordinator`, `diretor` e `admin`.
2. Em `useCustosProcesso(id)`, leia `vw_custo_previsto_realizado` do processo (por categoria, com os totais por grupo) e os `custo_lancamento` do processo.
3. `TabelaCustosPorCategoria`: agrupada pelo grupo de custo, na ordem do domínio `grupo_custo`. Em cada grupo, as categorias com previsto, realizado, variação em reais e em percentual; subtotal do grupo e total geral. Abrir uma categoria mostra os lançamentos: descrição, valor e moeda de origem, taxa de câmbio, valor em reais, competência, parceiro, origem, documento, se foi pago e anexo.
4. Variação acima de 10% em destaque (limite da regra `CUSTO_ACIMA_DO_PREVISTO`). Categoria com previsto e sem realizado ganha a marca "falta o realizado".
5. `GraficoComposicaoCusto`: composição por grupo, previsto ao lado do realizado, com o componente de gráfico da E321 e uma tabela equivalente para leitor de tela.
6. "Lançar custo" (`useLancarCusto`, `schemas/custoLancamento.ts`): categoria (ativas de `custo_categoria`), tipo (`previsto` ou `realizado`), descrição, valor, moeda, `taxa_cambio`, `data_competencia`, parceiro, `base_rateio`, `processo_item_id` (quando o custo é de um item só), `compoe_valor_aduaneiro`, `recuperavel`, `documento_numero`, anexo, `pago` e `pago_em`. Ao escolher a categoria, traga os padrões dela: `base_rateio_padrao`, `compoe_valor_aduaneiro` e `recuperavel`.
7. Moeda diferente do real: sugira a `taxa_cambio` com a `cotacao_moeda` da data de competência (taxa de venda), mostre de onde veio e deixe editar.
8. Atalho "A partir da cotação de frete escolhida": preenche a categoria de frete internacional, o valor e a moeda da `cotacao_frete` escolhida do processo, com `tipo = 'previsto'`, `origem = 'cotacao_frete'` e `origem_id`.
9. "Importar do simulador": escolha a simulação do processo (`simulacao_id`) ou outra já calculada; mostre a prévia das linhas (tributos, de `totais`; despesas, de `despesas`) e chame `importar_custos_simulacao(processo_id, simulacao_id)`. Chamada de novo, a função substitui os previstos que vieram de simulação: avise antes "Os custos previstos importados antes serão trocados".
10. Escreva os testes.

**Detalhes que não podem faltar**
- `valor_brl` é coluna gerada (valor vezes taxa): nunca envie.
- `finance` e `admin` lançam e editam previsto e realizado. Comprador e coordenador lançam só `previsto` (G19). O diretor lê.
- Lançamento com origem diferente de `manual`, `simulacao` e `cotacao_frete` (declaração, prestação de contas, despesa de parceiro, contrato de câmbio, sobreestadia) aparece em modo leitura, com a ligação para a origem.
- Não duplicar: recuse o atalho do frete quando já existe lançamento com a mesma `origem` e o mesmo `origem_id`, com a mensagem "Este custo já foi lançado a partir desta origem".
- Cancelar lançamento: com motivo, só `finance` e `admin`. Nada é apagado.
- Processo com `fechamento_processo` gravado fica em modo leitura (E377).
- Vazio: "Nenhum custo lançado", com os botões "Importar do simulador" e "Lançar custo".

**Pronto quando**
- [ ] A tabela mostra previsto, realizado e variação por categoria, com subtotais por grupo iguais aos da visão.
- [ ] Lançar custo em dólar com taxa informada grava e o valor em reais aparece.
- [ ] Escolher a categoria preenche a base de rateio padrão.
- [ ] Importar do simulador chama `importar_custos_simulacao`; importar duas vezes deixa o mesmo total, sem duplicar.
- [ ] Comprador e coordenador não conseguem lançar `realizado`.
- [ ] Assistente e leitor não abrem a aba.
- [ ] O gráfico tem a tabela equivalente.

**Como verificar**
`npm run test -- src/features/custos/components/__tests__/AbaCustos.test.tsx` verde. Roteiro como financeiro: lançar um custo realizado de 1.000 dólares com taxa 5,50; conferir `select valor, taxa_cambio, valor_brl, origem from custo_lancamento where processo_id = '<id>' order by created_at desc limit 1;` (`valor_brl = 5500.00`, `origem = 'manual'`) e que o total realizado da tela é igual ao da visão.

**Não fazer**
- Não ratear nem fechar o processo aqui (E377).
- Não rodar o motor de custo na tela: os previstos vêm da simulação já calculada.

### E377 — Completar a aba Custos: rateio, custo por item e fechamento
- **Fase:** F22 · **Tipo:** front
- **Depende de:** E119, E153, E154, E156, E184, E376
- **Contrato:** componentes `TabelaCustoPorItem`, `MemoriaDeCalculo` e `BotaoFecharProcesso` e ações "ratear" e "fechar o processo" da tela `/processos/:id/custos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `custo_rateio` e `fechamento_processo` (`plano/contrato/dados_09_financeiro_custos.md`); funções `ratear_custos_processo` e `fechar_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); formato da memória em `plano/contrato/motor_de_custo.md`, seção 1; `plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 14; regras comuns no topo deste arquivo
- **Arquivos:** `src/features/custos/components/TabelaCustoPorItem.tsx`, `src/features/custos/components/MemoriaDeCalculo.tsx`, `src/features/custos/components/BotaoFecharProcesso.tsx`, `src/features/custos/hooks/useRateio.ts`, `src/features/custos/hooks/useFechamento.ts`, `src/pages/processos/abas/AbaCustos.tsx`, `src/features/custos/components/__tests__/rateioFechamento.test.tsx`

**O que fazer**
1. Botões "Ratear previsto" e "Ratear realizado": chamam `ratear_custos_processo(processo_id, tipo)`. Depois, mostre a data do último rateio de cada tipo (`calculado_em`).
2. Em `useRateio(id)`, leia `custo_rateio` (item, categoria, tipo, base usada e valor) e, de `processo_item`, a quantidade, `custo_unit_previsto_brl`, `custo_unit_realizado_brl`, `custo_unit_liquido_previsto_brl`, `custo_unit_liquido_realizado_brl`, `preco_nacional_ref_brl` e `economia_pct`.
3. `TabelaCustoPorItem`: por item, descrição, quantidade, custo total previsto e realizado (soma do rateio), custo por unidade previsto e realizado, total e líquido, preço nacional de referência e economia em percentual, com a legenda "sobre o custo líquido". Abrir o item mostra o rateio por categoria, com a base usada (valor, peso, volume, quantidade ou manual).
4. No rodapé, o total rateado. Se ele difere do total de lançamentos do mesmo tipo, mostre "O rateio está desatualizado: rateie de novo".
5. `MemoriaDeCalculo`: componente genérico que recebe `memoria` e mostra as linhas do cálculo, cada uma com descrição, fórmula, valores usados, resultado e o parâmetro de origem com vigência e base legal. Tem busca e recolhe por bloco. Aqui, a fonte é `fechamento_processo.memoria`, depois de fechado; antes disso, `simulacao_custo.memoria` da simulação do processo.
6. `BotaoFecharProcesso`: antes de chamar a função, mostre a conferência prévia, só de leitura: se o processo está na etapa Encerramento, categorias com previsto e sem realizado, prestação de contas aprovada, pendências abertas do processo e se o rateio do realizado está em dia. O botão "Fechar processo" chama `fechar_processo(processo_id)`. Erro do banco aparece com a lista do que falta.
7. Depois de fechado, mostre a fotografia de `fechamento_processo` (`useFechamento`): custo previsto e realizado, variação, taxa de câmbio média, fator de nacionalização, tributos, tributos recuperáveis, custo logístico, custos extras, economia contra o nacional em reais e em percentual, tempo total e tempo por etapa, e as lições (`licoes_md`, editável por `finance` e `admin`).
8. Com fechamento gravado, esconda lançar, editar, importar e ratear, e mostre a faixa "Processo fechado em dd/MM/aaaa por <nome>".
9. Encaixe na `AbaCustos` e escreva os testes.

**Detalhes que não podem faltar**
- Ratear e fechar: `finance` e `admin`; a função confere de novo. Comprador, coordenador e diretor leem.
- A conferência prévia do passo 6 é ajuda. A regra é do banco: `fechar_processo` confere se não há custo previsto sem realizado nem pendência, rateia o realizado, grava a fotografia, grava o preço no histórico do produto e publica o evento de fechamento. A tela não faz nada disso.
- Economia negativa (importar saiu mais caro que comprar no Brasil) aparece em vermelho, sem esconder.
- Item sem preço nacional de referência mostra "sem referência" no lugar da economia, com ligação para a aba Itens.
- `MemoriaDeCalculo` é reutilizada no resultado da simulação (E434): recebe só `memoria` e não busca dados.
- `fechar_processo` só fecha processo que já está na etapa Encerramento e com a lista dela completa (E184). Fechado, o processo muda para `concluido` e sai do quadro; continua na lista, no filtro "concluído". Se o processo estiver em etapa anterior, a conferência prévia diz "Leve o processo até Encerramento antes de fechar".
- Sem rateio feito, a tabela mostra "Rateie os custos para ver o custo por item".

**Pronto quando**
- [ ] "Ratear realizado" chama a função com `tipo = 'realizado'` e a tabela mostra o custo por unidade.
- [ ] Total rateado diferente do total lançado mostra o aviso.
- [ ] A memória mostra as linhas com fórmula e base legal.
- [ ] Fechar com custo previsto sem realizado mostra o erro do banco e não fecha.
- [ ] Depois de fechar, a fotografia aparece e os botões de lançar somem.
- [ ] Comprador, coordenador e diretor não veem "Ratear" nem "Fechar processo".

**Como verificar**
`npm run test -- src/features/custos/components/__tests__/rateioFechamento.test.tsx` verde. Roteiro como financeiro, em um processo com todos os realizados lançados: ratear e fechar; conferir `select count(*) from custo_rateio where processo_id = '<id>' and tipo = 'realizado';` (maior que zero), `select custo_realizado_brl, fator_nacionalizacao, economia_vs_nacional_pct from fechamento_processo where processo_id = '<id>';` (uma linha) e `select count(*) from produto_preco_historico where origem = 'importacao_realizada' and created_at > now() - interval '5 minutes';` (uma linha por produto do processo).

**Não fazer**
- Não calcular rateio nem custo por unidade na tela.
- Não inserir em `fechamento_processo` nem em `custo_rateio` pela tela.
- Não reabrir processo fechado: não há função no contrato para isso.

### E378 — Criar a aba Qualidade
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E085, E088, E089, E117, E120, E125, E181, E190, E313, E314, E358
- **Contrato:** tela `/processos/:id/qualidade` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `ListaAmostrasDoProcesso`, `ListaInspecoes`, `ResumoAQL`, `DecisaoDeEmbarque` e `ListaReclamacoes`; ações "pedir inspeção", "registrar resultado", "liberar ou barrar o embarque" e "abrir reclamação"; tabelas `amostra`, `inspecao` e `inspecao_item` (`plano/contrato/dados_05_sourcing.md`) e `reclamacao_fornecedor` (`plano/contrato/dados_06_processo.md`); funções `decidir_inspecao` e `tamanho_amostra_aql` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G09 e G14 (`plano/contrato/permissoes.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, etapas 5 e 6; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaQualidade.tsx`, `src/features/amostras/components/ListaAmostrasDoProcesso.tsx`, `src/features/inspecoes/components/ListaInspecoes.tsx`, `src/features/inspecoes/components/ResumoAQL.tsx`, `src/features/inspecoes/components/DecisaoDeEmbarque.tsx`, `src/features/processos/components/ListaReclamacoes.tsx`, `src/features/inspecoes/hooks/useInspecoesProcesso.ts`, `src/features/inspecoes/schemas/inspecao.ts`, `src/features/processos/hooks/useReclamacoes.ts`, `src/features/processos/schemas/reclamacao.ts`, `src/features/inspecoes/components/__tests__/AbaQualidade.test.tsx`

**O que fazer**
1. `ListaAmostrasDoProcesso`: as `amostra` com `processo_id` do processo e a amostra de ouro dos pedidos do processo (`pedido_exterior.amostra_de_ouro_id`). Colunas: código, tipo, situação, resultado, datas de pedido, envio e recebimento, onde está guardada e se está lacrada e assinada. Ligação para `/amostras/:id`.
2. `ListaInspecoes` (`useInspecoesProcesso`): as `inspecao` do processo, com código, tipo, inspetora, data agendada e realizada, situação (`status_inspecao`), percentual produzido e embalado, defeitos por classe, relatório e ligação para `/inspecoes/:id`.
3. "Pedir inspeção": formulário (`schemas/inspecao.ts`) com tipo (padrão `pre_embarque`), pedido, fornecedor, parceiro do tipo `inspetora`, data agendada, local, nível e limites de AQL (padrões da tabela: nível II; crítico 0; maior 2,5; menor 4,0), tamanho do lote, custo e moeda. Ao informar o lote, chame `tamanho_amostra_aql(lote, nivel, aql)` e preencha `tamanho_amostra`, `aceite_maior` e `aceite_menor`. Grave com `status = 'a_agendar'` ou `agendada`.
4. "Registrar resultado": `data_realizada`, `pct_produzido`, `pct_embalado`, `defeitos_criticos`, `defeitos_maiores`, `defeitos_menores`, o relatório (envio da E314, em `relatorio_anexo_id`), `parecer_md`, `acao_corretiva_md` e a situação (`relatorio_recebido` ou, pelo resultado do relatório, `reprovada`). `aprovada` e `aprovada_condicional` vêm da decisão do passo 6.
5. `ResumoAQL`, para a inspeção escolhida: lote, nível, tamanho da amostra, limites, números de aceite e defeitos encontrados por classe, com a marca "dentro do aceite" ou "acima do aceite" em cada classe.
6. `DecisaoDeEmbarque`: três opções, com parecer obrigatório: "Liberar o embarque", "Liberar com ressalva" e "Barrar", gravadas por `decidir_inspecao(inspecao_id, decisao, parecer)`, com `liberar`, `liberar_com_ressalva` ou `barrar`. A função grava `libera_embarque`, quem decidiu e quando; barrar abre a ocorrência e mantém travados o saldo e o embarque. Sem relatório, ela recusa (`CX071`). "Nova inspeção depois do retrabalho" cria outra inspeção com `reinspecao_de_id`.
7. `ListaReclamacoes` (`useReclamacoes`): as `reclamacao_fornecedor` do processo, com código, motivo, descrição, quantidade afetada, valor pleiteado, situação, tipo e valor do acordo e se foi cumprido. "Abrir reclamação": formulário (`schemas/reclamacao.ts`) com pedido, fornecedor, ocorrência (opcional), motivo, descrição, quantidade, valor, moeda e data. Edição dos campos de negociação e do acordo.
8. Monte `AbaQualidade` com os cinco componentes, nessa ordem, e escreva os testes.

**Detalhes que não podem faltar**
- Inspeção `reprovada` sem decisão registrada mostra a faixa vermelha "Inspeção reprovada: o pagamento do saldo e o avanço para o embarque ficam travados até a decisão". Quem trava é o banco (`liberar_pagamento` e `validar_saida_etapa`); a tela avisa.
- Ao pedir inspeção pré-embarque, mostre o último andamento de produção do pedido (marco e percentual) e o lembrete do manual: marcar com a produção concluída e 80% embalado.
- Os padrões de AQL do formulário são os da tabela `inspecao` (nível II; crítico 0; maior 2,5; menor 4,0), os mesmos do manual (etapa 6). Ficam em um só lugar, no esquema zod, e o usuário pode trocar.
- Sem amostra de pré-produção aprovada e com o processo na etapa `producao`, mostre o aviso "Falta a amostra de pré-produção aprovada" (item obrigatório da etapa 5).
- Pedir inspeção, registrar resultado e decidir: `buyer`, `coordinator` e `admin` (G09). Depois de reprovação, liberar, com ou sem ressalva, é só de `coordinator`, `diretor` e `admin` (`CX072`): o comprador só pode barrar, e o diretor vê a `DecisaoDeEmbarque` nesse caso. Reclamação: os mesmos (G14). O assistente registra amostra e itens de inspeção nas telas próprias; aqui, lê.
- Custo da inspeção, valor pleiteado e valor acordado só aparecem para quem vê valores.
- `DecisaoDeEmbarque` é reutilizado no detalhe da inspeção (E418): recebe a inspeção e a função de gravar, sem buscar dados.
- Cada bloco tem o próprio vazio, com a primeira ação: "Nenhuma inspeção: Pedir inspeção", "Nenhuma reclamação aberta".

**Pronto quando**
- [ ] Informar lote de 4.000 chama `tamanho_amostra_aql` e preenche amostra e aceites com o que a função devolve.
- [ ] Registrar resultado reprovado mostra a faixa vermelha.
- [ ] A decisão sem parecer não grava; "Barrar" chama `decidir_inspecao` com `barrar`, e `libera_embarque` fica falso.
- [ ] Em inspeção reprovada, o comprador não vê as opções de liberar; coordenador e diretor veem.
- [ ] O `ResumoAQL` marca "acima do aceite" quando os defeitos maiores passam do aceite.
- [ ] Abrir reclamação cria a linha com código gerado.
- [ ] Leitor e assistente não veem botões nem valores.

**Como verificar**
`npm run test -- src/features/inspecoes/components/__tests__/AbaQualidade.test.tsx` verde. Roteiro: pedir uma inspeção com lote de 4.000; conferir `select tamanho_amostra_aql(4000, 'II', 2.5);` contra o que a tela preencheu (a referência de `pesquisa/04_plataformas_globais.md`, seção 3, para esse caso é amostra de 200 e aceite de 10) e `select codigo, status, tamanho_amostra, aceite_maior from inspecao where processo_id = '<id>' order by created_at desc limit 1;`. Registrar a decisão de barrar e conferir `select libera_embarque, decidido_por is not null from inspecao where id = '<id>';`.

**Não fazer**
- Não calcular tamanho de amostra na tela.
- Não criar a agenda nem o detalhe da inspeção (E417, E418) nem o detalhe da amostra (E416).
- Não gravar `libera_embarque` com `update` nem criar a ocorrência de reprovação pela tela.
- Não liberar pagamento daqui.

### E379 — Criar a aba Riscos e ocorrências
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E123, E124, E159, E165, E181, E217, E313, E357, E358
- **Contrato:** tela `/processos/:id/riscos` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `MatrizDeRiscos`, `ListaRiscos`, `ListaOcorrencias` e `FormularioOcorrencia`; ações "aceitar riscos sugeridos", "definir mitigação e responsável" e "abrir e encerrar ocorrência com causa e lição"; tabelas `processo_risco` e `ocorrencia` (`plano/contrato/dados_06_processo.md`), `risco_catalogo` e `licao_aprendida` (`plano/contrato/dados_10_conhecimento_riscos.md`); função `sugerir_riscos_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G14 e G22 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaRiscos.tsx`, `src/features/processos/components/MatrizDeRiscos.tsx`, `src/features/processos/components/ListaRiscos.tsx`, `src/features/processos/components/ListaOcorrencias.tsx`, `src/features/processos/components/FormularioOcorrencia.tsx`, `src/features/processos/hooks/useRiscosProcesso.ts`, `src/features/processos/hooks/useOcorrenciasProcesso.ts`, `src/features/processos/schemas/ocorrencia.ts`, `src/features/processos/components/__tests__/AbaRiscos.test.tsx`

**O que fazer**
1. Em `useRiscosProcesso(id)`, leia `processo_risco` com o `risco_catalogo` (`codigo`, `categoria`, `titulo`, `como_acontece_md`, `sinal_de_alerta_md`, `mitigacao_md`, `controle_no_sistema_md`).
2. `MatrizDeRiscos`: grade de 5 por 5, probabilidade nas linhas e impacto nas colunas. Cada célula mostra os códigos dos riscos que caem nela (fora os de situação `nao_se_aplica` e `mitigado`). A cor da célula segue a pontuação (probabilidade vezes impacto), em quatro faixas de exibição guardadas em constante. Clicar na célula filtra a lista.
3. `ListaRiscos`: código, título, categoria, probabilidade, impacto, pontuação, situação (`status_risco`), responsável e mitigação. Ao abrir: como acontece, sinal de alerta, mitigação sugerida pelo catálogo, o controle que o sistema oferece e o motivo de o risco ter entrado no processo (`motivo_md`).
4. "Sugerir riscos": chama `sugerir_riscos_processo(processo_id)` e mostra "N riscos novos".
5. Revisão dos sugeridos (linhas com `revisado_em` vazio): "Confirmar" grava `revisado_em`; "Não se aplica" pede o motivo e grava `status = 'nao_se_aplica'`. É a ação "aceitar riscos sugeridos" do contrato.
6. Edição de um risco: probabilidade e impacto (de 1 a 5), `mitigacao_md`, `responsavel_id` e situação. "Adicionar risco" escolhe do catálogo um risco que ainda não está no processo.
7. "O risco aconteceu": grava `status = 'materializado'` e abre o `FormularioOcorrencia` preenchido com `risco_catalogo_id`; ao salvar, liga a ocorrência em `processo_risco.ocorrencia_id`.
8. `ListaOcorrencias` (`useOcorrenciasProcesso`): código, tipo, severidade, título, aberta em, detectada por, responsável, parceiro, impacto em dias e em reais, situação e prazo de solução.
9. `FormularioOcorrencia` (`schemas/ocorrencia.ts`): tipo (`tipo_ocorrencia`), severidade, título, descrição, embarque, responsável, parceiro que precisa agir, impacto em dias, impacto em reais, plano de ação, prazo de solução e risco do catálogo. "Encerrar": situação `resolvida` ou `encerrada_sem_solucao`, com `solucao_md` e `causa_raiz` obrigatórios e `encerrada_em`. Depois de encerrar, pergunte "Registrar lição aprendida?" e, se sim, insira em `licao_aprendida` (`processo_id`, `ocorrencia_id`, `fornecedor_id`, `categoria`, `o_que_aconteceu_md`, `o_que_fazer_diferente_md`, `registrada_por`).
10. Monte `AbaRiscos` com matriz e lista de riscos de um lado e ocorrências do outro. O parâmetro `ocorrencia=<id>` na URL abre o formulário (vem de `/ocorrencias`, E357). Escreva os testes.

**Detalhes que não podem faltar**
- A pontuação é coluna gerada: nunca envie. O `nivel_risco` do processo é mantido pelo banco.
- Um risco do catálogo entra uma vez por processo (`UQ (processo_id, risco_catalogo_id)`): repetido, mostre "Este risco já está no processo".
- Riscos: editam `buyer`, `coordinator` e `admin`. Ocorrência: também `assistente` (G14). Lição aprendida: todos menos `viewer` (G22).
- `impacto_custo_brl` só aparece para quem vê valores.
- Nada é apagado: risco que não cabe vira `nao_se_aplica`; ocorrência aberta por engano é encerrada como `encerrada_sem_solucao`, com a explicação.
- O código da ocorrência (`OCO-AAAA-NNNN`) é gerado pelo banco: não envie.
- Ocorrência `critica` ou `alta` aberta fica no topo da lista e em destaque.
- A matriz tem descrição em texto para leitor de tela: "N riscos com pontuação 15 ou mais".

**Pronto quando**
- [ ] A matriz mostra os riscos nas células certas e o clique filtra a lista.
- [ ] "Sugerir riscos" chama a função e mostra a contagem.
- [ ] "Não se aplica" sem motivo não grava.
- [ ] "O risco aconteceu" abre a ocorrência já ligada ao risco.
- [ ] Encerrar sem solução e causa não grava.
- [ ] A lição aprendida é gravada com o processo e a ocorrência.
- [ ] O assistente abre ocorrência e não edita risco; o leitor só lê.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AbaRiscos.test.tsx` verde. Roteiro: sugerir riscos, confirmar um e marcar outro como "não se aplica"; conferir `select r.codigo, p.status, p.pontuacao, p.revisado_em is not null from processo_risco p join risco_catalogo r on r.id = p.risco_catalogo_id where p.processo_id = '<id>';`. Abrir e encerrar uma ocorrência e conferir `select codigo, status, causa_raiz, encerrada_em from ocorrencia where processo_id = '<id>';`.

**Não fazer**
- Não editar o catálogo de riscos aqui (E443).
- Não criar alerta pela tela.
- Não recalcular `nivel_risco` na tela.

### E380 — Criar as abas Lista de verificação e Histórico
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E026, E036, E110, E114, E115, E170, E314, E315, E343, E358
- **Contrato:** telas `/processos/:id/checklist` e `/processos/:id/historico` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `ChecklistPorEtapa`, `ItemChecklist`, `LinhaDeAtividades`, `CaixaDeComentario` e `TabelaTempoPorEtapa`; ações "concluir", "dispensar com motivo", "anexar evidência", "atribuir" e "adicionar item avulso"; tabelas `processo_checklist_item`, `kanban_etapa_item_modelo` e `processo_etapa_historico` (`plano/contrato/dados_06_processo.md`), `atividade` e `comentario` (`plano/contrato/dados_01_base_e_transversais.md`); funções `marcar_checklist_item`, `atribuir_item_checklist` e `adicionar_item_checklist` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G14, G15 e G24 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/processos/abas/AbaChecklist.tsx`, `src/pages/processos/abas/AbaHistorico.tsx`, `src/features/processos/components/ChecklistPorEtapa.tsx`, `src/features/processos/components/ItemChecklist.tsx`, `src/features/processos/components/TabelaTempoPorEtapa.tsx`, `src/features/processos/hooks/useChecklistCompleto.ts`, `src/features/processos/hooks/useHistoricoProcesso.ts`, `src/features/processos/components/__tests__/AbaChecklist.test.tsx`, `src/features/processos/components/__tests__/AbaHistorico.test.tsx`

**O que fazer**
1. Em `useChecklistCompleto(id)`, leia os `processo_checklist_item` do processo, menos os `nao_se_aplica`, que não aparecem, agrupados por etapa (na ordem de `kanban_etapa.ordem`) e ordenados por `ordem`, com a `ajuda_md` do item modelo (`modelo_item_id`) e as ligações de documento e anexo. Reutilize a mutação de `marcar_checklist_item` do `useChecklistProcesso` (E343).
2. `ChecklistPorEtapa`: um bloco recolhível por etapa que tem itens, com a etapa atual aberta. No topo, antes das etapas, o bloco "Pendências que vieram com o cartão": os obrigatórios `pendente` ou `bloqueado` de etapas anteriores à atual, cada um marcado "veio da etapa <nome>". `?etapa=<código>` abre aquela etapa e `?item=<id>` leva ao item. Cabeçalho do bloco: nome da etapa, "N de M feitos" e quantos obrigatórios faltam.
3. `ItemChecklist`: título, ícone do tipo (`tipo_item_checklist`), marca de obrigatório, situação (`status_checklist`), responsável ou papel responsável, prazo (em vermelho quando vencido), evidência (documento ou anexo), ajuda (abre a `ajuda_md`), quem fez e quando, e a observação.
4. Ações do item: "Concluir" (`marcar_checklist_item(item_id, 'feito', observacao, anexo_id)`); "Dispensar" (`dispensado`, com motivo); "Reabrir" (`pendente`); "Anexar evidência" (envio da E314, passando o `anexo_id`); "Atribuir" (`atribuir_item_checklist(item_id, responsavel_id, prazo)`).
5. Item que não é do tipo `manual` aponta onde se resolve: `documento` leva à aba Documentos, no tipo de `documento_tipo_id`; `pagamento`, à aba Financeiro; `campo_preenchido` mostra o campo de `campo_referencia` e a aba dele; `verificacao`, à lista de verificação correspondente; `automatico` mostra "marcado pelo sistema" e não tem "Concluir".
6. "Adicionar item avulso": título, se é obrigatório, responsável e prazo. Chame `adicionar_item_checklist(processo_id, etapa_id, dados)` com a etapa atual; o item vale só para este processo.
7. Aba Histórico, em `useHistoricoProcesso(id)`: `LinhaDeAtividades` (E315) com as linhas de `atividade` do processo (`processo_id`), em páginas de 50 pedidas ao servidor, com filtros por tipo (`tipo_atividade`), autor e período.
8. `CaixaDeComentario` (E315), com menção, gravando `comentario` com `entidade_tipo = 'processo_importacao'` e `entidade_id` do processo. Comentário fixado aparece no topo.
9. `TabelaTempoPorEtapa`: uma linha por passagem em `processo_etapa_historico`, com etapa, entrada, saída, permanência, SLA da etapa e se passou dele, quem moveu, origem, e as marcas de forçado e de retrocesso com a justificativa. Rodapé com o total por etapa e o tempo total do processo.
10. Para `admin` e `diretor`, a ligação "Ver na trilha de auditoria" leva a `/config/auditoria`, filtrada pelo processo. Escreva os testes das duas abas.

**Detalhes que não podem faltar**
- Item `documento` só conclui com documento aprovado e item `pagamento` com pagamento enviado: a recusa `CX011` aparece no item. Dispensar obrigatório é de `buyer`, `coordinator` e `admin`.
- Dispensar item obrigatório exige motivo: a função recusa sem ele, e a tela pede antes de chamar.
- Concluir, dispensar e reabrir invalidam `['processo', id]` e `['processos','kanban']`, porque mudam as pendências do cartão.
- Lista de verificação: gravam `buyer`, `coordinator`, `admin`, `assistente` e `finance` (G14). Comentário: todos menos `viewer` (G24). O leitor só lê as duas abas.
- `atividade` e `processo_etapa_historico` só recebem inserção, e só por função (G15): a tela não edita nem cancela linha de histórico.
- Movimento forçado aparece em destaque, com a justificativa inteira e o nome de quem forçou.
- Para quem não vê valores, as atividades dos tipos `pagamento` e `custo` mostram só o título, sem o conteúdo de `detalhe`.
- Item com prazo vencido e pendente aparece primeiro dentro da etapa.
- Vazios: "Esta etapa não tem itens" e "Nenhuma atividade registrada ainda".

**Pronto quando**
- [ ] As etapas com itens aparecem em ordem, com a atual aberta.
- [ ] Concluir um item chama `marcar_checklist_item` e atualiza "N de M".
- [ ] Dispensar item obrigatório sem motivo não chama a função.
- [ ] Item do tipo `documento` leva à aba Documentos; item `automatico` não tem "Concluir".
- [ ] Item avulso é criado na etapa atual, por `adicionar_item_checklist`; atribuir chama `atribuir_item_checklist`.
- [ ] Pendência herdada aparece no topo, com a etapa de origem, e item `nao_se_aplica` não aparece.
- [ ] A linha de atividades pagina no servidor e filtra por tipo.
- [ ] A tabela de tempo mostra a passagem forçada com a justificativa.
- [ ] O leitor não vê a caixa de comentário.

**Como verificar**
`npm run test -- src/features/processos/components/__tests__/AbaChecklist.test.tsx src/features/processos/components/__tests__/AbaHistorico.test.tsx` verde. Roteiro: concluir um item e comentar; conferir `select status, feito_por is not null from processo_checklist_item where id = '<id>';` (`feito`), `select count(*) from comentario where entidade_tipo = 'processo_importacao' and entidade_id = '<id do processo>';` e `select tipo, titulo from atividade where processo_id = '<id do processo>' order by ocorrido_em desc limit 3;`.

**Não fazer**
- Não gravar item com `insert` nem `update`: use as três funções.
- Não inserir em `atividade` pela tela.
- Não editar os itens modelo da etapa aqui (E457).

### E381 — Criar a lista de recebimentos e a conferência no celular
- **Fase:** F22 · **Tipo:** tela
- **Depende de:** E033, E119, E125, E128, E134, E179, E311, E313, E314, E358
- **Contrato:** telas `/recebimentos` e `/recebimentos/:id` (`plano/contrato/telas_1_acesso_inicio_processos.md`): componentes `TabelaRecebimentos`, `ChecagemLacre`, `ListaConferenciaItens`, `CameraAnexo` e `ResumoDivergencias`; ações "conferir", "fotografar", "concluir" e "abrir reclamação ao fornecedor a partir da divergência"; tabelas `recebimento` e `recebimento_item` (`plano/contrato/dados_07_logistica.md`); parâmetro `recebimento_modo` de `configuracao_sistema` (`plano/contrato/dados_01_base_e_transversais.md`); função `confirmar_recebimento` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G16 (`plano/contrato/permissoes.md`); decisão D-07 (`plano/00_VISAO_E_ARQUITETURA.md`); `pesquisa/08_padroes_do_ecossistema.md`, seção 9.9 (`vercel.json`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/recebimentos/Recebimentos.tsx`, `src/pages/recebimentos/RecebimentoDetalhe.tsx`, `src/features/embarques/components/TabelaRecebimentos.tsx`, `src/features/embarques/components/ChecagemLacre.tsx`, `src/features/embarques/components/ListaConferenciaItens.tsx`, `src/features/embarques/components/CameraAnexo.tsx`, `src/features/embarques/components/ResumoDivergencias.tsx`, `src/features/embarques/hooks/useRecebimentos.ts`, `src/features/embarques/hooks/useRecebimento.ts`, `src/features/embarques/hooks/useRecebimentoModo.ts`, `src/features/embarques/schemas/recebimento.ts`, `src/features/embarques/components/__tests__/recebimento.test.tsx`

**O que fazer**
1. Em `useRecebimentoModo()`, leia em `configuracao_sistema` a chave `recebimento_modo` da empresa. Com `comex`, o padrão, vale o lançamento manual; com `estoki`, as duas telas ficam só de leitura.
2. `/recebimentos`: `TabelaRecebimentos` sobre a `TabelaDados`, lendo `recebimento` com o código e o título do processo, com paginação no servidor. Colunas: processo, transporte, recebido em, local, conferente, situação (`status_recebimento`), origem (`manual` ou `estoki`) e número de itens com divergência. Filtros na URL: situação, período e processo. Em tela estreita, cada linha vira um cartão.
3. "Novo recebimento", só no modo manual, para `buyer`, `coordinator`, `admin` e `assistente` (G16): escolha o processo, o transporte (opcional) e o local. Insira `recebimento` (`origem = 'manual'`, `status = 'aguardando'`) e, em seguida, um `recebimento_item` para cada `processo_item` do processo, com `quantidade_esperada` igual à quantidade do item.
4. `/recebimentos/:id`, em uma coluna só, pensada para o celular. Cabeçalho com o processo e os contêineres esperados, com o lacre de cada um (`conteiner.lacre`).
5. `ChecagemLacre`: duas perguntas com botões grandes, "Lacre conferido?" e "Lacre íntegro?", o número do lacre visto (se difere do esperado, aviso em destaque) e a foto. Grave `lacre_conferido`, `lacre_integro` e a foto em `fotos_anexo_ids`.
6. `ListaConferenciaItens`: um cartão por item, com descrição e quantidade esperada, e três campos numéricos (recebido, avariado, fora de especificação), com teclado numérico (`inputMode="decimal"`), botões de mais e menos e o botão "Tudo certo", que copia a quantidade esperada para "recebido". Mostre a divergência do item. Cada mudança grava em `recebimento_item`; a primeira gravação muda o `status` do recebimento para `em_conferencia`.
7. `CameraAnexo`: `input` de arquivo com `accept="image/*"` e `capture="environment"`, enviando pelo componente da E314 ao bucket `fotos`. A foto do item grava `foto_anexo_id`. Item com avaria ou com divergência só fica completo com foto.
8. `ResumoDivergencias`: itens conferidos, com falta, com sobra e avariados; lista das divergências com as fotos; e o aviso "Ao concluir, o sistema abre a ocorrência e a reclamação ao fornecedor, com o prazo do contrato". Depois de concluir, no lugar do aviso, as ligações para a ocorrência e para a reclamação criadas, com a data limite para reclamar.
9. Barra fixa no rodapé: "N de M itens conferidos" e "Concluir conferência". Concluir exige todos os itens com quantidade recebida; grava `recebido_em`, `conferente_id` e `observacao_md` e chama `confirmar_recebimento(recebimento_id)`. A função fecha a conferência, soma o recebido nos itens do processo e do pedido, grava o marco `conferido` e, com falta, avaria ou item fora da especificação, abre a ocorrência e a reclamação com o prazo de `pedido_exterior.prazo_reclamacao_dias`. `CX063` quer dizer que alguém já confirmou: recarregue.
10. Modo Estoki: sem campos nem botões; faixa "A conferência é feita no Estoki; esta tela mostra o espelho", com `estoki_recebimento_id` e `entrada_estoque_em`. "Novo recebimento" não aparece. Escreva os testes, com a largura de 360 px.

**Detalhes que não podem faltar**
- Use `input` de arquivo com `capture`, não `getUserMedia`: o `vercel.json` do molde nega a câmera na `Permissions-Policy`, e o `input` abre a câmera do aparelho sem depender dessa permissão.
- Alvos de toque com 44 px no mínimo, números grandes, nada de rolagem horizontal em 360 px, e a barra de concluir sempre visível.
- Falha de rede ao gravar um item: o número digitado fica na tela, com a marca "não salvo" e o botão "Tentar de novo". Nunca perca o que a pessoa contou.
- Recebimento com `origem = 'estoki'` é só leitura, mesmo no modo manual.
- A divergência do item é coluna gerada: não envie.
- A tela não atualiza `quantidade_recebida` em `processo_item` nem em `pedido_item` : quem soma é `confirmar_recebimento`.
- Nenhum valor em dinheiro aparece nestas telas.
- O manual (etapa 13) lembra o risco de perder o prazo de reclamação: com divergência, o resumo mostra a data limite da reclamação em destaque.
- Nada é apagado: recebimento aberto por engano é cancelado por `coordinator` ou `admin`.

**Pronto quando**
- [ ] Com `recebimento_modo` igual a `estoki`, as telas não têm campo nem botão de gravar.
- [ ] "Novo recebimento" cria uma linha de item para cada item do processo.
- [ ] "Tudo certo" preenche o recebido com o esperado e grava.
- [ ] Item com avaria sem foto impede concluir.
- [ ] Concluir com divergência chama `confirmar_recebimento` uma vez, e a situação fica `conferido_com_divergencia`.
- [ ] Depois de concluir com falta, a tela mostra a ligação para a reclamação aberta pela função e a data limite.
- [ ] A 360 px não há rolagem horizontal e a barra de concluir fica visível.
- [ ] Falha simulada de rede mantém o número digitado e mostra "não salvo".

**Como verificar**
`npm run test -- src/features/embarques/components/__tests__/recebimento.test.tsx` verde. Roteiro no navegador em 360 px, como assistente: criar um recebimento, conferir os itens com uma falta e uma foto, concluir. Conferência: `select status, lacre_conferido, lacre_integro, conferente_id is not null from recebimento where id = '<id>';` (`conferido_com_divergencia`) e `select quantidade_esperada, quantidade_recebida, divergencia, foto_anexo_id is not null from recebimento_item where recebimento_id = '<id>';`. Trocar o parâmetro para o modo do Estoki (`select chave, valor from configuracao_sistema where chave = 'recebimento_modo';` mostra o valor atual) e recarregar: a tela fica só de leitura.

**Não fazer**
- Não criar `reclamacao_fornecedor` nem gravar o marco `conferido` pela tela: é de `confirmar_recebimento`.
- Não gravar o espelho do Estoki pela tela: ele chega pelo evento `recebimento.conferido`, tratado no banco (E295, E299).
- Não dar entrada em estoque: o recebimento físico é do Estoki.
- Não usar `getUserMedia` nem biblioteca de câmera.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

Pontos ainda abertos. O executor relata na PR o que encontrar.

- E359: `criar_link_publico` não recebe nome nem e-mail do destinatário, embora `link_publico` tenha as colunas; a lista mostra quem criou o link.
- E366: `rastreio_evento` não tem coluna dizendo se o evento é logístico ou aduaneiro; a classificação ficou em constante da tela.
- E372: a pesquisa não traz o leiaute do XML da DI nem do extrato da DUIMP: a conferir. A etapa anexa o arquivo e usa digitação ou o conector `fonte-portal-unico`.
- E375: não está dito como se calcula `numerario.valor_estimado_sistema`; adotada a soma do previsto das categorias informadas.

