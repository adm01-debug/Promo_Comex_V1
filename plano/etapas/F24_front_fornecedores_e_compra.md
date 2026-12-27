# F24 — Front: fornecedores e compra

Objetivo: construir as telas da segunda pergunta do sistema: quem é fábrica de verdade e vale a pena. Cadastro de fornecedores no exterior com as evidências de fábrica ou trading, diligência, listas de busca, pedido de cotação comparado pelo custo nacionalizado, amostra, inspeção, mensagens e contratos. Antes desta fase precisam estar prontos: as tabelas de fornecedores e compra (E071–E090) e de evidências (E102); as funções de dados bancários, classe, lista, cotação e amostragem (E182, E189, E190); os links públicos e a exportação (E192, E289); as visões (E196); as funções de borda de custo, sanções, registro de empresa, marketplace e IA (E234, E246, E247, E265, E283, E284, E286); a fundação do front (E302–E323); e, do processo, as etapas E352, E363, E367 e E378. No fim, as 14 rotas de `/fornecedores`, `/cotacoes`, `/amostras`, `/inspecoes`, `/mensagens` e `/contratos` funcionam. Para conferir a fase inteira: importe a lista de 100 fábricas de mochila, promova três, registre evidências, rode a diligência, abra uma cotação com três convidados, digite as três respostas, simule o custo e veja o comparador ordenar pelo custo nacionalizado por unidade; depois registre uma inspeção reprovada e confira que o saldo e o embarque ficam travados. Por fim, rode `npm run verificar`.

Contrato desta fase: `plano/contrato/telas_2_inteligencia_fornecedores.md` (seção Fornecedores e compra), `plano/contrato/telas_1_acesso_inicio_processos.md` (regras válidas para todas as telas, no início), `plano/contrato/dados_05_sourcing.md`, `plano/contrato/dados_04_inteligencia.md` (evidências de classe), `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/integracoes.md` e `plano/contrato/permissoes.md`.

Regras que valem para todas as etapas desta fase:

- **Página da rota.** A E308 já registrou todas as rotas com uma página provisória. Edite a página que existe (confira o caminho em `src/routes/AppRoutes.tsx`). Os caminhos `src/pages/...` citados seguem o padrão `src/pages/<rota>/<Nome>.tsx` e valem só se a E308 não tiver usado outro.
- **Colunas das visões e parâmetros das funções.** Os nomes exatos são os de `src/integrations/supabase/types.ts` (gerado). Não adivinhe nome: abra o arquivo.
- **Papéis.** Nome no plano e valor do enum `app_role`: administrador `admin`, diretor `diretor`, coordenador `coordinator`, comprador `buyer`, financeiro `finance`, assistente `assistente`, leitor `viewer`. Grupos de `permissoes.md` usados aqui: G07 (fornecedores), G08 (dados bancários) e G09 (compra). A tela esconde o que o papel não pode; quem recusa é o banco.
- **Nada é apagado.** Nenhuma tela tem botão de excluir. Onde o usuário "tira" algo, a tela cancela com motivo, desativa ou muda a situação.
- **Exportar.** Desligado por padrão: o botão só existe quando `usuario_pode_exportar('<rota>')` devolve verdadeiro, e a exportação sai por `exportar-relatorio` (E289). Mensagem e pedido destinados ao fornecedor não são exportação.
- **Dado de vitrine.** O que vem de marketplace é declarado pelo próprio fornecedor. Toda tela que mostra esse dado diz isso.
- **IA é opcional.** Sem a chave configurada, as funções de IA respondem "não configurado": o botão fica desabilitado, com esse texto, e a tela funciona sem ele. Tudo o que a IA propõe passa por revisão de uma pessoa antes de gravar.
- **O sistema não envia mensagem a fornecedor estrangeiro.** Ele entrega o texto pronto para copiar e registra a conversa (`plano/contrato/integracoes.md`, função `notificacoes-enviar`).
- **Gravação por função.** Lista de verificação, lista de busca, envio e resposta de cotação, escolha da vencedora, decisão de inspeção e dado bancário têm função no banco (E182, E190 e E181): a tela só chama. Onde o contrato não tem função para um fluxo, a etapa diz a ordem das gravações diretas, que as políticas permitem. Não crie função nova; relate na PR.
- **Busca e tipo de entidade.** O parâmetro da busca livre na URL é `q`, o da `TabelaDados` (E311). `entidade_tipo` é sempre nome de tabela: `fornecedor_exterior`, `rfq`, `cotacao_fornecedor`, `pedido_exterior`, `processo_importacao`, `embarque`, `amostra`, `inspecao`.
- **Nomes.** Componentes usam os nomes do contrato. Dois componentes internos não têm nome no contrato e recebem nome aqui: `ExecutorListaVerificacao` (E402) e `FormularioConversa` (E421).

### E402 — Criar o executor de listas de verificação, usado na diligência, na proforma e no BL
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E076, E077, E190, E219, E310, E312, E314, E363, E367
- **Contrato:** tabelas `verificacao_modelo`, `verificacao_modelo_item`, `verificacao_execucao` e `verificacao_execucao_item` (`plano/contrato/dados_05_sourcing.md`); componentes `ConferenciaProforma` e `ConferenciaRascunhoBL` (`plano/contrato/telas_1_acesso_inicio_processos.md`); aba `Diligencia` da tela `/fornecedores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); funções `aplicar_verificacao` e `concluir_verificacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/components/verificacao/ExecutorListaVerificacao.tsx`, `src/components/verificacao/useVerificacao.ts`, `src/components/verificacao/pontuacao.ts`, `src/components/verificacao/__tests__/ExecutorListaVerificacao.test.tsx`, `src/components/verificacao/__tests__/pontuacao.test.ts`, `src/locales/pt/verificacao.json`; alterar os arquivos de `ConferenciaProforma` (E363) e de `ConferenciaRascunhoBL` (E367)

**O que fazer**
1. Crie `useVerificacao({ finalidade, entidadeTipo, entidadeId })`: lê os modelos ativos de `verificacao_modelo` com a `finalidade`; as execuções de `verificacao_execucao` da entidade, da mais nova para a mais antiga; e, da execução aberta, os itens de `verificacao_execucao_item` com o `verificacao_modelo_item` de cada um.
2. Crie `ExecutorListaVerificacao` com as props `finalidade`, `entidadeTipo`, `entidadeId`, `somenteLeitura?` e `aoConcluir?(execucao)`. Sem execução em andamento, mostre o botão "Aplicar lista" (com escolha do modelo, se houver mais de um ativo).
3. "Aplicar lista" chama `supabase.rpc('aplicar_verificacao', { modelo_id, entidade_tipo, entidade_id })`, que cria a execução com a cópia dos itens em uma transação e devolve o id.
4. Mostre os itens agrupados por `grupo`, na `ordem`: a pergunta, a ajuda (`ajuda_md`, recolhida), o peso, o selo "crítico", o selo "exige evidência" e, quando há `risco_catalogo_id`, o título do risco com link para `/conhecimento/riscos`.
5. Em cada item: as cinco respostas do domínio `resposta_checklist`, a observação e o anexo (envio da E314). Grave a cada mudança `resposta`, `observacao`, `anexo_id`, `respondido_por` e `respondido_em`.
6. Crie `pontuacao.ts`, função pura só para a prévia na tela, com a mesma regra da função do banco: `ok` vale o peso inteiro, `alerta` vale metade, `reprovado` vale zero e `nao_se_aplica` fica fora da conta; `pontuacao_maxima` é a soma dos pesos dos itens que entram na conta. O resultado previsto é `reprovada` quando algum item `critico` está `reprovado`, ou quando o modelo tem `pontuacao_minima` e a pontuação fica abaixo dela; nos demais casos, `concluida`.
7. "Concluir" só habilita sem item `pendente`. Pede o parecer (obrigatório quando o resultado previsto é `reprovada`), chama `supabase.rpc('concluir_verificacao', { execucao_id, parecer })` e passa a resposta a `aoConcluir`. O resultado que vale é o devolvido pela função, não o da prévia.
8. Abaixo da execução aberta, liste as anteriores (modelo e versão, situação, pontuação, responsável e data). Clicar abre a execução em leitura.
9. Ligue o executor nos dois componentes que já existem: `ConferenciaProforma` (E363), com `finalidade = 'conferencia_proforma'` e o pedido; e `ConferenciaRascunhoBL` (E367), com `finalidade = 'conferencia_bl'` e o embarque. Troque só a lista de itens pelo executor e mantenha o que essas etapas gravam ao concluir, usando `aoConcluir`.
10. Escreva os testes do executor e de `pontuacao.ts`.

**Detalhes que não podem faltar**
- Permissão (G09): comprador, coordenador e administrador aplicam e respondem. Assistente, financeiro, diretor e leitor só leem: calcule `somenteLeitura` pelo papel. Cancelar uma execução (`status = 'cancelada'`) é de coordenador e administrador.
- Item com `exige_evidencia` não aceita `ok` sem anexo: "Anexe a evidência para marcar como ok."
- A resposta `alerta` soma metade do peso e aparece em um contador próprio ("3 alertas").
- `entidade_tipo` aceita `fornecedor_exterior`, `pedido_exterior`, `embarque` e `processo_importacao` (E077).
- Execução concluída não reabre. Para refazer, aplica-se a lista de novo; a anterior fica no histórico.
- Responder item é gravação direta em `verificacao_execucao_item`; aplicar e concluir, só pelas funções. `CX108` (item sem resposta ou sem a evidência obrigatória) mostra a mensagem dela e leva ao item.
- Modelo de exemplo para o teste, da carga da E219: a diligência de fornecedor do manual (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 6), com dez perguntas: registro e código empresarial conferidos; escopo com fabricação; endereço de fábrica diferente de sala comercial; fotos ou vídeo ao vivo da linha; auditoria por terceiro; certificados conferidos no emissor; referências de clientes; exportador próprio; nome fora das listas de sanções; conta bancária em nome da mesma empresa.
- Estados: carregando; vazio ("Nenhuma lista aplicada. Aplique a lista para começar."); erro; sem modelo ativo para a finalidade ("Não há modelo ativo. Coordenador e administrador cadastram em Configurações.").

**Pronto quando**
- [ ] Aplicar a lista de diligência cria uma execução e um item pendente para cada pergunta do modelo.
- [ ] Item que exige evidência não aceita `ok` sem anexo.
- [ ] Com um item crítico reprovado, `pontuacao.ts` devolve `reprovada` mesmo com todos os outros `ok` (teste).
- [ ] Item de peso 2 em `alerta` soma 1 (teste).
- [ ] Nenhuma chamada da tela insere em `verificacao_execucao` (teste confere as chamadas).
- [ ] Com item `nao_se_aplica`, o peso dele sai da pontuação máxima (teste).
- [ ] Com item pendente, "Concluir" fica desabilitado.
- [ ] `ConferenciaProforma` e `ConferenciaRascunhoBL` mostram o executor no lugar da lista antiga.
- [ ] Assistente e leitor veem a lista sem campos editáveis.

**Como verificar**
`npm run test -- src/components/verificacao` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, abra a aba Pedidos e produção de um processo da demonstração, aplique a conferência de proforma, responda tudo e conclua. Conferência: `select status, pontuacao, pontuacao_maxima, concluida_em from verificacao_execucao order by created_at desc limit 1;` mostra `concluida` ou `reprovada`, com os dois números; `select count(*) from verificacao_execucao_item where resposta = 'pendente' and execucao_id = '<id>';` devolve 0.

**Não fazer**
- Não editar modelos de lista aqui: é da tela `/config/verificacoes` (E459).
- Não usar o executor para a lista de verificação da etapa do Kanban (`processo_checklist_item`, E380): são tabelas diferentes.
- Não gravar `status`, `pontuacao` nem `concluida_em` pela tela.

### E403 — Criar o diretório de fornecedores
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E071, E097, E098, E192, E196, E289, E308, E310, E311, E312, E313
- **Contrato:** tela `/fornecedores`, componentes `TabelaFornecedores`, `FiltrosFornecedor` e `AlternarCartoesOuTabela` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visão `vw_fornecedor_resumo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `fornecedor_exterior` (`plano/contrato/dados_05_sourcing.md`)
- **Arquivos:** `src/pages/fornecedores/Fornecedores.tsx`, `src/features/fornecedores/components/TabelaFornecedores.tsx`, `src/features/fornecedores/components/FiltrosFornecedor.tsx`, `src/features/fornecedores/components/AlternarCartoesOuTabela.tsx`, `src/features/fornecedores/components/DialogoNovoFornecedor.tsx`, `src/features/fornecedores/hooks/useFornecedores.ts`, `src/features/fornecedores/hooks/useCriarFornecedor.ts`, `src/features/fornecedores/schemas/fornecedor.ts`, `src/locales/pt/fornecedores.json`, `src/features/fornecedores/__tests__/Fornecedores.test.tsx`

**O que fazer**
1. Crie `useFornecedores(filtros)`: lê `vw_fornecedor_resumo` com paginação no servidor (25 por página).
2. Crie `TabelaFornecedores` sobre a `TabelaDados` (E311). Colunas: código, nome (`nome_en`; abaixo, `nome_local`), país, cidade, classe (selo do domínio `classe_fornecedor` com a pontuação), situação (domínio `status_fornecedor`), categorias, auditado (sim ou não, com a auditora), importadores que atende, cotações, pedidos, processos, nota e origem. O nome é link para `/fornecedores/:id`. A primeira coluna tem a caixa de seleção.
3. Crie `FiltrosFornecedor`, com os sete filtros do contrato na URL: `pais`, `cidade`, `classe` (vários), `status` (vários), `categoria`, `auditado` (`sim` ou `nao`) e `origem` (vários, do domínio `origem_fornecedor`). Acrescente `q` (nome ou código). Sem filtro de situação, esconda os `inativo`.
4. Crie `AlternarCartoesOuTabela`: troca entre tabela e cartões (nome, país e cidade, classe, situação, nota, auditora), guardada em `preferencia_usuario`. Em 360 px de largura, abra em cartões.
5. Crie o esquema `fornecedor.ts` e o `DialogoNovoFornecedor`, para comprador, coordenador e administrador: `nome_en` (obrigatório), `nome_local`, `nome_curto`, `tipo_declarado`, `pais_id` (obrigatório), `provincia`, `cidade`, `site`, `email_geral`, `telefone`, `origem` (obrigatória), `origem_detalhe`, `categorias` e `observacao_md`. O `codigo` é gerado pelo gatilho da E168.
6. Antes de gravar, procure repetição: cadastros com `nome_en` parecido (`ilike` com as duas primeiras palavras) e apelidos em `fornecedor_alias` com o `nome_normalizado` devolvido por `supabase.rpc('normalizar_nome_empresa', { nome })`. Havendo, mostre "Parece já existir:" com os links e o botão "Criar mesmo assim".
7. Ações do topo: "Novo fornecedor"; "Importar de lista" (link para `/fornecedores/listas`); "Comparar selecionados" (habilita com 2 a 4 marcados e leva a `/fornecedores/comparar?ids=<ids>`); e o `BotaoExportar` (E311), conforme a regra de exportação da fase, com o escopo `/fornecedores`.
8. Fornecedor `bloqueado` aparece com o selo "bloqueado" e o `motivo_bloqueio` na dica.
9. Escreva o teste: filtros na URL, cadastro feliz, aviso de repetição e seleção para comparar.

**Detalhes que não podem faltar**
- Papéis: todos leem; cadastram comprador, coordenador e administrador (G07).
- A tela não mostra dado bancário nem a situação da conta: isso é da aba Banco (E409), para quem pode.
- "Auditado" vem dos perfis em plataformas resumidos na visão. É auditoria de marketplace, declarada na vitrine; a dica da coluna diz isso.
- `origem` separa quem veio da inteligência de embarques, da Anatel, de marketplace, de feira, de indicação, de busca na web e de contato recebido. A lista de 100 fábricas de mochila entra como `marketplace` (E411).
- Estados: carregando; vazio ("Nenhum fornecedor. Cadastre o primeiro ou importe uma lista de busca."), com os dois botões para quem edita; erro com "Tentar de novo".
- Mensagens de erro do formulário em português, por campo; `nome_en` e `pais_id` vazios não gravam.
- O botão "Comparar selecionados" com 1 ou com mais de 4 marcados fica desabilitado, com a dica "marque de 2 a 4".

**Pronto quando**
- [ ] A tabela lista os fornecedores com classe, situação, auditado e nota, e pagina no servidor.
- [ ] Os sete filtros do contrato ficam na URL e sobrevivem a recarregar.
- [ ] "Novo fornecedor" grava a linha e o código aparece gerado.
- [ ] Digitar um nome já cadastrado mostra "Parece já existir:" antes de gravar.
- [ ] Marcar três fornecedores e clicar "Comparar selecionados" leva a `/fornecedores/comparar` com os três ids.
- [ ] Como leitor, não aparecem "Novo fornecedor" nem "Exportar".
- [ ] Em 360 px, a lista abre em cartões.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/Fornecedores.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, crie "Quanzhou Xinwang Bags Co., Ltd.", país China, origem marketplace. Conferência: `select codigo, nome_en, status, classe, origem from fornecedor_exterior order by created_at desc limit 1;` mostra o código gerado, `prospecto`, `indefinido` e `marketplace`. Tente criar de novo com o mesmo nome: o aviso de repetição aparece.

**Não fazer**
- Não criar o perfil do fornecedor (E404 a E409) nem a comparação (E410).
- Não importar lista aqui: é da E411.
- Não mesclar duplicados nesta tela: a mescla é da E388.

### E404 — Criar o perfil do fornecedor: estrutura, dados e contatos
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E071, E072, E169, E195, E246, E247, E308, E312, E313, E403
- **Contrato:** tela `/fornecedores/:id`, componente `CabecalhoFornecedor` e abas `Dados` e `Contatos` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `fornecedor_exterior` e `fornecedor_contato` (`plano/contrato/dados_05_sourcing.md`); função `registrar_atividade` e visão `vw_fornecedor_credito` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `fonte-registro-empresa` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/fornecedores/FornecedorPerfil.tsx`, `src/features/fornecedores/components/CabecalhoFornecedor.tsx`, `src/features/fornecedores/components/abas/Dados.tsx`, `src/features/fornecedores/components/abas/Contatos.tsx`, `src/features/fornecedores/components/DialogoMudarSituacao.tsx`, `src/features/fornecedores/hooks/useFornecedor.ts`, `src/features/fornecedores/hooks/useContatos.ts`, `src/features/fornecedores/schemas/contato.ts`, `src/features/fornecedores/__tests__/FornecedorPerfil.test.tsx`

**O que fazer**
1. Monte a página: `CabecalhoFornecedor` e as 14 abas do contrato, guardadas na URL em `?aba=`: `dados` (padrão), `contatos`, `fabrica-ou-trading`, `plataformas`, `diligencia`, `clientes`, `ofertas`, `cotacoes`, `pedidos-e-processos`, `qualidade`, `conversas`, `banco`, `avaliacoes` e `arquivos`. Nesta etapa, só `dados` e `contatos` têm conteúdo; as outras mostram "em construção" (E405 a E409 e E421).
2. `CabecalhoFornecedor`: código, `nome_en`, `nome_local`, país e cidade, classe com a pontuação (`classe_pontuacao`), situação, nota (`nota_geral`), tipo declarado, origem, site, a triagem em listas de sanções (`sancao_resultado` e `sancao_triado_em`: "limpo em <data>", "achado em <data>" em destaque, ou "não triado") e o crédito em aberto de reclamações, com valor e moeda, de `vw_fornecedor_credito`.
3. Ações do cabeçalho, do contrato: "Mudar situação", "Bloquear", "Iniciar diligência" (leva a `?aba=diligencia`), "Registrar conversa" (leva a `?aba=conversas&nova=1`), "Gerar mensagem" (`/mensagens?fornecedor=<id>`) e "Convidar para cotação" (`/cotacoes/nova?fornecedor=<id>`). As quatro últimas são links: o destino é construído nas etapas E406, E421, E419 e E413.
4. `DialogoMudarSituacao`: escolhe a nova situação (domínio `status_fornecedor`) e exige o motivo. Grava `fornecedor_exterior.status` e, em seguida, registra o motivo com `supabase.rpc('registrar_atividade', { entidade_tipo: 'fornecedor_exterior', entidade_id, tipo: 'alterado', titulo: 'Situação: <antes> → <depois>', detalhe: { motivo } })`. "Bloquear" é o mesmo diálogo com a situação `bloqueado`, e grava também `motivo_bloqueio`.
5. Aba `Dados`, em blocos com edição para comprador, coordenador e administrador: Registro (`codigo_registro`, `data_fundacao`, `capital_registrado`, `escopo_registrado`, `tipo_declarado`); Endereço (`pais_id`, `provincia`, `cidade`, `endereco`, `endereco_fabrica`); Porte (`funcionarios`, `area_m2`, `capacidade_mensal`, `faturamento_declarado`); Comercial (`mercados`, `produtos_principais`, `categorias`, `certificacoes`, `porto_embarque_id`, `incoterm_usual`, `moq_usual`, `prazo_producao_dias`, `condicao_pagamento_usual`, `exporta_direto`, `aceita_inspecao_terceiro`, `aceita_trade_assurance`); Contato geral (`site`, `email_geral`, `telefone`); Grupo (`grupo_id`, pelo seletor de fornecedor da E313); e Observação (`observacao_md`, campo de markdown da E312).
6. No bloco Registro, ponha a ação "Conferir registro": chama `fonte-registro-empresa` (corpo do `schema.ts` da E247), que consulta o registro de empresas de Hong Kong e o identificador LEI e grava o resultado e a evidência. Para empresa da China continental, mostre o link "Abrir o registro oficial da China" (`https://www.gsxt.gov.cn`), que é consulta manual.
7. Aba `Contatos`: lista de `fornecedor_contato` com nome, cargo, e-mail, telefone, WhatsApp, WeChat, usuário na plataforma, idioma, fuso horário, principal, ativo e observação. Ao lado do fuso, mostre a hora de agora naquele fuso ("agora são 22:15 em Asia/Shanghai").
8. Formulário de contato com o esquema `contato.ts`: `nome` obrigatório; `idioma` padrão `en`; `fuso_horario` padrão `Asia/Shanghai`. Ao marcar um contato como principal, desmarque o principal anterior. Contato não é apagado: é desativado (`ativo = false`).
9. Escreva o teste: abas na URL, mudança de situação com motivo, bloqueio e cadastro de contato.

**Detalhes que não podem faltar**
- Papéis: todos leem. Editam os dados comprador, coordenador e administrador; o assistente também cria e edita contato (G07).
- Mudar para `aprovado` ou `homologado` sem diligência concluída (nenhuma `verificacao_execucao` do fornecedor com `status = 'concluida'`) mostra o aviso "Este fornecedor não tem diligência concluída." O aviso não impede.
- Ajuda do campo `escopo_registrado`, da pesquisa (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção C): termos de produção (生产), fabricação (制造) ou processamento (加工) indicam fábrica; só vendas (销售), atacado (批发) ou importação e exportação (进出口) indicam trading. Ajuda do campo `capital_registrado`: "capital social não serve de sinal de fábrica".
- Ajuda de `codigo_registro`: código de crédito social unificado, de 18 caracteres, na China; IEC ou GSTIN, na Índia (`pesquisa/06_riscos_conformidade_glossario.md`, seção 2).
- O registro oficial da China não tem API e bloqueia acesso automático (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 4, item B1): por isso é só link.
- Exemplo real para o teste: Yiwu Higift Import and Export Co Ltd, nome local 义乌市概顺进出口有限公司, fundada em 10/12/2018 em Yiwu, capital de 1 milhão de yuans, código 91330782MA2E5RDD3G, escopo registrado de atacado (`HISTORICO.md`). Exemplo de Hong Kong para "Conferir registro": Fengnian Lixin Industrial Co Ltd, registrada desde 2014.
- Regra do dono: como contato do exportador, basta o link do site (`HISTORICO.md`, "Decisões e regras de trabalho"). O `site` aparece no cabeçalho e nenhum contato é obrigatório.
- Fornecedor inexistente: "Fornecedor não encontrado", com link para a lista. `singu_fornecedor_id` aparece só em leitura.

**Pronto quando**
- [ ] A página abre com o cabeçalho e as 14 abas, e a aba fica na URL.
- [ ] O cabeçalho mostra o resultado e a data da triagem de sanções e o crédito em aberto.
- [ ] "Mudar situação" sem motivo é recusado; com motivo, grava a situação e uma atividade.
- [ ] "Bloquear" grava `status = 'bloqueado'` e `motivo_bloqueio`.
- [ ] A aba Dados salva cada bloco e mostra erro por campo.
- [ ] Marcar um contato como principal desmarca o anterior.
- [ ] O assistente consegue criar contato e não consegue editar a aba Dados.
- [ ] "Conferir registro" chama a função e mostra o resultado ou o erro dela.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/FornecedorPerfil.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: abra o fornecedor criado na E403, mude a situação para "em avaliação" com o motivo "veio da lista de mochilas" e crie um contato principal. Conferência: `select status from fornecedor_exterior where id = '<id>';` devolve `em_avaliacao`; `select titulo, detalhe from atividade where entidade_id = '<id>' order by ocorrido_em desc limit 1;` mostra a mudança com o motivo; `select count(*) from fornecedor_contato where fornecedor_id = '<id>' and principal;` devolve 1.

**Não fazer**
- Não construir as abas de evidências, plataformas, diligência, clientes, ofertas, qualidade, conversas, banco, avaliações e arquivos (E405 a E409 e E421).
- Não mudar a classe à mão: a classe sai das evidências (E405).
- Não mostrar nem pedir dado bancário fora da aba Banco: quem vê o quê nela é da E409.

### E405 — Completar o perfil: fábrica ou trading, com as evidências
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E102, E189, E283, E314, E404
- **Contrato:** aba `FabricaOuTrading` da tela `/fornecedores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `fornecedor_classe_evidencia` e domínios `classe_fornecedor` e `tipo_evidencia_classe` (`plano/contrato/dados_04_inteligencia.md`); funções `recalcular_classe_fornecedor` e `gerar_evidencias_automaticas` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `ia-classificar-fornecedor` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/features/fornecedores/components/abas/FabricaOuTrading.tsx`, `src/features/fornecedores/components/FormularioEvidencia.tsx`, `src/features/fornecedores/hooks/useEvidenciasClasse.ts`, `src/features/fornecedores/schemas/evidencia.ts`, `src/features/fornecedores/__tests__/FabricaOuTrading.test.tsx`

**O que fazer**
1. Crie `useEvidenciasClasse(fornecedorId)`: lê `fornecedor_classe_evidencia` do fornecedor, da mais recente para a mais antiga em `observado_em`.
2. No topo da aba, mostre a classe atual (selo do domínio `classe_fornecedor`), a pontuação (`classe_pontuacao`) em uma régua que vai de trading a fábrica, e as frases: "A classe é a soma dos pesos das evidências. Nenhum sinal isolado decide." e "Classe confirmada só com evidência forte: auditoria presencial, Anatel, visita ou registro com escopo de fabricação."
3. Liste as evidências em quatro grupos, pelo `aponta_para`: fábrica, trading, agente de carga e neutro. Em cada linha: tipo (rótulo do domínio `tipo_evidencia_classe`), peso (barra e número), descrição, fonte (link de `fonte_url` ou nome da fonte), anexo, data observada, quem registrou e o selo "por regra" quando `automatica` é verdadeiro.
4. Crie `FormularioEvidencia` e o esquema `evidencia.ts`: `tipo` (um dos 14 valores), `aponta_para` (`fabrica`, `trading`, `agente_de_carga` ou `neutro`), força de 1 a 5, `descricao` (obrigatória), `fonte_url`, anexo (envio da E314) e `observado_em` (obrigatória, padrão hoje). Grava `registrado_por` com o usuário e `automatica = false`.
5. Converta a força no `peso` (de -5 a 5) com o sinal do contrato (`plano/contrato/regras_complementares.md`): positivo para `fabrica`, negativo para `trading` e `agente_de_carga`, zero para `neutro`.
6. Depois de gravar ou alterar uma evidência, chame `supabase.rpc('recalcular_classe_fornecedor', { fornecedor_id })` e recarregue o cabeçalho e a aba.
7. Botão "Gerar evidências por regra": chama `supabase.rpc('gerar_evidencias_automaticas', { fornecedor_id })`, mostra quantas foram criadas e recalcula a classe.
8. Botão "Sugerir com IA": chama `ia-classificar-fornecedor` e mostra as evidências propostas, cada uma com "Aceitar" e "Descartar". Só as aceitas são gravadas, pelo mesmo formulário, já preenchido, para a pessoa revisar.
9. Botão "Marcar classe como revisada": grava `classe_revisada_por` e `classe_revisada_em`, sem mudar a classe. Dali em diante a função não troca a classe sozinha (E189): diga isso na confirmação e, se a soma passar a apontar outra classe, mostre "As evidências apontam para outra classe: revise."
10. Escreva o teste: inclusão de evidência com recálculo, evidência automática só em leitura e IA não configurada.

**Detalhes que não podem faltar**
- Papéis: todos leem. Criam e alteram evidência comprador, coordenador e administrador; o assistente cria (G07). Evidência com `automatica` verdadeiro é só leitura. Não há exclusão: evidência errada é corrigida editando a descrição e a força, por quem a registrou ou por coordenador e administrador.
- Ajuda ao lado do campo tipo, com os sinais da pesquisa (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção C): escopo do registro com fabricação aponta fábrica; auditoria presencial de marketplace aponta fábrica; catálogo com produtos sem relação e muitos compradores apontam trading; sala em prédio comercial e 1 a 10 funcionários apontam trading; zona industrial e 30 ou mais apontam fábrica; nome com "Trading", "Import & Export" ou "Supply Chain" é sinal fraco, de força baixa; capital social não se usa.
- A classe `indefinido` é resultado aceito. Texto: "Sem evidência suficiente. O exportador do registro pode não ser quem fabrica."
- Exemplos reais para o teste, de `HISTORICO.md`: Dongguan Chuangyizhe, tipo `anatel_fabricante`, aponta fábrica ("fabricante em 6 homologações da Liu Jiapei, dezembro de 2026"); Yiwu Higift, tipo `registro_empresarial`, aponta trading ("ramo registrado: atacado"); Fengnian Lixin, tipo `fabricante_declarado_no_embarque`, aponta trading ("fabricante declarado: Shenzhen Harvest Kang Technology"); Zhejiang Paiqile, aponta agente de carga ("um diretório a lista como agente de carga").
- Sem a chave de IA, "Sugerir com IA" fica desabilitado, com o texto "IA não configurada".
- A tela nunca grava `fornecedor_exterior.classe` nem `classe_pontuacao`: quem grava é a função.
- Estados: sem evidência = "Nenhuma evidência. Acrescente a primeira ou gere por regra."

**Pronto quando**
- [ ] A aba mostra a classe, a pontuação e as evidências nos quatro grupos.
- [ ] Acrescentar uma evidência chama `recalcular_classe_fornecedor` e a classe do cabeçalho muda quando a soma muda de faixa e a classe não foi revisada por pessoa.
- [ ] Força 4 em `trading` grava `peso = -4`; em `fabrica`, `4` (teste).
- [ ] `descricao` e `observado_em` vazios não gravam.
- [ ] Evidência automática não tem botão de editar.
- [ ] "Gerar evidências por regra" mostra o número devolvido pela função.
- [ ] Proposta da IA só é gravada depois de "Aceitar" e de salvar o formulário.
- [ ] Nenhuma chamada da aba faz `update` em `classe` (teste confere as chamadas).

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/FabricaOuTrading.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: no fornecedor de teste, acrescente a evidência "auditoria presencial de marketplace", aponta fábrica, força 4, e depois "nome com Trading", aponta trading, força 1. Conferência: `select tipo, aponta_para, peso, automatica from fornecedor_classe_evidencia where fornecedor_id = '<id>';` mostra as duas linhas; `select classe, classe_pontuacao from fornecedor_exterior where id = '<id>';` mostra a classe e a soma calculadas pela função.

**Não fazer**
- Não calcular a classe no navegador.
- Não gravar proposta da IA sem revisão de uma pessoa.
- Não criar evidência a partir das plataformas nesta etapa: o atalho da auditoria é da E406.

### E406 — Completar o perfil: plataformas, certificações e diligência
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E073, E074, E246, E314, E402, E404, E405
- **Contrato:** abas `Plataformas` e `Diligencia` e as certificações da aba `Dados` da tela `/fornecedores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `fornecedor_perfil_plataforma` e `fornecedor_certificacao` (`plano/contrato/dados_05_sourcing.md`); função de borda `fonte-sancoes` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/features/fornecedores/components/abas/Plataformas.tsx`, `src/features/fornecedores/components/abas/Diligencia.tsx`, `src/features/fornecedores/components/TabelaCertificacoes.tsx`, `src/features/fornecedores/components/abas/Dados.tsx` (alterar), `src/features/fornecedores/hooks/usePerfisPlataforma.ts`, `src/features/fornecedores/hooks/useCertificacoes.ts`, `src/features/fornecedores/schemas/perfilPlataforma.ts`, `src/features/fornecedores/schemas/certificacao.ts`, `src/features/fornecedores/__tests__/PlataformasDiligencia.test.tsx`

**O que fazer**
1. Aba `Plataformas`: um cartão por linha de `fornecedor_perfil_plataforma` com plataforma (domínio `plataforma_fornecedor`), endereço (link), tipo de empresa declarado, auditada, auditora, selos, anos na plataforma, tempo de resposta em horas, nota, funcionários, área, data da coleta e o relatório de auditoria (anexo).
2. Formulário de perfil com o esquema `perfilPlataforma.ts`: `plataforma` e `url` obrigatórios; `coletado_em` obrigatória, padrão hoje; `auditora` com as sugestões SGS, Bureau Veritas, TÜV Rheinland e CTI; relatório pelo envio da E314. Há um perfil por plataforma: escolher plataforma que já tem perfil abre o existente para edição.
3. No cartão com `auditada` verdadeiro e relatório anexado, ponha o botão "Criar evidência de auditoria", que abre o `FormularioEvidencia` (E405) preenchido com o tipo `auditoria_presencial_marketplace`, `aponta_para = 'fabrica'`, o anexo do relatório e a descrição "<auditora>, perfil em <plataforma>, coletado em <data>".
4. Crie `TabelaCertificacoes` e inclua na aba `Dados`, abaixo dos blocos: linhas de `fornecedor_certificacao` com tipo, número, emissor, emissão, validade, verificado, como foi verificado e anexo.
5. Formulário de certificação com o esquema `certificacao.ts`: `tipo` com as sugestões do contrato (`licenca_comercial`, `registro_exportador`, `BSCI`, `SEDEX_SMETA`, `ISO_9001`, `ISO_14001`, `FSC`, `relatorio_auditoria`, `laudo_produto`); `verificado` só pode ser verdadeiro com `verificado_como` preenchido.
6. Certificação com `valido_ate` no passado aparece com o selo "vencida"; com validade nos próximos 30 dias, "vence em <n> dias".
7. Aba `Diligencia`: o `ExecutorListaVerificacao` (E402) com `finalidade = 'due_diligence_fornecedor'`, `entidadeTipo = 'fornecedor_exterior'` e o id do fornecedor.
8. Ao lado do executor, o bloco "Conferências de apoio": "Triar em listas de sanções" (chama `fonte-sancoes` com `{ fornecedor_id }`, E246, e mostra "nenhum achado" ou o achado; a data e o resultado ficam no cadastro e no cabeçalho), "Conferir registro" (leva ao bloco Registro da aba Dados) e "Ver evidências" (leva à aba `fabrica-ou-trading`).
9. Em `aoConcluir`: com resultado `concluida`, ofereça o botão "Mudar situação para aprovado"; com `reprovada`, os botões "Pôr em observação" e "Bloquear". Os três abrem o `DialogoMudarSituacao` (E404) já preenchido. Nada muda sozinho.
10. Escreva o teste: perfil único por plataforma, regra do `verificado`, atalho de evidência e conclusão da diligência.

**Detalhes que não podem faltar**
- Texto fixo no topo da aba Plataformas: "Dado de vitrine, declarado pelo próprio fornecedor. O rótulo de fabricante não prova nada; o que pesa é a auditoria presencial." (`HISTORICO.md`, "Como achar fábrica auditada no Made-in-China").
- Os marketplaces não têm API de busca para comprador e os termos restringem coleta por robô (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 7). O perfil é digitado, ou nasce da promoção de um item de lista (E411). Não existe botão "buscar na plataforma".
- Ajuda das certificações, da pesquisa (`pesquisa/06_riscos_conformidade_glossario.md`, seção 2): BSCI se confere na plataforma da amfori, não em PDF solto; o relatório SMETA vale 12 meses; ISO 9001 se confirma no organismo certificador. Risco coberto: certificado falso ou vencido.
- A triagem de sanções que encontra o nome abre alerta crítico pela regra `FORNECEDOR_EM_SANCAO`; quem abre é a função. A tela mostra o resultado e o link para `/excecoes`.
- A diligência aprovada do fornecedor escolhido é item obrigatório da etapa de cotação do Kanban (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2, etapa 2). Esta aba é onde ela é feita.
- Papéis: perfis e certificações, comprador, coordenador e administrador (G07); a diligência segue o executor (G09). Os demais leem.
- Estados em cada aba: carregando, vazio e erro. Vazio de Plataformas: "Nenhum perfil. Acrescente o endereço da loja do fornecedor."

**Pronto quando**
- [ ] A aba Plataformas mostra um cartão por plataforma e não deixa criar o segundo perfil da mesma plataforma.
- [ ] "Criar evidência de auditoria" abre o formulário com o tipo, o lado e o anexo preenchidos.
- [ ] A certificação não grava `verificado` verdadeiro sem `verificado_como`.
- [ ] Certificação vencida mostra o selo "vencida".
- [ ] A aba Diligência aplica, responde e conclui a lista de diligência.
- [ ] "Triar em listas de sanções" mostra o resultado devolvido pela função.
- [ ] Concluir a diligência não muda a situação do fornecedor sem a ação da pessoa.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/PlataformasDiligencia.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: no fornecedor de teste, crie o perfil Made-in-China com a auditora SGS e um PDF de relatório, crie a evidência pelo atalho, aplique a diligência e conclua. Conferência: `select plataforma, auditada, auditora from fornecedor_perfil_plataforma where fornecedor_id = '<id>';` e `select status, pontuacao from verificacao_execucao where entidade_id = '<id>';` mostram as linhas gravadas.

**Não fazer**
- Não coletar dado de marketplace por robô nem por chamada do navegador.
- Não mudar a situação do fornecedor automaticamente ao concluir a diligência.
- Não reescrever o executor: use o da E402.

### E407 — Completar o perfil: clientes, ofertas, cotações, pedidos e processos
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E079, E082, E083, E101, E103, E194, E195, E382, E404
- **Contrato:** abas `Clientes`, `Ofertas`, `Cotacoes` e `Pedidos e processos` da tela `/fornecedores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `relacao_comercial` e `homologacao_anatel` (`plano/contrato/dados_04_inteligencia.md`); tabelas `fornecedor_oferta`, `rfq_convite` e `cotacao_fornecedor` (`plano/contrato/dados_05_sourcing.md`); visões `vw_pedido_saldo` e `vw_kanban_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/features/fornecedores/components/abas/Clientes.tsx`, `src/features/fornecedores/components/abas/Ofertas.tsx`, `src/features/fornecedores/components/abas/Cotacoes.tsx`, `src/features/fornecedores/components/abas/PedidosEProcessos.tsx`, `src/features/fornecedores/hooks/useClientesDoFornecedor.ts`, `src/features/fornecedores/hooks/useOfertas.ts`, `src/features/fornecedores/schemas/oferta.ts`, `src/features/fornecedores/__tests__/AbasComerciais.test.tsx`

**O que fazer**
1. Aba `Clientes`, parte 1: lê `relacao_comercial` do fornecedor com o importador embutido (`importador_nacional(nome_comercial, papel)`), com paginação no servidor. Colunas: importador (link para o perfil), papel, embarques, participação do fornecedor nas compras daquele importador (`participacao_embarques_pct`), primeiro e último embarque, ativo nos últimos 12 meses, NCMs principais e contagem por fonte lado a lado (`listarContagens`, E382).
2. Aba `Clientes`, parte 2: "Homologações da Anatel em que é fabricante". Lê `homologacao_anatel` pelo `fornecedor_id` e mostra, por solicitante, o nome, o CNPJ e a quantidade, com link para `/inteligencia/anatel?tipo=fabricante&q=<nome>`.
3. No topo da aba `Clientes`, ponha o `AvisoDeCobertura` (E382) na variante `compacto`, com os limites `nome`, `corte` e `contagem`.
4. Aba `Ofertas`: tabela de `fornecedor_oferta` com descrição, produto (link), referência do fornecedor, tipo de produto, preço mínimo e máximo com a moeda, pedido mínimo, unidade, prazo de produção, origem (`vitrine`, `cotacao`, `catalogo` ou `feira`), data da coleta e o endereço da oferta (link). Texto fixo: "Preço de vitrine não é preço firme. Preço firme só com cotação."
5. Formulário de oferta com o esquema `oferta.ts`: `descricao`, `origem` e `coletado_em` obrigatórios; `preco_min` menor ou igual a `preco_max`; preço exige moeda. Criam e editam comprador, coordenador, administrador e assistente.
6. Aba `Cotacoes`: duas tabelas. Convites (`rfq_convite` do fornecedor): código e título do pedido de cotação, situação do convite, data de envio e lembretes. Respostas (`cotacao_fornecedor` do fornecedor): data de recebimento, validade, situação, pontuação e origem da resposta. As duas levam a `/cotacoes/:id`.
7. Aba `Pedidos e processos`: pedidos do fornecedor, de `vw_pedido_saldo` (código, data, situação, saldo a embarcar e próxima data), com link para `/pedidos/:id`; e processos, de `vw_kanban_processo` filtrada pelo fornecedor (código, título, etapa, saúde e ETA), com link para `/processos/:id`.
8. Nas duas tabelas do item 7, as colunas de valor só aparecem para comprador, coordenador, financeiro, diretor e administrador.
9. Cada aba carrega só quando é aberta e tem os três estados.
10. Escreva o teste das quatro abas.

**Detalhes que não podem faltar**
- A aba Clientes responde "quem mais compra dele", copiada do dossiê do exportador da Logcomex (`plano/01_ANALISE_DOS_SISTEMAS.md`, seção 1). Só entram os importadores acompanhados no sistema.
- Exemplo real da parte 2: a Dongguan Chuangyizhe é fabricante em 6 homologações da Liu Jiapei e em 7 da Brilhantina Comércio Importação e Exportação Ltda (`HISTORICO.md`).
- `relacao_comercial` é só leitura: ninguém edita pela tela.
- Foto da oferta (`foto_url`): mostre só o link "ver foto". Não incorpore imagem de site de terceiro, que a política de conteúdo do `vercel.json` pode barrar.
- Exemplo real de preço que não é preço: a oferta de US$ 0,01 da Qingdao Kunpeng Plastic, na lista de mochilas, não é preço real (`HISTORICO.md`). A tela não julga o número; o texto fixo avisa.
- Esconder valor de pedido e de processo de leitor e assistente é apresentação, não segurança: pela decisão D-13, quem tem acesso ao processo consegue ler esses valores no banco (`plano/contrato/permissoes.md`).
- Vazios: Clientes, "Nenhum importador acompanhado compra deste fornecedor nos dados atuais."; Ofertas, "Nenhuma oferta registrada."; Cotações, "Ainda não foi convidado para cotação.", com o link "Convidar para cotação"; Pedidos e processos, "Nenhum pedido nem processo."

**Pronto quando**
- [ ] A aba Clientes lista os importadores com a participação e a contagem por fonte lado a lado.
- [ ] A parte de homologações mostra os solicitantes com a quantidade.
- [ ] O `AvisoDeCobertura` aparece na aba Clientes.
- [ ] A oferta com `preco_min` maior que `preco_max` é recusada no campo.
- [ ] O assistente consegue criar oferta.
- [ ] Como leitor, a aba Pedidos e processos não mostra coluna de valor.
- [ ] As quatro abas têm carregando, vazio e erro.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/AbasComerciais.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: abra o perfil de um fornecedor com relações importadas e percorra as quatro abas; crie uma oferta como assistente. Conferência: `select descricao, preco_min, preco_max, origem from fornecedor_oferta where fornecedor_id = '<id>';` mostra a oferta.

**Não fazer**
- Não criar pedido, cotação nem processo nestas abas: são só listas com link.
- Não recalcular participação.
- Não ler `pedido_exterior` e `processo_importacao` direto: as visões já trazem o que a aba mostra.

### E408 — Completar o perfil: qualidade, conversas, avaliações e arquivos
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E035, E078, E085, E086, E088, E125, E196, E314, E404
- **Contrato:** abas `Qualidade`, `Conversas`, `Avaliacoes` e `Arquivos` da tela `/fornecedores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `amostra`, `inspecao`, `interacao_fornecedor` e `fornecedor_avaliacao` (`plano/contrato/dados_05_sourcing.md`); tabela `reclamacao_fornecedor` (`plano/contrato/dados_06_processo.md`); tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`); visão `vw_fornecedor_placar`
- **Arquivos:** `src/features/fornecedores/components/abas/Qualidade.tsx`, `src/features/fornecedores/components/abas/Conversas.tsx`, `src/features/fornecedores/components/abas/Avaliacoes.tsx`, `src/features/fornecedores/components/abas/Arquivos.tsx`, `src/features/fornecedores/hooks/useInteracoes.ts`, `src/features/fornecedores/hooks/useAvaliacoes.ts`, `src/features/fornecedores/hooks/usePlacarFornecedor.ts`, `src/features/fornecedores/schemas/avaliacao.ts`, `src/features/fornecedores/__tests__/AbasQualidadeConversas.test.tsx`

**O que fazer**
1. Crie `usePlacarFornecedor(fornecedorId)`: lê a linha do fornecedor em `vw_fornecedor_placar` (pontualidade de carga pronta, atraso médio, tempo de confirmação, taxa de reprovação em inspeção, reclamações, tempo de resposta, nota média e volume comprado).
2. Aba `Qualidade`: no topo, a taxa de reprovação em inspeção e o número de reclamações, do placar. Abaixo, três tabelas: amostras (`amostra`: código, tipo, situação, resultado e datas; link para `/amostras/:id`), inspeções (`inspecao`: código, tipo, data, situação, defeitos críticos, maiores e menores, e se liberou o embarque; link para `/inspecoes/:id`) e reclamações (`reclamacao_fornecedor`: código, motivo, situação, valor pleiteado, valor acordado e se o acordo foi cumprido; link para `/processos/<processo_id>/qualidade`).
3. Aba `Conversas`: lista de `interacao_fornecedor` do fornecedor, da mais nova para a mais antiga em `ocorrida_em`, com paginação no servidor. Em cada linha: data, canal (domínio `canal_contato`), direção (enviada, recebida ou interna), assunto, resumo, contato, o que está ligado (`entidade_tipo` e link), compromisso assumido e próxima ação com a data. O texto completo abre ao clicar.
4. Filtros da aba Conversas na URL: `canal`, `direcao` e `entidade`.
5. Aba `Avaliacoes`: no topo, os indicadores do placar e a média de cada uma das seis notas; abaixo, a tabela de `fornecedor_avaliacao` (processo, as seis notas, compraria de novo, comentário, quem avaliou e quando).
6. Formulário "Nova avaliação" com o esquema `avaliacao.ts`: processo (opcional, entre os processos do fornecedor), `nota_qualidade`, `nota_prazo`, `nota_comunicacao`, `nota_preco`, `nota_documentos` e `nota_flexibilidade` (de 1 a 5), `compraria_de_novo` e `comentario`. Grava `avaliado_por` com o usuário.
7. Aba `Arquivos`: os anexos do fornecedor (`anexo` com `entidade_tipo` de fornecedor e o id), pelos componentes de envio, lista e visualização da E314, com categoria e descrição.
8. Em Arquivos, "tirar" um arquivo é cancelar: grava `cancelado_em`. Pode o autor, o coordenador e o administrador (G24).
9. Cada aba carrega só quando aberta e tem os três estados.
10. Escreva o teste das quatro abas.

**Detalhes que não podem faltar**
- A aba Conversas desta etapa só lista. O formulário de registrar conversa e o lembrete de próxima ação são da E421.
- `nota_geral` do fornecedor não é calculada no navegador: a tela mostra o que o banco tem e o que a visão devolve.
- As fórmulas do placar vêm da pesquisa (`pesquisa/04_plataformas_globais.md`, seção C, itens 3, 4, 5 e 8): pontualidade, atraso médio, tempo de confirmação e taxa de reprovação. A tela não refaz a conta.
- A avaliação do fornecedor é item obrigatório do encerramento do processo (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2, etapa 14). O formulário aceita `?aba=avaliacoes&nova=1&processo=<id>` para abrir preenchido.
- Anexo de dado bancário não aparece em Arquivos: segue o grupo G08 e fica na aba Banco (E409).
- Papéis: avaliação, comprador, coordenador e administrador (G07); arquivos, todos menos leitor (G24); leitura, todos.
- Vazios: Qualidade, "Nenhuma amostra, inspeção ou reclamação."; Conversas, "Nenhuma conversa registrada."; Avaliações, "Ainda não foi avaliado."; Arquivos, "Nenhum arquivo."

**Pronto quando**
- [ ] A aba Qualidade mostra as três tabelas com os links certos.
- [ ] A aba Conversas lista as interações, pagina no servidor e guarda os filtros na URL.
- [ ] Nota fora de 1 a 5 é recusada no campo.
- [ ] "Nova avaliação" grava a linha com `avaliado_por`.
- [ ] O leitor não vê o botão de enviar arquivo.
- [ ] Cancelar um arquivo grava `cancelado_em` e ele some da lista.
- [ ] `?aba=avaliacoes&nova=1&processo=<id>` abre o formulário com o processo escolhido.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/AbasQualidadeConversas.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: avalie o fornecedor de teste com as seis notas e envie um PDF em Arquivos. Conferência: `select nota_qualidade, nota_prazo, compraria_de_novo from fornecedor_avaliacao where fornecedor_id = '<id>';` e `select nome_arquivo, cancelado_em from anexo where entidade_id = '<id>';` mostram as linhas.

**Não fazer**
- Não criar amostra, inspeção nem reclamação aqui: são das telas E416, E417, E418 e E378.
- Não criar o formulário de conversa (E421).
- Não apagar anexo nem linha de avaliação.

### E409 — Completar o perfil: dados bancários com acesso restrito
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E029, E071, E075, E182, E307, E314, E404
- **Contrato:** aba `Banco` da tela `/fornecedores/:id` e a regra "a aba Banco mostra histórico de alterações e exige nova verificação a cada mudança" (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `fornecedor_dado_bancario` (`plano/contrato/dados_05_sourcing.md`); funções `propor_dado_bancario`, `verificar_dado_bancario`, `fornecedor_dado_bancario_ler` e `registrar_alteracao_dado_bancario` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G08 (`plano/contrato/permissoes.md`); seção 10 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `src/features/fornecedores/components/abas/Banco.tsx`, `src/features/fornecedores/components/FormularioDadoBancario.tsx`, `src/features/fornecedores/components/DialogoVerificarConta.tsx`, `src/features/fornecedores/hooks/useDadosBancarios.ts`, `src/features/fornecedores/hooks/useLerContaBancaria.ts`, `src/features/fornecedores/schemas/dadoBancario.ts`, `src/features/fornecedores/__tests__/Banco.test.tsx`

**O que fazer**
1. A aba `banco` tem duas formas. **Completa**, para financeiro, diretor e administrador (`finance`, `diretor`, `admin`): contas, histórico e ações. **Reduzida**, para comprador e coordenador (`buyer`, `coordinator`): só o selo "conta verificada" ou "conta a verificar", lido de `fornecedor_exterior.tem_conta_verificada`, e o botão "Propor conta". Para assistente e leitor a aba não aparece, e `?aba=banco` digitado na URL mostra "sem permissão".
2. Crie `useDadosBancarios(fornecedorId)`, usado só na forma completa: lista as contas do fornecedor pelas colunas que a E075 libera (`id`, `verificado`, `verificado_em`, `ativo`, `substitui_id`, `created_at` e, quando liberadas, `created_by`, `alterado_por`, `verificado_por`, `metodo_verificacao`, `beneficiario_confere_razao_social`, `excecao_titular_por`). Coluna que a migração da E075 não liberar não é pedida por outro caminho: registre em "Achados".
3. Crie `useLerContaBancaria`: uma mutação (não uma consulta em cache) que chama `supabase.rpc('fornecedor_dado_bancario_ler', { dado_bancario_id })`. O botão "Mostrar dados da conta" de cada linha usa essa mutação e mostra beneficiário, banco, SWIFT, país, moeda e número; tudo some ao trocar de aba, ao sair da página ou depois de 60 segundos.
4. Mostre a conta ativa em destaque, com o selo "verificada" ou "não verificada", e abaixo o histórico: todas as contas do fornecedor, da mais nova para a mais antiga, cada uma com quem incluiu, quando, quem verificou, quando, por qual método e qual conta ela substituiu.
5. Crie `FormularioDadoBancario` com o esquema `dadoBancario.ts`, para comprador, coordenador, financeiro e administrador: `beneficiario`, `beneficiario_confere_razao_social`, `banco`, `swift` (8 ou 11 caracteres), `pais_banco_id`, `conta` e `moeda_id` obrigatórios; `endereco_banco` e o anexo (carta bancária ou proforma carimbada, envio da E314) opcionais. O botão é "Propor conta" quando não há conta e "Propor conta nova" quando há.
6. Gravar é sempre `supabase.rpc('propor_dado_bancario', { dados })`, com `fornecedor_id` e os campos do formulário. A função cifra a conta dentro do banco, grava linha nova com `substitui_id` e dispara a triagem de sanções do banco. Trocar conta nunca edita a linha existente. Depois de gravar, limpe o formulário: quem propôs não lê a conta de volta, salvo se tiver papel da forma completa.
7. Depois de gravar, mostre: "Conta nova, ainda não verificada. Os pagamentos deste fornecedor que ainda não saíram voltam para liberação até a verificação por outra pessoa, por outro canal." O gatilho `registrar_alteracao_dado_bancario` (E182) desativa a anterior, abre o alerta crítico e devolve os pagamentos; a tela só recarrega.
8. Crie `DialogoVerificarConta`: escolhe o método (`video_chamada`, `documento_carimbado` ou `ligacao_numero_conhecido`), exige a evidência anexada (envio da E314) e a caixa "Confirmei com um contato já conhecido, e não pelo e-mail que pediu a mudança", e chama `supabase.rpc('verificar_dado_bancario', { dado_bancario_id, metodo, anexo_id })`.
9. O botão "Verificar conta" só aparece para financeiro e administrador, e fica desabilitado para quem incluiu ou alterou a linha (`created_by` ou `alterado_por`), com o motivo escrito: "Você incluiu ou alterou esta conta. A conferência é de outra pessoa, por outro canal." A recusa `CX080` do banco mostra a mesma frase.
10. Titular diferente da razão social (`beneficiario_confere_razao_social` falso): mostre "Titular diferente do contrato: o pagamento fica travado até a exceção escrita de um diretor." e, quando houver, quem deu a exceção e o motivo. O botão "Aceitar titular diferente" aparece só para o diretor que não incluiu nem alterou a conta, pede o motivo e chama `supabase.rpc('registrar_excecao_titular', { dado_bancario_id, motivo })`.
11. Escreva o teste: as duas formas da aba, leitura pela função sem cache, proposta de conta sem ler de volta e verificação barrada para quem incluiu ou alterou.

**Detalhes que não podem faltar**
- O único caminho de leitura do número da conta é `fornecedor_dado_bancario_ler`, que grava a leitura em `audit_logs`. Os dados lidos não entram no cache do TanStack Query, não são persistidos (a E306 liga a persistência: esta chamada fica fora) e não vão para log, telemetria nem mensagem de erro. O mesmo vale para o que foi digitado no formulário.
- Avisos do formulário, da pesquisa (`pesquisa/06_riscos_conformidade_glossario.md`, seções 1 e 2): com `beneficiario_confere_razao_social` falso, "Titular diferente da razão social do contrato: risco de fraude. Pague só à empresa contratada."; com país do banco diferente do país do fornecedor, "Conta em outro país: confirme por telefone já conhecido."
- Texto fixo da aba: "Mudança de conta pedida por e-mail é o golpe mais comum. Só vale com confirmação por telefone já conhecido e verificação por uma segunda pessoa."
- A aba não tem botão de copiar tudo, de exportar nem de imprimir. O diretor lê, aceita titular diferente e desativa; não propõe nem verifica.
- "Desativar conta", para financeiro, diretor e administrador, pede o motivo e chama `supabase.rpc('desativar_dado_bancario', { dado_bancario_id, motivo })`. É a saída na suspeita de fraude: os pagamentos ainda não enviados voltam para liberação. Ninguém grava direto em `fornecedor_dado_bancario`.
- São sempre duas pessoas: uma inclui, outra verifica. Com uma só pessoa habilitada, a conta fica não verificada e nenhum pagamento sai.
- A chave `DADOS_BANCARIOS_CHAVE` fica no cofre do banco e nunca chega ao navegador nem a função de borda.
- Estados: sem conta = "Nenhuma conta cadastrada. O pagamento ao fornecedor só é liberado com conta verificada."

**Pronto quando**
- [ ] Comprador e coordenador veem só o selo e "Propor conta"; nenhuma consulta deles lê `fornecedor_dado_bancario` (teste confere as chamadas).
- [ ] Assistente e leitor não veem a aba, e `?aba=banco` mostra "sem permissão".
- [ ] Os dados da conta só aparecem depois de "Mostrar dados da conta", e cada clique chama `fornecedor_dado_bancario_ler` uma vez.
- [ ] Depois de ler, nada da conta está no cache nem no armazenamento do navegador (teste).
- [ ] Propor conta nova cria linha nova com `substitui_id`, e a tela mostra "não verificada".
- [ ] Quem incluiu ou alterou a linha não consegue verificá-la, na tela e no banco (`CX080`).
- [ ] A verificação exige método, evidência anexada e a caixa de confirmação.
- [ ] O histórico mostra todas as contas, com quem incluiu e quem verificou.
- [ ] Só o diretor registra exceção de titular, com motivo; desativar conta pede motivo e devolve os pagamentos não enviados.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/Banco.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como financeiro, proponha a conta de um fornecedor com pagamento pendente; o botão "Verificar conta" fica desabilitado para quem propôs. Como administrador, verifique por videochamada, com a evidência. Como comprador, proponha outra conta: a nova aparece "não verificada" e o comprador não a vê. Conferência: `select verificado, ativo, substitui_id is not null as substitui from fornecedor_dado_bancario where fornecedor_id = '<id>' order by created_at;` mostra a primeira linha inativa e a segunda ativa e não verificada; em `/excecoes` há um alerta crítico de conta alterada. Como leitor, a aba não existe.

**Não fazer**
- Não ler `conta`, `beneficiario`, `banco` nem `swift` por `select`: só pela função.
- Não fazer `insert` nem `update` em `fornecedor_dado_bancario`.
- Não cifrar nem decifrar no navegador, e não criar função de borda nova para isso.
- Não liberar pagamento aqui: é da função `liberar_pagamento`, nas telas financeiras (E374 e E423).
- Não oferecer verificação a quem incluiu ou alterou, nem ao diretor.

### E410 — Criar a comparação de fornecedores
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E079, E196, E313, E403, E404
- **Contrato:** tela `/fornecedores/comparar` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visões `vw_fornecedor_placar` e `vw_fornecedor_resumo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `fornecedor_oferta` (`plano/contrato/dados_05_sourcing.md`)
- **Arquivos:** `src/pages/fornecedores/comparar/CompararFornecedores.tsx`, `src/features/fornecedores/hooks/useCompararFornecedores.ts`, `src/features/fornecedores/lib/compararFornecedores.ts`, `src/features/fornecedores/__tests__/CompararFornecedores.test.tsx`, `src/features/fornecedores/__tests__/compararFornecedores.test.ts`

**O que fazer**
1. Leia os ids de `?ids=<a>,<b>,...`. Com menos de 2, mostre o estado vazio com o seletor de fornecedor (E313) para acrescentar. Com mais de 4, fique com os 4 primeiros e avise "A comparação aceita até 4 fornecedores."
2. Crie `useCompararFornecedores(ids, produto)`: para os ids, lê `vw_fornecedor_resumo` (dados principais, classe, situação, perfis em plataformas e nota), `vw_fornecedor_placar` (indicadores) e `fornecedor_oferta` (preços e pedido mínimo).
3. Monte a tabela com um fornecedor por coluna e as linhas do contrato, nesta ordem: classe (selo e pontuação); porte (funcionários, área e ano de fundação); auditoria (auditada, auditora e plataforma); preço; pedido mínimo; prazo de produção; nota (a nota geral e, do placar, pontualidade, atraso médio, taxa de reprovação em inspeção, reclamações e tempo de resposta); e riscos.
4. Linha de preço: acima da tabela, um seletor "produto ou tipo" que filtra as ofertas por `produto_id` ou por `tipo_produto`. A célula mostra a faixa de `preco_min` a `preco_max` da oferta mais barata do filtro, com a moeda, a origem e a data da coleta. Sem filtro, mostra a oferta mais barata de cada fornecedor, com a nota "produtos diferentes".
5. Linha de pedido mínimo: o menor `moq` das ofertas do filtro; sem oferta, `moq_usual`.
6. Crie `compararFornecedores.ts`, com duas funções puras. `sinaisDeRisco(fornecedor)` devolve a lista de textos: "classe trading" ou "classe indefinida"; "sem auditoria presencial"; "nenhuma compra anterior"; "em observação"; "bloqueado". `melhorDaLinha(valores, criterio)` devolve o índice do melhor valor: menor preço, menor pedido mínimo, menor prazo e maior nota.
7. Marque o melhor valor de cada linha com um ícone e o texto "melhor". Dado ausente mostra "não informado" e nunca conta como melhor.
8. Ações: tirar um fornecedor da comparação (atualiza `ids` na URL); acrescentar outro; abrir o perfil; e "Convidar para cotação", que leva a `/cotacoes/nova?fornecedores=<ids>`.
9. Escreva os testes da página e de `compararFornecedores.ts`.

**Detalhes que não podem faltar**
- Papéis: todos leem. "Convidar para cotação" só aparece para comprador, coordenador e administrador.
- A linha de riscos é leitura dos dados já mostrados, para a pessoa não deixar passar; não é nota nem classificação nova. Os dois primeiros sinais correspondem às condições de risco do contrato "fornecedor sem auditoria" e "primeira compra do fornecedor" (função `sugerir_riscos_processo`).
- Preço de vitrine: escreva abaixo da tabela "Preços de vitrine, sem frete nem imposto. Para decidir, peça cotação e compare pelo custo nacionalizado."
- Exemplo real para o teste, da lista de mochilas (`HISTORICO.md`, "Menores preços por tipo"), mochila escolar: Quanzhou Xinwang Bags, US$ 1,82 a 2,74, pedido mínimo de 1.000, 2.156 m², SGS; Xiamen Wellgold, US$ 1,90 a 7,50, pedido mínimo de 30, 19 funcionários, 840 m², SGS; Dongguan Yaosheng Industrial, US$ 2,75 a 5,25, pedido mínimo de 300, 100 funcionários, 7.000 m², CTI. O menor preço é o da Quanzhou Xinwang e o menor pedido mínimo é o da Xiamen Wellgold.
- Moedas diferentes na linha de preço: não converta; mostre cada uma na sua moeda, sem marcar "melhor", com a nota "moedas diferentes".
- Em 360 px, cada fornecedor vira um cartão, com as mesmas linhas.
- A tela não tem exportação.

**Pronto quando**
- [ ] `?ids=` com três ids mostra três colunas, com as oito linhas do contrato.
- [ ] Com o fixture das três fábricas, o "melhor" de preço fica na Quanzhou Xinwang e o de pedido mínimo na Xiamen Wellgold (teste).
- [ ] Dado ausente mostra "não informado" e não recebe "melhor".
- [ ] Tirar um fornecedor atualiza a URL.
- [ ] Com cinco ids, a tela mostra quatro e o aviso.
- [ ] "Convidar para cotação" leva a `/cotacoes/nova` com os ids.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/CompararFornecedores.test.tsx src/features/fornecedores/__tests__/compararFornecedores.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: em `/fornecedores`, marque três fornecedores com ofertas e clique "Comparar selecionados"; filtre por tipo de produto e confira que o "melhor" muda de coluna conforme os preços.

**Não fazer**
- Não comparar pelo custo nacionalizado aqui: isso é do comparador de cotações (E415).
- Não converter moeda.
- Não gravar nada nesta tela.

### E411 — Criar as listas de busca e a importação de lista por arquivo
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E080, E190, E265, E311, E314, E403
- **Contrato:** telas `/fornecedores/listas` e `/fornecedores/listas/:id`, componentes `TabelaItensLista`, `FiltrosLista` e `SeloTradingNoNome` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `lista_sourcing` e `lista_sourcing_item` (`plano/contrato/dados_05_sourcing.md`); funções `importar_lista_sourcing` e `promover_item_lista` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `fonte-marketplace` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/fornecedores/listas/Listas.tsx`, `src/pages/fornecedores/listas/ListaItens.tsx`, `src/features/fornecedores/components/TabelaItensLista.tsx`, `src/features/fornecedores/components/FiltrosLista.tsx`, `src/features/fornecedores/components/SeloTradingNoNome.tsx`, `src/features/fornecedores/components/DialogoNovaListaPorArquivo.tsx`, `src/features/fornecedores/hooks/useListasSourcing.ts`, `src/features/fornecedores/hooks/useItensLista.ts`, `src/features/fornecedores/lib/lerListaCsv.ts`, `src/features/fornecedores/__tests__/lerListaCsv.test.ts`, `src/features/fornecedores/__tests__/Listas.test.tsx`

**O que fazer**
1. Página `/fornecedores/listas`: tabela de `lista_sourcing` com paginação no servidor (nome, produto buscado, plataforma, data da coleta, total na fonte, total coletado e responsável), com link para a lista. Botões, para comprador, coordenador e administrador: "Nova lista por arquivo" e "Coletar pela fonte automática".
2. Crie `lerListaCsv.ts`, função pura que recebe o texto do CSV e devolve os itens prontos para `lista_sourcing_item`. O formato de referência é o de `dados/fabricas_mochila_made_in_china.csv`: UTF-8, separado por vírgula, aspas duplas nos campos com vírgula, quebra de linha `\r\n`, uma linha de cabeçalho e 18 colunas. O mapeamento, coluna a coluna:

   | Coluna do arquivo | Destino em `lista_sourcing_item` | Conversão |
   | --- | --- | --- |
   | `Ordem no site` | `posicao` | inteiro |
   | `Fábrica` | `nome_bruto` | texto sem espaços nas pontas |
   | `Menor preço visto (US$)` | `menor_preco_usd` | decimal com ponto |
   | `Tipo do exemplo mais barato` | `exemplos[].tipo` do exemplo mais barato | texto; o outro exemplo fica com `tipo` nulo |
   | `Menor pedido mínimo` | `menor_moq` | inteiro |
   | `Funcionários` | `funcionarios` | inteiro; vazio vira nulo |
   | `Área da fábrica (m²)` | `area_m2` | inteiro; vazio vira nulo |
   | `Anos no site` | `anos_plataforma` | inteiro; vazio vira nulo |
   | `Auditoria feita por` | `auditora` | `BV` vira `Bureau Veritas`; `SGS`, `TÜV Rheinland` e `CTI` ficam como estão; vazio vira nulo |
   | `Selos verificados` | nenhum | é uma contagem; `selos` fica `{}` |
   | `Resposta média (h)` | `tempo_resposta_h` | decimal, arredondado a uma casa; vazio vira nulo |
   | `Exemplo 1: produto` | `exemplos[0].produto` | texto |
   | `Exemplo 1: preço (US$)` | `exemplos[0].preco_min` e `preco_max` | `7.89-8.92` vira 7,89 e 8,92; `3.00` vira mínimo e máximo iguais; `Negotiable` vira nulo nos dois |
   | `Exemplo 1: pedido mínimo` | `exemplos[0].moq` | `200 Pieces` vira 200; a unidade (`Pieces`, `Piece`, `PCS`, `Bags`, `Pairs`, `Sets`, `Set`, em maiúsculas ou minúsculas) é descartada |
   | `Exemplo 2: produto` | `exemplos[1].produto` | texto |
   | `Exemplo 2: preço (US$)` | `exemplos[1].preco_min` e `preco_max` | como no exemplo 1 |
   | `Exemplo 2: pedido mínimo` | `exemplos[1].moq` | como no exemplo 1 |
   | `Loja no Made-in-China` | `url_perfil` | texto |

3. Em `lerListaCsv.ts`, calcule `tem_trading_no_nome`: verdadeiro quando o nome, sem diferenciar maiúsculas, contém `trading`, `trade`, `import and export`, `import & export` ou `imp&exp` (com ou sem espaços em volta do `&`). Os demais campos nascem com o padrão da tabela: `status = 'novo'`, `fornecedor_id` e `motivo` nulos.
4. Crie `DialogoNovaListaPorArquivo`: envia o arquivo (E314, bucket `importacoes`), mostra a prévia das 10 primeiras linhas já convertidas e pede os dados da lista: `nome`, `produto_buscado`, `plataforma`, `coletada_em` (obrigatórios), `criterios_md`, `url_busca`, `total_na_fonte` e `limites_md`. Se o cabeçalho do arquivo for diferente do de referência, mostre uma tela de mapeamento em que a pessoa escolhe, para cada coluna, um dos destinos da tabela acima ou "ignorar".
5. Ao confirmar, chame `supabase.rpc('importar_lista_sourcing', { dados })`, com os campos da lista (inclusive `anexo_id` e `total_coletado` igual ao número de linhas) e os itens, nas chaves que a migração da E190 aceita. A função grava lista e itens em uma transação: se falhar, nada entra; mostre o erro e "Tentar de novo", sem perder o que foi digitado.
6. "Coletar pela fonte automática": aparece só quando `vw_fonte_saude` mostra a fonte de marketplace ativa. Abre um formulário (produto buscado, plataforma e limite de resultados), mostra o custo estimado devolvido pela função e chama `fonte-marketplace` com o corpo do `schema.ts` da E265. Com a fonte desligada, o botão fica desabilitado: "Desligada por decisão do dono. A entrada padrão é por arquivo."
7. Página `/fornecedores/listas/:id`: cabeçalho da lista (nome, critérios, limites, total coletado de total na fonte e o arquivo de origem) e a `TabelaItensLista`, com paginação no servidor, na ordem de `posicao`. Colunas do contrato: posição, nome (com o `SeloTradingNoNome` quando `tem_trading_no_nome`), funcionários, área, auditora, menor preço, menor pedido mínimo e exemplos; mais situação, fornecedor (link, quando promovido) e a loja (link externo).
8. Crie `FiltrosLista`, na URL: `auditora`, `trading` (`sim` ou `nao`), `funcionarios_min`, `area_min`, `preco_max`, `moq_max`, `tipo` (procura em `exemplos` pelo `tipo`), `status` e `q`.
9. Ações de item, para comprador, coordenador e administrador: "Promover a fornecedor" (`supabase.rpc('promover_item_lista', { item_id })`; o item passa a mostrar o link do fornecedor); "Descartar" (pede o motivo e grava `status = 'descartado'` e `motivo`); "Comparar" (2 a 4 marcados, lado a lado em um diálogo, com as colunas da lista); e "Convidar selecionados para cotação" (promove os que ainda não foram promovidos, depois de confirmação, e leva a `/cotacoes/nova?fornecedores=<ids>`).
10. Escreva os testes de `lerListaCsv.ts`, lendo o arquivo real do repositório, e das duas páginas.

**Detalhes que não podem faltar**
- Conferências do arquivo real que o teste de `lerListaCsv.ts` faz: 100 itens; posições de 1 a 100; 10 itens com `tem_trading_no_nome` (posições 5, 13, 16, 21, 22, 33, 41, 46, 79 e 90); `auditora` com 45 SGS, 21 Bureau Veritas, 16 TÜV Rheinland, 5 CTI e 13 nulos; 15 itens com 100 funcionários ou mais; 22 com 5.000 m² ou mais; 30 com pedido mínimo de até 50; o item 79 tem o segundo exemplo sem preço (`Negotiable`); o item 78 tem preço com três casas (7,652).
- A coluna `Selos verificados` do arquivo traz um número, e `selos` é lista de nomes. O número não entra em `selos`. Escreva em `limites_md` da lista: "O arquivo traz só a contagem de selos, não os nomes."
- Dados da lista de mochilas para preencher o diálogo, de `HISTORICO.md` ("Lista de 100 fábricas auditadas de mochila"): plataforma `made_in_china`; produto buscado "backpack"; coletada em 27/12/2026; total na fonte 252; critérios "aba Audited Factory, categoria Bags, Cases & Boxes, na ordem de relevância do site"; limites "dado de vitrine; a ordem não é nota de qualidade; preço e pedido mínimo de dois produtos de exemplo, sem frete nem imposto; nenhum perfil aberto; o preço de US$ 0,01 da posição 56 não é preço real".
- A carga dessa lista em produção é da E500. Aqui o arquivo é o caso de teste da tela.
- `tem_trading_no_nome` é preenchido por quem carrega a lista (E080): vai no corpo de `importar_lista_sourcing`, calculado pela regra do item 3.
- Texto fixo na página da lista: "Dado de vitrine, declarado pelo próprio fornecedor. O selo 'trading no nome' é só um sinal: dez das 100 fábricas auditadas de mochila têm Trading ou Import and Export no nome."
- Coleta por robô contraria os termos de pelo menos dois marketplaces (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 7): por isso a fonte automática nasce desligada e só o dono liga.
- Papéis: todos leem as duas telas; criam lista e agem sobre item comprador, coordenador e administrador (G07). Descartar não apaga a linha.

**Pronto quando**
- [ ] `lerListaCsv.ts` passa em todas as conferências do arquivo real listadas acima.
- [ ] Importar o arquivo pela tela cria uma lista com 100 itens.
- [ ] Falha no meio da gravação não deixa lista pela metade (a tela chama uma função só).
- [ ] O `SeloTradingNoNome` aparece nos 10 itens esperados.
- [ ] Arquivo com cabeçalho diferente abre a tela de mapeamento.
- [ ] "Promover a fornecedor" chama a função e o item mostra o link do fornecedor.
- [ ] "Descartar" sem motivo é recusado.
- [ ] O botão da fonte automática fica desabilitado com a fonte desligada.
- [ ] Os filtros da lista ficam na URL.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/lerListaCsv.test.ts src/features/fornecedores/__tests__/Listas.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, em `/fornecedores/listas`, clique "Nova lista por arquivo" e envie `dados/fabricas_mochila_made_in_china.csv`. Conferências no banco local: `select count(*), sum(posicao) from lista_sourcing_item where lista_id = '<id>';` devolve 100 e 5050; `select count(*) from lista_sourcing_item where lista_id = '<id>' and tem_trading_no_nome;` devolve 10; `select auditora, count(*) from lista_sourcing_item where lista_id = '<id>' group by 1;` devolve SGS 45, Bureau Veritas 21, TÜV Rheinland 16, CTI 5 e nulo 13. Promova a posição 27 e confira `select status, fornecedor_id is not null from lista_sourcing_item where lista_id = '<id>' and posicao = 27;` (`promovido` e verdadeiro).

**Não fazer**
- Não criar fornecedor pela tela ao promover: quem cria ou liga é `promover_item_lista`.
- Não coletar marketplace pelo navegador.
- Não inserir em `lista_sourcing` nem em `lista_sourcing_item` pela tela.
- Não gravar a contagem de selos em `selos`.
- Não carregar a lista em produção: é da E500.

### E412 — Criar a lista de pedidos de cotação
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E081, E082, E083, E308, E310, E311
- **Contrato:** tela `/cotacoes`, componentes `TabelaCotacoes` e `QuadroPorSituacao` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `rfq`, `rfq_item`, `rfq_convite` e `cotacao_fornecedor` e domínio `status_rfq` (`plano/contrato/dados_05_sourcing.md`)
- **Arquivos:** `src/pages/cotacoes/Cotacoes.tsx`, `src/features/cotacoes/components/TabelaCotacoes.tsx`, `src/features/cotacoes/components/QuadroPorSituacao.tsx`, `src/features/cotacoes/hooks/useCotacoes.ts`, `src/locales/pt/cotacoes.json`, `src/features/cotacoes/__tests__/Cotacoes.test.tsx`

**O que fazer**
1. Crie `useCotacoes(filtros)`: lê `rfq` com as contagens embutidas de itens (`rfq_item(count)`), de convites (`rfq_convite(count)`) e de respostas (`cotacao_fornecedor(count)`), com paginação no servidor, da mais nova para a mais antiga.
2. Crie `TabelaCotacoes` sobre a `TabelaDados` (E311). Colunas: código, título, situação (domínio `status_rfq`), itens, respostas sobre convites ("3 de 5"), prazo de resposta, prazo de entrega desejado, incoterm, responsável, cotação vencedora (nome do fornecedor) e processo (link, quando `processo_id` está preenchido). O código é link para `/cotacoes/:id`.
3. Na coluna prazo de resposta, mostre a data e os dias que faltam; prazo passado mostra "vencido há <n> dias".
4. Crie `QuadroPorSituacao`: uma coluna para cada situação (`rascunho`, `enviado`, `em_resposta`, `em_comparacao` e `concluido`), com a contagem no cabeçalho e um cartão por pedido de cotação (código, título, respostas sobre convites e prazo). O quadro não tem arrastar: a situação muda pelas ações do detalhe (E413 a E415).
5. Ponha a alternância entre tabela e quadro, guardada na URL em `visao`.
6. Filtros na URL: `status` (vários), `responsavel`, `prazo` (`vencido` ou `todos`) e `q` (código ou título). Sem filtro de situação, esconda os `cancelado`.
7. Botão "Nova cotação" (`/cotacoes/nova`), para comprador, coordenador e administrador. Na linha em `rascunho`, a ação "Continuar" leva a `/cotacoes/nova?rfq=<id>`.
8. Ação "Cancelar", para coordenador e administrador: pede o motivo e grava `status = 'cancelado'` com as colunas de cancelamento que a E081 criou em `rfq`.
9. Escreva o teste: contagens, alternância de visão, filtros na URL e cancelamento com motivo.

**Detalhes que não podem faltar**
- Papéis: todos leem (G09). Criam e continuam cotação comprador, coordenador e administrador; cancelam coordenador e administrador.
- Pedido de cotação enviado com menos de três convites mostra o selo "menos de 3 convidados". O manual pede ao menos três fornecedores por cotação (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2, etapa 2).
- A contagem de respostas conta linhas de `cotacao_fornecedor`: uma por fornecedor, porque a resposta corrigida atualiza a mesma proposta até o prazo.
- Estados: carregando; vazio ("Nenhum pedido de cotação. Peça preço a pelo menos três fornecedores."), com o botão "Nova cotação" para quem edita; erro com "Tentar de novo".
- Em 360 px, o quadro vira lista agrupada por situação.
- A tela não tem exportação.

**Pronto quando**
- [ ] A tabela mostra código, situação, respostas sobre convites e prazo, e pagina no servidor.
- [ ] O quadro mostra as cinco colunas com a contagem.
- [ ] `visao=quadro` e os filtros ficam na URL.
- [ ] Prazo passado mostra "vencido há <n> dias".
- [ ] "Cancelar" sem motivo é recusado, e só aparece para coordenador e administrador.
- [ ] Como leitor, não aparece "Nova cotação".

**Como verificar**
`npm run test -- src/features/cotacoes/__tests__/Cotacoes.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: com as cotações da demonstração (E220) ou depois da E413, abra `/cotacoes`, troque para o quadro e filtre por `em_resposta`. Conferência: `select status, count(*) from rfq group by 1;` bate com as contagens das colunas do quadro.

**Não fazer**
- Não criar nem editar cotação nesta tela (E413).
- Não arrastar cartão entre situações.
- Não apagar pedido de cotação.

### E413 — Criar o assistente de nova cotação
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E049, E081, E082, E086, E087, E158, E180, E190, E192, E219, E284, E312, E313, E314, E412
- **Contrato:** tela `/cotacoes/nova`, componente `AssistenteCotacao` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `rfq`, `rfq_item`, `rfq_convite`, `modelo_mensagem` e `interacao_fornecedor` (`plano/contrato/dados_05_sourcing.md`); funções `verificar_conformidade_produto` e `enviar_rfq` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `ia-redigir-mensagem` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/cotacoes/nova/NovaCotacao.tsx`, `src/features/cotacoes/components/AssistenteCotacao.tsx`, `src/features/cotacoes/components/assistente/PassoItens.tsx`, `src/features/cotacoes/components/assistente/PassoQuantidades.tsx`, `src/features/cotacoes/components/assistente/PassoCondicoes.tsx`, `src/features/cotacoes/components/assistente/PassoFornecedores.tsx`, `src/features/cotacoes/components/assistente/PassoMensagem.tsx`, `src/features/cotacoes/components/assistente/PassoRevisao.tsx`, `src/features/cotacoes/hooks/useRascunhoCotacao.ts`, `src/features/cotacoes/hooks/useEnviarCotacao.ts`, `src/features/cotacoes/schemas/rfq.ts`, `src/features/cotacoes/lib/preencherModelo.ts`, `src/features/cotacoes/__tests__/AssistenteCotacao.test.tsx`, `src/features/cotacoes/__tests__/preencherModelo.test.ts`

**O que fazer**
1. Confira em `src/routes/papeisPorRota.ts` que a rota só aceita `buyer`, `coordinator` e `admin`. Crie `useRascunhoCotacao`: no primeiro "Salvar e continuar", insere `rfq` em `rascunho`; depois grava a cada passo. O pedido e o passo ficam na URL (`?rfq=<id>&passo=<n>`), para continuar depois.
2. Monte `AssistenteCotacao` com os seis passos do contrato: itens e especificação; quantidades e preço alvo; condições; fornecedores convidados; mensagem; revisão.
3. `PassoItens`: uma linha de `rfq_item` por item, com `produto_id` (seletor da E313, opcional), `descricao`, `especificacao_md` (obrigatória), `personalizacao_md`, `embalagem_md`, `norma_exigida` e a foto de referência (envio da E314). Ao escolher um produto com NCM, chame `supabase.rpc('verificar_conformidade_produto', { produto_id })` e mostre, no item, os avisos de licença (órgão e momento) e de antidumping que a função devolver.
4. `PassoQuantidades`: por item, as faixas de `quantidades` (ao menos uma, inteiras, crescentes e sem repetição) e o `preco_alvo`. Quando o item tem produto, mostre ao lado o `preco_nacional_brl` ("quanto pagamos hoje") e o `preco_alvo_usd` do cadastro.
5. `PassoCondicoes`: `titulo`, `descricao_md`, `empresa_id`, `incoterm_id`, `porto_embarque_id`, `destino_id`, `moeda_id`, `prazo_resposta`, `prazo_entrega_desejado`, `exige_amostra`, `exige_inspecao`, `condicao_pagamento_desejada` e `responsavel_id`. Consulte `feriado` entre hoje e o prazo de entrega, nos países dos portos escolhidos, e liste as paradas de fábrica do período.
6. `PassoFornecedores`: uma linha de `rfq_convite` por fornecedor, com `contato_id` (o principal, por padrão) e `canal`. Sugira fornecedores cujas `categorias` contenham a categoria do produto, na ordem de classe (fábrica confirmada, fábrica provável, indefinido, trading), sem os `bloqueado` e os `inativo`. `?fornecedor=<id>` e `?fornecedores=<ids>` na URL já entram marcados. `?produtos=<ids>` (vindo do simulador, E433) preenche os itens do primeiro passo. `?plano=<id>` (vindo do plano de importação, E441) preenche o item com o produto, a quantidade e a data de necessidade e, ao criar o rascunho, grava `rfq_id` e `status = 'em_cotacao'` em `plano_importacao`.
7. `PassoMensagem`: escolha um `modelo_mensagem` ativo com `finalidade = 'pedido_cotacao'`; chame `ia-redigir-mensagem` para preencher o modelo com os dados do pedido e redigir em inglês e em chinês; mostre os dois textos em campos editáveis. Sem IA, `preencherModelo.ts` troca cada `{{variavel}}` do modelo pelo valor do pedido, só no idioma do modelo.
8. `PassoRevisao`: o resumo de tudo e a lista do que falta. Sem `prazo_resposta`, sem item, sem faixa de quantidade ou sem convidado, o botão "Enviar" fica desabilitado, dizendo o motivo.
9. `useEnviarCotacao`, ao clicar "Enviar": chame uma vez `supabase.rpc('enviar_rfq', { rfq_id })`. A função cria um link por convidado, grava `link_publico_id`, passa os convites e o pedido a `enviado` e devolve os links uma única vez. Com cada token, monte o endereço `<origem do site>/publico/cotacao/<token>` e mostre, por fornecedor, a mensagem com o endereço e o botão "Copiar".
10. Quando a pessoa clicar "Mandei para o fornecedor", grave uma linha em `interacao_fornecedor` (`direcao = 'enviada'`, `canal`, `assunto`, `resumo`, `texto` sem o endereço do link, `entidade_tipo = 'rfq'` e o id). Escreva os testes do assistente e de `preencherModelo.ts`.

**Detalhes que não podem faltar**
- Regras do contrato: ao escolher o item, rodar o verificador e avisar de licença e antidumping; sugerir fornecedores pela categoria e pela classe; gerar a mensagem em inglês e chinês a partir do modelo.
- Especificação vaga é risco catalogado ("pedido por foto; a fábrica escolhe o mais barato"). Ajuda do campo `especificacao_md`: material, medidas, peso, cor (Pantone), acabamento e gravação (`pesquisa/06_riscos_conformidade_glossario.md`, seções 1 e 3).
- Padrões do passo de condições: incoterm marcado como `recomendado` em `incoterm` (FOB); moeda USD; `exige_amostra` e `exige_inspecao` verdadeiros; sugestão de pagamento "30% de sinal e 70% contra cópia do BL" (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 7).
- Com menos de três convidados, avise "O manual pede ao menos três fornecedores." O aviso não impede o envio. Convidado com classe trading ou sem diligência concluída leva um aviso na linha.
- O token do link é devolvido uma única vez e o banco guarda só o hash. Se a pessoa fechar a tela antes de copiar, o detalhe da cotação (E414) gera um link novo. O texto gravado na conversa vai sem o endereço, porque ele contém o token.
- O sistema não envia a mensagem: a pessoa copia e manda pelo canal dela. Mensagem a fornecedor não é exportação.
- O envio é da função: a tela não grava `status` de convite nem de pedido de cotação. `CX105` (sem convidado) mostra a mensagem dela.
- Item sem produto não tem NCM e não passa pelo verificador: mostre "Cadastre o produto para verificar licença e antidumping."

**Pronto quando**
- [ ] O assistente tem os seis passos do contrato, salva rascunho e continua pela URL.
- [ ] Escolher um produto com NCM mostra os avisos de licença e de antidumping devolvidos pela função.
- [ ] Faixas de quantidade repetidas ou fora de ordem são recusadas.
- [ ] `?plano=<id>` abre com o item preenchido e liga o plano ao pedido de cotação.
- [ ] As sugestões de fornecedor não trazem bloqueados nem inativos.
- [ ] Sem IA, a mensagem sai com as variáveis preenchidas no idioma do modelo.
- [ ] "Enviar" gera um link por convite e mostra a mensagem com o endereço.
- [ ] "Enviar" faz uma chamada só, a `enviar_rfq`, e os convites e o pedido aparecem como `enviado`.
- [ ] "Mandei para o fornecedor" grava a interação, e o texto gravado não contém o token (teste).
- [ ] Leitor, assistente e financeiro veem "sem permissão".

**Como verificar**
`npm run test -- src/features/cotacoes/__tests__/AssistenteCotacao.test.tsx src/features/cotacoes/__tests__/preencherModelo.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, crie a cotação "Mochila escolar", um item com faixas 500, 1000 e 3000, três fornecedores, envie e clique "Mandei para o fornecedor" nos três. Conferência: `select status from rfq where id = '<id>';` devolve `enviado`; `select status, enviado_em is not null from rfq_convite where rfq_id = '<id>';` mostra três linhas `enviado`; `select count(*) from interacao_fornecedor where entidade_id = '<id>';` devolve 3. Abra um dos endereços em janela anônima: a tela pública da E462 (ou a resposta da função `cotacao-publica`) reconhece o token.

**Não fazer**
- Não enviar e-mail nem WhatsApp ao fornecedor pelo sistema.
- Não guardar o token do link em tabela, em `localStorage` nem em log.
- Não construir o acompanhamento de convites nem o comparador (E414 e E415).
- Não criar a tela pública de resposta (E462).

### E414 — Criar o detalhe da cotação: convites e respostas
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E082, E083, E084, E086, E190, E192, E279, E284, E286, E314, E412, E413
- **Contrato:** tela `/cotacoes/:id`, componentes `ResumoCotacao`, `TabelaConvites`, `DigitarResposta` e `LerRespostaComIA` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `rfq`, `rfq_item`, `rfq_convite`, `cotacao_fornecedor` e `cotacao_fornecedor_item` (`plano/contrato/dados_05_sourcing.md`); funções `registrar_resposta_cotacao`, `criar_link_publico` e `revogar_link_publico` (`plano/contrato/dados_11_visoes_e_funcoes.md`); funções de borda `ia-redigir-mensagem`, `documento-extrair` e `cotacao-publica` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/cotacoes/CotacaoDetalhe.tsx`, `src/features/cotacoes/components/ResumoCotacao.tsx`, `src/features/cotacoes/components/TabelaConvites.tsx`, `src/features/cotacoes/components/DigitarResposta.tsx`, `src/features/cotacoes/components/LerRespostaComIA.tsx`, `src/features/cotacoes/hooks/useCotacao.ts`, `src/features/cotacoes/hooks/useConvites.ts`, `src/features/cotacoes/hooks/useRespostas.ts`, `src/features/cotacoes/hooks/useGravarResposta.ts`, `src/features/cotacoes/schemas/respostaCotacao.ts`, `src/features/cotacoes/lib/colarItensResposta.ts`, `src/features/cotacoes/__tests__/CotacaoDetalhe.test.tsx`

**O que fazer**
1. Monte a página: `ResumoCotacao` no topo e três abas na URL (`?aba=`): `convites` (padrão), `respostas` e `comparador` (esta mostra "em construção" até a E415).
2. `ResumoCotacao`: código, título, situação, prazo de resposta com os dias que faltam, responsável, condições (incoterm, porto, moeda, amostra, inspeção e pagamento desejado), as contagens de convites e respostas e os itens (descrição, especificação, faixas de quantidade e preço alvo).
3. `TabelaConvites`: fornecedor (link, com o selo da classe), contato, canal, situação (domínio `status_convite`), data de envio, lembretes enviados, último lembrete e motivo da recusa.
4. Ações do convite, para comprador, coordenador e administrador: "Gerar link novo" (revoga o anterior com `revogar_link_publico` e cria outro com `criar_link_publico('cotacao', <id do convite>, <dias até o prazo mais um>)`, mostrando a mensagem para copiar); "Enviar lembrete"; "Registrar recusa" (grava `status = 'recusou'` e `motivo_recusa`, obrigatório); "Marcar sem resposta" (só depois do prazo); "Acrescentar fornecedor" (cria outro `rfq_convite`, gera o link do mesmo jeito e grava `status = 'enviado'` e `enviado_em`); e "Prorrogar prazo" (muda `rfq.prazo_resposta` para uma data futura).
5. "Enviar lembrete": escolhe um `modelo_mensagem` com `finalidade = 'cobranca_resposta'`, redige com `ia-redigir-mensagem` (ou com `preencherModelo.ts` da E413, sem IA) e mostra o texto para copiar. Ao confirmar "enviei", soma 1 em `lembretes_enviados`, grava `ultimo_lembrete_em` e registra a `interacao_fornecedor`.
6. `DigitarResposta`, com o esquema `respostaCotacao.ts`. Cabeçalho da proposta: fornecedor (entre os convidados), `recebida_em`, `valida_ate`, `moeda_id`, `incoterm_id`, `porto_embarque_id`, `prazo_producao_dias`, `prazo_amostra_dias`, `condicao_pagamento`, `pct_sinal`, `custo_molde`, `custo_amostra`, `amostra_reembolsavel`, `garantia_md`, `observacao_md` e o anexo da proposta.
7. Itens da proposta: uma linha para cada item do pedido e cada faixa de quantidade, com `preco_unitario` (obrigatório), `moq`, `material_ofertado`, `unidades_por_caixa`, as três medidas da caixa, `caixa_peso_bruto_kg` e `desvio_especificacao_md`. O atalho "Colar itens" usa `colarItensResposta.ts` para ler linhas coladas de uma planilha, na ordem: quantidade, preço, pedido mínimo, unidades por caixa, comprimento, largura, altura e peso.
8. `useGravarResposta` chama `supabase.rpc('registrar_resposta_cotacao', { dados })`, com o cabeçalho, os itens e `origem_resposta` igual a `digitada`, `importada` (quando veio do atalho de colar) ou `lida_por_ia`. A função grava proposta e itens em uma transação e atualiza o convite e o pedido de cotação. Se o fornecedor já respondeu, ela atualiza a mesma proposta.
9. `LerRespostaComIA`: envia o PDF da proposta e chama `documento-extrair` com `{ anexo_id, documento_tipo_codigo: 'PI' }`, que devolve `dados_extraidos` sem gravar (E279). Os campos lidos preenchem o `DigitarResposta`, com a confiança ao lado de cada um, para a pessoa revisar e salvar. Sem IA configurada, o botão fica desabilitado com "IA não configurada"; `DOCUMENTO_SEM_TEXTO` mostra a mensagem da função e abre o formulário vazio.
10. Aba `respostas`: uma linha por proposta, com fornecedor, recebida em, validade (com o selo "vencida"), situação (domínio `status_cotacao`), origem da resposta e anexo. Recarregue a lista a cada 60 segundos, para aparecerem as respostas que chegam pelo link público. Escreva o teste da página.

**Detalhes que não podem faltar**
- Resposta que chega pelo link público é gravada pela função `cotacao-publica` (E286), com `origem_resposta = 'link_publico'`. Ela aparece em leitura; quem corrige é o fornecedor, pelo link, até o prazo, ou a pessoa, por "Digitar resposta".
- Há uma proposta por fornecedor em cada pedido: resposta corrigida atualiza a mesma até o prazo. Avise antes de salvar: "Este fornecedor já respondeu. Salvar substitui os valores." Depois do prazo a função recusa com `CX106`; mostre a mensagem e a ação "Prorrogar prazo".
- `desvio_especificacao_md` é o campo que pega "preço bom com especificação trocada", risco da etapa de cotação do manual. A linha com desvio aparece destacada.
- O prazo com lembrete é ideia copiada de plataformas de pedido (`plano/01_ANALISE_DOS_SISTEMAS.md`, seção 5, SourceDay e Anvyl).
- Gravação que falha não deixa proposta sem itens: mostre o erro e mantenha o formulário preenchido.
- Papéis: todos leem (G09). Agem comprador, coordenador e administrador.
- A IA nunca grava direto: o que ela lê vira formulário preenchido, e só a pessoa salva (decisão DEC-13).
- Estados por aba: sem convite, "Nenhum fornecedor convidado."; sem resposta, "Nenhuma resposta ainda.", com os botões "Digitar resposta" e "Ler resposta com IA".

**Pronto quando**
- [ ] A página mostra o resumo e as três abas, com a aba na URL.
- [ ] "Enviar lembrete" soma 1 em `lembretes_enviados` e registra a interação.
- [ ] "Registrar recusa" sem motivo é recusado.
- [ ] Digitar uma resposta grava a proposta, os itens e muda o convite para `respondido`.
- [ ] Digitar de novo a resposta do mesmo fornecedor atualiza a proposta, sem criar outra linha.
- [ ] Depois do prazo, a recusa `CX106` aparece com a ação "Prorrogar prazo".
- [ ] "Colar itens" lê três linhas coladas e preenche três faixas.
- [ ] Sem IA, `LerRespostaComIA` fica desabilitado com o texto certo.

**Como verificar**
`npm run test -- src/features/cotacoes/__tests__/CotacaoDetalhe.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: na cotação da E413, digite as respostas de três fornecedores, cada uma com preço nas três faixas, e uma delas com desvio de especificação. Conferência: `select count(*) from cotacao_fornecedor where rfq_id = '<id>';` devolve 3; `select count(*) from cotacao_fornecedor_item i join cotacao_fornecedor c on c.id = i.cotacao_id where c.rfq_id = '<id>';` devolve 9; `select status from rfq where id = '<id>';` devolve `em_resposta`.

**Não fazer**
- Não construir o comparador nem a escolha da vencedora (E415).
- Não editar resposta que chegou pelo link público.
- Não gravar o que a IA leu sem a revisão da pessoa.

### E415 — Completar o detalhe da cotação: comparador e decisão
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E033, E042, E047, E084, E109, E190, E196, E234, E352, E414
- **Contrato:** componente `ComparadorCotacoes` e as ações "simular custo de cada proposta", "marcar finalistas", "escolher vencedora com justificativa" e "abrir processo" da tela `/cotacoes/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visão `vw_cotacao_comparativo` e funções `pontuar_cotacoes` e `escolher_cotacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `calcular-custo` (`plano/contrato/integracoes.md`); entradas e saída do motor (`plano/contrato/motor_de_custo.md`, seções 2 e 4)
- **Arquivos:** `src/features/cotacoes/components/ComparadorCotacoes.tsx`, `src/features/cotacoes/components/comparador/Premissas.tsx`, `src/features/cotacoes/components/comparador/DialogoEscolherVencedora.tsx`, `src/features/cotacoes/hooks/useComparativo.ts`, `src/features/cotacoes/hooks/useSimularPropostas.ts`, `src/features/cotacoes/lib/montarCenarioDaProposta.ts`, `src/features/cotacoes/lib/ordenarPropostas.ts`, `src/features/cotacoes/schemas/premissas.ts`, `src/features/cotacoes/__tests__/ComparadorCotacoes.test.tsx`, `src/features/cotacoes/__tests__/montarCenarioDaProposta.test.ts`, `src/features/cotacoes/__tests__/ordenarPropostas.test.ts`

**O que fazer**
1. Crie `useComparativo(rfqId)`: lê `vw_cotacao_comparativo` (uma linha por fornecedor e item, com preço por faixa, pedido mínimo, prazo, embalagem, custo nacionalizado por unidade, classe e auditoria). Há uma proposta por fornecedor.
2. Crie `Premissas` e o esquema `premissas.ts`: as premissas valem para todas as propostas e ficam na URL. São: `modalidade` (padrão `direta`), `uf_desembaraco` e `uf_destino` (padrão: a chave `estado_sede` de `configuracao_sistema`), `modal` (padrão `maritimo_fcl`), `data_referencia` (padrão: a data prevista do registro da declaração, que é hoje mais o maior prazo de produção das propostas, mais o trânsito típico de `rota_logistica` entre o porto de embarque e o destino, mais o `sla_dias` da etapa `despacho`; sem rota cadastrada, a pessoa informa os dias), a taxa de câmbio de cada moeda cotada (padrão: `taxa_venda` mais recente de `cotacao_moeda`), `frete` (o frete real, total, em dólar, obrigatório também para proposta CIF ou CFR), `seguro` (opcional) e `despesas_destino_brl` (opcional).
3. Crie `montarCenarioDaProposta.ts`, função pura que devolve o corpo de `calcular-custo` para uma proposta e uma faixa de quantidade, no formato de `supabase/functions/calcular-custo/schema.ts` (E234). Item: NCM do produto do item, quantidade da faixa, `preco_unitario` da proposta, caixas = quantidade ÷ `unidades_por_caixa`, arredondado para cima, `cbm` = caixas × comprimento × largura × altura ÷ 1.000.000, peso bruto = caixas × `caixa_peso_bruto_kg`, peso líquido = quantidade × `peso_unit_g` do produto ÷ 1.000 e, quando houver, `preco_nacional_ref_brl` com o `preco_nacional_brl` do produto. Frete: sempre o da premissa; quando o incoterm da proposta tem `frete_por_conta = 'vendedor'`, vai com `preco_inclui_frete` verdadeiro, para não somar de novo e o AFRMM incidir sobre ele. Seguro: com `seguro_por_conta = 'vendedor'`, vai com `preco_inclui_seguro` verdadeiro. Cada valor leva a sua moeda, e `taxas_cambio` traz a taxa de cada moeda usada. O porto de embarque da proposta vai como origem, para a função achar o antidumping do país. Despesas: `custo_molde` e `custo_amostra` (esta, só quando não for reembolsável), na moeda da proposta, rateadas por quantidade, mais `despesas_destino_brl`.
4. Crie `useSimularPropostas`: para cada proposta e cada faixa, chama `supabase.functions.invoke('calcular-custo', { body })`, uma de cada vez, com barra de progresso. De cada resposta, guarda na memória da tela `itens[].custo_unitario`, `itens[].custo_unitario_liquido`, `totais.fator_nacionalizacao`, `itens[].economia_pct` e `avisos`, e grava `itens[].custo_unitario` em `cotacao_fornecedor_item.custo_nacionalizado_unit_brl` da linha da proposta, do item e da faixa.
5. Crie `ordenarPropostas.ts`, função pura: ordena as propostas pelo custo nacionalizado por unidade da faixa escolhida, do menor para o maior; proposta sem custo vai para o fim, na ordem do preço, com a marca "simule o custo".
6. Monte `ComparadorCotacoes` na aba `comparador`: seletor de item e de faixa de quantidade; uma coluna por fornecedor, na ordem de `ordenarPropostas`; e as linhas do contrato: preço por faixa, pedido mínimo, prazo (produção e amostra), pagamento (condição e sinal), molde, amostra (custo e se é reembolsável), embalagem (unidades por caixa, medidas, peso e volume da caixa), classe, auditoria, custo nacionalizado por unidade (com o custo líquido, o fator de nacionalização e a economia contra o preço nacional) e desvios de especificação.
7. Em cada coluna, mostre os avisos: proposta vencida (`valida_ate` no passado); classe trading ou indefinida; sem auditoria; desvio de especificação; incoterm diferente do pedido; item sem NCM ("defina o produto do item para simular"); e os `avisos` devolvidos pelo cálculo (licença, antidumping, regime tributário diferente do atual).
8. "Pontuar": cinco controles de peso (custo, prazo, pedido mínimo, classe e desvios) e a chamada `supabase.rpc('pontuar_cotacoes', { rfq_id, pesos })`, com as chaves `custo`, `prazo`, `pedido_minimo`, `classe` e `desvio`; proposta sem custo nacionalizado fica sem nota; mostre a `pontuacao` de cada proposta em uma linha própria. "Marcar finalista" alterna `cotacao_fornecedor.status` entre `finalista` e `em_analise`. Ao abrir o comparador pela primeira vez com proposta, grave `rfq.status = 'em_comparacao'`.
9. `DialogoEscolherVencedora`: escolhe a proposta e exige a justificativa, com 20 caracteres ou mais. Chama `supabase.rpc('escolher_cotacao', { cotacao_id, justificativa })`, que aprova a vencedora, rejeita as demais e conclui o pedido de cotação em uma transação.
10. Depois da escolha, mostre o botão "Abrir processo", que leva a `/processos/novo?cotacao=<id da cotação vencedora>` (caminho por cotação, E352), e "Pedir amostra", que leva a `/amostras?nova=1&cotacao=<id>`. Escreva os três testes.

**Detalhes que não podem faltar**
- Objetivo do contrato: comparar as respostas pelo custo final, não só pelo preço. A ordem das colunas é sempre a do custo nacionalizado por unidade; não existe opção de ordenar por preço.
- Caso de teste de `ordenarPropostas` e de `montarCenarioDaProposta`, com valores de teste: fornecedor A cota US$ 1,82 por unidade com molde de US$ 500; fornecedor B cota US$ 1,90 sem molde; faixa de 1.000 unidades. O molde rateado soma US$ 0,50 por unidade ao fornecedor A: o cenário de A leva a despesa de US$ 500, e, com custos de 14,20 e 11,70 devolvidos pelo cálculo simulado, B fica em primeiro, embora A tenha o menor preço.
- As premissas iguais para todos são o que torna a comparação justa. Mudou premissa ou chegou proposta nova: mostre "Custos calculados com outras premissas. Recalcule." e o botão "Recalcular".
- O cálculo é estimativa para decidir a compra; o valor devido é o da declaração registrada pelo despachante. Mostre o aviso do motor abaixo do comparador (`plano/contrato/motor_de_custo.md`, início). Ao lado do molde, escreva: "Confirme com o despachante se o molde compõe o valor aduaneiro."
- Sem embalagem na proposta, use a do cadastro do produto; sem nenhuma das duas, não envie peso nem volume: o motor rateia por valor e avisa. Mostre "sem embalagem informada". Se o NCM tem antidumping por quilo e falta o peso líquido, o motor recusa: mostre "informe o peso do produto para simular".
- Vencedora que não é a de menor custo nacionalizado: mostre "Não é a de menor custo nacionalizado. Explique o motivo na justificativa." Vencedora de fornecedor sem diligência concluída ou sem amostra aprovada: aviso na mesma tela. Os avisos não impedem; quem trava a saída da etapa de cotação é a lista de verificação do Kanban.
- Papéis: todos leem o comparador (G09). Simulam, pontuam, marcam finalista e escolhem vencedora comprador, coordenador e administrador.

**Pronto quando**
- [ ] "Simular custo" chama `calcular-custo` uma vez para cada proposta e faixa e grava `custo_nacionalizado_unit_brl`.
- [ ] As colunas ficam na ordem do custo nacionalizado por unidade; no caso de teste, B vem antes de A.
- [ ] Proposta sem custo fica no fim, com "simule o custo".
- [ ] As onze linhas do contrato aparecem no comparador.
- [ ] Proposta CIF leva o frete da premissa com `preco_inclui_frete` e `preco_inclui_seguro` verdadeiros; proposta CFR, só com o primeiro (teste).
- [ ] A data de referência nasce com a data prevista do registro, não com hoje.
- [ ] O molde entra no cenário como despesa rateada por quantidade (teste).
- [ ] "Escolher vencedora" sem justificativa é recusado; com justificativa, `escolher_cotacao` é chamada uma vez e a tela mostra a vencedora, as rejeitadas e o pedido de cotação concluído.
- [ ] Depois da escolha, "Abrir processo" leva a `/processos/novo` com a cotação.

**Como verificar**
`npm run test -- src/features/cotacoes/__tests__/ComparadorCotacoes.test.tsx src/features/cotacoes/__tests__/montarCenarioDaProposta.test.ts src/features/cotacoes/__tests__/ordenarPropostas.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: com `supabase functions serve` no ar, abra a cotação da E414, aba Comparador, preencha frete e câmbio, clique "Simular custo" e veja as colunas mudarem de ordem. Conferência: `select c.fornecedor_id, i.quantidade, i.preco_unitario, i.custo_nacionalizado_unit_brl from cotacao_fornecedor_item i join cotacao_fornecedor c on c.id = i.cotacao_id where c.rfq_id = '<id>' order by i.quantidade, i.custo_nacionalizado_unit_brl;` mostra o custo preenchido nas nove linhas, e a primeira de cada faixa é a primeira coluna da tela. Escolha a vencedora e confira `select status, cotacao_vencedora_id is not null, decisao_md from rfq where id = '<id>';` (`concluido`, verdadeiro e o texto).

**Não fazer**
- Não calcular tributo nem custo no navegador com regra própria: o número vem de `calcular-custo`.
- Não ordenar por preço.
- Não gravar `aprovada`, `rejeitada` nem `cotacao_vencedora_id` pela tela.
- Não abrir o processo por função daqui: o botão leva ao assistente da E352.
- Não construir o simulador completo nem o comparador de cenários de porto e estado (E431 a E436).

### E416 — Criar a lista e o detalhe de amostras
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E063, E085, E117, E308, E311, E312, E313, E314, E315
- **Contrato:** telas `/amostras` e `/amostras/:id`, componentes `QuadroAmostras`, `TabelaAmostras`, `DadosAmostra`, `RastreioCourier`, `AvaliacaoPorCriterio`, `ParecerAmostra` e `LocalDeGuarda` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `amostra` e domínios `tipo_amostra`, `status_amostra` e `resultado_avaliacao` (`plano/contrato/dados_05_sourcing.md`); coluna `pedido_exterior.amostra_de_ouro_id` (`plano/contrato/dados_06_processo.md`)
- **Arquivos:** `src/pages/amostras/Amostras.tsx`, `src/pages/amostras/AmostraDetalhe.tsx`, `src/features/amostras/components/QuadroAmostras.tsx`, `src/features/amostras/components/TabelaAmostras.tsx`, `src/features/amostras/components/DadosAmostra.tsx`, `src/features/amostras/components/RastreioCourier.tsx`, `src/features/amostras/components/AvaliacaoPorCriterio.tsx`, `src/features/amostras/components/ParecerAmostra.tsx`, `src/features/amostras/components/LocalDeGuarda.tsx`, `src/features/amostras/hooks/useAmostras.ts`, `src/features/amostras/hooks/useAmostra.ts`, `src/features/amostras/schemas/amostra.ts`, `src/locales/pt/amostras.json`, `src/features/amostras/__tests__/Amostras.test.tsx`, `src/features/amostras/__tests__/AmostraDetalhe.test.tsx`

**O que fazer**
1. `/amostras`: crie `useAmostras(filtros)` (paginação no servidor) e `TabelaAmostras`, com código, fornecedor, produto, tipo, quantidade, custo e frete com a moeda, courier, rastreio, datas (solicitada, enviada e recebida), situação e resultado. Filtros na URL: `status`, `tipo`, `fornecedor`, `resultado` e `q`.
2. Crie `QuadroAmostras`: uma coluna para cada situação do domínio `status_amostra`, menos `cancelada`, com cartões (código, fornecedor, produto, tipo e dias na situação). O cartão tem o menu "Mover para", com as outras situações; a alternância entre quadro e tabela fica na URL em `visao`.
3. Diálogo "Nova amostra", com o esquema `amostra.ts`: `fornecedor_id` e `tipo` obrigatórios; `produto_id`, `rfq_id`, `cotacao_id`, `processo_id`, `quantidade` (padrão 1), `custo`, `custo_frete`, `moeda_id`, `reembolsavel`, `courier_parceiro_id` (parceiros do tipo `courier`) e `solicitada_em` (padrão hoje). Com `?nova=1&cotacao=<id>`, abre preenchido com o fornecedor, a cotação e o pedido de cotação.
4. `/amostras/:id`, `DadosAmostra`: todos os campos acima, mais `valor_declarado_usd` e `tributos_pagos_brl`, com edição, e os links para o fornecedor, a cotação e o processo.
5. `RastreioCourier`: courier, `codigo_rastreio`, `enviada_em`, `recebida_em` e o link "Abrir o site do courier" (o `site` do parceiro). Os botões de situação seguem a ordem: enviada, em trânsito, retida na alfândega e recebida; "Marcar recebida" grava `recebida_em`.
6. `AvaliacaoPorCriterio`: lista de critérios com nota de 1 a 5, observação e fotos. Grava em `avaliacao` no formato `{ "<critério>": { "nota": 4, "observacao": "..." } }`. As fotos são anexos no bucket `fotos`, ligados à amostra, com o critério na descrição (envio da E314). A lista começa com material, medidas, peso, cor, acabamento, gravação, funcionamento e embalagem, e a pessoa pode tirar e acrescentar critério.
7. `ParecerAmostra`: escolhe o `resultado` (`aprovada`, `aprovada_com_ressalva` ou `reprovada`) e escreve `avaliacao_md`. Grava também `avaliada_por`, `avaliada_em` e `status = 'avaliada'`. Com `reprovada`, o texto é obrigatório e a tela oferece "Solicitar nova amostra", que abre o diálogo do item 3 com o mesmo fornecedor, produto e tipo.
8. `LocalDeGuarda`: `guardada_em` e `lacrada_e_assinada`. Quando o tipo é `amostra_de_ouro` e o resultado é `aprovada`, mostre o botão "Ligar ao pedido": escolhe um `pedido_exterior` do mesmo fornecedor e grava `pedido_exterior.amostra_de_ouro_id`.
9. No fim do detalhe, ponha os comentários e a linha de atividades da amostra (componentes da E315). "Cancelar amostra", para coordenador e administrador, grava `status = 'cancelada'` com o motivo, nas colunas de cancelamento da E085.
10. Escreva os dois testes.

**Detalhes que não podem faltar**
- Regras do contrato: amostra de ouro aprovada pode ser ligada ao pedido; reprovação pede o motivo e sugere nova amostra.
- Papéis (G09): todos leem; criam e editam comprador, coordenador, administrador e assistente; ligar ao pedido é de comprador, coordenador e administrador (o pedido é do grupo G14).
- "Ligar ao pedido" com `guardada_em` vazio mostra "Informe onde a amostra de ouro está guardada." e não grava. A amostra aprovada e guardada é item obrigatório da etapa de cotação (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2, etapa 2).
- Ajuda de `lacrada_e_assinada`, da pesquisa (`pesquisa/06_riscos_conformidade_glossario.md`, seção 2, fraudes): contra "amostra perfeita, lote ruim", a amostra de referência fica lacrada e assinada, e uma cópia vai com o inspetor.
- Os oito critérios iniciais saem da ficha técnica que a pesquisa pede no pedido (`pesquisa/06_riscos_conformidade_glossario.md`, seção 3). São ponto de partida, não lista fechada.
- Não há integração de rastreio de courier no contrato: a situação é mudada pela pessoa. Não monte endereço de rastreio a partir do código.
- A tela não registra marco do processo: os marcos `amostra_aprovada` e `amostra_pre_producao_aprovada` não são gravados daqui.
- Estados: vazio da lista = "Nenhuma amostra. Peça a primeira a partir de uma cotação."; amostra inexistente = "Amostra não encontrada."

**Pronto quando**
- [ ] A lista mostra tabela e quadro por situação, com os filtros na URL.
- [ ] "Nova amostra" sem fornecedor ou sem tipo é recusada; com `?nova=1&cotacao=<id>`, abre preenchida.
- [ ] A avaliação grava o objeto `avaliacao` com nota e observação por critério, e as fotos ficam ligadas à amostra.
- [ ] Reprovar sem texto é recusado; reprovar com texto oferece "Solicitar nova amostra".
- [ ] "Ligar ao pedido" só aparece para amostra de ouro aprovada e exige o local de guarda.
- [ ] O assistente consegue criar e avaliar amostra e não vê "Ligar ao pedido".
- [ ] Cancelar pede o motivo.

**Como verificar**
`npm run test -- src/features/amostras/__tests__/Amostras.test.tsx src/features/amostras/__tests__/AmostraDetalhe.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: crie uma amostra de ouro para o fornecedor vencedor da E415, marque recebida, avalie dois critérios com foto, aprove, informe o local e ligue a um pedido. Conferência: `select status, resultado, guardada_em, avaliacao from amostra order by created_at desc limit 1;` mostra `avaliada`, `aprovada`, o local e o objeto; `select amostra_de_ouro_id is not null from pedido_exterior where id = '<pedido>';` devolve verdadeiro.

**Não fazer**
- Não criar integração de rastreio de courier.
- Não mudar etapa nem marco do processo a partir da amostra.
- Não apagar amostra nem foto.

### E417 — Criar a lista e a agenda de inspeções
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E049, E063, E071, E088, E169, E308, E311, E312, E313
- **Contrato:** tela `/inspecoes`, componentes `AgendaInspecoes` e `TabelaInspecoes`, e a regra de agendamento da tela `/inspecoes/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `inspecao` e domínios `tipo_inspecao` e `status_inspecao` (`plano/contrato/dados_05_sourcing.md`); tabela `feriado` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `src/pages/inspecoes/Inspecoes.tsx`, `src/features/inspecoes/components/AgendaInspecoes.tsx`, `src/features/inspecoes/components/TabelaInspecoes.tsx`, `src/features/inspecoes/components/DialogoNovaInspecao.tsx`, `src/features/inspecoes/hooks/useInspecoes.ts`, `src/features/inspecoes/schemas/inspecao.ts`, `src/locales/pt/inspecoes.json`, `src/features/inspecoes/__tests__/Inspecoes.test.tsx`, `src/features/inspecoes/__tests__/inspecaoSchema.test.ts`

**O que fazer**
1. Crie `useInspecoes(filtros)`: lê `inspecao` com o fornecedor, o processo, o pedido e a inspetora (parceiro) embutidos, com paginação no servidor.
2. Crie `TabelaInspecoes`: código, tipo (domínio `tipo_inspecao`), fornecedor, processo e pedido (links), inspetora, data agendada, data realizada, local, situação (domínio `status_inspecao`), defeitos (críticos, maiores e menores) e "libera embarque". O código é link para `/inspecoes/:id`.
3. Filtros na URL: `status` (vários), `tipo`, `fornecedor`, `inspetora`, `de` e `ate`. Sem filtro de situação, esconda as `cancelada`.
4. Crie `AgendaInspecoes`: as inspeções com `data_agendada`, agrupadas por semana (esta semana, a próxima e as seguintes), com navegação por mês, e um grupo "a agendar" para as sem data. Em cada dia, mostre os feriados e as paradas de fábrica de `feriado` do país do fornecedor.
5. Ponha a alternância entre agenda e tabela, na URL em `visao` (padrão `agenda`).
6. Crie o esquema `inspecao.ts`, usado aqui e na E418: `fornecedor_id` e `tipo` obrigatórios; `processo_id`, `pedido_id`, `parceiro_id`, `data_agendada`, `local`, `aql_nivel_inspecao`, `aql_critico`, `aql_maior`, `aql_menor`, `tamanho_lote`, `pct_produzido`, `pct_embalado`, `excecao_agendamento_md`, `custo` e `moeda_id`.
7. No esquema, a regra de agendamento do contrato: para `tipo = 'pre_embarque'`, passar a situação para `agendada` exige `pct_produzido = 100` e `pct_embalado >= 80`; fora disso, exige `excecao_agendamento_md` ("motivo da exceção"), com 10 caracteres ou mais.
8. Crie `DialogoNovaInspecao`, para comprador, coordenador e administrador. O `local` começa com o `endereco_fabrica` do fornecedor (ou o `endereco`, se aquele estiver vazio). Os campos de amostragem começam com os padrões da tabela: nível II, crítico 0, maior 2,5 e menor 4,0. A inspetora é escolhida entre os parceiros do tipo `inspetora`.
9. Ao agendar com exceção, grave o motivo em `inspecao.excecao_agendamento_md`, na mesma gravação da inspeção, e mostre na tabela e na agenda o selo "agendada com exceção", com o motivo na dica. A atividade sai pelo gatilho da E169.
10. Escreva os testes da página e do esquema (os quatro casos da regra de agendamento).

**Detalhes que não podem faltar**
- A regra "produção concluída e ao menos 80% embalado" está no contrato da tela, no manual (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2, etapa 5) e na pesquisa (`pesquisa/06_riscos_conformidade_glossario.md`, seção 4, inspeção pré-embarque).
- Os quatro casos do teste do esquema: 100 e 80 passa; 100 e 79 pede o motivo; 90 e 100 pede o motivo; 100 e 79 com motivo passa.
- Os padrões de amostragem (nível II; crítico 0; maior 2,5; menor 4,0) são os da tabela `inspecao` e do manual, etapa 6. A pessoa muda se o contrato com o fornecedor disser outra coisa.
- O local padrão é o endereço de fábrica porque a troca de endereço na inspeção é sinal de subcontratação oculta (`pesquisa/06_riscos_conformidade_glossario.md`, seção 1, grupo D).
- Agendar em dia de feriado ou de parada de fábrica do país do fornecedor mostra o aviso "<nome do feriado>: a fábrica pode estar parada." O aviso não impede.
- Papéis (G09): todos leem; criam e agendam comprador, coordenador e administrador. O assistente não cria inspeção (ele edita só `inspecao_item`, na E418).
- Estados: vazio = "Nenhuma inspeção. Agende a inspeção pré-embarque quando a produção estiver concluída."; erro com "Tentar de novo".
- A tela não tem exportação e não apaga inspeção: cancelar é da E418.

**Pronto quando**
- [ ] A agenda agrupa por semana, mostra as sem data em "a agendar" e os feriados do país do fornecedor.
- [ ] A tabela pagina no servidor e os filtros ficam na URL.
- [ ] Nova inspeção nasce com nível II, 0, 2,5 e 4,0 e com o endereço de fábrica no local.
- [ ] Agendar pré-embarque com 100% produzido e 79% embalado, sem motivo, é recusado.
- [ ] Com motivo, a inspeção é agendada e o motivo fica em `excecao_agendamento_md`.
- [ ] O esquema passa nos quatro casos de teste.
- [ ] O assistente e o leitor não veem "Nova inspeção".

**Como verificar**
`npm run test -- src/features/inspecoes/__tests__/Inspecoes.test.tsx src/features/inspecoes/__tests__/inspecaoSchema.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, crie uma inspeção pré-embarque com 100% produzido e 60% embalado, tente agendar (recusa), informe o motivo e agende. Conferência: `select status, pct_produzido, pct_embalado, aql_nivel_inspecao, aql_maior, aql_menor, excecao_agendamento_md from inspecao order by created_at desc limit 1;` mostra `agendada`, 100, 60, `II`, 2.5, 4.0 e o motivo.

**Não fazer**
- Não construir a calculadora de amostragem, os critérios, a contagem de defeitos nem a decisão (E418).
- Não contratar nem avisar a inspetora pelo sistema.
- Não bloquear agendamento por feriado.

### E418 — Criar o detalhe da inspeção, com amostragem e decisão
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E088, E089, E171, E181, E182, E190, E195, E314, E378, E417
- **Contrato:** tela `/inspecoes/:id`, componentes `DadosInspecao`, `CalculadoraAQL`, `ListaCriterios`, `ContagemDefeitos`, `RelatorioAnexo` e `DecisaoDeEmbarque` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `inspecao` e `inspecao_item` (`plano/contrato/dados_05_sourcing.md`); funções `decidir_inspecao`, `tamanho_amostra_aql`, `validar_saida_etapa` e `liberar_pagamento`, e visão `vw_pagamento_agenda` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/inspecoes/InspecaoDetalhe.tsx`, `src/features/inspecoes/components/DadosInspecao.tsx`, `src/features/inspecoes/components/CalculadoraAQL.tsx`, `src/features/inspecoes/components/ListaCriterios.tsx`, `src/features/inspecoes/components/ContagemDefeitos.tsx`, `src/features/inspecoes/components/RelatorioAnexo.tsx`, `src/features/inspecoes/hooks/useInspecao.ts`, `src/features/inspecoes/hooks/useAmostragemAQL.ts`, `src/features/inspecoes/hooks/useTravasDaInspecao.ts`, `src/features/inspecoes/lib/resultadoPelaAmostragem.ts`, `src/features/inspecoes/__tests__/InspecaoDetalhe.test.tsx`, `src/features/inspecoes/__tests__/resultadoPelaAmostragem.test.ts`; reutilizar o `DecisaoDeEmbarque` criado na E378

**O que fazer**
1. `DadosInspecao`: os campos da inspeção com edição pelo esquema da E417 (tipo, fornecedor, processo, pedido, inspetora, datas, local, percentuais produzido e embalado, custo e moeda) e a barra de situação: a agendar, agendada, realizada, relatório recebido e o resultado. "Marcar realizada" grava `data_realizada`.
2. Crie `useAmostragemAQL(lote, nivel, aql)`: chama `supabase.rpc('tamanho_amostra_aql', { lote, nivel, aql })` e devolve a letra de código, o tamanho da amostra e os números de aceite e de rejeição.
3. Crie `CalculadoraAQL`, com as entradas e saídas do contrato: lote (`tamanho_lote`), nível (`aql_nivel_inspecao`) e os três limites (`aql_critico`, `aql_maior` e `aql_menor`). Chame a função uma vez para o limite maior e uma para o menor. Mostre a letra, o tamanho da amostra e, para cada classe de defeito, "aceita até <n>, rejeita com <n+1>". Para crítico com limite 0, não chame a função: aceite 0 e rejeição 1. O componente recebe os valores por props e devolve o resultado por `aoCalcular`, para a E440 reutilizar.
4. O botão "Aplicar à inspeção" grava `tamanho_amostra`, `aceite_maior` e `aceite_menor` na `inspecao`.
5. Crie `ListaCriterios`: as linhas de `inspecao_item`, na `ordem`, agrupadas por `grupo` (quantidade, embalagem, marcação, aparência, função, medidas e teste), com `criterio`, `especificado`, `encontrado`, `resultado` (domínio `resposta_checklist`), `gravidade` (crítico, maior ou menor) e foto (envio da E314). O botão "Acrescentar critérios padrão" cria uma linha por grupo, com o texto vindo de `src/locales/pt/inspecoes.json`.
6. Crie `ContagemDefeitos`: os três campos `defeitos_criticos`, `defeitos_maiores` e `defeitos_menores`, digitados do relatório, e `resultadoPelaAmostragem.ts`, função pura que devolve "reprova" quando há defeito crítico acima do aceite, ou maiores acima de `aceite_maior`, ou menores acima de `aceite_menor`, e "passa" nos demais casos. Mostre o resultado como "Pela amostragem: passa" ou "Pela amostragem: reprova, por <classe>".
7. Crie `RelatorioAnexo`: envio e visualização do relatório da inspetora (`relatorio_anexo_id`); ao anexar, a situação passa a `relatorio_recebido`.
8. Reutilize o `DecisaoDeEmbarque` da E378 (importe de onde ele está; não crie outro). Ele fica habilitado com o relatório anexado e oferece três decisões, com parecer obrigatório: liberar, liberar com ressalva e barrar. Chama `supabase.rpc('decidir_inspecao', { inspecao_id, decisao, parecer })`, com `liberar`, `liberar_com_ressalva` ou `barrar`; a função grava a situação, `libera_embarque`, `decidido_por` e `decidido_em`. Com ressalva ou barrando, a pessoa preenche antes `acao_corretiva_md`, gravado na inspeção. Em inspeção já reprovada, liberar com ressalva só aparece para coordenador, diretor e administrador.
9. Crie `useTravasDaInspecao`: com a situação `reprovada`, mostre no topo o aviso "Inspeção reprovada: o saldo e o embarque ficam travados até uma reinspeção aprovada ou a liberação com ressalva." Abaixo, liste o que o banco trava: os pagamentos do pedido ou do processo em `vw_pagamento_agenda` com a trava de inspeção, e o resultado de `supabase.rpc('validar_saida_etapa', { processo_id })`. A tela só mostra; quem trava é o banco.
10. Ponha o botão "Criar reinspeção" na inspeção reprovada: cria outra `inspecao` com `reinspecao_de_id`, o mesmo fornecedor, processo, pedido, tipo e limites, na situação `a_agendar`. "Cancelar inspeção", para coordenador e administrador, pede o motivo. Escreva os dois testes.

**Detalhes que não podem faltar**
- Regra do contrato: inspeção reprovada trava o pagamento do saldo e o avanço para embarque, até decisão registrada. As travas estão em `liberar_pagamento` (`INSPECAO_REPROVADA`) e em `validar_saida_etapa`. Barrar mantém as duas; liberar, com ou sem ressalva, destrava (E181). A tela não implementa trava própria nem destrava nada.
- Caso de conferência da calculadora, da pesquisa (`pesquisa/06_riscos_conformidade_glossario.md`, seção 4): lote de 4.000, nível II e limite 2,5 dão letra L, amostra de 200, aceite com até 10 defeitos maiores e rejeição com 11. Um defeito crítico reprova o lote.
- Os níveis oferecidos são os que a função aceita (leia a migração e o teste da E190); o padrão é II.
- "Pela amostragem" é leitura do relatório para ajudar a pessoa. A situação final é a que a função grava pela decisão. Se a pessoa liberar com a amostragem dizendo "reprova", o parecer precisa dizer por quê, e a tela avisa.
- Depois da reprovação, o manual pede retrabalho e nova inspeção antes de qualquer saldo (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2, etapa 6). Ajuda do botão "Criar reinspeção": "Pelo contrato usual, a reinspeção é paga pelo fornecedor."
- O alerta `INSPECAO_REPROVADA` (crítico) e o marco `inspecao_aprovada` são gravados pelo banco, não pela tela.
- Papéis (G09): todos leem; comprador, coordenador e administrador editam a inspeção e decidem; o assistente edita só os critérios (`inspecao_item`). Depois de reprovação, o comprador não libera: só coordenador, diretor ou administrador, com parecer (`CX072`). Decidir sem relatório devolve `CX071`.
- Textos dos critérios padrão, um por grupo: quantidade produzida e embalada confere com o pedido; embalagem unitária e de transporte conforme o pedido; marcação das caixas conforme o pedido; aparência, cor e acabamento conforme a amostra de ouro; funcionamento; medidas e peso conforme a ficha técnica; rótulo em português com país de origem e CNPJ do importador.

**Pronto quando**
- [ ] A calculadora devolve letra L, amostra 200, aceite 10 e rejeição 11 para lote 4.000, nível II e limite 2,5 (com a função da E190).
- [ ] "Aplicar à inspeção" grava `tamanho_amostra`, `aceite_maior` e `aceite_menor`.
- [ ] `resultadoPelaAmostragem` devolve "reprova" com 1 defeito crítico, com 11 maiores (aceite 10) e "passa" com 10 maiores (teste).
- [ ] A decisão só habilita com o relatório anexado, exige parecer e chama `decidir_inspecao`.
- [ ] Em inspeção reprovada, o comprador não vê "Liberar com ressalva"; o coordenador vê (teste).
- [ ] Com a situação `reprovada`, o aviso de trava aparece, com os pagamentos travados e os impedimentos da etapa.
- [ ] "Criar reinspeção" cria a inspeção nova com `reinspecao_de_id`.
- [ ] O assistente edita os critérios e não vê a decisão.
- [ ] A tela não chama `liberar_pagamento` nem grava em `pagamento_exterior`.

**Como verificar**
`npm run test -- src/features/inspecoes/__tests__/InspecaoDetalhe.test.tsx src/features/inspecoes/__tests__/resultadoPelaAmostragem.test.ts` verde; `npm run typecheck`; `npm run lint`. Conferência da função: `select tamanho_amostra_aql(4000, 'II', 2.5);` devolve letra L, amostra 200, aceite 10 e rejeição 11. Roteiro: em um processo da demonstração com saldo a pagar, abra a inspeção, calcule a amostragem, anexe um relatório, digite 12 defeitos maiores e escolha "Barrar", com parecer e ação corretiva. Abra `/financeiro/pagamentos` (ou consulte `vw_pagamento_agenda`): o saldo aparece com a trava de inspeção reprovada. No Kanban, tentar mover o processo para a etapa de embarque lista a inspeção como impedimento.

**Não fazer**
- Não criar segundo `DecisaoDeEmbarque`: use o da E378.
- Não travar nem destravar pagamento ou etapa pela tela.
- Não gravar `status`, `libera_embarque`, `decidido_por` nem `decidido_em` por `update`.
- Não calcular a tabela de amostragem no navegador: é da função `tamanho_amostra_aql`.
- Não criar a tela `/ferramentas/aql` (E440).

### E419 — Criar a tela de mensagens para fornecedor
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E086, E087, E219, E284, E308, E312, E313, E413
- **Contrato:** tela `/mensagens`, componentes `ListaModelos`, `EditorMensagem`, `PreviaDoisIdiomas` e `CopiarOuEnviar` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `modelo_mensagem` e `interacao_fornecedor` e domínio `finalidade_mensagem` (`plano/contrato/dados_05_sourcing.md`); função de borda `ia-redigir-mensagem` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/mensagens/Mensagens.tsx`, `src/features/fornecedores/components/mensagens/ListaModelos.tsx`, `src/features/fornecedores/components/mensagens/EditorMensagem.tsx`, `src/features/fornecedores/components/mensagens/PreviaDoisIdiomas.tsx`, `src/features/fornecedores/components/mensagens/CopiarOuEnviar.tsx`, `src/features/fornecedores/hooks/useModelosMensagem.ts`, `src/features/fornecedores/hooks/useRedigirMensagem.ts`, `src/features/fornecedores/hooks/useContextoMensagem.ts`, `src/features/fornecedores/schemas/modeloMensagem.ts`, `src/features/fornecedores/__tests__/Mensagens.test.tsx`

**O que fazer**
1. Confira em `src/routes/papeisPorRota.ts` que a rota só aceita `buyer`, `coordinator` e `admin`.
2. Crie `ListaModelos`: os `modelo_mensagem` ativos, agrupados pela `finalidade` (as doze do domínio `finalidade_mensagem`), com nome, idioma e a orientação (`orientacao_md`: quando usar e o que nunca dizer). Filtros na URL: `finalidade` e `idioma`.
3. Em `ListaModelos`, as ações "Novo modelo" e "Editar modelo", com o esquema `modeloMensagem.ts`: `codigo`, `nome`, `finalidade`, `idioma` (`en`, `zh`, `pt` ou `es`), `assunto`, `corpo` (com `{{variavel}}`), `variaveis`, `orientacao_md` e `ativo`. Toda `{{variavel}}` usada no corpo tem de estar em `variaveis`. Modelo não é apagado: é desativado.
4. Crie `useContextoMensagem`: lê da URL `fornecedor`, `contato`, `entidade_tipo`, `entidade_id` e `finalidade`, e busca os dados que preenchem as variáveis: nome do fornecedor e do contato e, conforme a entidade (`rfq`, `cotacao_fornecedor`, `pedido_exterior`, `processo_importacao` ou `amostra`), código, itens, quantidades e datas.
5. Crie `EditorMensagem`: assunto e corpo do modelo escolhido, com as variáveis em destaque. Variável sem valor fica marcada em amarelo, e a pessoa pode digitar o valor ou editar o texto livremente.
6. Crie `useRedigirMensagem` e `PreviaDoisIdiomas`: chama `ia-redigir-mensagem` com o modelo e o contexto e mostra o texto em inglês e em chinês, lado a lado, em campos editáveis. Sem IA, mostra só o idioma do modelo, preenchido por `preencherModelo.ts` (E413), com a nota "IA não configurada: só o idioma do modelo".
7. Crie `CopiarOuEnviar`: "Copiar" (um botão por idioma), "Abrir no e-mail" (link `mailto:` com o e-mail do contato, o assunto e o corpo) e "Marcar como enviada".
8. "Marcar como enviada" pede o canal (domínio `canal_contato`) e grava uma linha em `interacao_fornecedor`: `fornecedor_id`, `contato_id`, `canal`, `direcao = 'enviada'`, `assunto`, `resumo` (os 200 primeiros caracteres), `texto` (os idiomas enviados), `ocorrida_em`, `entidade_tipo`, `entidade_id`, `usuario_id` e, se a pessoa quiser, `proxima_acao` e `proxima_acao_em`.
9. Sem fornecedor escolhido, a tela deixa ler os modelos e redigir, mas "Marcar como enviada" fica desabilitado: "Escolha o fornecedor para registrar o envio."
10. Escreva o teste: variável sem valor, prévia com e sem IA e registro da interação.

**Detalhes que não podem faltar**
- Regra do contrato: a mensagem enviada vira registro em `interacao_fornecedor`. É a memória da negociação.
- O sistema não envia. A pessoa copia ou abre o próprio programa de e-mail; para WhatsApp, WeChat e conversa de plataforma, ela cola o texto. O envio automático a telefone estrangeiro não existe no ecossistema (`pesquisa/08_padroes_do_ecossistema.md`, seção 9.11, item 4).
- `entidade_tipo` na URL e em `interacao_fornecedor` é nome de tabela. Para chamar `ia-redigir-mensagem`, use os valores que o `schema.ts` dela aceita (E284).
- Tradução por IA é rascunho. Texto fixo acima da prévia: "Revise antes de enviar. Tradução feita por IA."
- Modelo da finalidade `confirmacao_dados_bancarios`: mostre, além da orientação do modelo, o aviso "Confirme a conta por um canal já conhecido. Nunca responda ao e-mail que pediu a mudança."
- Os modelos iniciais, em inglês e chinês, vêm da carga da E219.
- Papéis: comprador, coordenador e administrador usam e editam modelos (G09). Os outros papéis não entram na rota.
- A mensagem a fornecedor é documento destinado a terceiro: copiar não é exportação.
- Estados: sem modelo = "Nenhum modelo ativo. Crie o primeiro."; erro da IA = o texto do modelo preenchido sem IA e o aviso do erro.

**Pronto quando**
- [ ] Os modelos aparecem agrupados pelas doze finalidades, com a orientação.
- [ ] Salvar modelo com `{{prazo}}` no corpo e sem `prazo` em `variaveis` é recusado.
- [ ] Com `?fornecedor=<id>&entidade_tipo=...&entidade_id=<id>`, as variáveis vêm preenchidas.
- [ ] Com IA, a prévia mostra inglês e chinês; sem IA, só o idioma do modelo, com a nota.
- [ ] "Marcar como enviada" grava a interação com a direção `enviada`, o canal e a entidade.
- [ ] Leitor, assistente e financeiro veem "sem permissão".

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/Mensagens.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: no perfil de um fornecedor, clique "Gerar mensagem", escolha o modelo de cobrança de resposta, revise, copie e marque como enviada por e-mail. Conferência: `select canal, direcao, assunto, entidade_tipo from interacao_fornecedor where fornecedor_id = '<id>' order by ocorrida_em desc limit 1;` mostra a linha; a aba Conversas do perfil (E408) lista a mensagem.

**Não fazer**
- Não enviar mensagem pelo servidor nem chamar `notificacoes-enviar` do navegador.
- Não montar link de WhatsApp para número estrangeiro.
- Não apagar modelo.

### E420 — Criar a tela de contratos
- **Fase:** F24 · **Tipo:** tela
- **Depende de:** E090, E117, E160, E308, E311, E312, E313, E314
- **Contrato:** tela `/contratos`, componentes `TabelaContratos` e `ModelosDeClausula` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `contrato_fornecedor` e domínio `tipo_contrato_fornecedor` (`plano/contrato/dados_05_sourcing.md`); tabela `conhecimento_artigo` com a categoria `modelo_de_documento` (`plano/contrato/dados_10_conhecimento_riscos.md`)
- **Arquivos:** `src/pages/contratos/Contratos.tsx`, `src/features/fornecedores/components/contratos/TabelaContratos.tsx`, `src/features/fornecedores/components/contratos/ModelosDeClausula.tsx`, `src/features/fornecedores/components/contratos/FormularioContrato.tsx`, `src/features/fornecedores/hooks/useContratos.ts`, `src/features/fornecedores/schemas/contrato.ts`, `src/features/fornecedores/__tests__/Contratos.test.tsx`

**O que fazer**
1. Confira em `src/routes/papeisPorRota.ts` que a rota aceita `buyer`, `coordinator`, `diretor` e `admin`.
2. Crie `useContratos(filtros)`: lê `contrato_fornecedor` com o fornecedor embutido, com paginação no servidor.
3. Crie `TabelaContratos`: fornecedor (link), tipo (domínio `tipo_contrato_fornecedor`), número, título, assinado em, fim da vigência, idiomas, lei aplicável, foro, carimbo da empresa e arquivo. Filtros na URL: `fornecedor`, `tipo`, `vigencia` (`vigente`, `vencido` ou `todos`) e `carimbo` (`sim` ou `nao`).
4. Na coluna de vigência, mostre "vence em <n> dias" nos 30 dias antes do fim e "vencido" depois. Na coluna de carimbo, o contrato sem carimbo mostra o selo "sem carimbo".
5. Crie `FormularioContrato` com o esquema `contrato.ts`, para comprador, coordenador e administrador: `fornecedor_id`, `tipo` e `titulo` obrigatórios; `numero`, `assinado_em`, `vigencia_fim`, `idiomas`, `lei_aplicavel`, `foro`, `multa_atraso_pct_dia`, `multa_atraso_teto_pct`, `tolerancia_quantidade_pct`, `garantia_meses`, `clausulas_md` (campo de markdown da E312), `tem_carimbo_empresa`, `assinado_por` e o arquivo (envio da E314).
6. Crie `ModelosDeClausula`, ao lado do campo `clausulas_md`: lista os `conhecimento_artigo` publicados com `categoria = 'modelo_de_documento'`, com título e resumo. "Inserir" acrescenta o `corpo_md` do artigo ao fim de `clausulas_md`; a pessoa edita depois.
7. Abaixo de `ModelosDeClausula`, mostre a lista fixa "O que o pedido ou contrato precisa conter", com os itens da pesquisa, em `src/locales/pt/fornecedores.json`.
8. No detalhe do contrato (linha aberta), liste os pedidos ligados: `pedido_exterior` com `contrato_id` igual ao contrato, com link para `/pedidos/:id`.
9. "Cancelar contrato", para coordenador e administrador, pede o motivo e usa as colunas de cancelamento que a E090 criou.
10. Escreva o teste: papéis, selo "sem carimbo", inserção de cláusula e validação do formulário.

**Detalhes que não podem faltar**
- Papéis: comprador, coordenador e administrador criam e editam (G07); o diretor entra na rota e só lê; financeiro, assistente e leitor não entram.
- O contrato não tem tabela para modelos de cláusula. A etapa usa os artigos da categoria `modelo_de_documento`, que coordenador e administrador cadastram no manual (E442). Vazio de `ModelosDeClausula`: "Nenhum modelo de cláusula cadastrado. Cadastre no Manual, na categoria Modelo de documento."
- Os itens da lista fixa do item 7 estão em `pesquisa/06_riscos_conformidade_glossario.md`, seção 3: partes com nome legal e código de registro; ficha técnica por item; tolerâncias; amostra de referência identificada; embalagem, marcações e palete; quantidade e tolerância; preço, moeda, incoterm e local; prazo e multa por dia de atraso; direito de inspeção, amostragem e reinspeção paga pelo fornecedor; normas brasileiras e documentos exigidos; propriedade de moldes e artes; proibição de subcontratar; conta bancária única; garantia e reposição; confidencialidade; lei e foro; carimbo da empresa em todas as páginas.
- Ajuda do campo `tem_carimbo_empresa`: "Documento carimbado vincula a empresa chinesa. Contrato só em inglês e sem carimbo é difícil de executar." Ajuda de `idiomas`: o padrão é `en`; a pesquisa recomenda contrato bilíngue (`pesquisa/06_riscos_conformidade_glossario.md`, seção 1, grupo B, "contrato inexequível").
- `multa_atraso_pct_dia` aceita três casas; `multa_atraso_teto_pct` e `tolerancia_quantidade_pct`, duas. Percentual negativo é recusado.
- O manual pede, na etapa de pedido, contrato ou pedido com carimbo da empresa do fornecedor (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2, etapa 3). O vínculo do contrato com o pedido é gravado nas telas de pedido (`pedido_exterior.contrato_id`), não aqui.
- Estados: vazio = "Nenhum contrato. Cadastre o primeiro."; a tela não tem exportação.

**Pronto quando**
- [ ] A tabela lista os contratos com tipo, vigência e carimbo, pagina no servidor e guarda os filtros na URL.
- [ ] Contrato sem carimbo mostra "sem carimbo"; contrato com vigência passada mostra "vencido".
- [ ] O formulário recusa contrato sem fornecedor, sem tipo ou sem título.
- [ ] "Inserir" acrescenta o texto do modelo ao fim de `clausulas_md`.
- [ ] O diretor abre a tela e não vê "Novo contrato".
- [ ] Financeiro, assistente e leitor veem "sem permissão".
- [ ] A lista "O que o pedido ou contrato precisa conter" está na tela.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/Contratos.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, cadastre um contrato do tipo `pedido_contrato` para um fornecedor, sem carimbo, com multa de 0,5% ao dia e teto de 10%. Conferência: `select tipo, titulo, tem_carimbo_empresa, multa_atraso_pct_dia, multa_atraso_teto_pct from contrato_fornecedor order by created_at desc limit 1;` mostra a linha; na tabela, o selo "sem carimbo" aparece.

**Não fazer**
- Não gerar contrato pronto por IA nem preencher cláusula sozinho.
- Não criar tabela nem tela nova para modelos de cláusula.
- Não apagar contrato.

### E421 — Criar o registro de conversas e o lembrete de próxima ação com o fornecedor
- **Fase:** F24 · **Tipo:** front
- **Depende de:** E086, E194, E312, E313, E403, E404, E408, E414, E419
- **Contrato:** aba `Conversas` e ação "registrar conversa" da tela `/fornecedores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `interacao_fornecedor`, com as colunas `compromisso_assumido`, `proxima_acao`, `proxima_acao_em` e `proxima_acao_feita_em`, e domínio `canal_contato` (`plano/contrato/dados_05_sourcing.md`)
- **Arquivos:** `src/features/fornecedores/components/conversas/FormularioConversa.tsx`, `src/features/fornecedores/components/conversas/ProximasAcoes.tsx`, `src/features/fornecedores/hooks/useRegistrarConversa.ts`, `src/features/fornecedores/hooks/useProximasAcoes.ts`, `src/features/fornecedores/schemas/conversa.ts`, `src/features/fornecedores/components/abas/Conversas.tsx` (alterar), `src/features/fornecedores/components/CabecalhoFornecedor.tsx` (alterar), `src/pages/fornecedores/Fornecedores.tsx` (alterar), `src/pages/cotacoes/CotacaoDetalhe.tsx` (alterar), `src/features/fornecedores/__tests__/Conversas.test.tsx`

**O que fazer**
1. Crie o esquema `conversa.ts`: `fornecedor_id`, `canal`, `direcao` (`enviada`, `recebida` ou `interna`) e `resumo` obrigatórios; `contato_id`, `assunto`, `texto`, `ocorrida_em` (padrão agora), `entidade_tipo` e `entidade_id`, `compromisso_assumido`, `proxima_acao` e `proxima_acao_em`. Regra: `proxima_acao_em` exige `proxima_acao`, e a data não pode ser passada.
2. Crie `FormularioConversa` e `useRegistrarConversa`: o formulário grava uma linha em `interacao_fornecedor`, com `usuario_id` do usuário. O contato vem dos contatos ativos do fornecedor. A entidade ligada é escolhida entre pedido de cotação, cotação, pedido, processo e amostra do próprio fornecedor (`rfq`, `cotacao_fornecedor`, `pedido_exterior`, `processo_importacao` e `amostra`).
3. Ligue o formulário nos três lugares: na aba `Conversas` do perfil (botão "Registrar conversa" e abertura por `?aba=conversas&nova=1`, que a E404 já aponta); no detalhe da cotação (E414), como ação de cada convite, já com o fornecedor e o pedido de cotação preenchidos; e em `ProximasAcoes`, ao concluir uma ação.
4. Crie `useProximasAcoes(filtros)`: lê `interacao_fornecedor` com `proxima_acao_em` preenchida e `proxima_acao_feita_em` nula, na ordem da data, com paginação no servidor. Filtros: `fornecedor`, `de_quem` (`minhas`, padrão, por `usuario_id`; ou `todas`) e `quando` (`vencidas`, `hoje`, `semana` ou `todas`).
5. Crie `ProximasAcoes`: lista em quatro grupos (vencidas, hoje, esta semana e depois), cada linha com fornecedor (link), ação, data, compromisso assumido e quem registrou.
6. Ação "Concluir" de cada linha: abre o `FormularioConversa` preenchido com o fornecedor, o contato e a entidade da conversa original, para registrar o que foi feito. Ao salvar, grava a conversa nova e, em seguida, `proxima_acao_feita_em` com agora na conversa original; `proxima_acao` e `proxima_acao_em` ficam como histórico.
7. Ação "Adiar": pede a nova data e o motivo; grava `proxima_acao_em` com a nova data e acrescenta o motivo ao fim de `proxima_acao`.
8. Mostre `ProximasAcoes` em dois lugares: na aba `Conversas`, filtrada pelo fornecedor, acima da lista de conversas; e no topo de `/fornecedores`, em um painel recolhível com o título "Próximas ações com fornecedores (<n> vencidas, <m> para hoje)".
9. No `CabecalhoFornecedor`, mostre a próxima ação mais antiga em aberto do fornecedor: "Próxima ação: <texto>, <data>", em destaque quando vencida.
10. Escreva o teste: validação do formulário, concluir (duas gravações, na ordem) e adiar.

**Detalhes que não podem faltar**
- A conversa registrada é a memória da negociação: `compromisso_assumido` guarda o que o fornecedor prometeu, com a data em que prometeu. Ajuda do campo: "Escreva o que foi prometido e para quando. Exemplo: proforma revisada até sexta."
- Papéis (G09): comprador, coordenador, administrador e assistente registram conversa; os demais leem. O painel de `/fornecedores` só aparece para quem registra.
- O filtro `todas` em `de_quem` só aparece para coordenador e administrador.
- A ação está em aberto enquanto `proxima_acao_em` estiver preenchida e `proxima_acao_feita_em`, vazia.
- Ação vencida aparece também em `/pendencias`, por `vw_minhas_pendencias` (E194). Não há regra de alerta para ela: não crie notificação nem tarefa por conta própria.
- Na hora de combinar a próxima ação, mostre o fuso do contato escolhido ("agora são <hora> em <fuso>"), como na aba Contatos (E404).
- Conversa não é editada depois de salva, salvo `proxima_acao`, `proxima_acao_em` e `proxima_acao_feita_em` pelas ações "Concluir" e "Adiar". Conversa não é apagada.
- Estados de `ProximasAcoes`: vazio = "Nenhuma ação pendente com fornecedor."; erro com "Tentar de novo".

**Pronto quando**
- [ ] "Registrar conversa" grava a linha com canal, direção, resumo e, quando houver, entidade ligada.
- [ ] `proxima_acao_em` sem `proxima_acao`, ou com data passada, é recusado.
- [ ] A ação aparece em `ProximasAcoes`, no grupo certo.
- [ ] "Concluir" grava a conversa nova e `proxima_acao_feita_em` na original, nessa ordem, e a ação some da lista (teste).
- [ ] Ação vencida aparece em `/pendencias` de quem a registrou, e some depois de concluída.
- [ ] "Adiar" sem motivo é recusado.
- [ ] O cabeçalho do fornecedor mostra a próxima ação em aberto.
- [ ] O painel de `/fornecedores` mostra as contagens de vencidas e de hoje, e não aparece para leitor nem para financeiro.

**Como verificar**
`npm run test -- src/features/fornecedores/__tests__/Conversas.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: no perfil de um fornecedor, registre uma conversa recebida por e-mail com o compromisso "proforma revisada até sexta" e a próxima ação "cobrar proforma" para amanhã; abra `/fornecedores` e veja a ação no painel; conclua. Conferência: `select resumo, proxima_acao, proxima_acao_feita_em from interacao_fornecedor where fornecedor_id = '<id>' order by ocorrida_em;` mostra a primeira linha com a data de conclusão e a segunda com o que foi feito.

**Não fazer**
- Não criar notificação, alerta nem tarefa do kit para a próxima ação.
- Não registrar conversa automaticamente a partir de e-mail ou de aplicativo de mensagem.
- Não apagar nem reescrever conversa antiga.

## Anotações de quem escreveu a fase

Pontos ainda sem resposta no contrato. O executor relata na PR o que encontrar.

- E411: a coluna `Selos verificados` do arquivo real é uma contagem e `lista_sourcing_item.selos` é lista de nomes; a contagem fica fora.
- E415: o contrato não diz se `custo_nacionalizado_unit_brl` é o custo com todos os tributos ou o líquido dos recuperáveis (a etapa grava o custo com tributos e mostra o líquido ao lado). As premissas usadas no cálculo ficam na URL.
- E416: não há integração de rastreio de courier para o `RastreioCourier`.
- E420: não há tabela para os modelos de cláusula; a etapa usa `conhecimento_artigo` com a categoria `modelo_de_documento`.
