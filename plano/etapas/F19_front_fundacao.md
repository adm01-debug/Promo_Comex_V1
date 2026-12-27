# F19 — Front: fundação

Objetivo da fase: montar o esqueleto do front no molde do `Promo_Supply_V2` e os componentes que todas as telas reutilizam. Antes desta fase precisam estar prontos: o repositório com Vite, lint e testes (F00); o banco com os tipos gerados, as sementes de um usuário por papel e as cargas do conhecimento (F01 a F13); a cópia do kit em `src/vendor/promo-tarefas/` (E020); e a função de borda `exportar-relatorio` (E282). No fim da fase: as 115 rotas do contrato existem e cada uma abre uma página provisória com os três estados; cliente Supabase, consultas, autenticação, layout, estados, tabela, formulários, seletores, arquivos, comentários, etiquetas, visões salvas, notificações, busca, dicas, idiomas, gráficos, mapa e tratamento de erros estão prontos para as fases F20 a F26. Como conferir a fase inteira: `npm run verificar` verde; `npm run build` gera um arquivo por página; o teste `src/routes/__tests__/rotasDoContrato.test.ts` conta 115 rotas; `/publico/cotacao/abc` abre sem login e sem menu; `/processos` sem sessão vai para `/entrar?redirect=%2Fprocessos`. A conferência visual com usuário real é feita na E317, primeira etapa em que existe tela de entrada: até lá, cada etapa prova o comportamento por teste com sessão simulada.

Contrato desta fase: `plano/contrato/telas_1_acesso_inicio_processos.md` (regras válidas para todas as telas e os 42 blocos `### tela:`), `plano/contrato/telas_2_inteligencia_fornecedores.md` (28 telas), `plano/contrato/telas_3_financeiro_simuladores_cadastros.md` (45 telas), `plano/contrato/dados_01_base_e_transversais.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/permissoes.md`, `plano/contrato/integracoes.md` (seções 1 e 6) e `plano/00_VISAO_E_ARQUITETURA.md` (seções 5 e 6). Molde: `pesquisa/08_padroes_do_ecossistema.md`, seções 1, 2.1, 4, 9.2 e 9.9.

## Regras comuns da fase

Valem para todas as etapas deste arquivo.

1. **Molde.** `SUP:` quer dizer arquivo do repositório `adm01-debug/Promo_Supply_V2`, branch `main`, lido no dia da execução. Copie do molde o que a etapa indicar e adapte só o que ela disser. Se o arquivo do molde estiver diferente do que a etapa descreve, vale o molde, e a diferença vai escrita na PR. Onde a etapa diz "sem arquivo de origem no molde", o componente é novo.
2. **Versões.** As da seção 1.1 da pesquisa 08 são as lidas em 27/12/2026. Instale a versão que o `package.json` do molde declarar no dia. Só npm: nada de `bun.lock`.
3. **Nomes.** Componente que o contrato nomeia usa o nome do contrato. Componente de base que o contrato não nomeia usa o nome dado nesta fase; não troque, porque as fases F20 a F26 chamam por esse nome.
4. **Nomes de banco vêm dos tipos gerados.** Coluna, visão, função e enum são os de `src/integrations/supabase/types.ts`. Faltou campo: pare, registre em `PROGRESSO.md` (seção "Achados") e não crie nada no banco.
5. **Textos.** Todo texto de tela fica em `src/locales/pt/<namespace>.json`. Até a E313, o componente importa o JSON direto; a E313 troca por `useTranslation`. Valores de domínio vêm de `src/dominio/valores.ts`.
6. **Testes.** Com Vitest e Testing Library, em pasta `__tests__` ao lado do código ou em arquivo `.test.tsx` ao lado da página; nenhum teste chama rede nem banco. A sessão é simulada por `src/test/renderComProvedores.tsx` (E300) e o banco por `src/test/supabaseSimulado.ts` (E298).
7. **Kit.** Nada em `src/vendor/promo-tarefas/` é editado, formatado, testado ou analisado pelo lint.
8. **Permissão.** A tela só esconde. Quem decide é o banco (RLS e funções). Exportar, baixar em lote e imprimir relatório não existem sem exceção vigente em `excecao_exportacao`.

### E295 — Alinhar dependências, versões e scripts do front com o molde do Supply
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E004, E006, E007, E008, E020
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (tecnologia e diferenças em relação ao molde); `pesquisa/08_padroes_do_ecossistema.md`, seções 1.1 (versões) e 1.2 (scripts)
- **Arquivos:** `package.json`, `package-lock.json`

**O que fazer**
1. Abra `SUP:package.json` ao lado do `package.json` do Comex. Para cada peça abaixo, instale o mesmo intervalo de versão que o molde declara no dia; os números são os lidos em 27/12/2026 e servem de conferência.
2. `dependencies`: `react` e `react-dom` `^19.3.1`; `@tanstack/react-query` `^5.108.9` e o pacote de persistência que o molde usa com ele; `@supabase/supabase-js` `^2.120.1`; `zustand` `^5.1.0`; `react-router-dom` `^7.18.8`; `react-hook-form` `^7.93.0`, `@hookform/resolvers` `^7.0.22`, `zod` `^4.6.7`; `recharts` `^3.11.3`; `@dnd-kit/core` `^6.3.1`, `@dnd-kit/sortable` `^10.0.0`, `@dnd-kit/utilities` `^3.2.2`; `@hello-pangea/dnd` `^18.0.1` (o quadro do kit usa); `date-fns` `4.4.0`, `react-day-picker` `^10.0.3`; `i18next` `^27.2.15`, `react-i18next` `^17.1.13`; `lucide-react` `^1.94.0`, `sonner` `^2.0.8`, `framer-motion` `^15.0.3`, `cmdk` `^1.1.1`, `@sentry/react` `^11.29.0`; e todos os pacotes `@radix-ui/react-*` que o molde declara (27 em 27/12/2026; por exemplo dialog `^1.3.6`, select `^2.5.1`, dropdown-menu `^2.3.1`, popover `^1.4.1`, tabs `^1.2.6`, tooltip `^1.5.1`).
3. `devDependencies`: `vite` `^8.4.4`, `@vitejs/plugin-react-swc` `^4.3.3`, `typescript` `~5.9.3`, `tailwindcss` `^4.3.5`, `@tailwindcss/postcss` `4.3.5`, `tailwindcss-animate` `^1.0.7`, `@tailwindcss/typography` `^0.5.20`, `vitest` `5.1.2` com `@vitest/coverage-v8`, `@testing-library/react` `^16.3.3`, `vitest-axe`, `@playwright/test` `^1.66.1`, `eslint` `^10.17.0`, `typescript-eslint` `^8.76.0` e os plugins de ESLint do molde (`react-hooks` `^7.1.1`, `react-refresh` `^0.5.8`, `jsx-a11y-x` `^0.2.1`; o nome completo de cada pacote está no `package.json` do molde).
4. Instale `maplibre-gl`, que não existe no molde: última versão estável, fixada sem `^`. Escreva a versão na PR.
5. Não instale do molde: `vite-plugin-pwa`, `jspdf`, `@lovable.dev/cloud-auth-js`, `lovable-tagger`, `artillery` e o detector de idioma do i18next. Nenhum deles está na tabela de tecnologia do Comex.
6. Scripts: os 11 da E004 ficam como estão, e nenhum script novo entra. Compare com os do molde (pesquisa 08, seção 1.2) e escreva na PR a equivalência: `dev`, `build`, `lint`, `typecheck` e `test` têm o mesmo nome; `test:e2e` do molde é `e2e` no Comex; `test:rls` é coberto por `teste:banco`; `test:coverage` roda por `npx vitest run --coverage`; `guards`, `contexto:*`, `automation:*` e `maintenance:*` não são copiados. Confira que `vite.config.ts` mantém `server.port = 8080`, como o molde.
7. Rode `npm install`, commite `package-lock.json` e confirme que não há `bun.lock`, `yarn.lock` nem `pnpm-lock.yaml` na raiz.
8. Rode `npm ls react react-dom`, `npm run typecheck`, `npm run test`, `npm run build` e `node scripts/check-promo-tarefas.mjs`.

**Detalhes que não podem faltar**
- Um gerenciador só: npm. O molde mantém bun e npm juntos; o Comex não (decisão registrada em `plano/00_VISAO_E_ARQUITETURA.md`, seção 5).
- O kit pede `date-fns` 3 e `framer-motion` 12 no hospedeiro; o molde roda com 4.4.0 e 15, e a pesquisa 08 (seção 1.1) marca essa compatibilidade como NÃO VERIFICADO. Siga o molde e prove com `npm run typecheck` e `npm run build` incluindo `src/vendor/promo-tarefas`. Se quebrar, pare, registre o erro exato em `PROGRESSO.md` ("Decisões pendentes do dono") e não edite a cópia do kit.
- Conflito de dependência par: não use `--force` nem `--legacy-peer-deps`. Pare e registre.
- Dependência fora desta lista só entra com o motivo escrito na PR. Biblioteca de tabela, de PDF e de estado global além do `zustand` não entram.
- `npm audit --omit=dev` com falha alta ou crítica vai para "Achados", com o nome do pacote.

**Pronto quando**
- [ ] A PR traz a tabela "peça, versão no molde, versão instalada" de todas as peças dos passos 2 a 4
- [ ] `package-lock.json` é o único arquivo de trava do repositório
- [ ] `npm ls react` mostra uma única versão de `react` e de `react-dom`
- [ ] `maplibre-gl` está fixado em versão exata
- [ ] `node scripts/check-promo-tarefas.mjs` termina com código 0
- [ ] O resultado da prova de compatibilidade do kit com `date-fns` 4 e `framer-motion` 15 está escrito na PR

**Como verificar**
```
npm ci
npm ls react react-dom @tanstack/react-query
npm run typecheck && npm run lint && npm run test && npm run build
node scripts/check-promo-tarefas.mjs; echo $?
ls bun.lock yarn.lock pnpm-lock.yaml 2>/dev/null | wc -l
```
Esperado: uma versão de cada pacote em `npm ls`; os quatro comandos sem erro; `0` na conferência do kit; `0` arquivos de trava alheios.

**Não fazer**
- Não configurar Tailwind nem copiar componentes do shadcn (E296).
- Não mexer em `.github/` (a integração contínua é da E468).
- Não editar `src/vendor/promo-tarefas/` para fazer o build passar.

### E296 — Configurar Tailwind, shadcn/ui, os tokens de design e os temas claro e escuro
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E020, E295
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md`, seções 1.1 (Tailwind e shadcn), 4.4 (o que o hospedeiro do kit precisa ter) e 9.2 (item 5); `plano/README.md`, seção 5, critérios de front e tela
- **Arquivos:** `postcss.config.js`, `components.json`, `src/styles/index.css`, `src/lib/utils.ts`, `src/components/ui/*`, `src/components/tema/ProvedorDeTema.tsx`, `src/components/tema/AlternadorDeTema.tsx`, `src/components/tema/__tests__/ProvedorDeTema.test.tsx`, `public/tema-inicial.js`, `index.html`, `src/main.tsx`

**O que fazer**
1. Copie de `SUP:` os arquivos `components.json` (estilo `default`, cor de base `slate`, variáveis CSS) e `postcss.config.js` (plugin `@tailwindcss/postcss` `4.3.5`).
2. Copie o CSS principal do molde (o arquivo que o `src/main.tsx` do molde importa, em `SUP:src/styles/`) para `src/styles/index.css`: importação do Tailwind `^4.3.5`, plugins `tailwindcss-animate` e `@tailwindcss/typography`, e os blocos `:root` e `.dark` com as variáveis (`--background`, `--foreground`, `--primary`, `--muted`, `--border`, `--ring`, `--radius`, `--chart-1` a `--chart-5` e as demais). Não renomeie variável: o kit lê esses nomes.
3. Copie `SUP:src/lib/utils.ts` (função `cn`) para `src/lib/utils.ts`.
4. Copie de `SUP:src/components/ui/` para `src/components/ui/`: todos os componentes que o `README.md` do kit lista como exigidos, e mais `button`, `input`, `label`, `textarea`, `select`, `checkbox`, `radio-group`, `switch`, `form`, `dialog`, `alert-dialog`, `sheet`, `popover`, `tooltip`, `hover-card`, `dropdown-menu`, `command`, `tabs`, `table`, `badge`, `card`, `skeleton`, `separator`, `scroll-area`, `avatar`, `calendar`, `breadcrumb`, `progress`, `sonner`, `accordion`, `collapsible`, `toggle-group`, `pagination` e `alert`.
5. Acrescente ao CSS, em `:root` e em `.dark`, os tokens próprios do Comex e exponha cada um como cor do Tailwind: saúde do processo (`--saude-verde`, `--saude-amarelo`, `--saude-vermelho`, `--saude-cinza`), severidade (`--severidade-informativa`, `-baixa`, `-media`, `-alta`, `-critica`) e faixa de free time (`--faixa-folga`, `-atencao`, `-vencendo`, `-vencido`).
6. Crie `ProvedorDeTema` com três escolhas (`claro`, `escuro`, `sistema`): grava em `localStorage` na chave `comex.tema` e põe ou tira a classe `dark` em `<html>`. Monte o provedor em `src/main.tsx`, em volta de tudo. Crie `AlternadorDeTema` (botão com menu das três escolhas).
7. Crie `public/tema-inicial.js`, carregado por `<script src="/tema-inicial.js">` no `<head>` de `index.html`: lê `comex.tema` e aplica a classe antes da primeira pintura.
8. Densidade: atributo `data-densidade` em `<html>`, com os valores `confortavel` (padrão) e `compacta`; `compacta` reduz as variáveis de altura de linha de tabela e de espaçamento de formulário.
9. Acrescente à página de estado da E006, abaixo do que ela já mostra, uma amostra com botão, campo, cartão, diálogo e os treze tokens novos, nos dois temas. Não tire o que `src/App.test.tsx` confere. A amostra sai na E301.

**Detalhes que não podem faltar**
- Script escrito dentro do `index.html` é proibido: a política de segurança de conteúdo do `vercel.json` (E483) barra. Por isso o arquivo em `public/`.
- Contraste mínimo de 4,5:1 para texto e de 3:1 para ícone e borda de campo, nos dois temas, em cada token novo. Confira com a ferramenta de contraste do navegador e cole os números na PR.
- Cor nunca é o único sinal: saúde, severidade e faixa aparecem sempre com ícone ou texto.
- Não carregue fonte de endereço externo. Use a pilha de fontes do molde e acrescente no fim `"PingFang SC", "Microsoft YaHei", "Noto Sans SC"`, para o chinês das telas públicas.
- Com `prefers-reduced-motion`, as animações ficam desligadas.
- Todo componente interativo mostra foco visível (`--ring`).
- Os arquivos de `src/components/ui/` são cópia do molde: ajuste só importação. Não reescreva.

**Pronto quando**
- [ ] `components.json` tem o mesmo estilo, a mesma cor de base e os mesmos caminhos do molde
- [ ] `src/components/ui/` tem todos os componentes exigidos pelo kit e os 34 listados no passo 4
- [ ] Trocar o tema muda a classe `dark` em `<html>`, a escolha continua depois de recarregar e a página não pisca no tema errado
- [ ] Os treze tokens novos existem em `:root` e em `.dark` e a PR traz o contraste medido de cada um
- [ ] `npm run typecheck` passa com `src/vendor/promo-tarefas` incluído
- [ ] A amostra não tem rolagem horizontal com 360 px de largura

**Como verificar**
`npm run test -- src/components/tema`, `npm run typecheck` e `npm run build` sem erro. `grep -c "<script>" index.html` devolve `0`. Roteiro: `npm run dev`, abrir `http://localhost:8080`, trocar o tema pelo `AlternadorDeTema`, recarregar e ver o mesmo tema; reduzir a janela para 360 px e ver a amostra sem barra horizontal.

**Não fazer**
- Não criar menu, cabeçalho ou layout (E302).
- Não gravar tema e densidade no banco (E309).
- Não recriar componente do shadcn com `@apply`.

### E297 — Criar a estrutura de pastas por funcionalidade e o alias de importação
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E002, E006, E007, E295
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 6 (estrutura do repositório); `pesquisa/08_padroes_do_ecossistema.md`, seções 1.3 (pastas e alias) e 9.2 (item 5)
- **Arquivos:** `src/features/<domínio>/{components,hooks,schemas,types}/.gitkeep`, `src/features/layout/.gitkeep`, `src/features/README.md`, `src/components/`, `src/pages/`, `src/routes/`, `src/hooks/`, `src/dominio/`, `src/lib/`, `src/stores/`, `src/i18n/`, `src/locales/{pt,en,zh}/`, `src/styles/`, `src/test/`, `tsconfig.json`, `tsconfig.app.json`, `vite.config.ts`, `eslint.config.js`

**O que fazer**
1. Crie em `src/features/` as vinte pastas de domínio da seção 6 de `plano/00_VISAO_E_ARQUITETURA.md`: `acesso`, `inicio`, `processos`, `pedidos`, `embarques`, `documentos`, `aduana`, `financeiro`, `custos`, `simulador`, `inteligencia`, `fornecedores`, `cotacoes`, `amostras`, `inspecoes`, `conhecimento`, `cadastros`, `config`, `publico` e `tarefas`. Cada uma com `components/`, `hooks/`, `schemas/` e `types/`, com um `.gitkeep`.
2. Crie também `src/features/layout/`, que existe no molde (`SUP:src/features/layout/`) e é usada na E302.
3. Crie as pastas que faltarem: `src/components/` (compartilhados), `src/pages/`, `src/routes/`, `src/hooks/`, `src/dominio/`, `src/lib/`, `src/stores/`, `src/i18n/`, `src/locales/pt/`, `src/locales/en/`, `src/locales/zh/`, `src/styles/` e `src/test/`.
4. Configure o alias único `@/*` → `./src/*`, copiando de `SUP:tsconfig.json` (`baseUrl` e `paths`, postos em `tsconfig.app.json`) e de `SUP:vite.config.ts` (`resolve.alias`). O bloco `test` do Vitest fica no mesmo `vite.config.ts` (E008) e herda o alias.
5. Em `tsconfig.app.json`, exclua os testes do kit (`src/vendor/promo-tarefas/**/*.test.*` e pastas `__tests__` dele). No ESLint, ignore `src/vendor/**` e `src/integrations/supabase/types.ts`. Confira que o `exclude` do Vitest (E008) continua com `src/vendor/**`.
6. Acrescente ao ESLint, com `no-restricted-imports`: (a) arquivo de `src/features/`, `src/components/` ou `src/lib/` não importa de `@/pages/`; (b) `@/vendor/promo-tarefas` só pode ser importado de `src/features/tarefas/` e de `src/pages/tarefas/`; (c) importação relativa que sobe dois níveis ou mais (`../../`) é erro: use `@/`.
7. Escreva `src/features/README.md`, em uma página: página fica em `src/pages/<pasta>/`; componente de domínio em `src/features/<domínio>/components/`, com o nome do contrato; consulta e mutação em `hooks/`; esquema zod em `schemas/`; tipo em `types/`; o que serve a mais de um domínio vai para `src/components/` ou `src/lib/`; teste em `__tests__/` ao lado do arquivo.

**Detalhes que não podem faltar**
- `layout` não está na lista de domínios de `plano/00_VISAO_E_ARQUITETURA.md`; vem do molde. Escreva isso na PR.
- No molde a pasta de autenticação é `features/auth`; no Comex é `features/acesso`. Os arquivos copiados do molde mantêm o nome do arquivo (`ProtectedRoute.tsx`, `authRoles.ts`).
- Nome de pasta em minúsculas, sem acento. Rota com hífen vira pasta com hífen (`recuperar-senha`).
- O `.gitkeep` sai da pasta quando o primeiro arquivo entra.
- Código novo de domínio vai em `features/`, como manda `SUP:DOCS/ADR/0001-feature-based-architecture.md`.
- Não crie pasta fora das listadas nos passos 1 a 3.

**Pronto quando**
- [ ] `ls -d src/features/*/ | wc -l` devolve 21 (vinte domínios e `layout`)
- [ ] Um teste de exemplo importa `@/lib/utils` e passa no `tsc`, no Vite e no Vitest
- [ ] Um arquivo de prova com cada uma das três importações proibidas faz o `npm run lint` falhar; o arquivo de prova não é commitado e a saída do lint vai na PR
- [ ] `npm run lint` e `npm run test` não entram em `src/vendor/`
- [ ] `src/features/README.md` existe e cita os sete lugares do passo 7

**Como verificar**
```
ls -d src/features/*/ | wc -l
npm run typecheck && npm run lint && npm run test
npm run build
```
Esperado: `21`; os comandos sem erro; nenhum caminho de `src/vendor/` na saída do lint e dos testes.

**Não fazer**
- Não mover nem reformatar a cópia do kit.
- Não criar página, rota ou componente (E301 em diante).
- Não criar um segundo alias além de `@/`.

### E298 — Criar o cliente Supabase com sessão protegida e identificador de requisição, e ligar os tipos gerados
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E012, E031, E295, E297
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md`, seção 1.4 (cliente Supabase e variáveis); `plano/contrato/integracoes.md`, seções 1 (erro em formato único) e 6 (variáveis públicas); `plano/contrato/dados_11_visoes_e_funcoes.md`, bloco "Padrões" (erro com código próprio `CX…`)
- **Arquivos:** `src/integrations/supabase/client.ts`, `src/integrations/supabase/types.ts` (gerado), `src/integrations/supabase/atalhos.ts`, `src/lib/secureStorage.ts`, `src/lib/requestId.ts`, `src/lib/api/erros.ts`, `src/lib/api/chamarFuncao.ts`, `src/lib/api/chamarBorda.ts`, `src/pages/_estado/PaginaDeEstado.tsx`, `src/main.tsx`, `src/App.tsx`, `src/App.test.tsx`, `src/test/supabaseSimulado.ts`, `src/lib/api/__tests__/erros.test.ts`, `src/integrations/supabase/__tests__/client.test.ts`

**O que fazer**
1. Copie `SUP:src/lib/secureStorage.ts` sem mudar a lógica: é ele que guarda a sessão cifrada no navegador.
2. Copie `SUP:src/integrations/supabase/client.ts` (`@supabase/supabase-js` `^2.120.1`): `createClient<Database>(VITE_SUPABASE_URL, VITE_SUPABASE_PUBLISHABLE_KEY, { auth: { storage: secureStorage, persistSession: true, autoRefreshToken: true }, global: { fetch: fetchComRequestId } })`.
3. Traga do molde a função `fetchComRequestId` (siga a importação dela a partir do `client.ts` do molde) para `src/lib/requestId.ts`: toda chamada leva o cabeçalho `x-request-id` com um UUID novo, e a função devolve esse valor para quem trata o erro.
4. Leia `VITE_SUPABASE_URL` e `VITE_SUPABASE_PUBLISHABLE_KEY` com `lerAmbiente()` de `src/lib/env.ts` (E012). Mova a página de estado da E006 de `src/App.tsx` para `src/pages/_estado/PaginaDeEstado.tsx`, sem mudar o texto. Em `src/main.tsx`: se `lerAmbiente()` devolver `ok: false`, desenhe só a `PaginaDeEstado`, que lista os nomes que faltam; se devolver `ok: true`, carregue `App` com `import()` dinâmico. Assim o `client.ts` nunca é avaliado sem as duas variáveis.
5. Rode o script de tipos da E031 e confira que `types.ts` traz tabelas, visões, funções e o enum `app_role`. Em `atalhos.ts`, crie os tipos `Linha<T>`, `Insercao<T>`, `Alteracao<T>`, `LinhaDeVisao<V>`, `ArgsDeFuncao<F>`, `RetornoDeFuncao<F>` e `AppRole`, todos derivados de `Database`.
6. Em `src/lib/api/erros.ts`, crie a classe `ErroDeApi` (`codigo`, `mensagem`, `campos`, `requestId`, `status`) e a função `traduzirErro`: código começado por `CX` usa a mensagem que veio do banco; `42501`, HTTP 401 e 403 viram "Você não tem permissão para esta ação."; `23505` vira "Já existe um registro com esses dados."; `23503` vira "Este registro está ligado a outro e não pode ser alterado assim."; falha de rede vira "Sem conexão com o servidor. Confira a internet e tente de novo."; o resto vira "Não foi possível concluir. Tente de novo."
7. Crie `chamarFuncao(nome, args)` sobre `supabase.rpc`, com argumentos e retorno tipados, e `chamarBorda(nome, corpo)` sobre `supabase.functions.invoke`. Em erro HTTP de função de borda, leia o corpo `{ code, message, fields, requestId }` e monte o `ErroDeApi`, com `campos` preenchido quando o status é 422.
8. Crie `src/test/supabaseSimulado.ts`: cliente de teste que responde a `from`, `rpc`, `functions.invoke`, `storage`, `auth` e canal Realtime com dados em memória e registra as chamadas feitas.
9. Escreva os testes: opções do cliente, cabeçalho `x-request-id`, cada caso de `traduzirErro` e o 422 de `chamarBorda`. Ajuste `src/App.test.tsx` para o novo lugar da página de estado; os dois testes da E008 continuam passando.

**Detalhes que não podem faltar**
- No front só entra a chave publicável. `SUPABASE_SERVICE_ROLE_KEY` nunca aparece em `src/` nem em variável `VITE_`.
- Um cliente só: todo arquivo importa de `@/integrations/supabase/client`. Regra de ESLint proíbe `createClient` fora desse arquivo e de `src/test/`.
- `types.ts` é gerado: não edite. Se faltar coluna, o defeito está na migração.
- Leitura por visão e escrita por função. Gravação direta em tabela só nas pessoais e simples: `visao_salva`, `preferencia_usuario`, `comentario`, `anexo`, `etiqueta_vinculo` e as que a etapa da tela citar.
- O `requestId` acompanha o erro até a tela, para o suporte achar o log.
- Nunca use `console.log` com sessão, token ou corpo de erro.
- As fases seguintes testam com `supabaseSimulado.ts`; a E461 completa o arquivo, não cria outro.

**Pronto quando**
- [ ] Com o banco local no ar, um `select` em `moeda` devolve linhas tipadas por `Linha<'moeda'>`
- [ ] Toda chamada ao Supabase leva `x-request-id` (teste)
- [ ] A sessão não aparece em claro no armazenamento do navegador (cópia fiel do `secureStorage` do molde)
- [ ] `traduzirErro` cobre `CX…`, `42501`, `23505`, `23503`, rede e 422 de função de borda
- [ ] `grep -RIn "service_role" src/` não devolve linha
- [ ] O lint acusa `createClient` em arquivo fora de `client.ts`

**Como verificar**
```
supabase start && supabase db reset
npm run test -- src/integrations src/lib/api
npm run typecheck
grep -RIn "service_role\|SERVICE_ROLE" src/ | wc -l
```
Esperado: testes verdes, tipos sem erro e `0` no `grep`.

**Não fazer**
- Não criar provedor de autenticação nem guarda de rota (E300).
- Não configurar o TanStack Query (E299).
- Não editar `types.ts` à mão.

### E299 — Configurar o TanStack Query: chaves, erro padrão, invalidação e persistência
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E295, E296, E298
- **Contrato:** `plano/README.md`, seção 5 ("Dados por TanStack Query"); `plano/contrato/telas_1_acesso_inicio_processos.md`, regras válidas para todas as telas ("toda ação que grava mostra confirmação de sucesso ou o motivo da falha"); `pesquisa/08_padroes_do_ecossistema.md`, seção 1.1
- **Arquivos:** `src/lib/query/clienteDeConsulta.ts`, `src/lib/query/chaves.ts`, `src/lib/query/invalidar.ts`, `src/lib/query/persistencia.ts`, `src/lib/avisos.ts`, `src/App.tsx`, `src/lib/query/__tests__/clienteDeConsulta.test.ts`, `src/lib/query/__tests__/persistencia.test.ts`

**O que fazer**
1. Procure `new QueryClient(` em `SUP:src/` e use o arquivo do molde como ponto de partida (`@tanstack/react-query` `^5.108.9`). O que esta etapa fixa vale sobre o molde; a diferença vai na PR.
2. Em `clienteDeConsulta.ts`, crie o `QueryClient` com `staleTime` de 30 segundos, `gcTime` de 5 minutos e `retry` de até 2 vezes, só para falha de rede e HTTP 5xx. Nunca repita em `ErroDeApi` com código `CX…`, `42501`, 401, 403, 404 ou 422.
3. Em `src/lib/avisos.ts`, crie `avisar.sucesso(texto)`, `avisar.erro(erro)` e `avisar.info(texto)` sobre o `toast` do `sonner` `^2.0.8`; `avisar.erro` recebe `ErroDeApi`, mostra a mensagem traduzida e, em letra menor, o `requestId`. Monte o `Toaster` de `@/components/ui/sonner` uma vez, em `src/App.tsx`.
4. No `MutationCache`: em erro, chame `avisar.erro`, salvo quando a mutação declara `meta: { erroNaTela: true }`; em sucesso, se houver `meta.sucesso` (texto), chame `avisar.sucesso`. No `QueryCache`: em erro, não avise; quem mostra é o estado de erro da tela.
5. Em `chaves.ts`, crie a fábrica de chaves. Toda chave é `[domínio, recurso, parâmetros]`, com `domínio` igual ao nome da pasta em `src/features/` (ou `referencia` para tabelas de referência). Exemplos: `chaves.processos.lista(filtros)` devolve `['processos','lista',filtros]`; `chaves.referencia('moeda')` devolve `['referencia','moeda']`. Parâmetros entram normalizados: chaves em ordem alfabética e sem `undefined`.
6. Em `invalidar.ts`, crie `invalidarDominio(dominio)`, `invalidarRecurso(dominio, recurso)` e `aoGravar(dominios)`, para usar em `onSuccess` das mutações.
7. Em `persistencia.ts`, crie o provedor de consultas com persistência (`PersistQueryClientProvider`), montado em `src/App.tsx` em volta do conteúdo, com armazenamento em `localStorage`, validade de 24 horas e `buster` formado por `__APP_VERSION__` (E006) e pelo id do usuário. `shouldDehydrateQuery` só deixa passar consulta com `meta: { persistir: true }`.
8. Crie `limparCacheDeConsultas()`: `queryClient.clear()` e remoção da chave persistida. A E300 chama ao sair.
9. Escreva os testes: regra de repetição, aviso de erro e de sucesso por `meta`, o que entra e o que não entra na persistência, e a limpeza.

**Detalhes que não podem faltar**
- O padrão é não persistir. Só leva `meta.persistir` o que é referência e não é sensível: moeda, país, UF, incoterm, unidade de medida, tipo de contêiner, etapas do Kanban, dicas e glossário, com `staleTime` de 1 hora.
- Nunca persista perfil, notificações, pagamentos, câmbio, custos, dados bancários nem nada de `plano/contrato/dados_09_financeiro_custos.md`.
- Listas paginadas usam `placeholderData: keepPreviousData`, para a tabela não piscar ao trocar de página.
- O `signal` do `queryFn` é repassado ao Supabase com `abortSignal`, para cancelar consulta velha.
- Atualização otimista só onde a etapa da tela pedir, sempre com desfazer em caso de erro.
- Tempo real invalida a consulta; não escreve no cache (regra da E310).
- Chave escrita à mão em `useQuery` é proibida: sempre pela fábrica.

**Pronto quando**
- [ ] O provedor de consultas, com a persistência, e o `Toaster` estão montados em `src/App.tsx`
- [ ] Erro `CX001` simulado não é repetido; erro de rede é repetido duas vezes (teste)
- [ ] Mutação com erro mostra aviso; com `meta.erroNaTela` não mostra (teste)
- [ ] Depois de consultar com e sem `meta.persistir`, o `localStorage` guarda só a primeira (teste)
- [ ] `limparCacheDeConsultas()` esvazia a memória e o `localStorage` (teste)
- [ ] `chaves.ts` devolve a mesma chave para filtros iguais em ordem diferente (teste)

**Como verificar**
```
npm run test -- src/lib/query
grep -RIn "queryKey: \[" src --include=*.ts --include=*.tsx | grep -v "src/lib/query" | grep -v "src/vendor" | wc -l
```
Esperado: testes verdes e `0` chaves escritas à mão.

**Não fazer**
- Não criar hooks de domínio: cada fase cria os seus.
- Não ligar Realtime (E310).
- Não persistir consulta que não esteja na lista de referência.

### E300 — Criar a autenticação: sessão, empresa atual, papéis e guarda de rota
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E018, E019, E025, E030, E031, E298, E299
- **Contrato:** função `perfil_atual` (`plano/contrato/dados_11_visoes_e_funcoes.md`); papéis e tabela "Funções de autorização" (`plano/contrato/permissoes.md`); nomes dos papéis e funções do molde (`plano/contrato/dados_00_convencoes.md`, seção 5); `pesquisa/08_padroes_do_ecossistema.md`, seções 2.1, 2.4 e 9.9
- **Arquivos:** `src/features/acesso/types/authRoles.ts`, `src/features/acesso/schemas/perfilAtual.ts`, `src/features/acesso/hooks/useAuth.tsx`, `src/features/acesso/hooks/usePermissoes.ts`, `src/features/acesso/components/ProtectedRoute.tsx`, `src/stores/empresaAtual.ts`, `src/test/renderComProvedores.tsx`, `src/features/acesso/__tests__/ProtectedRoute.test.tsx`, `src/features/acesso/__tests__/useAuth.test.tsx`

**O que fazer**
1. Adapte `SUP:src/features/auth/types/authRoles.ts` para `authRoles.ts`: `AppRole` é o enum `app_role` dos tipos gerados (`admin`, `coordinator`, `buyer`, `finance`, `viewer`, `diretor`, `assistente`) e `ROTULO_DO_PAPEL` traduz para administrador, coordenador, comprador, financeiro, leitor, diretor e assistente. Não copie o papel `supplier` do molde: ele não existe no enum.
2. Em `perfilAtual.ts`, escreva o esquema zod do JSON que `perfil_atual()` devolve (perfil, papéis e empresas). O formato é o da função criada na E025: leia a migração e o teste pgTAP dela antes de escrever.
3. Adapte o `useAuth` do molde (em `SUP:src/features/auth/`) para `useAuth.tsx`, com `AuthProvider` e `useAuth()`: `supabase.auth.getSession()` na partida e `onAuthStateChange` depois. Com sessão, uma consulta `chaves.acesso.perfil(userId)` chama `perfil_atual()` e `current_tenant_id()`. No lugar das quatro leituras do molde (`profiles`, `user_roles`, `current_tenant_id`, `user_tenants`), o Comex usa essas duas funções.
4. `useAuth()` expõe: `loading`, `session`, `user`, `perfil`, `papeis`, `empresas`, `empresaAtual`, `hasRole(papeis)`, `trocarEmpresa(id)`, `entrar(email, senha)` (chama `supabase.auth.signInWithPassword`) e `sair()`.
5. Em `src/stores/empresaAtual.ts` (`zustand` `^5.1.0`, com `persist`), guarde o `tenant_id` escolhido. Valor inicial: o de `current_tenant_id()`. Se o valor salvo não estiver em `empresas`, volte ao inicial.
6. Em `usePermissoes.ts`, chame uma vez por sessão, com `staleTime` infinito, as cinco funções do banco `comex_ve_financeiro`, `comex_edita_financeiro`, `comex_ve_dado_bancario`, `comex_pode_forcar_etapa` e `comex_pode_configurar`, e devolva `{ veFinanceiro, editaFinanceiro, veDadoBancario, podeForcarEtapa, podeConfigurar }`. Enquanto carrega, todas valem falso.
7. Adapte `SUP:src/features/auth/components/ProtectedRoute.tsx`, com a prop `requiredRole?: AppRole[]`. Ordem: carregando sessão ou perfil, mostra esqueleto; sem sessão, `<Navigate to="/entrar?redirect=<rota atual codificada>" replace />`; sessão sem nenhum papel, vai para `/sem-acesso` (salvo se já está nela); com `requiredRole` e sem `hasRole`, mostra "Seu papel não alcança esta tela." no lugar da página (a E303 troca pelo componente de estado); nos demais casos, mostra os filhos.
8. `sair()`: `supabase.auth.signOut()`, `limparCacheDeConsultas()`, limpeza do `empresaAtual` e recarga em `/entrar` com `window.location.assign`, para não sobrar dado em memória.
9. Crie `src/test/renderComProvedores.tsx`: desenha um componente com `QueryClient` novo, `MemoryRouter` e um `AuthProvider` de teste que recebe `papeis`, `empresas` e `sessao`. Escreva os testes dos cinco caminhos do `ProtectedRoute`, de `hasRole`, da troca de empresa e de `sair()`.

**Detalhes que não podem faltar**
- Tire do `ProtectedRoute` copiado o trecho de segundo fator (TOTP e WebAuthn): não está no contrato do Comex. Escreva na PR que foi tirado.
- Um usuário pode ter mais de um papel: `hasRole` recebe uma lista e devolve verdadeiro se ele tiver qualquer um.
- Dentro do `onAuthStateChange`, só atualize estado. Chamada ao Supabase dentro desse aviso pode travar o cliente; as consultas rodam em efeito separado.
- Empresa atual não muda o que o RLS deixa ver (o isolamento é pelo grupo, `tenant_in_my_group`). Ela serve de filtro padrão nas listas e de `tenant_id` nas criações que aceitam. Ao trocar, invalide todas as consultas.
- HTTP 401 em qualquer chamada: tente `supabase.auth.refreshSession()` uma vez; se falhar, chame `sair()` guardando a rota em `redirect`.
- Se o JSON de `perfil_atual()` não passar no esquema, mostre tela de erro com o `requestId`; nunca tela em branco.
- A tela não lê `user_roles` nem monta matriz de permissão própria: papéis vêm de `perfil_atual()` e as respostas de permissão vêm das funções do banco.

**Pronto quando**
- [ ] Sem sessão, rota protegida leva a `/entrar?redirect=` com a rota pedida (teste)
- [ ] Sessão sem papel leva a `/sem-acesso` (teste)
- [ ] Papel fora de `requiredRole` vê a mensagem de papel insuficiente; papel dentro vê a página (teste)
- [ ] `usePermissoes` faz uma chamada por função por sessão, e não uma por componente (teste conta as chamadas)
- [ ] `sair()` encerra a sessão, esvazia o cache e o `empresaAtual` (teste)
- [ ] O `ProtectedRoute` não tem código de segundo fator nem o papel `supplier`

**Como verificar**
`npm run test -- src/features/acesso` verde; `npm run typecheck` e `npm run lint` sem erro. No banco local: `select perfil_atual();` com um usuário das sementes da E031 devolve o JSON que o esquema zod aceita (cole o JSON e o resultado do `parse` na PR). A conferência pela tela fica para a E317.

**Não fazer**
- Não criar as telas de entrada, senha e sem acesso (E317 a E319).
- Não criar o roteador (E301).
- Não criar papel novo nem tabela de permissão no front.

### E301 — Criar o roteador com todas as rotas do contrato, carregadas sob demanda, e os papéis por rota
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E013, E296, E297, E300
- **Contrato:** os 115 blocos `### tela:` de `plano/contrato/telas_1_acesso_inicio_processos.md` (42), `plano/contrato/telas_2_inteligencia_fornecedores.md` (28) e `plano/contrato/telas_3_financeiro_simuladores_cadastros.md` (45), campos rota, "Nome" e "Papéis"; `pesquisa/08_padroes_do_ecossistema.md`, seção 9.9
- **Arquivos:** `src/routes/AppRoutes.tsx`, `src/routes/papeisPorRota.ts`, `src/routes/tituloDaRota.ts`, `src/locales/pt/rotas.json`, `src/components/RouteSkeleton.tsx`, `src/pages/_provisoria/PaginaProvisoria.tsx`, as 115 páginas da tabela abaixo, `src/features/layout/components/LayoutAutenticado.tsx`, `src/features/layout/components/LayoutPublico.tsx`, `src/App.tsx`, `src/App.test.tsx`, `src/routes/__tests__/rotasDoContrato.test.ts`

**Correções das simulações (valem sobre o texto abaixo)**
- Papéis novos: simulador (três rotas) só para comprador, coordenador, financeiro, diretor e administrador; câmbio, numerários, despesas, custos, tradings e as abas Financeiro e Custos incluem o comprador, em leitura. Vale a linha "Papéis" do contrato atual.

**O que fazer**
1. Adapte `SUP:src/routes/papeisPorRota.ts`. Declare as listas nomeadas, com valores do enum `app_role`: `ROLES_TODOS` (`admin`, `diretor`, `coordinator`, `buyer`, `finance`, `assistente`, `viewer`); `ROLES_COMPRA` (`admin`, `coordinator`, `buyer`); `ROLES_FINANCEIRO` (`admin`, `diretor`, `coordinator`, `finance`); `ROLES_CAMBIO` (`admin`, `diretor`, `finance`); `ROLES_TESOURARIA` (`admin`, `coordinator`, `finance`); `ROLES_PLANEJAMENTO` (`admin`, `diretor`, `coordinator`, `buyer`, `finance`); `ROLES_CONTRATOS` (`admin`, `diretor`, `coordinator`, `buyer`); `ROLES_CONFIG` (`admin`, `coordinator`); `ROLES_FISCAL` (`admin`, `finance`); `ROLES_DIRECAO` (`admin`, `diretor`); `ROLES_ADMIN` (`admin`). Declare `PAPEIS_POR_HREF: Readonly<Record<string, AppRole[]>>` com uma entrada para cada rota da tabela que tem lista, `ROTAS_PUBLICAS` com as sete marcadas "pública" e `ROTAS_SO_SESSAO` com `/sem-acesso`.
2. Crie `src/locales/pt/rotas.json`: a chave é a rota e o valor é o texto do campo "Nome" do bloco `### tela:`. Crie `tituloDaRota(rota)`, que lê esse JSON direto (a chave tem `/` e `:`, que o `t()` do i18next não aceita).
3. Copie do molde o `RouteSkeleton` (procure `RouteSkeleton` em `SUP:src/`): um `Suspense` com esqueleto nas variantes `table`, `kanban`, `form` e `dashboard`.
4. Crie `PaginaProvisoria`, com a prop `rota`. Ela mostra o título da rota e os três estados: com `?estado=carregando`, um esqueleto; com `?estado=erro`, a mensagem "Não foi possível carregar <título>." e o botão "Tentar de novo", que tira o parâmetro; sem parâmetro, o estado vazio com a frase "A tela <título> ainda não foi construída." e o botão "Voltar ao painel".
5. Para cada linha da tabela, crie o arquivo da página em `src/pages/`, com `export default` de um componente que desenha `<PaginaProvisoria rota="<rota>" />`.
6. Crie `LayoutAutenticado` e `LayoutPublico` só com `<Outlet />` dentro de `<main>` (a E302 completa o primeiro).
7. Adapte `SUP:src/routes/AppRoutes.tsx` (`react-router-dom` `^7.18.8`): um `lazy(() => import("@/pages/..."))` por página e uma linha `<Route>` por rota, com o `path` escrito por inteiro (`path="/processos/:id/resumo"`, nunca caminho relativo: o script `verificar-contrato` da E013 procura a rota como texto literal). Em rota com lista: `<ProtectedRoute requiredRole={LISTA}><RouteSkeleton variant="…"><Pagina /></RouteSkeleton></ProtectedRoute>`. Em rota pública: só `RouteSkeleton`. Em `/sem-acesso`: `ProtectedRoute` sem `requiredRole`. O `ModuleErrorBoundary` do molde entra entre os dois invólucros na E316.
8. Estrutura das rotas: `/entrar`, `/recuperar-senha`, `/definir-senha` e `/sem-acesso` soltas; as quatro `/publico/...` filhas de `<Route element={<LayoutPublico />}>`; todas as outras filhas de `<Route element={<LayoutAutenticado />}>`. `/processos/:id` é rota-mãe das doze abas: a página provisória dela desenha `<Outlet />`, e a rota `index` redireciona para `resumo`. A rota `*` mostra a página de `/nao-encontrada`, com `ROLES_TODOS`.
9. Exporte de `AppRoutes.tsx` a função `elementosDeRota()`, que devolve a árvore de `<Route>`. Em `src/App.tsx`, monte `BrowserRouter` com `AppRoutes` dentro do provedor de consultas (E299) e do `AuthProvider` (E300), e tire a amostra da E296. Reescreva `src/App.test.tsx`: `App` em `/publico/cotacao/abc` desenha a página provisória com o título da rota; a `PaginaDeEstado` continua testada no arquivo dela.
10. Escreva `rotasDoContrato.test.ts`: lê os três arquivos do contrato, extrai as linhas `### tela: <rota>` e, para cada uma, troca `:id` por um UUID, `:token` por `abc`, `:slug` e `:codigo` por `exemplo`, e confere com `matchRoutes(createRoutesFromElements(elementosDeRota()), caminho)` que casa com uma rota diferente de `*`. Confere também que a soma de `PAPEIS_POR_HREF`, `ROTAS_PUBLICAS` e `ROTAS_SO_SESSAO` é 115 e que `rotas.json` tem as 115 chaves.

Tabela das 115 rotas: rota do contrato, arquivo da página dentro de `src/pages/`, lista de papéis e variante do `RouteSkeleton`. A pasta segue a rota, sem os segmentos de parâmetro; as páginas de processos, de pedidos e do simulador ficam juntas na pasta do módulo, que é o caminho que as fases F21 e F25 citam.

| Rota | Página em `src/pages/` | Papéis | Esqueleto |
| --- | --- | --- | --- |
| `/entrar` | `entrar/Entrar.tsx` | pública | `form` |
| `/recuperar-senha` | `recuperar-senha/RecuperarSenha.tsx` | pública | `form` |
| `/definir-senha` | `definir-senha/DefinirSenha.tsx` | pública | `form` |
| `/sem-acesso` | `sem-acesso/SemAcesso.tsx` | só sessão | `form` |
| `/nao-encontrada` | `nao-encontrada/NaoEncontrada.tsx` | `ROLES_TODOS` | `form` |
| `/publico/cotacao/:token` | `publico/cotacao/CotacaoPublica.tsx` | pública | `form` |
| `/publico/pedido/:token` | `publico/pedido/PedidoPublico.tsx` | pública | `form` |
| `/publico/processo/:token` | `publico/processo/ProcessoPublico.tsx` | pública | `dashboard` |
| `/publico/despesa/:token` | `publico/despesa/DespesaPublica.tsx` | pública | `form` |
| `/` | `inicio/Painel.tsx` | `ROLES_TODOS` | `dashboard` |
| `/excecoes` | `excecoes/Excecoes.tsx` | `ROLES_TODOS` | `table` |
| `/pendencias` | `pendencias/Pendencias.tsx` | `ROLES_TODOS` | `table` |
| `/tarefas` | `tarefas/Tarefas.tsx` | `ROLES_TODOS` | `kanban` |
| `/notificacoes` | `notificacoes/Notificacoes.tsx` | `ROLES_TODOS` | `table` |
| `/busca` | `busca/Busca.tsx` | `ROLES_TODOS` | `table` |
| `/processos` | `processos/Processos.tsx` | `ROLES_TODOS` | `kanban` |
| `/processos/lista` | `processos/ProcessosLista.tsx` | `ROLES_TODOS` | `table` |
| `/processos/calendario` | `processos/ProcessosCalendario.tsx` | `ROLES_TODOS` | `dashboard` |
| `/processos/linha-do-tempo` | `processos/ProcessosLinhaDoTempo.tsx` | `ROLES_TODOS` | `dashboard` |
| `/processos/mapa` | `processos/ProcessosMapa.tsx` | `ROLES_TODOS` | `dashboard` |
| `/processos/novo` | `processos/ProcessoNovo.tsx` | `ROLES_COMPRA` | `form` |
| `/processos/:id` | `processos/ProcessoDetalhe.tsx` | `ROLES_TODOS` | `dashboard` |
| `/processos/:id/resumo` | `processos/abas/AbaResumo.tsx` | `ROLES_TODOS` | `dashboard` |
| `/processos/:id/itens` | `processos/abas/AbaItens.tsx` | `ROLES_TODOS` | `table` |
| `/processos/:id/pedidos` | `processos/abas/AbaPedidos.tsx` | `ROLES_TODOS` | `table` |
| `/processos/:id/embarque` | `processos/abas/AbaEmbarque.tsx` | `ROLES_TODOS` | `dashboard` |
| `/processos/:id/documentos` | `processos/abas/AbaDocumentos.tsx` | `ROLES_TODOS` | `table` |
| `/processos/:id/aduana` | `processos/abas/AbaAduana.tsx` | `ROLES_TODOS` | `table` |
| `/processos/:id/financeiro` | `processos/abas/AbaFinanceiro.tsx` | `ROLES_FINANCEIRO` | `table` |
| `/processos/:id/custos` | `processos/abas/AbaCustos.tsx` | `ROLES_FINANCEIRO` | `table` |
| `/processos/:id/qualidade` | `processos/abas/AbaQualidade.tsx` | `ROLES_TODOS` | `table` |
| `/processos/:id/riscos` | `processos/abas/AbaRiscos.tsx` | `ROLES_TODOS` | `table` |
| `/processos/:id/checklist` | `processos/abas/AbaChecklist.tsx` | `ROLES_TODOS` | `table` |
| `/processos/:id/historico` | `processos/abas/AbaHistorico.tsx` | `ROLES_TODOS` | `table` |
| `/pedidos` | `pedidos/Pedidos.tsx` | `ROLES_TODOS` | `table` |
| `/pedidos/:id` | `pedidos/PedidoDetalhe.tsx` | `ROLES_TODOS` | `dashboard` |
| `/embarques` | `embarques/Embarques.tsx` | `ROLES_TODOS` | `table` |
| `/conteineres` | `conteineres/Conteineres.tsx` | `ROLES_TODOS` | `table` |
| `/documentos` | `documentos/Documentos.tsx` | `ROLES_TODOS` | `table` |
| `/ocorrencias` | `ocorrencias/Ocorrencias.tsx` | `ROLES_TODOS` | `table` |
| `/recebimentos` | `recebimentos/Recebimentos.tsx` | `ROLES_TODOS` | `table` |
| `/recebimentos/:id` | `recebimentos/RecebimentoDetalhe.tsx` | `ROLES_TODOS` | `form` |
| `/inteligencia` | `inteligencia/Inteligencia.tsx` | `ROLES_TODOS` | `dashboard` |
| `/inteligencia/importadores` | `inteligencia/importadores/Importadores.tsx` | `ROLES_TODOS` | `table` |
| `/inteligencia/importadores/:id` | `inteligencia/importadores/ImportadorPerfil.tsx` | `ROLES_TODOS` | `dashboard` |
| `/inteligencia/exportadores` | `inteligencia/exportadores/Exportadores.tsx` | `ROLES_TODOS` | `table` |
| `/inteligencia/embarques` | `inteligencia/embarques/Embarques.tsx` | `ROLES_TODOS` | `table` |
| `/inteligencia/rede` | `inteligencia/rede/Rede.tsx` | `ROLES_TODOS` | `dashboard` |
| `/inteligencia/matriz` | `inteligencia/matriz/Matriz.tsx` | `ROLES_TODOS` | `table` |
| `/inteligencia/comparar-periodos` | `inteligencia/comparar-periodos/CompararPeriodos.tsx` | `ROLES_TODOS` | `table` |
| `/inteligencia/precos` | `inteligencia/precos/Precos.tsx` | `ROLES_TODOS` | `dashboard` |
| `/inteligencia/anatel` | `inteligencia/anatel/Anatel.tsx` | `ROLES_TODOS` | `table` |
| `/inteligencia/monitoramentos` | `inteligencia/monitoramentos/Monitoramentos.tsx` | `ROLES_COMPRA` | `table` |
| `/inteligencia/deduplicacao` | `inteligencia/deduplicacao/Deduplicacao.tsx` | `ROLES_COMPRA` | `table` |
| `/inteligencia/importar` | `inteligencia/importar/Importar.tsx` | `ROLES_COMPRA` | `form` |
| `/inteligencia/fontes` | `inteligencia/fontes/Fontes.tsx` | `ROLES_CONFIG` | `table` |
| `/fornecedores` | `fornecedores/Fornecedores.tsx` | `ROLES_TODOS` | `table` |
| `/fornecedores/:id` | `fornecedores/FornecedorPerfil.tsx` | `ROLES_TODOS` | `dashboard` |
| `/fornecedores/comparar` | `fornecedores/comparar/Comparar.tsx` | `ROLES_TODOS` | `table` |
| `/fornecedores/listas` | `fornecedores/listas/Listas.tsx` | `ROLES_TODOS` | `table` |
| `/fornecedores/listas/:id` | `fornecedores/listas/ListaItens.tsx` | `ROLES_TODOS` | `table` |
| `/cotacoes` | `cotacoes/Cotacoes.tsx` | `ROLES_TODOS` | `table` |
| `/cotacoes/nova` | `cotacoes/nova/CotacaoNova.tsx` | `ROLES_COMPRA` | `form` |
| `/cotacoes/:id` | `cotacoes/CotacaoDetalhe.tsx` | `ROLES_TODOS` | `dashboard` |
| `/amostras` | `amostras/Amostras.tsx` | `ROLES_TODOS` | `kanban` |
| `/amostras/:id` | `amostras/AmostraDetalhe.tsx` | `ROLES_TODOS` | `form` |
| `/inspecoes` | `inspecoes/Inspecoes.tsx` | `ROLES_TODOS` | `table` |
| `/inspecoes/:id` | `inspecoes/InspecaoDetalhe.tsx` | `ROLES_TODOS` | `form` |
| `/mensagens` | `mensagens/Mensagens.tsx` | `ROLES_COMPRA` | `form` |
| `/contratos` | `contratos/Contratos.tsx` | `ROLES_CONTRATOS` | `table` |
| `/financeiro/pagamentos` | `financeiro/pagamentos/Pagamentos.tsx` | `ROLES_FINANCEIRO` | `table` |
| `/financeiro/cambio` | `financeiro/cambio/Cambio.tsx` | `ROLES_CAMBIO` | `dashboard` |
| `/financeiro/numerarios` | `financeiro/numerarios/Numerarios.tsx` | `ROLES_TESOURARIA` | `table` |
| `/financeiro/despesas` | `financeiro/despesas/Despesas.tsx` | `ROLES_TESOURARIA` | `table` |
| `/financeiro/custos` | `financeiro/custos/Custos.tsx` | `ROLES_FINANCEIRO` | `table` |
| `/financeiro/fluxo-de-caixa` | `financeiro/fluxo-de-caixa/FluxoDeCaixa.tsx` | `ROLES_CAMBIO` | `dashboard` |
| `/financeiro/radar` | `financeiro/radar/Radar.tsx` | `ROLES_FINANCEIRO` | `dashboard` |
| `/simulador` | `simulador/Simulacoes.tsx` | `ROLES_TODOS` | `table` |
| `/simulador/nova` | `simulador/SimulacaoNova.tsx` | `ROLES_TODOS` | `form` |
| `/simulador/:id` | `simulador/SimulacaoDetalhe.tsx` | `ROLES_TODOS` | `dashboard` |
| `/simulador/comparar/:id` | `simulador/SimulacaoComparar.tsx` | `ROLES_TODOS` | `table` |
| `/ferramentas/cubagem` | `ferramentas/cubagem/Cubagem.tsx` | `ROLES_TODOS` | `form` |
| `/ferramentas/prazos` | `ferramentas/prazos/Prazos.tsx` | `ROLES_TODOS` | `form` |
| `/ferramentas/ncm` | `ferramentas/ncm/VerificadorNcm.tsx` | `ROLES_TODOS` | `form` |
| `/ferramentas/aql` | `ferramentas/aql/Aql.tsx` | `ROLES_TODOS` | `form` |
| `/ferramentas/incoterms` | `ferramentas/incoterms/Incoterms.tsx` | `ROLES_TODOS` | `table` |
| `/planejamento` | `planejamento/Planejamento.tsx` | `ROLES_PLANEJAMENTO` | `dashboard` |
| `/conhecimento` | `conhecimento/Conhecimento.tsx` | `ROLES_TODOS` | `dashboard` |
| `/conhecimento/:slug` | `conhecimento/Artigo.tsx` | `ROLES_TODOS` | `form` |
| `/conhecimento/glossario` | `conhecimento/glossario/Glossario.tsx` | `ROLES_TODOS` | `table` |
| `/conhecimento/riscos` | `conhecimento/riscos/Riscos.tsx` | `ROLES_TODOS` | `table` |
| `/conhecimento/assistente` | `conhecimento/assistente/Assistente.tsx` | `ROLES_TODOS` | `form` |
| `/conhecimento/decisoes` | `conhecimento/decisoes/Decisoes.tsx` | `ROLES_TODOS` | `table` |
| `/conhecimento/licoes` | `conhecimento/licoes/Licoes.tsx` | `ROLES_TODOS` | `table` |
| `/cadastros/produtos` | `cadastros/produtos/Produtos.tsx` | `ROLES_TODOS` | `table` |
| `/cadastros/produtos/:id` | `cadastros/produtos/ProdutoFicha.tsx` | `ROLES_TODOS` | `form` |
| `/cadastros/ncm` | `cadastros/ncm/Ncm.tsx` | `ROLES_TODOS` | `table` |
| `/cadastros/parceiros` | `cadastros/parceiros/Parceiros.tsx` | `ROLES_TODOS` | `table` |
| `/cadastros/empresas` | `cadastros/empresas/Empresas.tsx` | `ROLES_DIRECAO` | `table` |
| `/cadastros/tradings` | `cadastros/tradings/Tradings.tsx` | `ROLES_FINANCEIRO` | `table` |
| `/cadastros/locais` | `cadastros/locais/Locais.tsx` | `ROLES_TODOS` | `dashboard` |
| `/cadastros/tabelas` | `cadastros/tabelas/Tabelas.tsx` | `ROLES_ADMIN` | `table` |
| `/cadastros/fiscal` | `cadastros/fiscal/Fiscal.tsx` | `ROLES_FISCAL` | `table` |
| `/relatorios` | `relatorios/Relatorios.tsx` | `ROLES_TODOS` | `table` |
| `/relatorios/:codigo` | `relatorios/Relatorio.tsx` | `ROLES_TODOS` | `dashboard` |
| `/config/kanban` | `config/kanban/ConfigKanban.tsx` | `ROLES_CONFIG` | `form` |
| `/config/alertas` | `config/alertas/ConfigAlertas.tsx` | `ROLES_CONFIG` | `table` |
| `/config/documentos` | `config/documentos/ConfigDocumentos.tsx` | `ROLES_CONFIG` | `table` |
| `/config/custos` | `config/custos/ConfigCustos.tsx` | `ROLES_FISCAL` | `table` |
| `/config/verificacoes` | `config/verificacoes/ConfigVerificacoes.tsx` | `ROLES_CONFIG` | `table` |
| `/config/usuarios` | `config/usuarios/ConfigUsuarios.tsx` | `ROLES_ADMIN` | `table` |
| `/config/integracoes` | `config/integracoes/ConfigIntegracoes.tsx` | `ROLES_ADMIN` | `dashboard` |
| `/config/auditoria` | `config/auditoria/ConfigAuditoria.tsx` | `ROLES_DIRECAO` | `table` |
| `/config/sistema` | `config/sistema/ConfigSistema.tsx` | `ROLES_ADMIN` | `form` |
| `/perfil` | `perfil/Perfil.tsx` | `ROLES_TODOS` | `form` |

**Detalhes que não podem faltar**
- A lista de cada rota vem da linha "Papéis" da tela. Onde a linha tem parênteses ("todos (edição: comprador, coordenador, administrador)"), a rota usa o que vem antes do parêntese; a restrição de edição é da tela. Tela sem linha "Papéis" (abas e detalhes) herda a da tela-mãe. `/cotacoes/nova` usa a lista de edição de `/cotacoes`. `/relatorios/:codigo` fica com `ROLES_TODOS`; o controle por relatório é da E447.
- Segmento fixo tem prioridade sobre parâmetro. O teste confere que `/processos/novo`, `/fornecedores/comparar`, `/fornecedores/listas`, `/cotacoes/nova`, `/simulador/nova`, `/simulador/comparar/<id>`, `/conhecimento/glossario`, `/conhecimento/riscos`, `/conhecimento/assistente`, `/conhecimento/decisoes` e `/conhecimento/licoes` não caem na rota com parâmetro.
- As rotas `/publico/...` ficam fora do `LayoutAutenticado` e do `ProtectedRoute`: sem menu e sem chamada a `perfil_atual()`.
- O título da aba do navegador é `<Nome da tela> · <VITE_APP_NAME>`.
- Cada página vira um arquivo separado no `build`. O `LayoutAutenticado` não importa página nenhuma.
- As fases F20 a F26 editam a página que esta etapa criou. Se a etapa da tela citar outro caminho de arquivo, edite a página existente e mantenha a linha em `AppRoutes.tsx`; não crie arquivo duplicado.
- A reescrita `/(.*)` para `/index.html` do `vercel.json` é da E483. Em desenvolvimento o Vite já devolve o `index.html`.

**Pronto quando**
- [ ] `rotasDoContrato.test.ts` passa e relata 115 rotas casadas
- [ ] `PAPEIS_POR_HREF` tem 107 entradas, `ROTAS_PUBLICAS` tem 7 e `ROTAS_SO_SESSAO` tem 1
- [ ] `node scripts/verificar-contrato.mjs --tipo=tela` imprime `tela: 115 de 115 prontas`
- [ ] `npm run build` gera um arquivo de página para cada linha da tabela
- [ ] `/processos/<uuid>` redireciona para `/processos/<uuid>/resumo`
- [ ] `?estado=carregando` e `?estado=erro` mostram os dois estados em qualquer página provisória
- [ ] `/publico/cotacao/abc` abre sem sessão e sem menu; `/processos` sem sessão vai para `/entrar?redirect=%2Fprocessos`; sessão simulada de `viewer` em `/config/usuarios` vê a mensagem de papel insuficiente (teste)

**Como verificar**
```
npm run test -- src/routes src/App.test.tsx
node scripts/verificar-contrato.mjs --tipo=tela
npm run typecheck && npm run lint
npm run build && ls dist/assets | wc -l
```
Esperado: testes verdes com "115"; `tela: 115 de 115 prontas`; mais de 115 arquivos em `dist/assets`. Roteiro sem login, com `supabase start` e o `.env.local` apontando para o banco local: `npm run dev`; abrir `http://localhost:8080/publico/cotacao/abc` (página provisória, sem menu); abrir `/publico/pedido/abc?estado=erro` (mensagem e botão "Tentar de novo"); abrir `/processos` (a URL vira `/entrar?redirect=%2Fprocessos`).

**Não fazer**
- Não criar menu, cabeçalho nem trilha (E302).
- Não escrever o conteúdo real de nenhuma tela (F20 a F26).
- Não criar nem alterar `vercel.json` (E483) e não criar rota fora do contrato.
- Não envolver as rotas em `ModuleErrorBoundary` (E316).

### E302 — Criar o layout: menu lateral por módulo, cabeçalho, trilha e comportamento em tela estreita
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E296, E300, E301
- **Contrato:** campo "Módulo" dos blocos `### tela:` dos três arquivos de telas; componente `LogoSistema` (tela `/entrar`, `plano/contrato/telas_1_acesso_inicio_processos.md`); `plano/README.md`, seção 5 (teclado, rótulos e largura de 360 px); `pesquisa/08_padroes_do_ecossistema.md`, seção 9.9 (o menu lê `papeisPorRota.ts`)
- **Arquivos:** `src/features/layout/menu.ts`, `src/features/layout/components/LayoutAutenticado.tsx`, `src/features/layout/components/MenuLateral.tsx`, `src/features/layout/components/Cabecalho.tsx`, `src/features/layout/components/Trilha.tsx`, `src/features/layout/components/SeletorDeEmpresa.tsx`, `src/features/layout/components/MenuDoUsuario.tsx`, `src/features/layout/hooks/useTituloDaPagina.ts`, `src/features/acesso/components/LogoSistema.tsx`, `src/hooks/useTelaEstreita.ts`, `src/locales/pt/layout.json`, `src/features/layout/__tests__/menuPapeisCasamComRotas.test.ts`, `src/features/layout/__tests__/MenuLateral.test.tsx`

**O que fazer**
1. Use como ponto de partida os componentes de `SUP:src/features/layout/` (ícones de `lucide-react` `^1.94.0`). Em `menu.ts`, declare os treze módulos, nesta ordem, e os 69 itens. Cada item tem só `href` e `icone`: o título vem de `tituloDaRota(href)` e os papéis vêm de `PAPEIS_POR_HREF[href]`.
   - Início: `/`, `/excecoes`, `/pendencias`, `/tarefas`.
   - Processos: `/processos`, `/pedidos`, `/embarques`, `/conteineres`, `/documentos`, `/ocorrencias`, `/recebimentos`.
   - Inteligência: `/inteligencia`, `/inteligencia/importadores`, `/inteligencia/exportadores`, `/inteligencia/embarques`, `/inteligencia/rede`, `/inteligencia/matriz`, `/inteligencia/comparar-periodos`, `/inteligencia/precos`, `/inteligencia/anatel`, `/inteligencia/monitoramentos`, `/inteligencia/deduplicacao`, `/inteligencia/importar`, `/inteligencia/fontes`.
   - Fornecedores: `/fornecedores`, `/fornecedores/listas`.
   - Compra: `/cotacoes`, `/amostras`, `/inspecoes`, `/mensagens`, `/contratos`.
   - Financeiro: `/financeiro/pagamentos`, `/financeiro/cambio`, `/financeiro/numerarios`, `/financeiro/despesas`, `/financeiro/custos`, `/financeiro/fluxo-de-caixa`, `/financeiro/radar`.
   - Simulador: `/simulador`. Ferramentas: `/ferramentas/cubagem`, `/ferramentas/prazos`, `/ferramentas/ncm`, `/ferramentas/aql`, `/ferramentas/incoterms`. Planejamento: `/planejamento`.
   - Conhecimento: `/conhecimento`, `/conhecimento/glossario`, `/conhecimento/riscos`, `/conhecimento/assistente`, `/conhecimento/decisoes`, `/conhecimento/licoes`.
   - Cadastros: `/cadastros/produtos`, `/cadastros/ncm`, `/cadastros/parceiros`, `/cadastros/empresas`, `/cadastros/tradings`, `/cadastros/locais`, `/cadastros/tabelas`, `/cadastros/fiscal`.
   - Relatórios: `/relatorios`.
   - Configurações: `/config/kanban`, `/config/alertas`, `/config/documentos`, `/config/custos`, `/config/verificacoes`, `/config/usuarios`, `/config/integracoes`, `/config/auditoria`, `/config/sistema`.
2. No mesmo arquivo, declare `FORA_DO_MENU` com as doze rotas sem parâmetro que não entram no menu: `/busca`, `/notificacoes`, `/perfil`, `/nao-encontrada`, `/processos/lista`, `/processos/calendario`, `/processos/linha-do-tempo`, `/processos/mapa`, `/processos/novo`, `/cotacoes/nova`, `/simulador/nova` e `/fornecedores/comparar`.
3. Crie `MenuLateral`: grupos por módulo, que abrem e fecham; mostra só o item em que `hasRole(PAPEIS_POR_HREF[href])` é verdadeiro; módulo sem item visível some; o item da rota atual leva `aria-current="page"` (as rotas `/processos/...` marcam o item `/processos`); botão para recolher o menu em faixa de ícones, com o estado em `localStorage` (`comex.menu.recolhido`). No topo, `LogoSistema`.
4. Crie `LogoSistema` em `src/features/acesso/components/`: o nome de `VITE_APP_NAME` em texto, com um ícone. Não há arquivo de logotipo no repositório; registre em `PROGRESSO.md` ("Decisões pendentes do dono") que o dono pode mandar a imagem.
5. Crie `Cabecalho`: botão que abre o menu em tela estreita, `Trilha`, um ponto de encaixe para a busca (preenchido na E311), um ponto de encaixe para o sino (E310), `SeletorDeEmpresa`, `AlternadorDeTema` e `MenuDoUsuario` (nome, papéis por extenso, "Minha conta" para `/perfil` e "Sair").
6. Crie `Trilha`: Módulo › tela-mãe › tela atual, montada do caminho com `tituloDaRota`. Segmento de parâmetro mostra o texto que a página registrar com `useTituloDaPagina(texto)` (por exemplo, o código do processo) e, enquanto não registrar, "…".
7. Complete `LayoutAutenticado`: ligação "Pular para o conteúdo" como primeiro elemento; `<nav aria-label="Menu principal">`; `<header>`; `<main id="conteudo">` com `<Outlet />`. Só o `main` rola.
8. Crie `src/hooks/useTelaEstreita.ts` com `matchMedia('(max-width: 767px)')`. Em tela estreita o menu vira gaveta (`Sheet`), que fecha ao navegar e com Esc, e a trilha mostra só "‹ tela-mãe". De 768 a 1023 px o menu começa recolhido em ícones.
9. Crie `SeletorDeEmpresa`: lista `empresas` de `useAuth()`; com uma só, mostra o nome sem menu; a escolha chama `trocarEmpresa`.
10. Adapte `SUP:src/features/layout/__tests__/menuPapeisCasamComRotas.test.ts`: todo `href` do menu existe em `PAPEIS_POR_HREF`; nenhum item declara lista própria de papéis; toda rota sem parâmetro de `PAPEIS_POR_HREF` está no menu ou em `FORA_DO_MENU`; o menu tem 69 itens. Teste `MenuLateral` com sessão simulada de `admin` (treze módulos) e de `viewer`.

**Detalhes que não podem faltar**
- O menu nunca repete lista de papéis: se a rota mudar de lista em `papeisPorRota.ts`, o menu muda junto.
- Para `viewer` somem os módulos Financeiro, Planejamento e Configurações inteiros e, nos demais, os itens fora de `ROLES_TODOS`.
- Nomes dos módulos em `src/locales/pt/layout.json`: Início, Processos, Inteligência, Fornecedores, Compra, Financeiro, Simulador, Ferramentas, Planejamento, Conhecimento, Cadastros, Relatórios e Configurações.
- Quando a gaveta fecha, o foco volta para o botão que abriu.
- O menu não mostra contadores e o layout não cria atalho de teclado (o Ctrl+K é da E311).
- Um erro de página não pode derrubar menu e cabeçalho (a E316 isola a página).
- Com 360 px de largura, cabeçalho e gaveta não geram rolagem horizontal.

**Pronto quando**
- [ ] `menuPapeisCasamComRotas.test.ts` passa e conta 69 itens e 12 rotas em `FORA_DO_MENU`
- [ ] Sessão simulada de `admin` vê treze módulos; de `viewer` não vê Financeiro, Planejamento nem Configurações
- [ ] Em `/processos/lista`, o item `/processos` está marcado com `aria-current="page"`
- [ ] A trilha de `/processos/<id>/resumo` mostra "Processos › … › Aba Resumo" e troca "…" quando a página chama `useTituloDaPagina`
- [ ] Abaixo de 768 px o menu abre em gaveta, fecha com Esc e devolve o foco ao botão
- [ ] A tecla Tab chega primeiro em "Pular para o conteúdo"

**Como verificar**
`npm run test -- src/features/layout` verde; `npm run typecheck` e `npm run lint` sem erro. A conferência visual com usuário real (menu por papel, gaveta em 360 px, trilha) entra no roteiro da E317.

**Não fazer**
- Não criar o sino (E310) nem a busca (E311): deixe só os pontos de encaixe.
- Não gravar o estado do menu no banco.
- Não criar item de menu para rota com parâmetro nem para rota pública.

### E303 — Criar os componentes de estado: carregando, vazio, erro e sem permissão
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E296, E299, E300, E301
- **Contrato:** regras válidas para todas as telas, primeiro e sexto itens (`plano/contrato/telas_1_acesso_inicio_processos.md`); `plano/README.md`, seção 5 ("Três estados... mais o estado sem permissão quando o papel não alcança")
- **Arquivos:** `src/components/estado/EstadoCarregando.tsx`, `src/components/estado/EstadoVazio.tsx`, `src/components/estado/EstadoErro.tsx`, `src/components/estado/EstadoSemPermissao.tsx`, `src/components/estado/ConteudoComEstados.tsx`, `src/components/estado/index.ts`, `src/locales/pt/comum.json`, `src/components/estado/__tests__/ConteudoComEstados.test.tsx`, `src/pages/_provisoria/PaginaProvisoria.tsx`, `src/features/acesso/components/ProtectedRoute.tsx`

**O que fazer**
1. Sem arquivo de origem no molde: componentes novos, sobre o `skeleton`, o `button` e o `alert` copiados na E296.
2. `EstadoCarregando`: prop `formato`, com os valores `tabela`, `lista`, `cartoes`, `formulario`, `detalhe`, `kanban` e `painel`. Desenha um esqueleto com a forma do conteúdo, com `role="status"`, `aria-busy="true"` e o texto oculto "Carregando <o quê>".
3. `EstadoVazio`: props `titulo`, `descricao` (a frase que diz o que aparece ali), `acao` (rótulo e destino ou função: o botão da primeira ação), `acaoSecundaria` e `icone`.
4. `EstadoErro`: props `erro` (`ErroDeApi`), `oQueFalhou` (por exemplo, "a lista de processos") e `aoTentarDeNovo`. Mostra "Não foi possível carregar <oQueFalhou>.", a mensagem de `traduzirErro`, o botão "Tentar de novo" e, em letra menor, "Código para o suporte: <requestId>". Usa `role="alert"`.
5. `EstadoSemPermissao`: prop `papeisQuePodem`. Mostra "Seu papel não alcança esta tela.", "Quem pode: <rótulos dos papéis>", "Peça a liberação ao administrador." e o botão "Voltar ao painel".
6. `ConteudoComEstados`: props `consulta` (resultado de `useQuery`), `formato`, `vazio` (props do `EstadoVazio`), `estaVazio` (função; o padrão trata nulo e lista sem itens como vazio), `oQueFalhou` e `children` (função que recebe os dados). Ordem de decisão: pendente, mostra carregando; erro com código `42501` ou HTTP 401 ou 403, mostra sem permissão; outro erro, mostra `EstadoErro` com `refetch`; vazio, mostra `EstadoVazio`; senão, os filhos. Quando há dado anterior e nova busca em andamento, mantém o conteúdo e marca `aria-busy`.
7. Todos aceitam a prop `compacto`, para caber em cartão de painel e em gaveta.
8. Troque os estados escritos à mão na `PaginaProvisoria` (E301) e a mensagem de papel insuficiente do `ProtectedRoute` (E300) por estes componentes; o `ProtectedRoute` passa `requiredRole` em `papeisQuePodem`.
9. Ponha os textos em `src/locales/pt/comum.json`, sob `estado.*`, e escreva os testes dos cinco caminhos do `ConteudoComEstados`.

**Detalhes que não podem faltar**
- "Vazio" não é "sem permissão". O RLS de leitura devolve lista vazia, não erro. Onde `plano/contrato/permissoes.md` diz que o papel não lê a tabela, a tela decide por `useAuth().hasRole` ou por `usePermissoes()` e mostra `EstadoSemPermissao` sem consultar.
- O esqueleto tem a forma do conteúdo. Indicador giratório sozinho não vale como estado de carregando.
- O erro nunca mostra SQL, pilha nem nome de tabela: só a mensagem traduzida e o código de suporte.
- "Tentar de novo" refaz só a consulta que falhou.
- Com `prefers-reduced-motion`, o esqueleto não pulsa.
- A frase do vazio é específica de cada tela e vem da etapa da tela; o componente não tem frase padrão.

**Pronto quando**
- [ ] Os quatro componentes e o `ConteudoComEstados` estão exportados por `src/components/estado/index.ts`
- [ ] O teste cobre: pendente, erro comum com nova tentativa, erro `42501` virando sem permissão, vazio e conteúdo
- [ ] `EstadoErro` mostra o `requestId` do `ErroDeApi`
- [ ] A `PaginaProvisoria` e o `ProtectedRoute` usam os componentes novos, e os testes das E300 e E301 continuam verdes
- [ ] O `vitest-axe` não aponta violação em nenhum dos quatro estados

**Como verificar**
`npm run test -- src/components/estado src/routes src/features/acesso` verde. Roteiro sem login, com o `.env.local` apontando para o banco local: `npm run dev`; `/publico/processo/abc?estado=carregando` mostra o esqueleto; `?estado=erro` mostra a mensagem, o botão e o código de suporte; sem parâmetro, o estado vazio com o botão.

**Não fazer**
- Não criar tela de erro de aplicação inteira nem limite de erro (E316).
- Não pôr frase de vazio genérica ("Nenhum dado") em tela nenhuma.

### E304 — Criar a TabelaDados: paginação no servidor, ordenação, filtros na URL e seletor de colunas
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E192, E282, E298, E299, E300, E303
- **Contrato:** regras válidas para todas as telas, segundo e terceiro itens (lista com busca, filtros na URL, ordenação e paginação no servidor; exportação desligada por padrão), em `plano/contrato/telas_1_acesso_inicio_processos.md`; componente `SeletorDeColunas` (telas `/processos/lista` e `/inteligencia/embarques`); função `usuario_pode_exportar` (`plano/contrato/dados_11_visoes_e_funcoes.md`); borda `exportar-relatorio` (`plano/contrato/integracoes.md`); tabela `excecao_exportacao` (`plano/contrato/dados_01_base_e_transversais.md`)
- **Arquivos:** `src/components/tabela/TabelaDados.tsx`, `src/components/tabela/tipos.ts`, `src/components/tabela/useEstadoDaTabelaNaUrl.ts`, `src/components/tabela/useConsultaPaginada.ts`, `src/components/tabela/BarraDeFiltros.tsx`, `src/components/tabela/SeletorDeColunas.tsx`, `src/components/tabela/Paginacao.tsx`, `src/components/tabela/BotaoExportar.tsx`, `src/components/tabela/usePodeExportar.ts`, `src/components/tabela/__tests__/TabelaDados.test.tsx`, `src/locales/pt/tabela.json`

**Correções das simulações (valem sobre o texto abaixo)**
- Um componente só de exportar, `BotaoExportar`. A lista aceita na URL `macrofase`, `etapa` e situação.

**O que fazer**
1. Sem arquivo de origem no molde. Use o `table` do shadcn copiado na E296; não instale biblioteca de tabela.
2. Em `tipos.ts`: `ColunaDaTabela<T>` (`id`, `cabecalho`, `celula(linha)`, `ordenavel`, `colunaNoBanco`, `visivelPorPadrao`, `fixa`, `alinhamento`, `somenteParaQuemVeFinanceiro`); `FiltroDaTabela` (`id`, `rotulo`, `tipo` entre `texto`, `selecao`, `multipla`, `data`, `periodo`, `numero` e `booleano`, `opcoes`, `obrigatorio`); `EstadoDaTabela` (`filtros`, `colunas`, `ordenacao`, `agrupamento`), com os mesmos quatro campos de `visao_salva`.
3. `useEstadoDaTabelaNaUrl(padrao)`: lê e grava em `useSearchParams` os parâmetros `q` (busca), `pagina` (começa em 1), `tamanho` (25, 50 ou 100; padrão 25), `ordem` (`coluna.asc` ou `coluna.desc`; mais de uma separada por vírgula), `colunas` (ids separados por vírgula, só quando difere do padrão), `agrupar`, e um parâmetro por filtro, com o `id` do filtro (valores múltiplos separados por vírgula; período em dois parâmetros, `<id>_de` e `<id>_ate`). Mudar `q`, filtro ou `ordem` volta `pagina` para 1. Devolve também `estadoAtual` e `aplicarEstado(estado)`, que as visões salvas da E309 usam.
4. `useConsultaPaginada({ chave, origem, selecionar, aplicarFiltros, contagem, estado })`: monta `supabase.from(origem).select(selecionar, { count })`, aplica os filtros, `.order()` e `.range((pagina - 1) * tamanho, pagina * tamanho - 1)`. `contagem` é `'exact'` por padrão e `'estimated'` para origem grande. Usa `placeholderData: keepPreviousData` e devolve a consulta com `{ linhas, total }`.
5. `TabelaDados`: props `tela` (a rota, sem parâmetros), `colunas`, `filtros`, `estado` (de `useEstadoDaTabelaNaUrl`), `consulta` (de `useConsultaPaginada` ou de um hook próprio da tela que devolva `{ linhas, total }`), `vazio`, `oQueFalhou`, `aoClicarLinha`, `acoesDeLinha`, `acoesEmLote`, `barraExtra` e `exportavel` (padrão falso; a tela liga onde o contrato dela diz "exportar"). Desenha: campo de busca, `BarraDeFiltros`, `barraExtra`, `SeletorDeColunas`, `BotaoExportar`, a tabela com cabeçalho que ordena (`aria-sort`), caixas de seleção quando há `acoesEmLote`, e `Paginacao` ("1–25 de 312"), tudo dentro de `ConteudoComEstados` com `formato="tabela"`.
6. `SeletorDeColunas`: liga, desliga e reordena colunas; coluna `fixa` não sai; "Restaurar padrão". Coluna com `somenteParaQuemVeFinanceiro` nem aparece no seletor quando `usePermissoes().veFinanceiro` é falso.
7. `usePodeExportar(escopo)`: consulta `usuario_pode_exportar(escopo)` com `staleTime` de 5 minutos; em erro, devolve falso.
8. `BotaoExportar`: não desenha nada enquanto `usePodeExportar(tela)` não for verdadeiro. Ao clicar, pergunta o formato (`csv` ou `xlsx`) e chama `chamarBorda('exportar-relatorio', { escopo: tela, formato, filtros, colunas, ordenacao })`, com os ids das colunas visíveis, no formato de `supabase/functions/exportar-relatorio/schema.ts` (E282). A resposta `{ anexo_id, url, linhas, expira_em }` vira a ligação do arquivo, com o número de linhas e a hora em que o endereço vence. Resposta 403 (`EXPORTACAO_DESLIGADA`) vira "Você não tem exceção de exportação vigente."; 422 com `LIMITE_DE_LINHAS` mostra a mensagem da função e pede para estreitar os filtros.
9. Escreva os testes: ida e volta entre URL e estado; trocar de página pede o intervalo certo ao servidor; ordenar e filtrar voltam para a página 1; seletor de colunas; os estados; botão de exportar ausente com falso e presente com verdadeiro.

**Detalhes que não podem faltar**
- Ordenar, filtrar e paginar acontecem sempre no servidor. A tabela nunca reordena nem filtra as linhas que já tem.
- Sem exceção vigente o botão de exportar não existe na página: nem desabilitado. A exportação leva só as colunas visíveis e é feita pela função de borda, que registra quem exportou. Não copie `SUP:src/lib/exportData.ts` (montagem de CSV no navegador): é legado e contraria as decisões DD-07 e DD-97.
- A tabela não tem botão de imprimir, de copiar tudo nem de baixar em lote.
- O endereço copiado reproduz a mesma lista: filtros, busca, ordem, página, colunas e agrupamento.
- `pagina` maior que o total volta para a última página. Filtro `obrigatorio` sem valor não consulta: mostra o pedido de preenchimento (caso do período em `/inteligencia/embarques`).
- O termo de `q` é texto do usuário: escape `%`, `_`, vírgula e parênteses antes de `ilike` e de `or`. A digitação espera 300 ms e troca a URL com `replace`.
- Os componentes de tela `ExportarTabela`, `ExportarVisiveis` e `ExportarRelatorio`, que o contrato cita, são montados nas fases deles sobre `BotaoExportar` e `usePodeExportar`.
- Com 360 px a tabela rola dentro da própria moldura, com a primeira coluna fixa; a página não rola na horizontal.

**Pronto quando**
- [ ] Trocar para a página 3 com tamanho 25 chama `.range(50, 74)` (teste)
- [ ] `?ordem=eta.desc&q=xin&pagina=2` abre a tabela nesse estado, e mudar o filtro volta `pagina` para 1 (teste)
- [ ] Com `exportavel` ligado e `usuario_pode_exportar` devolvendo falso, não existe botão de exportar no documento; com verdadeiro, existe e chama `exportar-relatorio` com o escopo e as colunas visíveis (teste)
- [ ] Coluna `somenteParaQuemVeFinanceiro` não aparece para sessão simulada de `viewer`
- [ ] `estadoAtual` e `aplicarEstado` reproduzem filtros, colunas, ordenação e agrupamento (teste)
- [ ] Cabeçalho ordena por Enter e por Espaço, com `aria-sort` correto

**Como verificar**
`npm run test -- src/components/tabela` verde; `npm run typecheck` sem erro. No banco local: `select usuario_pode_exportar('/processos/lista');` com um usuário das sementes devolve `false`; depois de inserir uma linha vigente em `excecao_exportacao` para ele, devolve `true`.

**Não fazer**
- Não criar o componente `VisoesSalvas` (E309): deixe só `estadoAtual` e `aplicarEstado`.
- Não montar arquivo de exportação no navegador.
- Não criar tabela de domínio (`TabelaProcessos`, `TabelaFornecedores` e as demais são das fases de tela).

### E305 — Criar a base de formulários e os campos padrão: moeda, data, NCM, CNPJ, contêiner, percentual e markdown
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E042, E050, E061, E128, E296, E298, E299
- **Contrato:** `plano/README.md`, seção 5 ("Formulário com react-hook-form e zod; mensagens de erro em português por campo"); coluna `empresa.cnpj` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); coluna `ncm.codigo` e tabela `moeda` (`plano/contrato/dados_02_referencia.md`); coluna `conteiner.numero` (`plano/contrato/dados_07_logistica.md`); função `validar_numero_conteiner` (`plano/contrato/dados_11_visoes_e_funcoes.md`); sufixo `_md` (`plano/contrato/dados_00_convencoes.md`, seção 9); componente `LeitorMarkdown` (tela `/conhecimento/:slug`, `plano/contrato/telas_3_financeiro_simuladores_cadastros.md`)
- **Arquivos:** `src/lib/validacao/cnpj.ts`, `src/lib/validacao/ncm.ts`, `src/lib/validacao/conteiner.ts`, `src/lib/validacao/numero.ts`, `src/lib/validacao/data.ts`, `src/lib/validacao/esquemas.ts`, `src/components/formulario/Formulario.tsx`, `src/components/formulario/RotuloCampo.tsx`, `src/components/formulario/CampoTexto.tsx`, `src/components/formulario/CampoMoeda.tsx`, `src/components/formulario/CampoPercentual.tsx`, `src/components/formulario/CampoData.tsx`, `src/components/formulario/CampoNCM.tsx`, `src/components/formulario/CampoCNPJ.tsx`, `src/components/formulario/CampoConteiner.tsx`, `src/components/formulario/CampoMarkdown.tsx`, `src/components/markdown/LeitorMarkdown.tsx`, `src/locales/pt/validacao.json`, `src/lib/validacao/__tests__/validacao.test.ts`, `src/components/formulario/__tests__/campos.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde para os campos; a base é o `form` do shadcn copiado na E296, com `react-hook-form` `^7.93.0`, `@hookform/resolvers` `^7.0.22`, `zod` `^4.6.7`, `react-day-picker` `^10.0.3` e `date-fns` `4.4.0`.
2. `cnpj.ts`: `limparCNPJ` tira ponto, barra, hífen e espaço e põe em maiúsculas; `validarCNPJ` exige 14 posições, as doze primeiras `[0-9A-Z]` e as duas últimas dígitos, recusa catorze caracteres iguais e confere os dois dígitos verificadores. A referência do projeto é a função `validar_cnpj` do banco (E061): leia a migração dela e reproduza a mesma regra. Regra a conferir na página da Receita Federal sobre o CNPJ alfanumérico antes de usar: módulo 11; valor de cada caractere igual ao código ASCII menos 48; pesos 5,4,3,2,9,8,7,6,5,4,3,2 no primeiro dígito e 6,5,4,3,2,9,8,7,6,5,4,3,2 no segundo; resto menor que 2 dá dígito 0, senão 11 menos o resto.
3. `ncm.ts`: `limparNCM`, `validarNCM` (exatamente 8 dígitos) e `formatarNCM` (`0000.00.00`).
4. `conteiner.ts`: `limparConteiner` (maiúsculas, sem espaço e sem hífen) e `validarConteiner`: formato `^[A-Z]{4}[0-9]{7}$` e dígito verificador da ISO 6346, a mesma regra de `validar_numero_conteiner` (E128): cada letra vale um número a partir de A=10, pulando os múltiplos de 11 (B=12, K=21, L=23, U=32, V=34, Z=38); cada um dos dez primeiros caracteres é multiplicado por 2 elevado à posição (de 0 a 9); soma, resto da divisão por 11, e resto 10 vira 0; o resultado tem de ser igual ao décimo primeiro caractere.
5. `numero.ts`: `interpretarDecimal('1.234,56')` devolve o texto `'1234.56'`, e `formatarDecimal` faz o caminho de volta. `data.ts`: `interpretarData('31/12/2027')` devolve `'2027-12-31'` e recusa data que não existe.
6. `esquemas.ts` (zod): `zCNPJ`, `zNCM`, `zConteiner`, `zValorMonetario` (texto decimal maior ou igual a zero, com as casas de `moeda.casas_decimais`), `zPercentual` (de 0 a 100, até 4 casas, com opção de permitir acima de 100), `zData` (`AAAA-MM-DD` existente) e `zMarkdown` (texto com tamanho máximo). As mensagens ficam em `src/locales/pt/validacao.json`.
7. `Formulario`: invólucro de `react-hook-form` com `zodResolver` e o `Form` do shadcn. Mostra o erro abaixo de cada campo, leva o foco ao primeiro campo com erro, desabilita o botão durante o envio, aplica `ErroDeApi.campos` (422 de função de borda) com `setError`, mostra o erro geral com o código e avisa antes de sair com alteração não salva.
8. Campos, todos com `RotuloCampo` (rótulo, marca de obrigatório, texto de ajuda e erro ligado por `aria-describedby`): `CampoTexto`; `CampoMoeda` (valor e moeda; lista as moedas ativas de `moeda`; prop `moedaFixa`; entrega `{ valor: '1234.56', moeda_id }`); `CampoPercentual` (sufixo `%`); `CampoData` (calendário e digitação `dd/mm/aaaa`; valor `AAAA-MM-DD`; props `minimo` e `maximo`); `CampoNCM` (aceita colar com pontos, mostra `0000.00.00`, guarda 8 dígitos); `CampoCNPJ` (máscara `00.000.000/0000-00` aceitando letras, guarda 14 caracteres); `CampoConteiner` (aceita colar `MSKU 123456-5`, guarda 11 caracteres); `CampoMarkdown` (área de texto com a aba "Prévia").
9. `LeitorMarkdown`: desenha markdown com títulos, listas, tabelas e ligações (abrem em outra aba, com `rel="noopener noreferrer"`), nas classes `prose` do `@tailwindcss/typography`. HTML embutido fica desligado.
10. Escreva os testes. Casos mínimos: CNPJ `11222333000181` e `12ABC34501DE35` válidos, `11222333000180` inválido; contêiner `CSQU3054383` válido e `CSQU3054384` inválido; NCM `42029200` válido e `4202920` inválido; mais os mesmos casos dos testes pgTAP das E061 e E128.

**Detalhes que não podem faltar**
- Dinheiro nunca passa por `parseFloat` nem por soma em `number`: trafega como texto decimal com ponto. Conta é do servidor e do motor de custo.
- A validação do front é conforto. O banco e as funções validam de novo; se front e banco divergirem para o mesmo valor, vale o banco, e o defeito é relatado na PR.
- CNPJ: aceite o formato só numérico e o alfanumérico, em uso desde 31/07/2026 (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 1).
- Nunca use `new Date('AAAA-MM-DD')`: no fuso do Brasil a data volta um dia. Use `parseISO` e `format` do `date-fns`.
- Biblioteca de markdown: use a que estiver no `package.json` do molde. Se o molde não tiver, instale `react-markdown` e `remark-gfm` na última versão estável, fixe as versões e escreva na PR. Nunca use `dangerouslySetInnerHTML` com texto do usuário.
- As mensagens dizem o que corrigir: "CNPJ inválido: confira os dígitos."; "O NCM tem 8 dígitos."; "Dígito verificador do contêiner não confere. Confira o número no BL."
- Use `inputMode` `decimal` ou `numeric` nos campos de número, para o teclado certo no celular.

**Pronto quando**
- [ ] Os cinco validadores e os sete esquemas zod têm teste com caso válido e caso inválido
- [ ] `validarCNPJ` e `validarConteiner` dão o mesmo resultado que `validar_cnpj` e `validar_numero_conteiner` nos casos dos testes pgTAP das E061 e E128
- [ ] Cada campo recusa valor inválido com mensagem em português e guarda o valor no formato do banco
- [ ] `Formulario` com erro 422 simulado marca os campos de `fields` e leva o foco ao primeiro
- [ ] `CampoData` com `2027-03-01` mostra `01/03/2027` com o teste rodando em `TZ=America/Sao_Paulo` e em `TZ=Asia/Shanghai`
- [ ] `LeitorMarkdown` com `<script>` no texto não cria elemento `script` (teste)

**Como verificar**
```
npm run test -- src/lib/validacao src/components/formulario src/components/markdown
TZ=Asia/Shanghai npm run test -- src/components/formulario
```
No banco local: `select validar_numero_conteiner('CSQU3054383'), validar_numero_conteiner('CSQU3054384');` devolve `true, false`, igual ao front.

**Não fazer**
- Não criar formulário de tela (cada fase cria os seus).
- Não criar seletor de entidade com busca (E306).
- Não fazer conta de imposto, câmbio ou rateio em campo de formulário.

### E306 — Criar os seletores de entidade com busca: fornecedor, produto, parceiro, NCM, local, moeda e usuário
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E019, E038, E042, E045, E050, E063, E068, E071, E298, E299, E305
- **Contrato:** tabelas `fornecedor_exterior` (`plano/contrato/dados_05_sourcing.md`), `produto` e `parceiro` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`), `ncm`, `local_logistico` e `moeda` (`plano/contrato/dados_02_referencia.md`), `profiles` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); grupos G01, G04, G06 e G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `src/components/seletores/SeletorDeEntidade.tsx`, `src/components/seletores/SeletorFornecedor.tsx`, `src/components/seletores/SeletorProduto.tsx`, `src/components/seletores/SeletorParceiro.tsx`, `src/components/seletores/SeletorNCM.tsx`, `src/components/seletores/SeletorLocal.tsx`, `src/components/seletores/SeletorMoeda.tsx`, `src/components/seletores/SeletorUsuario.tsx`, `src/components/seletores/buscaSegura.ts`, `src/components/seletores/__tests__/seletores.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde. Base: `popover` e `command` do shadcn (`cmdk` `^1.1.1`, `@radix-ui/react-popover` `^1.4.1`).
2. `buscaSegura.ts`: `escaparLike(termo)` protege `%`, `_` e `\`; `paraOr(condicoes)` protege vírgula, parênteses e aspas na sintaxe `or` do PostgREST; `paraBuscaTextual(termo)` prepara o termo para `textSearch`.
3. `SeletorDeEntidade<T>`: caixa de combinação com as props `valor` (id), `aoMudar`, `buscar(termo, sinal)`, `carregarPorId(id)`, `rotuloDe(item)`, `descricaoDe(item)`, `limpavel`, `desabilitado`, `multiplo` e `rotaDeCadastro`. Espera 300 ms depois da digitação, exige 2 caracteres, traz 20 resultados e cancela a busca anterior pelo `sinal`. O item já escolhido é carregado por id.
4. `SeletorFornecedor`: origem `fornecedor_exterior`; busca na coluna `busca` e em `codigo`; mostra `nome_curto` ou `nome_en`, com `nome_local`, cidade e a classe (domínio `classe_fornecedor`); prop `status`, que por padrão deixa de fora `bloqueado` e `inativo`.
5. `SeletorProduto`: origem `produto`; busca em `codigo`, `sku_promo` e `nome`; mostra nome, código e NCM. `SeletorParceiro`: origem `parceiro` com `ativo`; busca em `razao_social`, `nome_fantasia` e `documento`; prop obrigatória `tipo` (lista de valores do domínio `tipo_parceiro`).
6. `SeletorNCM`: origem `ncm` com `ativo`; termo só de dígitos busca pelo começo de `codigo`; outro termo busca em `busca`; mostra `0000.00.00` e a descrição. `SeletorLocal`: origem `local_logistico` com `ativo`; busca em `nome`, `unlocode`, `cidade` e `nome_alternativos`; props `tipo` (domínio `tipo_local_logistico`) e `paisId`; mostra nome, UN/LOCODE e país.
7. `SeletorMoeda`: lista inteira de `moeda` com `ativo`, em cache de 1 hora com `meta.persistir`, em `select` simples; mostra `codigo` e `nome`. `SeletorUsuario`: origem `profiles`; busca em `full_name`, `display_name` e `email`; mostra nome e avatar; tem a opção "Eu" no topo quando a prop `comOpcaoEu` vem ligada.
8. Ligue todos ao `Formulario` da E305 (valor, erro, obrigatório e `RotuloCampo`) e escreva os testes: busca com espera, cancelamento, escolha, limpeza, carga por id, escape de termo com vírgula e parênteses, e o filtro de cada seletor.

**Detalhes que não podem faltar**
- Valores de domínio (`classe_fornecedor`, `tipo_parceiro`, `tipo_local_logistico`, `status_fornecedor`) vêm de `src/dominio/valores.ts`; rótulos, de `src/locales/pt/dominios.json`.
- Cada consulta pede só as colunas que mostra; nada de `select('*')`.
- O seletor não cria cadastro. Com `rotaDeCadastro`, mostra no rodapé "Não achou? Cadastre em <tela>".
- A leitura respeita o RLS de quem consulta. Se a consulta devolver erro de permissão, o seletor mostra "Sem permissão para listar" e fica desabilitado.
- Fornecedor bloqueado só aparece se a prop `status` pedir, e aparece com o selo "bloqueado".
- `SeletorUsuario` lista os perfis que a política de `profiles` copiada do molde deixa ver. Filtrar usuário por papel não entra: o contrato não define leitura dos papéis de terceiros (ver Lacunas).
- Teclado: setas percorrem, Enter escolhe, Esc fecha e devolve o foco ao campo.

**Pronto quando**
- [ ] Os sete seletores existem, tipados pelas linhas de `Database`
- [ ] Digitar três letras rápido faz uma busca só, e a busca anterior é cancelada (teste)
- [ ] Termo `a,b)` não quebra a consulta de nenhum seletor (teste)
- [ ] `SeletorParceiro` com `tipo={['despachante']}` só consulta despachantes; `SeletorNCM` com `4202` consulta por prefixo de `codigo`
- [ ] Valor inicial por id mostra o rótulo certo sem abrir a lista
- [ ] Erro de permissão simulado desabilita o seletor com a mensagem

**Como verificar**
`npm run test -- src/components/seletores` verde; `npm run typecheck` sem erro. No banco local, com usuário comprador das sementes: `select count(*) from ncm where codigo like '4202%';` devolve o mesmo total que o `SeletorNCM` lista para `4202` (até 20).

**Não fazer**
- Não criar cadastro rápido dentro do seletor.
- Não criar seletor de entidade fora das sete do título; os demais nascem na fase da tela que precisar.
- Não buscar no navegador em lista carregada inteira, salvo `SeletorMoeda`.

### E307 — Criar o envio de arquivos e os visualizadores de PDF e imagem
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E030, E035, E204, E298, E299, E300, E303
- **Contrato:** tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`); grupo G24 e as observações de G08 e G19 (`plano/contrato/permissoes.md`); "arquivo nunca vai no banco" (`plano/contrato/dados_00_convencoes.md`, seção 9); componentes `EnvioAnexo`, `EnvioArrastarSoltar` e `VisualizadorPDF` e a regra de baixar em lote desligado (`plano/contrato/telas_1_acesso_inicio_processos.md`)
- **Arquivos:** `src/components/arquivos/calcularHash.ts`, `src/components/arquivos/caminhoDoAnexo.ts`, `src/components/arquivos/useEnvioDeArquivo.ts`, `src/components/arquivos/useAnexos.ts`, `src/components/arquivos/EnvioAnexo.tsx`, `src/components/arquivos/EnvioArrastarSoltar.tsx`, `src/components/arquivos/ListaDeAnexos.tsx`, `src/components/arquivos/VisualizadorPDF.tsx`, `src/components/arquivos/VisualizadorImagem.tsx`, `src/locales/pt/arquivos.json`, `src/components/arquivos/__tests__/envio.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde. `calcularHash(arquivo)`: SHA-256 em hexadecimal, com `crypto.subtle.digest`.
2. `caminhoDoAnexo`: monta `<tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>`, com o `tenant_id` da empresa atual e o nome sem acento, sem espaço e sem barra, cortado em 120 caracteres.
3. `useEnvioDeArquivo({ bucket, entidadeTipo, entidadeId, categoria })`: confere tipo e tamanho; calcula o hash; envia com `supabase.storage.from(bucket).upload(caminho, arquivo, { upsert: false, contentType })`; depois insere em `anexo` as colunas `entidade_tipo`, `entidade_id`, `bucket`, `caminho`, `nome_arquivo`, `tipo_mime`, `tamanho_bytes`, `hash_sha256`, `categoria`, `descricao`, `versao`, `substitui_id` e `enviado_por`; devolve a linha criada. Expõe progresso e cancelamento.
4. `EnvioAnexo`: botão "Anexar arquivo" com a lista do que foi enviado. Props: `multiplo`, `tiposAceitos`, `tamanhoMaximoMb` e `enviar` (função alternativa de envio: as telas públicas da F26 passam a que manda o arquivo pela função de borda, com o token).
5. `EnvioArrastarSoltar`: área de soltar com o mesmo motor; também abre o seletor de arquivo por clique, Enter e Espaço; aceita vários arquivos, cada um com sua barra de progresso e seu erro.
6. `useAnexos(entidadeTipo, entidadeId)` e `ListaDeAnexos`: lista os anexos com `cancelado_em` nulo (nome, tamanho, quem enviou, quando, versão). Ações: ver; enviar nova versão (`substitui_id` aponta para a anterior e `versao` soma 1); cancelar (preenche `cancelado_em`), para o autor, o coordenador e o administrador.
7. `VisualizadorPDF`: pede `createSignedUrl(caminho, 300)` e mostra o arquivo em `<iframe>`, no visualizador do próprio navegador, dentro de um diálogo de tela cheia. Onde o navegador não mostra PDF embutido, oferece o botão "Abrir o arquivo". `VisualizadorImagem`: mesma URL assinada, com zoom, giro e passagem para a imagem seguinte e a anterior.
8. Escreva os testes: recusa por tipo e por tamanho, hash, caminho, sequência envio e registro, falha no registro, nova versão, cancelamento por papel e os dois visualizadores com URL assinada simulada.

**Detalhes que não podem faltar**
- Os buckets são os do `CHECK` de `anexo.bucket`: `documentos`, `fotos`, `importacoes`, `relatorios` e `publico`. O limite de tamanho e os tipos aceitos de cada um são os configurados na E030 (leia `supabase/config.toml`); o componente recusa antes de enviar e diz o limite.
- Mesmo hash já anexado à mesma entidade: mostre "Este arquivo já foi anexado" e não envie de novo.
- Se o registro em `anexo` falhar depois do envio, mostre o erro e registre o caminho na telemetria. Não apague nada: a limpeza de arquivo órfão é da E488.
- Ver um arquivo de cada vez é permitido. Não existe baixar em lote nem compactar tudo.
- A URL assinada vale 5 minutos e nunca é gravada em banco, em log nem na URL da página.
- Anexo de dado bancário e de câmbio segue G08 e G19: quem barra de fato é a política do Storage (E204); a tela nem lista para quem `usePermissoes()` nega.
- O nome do arquivo é texto do usuário: mostre como texto, nunca como HTML.
- O `<iframe>` do PDF pede o endereço do Storage em `frame-src` da política de segurança de conteúdo: anote em `PROGRESSO.md` para a E483.

**Pronto quando**
- [ ] Enviar um arquivo cria o objeto no bucket e uma linha em `anexo` com hash de 64 caracteres e o caminho no formato do contrato
- [ ] Arquivo acima do limite ou de tipo não aceito é recusado antes de qualquer chamada ao Storage (teste)
- [ ] Reenviar o mesmo arquivo na mesma entidade mostra o aviso de duplicado e não cria linha
- [ ] Nova versão grava `substitui_id` e `versao` 2
- [ ] Cancelar preenche `cancelado_em`; nenhuma chamada `delete` é feita (teste)
- [ ] O `VisualizadorPDF` usa URL assinada de 300 segundos

**Como verificar**
`npm run test -- src/components/arquivos` verde. No banco local: `select count(*) from storage.buckets where id in ('documentos','fotos','importacoes','relatorios','publico');` devolve `5`. A prova com arquivo real é feita na primeira tela que anexa (E361): `select bucket, caminho, length(hash_sha256), versao from anexo order by created_at desc limit 1;` devolve o caminho com quatro partes e `64`.

**Não fazer**
- Não instalar biblioteca de leitura de PDF.
- Não criar `EnvioFotos` nem `CameraAnexo` (E374 e E456) nem a grade de documentos do processo (E361).
- Não criar botão de baixar vários arquivos.

### E308 — Criar os componentes de comentário, linha de atividades e menção
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E036, E038, E169, E299, E300, E303, E306
- **Contrato:** tabelas `comentario` e `atividade` e domínios `tipo_atividade` e `origem_atividade` (`plano/contrato/dados_01_base_e_transversais.md`); grupos G15 e G24 (`plano/contrato/permissoes.md`); componentes `LinhaDeAtividades` e `CaixaDeComentario` (tela `/processos/:id/historico`, `plano/contrato/telas_1_acesso_inicio_processos.md`)
- **Arquivos:** `src/components/colaboracao/useComentarios.ts`, `src/components/colaboracao/CampoComMencao.tsx`, `src/components/colaboracao/CaixaDeComentario.tsx`, `src/components/colaboracao/useAtividades.ts`, `src/components/colaboracao/LinhaDeAtividades.tsx`, `src/locales/pt/colaboracao.json`, `src/components/colaboracao/__tests__/colaboracao.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde. `useComentarios(entidadeTipo, entidadeId)`: lê `comentario` com `cancelado_em` nulo, fixados primeiro e depois por `created_at`, com nome e avatar do autor. Mutações: criar (`texto`, `mencoes`, `respondendo_a_id`); editar o próprio texto, gravando `editado_em`; fixar e desafixar (`fixado`); cancelar, preenchendo `cancelado_em`.
2. `CampoComMencao`: área de texto. Ao digitar `@`, abre a lista de usuários com a mesma busca do `SeletorUsuario` (E306); escolher insere `@Nome` e guarda o id. No envio, `mencoes` leva os ids dos nomes que continuam no texto.
3. `CaixaDeComentario`: props `entidadeTipo` e `entidadeId`. Mostra a conversa (resposta recuada um nível), o `CampoComMencao` e o botão "Comentar"; Ctrl+Enter envia. Comentário alterado mostra "editado". Comentário cancelado que tem respostas vira "Comentário removido".
4. `useAtividades(alvo)`, em que `alvo` é `{ entidadeTipo, entidadeId }` ou `{ processoId }`: lê `atividade` por `ocorrido_em` decrescente, 30 por página, com `useInfiniteQuery`, e filtro por `tipo`.
5. `LinhaDeAtividades`: lista agrupada por dia. Cada linha tem o ícone do `tipo`, o `titulo`, quem fez (`ator_id` vira nome; sem ele, `ator_externo`; sem os dois, "Sistema"), o selo da `origem` quando não é `tela`, e a hora. Tem filtro por tipo, com várias escolhas, e o botão "Carregar mais". Abrir a linha mostra `detalhe` em pares de nome e valor.
6. Ponha os textos em `src/locales/pt/colaboracao.json` e os rótulos dos dois domínios em `src/locales/pt/dominios.json`.
7. Escreva os testes: criar, responder, editar, cancelar por papel, menção gravando o id, filtro de atividade, paginação e os estados.

**Detalhes que não podem faltar**
- `atividade` é só inserção e só por função (G15): a tela nunca grava nela. O registro de que alguém comentou nasce no banco.
- Em `comentario`, criam e alteram todos menos o leitor; cancelam o autor, o coordenador e o administrador (G24). O leitor não vê o campo de comentar.
- Comentário é texto puro, mostrado com as quebras de linha e sem HTML. `@Nome` aparece em destaque.
- A notificação de quem foi mencionado nasce no servidor. A tela não insere em `notifications` (ver Lacunas).
- `entidade_tipo` é o nome da tabela da entidade: `processo_importacao`, `fornecedor_exterior`, `pedido_exterior` e assim por diante.
- "Excluir" comentário é cancelar. Não existe `delete`.
- Os tipos e as origens vêm de `src/dominio/valores.ts`; tipo sem ícone definido usa o ícone padrão, sem quebrar.

**Pronto quando**
- [ ] Comentar com `@` grava `mencoes` com o id do usuário escolhido (teste)
- [ ] Sessão simulada de `viewer` vê a conversa e não vê o campo de comentar
- [ ] Cancelar comentário alheio só aparece para `coordinator` e `admin`
- [ ] A linha de atividades mostra "Sistema" para atividade sem `ator_id` e sem `ator_externo`
- [ ] O filtro por tipo vai ao servidor, e "Carregar mais" traz a página seguinte
- [ ] Nenhuma chamada grava em `atividade` nem em `notifications` (teste)

**Como verificar**
`npm run test -- src/components/colaboracao` verde. No banco local: `select count(*) from information_schema.columns where table_name = 'comentario' and column_name in ('mencoes','respondendo_a_id','fixado','editado_em','cancelado_em');` devolve `5`. A prova pela tela é feita na E373: `select texto, mencoes from comentario order by created_at desc limit 1;` mostra o texto e o id mencionado.

**Não fazer**
- Não montar a aba Histórico do processo (E373).
- Não criar editor de texto rico.
- Não enviar e-mail nem aviso a partir do navegador.

### E309 — Criar etiquetas, visões salvas e preferências do usuário
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E037, E296, E299, E300, E302, E304
- **Contrato:** tabelas `etiqueta`, `etiqueta_vinculo`, `visao_salva` e `preferencia_usuario` (`plano/contrato/dados_01_base_e_transversais.md`); grupos G10, G24 e G25 (`plano/contrato/permissoes.md`); componente `VisoesSalvas` (tela `/processos/lista`, `plano/contrato/telas_1_acesso_inicio_processos.md`)
- **Arquivos:** `src/components/etiquetas/useEtiquetas.ts`, `src/components/etiquetas/Etiqueta.tsx`, `src/components/etiquetas/SeletorDeEtiquetas.tsx`, `src/components/tabela/useVisoesSalvas.ts`, `src/components/tabela/VisoesSalvas.tsx`, `src/lib/preferencias/usePreferencia.ts`, `src/lib/preferencias/SincronizarPreferencias.tsx`, `src/features/layout/components/LayoutAutenticado.tsx`, `src/components/etiquetas/__tests__/etiquetas.test.tsx`, `src/components/tabela/__tests__/VisoesSalvas.test.tsx`, `src/lib/preferencias/__tests__/usePreferencia.test.ts`

**Correções das simulações (valem sobre o texto abaixo)**
- Tirar etiqueta apaga o vínculo.

**O que fazer**
1. Sem arquivo de origem no molde. `useEtiquetas(escopo)` lê `etiqueta` do escopo pedido e do escopo `geral`; `useEtiquetasDe(entidadeTipo, entidadeId)` lê os vínculos da entidade.
2. `Etiqueta`: selo com `nome` e `cor`; a cor do texto (clara ou escura) é calculada para dar contraste.
3. `SeletorDeEtiquetas`: lista com busca. Marcar insere em `etiqueta_vinculo` (`etiqueta_id`, `entidade_tipo`, `entidade_id`); desmarcar desfaz o vínculo. "Criar etiqueta <nome>" só aparece para coordenador e administrador (G10), com escolha entre dez cores e do escopo.
4. `useVisoesSalvas(tela)`: lê as visões do usuário e as marcadas `compartilhada`. Mutações: salvar (`nome`, `filtros`, `colunas`, `ordenacao`, `agrupamento`), renomear, atualizar com o estado atual, marcar `padrao`, compartilhar e excluir.
5. `VisoesSalvas`: props `tela`, `estadoAtual` e `aoAplicar(estado)`. Menu com a lista de visões e as ações "Salvar visão atual", "Atualizar <nome>", "Definir como padrão", "Compartilhar com a empresa" e "Excluir". Funciona com a `TabelaDados` (recebe `estadoAtual` e `aplicarEstado` da E304) e com qualquer tela que guarde filtros na URL, como o Kanban.
6. Ao abrir uma tela sem nenhum parâmetro na URL, `VisoesSalvas` aplica a visão `padrao` do usuário, se houver.
7. `usePreferencia(chave, padrao)`: lê `preferencia_usuario` e grava com `upsert` em (`usuario_id`, `chave`); a tela muda na hora, e o erro desfaz a mudança.
8. `SincronizarPreferencias`, montado no `LayoutAutenticado`: ao entrar, aplica no `ProvedorDeTema` as chaves `tema` e `densidade` do banco; mudança feita na tela é gravada no banco.
9. Escreva os testes: marcar e desmarcar etiqueta, criar etiqueta por papel, salvar e aplicar visão, uma só visão padrão, nome repetido, visão de outra pessoa, e a preferência com erro desfeito.

**Detalhes que não podem faltar**
- Nome de visão repetido bate na restrição `UQ (usuario_id, tela, nome)`: mostre "Você já tem uma visão com esse nome."
- Só uma visão `padrao` por usuário e por tela: ao marcar uma, desmarque antes as outras do mesmo usuário e tela.
- Visão compartilhada de outra pessoa pode ser aplicada, mas não alterada nem excluída; ofereça "Salvar como minha". Excluir visão própria usa `delete` (permitido em G25) e pede confirmação.
- `tela` é a rota sem parâmetros (`/processos`, `/processos/lista`, `/conteineres`).
- Chaves de preferência usadas: `tema` (`claro`, `escuro`, `sistema`), `densidade` (`confortavel`, `compacta`), `visao_inicial_processos` (`kanban`, `lista`, `calendario`, `linha-do-tempo`, `mapa`) e `resumo_diario_hora`.
- `etiqueta_vinculo` não tem `cancelado_em` no contrato, e G24 não cita `DELETE`. Para desfazer o vínculo, faça o que a migração da E037 concedeu (cancelamento ou `delete`); se ela não concedeu nenhum dos dois, pare e registre (ver Lacunas).
- O leitor não etiqueta (G24: todos menos leitor). O escopo da etiqueta é um de `processo`, `fornecedor`, `produto` e `geral`.

**Pronto quando**
- [ ] Marcar uma etiqueta cria o vínculo; marcar de novo não duplica (restrição única tratada sem erro na tela)
- [ ] "Criar etiqueta" não aparece para sessão simulada de `buyer`
- [ ] Salvar, recarregar e aplicar uma visão devolve filtros, colunas, ordenação e agrupamento iguais (teste)
- [ ] Marcar uma segunda visão como padrão deixa só ela marcada
- [ ] Trocar o tema grava `tema` em `preferencia_usuario`; ao entrar em outro navegador, o tema vem do banco
- [ ] Erro ao gravar preferência devolve a tela ao valor anterior e avisa

**Como verificar**
`npm run test -- src/components/etiquetas src/components/tabela src/lib/preferencias` verde. No banco local: `select tela, nome, padrao from visao_salva where usuario_id = '<id do usuário>' and padrao;` devolve no máximo uma linha por tela; `select chave, valor from preferencia_usuario where usuario_id = '<id do usuário>';` mostra `tema` depois da troca.

**Não fazer**
- Não criar a tela de preferências (E328).
- Não guardar visão nem preferência em `localStorage` como fonte principal.
- Não criar tela de cadastro de etiquetas.

### E310 — Criar as notificações em tempo real e os avisos na tela
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E027, E126, E298, E299, E300, E302
- **Contrato:** tabelas `notifications` e `notification_preferences` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); tela `/notificacoes` e regras válidas para todas as telas, quinto item ("toda ação que grava mostra confirmação de sucesso ou o motivo da falha; ação destrutiva pede confirmação"), em `plano/contrato/telas_1_acesso_inicio_processos.md`
- **Arquivos:** `src/lib/tempoReal.ts`, `src/components/notificacoes/useNotificacoes.ts`, `src/components/notificacoes/SinoDeNotificacoes.tsx`, `src/components/notificacoes/ItemDeNotificacao.tsx`, `src/components/DialogoDeConfirmacao.tsx`, `src/lib/avisos.ts`, `src/features/layout/components/Cabecalho.tsx`, `src/features/acesso/hooks/useAuth.tsx`, `src/locales/pt/notificacoes.json`, `src/lib/__tests__/tempoReal.test.ts`, `src/components/notificacoes/__tests__/notificacoes.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- `ocorrencia` também chega pelo Realtime.

**O que fazer**
1. Procure no molde como a tabela `notifications` é lida (busque `notifications` em `SUP:src/`) e use como ponto de partida; os nomes de coluna são os de `types.ts`.
2. `src/lib/tempoReal.ts`: `useTempoReal({ tabela, filtro, eventos, aoMudar })` abre um canal `postgres_changes` no esquema `public` (`eventos` é `INSERT` e `UPDATE` por padrão; nada é apagado, então `DELETE` não é assinado), junta os avisos por 500 ms antes de chamar `aoMudar` e fecha o canal ao desmontar. Canal em `CHANNEL_ERROR`, `TIMED_OUT` ou `CLOSED` tenta de novo com espera crescente; enquanto não volta, o hook devolve `ligado = false`, para a consulta usar `refetchInterval` de 60 segundos.
3. `useNotificacoes()`: lista paginada das notificações do usuário, contagem de não lidas, `marcarComoLida(id)` e `marcarTodas()`. Assina `INSERT` e `UPDATE` de `notifications` com filtro pelo usuário e invalida a consulta a cada aviso.
4. `ItemDeNotificacao`: título, texto, tempo relativo e marca de não lida. Clicar marca como lida e navega para o destino que a notificação traz.
5. `SinoDeNotificacoes`, no ponto de encaixe do `Cabecalho`: ícone com o contador (acima de 99 mostra "99+") e rótulo acessível "Notificações, N não lidas". Abre um painel com as 10 mais recentes, "Marcar todas como lidas" e "Ver todas", para `/notificacoes`.
6. Notificação nova com a aba visível gera um aviso com o título e a ação "Abrir".
7. Complete `src/lib/avisos.ts` (E299): `avisar.comDesfazer(texto, aoDesfazer)`; duração de 5 segundos, e de 8 nos erros; região `aria-live`; avisos iguais em sequência viram um só.
8. Crie `DialogoDeConfirmacao` sobre o `alert-dialog`: props `titulo`, `descricao`, `rotuloConfirmar`, `destrutivo` e `pedirMotivo` (campo de texto obrigatório, com mínimo de caracteres). É o diálogo de "cancelar com motivo" de todas as telas.
9. Escreva os testes: canal simulado invalidando a consulta, reconexão, contador, marcar lida, marcar todas, aviso de notificação nova e o diálogo com motivo obrigatório.

**Detalhes que não podem faltar**
- A tela só lê e marca como lida. Quem cria notificação é o servidor (`notificacoes-enviar`, E268).
- Tempo real invalida a consulta; não escreve dado do canal no cache nem na tela. O conteúdo do aviso serve só de sinal.
- Visão não emite aviso: assine a tabela de base e invalide a consulta da visão.
- Um canal por tabela e filtro, reaproveitado entre componentes. Em `sair()`, chame `supabase.removeAllChannels()`.
- Se `notifications` não estiver na publicação `supabase_realtime` (E126), pare e registre em `PROGRESSO.md`. Não crie migração nesta etapa.
- O aviso não rouba o foco e pode ser fechado pelo teclado. Não use som nem notificação do sistema operacional.
- O destino da notificação é validado: só caminho interno começado por `/`.

**Pronto quando**
- [ ] Inserir uma linha em `notifications` para o usuário faz o contador subir sem recarregar (teste com canal simulado)
- [ ] Com o canal em erro, a consulta passa a se repetir a cada 60 segundos; ao reconectar, para
- [ ] "Marcar todas como lidas" zera o contador
- [ ] `DialogoDeConfirmacao` com `pedirMotivo` não confirma com o motivo vazio
- [ ] `sair()` fecha todos os canais (teste)
- [ ] Nenhuma chamada insere em `notifications`

**Como verificar**
`npm run test -- src/lib src/components/notificacoes` verde. No banco local: `select count(*) from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'notifications';` devolve `1`.

**Não fazer**
- Não criar a tela `/notificacoes` (E327) nem as preferências de notificação (E328).
- Não enviar notificação a partir do navegador.
- Não assinar aqui as tabelas do Kanban (E329) nem as do painel (E320).

### E311 — Criar a paleta de comandos e a busca global
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E193, E299, E300, E301, E302, E303
- **Contrato:** tela `/busca`, componentes `PaletaDeComandos` e `ResultadosAgrupados` e o atalho Ctrl+K (`plano/contrato/telas_1_acesso_inicio_processos.md`); função `busca_global` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/components/busca/useBuscaGlobal.ts`, `src/components/busca/ResultadosAgrupados.tsx`, `src/components/busca/comandos.ts`, `src/components/busca/PaletaDeComandos.tsx`, `src/components/busca/BotaoDeBusca.tsx`, `src/features/layout/components/Cabecalho.tsx`, `src/locales/pt/busca.json`, `src/components/busca/__tests__/busca.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde. Base: `command` do shadcn sobre `cmdk` `^1.1.1`.
2. `useBuscaGlobal(termo)`: chama `busca_global(termo)` depois de 250 ms sem digitação, com mínimo de 2 caracteres e `staleTime` de 30 segundos. Devolve as linhas com `tipo`, `id`, `titulo`, `subtitulo` e `rota`.
3. `ResultadosAgrupados`: agrupa as linhas por `tipo`, na ordem em que a função devolve. O rótulo de cada tipo vem de `src/locales/pt/busca.json`; tipo sem rótulo mostra o próprio valor. Cada item mostra o título com o trecho encontrado em destaque e o subtítulo. Prop `limitePorGrupo` (na paleta, 5).
4. `comandos.ts`: navegação com os itens de `menu.ts` (E302), filtrados pelo papel; e as ações "Novo processo" (`/processos/novo`), "Nova simulação" (`/simulador/nova`), "Nova cotação" (`/cotacoes/nova`), "Minha conta" (`/perfil`), "Alternar tema" e "Sair". Cada ação com rota só aparece se `hasRole(PAPEIS_POR_HREF[rota])`.
5. `PaletaDeComandos`: diálogo que abre com Ctrl+K, com Cmd+K e pelo `BotaoDeBusca` do cabeçalho. Sem termo, mostra navegação e ações; com termo, mostra os comandos que casam e os `ResultadosAgrupados`. Enter navega para a `rota` do item e fecha. O último item é "Ver todos os resultados", que leva a `/busca?q=<termo>`.
6. Estados dentro da paleta: linhas de esqueleto enquanto busca; "Nada encontrado para <termo>. Tente o código do processo, o BL ou o contêiner."; e o erro, com "Tentar de novo".
7. Ponha `BotaoDeBusca` no ponto de encaixe do `Cabecalho` (campo falso com o texto "Buscar…" e a dica "Ctrl K").
8. Escreva os testes: atalho abre e Esc fecha; a busca espera e cancela a anterior; agrupamento; limite por grupo; Enter navega; comando escondido por papel; rota inválida ignorada.

**Detalhes que não podem faltar**
- A `rota` vem do banco. Só aceite caminho interno: começa com `/`, não começa com `//` e não tem esquema. Item com rota inválida não é mostrado.
- A busca respeita o RLS de quem consulta, dentro da função. A tela não filtra resultado por papel.
- O atalho não funciona sem sessão nem nas rotas `/publico/...`.
- O destaque do termo é feito com texto, sem HTML.
- Ao fechar, o foco volta para onde estava.
- A paleta não guarda histórico de busca.
- A lista da paleta é lida por leitor de tela como lista com grupos; setas percorrem os itens.

**Pronto quando**
- [ ] Ctrl+K abre a paleta em qualquer rota autenticada e Esc fecha devolvendo o foco
- [ ] Digitar `IMP-20` faz uma chamada a `busca_global` depois de 250 ms, e não uma por tecla (teste)
- [ ] Resultados de três tipos aparecem em três grupos, com no máximo 5 por grupo
- [ ] Enter em um resultado navega para a `rota` dele
- [ ] "Novo processo" não aparece para sessão simulada de `viewer`
- [ ] Linha com `rota` igual a `https://exemplo.com` é ignorada (teste)

**Como verificar**
`npm run test -- src/components/busca` verde. No banco local, com os dados de demonstração da E220: `select tipo, titulo, rota from busca_global('IMP') limit 5;` devolve processos com `rota` começada por `/processos/`.

**Não fazer**
- Não criar a página `/busca` (E327).
- Não buscar em tabela direto pela tela: só por `busca_global`.
- Não criar atalhos de teclado além do Ctrl+K.

### E312 — Criar as dicas contextuais e o glossário ao passar o mouse
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E161, E162, E218, E296, E299, E305
- **Contrato:** tabelas `dica_contextual` e `glossario_termo` (`plano/contrato/dados_10_conhecimento_riscos.md`); grupo G21 (`plano/contrato/permissoes.md`); regra da tela `/conhecimento/glossario` ("termos do glossário viram dica ao passar o mouse em qualquer tela do sistema"), em `plano/contrato/telas_3_financeiro_simuladores_cadastros.md`
- **Arquivos:** `src/components/ajuda/useDicas.ts`, `src/components/ajuda/DicaContextual.tsx`, `src/components/ajuda/useGlossario.ts`, `src/components/ajuda/TermoGlossario.tsx`, `src/components/ajuda/marcarTermos.tsx`, `src/components/formulario/RotuloCampo.tsx`, `src/components/markdown/LeitorMarkdown.tsx`, `src/components/ajuda/__tests__/ajuda.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde. Base: `popover`, `hover-card` e `tooltip` do shadcn (pacotes Radix; `@radix-ui/react-tooltip` `^1.5.1`).
2. `useDicas()`: lê de uma vez todas as linhas de `dica_contextual` com `ativo`, com `staleTime` de 1 hora e `meta.persistir`, e indexa por `chave`.
3. `DicaContextual`: prop `chave` (por exemplo `processo.incoterm`, `etapa.despacho`, `simulador.icms`). Sem dica para a chave, não desenha nada. Com dica, desenha um ícone "i" na cor da `gravidade`, que abre um painel com `titulo`, `texto_md` (pelo `LeitorMarkdown`), a ligação "Ler o artigo" (`/conhecimento/<slug>`, quando há `artigo_id`) e "Ver no glossário" (quando há `glossario_termo_id`).
4. `useGlossario()`: lê todos os `glossario_termo` (`termo`, `sigla`, `termo_en`, `definicao`, `exemplo`), com o mesmo cache, e monta um índice por termo e por sigla.
5. `TermoGlossario`: envolve um texto e o sublinha com pontilhado. Ao passar o mouse, ao receber foco e ao toque, abre um cartão com sigla, termo, nome em inglês, definição, exemplo e a ligação `/conhecimento/glossario?termo=<termo>`. Fecha com Esc.
6. `marcarTermos(texto)`: devolve o texto com a primeira ocorrência de cada termo conhecido envolvida em `TermoGlossario`. Sigla casa por palavra inteira e respeita maiúsculas (BL, ETA, DUIMP); termo de mais de uma palavra casa sem diferenciar maiúsculas.
7. Ligue: `RotuloCampo` (E305) passa a aceitar a prop `dica` (uma chave) e passa o rótulo por `marcarTermos`; `LeitorMarkdown` marca os termos nos parágrafos, com a prop `marcarGlossario` ligada por padrão.
8. Escreva os testes: dica ausente, dica presente com artigo, cartão por foco e por toque, `marcarTermos` com sigla, com termo composto, sem marcar dentro de ligação e sem marcar duas vezes.

**Detalhes que não podem faltar**
- "Em qualquer tela" se cumpre passando por `marcarTermos` os rótulos de campo, os cabeçalhos de coluna e os textos de ajuda. Não varra o documento inteiro.
- Não marque termo dentro de ligação, de código, de campo de entrada nem dentro de outro `TermoGlossario`.
- Passar o mouse não basta: o cartão tem de abrir por foco de teclado e por toque.
- As duas tabelas são pequenas (carga da E218): leia tudo de uma vez; nada de consulta por termo.
- Leitura para todos os autenticados (G21). Editar dica e termo não é desta etapa (E435 e E436).
- Chave de dica que não existe não é erro em produção. Em desenvolvimento, escreva um aviso no console com a chave, para a carga ser completada.
- As rotas `/publico/...` não usam dica nem glossário: sem sessão não há leitura.

**Pronto quando**
- [ ] `<DicaContextual chave="chave.que.nao.existe" />` não desenha nada
- [ ] Uma dica com `artigo_id` mostra a ligação para `/conhecimento/<slug>`
- [ ] `marcarTermos('Confira o BL e o ETA no BL')` marca "BL" uma vez e "ETA" uma vez (teste)
- [ ] O cartão do termo abre com Tab e fecha com Esc
- [ ] As duas leituras acontecem uma vez por sessão, e não uma por componente (teste conta as chamadas)

**Como verificar**
`npm run test -- src/components/ajuda src/components/formulario src/components/markdown` verde. No banco local: `select count(*) from glossario_termo;` e `select count(*) from dica_contextual where ativo;` devolvem os totais carregados na E218, maiores que zero.

**Não fazer**
- Não criar as telas de glossário e de manual (E435 e E436).
- Não criar texto de dica no código: toda dica vem de `dica_contextual`.

### E313 — Configurar idiomas e formatação: português no sistema, inglês e chinês nas telas públicas
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E038, E295, E297, E301, E303, E305
- **Contrato:** `plano/README.md`, seção 5 ("Textos em `src/locales/pt/`; valores de domínio vindos de `src/dominio/valores.ts`"); `plano/contrato/dados_00_convencoes.md`, seção 4 (rótulos em `src/locales/pt/dominios.json`); tela `/publico/cotacao/:token` ("interface em inglês com alternância para chinês") e coluna `link_publico.idioma` (`plano/contrato/telas_1_acesso_inicio_processos.md` e `plano/contrato/dados_01_base_e_transversais.md`); `pesquisa/08_padroes_do_ecossistema.md`, seção 1.1
- **Arquivos:** `src/i18n/index.ts`, `src/i18n/usarIdiomaPublico.ts`, `src/main.tsx`, `src/locales/pt/*.json`, `src/locales/pt/dominios.json`, `src/locales/pt/publico.json`, `src/locales/en/publico.json`, `src/locales/zh/publico.json`, `src/lib/formato/numero.ts`, `src/lib/formato/moeda.ts`, `src/lib/formato/data.ts`, `src/lib/formato/documento.ts`, `src/lib/formato/medida.ts`, `src/i18n/__tests__/locales.test.ts`, `src/lib/formato/__tests__/formato.test.ts`

**O que fazer**
1. Adapte a configuração do molde em `SUP:src/i18n/` (`i18next` `^27.2.15`, `react-i18next` `^17.1.13`) para `src/i18n/index.ts`: `lng: 'pt'`, `fallbackLng: 'pt'`, `supportedLngs: ['pt', 'en', 'zh']`, sem detector de idioma do navegador. O molde tem `pt`, `en` e `es`; o Comex tem `pt`, `en` e `zh`. Importe `src/i18n` uma vez, em `src/main.tsx`, antes de desenhar.
2. Namespaces: `comum`, `validacao`, `dominios`, `layout`, `tabela`, `arquivos`, `colaboracao`, `notificacoes`, `busca`, `publico` e um por pasta de `src/features/`. O `pt` é carregado junto com a aplicação; `en` e `zh` são carregados sob demanda, só pelas rotas `/publico/...`.
3. Troque por `useTranslation(<namespace>)` todas as importações diretas de JSON de texto feitas nas E301 a E312 (ache com `grep -RIn "locales/pt" src --include=*.tsx`). `rotas.json` continua lido por `tituloDaRota`.
4. Complete `src/locales/pt/dominios.json` com um rótulo para cada valor de cada domínio de `src/dominio/valores.ts`.
5. Crie `publico.json` em `pt`, `en` e `zh` (chinês simplificado), com as mesmas chaves: os textos comuns das telas públicas (cabeçalho, envio, sucesso, link inválido ou vencido, prazo encerrado). As E455 e E456 acrescentam os textos de cada tela nos três arquivos.
6. `usarIdiomaPublico(idiomaDoLink)`: nas rotas `/publico/...`, o idioma é o do parâmetro `?lang=` (`pt`, `en` ou `zh`); sem ele, o `idioma` do `link_publico` que a função de borda devolve; sem os dois, `en`. A alternância grava `?lang=`, define o atributo `lang` de `<html>` e, ao sair da rota pública, o idioma volta para `pt`.
7. Em `src/lib/formato/`, crie as funções: `formatarNumero`, `formatarPercentual`, `formatarMoeda(valor, codigoDaMoeda)` (com `Intl.NumberFormat` e as casas de `moeda.casas_decimais`), `formatarData` (`dd/MM/aaaa`), `formatarDataHora`, `formatarTempoRelativo`, `formatarDias`, `formatarCNPJ`, `formatarNCM`, `formatarConteiner` (`MSKU 123456-5`), `formatarPeso` (kg) e `formatarVolume` (m³). Todas recebem o idioma como último argumento opcional, com `pt` por padrão.
8. Escreva `locales.test.ts`: os três `publico.json` têm as mesmas chaves; todo valor de `valores.ts` tem rótulo em `pt/dominios.json`. Escreva `formato.test.ts` com um caso por função e o caso de valor nulo.

**Detalhes que não podem faltar**
- O sistema autenticado é só em português: o layout não tem seletor de idioma, e `profiles.preferred_locale` não muda a língua do sistema.
- Inglês e chinês existem só nas quatro rotas `/publico/...`. Não traduza os outros namespaces.
- Coluna `date` é formatada sem passar por fuso, com `parseISO`; coluna `timestamptz` aparece no fuso do navegador.
- Valor nulo ou vazio vira "—". Nunca aparece "null", "NaN" nem "Invalid Date".
- Valor de domínio nunca aparece cru na tela (`maritimo_fcl`): sempre o rótulo.
- Os textos em inglês e em chinês redigidos aqui precisam de revisão de uma pessoa antes da F30: registre em `PROGRESSO.md`, em "Decisões pendentes do dono".
- Chave ausente em `en` ou `zh` cai para `pt` e, em desenvolvimento, gera aviso no console.
- Plural usa o recurso do i18next (`_one` e `_other`), não concatenação.

**Pronto quando**
- [ ] `locales.test.ts` passa: mesmas chaves nos três `publico.json` e rótulo para todos os valores de domínio
- [ ] `grep -RIln "locales/pt" src --include=*.ts --include=*.tsx` só devolve `src/routes/tituloDaRota.ts`, `src/i18n/index.ts` e arquivos de teste
- [ ] `/publico/cotacao/abc?lang=zh` põe `lang="zh"` em `<html>`; voltar para `/entrar` devolve `lang="pt"` (teste)
- [ ] `formatarMoeda('1234.5', 'BRL')` devolve `R$ 1.234,50` e `formatarData('2027-03-01')` devolve `01/03/2027` nos fusos `America/Sao_Paulo` e `Asia/Shanghai`
- [ ] Todas as funções de formato devolvem "—" para nulo
- [ ] Os testes das E301 a E312 continuam verdes depois da troca para `useTranslation`

**Como verificar**
```
npm run test -- src/i18n src/lib/formato
TZ=Asia/Shanghai npm run test -- src/lib/formato
npm run test
```
Esperado: tudo verde nas duas zonas de tempo.

**Não fazer**
- Não instalar detector de idioma nem criar seletor de idioma no sistema autenticado.
- Não traduzir para espanhol (o molde tem; o Comex não).
- Não escrever os textos das telas públicas de cotação, pedido, processo e despesa (E455 e E456).

### E314 — Criar os componentes de gráfico e de indicador
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E295, E296, E299, E303, E313
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (recharts 3); `plano/README.md`, seção 5 (teclado, contraste e rótulos); regras válidas para todas as telas, terceiro item (imprimir e exportar desligados), em `plano/contrato/telas_1_acesso_inicio_processos.md`
- **Arquivos:** `src/components/graficos/cores.ts`, `src/components/graficos/GraficoBase.tsx`, `src/components/graficos/TabelaAlternativa.tsx`, `src/components/graficos/GraficoDeBarras.tsx`, `src/components/graficos/GraficoDeLinhas.tsx`, `src/components/graficos/GraficoDeArea.tsx`, `src/components/graficos/GraficoDeRosca.tsx`, `src/components/graficos/Medidor.tsx`, `src/components/graficos/Minigrafico.tsx`, `src/components/graficos/CartaoIndicador.tsx`, `src/components/graficos/__tests__/graficos.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde. Biblioteca: `recharts` `^3.11.3`.
2. `cores.ts`: lê as variáveis CSS `--chart-1` a `--chart-5` e os tokens de saúde e de severidade da E296; `corDaSerie(i)` devolve a cor da série.
3. `GraficoBase`: moldura comum, com título, descrição, área de tamanho ajustável, os estados (carregando com `formato="painel"`, vazio e erro, todos compactos) e o botão "Ver como tabela", que troca o desenho por `TabelaAlternativa` (os mesmos dados em `<table>`). O desenho leva `role="img"` e um `aria-label` que resume o gráfico.
4. `GraficoDeBarras` (vertical ou horizontal, empilhado ou não), `GraficoDeLinhas`, `GraficoDeArea` e `GraficoDeRosca`: props `dados`, `series` (lista com `chave`, `rotulo` e `cor`), `eixoX`, `formatoDoValor` (função de `src/lib/formato`) e `aoClicar`.
5. `Medidor`: semicírculo com `valor`, `maximo`, `faixas` (lista com limite e cor), texto central e legenda. Serve ao limite do Radar.
6. `Minigrafico`: linha sem eixos, para caber em cartão.
7. `CartaoIndicador`: props `rotulo`, `valor`, `formato`, `variacao` (com seta e o texto "em relação a <período>"), `href` (o cartão inteiro vira ligação), `consulta` (estados próprios: esqueleto ao carregar; "—" com "Tentar de novo" no erro), `dica` (chave de `DicaContextual`) e `tom` (`neutro`, `atencao`, `critico`).
8. Escreva os testes, com a área ajustável simulada em tamanho fixo: cada gráfico desenha as séries; a alternância para tabela mostra os mesmos números; o `CartaoIndicador` cobre valor, erro e ligação; o `Medidor` cobre valor acima do máximo.

**Detalhes que não podem faltar**
- Eixos e dicas do gráfico usam os formatos da E313 (pt-BR).
- Cor nunca é o único sinal: toda série tem rótulo direto ou legenda; estado de saúde leva ícone.
- Sem dados, mostre `EstadoVazio` compacto, e não um eixo vazio.
- O gráfico não calcula indicador: recebe os números prontos de visão ou de função do banco.
- O `recharts` entra só nas páginas que usam gráfico; o `LayoutAutenticado` não o importa.
- Com 360 px, a legenda vai para baixo do gráfico e o rótulo longo é cortado com reticências, com o texto inteiro na dica.
- Com `prefers-reduced-motion`, a animação fica desligada.
- Não existe botão de exportar imagem nem de imprimir gráfico.

**Pronto quando**
- [ ] Os quatro gráficos, o `Medidor`, o `Minigrafico` e o `CartaoIndicador` estão exportados e tipados
- [ ] "Ver como tabela" mostra, para cada gráfico, os mesmos valores em `<table>` (teste)
- [ ] `CartaoIndicador` com `href` é uma única ligação focável, com rótulo e valor lidos juntos
- [ ] `Medidor` com valor acima do máximo enche até o fim e mostra o número real no texto
- [ ] `npm run build` mostra o `recharts` fora do arquivo principal
- [ ] O `vitest-axe` não aponta violação no `CartaoIndicador` nem no `GraficoBase`

**Como verificar**
`npm run test -- src/components/graficos` verde; `npm run build` e conferência, em `dist/assets`, de que o `recharts` está em arquivo separado do de entrada.

**Não fazer**
- Não criar os gráficos nomeados das telas (`GraficoProcessosPorEtapa`, `GraficoPTAX`, `GraficoGantt` e os demais): cada fase cria os seus sobre esta base.
- Não instalar outra biblioteca de gráfico.
- Não buscar dados dentro do componente de gráfico.

### E315 — Criar o componente de mapa
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E012, E295, E296, E303, E313
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 ("Mapa: MapLibre GL, com estilo aberto"); variável `VITE_MAPA_ESTILO_URL` (`plano/contrato/integracoes.md`, seção 6); colunas `local_logistico.latitude` e `longitude` (`plano/contrato/dados_02_referencia.md`) e `embarque.ultima_latitude` e `ultima_longitude` (`plano/contrato/dados_07_logistica.md`); telas que usam: `/processos/mapa`, `/processos/:id/embarque`, `/cadastros/locais` e `/`
- **Arquivos:** `src/components/mapa/tipos.ts`, `src/components/mapa/estiloDoMapa.ts`, `src/components/mapa/MapaBase.tsx`, `src/components/mapa/MapaBaseInterno.tsx`, `src/components/mapa/ListaDePontos.tsx`, `src/locales/pt/mapa.json`, `src/components/mapa/__tests__/MapaBase.test.tsx`

**O que fazer**
1. Sem arquivo de origem no molde: o Supply não tem mapa. Biblioteca: `maplibre-gl`, na versão fixada na E295.
2. `tipos.ts`: `PontoNoMapa` (`id`, `latitude`, `longitude`, `rotulo`, `descricao`, `tom`, `href`) e `LinhaNoMapa` (`id`, `pontos` como lista de pares `[longitude, latitude]`, `tracejada`, `tom`).
3. `estiloDoMapa.ts`: lê `VITE_MAPA_ESTILO_URL` com `lerAmbiente()` de `src/lib/env.ts` (E012) e devolve a URL ou nulo.
4. `MapaBaseInterno`, o único arquivo que importa `maplibre-gl` e `maplibre-gl/dist/maplibre-gl.css`: cria o mapa em um efeito, com `style` igual à URL; liga os controles de zoom e de atribuição; cria uma fonte GeoJSON de pontos com `cluster: true` e uma camada de linhas; o clique em um ponto chama `aoClicarPonto(id)` e abre um balão com rótulo e descrição; `ajustarAosPontos` enquadra todos com `fitBounds` e margem; mudança em `pontos` ou em `linhas` atualiza a fonte com `setData`, sem recriar o mapa; ao desmontar, chama `map.remove()`.
5. `MapaBase`: carrega `MapaBaseInterno` com `lazy()`. Props: `pontos`, `linhas`, `altura`, `aoClicarPonto`, `ajustarAosPontos`, `interativo` (com falso, sem arrastar e sem zoom, para o mini mapa) e `rotuloAcessivel`.
6. `ListaDePontos`: os mesmos pontos em lista de texto (rótulo, descrição e ligação). Fica sempre no documento para leitor de tela e aparece na tela quando o mapa não pode ser mostrado.
7. Estados: carregando (esqueleto com a altura do mapa); sem `VITE_MAPA_ESTILO_URL`, aviso "Mapa não configurado" e a `ListaDePontos` visível; navegador sem WebGL ou estilo que não carrega, `EstadoErro` compacto e a lista; sem pontos, `EstadoVazio` com a frase que a tela passar.
8. Escreva os testes com `maplibre-gl` simulado (o ambiente de teste não tem WebGL): cada estado; `setData` quando os pontos mudam; `remove` ao desmontar; ordem `[longitude, latitude]` na fonte; ponto sem coordenada fora do mapa e dentro da lista.

**Detalhes que não podem faltar**
- GeoJSON usa `[longitude, latitude]`; o banco guarda `latitude` e `longitude` em colunas separadas. Inverter é o erro mais comum: há teste para isso.
- Ponto sem coordenada não vai ao mapa: aparece só na lista, com "sem posição".
- O endereço do estilo não está em nenhum arquivo de `pesquisa/`: nenhuma URL de estilo é escrita no código nem no `.env.example`. O dono escolhe o provedor de estilo aberto e preenche a variável; registre em `PROGRESSO.md`, em "Decisões pendentes do dono". Os testes usam um estilo mínimo em objeto (`{ version: 8, sources: {}, layers: [] }`).
- A atribuição do mapa fica sempre visível.
- O estilo, os blocos do mapa e as fontes pedem os domínios do provedor em `connect-src` e `img-src`, e `worker-src blob:`, na política de segurança de conteúdo: anote em `PROGRESSO.md` para a E483.
- Não envie endereço nem nome de fornecedor a serviço externo de geocodificação: o mapa só desenha coordenadas que já estão no banco.
- O mini mapa (`interativo={false}`) não captura a rolagem da página.
- `maplibre-gl` não pode entrar no arquivo principal do `build`.

**Pronto quando**
- [ ] `MapaBase` com três pontos cria uma fonte GeoJSON com três feições em `[longitude, latitude]` (teste)
- [ ] Sem `VITE_MAPA_ESTILO_URL`, aparece "Mapa não configurado" e a lista dos pontos
- [ ] Mudar a prop `pontos` chama `setData` e não cria outro mapa (teste)
- [ ] Desmontar chama `map.remove()` uma vez
- [ ] `npm run build` deixa o `maplibre-gl` em arquivo separado do de entrada
- [ ] Nenhum endereço `http` aparece em `src/components/mapa/`, fora da pasta de testes

**Como verificar**
`npm run test -- src/components/mapa` verde; `npm run build` sem o `maplibre-gl` no arquivo de entrada; `grep -RIn "https\?://" src/components/mapa --exclude-dir=__tests__ | wc -l` devolve `0`. Com `VITE_MAPA_ESTILO_URL` preenchida pelo dono no `.env` local, a conferência visual é feita na E343 (mapa de embarques).

**Não fazer**
- Não criar `MapaEmbarques`, `MarcadorEmbarque`, `MapaRota`, `MapaLocais` nem `MiniMapaEmbarques`: são das E343, E359, E444 e E322.
- Não escolher provedor de mapa nem gravar chave de provedor.
- Não criar camada de navios ao vivo.

### E316 — Criar o tratamento global de erros, o limite de erro por rota e a telemetria
- **Fase:** F19 · **Tipo:** front
- **Depende de:** E012, E298, E299, E300, E301, E303
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (observabilidade: Sentry e identificador de requisição); variáveis `VITE_SENTRY_DSN`, `VITE_APP_ENV` e `VITE_ENABLE_DEBUG` (`plano/contrato/integracoes.md`, seção 6); `pesquisa/08_padroes_do_ecossistema.md`, seções 6 e 9.9 (ordem dos invólucros de rota)
- **Arquivos:** `src/lib/telemetria.ts`, `src/lib/erroGlobal.ts`, `src/components/ModuleErrorBoundary.tsx`, `src/components/estado/ErroDeAplicacao.tsx`, `src/routes/AppRoutes.tsx`, `src/lib/query/clienteDeConsulta.ts`, `src/features/acesso/hooks/useAuth.tsx`, `src/main.tsx`, `vite.config.ts`, `src/lib/__tests__/telemetria.test.ts`, `src/components/__tests__/ModuleErrorBoundary.test.tsx`, `src/routes/__tests__/rotasDoContrato.test.ts`

**O que fazer**
1. Copie do molde a partida do Sentry (procure `Sentry.init` em `SUP:src/`; `@sentry/react` `^11.29.0`) para `src/lib/telemetria.ts`. `iniciarTelemetria()` lê as variáveis com `lerAmbiente()` (E012) e só chama `Sentry.init` se `VITE_SENTRY_DSN` existir: `environment` igual a `VITE_APP_ENV`, `release` igual a `__APP_VERSION__` (E006), `sendDefaultPii: false`, amostragem de rastreio de 0,1 e sem gravação de sessão. Exporte `registrarErro(erro, contexto)`, `registrarEvento(nome, dados)` e `identificarUsuario(id)`, que envia só o id.
2. No `beforeSend`, tire: cabeçalhos `Authorization` e `apikey`; corpo de requisição; o token das rotas públicas (`/publico/<tipo>/<token>` vira `/publico/<tipo>/[token]`); e todo campo cujo nome contenha `senha`, `password`, `token`, `conta`, `iban` ou `swift`.
3. Copie do molde o `ModuleErrorBoundary` (procure o nome em `SUP:src/`), com a prop `module`. Ele captura erro de desenho, chama `registrarErro` com o módulo e a rota, mostra `EstadoErro` com "Tentar de novo" (reinicia o limite) e "Voltar ao painel", e reinicia sozinho quando a rota muda.
4. Em `AppRoutes.tsx`, ponha o limite em todas as rotas, na ordem do molde: `ProtectedRoute` → `ModuleErrorBoundary module="…"` → `RouteSkeleton` → página. Nas rotas públicas: `ModuleErrorBoundary module="publico"` → `RouteSkeleton` → página. O valor de `module` é o campo "Módulo" da tela, sem acento: `acesso`, `publico`, `inicio`, `processos`, `inteligencia`, `fornecedores`, `compra`, `financeiro`, `simulador`, `ferramentas`, `planejamento`, `conhecimento`, `cadastros`, `relatorios` ou `configuracoes`.
5. Trate a falha ao baixar o arquivo de uma página (acontece depois de publicação nova): recarregue a página uma vez, marcando em `sessionStorage` para não repetir; se falhar de novo, mostre "Há uma versão nova do sistema. Recarregue a página."
6. `erroGlobal.ts`: escuta `error` e `unhandledrejection` da janela e chama `registrarErro`. Em `src/main.tsx`, ponha um limite de erro de topo com `ErroDeAplicacao` (tela inteira: "Algo deu errado", botão "Recarregar" e o código de suporte).
7. Ligue o `QueryCache` e o `MutationCache` (E299) a `registrarErro`, com `requestId`, código e chave da consulta. Códigos `42501`, 401, 403, 404 e 422 não são erro: vão como evento informativo.
8. Em `vite.config.ts`, use `build.sourcemap: 'hidden'`. Chame `identificarUsuario` quando a sessão começa e limpe ao sair.
9. Amplie `rotasDoContrato.test.ts`: toda `<Route>` com página tem `ModuleErrorBoundary`. Escreva os testes do limite (captura, nova tentativa, reinício ao trocar de rota) e do `beforeSend` (cada item do passo 2).

**Detalhes que não podem faltar**
- Sem `VITE_SENTRY_DSN`, tudo funciona e nada é enviado. Com `VITE_ENABLE_DEBUG=true`, o que seria enviado é escrito no console.
- Nunca saem do navegador: token de link público, sessão, senha, dado bancário e corpo de formulário.
- Um erro em uma página não derruba o menu nem o cabeçalho: o limite fica dentro do `LayoutAutenticado`.
- Erro mostrado ao usuário é sempre em português, com o código de suporte (`requestId` ou o identificador do evento).
- O domínio de recebimento do Sentry entra em `connect-src` da política de segurança de conteúdo na E483: anote em `PROGRESSO.md`.
- O envio dos mapas de código ao Sentry e os alertas ao time são da E486.

**Pronto quando**
- [ ] As 115 rotas têm `ModuleErrorBoundary` com o módulo certo (teste)
- [ ] Uma página que lança erro mostra `EstadoErro` dentro do layout, e "Tentar de novo" volta a desenhar (teste)
- [ ] `beforeSend` tira `Authorization`, o token de `/publico/cotacao/<token>` e campos com `senha` e `iban` (teste)
- [ ] Sem `VITE_SENTRY_DSN`, `Sentry.init` não é chamado (teste)
- [ ] Erro `42501` de consulta não vira erro na telemetria; erro 500 vira, com `requestId`
- [ ] Falha ao baixar página recarrega uma vez só (teste)

**Como verificar**
`npm run test -- src/lib src/components src/routes` verde; `npm run build` gera os mapas de código sem referência a eles nos arquivos servidos (`grep -L "sourceMappingURL" dist/assets/*.js | wc -l` igual ao número de arquivos `.js`).

**Não fazer**
- Não gravar o DSN nem chave do Sentry no repositório: só o nome da variável.
- Não criar `vercel.json` nem fluxo em `.github/` (E483 e E486).
- Não registrar na telemetria o conteúdo de campos de formulário.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E300: o contrato não traz o formato do JSON de `perfil_atual()` (só "perfil, papéis e empresas"); a etapa manda ler a migração da E025.
- E301: as abas de `/processos/:id` e as telas de detalhe não têm linha "Papéis"; adotei a herança da tela-mãe. `/cotacoes/nova` também não tem; registrei com a lista de edição de `/cotacoes` (comprador, coordenador, administrador).
- E301: `/simulador`, `/simulador/nova` e `/simulador/comparar/:id` dizem "Papéis: todos", mas o grupo G20 de `permissoes.md` não deixa leitor e assistente lerem `simulacao_custo`. A rota fica aberta e a tela mostra "sem permissão"; falta decidir qual dos dois vale.
- E297 e E302: `plano/00_VISAO_E_ARQUITETURA.md`, seção 6, não lista `layout` entre as pastas de `src/features/` nem `src/hooks/` e `src/test/`; adotei as três, que existem no molde ou são pedidas por outras fases.
- E303 a E316: o contrato não nomeia os componentes de base. Nomes adotados: `EstadoCarregando`, `EstadoVazio`, `EstadoErro`, `EstadoSemPermissao`, `ConteudoComEstados`, `TabelaDados`, `BotaoExportar`, `Formulario`, `CampoMoeda`, `CampoPercentual`, `CampoData`, `CampoNCM`, `CampoCNPJ`, `CampoConteiner`, `CampoMarkdown`, `SeletorFornecedor`, `SeletorProduto`, `SeletorParceiro`, `SeletorNCM`, `SeletorLocal`, `SeletorMoeda`, `SeletorUsuario`, `ListaDeAnexos`, `VisualizadorImagem`, `Etiqueta`, `SeletorDeEtiquetas`, `SinoDeNotificacoes`, `DialogoDeConfirmacao`, `DicaContextual`, `TermoGlossario`, `CartaoIndicador`, `Medidor` e `MapaBase`.
- E304: o contrato cita três componentes de exportar (`ExportarTabela`, `ExportarVisiveis`, `ExportarRelatorio`) sem dizer se são o mesmo; a base é uma só (`BotaoExportar`).
- E305: a regra do dígito verificador do CNPJ alfanumérico e o algoritmo da ISO 6346 não estão em `pesquisa/`; a etapa manda seguir as funções do banco (E061 e E128). A biblioteca de markdown não está na tabela de tecnologia.
- E306: não há visão nem função para listar usuários com o papel de cada um; por isso `SeletorUsuario` não filtra por papel (necessário para "atribuir responsável" a quem pode).
- E307: o contrato não diz o limite de tamanho nem os tipos de arquivo aceitos por bucket.
- E308: o contrato não diz quem cria a notificação de menção em `comentario` (não há função nem gatilho citado).
- E309: `etiqueta_vinculo` não tem `cancelado_em` e o grupo G24 não concede `DELETE`; falta dizer como se tira uma etiqueta de uma entidade.
- E310: as colunas de `notifications` e de `notification_preferences` não estão no contrato (vêm do molde), e a lista de tabelas publicadas no Realtime (E126) não está no contrato; o front precisa de `notifications`, `alerta`, `ocorrencia`, `processo_importacao` e `processo_checklist_item`.
- E313: `link_publico.idioma` tem padrão `pt`, e a tela `/publico/cotacao/:token` pede inglês com alternância para chinês; falta dizer qual vale quando o link nasce com `pt`. Adotei: `?lang=`, depois o idioma do link, depois `en`.
- E315: nenhum arquivo de `pesquisa/` traz o endereço de um estilo aberto para `VITE_MAPA_ESTILO_URL`.
