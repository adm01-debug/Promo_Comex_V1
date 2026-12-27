# 08 — Padrões reais do ecossistema Promo Brindes (base para o Promo_Comex_V1)

**Data:** 27/12/2026 · **Tipo:** levantamento somente leitura (GitHub `adm01-debug` + catálogo dos bancos). Nada foi criado, alterado ou apagado em repositório ou banco.

**Como ler.** Evidência como `repositório:caminho` ou `banco.tabela`. Siglas: **SUP** = `Promo_Supply_V2`; **KIT** = `Promo_Tarefas_Integra-o_Sistemas` (o kit `promo-tarefas`); **ECO** = `Promo_Ecossistema:ECOSSISTEMA`; **P360** = `Promo_360_V1`. Bancos: `supply` = projeto `lmypcdfsrgfftzhxawao`; `gifts` = `doufsxqlfjyuvxuezpln`; `finance` = `bwwbeyolnnzppeuhgkcd`. Colunas: `nome:tipo`; `!` = NOT NULL; `tstz` = timestamptz; `num` = numeric; `bool` = boolean; `int` = integer.

**Limites no banco.** Só `information_schema`, `pg_catalog` (`pg_proc`, `pg_policies`, `pg_enum`, `pg_class`) e as linhas de `contratos_produzidos` e `tarefa_config`. Nenhuma linha de `evento_destinos`, `cron.job`, tabela de negócio ou de credencial foi lida.

---

## 0. Resumo

1. Stack comum: Vite + React + TypeScript + Tailwind + shadcn/ui + TanStack Query sobre Supabase Cloud; front na **Vercel**, merge em `main` = produção.
2. Molde a copiar: **SUP**. Precedente mais novo de sistema criado do zero: **P360** (23/12/2026), com banco mais rígido e Cloudflare.
3. Permissão hoje: `user_roles` + enum `app_role` + `has_role()`. Permissão-alvo: `promo-acessos` (`acesso_usuario`, `acesso_papeis`, `acesso_pode()`).
4. Multiempresa **não é uniforme**: Supply `tenant_id` + `organization_id`; Finance `empresa_id`; Gifts `organization_id`.
5. Barramento = kit de eventos: `eventos_publicar()` → `outbox` → edge `eventos-despachante` (HMAC) → edge `eventos-inbox` → `evento_inbox` → tratador SQL.
6. Tarefas, kanban e robôs vêm do KIT, copiado por versão (0.23.1 no SUP). Outro sistema **não cria tarefa por RPC**: publica evento e a regra do destino cria.
7. Em 06/12/2026 nenhum sistema estava em produção (`ECO/LEIA-PRIMEIRO-AGENTES-IA.md` §1); em 27/12 só o Supply tinha teste de rota aprovado (`ECO/anexos/MEDICAO-BARRAMENTO-27-12.md`).

---

## 1. Stack e estrutura do Promo_Supply_V2

Repositório público, branch `main`, pacote com o nome do molde Lovable (`vite_react_shadcn_ts`) — `SUP:package.json`.

### 1.1 Versões (`SUP:package.json`)

| Peça | Versão declarada |
|---|---|
| React / React DOM | `^19.3.1` |
| Vite · plugin | `^8.4.4` · `@vitejs/plugin-react-swc ^4.3.3` · `vite-plugin-pwa 2.0.0` |
| TypeScript | `~5.9.3` (`strict`, `noImplicitAny`) |
| Tailwind | `tailwindcss ^4.3.5` + `@tailwindcss/postcss 4.3.5`, `tailwindcss-animate ^1.0.7`, `@tailwindcss/typography ^0.5.20` |
| shadcn/ui | sem versão (componentes copiados): estilo `default`, base `slate`, variáveis CSS; 52 arquivos em `src/components/ui` (`SUP:components.json`) |
| Radix | 27 pacotes `@radix-ui/react-*` (ex.: dialog `^1.3.6`, select `^2.5.1`, dropdown-menu `^2.3.1`, popover `^1.4.1`, tabs `^1.2.6`, tooltip `^1.5.1`) |
| Dados | `@tanstack/react-query ^5.108.9` (+ persist-client), `@supabase/supabase-js ^2.120.1`, `zustand ^5.1.0` |
| Roteador | `react-router-dom ^7.18.8` |
| Formulários | `react-hook-form ^7.93.0`, `@hookform/resolvers ^7.0.22`, `zod ^4.6.7` |
| Gráficos | `recharts ^3.11.3` |
| Arrastar | `@dnd-kit/core ^6.3.1`, `@dnd-kit/sortable ^10.0.0`, `@dnd-kit/utilities ^3.2.2` e `@hello-pangea/dnd ^18.0.1` |
| Datas | `date-fns 4.4.0`, `react-day-picker ^10.0.3` |
| i18n | `i18next ^27.2.15`, `react-i18next ^17.1.13`, detector `^8.3.2` (pt/en/es, padrão pt) |
| Outros | `lucide-react ^1.94.0`, `sonner ^2.0.8`, `framer-motion ^15.0.3`, `cmdk ^1.1.1`, `jspdf ^4.2.1`, `@sentry/react ^11.29.0`, `@lovable.dev/cloud-auth-js ^1.3.0` |
| Testes | `vitest 5.1.2` (jsdom, `@vitest/coverage-v8`), `@testing-library/react ^16.3.3`, `@playwright/test ^1.66.1`, `vitest-axe`, `artillery ^2.0.34` |
| Lint | `eslint ^10.17.0`, `typescript-eslint ^8.76.0`, `react-hooks ^7.1.1`, `react-refresh ^0.5.8`, `jsx-a11y-x ^0.2.1` |
| Edge (Deno) | `supabase-js 2.49.4` via `esm.sh`, `zod 3.22.4` (`SUP:supabase/functions/_shared/validation.ts`) |

Os sistemas divergem em versões (Estoki: React 18, Vite 6; Finance: Tailwind 3, ESLint 9). O KIT pede `date-fns 3` e `framer-motion 12` no hospedeiro (`KIT:README.md`); o SUP roda com 4.4.0 e 15 — compatibilidade **NÃO VERIFICADA**.

### 1.2 Scripts

`dev`, `build`, `lint` (`eslint .`), `typecheck` (`tsc --noEmit`), `test` (`vitest run`), `test:rls`, `test:e2e`, `test:coverage`, `test:load`, `test:all`, `guards`, `contagens`, `docs:ci`, `docs:matriz-edge`, `contexto:*`, `automation:*`, `maintenance:*`. `"prepare": ""`: não há hook de git ativo. O CI instala com **bun**; a Vercel instala com **npm** (`npm ci`), por isso `bun.lock` e `package-lock.json` precisam andar juntos (`SUP:AGENTS.md`, `SUP:.github/dependabot.yml`).

### 1.3 Pastas e aliases

`src/`: `components/` (`ui/` shadcn + pastas por domínio), `features/` (`auth`, `aprovacoes`, `cotacoes`, `empresas`, `layout`, `pedidos`, `solicitacoes`, `sourcing`, `documentos`, `tarefas`; cada uma com `components/`, `hooks/`, `schemas/`, `types/`), `hooks/`, `pages/` (uma subpasta por rota), `routes/` (`AppRoutes.tsx`, `papeisPorRota.ts`), `integrations/` (`supabase/client.ts`, `supabase/types.ts` gerado, `lovable/index.ts`), `lib/`, `stores/` (Zustand), `i18n/`, `locales/`, `styles/`, `vendor/promo-tarefas/`. Código novo de domínio vai em `features/` (`SUP:DOCS/ADR/0001-feature-based-architecture.md`).

Alias único `@/*` → `./src/*` (`SUP:tsconfig.json`, `SUP:vite.config.ts` `resolve.alias`). Dev na porta 8080; `lovable-tagger` só em desenvolvimento.

### 1.4 Cliente Supabase e variáveis

`SUP:src/integrations/supabase/client.ts`: `createClient<Database>(VITE_SUPABASE_URL, VITE_SUPABASE_PUBLISHABLE_KEY, { auth: { storage: secureStorage, persistSession: true, autoRefreshToken: true }, global: { fetch: fetchComRequestId } })`. A sessão fica cifrada (`src/lib/secureStorage.ts`) e cada chamada leva `x-request-id`.

`SUP:.env.example`: `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `VITE_APP_NAME`, `VITE_APP_ENV`, `VITE_ENABLE_ANALYTICS`, `VITE_ENABLE_DEBUG`, `VITE_VAPID_PUBLIC_KEY`, `VITE_HELLO_URL`, `VITE_ZAPP_URL`, `VITE_SENTRY_DSN`. Tudo `VITE_*` é público. Segredos de servidor só em `supabase secrets` ou secret do GitHub; nomes citados nos documentos: `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_URL`, `ALLOWED_ORIGINS`, `CRON_SECRET`, `PROMO_EVENTOS_CRON_SECRET`, `PROMO_EVENTOS_<DESTINO>`, `PROMO_TAREFAS_WEBHOOK_SECRETS` (`SUP:docs/agentes/deploy.md`, `SUP:supabase/config.toml`).

Não há banco local: `.env`, `test:rls` e E2E falam com produção (`SUP:docs/agentes/banco.md`).

### 1.5 Edge functions

`SUP:supabase/functions/`: 50 pastas de função + `_shared/` + `tests/`. Famílias: IA (`ai-*`), alertas e crons (`alert-dispatcher`, `check-*`, `weekly-*`), barramento (`eventos-despachante`, `eventos-inbox`, `process-outbox`, `receive-os-sync`), tarefas (`tarefas-api`, `tarefas-inbox`), espelhos (`sincronizar-produtos-gifts`, `sincronizar-cadastros-singu`, `external-db-bridge`), fornecedor (`xbz-*`, `spot-*`, `punchout-*`, `erp-*`), fiscal (`fiscal-orchestrator`, `process-invoice-idp`), segurança (`scim-v2`, `webauthn-*`, `admin-usuarios`), saúde (`health-dashboard`, `dependency-health`, `telemetry`).

`_shared/` (68 arquivos + `promo-tarefas/`):

- **CORS:** `security.ts` `buildCorsHeaders(req)` + `allowed_origins.ts` (lista do env `ALLOWED_ORIGINS`; sem env só `localhost`, nunca `*`).
- **Autenticação:** `security.ts`: `getAuthUser`, `requireAdmin` (JWT + `has_role` admin), `verifyCronSecret`, `getTenantId` (por `user_tenants`; o cabeçalho `x-tenant-id` foi abolido), `timingSafeEqualStr`.
- **Log:** `logger.ts` (`EdgeLogger`, JSON estruturado), `logLevel.ts`, `request_id.ts`, `telemetry.ts`.
- **Validação:** `validation.ts` (`validateBody` com zod, `errorResponse`, `validateMethod`), `contrato_erro.ts` (422 único: `code`, `message`, `fields`, `contract`, `requestId`), `contrato_versao.ts` (`X-Contract-Version`), `contracts.ts`.
- **Resiliência:** `idempotency.ts` (`withIdempotency`, tabela `webhook_events`), `rate_limit.ts` (`check_rate_limit()`), `retry.ts`, `circuit_breaker.ts`, `http.ts` (`fetchWithTimeout`, `securityHeaders`).
- **Operação:** `cronHealth.ts` (`recordCronHeartbeat`), `notifications.ts`, `ai_gateway.ts`.

Esqueleto: `Deno.serve` → `buildCorsHeaders` → `OPTIONS` → `EdgeLogger(nome, requestId)` → limite de taxa → validação → `buildResponseHeaders` (`SUP:supabase/functions/cotacao-followup-request/index.ts`).

`SUP:supabase/config.toml`: o padrão é `verify_jwt = true`; o arquivo é a fonte única das exceções. `verify_jwt = false` só para quem autentica sozinho: `scim-v2`, `punchout-receive`, `webauthn-authenticate`, `dependency-health`, `receive-os-sync`, `eventos-inbox`, `eventos-despachante`, `spot-api`, `sincronizar-cadastros-singu`, `sincronizar-produtos-gifts`, `tarefas-inbox`, `tarefas-api`. Cada exceção traz comentário dizendo como a função se autentica.

### 1.6 Migrações

585 arquivos `.sql` em `SUP:supabase/migrations/`, mais `ledger.json`. Nome: `AAAAMMDDHHMMSS_<slug>.sql`; os antigos do Lovable são `<carimbo>_<uuid>.sql`. Reversão em `supabase/rollbacks/<carimbo>_revert_<slug>.sql`. Toda migração é idempotente e termina com um bloco `DO` que prova o que criou (`SUP:supabase/migrations/20270109120000_pedidos_valores_nao_negativos.sql`). A aplicação acontece no merge, pelo GitHub App do Supabase; `aplicar-migration-prod.yml` é o caminho manual (`SUP:AGENTS.md`; o `docs/agentes/banco.md` ainda descreve o workflow como caminho oficial). Atenção: o último arquivo é `20270110110000_…` em 27/12/2026 — os carimbos estão adiantados em relação ao calendário.

### 1.7 Workflows (`SUP:.github/workflows`, 21 arquivos; descrição em `SUP:docs/agentes/github-ci.md`)

- `main.yml`: lint, typecheck, auditoria de RLS (`scripts/rls-audit.ts --strict`), Vitest, `deno test`, Playwright.
- `guards.yml`, `automation-local.yml`: suítes de `scripts/`, docs geradas, mensagem de commit, `bun audit`, `service_role` no bundle; contratos da automação.
- `deploy-edge-functions.yml`: publica as edges no push em `main` que toque `supabase/functions/**`.
- `aplicar-migration-prod.yml`: aplica um arquivo por vez, manual, com confirmação `APLICAR`.
- `ledger-drift.yml`, `paridade-banco.yml`: repositório × banco (ledger e objetos).
- `types-sync.yml`, `contexto.yml`, `inventario-estado-semanal.yml`: geram `types.ts`, a branch `contexto` e `inventario/estado/`.
- `notifica-falha-main.yml`, `branch-hygiene-audit.yml`, `backup-sentinela.yml`, `dependency-review.yml`: avisos e auditorias.
- `teste-diario-barramento-kit.yml`, `teste-diario-barramento-estoki.yml`: prova diária do barramento.
- `provisionar-secret-*.yml` (4), `provisionar-vapid.yml`: gravam segredos, manual.

A proteção de `main` exige quatro checks e nenhuma revisão; não vale para administrador.

### 1.8 Deploy

Front na **Vercel** (projeto `promo-supply-v2`, team `juca1`); merge em `main` = produção. `SUP:vercel.json`: reescrita de SPA, CSP e cabeçalhos de segurança, e deploy desligado para branches de agente (`claude/**`, `codex/**`, `copilot/**`, `dependabot/**`…). Sem `Dockerfile`, Portainer, Netlify ou deploy pelo Lovable (`SUP:docs/agentes/deploy.md`). Finance e Gifts também são Vercel. Exceção: P360 na Cloudflare, estático (`P360:wrangler.jsonc`), ainda não publicado.

### 1.9 Instruções para agentes e índices

`CLAUDE.md` contém só `@AGENTS.md`. `AGENTS.md` traz as regras do dono; o detalhe fica em `docs/agentes/` (`banco.md`, `deploy.md`, `github-ci.md`, `mapa-repo.md`, `regras-dominio.md`, `catalogo-e-fornecedores.md`, `servicos-externos.md`, `contexto-ia.md`). Há ainda `.claude/skills/promo-supply-v2/SKILL.md`, `.hermes.md`, `.lovable/plan.md`, `docs/conventions/`, `DOCS/ADR/`.

Índice e grafo: branch **`contexto`** com `docs/contexto/00-INDEX.md` (banco real, código e regras; regerada a cada hora); `inventario/estado/{banco,edges,rotas}.json`; `docs/mapa/MATRIZ_EDGE_TABELA.md`; `graphify.local.json` (Graphify 0.9.97, saída `graphify-out`).

---

## 2. Autenticação e permissões

### 2.1 Modelo em uso (`supply.public`)

- `profiles` (PK `id`): id:uuid!, user_id:uuid!, full_name:text, email:text, avatar_url:text, department:text, phone:text, created_at:tstz!, updated_at:tstz!, current_organization_id:uuid, tenant_id:uuid, preferred_locale:text!, empresa_default_id:uuid, display_name:text.
- `user_roles` (PK `id`): id:uuid!, user_id:uuid!, role:app_role!, created_at:tstz!.
- Enum `app_role`: `admin, coordinator, buyer, finance, viewer, diretor, assistente`. O front tem ainda `supplier`, que não existe no enum (`SUP:src/features/auth/types/authRoles.ts`).
- `permissions`: id:uuid!, name:text!, description:text, module:text!, action:text!, created_at:tstz!. `role_permissions`: id:uuid!, role:app_role!, permission_id:uuid!, created_at:tstz!, created_by:uuid.

Funções, todas `SECURITY DEFINER` com `search_path` fixo (`supply.pg_proc`):

- `has_role(_user_id uuid, _role app_role) → boolean`: lê `user_roles`; devolve falso quando alguém pergunta sobre outro usuário sem ser `service_role`.
- `get_user_role(_user_id) → app_role`.
- `get_my_permissions() → TABLE(module, action)`: `user_roles` ⋈ `role_permissions` ⋈ `permissions` do `auth.uid()`.

No front, `useAuth` carrega `profiles`, `user_roles`, `rpc('current_tenant_id')` e `user_tenants`; `ProtectedRoute requiredRole` e o menu leem a mesma lista (`SUP:src/routes/papeisPorRota.ts`); `usePermissions` chama `get_my_permissions`. Há segundo fator (TOTP/WebAuthn).

Cada sistema tem o próprio enum: Finance `admin, manager, operator, viewer, financeiro, operacional, visualizador, contador`; Gifts `dev, supervisor, admin, manager, agente, coordenador, vendedor` (`finance.pg_enum`, `gifts.pg_enum`).

### 2.2 Módulo `acesso_*` (promo-acessos; modelo em `KIT:sql/promo_acessos_modelo.sql`)

Liga a **conta** de login à **pessoa** do Departamento Pessoal e guarda papéis vindos do DP. Presente em Supply, Finance e Gifts.

- `acesso_usuario` (PK `colaborador_id`): colaborador_id:uuid!, auth_user_id:uuid, email:text!, ativo:bool!, valido_ate:tstz, departamento_id:text, chefe_id:uuid, atualizado_em:tstz!, cargo_id:text, situacao:text, dp_atualizado_em:tstz, time_id:text, user_id:uuid, dp_colaborador_id:uuid.
- `acesso_papeis` (PK `id`): id:uuid!, colaborador_id:uuid!, sistema:text!, papel:text!, ativo:bool!, desde:tstz, valido_ate:tstz, origem_evento_id:uuid, atualizado_em:tstz!.
- `acesso_delegacao` (PK `id`): id:uuid!, de_colaborador:uuid!, para_colaborador:uuid!, papeis:text[]!, inicio:tstz!, fim:tstz!, criado_em:tstz!, revogada_em:tstz.
- `acesso_auditoria` (PK `id`, só inserção): id:bigint!, tenant_id:uuid, entidade:text!, entidade_id:text, acao:text!, colaborador_id:uuid, ator_user_id:uuid, antes:jsonb, depois:jsonb, origem:text, criado_em:tstz!.

Funções: `acesso_meu_colaborador_id()` (nulo para conta inativa ou vencida), `acesso_minha_conta_id()`, `acesso_meu_time_id()`, `acesso_meus_papeis(p_sistema)`, `acesso_tem_papel(p_papel, p_sistema)`, `acesso_pode(p_entidade, p_acao, p_alvo, p_time, p_sistema, p_escopo)` com escopo `P` (próprio), `T` (time) ou `D` (delegação) e atalho para papel `admin` ou `*`, `acesso_chefe_id`, `acesso_colegas_do_time`, `acesso_auditar`. São alimentadas pelos eventos `colaborador.*` e `acesso.provisionar/revogar` do DP.

O desenho completo (`acesso_permissao` compilada, edge `acesso-sync`, gancho `useAcesso()`, Central de Acessos no DP) está em `ECO/anexos/GESTAO-DE-ACESSOS.md` §4 e ainda é **[A CONSTRUIR]**: `acesso_permissao` não existe em `supply.public`. A regra-alvo é "nenhum sistema deve ter matriz de permissão própria" (`ECO/capitulos/C-PAPEIS-E-FRONTEIRAS.md`).

### 2.3 `chave_mestra_*` (`KIT:sql/modelo_chaves_mestras.sql`)

Catálogo das chaves dos donos, para todo sistema guardar o **id do dono** em vez de copiar cadastro.

- `chave_mestra_registro` (PK `entidade`): entidade:text!, coluna:text!, tipo:text!, dono:text!, comentario:text!, criado_em:tstz!. Nove entidades: empresa → `singu_empresa_id`; contato → `singu_contato_id`; fornecedor → `singu_fornecedor_id`; transportadora → `singu_transportadora_id`; cliente → `cnpj` (alfanumérico, 14 posições); produto → `gifts_produto_id`; variante → `gifts_variante_id`; técnica → `gifts_tecnica_id`; colaborador → `dp_colaborador_id`.
- `chave_mestra_alvo` (PK `tabela`): tabela:text!, entidade:text!, criado_em:tstz!. É onde o sistema declara qual tabela sua é qual entidade.
- `chaves_mestras_aplicar()` cria coluna, índice e comentário; a view `vw_chaves_sem_dono` conta linhas sem a chave.

### 2.4 Multiempresa

| Sistema | Coluna | Tabelas de vínculo | Função usada na política |
|---|---|---|---|
| Supply | `tenant_id` (empresa/CNPJ; 90 tabelas) + `organization_id` (grupo; 28 tabelas) | `organizations`, `tenants`, `user_tenants`, `user_organizations` | `tenant_in_my_group(tenant_id)` |
| Finance | `empresa_id` | `empresas`, `user_empresas` | `empresa_acessivel(empresa_id)` (`Promo_Finance_V2:AGENTS.md`) |
| Gifts | `organization_id` (52 colunas) | `organizations` | NÃO VERIFICADO |

Supply: `tenants` (22 colunas, entre elas id:uuid!, slug:text!, name:text!, cnpj:text, status:tenant_status!, default_currency:char!, organization_id:uuid, regime_tributario:regime_tributario, uf:text, empresa_codigo:text); `user_tenants` (PK `user_id, tenant_id`): user_id:uuid!, tenant_id:uuid!, role:app_role!, is_default:bool!, joined_at:tstz!; `organizations`: id:uuid!, name:text!, slug:text!, logo_url:text, settings:jsonb, cnpj_matriz:text, razao_social:text.

Funções auxiliares: `current_tenant_id()` (claim `tenant_id` do JWT → `user_tenants` padrão → `profiles.tenant_id`), `user_belongs_to_tenant`, `tenant_in_my_group` (empresa pertence ao grupo do usuário), `get_user_grupo_id()`, `get_my_organization()`, `perfil_no_meu_grupo`. O gatilho `a_fill_tenant_id` (`fill_tenant_id_from_profile()`) preenche `tenant_id` no INSERT. O cadastro mestre das empresas do grupo é a tabela `empresas` do **Finance** (DD-17, `ECO/capitulos/10-DECISOES-E-GLOSSARIO.md`); a chave universal é `finance_empresa_id`.

### 2.5 Como as políticas usam isso (`supply.pg_policies`)

Números: 181 tabelas, 181 com RLS, 411 políticas, 75 restritivas. O padrão é **uma política restritiva de empresa + políticas permissivas por papel**:

```sql
-- pedidos · tenant_isolation_pedidos · RESTRICTIVE · ALL · authenticated
USING (tenant_in_my_group(tenant_id))

-- pedidos · "Buyers coordinators admins can manage orders" · PERMISSIVE · ALL
USING (tenant_in_my_group(tenant_id) AND (
  has_role((select auth.uid()), 'admin') OR has_role((select auth.uid()), 'coordinator')
  OR has_role((select auth.uid()), 'buyer')))

-- tarefas · tarefas_ler · SELECT
USING (tarefas_pode('ler', responsavel_id, criado_por_id, time_id))
```

Tabelas de infraestrutura (`outbox`, `evento_inbox`, `evento_destinos`, `contratos_produzidos`) têm RLS ligada e **nenhuma** política: só `service_role` e funções `SECURITY DEFINER` chegam nelas.

---

## 3. Barramento de eventos

### 3.1 Tabelas do kit (`supply.public`; modelo em `KIT:sql/promo_eventos_modelo.sql`)

- `outbox` (PK `evento_id`): evento_id:uuid!, tipo:text!, versao:int!, origem:text!, ocorrido_em:tstz!, ids:jsonb!, dados:jsonb!, chave_unica:text!.
- `outbox_entregas` (PK `evento_id, destino`): evento_id:uuid!, destino:text!, status:text! (`pendente|enviando|erro|entregue|morto`), tentativas:int!, proxima_tentativa_em:tstz!, reservado_em:tstz, ultimo_erro:text, entregue_em:tstz.
- `evento_destinos` (PK `nome`): nome:text!, url:text!, tipos:text[]!, segredo_env:text! (só o **nome** da variável), nome_chave:text!, ativo:bool!, max_tentativas:int!, criado_em:tstz!.
- `evento_publicacao_falha` (PK `id`): id:bigint!, evento_id:uuid, tipo:text!, chave_negocio:text, origem:text, motivo:text!, criado_em:tstz!, versao:int, dados:jsonb, ids:jsonb, republicado_em:tstz.
- `evento_inbox` (PK `evento_id`): evento_id:uuid!, tipo:text!, origem:text, ocorrido_em:tstz, ids:jsonb!, dados:jsonb!, recebido_em:tstz!, processado_em:tstz, motivo:text.
- `evento_inbox_erros` (PK `evento_id`): evento_id:uuid!, tipo:text!, erro:text!, tentativas:int!, primeiro_em:tstz!, ultimo_em:tstz!, resolvido_em:tstz.
- `contratos_produzidos` (PK `tipo`): tipo:text!, versao:int!, dono:text!, chave_negocio:text, criado_em:tstz!. Serve para o emissor provar no próprio banco que todo tipo que publica tem destino ativo. **Vazia** em Supply, Finance e Gifts.

Tabelas fora do kit:

- `integration_outbox` (Supply, PK `id`) — fila **legada**, anterior ao kit: id:uuid!, tenant_id:uuid, target:text!, endpoint:text!, payload:jsonb!, headers:jsonb, status:text!, retries:int!, next_attempt_at:tstz!, delivered_at:tstz, last_error:text, created_by:uuid, created_at:tstz!, updated_at:tstz!. Edge `process-outbox`. O herdeiro único é o kit (`ECO/capitulos/B-MATRIZ-DE-INTEGRACOES.md` §3-A).
- `webhook_events` (Supply, PK `id`) — cache de idempotência de **entrada** (`_shared/idempotency.ts`): id:uuid!, source:text!, idempotency_key:text!, status:text!, response_payload:jsonb, error_message:text, request_headers:jsonb, created_at:tstz!, updated_at:tstz!.
- `webhook_outbox` — **não existe no Supply**. Existe no Gifts (`gifts.public.webhook_outbox`: id:uuid!, event:text!, payload:jsonb!, status:text!, attempts:int!, max_attempts:int!, next_attempt_at:tstz!, sent_at:tstz, error_message:text, created_at:tstz!, updated_at:tstz!), fila própria e antiga. Não usar como modelo.

### 3.2 Fluxo

1. **Publicar** — um gatilho `SECURITY DEFINER` do sistema dono chama, na mesma transação do fato, `eventos_publicar(p_tipo, p_origem, p_dados, p_ids, p_chave_unica, p_versao)`. Exemplo: gatilho `a2_publica_compra_emitida` em `pedidos` → `publicar_compra_emitida()`. Sem chave de negócio a função recusa (`chave_negocio_obrigatoria`). O par (`tipo`, `chave_unica`) é único: publicar duas vezes devolve o mesmo `evento_id`.
2. **Distribuir** — no mesmo instante a função grava uma linha em `outbox_entregas` por destino ativo que assine o tipo (ou `*`). Sem destino ativo, nada entra na `outbox`: fica em `evento_publicacao_falha` com `motivo = 'sem_destino'` e pode voltar por `eventos_republicar_sem_destino`.
3. **Despachar** — `pg_cron` chama a cada minuto a edge `eventos-despachante` (portão `x-cron-secret`), que reserva o lote com `eventos_reservar_lote(25)` (`FOR UPDATE SKIP LOCKED`), faz o POST assinado e fecha com `eventos_finalizar`.
4. **Novas tentativas** — espera de `min(2^(n-1), 32)` minutos; ao atingir `evento_destinos.max_tentativas` (padrão 7 na tabela) vira `morto` e só volta por `eventos_reenfileirar`. Reserva parada há 5 minutos volta para a fila.
5. **Receber** — a edge `eventos-inbox` (`verify_jwt = false`) confere a assinatura e chama `eventos_receber(...)`, que insere em `evento_inbox` com `ON CONFLICT (evento_id) DO NOTHING` (repetido = 200, sem efeito).
6. **Tratar** — `evento_inbox_processar` chama `eventos_tratador_do_sistema(uuid)` se o sistema declarou; senão `tarefas_processar_evento`. Erro vai para `evento_inbox_erros`; tipo sem tratador fica com `motivo = 'sem_tratador'` e sem `processado_em`. No Finance, o tratador transforma `pagamento.solicitado` em conta a pagar (`finance.pg_proc eventos_tratador_do_sistema`).

**Envelope:** `{ evento_id, tipo, versao, origem, ocorrido_em, ids, dados }`; o v2 acrescenta `correlacao_id`.

**Assinatura:** `x-webhook-signature: sha256=<HMAC-SHA256 em hexadecimal de "${x-timestamp}.${corpo cru}">`, `x-timestamp` em segundos, janela de 5 minutos, comparação em tempo constante (`KIT:edge/_shared/promo-tarefas/assinatura.ts`). O segredo vive em variável `PROMO_EVENTOS_*`, nunca no banco; `nome_chave` permite rotação sem parada. Sem segredo a edge recusa tudo.

**Contrato:** `KIT:contratos/registro.json` (dono, destinos, versão, formato da chave) + um JSON Schema por tipo e versão em `KIT:contratos/eventos/<tipo>/v<n>.json` (94 tipos) + exemplo válido e inválido. Rigor por variável: `PROMO_EVENTOS_CONTRATO` = `off|avisar|exigir`; `PROMO_EVENTOS_ENVELOPE` = `v1|v2|transicao`. Recusa de validação é sempre **422** em formato único.

**Saúde:** views `evento_fila_saude`, `evento_fila_motivos`, `evento_rota_saude`, `evento_rota_entrada`, `evento_inbox_sem_tratador`; `eventos_rota_testar('<sistema>')` envia `kit.rota.teste`; `KIT:scripts/ligar-rota.mjs` liga uma rota inteira e só termina quando o teste chega.

### 3.3 Convenção de nomes

- Tipo: minúsculas, português, pontos, `<entidade>.<fato no particípio>`: `compra.emitida`, `pagamento.solicitado`, `pagamento.efetuado`, `recebimento.conferido`, `triagem.ok`, `nf.autorizada`, `pedido.formalizado`, `os.fechada`. Subentidade vira segmento: `fornecedor.chave_pix.validada`, `calendario.feriado.criado`. Prefixo de sistema só quando o nome é ambíguo: `champions.pedido.status`, `singu.carteira.transferida`. O banco exige `^[a-z0-9_]+(\.[a-z0-9_]+)+$`.
- `origem`: nome curto do sistema (`supply`, `finance`).
- Chave de negócio: `compra:{supply_pedido_compra_id}:emitida`, `compra:{oc}:parcela:{k}:pagamento:{pagamento_id}`, `recebimento:{estoki_recebimento_id}:conferido`.
- `ids`: identificadores universais `<sistema>_<entidade>_id` (`ECO/capitulos/02-FONTES-DA-VERDADE.md` §2.5). `dados` leva só ids, datas, números e códigos; dado pessoal é evitado.

**Onde está documentado:** `KIT:README.md` (seção "Kit de eventos"), `KIT:docs/adocao-0.23.0.md`, `ECO/capitulos/B-MATRIZ-DE-INTEGRACOES.md` §3 (47 eventos), §3-A e §3-B, `ECO/indice-maquina.json`, `P360:docs/integracao/destino-de-eventos.md` (roteiro de sistema novo virando destino), `SUP:docs/conventions/kit-promo-tarefas-escopo.md`.

Estado em 27/12: Supply com destinos `estoki`, `finance`, `singu`, `loggi` ativos e teste de rota aprovado, sem entrega real; as únicas entregas reais do ecossistema são 17 do DP para o Zapp (`ECO/anexos/MEDICAO-BARRAMENTO-27-12.md`).

---

## 4. Módulo de tarefas compartilhado

### 4.1 O que é

Fonte única de tarefas, kanban, calendário e robôs (DD-88), extraída do Zapp Web V2. Não é serviço central: é **código copiado por versão**, e cada sistema guarda as próprias tarefas no próprio banco (`KIT:README.md`, `ECO/anexos/TAREFAS-KANBAN-CALENDARIO.md`).

- `KIT:scripts/vendor-sync.mjs` copia `src/` → `src/vendor/promo-tarefas/`, `edge/` → `supabase/functions/`, `sql/` → `supabase/promo-tarefas/` e grava `.promo-tarefas.lock` (versão, commit, hash por arquivo).
- `scripts/check-promo-tarefas.mjs` reprova a PR que editar a cópia. Mudança só por PR no KIT.
- O banco fica atrás de um adaptador. No SUP: `registrarAdaptadorTarefas({ fonte: criarFonteTarefas(supabase, { sistema: 'supply' }), useUsuarioId, regras, robos, avisos })` (`SUP:src/features/tarefas/registrarTarefas.ts`); a página é `<TasksModule />` (`SUP:src/pages/tarefas/Tarefas.tsx`).
- Ordem das migrações-modelo: **acessos → eventos → tarefas → chaves mestras**.

### 4.2 Tabelas (`supply.public`)

- `tarefas` (PK `id`): id:uuid!, sistema:text!, tipo:text!, titulo:text!, descricao:text, responsavel_id:uuid, time_id:text, criado_por_id:uuid, quadro_id:uuid, coluna_id:uuid, posicao:int!, status:text!, motivo_espera:text, prioridade:text!, etiquetas:text[]!, prazo:tstz, sla_horas_uteis:num, lembrar_em:tstz, avisado_em:tstz, inicio_previsto:tstz, fim_previsto:tstz, recurso_id:uuid, origem_evento:text, origem_evento_id:uuid, ref_tipo:text, ref_id:uuid, pedido_id:uuid, item_id:uuid, os_id:uuid, compra_id:uuid, regra_id:uuid, tarefa_mae_sistema:text, tarefa_mae_id:uuid, conclusao:text!, evento_conclusao:text, campos_travados:text[]!, versao:bigint!, chave_idempotencia:text, motivo_cancelamento:text, created_at:tstz!, updated_at:tstz!, iniciada_em:tstz, concluida_em:tstz, status_mudou_em:tstz!, coluna_retida_id:uuid, resultado:text, estimativa_minutos:int, tempo_gasto_minutos:int!, cronometro_iniciado_em:tstz, responsavel_origem:text.
- `tarefa_quadros` (PK `id`): id:uuid!, sistema:text!, time_id:text!, nome:text!, ativo:bool!, criado_em:tstz!, tipo:text! (`time|cargo|departamento|rotina`), cargo_id:text, departamento_id:text, slug:text, posicao:int!, limite_por_pessoa:int, exigir_resultado:text!, distribuicao:text!.
- `tarefa_colunas` (PK `id`): id:uuid!, quadro_id:uuid!, nome:text!, status:text!, posicao:int!, limite_cartoes:int, ativo:bool!.
- `tarefa_checklist` (PK `id`): id:uuid!, tarefa_id:uuid!, item:text!, obrigatorio:bool!, posicao:int!, feito:bool!, feito_por_id:uuid, feito_em:tstz.
- `tarefa_eventos` (PK `seq`, histórico): seq:bigint!, tarefa_id:uuid!, tipo:text!, versao:bigint!, autor_id:uuid, dados:jsonb!, criado_em:tstz!.
- `tarefa_inbox` (PK `evento_id`): evento_id:uuid!, tipo:text!, origem:text, dados:jsonb!, recebido_em:tstz!, processado_em:tstz, resultado:jsonb.
- `regras_tarefa` (PK `id`): id:uuid!, sistema:text!, nome:text!, evento:text!, condicao:jsonb!, tipo:text!, titulo_modelo:text!, descricao_modelo:text, time_id:text!, quadro_id:uuid, coluna_id:uuid, responsavel:jsonb!, sla_horas_uteis:num, prazo_campo:text, checklist_modelo:jsonb!, chave_negocio:text, conclusao:text!, evento_conclusao:text, prioridade:text!, campos_travados:text[]!, ativa:bool!, criado_em:tstz!, atualizado_em:tstz!, prazo_dias_uteis:int, chave_regra:text, prazo_horas_corridas:num, para_cada:text, condicao_conclusao:jsonb!.
- Ao lado: `tarefa_comentarios`, `tarefa_anexos`, `tarefa_robos`, `tarefa_robo_*`, `tarefa_motivos_cancelamento`, `tarefa_modelos_aviso`, `tarefa_feriados`, `tarefa_ferias`, `tarefa_carteira`, `tarefa_times_dp`, `tarefa_papeis_vagos`, `tarefa_rodizio_posicao`, `tarefa_config` (4 linhas: `papeis_aprovam_aviso`, `papel_coordenador`, `papel_vago_sla_horas_uteis`, `robo_parado_sla_horas_uteis`).

Regras fixas: `responsavel_id` é a **pessoa do DP** (`acesso_usuario.colaborador_id`), nunca o login; nada é apagado; `versao` decide conflito; o prazo é contado em horas úteis com os feriados espelhados do DP.

### 4.3 Como outro sistema cria uma tarefa

Não há RPC nem API de criação entre sistemas. Os caminhos são quatro:

1. **Evento de negócio + regra no destino (o padrão).** A origem publica o fato; o destino o recebe em `tarefas-inbox` (ou em `eventos-inbox`, que cai em `tarefas_processar_evento`), lê `regras_tarefa` ativas daquele tipo, avalia a condição e cria a tarefa com responsável, prazo e checklist. **A regra pertence ao sistema que recebe a tarefa.** Três travas contra duplicata: `tarefa_inbox.evento_id`, `tarefas.chave_idempotencia` (`regra:chave de negócio`) e conclusão idempotente. A regra pode fechar a tarefa sozinha por `evento_conclusao`.
2. **Evento `tarefa.solicitada`.** Um robô com a ação `criar_tarefa` apontando para outro sistema publica esse tipo (`ids.tarefa_mae_id`; `dados.sistema_destino`, `sistema_dono`, `solicitacao_id`, `titulo`, mais `time_id`, `responsavel`, `prioridade`); o `tarefas-inbox` do destino cria uma tarefa só (`KIT:contratos/eventos/tarefa.solicitada/v1.json`).
3. **`tarefas-api`** (POST com HMAC) só faz `listar` e `atualizar` (com `versao`; conflito = 409, regra violada = 422). Não cria.
4. **Pela tela** do sistema dono: INSERT direto, permitido pela política `tarefas_criar`.

As 31 regras do manual vêm prontas e desligadas: `tarefas_regras_semear('<sistema>')` grava, `tarefas_regras_ligar` liga uma a uma.

### 4.4 O Kanban do kit

Sim, é um quadro Kanban completo, com modos Quadro, Lista e Agenda.

- **Modelo:** `tarefa_quadros` (um quadro por time, cargo, departamento ou rotina, com `slug` na URL `?quadro=<slug>`) → `tarefa_colunas` (nome livre, `posicao`, `limite_cartoes`, cada coluna presa a um dos seis `status`: `backlog`, `todo`, `doing`, `waiting`, `done`, `cancelled`) → `tarefas` (`quadro_id`, `coluna_id`, `posicao`). Sem quadro configurado valem as cinco colunas padrão: Caixa de entrada, A fazer, Fazendo, Aguardando, Concluído (`KIT:src/hooks/tasks/workItem.types.ts`).
- **Regras no banco:** `tarefas_conferir_coluna` (coluna cheia, limite por pessoa), `tarefas_conferir_fechamento` (motivo de cancelamento da lista fechada do quadro; resultado obrigatório), `tarefas_conferir_checklist`, `tarefas_registrar_evento`, `tarefas_robos_disparar`. Quem vê o quadro é a RLS (`tarefas_pode_ver_quadro`).
- **Renderização:** `TasksModule` → `TasksBoardMode` (`DragDropContext` de **`@hello-pangea/dnd` 18**) → `BoardColumn` (`Droppable` + `Draggable`) → `WorkItemCard`; `QuadroSelector`, `MoveToMenu`, `resolveDragEnd.ts`, painel lateral `WorkItemSheet` (checklist, comentários, anexos, histórico, cronômetro). Também `TasksListMode`, `TasksAgendaMode`, `RegrasTarefaView`, `RobosTarefaView` (`KIT:src/components/tasks/`).
- **Robôs por coluna:** gatilhos `entrar_coluna`, `sair_coluna`, `criada`, `comentario`, `campo_mudou`, `prazo_vencido`, `evento`; ações `mover`, `avisar`, `atribuir`, `comentar`, `cancelar`, `criar_tarefa`.
- **O hospedeiro precisa ter:** os componentes shadcn listados no `KIT:README.md`, `cn` em `@/lib/utils` e as variáveis CSS de tokens.

### 4.5 Kanbans de domínio no Supply

São quadros sobre a própria entidade de negócio. `SUP:src/components/compras/SolicitacaoKanban.tsx` usa **`@dnd-kit`** (`DndContext`, `SortableContext`, `DragOverlay`, `closestCorners`) sobre `solicitacoes.status`; `SUP:src/pages/kanban/KanbanWorkflow.tsx` move por botão, espelhando o gatilho `validate_solicitacao_status_transition`; o alerta de prazo é `SUP:src/lib/kanbanSla.ts`. Dezesseis repositórios usam `@dnd-kit` (`ECO/anexos/TAREFAS-KANBAN-CALENDARIO.md` §1.1).

**Recomendação para o Kanban de processos de importação:** o processo é entidade de negócio (como `solicitacoes`): tabela própria com `status`, gatilho de transição no banco e quadro com `@dnd-kit`; as tarefas que cada etapa gera ficam no KIT (quadro "Importação" em `tarefa_quadros`, regras em `regras_tarefa`). A regra 4 do contrato de papéis diz que tarefa, kanban e robô "vêm do componente `promo-tarefas`"; usar o KIT como motor do próprio processo é possível, mas prende cada etapa a um dos seis `status` — decisão de arquitetura para o dono.

---

## 5. Entidades de integração

### 5.1 Promo Supply (`supply.public`; todas com PK `id`, salvo indicação)

- `fornecedores`: id:uuid!, codigo:text!, razao_social:text!, nome_fantasia:text, cnpj:text, email:text, telefone:text, endereco:text, cidade:text, estado:text, cep:text, website:text, tipo:text!, segmento:text, avaliacao:num, prazo_medio_entrega:int, condicoes_pagamento:text, integrado_api:bool, api_endpoint:text, status:text!, observacoes:text, created_by:uuid, created_at:tstz!, updated_at:tstz!, limite_credito:num, saldo_comprometido:num, organization_id:uuid, tenant_id:uuid!, singu_company_id:uuid, singu_sincronizado_em:tstz, origem:text!, prazo_reclamacao_dias:int, marco_inicial:text, prazo_em_dias_uteis:bool, singu_fornecedor_id:uuid. É espelho do Singu: o gatilho `trg_fornecedores_recusa_cadastro_manual` barra cadastro à mão.
- `pedidos`: id:uuid!, numero:text!, solicitacao_id:uuid, cotacao_id:uuid, fornecedor_id:uuid!, valor_total:num!, valor_frete:num, desconto:num, status:text!, data_emissao:date!, data_previsao:date, data_entrega:date, codigo_rastreamento:text, transportadora:text, endereco_entrega:text, condicao_pagamento:text, observacoes:text, comprador_id:uuid, aprovador_id:uuid, created_at:tstz!, updated_at:tstz!, moeda:text, taxa_conversao:num, organization_id:uuid, tenant_id:uuid!, currency:char!, producao_inicio_em:tstz, producao_inicio_origem:text, triagem_ok_em:tstz, triagem_resumo:jsonb, motivo_cancelamento:text, coleta_autorizada_em:tstz, coleta_autorizada_por:uuid, coleta_tipo:text.
- `pedido_itens`: id:uuid!, pedido_id:uuid!, produto_id:uuid, descricao:text!, quantidade:int!, unidade:text, valor_unitario:num!, valor_total:num!, quantidade_recebida:int, created_at:tstz!, tenant_id:uuid!, unspsc_code:text, status_producao:status_producao_enum, data_previsao_producao:tstz, pim_product_id:uuid, pim_variant_id:uuid, codigo_fornecedor:text, ncm:text, ipi_rate:num.
- `cotacoes`: id:uuid!, numero:text!, solicitacao_id:uuid, fornecedor_id:uuid, valor_unitario:num!, quantidade:int!, valor_total:num!, valor_frete:num, desconto_percentual:num, prazo_entrega:int!, validade_proposta:date, condicao_pagamento:text, status:text!, selecionada:bool, score_preco:num, score_prazo:num, score_qualidade:num, score_total:num, observacoes:text, anexos:jsonb, avaliador_id:uuid, data_avaliacao:tstz, created_at:tstz!, updated_at:tstz!, moeda:text, taxa_conversao:num, organization_id:uuid, justificativa_selecao:text, tenant_id:uuid!, currency:char!, last_follow_up_at:tstz, follow_up_status:text, tipo:text!, descricao_item:text, tecnica_gravacao:text.
- `produtos` (cópia do Gifts): id:uuid!, codigo:text!, nome:text!, descricao:text, unidade:text!, categoria_id:uuid, preco_medio:num, estoque_minimo:int, ativo:bool, created_at:tstz!, updated_at:tstz!, preco_referencia:num, ultimo_preco:num, fornecedor_preferencial_id:uuid, imagem_url:text, tags:text[], created_by:uuid, codigo_unspsc:text, codigo_cnae:text, codigo_ncm:text, organization_id:uuid, tenant_id:uuid!, tipo_produto:tipo_produto_enum, lead_time_dias:int, localizacao_coleta:text, gifts_product_id:uuid, gifts_sincronizado_em:tstz, origem:text!, gifts_produto_id:uuid.
- `exchange_rates`: id:uuid!, base_currency:char!, quote_currency:char!, rate:num!, rate_date:date!, source:text!, created_at:tstz!. Leitura para todo autenticado; escrita só `admin`.
- `currencies` (PK `code`): code:char!, name:text!, symbol:text!, decimal_places:smallint!, is_active:bool!, created_at:tstz!.
- `fiscal_documents`: id:uuid!, pedido_id:uuid, fornecedor_id:uuid, numero_nf:text!, serie:text, chave_acesso:text, data_emissao:date, valor_total:num!, valor_produtos:num, valor_frete:num, valor_desconto:num, valor_impostos:num, status:text!, xml_url:text, pdf_url:text, reconciliation_status:text, reconciliation_notes:text, uploaded_by:uuid, created_at:tstz!, updated_at:tstz!, source_type:text, file_path:text, processing_id:text, organization_id:uuid, tenant_id:uuid!, xml_content:text, sefaz_status:text, sefaz_protocol:text.
- `pagamentos` (o Supply **só pede**; gatilho `guard_pagamento_supply_so_pede`): id:uuid!, numero:text!, pedido_id:uuid, fornecedor_id:uuid!, valor:num!, valor_pago:num, status:text!, data_vencimento:date!, data_pagamento:date, forma_pagamento:text, dados_bancarios:jsonb, numero_nf:text, chave_nf:text, aprovador_id:uuid, data_aprovacao:tstz, observacoes:text, comprovante_url:text, created_by:uuid, created_at:tstz!, updated_at:tstz!, organization_id:uuid, cost_center_id:uuid, tenant_id:uuid!, data_agendamento:date, parcela:smallint, gatilho:text, percentual:num, prioridade:text, banco_pagador:text, idempotency_key:text, parcela_retida_em:tstz.

Padrões de gatilho a copiar: `a_fill_tenant_id`, `trg_assign_numero_sequencial('PED','numero')`, `validate_<entidade>_status_transition`, `trg_update_<tabela>_updated_at`, `guard_*` (`supply.information_schema.triggers`).

**Feito para outro sistema:** publica `compra.emitida` (`publicar_compra_emitida`), `pagamento.solicitado` (`registrar_pedido_pagamento`) e `compra.coleta_autorizada` (`autorizar_coleta_pedido`); `ocorrencia.resolvida` está registrada no KIT com dono Supply, mas a função que publica é **NÃO VERIFICADA** (não aparece entre as que chamam `eventos_publicar`). Recebe em `eventos-inbox`: `pagamento.efetuado`, `triagem.ok`, `ocorrencia.aberta`, `pedido.prazo_iniciado`; edge `receive-os-sync` (O.S. do Design, HMAC); view de leitura `prazo_aceite_por_fornecedor` (`SUP:docs/agentes/banco.md`).

### 5.2 Gestão de Produtos = Promo Gifts V4

O banco "Gestão de Produtos" é o projeto `doufsxqlfjyuvxuezpln`, dono `Promo_Gifts_V4` (`Promo_Gifts_V4:supabase/config.toml` linha 1; `SUP:AGENTS.md`). `Promo_Brindes_V1` é o site público, outro projeto. Todas abaixo com PK `id`.

- `ncm_codes`: id:uuid!, code:varchar!, code_formatted:varchar, chapter:varchar, position:varchar, subposition:varchar, item:varchar, description:text, chapter_desc:text, position_desc:text, ipi_rate:num, import_rate:num, is_active:bool, source:text, notes:text, organization_id:uuid, created_at:tstz, updated_at:tstz.
- `supplier_branches`: id:uuid!, supplier_id:uuid!, branch_name:varchar!, branch_code:varchar, cnpj:varchar, inscricao_estadual:varchar, state_uf:varchar!, city:varchar, address:text, tax_regime:varchar, icms_internal_rate:num, icms_interstate_rate:num, default_cfop_internal:varchar, default_cfop_interstate:varchar, is_default:bool, is_active:bool, notes:text, created_at:tstz, updated_at:tstz, default_cst:varchar, default_pis_rate:num, default_cofins_rate:num, default_csosn:varchar, default_cest:varchar, default_operation_nature:varchar.
- `product_fiscal`: id:uuid!, product_id:uuid!, ncm_id:uuid, ncm_code:varchar, ipi_rate:num, tax_reference_state:varchar, ean:varchar, gtin:varchar, warranty_months:smallint, cst_icms:varchar, cest:varchar, created_at:tstz!, updated_at:tstz!.
- `product_supply`: id:uuid!, product_id:uuid!, supply_mode:varchar, lead_time_days:int, is_imported:bool, origin_country:varchar, last_sync_at:tstz, sync_status:varchar, supplier_updated_at:tstz, created_at:tstz!, updated_at:tstz!.
- `product_physical`: id:uuid!, product_id:uuid!, length_cm:num, width_cm:num, height_cm:num, diameter_cm:num, weight_g:num, capacity_ml:num, shape_type:text, internal_length_cm:num, internal_width_cm:num, internal_height_cm:num, box_length_cm:num, box_width_cm:num, box_height_cm:num, box_weight_kg:num, box_volume_cm3:num, box_quantity:int, created_at:tstz!, updated_at:tstz!, circumference_cm:num.

**Feito para outro sistema:** views `v_compras_catalogo`, `v_compras_precos_variante`, `v_compras_precos_faixa`, lidas pelo Supply pela edge `external-db-bridge`; o cron `sincronizar-produtos-gifts` mantém a cópia local. O kit está instalado; a única função de negócio que publica é `registrar_envio_orcamento`. Proibido usar `service_role` do Gifts ou FDW (`SUP:AGENTS.md`).

### 5.3 Promo Finance (`finance.public`; todas com PK `id`)

- `contas_pagar`: id:uuid!, descricao:varchar!, valor:num!, data_vencimento:date!, data_pagamento:date, status:varchar, fornecedor_id:uuid, user_id:uuid, created_at:tstz, updated_at:tstz, empresa_id:uuid!, categoria_id:uuid, centro_custo_id:uuid, forma_pagamento:text, conta_bancaria_id:uuid, numero_documento:text, observacoes:text, valor_pago:num, juros:num, multa:num, desconto:num, recorrente:bool, parcela_atual:int, total_parcelas:int, anexo_url:text, metadata:jsonb, categoria:text, fornecedor_nome:text, categoria_nome:text, centro_resultado:text, aprovado_por:uuid, transacao_conciliada_id:uuid, tipo_cobranca:text, deleted_at:tstz, tags:text[], data_emissao:date, valor_ajuste_conciliacao:num, idempotency_key:text. **Não tem coluna de moeda nem de câmbio.**
- `fornecedores`: id:uuid!, razao_social:varchar!, cnpj:varchar, user_id:uuid, created_at:tstz, updated_at:tstz, nome_fantasia:text, ativo:bool!, cidade:text, cnpj_cpf:text, contato:text, email:text, endereco:text, estado:text, limite_credito:num, nome:text, observacoes:text, ramo_atividade:text, score:num, telefone:text, empresa_id:uuid, deleted_at:tstz.
- `pagamento_solicitado_parcelas` (ponte Supply → Finance): id:uuid!, evento_id:uuid!, origem:text!, supply_pedido_compra_id:uuid!, compra_numero:text, parcela:smallint!, total_parcelas:smallint!, parcela_chave:text!, supply_pagamento_id:uuid, gatilho:text!, liberacao_status:text!, liberada_em:tstz, liberada_por_evento_id:uuid, percentual:num, valor_solicitado:num!, credito_abatido:num!, conta_pagar_id:uuid!, empresa_id:uuid!, fornecedor_id:uuid!, solicitante_id:uuid, prioridade:text, pendencias:text[]!, criado_em:tstz!.
- Relacionadas (só nomes de coluna sensível): `fornecedor_chaves_pix` (`chave_pix`, `titular_documento`), `fornecedor_creditos`, `papeis_alcada_pagamento`, `transferencias`, `empresas`, `user_empresas`, `centros_custo`; views `vw_contas_pagar_painel`, `vw_fluxo_caixa`.

**Feito para outro sistema:** o caminho é o evento. `pagamento.solicitado` (origem `supply`) → `private.processar_pagamento_solicitado` cria conta a pagar por parcela; eventos de gatilho (`private.gatilho_do_evento`) liberam parcelas; a volta é `pagamento.efetuado`, publicado por `registrar_comprovante_pagamento_pix` (ver 9.4). Não há RPC para outro sistema gravar conta a pagar; `reservar_pix_fornecedor` e `validar_chave_pix_fornecedor` são do próprio Finance.

---

## 6. Observabilidade e saúde (`supply.public`)

- `cron_heartbeats` (PK `job_name`) — último batimento de cada rotina; RPC `upsert_cron_heartbeat` (`_shared/cronHealth.ts`); vigiada por `cron_watchdog()`. Colunas: job_name:text!, last_run_at:tstz!, last_status:text!, last_error:text, run_count:bigint!, success_count:bigint!, error_count:bigint!, updated_at:tstz!.
- `dependency_health` (PK `id`, linha única) — retrato da saúde de dependências, da edge `dependency-health` (GET público, POST admin); histórico em `dependency_health_history`. Colunas: id:bool!, payload:jsonb!, updated_at:tstz!, updated_by:uuid.
- `system_alerts` — alertas e estado do envio (edge `alert-dispatcher`); gatilhos de negócio também gravam. Colunas: id:uuid!, created_at:tstz, tenant_id:uuid, alert_type:text!, severity:text!, message:text, metadata:jsonb, resolved_at:tstz, resolved_by:uuid, dispatched_at:tstz, dispatch_status:text, dispatch_error:text, title:text, description:text, source:text, dispatch_lease_until:tstz.
- `edge_function_calls` (PK `request_id`) — chamadas de cron a edges feitas por `_invoke_edge_function` (pg_net). Colunas: request_id:bigint!, function_name:text!, fired_at:tstz!, checked_at:tstz, status_code:int, outcome:text.
- `query_telemetry` — telemetria de consultas (duração, volume, severidade). Colunas: id:uuid!, operation:text!, table_name:text, rpc_name:text, duration_ms:int!, record_count:int, query_limit:int, query_offset:int, count_mode:text, severity:text!, error_message:text, user_id:uuid, created_at:tstz!.
- `security_logs` — eventos de segurança (tipo, severidade, IP). Colunas: id:uuid!, user_id:uuid, event_type:text!, event_description:text, ip_address:text, user_agent:text, metadata:jsonb, severity:text!, created_at:tstz!.

Complementos: `audit_logs` (encadeada por hash), `telemetry_logs`, view `v_system_health_overview`, Sentry no front, `x-request-id` do navegador até o log da edge. Extensões: `pg_cron`, `pg_net`, `supabase_vault`, `pgcrypto`.

---

## 7. O que um sistema novo precisa ter

Não existe lista única de "sistema novo". O que segue junta `ECO/LEIA-PRIMEIRO-AGENTES-IA.md` §2 e §6, `SUP:AGENTS.md`, `KIT:README.md`, `KIT:docs/adocao-0.23.0.md` e as convenções do P360.

**Repositório e agentes**
- `AGENTS.md` na raiz + `CLAUDE.md` com `@AGENTS.md` + `docs/agentes/`; declarar o projeto Supabase oficial e mandar conferir o ref antes de qualquer SQL.
- Só `.env.example` versionado; segredo nunca em código, commit, PR ou resposta.
- Registrar o sistema no manual por PR em `Promo_Ecossistema` (dossiê em `sistemas/`, índice, contrato "dono de / lê de / entrega / nunca faz").

**Git e PR**
- Branch `claude/<fix|feat|chore|ci>-<slug>-<AAMMDD-HHMM>` a partir de `main`; nunca commit em `main`; só escrever em branch própria.
- Commit em PT-BR `<tipo>(<escopo>): <assunto>` (mínimo 10 caracteres, sem ponto); uma tarefa por PR; squash; apagar a branch.
- Corpo da PR = causa + o que foi verificado, com evidência. "Pronto" = PR mesclada + deploy confirmado + comportamento verificado.
- Fica aberta para o dono: migração/DDL, `.github/`, segredo, infraestrutura, custo, exclusão de dado, conflito com PR de outro agente.

**Banco e RLS**
- Toda tabela nova: **GRANT + RLS + policy na mesma migração**.
- `SECURITY DEFINER` sempre com `SET search_path` e conferência de quem chama.
- Migração idempotente, com bloco `DO` de prova, arquivo de reversão e nome `AAAAMMDDHHMMSS_slug.sql`; DDL só por PR.
- Política restritiva de empresa + permissiva por papel; tabela de infraestrutura sem política.
- Nada é apagado: cancelar com motivo. Nenhuma exportação em massa (DD-07, DD-97).

**Dado e integração**
- Guardar só a chave do dono (`singu_fornecedor_id`, `gifts_produto_id`, `gifts_variante_id`, `dp_colaborador_id`, `supply_pedido_compra_id`, `finance_empresa_id`); aplicar `modelo_chaves_mestras.sql`; aceitar CNPJ alfanumérico.
- Ler do dono por view/API com credencial própria de leitura ou por espelho alimentado por evento; nunca `service_role` de outro sistema.
- Adotar o KIT na ordem acessos → eventos → tarefas → chaves mestras, com `.promo-tarefas.lock` e o check no CI; definir o nome curto do sistema (ex.: `comex`).
- Evento novo: PR no KIT com linha em `contratos/registro.json`, schema, exemplos e formato da chave; publicar por `eventos_publicar` em gatilho; destino por `eventos_destino_salvar`; provar com `eventos_rota_testar`.
- Toda entrada que mexe com dinheiro, NF, pedido ou cadastro só aceita chamada assinada.
- Respeitar as fronteiras: quem paga fornecedor é o Finance; mestre de fornecedor é o Singu; NCM e produto são do Gifts; pedido de compra é do Supply; frete é do Loggi; recebimento é do Estoki; conversa com terceiros sai pelo Zapp.

**Qualidade e operação**
- Antes da PR: typecheck, ESLint, Vitest e `deno test` do que tocou; auditoria de RLS no CI.
- CSP no `vercel.json`; CORS por lista; `verify_jwt = true` como padrão; batimento de cron, `system_alerts`, `x-request-id` e Sentry desde o início.

**Precedente do Promo 360** (`P360:AGENTS.md`, `P360:docs/banco/CONVENCOES.md`): nenhum objeto em `public` (a tela vê só o esquema `api`); três arquivos por mudança (migração, `.verify.sql`, reversão); política restritiva de segundo fator; npm; sem CI, com `npm run verificar` colado na PR; Cloudflare. É mais rígido que o Supply e **diferente** dele: para "nascer igual aos outros" o molde é o Supply; a escolha é do dono.

---

## 8. NÃO VERIFICADO e pontos de decisão

1. `~/REGRAS-DOS-AGENTES.md`, citado como fonte única das regras, **NÃO VERIFICADO**: é arquivo local do dono, a busca no GitHub não o encontrou.
2. Linhas de `evento_destinos` e de `cron.job` não foram lidas (regra desta tarefa); destinos e agendamento vêm dos documentos citados.
3. Configuração real do projeto na Vercel **NÃO VERIFICADA** por API; vem de `SUP:docs/agentes/deploy.md` e `SUP:vercel.json`.
4. Se o Lovable ainda escreve na `main` do Supply: **NÃO VERIFICADO** (no Gifts escreve, segundo `Promo_Gifts_V4:AGENTS.md`).
5. Função de isolamento do Gifts por `organization_id`: **NÃO VERIFICADO** (políticas do Gifts não foram lidas).
6. Decisões para o dono: (a) hospedagem e molde (Supply/Vercel ou P360/Cloudflare; na Vercel, Supply está no team `juca1` e Finance no `promo-brindes-2027`); (b) coluna multiempresa do Comex e ligação com `finance_empresa_id`; (c) pagamento em moeda estrangeira — `contas_pagar` não tem moeda; `pedidos` e `cotacoes` do Supply têm `moeda`, `taxa_conversao` e `currency`; (d) onde mora o cadastro do fornecedor estrangeiro (o mestre é o Singu); (e) se o pedido de importação é um `pedidos` do Supply ou entidade do Comex; (f) IA: o desenho manda usar o Fator X; o Supply chama o provedor direto por `_shared/ai_gateway.ts`.
7. De passagem: **Sentinela V2** monitora estações e celulares de colaboradores (ligado ao DP; fora do fluxo de compra). **Estoki V2** é o WMS (recebimento, triagem, armazenagem, expedição) e recebe `compra.emitida` como previsão de chegada: é onde a importação chega fisicamente.

---

## 9. Respostas complementares para o Comex

Levantado em 27/12/2026, com as mesmas regras: só leitura, nenhum valor de segredo, nenhum dado pessoal. A seção 5.3 foi ajustada num ponto: o produtor de `pagamento.efetuado` no Finance **existe** (`registrar_comprovante_pagamento_pix` → `private.finance_fato_publicar`, `finance.pg_proc`).

### 9.1 Exportação (DD-07, DD-97) e "nada é apagado"

**O que está escrito** (`ECO/capitulos/10-DECISOES-E-GLOSSARIO.md`, `ECO/anexos/GESTAO-DE-ACESSOS.md`):

- **DD-07** (regra do dono, 07/10/2026): "Nenhuma informação sai do sistema (sem exportar/baixar/copiar/imprimir dados novos)".
- **DD-97** (decidida em 13/12/2026): "Exportar fica desligado para todos, inclusive a diretoria?" — "Sim, salvo exceção que o dono der por escrito, com prazo".
- Acessos §4.1 item 6: "Exportar" e "Baixar em lote" desligados para todos por padrão; "só o que já existe hoje como caminho de download continua, e só para quem já tem". §4.4: Exportar/Importar "desligado para todos"; importação só pelo processo de carga com revisão.
- **Nada é apagado:** nunca "apagar código morto, tela não ligada, branch, worktree, pasta ou dado"; "apagar" nos planos = desativar, revogar ou arquivar (`ECO/LEIA-PRIMEIRO-AGENTES-IA.md` §6). Na matriz de acessos a ação é **Cancelar** (com motivo), não Excluir; "excluir de verdade" fica para o processo de limpeza, com dupla aprovação (§4.4). No kit: sem DELETE para o app (`KIT:README.md`).

**O que é permitido:** exportar lista filtrada para planilha em sistema novo **não é permitido por padrão**. Não achei regra de "pode com limite" nem "pode com auditoria": a única porta é exceção escrita do dono, com prazo. Qualquer outra leitura é **NÃO VERIFICADA**.

**Como o Supply faz hoje:** exporta, e é legado. `SUP:src/lib/exportData.ts` traz `exportToCSV(data, columns, filename)`: CSV com `;` e BOM, montado no navegador a partir da lista já filtrada na tela, com proteção contra injeção de fórmula, e os conjuntos `pedidoColumns`, `solicitacaoColumns`, `fornecedorColumns`, `cotacaoColumns`, `pagamentoColumns`. É chamado em `src/pages/pedidos/Pedidos.tsx` (botão "EXPORTAR DADOS"), `pages/relatorios/Relatorios.tsx`, `pages/auditoria/Auditoria.tsx`, `pages/historico/HistoricoCompras.tsx`, `pages/relatorio-negociacoes/RelatorioNegociacoes.tsx`, `components/compras/ExecutiveDashboard.tsx` e outros. Não há limite de linhas nem controle no servidor; só a tela de auditoria registra o ato (`auditHelpers.logExport`; o enum `audit_action_type` tem `export`). O Supply também mantém DELETE em algumas tabelas, com guarda (`a1_guard_pedido_exclusao_por_status`).

**Para o Comex:** nascer sem botão de exportar e sem DELETE para o app (status `cancelado` + motivo). Se o dono der exceção, registrar em auditoria.

### 9.2 Adoção do kit por um sistema novo

**Comando** — roda **no clone do KIT** (com `main` limpa; ele recusa rodar com alteração não commitada), apontando para a raiz do sistema (`KIT:scripts/vendor-sync.mjs`):

```bash
node scripts/vendor-sync.mjs <raiz-do-sistema> [--pastas=src,edge/_shared/promo-tarefas,edge/tarefas-inbox,edge/tarefas-api,edge/eventos-despachante,edge/eventos-inbox,sql] [--permitir-sujo]
# depois, na raiz do sistema:
node scripts/check-promo-tarefas.mjs            # ou: --kit <pasta do kit>; tem de sair 0
```

**O que copia** (mapa `PASTAS` do script):

| Origem no KIT | Destino no sistema |
|---|---|
| `src` | `src/vendor/promo-tarefas` |
| `edge/_shared/promo-tarefas` | `supabase/functions/_shared/promo-tarefas` |
| `edge/tarefas-inbox` · `edge/tarefas-api` | `supabase/functions/tarefas-inbox` · `tarefas-api` |
| `edge/eventos-despachante` · `edge/eventos-inbox` | `supabase/functions/eventos-despachante` · `eventos-inbox` |
| `sql` | `supabase/promo-tarefas` (só referência) |

Mais `scripts/check-promo-tarefas.mjs`, `scripts/check-migrations.mjs` (se o sistema não tiver um próprio) e o `.promo-tarefas.lock`. Não mexe em `package.json`, CI nem imports. As quatro edges do kit são exatamente: **`tarefas-inbox`, `tarefas-api`, `eventos-despachante`, `eventos-inbox`**.

**O que o hospedeiro cria à mão** (modelo: Supply):

1. Migração própria em `supabase/migrations/` com o texto dos modelos **embutido** (o banco não lê disco), na ordem acessos → eventos → tarefas → chaves mestras, mais as sementes: `tarefa_times_dp`, `tarefa_quadros`, `tarefa_colunas`, `regras_tarefa`, `evento_destinos` (`SUP:supabase/migrations/20261222120000_promo_tarefas_supply_compras.sql`, `…/20270110100000_promo_kit_tarefas_0231.sql`).
2. Adaptador: `src/features/tarefas/registrarTarefas.ts` (`registrarAdaptadorTarefas` com `criarFonteTarefas(cliente, { sistema })`, `criarFonteDeRegras`, `criarFonteDeRobos`, `criarFonteDeAvisos`).
3. Identidade: `src/features/tarefas/useUsuarioTarefasId.ts` — lê `acesso_usuario.colaborador_id` pelo `auth_user_id`; sem vínculo devolve `''` e a tela fica vazia até o DP popular.
4. Página `src/pages/tarefas/Tarefas.tsx` (`<TasksModule />`), rota `/tarefas` em `AppRoutes.tsx` e entrada em `papeisPorRota.ts`.
5. Componentes shadcn exigidos, `cn` e CSS de tokens; exclusão dos testes do vendor no `tsconfig.app.json`.
6. Blocos `verify_jwt = false` das quatro edges no `supabase/config.toml` e a lista de deploy.
7. Segredos (nomes): `PROMO_EVENTOS_CRON_SECRET`, `PROMO_EVENTOS_WEBHOOK_SECRETS` (entrada), `PROMO_EVENTOS_<DESTINO>` (um por destino), `PROMO_TAREFAS_WEBHOOK_SECRETS`.
8. Agendamentos por `pg_cron` (despachante a cada minuto; teste de rota diário) e o passo do check no CI. Há workflows reutilizáveis no kit: `contrato-eventos.yml` e `canonical-migrations.yml`.

Atenção: `KIT:scripts/check-integracao.mjs` reprova chamada de rede com endereço literal de webhook de outro sistema fora de `_shared/promo-tarefas/` (`integracao_fora_do_kit`).

**Assinaturas** (`supply.pg_proc`; as três só para `service_role`):

```sql
eventos_publicar(p_tipo text, p_origem text, p_dados jsonb DEFAULT '{}', p_ids jsonb DEFAULT '{}',
                 p_chave_unica text DEFAULT NULL, p_versao integer DEFAULT 1) RETURNS text
  -- devolve o evento_id em texto ou 'sem_destino_ativo'; chave vazia = erro chave_negocio_obrigatoria
eventos_destino_salvar(p_nome text, p_url text, p_tipos text[], p_segredo_env text,
                       p_ativo boolean DEFAULT true, p_max_tentativas integer DEFAULT 8) RETURNS text
eventos_destino_ativar(p_nome text, p_ativo boolean) RETURNS boolean
eventos_rota_testar(p_origem text, p_destino text DEFAULT NULL) RETURNS jsonb
```

O endereço de um destino é `https://<ref do destino>.supabase.co/functions/v1/eventos-inbox`.

**Nome curto do sistema:** é texto livre, sem enum nem tabela central no kit. Fica definido pelo uso coerente em: `criarFonteTarefas(..., { sistema })`, `tarefa_quadros.sistema`, `regras_tarefa.sistema`, `acesso_papeis.sistema`, `p_origem` de `eventos_publicar`, `tarefas_regras_semear('<sistema>')` e a chave `origem` do mapa de rotas (`KIT:scripts/fixtures/mapa-rotas.exemplo.json`). Precisa ser cadastrado onde há lista fechada: o enum `origem_sistema` dos contratos `conversa.aberta` e `mensagem.status` (não tem `comex`), a tabela `external_projects` do Zapp e a lista de origens aceitas pelo Finance (9.4). O Supply usa `supply` no barramento e `promo_supply` como `project` no Zapp.

**Evento do próprio sistema acionando regra dele mesmo** — dois caminhos reais:

- **Documentado:** cadastrar um destino do sistema apontando para a **própria** `tarefas-inbox` ("em 18 regras o aviso que abre ou fecha a tarefa sai do próprio sistema dono dela", `KIT:docs/adocao-0.23.0.md`). É o que o contrato `conta_pagar.criada` declara (dono e destino = Finance).
- **Em uso no Supply:** chamada direta em SQL. As funções `registrar_pagamento_efetuado` e `registrar_ocorrencia_aberta` chamam `supply_processar_evento_tarefas(p_evento_id, p_tipo, p_origem, p_dados)`, que enriquece os dados e chama `tarefas_processar_evento(p_evento_id uuid, p_tipo text, p_origem text, p_dados jsonb) → jsonb`. Essa função só tem EXECUTE para `service_role`, mas roda dentro de outra função `SECURITY DEFINER` (`supply.pg_proc`).

**Tarefa local com checklist por SQL, sem evento:** não existe função pronta (não há `tarefas_criar(...)` no modelo). Opções: (a) chamar `tarefas_processar_evento` com um `evento_id` novo e uma regra cujo `checklist_modelo` gera os itens; (b) INSERT em `tarefas` e `tarefa_checklist` dentro de função `SECURITY DEFINER`, como fazem `tarefas_abrir_papel_vago` e `tarefas_robo_acao`. Pela tela, `authenticated` insere só tarefa manual (`regra_id` nulo) e itens de checklist de tarefa que pode editar.

Semente real de quadro e regra (`SUP:…/20261222120000_promo_tarefas_supply_compras.sql`): `tarefa_quadros (sistema, time_id, nome, tipo, slug, posicao, distribuicao, exigir_resultado, ativo)` = `('supply','compras',…,'time','compras',0,'fila','regra',true)`; seis colunas (Backlog, A fazer, Em andamento, Aguardando, Concluído, Cancelado); regra com `responsavel = {"tipo":"campo","campo":"comprador_colaborador_id"}`, `sla_horas_uteis = 4`, `chave_negocio = 'compra:{oc}:parcela:{parcela}:pagamento:{pagamento_id}'`.

### 9.3 Registrar tipos de evento novos

**Passo a passo do PR no KIT** (`KIT:scripts/check-contratos.mjs`, `KIT:README.md`):

1. Acrescentar a entrada em `contratos/registro.json`. Formato real:
   ```json
   {"tipo":"compra.emitida","versao":2,"evento_matriz":15,"dono":"Promo_Supply_V2",
    "destinos":["Promo_Champions_V2.1","Estoki_V2","Singu_V2","Loggi_Flow_V2"],
    "schema":"contratos/eventos/compra.emitida/v2.json",
    "chave_negocio":"compra:{supply_pedido_compra_id}:emitida"}
   ```
   Campos: `tipo`, `versao`, `evento_matriz` (0 = fora da matriz de 47), `dono`, `destinos`, `schema`, `chave_negocio` (opcional no arquivo, obrigatória ao publicar).
2. Criar `contratos/eventos/<tipo>/v1.json`: JSON Schema do par `{ ids, dados }`. Só valem as palavras `$schema, $id, title, description, type, required, properties, additionalProperties, items, minItems, enum, minLength, minimum, format` e os formatos `uuid`, `date-time`, `date`. Nome de tipo `^[a-z0-9_]+(\.[a-z0-9_]+)+$`; nome de id `^[a-z][a-z0-9]*(_[a-z0-9]+)*_id$`.
3. Criar `contratos/exemplos/<tipo>/v1.json` com as chaves `tipo`, `versao`, `valido`, `invalido`, `por_que_invalido`.
4. `node scripts/check-contratos.mjs --gravar` (regrava `edge/_shared/promo-tarefas/contratos.gerado.ts`) e `--gravar-lock` (aceita a mudança em `contratos/compat.lock.json`).
5. `bun run verificar` (isolamento, contratos, manifesto, versão, typecheck, testes) e subir a versão (`VERSION` = `package.json`).
6. PR por branch no KIT; depois, `vendor-sync` nos sistemas que vão validar o tipo.
7. No banco do emissor: uma linha por tipo em `contratos_produzidos` e o destino em `evento_destinos`.

Regra de compatibilidade: campo obrigatório novo ou valor de enum removido dentro da mesma versão é recusado — sobe a versão. Acrescentar destino ou campo opcional é aditivo.

**Tipos já registrados que o Comex deve reaproveitar** (`KIT:contratos/registro.json`, versão de 26/12/2026):

| Assunto | Tipo@versão | Dono → destinos | Chave de negócio |
|---|---|---|---|
| Compra | `compra.emitida@2` | Supply → Champions, Estoki, Singu, Loggi | `compra:{supply_pedido_compra_id}:emitida` |
| Compra | `ocorrencia.aberta@1` · `ocorrencia.resolvida@1` | Estoki → Supply, Finance, Singu · Supply → Finance, Estoki | — · `ocorrencia:{ocorrencia_id}:resolvida` |
| Compra | `primeira_peca.registrada@1` · `primeira_peca.decidida@1` | Fast/Supply → Champions, Design · vários | `primeira_peca:{primeira_peca_id}:registrada` |
| Pagamento | `pagamento.solicitado@1` | Supply → Finance | — (no produtor: `pagamento.solicitado:{pedido_id}`) |
| Pagamento | `pagamento.efetuado@1` · `pagamento.estornado@1` | Finance → Supply, Champions, Singu · Finance → Supply | `compra:{oc}:parcela:{k}:pagamento:{pagamento_id}` (`:estornado`) |
| Pagamento | `conta_pagar.criada@1` · `conta_pagar.liberada@1` | Finance → Finance (quadro Contas a Pagar) | — |
| Recebimento | `coleta.realizada@1` | Loggi → Estoki | — |
| Recebimento | `recebimento.conferido@1` · `triagem.ok@1` | Estoki → Finance, Supply · Estoki → Fast, Finance, Supply, Champions | `recebimento:{estoki_recebimento_id}:conferido` · — |
| Nota fiscal | `nf.autorizada@1` (NF de **venda**) | Finance → Estoki, Loggi, Champions | — |
| Frete/coleta | `compra.coleta_autorizada@1` | Supply → Loggi, Finance | `compra:{supply_pedido_compra_id}:coleta_autorizada` |
| Frete/coleta | `corrida.solicitada@1` · `corrida.status@1` | Loggi → Lalamove · Lalamove → Loggi, Champions | `corrida:{loggi_corrida_id}:solicitada` |
| Frete/coleta | `frete_final.apurado@1` · `romaneio.pronto@1` | Loggi → Champions, Finance · Estoki → Loggi | — |
| Fornecedor | `fornecedor.chave_pix.validada@1` · `…bloqueada@1` | Singu → Finance (· Supply) | — |
| Fornecedor | `empresa.criada@1` · `empresa.atualizada@1` · `contato.*` | Singu → Champions, Gifts, Zapp, Finance, Loggi | `empresa:{singu_empresa_id}:criada`… |
| Produto | `produto.variante.indisponivel@1` | Gifts → Champions, Supply, Design | — |
| Aviso/WhatsApp | `tarefa.aviso@1` | sistema dono da tarefa → Zapp | `robo:{execucao_id}:{ordem}` |
| Aviso/WhatsApp | `mensagem.status@1` · `conversa.aberta@1` | Zapp/Fuxico → quem pediu o envio · Zapp → quem abriu o link | `mensagem:{mensagem_id}:{situacao}` · `conversa:{zapp_contato_id}:…` |
| Tarefa | `tarefa.solicitada@1` | quem pede → `tarefas-inbox` do destino | `robo:{execucao_id}:{ordem}` |

**Não existe tipo registrado** para: câmbio, NCM ou classificação fiscal, custo de compra, NF de entrada/importação, frete rodoviário ou internacional, cadastro de fornecedor novo.

### 9.4 Finance: `pagamento.solicitado`

- **Origem:** só `supply` ou `promo_supply`. Outra origem lança `pagamento.solicitado de origem não aceita` (`finance.pg_proc eventos_tratador_do_sistema`).
- **Contrato:** `KIT:contratos/eventos/pagamento.solicitado/v1.json` (cópia compilada em `supabase/functions/_shared/promo-tarefas/contratos.gerado.ts` de cada sistema).
  - `ids`: `supply_pedido_compra_id:uuid!`, `singu_fornecedor_id:string`, `finance_empresa_id:string`, `champions_pedido_id:string`.
  - `dados`: `compra!` {`id:uuid!`, `numero!`, `valor_total:number!`, `moeda!`}; `favorecido!` {`tipo!`, `fornecedor_id:uuid!`, `cnpj`, `razao_social`}; `empresa_pagadora!` {`tenant_id:uuid!`, `cnpj`, `razao_social`, `empresa_codigo`}; `prioridade!` (`urgente|diaria`); `solicitante_id:uuid!`; `parcelas!` [{`parcela:integer!`, `idempotency_key!`, `pagamento_id:uuid!`, `numero!`, `percentual:number!`, `valor:number!`, `gatilho!` (`entrada|triagem_aprovada|recebimento_conferido|coleta_liberada`), `vencimento!`}]; opcionais `banco_pagador`, `centro_custo`, `forma_pagamento`.
- **O tratador exige além do contrato** (`finance.pg_proc private.processar_pagamento_solicitado`): OC presente; 1 a 12 parcelas numeradas de 1 a N sem buraco; soma das parcelas = `valor_total` (tolerância de 1 centavo); **CNPJ do favorecido com 14 dígitos e razão social**; **CNPJ da empresa pagadora com 14 dígitos** e cadastrado em `finance.empresas`. Fornecedor desconhecido é cadastrado no Finance e a conta nasce com pendência; sem chave PIX validada, pendência `chave_pix_validada_ausente`.
- **Liberação de parcela:** `triagem.ok`, `recebimento.conferido` e `compra.coleta_autorizada` viram os gatilhos `triagem_aprovada`, `recebimento_conferido` e `coleta_liberada` (`private.gatilho_do_evento`).
- **Evento de pagamento genérico:** não existe. `pagamento.solicitado`, `pagamento.efetuado` e `conta_pagar.criada` exigem `supply_pedido_compra_id`; `pagamento.estornado` e `conta_pagar.liberada` não foram abertos, mas a chave deles também é por compra.

Consequência para o Comex: fornecedor estrangeiro (sem CNPJ) e pagamento em moeda estrangeira **não passam** no caminho atual. Ou a importação gera OC no Supply e paga a um favorecido nacional (trading, despachante), ou é preciso contrato novo no KIT mais mudança no tratador do Finance — decisão do dono.

### 9.5 Estoki, Loggi, Zapp, Singu, Gifts

**Estoki** (banco não consultado; fonte = contratos e código):
- Previsão de chegada: `compra.emitida` (`dados.previsao_chegada:date-time!`, `numero!`, `valor_total!`, `moeda`, `itens!` [{`champions_pedido_id!`, `champions_item_id!`, `sku`, `quantidade!`, `valor_unitario`, `supply_pedido_item_id`}]; `ids.supply_pedido_compra_id!`, `singu_fornecedor_id!`). O Estoki só cria lote previsto do item que traz `sku`. `coleta.realizada` (Loggi) abre o recebimento.
- Conferência: `recebimento.conferido@1` — `ids`: `supply_pedido_compra_id!`, `estoki_recebimento_id!`, `champions_pedido_id`; `dados` (fechado): `conferido_em:date-time!`, `com_divergencia:boolean!`, `volumes_recebidos:integer`, `quantidade_recebida:number`, `compra_numero:string`.
- Entrada: edge `eventos-inbox` genérica do kit (`Estoki_V2:supabase/functions/eventos-inbox/index.ts`).

**Loggi:** o pedido de coleta é `compra.coleta_autorizada@1` (`ids.supply_pedido_compra_id!`; `dados.autorizada_em!`, `volumes`, `peso_kg`, `tipo_coleta` `interna|externa`, `disponivel_a_partir_de`, `compra_numero`). `corrida.solicitada` é Loggi → Lalamove (urbana). **Não há evento para cotar ou contratar frete rodoviário**, nem internacional; o Loggi tem só a edge interna `send-cotacao-email`, chamada por usuário logado.

**Zapp:**
- Para **colaborador ou grupo de trabalho**: edge `external-send-message` do Zapp (`Zapp_Web_V2:supabase/functions/external-send-message/index.ts`). `POST` com cabeçalho `x-cron-secret`; corpo `{ action: "send", project, audience: "collaborator"|"group", text, recipients: [{ email | dp_colaborador_id | collaborator_id }] ou group_keys: [...], request_id }`. `request_id` + destinatário dão a idempotência. O sistema consumidor precisa estar em `external_projects` do Zapp. No Supply: `_shared/zappMensagens.ts`, variáveis `ZAPP_MENSAGENS_URL`, `ZAPP_MENSAGENS_SECRET`, `ZAPP_MENSAGENS_PRIORIDADES`, `ZAPP_GRUPO_<PROPOSITO>`. Colaborador é endereçado por e-mail funcional ou id do DP, nunca por telefone.
- Para **terceiro** (fornecedor): não há envio automático. O caminho é o link `?view=inbox&telefone=<n>&origem=<sistema>&ref=<id>&texto=<rascunho até 2000>`, que abre a conversa no Zapp para uma pessoa revisar e enviar (`SUP:src/lib/zappWeb.ts`); o retorno previsto é o evento `conversa.aberta`. O `normalizarTelefone` do Supply só aceita número **brasileiro** (prefixa `55`, 10 ou 11 dígitos): telefone de fornecedor estrangeiro é recusado ali. Aceitação de número estrangeiro no lado do Zapp: **NÃO VERIFICADO**.
- Aviso de robô de tarefa: evento `tarefa.aviso` (`canal` `interno|whatsapp|email`, texto de modelo aprovado).

**Singu:** não existe evento nem fluxo para pedir cadastro de fornecedor novo. As edges do Singu ligadas a integração são `external-data` (leitura), `eventos-inbox` e `eventos-despachante`. O manual prevê "busca ou cria por CNPJ" como **[A CONSTRUIR]** (`ECO/capitulos/02-FONTES-DA-VERDADE.md` §2.5). No Supply, o gatilho `fornecedores_recusa_cadastro_manual` barra cadastro manual **com CNPJ** e deixa passar "fornecedor eventual, sem CNPJ" — é a única porta local para um fornecedor estrangeiro hoje.

**Gifts:** não existe evento para propor ou revisar NCM nem para informar custo de compra. O único tipo de produto é `produto.variante.indisponivel`. NCM (`ncm_codes`, `product_fiscal`) e custo são editados no próprio Gifts.

### 9.6 E-mail transacional no Supply

Provedor **Resend**, chamado direto por `fetch` em `https://api.resend.com/emails` dentro das edges; não há edge única de e-mail. Usam: `alert-dispatcher` (alertas por assinatura), `check-cotacao-followup`, `weekly-report`, `weekly-summary-report`, `check-*`. Variáveis: `RESEND_API_KEY`, `ALERT_EMAIL_FROM`, `FOLLOW_UP_EMAIL_FROM`, `APP_URL`; Slack por `SLACK_WEBHOOK_URL` (`SUP:docs/agentes/servicos-externos.md`, `SUP:supabase/functions/alert-dispatcher/index.ts`). Os envios lidos (`alert-dispatcher`, `check-cotacao-followup`) vão para usuários internos. Pela regra do ecossistema, leitura de e-mail é do Fuxico e conversa com terceiro é do Zapp.

### 9.7 IA

- **Fator X no desenho:** fábrica dos agentes de IA (montar, testar, publicar, medir custo e qualidade), dono de agente, prompt, modelo e da cota de IA por colaborador em tokens (DD-156); tem uma edge `llm-gateway` descrita como porta única para os modelos (`ECO/capitulos/C-PAPEIS-E-FRONTEIRAS.md`, `ECO/sistemas/Fator_X_V2.md`).
- **Como um sistema chama:** hoje quase ninguém chama. O único consumidor em código é o Sales Machine, por REST em três edges de agente, com variáveis `FATORX_URL` e `FATORX_SERVICE_KEY`. Não há contrato publicado para o `llm-gateway` servir outros sistemas: **NÃO VERIFICADO**.
- **No Supply:** `_shared/ai_gateway.ts` **não lê variável de ambiente**; recebe `apiKey` de quem chama e fala com o DeepSeek (endpoint de chat compatível com OpenAI e endpoint de OCR), com disjuntor (5 falhas → 30 s), 2 retentativas, timeout de 30 s e resposta de contingência. As edges (`ai-negotiation`, `guided-buying-ai`, `ai-supplier-risk`, `ai-demand-prediction`, `ai-supplier-suggestion`, `process-solicitacao-neural`, `process-invoice-idp`) leem `DEEPSEEK_API_KEY`. Modelo no código: `deepseek-flash`. Único provedor configurado.

### 9.8 Padrão de migração e funções de base

Estrutura de `SUP:supabase/migrations/20261231160000_rb020_homologacao_checklist.sql`; reversão em `SUP:supabase/rollbacks/20261231160000_revert_rb020_homologacao_checklist.sql` (padrão `<mesmo carimbo>_revert_<slug>.sql`):

```sql
-- 1. Cabeçalho: cartão, causa, o que muda, "Idempotente. Reversão em supabase/rollbacks/…"
create table if not exists public.<tabela> (
  id uuid primary key default gen_random_uuid(),
  <pai>_id uuid not null references public.<pai>(id) on delete cascade,
  tenant_id uuid not null references public.tenants(id),
  -- colunas de negócio
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint <tabela>_<campo>_check check (<campo> in (...)),
  constraint <tabela>_um_por_<x> unique (...)
);
comment on table public.<tabela> is '...';
create index if not exists idx_<tabela>_<coluna> on public.<tabela> (<coluna>);
-- 2. Preenchimento do tenant (função security definer, set search_path = public)
drop trigger if exists trg_fill_tenant_id_from_<tabela> on public.<tabela>;
create trigger trg_fill_tenant_id_from_<tabela> before insert on public.<tabela>
  for each row execute function public.fill_tenant_id_from_<pai>();
-- 3. RLS e grants
alter table public.<tabela> enable row level security;
grant select, insert, update, delete on public.<tabela> to authenticated;
grant all on public.<tabela> to service_role;          -- nada para anon
-- 4. Políticas (sempre drop policy if exists antes)
create policy tenant_isolation_<tabela> on public.<tabela> as restrictive for all to authenticated
  using (public.tenant_in_my_group(tenant_id)) with check (public.tenant_in_my_group(tenant_id));
create policy <tabela>_<papel> on public.<tabela> for all to authenticated
  using (public.has_role(auth.uid(), 'admin'::public.app_role) or ...) with check (...);
create policy <tabela>_leitura on public.<tabela> for select to authenticated
  using (public.tenant_in_my_group(tenant_id));
-- 5. RPC de regra: security definer, set search_path = public; no corpo, nesta ordem:
--    auth.uid() nulo → 42501; has_role → 42501; tenant_in_my_group → 42501; validação → 22023
revoke all on function public.<acao>(...) from public, anon;
grant execute on function public.<acao>(...) to authenticated, service_role;
-- 6. Prova
do $prova$ begin
  -- raise exception se: tabela ausente; relrowsecurity falso; função executável por anon; trava ausente
end $prova$;
```

Funções (`supply.pg_proc`):

```sql
CREATE OR REPLACE FUNCTION public.tenant_in_my_group(_tenant_id uuid) RETURNS boolean
 LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public' AS $$
  SELECT EXISTS (SELECT 1 FROM public.tenants t
                  WHERE t.id = _tenant_id AND t.organization_id = public.get_user_grupo_id());
$$;

CREATE OR REPLACE FUNCTION public.get_user_grupo_id() RETURNS uuid
 LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public' AS $$
  SELECT current_organization_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.current_tenant_id() RETURNS uuid
 LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path TO 'public' AS $$
DECLARE v_tenant uuid; v_claims text;
BEGIN
  -- 1) claim do token
  BEGIN v_claims := current_setting('request.jwt.claims', true);
  EXCEPTION WHEN OTHERS THEN v_claims := NULL; END;
  IF v_claims IS NOT NULL THEN
    BEGIN v_tenant := nullif(v_claims::jsonb ->> 'tenant_id', '')::uuid;
    EXCEPTION WHEN OTHERS THEN v_tenant := NULL; END;
  END IF;
  IF v_tenant IS NOT NULL THEN RETURN v_tenant; END IF;
  -- 2) vínculo explícito (padrão primeiro, senão o mais antigo)
  BEGIN
    SELECT ut.tenant_id INTO v_tenant FROM public.user_tenants ut
     WHERE ut.user_id = auth.uid()
     ORDER BY ut.is_default DESC, ut.joined_at ASC, ut.tenant_id LIMIT 1;
  EXCEPTION WHEN OTHERS THEN v_tenant := NULL; END;
  IF v_tenant IS NOT NULL THEN RETURN v_tenant; END IF;
  -- 3) cadastro
  BEGIN
    SELECT p.tenant_id INTO v_tenant FROM public.profiles p WHERE p.user_id = auth.uid() LIMIT 1;
  EXCEPTION WHEN OTHERS THEN v_tenant := NULL; END;
  RETURN v_tenant;
END; $$;

CREATE OR REPLACE FUNCTION public.fill_tenant_id_from_profile() RETURNS trigger
 LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public', 'pg_temp' AS $$
declare
  v_uid uuid := auth.uid(); v_tenant uuid; v_org uuid;
  v_tem_org boolean := to_jsonb(new) ? 'organization_id';
begin
  if v_tem_org then
    if new.organization_id is null then
      if v_uid is not null then
        select p.current_organization_id into new.organization_id from public.profiles p
         where p.user_id = v_uid or p.id = v_uid
         order by (p.user_id = v_uid) desc nulls last limit 1;
      end if;
      if new.organization_id is null then
        select p.current_organization_id into new.organization_id from public.profiles p
         where p.tenant_id = new.tenant_id and p.current_organization_id is not null
         order by p.created_at, p.id limit 1;
      end if;
    end if;
  end if;
  if v_uid is null then                       -- sem sessão (service role): resolve pela empresa da linha
    if new.tenant_id is null and v_tem_org then
      v_org := (to_jsonb(new) ->> 'organization_id')::uuid;
      if v_org is not null then
        select t.id into new.tenant_id from public.tenants t
         where t.organization_id = v_org order by t.created_at limit 1;
      end if;
    end if;
    return new;
  end if;
  if new.tenant_id is not null
     and exists (select 1 from public.tenants t where t.id = new.tenant_id)
     and not exists (select 1 from public.tenants t where t.organization_id = new.tenant_id) then
    return new;
  end if;
  select ut.tenant_id into v_tenant from public.user_tenants ut
   where ut.user_id = v_uid and ut.is_default order by ut.joined_at limit 1;
  if v_tenant is null then
    select p.tenant_id into v_tenant from public.profiles p
     where p.user_id = v_uid or p.id = v_uid
     order by (p.user_id = v_uid) desc nulls last limit 1;
  end if;
  if v_tenant is not null then new.tenant_id := v_tenant; end if;
  return new;
end; $$;
```

Número sequencial — o gatilho se chama `trg_assign_numero_sequencial` e executa a função `assign_numero_sequencial`:

```sql
-- em cada tabela: BEFORE INSERT ... EXECUTE FUNCTION assign_numero_sequencial('PED', 'numero')
CREATE OR REPLACE FUNCTION public.assign_numero_sequencial() RETURNS trigger
 LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public', 'pg_temp' AS $$
DECLARE
  v_prefixo text := TG_ARGV[0];
  v_coluna  text := COALESCE(TG_ARGV[1], 'numero');
  v_atual   text := to_jsonb(NEW) ->> COALESCE(TG_ARGV[1], 'numero');
  v_proximo text; v_ocupado boolean := false;
BEGIN
  v_proximo := public.generate_sequential_number(v_prefixo, TG_TABLE_NAME);  -- advisory lock até o COMMIT
  IF v_atual IS NOT NULL AND btrim(v_atual) <> '' THEN
    EXECUTE format('SELECT EXISTS (SELECT 1 FROM %I.%I WHERE %I = $1)',
                   TG_TABLE_SCHEMA, TG_TABLE_NAME, v_coluna) INTO v_ocupado USING v_atual;
  END IF;
  IF v_atual IS NULL OR btrim(v_atual) = '' OR v_ocupado THEN
    NEW := jsonb_populate_record(NEW, jsonb_build_object(v_coluna, v_proximo));
  END IF;
  RETURN NEW;
END; $$;
```

`generate_sequential_number(prefix text, table_name text) → text` valida os nomes, toma `pg_advisory_xact_lock(hashtextextended(table_name || '|' || prefix, 42))`, lê `MAX` do número atual + 1 e devolve `<PREFIXO>-000001` (seis dígitos). Atenção: ela lê a coluna `numero` em toda tabela, menos `fornecedores` (`codigo`) — tabela nova precisa ter a coluna `numero`.

### 9.9 Front

`SUP:src/routes/papeisPorRota.ts` — listas de papéis nomeadas e um mapa `href → papéis` lido pela rota e pelo menu:

```ts
export const ROLES_ORDEM: AppRole[] = ["admin", "coordinator", "buyer", "finance"];
export const ROLES_ADMIN: AppRole[] = ["admin"];
export const PAPEIS_POR_HREF: Readonly<Record<string, AppRole[]>> = {
  "/pedidos": ROLES_ORDEM,
  "/pagamentos": ROLES_FINANCEIRO,
  "/tarefas": ROLES_ORDEM,
  "/auditoria": ROLES_ADMIN,
};
```

Rota sem entrada fica aberta a qualquer sessão autenticada; o teste `src/features/layout/__tests__/menuPapeisCasamComRotas.test.ts` reprova quando menu e rota divergem.

`SUP:src/routes/AppRoutes.tsx` — páginas com `lazy()`, uma linha por rota, sempre nesta ordem de invólucros:

```tsx
const Pedidos = lazy(() => import("@/pages/pedidos/Pedidos"));
<Route path="/pedidos" element={
  <ProtectedRoute requiredRole={ROLES_ORDEM}>
    <ModuleErrorBoundary module="pedidos">
      <RouteSkeleton variant="table"><Pedidos /></RouteSkeleton>
    </ModuleErrorBoundary>
  </ProtectedRoute>} />
```

Variantes de `RouteSkeleton` vistas: `table`, `kanban`, `form`, `dashboard`. `ProtectedRoute` espera `loading` e o carregamento dos dados da conta, trata segundo fator pendente e compara `requiredRole` com `hasRole` (`SUP:src/features/auth/components/ProtectedRoute.tsx`).

`SUP:vercel.json` — três chaves: `git.deploymentEnabled` (`false` para `claude/**`, `copilot/**`, `codex/**`, `devin/**`, `dependabot/**`, `automation/**`, `cursor/**`); `rewrites` (`/(.*)` → `/index.html`); `headers` para `/(.*)`: `Content-Security-Policy`, `Content-Security-Policy-Report-Only`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy` (câmera, microfone, geolocalização, pagamento, USB e bluetooth negados), `X-Frame-Options: DENY`.

`SUP:AGENTS.md` — títulos: "Onde fica o código nesta máquina (regra do dono)"; "Postura"; "Bugs e funcionalidades"; "Comunicação"; "Fluxo Git"; "Banco"; "Serviços" (Deploy, Serviços externos, GitHub/CI, Regras de domínio — o título está colado na linha anterior, defeito de formatação); "Catálogo e fornecedores"; "Stack e comandos"; "Contexto gerado".

### 9.10 Dados sensíveis

**No Supply:**

- `pagamentos.dados_bancarios` é `jsonb` **em claro**: nenhuma função do banco cita a coluna, não há gatilho de cifragem, e `authenticated` tem SELECT, INSERT e UPDATE na coluna (`supply.information_schema.column_privileges`). A proteção é só a RLS de `pagamentos` (admin e finance gerenciam; coordinator e buyer leem). No front, a busca acha só leitura (`src/components/pagamentos/PagamentoDetailModal.tsx`) e a trilha de auditoria esconde o valor (`CAMPOS_MASCARADOS` em `src/pages/pagamentos/trilhaFinanceira.ts`); nenhuma escrita em `src/`. É coluna herdada. Atenção: o gatilho `trg_audit_pagamentos` (`audit_pagamento_changes`) copia a linha inteira com `to_jsonb` para as tabelas de auditoria, sem retirar a coluna — o dado bancário vai junto para a trilha.
- Não há `pgsodium`. O `supabase_vault` guarda só segredos de infraestrutura lidos por funções de cron (`vault.decrypted_secrets` em `_invoke_edge_function`, `eventos_segredo_destino`, `ler_segredos_singu`, `ler_segredos_gifts`).
- Credenciais de fornecedor são cifradas **na aplicação**, com AES-GCM e chave em variável de ambiente: colunas `xbz_credentials.portal_user_enc`, `portal_password_enc`, `api_token_enc` (chave `XBZ_ENCRYPTION_KEY`, `_shared/xbz_crypto.ts`), `erp_connections.credentials_encrypted` (`PSV2_ENCRYPTION_KEY`), `punchout_catalogs.shared_secret_encrypted`. Só os nomes foram lidos.

**Regra do ecossistema:**

- Campo sensível **sai da tabela principal** para uma tabela ao lado com RLS própria — o exemplo do manual é `fornecedor_dados_bancarios` (`ECO/anexos/GESTAO-DE-ACESSOS.md` §4.5); na matriz proposta, dados bancários de fornecedor ficam em **NEG** para quem não é do Financeiro (§4.10).
- Chave PIX do fornecedor tem dono: o Singu (DD-43, DD-120); o Finance guarda cópia de leitura (`fornecedor_chaves_pix`) e só paga na chave validada, com espera de 24 h e videochamada gravada na troca (`ECO/anexos/REGRAS-PAGAMENTO-FORNECEDOR.md` A10).
- Não achei regra escrita exigindo cifragem em repouso de dado bancário: **NÃO VERIFICADO**.

**Para o Comex:** não guardar conta bancária de fornecedor (nem SWIFT/IBAN) em tabela de processo. Se o dono decidir guardar, usar tabela separada com RLS restrita e cifragem na aplicação, como o Supply faz com credenciais.

### 9.11 Impactos diretos no desenho do Comex

1. Quase todo contrato da cadeia de compra exige `supply_pedido_compra_id`: sem OC no Supply, o Comex não entra em pagamento, coleta, recebimento nem triagem.
2. O Finance recusa favorecido sem CNPJ de 14 dígitos e origem diferente de `supply`.
3. `contas_pagar` não tem moeda; `pagamento.solicitado` leva `compra.moeda`, mas o tratador soma valores sem câmbio.
4. Telefone estrangeiro não passa no gerador de link do Supply; envio automático a terceiro não existe.
5. Nome `comex` precisa entrar nos enums `origem_sistema` do KIT e em `external_projects` do Zapp.
6. Não há evento para NCM, custo, câmbio, NF de importação, frete internacional nem cadastro de fornecedor: cada um é PR no KIT mais trabalho no sistema dono.
