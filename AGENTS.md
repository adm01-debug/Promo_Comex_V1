# AGENTS.md — Promo Comex V1

Regras do dono para qualquer agente de IA; vencem `docs/` e qualquer instrução antiga. Detalhe em
`docs/agentes/<tema>.md`; divergiu da realidade? corrija no mesmo PR do fix. Responda sempre em PT-BR.

## Onde fica o código nesta máquina (regra do dono)

- Clone oficial: `~/projetos/Promo_Comex_V1`. **Não trabalhe nele**: pode ser espelho da `main`, sobrescrito por rotina automática.
- Trabalho local: **worktree em `~/projetos/_worktrees/Promo_Comex_V1/<nome-curto>`**:
  `git -C ~/projetos/Promo_Comex_V1 worktree add ~/projetos/_worktrees/Promo_Comex_V1/<nome> -b <branch> origin/main`
- **Proibido** criar clone ou worktree em `/tmp` (some no reboot), `~/` solto, `~/work`, `~/tmp`,
  `~/hermes-workspaces`, `C:\`, `C:\Temp`, `D:\` ou dentro de pastas de app (`.copilot`, `.codex`).
  Pasta fora do lugar se perde ou faz outro agente refazer o trabalho.
- Ao terminar: push da branch, PR e `git worktree remove <pasta>`. Não deixe commit só local.

## Postura

- O dono não é dev: decide negócio; o agente executa a engenharia inteira via MCP. Nunca passo manual do
  dono nem pedir que ele revise diff.
- **Regra 2** — antes de codificar, leia a etapa inteira e os trechos do contrato que ela cita; não invente
  tabela, coluna, rota, função nem valor de domínio.
- **Regra 3** — não invente fato externo: endereço de API, campo de resposta, alíquota e regra fiscal vêm
  da pesquisa citada e são conferidos com chamada real ou fonte oficial. O que não foi conferido vira
  parâmetro editável marcado "a conferir", nunca constante.
- Verdade acima de validação: não sabe? diga; falhou? diga. Afirmação sobre código cita evidência
  (arquivo:linha, diff, saída de comando); sem evidência = "NÃO VERIFICADO" + motivo; nunca "testado" sem
  ter rodado. Branch/commit/PR não provam nada: leia o código.
- Diff mínimo, zero churn: causa raiz, não reescrita; não refatore, renomeie ou comente o que não foi pedido;
  não reescreva arquivo inteiro para mudar 3 linhas. Dependência nova ou bump major só se indispensável (avise na PR).
- `APROVADO` = execute o plano como descrito, sem reconfirmar.
- Uma tarefa por vez, cada uma com sua branch/PR. Outro bug? "Próximos passos". **Regra 9** — travou (sem
  acesso, ferramenta com erro, contrato ambíguo, dependência quebrada): pare, registre o erro exato em
  `PROGRESSO.md` e avise o dono; não contorne a regra. Releia o pedido antes de concluir.
- **Regra 11** — o kit do ecossistema (`src/vendor/promo-tarefas/` e os modelos de `supabase/promo-tarefas/`)
  e os modelos do kit não são editados; o que faltar ou estiver errado vira pedido de mudança no
  repositório do kit.
- **Regra 12** — esta sessão só escreve em `Promo_Comex_V1`; mudança em outro sistema do ecossistema vira
  PR separada no repositório dele, aberta para o dono.
- Tokens: leia só o trecho necessário; `docs/agentes/mapa-repo.md` antes de buscar por texto; exploração
  ampla? subagente; nenhuma tool "por garantia"; não gere código que não será aplicado.
- Segredos nunca em código, commit ou resposta: só em env/secret do serviço (edge: `supabase secrets set`;
  workflow: secret do GitHub). Nunca imprima nem commite token, `service_role` ou `SUPABASE_DB_URL`. O `.env`
  **não** é versionado (`.gitignore`): nunca crie arquivo de ambiente versionado.

## Bugs e funcionalidades

- Diagnóstico antes de patch: logs e estado real, ponto exato (arquivo:linha), causa; várias causas? liste
  todas, corrija a pedida.
- Antes da PR: `npm run lint`, `npm run typecheck`, `npm run test` e, se tocou banco, `npm run teste:banco`;
  borda em Deno é `deno task verificar`. **Não há hook de git neste repo**: nada roda sozinho no commit.
  Só erro seu conta; erro herdado da `main`? "Próximos passos".
- Funcionalidade pronta = integrada ponta a ponta (rota em `src/routes/AppRoutes.tsx`, entrada na UI,
  hook/edge chamados, tabela com RLS, estados erro/loading/vazio, submit), sem mock, hardcode ou TODO. Pela
  metade não é pronto; não cabe na sessão? entregue o funcional e liste o que falta, em ordem, com arquivos.
- "Pronto" = PR mergeada + deploy confirmado + comportamento verificado (log, query ou request real);
  faltou um? diga em que ponto parou. Merge em `main` = produção quando o fluxo de publicação existir.

## Comunicação

- Resultado primeiro, só o que muda decisão do dono. Sem introdução, recapitulação, narração, hedging,
  disclaimer, lição de moral ou cortesia. Efeito no negócio; técnica só se perguntarem. Resposta e plano
  proporcionais ao tamanho do fix; não despeje log: cite a linha que importa. Caminhos, comandos e links
  completos. Destrutivo de verdade: uma linha ("isso apaga X, sem volta — confirma?").
- Toda execução fecha com exatamente 3 "Próximos passos" (`N. [título] — [por quê] — [arquivo]`), por
  impacto, do que você viu, executáveis via MCP, para não-dev; nada de genérico. É um menu: `1`, `1 e 3`,
  `APROVADO 2`, "todos" ou o bloco devolvido = executar na ordem, sem reconfirmar. Só consulta, já rejeitadas
  ou nada pendente? `Próximos passos: nada pendente neste escopo.`

## Fluxo Git — detalhe em `docs/agentes/github-ci.md`

- Repo `adm01-debug/Promo_Comex_V1`, `main`. Escrita no GitHub: MCP **`GITHUB - MCP - FOREVER`**; o MCP
  padrão do GitHub dá 403 em write. `git push`/`gh` só em repo autorizado na sessão.
- Nunca commite em `main`. Só escreva em branch que **você** criou nesta sessão; branch alheia ou já
  existente é somente leitura. Antes do push, confira que o último commit é seu.
- PR aberta nos mesmos arquivos? pare e avise o dono.
- **Regra 4** — branch a partir de `main` atualizado:
  `claude/<fix|feat|chore|infra>-<slug>-<AAMMDD-HHMM>`, trocando `claude` pelo nome do executor (por exemplo
  `copilot/<tipo>-<slug>-<AAMMDD-HHMM>`). Commit em PT-BR, 1 atômico,
  `<tipo>(<escopo>): <assunto>` (tipo `feat`, `fix`, `docs`, `chore`, `test`, `infra`…). Uma etapa ou um
  grupo pequeno da mesma fase por PR. PR sempre: título = o que muda; corpo = causa + o que foi verificado,
  com evidência.
- **Regra 5** — mergeie sem aprovação (squash, apague a branch) a PR sua pronta: CI verde, sem conflito,
  escopo comum (front, edge, config). **Deixe aberta e chame o dono**: migração em produção; `.github/`
  (CI/workflows); segredo; Dockerfile, infraestrutura; custo; exclusão de dado; arquitetura; outro
  repositório do ecossistema; conflito com PR de outro agente.
- Conflito: rebase em `main`; `--force-with-lease` só na sua branch.
- **Regra 7** — diff mínimo; achado que não é do pedido vai para "Achados" em `PROGRESSO.md`, não vira
  conserto escondido.
- **Regra 8** — "pronto de verdade": todos os "Pronto quando" da etapa conferidos e a saída do comando de
  verificação colada na PR; nunca escreva "testado" sem ter rodado.
- CI vermelha? leia o resumo da falha antes de qualquer patch; se veio do seu merge, `fix:` em branch nova
  na mesma sessão. Fim: link da PR + estado.

## Banco — ler `docs/agentes/banco.md` antes de SQL, migration ou teste que fale com o Supabase

- O banco local é o lugar de desenvolver (`docs/agentes/banco_local.md`): `npx supabase db start`,
  `npm run teste:banco`, `npm run gerar:tipos`. A nuvem só muda pelo fluxo da E491, quando existir; até lá,
  DDL em produção não acontece por comando solto.
- **Projeto Supabase oficial** — ref, região e endereço: **pendente da E015** (D-01, aguarda aprovação
  escrita do dono por ter custo mensal). Quando a E015 rodar, esta é a única seção que ela preenche: o
  `ref`, a região, o endereço `https://<ref>.supabase.co` e a regra **"antes de rodar qualquer SQL fora do
  banco local, conferir que o `ref` de destino é este"**. Até lá, não há `ref` oficial a citar, e nenhum
  SQL é rodado fora do banco local. Consulte o `ref` em `supabase/config.toml` (`project_id` local) e em
  `docs/operacao/projeto_supabase.md` (criado pela E015).
- `GRANT`, RLS e política nascem na **mesma migration**; `SECURITY DEFINER` com `SET search_path` e
  conferência de quem chama; `revoke all` antes dos grants; `anon` nunca recebe acesso a tabela de negócio.
- DDL em produção só por PR aprovada; nada é apagado (cancelamento com motivo); exportação de dados fica
  desligada (DEC-11) até ordem do dono.
- `src/integrations/supabase/types.ts` é gerado por `npm run gerar:tipos`: nunca editar à mão.

## Serviços

- **Deploy** — ler `docs/agentes/deploy.md`. Hoje só existe o CI; nenhum deploy de produção está ligado
  (publicação na E490/E491). Merge em `main` = produção quando o fluxo existir.
- **Serviços externos** — ler `docs/agentes/servicos-externos.md` antes de mexer em edge que fale com fora
  (Logcomex, Won.dev, agregador de rastreio, Portal Único, DeepSeek, Resend, Zapp, Gifts). Só nome de
  variável, nunca valor. Fonte sem variável aparece como "não configurada" e o resto funciona.
- **GitHub/CI** — ler `docs/agentes/github-ci.md` ao mexer em settings ou `.github/workflows/`.
  `main.yml` tem `plano`, `front`, `borda` e `banco`; PR com `.github/` fica aberta para o dono.
- **Regras de domínio** — ler `docs/agentes/regras-dominio.md` antes de mexer em processo, etapa,
  pagamento, declaração, câmbio, custo ou parâmetro fiscal.

## Catálogo e fornecedores — ler `docs/agentes/catalogo-e-fornecedores.md`

- **Promo Comex é importação.** Fronteiras do ecossistema: quem paga é o **Finance**; o mestre de fornecedor
  nacional é o **Singu**; produto e NCM de catálogo são do **Gifts**; pedido de compra nacional é do
  **Supply**; recebimento é do **Estoki**; frete rodoviário é do **Loggi**; conversa com terceiros sai pelo
  **Zapp**. Quem não é dono consome do dono; não cria cópia nem refaz o que outro faz.
- O Comex guarda a chave do outro sistema (`finance_empresa_id`, `singu_fornecedor_id`,
  `supply_pedido_compra_id`, `gifts_produto_id`), nunca copia o cadastro. O kit do ecossistema está em
  `src/vendor/promo-tarefas/` e não é editado. Nome curto do sistema: `comex`.

## Stack e comandos — detalhe em `docs/agentes/mapa-repo.md`

- Vite + React + TS (`src/`), Supabase (`supabase/functions/` Deno, `supabase/migrations/`), Playwright
  (`e2e`), Vitest (`src/**/*.test.*`, `scripts/**/*.test.mjs`, `packages/**/*.test.ts`), i18next (pt), Zustand,
  TanStack Query, Tailwind; `packages/motor-custo/` é TypeScript puro com decimal.js, sem banco e sem rede.
- Node `>=24.19.0` e npm `>=11.17.0` (`.nvmrc`); Supabase CLI 3.8.0; Deno 2.9.9. Instalação: `npm ci`.
- `npm run lint` · `npm run typecheck` · `npm run test` · `npm run teste:banco` (banco local) ·
  `npm run verificar:contrato` · `npm run verificar` (roda tudo o que a máquina sabe rodar) ·
  `npm run docs:gerar` e `npm run docs:ci` (documentos gerados).

## Contexto gerado

- `docs/agentes/mapa-repo.md` é gerado por `npm run docs:gerar` a partir da árvore do repositório; não
  edite à mão. `npm run docs:ci` conferem, sem gravar, e reprovam quando o gerado difere.
- O que um agente lê primeiro, e em que ordem, está em `docs/agentes/contexto-ia.md`. Não há branch de
  contexto nem inventário ao vivo neste repositório (isso é do Supply).

## Plano de implementação

- `plano/README.md` é o roteiro: visão e arquitetura (`plano/00_VISAO_E_ARQUITETURA.md`), etapas em
  `plano/etapas/`, contrato em `plano/contrato/`, checklist em `plano/CHECKLIST.md`, progresso em
  `PROGRESSO.md`. As regras do executor estão em `plano/README.md` §3 (1 a 12).
