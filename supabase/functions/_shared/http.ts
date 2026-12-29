/**
 * Resposta HTTP padrão de toda função de borda (E221).
 *
 * `jsonResponse` junta CORS, cabeçalhos de segurança, `Content-Type` em UTF-8 e
 * `x-request-id`. `securityHeaders` devolve o conjunto que vai em toda resposta,
 * inclusive erro e `OPTIONS`.
 */
import { buildCorsHeaders } from "./security.ts";

/**
 * Cabeçalhos de segurança do molde (`Promo_Supply_V2:supabase/functions/_shared/http.ts`).
 *
 * `frame-ancestors 'none'` e `X-Frame-Options: DENY` impedem que a função seja
 * embutida em iframe de terceiro; `nosniff` impede o navegador de adivinhar o
 * tipo; `no-store` impede cache de resposta autenticada.
 */
export function securityHeaders(): Record<string, string> {
  return {
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "strict-origin-when-cross-origin",
    "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
    "Strict-Transport-Security": "max-age=31536000; includeSubDomains",
    "Content-Security-Policy": "default-src 'none'; frame-ancestors 'none'; base-uri 'none'",
    "Cache-Control": "no-store",
  };
}

/** Junta os cabeçalhos de CORS e de segurança, com o identificador da requisição. */
export function buildResponseHeaders(
  req: Request,
  status: number,
  requestId?: string,
  permitidas?: string[],
): Record<string, string> {
  const cabecalhos: Record<string, string> = {
    ...buildCorsHeaders(req, permitidas),
    ...securityHeaders(),
  };
  if (requestId) cabecalhos["x-request-id"] = requestId;
  if (status === 429) cabecalhos["Retry-After"] ??= "60";
  return cabecalhos;
}

/**
 * Resposta JSON padrão.
 *
 * O corpo é serializado uma vez; `status` é o código HTTP; `requestId` volta no
 * cabeçalho `x-request-id` para o cliente correlacionar com o log.
 */
export function jsonResponse(
  req: Request,
  corpo: unknown,
  status = 200,
  requestId?: string,
  permitidas?: string[],
): Response {
  const cabecalhos = buildResponseHeaders(req, status, requestId, permitidas);
  cabecalhos["Content-Type"] = "application/json; charset=utf-8";
  return new Response(JSON.stringify(corpo), { status, headers: cabecalhos });
}

/** Resposta sem corpo (204 e 304). */
export function noContentResponse(
  req: Request,
  status = 204,
  requestId?: string,
  permitidas?: string[],
): Response {
  return new Response(null, {
    status,
    headers: buildResponseHeaders(req, status, requestId, permitidas),
  });
}
