# F23 — Front: inteligência de mercado

Objetivo: construir as telas que respondem à pergunta que originou o projeto: quem são os exportadores estrangeiros de cada importador nacional acompanhado (XBZ, Asia Import, Stricker, 88 Brindes, Artfacas e HWJ), quanto vendem, o quê e desde quando. Antes desta fase precisam estar prontos: as tabelas da inteligência (E091–E108), as funções de nomes, consolidação e classe (E186–E189), as visões (E196), os conectores e a importação de arquivo (E241, E255–E262, E266), a exportação com exceção (E192, E289) e a fundação do front (E302–E323). No fim, as 14 rotas `/inteligencia/*` do contrato funcionam e mostram sempre os limites do dado. Para conferir a fase inteira: entre como comprador, cadastre a XBZ pelo CNPJ 01.863.445/0001-68, importe um arquivo de embarques, resolva os nomes na fila, abra o perfil do importador e confira a tabela de fornecedores com a contagem de cada fonte lado a lado; depois rode `npm run verificar`.

Contrato desta fase: `plano/contrato/telas_2_inteligencia_fornecedores.md` (seção Inteligência), `plano/contrato/telas_1_acesso_inicio_processos.md` (regras válidas para todas as telas, no início), `plano/contrato/dados_04_inteligencia.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/integracoes.md` e `plano/contrato/permissoes.md`.

Regras que valem para todas as etapas desta fase:

- **Página da rota.** A E308 já registrou todas as rotas com uma página provisória. Edite a página que existe (confira o caminho em `src/routes/AppRoutes.tsx`). Os caminhos `src/pages/...` citados nas etapas seguem o padrão `src/pages/<rota>/<Nome>.tsx` e valem só se a E308 não tiver usado outro.
- **Colunas das visões e parâmetros das funções.** O contrato descreve as visões por assunto. Os nomes exatos das colunas e dos parâmetros são os de `src/integrations/supabase/types.ts` (gerado). Não adivinhe nome: abra o arquivo.
- **Nome da fonte.** Comprador, financeiro, assistente e leitor não leem `fonte_dados` (grupo G12 de `permissoes.md`). O nome da fonte vem sempre de `vw_fonte_saude`, pelo hook `useFontesNomes` (E382).
- **Limites do dado.** Toda página de `/inteligencia/*` mostra o `AvisoDeCobertura` (E382) acima do conteúdo, menos `/inteligencia/fontes`.
- **Contagem por fonte.** Onde houver número por fonte (`relacao_comercial.contagem_por_fonte`, `cobertura_fonte.fornecedores_distintos`), mostre um número por fonte, lado a lado. O número principal (`qtd_embarques`, peso e valor) é o da fonte de `relacao_comercial.fonte_principal_id`: escreva o nome dela junto dele. Nunca some nem tire média entre fontes.
- **Exportar.** Desligado por padrão. O botão só existe quando `usuario_pode_exportar('<rota da tela>')` devolve verdadeiro, é sempre o `BotaoExportar` da E311, e a exportação sai pela função de borda `exportar-relatorio` (E289), que registra em `audit_logs`. Nenhum arquivo de dados é montado no navegador, salvo o das linhas com erro da E399, que o contrato pede.
- **Papéis.** Nome no plano e valor do enum `app_role`: administrador `admin`, diretor `diretor`, coordenador `coordinator`, comprador `buyer`, financeiro `finance`, assistente `assistente`, leitor `viewer`. A tela esconde o que o papel não pode; quem recusa é o banco.
- **Busca na URL.** O parâmetro da busca livre é `q`, o da `TabelaDados` (E311).
- **Nada é apagado.** Nenhuma tela desta fase tem botão de excluir.
- **Nomes.** Componentes usam os nomes do contrato. Hooks e utilitários não são itens de contrato; use os nomes dados nas etapas para manter o padrão.
- **Dados reais para teste.** `src/features/inteligencia/__fixtures__/estudo.ts` (E382) guarda números do estudo registrados em `HISTORICO.md`. Serve só para teste de componente; a carga no banco é da E499.

### E382 — Criar o aviso de cobertura e limites dos dados, usado em todas as telas de inteligência
- **Fase:** F23 · **Tipo:** front
- **Depende de:** E108, E196, E305, E306, E310, E320
- **Contrato:** componente `AvisoDeCobertura` da tela `/inteligencia` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `cobertura_fonte` (`plano/contrato/dados_04_inteligencia.md`); visão `vw_fonte_saude` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/features/inteligencia/components/AvisoDeCobertura.tsx`, `src/features/inteligencia/hooks/useFontesNomes.ts`, `src/features/inteligencia/hooks/useCoberturaFontes.ts`, `src/features/inteligencia/lib/contagemPorFonte.ts`, `src/features/inteligencia/__fixtures__/estudo.ts`, `src/locales/pt/inteligencia.json`, `src/features/inteligencia/__tests__/AvisoDeCobertura.test.tsx`, `src/features/inteligencia/__tests__/contagemPorFonte.test.ts`

**O que fazer**
1. Crie `useFontesNomes`: lê `vw_fonte_saude` e devolve dois mapas, `porId` e `porCodigo`, cada um com `{ id, codigo, nome, ativa }`. Tempo de cache: 10 minutos.
2. Crie `useCoberturaFontes({ importadorId })`: lê `cobertura_fonte` com `fonte_id, importador_id, periodo_inicio, periodo_fim, data_corte, registros, fornecedores_distintos, pct_com_valor, pct_com_exportador, pct_com_ncm8, cobre_aereo, calculada_em`. Com `importadorId`, filtra por ele. Sem `importadorId`, usa as linhas com `importador_id` nulo; se não houver nenhuma, lê todas e fica, por fonte, com a linha de maior `data_corte`.
3. Crie `contagemPorFonte.ts` com duas funções puras: `listarContagens(contagens, nomes)` recebe `{ <código da fonte>: número }` e devolve `[{ fonte, nome, valor }]` em ordem alfabética de nome; `fontesDivergem(lista)` devolve verdadeiro quando há dois valores diferentes. O arquivo não exporta função que some valores de fontes diferentes.
4. Crie `AvisoDeCobertura` com as props `importadorId?: string`, `variante?: 'completo' | 'compacto'` (padrão `completo`) e `limites?: Array<'aereo' | 'corte' | 'nome' | 'valor' | 'contagem'>` (padrão: os cinco). Uma linha por limite:
   - `aereo`: "Carga aérea fica fora: os nomes vêm do conhecimento de embarque marítimo." Se alguma fonte tiver `cobre_aereo = true`, troque por "Carga aérea só aparece em: <nomes das fontes>."
   - `corte`: uma frase por fonte, "<fonte>: dados até <data_corte>".
   - `nome`: "O nome do exportador pode ser de uma trading ou de um agente de carga, e não da fábrica."
   - `valor`: "O valor pode ser estimado pela fonte. <fonte>: <pct_com_valor>% dos registros têm valor."
   - `contagem`: só com `importadorId` e duas ou mais fontes com `fornecedores_distintos`: "Fornecedores distintos por fonte: <fonte A> <n> · <fonte B> <m>." Quando `fontesDivergem`, acrescente "As fontes divergem; os números não se somam."
5. Na variante `compacto`, mostre uma linha só ("Dados com limites: carga aérea fora, corte em <data mais antiga>, nome pode ser de trading") e um botão "ver detalhes" que abre o conteúdo completo em um `Popover`.
6. Grave os textos em `src/locales/pt/inteligencia.json`, nas chaves `aviso.aereo`, `aviso.aereoSoEm`, `aviso.corte`, `aviso.corteAusente`, `aviso.nome`, `aviso.valor`, `aviso.contagem`, `aviso.divergem`, `aviso.semDados` e `aviso.erro`.
7. Crie `__fixtures__/estudo.ts` com os dados reais de `HISTORICO.md` (seções "Qual sistema assinar" e "Mapa: fornecedor nacional, CNPJ e fornecedor estrangeiro"): os seis importadores com razão social e CNPJs; os cinco maiores fornecedores da XBZ no 52wmb, com corte em 01/11/2025 e 1.662 transações (Yiwu Higift 1.242 e 74,73%; Lishui Qingtian Action 252 e 15,16%; Baitaixing Supply Chain 42 e 2,53%; Yiwu City Defa Trading 41 e 2,47%; Yiwu Overflow Import and Export 14 e 0,84%); e as contagens de fornecedores da XBZ por fonte (52wmb 25, Tendata 19, Volza 13, Panjiva 3).
8. Troque o conteúdo da página provisória de `/inteligencia` por `<AvisoDeCobertura />`, só para ver o componente na tela (a E383 monta o resto).
9. Escreva os testes dos dois arquivos de `__tests__`.

**Detalhes que não podem faltar**
- O aviso pode ser recolhido para uma linha, mas não tem botão de fechar: o limite fica sempre à vista.
- Estados: carregando mostra o esqueleto de uma linha; vazio (nenhuma linha em `cobertura_fonte`) mostra os limites fixos (`aereo`, `nome`, `valor` sem percentual) e a frase `aviso.semDados` ("Ainda não há embarques importados."); erro mostra os mesmos limites fixos, a frase `aviso.erro` e o botão "Tentar de novo".
- `data_corte` nula: escreva "data de corte não informada". Nunca troque por hoje.
- `cobre_aereo` nulo vale como "não cobre".
- Percentual com uma casa decimal e data no formato dd/mm/aaaa, pelos formatadores da E320.
- Acessibilidade: `role="note"`, título "Limites destes dados"; o sentido não depende de cor.
- A origem de cada limite está em `plano/01_ANALISE_DOS_SISTEMAS.md`, seção 4, e em `pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 4: a estatística oficial não identifica empresa; o exportador é texto livre no conhecimento marítimo; no conhecimento master o consignatário é o agente de carga; o valor costuma ser estimado; a carga aérea corre em outro sistema.
- Todos os papéis leem `cobertura_fonte` (grupo G11) e `vw_fonte_saude`. O componente não grava nada.

**Pronto quando**
- [ ] `AvisoDeCobertura` aparece em `/inteligencia` com os cinco limites.
- [ ] Com o fixture da XBZ (52wmb 25 e Tendata 19), o aviso mostra "25" e "19" e a frase de divergência, e não mostra soma: o teste procura "44" e a palavra "total" dentro do aviso e não acha.
- [ ] Sem linha em `cobertura_fonte`, os três limites fixos aparecem com `aviso.semDados`.
- [ ] Com erro na leitura, os limites fixos continuam na tela, com "Tentar de novo".
- [ ] Não existe botão de fechar o aviso.
- [ ] O teste de `contagemPorFonte.ts` falha se alguém exportar do módulo uma função com `soma` ou `total` no nome.
- [ ] Nenhum texto do aviso está escrito no componente: todos vêm de `src/locales/pt/inteligencia.json`.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/AvisoDeCobertura.test.tsx src/features/inteligencia/__tests__/contagemPorFonte.test.ts` verde; `npm run typecheck` e `npm run lint` sem erro. Roteiro: `supabase db reset`, `npm run dev`, entre como leitor (usuário das sementes da E031) e abra `/inteligencia`: o aviso aparece com os limites fixos e a frase "Ainda não há embarques importados."; a aba de rede do navegador não mostra chamada a `fonte_dados`.

**Não fazer**
- Não ler `fonte_dados` direto: o papel comum não alcança (G12).
- Não criar `PainelCoberturaPorFonte` (E387) nem os selos `SeloTipoBL` e `SeloOrigemValor` (E390).
- Não gravar o fixture no banco: a carga real é da E499.

### E383 — Criar a visão geral da inteligência
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E095, E105, E196, E308, E309, E310, E321, E382
- **Contrato:** tela `/inteligencia` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visões `vw_importador_resumo` e `vw_fonte_saude` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `monitoramento_achado` e `cobertura_fonte` (`plano/contrato/dados_04_inteligencia.md`)
- **Arquivos:** `src/pages/inteligencia/Inteligencia.tsx`, `src/features/inteligencia/components/CartoesImportadores.tsx`, `src/features/inteligencia/components/ListaAchadosRecentes.tsx`, `src/features/inteligencia/components/FaixaSaudeFontes.tsx`, `src/features/inteligencia/hooks/useImportadoresResumo.ts`, `src/features/inteligencia/hooks/useAchadosRecentes.ts`, `src/features/inteligencia/hooks/useFontesSaude.ts`, `src/features/inteligencia/__tests__/Inteligencia.test.tsx`

**O que fazer**
1. Crie `useImportadoresResumo(filtros)`: lê `vw_importador_resumo` com paginação no servidor (12 por página), ordenado pelos embarques em 12 meses, do maior para o menor. Filtros: `papel` e `monitorado`.
2. Crie `CartoesImportadores`: um cartão por importador com nome comercial, papel (rótulo do domínio `papel_importador`), fornecedores conhecidos, embarques em 12 meses, último dado (data e "há N dias"), fontes (uma pastilha por fonte, com o nome de `useFontesNomes`) e o selo "N achados novos" quando houver achados não vistos. O cartão inteiro é link para `/inteligencia/importadores/:id`.
3. Crie `useAchadosRecentes()`: lê os 10 últimos `monitoramento_achado` por `detectado_em`, com os não vistos (`visto_em` nulo) primeiro.
4. Crie `ListaAchadosRecentes`: cada linha tem ícone e rótulo do `tipo` (domínio `tipo_achado`), `titulo`, nome do importador ou do fornecedor e a data. Clicar leva a `/inteligencia/monitoramentos?achado=<id>`.
5. Crie `useFontesSaude()` (lê `vw_fonte_saude`) e `FaixaSaudeFontes`: uma pastilha por fonte ativa, com o nome, a situação da última execução (rótulo do domínio `status_execucao`) e "há N horas".
6. Monte a página: título "Inteligência de mercado", `AvisoDeCobertura` sem `importadorId`, os cartões, a lista de achados ao lado (abaixo, em tela estreita) e a faixa de fontes no fim. Para comprador, coordenador e administrador, ponha os atalhos "Novo importador" (`/inteligencia/importadores?novo=1`) e "Importar arquivo" (`/inteligencia/importar`).
7. Cada bloco tem a própria consulta e o próprio limite de erro (E323): um bloco com erro não derruba os outros.
8. Escreva o teste da página com o fixture da E382.

**Detalhes que não podem faltar**
- Papéis: todos leem. Os atalhos só aparecem para quem edita (grupo G11).
- `FaixaSaudeFontes` por papel: coordenador e administrador veem também os erros nas últimas 24 horas e o consumo do mês contra o teto, e a pastilha é link para `/inteligencia/fontes?fonte=<id>`; quando o consumo alcança o teto, a pastilha mostra "teto atingido". Os demais papéis veem só nome e situação, sem link.
- Filtros na URL: `papel` e `monitorado` (padrão `sim`; `todos` mostra também os não monitorados).
- Vazio da página (nenhum importador): frase "Aqui aparecem os importadores nacionais que você acompanha e de quem eles compram lá fora." e, para quem edita, o botão "Cadastrar o primeiro importador".
- Vazio de achados: "Nenhum achado ainda. Os monitoramentos avisam quando aparece fornecedor novo, volume diferente ou NCM novo."
- A lista de achados não marca nada como visto: isso é da E396.
- "Último dado" antigo é mostrado sem julgamento; quem explica a data de corte é o aviso.
- O valor em 12 meses, se a visão trouxer, aparece com a nota "pode ser estimado"; importador sem valor mostra "sem valor", nunca zero.

**Pronto quando**
- [ ] A página mostra os quatro componentes do contrato: `CartoesImportadores`, `ListaAchadosRecentes`, `FaixaSaudeFontes` e `AvisoDeCobertura`.
- [ ] Com o fixture, o cartão da XBZ mostra os fornecedores conhecidos, os embarques em 12 meses e o último dado em 01/11/2025.
- [ ] Derrubando a consulta de `monitoramento_achado` no teste, os cartões e a faixa de fontes continuam na tela.
- [ ] Como leitor, não aparecem atalhos, e a faixa de fontes não mostra consumo nem link.
- [ ] O filtro `papel=concorrente` fica na URL e sobrevive a recarregar a página.
- [ ] A página não quebra em 360 px de largura.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Inteligencia.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: `npm run dev`; entre como comprador e abra `/inteligencia`. Com o banco das sementes (E031) e a demonstração (E220), aparecem os cartões da demonstração ou, se ela não trouxer importador, o estado vazio com o botão "Cadastrar o primeiro importador". Entre como leitor: o botão some. Entre como coordenador: a pastilha de uma fonte leva a `/inteligencia/fontes`.

**Não fazer**
- Não criar a lista completa nem o cadastro de importadores (E384).
- Não pôr contador da fila de nomes nem gráfico: a tela tem só os quatro componentes do contrato.
- Não ler `fonte_execucao` nem `fonte_consumo` aqui (E400 e E401).

### E384 — Criar a lista de importadores e o cadastro por CNPJ
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E095, E096, E196, E241, E308, E311, E312, E313, E382
- **Contrato:** tela `/inteligencia/importadores` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `importador_nacional` e `importador_cnpj` (`plano/contrato/dados_04_inteligencia.md`); visão `vw_importador_resumo`; função de borda `fonte-cnpj` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/inteligencia/importadores/Importadores.tsx`, `src/features/inteligencia/components/TabelaImportadores.tsx`, `src/features/inteligencia/components/DialogoNovoImportador.tsx`, `src/features/inteligencia/hooks/useImportadoresOpcoes.ts`, `src/features/inteligencia/hooks/useCriarImportador.ts`, `src/features/inteligencia/schemas/importador.ts`, `src/features/inteligencia/__tests__/Importadores.test.tsx`

**O que fazer**
1. Crie `TabelaImportadores` sobre a `TabelaDados` (E311), lendo `vw_importador_resumo` com paginação no servidor. Colunas: nome comercial (link para o perfil), razão social, papel, CNPJs (quantidade), fornecedores conhecidos, embarques em 12 meses, valor em 12 meses, último dado, fontes, achados novos e monitorado.
2. Filtros na URL: `q` (nome comercial ou razão social), `papel`, `monitorado`, `ordem` e `pagina`.
3. Na coluna monitorado, ponha uma chave que grava `importador_nacional.monitorado`; no menu da linha, "Definir papel", que grava `papel` com um dos cinco valores do domínio `papel_importador`. As duas ações só aparecem para comprador, coordenador e administrador.
4. Crie o esquema zod `importador.ts`: `cnpj` (14 caracteres, letras e números, dígito verificador conferido pelo campo CNPJ da E312), `nome_comercial` (obrigatório), `papel` (obrigatório), `monitorado` (padrão verdadeiro), `prioridade` (1 a 5, padrão 3), `site`, `segmento` e `observacao_md`.
5. Crie `DialogoNovoImportador` em três passos: (a) digitar o CNPJ, conferido como repetido ou não; (b) preencher nome comercial, papel e os demais campos e confirmar; (c) ver o que a consulta trouxe (razão social, nome fantasia, endereço, situação cadastral, filiais) e seguir para o perfil. A consulta vem depois da confirmação porque `fonte-cnpj` não tem modo sem gravação e pede o `importador_id`.
6. Crie `useCriarImportador`: confere em `importador_cnpj` se o CNPJ já existe; se não, insere `importador_nacional` (sem `codigo`, que o gatilho da E168 gera), insere em `importador_cnpj` a linha do CNPJ digitado (`importador_id`, `cnpj` e `tipo`: `matriz` quando as posições 9 a 12 são `0001`, senão `filial`) e chama `supabase.functions.invoke('fonte-cnpj', { body: { cnpj, destino: 'importador_cnpj', importador_id } })`, que completa a linha e acrescenta as filiais. Os tipos do corpo e da resposta são os de `supabase/functions/fonte-cnpj/schema.ts` (E241): importe, não redigite. Com a resposta, grave `importador_nacional.razao_social_principal` com `dados.razao_social`, se estiver vazia.
7. Depois de gravar, feche o diálogo, invalide `vw_importador_resumo` e vá para `/inteligencia/importadores/<id>?aba=apelidos`.
8. A página abre o diálogo sozinha quando a URL traz `?novo=1`.
9. Crie `useImportadoresOpcoes(termo)`: devolve `id`, `nome_comercial` e `razao_social_principal` para alimentar a caixa de busca dos seletores da E313. As etapas E389, E391, E393, E396 e E397 usam esse hook para escolher importador.
10. Escreva o teste: cadastro feliz, CNPJ repetido e consulta fora do ar.

**Detalhes que não podem faltar**
- CNPJ repetido (`importador_cnpj.cnpj` é único): não cria nada e mostra "Este CNPJ já está no importador <nome>", com link para o perfil.
- O CNPJ é texto de 14 caracteres e pode ter letra (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 1: o CNPJ alfanumérico existe desde julho de 2026). Não converta para número.
- Se `fonte-cnpj` falhar (os três provedores fora do ar ou CNPJ não encontrado), o importador e o CNPJ ficam gravados só com os dados digitados e a tela mostra "Cadastro criado sem os dados da Receita. Tente 'Atualizar cadastro' no perfil." Não desfaça a criação.
- Exemplo real para o teste: CNPJ 01.863.445/0001-68, razão social Liu Jiapei Presentes Ltda, nome comercial XBZ Brindes, papel `fornecedor_atual`; a filial 01.863.445/0002-49 entra como `filial`.
- A busca nas fontes de embarque é por razão social, não por nome comercial: por isso o cadastro termina na aba de apelidos.
- Estados da tabela: carregando, vazio ("Nenhum importador. Cadastre o primeiro por CNPJ."), erro e, nas ações, sem permissão.
- Mostre o `AvisoDeCobertura` na variante `compacto` acima da tabela.

**Pronto quando**
- [ ] A tabela lista os importadores com as colunas acima, pagina no servidor e guarda os filtros na URL.
- [ ] Cadastrar o CNPJ 01.863.445/0001-68 cria uma linha em `importador_nacional` e ao menos uma em `importador_cnpj`.
- [ ] Com `fonte-cnpj` fora do ar, o CNPJ digitado continua gravado em `importador_cnpj` e repetir o cadastro é recusado como duplicado.
- [ ] Repetir o mesmo CNPJ mostra a mensagem de duplicado e não cria linha.
- [ ] Como leitor, não aparecem "Novo importador", a chave de monitorado nem "Definir papel".
- [ ] `?novo=1` abre o diálogo.
- [ ] O diálogo funciona só pelo teclado e cada campo inválido mostra a mensagem em português.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Importadores.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: `supabase db reset`, `supabase functions serve`, `npm run dev`; como comprador, em `/inteligencia/importadores`, clique "Novo importador", digite 01863445000168, complete "XBZ Brindes" e "fornecedor atual" e confirme. Conferência no banco local: `select i.nome_comercial, c.cnpj, c.tipo from importador_nacional i join importador_cnpj c on c.importador_id = i.id;` devolve a XBZ com a matriz (e a filial, se o provedor a listar).

**Não fazer**
- Não preencher pela tela os dados da Receita em `importador_cnpj` (razão social, endereço, situação): a tela insere só o CNPJ e o tipo; o resto é da função `fonte-cnpj`.
- Não criar o perfil do importador (E385 a E387).
- Não criar ação de excluir ou de cancelar importador: a tela do contrato não tem.

### E385 — Criar o perfil do importador: cabeçalho, CNPJs e apelidos
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E095, E096, E097, E098, E241, E382, E384
- **Contrato:** tela `/inteligencia/importadores/:id`, componentes `CabecalhoImportador`, `ListaCNPJs` e `ListaApelidos` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `importador_nacional`, `importador_cnpj` e `importador_alias`; função `normalizar_nome_empresa` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função de borda `fonte-cnpj`
- **Arquivos:** `src/pages/inteligencia/importadores/ImportadorPerfil.tsx`, `src/features/inteligencia/components/CabecalhoImportador.tsx`, `src/features/inteligencia/components/ListaCNPJs.tsx`, `src/features/inteligencia/components/ListaApelidos.tsx`, `src/features/inteligencia/hooks/useImportador.ts`, `src/features/inteligencia/hooks/useImportadorCnpjs.ts`, `src/features/inteligencia/hooks/useImportadorApelidos.ts`, `src/features/inteligencia/__tests__/ImportadorPerfil.test.tsx`

**O que fazer**
1. Monte a página com esta ordem: `CabecalhoImportador`, `AvisoDeCobertura` com `importadorId`, e abas guardadas na URL em `?aba=`: `fornecedores` (padrão), `produtos-e-portos`, `homologacoes`, `cobertura`, `cnpjs` e `apelidos`. Nesta etapa, as quatro primeiras mostram o estado "em construção" da E310; a E386 e a E387 preenchem.
2. `CabecalhoImportador`: nome comercial, código, razão social principal, papel, grupo econômico, site (link), segmento, prioridade, chave de monitorado, observação em markdown e quatro indicadores da linha do importador em `vw_importador_resumo` (fornecedores conhecidos, embarques em 12 meses, valor em 12 meses, último dado), com a contagem de cada fonte lado a lado na dica, vinda de `cobertura_fonte`. Botão "Editar" abre o formulário com o esquema da E384.
3. `ListaCNPJs`: uma linha por `importador_cnpj` com CNPJ formatado, tipo (matriz, filial ou ligada), razão social, nome fantasia, cidade e UF, data de abertura, situação cadastral, CNAE, Radar (`radar_situacao`, `radar_modalidade`, `radar_consultado_em`), evidência do vínculo e data da última consulta.
4. Ações de `ListaCNPJs`: "Atualizar cadastro" (chama `fonte-cnpj` com `destino: 'importador_cnpj'`, o `importador_id` e `forcar: true`); "Registrar consulta do Radar" (abre em nova aba o endereço da consulta pública e mostra um formulário para digitar situação e modalidade, gravando `radar_consultado_em` com a data de hoje); "Ligar outro CNPJ" (diálogo com CNPJ, tipo `filial` ou `ligada` e `vinculo_evidencia`; a tela insere a linha em `importador_cnpj` com esses campos e chama `fonte-cnpj` para completar).
5. `ListaApelidos`: uma linha por `importador_alias` com nome bruto, nome normalizado, fonte e confirmado. Ações: "Adicionar apelido", "Confirmar" e a sugestão "Usar a razão social", que propõe a razão social e o nome fantasia de cada CNPJ que ainda não são apelido.
6. Ao adicionar apelido, peça `nome_normalizado` ao banco com `supabase.rpc('normalizar_nome_empresa', { nome })` e só então insira em `importador_alias`. Não normalize no navegador.
7. Antes de inserir, consulte `importador_alias` pelo `nome_normalizado`: se já for apelido de outro importador, avise "Este nome já é apelido de <outro>. Confirme antes de continuar."
8. Escreva o teste da página: cabeçalho, ligar CNPJ com evidência e adicionar apelido.

**Detalhes que não podem faltar**
- A consulta pública de habilitação tem captcha e não pode ser automatizada (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 3, item A12). O endereço a abrir é `https://portalunico.siscomex.gov.br/cint/#/habilitacao-situacao?perfil=publico`. Guarde esse endereço em `src/locales/pt/inteligencia.json` ou em constante nomeada, não solto no componente.
- Em "Ligar outro CNPJ", `vinculo_evidencia` é obrigatório quando o tipo é `ligada`: o usuário escreve por que o CNPJ é do grupo (mesmo endereço, mesmo telefone, mesmo sócio). O dono informou que a XBZ opera com vários CNPJs de sócios diferentes (`HISTORICO.md`, seção "Decisões e regras de trabalho"); sem evidência escrita, o vínculo não entra.
- `fonte-cnpj` nunca grava `ligada`. Se, depois da consulta, o `tipo` da linha tiver virado `matriz` ou `filial`, regrave `ligada`: o vínculo é decisão de pessoa.
- CNPJ que já é de outro importador: "Este CNPJ já está no importador <nome>", com link; nada é gravado.
- Apelido repetido para o mesmo importador (`UQ (nome_normalizado, importador_id)`): mensagem "Este apelido já existe para este importador."
- Apelido novo não religa embarques já importados. Mostre depois de gravar: "Os embarques já importados com este nome são ligados na fila de nomes", com link para `/inteligencia/deduplicacao?tipo=importador`.
- Exemplos reais: a XBZ aparece nas fontes como "LIU JIAPEI PRESENTES LTDA" e pelo nome fantasia "X.B.Z PRESENTES"; a HWJ tem a matriz 07.842.318/0001-69 e as filiais 0002-40 (Itajaí) e 0003-20 (Brás).
- `singu_fornecedor_id`, quando preenchido, aparece como "ligado ao cadastro do Singu", só leitura.
- Papéis: todos leem; editam comprador, coordenador e administrador (G11).
- Importador inexistente: estado vazio "Importador não encontrado", com link para a lista.

**Pronto quando**
- [ ] A página abre com cabeçalho, aviso de cobertura e as seis abas, e a aba fica na URL.
- [ ] "Ligar outro CNPJ" com tipo `ligada` e sem evidência é recusado com mensagem no campo.
- [ ] "Registrar consulta do Radar" grava `radar_situacao`, `radar_modalidade` e `radar_consultado_em`.
- [ ] Adicionar "LIU JIAPEI PRESENTES LTDA" grava o apelido com o `nome_normalizado` devolvido pelo banco.
- [ ] Repetir o apelido mostra a mensagem de duplicado.
- [ ] Como leitor, nenhuma ação de edição aparece.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/ImportadorPerfil.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: com a XBZ da E384 cadastrada, abra o perfil, aba Apelidos, clique "Usar a razão social" e confirme. Conferência: `select nome_bruto, nome_normalizado, confirmado from importador_alias;` mostra a linha, com o nome normalizado em maiúsculas, sem acento e sem "LTDA".

**Não fazer**
- Não criar a tabela de fornecedores, a série mensal, os NCMs e os portos (E386).
- Não criar homologações, cobertura por fonte nem "atualizar nas fontes" (E387).
- Não religar embarques pela tela: isso é da função `resolver_entidade` (E397).

### E386 — Completar o perfil do importador: fornecedores, série mensal, NCMs e portos
- **Fase:** F23 · **Tipo:** front
- **Depende de:** E101, E192, E196, E289, E311, E321, E385
- **Contrato:** componentes `TabelaFornecedoresDoImportador`, `GraficoSerieMensal`, `TabelaNCMs` e `TabelaPortos` da tela `/inteligencia/importadores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visão `vw_importador_fornecedores`; tabela `relacao_comercial` (`plano/contrato/dados_04_inteligencia.md`); função `usuario_pode_exportar`; função de borda `exportar-relatorio`
- **Arquivos:** `src/features/inteligencia/components/TabelaFornecedoresDoImportador.tsx`, `src/features/inteligencia/components/GraficoSerieMensal.tsx`, `src/features/inteligencia/components/TabelaNCMs.tsx`, `src/features/inteligencia/components/TabelaPortos.tsx`, `src/features/inteligencia/hooks/useImportadorFornecedores.ts`, `src/features/inteligencia/lib/agregarRelacoes.ts`, `src/features/inteligencia/__tests__/TabelaFornecedoresDoImportador.test.tsx`, `src/features/inteligencia/__tests__/agregarRelacoes.test.ts`

**O que fazer**
1. Crie `useImportadorFornecedores(importadorId, filtros)`: lê `vw_importador_fornecedores` filtrada pelo importador, com paginação no servidor (25 por página) e ordem padrão por `participacao_embarques_pct`, do maior para o menor.
2. Crie `TabelaFornecedoresDoImportador` na aba `fornecedores`. Colunas, nesta ordem: fornecedor (nome, link para `/fornecedores/:id`); país e cidade; classe (selo com o rótulo do domínio `classe_fornecedor` e a pontuação); participação em embarques (`participacao_embarques_pct`, com barra); participação em valor (`participacao_valor_pct`); embarques (`qtd_embarques`, com o nome da fonte de `fonte_principal_id`); peso total; valor total em dólar; primeiro embarque; último embarque; ativo nos últimos 12 meses; contagem por fonte; "já é fornecedor nosso".
3. A coluna "contagem por fonte" usa `listarContagens` (E382) sobre `contagem_por_fonte` e escreve, por exemplo, "52wmb 1.242 · Volza 249": um número por fonte, lado a lado. Acima da tabela, ponha a linha "Fornecedores distintos por fonte", com um número por fonte vindo de `cobertura_fonte.fornecedores_distintos` do importador.
4. Acima da tabela, ponha o aviso de trading: pegue a primeira linha da ordem padrão; se a classe for `trading_provavel`, `trading_confirmada` ou `agente_de_carga`, mostre "O exportador mais frequente (<nome>, <participação>%) está classificado como <classe>: a fábrica pode ser outra." com o link "Ver evidências" para `/fornecedores/<id>?aba=fabrica-ou-trading`.
5. Filtros na URL: `classe` (vários), `ativo12m`, `pais`, `q`.
6. Ação da linha "Promover a candidato de contato", para comprador, coordenador e administrador: grava `fornecedor_exterior.status = 'em_avaliacao'` quando o status atual é `prospecto`, depois de confirmação. Para os outros status, a ação fica desabilitada com a dica "já está em <status>".
7. Crie `agregarRelacoes.ts` com três funções puras sobre as linhas de `relacao_comercial` do importador: `serieMensal(linhas)` soma `serie_mensal` por mês; `ncmsDoImportador(linhas)` soma `ncms_principais` por NCM; `portosDoImportador(linhas)` soma `portos_origem` por porto. Para alimentá-las, leia todas as relações do importador (limite de 1.000 linhas, só as três colunas `jsonb` e `fornecedor_id`).
8. Na aba `produtos-e-portos`, monte `GraficoSerieMensal` (barras de embarques por mês, últimos 24 meses, com alternância para peso e valor, pelos componentes da E321), `TabelaNCMs` (NCM, descrição do NCM, embarques, peso, valor, fornecedores que embarcam o NCM) e `TabelaPortos` (porto de origem, embarques, participação).
9. Ligue o `BotaoExportar` (E311) da tabela de fornecedores conforme a regra de exportação da fase, com o escopo `/inteligencia/importadores/:id`.
10. Escreva os testes dos dois arquivos de `__tests__`.

**Detalhes que não podem faltar**
- Regra do contrato: quando as fontes divergem na contagem de fornecedores, a tela mostra os números de cada fonte e não soma. No estudo, a XBZ tem 25 fornecedores no 52wmb, 19 na Tendata, 13 na Volza e 3 na Panjiva: os quatro números aparecem, e nenhum total.
- Exemplo real do aviso de trading: Yiwu Higift tem 74,73% das transações da XBZ e está registrada como atacadista (`HISTORICO.md`, tabela "Exportadores: fábrica ou trading").
- Somar embarques de fornecedores diferentes dentro da camada consolidada é permitido (é o que `agregarRelacoes.ts` faz), porque cada par já vem só da sua fonte principal; o proibido é somar fontes.
- `ncms_principais` guarda só os principais de cada par. Escreva acima de `TabelaNCMs`: "Soma dos principais NCMs de cada fornecedor; pode faltar NCM de baixo volume."
- No gráfico, os meses depois da menor `data_corte` das fontes do importador aparecem hachurados, com a legenda "sem dado da fonte", para ninguém ler falta de dado como queda.
- Coluna de valor: cabeçalho com a dica "valor pode ser estimado pela fonte"; valor nulo mostra "sem valor".
- Estados: vazio da tabela = "Nenhum fornecedor ligado a este importador. Importe um arquivo ou resolva os nomes pendentes.", com os dois links.
- Papéis: todos leem; só comprador, coordenador e administrador veem "Promover".

**Pronto quando**
- [ ] A tabela mostra participação, classe, primeiro e último embarque e a contagem por fonte lado a lado.
- [ ] Com o fixture da XBZ, a linha "Fornecedores distintos por fonte" mostra exatamente quatro números (25, 19, 13 e 3), cada um com o nome da fonte, e não tem a palavra "total" nem o número 60.
- [ ] Com Yiwu Higift em primeiro e classe `trading_confirmada`, o aviso de trading aparece com o nome e 74,73%.
- [ ] "Promover a candidato de contato" muda o status de `prospecto` para `em_avaliacao` e fica desabilitada depois.
- [ ] `serieMensal`, `ncmsDoImportador` e `portosDoImportador` têm teste com duas relações e mês em comum.
- [ ] O botão "Exportar" não aparece para usuário sem exceção vigente.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/TabelaFornecedoresDoImportador.test.tsx src/features/inteligencia/__tests__/agregarRelacoes.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: com dados importados (E398 e E399) ou com a demonstração da E220, abra o perfil de um importador: a tabela ordena pela participação, o filtro de classe fica na URL e, como comprador, "Promover" funciona. Conferência: `select status from fornecedor_exterior where id = '<id promovido>';` devolve `em_avaliacao`.

**Não fazer**
- Não recalcular participação nem contagem no navegador: os números vêm de `relacao_comercial`.
- Não editar `relacao_comercial`: só `consolidar_relacoes_comerciais` grava nela.
- Não criar a lista de homologações, o painel de cobertura nem a atualização nas fontes (E387).

### E387 — Completar o perfil do importador: homologações, cobertura por fonte e atualização nas fontes
- **Fase:** F23 · **Tipo:** front
- **Depende de:** E103, E108, E188, E226, E255, E256, E258, E259, E385, E386
- **Contrato:** componentes `ListaHomologacoesAnatel`, `PainelCoberturaPorFonte` e `BotaoAtualizarNasFontes` da tela `/inteligencia/importadores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `homologacao_anatel` e `cobertura_fonte` (`plano/contrato/dados_04_inteligencia.md`); funções de borda `fonte-cnpj`, `fonte-logcomex-embarques`, `fonte-logcomex-ncm`, `fonte-wondev` e `fonte-trademo` (`plano/contrato/integracoes.md`); função `consolidar_relacoes_comerciais`
- **Arquivos:** `src/features/inteligencia/components/ListaHomologacoesAnatel.tsx`, `src/features/inteligencia/components/PainelCoberturaPorFonte.tsx`, `src/features/inteligencia/components/BotaoAtualizarNasFontes.tsx`, `src/features/inteligencia/hooks/useHomologacoesDoImportador.ts`, `src/features/inteligencia/hooks/useAtualizarNasFontes.ts`, `src/features/inteligencia/__tests__/BotaoAtualizarNasFontes.test.tsx`, `src/features/inteligencia/__tests__/PainelCoberturaPorFonte.test.tsx`

**O que fazer**
1. `ListaHomologacoesAnatel` (aba `homologacoes`): lê `homologacao_anatel` pelo `importador_id`, com paginação no servidor. Colunas: data, número, modelo, nome comercial, tipo de produto, fabricante (nome e país), fornecedor ligado (link) ou "sem vínculo" (link para `/inteligencia/anatel?q=<CNPJ>&tipo=cnpj`) e validade. No topo, um resumo por fabricante: nome e quantidade de homologações.
2. `PainelCoberturaPorFonte` (aba `cobertura`): uma linha por fonte com período, data de corte, registros, fornecedores distintos, percentual com valor, percentual com exportador, percentual com NCM de 8 dígitos, carga aérea (sim, não ou não informado) e data do cálculo. Sem linha de total.
3. `BotaoAtualizarNasFontes` no cabeçalho, para comprador, coordenador e administrador. Abre um diálogo com uma linha por fonte que pode ser consultada por importador: cadastro de CNPJ (`fonte-cnpj`, gratuita), `fonte-logcomex-embarques`, `fonte-logcomex-ncm`, `fonte-wondev` e `fonte-trademo`. Todas aceitam `importador_id` (E255, E256 com `modo: 'empresa'`, E258 e E259); as quatro pagas pedem também o período, que o diálogo pergunta (padrão: 12 meses fechados). Importe os tipos do `schema.ts` de cada uma.
4. Para cada linha, mostre o estado: "pronta", "desligada" (`ativa` falsa em `vw_fonte_saude`), "não configurada" (a função responde que a variável de ambiente falta) ou "teto do mês atingido".
5. Para cada fonte paga pronta, mostre o custo estimado antes de qualquer consulta, com a palavra "estimativa". Na Won.dev, chame a função com `custo_maximo_usd: 0`: ela só simula (`dry_run`) e recusa com 402, e a tela mostra o custo que vier na recusa. Nas da Logcomex, que cobram por pesquisa do plano e não em dólar, mostre a quantidade: uma pesquisa por CNPJ do importador em `fonte-logcomex-embarques` e uma pesquisa em `fonte-logcomex-ncm`. Quando não houver número em dólar, escreva "custo em dólar não informado pela fonte", nunca zero.
6. O botão "Consultar" só habilita depois de o usuário marcar as fontes e a caixa "Confirmo o gasto estimado de US$ <total>" (ou "Confirmo o uso de <n> pesquisas do plano", para a Logcomex). Fonte gratuita não entra no total. A chamada de verdade da Won.dev leva `custo_maximo_usd` igual ao valor confirmado.
7. `useAtualizarNasFontes` chama as funções marcadas, uma por vez, e mostra o resumo de cada uma (itens lidos, novos, duplicados, custo). Coordenador e administrador veem também o link "ver execução" para `/inteligencia/fontes`.
8. Ao terminar, mostre: "Os registros novos aparecem depois do processamento, que roda a cada 10 minutos. Os pares importador e fornecedor são consolidados de madrugada." Para coordenador e administrador, ofereça "Consolidar agora", que chama `supabase.rpc('consolidar_relacoes_comerciais', { importador_id })` e invalida as consultas do perfil.
9. No diálogo, ponha a linha fixa "52wmb: não tem API. Exporte lá e use Importar arquivo", com link para `/inteligencia/importar?importador=<id>`.
10. Escreva os testes: custo aparece antes da consulta; sem confirmar, não consulta; fonte desligada não é chamada.

**Detalhes que não podem faltar**
- Nenhuma fonte paga está contratada pelo plano (decisão D-11 de `plano/00_VISAO_E_ARQUITETURA.md`): em desenvolvimento, as fontes pagas aparecem como "desligada" ou "não configurada" e só o cadastro de CNPJ roda.
- Custo da Won.dev: a pesquisa registra cobrança por resultado, US$ 0,008 por registro de embarque, e os controles `dry_run` e `max_cost` (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 1, Won.dev). O valor mostrado vem da função, não de constante no front.
- Ao lado de `fonte-logcomex-embarques`, escreva o alerta do contrato: "a documentação não lista o exportador nos dados marítimos de importação do Brasil; pode vir sem o nome".
- O comprador não lê `fonte_dados`: custo e teto chegam pela resposta da função e por `vw_fonte_saude`.
- Clique duplo não consulta duas vezes: o botão desabilita enquanto roda.
- Texto fixo acima de `ListaHomologacoesAnatel`: "A homologação da Anatel liga o CNPJ que pediu ao fabricante estrangeiro. É evidência oficial de fábrica, mas só existe para produto com rádio ou telecomunicação." Exemplo real: seis homologações da Liu Jiapei em dezembro de 2026 têm como fabricante a Dongguan Chuangyizhe Technology Co., Ltd.; Asia Import, Stricker, 88 Brindes e Artfacas não têm homologação (`HISTORICO.md`).
- Estados: sem homologação = "Nenhuma homologação para os CNPJs deste importador."; sem cobertura = "Ainda não há embarques deste importador em nenhuma fonte."

**Pronto quando**
- [ ] A aba `homologacoes` lista as homologações do importador e o resumo por fabricante.
- [ ] A aba `cobertura` mostra uma linha por fonte, sem total.
- [ ] O diálogo de atualização mostra o custo estimado de cada fonte paga antes do botão "Consultar".
- [ ] Sem marcar a confirmação de gasto, "Consultar" fica desabilitado quando há fonte paga marcada.
- [ ] Fonte desligada, não configurada ou no teto não pode ser marcada.
- [ ] "Consolidar agora" só aparece para coordenador e administrador.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/BotaoAtualizarNasFontes.test.tsx src/features/inteligencia/__tests__/PainelCoberturaPorFonte.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, no perfil da XBZ, clique "Atualizar nas fontes": as fontes pagas aparecem como desligadas, a linha do 52wmb leva à importação de arquivo e só "Cadastro de CNPJ" pode ser marcada; rode e confira o resumo. Como coordenador, "Consolidar agora" aparece e devolve o número de pares recalculados.

**Não fazer**
- Não consultar fonte paga sem a confirmação de gasto.
- Não ligar fonte desligada pela tela: ligar é da E400, por administrador.
- Não vincular fabricante a fornecedor aqui: o vínculo é da E395.
- Não tentar acessar o 52wmb: a entrada é por arquivo.

### E388 — Criar a lista de exportadores mapeados
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E071, E101, E187, E196, E311, E382, E384
- **Contrato:** tela `/inteligencia/exportadores` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visão `vw_fornecedor_resumo`; tabela `relacao_comercial`; função `mesclar_fornecedores` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/inteligencia/exportadores/Exportadores.tsx`, `src/features/inteligencia/components/TabelaExportadores.tsx`, `src/features/inteligencia/components/FiltroClasse.tsx`, `src/features/inteligencia/hooks/useExportadores.ts`, `src/features/inteligencia/hooks/useMesclarFornecedores.ts`, `src/features/inteligencia/__tests__/Exportadores.test.tsx`

**O que fazer**
1. Crie `useExportadores(filtros)`: lê `vw_fornecedor_resumo` filtrada por `origem` em `inteligencia_embarques` ou `anatel`, com paginação no servidor.
2. Crie `TabelaExportadores` sobre a `TabelaDados`. Colunas: nome (`nome_en` e, abaixo, `nome_local`), país, cidade, classe (selo), pontuação (`classe_pontuacao`), importadores atendidos (quantidade, com os nomes na dica), embarques, NCMs principais, situação. O nome é link para `/fornecedores/:id`.
3. Crie `FiltroClasse`: seleção múltipla com os seis valores do domínio `classe_fornecedor`, guardada na URL em `classe`. A E392 reutiliza.
4. Outros filtros na URL: `pais`, `importador` (pelo hook `useImportadoresOpcoes`), `q`.
5. Ação da linha "Marcar para diligência", para comprador, coordenador e administrador: grava `fornecedor_exterior.status = 'em_avaliacao'` quando o status é `prospecto` e leva ao perfil do fornecedor.
6. Ação "Mesclar duplicados", para coordenador e administrador: habilita com exatamente duas linhas marcadas. O diálogo mostra os dois cadastros lado a lado (nome, nome local, país, cidade, embarques, importadores, apelidos) e pede qual fica. Confirme com `supabase.rpc('mesclar_fornecedores', { manter_id, remover_id })`.
7. Depois de mesclar, invalide as consultas de exportadores e de relações e mostre "Cadastros unidos em <nome mantido>".
8. Escreva o teste: filtro de classe na URL, mescla feliz e recusa da função.

**Detalhes que não podem faltar**
- "Importadores atendidos" conta só os importadores acompanhados no sistema. A plataforma de origem pode contar mais: a Tendata lista 11 compradores da Yiwu Higift e 7 compradores brasileiros da Lishui Qingtian Action (`HISTORICO.md`). Escreva na dica da coluna: "só os importadores que você acompanha".
- Variação de escrita que pede mescla, exemplo real: "Lishui Qingtian Action Import & Export Co Ltd" e "LISHUI QINGTIAN ACTION IMPORT AND EXPORT CO LTD".
- A mescla move vínculos, apelidos e evidências para o cadastro mantido e não tem desfazer no contrato. O diálogo pede confirmação com a frase "Unir <A> em <B>. Esta ação não tem desfazer." e só habilita o botão depois de o usuário marcar a caixa de ciência.
- Erro da função (código `CX...`): mostre a mensagem em português que ela devolve.
- Exportador com classe `agente_de_carga` aparece com a dica "é quem transporta, não quem vende".
- Estados: vazio = "Nenhum exportador mapeado. Eles aparecem quando os embarques são importados e os nomes são resolvidos."
- Papéis: todos leem. `AvisoDeCobertura` na variante `compacto`.

**Pronto quando**
- [ ] A tabela lista só fornecedores com origem de inteligência, com classe, pontuação e importadores atendidos.
- [ ] `FiltroClasse` guarda a seleção na URL.
- [ ] "Marcar para diligência" muda `prospecto` para `em_avaliacao`.
- [ ] "Mesclar duplicados" só habilita com duas linhas e só aparece para coordenador e administrador.
- [ ] Depois da mescla, a linha removida some da tabela.
- [ ] Erro da função aparece com a mensagem dela.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Exportadores.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como coordenador, marque dois cadastros do mesmo exportador, mescle e confira no banco local que os apelidos do removido passaram para o mantido: `select fornecedor_id, count(*) from fornecedor_alias group by 1;`.

**Não fazer**
- Não mesclar pela tela com `update`: só pela função.
- Não criar fornecedor aqui: cadastro novo é da E403 ou da fila de nomes (E397).
- Não abrir a diligência aqui: o executor de listas é da E402 e a aba é da E406.

### E389 — Criar o explorador de embarques: busca e filtros
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E099, E196, E311, E312, E313, E382, E384
- **Contrato:** tela `/inteligencia/embarques`, componentes `BuscaEmbarques`, `PainelFiltros` e `TabelaEmbarques` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `embarque_registro` (`plano/contrato/dados_04_inteligencia.md`)
- **Arquivos:** `src/pages/inteligencia/embarques/Embarques.tsx`, `src/features/inteligencia/components/BuscaEmbarques.tsx`, `src/features/inteligencia/components/PainelFiltros.tsx`, `src/features/inteligencia/components/TabelaEmbarques.tsx`, `src/features/inteligencia/hooks/useEmbarquesRegistro.ts`, `src/features/inteligencia/schemas/filtrosEmbarques.ts`, `src/features/inteligencia/lib/montarFiltroEmbarques.ts`, `src/features/inteligencia/__tests__/Embarques.test.tsx`, `src/features/inteligencia/__tests__/montarFiltroEmbarques.test.ts`

**O que fazer**
1. Crie o esquema zod `filtrosEmbarques.ts` com os parâmetros da URL: `de` e `ate` (datas, obrigatórias), `q` (texto), `importador` (uuid), `fornecedor` (uuid), `exportador` (texto), `ncm` (2 a 8 dígitos), `porto_origem` e `porto_destino` (uuid de `local_logistico`), `pais_origem` (uuid), `fonte` (vários uuid), `valor` (`com` ou `sem`), `tipo_bl` (vários, do domínio `tipo_bl`), `ordem` e `pagina`.
2. Se a URL chegar sem `de` ou `ate`, grave nela os últimos 12 meses e siga. O campo de período não tem botão de limpar.
3. Crie `montarFiltroEmbarques.ts`: função pura que recebe os filtros e devolve a lista de operações para o `supabase-js`: `data_registro` entre `de` e `ate`; `importador_id`; `fornecedor_id`; `exportador_nome_bruto` com `ilike`; `ncm_codigo` com `like '<ncm>%'`; `porto_origem_id`; `porto_destino_id`; `pais_origem_id`; `fonte_id` com `in`; `origem_valor` diferente de `ausente` (para `valor=com`) ou igual (para `valor=sem`); `tipo_bl` com `in`.
4. Para `q`, monte um `or` com: busca textual em `descricao_produto` (o mesmo `to_tsvector` do índice da E099; confira a configuração na migração), `ilike` em `importador_nome_bruto` e em `exportador_nome_bruto`, igualdade em `bl_numero` e `like` em `ncm_codigo`. Antes de montar o `or`, escape vírgula, parênteses, aspas e barra invertida do termo.
5. Crie `useEmbarquesRegistro(filtros)`: consulta `embarque_registro` com paginação no servidor (50 por página), contagem `estimated` e ordem padrão por `data_registro`, do mais novo para o mais antigo. Ordens aceitas: `data_registro`, `peso_bruto_kg`, `valor_usd`.
6. Crie `BuscaEmbarques` (caixa de texto com espera de 400 ms) e `PainelFiltros` (período, importador pelo `useImportadoresOpcoes`, exportador pelo seletor de fornecedor da E313, NCM pelo campo da E312, porto e país pelos seletores da E313, fonte com os nomes de `useFontesNomes`, valor e tipo de BL).
7. Crie `TabelaEmbarques` com as colunas iniciais: data, importador, exportador, NCM, descrição, peso bruto, valor em dólar, porto de origem, porto de destino e fonte. Importador e exportador mostram o nome bruto; quando há vínculo (`importador_id` ou `fornecedor_id`), o nome é link para o cadastro. Quando `campos_ausentes` contém `provavel_importador` ou `provavel_exportador`, mostre o selo "provável" ao lado do nome daquela parte, com a dica "nome inferido pela fonte, não declarado".
8. Monte a página: `AvisoDeCobertura` compacto, busca, painel de filtros recolhível, contagem ("cerca de N registros") e tabela.
9. Escreva os testes: período obrigatório, montagem de cada filtro e escape do termo.

**Detalhes que não podem faltar**
- Regra do contrato: o período é obrigatório. É ele que usa o índice de `data_registro` e segura o custo da busca por texto.
- A tela mostra o nome bruto, como veio da fonte. O nome do cadastro aparece só como link, nunca no lugar do bruto.
- `ncm` aceita prefixo: `4202` acha 42029200. O registro pode ter NCM de 4 dígitos (`ncm_digitos`); não complete com zeros.
- Exemplo real para o teste: com `ncm=4202` e o período de 2025, os registros da Yiwu Higift para a Liu Jiapei, de 01/11/2025 em Santos, aparecem com NCM 4202.92.00 (`HISTORICO.md`, seção "Qual sistema assinar").
- Estados: carregando (esqueleto de tabela); vazio ("Nenhum embarque neste período e com estes filtros.", com os botões "Limpar filtros", que mantém o período, e "Importar arquivo", para quem edita); erro com "Tentar de novo".
- Papéis: todos leem (G11). Ninguém grava nesta tela.
- Largura de 360 px: a tabela vira lista de cartões com data, importador, exportador, NCM e peso.

**Pronto quando**
- [ ] Abrir `/inteligencia/embarques` sem parâmetros grava `de` e `ate` na URL com os últimos 12 meses.
- [ ] Não existe meio de consultar sem período.
- [ ] Cada filtro do contrato (período, importador, exportador, NCM, porto, país, fonte, com ou sem valor, tipo de BL) altera a consulta e fica na URL.
- [ ] Registro com `provavel_exportador` em `campos_ausentes` mostra o selo "provável" no exportador, e não no importador (teste).
- [ ] O termo `a,b(c)` não quebra a consulta (teste de escape).
- [ ] A tabela pagina no servidor e ordena pelas três ordens aceitas.
- [ ] O nome bruto aparece sempre, mesmo quando há vínculo.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Embarques.test.tsx src/features/inteligencia/__tests__/montarFiltroEmbarques.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: com registros importados (E399) ou da demonstração (E220), abra a tela, busque "4202", filtre por um importador e copie o endereço para outra aba: a mesma lista aparece. Conferência: `select count(*) from embarque_registro where data_registro between '<de>' and '<ate>' and ncm_codigo like '4202%';` bate com a contagem da tela (ou fica próxima, porque a tela usa contagem estimada).

**Não fazer**
- Não criar seletor de colunas, selos nem exportação (E390).
- Não somar peso, valor ou TEU no navegador.
- Não editar `embarque_registro`: só função e conector gravam nela.

### E390 — Completar o explorador de embarques: colunas, selos e exportação
- **Fase:** F23 · **Tipo:** front
- **Depende de:** E192, E289, E311, E316, E389
- **Contrato:** componentes `SeletorDeColunas`, `SeloTipoBL`, `SeloOrigemValor` e `ExportarVisiveis` da tela `/inteligencia/embarques` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `embarque_registro`; tabela `visao_salva` (`plano/contrato/dados_01_base_e_transversais.md`); função `usuario_pode_exportar`; função de borda `exportar-relatorio`
- **Arquivos:** `src/features/inteligencia/components/SeloTipoBL.tsx`, `src/features/inteligencia/components/SeloOrigemValor.tsx`, `src/features/inteligencia/components/ExportarVisiveis.tsx`, `src/features/inteligencia/lib/colunasEmbarque.ts`, `src/features/inteligencia/components/TabelaEmbarques.tsx` (alterar), `src/features/inteligencia/__tests__/EmbarquesSelos.test.tsx`

**O que fazer**
1. Crie `colunasEmbarque.ts`: a lista de todas as colunas de `embarque_registro` que podem ser mostradas, em seis grupos: identificação (`data_registro`, `data_embarque`, `data_chegada`, `fonte_id`, `id_externo`, `bl_numero`, `bl_pai_numero`, `tipo_bl`); partes (`importador_nome_bruto`, `importador_cnpj`, `exportador_nome_bruto`, `exportador_endereco`, `fabricante_nome_bruto`, `notify_nome_bruto`, `agente_carga_nome_bruto`); rota (`pais_origem_id`, `porto_origem_bruto`, `porto_destino_bruto`, `modal`, `navio`, `viagem`, `armador_bruto`); produto (`ncm_codigo`, `codigo_hs`, `descricao_produto`); carga (`quantidade`, `unidade_bruta`, `volumes`, `peso_bruto_kg`, `peso_liquido_kg`, `conteineres`, `tipo_conteiner`, `teus`, `fcl_lcl`); valor (`valor_total`, `moeda_codigo`, `valor_usd`, `origem_valor`, `preco_por_kg_usd`, `incoterm_codigo`, `frete_usd`).
2. Ligue o `SeletorDeColunas` da `TabelaDados` (E311) a essa lista e guarde a escolha em `visao_salva` (`tela = '/inteligencia/embarques'`), pelos componentes da E316. Não crie outro seletor.
3. Crie `SeloTipoBL`: mostra `master`, `house`, `direto` ou `desconhecido` (rótulos do domínio `tipo_bl`). A dica do `master` diz: "No conhecimento master o consignatário é o agente de carga; só o house mostra o importador real."
4. Crie `SeloOrigemValor`: mostra `declarado`, `estimado_pela_fonte`, `calculado` ou `ausente` (domínio `origem_valor`) ao lado de todo valor. Com `ausente`, a célula mostra "sem valor".
5. Em `TabelaEmbarques`, acrescente: o aviso "consignatário é agente de carga" na linha com `consignatario_e_agente` verdadeiro; o selo "espelho" na linha com `dado_espelho` verdadeiro, com a dica "registro informado por outro país (<país de `pais_reportante_id`>), não pelo Brasil"; a marca "NCM com <n> dígitos" quando `ncm_digitos` é menor que 8; e "faltam <n> campos" quando `campos_ausentes` traz campo que falta, com a lista na dica. As marcas `provavel_importador` e `provavel_exportador` não são campo que falta: não entram na contagem e viram o selo "provável" (E389), que aparece também na linha aberta.
6. Acima da tabela, quando o filtro atual tiver registro com `consignatario_e_agente`, mostre a contagem deles (consulta só de contagem, com o mesmo filtro) e o botão "ver só estes".
7. Em `TabelaEmbarques`, faça a linha expansível: clicar na linha (ou Enter) abre, logo abaixo dela, todos os campos do registro nos seis grupos, inclusive os nomes brutos de fabricante, parte a notificar e agente de carga. Não crie componente novo para isso.
8. Crie `ExportarVisiveis`, uma configuração do `BotaoExportar` (E311), sem lógica própria de exportar: aparece só quando `supabase.rpc('usuario_pode_exportar', { escopo: '/inteligencia/embarques' })` devolve verdadeiro. Envia a `exportar-relatorio` os filtros atuais e a lista das colunas visíveis, no corpo definido em `supabase/functions/exportar-relatorio/schema.ts` (E289), e baixa o arquivo que a função devolver.
9. Escreva o teste dos selos, do aviso de agente e da visibilidade do botão de exportar.

**Detalhes que não podem faltar**
- "Exportar só o visível" é ideia copiada do Panjiva (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção B, item 1): só as colunas marcadas no seletor vão para o arquivo.
- Quem aplica o limite de linhas e registra a exportação em `audit_logs` é a função. Se ela responder 403, mostre "Exportação não autorizada. Só o dono concede exceção, por escrito e com prazo."
- Dado espelho é comum em fonte que usa registros de outros países, como a Volza para o Brasil (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 1, Volza).
- Exemplo real de fabricante diferente do exportador: no embarque da Fengnian Lixin Industrial para a XBZ, o fabricante declarado é a Shenzhen Harvest Kang Technology (`HISTORICO.md`). A linha aberta mostra os dois nomes.
- Os selos têm texto, não só cor, e são lidos por leitor de tela.
- A visão salva vale por usuário; marcada como compartilhada, aparece para todos da empresa (grupo G25).

**Pronto quando**
- [ ] O seletor lista as colunas nos seis grupos e a escolha volta ao recarregar a página.
- [ ] Todo valor mostrado tem o `SeloOrigemValor` ao lado.
- [ ] Registro com `consignatario_e_agente` mostra o aviso na linha e entra na contagem do topo.
- [ ] Registro com `dado_espelho` mostra o selo "espelho" com o país que informou.
- [ ] Sem exceção vigente, o botão `ExportarVisiveis` não existe na página.
- [ ] Com exceção vigente, o corpo enviado à função contém só as colunas visíveis (teste).

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/EmbarquesSelos.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador sem exceção, abra `/inteligencia/embarques`, esconda três colunas, recarregue (continuam escondidas) e confira que não há botão de exportar. Como administrador, insira uma linha vigente em `excecao_exportacao` para um usuário com escopo `/inteligencia/embarques`, entre com ele e exporte; depois consulte `audit_logs` no banco local, ordenando pela coluna de data da tabela (veja o nome na migração da E026): a linha mais nova é a da exportação.

**Não fazer**
- Não montar o arquivo de exportação no navegador.
- Não criar segundo seletor de colunas: use o da E311.
- Não mostrar `fonte_item_bruto`: é tabela de infraestrutura, sem leitura pela tela.

### E391 — Criar a rede de fornecimento
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E101, E102, E196, E321, E382, E384
- **Contrato:** tela `/inteligencia/rede`, componentes `GrafoTresColunas`, `ControleTopN` e `FiltrosRede` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `relacao_comercial` e `fornecedor_classe_evidencia` (`plano/contrato/dados_04_inteligencia.md`); visão `vw_importador_fornecedores`
- **Arquivos:** `src/pages/inteligencia/rede/Rede.tsx`, `src/features/inteligencia/components/GrafoTresColunas.tsx`, `src/features/inteligencia/components/ControleTopN.tsx`, `src/features/inteligencia/components/FiltrosRede.tsx`, `src/features/inteligencia/hooks/useRede.ts`, `src/features/inteligencia/lib/layoutRede.ts`, `src/features/inteligencia/__tests__/layoutRede.test.ts`, `src/features/inteligencia/__tests__/Rede.test.tsx`

**O que fazer**
1. Crie `useRede(filtros)`: lê `vw_importador_fornecedores` dos importadores escolhidos (padrão: todos os monitorados), até 1.000 linhas, com `importador_id`, `fornecedor_id`, nome, país, classe, `qtd_embarques`, `serie_mensal` e `ncms_principais`. Leia também as evidências dos fornecedores que entraram (`fornecedor_classe_evidencia`: `fornecedor_id`, `tipo`, `aponta_para`, `peso`, `descricao`).
2. Crie `layoutRede.ts`, função pura `calcularLayoutRede(relacoes, opcoes)` que devolve nós e ligações com posição. Três colunas: esquerda, importadores; meio, exportadores com classe `trading_provavel`, `trading_confirmada`, `agente_de_carga` ou `indefinido`; direita, fabricantes, que são os exportadores com classe `fabrica_provavel` ou `fabrica_confirmada`.
3. Cada relação vira uma ligação do importador ao exportador, na coluna em que ele estiver. A espessura é proporcional aos embarques: de 1 px (o menor da tela) a 12 px (o maior), em escala linear.
4. Aplique o corte de `ControleTopN` (5, 10 ou 20; padrão 10) por importador: ficam os N exportadores com mais embarques. Mostre abaixo do grafo "mostrando os <N> maiores de <total>" para cada importador.
5. Crie `GrafoTresColunas` em SVG, sem biblioteca nova: nós como botões focáveis com o nome e, nos exportadores, o selo da classe; ligações em curva. Cabeçalho de cada coluna: "Importadores", "Exportadores (trading, agente ou indefinido)" e "Fabricantes".
6. Clique ou Enter em um nó destaca as ligações dele e apaga as outras; Esc limpa. O nó destacado mostra o botão "Abrir perfil" (`/inteligencia/importadores/:id` ou `/fornecedores/:id`).
7. A dica do exportador lista até três evidências (tipo, para onde aponta e descrição). É aí que aparece o fabricante declarado no embarque, quando houver evidência do tipo `fabricante_declarado_no_embarque`.
8. Crie `FiltrosRede`, na URL: `importador` (vários), `produto` (prefixo de NCM, comparado com `ncms_principais`), `pais` e `de` e `ate`. Com período, os embarques de cada ligação são a soma dos meses de `serie_mensal` dentro dele.
9. Ofereça a alternância "ver como tabela" (importador, exportador, classe, embarques), que também é a apresentação em tela de 360 px.
10. Escreva os testes de `layoutRede` (colunas pela classe, corte dos N maiores, espessura mínima e máxima) e da página.

**Detalhes que não podem faltar**
- O desenho copia a rede do Panjiva: três colunas, corte nos 5, 10 ou 20 maiores e linha proporcional aos embarques (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 1, Panjiva).
- O contrato não tem coluna que ligue um exportador ao fabricante dele. Por isso não há ligação entre a coluna do meio e a da direita: o fabricante declarado aparece como texto na dica do exportador. Não crie essa ligação a partir de texto.
- Fabricante conhecido só pela Anatel, sem embarque, não aparece no grafo; aparece em `/inteligencia/anatel`. Escreva isso abaixo do grafo.
- Exemplo real para o teste: XBZ ligada a Yiwu Higift (1.242, linha mais grossa), Lishui Qingtian Action (252), Baitaixing Supply Chain (42), Yiwu City Defa Trading (41) e Yiwu Overflow (14); Stricker ligada a Remo Sports na coluna de fabricantes.
- Classe `indefinido` fica no meio, com a dica "sem evidência suficiente": o estado indefinido é aceito e não é erro.
- Estados: vazio = "Nenhuma relação para mostrar. Importe embarques e resolva os nomes."; erro com "Tentar de novo"; ao bater o limite de 1.000 linhas, aviso "refine os filtros".
- Papéis: todos leem. `AvisoDeCobertura` compacto acima do grafo.

**Pronto quando**
- [ ] O grafo mostra três colunas com os cabeçalhos acima.
- [ ] A ligação da XBZ com a Yiwu Higift é a mais grossa do fixture.
- [ ] `ControleTopN` em 5 deixa cinco exportadores por importador e mostra "5 maiores de <total>".
- [ ] Clicar em um nó destaca só as ligações dele; Esc limpa.
- [ ] Todo o grafo pode ser percorrido pelo teclado e existe a visão em tabela.
- [ ] Filtros e N ficam na URL.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/layoutRede.test.ts src/features/inteligencia/__tests__/Rede.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: abra `/inteligencia/rede`, troque N entre 5, 10 e 20, clique em um importador e depois em "Abrir perfil"; reduza a janela para 360 px e confira que aparece a tabela.

**Não fazer**
- Não instalar biblioteca de grafo.
- Não inventar ligação entre exportador e fabricante.
- Não ler `homologacao_anatel` nesta tela: os dados do contrato são `relacao_comercial` e `fornecedor_classe_evidencia`.

### E392 — Criar a matriz importador por exportador
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E196, E321, E382, E388
- **Contrato:** tela `/inteligencia/matriz`, componentes `MatrizCalor` e `FiltroMinimoCompartilhado` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visão `vw_matriz_importador_fornecedor` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/inteligencia/matriz/Matriz.tsx`, `src/features/inteligencia/components/MatrizCalor.tsx`, `src/features/inteligencia/components/FiltroMinimoCompartilhado.tsx`, `src/features/inteligencia/hooks/useMatrizImportadorFornecedor.ts`, `src/features/inteligencia/lib/montarMatriz.ts`, `src/features/inteligencia/__tests__/montarMatriz.test.ts`, `src/features/inteligencia/__tests__/Matriz.test.tsx`

**O que fazer**
1. Crie `useMatrizImportadorFornecedor(filtros)`: lê `vw_matriz_importador_fornecedor` (uma linha por par; a visão já traz só fornecedores que atendem dois ou mais importadores), até 5.000 linhas.
2. Crie `montarMatriz.ts`, função pura que recebe os pares e devolve `{ colunas, linhas }`: colunas são os importadores, em ordem alfabética do nome comercial; linhas são os exportadores, ordenados pela quantidade de importadores atendidos (maior primeiro) e, no empate, pelos embarques. Cada linha tem as células por importador e o total de embarques do exportador.
3. Crie `MatrizCalor` como `<table>` com cabeçalho e primeira coluna fixos. A célula mostra o número de embarques da fonte principal do par sobre um fundo em escala de um só matiz, em cinco faixas calculadas pelos valores da tela; célula sem relação mostra "—". Ponha a legenda das cinco faixas abaixo.
4. Na primeira coluna, mostre o nome do exportador (link para `/fornecedores/:id`), o selo da classe e o número de importadores atendidos.
5. Clicar em uma célula abre um `Popover` com o par: primeiro e último embarque, embarques com o nome da fonte principal, contagem por fonte lado a lado (`listarContagens`, E382) e os links para o perfil do importador e do fornecedor.
6. Crie `FiltroMinimoCompartilhado`: opções 2 (padrão), 3 e "4 ou mais", na URL em `min`. Filtre as linhas por esse mínimo.
7. Acrescente os filtros `classe` (o `FiltroClasse` da E388) e `pais`, também na URL.
8. Pagine as linhas da matriz no navegador, 50 exportadores por página (a visão já vem cortada pelo critério de compartilhamento).
9. Escreva os testes de `montarMatriz` e da página.

**Detalhes que não podem faltar**
- Objetivo da tela: achar exportador que vende para mais de um importador acompanhado. É candidato a contato direto e, ao mesmo tempo, sinal de trading: quem atende muitos compradores costuma ser intermediário (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção C, item "Variedade").
- Só contam os importadores acompanhados no sistema. Escreva acima da matriz: "Conta apenas os importadores que você acompanha."
- O total da linha soma embarques do mesmo exportador para importadores diferentes, dentro da camada consolidada. Isso é permitido; o que não se soma são fontes.
- A cor não é o único sinal: o número está sempre escrito na célula e o contraste do texto passa em todas as faixas.
- Largura de 360 px: a matriz vira lista, um cartão por exportador com os importadores e os embarques de cada um.
- Estados: vazio = "Nenhum exportador atende dois ou mais importadores acompanhados. Isso muda quando houver embarques de mais de um importador.", com link para `/inteligencia/importar` para quem edita; ao bater 5.000 linhas, aviso "refine os filtros".
- Papéis: todos leem. `AvisoDeCobertura` compacto acima.

**Pronto quando**
- [ ] A matriz mostra exportadores nas linhas e importadores nas colunas, com o número de embarques em cada célula.
- [ ] `min=3` deixa só exportadores com três ou mais importadores e fica na URL.
- [ ] A ordem das linhas é a de `montarMatriz` (teste com três exportadores).
- [ ] O `Popover` da célula mostra a contagem por fonte lado a lado, sem total entre fontes.
- [ ] Em 360 px aparece a lista de cartões.
- [ ] Célula sem relação mostra "—" e não zero.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/montarMatriz.test.ts src/features/inteligencia/__tests__/Matriz.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: abra `/inteligencia/matriz` com dados de dois importadores que compram do mesmo exportador; mude o mínimo para 3 e confira a URL. Conferência: `select count(distinct fornecedor_id) from vw_matriz_importador_fornecedor;` (troque `fornecedor_id` pelo nome da coluna do fornecedor na visão, se for outro) bate com o número de linhas da matriz em `min=2`, sem outros filtros.

**Não fazer**
- Não ler `relacao_comercial` direto para montar a matriz: a visão já aplica o critério.
- Não criar exportação nesta tela: o contrato não prevê.
- Não usar cor sem número.

### E393 — Criar a comparação de períodos
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E108, E188, E311, E312, E382, E384
- **Contrato:** tela `/inteligencia/comparar-periodos`, componentes `SeletorDoisPeriodos`, `TabelaVariacao` e `SeloNovoOuSumiu` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); função `comparar_periodos_importador` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/inteligencia/comparar-periodos/CompararPeriodos.tsx`, `src/features/inteligencia/components/SeletorDoisPeriodos.tsx`, `src/features/inteligencia/components/TabelaVariacao.tsx`, `src/features/inteligencia/components/SeloNovoOuSumiu.tsx`, `src/features/inteligencia/hooks/useCompararPeriodos.ts`, `src/features/inteligencia/schemas/periodos.ts`, `src/features/inteligencia/__tests__/CompararPeriodos.test.tsx`

**O que fazer**
1. Crie o esquema `periodos.ts` com os parâmetros da URL: `importador` (uuid, obrigatório), `p1i`, `p1f`, `p2i` e `p2f` (datas). Regras: `p1i <= p1f`, `p2i <= p2f` e `p1f < p2i` (os períodos não se sobrepõem e o período 1 vem antes).
2. Crie `SeletorDoisPeriodos`: escolha do importador (hook `useImportadoresOpcoes`), dois intervalos de data (campo de data da E312) e três atalhos: "12 meses contra os 12 anteriores", "6 contra 6" e "3 contra 3".
3. Os atalhos terminam o período 2 na menor `data_corte` das fontes do importador (de `useCoberturaFontes`, E382). Se não houver data de corte, terminam no último dia do mês anterior.
4. Crie `useCompararPeriodos`: chama `supabase.rpc('comparar_periodos_importador', { importador_id, p1_inicio, p1_fim, p2_inicio, p2_fim })` só quando o esquema valida.
5. Crie `SeloNovoOuSumiu`: mostra a classificação que a função devolve (novo, sumiu, cresceu, caiu ou estável) com texto e ícone.
6. Crie `TabelaVariacao`. Colunas: fornecedor (link para `/fornecedores/:id`), classe, embarques no período 1, embarques no período 2, variação (absoluta e percentual), peso nos dois períodos, valor nos dois períodos e classificação. Acima da tabela, escreva de que fonte vêm os números (a função usa a mesma fonte nos dois períodos) e, na dica do fornecedor, mostre a contagem de cada fonte lado a lado (`contagem_por_fonte` de `vw_importador_fornecedores`, por `listarContagens`).
7. Acima da tabela, ponha um botão por classificação, com a contagem, para filtrar. Ordem padrão: novo, sumiu, cresceu, caiu, estável; dentro de cada grupo, a maior variação absoluta primeiro.
8. Mostre dois avisos quando couber: (a) período 2 termina depois da data de corte de alguma fonte, ou a função avisa que a cobertura de um dos períodos é menor: "O período 2 passa da data de corte de <fonte> (<data>). Um fornecedor pode aparecer como 'sumiu' por falta de dado, não por ter parado de vender."; (b) os períodos têm durações diferentes: "Períodos de tamanhos diferentes distorcem a comparação."
9. Em cada linha "novo", ponha o link "Criar monitoramento", para `/inteligencia/monitoramentos?novo=1&tipo=importador&importador=<id>`.
10. Escreva o teste: validação dos períodos, os dois avisos e o filtro por classificação.

**Detalhes que não podem faltar**
- A classificação é da função. A tela não recalcula nem muda o critério de "cresceu" e "caiu".
- Variação percentual com zero no período 1 não vira infinito: a célula mostra "novo".
- O resultado da função vem inteiro. Pagine no navegador, 50 por página; é a única lista da fase sem paginação no servidor, porque a fonte é uma função.
- Exemplo real do aviso (a): o 52wmb tinha dados da XBZ até 01/11/2025. Comparar 2026 contra 2025 mostraria todos os fornecedores como "sumiu".
- Estados: sem importador escolhido = "Escolha um importador e dois períodos."; sem resultado = "Nenhum embarque deste importador nos dois períodos."; erro com a mensagem da função e "Tentar de novo".
- Valor: cabeçalho com a dica "pode ser estimado pela fonte".
- Papéis: todos leem. `AvisoDeCobertura` com o `importadorId` escolhido.

**Pronto quando**
- [ ] Com `p1f >= p2i`, a consulta não roda e o campo mostra "Os períodos não podem se sobrepor."
- [ ] O atalho "12 contra 12" preenche os quatro campos e a URL.
- [ ] A tabela mostra a classificação da função em `SeloNovoOuSumiu`.
- [ ] O aviso de data de corte aparece quando `p2f` é maior que a menor `data_corte`.
- [ ] Clicar em "novo" filtra a tabela e mostra a contagem.
- [ ] O endereço copiado em outra aba mostra a mesma comparação.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/CompararPeriodos.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: escolha um importador com embarques, use o atalho "12 contra 12" e confira a tabela. Conferência no banco local: `select * from comparar_periodos_importador('<id>', '<p1i>', '<p1f>', '<p2i>', '<p2f>');` devolve as mesmas linhas e as mesmas classificações.

**Não fazer**
- Não calcular a comparação no navegador a partir de `serie_mensal`.
- Não criar o monitoramento aqui: o link leva à tela da E396.
- Não comparar dois importadores entre si: a tela compara dois períodos do mesmo importador.

### E394 — Criar os preços de referência por NCM
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E099, E104, E196, E239, E313, E321, E382
- **Contrato:** tela `/inteligencia/precos`, componentes `BuscaNCM`, `GraficoPrecoNoTempo`, `TabelaPorPais` e `FaixaEPontosFora` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); visão `vw_preco_ncm_comparado`; tabelas `preco_referencia_ncm` e `embarque_registro`; função de borda `fonte-comexstat` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/inteligencia/precos/Precos.tsx`, `src/components/BuscaNCM.tsx`, `src/features/inteligencia/components/GraficoPrecoNoTempo.tsx`, `src/features/inteligencia/components/TabelaPorPais.tsx`, `src/features/inteligencia/components/FaixaEPontosFora.tsx`, `src/features/inteligencia/hooks/usePrecoNcmComparado.ts`, `src/features/inteligencia/hooks/usePrecoReferenciaNcm.ts`, `src/features/inteligencia/hooks/usePrecosEmbarquesNcm.ts`, `src/features/inteligencia/lib/precos.ts`, `src/features/inteligencia/__tests__/precos.test.ts`, `src/features/inteligencia/__tests__/Precos.test.tsx`

**O que fazer**
1. Crie `BuscaNCM` em `src/components/` (a E439 reutiliza): busca por código ou por descrição sobre o seletor de NCM da E313 e devolve o código de 8 dígitos.
2. Parâmetros da URL: `ncm`, `pais` (vários; padrão China e Índia, pelos códigos `CN` e `IN` de `pais.codigo_iso2`), `de` e `ate` (padrão: últimos 24 meses) e `metrica` (`kg`, padrão, ou `unidade`).
3. Crie `usePrecoNcmComparado`: lê `vw_preco_ncm_comparado` do NCM, dos países e do período.
4. Crie `GraficoPrecoNoTempo` (componentes da E321): eixo mensal; para cada país, uma linha cheia com o preço da estatística oficial e uma linha tracejada com o preço dos embarques registrados. A legenda escreve as duas origens por extenso.
5. Crie `usePrecoReferenciaNcm`: lê de `preco_referencia_ncm` as linhas do NCM, dos países e do período (`pais_origem_id, ano_mes, origem, valor_fob_usd, frete_usd, seguro_usd, peso_liquido_kg, quantidade_estatistica`), até 5.000 linhas. Crie em `precos.ts` a função pura `resumoPorPais(linhas)`: por país e por `origem`, preço por quilo = soma de `valor_fob_usd` ÷ soma de `peso_liquido_kg`; preço por unidade = soma de `valor_fob_usd` ÷ soma de `quantidade_estatistica`; frete por quilo = soma de `frete_usd` ÷ soma de `peso_liquido_kg`. É média ponderada pelo peso, não média das médias mensais.
6. Crie `TabelaPorPais`: país, preço por quilo da estatística oficial, preço por quilo dos embarques, diferença percentual entre os dois, preço por unidade, frete por quilo e seguro.
7. Crie `usePrecosEmbarquesNcm`: lê de `embarque_registro` até 2.000 registros do NCM no período com `preco_por_kg_usd` preenchido (`preco_por_kg_usd, origem_valor, data_registro, exportador_nome_bruto, fornecedor_id, pais_origem_id`). Crie em `precos.ts` a função pura `faixaDePrecos(valores)`: devolve o primeiro quartil, a mediana, o terceiro quartil e a lista de pontos fora, que são os que ficam além de 1,5 vez a distância entre o primeiro e o terceiro quartil. Com menos de 4 valores, devolve só os pontos, sem faixa.
8. Crie `FaixaEPontosFora`: a faixa entre os quartis, a linha da mediana e um ponto por embarque, com forma diferente para valor `declarado` e para `estimado_pela_fonte` ou `calculado`. O ponto fora mostra na dica o nome bruto do exportador e a data, com link para o fornecedor quando houver vínculo.
9. Para coordenador e administrador, ponha o botão "Atualizar da estatística oficial", que chama `fonte-comexstat` para o NCM, com `{ ncms: [<ncm>], paises, de, ate }` (`de` e `ate` em `AAAA-MM`, no máximo 36 meses), conforme `supabase/functions/fonte-comexstat/schema.ts` (E239).
10. Escreva os testes de `precos.ts` e da página.

**Detalhes que não podem faltar**
- Regra do contrato: a tela explica os limites. Ponha acima do gráfico, vindos de `src/locales/pt/inteligencia.json`: "O valor declarado no embarque pode estar abaixo do preço real de compra." e "A estatística oficial é agregada por NCM, país e mês: não identifica empresa e mistura produtos diferentes do mesmo NCM." Acrescente: "O mês mais recente pode estar incompleto."
- Caso real para o teste de `resumoPorPais`: em outubro de 2026, mochilas (NCM 4202.92.00) da China por Santa Catarina, via marítima, somaram FOB de US$ 11,6 milhões, frete de US$ 2,8 milhões e 3.622 toneladas (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 3, item A1). O resultado esperado é frete de US$ 0,77 por quilo e FOB de cerca de US$ 3,20 por quilo.
- Contraste real que a tela precisa deixar visível: no 52wmb, os embarques da Yiwu Higift para a XBZ no mesmo NCM estavam declarados entre 1,61 e 2,22 por quilo, e a página não informava a moeda (`HISTORICO.md`). Registro sem moeda não tem `preco_por_kg_usd` e não entra na faixa.
- A regra de 1,5 vez a distância entre quartis é convenção estatística da tela. Escreva-a na legenda: "ponto fora = além de 1,5 vez a distância entre os quartis".
- Divisão por zero (peso ou quantidade zerados): a célula mostra "sem dado", nunca zero nem infinito.
- Estados: sem NCM escolhido = "Busque um NCM para ver o preço médio."; sem preço = "Sem preço para este NCM.", com o botão de atualizar para quem pode; erro com "Tentar de novo".
- Papéis: todos leem (G11). `AvisoDeCobertura` compacto, com os limites `valor` e `corte`.

**Pronto quando**
- [ ] `BuscaNCM` acha por código e por descrição e grava o `ncm` na URL.
- [ ] O gráfico mostra, por país, a linha oficial e a linha dos embarques, com legenda escrita.
- [ ] `resumoPorPais` devolve 0,77 de frete por quilo e 3,20 de FOB por quilo no caso real acima (teste, com duas casas).
- [ ] `faixaDePrecos` marca o ponto fora em uma lista de teste e não marca nada com menos de 4 valores.
- [ ] Os dois textos de limite da regra do contrato estão na tela.
- [ ] O botão "Atualizar da estatística oficial" só aparece para coordenador e administrador.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/precos.test.ts src/features/inteligencia/__tests__/Precos.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como coordenador, abra `/inteligencia/precos`, busque 42029200, clique "Atualizar da estatística oficial" (com `supabase functions serve` no ar) e veja a linha oficial da China aparecer. Conferência: `select count(*) from preco_referencia_ncm where ncm_codigo = '42029200' and origem = 'comexstat';` é maior que zero.

**Não fazer**
- Não fazer média simples das médias mensais.
- Não converter moeda no navegador: só entram valores já em dólar (`valor_usd`, `preco_por_kg_usd`).
- Não criar o verificador de NCM (E439); aqui só nasce o `BuscaNCM`.

### E395 — Criar a tela de homologações da Anatel
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E097, E100, E103, E187, E196, E311, E313, E382
- **Contrato:** tela `/inteligencia/anatel`, componentes `TabelaHomologacoes`, `BuscaPorCNPJouFabricante` e `BotaoVincularFornecedor` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `homologacao_anatel` e `resolucao_entidade_fila` (`plano/contrato/dados_04_inteligencia.md`); funções `resolver_entidade` e `normalizar_nome_empresa` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/inteligencia/anatel/Anatel.tsx`, `src/features/inteligencia/components/TabelaHomologacoes.tsx`, `src/features/inteligencia/components/BuscaPorCNPJouFabricante.tsx`, `src/features/inteligencia/components/BotaoVincularFornecedor.tsx`, `src/features/inteligencia/hooks/useHomologacoes.ts`, `src/features/inteligencia/hooks/useResolverEntidade.ts`, `src/features/inteligencia/__tests__/Anatel.test.tsx`

**O que fazer**
1. Crie `useHomologacoes(filtros)`: lê `homologacao_anatel` com paginação no servidor (50 por página), da mais nova para a mais antiga em `data_homologacao`.
2. Crie `BuscaPorCNPJouFabricante`: um campo de texto e a alternância `tipo` (`cnpj` ou `fabricante`). Em `cnpj`, aceita 8 caracteres (raiz) ou 14 e filtra `solicitante_cnpj like '<texto>%'`. Em `fabricante`, filtra `fabricante_nome` com `ilike '%<texto>%'`. Filtros na URL: `q`, `tipo`, `importador` (uuid), `vinculo` (`todos`, `sem` ou `com`), `de`, `ate` e `tipo_produto`.
3. Crie `TabelaHomologacoes`. Colunas: data, número da homologação, solicitante (nome e CNPJ; link para o perfil quando há `importador_id`), fabricante (nome e país; link para `/fornecedores/:id` quando há `fornecedor_id`), modelo, nome comercial, tipo de produto, categoria e validade.
4. O nome do fabricante tem a ação "ver quem mais homologa com este fabricante", que troca os filtros para `tipo=fabricante` e `q=<nome>`.
5. Crie `useResolverEntidade` (a E397 reutiliza): chama `supabase.rpc('resolver_entidade', { fila_id, acao, alvo_id })` e, no sucesso, invalida as consultas de homologações, da fila, de exportadores e de relações.
6. Crie `BotaoVincularFornecedor`, nas linhas sem `fornecedor_id`, para comprador, coordenador e administrador. Ao abrir: peça o nome normalizado com `supabase.rpc('normalizar_nome_empresa', { nome: fabricante_nome })` e procure em `resolucao_entidade_fila` a linha com `tipo = 'fornecedor'`, esse `nome_normalizado` e `status = 'pendente'`.
7. Com a linha da fila encontrada, mostre a sugestão (nome do fornecedor de `sugestao_id` e a semelhança) e três opções: confirmar a sugestão, escolher outro fornecedor (seletor da E313) ou criar fornecedor novo. Cada uma chama `useResolverEntidade` com a ação correspondente: `confirmar` (`alvo_id` = `sugestao_id`), `escolher_outro` (`alvo_id` = o escolhido) ou `criar_novo` (`alvo_id` nulo).
8. Sem linha pendente na fila, mostre: "Este nome não tem pendência na fila. Se o vínculo estiver errado, desfaça em Fila de nomes.", com link para `/inteligencia/deduplicacao?tipo=fornecedor&q=<nome>`.
9. No topo da página, mostre "Base da Anatel atualizada em <data da última execução>", lida de `vw_fonte_saude`.
10. Escreva o teste: busca por raiz de CNPJ, busca por fabricante e vínculo pela fila.

**Detalhes que não podem faltar**
- `homologacao_anatel` só é gravada por função ou conector (observação do grupo G11). A tela nunca faz `update` em `fornecedor_id`: o vínculo sai de `resolver_entidade`, que atualiza os registros afetados e grava o apelido.
- Os valores de `acao` são quatro: `confirmar`, `escolher_outro`, `criar_novo` e `ignorar` (`plano/contrato/regras_complementares.md`).
- Busca por raiz: os oito primeiros caracteres do CNPJ acham matriz e filiais. Foi assim que o estudo achou as homologações da Liu Jiapei, pela raiz 01863445 (`HISTORICO.md`, seção "Homologações Anatel da Liu Jiapei").
- Exemplo real da ação "quem mais homologa": a Dongguan Chuangyizhe Technology Co., Ltd. é fabricante em 6 homologações da Liu Jiapei e em 7 da Brilhantina Comércio Importação e Exportação Ltda (CNPJ 11.186.619/0001-59).
- Texto fixo no topo: "Cada homologação liga o CNPJ que pediu ao fabricante estrangeiro. Só existe para produto com rádio ou telecomunicação, como carregador, caixa de som e fone sem fio."
- Fornecedor criado a partir da Anatel nasce com origem `anatel`; quem define é a função, não a tela.
- A evidência de fábrica é criada pelo conector (E242). A tela não insere em `fornecedor_classe_evidencia`.
- Estados: vazio = "Nenhuma homologação com estes filtros."; papéis: todos leem. `AvisoDeCobertura` compacto, só com o limite `nome`.

**Pronto quando**
- [ ] Buscar `01863445` em `tipo=cnpj` filtra pela raiz do CNPJ.
- [ ] Buscar "Chuangyizhe" em `tipo=fabricante` lista as homologações desse fabricante, de qualquer solicitante.
- [ ] Linha sem vínculo mostra `BotaoVincularFornecedor` só para comprador, coordenador e administrador.
- [ ] Confirmar a sugestão chama `resolver_entidade` e a linha passa a mostrar o fornecedor como link.
- [ ] Nenhuma chamada da tela faz `update` em `homologacao_anatel` (teste confere as chamadas).
- [ ] Os filtros ficam na URL.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Anatel.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: com a base carregada pelo conector (E242) ou com a demonstração, busque a raiz 01863445, clique no fabricante para ver os outros solicitantes e vincule um fabricante sem vínculo. Conferência: `select fabricante_nome, fornecedor_id from homologacao_anatel where solicitante_cnpj like '01863445%';` mostra `fornecedor_id` preenchido nas linhas do fabricante vinculado.

**Não fazer**
- Não baixar nem processar o arquivo da Anatel no navegador: é do conector `fonte-anatel` (E242).
- Não gravar direto em `homologacao_anatel`.
- Não criar aqui a tela completa da fila de nomes (E397).

### E396 — Criar os monitoramentos e o feed de achados
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E105, E196, E308, E311, E312, E313, E382, E384
- **Contrato:** tela `/inteligencia/monitoramentos`, componentes `ListaMonitoramentos`, `FormularioMonitoramento` e `FeedDeAchados` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `monitoramento` e `monitoramento_achado` (`plano/contrato/dados_04_inteligencia.md`); rotina `monitoramentos-rodar` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/inteligencia/monitoramentos/Monitoramentos.tsx`, `src/features/inteligencia/components/ListaMonitoramentos.tsx`, `src/features/inteligencia/components/FormularioMonitoramento.tsx`, `src/features/inteligencia/components/FeedDeAchados.tsx`, `src/features/inteligencia/hooks/useMonitoramentos.ts`, `src/features/inteligencia/hooks/useAchados.ts`, `src/features/inteligencia/schemas/monitoramento.ts`, `src/features/inteligencia/lib/frequencia.ts`, `src/features/inteligencia/__tests__/Monitoramentos.test.tsx`

**O que fazer**
1. Confira em `src/routes/papeisPorRota.ts` que a rota só aceita `buyer`, `coordinator` e `admin`. Os outros papéis caem no estado "sem permissão".
2. Crie o esquema `monitoramento.ts`: `nome` (obrigatório), `tipo` (domínio `tipo_monitoramento`), `importador_id`, `fornecedor_id`, `ncm_codigo`, `palavra_chave`, `fontes` (lista de uuid, ao menos uma), `frequencia_cron`, `ativo` e `notificar_usuarios`. Regra por tipo: `importador` exige `importador_id`; `fornecedor` exige `fornecedor_id`; `ncm` exige `ncm_codigo` de 4 a 8 dígitos; `palavra_chave` exige `palavra_chave` com 3 caracteres ou mais; `par_importador_fornecedor` exige os dois ids.
3. Crie `frequencia.ts`: converte a escolha da tela em expressão cron e de volta: diária `0 6 * * *`, semanal `0 6 * * 1` (padrão da tabela) e mensal `0 6 1 * *`. Outra expressão aparece como "personalizada" e pode ser digitada, com validação de cinco campos.
4. Crie `FormularioMonitoramento` (react-hook-form e zod): os campos mudam conforme o tipo; importador pelo `useImportadoresOpcoes`, fornecedor e usuários pelos seletores da E313, NCM pelo campo da E312, fontes com os nomes de `useFontesNomes`.
5. Crie `ListaMonitoramentos` com paginação no servidor: nome, tipo, alvo (importador, fornecedor, NCM ou palavra), fontes, frequência por extenso, chave de ativo, última rodada, resumo da última rodada (as chaves de `resumo_ultima_rodada`) e achados não vistos. Ações: editar e ativar ou pausar.
6. Crie `FeedDeAchados` com paginação no servidor, do mais novo para o mais antigo em `detectado_em`: ícone e rótulo do `tipo` (domínio `tipo_achado`), título, descrição, importador e fornecedor (links), os pares de `dados` e a data.
7. Ações de cada achado: "Marcar como visto" (grava `visto_por` com o usuário e `visto_em` com agora) e "Registrar ação" (grava `acao_tomada`, com as sugestões "virou cotação", "em diligência" e "descartado", e marca como visto).
8. Filtros do feed na URL: `visto` (`nao`, padrão, ou `todos`), `tipo`, `monitoramento`, `importador`, `de` e `ate`. Com `?achado=<id>`, role até o achado e destaque-o.
9. Com `?novo=1`, abra o formulário; `tipo`, `importador`, `fornecedor` e `ncm` na URL preenchem os campos.
10. Escreva o teste: validação por tipo, conversão da frequência e marcar achado como visto.

**Detalhes que não podem faltar**
- Quem roda os monitoramentos é a rotina `monitoramentos-rodar`, de hora em hora, respeitando a frequência de cada um. A tela só cadastra e mostra; não há botão "rodar agora" no contrato.
- Fonte paga na lista de fontes: mostre ao lado "cada rodada consulta fonte paga e conta no teto mensal dela". O teto é da fonte (E401).
- Não existe exclusão: o monitoramento é pausado com `ativo = false`.
- O achado `fornecedor_novo` corresponde à regra de alerta `FORNECEDOR_NOVO_DETECTADO` (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5). O aviso ao usuário é da rotina de alertas, não desta tela.
- Exemplo para o estado vazio: "Nenhum monitoramento. Crie o primeiro, por exemplo: fornecedores novos da XBZ, toda semana."
- `acao_tomada` é texto livre; as três sugestões só preenchem o campo.
- Estados nos dois blocos: carregando, vazio e erro, cada um por conta própria.
- `AvisoDeCobertura` compacto acima do feed.

**Pronto quando**
- [ ] Assistente, financeiro e leitor veem "sem permissão" na rota.
- [ ] Criar monitoramento do tipo `importador` sem importador é recusado com mensagem no campo.
- [ ] A frequência "semanal" grava `0 6 * * 1`, e `0 6 * * 1` lido do banco aparece como "semanal".
- [ ] "Marcar como visto" grava `visto_por` e `visto_em`, e o achado sai do filtro padrão.
- [ ] "Registrar ação" grava `acao_tomada`.
- [ ] `?achado=<id>` destaca o achado.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Monitoramentos.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como comprador, crie "Fornecedores novos da XBZ" (tipo importador, semanal, uma fonte) e pause. Conferência: `select nome, tipo, frequencia_cron, ativo from monitoramento;` mostra a linha com `0 6 * * 1` e `ativo = false`. Como leitor, a rota mostra "sem permissão".

**Não fazer**
- Não rodar monitoramento pela tela nem chamar `monitoramentos-rodar` do navegador: a função autentica como rotina.
- Não criar achado pela tela: quem grava é a rotina.
- Não apagar monitoramento nem achado.

### E397 — Criar a fila de nomes
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E098, E099, E100, E187, E311, E313, E382, E384, E395
- **Contrato:** tela `/inteligencia/deduplicacao`, componentes `FilaDeNomes`, `PainelComparacao` e `AcoesResolucao` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabela `resolucao_entidade_fila` (`plano/contrato/dados_04_inteligencia.md`); funções `resolver_entidade` e `desfazer_resolucao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/inteligencia/deduplicacao/Deduplicacao.tsx`, `src/features/inteligencia/components/FilaDeNomes.tsx`, `src/features/inteligencia/components/PainelComparacao.tsx`, `src/features/inteligencia/components/AcoesResolucao.tsx`, `src/features/inteligencia/hooks/useFilaDeNomes.ts`, `src/features/inteligencia/hooks/useCadastroSugerido.ts`, `src/features/inteligencia/hooks/useDesfazerResolucao.ts`, `src/features/inteligencia/lib/diferencaDeNomes.ts`, `src/features/inteligencia/__tests__/Deduplicacao.test.tsx`, `src/features/inteligencia/__tests__/diferencaDeNomes.test.ts`

**O que fazer**
1. Confira em `src/routes/papeisPorRota.ts` que a rota só aceita `buyer`, `coordinator` e `admin`.
2. Crie `useFilaDeNomes(filtros)`: lê `resolucao_entidade_fila` com paginação no servidor (50 por página), ordenada por `registros_afetados`, do maior para o menor. Filtros na URL: `tipo` (`importador`, `fornecedor`, `porto` ou `parceiro`; padrão `fornecedor`), `status` (domínio `status_resolucao`; padrão `pendente`), `fonte`, `q` (em `nome_bruto`) e `semelhanca_min`.
3. Crie `useCadastroSugerido(tipo, ids)`: busca em lote o nome do cadastro de cada `sugestao_id`, conforme o tipo: `importador_nacional.nome_comercial`, `fornecedor_exterior.nome_en`, `local_logistico.nome` ou `parceiro.razao_social`.
4. Crie `FilaDeNomes`: colunas nome bruto, fonte, sugestão (nome do cadastro sugerido), semelhança (em percentual, sem casas) e registros afetados. A linha escolhida abre o `PainelComparacao` ao lado; em tela estreita, abaixo.
5. Crie `PainelComparacao`. Lado esquerdo, o nome bruto: nome, nome normalizado, fonte e até cinco registros de exemplo de `embarque_registro` com aquele nome bruto (data, NCM, descrição, porto de origem e, para exportador, `exportador_endereco`). Lado direito, o cadastro sugerido: nome, apelidos confirmados (`fornecedor_alias` ou `importador_alias`), país e cidade, classe (fornecedor) ou CNPJs (importador). Crie `diferencaDeNomes.ts`: função pura que compara as palavras do nome normalizado bruto com as do nome do cadastro e devolve quais só existem de um lado. O painel destaca essas palavras.
6. Crie `AcoesResolucao`, com as cinco ações do contrato: "Confirmar sugestão" (`resolver_entidade` com `acao = 'confirmar'` e `alvo_id = sugestao_id`); "Escolher outro cadastro" (`escolher_outro`, com o `alvo_id` do seletor conforme o tipo: fornecedor, local e parceiro da E313; importador pelo `useImportadoresOpcoes`); "Criar cadastro novo" (`criar_novo`: a função cria o cadastro a partir do nome bruto); "Ignorar" (`ignorar`); e "Desfazer". Para os tipos `porto` e `parceiro`, a função só aceita `escolher_outro` e `ignorar`: não mostre as outras duas, e deixe a sugestão já escolhida no seletor.
7. Use `useResolverEntidade` (E395) para as quatro primeiras e crie `useDesfazerResolucao`, que chama `supabase.rpc('desfazer_resolucao', { fila_id })`.
8. Depois de resolver, mostre o aviso com o número devolvido pela função ("<n> registros ligados a <nome>") e o botão "Desfazer" no próprio aviso, por 10 segundos. Nas linhas já resolvidas (filtro `status` diferente de `pendente`) e com `desfeito_em` nulo, a ação "Desfazer" fica disponível. Depois de "Criar cadastro novo", mostre o link "Completar cadastro", para `/fornecedores/<resolvido_id>` ou para o perfil do importador.
9. Confirmar em lote: caixa de seleção nas linhas pendentes de importador e de fornecedor que têm sugestão, e o botão "Confirmar <n> sugestões". O diálogo lista os pares nome bruto e cadastro sugerido, com a semelhança, e pede a confirmação. A tela chama `resolver_entidade` com `confirmar` uma linha por vez, mostra o andamento e, no fim, quantas deram certo e quais falharam, com a mensagem de cada uma; falha em uma não para as outras.
10. Teclado: setas mudam a linha; Enter confirma a sugestão da linha em foco, depois de um diálogo de confirmação.
11. Escreva os testes da página (as cinco ações e o lote com uma falha) e de `diferencaDeNomes`.

**Detalhes que não podem faltar**
- Regras do contrato: a fila ordena por registros afetados, e confirmar refaz a consolidação só dos registros atingidos. A reconsolidação é feita pela função; a tela só invalida as consultas de `vw_importador_resumo`, `vw_importador_fornecedores`, `vw_fornecedor_resumo` e da fila.
- Só as sugestões podem ser confirmadas em lote; escolher outro, criar novo e ignorar são nome a nome.
- Em "Criar cadastro novo" e "Ignorar", `alvo_id` vai nulo.
- Nomes parecidos podem ser empresas diferentes. Texto fixo no painel: "Confira cidade, endereço e produtos antes de confirmar." Exemplo real de empresas diferentes com o mesmo fim de nome: "Yiwu Higift Import and Export Co Ltd" e "Yiwu Overflow Import and Export Co Ltd". Exemplo real da mesma empresa com escritas diferentes: "Lishui Qingtian Action Import & Export Co Ltd" e "LISHUI QINGTIAN ACTION IMPORT AND EXPORT CO LTD".
- "Ignorar" serve para o que não é nome de empresa, como consignatário "à ordem" (o conhecimento marítimo tem esse indicador: `pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 4).
- Nome de agente de carga: crie o cadastro e marque a classe depois, no perfil do fornecedor (E405). A fila não classifica.
- Erro da função: mostre o código `CX...` e a mensagem em português que ela devolve; a linha continua pendente.
- Sem sugestão (`sugestao_id` nulo): "Confirmar sugestão" fica desabilitada e o painel direito diz "Sem cadastro parecido".
- Estados: vazio em `pendente` = "Nenhum nome pendente."; papéis: comprador, coordenador e administrador (G11). `AvisoDeCobertura` compacto, só com o limite `nome`.

**Pronto quando**
- [ ] A fila abre em `tipo=fornecedor`, `status=pendente`, ordenada por registros afetados.
- [ ] "Confirmar sugestão" chama `resolver_entidade` e mostra o número de registros que a função devolveu.
- [ ] "Escolher outro cadastro", "Criar cadastro novo" e "Ignorar" chamam a mesma função com os parâmetros certos (teste confere as chamadas).
- [ ] Confirmar três sugestões em lote faz três chamadas; com a segunda falhando, as outras duas ficam resolvidas e a tela mostra a que falhou (teste).
- [ ] "Desfazer" chama `desfazer_resolucao` e a linha volta para pendente.
- [ ] O painel destaca as palavras diferentes entre os dois nomes.
- [ ] Leitor, assistente e financeiro veem "sem permissão".
- [ ] A tela não faz `update` em `embarque_registro`, `fornecedor_alias` nem `resolucao_entidade_fila`.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Deduplicacao.test.tsx src/features/inteligencia/__tests__/diferencaDeNomes.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: com um arquivo importado (E399) e nomes pendentes, confirme uma sugestão e desfaça em seguida. Conferência: `select status, resolvido_id, desfeito_em from resolucao_entidade_fila where id = '<id>';` mostra a linha resolvida depois de confirmar e, depois de desfazer, `desfeito_em` preenchido ou `status = 'pendente'`, conforme a E187.

**Não fazer**
- Não confirmar nada sem uma pessoa ver a lista: o lote só junta cliques, não decide.
- Não mesclar cadastros aqui: mescla é `mesclar_fornecedores`, na E388.
- Não comparar nomes com regra própria de semelhança: a semelhança é a coluna `similaridade`.

### E398 — Criar a importação de arquivo: envio, fonte e layout
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E106, E107, E196, E260, E261, E262, E308, E311, E314, E382, E384
- **Contrato:** tela `/inteligencia/importar`, componente `AssistenteImportacao` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `importacao_arquivo` e `layout_importacao` (`plano/contrato/dados_04_inteligencia.md`); tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`); função de borda `importar-arquivo-embarques` (`plano/contrato/integracoes.md`)
- **Arquivos:** `src/pages/inteligencia/importar/Importar.tsx`, `src/features/inteligencia/components/AssistenteImportacao.tsx`, `src/features/inteligencia/components/importacao/PassoEnviarArquivo.tsx`, `src/features/inteligencia/components/importacao/PassoFonteELayout.tsx`, `src/features/inteligencia/components/importacao/HistoricoImportacoes.tsx`, `src/features/inteligencia/hooks/useImportacoes.ts`, `src/features/inteligencia/hooks/useImportarArquivo.ts`, `src/features/inteligencia/lib/hashArquivo.ts`, `src/features/inteligencia/lib/colarTabela.ts`, `src/features/inteligencia/__tests__/ImportarEnvio.test.tsx`, `src/features/inteligencia/__tests__/colarTabela.test.ts`

**O que fazer**
1. Confira em `src/routes/papeisPorRota.ts` que a rota só aceita `buyer`, `coordinator` e `admin`.
2. Crie `useImportacoes(filtros)` e `HistoricoImportacoes`: tabela de `importacao_arquivo` com paginação no servidor, da mais nova para a mais antiga. Colunas: arquivo, fonte, layout, importador alvo, período, situação (rótulo do domínio `status_importacao_arquivo`), linhas (total, aceitas, duplicadas, com erro), quem enviou e quando terminou. Ação "Continuar" nas situações `enviado`, `mapeando` e `validado`; "Ver resultado" nas demais.
3. Crie `AssistenteImportacao` com os sete passos do contrato na barra de progresso: enviar arquivo, escolher fonte e layout, mapear colunas, pré-visualizar 20 linhas, validar, importar e resultado. O passo atual e a importação ficam na URL (`?importacao=<id>&passo=<n>`). Até o arquivo ser analisado (item 9), a URL traz só o passo. Nesta etapa, construa os passos 1 e 2; os passos 3 a 7 mostram "em construção" (E399).
4. Crie `useImportarArquivo`: um método por ação da função `importar-arquivo-embarques`: `analisar`, `mapear`, `validar`, `importar`, `erros` e `desfazer`. Os campos de entrada e saída são os de `supabase/functions/importar-arquivo-embarques/schema.ts` (E260 e E261): importe os tipos, não redigite.
5. `PassoEnviarArquivo`, aba "Arquivo": área de arrastar e soltar do componente de envio da E314, aceitando `.csv`, `.xlsx` e `.json` (os três formatos de `layout_importacao.formato`). Antes de enviar, calcule o SHA-256 no navegador com `hashArquivo.ts` (`crypto.subtle.digest`).
6. Com o hash, consulte `importacao_arquivo` por `hash_arquivo`. Se existir linha com situação diferente de `desfeito`, não envie: mostre "Este arquivo já foi importado em <data> por <pessoa>, na fonte <fonte>.", com o link para aquela importação.
7. Sem repetição, envie o arquivo para o bucket `importacoes` (o envio da E314 cria a linha em `anexo`, com `entidade_tipo = 'importacao_arquivo'` e `entidade_id` igual a um uuid gerado na tela, porque a importação ainda não existe) e guarde o `anexo_id` para o passo 2.
8. `PassoEnviarArquivo`, aba "Colar da tela": uma área de texto para colar linhas copiadas de uma tabela (separadas por tabulação) e a caixa "a primeira linha é o cabeçalho". `colarTabela.ts` transforma o texto em arquivo CSV em UTF-8, separado por ponto e vírgula, com aspas onde houver separador. O arquivo gerado segue o mesmo caminho do item 5 em diante (hash, conferência de repetido e envio).
9. `PassoFonteELayout`, primeira parte: (a) fonte: lista as fontes que têm ao menos um layout em `layout_importacao`, com o nome de `useFontesNomes`; (b) importador alvo, opcional, pelo `useImportadoresOpcoes`; (c) período do arquivo, opcional (`periodo_inicio` e `periodo_fim`). O botão "Ler arquivo" chama `analisar` com `{ anexo_id, fonte_id, alvo_importador_id, periodo_inicio, periodo_fim }`: a função cria a linha em `importacao_arquivo` e devolve `importacao_id`, `colunas`, `amostra` e `layout_sugerido`; grave o `importacao_id` na URL.
10. `PassoFonteELayout`, segunda parte, com a resposta: a lista de layouts da fonte, o marcado `padrao` primeiro, com o `layout_sugerido` já escolhido, cada um com "<n> de <m> colunas reconhecidas" (chaves de `mapeamento` iguais às colunas devolvidas), e a opção "Criar layout novo com este arquivo". O layout escolhido é o ponto de partida do mapeamento da E399.
11. Escreva os testes: arquivo repetido é barrado antes do envio; arquivo de importação desfeita é aceito; `colarTabela` gera o CSV esperado; o layout devolvido pela função aparece escolhido.

**Detalhes que não podem faltar**
- Esta tela é a porta de entrada dos dados do 52wmb, que não tem API documentada e protege o site contra robôs. O sistema não acessa o 52wmb: a pessoa exporta lá e envia aqui, ou cola o que vê na tela (`plano/01_ANALISE_DOS_SISTEMAS.md`, seção 2). Escreva isso no topo do passo 1.
- O formato e a cota de exportação do 52wmb não foram verificados (`pesquisa/01_logcomex_e_52wmb.md`, seção "52wmb: API e exportação"). Por isso a tela não presume colunas: se o cabeçalho não bater com o layout padrão, o caminho é "Criar layout novo com este arquivo".
- Regra do contrato: arquivo já importado, com o mesmo hash, é recusado. A unicidade no banco é por fonte e hash; a tela barra antes, e a função barra de novo. Se a função responder 409 `ARQUIVO_JA_IMPORTADO`, mostre a mesma mensagem do item 6.
- Arquivo cuja importação anterior está em `desfeito` pode entrar de novo: a função reaproveita a mesma linha de `importacao_arquivo`, que volta a `enviado`.
- O importador alvo serve para arquivo de um importador só, como o exportado da página da Liu Jiapei no 52wmb, que não traz coluna de importador. Escreva ao lado do período: "Informe até quando a fonte tinha dado. Exemplo: o 52wmb tinha dados da XBZ até 01/11/2025."
- Limites da função (E260): 20 MB e 200.000 linhas. Recuse antes de enviar o que passar de 20 MB. Erro dela aparece com a mensagem que ela devolver.
- "Colar da tela" é entrada de dados digitada pelo próprio usuário; não é exportação.
- Estados: histórico vazio = "Nenhum arquivo importado. Envie o primeiro."; erro de envio com "Tentar de novo", sem perder a fonte e o layout já escolhidos.

**Pronto quando**
- [ ] O assistente mostra os sete passos do contrato e guarda o passo na URL.
- [ ] Enviar duas vezes o mesmo arquivo mostra a mensagem de repetido, com data, pessoa e link, e não cria anexo novo.
- [ ] "Colar da tela" com três linhas e cabeçalho gera um CSV de quatro linhas (teste).
- [ ] O passo 2 lista só fontes que têm layout e mostra o layout padrão primeiro.
- [ ] A sugestão de layout mostra "<n> de <m> colunas reconhecidas".
- [ ] O histórico lista as importações com a situação e deixa continuar as incompletas.
- [ ] Leitor, assistente e financeiro veem "sem permissão".

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/ImportarEnvio.test.tsx src/features/inteligencia/__tests__/colarTabela.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: `supabase functions serve`, `npm run dev`; como comprador, em `/inteligencia/importar`, envie um CSV de teste com as colunas de um layout da E262, escolha a fonte, clique "Ler arquivo", escolha o layout e pare no passo 2. Conferência: `select nome_arquivo, hash_arquivo, status from importacao_arquivo order by created_at desc limit 1;` mostra a linha em `mapeando`. Envie o mesmo arquivo de novo: a tela recusa.

**Não fazer**
- Não ler nem interpretar o arquivo inteiro no navegador: a leitura de CSV e XLSX é da função (E260). O navegador só calcula o hash e monta o CSV do texto colado.
- Não inserir em `importacao_arquivo` pela tela: quem grava é a função.
- Não construir o mapeamento, a prévia, a validação e o resultado (E399).
- Não automatizar acesso ao 52wmb nem a outro site protegido.

### E399 — Completar a importação de arquivo: mapeamento, prévia, validação e resultado
- **Fase:** F23 · **Tipo:** front
- **Depende de:** E099, E106, E107, E260, E261, E262, E311, E398
- **Contrato:** passos de mapear, pré-visualizar, validar, importar e resultado do `AssistenteImportacao` da tela `/inteligencia/importar` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `layout_importacao`, `importacao_arquivo`, `importacao_arquivo_erro` e `embarque_registro` (`plano/contrato/dados_04_inteligencia.md`); função de borda `importar-arquivo-embarques`
- **Arquivos:** `src/features/inteligencia/components/importacao/PassoMapearColunas.tsx`, `src/features/inteligencia/components/importacao/PassoPrevia.tsx`, `src/features/inteligencia/components/importacao/PassoValidar.tsx`, `src/features/inteligencia/components/importacao/PassoImportar.tsx`, `src/features/inteligencia/components/importacao/PassoResultado.tsx`, `src/features/inteligencia/lib/camposDestinoEmbarque.ts`, `src/features/inteligencia/lib/csvErros.ts`, `src/features/inteligencia/schemas/layoutImportacao.ts`, `src/features/inteligencia/__tests__/ImportarMapeamento.test.tsx`, `src/features/inteligencia/__tests__/csvErros.test.ts`

**O que fazer**
1. Crie `camposDestinoEmbarque.ts`: a lista dos campos de `embarque_registro` que um arquivo pode preencher, com rótulo e grupo: `data_registro`, `data_embarque`, `data_chegada`, `id_externo`, `importador_nome_bruto`, `importador_cnpj`, `exportador_nome_bruto`, `exportador_endereco`, `fabricante_nome_bruto`, `notify_nome_bruto`, `agente_carga_nome_bruto`, `tipo_bl`, `bl_numero`, `bl_pai_numero`, `porto_origem_bruto`, `porto_destino_bruto`, `modal`, `navio`, `viagem`, `armador_bruto`, `codigo_hs`, `ncm_codigo`, `descricao_produto`, `quantidade`, `unidade_bruta`, `volumes`, `peso_bruto_kg`, `peso_liquido_kg`, `conteineres`, `tipo_conteiner`, `teus`, `fcl_lcl`, `valor_total`, `moeda_codigo`, `valor_usd`, `origem_valor`, `incoterm_codigo` e `frete_usd`. Acrescente o país de origem, que a função converte para `pais_origem_id`.
2. `PassoMapearColunas`: uma linha por coluna do arquivo, com o cabeçalho, três valores de amostra e a escolha do campo de destino ou "ignorar". Parte do `mapeamento` do layout escolhido. Abaixo, as transformações por campo que a função aceita (E260): data com `formato`, número com `separador_decimal` e `multiplicar`, lista com `separador`, mapa de valores e `valor_fixo`. Separador, codificação e linha do cabeçalho detectados aparecem para conferência; se o `schema.ts` da ação `mapear` não aceitar mudá-los, mostre só leitura e registre em "Achados".
3. Trave o avanço quando faltar o mínimo: uma coluna de data (`data_registro`, `data_embarque` ou `data_chegada`) e o importador (coluna `importador_nome_bruto` mapeada ou importador alvo escolhido no passo 2). A falta de exportador, NCM, peso, porto, país, descrição ou número do BL só avisa: "Sem <campo>: o registro entra, com o campo marcado como ausente."
4. Peça a moeda do valor: quando houver coluna de valor mapeada, o usuário escolhe entre uma moeda (grava valor fixo em `moeda_codigo`) e "moeda não informada pela fonte". E escolhe a origem do valor do arquivo: `declarado` ou `estimado_pela_fonte`.
5. Botão "Salvar como layout": valida o nome com `layoutImportacao.ts` e manda `salvar_layout: { nome, padrao }` na ação `mapear`; quem grava em `layout_importacao` é a função. Nome repetido na mesma fonte é atualizado pela função: pergunte antes se substitui.
6. `PassoPrevia`: usa a resposta da ação `mapear` (`{ importacao_id, mapeamento, transformacoes, salvar_layout? }`), que devolve as 20 primeiras linhas já transformadas, e mostra as 20 em duas faixas por linha: o valor original e o valor normalizado (data lida, número lido, NCM com a contagem de dígitos). Célula com problema fica marcada, com o motivo.
7. `PassoValidar`: chama a ação `validar`, que confere o arquivo inteiro sem gravar erro no banco, e mostra os totais (`linhas_total`, `linhas_validas` e `linhas_com_erro`) e a lista de erros devolvida, de até 200 (linha, coluna, valor e mensagem); acima disso, escreva "mostrando os primeiros 200". As duplicadas só se conhecem depois de importar. Botões: "Importar as <n> linhas válidas", "Voltar ao mapeamento" e "Baixar linhas com erro". `csvErros.ts` é uma função pura que recebe a lista de erros e monta no navegador um CSV com as colunas `linha;coluna;valor;mensagem`, em UTF-8 com BOM. Célula que começa com `=`, `+`, `-` ou `@` recebe um apóstrofo na frente, como faz `Promo_Supply_V2:src/lib/exportData.ts`.
8. `PassoImportar`: chama a ação `importar` (botão desabilitado enquanto roda). Se a resposta trouxer `proxima_linha`, chame de novo com `a_partir_da_linha` até ela não vir, mostrando o avanço. Termina na situação `concluido`, `concluido_com_erros` ou `falhou`. `PassoResultado`: totais finais (gravadas, duplicadas e com erro), a lista de `importacao_arquivo_erro` com paginação no servidor, "Baixar linhas com erro" (todas as páginas da tabela, pelo mesmo `csvErros.ts`) e três links: "Resolver nomes" (`/inteligencia/deduplicacao?fonte=<id>`), "Ver embarques importados" (`/inteligencia/embarques?fonte=<id>` com o período do arquivo) e o perfil do importador alvo. Texto: "Os registros entram na camada bruta. A passagem para a tabela de embarques roda a cada 10 minutos."
9. "Desfazer importação", no resultado e no histórico, para coordenador e administrador: diálogo de confirmação com o nome do arquivo, os totais e o motivo (obrigatório, 10 caracteres ou mais); chama a ação `desfazer` com `{ importacao_id, motivo }`; a situação vira `desfeito`. Diga no diálogo: "Os embarques trazidos por este arquivo saem da base. O arquivo fica guardado e pode ser importado de novo."
10. Escreva os testes: trava do mínimo, escolha da moeda, CSV de erros com proteção de fórmula e fluxo até o resultado com a função simulada.

**Detalhes que não podem faltar**
- Regras do contrato: mostrar as linhas com erro e deixar baixar só elas; permitir desfazer a importação inteira. O arquivo de erros é o único CSV montado no navegador nesta fase; ele contém só o que o próprio usuário enviou, com a mensagem do erro.
- O mínimo e o ideal de campos de um registro de embarque estão em `pesquisa/03_plataformas_de_dados_de_comercio.md`, seção A.
- No 52wmb, a página da Liu Jiapei mostrava fornecedor, data, porto, peso, valor e NCM, sem dizer a moeda (`HISTORICO.md`). Por isso a moeda é pergunta obrigatória e "não informada" é resposta válida: nesse caso o valor fica em `valor_total`, sem `valor_usd`.
- NCM de 4 dígitos é aceito e não é completado; a função grava `ncm_digitos`.
- A deduplicação é da função, pelo `hash_dedup`. Linha duplicada não é erro: conta em `linhas_duplicadas`.
- Desfazer é cancelar (grupo G11: coordenador e administrador). O comprador que enviou não desfaz; para ele, o botão não aparece.
- Clique duplo em "Importar" não importa duas vezes: o botão desabilita e a função é idempotente.
- Se a importação terminar em `falhou`, mostre o erro devolvido e o botão "Tentar de novo", que chama `importar` de novo para a mesma importação: o que já entrou não duplica.

**Pronto quando**
- [ ] Sem coluna de data mapeada, ou sem importador (coluna ou alvo), o passo 3 não avança e diz o que falta.
- [ ] Com coluna de valor mapeada, a moeda e a origem do valor são perguntadas.
- [ ] "Salvar como layout" grava a linha em `layout_importacao` e o layout aparece no passo 2 da próxima importação.
- [ ] A prévia mostra 20 linhas, com valor original e normalizado.
- [ ] "Baixar linhas com erro" gera o CSV com as quatro colunas, e a célula `=1+1` sai como `'=1+1` (teste).
- [ ] Depois de importar, o resultado mostra os totais e os três links.
- [ ] "Desfazer importação" só aparece para coordenador e administrador e muda a situação para `desfeito`.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/ImportarMapeamento.test.tsx src/features/inteligencia/__tests__/csvErros.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: continue a importação da E398 até o fim com um CSV de 10 linhas, duas delas com data inválida. O passo 5 mostra 8 válidas e 2 com erro; baixe os erros; importe. Conferência: `select status, linhas_total, linhas_ok, linhas_com_erro from importacao_arquivo order by created_at desc limit 1;` mostra `concluido_com_erros`, 10, 8 e 2; `select count(*) from importacao_arquivo_erro where importacao_id = '<id>';` devolve 2. Como coordenador, desfaça: a situação vira `desfeito`.

**Não fazer**
- Não validar nem normalizar linhas no navegador: prévia, validação e gravação são da função.
- Não gravar em `embarque_registro` nem em `fonte_item_bruto` pela tela.
- Não chamar `processar_itens_brutos` daqui: a passagem para a camada prata é da rotina `processar-itens-brutos` (E266).

### E400 — Criar a tela de fontes: lista, gaveta e execução manual
- **Fase:** F23 · **Tipo:** tela
- **Depende de:** E091, E092, E094, E196, E226, E227, E250, E308, E310, E311
- **Contrato:** tela `/inteligencia/fontes`, componentes `TabelaFontes`, `GavetaFonte` e `BotaoExecutarAgora` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `fonte_dados` e `fonte_execucao` (`plano/contrato/dados_04_inteligencia.md`); visão `vw_fonte_saude`; função de borda `saude` e as funções de fonte das seções 2.2 e 2.3 de `plano/contrato/integracoes.md`
- **Arquivos:** `src/pages/inteligencia/fontes/Fontes.tsx`, `src/features/inteligencia/components/TabelaFontes.tsx`, `src/features/inteligencia/components/GavetaFonte.tsx`, `src/features/inteligencia/components/BotaoExecutarAgora.tsx`, `src/features/inteligencia/hooks/useFontes.ts`, `src/features/inteligencia/hooks/useFonteExecucoes.ts`, `src/features/inteligencia/hooks/useVariaveisConfiguradas.ts`, `src/features/inteligencia/lib/funcaoDaFonte.ts`, `src/features/inteligencia/schemas/fonte.ts`, `src/features/inteligencia/__tests__/Fontes.test.tsx`

**O que fazer**
1. Confira em `src/routes/papeisPorRota.ts` que a rota só aceita `coordinator` e `admin`. Os demais papéis veem "sem permissão".
2. Crie `useFontes(filtros)`: junta `fonte_dados` (cadastro) com `vw_fonte_saude` (última execução, situação, erros em 24 horas, itens na fila, consumo do mês contra o teto), com paginação no servidor.
3. Crie `TabelaFontes`. Colunas: nome, código, categoria (domínio `categoria_fonte`), tipo (domínio `tipo_fonte`), paga, ativa, última execução, situação (domínio `status_execucao`), erros em 24 horas, itens na fila, frequência por extenso e credencial. Filtros na URL: `categoria`, `tipo`, `paga`, `ativa`, `situacao` e `fonte` (abre a gaveta).
4. Coluna credencial: mostre o nome de `variavel_segredo` e, ao lado, "configurada" ou "não configurada". Essa informação vem de `useVariaveisConfiguradas`, que chama a função `saude` por POST (só administrador recebe o detalhe). Para coordenador, mostre só o nome da variável e "só o administrador vê a situação".
5. Crie `GavetaFonte`, com as abas `configuracao` e `execucoes` nesta etapa (a E401 acrescenta `consumo` e `erros`).
6. Aba `configuracao`: `nome`, `url_base`, `url_documentacao`, `variavel_segredo` (só o nome), `configuracao` (pares de chave e valor), `frequencia_cron`, `limite_requisicoes`, `custo_por_consulta_usd`, `orcamento_mensal_usd`, `cobertura_md`, `termos_uso_md` e `ativa`. Só o administrador edita, com o esquema `fonte.ts`; o coordenador vê tudo em leitura.
7. Aba `execucoes`: tabela de `fonte_execucao` da fonte, com paginação no servidor, da mais nova para a mais antiga: início, duração, gatilho, situação, itens lidos, novos, atualizados, duplicados e com erro, créditos, custo, resumo do erro e quem pediu.
8. Crie `funcaoDaFonte.ts`: devolve o nome da função de borda que executa a fonte. A carga da E250 não grava o nome da função em `fonte_dados`; use um mapa local de código da fonte para função, só com as funções das seções 2.2 e 2.3 de `plano/contrato/integracoes.md`. Fonte de tipo `arquivo` ou `manual` não tem função.
9. Crie `BotaoExecutarAgora`: aparece na gaveta só quando a fonte está ativa, tem função e a função aceita chamada de usuário (no contrato: "Aut.: usuário" ou "manual"). Em câmbio, NCM, atributos, Anatel, feriados, defesa comercial e índice de frete, só o administrador vê o botão, e a chamada vai com corpo vazio. 409 mostra "Já está atualizando"; 429, "Atualizado há pouco: tente de novo em alguns minutos". Chama a função com o corpo do `schema.ts` dela e, ao terminar, recarrega as execuções. Fonte que só autentica como rotina mostra, no lugar do botão: "Roda sozinha: <frequência>. Última execução: <data>." Fonte de tipo `manual` mostra o link "Abrir consulta" para `url_base`. Fonte de tipo `arquivo` mostra o link para `/inteligencia/importar`.
10. Escreva o teste: papéis, credencial sem valor, edição só por administrador e os três casos de fonte sem botão (rotina, manual e arquivo).

**Detalhes que não podem faltar**
- Regra do contrato: a tela nunca mostra segredo. Mostra o nome da variável de ambiente e se ela está configurada. Não existe campo para digitar credencial; ela é gravada fora do sistema, em `supabase secrets`.
- Fonte paga, antes de executar: diálogo com o custo por consulta, o consumo do mês e o teto, e a caixa "Confirmo o gasto". Fonte no teto não executa: o botão fica desabilitado com "teto do mês atingido". Quem para a fonte é o executor comum (E226); a tela só mostra.
- Ligar fonte paga (`ativa = true`) gasta dinheiro: só administrador, com confirmação "Ligar <fonte>? Ela passa a consumir o orçamento de US$ <teto> por mês." Nenhuma fonte paga está contratada pelo plano (decisão D-11).
- Fonte sem variável configurada aparece como "não configurada" e o resto do sistema funciona sem ela (`plano/contrato/integracoes.md`, seção 6).
- Exemplos de fonte de consulta manual com link: habilitação no comércio exterior e registro de empresas da China, que têm captcha (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 10, linhas "Só consulta manual com link").
- `frequencia_cron` aparece por extenso (reuse `frequencia.ts` da E396) e, na dica, a expressão.
- A tela não tem `AvisoDeCobertura`; `cobertura_md` da fonte aparece na aba de configuração.
- Estados: carregando, vazio ("Nenhuma fonte cadastrada. A carga das fontes é da E250.") e erro.

**Pronto quando**
- [ ] Comprador, financeiro, assistente e leitor veem "sem permissão".
- [ ] A tabela lista as fontes com situação, erros e itens na fila.
- [ ] A coluna credencial mostra o nome da variável e nunca um valor; a resposta de `saude` usada na tela não contém valor de variável (teste).
- [ ] O coordenador não consegue editar nem ligar fonte; o administrador consegue.
- [ ] `BotaoExecutarAgora` não aparece em fonte que só autentica como rotina.
- [ ] O administrador atualiza câmbio, NCM e Anatel na hora; o coordenador não vê o botão nessas fontes.
- [ ] Executar uma fonte gratuita cria linha nova na aba de execuções.
- [ ] Fonte paga pede a confirmação de gasto antes de executar.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/Fontes.test.tsx` verde; `npm run typecheck`; `npm run lint`. Roteiro: como administrador, abra `/inteligencia/fontes`, abra a gaveta de uma fonte gratuita que aceita chamada manual (por exemplo, a do Comex Stat), clique "Executar agora" e veja a execução na aba. Conferência: `select f.codigo, e.gatilho, e.situacao from fonte_execucao e join fonte_dados f on f.id = e.fonte_id order by e.iniciada_em desc limit 1;` mostra o gatilho `manual`. Como comprador, a rota mostra "sem permissão".

**Não fazer**
- Não criar campo para digitar chave, token ou senha.
- Não chamar do navegador função que autentica por segredo de rotina.
- Não construir consumo, orçamento e erros (E401).
- Não cadastrar fonte nova pela tela: o catálogo vem da carga da E250.

### E401 — Completar a tela de fontes: consumo, orçamento e erros
- **Fase:** F23 · **Tipo:** front
- **Depende de:** E094, E163, E196, E321, E400
- **Contrato:** componente `GraficoConsumo` e as partes de erros e de consumo contra o teto da `GavetaFonte`, tela `/inteligencia/fontes` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); tabelas `fonte_consumo`, `fonte_execucao` e `fonte_dados` (`plano/contrato/dados_04_inteligencia.md`); tabela `regra_alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`); visão `vw_fonte_saude`
- **Arquivos:** `src/features/inteligencia/components/GraficoConsumo.tsx`, `src/features/inteligencia/components/GavetaFonte.tsx` (alterar), `src/features/inteligencia/hooks/useFonteConsumo.ts`, `src/features/inteligencia/hooks/useLimiteAlertaTeto.ts`, `src/features/inteligencia/lib/consumoPorDia.ts`, `src/features/inteligencia/__tests__/FontesConsumo.test.tsx`, `src/features/inteligencia/__tests__/consumoPorDia.test.ts`

**O que fazer**
1. Crie `useFonteConsumo(fonteId, mes)`: lê `fonte_consumo` da fonte no mês escolhido (`ocorrido_em` dentro do mês), com paginação no servidor para a tabela, e uma leitura só de `ocorrido_em`, `custo_usd` e `creditos` (até 5.000 linhas) para o gráfico.
2. Crie `consumoPorDia.ts`: função pura que agrupa as linhas por dia e devolve custo do dia, créditos do dia e custo acumulado no mês.
3. Crie `GraficoConsumo` (componentes da E321): barras do custo por dia, linha do acumulado e uma linha horizontal no valor de `orcamento_mensal_usd`. Para fonte que cobra em créditos e não em dólar, alterne para créditos.
4. Na `GavetaFonte`, acrescente a aba `consumo`: o resumo "US$ <gasto> de US$ <teto> (<percentual>%)", vindo de `vw_fonte_saude`; o seletor de mês (na URL, em `mes`); o `GraficoConsumo`; e a tabela de `fonte_consumo` (data, operação, descrição, créditos, custo, resultados e usuário).
5. Crie `useLimiteAlertaTeto`: lê em `regra_alerta` a regra de código `FONTE_PERTO_DO_TETO` e devolve o percentual de `parametros`. Use esse número para pintar o resumo de amarelo; não escreva 80 no código.
6. Estado "parada pelo teto": quando o gasto do mês alcança `orcamento_mensal_usd`, mostre no topo da gaveta e na linha da tabela de fontes: "Fonte parada: bateu o teto do mês. Volta a consultar quando o mês virar ou quando o teto for aumentado."
7. Edição do teto, só para administrador: campo `orcamento_mensal_usd` com confirmação "Mudar o teto de US$ <antes> para US$ <depois>?".
8. Acrescente a aba `erros`: as execuções da fonte com situação `falhou` ou `concluida_com_avisos`, com `erro_resumo`, `itens_com_erro` e a data; no topo, quantas execuções seguidas falharam e o número de itens na fila de processamento (de `vw_fonte_saude`).
9. Na `TabelaFontes`, acrescente a coluna "consumo do mês", com a barra do gasto contra o teto, só para fonte paga.
10. Escreva os testes de `consumoPorDia` e da gaveta: resumo, estado parado e limite lido da regra.

**Detalhes que não podem faltar**
- Regra do contrato: fonte paga para sozinha ao bater o teto mensal. A parada é do executor comum (E226); esta etapa mostra o estado e deixa o administrador mudar o teto.
- Aumentar o teto autoriza gasto. Só administrador muda, com a confirmação do item 7; a mudança entra na trilha de auditoria pelo gatilho da E205.
- As regras de alerta `FONTE_PERTO_DO_TETO` (80% por padrão) e `FONTE_FALHANDO` (três execuções seguidas) estão em `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5. O número vem da regra cadastrada, que o coordenador pode mudar em `/config/alertas`.
- Fonte sem teto (`orcamento_mensal_usd` nulo): o resumo mostra "sem teto definido" e, se a fonte for paga, o aviso "defina um teto antes de ligar".
- Exemplo para o teste: fonte com custo de US$ 0,008 por registro (o preço que a pesquisa registra para a Won.dev, em `pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 1) e 1.000 registros no dia somam US$ 8,00.
- `integracao_chamada_log` é tabela de infraestrutura, sem leitura pela tela. Os erros mostrados são os de `fonte_execucao`.
- Estados da aba `consumo`: sem consumo no mês = "Nenhum consumo neste mês."
- Papéis: coordenador vê tudo em leitura; administrador edita o teto.

**Pronto quando**
- [ ] A aba `consumo` mostra o resumo, o gráfico com a linha do teto e a tabela paginada.
- [ ] `consumoPorDia` soma 1.000 linhas de US$ 0,008 em US$ 8,00 no dia (teste).
- [ ] Com gasto igual ao teto, a gaveta e a tabela mostram "Fonte parada".
- [ ] O percentual de aviso vem de `regra_alerta`; mudando o parâmetro no teste, a cor muda no novo valor.
- [ ] Só o administrador vê o campo de teto, e a mudança pede confirmação.
- [ ] A aba `erros` lista as execuções com falha e a contagem de falhas seguidas.

**Como verificar**
`npm run test -- src/features/inteligencia/__tests__/FontesConsumo.test.tsx src/features/inteligencia/__tests__/consumoPorDia.test.ts` verde; `npm run typecheck`; `npm run lint`. Roteiro: como administrador, abra a gaveta de uma fonte paga da demonstração, aba Consumo, mude o teto e confirme. Conferência: `select codigo, orcamento_mensal_usd from fonte_dados where paga;` mostra o valor novo. Como coordenador, o campo de teto não aparece.

**Não fazer**
- Não implementar a parada pelo teto no front: é do executor de fonte (E226).
- Não criar o relatório de consumo das fontes pagas: é da E456.
- Não ler `integracao_chamada_log`.

## Anotações de quem escreveu a fase

Pontos ainda sem resposta no contrato. O executor relata na PR o que encontrar.

- E386 e E388: o contrato não diz o que as ações "promover exportador a candidato de contato" e "marcar para diligência" gravam. As etapas usam `fornecedor_exterior.status = 'em_avaliacao'`.
- E386: não há visão com a série mensal, os NCMs e os portos por importador. A etapa agrega no navegador as colunas `serie_mensal`, `ncms_principais` e `portos_origem` de `relacao_comercial`; o formato de `portos_origem` não está descrito.
- E387: as funções da Logcomex não têm modo de estimativa de custo; a da Won.dev tem (E258).
- E391: não há coluna que ligue o exportador ao fabricante dele. O grafo decide a coluna pela classe e não desenha essa ligação; fabricante conhecido só pela Anatel fica fora do grafo.
