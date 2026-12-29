/**
 * E223 — `_shared` de log, requestId e telemetria.
 *
 * Cobre o "pronto quando" da etapa: `LOG_LEVEL` decide a emissão, toda linha é
 * um JSON só, campo sensível chega como `[REDACTED]`, `x-request-id` inválido é
 * trocado por um novo e sem `SENTRY_DSN_EDGE` não há tentativa de envio.
 */
import { assertEquals, assertNotEquals, assertStringIncludes } from "jsr:@std/assert@1";
import { EdgeLogger } from "./logger.ts";
import {
  clampContext,
  normalizeLevel,
  redactContext,
  safeTruncate,
  TRECHOS_SENSIVEIS,
} from "./logLevel.ts";
import { ehUuid, resolveRequestId } from "./request_id.ts";
import { enviarSentry, partesDoDsn } from "./telemetry.ts";

const UUID_VALIDO = "3f2504e0-4f89-41d3-9a0c-0305e82c3301";

function capturar(fn: () => void): string[] {
  const linhas: string[] = [];
  const original = { log: console.log, warn: console.warn, error: console.error };
  console.log = (m: unknown) => linhas.push(String(m));
  console.warn = (m: unknown) => linhas.push(String(m));
  console.error = (m: unknown) => linhas.push(String(m));
  try {
    fn();
  } finally {
    console.log = original.log;
    console.warn = original.warn;
    console.error = original.error;
  }
  return linhas;
}

Deno.test("normalizeLevel: desconhecido cai em info, warning vira warn", () => {
  assertEquals(normalizeLevel(" WARNING "), "warn");
  assertEquals(normalizeLevel("DEBUG"), "debug");
  assertEquals(normalizeLevel("barulhento"), "info");
  assertEquals(normalizeLevel(null), "info");
  assertEquals(normalizeLevel(42), "info");
});

Deno.test("safeTruncate: nao deixa surrogate solto", () => {
  const texto = "ab\u{1F600}cd";
  const cortado = safeTruncate(texto, 3);
  assertEquals(cortado.length <= 3, true);
  assertEquals(cortado, "ab");
});

Deno.test("redactContext: mascara chave sensivel em qualquer profundidade", () => {
  const limpo = redactContext({
    banco: { conta: "12345-6", swift: "BRASBRR", agencia: "0001" },
    lista: [{ token: "abc" }, { valor: 10 }],
    normal: "fica",
  }) as Record<string, unknown>;
  assertEquals((limpo.banco as Record<string, unknown>).conta, "[REDACTED]");
  assertEquals((limpo.banco as Record<string, unknown>).swift, "[REDACTED]");
  assertEquals((limpo.banco as Record<string, unknown>).agencia, "[REDACTED]");
  assertEquals((limpo.lista as Record<string, unknown>[])[0].token, "[REDACTED]");
  assertEquals((limpo.lista as Record<string, unknown>[])[1].valor, 10);
  assertEquals(limpo.normal, "fica");
});

Deno.test("redactContext: todo trecho sensivel do contrato e coberto", () => {
  const campos = ["conta", "swift", "beneficiario", "token", "senha", "secret"];
  for (const campo of campos) {
    const limpo = redactContext({ [campo]: "valor" }) as Record<string, unknown>;
    assertEquals(limpo[campo], "[REDACTED]", campo);
  }
  assertEquals(TRECHOS_SENSIVEIS.includes("beneficiario"), true);
});

Deno.test("clampContext: contexto gigante vira marcador", () => {
  const limpo = clampContext({ corpo: "x".repeat(9000) });
  assertEquals(limpo._dropped, true);
  assertEquals(limpo._reason, "too-large");
});

Deno.test("clampContext: ciclo vira marcador em vez de estourar", () => {
  const ciclo: Record<string, unknown> = {};
  ciclo.eu = ciclo;
  const limpo = clampContext(ciclo) as Record<string, unknown>;
  assertEquals(typeof limpo, "object");
});

Deno.test("logger: LOG_LEVEL debug emite debug; info nao emite debug", () => {
  const comDebug = capturar(() => new EdgeLogger("f", UUID_VALIDO, "debug").debug("detalhe"));
  assertEquals(comDebug.length, 1);
  const semDebug = capturar(() => new EdgeLogger("f", UUID_VALIDO, "info").debug("detalhe"));
  assertEquals(semDebug.length, 0);
});

Deno.test("logger: uma linha por registro, JSON valido com requestId", () => {
  const linhas = capturar(() => new EdgeLogger("fn_x", UUID_VALIDO, "debug").info("oi", { a: 1 }));
  assertEquals(linhas.length, 1);
  assertEquals(linhas[0].includes("\n"), false);
  const obj = JSON.parse(linhas[0]);
  assertEquals(obj.message, "oi");
  assertEquals(obj.level, "info");
  assertEquals(obj.requestId, UUID_VALIDO);
  assertEquals(obj.functionName, "fn_x");
  assertEquals(obj.context.a, 1);
  assertEquals(typeof obj.timestamp, "string");
});

Deno.test("logger: error vai para console.error com nivel error", () => {
  const linhas = capturar(() => new EdgeLogger("fn", UUID_VALIDO, "debug").error("quebrou"));
  const obj = JSON.parse(linhas[0]);
  assertEquals(obj.level, "error");
});

Deno.test("resolveRequestId: UUID do header e mantido", () => {
  const req = new Request("https://x.test", { headers: { "x-request-id": UUID_VALIDO } });
  assertEquals(resolveRequestId(req), UUID_VALIDO);
});

Deno.test("resolveRequestId: header invalido e trocado por UUID novo", () => {
  for (const ruim of ["", "abc", "../../etc/passwd", "3f2504e0-4f89-41d3-9a0c", "x".repeat(300)]) {
    const req = new Request("https://x.test", { headers: { "x-request-id": ruim } });
    const id = resolveRequestId(req);
    assertNotEquals(id, ruim);
    assertEquals(ehUuid(id), true, ruim);
  }
});

Deno.test("resolveRequestId: ausencia de header gera UUID", () => {
  assertEquals(ehUuid(resolveRequestId(new Request("https://x.test"))), true);
});

Deno.test("telemetry: sem SENTRY_DSN_EDGE nao ha envio", async () => {
  let chamou = false;
  const buscar = (() => {
    chamou = true;
    return Promise.resolve(new Response(""));
  }) as unknown as typeof fetch;
  const enviado = await enviarSentry(
    { requestId: UUID_VALIDO, functionName: "f", mensagem: "erro" },
    () => undefined,
    buscar,
  );
  assertEquals(enviado, false);
  assertEquals(chamou, false);
});

Deno.test("telemetry: DSN invalido nao envia", async () => {
  let chamou = false;
  const buscar = (() => {
    chamou = true;
    return Promise.resolve(new Response(""));
  }) as unknown as typeof fetch;
  const enviado = await enviarSentry(
    { requestId: UUID_VALIDO, functionName: "f", mensagem: "erro" },
    () => "nao-e-url",
    buscar,
  );
  assertEquals(enviado, false);
  assertEquals(chamou, false);
});

Deno.test("telemetry: com DSN envia evento store ao host do DSN", async () => {
  let url = "";
  let corpo = "";
  const buscar = ((entrada: string | URL | Request, init?: RequestInit) => {
    url = String(entrada);
    corpo = String(init?.body ?? "");
    return Promise.resolve(new Response("{}", { status: 200 }));
  }) as unknown as typeof fetch;
  const enviado = await enviarSentry(
    { requestId: UUID_VALIDO, functionName: "fn_y", mensagem: "estourou", statusHttp: 500 },
    () => "https://chave123@sentry.test/42",
    buscar,
  );
  assertEquals(enviado, true);
  assertStringIncludes(url, "sentry.test/api/42/store/");
  const evento = JSON.parse(corpo);
  assertEquals(evento.level, "error");
  assertEquals(evento.tags.request_id, UUID_VALIDO);
  assertEquals(evento.tags.status_http, "500");
  assertEquals(evento.logger, "fn_y");
});

Deno.test("partesDoDsn: extrai chave, host e projeto", () => {
  assertEquals(partesDoDsn("https://abc@s.ingest.test/7"), {
    chave: "abc",
    host: "s.ingest.test",
    projeto: "7",
  });
  assertEquals(partesDoDsn("https://s.ingest.test/7"), null);
  assertEquals(partesDoDsn("lixo"), null);
});
