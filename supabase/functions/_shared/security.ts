/**
 * Cabeçalhos de CORS e de segurança de toda função de borda (E221).
 *
 * `buildCorsHeaders` devolve o `Access-Control-Allow-Origin` só quando a origem
 * está na lista (ver `allowed_origins.ts`) e sempre acompanha `Vary: Origin`,
 * para o cache não servir a resposta de um site a outro.
 */
import { origemPermitida } from "./allowed_origins.ts";
import { securityHeaders } from "./http.ts";

/** Cabeçalhos que o cliente do front pode mandar. `x-request-id` é obrigatório aqui. */
export const CABECALHOS_PERMITIDOS = [
  "authorization",
  "apikey",
  "content-type",
  "x-client-info",
  "x-request-id",
  "x-cron-secret",
  "x-webhook-signature",
  "x-idempotency-key",
  "x-contract-version",
].join(", ");

export const CABECALHOS_EXPOSTOS = "x-request-id, x-contract-version, retry-after";

/** Tempo, em segundos, que o navegador pode guardar o resultado do preflight. */
const MAX_AGE_SEGUNDOS = "600";

/**
 * Cabeçalhos de CORS para a requisição.
 *
 * Origem fora da lista não recebe `Access-Control-Allow-Origin`; a resposta leva
 * `Vary: Origin` de todo jeito, para o cache separar as origens.
 */
export function buildCorsHeaders(
  req: Request,
  permitidas?: string[],
): Record<string, string> {
  const origem = req.headers.get("origin");
  const cabecalhos: Record<string, string> = {
    Vary: "Origin",
    "Access-Control-Allow-Methods": "GET, POST, PUT, PATCH, DELETE, OPTIONS",
    "Access-Control-Allow-Headers": CABECALHOS_PERMITIDOS,
    "Access-Control-Expose-Headers": CABECALHOS_EXPOSTOS,
    "Access-Control-Max-Age": MAX_AGE_SEGUNDOS,
  };
  if (origemPermitida(origem, permitidas)) {
    cabecalhos["Access-Control-Allow-Origin"] = origem as string;
    cabecalhos["Access-Control-Allow-Credentials"] = "true";
  }
  return cabecalhos;
}

/** Resposta ao `OPTIONS`, montada antes de autenticar e de qualquer trabalho. */
export function preflightResponse(
  req: Request,
  permitidas?: string[],
): Response {
  return new Response(null, {
    status: 204,
    headers: { ...buildCorsHeaders(req, permitidas), ...securityHeaders() },
  });
}

/** É a requisição um preflight `OPTIONS`? */
export function ehPreflight(req: Request): boolean {
  return req.method === "OPTIONS";
}
