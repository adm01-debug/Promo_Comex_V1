/**
 * Identificador da requisição, para ligar o erro que o usuário vê ao log da
 * função.
 *
 * A regra é a da E223: vale o `x-request-id` recebido **se for um UUID válido**;
 * fora disso, um novo é gerado. O id usado volta no cabeçalho `x-request-id`
 * da resposta e no campo `requestId` do erro.
 */

export const REQUEST_ID_HEADER = "x-request-id";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

/** Verdadeiro só para UUID canônico (com hífen e versão válida). */
export function ehUuid(valor: unknown): valor is string {
  return typeof valor === "string" && UUID.test(valor);
}

/** Id da requisição: o do cabeçalho quando é UUID, senão um novo. */
export function resolveRequestId(req: Request): string {
  const bruto = req.headers.get(REQUEST_ID_HEADER)?.trim() ?? "";
  return ehUuid(bruto) ? bruto : crypto.randomUUID();
}

/** Cabeçalho de eco para a resposta: `{ "x-request-id": <id> }`. */
export function requestIdHeaders(requestId: string): Record<string, string> {
  return { [REQUEST_ID_HEADER]: requestId };
}
