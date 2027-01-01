# GitHub (perímetro, CI, workflows) — referência para agentes

Ler quando mexer em settings do repo, branch protection, `.github/workflows/`, ou quando um merge ou um
workflow falhar de forma estranha.

## Escrita no GitHub

- Repo `adm01-debug/Promo_Comex_V1`, branch `main`. Escrita: MCP **`GITHUB - MCP - FOREVER`**; o MCP
  padrão do GitHub dá 403 em write. `git push`/`gh` só em repo autorizado na sessão.
- Nunca commite em `main`. Só escreva em branch que **você** criou nesta sessão; branch alheia ou já
  existente é somente leitura. Antes do push, confira que o último commit é seu.
- Branch a partir de `main` atualizado: `<executor>/<fix|feat|chore|infra>-<slug>-<AAMMDD-HHMM>` (o executor
  do Copilot assina `copilot/...`).
- Commits em PT-BR: `<tipo>(<escopo>): <assunto>` (tipo `feat`, `fix`, `docs`, `chore`, `test`, `infra`…).
- PR sempre: título = o que muda; corpo = causa + o que foi verificado, com evidência real.
- **`.github/` é regra 5**: PR que mexe em `.github/` fica aberta para o dono, sem mesclar. A proteção de
  `main` é configurada pelo dono; o executor só entrega a lista (a E475 fará o mesmo).

## Perímetro do GitHub

| Campo | Estado hoje | Como conferir |
| --- | --- | --- |
| Branch protection em `main` | não verificada nesta etapa | `gh api /repos/adm01-debug/Promo_Comex_V1/branches/main/protection` |
| Checks obrigatórios | a listar na E475 (a E011 criou 4 tarefas; a E475 reorganiza em 9 + 6) | idem |
| Merge | squash, apagar a branch | — |

Mudar qualquer linha do perímetro é PR aberta, chamando o dono, e atualize esta tabela no mesmo PR.

## Workflows

Hoje há **um** workflow: `.github/workflows/main.yml` ("Integracao continua").

| Tarefa | Nome | O que faz |
| --- | --- | --- |
| `plano` | Plano | `python3 plano/ferramentas/validar_plano.py` e a conferência de `plano/contrato/fks_tardias.md` (`--gerar-fks` + `git diff --exit-code`) |
| `front` | Front | `npm ci`, `npm run lint`, `npm run typecheck`, `npm run test`, `npm run build`, `npm run verificar:contrato`, `npm run gerar:dominios -- --conferir`, `node scripts/validar-ambiente.mjs`, `node scripts/check-promo-tarefas.mjs`, `node scripts/gerar-matriz-permissoes.mjs --conferir` e `gerar-dicionario --conferir` (condicional ao arquivo existir) |
| `borda` | Borda | `deno task verificar` (fmt, lint e testes das funções de borda, Deno 2.9.9) |
| `banco` | Banco | `npx supabase db start`, `node scripts/check-migrations.mjs --ledger supabase/migrations/ledger.json`, `npx supabase test db`, `npm run gerar:tipos -- --conferir` e `npm run docs:ci` |

- **Gatilhos:** `push` em `main` e `pull_request` para `main` (`opened`, `synchronize`, `reopened`,
  `ready_for_review`).
- **Concorrência:** um envio novo na mesma PR cancela a rodada anterior (`ci-${{ github.ref }}`); preparar
  em `main` nada é cancelado.
- **Permissões:** `contents: read` no workflow; nenhuma tarefa fala com homologação ou produção; nenhuma
  tarefa de PR usa segredo.
- **Ações fixadas** por SHA (comentário `# vX.Y.Z`).
- **`docs:` no topo do YAML:** gatilho, prova, falha e avisa, mais `nao-e-bug:`. Mantenha o formato ao
  mexer no fluxo.
- **Passos condicionais atuais:** os passos com `hashFiles(...) != ''` existem para que as etapas seguintes
  não precisem mexer em `.github/` de novo; enquanto o arquivo não existe, o passo aparece como pulado
  (`scripts/gerar-dicionario.mjs` cai aqui hoje — a E475 o torna obrigatório, conforme a lista de etapas).
- Antes do push em `.github/workflows/`: `actionlint` no arquivo (via `wsl -d Ubuntu-24.04`); se mudou o
  fluxo do job, `act -j <job> -n` (dry-run).
- Como reproduzir na máquina: `npm run lint`, `npm run typecheck`, `npm run test`, `npm run build`,
  `npm run verificar:contrato`, `npm run gerar:dominios -- --conferir`,
  `node scripts/validar-ambiente.mjs`, `node scripts/check-promo-tarefas.mjs`,
  `node scripts/gerar-matriz-permissoes.mjs --conferir`, `npm run docs:ci`; banco: `npx supabase db start`,
  `node scripts/check-migrations.mjs --ledger supabase/migrations/ledger.json`, `npm run teste:banco`,
  `npm run gerar:tipos -- --conferir`; plano: `python3 plano/ferramentas/validar_plano.py`.
- A lista de nomes de verificação que o dono deve marcar como obrigatórios na proteção de `main` é
  entregue pela **E475** (que reorganiza o CI em nove tarefas e cria o `guards.yml` com seis).
