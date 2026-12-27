# F00 — Preparação do repositório e do ambiente

Objetivo: deixar o repositório pronto para qualquer etapa seguinte rodar com lint, tipos, testes e integração contínua. Antes desta fase o repositório só tem `README.md`, `HISTORICO.md`, `dados/`, `plano/` e `pesquisa/`. No fim existem a estrutura de pastas, o `package.json` com os scripts padrão (um só gerenciador: npm), o banco local pelo Supabase CLI, o esqueleto do front, as três famílias de teste (Vitest, `deno test`, pgTAP), a integração contínua, o `.env.example`, o `verificar-contrato` e o `PROGRESSO.md`. Para conferir a fase inteira: em máquina limpa, `npm ci`, `npx supabase start` e `npm run verificar` terminam sem erro, e a integração contínua fica verde na PR.

Contrato desta fase: `plano/README.md`, `plano/00_VISAO_E_ARQUITETURA.md` (seções 5 e 6), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/integracoes.md` (seções 1 e 6) e `pesquisa/08_padroes_do_ecossistema.md` (seções 1, 7 e 9).

### E001 — Ler o plano, os contratos e as regras do executor; conferir os pré-requisitos da máquina
- **Fase:** F00 · **Tipo:** preparo
- **Depende de:** nenhuma
- **Contrato:** `plano/README.md` (seções 3 a 6) e `plano/00_VISAO_E_ARQUITETURA.md`
- **Arquivos:** `docs/agentes/pre_requisitos.md`

**O que fazer**
1. Leia inteiros, nesta ordem: `plano/README.md`, `plano/00_VISAO_E_ARQUITETURA.md`, `plano/01_ANALISE_DOS_SISTEMAS.md`, `plano/05_MANUAL_DA_IMPORTACAO.md`, todos os arquivos de `plano/contrato/`, `plano/ROTEIRO_parte1.md`, `plano/ROTEIRO_parte2.md` e `pesquisa/08_padroes_do_ecossistema.md`.
2. Rode `python3 plano/ferramentas/validar_plano.py` e guarde a saída.
3. Confira a máquina, um comando por ferramenta: `git --version`, `node --version`, `npm --version`, `docker info`, `deno --version`, `python3 --version`, `psql --version`.
4. Confira os acessos no GitHub: escrita em branch de `adm01-debug/Promo_Comex_V1`; leitura de `adm01-debug/Promo_Supply_V2` (o molde) e de `adm01-debug/Promo_Tarefas_Integra-o_Sistemas` (o kit). Clone o molde e o kit fora da árvore do Comex, só para leitura.
5. Crie `docs/agentes/pre_requisitos.md` com três seções: (a) tabela das sete ferramentas (para que serve, comando de conferência, etapa que passa a usar); (b) "Molde e kit: onde ler"; (c) "Decisões do dono que travam etapa", copiando da seção 8 de `plano/00_VISAO_E_ARQUITETURA.md` a decisão D-01 (trava a E015) e as demais com a etapa afetada.
6. Abra a PR com a saída dos passos 2, 3 e 4.

**Detalhes que não podem faltar**
- A seção "Molde e kit: onde ler" lista, com base na pesquisa 08 (seções 1.5, 1.6, 1.9 e 9.2): forma atual das tabelas do molde em `Promo_Supply_V2:src/integrations/supabase/types.ts`; definição de tabelas, funções e políticas em `Promo_Supply_V2:supabase/migrations/` (vale a última definição, achada com `grep -rn`); retrato do banco na branch `contexto` (`docs/contexto/00-INDEX.md`) e em `inventario/estado/banco.json`; base das funções de borda em `supabase/functions/_shared/`; regras em `AGENTS.md` e `docs/agentes/`. Do kit: `README.md`, `scripts/vendor-sync.mjs`, `sql/` e `contratos/registro.json`.
- Molde e kit são só leitura: nunca commit, push ou PR neles por conta desta etapa.
- Docker é obrigatório: o Supabase CLI local (E005) roda em contêiner.
- A versão do Node não é fixada aqui; isso é da E004.
- Ferramenta ausente ou acesso negado: pare e escreva o erro exato na PR (o `PROGRESSO.md` só nasce na E014).
- Se a raiz do repositório tiver algo além de `README.md`, `HISTORICO.md`, `dados/`, `plano/` e `pesquisa/`, registre na PR e não apague nada.

**Pronto quando**
- [ ] O validador imprime os totais do contrato (na revisão do plano: 187 tabelas, 100 domínios, 28 visões, 100 funções, 57 funções de borda e 115 telas) e termina com `OK`. Total diferente quer dizer que o contrato mudou depois: vale o que o validador imprime.
- [ ] `docs/agentes/pre_requisitos.md` existe com as três seções.
- [ ] As sete ferramentas respondem e as versões estão na PR.
- [ ] Os três repositórios foram acessados e a evidência está na PR.
- [ ] A PR lista as dúvidas de leitura ou diz "nenhuma".

**Como verificar**
`python3 plano/ferramentas/validar_plano.py` → última linha `OK`, código de saída 0. `docker info` → código de saída 0. `git ls-remote https://github.com/adm01-debug/Promo_Supply_V2 HEAD` e o mesmo para o kit → devolvem um hash.

**Não fazer**
- Não instalar dependência nem criar configuração: isso é das etapas E002 a E010.
- Não corrigir divergência achada no plano ou no contrato: registrar na PR.
- Não escrever no molde nem no kit.

### E002 — Criar a estrutura de pastas do repositório, .gitignore, .editorconfig e .gitattributes
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E001
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 6 (estrutura do repositório)
- **Arquivos:** `.gitignore`, `.editorconfig`, `.gitattributes`, um `.gitkeep` em cada pasta nova

**O que fazer**
1. Crie as pastas, cada uma com um arquivo `.gitkeep` vazio: `docs/arquitetura/`, `docs/banco/`, `docs/funcoes/`, `docs/integracoes/`, `docs/operacao/`, `docs/usuario/`, `packages/motor-custo/src/`, `packages/motor-custo/casos/`, `scripts/`, `src/`, `supabase/migrations/`, `supabase/rollbacks/`, `supabase/seeds/`, `supabase/seeds/dev/`, `supabase/tests/`, `supabase/functions/`. (`docs/agentes/` já existe desde a E001.)
2. Crie `.gitignore` com: `node_modules/`, `dist/`, `coverage/`, `.env`, `.env.*`, `!.env.example`, `supabase/.temp/`, `supabase/.branches/`, `supabase/functions/.env`, `supabase/config.jsonc.bak`, `playwright-report/`, `test-results/`, `.vercel/`, `*.log`, `.DS_Store`, `.idea/`, `.vscode/*`.
3. Crie `.editorconfig`: `root = true`; para `*`: `charset = utf-8`, `end_of_line = lf`, `insert_final_newline = true`, `indent_style = space`, `indent_size = 2`, `trim_trailing_whitespace = true`; para `*.md`: `trim_trailing_whitespace = false`; para `*.py`: `indent_size = 4`.
4. Crie `.gitattributes`: `* text=auto eol=lf`; `dados/*.csv -text`; binários (`*.png`, `*.jpg`, `*.jpeg`, `*.webp`, `*.pdf`, `*.xlsx`, `*.ico`, `*.woff2`) como `binary`; `src/integrations/supabase/types.ts linguist-generated=true`; `src/dominio/valores.ts linguist-generated=true`; `src/vendor/promo-tarefas/** linguist-vendored=true`; `supabase/promo-tarefas/** linguist-vendored=true`.
5. Rode `git add --renormalize .` e depois `git status --short`.

**Detalhes que não podem faltar**
- `dados/fabricas_mochila_made_in_china.csv` usa fim de linha CRLF. A linha `dados/*.csv -text` impede que o Git o reescreva. Se o passo 5 mostrar como alterado qualquer arquivo de `README.md`, `HISTORICO.md`, `dados/`, `plano/` ou `pesquisa/`, ajuste o `.gitattributes` até não mostrar.
- Ficam versionados e nunca entram no `.gitignore`: `package-lock.json`, `deno.lock`, `.promo-tarefas.lock`, `.env.example`, `src/integrations/supabase/types.ts` e `src/dominio/valores.ts` (gerados, mas commitados).
- `supabase/seeds/dev/` guarda só as sementes de desenvolvimento (E031); as cargas reais ficam em `supabase/seeds/`.
- Quando uma etapa posterior criar o primeiro arquivo real numa pasta, ela remove o `.gitkeep` daquela pasta.

**Pronto quando**
- [ ] As 16 pastas existem no Git, cada uma com `.gitkeep`.
- [ ] `git status --short` depois do `--renormalize` só lista arquivos criados nesta etapa.
- [ ] `git check-ignore -v .env.local` aponta a regra `.env.*` e `git check-ignore .env.example` não devolve nada.
- [ ] `git check-attr text dados/fabricas_mochila_made_in_china.csv` responde `text: unset`.

**Como verificar**
`git ls-files | grep -c '\.gitkeep$'` → `16`. `git diff --stat HEAD -- README.md HISTORICO.md dados plano pesquisa` → vazio.

**Não fazer**
- Não criar `src/features/<domínio>/` (E297), `src/vendor/promo-tarefas/` nem `supabase/promo-tarefas/` (vêm do kit, E020).
- Não criar nada em `.github/` (E003 e E011) nem `supabase/config.toml` (E005).
- Não mover nem reformatar `README.md`, `HISTORICO.md`, `dados/`, `plano/` e `pesquisa/`.

### E003 — Gravar as regras de trabalho do executor: branch, commit, PR e modelo de PR
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E002
- **Contrato:** `CONTRIBUINDO.md`, escrito a partir de `plano/README.md` (seção 3) e de `pesquisa/08_padroes_do_ecossistema.md` (seção 7, "Git e PR")
- **Arquivos:** `CONTRIBUINDO.md`, `.github/pull_request_template.md`

**O que fazer**
1. Crie `CONTRIBUINDO.md` na raiz, em português, com as seções abaixo.
2. "Branch": `claude/<tipo>-<slug>-<AAMMDD-HHMM>` a partir de `main` atualizado; tipos `fix`, `feat`, `chore`, `ci`; troque `claude` pelo nome do agente executor se o dono definir outro; nunca commit em `main`; só escrever em branch criada na própria sessão.
3. "Commit": português, formato `<tipo>(<escopo>): <assunto>`, assunto com 10 caracteres ou mais e sem ponto final; documentação e teste usam `chore`; fluxo do GitHub usa `ci`.
4. "PR": uma etapa, ou um grupo pequeno de etapas da mesma fase, por PR; mescla por squash; apagar a branch depois da mescla; corpo com a causa e com a evidência do que foi verificado.
5. "Fica aberta para o dono, sem mesclar": migração a aplicar em banco de produção, arquivo em `.github/`, segredo, infraestrutura, custo, exclusão de dado, mudança em outro repositório do ecossistema, conflito com PR de outro agente.
6. "Regras fixas": copie as regras 2, 3, 6, 7, 8, 9, 10, 11 e 12 da seção 3 de `plano/README.md`.
7. Crie `.github/pull_request_template.md` com os campos: Etapa(s); O que muda; Causa; Evidência (saída dos comandos de "Como verificar"); Pronto quando (caixas copiadas da etapa); Divergências entre etapa, contrato e molde; Fica aberta para o dono? (caixas com os motivos do passo 5); Achados.
8. Abra duas PRs: uma com `CONTRIBUINDO.md`; outra só com `.github/pull_request_template.md`.

**Detalhes que não podem faltar**
- Esta etapa mexe em `.github/`: a PR do modelo fica aberta para o dono, sem mesclar. A etapa conta como concluída quando a PR do `CONTRIBUINDO.md` está mesclada e a do modelo está aberta com o pedido de aprovação.
- "Pronto" quer dizer: PR mesclada, publicação confirmada quando houver, e comportamento verificado. Nunca escrever "testado" sem ter rodado.
- Não há gancho de Git: o molde tem `"prepare": ""` (pesquisa 08, seção 1.2). Não instale husky nem similar.
- Nenhum segredo, nome de pessoa ou endereço interno no arquivo.

**Pronto quando**
- [ ] `CONTRIBUINDO.md` tem as cinco seções: Branch, Commit, PR, Fica aberta para o dono, Regras fixas.
- [ ] O padrão de branch e o de commit aparecem com um exemplo válido cada.
- [ ] `.github/pull_request_template.md` tem os oito campos.
- [ ] A PR do modelo está aberta, marcada como "aguarda o dono: arquivo em `.github/`".

**Como verificar**
`grep -c '^## ' CONTRIBUINDO.md` → 5 ou mais. `grep -n 'claude/<tipo>-<slug>-<AAMMDD-HHMM>' CONTRIBUINDO.md` → uma linha. Na PR do modelo, a aba de arquivos mostra só `.github/pull_request_template.md`.

**Não fazer**
- Não criar fluxo em `.github/workflows/` (E011).
- Não escrever `AGENTS.md` nem `CLAUDE.md` (E015 cria o mínimo; E472 completa).
- Não mesclar a PR que toca `.github/`.

### E004 — Fixar versões de Node e do gerenciador de pacotes; criar package.json com os scripts padrão
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E002
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (um gerenciador de pacotes: npm)
- **Arquivos:** `package.json`, `package-lock.json`, `.nvmrc`, `.npmrc`, `scripts/gerar-tipos.mjs`, `scripts/gerar-dominios.mjs`, `scripts/verificar-contrato.mjs`

**O que fazer**
1. Escolha a versão do Node: a que o molde fixa (procure `.nvmrc`, o campo `engines` de `Promo_Supply_V2:package.json` e `node-version` em `Promo_Supply_V2:.github/workflows/main.yml`). Se o molde não fixar, use a versão LTS ativa no dia. Grave a versão completa em `.nvmrc`.
2. Crie `.npmrc` com `engine-strict=true` e `save-exact=true`.
3. Crie `package.json` com `"name": "promo-comex-v1"`, `"private": true`, `"version": "0.0.0"`, `"type": "module"`, `"engines"` (Node e npm da versão escolhida) e `"packageManager": "npm@<versão instalada>"`.
4. Declare os scripts, com este texto:
   - `dev`: `vite`
   - `build`: `vite build`
   - `lint`: `eslint .`
   - `typecheck`: `tsc -b`
   - `test`: `vitest run`
   - `teste:banco`: `supabase test db`
   - `e2e`: `playwright test`
   - `gerar:tipos`: `node scripts/gerar-tipos.mjs`
   - `gerar:dominios`: `node scripts/gerar-dominios.mjs`
   - `verificar:contrato`: `node scripts/verificar-contrato.mjs`
   - `verificar`: `npm run lint && npm run typecheck && npm run test && deno task verificar && npm run teste:banco && npm run verificar:contrato`
5. Crie os três arquivos provisórios em `scripts/`. Cada um imprime `ainda não implementado: etapa E031` (tipos), `E038` (domínios) ou `E013` (contrato), aceita e ignora qualquer argumento e sai com código 0.
6. Rode `npm install` para gerar `package-lock.json` e commite.

**Detalhes que não podem faltar**
- Só npm. Não pode existir `bun.lock`, `yarn.lock` nem `pnpm-lock.yaml`. O molde mantém dois arquivos de trava (bun e npm); o Comex não copia isso.
- Cada script passa a funcionar na etapa que instala a ferramenta: `dev` e `build` na E006; `lint` e `typecheck` na E007; `test` na E008; `deno task verificar` na E009; `teste:banco` na E010. `npm run verificar` só precisa passar no fim da fase.
- `e2e` fica declarado e fora de `verificar`. A instalação do Playwright é das etapas de ponta a ponta (E462 a E466).
- Não acrescente script fora da lista. Etapa que precisar de outro comando chama `node scripts/<arquivo>.mjs` direto.
- Os scripts de `scripts/` são `.mjs`, rodam no Node sem compilação e não importam nada de `src/`.

**Pronto quando**
- [ ] `.nvmrc`, `engines` e `packageManager` apontam a mesma versão de Node e de npm.
- [ ] `package.json` tem exatamente os 11 scripts da lista.
- [ ] `package-lock.json` existe e não há outro arquivo de trava.
- [ ] Os três scripts provisórios saem com código 0.

**Como verificar**
`node -e "const s=require('./package.json').scripts;console.log(Object.keys(s).length)"` → `11`. `npm run verificar:contrato` → imprime `ainda não implementado: etapa E013`, código 0. `ls bun.lock yarn.lock pnpm-lock.yaml` → nenhum existe.

**Não fazer**
- Não instalar React, Vite, ESLint, Vitest nem o Supabase CLI: são das etapas E005 a E008.
- Não copiar do molde os scripts `guards`, `contexto:*`, `automation:*` e `maintenance:*`.

### E005 — Instalar e configurar o Supabase CLI local (supabase/config.toml)
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E004
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (banco local para desenvolver); `plano/contrato/integracoes.md`, seção 1 (`supabase/config.toml` é a fonte das exceções de `verify_jwt`)
- **Arquivos:** `supabase/config.toml`, `package.json`, `package-lock.json`, `docs/agentes/banco_local.md`

**O que fazer**
1. Instale o CLI como dependência de desenvolvimento: `npm install --save-dev supabase`. Confira com `npx supabase --version`.
2. Rode `npx supabase init`, sem aceitar a criação de arquivos de editor.
3. Se o CLI criar `supabase/config.jsonc` em vez de `supabase/config.toml`, rode `npx supabase config convert --to toml`. O arquivo `config.jsonc.bak` que sobra não é versionado (já está no `.gitignore`).
4. Edite `supabase/config.toml`: `project_id = "promo-comex-v1"`; em `[auth]`, `site_url = "http://localhost:8080"` (porta de desenvolvimento do molde, pesquisa 08, seção 1.3); em `[db.seed]`, `enabled = true` e `sql_paths = ["./seeds/dev/[0-9]*.sql", "./seeds/*.sql", "./seeds/dev/e*.sql"]`. Deixe o resto no padrão do CLI.
5. Rode `npx supabase config validate`, depois `npx supabase start`, `npx supabase status`, `npx supabase db reset` e `npx supabase stop`.
6. Crie `docs/agentes/banco_local.md` com: como subir, parar e zerar o banco; como obter a URL do banco (`npx supabase status -o env`, variável `DB_URL`); o modo padrão de rodar uma consulta de conferência (`psql "$DB_URL" -c "<consulta>"`); e a regra do item abaixo sobre a nuvem.

**Detalhes que não podem faltar**
- Fatos do registro de mudanças oficial da Supabase (avisos de 04/11/2026 e 23/11/2026), que não estão em `pesquisa/`: o CLI v3 é a versão instalada por padrão; desde a v3.4.0 o `init` cria `config.jsonc`; a seção `[inbucket]` passou a se chamar `[local_smtp]`; `--linked`, `--project-ref` e `--db-url` foram trocados por `--remote`; comando sem `--remote` atua no banco local. Antes de usar qualquer comando, confira a sintaxe com `npx supabase <grupo> <comando> --help`; se divergir do que está escrito aqui, vale o CLI, e a divergência vai na PR.
- O plano inteiro cita `supabase/config.toml`. Mantenha TOML; não deixe os dois formatos no repositório (o JSON teria precedência).
- A ordem de `sql_paths` importa: primeiro a base de desenvolvimento (`00_base.sql`, E031; `05_cofre.sql`, E029; `10_kit_eventos.sql`, E022), depois as cargas de `seeds/`, que precisam da empresa já criada, e por fim a demonstração (`e220_demonstracao.sql`, E220), que precisa das cargas. Padrão sem arquivo ainda gera só aviso; se o CLI der erro, inclua o padrão na etapa que cria o primeiro arquivo e registre na PR.
- Nesta fase o executor nunca usa `--remote`, `supabase link` nem `supabase login`. Produção só recebe migração por PR aprovada pelo dono.
- A versão maior do Postgres local é a padrão do CLI; a E015 cria o projeto da nuvem na mesma versão maior.
- Nenhuma chave entra no repositório: as chaves locais aparecem em `npx supabase status` e vão para `.env.local`, que é ignorado pelo Git.

**Pronto quando**
- [ ] `supabase/config.toml` existe e `supabase/config.jsonc` não existe.
- [ ] `npx supabase config validate` não aponta erro.
- [ ] `npx supabase start` sobe e `npx supabase db reset` termina sem erro com zero migrações.
- [ ] `docs/agentes/banco_local.md` existe com as quatro partes do passo 6.
- [ ] A versão do CLI está fixada em `package-lock.json`.

**Como verificar**
`npx supabase start && npx supabase status -o env | grep -c '^DB_URL='` → `1`. Com a `DB_URL` no ambiente: `psql "$DB_URL" -c "select 1 as ok"` → uma linha com `1`. `grep -n 'sql_paths' supabase/config.toml` → a linha do passo 4.

**Não fazer**
- Não criar projeto na nuvem (E015), migração (E016 em diante), bucket nem regra de Auth (E030).
- Não declarar função em `[functions.<nome>]` (E020 e fases de função de borda).

### E006 — Criar o esqueleto Vite + React + TypeScript que compila e mostra uma página de estado
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E004
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (tecnologia do front); `pesquisa/08_padroes_do_ecossistema.md`, seção 1.1 (versões do molde)
- **Arquivos:** `index.html`, `vite.config.ts`, `tsconfig.json`, `tsconfig.app.json`, `tsconfig.node.json`, `src/main.tsx`, `src/App.tsx`, `src/vite-env.d.ts`, `package.json`, `package-lock.json`

**O que fazer**
1. Instale só o mínimo, nas versões que `Promo_Supply_V2:package.json` declara no dia: `react`, `react-dom`, `vite`, `@vitejs/plugin-react-swc`, `typescript`, `@types/react`, `@types/react-dom`. Conferência pela pesquisa 08: React `^19.3.1`, Vite `^8.4.4`, plugin `^4.3.3`, TypeScript `~5.9.3`.
2. Crie `index.html` com `lang="pt-BR"`, título `Promo Comex`, um `<div id="root">` e o script `/src/main.tsx`.
3. Crie `vite.config.ts` com o plugin React SWC, `server.port = 8080` e `define: { __APP_VERSION__: JSON.stringify(<versão do package.json>) }`.
4. Crie `tsconfig.json` só com `files: []` e `references` para `tsconfig.app.json` (código de `src/`, `jsx: "react-jsx"`, `noEmit: true`) e `tsconfig.node.json` (`vite.config.ts`, `noEmit: true`).
5. Crie `src/vite-env.d.ts` com a referência aos tipos do Vite e a declaração de `__APP_VERSION__`.
6. Crie `src/main.tsx` (monta `App` em `#root` com `StrictMode`) e `src/App.tsx`.
7. `App` mostra a página de estado: nome do sistema (`VITE_APP_NAME`, padrão "Promo Comex"), versão (`__APP_VERSION__`), ambiente (`VITE_APP_ENV`, padrão "desenvolvimento") e uma linha "Supabase: configurado" ou "Supabase: não configurado", conforme existam `VITE_SUPABASE_URL` e `VITE_SUPABASE_PUBLISHABLE_KEY`.
8. Rode `npm run build` e `npm run dev`.

**Detalhes que não podem faltar**
- A página de estado é provisória e fica dentro de `App`. Não é tela do contrato e não ganha rota: o roteador nasce na E301 e o painel na E320.
- A página nunca mostra o valor de uma variável, só se está configurada.
- Sem variável nenhuma definida, a página abre e mostra "não configurado". Não pode quebrar.
- Texto em português. HTML semântico: um `<main>` com um `<h1>`.
- Não instale `lovable-tagger`, `vite-plugin-pwa`, Tailwind, shadcn, roteador nem cliente Supabase: a E295 alinha as dependências com o molde e a E296 cuida do visual.
- O alias `@/` é da E297. Aqui use caminho relativo.

**Pronto quando**
- [ ] `npm run build` termina sem erro e cria `dist/index.html`.
- [ ] `npm run dev` serve em `http://localhost:8080` e a página mostra nome, versão, ambiente e a linha do Supabase.
- [ ] `npx tsc -b` termina sem erro.
- [ ] `package.json` só ganhou os sete pacotes do passo 1.
- [ ] O `.gitkeep` de `src/` foi removido.

**Como verificar**
`npm run build` → código 0. `npm run dev` e, em outro terminal, `curl -s http://localhost:8080 | grep -c 'id="root"'` → `1`. No navegador, sem `.env.local`: a página mostra "Supabase: não configurado".

**Não fazer**
- Não criar pastas de `src/features/`, rotas, layout nem componentes compartilhados (F19).
- Não configurar ESLint, Prettier (E007) nem testes (E008).

### E007 — Configurar TypeScript estrito, ESLint e Prettier com as regras do ecossistema
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E006
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md`, seções 1.1 (lint do molde) e 7 (qualidade); `plano/00_VISAO_E_ARQUITETURA.md`, seção 5
- **Arquivos:** `tsconfig.app.json`, `tsconfig.node.json`, `eslint.config.js`, `.prettierrc.json`, `.prettierignore`, `package.json`, `package-lock.json`

**O que fazer**
1. Em `tsconfig.app.json` e `tsconfig.node.json`, ligue `"strict": true` e `"noImplicitAny": true` (como o molde, pesquisa 08, seção 1.1), mais `"noFallthroughCasesInSwitch": true` e `"forceConsistentCasingInFileNames": true`.
2. Instale os pacotes de lint que `Promo_Supply_V2:package.json` declara, nas mesmas versões: `eslint`, `typescript-eslint` e os plugins de `react-hooks`, `react-refresh` e `jsx-a11y-x`.
3. Copie a configuração do ESLint da raiz do molde (`eslint.config.*`) para `eslint.config.js` e ajuste só os caminhos.
4. Em `eslint.config.js`, ignore: `dist`, `coverage`, `node_modules`, `src/vendor/promo-tarefas`, `src/integrations/supabase/types.ts`, `src/dominio/valores.ts`, `supabase/functions` (quem cuida é o Deno, E009) e `supabase/promo-tarefas`.
5. Acrescente, para `src/**`, a regra `no-restricted-syntax` que recusa texto literal contendo `service_role` ou `SERVICE_ROLE`, com a mensagem "chave de serviço nunca entra no front".
6. Instale `prettier` e crie `.prettierrc.json`. Se o molde tiver arquivo do Prettier, copie; se não tiver, use `printWidth: 100`, `semi: true`, `singleQuote: false`, `trailingComma: "all"`.
7. Crie `.prettierignore` com: `dist`, `coverage`, `package-lock.json`, `deno.lock`, `**/*.md`, `plano`, `pesquisa`, `dados`, `supabase`, `src/vendor`, `src/integrations/supabase/types.ts`, `src/dominio/valores.ts`.
8. Troque o script `lint` para `eslint . && prettier --check .` e rode `npm run lint` e `npm run typecheck`.

**Detalhes que não podem faltar**
- O Prettier não pode tocar em Markdown, em `plano/`, `pesquisa/`, `dados/` nem em `supabase/`: reformatar esses arquivos quebra a regra do diff mínimo e a cópia do kit.
- A regra do passo 5 é a versão local da conferência "`service_role` no pacote" que o molde faz no fluxo `guards.yml` (pesquisa 08, seção 1.7).
- Aviso do ESLint conta como erro na integração contínua: use `--max-warnings 0` se a configuração do molde não fizer isso.
- Se a configuração copiada do molde citar plugin que o Comex ainda não tem, instale o plugin; não apague a regra. Se citar caminho que não existe no Comex, remova só o caminho e registre na PR.
- Para `scripts/**/*.mjs` e para os arquivos de configuração da raiz, declare no ESLint os globais de Node; para `src/**`, os de navegador.
- Formate uma vez os arquivos da E006 com `npx prettier --write src index.html vite.config.ts` para o `lint` nascer verde.

**Pronto quando**
- [ ] `npm run lint` termina com código 0 e zero avisos.
- [ ] `npm run typecheck` termina com código 0.
- [ ] Um arquivo de teste manual em `src/` com o texto `"service_role"` faz o `lint` falhar com a mensagem do passo 5 (apague o arquivo depois).
- [ ] `npx prettier --write .` não altera nenhum arquivo `.md` nem nada em `plano/`, `pesquisa/`, `dados/` e `supabase/` (`git status --short` vazio para esses caminhos).

**Como verificar**
`npm run lint && npm run typecheck` → código 0. `echo 'export const x: number = "a";' > src/_t.ts && npm run typecheck; rm src/_t.ts` → o `typecheck` falha com erro de tipo enquanto o arquivo existe.

**Não fazer**
- Não ligar `lint` em `supabase/functions` (E009).
- Não instalar gancho de commit.
- Não alinhar o restante das dependências do front (E295).

### E008 — Configurar Vitest e Testing Library com um teste de exemplo
- **Fase:** F00 · **Tipo:** teste
- **Depende de:** E006, E007
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (testes); `pesquisa/08_padroes_do_ecossistema.md`, seção 1.1 (versões de teste do molde)
- **Arquivos:** `vite.config.ts`, `vitest.setup.ts`, `src/App.test.tsx`, `tsconfig.app.json`, `package.json`, `package-lock.json`

**O que fazer**
1. Instale, nas versões de `Promo_Supply_V2:package.json` (conferência: `vitest 5.1.2`, `@testing-library/react ^16.3.3`): `vitest`, `jsdom`, `@vitest/coverage-v8`, `@testing-library/react`, `@testing-library/jest-dom`, `@testing-library/user-event`.
2. Em `vite.config.ts`, acrescente o bloco `test`: `environment: "jsdom"`, `globals: true`, `setupFiles: ["./vitest.setup.ts"]`, `include: ["src/**/*.test.{ts,tsx}", "scripts/**/*.test.mjs", "packages/**/*.test.ts"]`, `exclude: ["node_modules", "dist", "src/vendor/**", "supabase/**"]`.
3. Crie `vitest.setup.ts` importando `@testing-library/jest-dom/vitest` e chamando `cleanup` depois de cada teste.
4. Em `tsconfig.app.json`, acrescente `"types": ["vitest/globals", "@testing-library/jest-dom"]`.
5. Crie `src/App.test.tsx` com dois testes: (a) `App` mostra um título de nível 1 com "Promo Comex"; (b) sem variáveis de ambiente, a página mostra "Supabase: não configurado".
6. Rode `npm run test`.

**Detalhes que não podem faltar**
- Teste de arquivo em `scripts/` roda em ambiente Node: a primeira linha do arquivo de teste é o comentário `// @vitest-environment node`.
- Teste fica ao lado do arquivo testado, com sufixo `.test.ts` ou `.test.tsx`. Não criar pasta `__tests__` solta na raiz de `src/`.
- Nenhum teste chama rede nem banco. Teste de banco é pgTAP (E010); teste de função de borda é `deno test` (E009).
- Prove que o teste falha de verdade: troque o texto esperado, veja falhar, desfaça.
- A cobertura fica instalada e sem limite mínimo nesta etapa.

**Pronto quando**
- [ ] `npm run test` roda dois testes e os dois passam.
- [ ] Com o texto esperado trocado, `npm run test` falha (evidência na PR).
- [ ] `npm run typecheck` e `npm run lint` continuam verdes com os arquivos de teste.
- [ ] `src/vendor/**` e `supabase/**` estão fora do `include` do Vitest.

**Como verificar**
`npm run test` → `2 passed`. `npm run test -- src/App.test.tsx` → roda só esse arquivo. `npx vitest run --coverage` → gera `coverage/` (ignorada pelo Git).

**Não fazer**
- Não instalar Playwright (E462 a E466).
- Não criar teste de componente que ainda não existe.

### E009 — Configurar Deno para as funções de borda: deno.json, lint, fmt e teste de exemplo
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E002, E004
- **Contrato:** `plano/contrato/integracoes.md`, seção 1 (regras de toda função de borda); `pesquisa/08_padroes_do_ecossistema.md`, seção 1.5
- **Arquivos:** `deno.json`, `deno.lock`, `supabase/functions/tests/exemplo.test.ts`, `docs/agentes/pre_requisitos.md`

**O que fazer**
1. Confira `deno --version` (linha 2.x) e anote a versão em `docs/agentes/pre_requisitos.md`.
2. Crie `deno.json` na raiz do repositório com `"nodeModulesDir": "none"` e os blocos dos passos 3 a 5.
3. `fmt`: `include: ["supabase/functions/"]`, `lineWidth: 100`. `lint`: `include: ["supabase/functions/"]`, regras `recommended`. `test`: `include: ["supabase/functions/"]`.
4. Nos três blocos, `exclude`: `supabase/functions/_shared/promo-tarefas/`, `supabase/functions/tarefas-inbox/`, `supabase/functions/tarefas-api/`, `supabase/functions/eventos-despachante/`, `supabase/functions/eventos-inbox/`.
5. `imports`: `"@std/assert": "jsr:@std/assert@^1"`. `tasks`: `"test": "deno test --allow-env --allow-read supabase/functions/"` e `"verificar": "deno fmt --check && deno lint && deno task test"`.
6. Crie `supabase/functions/tests/exemplo.test.ts` com um `Deno.test` que usa `assertEquals` de `@std/assert`.
7. Rode `deno task verificar` e commite também o `deno.lock`.

**Detalhes que não podem faltar**
- As cinco pastas excluídas são as que o kit copia na E020. O executor não pode editá-las, então lint e formatação delas não são conferidos aqui; a integridade delas é conferida por `scripts/check-promo-tarefas.mjs`.
- `supabase/functions/tests/` existe no molde (pesquisa 08, seção 1.5). Pasta sem `index.ts` não é publicada como função.
- `"nodeModulesDir": "none"` impede o Deno de usar o `node_modules` do front. Código Deno importa só por URL, `jsr:` ou `npm:` com versão, nunca por nome solto, para não cair no `package.json`. O molde usa `supabase-js 2.49.4` por `esm.sh` e `zod 3.22.4`; a E221 fixa essas dependências ao criar o `_shared`.
- Permissões de teste ficam no mínimo: `--allow-env` e `--allow-read`. Função que precisar de rede em teste simula a resposta; a etapa da função ajusta a permissão.
- O ESLint e o Prettier não entram em `supabase/` (E007); o Deno não entra em `src/`.

**Pronto quando**
- [ ] `deno task verificar` termina com código 0 e roda um teste.
- [ ] `deno fmt --check` falha quando o arquivo de exemplo é desformatado (evidência na PR).
- [ ] `deno.lock` está versionado.
- [ ] O `.gitkeep` de `supabase/functions/` foi removido.

**Como verificar**
`deno task verificar` → `ok | 1 passed`. `deno test supabase/functions/tests` → mesmo resultado. `deno lint` → `Checked 1 file`.

**Não fazer**
- Não criar `supabase/functions/_shared/` nem função alguma (E020 traz o kit; E221 cria a base).
- Não declarar função em `supabase/config.toml`.

### E010 — Configurar testes de banco com pgTAP e o script npm run teste:banco
- **Fase:** F00 · **Tipo:** teste
- **Depende de:** E005
- **Contrato:** `plano/README.md`, seção 5 (critério geral de banco: teste pgTAP em `supabase/tests/`)
- **Arquivos:** `supabase/tests/00000_auxiliares.sql`, `supabase/tests/00001_ambiente.test.sql`, `docs/banco/testes_de_banco.md`

**O que fazer**
1. Crie `supabase/tests/00000_auxiliares.sql`. Ele roda primeiro (ordem alfabética), começa com `begin;` e `create extension if not exists pgtap with schema extensions;`, termina com `commit;` e cria, de forma repetível (`create schema if not exists`, `create or replace function`), o esquema `testes` com três funções: `testes.entrar_como(p_usuario uuid)`, `testes.entrar_como_servico()` e `testes.sair()`.
2. `testes.entrar_como` faz `set_config('role', 'authenticated', true)` e `set_config('request.jwt.claims', <json com "sub" = p_usuario e "role" = "authenticated">, true)`. `testes.entrar_como_servico` faz o mesmo com `service_role` e sem `sub`. `testes.sair` volta para `postgres` e limpa as claims.
3. No mesmo arquivo, dê `grant usage on schema testes` e `grant execute` nas funções para `anon`, `authenticated` e `service_role`, e feche com `select plan(1); select ok(true, 'auxiliares instalados'); select * from finish();`.
4. Crie `supabase/tests/00001_ambiente.test.sql`: `begin;`, `create extension if not exists pgtap with schema extensions;`, `select plan(3);`, três asserções (`has_schema('public')`, `has_schema('testes')`, e que depois de `testes.entrar_como(gen_random_uuid())` o `current_user` é `authenticated`), `select * from finish();`, `rollback;`.
5. Rode `npx supabase start` e `npm run teste:banco`.
6. Crie `docs/banco/testes_de_banco.md` com as convenções abaixo.

**Detalhes que não podem faltar**
- Convenções a documentar: um arquivo por etapa, `supabase/tests/<assunto>.test.sql`; todo teste roda dentro de `begin` e `rollback` e cria os próprios dados; não depende das sementes; caso de recusa usa `throws_ok` com o código do erro (`42501` permissão, `23514` restrição `CHECK`, `23505` unicidade); leitura barrada por RLS devolve zero linhas, não erro.
- O esquema `testes` só existe no banco local. Nunca vira migração e nunca vai para produção.
- A migração que habilita `pgtap` é da E016. Até lá, o `create extension` dentro do teste, desfeito pelo `rollback`, basta.
- As funções `testes.criar_empresa` e `testes.criar_usuario` entram nas etapas E018 e E019, neste mesmo arquivo.
- `teste:banco` exige o banco local no ar. Em integração contínua, a E011 sobe o banco antes.

**Pronto quando**
- [ ] `npm run teste:banco` roda os dois arquivos e todos passam.
- [ ] Rodar duas vezes seguidas dá o mesmo resultado.
- [ ] Um teste trocado para esperar valor errado faz o comando sair com código diferente de 0 (evidência na PR).
- [ ] `docs/banco/testes_de_banco.md` existe com as convenções e com um exemplo de `testes.entrar_como`.

**Como verificar**
`npm run teste:banco` → `All tests successful`, `Files=2`. `psql "$DB_URL" -c "select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'testes'"` → `3`.

**Não fazer**
- Não criar migração nesta etapa.
- Não instalar pacote de terceiros de auxiliares de teste.
- Não testar tabela que ainda não existe.

### E011 — Criar a integração contínua inicial: lint, tipos, testes, build e banco limpo
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E004, E005, E006, E007, E008, E009, E010
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md`, seção 1.7 (fluxo `main.yml` do molde) e seção 7 (qualidade e operação)
- **Arquivos:** `.github/workflows/main.yml`

**O que fazer**
1. Crie `.github/workflows/main.yml`, com o mesmo nome do fluxo principal do molde, disparado em `pull_request` e em `push` para `main`.
2. No topo: `permissions: contents: read` e `concurrency` por referência, com cancelamento da execução anterior.
3. Tarefa `plano`: `python3 plano/ferramentas/validar_plano.py`; depois `python3 plano/ferramentas/validar_plano.py --gerar-fks` seguido de `git diff --exit-code plano/contrato/fks_tardias.md`.
4. Tarefa `front`: Node pela versão de `.nvmrc`, cache de npm, `npm ci`, `npm run lint`, `npm run typecheck`, `npm run test`, `npm run build`, `npm run verificar:contrato`, `npm run gerar:dominios -- --conferir`.
5. Tarefa `borda`: instalar o Deno na versão anotada na E009 e rodar `deno task verificar`.
6. Tarefa `banco`: `npm ci`, `npx supabase db start` (sobe o Postgres e aplica todas as migrações do zero), `npx supabase test db`, `npm run gerar:tipos -- --conferir`.
7. Passos condicionais, que só rodam quando o arquivo existe (`if: hashFiles('<arquivo>') != ''`): `node scripts/validar-ambiente.mjs` (E012), `node scripts/check-promo-tarefas.mjs` (E020), `node scripts/gerar-matriz-permissoes.mjs --conferir` (E025), `node scripts/gerar-dicionario.mjs --conferir` (E040).
8. Abra a PR e confira que as quatro tarefas rodam nela.

**Detalhes que não podem faltar**
- Esta etapa cria arquivo em `.github/`: a PR fica aberta para o dono, sem mesclar. As etapas seguintes não editam o fluxo e podem seguir com a PR aberta, usando `npm run verificar` na máquina como evidência.
- Os passos condicionais existem para que as etapas seguintes não precisem mexer em `.github/` de novo.
- Use as mesmas ações e versões do `main.yml` do molde para baixar o código, instalar Node e instalar Deno. Não acrescente ação de terceiro que o molde não usa.
- O fluxo não usa segredo nenhum e não fala com a nuvem: nada de `--remote`, `supabase link` ou chave de projeto.
- `verificar:contrato` não reprova a integração contínua até a E469; `gerar:tipos` e `gerar:dominios` são provisórios até a E031 e a E038 e saem com 0.
- Ponha `timeout-minutes` em cada tarefa (10 para `plano`, `front` e `borda`; 20 para `banco`).
- A proteção da branch `main` e os demais fluxos do molde (publicação, paridade, auditoria de RLS) não são desta etapa: E468 e E484.

**Pronto quando**
- [ ] A PR mostra as tarefas `plano`, `front`, `borda` e `banco`, todas verdes.
- [ ] Um commit de teste com erro de tipo deixa a tarefa `front` vermelha (evidência na PR; desfazer depois).
- [ ] O fluxo não tem segredo, não tem `--remote` e tem `permissions: contents: read`.
- [ ] Os quatro passos condicionais aparecem como pulados.
- [ ] A PR está marcada "aguarda o dono: arquivo em `.github/`".

**Como verificar**
Na aba de verificações da PR: quatro tarefas concluídas com sucesso. `grep -c 'hashFiles' .github/workflows/main.yml` → `4`. `grep -n 'remote\|secrets\.' .github/workflows/main.yml` → nenhuma linha.

**Não fazer**
- Não criar fluxo de publicação, de migração em produção nem de gravação de segredo (E484).
- Não ligar teste de ponta a ponta (E462 em diante) nem auditoria de RLS (E197, E468).
- Não mesclar a PR.

### E012 — Criar .env.example com todas as variáveis do contrato e o validador de ambiente
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E004, E006, E008
- **Contrato:** `plano/contrato/integracoes.md`, seção 6 (variáveis de ambiente)
- **Arquivos:** `.env.example`, `src/lib/env.ts`, `src/lib/env.test.ts`, `scripts/validar-ambiente.mjs`, `scripts/validar-ambiente.test.mjs`, `src/App.tsx`, `package.json`, `package-lock.json`

**O que fazer**
1. Crie `.env.example` com os nomes da seção 6 de `plano/contrato/integracoes.md`, na ordem do contrato, em blocos com um comentário por bloco dizendo para que serve e se é obrigatória: os 7 públicos (prefixo `VITE_`) e 41 dos 43 de servidor. Ficam de fora `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`: são segredos só do cofre do banco (Vault), criados na E029, e não aparecem neste arquivo nem comentados.
2. Deixe todo valor vazio, com estas exceções que não são segredo: `VITE_APP_NAME=Promo Comex`, `VITE_APP_ENV=development`, `VITE_ENABLE_DEBUG=false`, `IA_MODELO_TEXTO=deepseek-flash`.
3. O padrão `PROMO_EVENTOS_<DESTINO>` entra como linha comentada, explicando que há uma variável por destino e que os nomes nascem na E287.
4. Instale `zod` na versão do molde (pesquisa 08, seção 1.1: `^4.6.7`).
5. Crie `src/lib/env.ts` com um esquema zod das sete variáveis públicas e a função `lerAmbiente()`, que devolve `{ ok: true, valores }` ou `{ ok: false, faltando: string[] }`. Obrigatórias: `VITE_SUPABASE_URL` (URL) e `VITE_SUPABASE_PUBLISHABLE_KEY`. As demais são opcionais, com os padrões do passo 2.
6. Troque a leitura direta de variáveis em `src/App.tsx` por `lerAmbiente()`: a página de estado lista os nomes que faltam.
7. Crie `scripts/validar-ambiente.mjs`: lê os nomes entre crases da seção 6 do contrato (ignorando `VITE_`, que é só o prefixo), separa os que o contrato diz ficar "no cofre do banco" e lê os nomes de `.env.example`, inclusive o de linha comentada (`PROMO_EVENTOS_<DESTINO>`). Sai com 1 e lista o que falta ou sobra; nome do cofre dentro do arquivo conta como sobra. Com `--arquivo <caminho>`, confere também que as obrigatórias de servidor têm valor naquele arquivo e que as duas do cofre não estão nele.
8. Escreva os testes dos dois validadores.

**Detalhes que não podem faltar**
- Nenhum valor real no `.env.example`: nem chave, nem URL de projeto, nem e-mail.
- Comentário no topo do arquivo: tudo que começa com `VITE_` vai para o navegador; variável de servidor só existe em `supabase secrets` ou em segredo do GitHub; em desenvolvimento, as públicas vão em `.env.local` e as de função em `supabase/functions/.env`, ambos ignorados pelo Git.
- São 13 obrigatórias como variável de servidor: `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_URL`, `ALLOWED_ORIGINS`, `CRON_SECRET`, `APP_URL`, as seis do barramento do kit, `RESEND_API_KEY` e `ALERT_EMAIL_FROM`. As outras duas obrigatórias do contrato, `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`, são segredos do cofre do banco: nenhuma função de borda as lê.
- Os validadores e a página de estado mostram nomes, nunca valores.
- Variável nova de etapa futura entra primeiro no contrato e depois aqui; o validador reprova nome que não está no contrato.
- A conferência das variáveis no servidor, em tempo de execução, é da função `saude` (E227).

**Pronto quando**
- [ ] `node scripts/validar-ambiente.mjs` sai com 0 e imprime `48 variáveis conferidas` (7 públicas e 41 de servidor).
- [ ] `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER` não aparecem em `.env.example`; acrescentar uma delas faz o script sair com 1 (teste automatizado).
- [ ] Apagar uma linha do `.env.example` faz o script sair com 1 citando o nome (teste automatizado).
- [ ] `lerAmbiente()` devolve `ok: false` com os dois nomes obrigatórios quando nada está definido (teste).
- [ ] `grep -v '^#' .env.example | grep -c '=.\+'` → `4` (só as quatro exceções têm valor).
- [ ] A página de estado continua abrindo sem `.env.local`.

**Como verificar**
`node scripts/validar-ambiente.mjs` → código 0. `npm run test -- src/lib/env.test.ts scripts/validar-ambiente.test.mjs` → todos passam. `git grep -n 'supabase.co' .env.example` → nenhuma linha.

**Não fazer**
- Não criar `.env.local` versionado nem gravar segredo em lugar nenhum (os segredos de cada ambiente são da E481).
- Não criar o cliente Supabase do front (E298).
- Não inventar variável fora da seção 6 do contrato.

### E013 — Criar o script verificar-contrato, que lista o que o contrato pede e o código ainda não tem
- **Fase:** F00 · **Tipo:** infra
- **Depende de:** E004, E008
- **Contrato:** blocos `### tabela:`, `### visao:`, `### funcao:`, `### borda:` e `### tela:` de `plano/contrato/*.md`
- **Arquivos:** `scripts/verificar-contrato.mjs`, `scripts/verificar-contrato.test.mjs`

**O que fazer**
1. Substitua o arquivo provisório `scripts/verificar-contrato.mjs` pelo script real, com duas funções exportadas: `lerContrato(pasta)` e `compararComCodigo(itens, raiz)`.
2. `lerContrato` percorre `plano/contrato/*.md` e, para cada linha `### <tipo>: <nome>` com tipo `tabela`, `visao`, `funcao`, `borda` ou `tela`, guarda tipo, nome e arquivo. Em `funcao`, o nome é o texto antes do primeiro `(`.
3. `compararComCodigo` decide se cada item existe:
   - `tabela`: alguma migração em `supabase/migrations/*.sql` tem `create table` (com ou sem `if not exists` e `public.`) seguido do nome exato;
   - `visao`: alguma migração tem `create view` ou `create or replace view` com o nome;
   - `funcao`: alguma migração tem `create function` ou `create or replace function` com o nome seguido de `(`;
   - `borda`: existe `supabase/functions/<nome>/index.ts`;
   - `tela`: a rota aparece como texto literal em algum arquivo de `src/routes/`.
4. A saída tem uma linha de resumo por tipo (`tabela: 0 de 187 prontas`) e uma linha `PENDENTE <tipo> <nome> (<arquivo do contrato>)` por item que falta, em ordem alfabética.
5. Opções: `--estrito` (sai com 1 se houver pendência), `--json` (saída em JSON), `--tipo=<tipo>` (filtra).
6. Escreva `scripts/verificar-contrato.test.mjs` com um contrato e um código de mentira em pasta temporária.

**Detalhes que não podem faltar**
- Sem `--estrito` o script sempre sai com 0: ele nasce listando tudo como pendente e não quebra a integração contínua. Quem liga o modo estrito é a E469.
- A comparação de nomes ignora maiúsculas e minúsculas e aceita aspas duplas em volta do nome.
- O script é só leitura: não cria, não altera e não apaga arquivo.
- Nomes parecidos não podem se confundir: `anexo` não casa com `anexo_versao`; `/processos` não casa com `/processos/lista`.
- Tabela do molde ou do kit conta como pronta quando o texto do modelo embutido na migração a cria (E018 a E028).
- Se o roteador da E301 declarar rota filha com caminho relativo, o ajuste da leitura de rotas é feito lá ou na E469, nunca afrouxando a regra dos outros tipos.

**Pronto quando**
- [ ] `npm run verificar:contrato` imprime os cinco resumos com os mesmos totais que `validar_plano.py` imprime (na revisão do plano: 187 tabelas, 28 visões, 100 funções, 57 funções de borda e 115 telas) e sai com 0.
- [ ] Nesta etapa a saída tem uma linha `PENDENTE` por item do contrato: a soma dos cinco totais (484, com os totais acima).
- [ ] `node scripts/verificar-contrato.mjs --estrito` sai com 1.
- [ ] O teste cobre: item pronto, item pendente, nome parecido que não casa, função com parênteses no contrato e saída `--json`.

**Como verificar**
`npm run verificar:contrato | grep -c '^PENDENTE'` → `484`, ou a soma dos cinco totais se o contrato tiver mudado. `node scripts/verificar-contrato.mjs --tipo=borda | grep -c '^PENDENTE'` → `57`. `npm run test -- scripts/verificar-contrato.test.mjs` → todos passam.

**Não fazer**
- Não conferir colunas, políticas nem tipos: só a existência do item (colunas e políticas são da E197 e da E469).
- Não mexer em `.github/`: o passo já está no fluxo da E011.
- Não alterar `plano/ferramentas/validar_plano.py`.

### E014 — Criar PROGRESSO.md e a rotina de marcar etapas concluídas com evidência
- **Fase:** F00 · **Tipo:** preparo
- **Depende de:** E003, E013
- **Contrato:** `plano/README.md`, seção 6 (como marcar o progresso) e regras 1, 8 e 9 da seção 3
- **Arquivos:** `PROGRESSO.md`, `CONTRIBUINDO.md`, `plano/CHECKLIST.md`

**O que fazer**
1. Crie `PROGRESSO.md` na raiz com quatro seções, nesta ordem: "Etapas", "Aguardando o dono", "Achados" e "Decisões pendentes do dono".
2. "Etapas" é uma tabela com as colunas: Etapa, Situação, Data, PR, Evidência. Situações aceitas: `concluída` (PR mesclada), `aguardando dono` (PR aberta por regra) e `travada` (com o erro exato na coluna Evidência).
3. "Aguardando o dono" é uma tabela: PR, Etapa, Motivo, Desde.
4. "Achados" é uma lista: data, etapa em que foi visto, o que foi visto e onde.
5. "Decisões pendentes do dono" começa com a decisão D-01 (criar o projeto Supabase, trava a E015), copiada da seção 8 de `plano/00_VISAO_E_ARQUITETURA.md`.
6. Preencha a tabela "Etapas" com as etapas E001 a E013, cada uma com a PR e a evidência reais, e ponha em "Aguardando o dono" as PRs do modelo de PR (E003) e do fluxo (E011), se ainda estiverem abertas.
7. Marque em `plano/CHECKLIST.md` as caixas das etapas já concluídas (troque `- [ ]` por `- [x]` na linha da etapa).
8. Acrescente em `CONTRIBUINDO.md` a seção "Como marcar uma etapa", com a rotina abaixo.

**Detalhes que não podem faltar**
- Rotina de fechamento, na mesma PR da etapa: conferir uma a uma as caixas de "Pronto quando"; colar na PR a saída dos comandos de "Como verificar"; acrescentar a linha em `PROGRESSO.md`; marcar a caixa em `plano/CHECKLIST.md`.
- Uma etapa só começa quando todas as etapas de "Depende de" estão `concluída`. Dependência `aguardando dono` trava a etapa, salvo quando o texto da etapa dependente disser que pode seguir.
- A coluna Evidência é concreta: o comando e o resultado (`npm run verificar: código 0`), nunca "testado".
- O que for visto e não for da etapa vai para "Achados" e não é consertado.
- Etapa travada: registrar o erro exato, avisar o dono e parar. Não contornar regra.
- Nada de segredo, dado pessoal ou valor de variável em `PROGRESSO.md`.

**Pronto quando**
- [ ] `PROGRESSO.md` tem as quatro seções e 14 linhas na tabela "Etapas" (E001 a E014).
- [ ] As caixas de E001 a E014 em `plano/CHECKLIST.md` refletem a situação real de cada uma.
- [ ] `CONTRIBUINDO.md` tem a seção "Como marcar uma etapa".
- [ ] Em máquina limpa, `npm ci && npx supabase start && npm run verificar` termina com código 0, e a saída está na PR.

**Como verificar**
`grep -c '^| E0' PROGRESSO.md` → `14`. `grep -c '^- \[x\]' plano/CHECKLIST.md` → igual ao número de etapas com situação `concluída`. `npm run verificar` → código 0.

**Não fazer**
- Não marcar como `concluída` etapa cuja PR não foi mesclada.
- Não alterar título nem ordem das linhas de `plano/CHECKLIST.md`.
- Não criar script de acompanhamento nem painel: o registro é o arquivo.

## Anotações de quem escreveu a fase

Só ficaram os pontos ainda sem resposta em `plano/contrato/`. O executor relata na PR o que encontrar.

- E004 e E006: nem o plano nem `pesquisa/08_padroes_do_ecossistema.md` registram a versão do Node do molde; a etapa manda ler no molde e, na falta, usar a LTS ativa.
- E012: `plano/contrato/integracoes.md` não lista os nomes concretos de `PROMO_EVENTOS_<DESTINO>` nem os valores aceitos de `VITE_APP_ENV` e de `PORTAL_UNICO_AMBIENTE`.
- E013: o contrato não diz em que arquivo de `src/routes/` fica a lista de rotas completas; a comparação de telas usa texto literal e pode precisar de ajuste na E301 ou na E469.
