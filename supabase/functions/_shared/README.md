# `_shared` — base de toda função de borda

Módulos comuns das funções de borda do Comex. O contrato de referência é
`plano/contrato/integracoes.md`, seção 1; o molde é `Promo_Supply_V2:supabase/functions/_shared`.
Quando molde e este repositório divergirem, vale o que está aqui.

## Esqueleto de uma função

```ts
import { getAuthUser } from "../_shared/auth.ts";
import { jsonResponse } from "../_shared/http.ts";
import { EdgeLogger } from "../_shared/logger.ts";
import { novoRequestId } from "../_shared/request_id.ts";
import { ehPreflight, preflightResponse } from "../_shared/security.ts";
import { validateBody } from "../_shared/validate.ts";

Deno.serve(async (req) => {
  // 1. CORS e OPTIONS, antes de tudo -- inclusive antes de autenticar.
  if (ehPreflight(req)) return preflightResponse(req);

  // 2. Identificador da requisição (usa `x-request-id` se for UUID válido).
  const requestId = novoRequestId(req);

  // 3. Log com o identificador.
  const log = new EdgeLogger("nome-da-funcao", requestId);

  // 4. Limite de taxa.

  // 5. Autenticação: 401 sem token, 403 com papel errado.
  const usuario = await getAuthUser(req);

  // 6. Validação de entrada com zod: 422 quando recusada.
  const corpo = await validateBody(req, schemaDaEntrada);

  // 7. Trabalho.

  // 8. Resposta com cabeçalhos de CORS, de segurança e `x-request-id`.
  return jsonResponse(req, resultado, 200, requestId);
});
```

Ordem obrigatória, pela razão de cada passo: `OPTIONS` não pode exigir token (o navegador manda o
preflight sem ele); a origem fora da lista recebe a resposta sem `Access-Control-Allow-Origin`; o
log precisa do identificador antes de qualquer falha; autenticação vem antes da validação para
resposta não autenticada não revelar o contrato.

## Regras comuns

- Erro em formato único: `{ code, message, fields?, requestId }`, com o status correto. Validação
  recusada é sempre 422.
- Entrada que grava é idempotente.
- Nenhum segredo em código, log ou resposta. Só `Deno.env.get`.
- Toda chamada de saída passa pelo `http.ts` e grava `integracao_chamada_log`.
- Rotina agendada grava batimento em `cron_heartbeats`.
- `X-Contract-Version` avisa quando o formato de entrada ou de saída mudou.

## Módulos

| Arquivo              | O que faz                                                                         |
| -------------------- | --------------------------------------------------------------------------------- |
| `allowed_origins.ts` | Lista de origens de `ALLOWED_ORIGINS`; sem a variável, só `localhost`. Nunca `*`. |
| `security.ts`        | `buildCorsHeaders`, `preflightResponse`, `ehPreflight`.                           |
| `http.ts`            | `securityHeaders`, `jsonResponse`, `noContentResponse`, `buildResponseHeaders`.   |
| `clients.ts`         | `clienteDoUsuario(req)` respeita a RLS; `clienteDeServico()` só após autenticar.  |
| `autenticacao.ts`    | `getAuthUser`, `requireRole`, `requireAdmin`, `getTenantId`, `verifyCronSecret`.  |
| `dominio_valores.ts` | **Gerado** pela E038 a partir do contrato; não editar à mão.                      |
| `leitor_pagina.ts`   | Leitor de HTML sem dependência externa; respeita `robots.txt` e limites.          |

## Variáveis

| Nome                                | Para quê                                                                    |
| ----------------------------------- | --------------------------------------------------------------------------- |
| `ALLOWED_ORIGINS`                   | Origens autorizadas, separadas por vírgula. Ausente = só localhost.         |
| `CRON_SECRET`                       | Segredo da rotina agendada (`x-cron-secret`). Ausente = recusa tudo.        |
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Injetadas pela plataforma em toda função de borda.                          |
| `SUPABASE_SERVICE_ROLE_KEY`         | Cliente de serviço, só após autenticar. Nunca em log.                       |
| `CRON_SECRET`                       | Segredo da rotina agendada (`x-cron-secret`). Ausente = rotina recusa tudo. |
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Injetadas pela plataforma em toda função de borda.                          |
| `SUPABASE_SERVICE_ROLE_KEY`         | Cliente de serviço. Só depois de autenticar; nunca em log.                  |

## Testes

```bash
deno test --allow-env --allow-read supabase/functions/_shared
```

Os testes de `leitor_pagina` leem as fixtures em `fixtures/` (excluída do `deno fmt`, porque o
formatador reescreveria o HTML capturado dos sites).
