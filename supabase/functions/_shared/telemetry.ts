/**
 * Envio de erro para o Sentry a partir da borda (E223).
 *
 * Sem `SENTRY_DSN_EDGE`, `enviarSentry` não faz nada e devolve `false`: o
 * ambiente sem a variável não gera requisição nem erro. Com a variável, monta o
 * envelope `store` da API de captura e envia só os quatro campos do contrato,
 * nunca o corpo da requisição nem cabeçalho de autorização.
 */
import { safeTruncate } from "./logLevel.ts";

export interface ContextoDeErro {
  requestId: string;
  functionName: string;
  mensagem: string;
  statusHttp?: number;
  contexto?: Record<string, unknown>;
}

/** Extrai chave pública e host do DSN (`https://chave@host/projeto`). */
export function partesDoDsn(dsn: string): { chave: string; host: string; projeto: string } | null {
  let url: URL;
  try {
    url = new URL(dsn);
  } catch {
    return null;
  }
  const chave = url.username;
  const projeto = url.pathname.replace(/^\//, "");
  if (!chave || !url.hostname || !projeto) return null;
  return { chave, host: url.hostname, projeto };
}

/** Corpo do evento no formato `store` da API de captura do Sentry. */
export function montarEvento(ctx: ContextoDeErro): Record<string, unknown> {
  return {
    event_id: ctx.requestId.replace(/-/g, ""),
    timestamp: new Date().toISOString(),
    platform: "javascript",
    level: "error",
    logger: ctx.functionName,
    message: safeTruncate(ctx.mensagem, 500),
    tags: {
      request_id: ctx.requestId,
      function: ctx.functionName,
      ...(ctx.statusHttp ? { status_http: String(ctx.statusHttp) } : {}),
    },
    ...(ctx.contexto ? { extra: ctx.contexto } : {}),
  };
}

/** Envia o erro; devolve `false` quando não há DSN ou o envio falha. */
export async function enviarSentry(
  ctx: ContextoDeErro,
  env: (nome: string) => string | undefined = Deno.env.get,
  buscar: typeof fetch = fetch,
): Promise<boolean> {
  const dsn = env("SENTRY_DSN_EDGE");
  if (!dsn) return false;

  const partes = partesDoDsn(dsn);
  if (!partes) return false;

  const endpoint = new URL(`https://${partes.host}/api/${partes.projeto}/store/`);
  try {
    const resposta = await buscar(endpoint, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Sentry-Auth":
          `Sentry sentry_version=7, sentry_key=${partes.chave}, sentry_client=promo-comex/1.0`,
      },
      body: JSON.stringify(montarEvento(ctx)),
    });
    return resposta.ok;
  } catch {
    return false;
  }
}
