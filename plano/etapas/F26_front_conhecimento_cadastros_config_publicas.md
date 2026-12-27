# F26 — Front: conhecimento, cadastros, relatórios, configurações e telas públicas

Objetivo da fase: entregar o que sustenta o resto do sistema: o manual, o glossário, a biblioteca de riscos e o assistente; os cadastros de produtos, NCM, parceiros, empresas, tradings, locais, tabelas de apoio e parâmetros fiscais; os relatórios com fórmula escrita; as telas de configuração; e as quatro telas públicas, abertas por token e sem login. Antes desta fase precisam estar prontos: o banco inteiro com as cargas de conhecimento e de referência (F02 a F13); as funções de borda `ia-assistente`, `ia-sugerir-ncm`, `admin-usuarios`, `exportar-relatorio`, `saude` e as quatro de link público (F14 e F17); a integração com o Gifts e o bloco de saúde das integrações (E289 e E294); a fundação do front (F19); e o verificador de NCM (E432). No fim da fase: um administrador mantém parâmetros fiscais sem apagar vigência; um coordenador ajusta etapas, alertas e listas de verificação; cada indicador do contrato tem um relatório com a fórmula e a visão de origem; e um fornecedor responde uma cotação em inglês ou chinês, por link. Como conferir a fase inteira: `supabase db reset && npm run verificar` verde; como administrador, alterar um parâmetro em `/cadastros/fiscal` e ver as duas linhas (a antiga fechada e a nova); em uma janela sem sessão, abrir `/publico/cotacao/<token>` criado por `criar_link_publico` e enviar uma resposta; abrir `/publico/processo/<token>` com a chave do link desligada e ver o mesmo estado de link inválido.

Contrato desta fase: `plano/contrato/telas_3_financeiro_simuladores_cadastros.md` (seções Conhecimento, Cadastros, Relatórios e Configurações), `plano/contrato/telas_1_acesso_inicio_processos.md` (regras válidas para todas as telas e as quatro telas `/publico/...`), `plano/contrato/dados_10_conhecimento_riscos.md`, `plano/contrato/dados_02_referencia.md`, `plano/contrato/dados_03_empresas_parceiros_produtos.md`, `plano/contrato/dados_01_base_e_transversais.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/integracoes.md`, `plano/contrato/permissoes.md` e `plano/05_MANUAL_DA_IMPORTACAO.md`. Pesquisa: `pesquisa/04_plataformas_globais.md` (seção C, fórmulas dos indicadores) e `pesquisa/08_padroes_do_ecossistema.md` (seções 3.2 e 9.1).

## Regras comuns da fase

Valem para todas as etapas deste arquivo. Cada etapa cita esta seção na linha "Contrato".

1. **Nomes vêm dos tipos gerados.** Coluna de visão e de tabela e argumento de função são os de `src/integrations/supabase/types.ts`. Chave de JSON devolvido por função de borda é a do `schema.ts` da função. Se faltar um campo que a tela precisa, pare, registre em `PROGRESSO.md` (seção "Achados") e não crie visão, coluna nem função.
2. **A casca da página já existe.** A E301 criou uma página para cada rota do contrato. Os caminhos citados aqui seguem o padrão `src/pages/<rota>/<Nome>.tsx`; se a casca estiver em outro caminho, edite a que existe e mantenha a linha da rota em `src/routes/AppRoutes.tsx`.
3. **Reutilize a fundação.** Estados (E303), `TabelaDados` (E304), formulário e campos (E305), seletores (E306), envio de arquivo e visualizadores (E307), comentário e atividades (E308), dicas e glossário (E312), idiomas (E313), gráficos (E314) e mapa (E315).
4. **Componentes.** Componente com nome no contrato fica em `src/features/<domínio>/components/<Nome>.tsx`. Tela sem componente nomeado no contrato é montada, no arquivo da página, com as peças da fundação. Diálogo ou formulário sem nome no contrato fica no arquivo do componente que o abre, com o esquema zod em `schemas/`.
5. **Papéis.** Valores do enum `app_role`: `admin` (administrador), `diretor`, `coordinator` (coordenador), `buyer` (comprador), `finance` (financeiro), `assistente`, `viewer` (leitor). O botão de edição aparece só para quem a política do grupo em `plano/contrato/permissoes.md` deixa gravar. Onde a tela e o grupo divergem, vale o grupo, e a divergência é relatada na PR.
6. **Vigência nunca é apagada.** Em tabela com `vigencia_inicio`, mudar valor é chamar `registrar_nova_vigencia(tabela, linha_atual_id, dados)` (E185), que fecha a linha atual na véspera do novo início e insere a nova em uma transação. Ela aceita `ncm_aliquota`, `ncm_exigencia`, `medida_defesa_comercial`, `parametro_fiscal`, `icms_uf`, `beneficio_fiscal_uf`, `tarifa_local` e `parceiro_tabela_preco`, e exige base legal nas fiscais (`CX096`). A tela não faz `update` no valor de linha existente. Primeira linha de uma chave, sem anterior para fechar, entra por `insert`.
7. **Nada é apagado.** Nenhuma tela chama `delete`. "Excluir" é desativar (`ativo = false`) ou cancelar com motivo (`cancelado_em`, `cancelado_por` e `motivo_cancelamento`, colunas que as etapas de banco criaram).
8. **Exportar.** Desligado por padrão. Botão de exportar só existe quando `usuario_pode_exportar('<escopo>')` devolve verdadeiro, e o arquivo sai pela função de borda `exportar-relatorio`. O componente é um só, `BotaoExportar` (E304); os outros nomes do contrato são configurações dele.
9. **Sem conferência recente.** Linha com `conferido_em` vazio ou com mais de 90 dias aparece em amarelo, com a dica "sem conferência recente".
10. **Textos, domínios e testes.** Textos em `src/locales/pt/<módulo>.json`; valores de domínio de `src/dominio/valores.ts`; testes em pastas `__tests__`, com o cliente Supabase simulado; cada tela testa o fluxo principal e o estado de erro.
11. **Verificação manual.** `supabase db reset`, `npm run dev` e entrada com o usuário do papel indicado, das sementes da E031.

### E435 — Criar o manual e o leitor de artigo
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E076, E077, E160, E161, E219, E301, E303, E305, E312, E395
- **Contrato:** telas `/conhecimento` e `/conhecimento/:slug` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabela `conhecimento_artigo` e domínio `categoria_artigo` (`plano/contrato/dados_10_conhecimento_riscos.md`); tabelas `verificacao_modelo` e `verificacao_execucao` (`plano/contrato/dados_05_sourcing.md`); grupo G21 (`plano/contrato/permissoes.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 6; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/conhecimento/Conhecimento.tsx`, `src/pages/conhecimento/Artigo.tsx`, `src/features/conhecimento/components/IndicePorCategoria.tsx`, `src/features/conhecimento/components/TrilhaPrimeiraImportacao.tsx`, `src/features/conhecimento/components/BuscaConhecimento.tsx`, `src/features/conhecimento/components/LeitorMarkdown.tsx`, `src/features/conhecimento/components/FontesDoArtigo.tsx`, `src/features/conhecimento/components/TermosRelacionados.tsx`, `src/features/conhecimento/components/EditorArtigo.tsx`, `src/features/conhecimento/hooks/useArtigos.ts`, `src/features/conhecimento/hooks/useArtigo.ts`, `src/features/conhecimento/hooks/useTrilhaPrimeiraImportacao.ts`, `src/features/conhecimento/schemas/artigo.ts`, `src/locales/pt/conhecimento.json`, `src/features/conhecimento/__tests__/Manual.test.tsx`

**O que fazer**
1. As duas rotas são abertas a todos os papéis. Edição só para `coordinator` e `admin` (G21).
2. `IndicePorCategoria` (`useArtigos`): artigos com `publicado = true`, agrupados por `categoria` e ordenados por `ordem`, com título, resumo e `revisado_em`.
3. `BuscaConhecimento`: busca textual na coluna `busca` (configuração `portuguese`), com o termo na URL (`?q=`) e filtros por categoria, etapa (`etapa_codigo`) e etiqueta (`tags`).
4. `TrilhaPrimeiraImportacao` (`useTrilhaPrimeiraImportacao`): lê o `verificacao_modelo` ativo de `finalidade = 'primeira_importacao'` e a `verificacao_execucao` desse modelo ligada ao processo mais antigo da empresa (`entidade_tipo = 'processo_importacao'`). Mostra os passos na ordem, com o que já foi respondido, pelo executor de listas da E395.
5. `LeitorMarkdown`: mostra `corpo_md` com a mesma biblioteca do campo markdown da E305, com HTML bruto desligado, sumário pelos títulos e ligações externas com `rel="noopener noreferrer"`. Os termos do glossário ganham a dica da E312.
6. `FontesDoArtigo`: a lista de `fontes` (título, endereço e `conferido_em`). `TermosRelacionados`: os `glossario_termo` com `artigo_id` igual ao do artigo, com ligação para `/conhecimento/glossario?termo=<termo>`.
7. `EditorArtigo` (só para quem edita): título, `slug`, categoria, resumo, corpo (campo markdown com prévia), etapa, modalidades, etiquetas, ordem, fontes e publicado. Ao salvar, grave `revisado_em` de hoje e `revisado_por`. O botão "Novo artigo" fica em `/conhecimento`.
8. Em `Artigo.tsx`, mostre título, categoria, data da revisão, o leitor, as fontes, os termos e, quando houver `etapa_codigo`, a ligação "Ver esta etapa no Kanban". Escreva o teste.

**Detalhes que não podem faltar**
- Sem processo na empresa, a trilha mostra os passos do modelo sem marcação e o texto "Abra o primeiro processo para acompanhar o que já foi feito." Sem execução para o processo, `buyer`, `coordinator` e `admin` veem o botão "Começar a trilha", que cria a execução pela E395; os demais só leem.
- `slug` em minúsculas, com hífen, único. Slug repetido mostra o erro no campo.
- Artigo não é apagado: tirar do ar é desmarcar `publicado`. Artigo não publicado só aparece para quem edita, com o selo "rascunho".
- Slug inexistente: "Artigo não encontrado", com ligação para o manual.
- Sair do editor com alteração não salva pede confirmação.
- Busca sem resultado: "Nada encontrado para <termo>. Tente o glossário.", com a ligação.
- O leitor nunca executa script nem carrega imagem de fora do Storage do projeto.

**Pronto quando**
- [ ] O índice mostra os artigos da carga E218 por categoria.
- [ ] A busca acha artigo por palavra do corpo e guarda o termo na URL.
- [ ] A trilha mostra os passos do modelo de primeira importação, com os respondidos marcados.
- [ ] O artigo mostra corpo, fontes e termos relacionados.
- [ ] `coordinator` cria e edita artigo; `buyer` não vê os botões de edição.
- [ ] Texto com `<script>` no `corpo_md` aparece como texto, sem executar.
- [ ] O teste cobre índice, busca vazia, artigo inexistente, edição com slug repetido e estado de erro.

**Como verificar**
`npm run test -- src/features/conhecimento/__tests__/Manual.test.tsx` verde. Roteiro, como coordenador: abrir `/conhecimento`, buscar "free time", abrir um artigo, editar o resumo e salvar. Conferência: `select revisado_em = current_date, revisado_por is not null from conhecimento_artigo where slug = '<slug>';` devolve `t | t`. A trilha tem o mesmo número de passos de `select count(*) from verificacao_modelo_item i join verificacao_modelo m on m.id = i.modelo_id where m.finalidade = 'primeira_importacao';`.

**Não fazer**
- Não criar o glossário nem a biblioteca de riscos: são da E436.
- Não escrever artigo novo de conteúdo: os textos vêm da carga E218.
- Não criar outro executor de lista de verificação.

### E436 — Criar o glossário e a biblioteca de riscos
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E109, E159, E161, E163, E301, E303, E304, E305, E312, E435
- **Contrato:** telas `/conhecimento/glossario` e `/conhecimento/riscos` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `glossario_termo` e `risco_catalogo` e domínios `categoria_termo` e `categoria_risco` (`plano/contrato/dados_10_conhecimento_riscos.md`); grupo G21 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/conhecimento/Glossario.tsx`, `src/pages/conhecimento/Riscos.tsx`, `src/features/conhecimento/components/ListaAlfabetica.tsx`, `src/features/conhecimento/components/BuscaTermo.tsx`, `src/features/conhecimento/components/CartaoTermo.tsx`, `src/features/conhecimento/components/TabelaRiscos.tsx`, `src/features/conhecimento/components/FichaRisco.tsx`, `src/features/conhecimento/hooks/useGlossario.ts`, `src/features/conhecimento/hooks/useRiscos.ts`, `src/features/conhecimento/schemas/risco.ts`, `src/features/conhecimento/__tests__/GlossarioERiscos.test.tsx`

**O que fazer**
1. As duas rotas são abertas a todos os papéis.
2. `ListaAlfabetica` (`useGlossario`): índice de A a Z; a letra escolhida fica na URL (`?letra=`) e a consulta traz só os termos daquela letra.
3. `BuscaTermo`: busca no servidor pela coluna `busca` e por `sigla`, com filtro por `categoria`. O termo fica na URL (`?termo=`).
4. `CartaoTermo`: termo, sigla, termo em inglês, termo em chinês, definição, exemplo, categoria, os termos de `ver_tambem` (ligações) e a ligação para o artigo, quando houver `artigo_id`.
5. `TabelaRiscos` (`useRiscos`, paginação no servidor): código, título, categoria, etapa, probabilidade, impacto, pontuação (probabilidade × impacto, com cor) e ativo. Filtros na URL: `categoria`, `etapa`, `modal`, `modalidade` e `q`. Alternância de agrupamento: por categoria ou por etapa.
6. `FichaRisco` (gaveta; o código fica na URL, `?risco=RSC-001`): como acontece, sinal de alerta, mitigação, controle no sistema, probabilidade e impacto padrão, modais e modalidades, as condições de `aplica_quando` em texto, a regra de alerta ligada (com ligação para `/config/alertas`) e a fonte.
7. Edição do risco, na própria ficha, para `coordinator` e `admin`: todos os campos menos `codigo`. "Desativar" grava `ativo = false`. "Novo risco" abre a ficha em branco.
8. Escreva o teste das duas telas.

**Detalhes que não podem faltar**
- A regra "termo do glossário vira dica em qualquer tela" já é da E312. Esta etapa só confere que o termo editado aparece na dica: depois de qualquer gravação em `glossario_termo`, invalide a consulta que a E312 usa.
- O glossário é só leitura nesta tela: o contrato não lista componente de edição para ele.
- Código de risco novo: se a E168 gera `codigo` para `risco_catalogo`, não mostre o campo; se não gera, peça o código no formato `RSC-NNN` e recuse repetido.
- `aplica_quando` é JSON: mostre cada condição em uma linha legível e, na edição, um campo de texto validado como JSON.
- Risco não é apagado. Risco inativo aparece esmaecido e só quando o filtro "mostrar inativos" está ligado.
- Pontuação: de 1 a 6 verde, de 8 a 12 âmbar, de 15 a 25 vermelha, sempre com o número escrito.
- Vazio do glossário na letra: "Nenhum termo com a letra <letra>."

**Pronto quando**
- [ ] O glossário mostra os termos da carga E218 por letra e acha por sigla.
- [ ] O cartão mostra sigla, inglês, definição e exemplo.
- [ ] A tabela de riscos filtra por categoria e por etapa, com os filtros na URL.
- [ ] A ficha mostra as quatro partes: como acontece, sinal, mitigação e controle no sistema.
- [ ] `coordinator` edita e desativa risco; `buyer` só lê.
- [ ] O teste cobre busca de termo, letra vazia, ficha do risco, edição com JSON inválido e estado de erro.

**Como verificar**
`npm run test -- src/features/conhecimento/__tests__/GlossarioERiscos.test.tsx` verde. Roteiro, com qualquer papel: abrir `/conhecimento/glossario?letra=F`; o número de cartões é igual a `select count(*) from glossario_termo where upper(left(termo, 1)) = 'F';`. Abrir `/conhecimento/riscos?categoria=pagamento_cambio`: as linhas são as de `select codigo from risco_catalogo where categoria = 'pagamento_cambio' and ativo;`.

**Não fazer**
- Não recriar a dica de glossário da E312.
- Não criar risco de processo aqui: `processo_risco` é da aba Riscos (E372).
- Não apagar termo nem risco.

### E437 — Criar o assistente
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E166, E278, E301, E303, E435
- **Contrato:** tela `/conhecimento/assistente` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); função de borda `ia-assistente` (`plano/contrato/integracoes.md`); tabela `assistente_consulta` (`plano/contrato/dados_10_conhecimento_riscos.md`); grupo G23 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/conhecimento/Assistente.tsx`, `src/features/conhecimento/components/ConversaAssistente.tsx`, `src/features/conhecimento/components/FontesDaResposta.tsx`, `src/features/conhecimento/components/AvaliarResposta.tsx`, `src/features/conhecimento/hooks/useAssistente.ts`, `src/features/conhecimento/hooks/useConsultasAssistente.ts`, `src/features/conhecimento/__tests__/Assistente.test.tsx`

**O que fazer**
1. Rota aberta a todos os papéis.
2. `useConsultasAssistente`: lê as consultas do próprio usuário em `assistente_consulta`, da mais nova para a mais antiga, com paginação no servidor.
3. `useAssistente`: chama `ia-assistente` com `{ acao: 'perguntar', pergunta, contexto_tipo?, contexto_id?, historico? }` e recebe `{ consulta_id, resposta_md, fontes, aviso }` (formato da E278). `historico` leva até os quatro últimos pares de pergunta e resposta da conversa aberta.
4. `ConversaAssistente`: campo de pergunta (de 5 a 1.000 caracteres), botão de enviar, a conversa da sessão e, acima, as consultas anteriores. A resposta passa pelo `LeitorMarkdown` da E435. Os rótulos de citação (`A1`, `G1`, `R1`, `P1`) viram ligação para a fonte correspondente.
5. `FontesDaResposta`: lista de `fontes` (`rotulo`, `tipo`, `titulo` e `rota`), cada uma com ligação para a `rota`.
6. `AvaliarResposta`: dois botões, "ajudou" e "não ajudou". Chama `ia-assistente` com `{ acao: 'avaliar', consulta_id, avaliacao: 1 | -1 }`.
7. Com `?contexto_tipo=processo_importacao&contexto_id=<id>` na URL, mande o contexto e mostre o selo "Sobre o processo <código>", com botão de remover.
8. Rodapé fixo: "O assistente responde com o que há no manual, no glossário, nos riscos e nos dados que você pode ver. Não substitui o despachante nem o contador em decisão fiscal." Escreva o teste.

**Detalhes que não podem faltar**
- Resposta 503 com `IA_NAO_CONFIGURADA`: "O assistente não está configurado. O manual e o glossário continuam disponíveis.", com as duas ligações. Resposta 429: "Limite de uso atingido. Tente mais tarde." Resposta 503 com `IA_INDISPONIVEL`: mensagem com "Tentar de novo".
- Resposta com `fontes` vazia mostra o texto devolvido ("Não sei responder com o que o sistema tem.") e nenhuma fonte.
- O `aviso` devolvido pela função aparece abaixo da resposta, sempre.
- A avaliação é gravada só pela função (G23): não faça `update` em `assistente_consulta`.
- Enquanto espera a resposta, o botão de enviar fica desabilitado; enviar duas vezes a mesma pergunta não gera duas chamadas.
- Custo e tokens não aparecem para o usuário.
- Sugestões de primeira pergunta, em `src/locales/pt/conhecimento.json`: "O que é free time?", "O que conferir no rascunho do BL?" e "Quando o saldo pode ser pago?".
- A conversa não é guardada em `localStorage`.

**Pronto quando**
- [ ] Pergunta enviada mostra a resposta com as citações ligadas às fontes.
- [ ] A lista de fontes leva à rota de cada uma.
- [ ] Avaliar chama a função com `acao: 'avaliar'` e marca o botão escolhido.
- [ ] Sem IA configurada, a tela mostra a mensagem e as ligações para manual e glossário.
- [ ] O contexto de processo vai na chamada e aparece no selo.
- [ ] O teste cobre resposta com fonte, resposta "não sei", IA não configurada, limite atingido e avaliação.

**Como verificar**
`npm run test -- src/features/conhecimento/__tests__/Assistente.test.tsx` verde. Roteiro, com `DEEPSEEK_API_KEY` no ambiente local: perguntar "o que é free time?" e clicar em "ajudou". Conferência: `select pergunta, jsonb_array_length(fontes) >= 1, avaliacao from assistente_consulta order by created_at desc limit 1;` devolve a pergunta, `t` e `1`. Sem a chave: a tela mostra "O assistente não está configurado".

**Não fazer**
- Não chamar provedor de IA pelo navegador.
- Não deixar o assistente executar ação: ele só responde.
- Não gravar nem alterar `assistente_consulta` pela tela.

### E438 — Criar as decisões registradas e as lições aprendidas
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E109, E110, E165, E168, E170, E185, E301, E303, E304, E305, E306, E435
- **Contrato:** telas `/conhecimento/decisoes` e `/conhecimento/licoes` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `decisao_registro` e `licao_aprendida` (`plano/contrato/dados_10_conhecimento_riscos.md`); tabela `kanban_etapa_item_modelo` (`plano/contrato/dados_06_processo.md`); funções `licao_virar_item` e `registrar_decisao` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G10 e G22 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/conhecimento/Decisoes.tsx`, `src/pages/conhecimento/Licoes.tsx`, `src/features/conhecimento/hooks/useDecisoes.ts`, `src/features/conhecimento/hooks/useLicoes.ts`, `src/features/conhecimento/hooks/useLicaoParaChecklist.ts`, `src/features/conhecimento/schemas/decisao.ts`, `src/features/conhecimento/schemas/licao.ts`, `src/features/conhecimento/__tests__/DecisoesELicoes.test.tsx`

**O que fazer**
1. O contrato não nomeia componentes para estas duas telas: monte cada uma no arquivo da página, com a `TabelaDados` (E304) e o formulário da E305.
2. Decisões, lista (`useDecisoes`, paginação no servidor): código, tipo, título, decidida por, decidida em, revisar em e status. Filtros na URL: `tipo`, `status`, período e `q`.
3. Decisões, detalhe (gaveta; `?decisao=<código>`): contexto, opções, decisão e consequências pelo `LeitorMarkdown` da E435; a decisão que ela substitui; e a entidade ligada (`entidade_tipo = 'simulacao_comparacao'` leva a `/simulador/comparar/<entidade_id>`).
4. Decisões, formulário (para `coordinator`, `diretor` e `admin`): `tipo`, `titulo`, `contexto_md`, `opcoes_md`, `decisao_md`, `consequencias_md`, `decidida_por` (padrão: nome do usuário), `decidida_em`, `revisar_em` e `substitui_id`. Decisão nova é gravada por `supabase.rpc('registrar_decisao', { dados })`, com esses campos como chaves de `dados`.
5. Lições, lista (`useLicoes`, paginação no servidor): categoria, processo, fornecedor, o que aconteceu, o que fazer diferente, se virou item de lista de verificação, e quem registrou. Filtros na URL: `categoria`, `processo`, `fornecedor` e `virou_item`.
6. Lições, formulário (todos menos `viewer`): `processo_id`, `ocorrencia_id`, `fornecedor_id`, `categoria`, `o_que_aconteceu_md` e `o_que_fazer_diferente_md`. `registrada_por` é o usuário.
7. "Transformar em item de lista de verificação" (`useLicaoParaChecklist`; só `coordinator` e `admin`): diálogo com etapa (`kanban_etapa` ativa), título (padrão: a primeira linha de `o_que_fazer_diferente_md`), ajuda, obrigatório (padrão desligado), papel responsável e código do item (sugerido a partir do título: minúsculas, números e sublinhado). Chama `supabase.rpc('licao_virar_item', { licao_id, etapa_id, dados })`, com `titulo`, `codigo`, `tipo = 'manual'`, `obrigatorio`, `ajuda_md` e `papel_responsavel` em `dados`. A função cria o item no fim da lista e marca a lição, em uma transação. Modal, modalidade e condição do item se ajustam depois, em `/config/kanban` (E450).
8. Escreva o teste das duas telas.

**Detalhes que não podem faltar**
- Decisão não é apagada: sai de vigor por `status = 'revogada'` ou por outra decisão com `substitui_id`. Ao gravar decisão com `substitui_id`, `registrar_decisao` liga as duas e passa a antiga para `substituida`; a tela não altera a antiga. Revogar é `update` em `status`, com confirmação.
- Decisão com `revisar_em` vencida mostra o selo "revisar".
- Erro de qualquer das duas funções não grava nada pela metade: mostre a mensagem e mantenha o que foi digitado. Código de item repetido na etapa aparece no campo.
- O item novo vale para os processos que entrarem na etapa dali em diante: diga isso no diálogo.
- Lição que já virou item mostra a etapa e o título do item, sem o botão.
- `viewer` lê as duas telas e não vê botão de gravação.
- Vazios: "Nenhuma decisão registrada." e "Nenhuma lição registrada. Registre ao encerrar um processo ou uma ocorrência."

**Pronto quando**
- [ ] A lista de decisões filtra por tipo e status, com os filtros na URL.
- [ ] Decisão que substitui outra deixa a antiga como `substituida`.
- [ ] `buyer` não vê o formulário de decisão e registra lição.
- [ ] Transformar lição em item cria a linha em `kanban_etapa_item_modelo` e marca a lição.
- [ ] Lição já transformada não mostra o botão de novo.
- [ ] O teste cobre as duas listas, a substituição de decisão, o código de item repetido e o estado de erro.

**Como verificar**
`npm run test -- src/features/conhecimento/__tests__/DecisoesELicoes.test.tsx` verde. Roteiro, como coordenador: registrar uma lição e transformá-la em item da etapa `pedido`. Conferência: `select l.virou_item_de_checklist, m.titulo, e.codigo from licao_aprendida l join kanban_etapa_item_modelo m on m.id = l.kanban_item_modelo_id join kanban_etapa e on e.id = m.etapa_id order by l.created_at desc limit 1;` devolve `t`, o título e `pedido`.

**Não fazer**
- Não instanciar o item novo nos processos que já estão na etapa.
- Não registrar decisão de comparação de cenários aqui: ela nasce na E429.
- Não gravar em `kanban_etapa_item_modelo` por esta tela: só por `licao_virar_item`.
- Não apagar decisão nem lição.

### E439 — Criar a lista de produtos e a importação do catálogo
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E068, E168, E289, E301, E303, E304, E305, E306
- **Contrato:** tela `/cadastros/produtos` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabela `produto` e domínio `status_produto` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); função de borda `sincronizar-produtos-gifts` (`plano/contrato/integracoes.md`); grupo G06 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/produtos/Produtos.tsx`, `src/features/cadastros/components/TabelaProdutos.tsx`, `src/features/cadastros/components/DialogoImportarDoCatalogo.tsx`, `src/features/cadastros/hooks/useProdutos.ts`, `src/features/cadastros/hooks/useCatalogoEspelhado.ts`, `src/features/cadastros/schemas/produto.ts`, `src/locales/pt/cadastros.json`, `src/features/cadastros/__tests__/Produtos.test.tsx`

**O que fazer**
1. Rota aberta a todos os papéis. Edição para `buyer`, `coordinator` e `admin` (G06).
2. `useProdutos(filtros)`: lê `produto` com NCM e fornecedor nacional, com paginação no servidor e filtros na URL: `status`, `categoria`, `ncm`, `sem_ncm`, marcações (`tem_bateria`, `tem_radiofrequencia`, `contato_alimento`, `uso_infantil`, `marca_terceiro`), `origem` (catálogo ou próprio) e `q` (busca textual em nome e descrição).
3. `TabelaProdutos`: foto, código, nome, SKU, categoria, NCM com a confiança, status, as marcações em ícone com texto, preço nacional, preço alvo em dólar, fornecedor nacional e o selo "catálogo" quando há `gifts_produto_id`. A linha leva a `/cadastros/produtos/:id`.
4. Filtro padrão: esconde os produtos do catálogo ainda não trazidos (com `gifts_produto_id` e `status = 'ideia'`). A caixa "mostrar o catálogo inteiro" tira o filtro.
5. "Novo produto": formulário curto, em diálogo no arquivo da tabela, com `nome`, `nome_en`, `categoria`, `unidade_id`, `ncm_id` e `status`. Depois de gravar, abre a ficha.
6. `DialogoImportarDoCatalogo` (`useCatalogoEspelhado`): busca, entre os produtos que a rotina `sincronizar-produtos-gifts` já espelhou (`gifts_produto_id` preenchido e `status = 'ideia'`), por nome ou SKU, com paginação. Marcar e confirmar grava `status = 'em_estudo'` nos escolhidos.
7. Depois de importar um produto só, abra a ficha dele; com vários, volte à lista filtrada por `status = 'em_estudo'`.
8. Escreva o teste.

**Detalhes que não podem faltar**
- A função `sincronizar-produtos-gifts` é rotina (autentica por `x-cron-secret`): a tela não a chama. "Trazer do Gestão de Produtos" é escolher, entre os produtos já espelhados, os que entram no estudo de importação.
- Sem nenhum produto espelhado, o diálogo mostra: "Nenhum produto do catálogo espelhado. A rotina `sincronizar-produtos-gifts` traz o catálogo quando a integração com o Gifts está configurada (veja em Configurações > Integrações)."
- Campos espelhados (`sku_promo`, `nome`, `descricao`, `categoria`, `foto_url` e `ncm_id`, lista da E289) só mudam pela sincronização: em produto do catálogo, a tela não os edita.
- `codigo` é gerado pelo banco (E168).
- Produto não é apagado: sai de uso por `status = 'descontinuado'`.
- `viewer` e `assistente` leem a lista e não veem "Novo produto" nem "Importar do catálogo".
- Vazio: "Nenhum produto. Traga do catálogo ou cadastre o primeiro.", com os dois botões.

**Pronto quando**
- [ ] A lista filtra por status, NCM e marcações, com os filtros na URL.
- [ ] Produto do catálogo aparece com o selo e não entra na lista padrão enquanto é `ideia`.
- [ ] Importar do catálogo passa os escolhidos para `em_estudo`.
- [ ] Produto novo recebe código do banco e abre na ficha.
- [ ] Nenhuma chamada a `sincronizar-produtos-gifts` sai da tela.
- [ ] O teste cobre a lista, o diálogo sem catálogo, a importação e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/Produtos.test.tsx` verde. Roteiro, no banco local: transforme um produto de demonstração em produto de catálogo ainda não trazido, com `update produto set gifts_produto_id = gen_random_uuid(), status = 'ideia' where id = (select id from produto order by created_at limit 1) returning codigo;`. Como comprador, abrir "Importar do catálogo", marcar esse produto e confirmar. Conferência: `select status from produto where codigo = '<código devolvido>';` devolve `em_estudo`.

**Não fazer**
- Não chamar o Gifts pelo navegador nem pela função de rotina.
- Não criar a ficha do produto: é da E440.
- Não alterar campo espelhado de produto do catálogo.

### E440 — Criar a ficha do produto
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E069, E070, E079, E084, E146, E180, E196, E286, E301, E303, E305, E307, E406, E430, E432, E439
- **Contrato:** tela `/cadastros/produtos/:id` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `produto`, `produto_conformidade`, `produto_catalogo_pu` e `produto_preco_historico` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); tabela `classificacao_fiscal_parecer` (`plano/contrato/dados_08_aduana_fiscal.md`); tabela `fornecedor_oferta` (`plano/contrato/dados_05_sourcing.md`); função `verificar_conformidade_produto` e visão `vw_ncm_atributos` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G06 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/produtos/ProdutoFicha.tsx`, `src/features/cadastros/components/produto/AbaDados.tsx`, `AbaEspecificacao.tsx`, `AbaEmbalagem.tsx`, `AbaNcmETributos.tsx`, `AbaConformidade.tsx`, `AbaCatalogoPortalUnico.tsx`, `AbaPrecos.tsx`, `AbaFornecedores.tsx` e `AbaArquivos.tsx` (na mesma pasta), `src/features/cadastros/hooks/useProduto.ts`, `src/features/cadastros/hooks/useVerificarConformidade.ts`, `src/features/cadastros/schemas/produtoFicha.ts`, `src/features/cadastros/__tests__/ProdutoFicha.test.tsx`

**O que fazer**
1. Cabeçalho: foto, código, nome, status, selo "catálogo" e as três ações do contrato: "Verificar conformidade", "Simular custo" (`/simulador/nova?produto=<id>`) e "Abrir cotação" (`/cotacoes/nova?produtos=<id>`, E406). A aba aberta fica na URL (`?aba=`).
2. Aba Dados: `nome`, `nome_en`, `nome_zh`, `sku_promo`, `descricao`, `categoria`, `unidade_id`, `material`, `status`, as cinco marcações, `fornecedor_nacional_id`, `preco_nacional_brl` com `preco_nacional_em`, `preco_alvo_usd`, `volume_anual_estimado` e `observacao`. Aba Especificação: `descricao_tecnica_md` (campo markdown) e `especificacoes` (pares de chave e valor).
3. Aba Embalagem: peso e medidas da unidade, `unidades_por_caixa`, medidas e peso da caixa e `caixa_cbm` (só leitura, gerada pelo banco). Abaixo, quantas unidades cabem em cada tipo de contêiner, pelas funções `cubagem.ts` e `ocupacao.ts` (E425 e E430), com ligação para `/ferramentas/cubagem`.
4. Aba NCM e tributos: `ncm_id` e `ncm_confianca`; a `FichaNCM` (E432) em modo `leitura`; a `SugestaoDeNCM` (E432); e a lista de `classificacao_fiscal_parecer` (o vigente primeiro), com o formulário "Novo parecer": `ncm_id`, `ncm_alternativas`, `fundamento_md`, `consulta_formal_numero`, `validado_por_parceiro_id`, `validado_em`, `risco` e anexo.
5. Aba Conformidade: lista de `produto_conformidade` (órgão, tipo, descrição, status, certificado, titular, validade, parceiro, custo e anexo), editável linha a linha. "Verificar conformidade" (`useVerificarConformidade`) chama `verificar_conformidade_produto(produto_id)` e mostra o resumo devolvido: exigências, medidas de defesa comercial e alíquotas.
6. Aba Catálogo do Portal Único: uma ficha de `produto_catalogo_pu` por empresa: `denominacao`, `descricao_detalhada`, `ncm_id`, `atributos`, `fabricante_fornecedor_id`, `codigo_operador_estrangeiro`, `codigo_catalogo`, `versao`, `situacao` e `transmitido_em`. O formulário de `atributos` é montado pela visão `vw_ncm_atributos`, filtrada pelo NCM da ficha: um campo por atributo exigido, com os obrigatórios marcados. Se a visão não tiver linha para o NCM, mostre "Atributos deste NCM ainda não carregados" e deixe os pares de chave e valor livres.
7. Aba Preços: tabela e gráfico de `produto_preco_historico` por origem (nacional, cotação no exterior, importação realizada e simulação). Aba Fornecedores: `fornecedor_oferta` do produto e os itens de cotação recebidos (`cotacao_fornecedor_item` pelo `rfq_item` do produto), com ligação para o fornecedor. Aba Arquivos: anexos de `entidade_tipo = 'produto'`, pelo envio da E307.
8. Escreva o teste.

**Detalhes que não podem faltar**
- Em produto do catálogo, os campos espelhados ficam só leitura, com a dica "vem do Gestão de Produtos".
- Decisão D-06: o NCM de produto de catálogo é do Gifts. Parecer com NCM diferente do espelhado mostra o aviso "O parecer vira proposta de revisão para o Gestão de Produtos"; a proposta sai por evento do banco (E286), não pela tela.
- Novo parecer: só insira a linha nova; o gatilho do banco (F09) tira o `vigente` do anterior. Parecer não é apagado.
- O sistema não transmite nada ao Portal Único: `codigo_catalogo`, `situacao` e `transmitido_em` são digitados depois que o despachante cadastra. Diga isso na aba.
- Conformidade com `valido_ate` em 30 dias ou menos fica em âmbar; vencida, em vermelho.
- Marcar bateria, radiofrequência, contato com alimento, uso infantil ou marca de terceiro mostra a dica "rode Verificar conformidade".
- Preço nacional é gravado na aba Dados; a aba Preços só lê o histórico.
- `viewer` e `assistente` leem todas as abas, sem botão de gravação.

**Pronto quando**
- [ ] As nove abas do contrato abrem pela URL.
- [ ] A aba Embalagem mostra a cubagem gerada e a ocupação por contêiner.
- [ ] "Verificar conformidade" cria ou atualiza as linhas de `produto_conformidade` e mostra o resumo.
- [ ] Novo parecer deixa só um parecer vigente por produto.
- [ ] A ficha do Portal Único pede os atributos que `vw_ncm_atributos` devolve para o NCM (teste).
- [ ] Produto do catálogo não deixa editar os campos espelhados.
- [ ] "Simular custo" abre a nova simulação com o produto preenchido.
- [ ] O teste cobre a troca de aba, o parecer novo, a verificação de conformidade e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/ProdutoFicha.test.tsx` verde. Roteiro, como comprador: abrir um produto com NCM da carga E213, marcar "tem radiofrequência", salvar e clicar "Verificar conformidade". Conferência: `select count(*) from produto_conformidade where produto_id = '<id>';` passa a ser maior que zero, e `select count(*) from classificacao_fiscal_parecer where produto_id = '<id>' and vigente;` é `1` depois de gravar dois pareceres.

**Não fazer**
- Não criar o editor de alíquota: é da E441.
- Não transmitir dado ao Portal Único nem ao Gifts.
- Não calcular custo de importação na ficha: leva ao simulador.

### E441 — Criar o cadastro de NCM
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E050, E051, E052, E056, E057, E185, E301, E303, E305, E387, E432
- **Contrato:** tela `/cadastros/ncm` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `ncm`, `ncm_aliquota`, `ncm_exigencia` e `medida_defesa_comercial` (`plano/contrato/dados_02_referencia.md`); função `registrar_nova_vigencia` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G01 e G02 (`plano/contrato/permissoes.md`); função de borda `fonte-defesa-comercial` (`plano/contrato/integracoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/ncm/Ncm.tsx`, `src/features/cadastros/components/ncm/ArvoreNCM.tsx`, `src/features/cadastros/components/ncm/EditorAliquota.tsx`, `src/features/cadastros/components/ncm/FichaNCM.tsx` (E432), `src/features/cadastros/hooks/useArvoreNcm.ts`, `src/features/cadastros/hooks/useSalvarAliquota.ts`, `src/features/cadastros/schemas/aliquota.ts`, `src/features/cadastros/__tests__/CadastroNCM.test.tsx`

**O que fazer**
1. Rota aberta a todos os papéis. Edição de alíquota só para `admin`; de exigência e medida, para `admin` e `finance`.
2. `ArvoreNCM` (`useArvoreNcm`): os capítulos de 01 a 97 como nós. Ao abrir um capítulo, busque as linhas de `ncm` daquele `capitulo` e monte posição e subposição pelas colunas `posicao` e `subposicao`. O código escolhido fica na URL (`?codigo=`). Acima da árvore, a `BuscaNCM` (`src/components/BuscaNCM.tsx`, E387).
3. À direita, a `FichaNCM` (E432). Em modo `edicao`, cada seção ganha os botões desta etapa, para quem pode gravar nela.
4. `EditorAliquota` (`useSalvarAliquota`): formulário de nova alíquota do NCM para um tributo: `tributo_id`, `tipo`, `aliquota_pct` ou `valor_especifico` com `unidade_especifica`, `ex_codigo`, `vigencia_inicio`, `fonte_url` e a base da mudança em texto. Grava `fonte = 'manual'` e `conferido_em` de hoje.
5. Ao salvar, ache a linha aberta do mesmo NCM, tributo e `ex_codigo` e chame `supabase.rpc('registrar_nova_vigencia', { tabela: 'ncm_aliquota', linha_atual_id, dados })` (regra 6 do topo), com a base da mudança em `dados`. Mostre antes a confirmação com os dois valores, o antigo e o novo. Sem linha aberta, insira a primeira.
6. Botão "Conferi hoje" em cada alíquota vigente: grava só `conferido_em`.
7. Exigências e medidas de defesa comercial: formulário de linha nova, por `insert`, e de mudança de linha que já existe, por `registrar_nova_vigencia` (campos das tabelas `ncm_exigencia` e `medida_defesa_comercial`), com `base_legal` ou `ato_normativo` obrigatório, e o botão "Encerrar vigência", que grava `vigencia_fim`.
8. Medida de defesa comercial com `ativo = false` aparece no filtro "aguardando revisão", com o botão "Ativar", que grava `ativo = true` e `conferido_em`. Escreva o teste.

**Detalhes que não podem faltar**
- Nunca faça `update` em `aliquota_pct`, `valor_especifico` ou `valor` de linha existente: mudar valor é linha nova (regra 6 do topo).
- Novo início de vigência tem de ser posterior ao início da linha que será fechada; senão, erro no campo.
- A mudança detectada pela rotina `fonte-defesa-comercial` abre alerta e só vale no cálculo depois da revisão de uma pessoa: por isso o filtro "aguardando revisão".
- Linha com `fonte` diferente de `manual` veio de conector (E236 a E238 e E245): mostre a fonte e não deixe editar o texto; só encerrar vigência ou inserir linha nova.
- Alíquota é do G01: só `admin` grava. Exigência e medida são do G02: gravam `admin` e `finance`.
- Capítulo sem código mostra "sem códigos carregados". A árvore não carrega todos os NCMs de uma vez.
- A troca de vigência é uma transação só: em erro, nada muda; mostre a mensagem (`CX096` no campo da base legal).

**Pronto quando**
- [ ] A árvore abre capítulo, posição e subposição e leva o código para a URL.
- [ ] Nova alíquota fecha a anterior e cria a nova: ficam duas linhas, sem sobreposição.
- [ ] Vigência anterior à da linha atual é recusada.
- [ ] "Conferi hoje" muda só `conferido_em`.
- [ ] Medida aguardando revisão é ativada pelo botão.
- [ ] `coordinator` não vê botão de edição; `finance` só vê os de exigência e medida.
- [ ] O teste cobre a árvore, a troca de alíquota, a recusa de vigência e o erro da função.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/CadastroNCM.test.tsx` verde. Roteiro, como administrador: abrir um NCM, trocar a alíquota do II com vigência a partir de amanhã. Conferência: `select aliquota_pct, vigencia_inicio, vigencia_fim, fonte from ncm_aliquota a join tributo t on t.id = a.tributo_id join ncm n on n.id = a.ncm_id where n.codigo = '<código>' and t.codigo = 'II' order by vigencia_inicio;` devolve a linha antiga com `vigencia_fim` de hoje e a nova com `fonte = 'manual'`.

**Não fazer**
- Não recriar a `FichaNCM` nem a `BuscaNCM`.
- Não apagar nem sobrescrever alíquota, exigência ou medida.
- Não rodar conector pela tela: a carga oficial é das rotinas da F15.

### E442 — Criar o cadastro de parceiros
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E063, E064, E065, E066, E112, E185, E241, E301, E303, E304, E305, E306, E307
- **Contrato:** tela `/cadastros/parceiros` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `parceiro`, `parceiro_contato`, `parceiro_tabela_preco` e `parceiro_avaliacao` e domínio `tipo_parceiro` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); função de borda `fonte-cnpj` (`plano/contrato/integracoes.md`); grupos G04 e G05 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/parceiros/Parceiros.tsx`, `src/features/cadastros/components/TabelaParceiros.tsx`, `src/features/cadastros/components/FichaParceiro.tsx`, `src/features/cadastros/hooks/useParceiros.ts`, `src/features/cadastros/hooks/useParceiro.ts`, `src/features/cadastros/hooks/useConsultarCnpj.ts`, `src/features/cadastros/schemas/parceiro.ts`, `src/features/cadastros/__tests__/Parceiros.test.tsx`

**O que fazer**
1. Rota aberta a todos os papéis. Edição de parceiro e contato para `buyer`, `coordinator` e `admin` (G04).
2. `TabelaParceiros` (`useParceiros`, paginação no servidor): abas por `tipo` (os valores de `tipo_parceiro`), com razão social, nome fantasia, documento, país, estado, cidade, nota e ativo. Para armador, mostre `scac`; para companhia aérea, `iata`. Filtros na URL: `tipo`, `uf`, `ativo` e `q`.
3. "Novo parceiro": `tipo`, `razao_social`, `nome_fantasia`, `documento`, `pais_id`, `uf_id`, `cidade`, `endereco`, `site`, `scac` e `prefixos_conteiner` (armador), `iata` (companhia aérea), `atende_locais`, `condicoes_md` e `observacao`.
4. Botão "Buscar CNPJ" (`useConsultarCnpj`), quando o país é o Brasil: chama `fonte-cnpj` com `{ cnpj, destino: 'parceiro' }`, sem `destino_id`, para a função só consultar, e preenche o formulário com o `dados` devolvido. A gravação é a do formulário.
5. `FichaParceiro` (gaveta; `?parceiro=<id>`), com quatro seções. Contatos (`parceiro_contato`): nome, cargo, e-mail, telefone, WhatsApp, idioma, principal, se recebe alertas e quais.
6. Seção Tabela de preço (`parceiro_tabela_preco`): serviço, categoria de custo, base, valor, moeda, mínimo, máximo, condição, vigência e anexo. Nova linha pela regra 6 do topo; "Encerrar vigência" grava `vigencia_fim`.
7. Seção Processos: os processos em que o parceiro é despachante, agente de carga, seguradora, transportadora ou importador de registro (`processo_importacao`, pelas cinco colunas). Seção Avaliações (`parceiro_avaliacao`): as quatro notas, o comentário, o processo e o formulário "Avaliar parceiro".
8. Escreva o teste.

**Detalhes que não podem faltar**
- A tabela de preço segue o G05: `viewer` e `assistente` não veem a seção; `buyer` e `diretor` só leem; gravam `coordinator`, `finance` e `admin`.
- CNPJ validado pelo campo da E305 quando o país é o Brasil; parceiro estrangeiro aceita qualquer texto em `documento`.
- Erros de `fonte-cnpj`: 404 `CNPJ_NAO_ENCONTRADO` ("CNPJ não encontrado nas bases públicas"), 503 `PROVEDORES_INDISPONIVEIS` ("Consulta indisponível agora; preencha à mão") e 422 no campo.
- `singu_fornecedor_id` e `singu_transportadora_id` são só leitura, com a dica "vem da integração com o Singu".
- Parceiro não é apagado: "Desativar" grava `ativo = false`. Só um contato `principal` por parceiro: marcar outro desmarca o anterior.
- `nota` é a média das avaliações, mantida pelo banco: a tela não grava.
- Notas de 1 a 5; `avaliado_por` é o usuário.

**Pronto quando**
- [ ] A lista separa os parceiros por tipo e filtra pela URL.
- [ ] "Buscar CNPJ" preenche razão social e endereço.
- [ ] A ficha mostra contatos, tabela de preço, processos e avaliações.
- [ ] Nova linha de preço fecha a vigência anterior do mesmo serviço.
- [ ] `viewer` não vê a tabela de preço; `buyer` edita parceiro e contato e não vê botão de gravar na tabela de preço.
- [ ] O teste cobre a lista, a ficha, o CNPJ não encontrado e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/Parceiros.test.tsx` verde. Roteiro, como coordenador: cadastrar um despachante, incluir o serviço `honorario_despacho` com vigência de hoje e, depois, outro valor com vigência do mês seguinte. Conferência: `select valor, vigencia_inicio, vigencia_fim from parceiro_tabela_preco where parceiro_id = '<id>' and servico = 'honorario_despacho' order by vigencia_inicio;` devolve duas linhas, a primeira com `vigencia_fim` preenchida.

**Não fazer**
- Não cadastrar fornecedor estrangeiro aqui: é de `/fornecedores` (E396).
- Não criar contrato de trading: é da E443.
- Não gravar chave do Singu pela tela.

### E443 — Criar empresas, habilitações e contratos com tradings
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E018, E058, E061, E062, E067, E163, E241, E301, E303, E304, E305, E306, E307
- **Contrato:** telas `/cadastros/empresas` e `/cadastros/tradings` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `empresa`, `empresa_habilitacao` e `trading_contrato` e domínios `regime_empresa`, `radar_modalidade` e `tipo_habilitacao` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupos G03 e G05 (`plano/contrato/permissoes.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/empresas/Empresas.tsx`, `src/pages/cadastros/tradings/Tradings.tsx`, `src/features/cadastros/components/ListaEmpresas.tsx`, `src/features/cadastros/components/FichaEmpresa.tsx`, `src/features/cadastros/components/TabelaHabilitacoes.tsx`, `src/features/cadastros/components/TabelaContratosTrading.tsx`, `src/features/cadastros/components/ComparativoTradings.tsx`, `src/features/cadastros/hooks/useEmpresas.ts`, `src/features/cadastros/hooks/useTradingContratos.ts`, `src/features/cadastros/schemas/empresa.ts`, `src/features/cadastros/schemas/tradingContrato.ts`, `src/routes/papeisPorRota.ts`, `src/features/cadastros/__tests__/EmpresasETradings.test.tsx`

**O que fazer**
1. Papéis das rotas: `/cadastros/empresas`, `admin` e `diretor`; `/cadastros/tradings`, `coordinator`, `diretor`, `finance`, `admin` e `buyer` (só leitura).
2. `ListaEmpresas` (`useEmpresas`): razão social, CNPJ, estado, regime, modalidade do Radar, limite, validade do Radar e ativo.
3. `FichaEmpresa`: `empresa_tenant_id` (uma das empresas do grupo em `tenants` ainda sem linha em `empresa`), `razao_social`, `nome_fantasia`, `cnpj`, `inscricao_estadual`, `regime`, `uf_id`, `cidade`, `endereco`, `cep`, `cnae_principal`, `matriz_id`, `radar_modalidade`, `radar_limite_usd`, `radar_valido_ate`, `contribuinte_icms` e `ativo`. Botão "Buscar CNPJ": `fonte-cnpj` com `{ cnpj, destino: 'empresa' }`, sem `destino_id`, para a função só consultar, preenchendo o formulário com o `dados` devolvido.
4. `TabelaHabilitacoes`, dentro da ficha: `tipo`, `numero`, órgão, parceiro vinculado, `emitido_em`, `valido_ate`, `situacao` e anexo, com formulário de nova habilitação e de edição.
5. `TabelaContratosTrading` (`useTradingContratos`, paginação no servidor): trading, empresa, modalidade, estado de desembaraço, benefício fiscal, taxa de administração, taxa mínima, base da taxa, repasse do benefício, data do vínculo no Portal Único, vigência e ativo.
6. Formulário do contrato: `parceiro_id` (parceiro de tipo `trading`), `empresa_id`, `modalidade`, `uf_desembaraco_id`, `beneficio_fiscal_id`, `taxa_administracao_pct`, `taxa_minima_brl`, `base_taxa`, `custos_inclusos_md`, `repasse_beneficio_pct`, `prazo_pagamento_md`, `vinculo_portal_unico_em`, `vigencia_inicio`, `vigencia_fim` e anexo.
7. `ComparativoTradings`: de dois a quatro contratos lado a lado: taxa, mínimo, base, estado, benefício (com a carga efetiva interna, a interestadual e o fundo de `beneficio_fiscal_uf`), repasse, custos inclusos e prazo de pagamento. Ligação "Comparar custo no simulador" (`/simulador`).
8. Escreva o teste das duas telas.

**Detalhes que não podem faltar**
- `cnpj` com 14 posições, aceitando letras, com o dígito conferido pelo campo da E305. `finance_empresa_id` é só leitura.
- Radar `limitada`: `radar_limite_usd` obrigatório, com a dica "faixas da norma: US$ 50 mil ou US$ 150 mil a cada seis meses" (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 5.2). Radar `expressa` ou `ilimitada`: limite vazio. Não valide o número contra as faixas.
- Habilitação com `valido_ate` dentro do maior valor de `dias_antes` da regra `HABILITACAO_VENCENDO` (`regra_alerta.parametros`; 60 dias na carga E217) fica em âmbar; vencida, em vermelho.
- O contrato de trading só aceita `conta_e_ordem` ou `encomenda`: esconda `direta` no formulário.
- Em `conta_e_ordem` com benefício escolhido, mostre: "Na conta e ordem o ICMS é do estado do adquirente: o incentivo do estado da trading não vale para a empresa."
- Sem `vinculo_portal_unico_em`: aviso "Sem vínculo no Portal Único a declaração não pode ser registrada."
- No G05, `diretor` e `buyer` leem os contratos e não gravam; gravam `coordinator`, `finance` e `admin`.
- Nada é apagado: empresa e contrato saem de uso por `ativo = false`; contrato vencido fica com `vigencia_fim`.

**Pronto quando**
- [ ] A ficha da empresa grava os dados de Radar e mostra as habilitações com a validade.
- [ ] Habilitação perto de vencer aparece em âmbar.
- [ ] O formulário do contrato não oferece a modalidade `direta`.
- [ ] O comparativo mostra dois contratos lado a lado, com os dados do benefício.
- [ ] `coordinator` não abre `/cadastros/empresas`; `diretor` abre `/cadastros/tradings` sem botão de gravação.
- [ ] O teste cobre a ficha, a habilitação vencida, o aviso da conta e ordem e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/EmpresasETradings.test.tsx` verde. Roteiro, como administrador: abrir `/cadastros/empresas`, mudar o Radar da empresa de demonstração para `limitada` com limite de 150.000 e salvar. Conferência: `select radar_modalidade, radar_limite_usd from empresa where cnpj = '<cnpj>';` devolve `limitada | 150000.00`, e `/financeiro/radar` mostra o novo limite.

**Não fazer**
- Não criar empresa do grupo (`tenants`): a empresa nasce no cadastro do ecossistema; aqui só se detalha.
- Não gravar `finance_empresa_id` pela tela.
- Não calcular ganho fiscal no comparativo: isso é do simulador.

### E444 — Criar portos, terminais e rotas
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E045, E047, E048, E136, E185, E210, E244, E301, E303, E304, E305, E306, E315
- **Contrato:** tela `/cadastros/locais` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `local_logistico`, `rota_logistica` e `tarifa_local` (`plano/contrato/dados_02_referencia.md`); tabela `escala_navio` (`plano/contrato/dados_07_logistica.md`); função de borda `fonte-unlocode` (`plano/contrato/integracoes.md`); grupos G01 e G16 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/locais/Locais.tsx`, `src/features/cadastros/components/MapaLocais.tsx`, `src/features/cadastros/components/FichaLocal.tsx`, `src/features/cadastros/components/TabelaRotas.tsx`, `src/features/cadastros/hooks/useLocais.ts`, `src/features/cadastros/hooks/useRotas.ts`, `src/features/cadastros/hooks/useTarifasLocal.ts`, `src/features/cadastros/schemas/local.ts`, `src/features/cadastros/__tests__/Locais.test.tsx`

**O que fazer**
1. Rota aberta a todos os papéis. `local_logistico`, `rota_logistica` e `tarifa_local` são do G01: só `admin` grava. Mostre os botões de edição só para `admin`.
2. `MapaLocais` (`useLocais`): o componente de mapa da E315, com um marcador por `local_logistico` que tem latitude e longitude, ícone por `tipo`, e filtros por país e por tipo na URL. Ao lado, a mesma lista em tabela, com paginação no servidor.
3. `FichaLocal` (gaveta; `?local=<id>`), seção Dados: `tipo`, `unlocode`, `nome`, `nome_alternativos`, `cidade`, `uf_id`, `pais_id`, `pai_id`, `operador`, `codigo_urf`, `codigo_recinto`, `latitude`, `longitude`, `site`, `url_programacao_navios`, `recebe_asia_direto`, `observacao` e `ativo`.
4. Seção Terminais: os locais com `pai_id` igual ao local aberto. Seção Tarifas (`useTarifasLocal`): `servico`, `base`, `valor`, moeda, `periodo_dias`, `ordem_periodo`, `minimo`, tipo de contêiner, vigência, fonte e conferência; nova tarifa pela regra 6 do topo.
5. Seção Rotas: as linhas de `rota_logistica` que saem do local ou chegam a ele. Seção Programação de navios: `escala_navio` do local (navio, viagem, armador, chegada prevista, atracação prevista e real, saída, situação e `coletado_em`), só leitura, com a ligação para `url_programacao_navios`.
6. `TabelaRotas` (`useRotas`, paginação no servidor): origem, destino, modal, trânsito mínimo, típico e máximo, transbordo, armador, serviço, frequência, fonte e conferência. Formulário de nova rota e de edição.
7. Botão "Carregar portos pelo UN/LOCODE", só para `admin`: chama `fonte-unlocode` com `{ paises }` (padrão da função) e mostra `itens_lidos`, `itens_novos` e `itens_atualizados`.
8. Escreva o teste.

**Detalhes que não podem faltar**
- Sem `VITE_MAPA_ESTILO_URL` ou com falha do mapa, a tela mostra só a tabela, com o aviso "mapa indisponível".
- Tarifa, rota e local com `conferido_em` vazio (dado que a carga E210 marcou como a conferir) levam o selo "a conferir" (regra 9 do topo).
- Rota repetida (mesma origem, destino, modal, armador e serviço) é recusada pelo banco: mostre "Já existe rota igual".
- `escala_navio` vem de fonte: a tela não edita.
- `unlocode` com cinco caracteres, único. Local não é apagado: "Desativar" grava `ativo = false`.
- A carga pelo UN/LOCODE não muda nome, tipo, operador nem recinto de local existente (regra da E244): diga isso na confirmação.
- Terminal precisa de `pai_id` apontando para um porto ou aeroporto.

**Pronto quando**
- [ ] O mapa mostra os portos da carga E210 e filtra por país e tipo.
- [ ] A ficha mostra terminais, tarifas, rotas e programação de navios.
- [ ] Nova tarifa fecha a vigência da anterior do mesmo serviço e período.
- [ ] Rota repetida mostra a mensagem de duplicidade.
- [ ] `coordinator` e `buyer` leem e não veem botão de edição.
- [ ] Sem estilo de mapa configurado, a tela funciona só com a tabela.
- [ ] O teste cobre a ficha, a tarifa nova, a rota repetida e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/Locais.test.tsx` verde. Roteiro, como administrador: abrir `/cadastros/locais?tipo=porto`, abrir um porto da carga E210 e incluir uma tarifa de `capatazia`. Conferência: `select servico, base, valor, vigencia_inicio from tarifa_local where local_id = '<id>' order by created_at desc limit 1;` devolve a linha criada. O número de marcadores no mapa é o de `select count(*) from local_logistico where latitude is not null and ativo and tipo = 'porto';`.

**Não fazer**
- Não raspar programação de navio pela tela.
- Não gravar valor de tarifa que não venha de tabela pública ou de cotação: o campo `fonte_url` é obrigatório.
- Não criar o mapa de embarques: é da E343.

### E445 — Criar as tabelas de apoio
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E041, E042, E043, E044, E046, E049, E301, E303, E304, E305
- **Contrato:** tela `/cadastros/tabelas` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `pais`, `uf`, `moeda`, `incoterm`, `unidade_medida`, `tipo_conteiner` e `feriado` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/tabelas/Tabelas.tsx`, `src/features/cadastros/components/SeletorDeTabela.tsx`, `src/features/cadastros/components/EditorTabelaGenerico.tsx`, `src/features/cadastros/config/tabelasDeApoio.ts`, `src/features/cadastros/hooks/useTabelaGenerica.ts`, `src/routes/papeisPorRota.ts`, `src/features/cadastros/__tests__/TabelasDeApoio.test.tsx`

**O que fazer**
1. Papel da rota: só `admin`.
2. `tabelasDeApoio.ts`: uma configuração por tabela, com o nome da tabela, o rótulo, a coluna de ordenação e a lista de colunas na ordem do contrato. Cada coluna tem chave, rótulo, tipo de campo (texto, número, booleano, data, seleção, lista, JSON ou markdown), obrigatório, só leitura e a validação zod.
3. `useTabelaGenerica(config, filtros)`: lê a tabela com paginação no servidor e busca nas colunas de texto, e grava por `insert` e `update`.
4. `EditorTabelaGenerico`: recebe a configuração e desenha a `TabelaDados` e o formulário de linha (diálogo) com os campos da E305. É usado de novo na E446 e na E452.
5. `SeletorDeTabela`: lista as sete tabelas com a contagem de linhas; a escolhida fica na URL (`?tabela=pais`).
6. Configure as sete tabelas com as colunas de `plano/contrato/dados_02_referencia.md`. Casos próprios: `incoterm.responsabilidades` em editor de matriz (trecho e quem paga) e `orientacao_md` em markdown; `feriado` com `pais_id`, `uf_id`, as duas datas, `tipo` e `impacto_md`; `uf` sem botão de nova linha.
7. Remoção: tabela com coluna `ativo` ganha "Desativar"; nas outras, "Cancelar" pede o motivo e grava `cancelado_em`, `cancelado_por` e `motivo_cancelamento`. As listas não mostram linha cancelada.
8. Escreva o teste do editor com duas configurações diferentes.

**Detalhes que não podem faltar**
- Faixa fixa no topo: "Estas tabelas alimentam o cálculo e os documentos. Toda alteração fica na trilha de auditoria."
- Chave única repetida (por exemplo `codigo_iso2` ou `codigo`) mostra o erro no campo, com a mensagem do banco traduzida.
- `feriado.data_fim` não pode ser anterior a `data_inicio`.
- Moeda nova só entra na rotina de câmbio se tiver `codigo_bcb`: mostre a dica no campo.
- Linha de `feriado` com `fonte` preenchida veio da rotina `fonte-feriados`: avise antes de editar, porque a próxima carga pode gravar de novo.
- O editor não aceita nome de tabela fora de `tabelasDeApoio.ts`: `?tabela=` desconhecido mostra "Tabela não encontrada".
- Campo JSON é validado antes de gravar.

**Pronto quando**
- [ ] As sete tabelas abrem pelo seletor e pela URL.
- [ ] Criar e editar linha funciona em `pais` e em `tipo_conteiner`.
- [ ] A matriz de responsabilidades do incoterm é editada sem digitar JSON.
- [ ] Cancelar linha pede motivo e a linha some da lista.
- [ ] `uf` não tem botão de nova linha.
- [ ] Papel diferente de `admin` cai em sem permissão.
- [ ] O teste cobre duas tabelas, a chave repetida e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/TabelasDeApoio.test.tsx` verde. Roteiro, como administrador: em `/cadastros/tabelas?tabela=feriado`, criar uma parada de fábrica de teste. Conferência: `select nome, tipo, data_inicio, data_fim from feriado where nome = '<nome>';` devolve a linha, e ela aparece no planejador de prazos (E431) quando o plano cruza as datas.

**Não fazer**
- Não incluir outras tabelas nesta tela: NCM, parâmetros fiscais, documentos e custos têm tela própria.
- Não chamar `delete`.
- Não escrever um formulário por tabela: o editor é um só.

### E446 — Criar os parâmetros fiscais
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E051, E053, E054, E055, E056, E058, E185, E211, E212, E301, E303, E304, E305, E314, E445
- **Contrato:** tela `/cadastros/fiscal` e suas regras (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `tributo`, `parametro_fiscal`, `regime_tributario`, `icms_uf`, `beneficio_fiscal_uf` e `orgao_anuente` (`plano/contrato/dados_02_referencia.md`); `plano/contrato/motor_de_custo.md`, seções 1, 3.7 e 6; função `registrar_nova_vigencia` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G01 e G02 (`plano/contrato/permissoes.md`); `pesquisa/05_portos_estados_incentivos.md`, seção 4; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/cadastros/fiscal/Fiscal.tsx`, `src/features/cadastros/components/fiscal/LinhaDoTempoRegimes.tsx`, `src/features/cadastros/components/fiscal/TabelaParametros.tsx`, `src/features/cadastros/components/fiscal/TabelaICMSporUF.tsx`, `src/features/cadastros/components/fiscal/TabelaBeneficios.tsx`, `src/features/cadastros/hooks/useParametrosFiscais.ts`, `src/features/cadastros/hooks/useAlterarComVigencia.ts`, `src/features/cadastros/schemas/parametroFiscal.ts`, `src/features/cadastros/config/tabelasFiscais.ts`, `src/routes/papeisPorRota.ts`, `src/features/cadastros/__tests__/ParametrosFiscais.test.tsx`

**O que fazer**
1. Papéis da rota: `admin` e `finance`. Abas na URL (`?aba=regimes|parametros|icms|beneficios|tributos|orgaos`).
2. `LinhaDoTempoRegimes`: uma faixa por linha de `regime_tributario`, em ordem de `vigencia_inicio`, com código, nome, início e fim da vigência, os tributos de `tributos_aplicaveis` (com o nome de `tributo`), `versao_formula`, `base_legal` e `descricao_md`. Um marcador mostra o dia de hoje.
3. `TabelaParametros` (`useParametrosFiscais`): uma linha por `chave`, com o valor vigente (`valor_numero` com a `unidade`, ou `valor_json` em tabela, como as faixas da Taxa Siscomex), a vigência, a base legal, a fonte, `conferido_em` e quem conferiu. A linha abre o histórico de todas as vigências da chave.
4. "Alterar valor" (`useAlterarComVigencia`): diálogo com novo valor, início da vigência, base legal (obrigatória, de 10 caracteres ou mais), endereço da fonte e observação. Chama `supabase.rpc('registrar_nova_vigencia', { tabela: 'parametro_fiscal', linha_atual_id, dados })` (regra 6 do topo), com `conferido_em` de hoje e `conferido_por` em `dados`.
5. "Conferi hoje": grava só `conferido_em` e `conferido_por` na linha vigente, sem tocar no valor.
6. `TabelaICMSporUF`: por estado, alíquota interna, FCP, alíquota interestadual de importado, vigência e base legal, com histórico e "Alterar valor" pela mesma regra.
7. `TabelaBeneficios`: estado, código, nome, tipo, público, carga efetiva interna e interestadual, antecipação, fundo, garantia, vigência, conferência e ativo; a linha abre requisitos, riscos e base legal. Alteração de percentual pela mesma regra de vigência; `ativo` é ligado e desligado direto.
8. Abas Tributos e Órgãos: o `EditorTabelaGenerico` da E445, com as configurações de `tributo` e de `orgao_anuente` em `tabelasFiscais.ts`. Só `admin` grava nessas duas (G01). Escreva o teste.

**Detalhes que não podem faltar**
- Parâmetro, alíquota de ICMS e benefício sem conferência há mais de 90 dias, ou nunca conferidos, aparecem em amarelo (regra da tela). A contagem de linhas em amarelo aparece no título de cada aba.
- Alterar exige base legal e não apaga a linha anterior: depois da alteração, a chave tem duas linhas. A tela nunca faz `update` em `valor_numero`, `valor_json`, alíquota ou carga efetiva de linha existente.
- Início de vigência novo tem de ser posterior ao da linha atual. Se a inserção falhar depois do fechamento, reabra a linha fechada e mostre o erro.
- As datas da linha do tempo vêm de `regime_tributario`. Com a carga da E211: até 28/02/2027 valem PIS, COFINS e IPI; a partir de 01/03/2027, CBS e IBS. Regime sem parâmetro preenchido mostra "parâmetros a preencher quando a regulamentação sair".
- Faixa fixa na aba Parâmetros, com os pontos em aberto da seção 6 de `plano/contrato/motor_de_custo.md`: referendo do adiamento da reforma pelo plenário do STF; lista final de produtos com IPI; CBS e IBS na base do ICMS; crédito de CBS e IBS no Simples Nacional; alíquotas do Imposto Seletivo.
- Faixa fixa na aba Benefícios: os benefícios caem para 90%, 80%, 70% e 60% de 2029 a 2032 e acabam em 2033 (`pesquisa/05_portos_estados_incentivos.md`, seção 4).
- As marcas de tributo recuperável (`recuperavel_lucro_real` e `recuperavel_presumido`) mudam o custo líquido de toda simulação: peça confirmação, com o texto "ajuste feito com o contador".
- `finance` grava nas abas do G02 e só lê Tributos e Órgãos.

**Pronto quando**
- [ ] A linha do tempo mostra os regimes da carga E211, com tributos e vigência.
- [ ] Parâmetro com `conferido_em` de mais de 90 dias aparece em amarelo.
- [ ] Alterar sem base legal é recusado, com a mensagem no campo.
- [ ] Depois de alterar, a chave tem a linha antiga fechada e a nova aberta.
- [ ] "Conferi hoje" tira o amarelo sem criar linha.
- [ ] `finance` altera parâmetro e não edita tributo.
- [ ] O teste cobre a regra dos 90 dias, a alteração com e sem base legal, a recusa `CX096` e o estado de erro.

**Como verificar**
`npm run test -- src/features/cadastros/__tests__/ParametrosFiscais.test.tsx` verde. Roteiro, como administrador: alterar `AFRMM_PCT_LONGO_CURSO` com vigência a partir de amanhã e base legal de teste. Conferência: `select valor_numero, vigencia_inicio, vigencia_fim, base_legal from parametro_fiscal where chave = 'AFRMM_PCT_LONGO_CURSO' order by vigencia_inicio;` devolve duas linhas, a primeira com `vigencia_fim` de hoje. `select (parametro_fiscal_vigente('AFRMM_PCT_LONGO_CURSO', current_date)).valor_numero;` ainda devolve o valor antigo.

**Não fazer**
- Não editar NCM, alíquota por NCM, exigência nem medida de defesa: é da E441.
- Não criar chave de parâmetro pela tela: chave nova entra por carga, junto com o código que a lê.
- Não apagar nem sobrescrever vigência.

### E447 — Criar o catálogo de relatórios e a estrutura de relatório
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E192, E193, E196, E282, E301, E303, E304, E314
- **Contrato:** telas `/relatorios` e `/relatorios/:codigo` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); função `painel_indicadores` e visões `vw_lead_time_etapa`, `vw_fornecedor_placar`, `vw_custo_previsto_realizado` e `vw_economia_importacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função `usuario_pode_exportar` e função de borda `exportar-relatorio` (`plano/contrato/integracoes.md`); `pesquisa/04_plataformas_globais.md`, seção C; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/relatorios/Relatorios.tsx`, `src/pages/relatorios/Relatorio.tsx`, `src/features/inicio/relatorios/components/CatalogoRelatorios.tsx`, `src/features/inicio/relatorios/components/FiltrosRelatorio.tsx`, `src/features/inicio/relatorios/components/GraficoRelatorio.tsx`, `src/features/inicio/relatorios/components/TabelaRelatorio.tsx`, `src/features/inicio/relatorios/components/ExportarRelatorio.tsx`, `src/features/inicio/relatorios/definicoes/tipos.ts`, `src/features/inicio/relatorios/definicoes/index.ts`, `src/features/inicio/relatorios/hooks/useRelatorio.ts`, `src/locales/pt/relatorios.json`, `src/features/inicio/relatorios/__tests__/EstruturaRelatorio.test.tsx`

**O que fazer**
1. `definicoes/tipos.ts`: o tipo `DefinicaoRelatorio`, com `codigo`, `nome`, `grupo` (`prazo`, `fornecedor`, `operacao`, `custo`, `cambio` ou `fontes`), `descricao`, `formula` (texto), `origem` (`{ tipo: 'visao' | 'funcao', nome, chave? }`), `papeis`, `filtros`, `colunas`, `grafico` e `pronto`.
2. `definicoes/index.ts`: registre os 17 relatórios do contrato, com `pronto: false` e os códigos: `tempo-por-etapa`, `pontualidade-fornecedor`, `tempo-confirmacao-pedido`, `reprovacao-inspecao`, `transito-e-desvio-eta`, `permanencia-no-porto`, `tempo-desembaraco`, `free-time`, `custo-sobreestadia`, `custo-por-unidade`, `previsto-realizado`, `cambio-contra-ptax`, `economia-importacao`, `desempenho-parceiros`, `documentacao-em-dia`, `excecoes` e `consumo-fontes`. As etapas E448 e E449 completam cada definição.
3. `CatalogoRelatorios`: cartões agrupados por `grupo`, com nome, descrição e fórmula resumida, e busca por nome. Mostra só os relatórios que o papel do usuário pode abrir.
4. `useRelatorio(definicao, filtros)`: com `origem.tipo = 'visao'`, lê a visão com os filtros e a paginação no servidor; com `origem.tipo = 'funcao'`, chama `painel_indicadores(inicio, fim)` e pega a `chave` do indicador.
5. `FiltrosRelatorio`: período (padrão, os últimos 12 meses) e os filtros que a definição pedir (fornecedor, modal, etapa, parceiro, categoria ou empresa), todos na URL.
6. `Relatorio.tsx`: lê a definição pelo `:codigo` e monta, nesta ordem: título, a caixa "Como é calculado" (fórmula e origem do dado), `FiltrosRelatorio`, `GraficoRelatorio` (com as peças da E314) e `TabelaRelatorio` (sobre a `TabelaDados`).
7. `ExportarRelatorio`: configuração do `BotaoExportar` (E304) para relatório, sem lógica própria de permissão ou de download. Só é desenhado quando `usuario_pode_exportar('<código do relatório>')` devolve verdadeiro e a definição tem `origem.tipo = 'visao'`. Chama `exportar-relatorio` com `{ escopo: '<código>', formato: 'csv' | 'xlsx', filtros, colunas }` e abre o endereço devolvido.
8. Não há agendamento de envio nesta versão: `AgendarEnvio` não é criado. Escreva o teste.

**Detalhes que não podem faltar**
- Exportação desligada por padrão: sem exceção vigente em `excecao_exportacao`, nenhum botão de exportar aparece, para nenhum papel.
- O PDF de relatório não existe nesta versão: `ExportarRelatorio` oferece só `csv` e `xlsx`, os formatos de `exportar-relatorio`.
- Respostas de `exportar-relatorio`: 403 `EXPORTACAO_DESLIGADA` e 422 `LIMITE_DE_LINHAS` viram mensagem na tela ("Reduza o período: o relatório passa do limite de linhas").
- Código inexistente em `:codigo`: "Relatório não encontrado", com ligação para o catálogo. Relatório com `pronto: false`: não aparece no catálogo.
- Papel fora de `papeis` da definição: estado sem permissão, mesmo com o endereço digitado.
- Relatório com menos de cinco registros no período mostra o aviso "Poucos dados no período: <n> registros."
- A tela não calcula indicador: mostra o que a visão ou a função devolve. A fórmula escrita serve para a pessoa entender o número.
- As chaves do JSON de `painel_indicadores` e as colunas das visões são as criadas na E193 e na E196: confira em `types.ts` e no teste pgTAP da E193.

**Pronto quando**
- [ ] As 17 definições estão registradas, com código, nome, grupo e papéis.
- [ ] A página do relatório mostra a fórmula e a origem do dado antes do gráfico.
- [ ] Os filtros ficam na URL e mudam gráfico e tabela.
- [ ] Sem exceção de exportação, `ExportarRelatorio` não é desenhado.
- [ ] Com exceção vigente para o código do relatório, o botão aparece e chama `exportar-relatorio`.
- [ ] Código inexistente e papel sem acesso têm estado próprio.
- [ ] O teste cobre uma definição de visão e uma de função, com dados simulados, e o estado de erro.

**Como verificar**
`npm run test -- src/features/inicio/relatorios/__tests__/EstruturaRelatorio.test.tsx` verde. Roteiro, como administrador: abrir `/relatorios/codigo-que-nao-existe` e ver "Relatório não encontrado". Conferência da exportação: `select usuario_pode_exportar('tempo-por-etapa');` devolve `f` sem exceção; nesse caso a tela não tem botão de exportar.

**Não fazer**
- Não montar arquivo de dados no navegador.
- Não criar `AgendarEnvio`, tabela para agenda de envio nem rotina de envio.
- Não preencher as fórmulas e as colunas de cada relatório: são da E448 e da E449.

### E448 — Criar os relatórios de prazo, fornecedor e operação
- **Fase:** F26 · **Tipo:** front
- **Depende de:** E033, E066, E109, E193, E196, E282, E447
- **Contrato:** relatórios listados na tela `/relatorios` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); visões `vw_lead_time_etapa` e `vw_fornecedor_placar` e função `painel_indicadores` (`plano/contrato/dados_11_visoes_e_funcoes.md`); fórmulas de `pesquisa/04_plataformas_globais.md`, seção C; função de borda `exportar-relatorio` (`plano/contrato/integracoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/inicio/relatorios/definicoes/prazo.ts`, `src/features/inicio/relatorios/definicoes/fornecedor.ts`, `src/features/inicio/relatorios/definicoes/operacao.ts`, `src/features/inicio/relatorios/definicoes/index.ts`, `src/locales/pt/relatorios.json`, `supabase/functions/exportar-relatorio/fontes_exportaveis.ts`, `src/features/inicio/relatorios/__tests__/RelatoriosPrazoFornecedorOperacao.test.tsx`

**O que fazer**
1. Complete as definições abaixo (fórmula, origem, colunas, gráfico e filtros) e marque `pronto: true`. O texto da fórmula vai para `src/locales/pt/relatorios.json`, com o item da seção C entre parênteses. Todos abertos a todos os papéis.
2. `tempo-por-etapa`, de `vw_lead_time_etapa`. Fórmula (item 2): data real do marco seguinte − data real do marco anterior; mostrar média, mediana e pior caso. Gráfico de barras por etapa, com a linha do `sla_dias` de `kanban_etapa`. Filtros: período, modal e fornecedor.
3. `pontualidade-fornecedor`, de `vw_fornecedor_placar`. Fórmulas (itens 3 e 4): pedidos com carga pronta real até a data contratada ÷ pedidos com carga pronta no período × 100; atraso médio = média de (carga pronta real − contratada), em dias, nos pedidos atrasados.
4. `tempo-confirmacao-pedido` e `reprovacao-inspecao`, de `vw_fornecedor_placar`. Fórmulas (itens 5 e 8): data de confirmação − data de emissão do pedido; inspeções reprovadas ÷ inspeções realizadas × 100.
5. `transito-e-desvio-eta`, `permanencia-no-porto` e `tempo-desembaraco`, de `painel_indicadores`. Fórmulas (itens 11, 12, 14 e 15): chegada real − partida real; chegada real − primeira ETA, com a pontualidade = embarques dentro da tolerância ÷ embarques × 100; saída do terminal − descarga; data do desembaraço − data de registro da declaração.
6. `free-time`, `documentacao-em-dia` e `excecoes`, de `painel_indicadores`. Fórmulas (itens 16, 23 e 24): dias usados ÷ dias livres × 100, com o estouro = contêineres além do free time ÷ contêineres × 100; embarques com todos os documentos corretos no prazo ÷ embarques × 100; exceções abertas por tipo e por idade, com o tempo médio de resolução = fechamento − abertura.
7. `desempenho-parceiros`, de `painel_indicadores`: média das quatro notas de `parceiro_avaliacao` (prazo, comunicação, custo e qualidade), por parceiro e por tipo.
8. Em `supabase/functions/exportar-relatorio/fontes_exportaveis.ts`, acrescente uma entrada para cada relatório desta etapa que lê visão (`tempo-por-etapa`, `pontualidade-fornecedor`, `tempo-confirmacao-pedido` e `reprovacao-inspecao`): escopo igual ao código, origem igual à visão e as colunas permitidas iguais às da tabela do relatório. Escreva o teste.

**Detalhes que não podem faltar**
- Relatório que lê `painel_indicadores` não tem entrada de exportação: a função `exportar-relatorio` lê visão ou tabela. Nesses, `ExportarRelatorio` não aparece.
- A tolerância do desvio de ETA é a chave `tolerancia_eta_dias` de `configuracao_sistema`: mostre o valor na caixa "Como é calculado".
- "Desempenho de parceiros" não tem fórmula na seção C da pesquisa: a etapa usa a média simples das notas (ponto aberto no fim do arquivo).
- `tempo-desembaraco` mostra também a quebra por canal (verde, amarelo, vermelho e cinza), se o indicador a trouxer.
- Se `painel_indicadores` não devolver a chave de um indicador desta etapa, deixe o relatório com `pronto: false`, registre em `PROGRESSO.md` e não calcule na tela.
- Vazio: "Ainda não há dados no período para este relatório.", com a sugestão de ampliar o período.
- Cada coluna de percentual mostra numerador e denominador na dica.

**Pronto quando**
- [ ] Os 11 relatórios desta etapa abrem pelo catálogo, cada um com fórmula e origem.
- [ ] `tempo-por-etapa` compara o tempo real com o prazo da etapa.
- [ ] Os três relatórios de fornecedor leem `vw_fornecedor_placar`.
- [ ] Os relatórios de `painel_indicadores` não mostram botão de exportar.
- [ ] `fontes_exportaveis.ts` tem as quatro entradas novas e `deno test supabase/functions/exportar-relatorio` segue verde.
- [ ] O teste percorre as 11 definições e confere fórmula, origem, colunas e renderização com dados simulados e sem dados.

**Como verificar**
`npm run test -- src/features/inicio/relatorios/__tests__/RelatoriosPrazoFornecedorOperacao.test.tsx` e `deno test supabase/functions/exportar-relatorio` verdes. Roteiro, com qualquer papel: abrir `/relatorios/tempo-por-etapa`; os números são os de `select * from vw_lead_time_etapa;` para o mesmo período. Abrir `/relatorios/excecoes`: os totais são os que `select painel_indicadores(current_date - 365, current_date);` devolve na chave do indicador.

**Não fazer**
- Não escrever consulta de agregação na tela: a conta é da visão ou da função.
- Não criar relatório fora da lista do contrato.
- Não ligar exportação por conta própria.

### E449 — Criar os relatórios de custo, câmbio, economia e consumo de fontes
- **Fase:** F26 · **Tipo:** front
- **Depende de:** E091, E094, E130, E148, E193, E195, E196, E282, E447, E448
- **Contrato:** relatórios listados na tela `/relatorios` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); visões `vw_custo_previsto_realizado`, `vw_economia_importacao` e `vw_fonte_saude` e função `painel_indicadores` (`plano/contrato/dados_11_visoes_e_funcoes.md`); fórmulas de `pesquisa/04_plataformas_globais.md`, seção C, e de `plano/contrato/motor_de_custo.md`, seção 3.8; grupos G12 e G19 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/features/inicio/relatorios/definicoes/custo.ts`, `src/features/inicio/relatorios/definicoes/cambio.ts`, `src/features/inicio/relatorios/definicoes/fontes.ts`, `src/features/inicio/relatorios/definicoes/index.ts`, `src/locales/pt/relatorios.json`, `supabase/functions/exportar-relatorio/fontes_exportaveis.ts`, `src/features/inicio/relatorios/__tests__/RelatoriosCustoCambioFontes.test.tsx`

**O que fazer**
1. Complete as seis definições abaixo e marque `pronto: true`. O texto de cada fórmula vai para `src/locales/pt/relatorios.json`.
2. `custo-sobreestadia`, de `painel_indicadores`. Fórmula (seção C, item 17): soma de (dias em cada faixa depois do período livre × diária da faixa), separada pelos tipos do domínio `tipo_cobranca_sobreestadia` (`demurrage`, `detention` e `armazenagem`). Colunas de previsto e de cobrado.
3. `custo-por-unidade`, de `vw_economia_importacao`. Fórmula (item 18): (produto + frete + seguro + impostos e taxas + despesas de destino + inspeção) ÷ unidades recebidas, por produto e por processo fechado.
4. `previsto-realizado`, de `vw_custo_previsto_realizado`. Fórmula (item 19): (custo real − custo previsto) ÷ custo previsto × 100, por processo e por categoria. Gráfico de barras por categoria.
5. `cambio-contra-ptax`, de `painel_indicadores`. Fórmula (`contrato_cambio.spread_pct`, em `plano/contrato/dados_09_financeiro_custos.md`): (taxa contratada − PTAX do dia) ÷ PTAX do dia × 100, por contrato e por instituição, com o custo efetivo ao lado.
6. `economia-importacao`, de `vw_economia_importacao`. Fórmula (`plano/contrato/motor_de_custo.md`, seção 3.8): (preço nacional de referência − custo líquido por unidade) ÷ preço nacional de referência, por produto e por processo fechado, em reais e em percentual.
7. `consumo-fontes`, de `vw_fonte_saude`: gasto do mês ÷ teto mensal da fonte × 100, por fonte paga, com o histórico por mês de `painel_indicadores`, se o indicador existir.
8. Papéis: `custo-sobreestadia`, `custo-por-unidade`, `previsto-realizado` e `economia-importacao` para `buyer`, `coordinator`, `finance`, `diretor` e `admin`; `cambio-contra-ptax` para os mesmos cinco papéis, que são os que leem câmbio (G19); `consumo-fontes` para `coordinator` e `admin` (G12). Acrescente em `fontes_exportaveis.ts` as entradas dos relatórios que leem visão (`custo-por-unidade`, `previsto-realizado`, `economia-importacao` e `consumo-fontes`). Escreva o teste.

**Detalhes que não podem faltar**
- Nenhum destes relatórios aparece no catálogo de `assistente` e de `viewer`: eles não leem valores (G19).
- Exportação desligada por padrão: o teste confere que, sem exceção vigente, nenhum dos seis mostra botão de exportar, nem para `admin`.
- `previsto-realizado` destaca a variação acima do limite da regra `CUSTO_ACIMA_DO_PREVISTO`; `consumo-fontes`, o uso acima do limite da regra `FONTE_PERTO_DO_TETO` (os dois na chave `limite_pct` de `regra_alerta.parametros`).
- `economia-importacao` com economia negativa mostra a linha em vermelho, com o texto "importar saiu mais caro".
- Fonte sem teto (`orcamento_mensal_usd` nulo) mostra "sem teto definido", não percentual.
- Valores sempre com a moeda escrita; nenhum total mistura real e dólar.
- Se `painel_indicadores` não devolver a chave de `custo-sobreestadia` ou de `cambio-contra-ptax`, deixe o relatório com `pronto: false`, registre em `PROGRESSO.md` e não calcule na tela.

**Pronto quando**
- [ ] Os seis relatórios abrem pelo catálogo, com fórmula e origem.
- [ ] `previsto-realizado` mostra a variação por categoria com o destaque da regra.
- [ ] `economia-importacao` mostra reais e percentual por produto.
- [ ] `consumo-fontes` só abre para `coordinator` e `admin`.
- [ ] `viewer` não vê nenhum dos seis no catálogo nem pelo endereço.
- [ ] Sem exceção de exportação, nenhum dos seis tem botão de exportar.
- [ ] O teste percorre as seis definições e os papéis de cada uma.

**Como verificar**
`npm run test -- src/features/inicio/relatorios/__tests__/RelatoriosCustoCambioFontes.test.tsx` e `deno test supabase/functions/exportar-relatorio` verdes. Roteiro, como financeiro: abrir `/relatorios/previsto-realizado`; os números batem com `select * from vw_custo_previsto_realizado;`. Como leitor: abrir `/relatorios/economia-importacao` pelo endereço e ver o estado sem permissão. Conferência do catálogo completo: os 17 códigos de `definicoes/index.ts` estão com `pronto: true`.

**Não fazer**
- Não mostrar custo, margem ou câmbio a papel fora do G19.
- Não ler `fonte_consumo` linha a linha para somar na tela.
- Não criar exceção de exportação em semente ou em teste que rode em produção.

### E450 — Criar a configuração do Kanban
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E109, E110, E111, E112, E160, E172, E216, E301, E303, E305
- **Contrato:** tela `/config/kanban` e suas regras (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `kanban_etapa`, `kanban_etapa_item_modelo` e `marco_tipo` e domínios `macrofase`, `tipo_item_checklist`, `condicao_item_checklist` e `papel_no_processo` (`plano/contrato/dados_06_processo.md`); função `mover_processo_etapa` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G01 e G10 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/config/kanban/ConfigKanban.tsx`, `src/features/config/components/OrdenadorDeEtapas.tsx`, `src/features/config/components/EditorEtapa.tsx`, `src/features/config/components/EditorChecklistModelo.tsx`, `src/features/config/hooks/useEtapasConfig.ts`, `src/features/config/hooks/useReordenarEtapas.ts`, `src/features/config/hooks/useDesativarEtapa.ts`, `src/features/config/schemas/etapa.ts`, `src/locales/pt/config.json`, `src/routes/papeisPorRota.ts`, `src/features/config/__tests__/ConfigKanban.test.tsx`

**O que fazer**
1. Papéis da rota: `admin` e `coordinator`.
2. `OrdenadorDeEtapas` (`useEtapasConfig`): as etapas por `ordem`, agrupadas por `macrofase`, cada uma com a cor, o nome, o prazo e a quantidade de processos dentro (contagem em `processo_importacao` por `etapa_id`, com status diferente de `concluido` e de `cancelado`). As 14 etapas do manual (`sistema = true`) mostram um cadeado e não se movem. Etapa criada pela empresa se move por arrastar (`@dnd-kit`) e pelos botões "subir" e "descer", e fica sempre entre duas etapas do manual.
3. `useReordenarEtapas`: `ordem` é número inteiro e as etapas do manual não mudam de `ordem` (`CX134`). A carga da E216 põe as do manual de 10 em 10 (10 a 140): a etapa da empresa usa um número livre do intervalo. Ao trocar duas etapas da empresa de lugar, grave antes uma ordem provisória acima de 1.000, para não bater no índice único. Com os nove números do intervalo ocupados, a tela avisa que não cabe outra etapa ali.
4. `EditorEtapa`: `nome`, `nome_curto`, `cor`, `macrofase`, `sla_dias` (prazo), `sla_critico_dias`, `limite_wip` (limite), `orientacao_md` (campo markdown), `artigo_id`, `aplica_modais`, `aplica_modalidades`, `marco_entrada_codigo` e `marco_saida_codigo` (lista de `marco_tipo`), `terminal` e `ativo`. Em etapa do manual, só `nome`, `nome_curto`, `cor`, `sla_dias`, `sla_critico_dias`, `limite_wip`, `orientacao_md` e `artigo_id` são editáveis; o resto aparece só leitura. Em etapa nova, também `codigo`.
5. `EditorChecklistModelo`: os itens de `kanban_etapa_item_modelo` da etapa, com reordenação e formulário: `codigo` (obrigatório, único na etapa, fixo depois de criado), `titulo`, `ajuda_md`, `tipo`, `obrigatorio`, `documento_tipo_id` (quando o tipo é `documento`), `campo_referencia` (quando é `campo_preenchido`, no formato `tabela.coluna`), `verificacao_modelo_id` (quando é `verificacao`), `papel_responsavel`, `prazo_dias_na_etapa`, `aplica_modais`, `aplica_modalidades` (vazios valem para todos), `condicao` (lista do domínio `condicao_item_checklist`; vazia vale sempre), `risco_catalogo_id` e `ativo`. O item entra na lista do processo só quando modal, modalidade e condição valem juntos: escreva isso no formulário.
6. Desativar etapa (`useDesativarEtapa`), só em etapa criada pela empresa: com processos dentro, o diálogo pergunta "Para qual etapa mover os N processos?" e lista as etapas ativas. Chama `mover_processo_etapa(processo_id, de_etapa_id, para_etapa_id, true, 'Etapa <nome> desativada')` para cada processo, com o andamento na tela, e só então grava `ativo = false`.
7. Seção de marcos: tabela de `marco_tipo` por etapa (código, nome, nome em inglês, ordem, obrigatório, se vem do rastreio), só leitura.
8. Escreva o teste.

**Detalhes que não podem faltar**
- Não existe botão de apagar etapa. Etapa com processo dentro só sai de uso pelo fluxo do passo 6; se algum movimento falhar, pare, mostre quais processos ficaram e não desative.
- `codigo` não muda depois de criado: regras de alerta, tipos de documento, riscos e marcos apontam para ele. Formato: minúsculas, números e sublinhado, começando por letra.
- `sla_critico_dias` maior ou igual a `sla_dias`; os dois e `limite_wip` maiores que zero.
- Etapa do manual não tem botão de desativar nem alça de arrastar: "Esta etapa é do manual: marcos, alertas e funções dependem dela." O banco recusa com `CX134`; mostre a mensagem dele se vier.
- `mover_processo_etapa` devolve conflito quando outra pessoa moveu o processo antes (`de_etapa_id` diferente da atual): recarregue e mostre quais ficaram.
- Mudança no modelo de lista de verificação vale para os processos que entrarem na etapa dali em diante: diga isso no editor.
- Desativar é ato de `coordinator` e `admin`; forçar etapa exige `comex_pode_forcar_etapa()`, que os dois têm.
- Depois de gravar, invalide a consulta de etapas usada pelo Kanban (E329), para o quadro mostrar a mudança.
- A reordenação não é atômica: se a segunda passagem falhar, recarregue a lista e mostre o erro, com o botão "Tentar de novo".

**Pronto quando**
- [ ] As 14 etapas da carga E216 aparecem na ordem, com a contagem de processos.
- [ ] Etapa do manual não se move nem se desativa pela tela; a tentativa direta no banco devolve `CX134`.
- [ ] Com número livre entre duas etapas do manual, a etapa da empresa entra ali e o Kanban a mostra; sem número livre, a ação fica desabilitada com o motivo.
- [ ] Editar prazo, cor e orientação grava e aparece no Kanban.
- [ ] Desativar etapa da empresa com processos pede a etapa de destino e move todos antes de desativar.
- [ ] Não há botão de apagar etapa.
- [ ] Item de lista de verificação exige código, e o do tipo `documento` exige o tipo de documento.
- [ ] O teste cobre a etapa do manual travada, a reordenação com e sem número livre, a desativação com processos, a falha em um movimento e o estado de erro.

**Como verificar**
`npm run test -- src/features/config/__tests__/ConfigKanban.test.tsx` verde. Roteiro, como coordenador: mudar a cor e o prazo de uma etapa do manual e ver que ela não tem botão de desativar. No banco local, inserir por SQL uma etapa da empresa com `ordem` 15, entre a primeira e a segunda do manual, e `sistema = false`, mover para ela um processo de demonstração e desativá-la pela tela, escolhendo a etapa de origem como destino. Conferência: `select count(*) from processo_importacao where etapa_id = '<etapa desativada>' and status not in ('concluido','cancelado');` devolve `0`, e `select forcado, justificativa from processo_etapa_historico order by movido_em desc limit 1;` devolve `t` e o texto da desativação.

**Não fazer**
- Não mover processo por `update` em `processo_importacao`: só pela função.
- Não editar `marco_tipo` aqui: é referência (G01) e muda por carga.
- Não mexer no quadro de tarefas do kit: é outro quadro (`/tarefas`).

### E451 — Criar a configuração de alertas
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E163, E164, E191, E217, E267, E301, E303, E304, E305
- **Contrato:** tela `/config/alertas` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `regra_alerta` e `alerta` e domínio `tipo_regra_alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`); domínio `severidade` (`plano/contrato/dados_06_processo.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5; função `testar_regra_alerta` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G10 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/config/alertas/ConfigAlertas.tsx`, `src/features/config/components/TabelaRegras.tsx`, `src/features/config/components/EditorRegra.tsx`, `src/features/config/components/TestarRegra.tsx`, `src/features/config/hooks/useRegrasAlerta.ts`, `src/features/config/schemas/regraAlerta.ts`, `src/routes/papeisPorRota.ts`, `src/features/config/__tests__/ConfigAlertas.test.tsx`

**O que fazer**
1. Papéis da rota: `admin` e `coordinator`.
2. `TabelaRegras` (`useRegrasAlerta`, paginação no servidor): código, nome, tipo, gatilho (agendado ou evento), severidade, canais, ativo (chave de ligar e desligar na linha) e quantos alertas da regra estão abertos (contagem em `alerta` por `regra_id` com `status` em `aberto`, `reconhecido` ou `em_tratamento`). Filtros na URL: `tipo`, `severidade`, `ativo` e `q`.
3. `EditorRegra` (gaveta): `nome`, `descricao_md`, `severidade`, `parametros`, `canais` (sistema, e-mail, WhatsApp e tarefa), `papeis_destino`, `avisa_externos`, `cria_ocorrencia`, `cria_tarefa`, `orientacao_md` e `ativo`.
4. `parametros` é JSON: desenhe um campo por chave que a regra já tem, conforme o tipo do valor (número, lista de números, texto ou booleano). Por exemplo, `dias_antes` vira lista de números.
5. `codigo`, `tipo`, `gatilho` e `evento_origem` ficam só leitura: a lógica de cada regra está presa ao código, na rotina do banco.
6. `TestarRegra`: chama `supabase.rpc('testar_regra_alerta', { regra_id })`, que avalia a regra e devolve o que dispararia hoje, sem gravar. Mostre a lista devolvida e, ao lado, os alertas da regra que já estão em aberto. O teste usa os parâmetros gravados: com alteração não salva, peça para salvar antes.
7. Desligar regra de severidade `critica` pede confirmação com o nome da regra digitado.
8. Escreva o teste.

**Detalhes que não podem faltar**
- São 49 regras (manual, seção 5). `codigo` é único por empresa.
- Não há botão de nova regra: código sem lógica na rotina não dispara nada. Regra nova entra por carga, junto com a mudança na função.
- Não há botão de apagar: regra sai de uso por `ativo = false`.
- Não acrescente nem remova chave de `parametros` pela tela; só o valor muda.
- Canal WhatsApp depende do Zapp configurado; canal tarefa depende do kit: mostre a dica ao lado de cada um.
- `orientacao_md` é o texto que aparece em `/excecoes` para quem recebe o alerta: mostre a prévia.
- Lista de dias vazia ou percentual negativo é recusado no campo.
- Depois de gravar, mostre "A mudança vale a partir da próxima rodada (a cada 30 minutos)."

**Pronto quando**
- [ ] As 49 regras da carga E217 aparecem com tipo, severidade e contagem de alertas abertos.
- [ ] Mudar `dias_antes` de uma regra grava a nova lista em `parametros`.
- [ ] Ligar e desligar regra pela linha grava `ativo`.
- [ ] Desligar regra crítica exige a confirmação digitada.
- [ ] `TestarRegra` mostra o que dispararia hoje, e `select count(*) from alerta;` não muda depois do teste.
- [ ] `buyer` e `finance` caem em sem permissão.
- [ ] O teste cobre a tabela, a edição de parâmetro, a regra crítica e o estado de erro.

**Como verificar**
`npm run test -- src/features/config/__tests__/ConfigAlertas.test.tsx` verde. Roteiro, como coordenador: abrir a regra `FREE_TIME_VENCENDO` e mudar os dias para 10, 5 e 2. Conferência: `select parametros from regra_alerta where codigo = 'FREE_TIME_VENCENDO';` devolve a lista nova, com as mesmas chaves de antes.

**Não fazer**
- Não chamar `rotina_avaliar_alertas` pela tela.
- Não avaliar regra no navegador.
- Não reconhecer nem resolver alerta aqui: é de `/excecoes` (E324).

### E452 — Criar as configurações de documentos, custos e listas de verificação
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E059, E060, E076, E109, E159, E301, E303, E305, E445
- **Contrato:** telas `/config/documentos`, `/config/custos` e `/config/verificacoes` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `documento_tipo` e `custo_categoria` (`plano/contrato/dados_02_referencia.md`); tabelas `verificacao_modelo` e `verificacao_modelo_item` (`plano/contrato/dados_05_sourcing.md`); grupos G02 (`custo_categoria`) e G10 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/config/documentos/ConfigDocumentos.tsx`, `src/pages/config/custos/ConfigCustos.tsx`, `src/pages/config/verificacoes/ConfigVerificacoes.tsx`, `src/features/config/config/tabelasDeConfiguracao.ts`, `src/features/config/hooks/useModelosVerificacao.ts`, `src/features/config/schemas/modeloVerificacao.ts`, `src/routes/papeisPorRota.ts`, `src/features/config/__tests__/ConfigDocumentosCustosVerificacoes.test.tsx`

**O que fazer**
1. O contrato não nomeia componentes para estas três telas. As duas primeiras usam o `EditorTabelaGenerico` da E445; a terceira é montada no arquivo da página.
2. Papéis das rotas: `/config/documentos` e `/config/verificacoes`, `admin` e `coordinator`; `/config/custos`, `admin` e `finance`, os dois com gravação.
3. `tabelasDeConfiguracao.ts`, configuração de `documento_tipo`: `codigo` (só leitura depois de criado), `nome`, `nome_en`, `descricao_md`, `emissor`, `etapa_exigida_codigo` (lista de `kanban_etapa`), `aplica_modais`, `aplica_modalidades`, `campos_conferencia` (lista de itens, cada um com o texto e a dica), `original_fisico`, `ordem` e `ativo`.
4. Configuração de `custo_categoria`: `codigo` (só leitura depois de criado), `nome`, `grupo`, `compoe_valor_aduaneiro`, `tributo_id`, `base_rateio_padrao`, `entra_na_base_icms`, `recuperavel`, `ordem`, `ajuda_md` e `ativo`.
5. `/config/verificacoes` (`useModelosVerificacao`): lista de `verificacao_modelo` (código, nome, finalidade, pontuação mínima, versão e ativo) e formulário de novo modelo e de edição.
6. Ao abrir um modelo, a lista de `verificacao_modelo_item`, com reordenação e formulário: `grupo`, `pergunta`, `ajuda_md`, `peso`, `critico`, `exige_evidencia` e `risco_catalogo_id`.
7. Toda gravação em item de modelo soma 1 em `verificacao_modelo.versao`.
8. Escreva o teste das três telas.

**Detalhes que não podem faltar**
- `custo_categoria` é do G02: gravam `admin` e `finance`; só `admin` cancela. `coordinator` não abre `/config/custos`.
- Mudar `compoe_valor_aduaneiro`, `entra_na_base_icms` ou `recuperavel` muda o cálculo de custo: peça confirmação, com o texto "Esta marca muda o custo de todos os processos e simulações novos."
- `codigo` de documento e de categoria não muda depois de criado: cargas, o motor de custo e a leitura de documentos apontam para ele.
- Retirar item de modelo é cancelar com motivo (`cancelado_em`, `cancelado_por` e `motivo_cancelamento`, criadas na E076), só para `admin`. O item cancelado some da lista; as execuções antigas continuam apontando para ele.
- Item com `critico = true` reprova o conjunto quando reprovado: mostre a dica no campo.
- Modelo e tipo de documento saem de uso por `ativo = false`; nada é apagado.
- `finalidade` do modelo vem da lista da tabela; `pontuacao_minima` entre zero e a soma dos pesos.

**Pronto quando**
- [ ] Os tipos de documento da carga E214 abrem no editor, com os campos de conferência em lista.
- [ ] As categorias de custo da carga E215 abrem no editor; `finance` edita e não cancela.
- [ ] Mudar a marca de recuperável pede confirmação.
- [ ] Os modelos da carga E219 abrem com os itens na ordem.
- [ ] Incluir item em um modelo aumenta a versão do modelo.
- [ ] `admin` retira item com motivo; `coordinator` não vê o botão; nenhuma linha é apagada.
- [ ] O teste cobre as três telas, a confirmação da marca e o estado de erro.

**Como verificar**
`npm run test -- src/features/config/__tests__/ConfigDocumentosCustosVerificacoes.test.tsx` verde. Roteiro, como coordenador: em `/config/verificacoes`, abrir o modelo de conferência de proforma e incluir um item. Conferência: `select m.versao, count(i.*) from verificacao_modelo m join verificacao_modelo_item i on i.modelo_id = m.id where m.finalidade = 'conferencia_proforma' group by m.versao;` devolve a versão somada de 1 e um item a mais.

**Não fazer**
- Não escrever formulário próprio para `documento_tipo` e `custo_categoria`: use o editor da E445.
- Não mudar código de documento, de categoria ou de modelo.
- Não executar lista de verificação aqui: a execução é da E395.

### E453 — Criar usuários e parâmetros do sistema
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E019, E033, E035, E041, E042, E169, E192, E281, E284, E301, E303, E304, E305, E307
- **Contrato:** telas `/config/usuarios` e `/config/sistema` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); função de borda `admin-usuarios` (`plano/contrato/integracoes.md`); tabelas `configuracao_sistema` e `excecao_exportacao` (`plano/contrato/dados_01_base_e_transversais.md`); parâmetros (`plano/contrato/regras_complementares.md`); enum `app_role` (`plano/contrato/dados_00_convencoes.md`, seção 5); grupos G10 e G26 (`plano/contrato/permissoes.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/config/usuarios/ConfigUsuarios.tsx`, `src/pages/config/sistema/ConfigSistema.tsx`, `src/features/config/components/FormularioParametros.tsx`, `src/features/config/hooks/useAdminUsuarios.ts`, `src/features/config/hooks/useConfiguracaoSistema.ts`, `src/features/config/hooks/useExcecoesExportacao.ts`, `src/features/config/schemas/usuario.ts`, `src/routes/papeisPorRota.ts`, `src/features/config/__tests__/UsuariosESistema.test.tsx`

**O que fazer**
1. Papel das duas rotas: só `admin`.
2. `useAdminUsuarios`: chama `admin-usuarios` com o campo `acao` (formato da E284): `listar`, `convidar` (`{ email, nome, papeis, tenant_id }`), `alterar_papeis` (`{ user_id, papeis }`), `desativar` (`{ user_id, motivo }`) e `reativar`.
3. `/config/usuarios`, montada no arquivo da página com a `TabelaDados`: nome, e-mail, papéis, empresa padrão, situação e último acesso, vindos de `listar`.
4. "Convidar": diálogo com e-mail, nome, empresa e os papéis. Cada papel aparece com o nome do plano e a frase do que pode, da tabela da seção 5 de `plano/contrato/dados_00_convencoes.md`.
5. "Definir papel": diálogo com os sete papéis marcáveis. "Desativar": pede o motivo. "Reativar": confirmação simples. Na mesma página, a seção "Exceções de exportação" (`useExcecoesExportacao`) lista `excecao_exportacao` (usuário, escopo, motivo, quem autorizou, prazo e situação) e tem duas ações: "Conceder", com usuário, escopo (rota da tela, código do relatório ou `*`), motivo, `autorizada_por` (o nome do dono que autorizou), a autorização escrita anexada (`evidencia_anexo_id`) e `valida_ate`; e "Revogar", com confirmação, que grava `revogada_em` (o banco preenche `revogada_por`).
6. `FormularioParametros` (`useConfiguracaoSistema`): lê todas as linhas de `configuracao_sistema` da empresa e desenha um campo por chave, conforme `tipo_valor` (texto, número, booleano, lista ou objeto), com a `descricao` como ajuda.
7. As 14 chaves da carga E033 aparecem todas. Têm campo próprio: `estado_sede` (lista de `uf`), `moeda_padrao` (lista de `moeda`), `empresa_padrao_rotinas` (lista de empresas do grupo), `recebimento_modo` (`comex` ou `estoki`) e `alcada_pagamento_usd` (ver detalhes). As demais usam o campo do `tipo_valor`, entre elas `tolerancia_conferencia_peso_pct`, `tolerancia_conferencia_valor_pct`, `tolerancia_eta_dias`, `radar_margem_seguranca_pct`, `margem_erro_cenarios_pct`, `teto_ia_usd_mes` e `remetente_email`.
8. Cada chave é gravada sozinha, por `update` em `valor`. Escreva o teste das duas telas.

**Detalhes que não podem faltar**
- Respostas de `admin-usuarios`: 409 `USUARIO_JA_EXISTE` oferece "Definir papel" para aquele usuário; 409 `ULTIMO_ADMINISTRADOR` mostra "Este é o último administrador ativo: não pode ser desativado nem rebaixado"; 403 leva ao estado sem permissão.
- A tela não deixa o administrador desativar a si mesmo nem tirar o próprio papel `admin`: os dois botões ficam travados, com o motivo.
- Usuário não é apagado. Nenhum link de convite, token ou senha aparece na tela.
- Chave com `editavel_por` acima do papel do usuário fica só leitura.
- As chaves que ligam os links públicos de parceiro (`link_publico_processo_ativo` e `link_publico_despesa_ativo`) nascem desligadas e pedem confirmação com o texto: "Ligar este link é decisão do dono (D-08). Confirma?".
- `alcada_pagamento_usd` nasce 0 (decisão D-14): todo pagamento ao exterior pede a segunda aprovação, de um diretor. Valor positivo pede só acima dele; vazio desliga a segunda aprovação. Escreva os três casos ao lado do campo. Mudar pede motivo (10 caracteres ou mais) e mostra na confirmação o que passa a valer; ao gravar, chame também `registrar_atividade('configuracao_sistema', <id da linha>, 'alterado', 'Alçada de pagamento alterada', { de, para, motivo })`, além da auditoria automática.
- Ao lado da alçada, liste quem está habilitado a aprovar, por `listar` da `admin-usuarios`: primeira aprovação, `finance`, `diretor` ou `admin` ativos; segunda, `diretor` ativo. Sem duas pessoas diferentes, uma delas diretor, mostre em destaque: "Nenhum pagamento ao exterior pode sair: faltam duas pessoas habilitadas, uma delas com papel de diretor.", com ligação para `/config/usuarios`.
- Exceção de exportação é decisão do dono (nenhuma existe hoje, D-09): a tela mostra "Só com autorização escrita do dono", exige a autorização anexada e prazo futuro, e nunca sugere `*`. Conceder grava em `excecao_exportacao`; para anexar, gere antes o `id` da linha e use-o como `entidade_id` do anexo.
- `teto_ia_usd_mes` igual a zero desliga as funções de IA: mostre a dica no campo. Não confunda com a alçada, em que zero é o mais rígido.
- A tela não cria nem remove chave. Campo de lista e de objeto é validado como JSON antes de gravar.
- Toda mudança fica na trilha de auditoria: mostre, em cada chave, quem alterou por último e quando (`updated_by` e `updated_at`).

**Pronto quando**
- [ ] A lista de usuários mostra papéis e situação.
- [ ] Convidar chama `admin-usuarios` com `acao: 'convidar'` e o usuário novo aparece na lista.
- [ ] Desativar sem motivo é recusado no campo.
- [ ] O administrador não consegue desativar a si mesmo pela tela.
- [ ] Cada chave de `configuracao_sistema` aparece com o campo do seu tipo e grava sozinha.
- [ ] Mudar a alçada sem motivo é recusado no campo, e a tela mostra quem aprova em cada passo.
- [ ] Com um só usuário habilitado, ou sem diretor, o aviso de pagamento travado aparece (teste).
- [ ] Conceder exceção exige motivo, quem autorizou, anexo e prazo; `usuario_pode_exportar` passa a verdadeiro para aquele usuário e escopo, e volta a falso depois de revogar.
- [ ] Ligar um link público de parceiro pede a confirmação da decisão do dono.
- [ ] O teste cobre o convite, o último administrador, a chave só leitura e o estado de erro.

**Como verificar**
`npm run test -- src/features/config/__tests__/UsuariosESistema.test.tsx` verde. Roteiro, como administrador: convidar `teste@exemplo.com` como comprador; mudar `tolerancia_eta_dias` para 3. Conferência: `select r.role from user_roles r join profiles p on p.user_id = r.user_id where p.email = 'teste@exemplo.com';` devolve `buyer`, e `select valor from configuracao_sistema where chave = 'tolerancia_eta_dias';` devolve `3`.

**Não fazer**
- Não gravar em `user_roles`, `profiles` ou `user_tenants` pela tela: só pela função.
- Não conceder exceção de exportação em semente nem em carga.
- Não mostrar nem pedir variável de ambiente aqui: isso é da E454.

### E454 — Criar integrações e auditoria
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E022, E026, E028, E039, E192, E205, E227, E294, E301, E303, E304, E393
- **Contrato:** telas `/config/integracoes` e `/config/auditoria` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); função de borda `saude` e seções 5.1 e 6 de `plano/contrato/integracoes.md`; função `reenviar_evento` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `audit_logs`, `vinculo_externo`, `webhook_events` e `integracao_chamada_log` (`plano/contrato/dados_01_base_e_transversais.md`); grupos G13 e G26 (`plano/contrato/permissoes.md`); `pesquisa/08_padroes_do_ecossistema.md`, seção 3.2; regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/config/integracoes/ConfigIntegracoes.tsx`, `src/pages/config/auditoria/ConfigAuditoria.tsx`, `src/features/config/components/PainelSaudeIntegracoes.tsx`, `src/features/config/components/FilaDeEventos.tsx`, `src/features/config/components/TabelaWebhooksRecebidos.tsx`, `src/features/config/components/ListaVariaveisDeAmbiente.tsx`, `src/features/config/components/TabelaAuditoria.tsx`, `src/features/config/components/FiltrosAuditoria.tsx`, `src/features/config/hooks/useSaudeIntegracoes.ts`, `src/features/config/hooks/useAuditoria.ts`, `src/features/config/lib/mascararAuditoria.ts`, `src/routes/papeisPorRota.ts`, `src/features/config/__tests__/IntegracoesEAuditoria.test.tsx`

**O que fazer**
1. Papéis das rotas: `/config/integracoes`, só `admin`; `/config/auditoria`, `admin` e `diretor`.
2. `useSaudeIntegracoes`: chama a função `saude` por `POST` e lê o bloco `integracoes` que a E294 acrescentou. As tabelas do barramento, `webhook_events` e `integracao_chamada_log` são de infraestrutura (G13): a tela não as consulta direto.
3. `PainelSaudeIntegracoes`: um cartão por sistema e por serviço externo, com a situação da rota de saída e de entrada (visões do kit `evento_rota_saude` e `evento_rota_entrada`), os vínculos de `vinculo_externo` por situação, os erros de chamada das últimas 24 horas e, no topo, o nível de integração em uso (0, 1 ou 2, seção 5.1 de `plano/contrato/integracoes.md`).
4. `FilaDeEventos`: eventos pendentes e com erro por destino e por motivo (visões do kit `evento_fila_saude` e `evento_fila_motivos`), eventos recebidos sem tratador (`evento_inbox_sem_tratador`), falhas de publicação e tipos sem destino ativo.
5. `TabelaWebhooksRecebidos`: os avisos recebidos nas últimas 24 horas, por origem e por status, como o bloco devolve.
6. `ListaVariaveisDeAmbiente`: para cada variável, o nome, para que serve, se é obrigatória (tabela da seção 6 de `plano/contrato/integracoes.md`) e "configurada" ou "não configurada". Use o hook `useVariaveisConfiguradas` criado na E393.
7. `/config/auditoria` (`useAuditoria`, paginação no servidor): `FiltrosAuditoria` com período (obrigatório, de até 31 dias), usuário, tabela, ação e identificador do registro, todos na URL. `TabelaAuditoria`: quem, quando, o quê (tabela, ação e registro) e, ao abrir a linha, antes e depois, campo a campo, só com os campos que mudaram.
8. `mascararAuditoria.ts`: função pura que troca por "•••" o valor de toda chave cujo nome contenha `conta`, `swift`, `iban`, `token`, `senha`, `secret` ou `chave`, no antes e no depois. Escreva os testes.

**Detalhes que não podem faltar**
- `ListaVariaveisDeAmbiente` nunca mostra valor. O componente só aceita `{ nome, configurada }`: mesmo que a resposta traga outro campo, ele não é desenhado. O teste passa uma resposta com um campo `valor` e confere que o texto não aparece na tela.
- Variável obrigatória não configurada fica em vermelho; opcional não configurada, em cinza, com "o sistema funciona sem ela".
- "Reenviar" da `FilaDeEventos`, em evento que esgotou as tentativas: confirmação e `supabase.rpc('reenviar_evento', { outbox_id })`, que recoloca o evento na fila; depois, nova leitura do painel. `CX121` mostra "Só o administrador reenvia eventos." O botão precisa do `outbox_id` de cada evento morto: se o bloco `integracoes` só trouxer contagem, deixe o botão desabilitado com "Identificador do evento não disponível" e registre em `PROGRESSO.md`.
- A resposta de `saude` não traz corpo de evento, cabeçalho nem endereço com credencial; a tela também não mostra nada disso.
- Auditoria é só leitura e não tem exportação. As colunas de `audit_logs` são as do molde (E026): use os nomes de `types.ts`.
- Se a política herdada de `audit_logs` não der leitura ao `diretor`, não altere a política: mostre o estado sem permissão e relate na PR.
- Atualização do painel: botão "Atualizar" e nova leitura a cada 60 segundos, com a hora da última leitura na tela.
- Resposta 403 de `saude`: estado sem permissão.

**Pronto quando**
- [ ] O painel mostra a situação de cada rota e o nível de integração.
- [ ] A fila mostra pendentes e com erro por destino, e "Reenviar" chama `reenviar_evento` com o `outbox_id` do evento (teste com o bloco simulado).
- [ ] A lista de variáveis mostra nome e situação, e nenhum valor.
- [ ] A auditoria exige período e pagina no servidor.
- [ ] Linha de auditoria com chave `conta` mostra "•••" no antes e no depois.
- [ ] `coordinator` não abre nenhuma das duas telas.
- [ ] O teste cobre o painel, a lista de variáveis com `valor` na resposta, a máscara e o estado de erro.

**Como verificar**
`npm run test -- src/features/config/__tests__/IntegracoesEAuditoria.test.tsx` verde. Roteiro, como administrador: abrir `/config/integracoes`; `CRON_SECRET` aparece como "configurada" e `TRADEMO_API_KEY` como "não configurada", sem valor em nenhuma linha; procurar na página o valor de `CRON_SECRET` do `.env` local não acha nada. Em `/config/auditoria`, filtrar pela tabela `parametro_fiscal` no dia de hoje: aparece a alteração feita na E446, com antes e depois.

**Não fazer**
- Não criar política em tabela de infraestrutura nem visão nova para ler o barramento.
- Não mostrar, registrar em log nem copiar valor de variável de ambiente.
- Não exportar a trilha de auditoria.
- Não chamar `eventos_reenfileirar` nem outra função do kit pela tela: o reenvio é só por `reenviar_evento`.

### E455 — Criar a tela pública de resposta de cotação
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E279, E301, E303, E305, E313, E316
- **Contrato:** tela `/publico/cotacao/:token` e regras gerais de tela (`plano/contrato/telas_1_acesso_inicio_processos.md`); função de borda `cotacao-publica` (`plano/contrato/integracoes.md`); tabelas `rfq`, `rfq_item`, `cotacao_fornecedor` e `cotacao_fornecedor_item` (`plano/contrato/dados_05_sourcing.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/publico/cotacao/CotacaoPublica.tsx`, `src/features/publico/components/CabecalhoPublico.tsx`, `src/features/publico/components/TabelaItensCotacao.tsx`, `src/features/publico/components/FormularioRespostaCotacao.tsx`, `src/features/publico/components/EnvioAnexo.tsx`, `src/features/publico/lib/apiPublica.ts`, `src/features/publico/hooks/useCotacaoPublica.ts`, `src/features/publico/schemas/respostaCotacao.ts`, `src/locales/en/publico.json`, `src/locales/zh/publico.json`, `src/locales/pt/publico.json`, `src/features/publico/__tests__/CotacaoPublica.test.tsx`

**O que fazer**
1. Confira em `src/routes/AppRoutes.tsx` que a rota está fora da guarda de sessão e fora do layout autenticado (E302): sem menu, sem cabeçalho do sistema e sem ligação para rota interna.
2. `apiPublica.ts`: chama `${VITE_SUPABASE_URL}/functions/v1/<função>` com `fetch`, mandando o token no cabeçalho `x-link-token` (formato da E279), a chave publicável no cabeçalho `apikey` e o idioma em `accept-language`. Não usa a sessão do usuário. Devolve o erro no formato `{ code, message, requestId }`.
3. `CabecalhoPublico`: nome da empresa, o título da página e a alternância de idioma "EN | 中文". O idioma inicial é o do link, devolvido pela função; a troca muda os textos e o atributo `lang` da página.
4. `useCotacaoPublica(token)`: `GET` em `cotacao-publica`. Devolve o pedido de cotação, os itens, a resposta atual do fornecedor, se houver, e `pode_responder`.
5. `TabelaItensCotacao`: ordem, descrição, especificação, quantidades pedidas, personalização, embalagem, norma exigida e foto de referência.
6. `FormularioRespostaCotacao`: dados gerais (`valida_ate`, moeda, incoterm, porto de embarque, `prazo_producao_dias`, `prazo_amostra_dias`, `condicao_pagamento`, `pct_sinal`, `custo_molde`, `custo_amostra`, `amostra_reembolsavel`, garantia e observação) e, para cada item e cada quantidade pedida: `preco_unitario`, `moq`, `material_ofertado`, `unidades_por_caixa`, comprimento, largura e altura da caixa (cm), `caixa_peso_bruto_kg` e `desvio_especificacao_md`. Envia por `POST` em JSON.
7. `EnvioAnexo`: envia arquivos em dois passos, sem o arquivo passar pela função. Primeiro, `POST` com `?acao=anexo_preparar` e a lista com nome, tipo e tamanho; a função devolve um endereço assinado por arquivo. O navegador envia cada arquivo a esse endereço, com barra de andamento. Depois, `POST` com `?acao=anexo_confirmar` e os caminhos. Aceita PDF, JPG, PNG, WEBP, XLSX e DOCX de até 20 MB, até cinco arquivos (E279). As ações, a lista de tipos e o limite chegam por propriedade: a E456 usa o mesmo componente. O anexo da cotação só pode ser enviado depois que a resposta existe: envie a resposta primeiro e os arquivos em seguida, no mesmo clique.
8. Depois do envio: tela de confirmação com o resumo da resposta e o botão "Edit my quotation", que reabre o formulário enquanto `pode_responder` for verdadeiro. Escreva o teste.

**Detalhes que não podem faltar**
- Textos em inglês (`src/locales/en/publico.json`) e em chinês simplificado (`src/locales/zh/publico.json`). A tradução para o chinês parte do inglês: marque na PR que precisa de revisão por quem lê chinês.
- Token inválido, vencido ou revogado: a função devolve 404 `LINK_INVALIDO`. A tela mostra um estado só, com a mesma mensagem para todos os casos: "This link is invalid or has expired. Please contact your buyer."
- Já respondida: mostra a resposta dada e permite corrigir até o prazo. Resposta 409 `PRAZO_ENCERRADO`: a resposta fica em leitura, com "The deadline has passed."
- Resposta 429: "Too many requests. Please try again in a few minutes." Arquivo recusado em qualquer dos dois passos (413, 415 ou 422): mensagem com o limite e os tipos aceitos.
- A tela não mostra preço alvo, custo, margem, dado bancário nem dado de outro fornecedor. O único preço na tela é o que o próprio fornecedor digita. Texto fixo: "We never ask for bank details on this page."
- O token não vai para `console`, para a telemetria (E316) nem para `localStorage`. O rascunho do formulário fica em `sessionStorage`, com chave que não contém o token.
- A página leva `<meta name="robots" content="noindex">` e não carrega recurso de terceiros.
- Números com ponto decimal e unidade escrita ao lado (cm, kg, pcs). Quantidade fora das faixas pedidas não é aceita. Funciona em 360 px.

**Pronto quando**
- [ ] A tela abre sem sessão, sem menu e em inglês; a alternância muda para chinês.
- [ ] Token inventado e token vencido mostram o mesmo estado.
- [ ] O formulário pede preço para cada item e cada quantidade e envia a resposta.
- [ ] A proforma é anexada e aparece na confirmação.
- [ ] Reabrir o link mostra a resposta enviada e permite corrigir enquanto há prazo.
- [ ] Nenhuma chave `preco_alvo` é lida nem desenhada (teste).
- [ ] O token não aparece em `localStorage` nem na telemetria (teste).
- [ ] O teste cobre os estados: carregando, inválido, respondida, prazo encerrado, limite de requisições e erro de rede.

**Como verificar**
`npm run test -- src/features/publico/__tests__/CotacaoPublica.test.tsx` verde. Roteiro: no banco local, `select criar_link_publico('cotacao', '<id de um rfq_convite>', 15);`; em janela anônima, abrir `/publico/cotacao/<token>`, trocar para chinês, preencher e enviar. Conferência: `select origem_resposta, status from cotacao_fornecedor where rfq_id = '<rfq>' order by recebida_em desc limit 1;` devolve `link_publico | recebida`. Abrir `/publico/cotacao/qualquer-coisa`: estado de link inválido.

**Não fazer**
- Não ler tabela pelo cliente Supabase nesta tela: tudo passa pela função.
- Não pedir dado bancário ao fornecedor.
- Não criar as outras três telas públicas: são da E456.
- Não mostrar nome, preço ou quantidade de outro fornecedor.

### E456 — Criar as telas públicas de pedido, processo e despesa
- **Fase:** F26 · **Tipo:** tela
- **Depende de:** E194, E280, E281, E301, E303, E305, E313, E347, E354, E455
- **Contrato:** telas `/publico/pedido/:token`, `/publico/processo/:token` e `/publico/despesa/:token` e regras gerais de tela (`plano/contrato/telas_1_acesso_inicio_processos.md`); funções de borda `pedido-publico`, `processo-publico` e `despesa-publica` (`plano/contrato/integracoes.md`); visão `vw_processo_publico` (`plano/contrato/dados_11_visoes_e_funcoes.md`); decisão D-08 (`plano/00_VISAO_E_ARQUITETURA.md`); regras comuns no topo deste arquivo
- **Arquivos:** `src/pages/publico/pedido/PedidoPublico.tsx`, `src/pages/publico/processo/ProcessoPublico.tsx`, `src/pages/publico/despesa/DespesaPublica.tsx`, `src/features/publico/components/FormularioAndamento.tsx`, `src/features/publico/components/EnvioFotos.tsx`, `src/features/publico/components/ListaDocumentosPedidos.tsx`, `src/features/publico/components/ResumoEmbarque.tsx`, `src/features/publico/components/ListaDocumentos.tsx`, `src/features/publico/components/FormularioDespesa.tsx`, `src/features/publico/components/ListaDespesasEnviadas.tsx`, `src/features/pedidos/components/LinhaProducao.tsx` (criado na E347), `src/features/processos/components/LinhaDoTempoMarcos.tsx` (criado na E354), `src/features/publico/hooks/usePedidoPublico.ts`, `src/features/publico/hooks/useProcessoPublico.ts`, `src/features/publico/hooks/useDespesaPublica.ts`, `src/features/publico/schemas/andamento.ts`, `src/features/publico/schemas/despesa.ts`, `src/features/publico/__tests__/TelasPublicas.test.tsx`

**O que fazer**
1. As três rotas ficam fora da guarda de sessão e do layout autenticado, como a da E455, e usam `apiPublica.ts`, `CabecalhoPublico` e `EnvioAnexo` da E455.
2. Pedido (fornecedor; inglês com alternância para chinês), `usePedidoPublico`: `GET` em `pedido-publico`. Mostra código e data do pedido, número da proforma, data de carga pronta prometida e atual, embalagem, marcação das caixas e os itens (descrição em inglês, referência do fornecedor, quantidade, unidade, especificação e personalização).
3. `LinhaProducao`: use o componente da E347, em modo leitura, com os dados e os rótulos dos marcos em inglês e em chinês passados por propriedade; mostra o histórico e as fotos já enviadas. `FormularioAndamento`: marco de produção, percentual concluído, descrição e nova data de carga pronta. Envia por `POST` com `acao = "andamento"`.
4. `EnvioFotos`: até 10 fotos por envio (JPG, PNG ou WEBP, até 20 MB cada), pelo `EnvioAnexo`, com `acao = "foto_preparar"` e `acao = "foto_confirmar"`. Mande a lista inteira em uma chamada só de cada passo: cada chamada conta no limite de 6 gravações por minuto. `ListaDocumentosPedidos`: os documentos pedidos (rascunho do BL, invoice e packing list, conforme a função devolver), com a situação e o botão de enviar de cada um, com `acao = "documento_preparar"` e `acao = "documento_confirmar"`, mais `documento_tipo_codigo` e, quando a função listar mais de um processo, o `processo_id` escolhido.
5. Processo (despachante, agente de carga ou cliente interno; português), `useProcessoPublico`: `GET` em `processo-publico`. Só leitura: código, título e etapa; `LinhaDoTempoMarcos` (o componente da E354, com `modo = 'leitura'` e o `idioma` do link); `ResumoEmbarque` (navio, viagem, conhecimento, origem e destino, datas de partida e de chegada, contêineres e situação); `ListaDocumentos` (só os compartilháveis, cada um com o endereço assinado devolvido).
6. Despesa (prestador; português), `useDespesaPublica`: `GET` em `despesa-publica` devolve o processo, as categorias, as moedas e as despesas já lançadas por este parceiro. `FormularioDespesa`: categoria, descrição, valor, moeda, data, número do documento e o comprovante (obrigatório; PDF, JPG, PNG, WEBP, XLSX ou DOCX de até 20 MB). Ao enviar: `acao = "anexo_preparar"` devolve `despesa_id`; depois do envio do arquivo, `acao = "anexo_confirmar"` devolve o `anexo_id`; por fim, `POST` em JSON com `custo_categoria_id`, `descricao`, `valor`, `moeda_id`, `data`, `documento_numero`, `despesa_id` e `anexo_id`. Na nova tentativa, reaproveite o mesmo `despesa_id`.
7. `ListaDespesasEnviadas`: as despesas deste parceiro neste processo, com valor, data, situação e, quando glosada, o motivo.
8. Os três estados comuns: link inválido (404 `LINK_INVALIDO`), limite de requisições (429) e erro de rede com "Tentar de novo". Escreva o teste das três telas.

**Detalhes que não podem faltar**
- Telas de processo e de despesa respeitam o parâmetro do dono (D-08): com a chave desligada a função devolve o mesmo 404 `LINK_INVALIDO` de um token inexistente, e a tela mostra o mesmo estado: "Este link não é válido ou venceu. Fale com o seu contato na Promo Brindes." A tela não tem como saber o motivo, e não deve tentar. Ela não lê `configuracao_sistema`.
- Nenhuma das três mostra preço, custo, margem, valor do pedido, condição de pagamento nem dado bancário. Na tela de pedido os itens não têm preço. Na de despesa aparecem só os valores que o próprio parceiro lançou; nunca o valor da tabela combinada nem despesa de outro parceiro.
- Pedido: nova data de carga pronta depois da prometida exige a descrição com o motivo (a função devolve 422 sem ela). Resposta 409 `PEDIDO_FECHADO`: formulários em leitura, com "This order is closed."
- Despesa: valor maior que zero e data até hoje. Resposta 409 `DESPESA_EM_ANALISE`: "Esta despesa já está em análise e não pode ser alterada." O botão de enviar fica desabilitado durante o envio, para não lançar duas vezes.
- Link revogado pelo dono do processo cai no mesmo estado de link inválido.
- O idioma inicial é o do link. Pedido: inglês e chinês. Processo e despesa: português (`src/locales/pt/publico.json`).
- Token fora de `console`, telemetria e `localStorage`; `noindex`; nenhum recurso de terceiros; 360 px.
- `LinhaDoTempoMarcos` já recebe os dados por propriedade (E354). `LinhaProducao` não pode buscar dado pelo cliente Supabase nem mostrar o formulário interno quando usada aqui: se hoje busca, acrescente o modo por propriedade, sem mudar o uso nas telas internas.

**Pronto quando**
- [ ] A tela de pedido abre em inglês, registra andamento, envia foto e envia documento.
- [ ] Nova data depois da prometida sem motivo mostra o erro no campo.
- [ ] Com a chave do link desligada, as telas de processo e de despesa mostram exatamente o estado de link inválido.
- [ ] A tela de processo mostra marcos, embarque e só documentos compartilháveis.
- [ ] A tela de despesa exige comprovante e lista as despesas enviadas com a situação.
- [ ] Nenhuma das três telas desenha chave com `valor`, `custo`, `preco`, `margem`, `banco`, `swift` ou `conta` vinda de `pedido-publico` ou de `processo-publico` (teste).
- [ ] As três telas abrem sem sessão e sem menu.
- [ ] O teste cobre link inválido, os dois passos do anexo, dez fotos em uma chamada, pedido fechado, despesa em análise e limite de requisições.

**Como verificar**
`npm run test -- src/features/publico/__tests__/TelasPublicas.test.tsx` verde. Roteiro, no banco local: como administrador, ligar `link_publico_processo_ativo` em `/config/sistema` (com a chave desligada, `criar_link_publico` recusa com `CX120`); `select criar_link_publico('processo', '<id do processo>', 30);`; abrir `/publico/processo/<token>` em janela anônima: aparecem marcos e embarque, sem nenhum valor. Desligar a chave e recarregar: aparece o estado de link inválido. Para o pedido: `select criar_link_publico('pedido', '<id do pedido>', 60);`, abrir o link e enviar um andamento. Conferência: `select marco, pct_concluido, fonte from producao_acompanhamento where pedido_id = '<id>' order by informado_em desc limit 1;` devolve a linha, com `fonte = 'plataforma'`.

**Não fazer**
- Não ligar as chaves dos links de parceiro em semente, teste ou migração: é decisão do dono.
- Não aprovar nem glosar despesa por aqui: é da E420.
- Não mudar status ou datas do pedido pelo link.
- Não criar login, cadastro ou senha para fornecedor ou parceiro.

## Anotações de quem escreveu a fase

Pontos ainda sem resposta no contrato. O executor relata na PR o que encontrar.

- E435: o contrato não diz a que entidade a `TrilhaPrimeiraImportacao` se liga; a etapa usa o processo mais antigo da empresa.
- E436: a tela do glossário não tem componente de edição, embora o G21 dê gravação a coordenador e administrador. O contrato não diz quem gera `risco_catalogo.codigo` (`RSC-001`).
- E447 a E449: o contrato não lista as chaves do JSON de `painel_indicadores`. Relatório que vem dessa função fica sem exportação, porque `exportar-relatorio` lê visão ou tabela.
- E448: "desempenho de parceiros" não tem fórmula na pesquisa nem visão no contrato; a etapa usa a média das notas de `parceiro_avaliacao`.
- E453: não há função que grave a mudança de `configuracao_sistema` e o motivo na mesma transação; a etapa grava o motivo por `registrar_atividade`.
- E454: o contrato não diz se o diretor lê `audit_logs` (política herdada do molde).
