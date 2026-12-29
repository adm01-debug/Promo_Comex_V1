/**
 * Cabeçalhos de segurança e de cors (E221).
 *
 *   deno test --allow-env --allow-read supabase/functions/_shared/security.test.ts
 */
import { assertEquals, assertExists } from "jsr:@std/assert@1";
import {
  buildCorsHeaders,
  CABECALHOS_PERMITIDOS,
  ehPreflight,
  preflightResponse,
} from "./security.ts";
import { buildResponseHeaders, jsonResponse, noContentResponse, securityHeaders } from "./http.ts";

const PERMITIDAS = ["https://app.promo.com.br"];

function pedir(origem?: string, metodo = "POST"): Request {
  const cabecalhos = new Headers();
  if (origem) cabecalhos.set("origin", origem);
  return new Request("https://projeto.functions.supabase.co/funcao", {
    method: metodo,
    headers: cabecalhos,
  });
}

Deno.test("cors: origem da lista recebe o cabeçalho com a própria origem", () => {
  const c = buildCorsHeaders(pedir("https://app.promo.com.br"), PERMITIDAS);
  assertEquals(c["Access-Control-Allow-Origin"], "https://app.promo.com.br");
  assertEquals(c.Vary, "Origin");
});

Deno.test("cors: origem de fora não recebe Access-Control-Allow-Origin, mas leva Vary", () => {
  const c = buildCorsHeaders(pedir("https://invasor.test"), PERMITIDAS);
  assertEquals(c["Access-Control-Allow-Origin"], undefined);
  assertEquals(c.Vary, "Origin");
});

Deno.test("cors: sem lista explícita, só localhost passa", () => {
  assertEquals(
    buildCorsHeaders(pedir("http://localhost:5173"), [])["Access-Control-Allow-Origin"],
    "http://localhost:5173",
  );
  assertEquals(
    buildCorsHeaders(pedir("https://app.promo.com.br"), [])["Access-Control-Allow-Origin"],
    undefined,
  );
});

Deno.test("cors: nunca devolve curinga, nem para origem curinga", () => {
  const c = buildCorsHeaders(pedir("*"), ["*"]);
  assertEquals(c["Access-Control-Allow-Origin"], undefined);
});

Deno.test("cors: x-request-id está entre os cabeçalhos permitidos", () => {
  assertExists(
    CABECALHOS_PERMITIDOS.split(",").map((s) => s.trim()).find((s) => s === "x-request-id"),
  );
});

Deno.test("cors: OPTIONS responde 204 antes de qualquer trabalho", async () => {
  const resposta = preflightResponse(pedir("https://app.promo.com.br", "OPTIONS"), PERMITIDAS);
  assertEquals(resposta.status, 204);
  assertEquals(await resposta.text(), "");
  assertEquals(resposta.headers.get("Access-Control-Allow-Origin"), "https://app.promo.com.br");
  assertEquals(ehPreflight(pedir(undefined, "OPTIONS")), true);
  assertEquals(ehPreflight(pedir(undefined, "POST")), false);
});

Deno.test("segurança: os cabeçalhos do molde vão em sucesso e em erro", () => {
  const esperado = securityHeaders();
  const ok = jsonResponse(pedir("https://app.promo.com.br"), { a: 1 }, 200, "rid-1", PERMITIDAS);
  assertEquals(ok.status, 200);
  assertEquals(ok.headers.get("Content-Type"), "application/json; charset=utf-8");
  assertEquals(ok.headers.get("x-request-id"), "rid-1");
  for (const [nome, valor] of Object.entries(esperado)) {
    assertEquals(ok.headers.get(nome), valor, nome);
  }

  const erro = jsonResponse(
    pedir("https://invasor.test"),
    { code: "erro_interno" },
    500,
    "rid-2",
    PERMITIDAS,
  );
  assertEquals(erro.status, 500);
  for (const [nome, valor] of Object.entries(esperado)) {
    assertEquals(erro.headers.get(nome), valor, `erro ${nome}`);
  }
  assertEquals(erro.headers.get("Access-Control-Allow-Origin"), null);
});

Deno.test("segurança: o preflight também leva os cabeçalhos de segurança", () => {
  const resposta = preflightResponse(pedir("http://localhost:5173", "OPTIONS"), PERMITIDAS);
  assertEquals(resposta.headers.get("X-Content-Type-Options"), "nosniff");
  assertEquals(
    resposta.headers.get("Content-Security-Policy"),
    securityHeaders()["Content-Security-Policy"],
  );
});

Deno.test("segurança: 429 traz Retry-After; 204 não traz corpo", async () => {
  const limitado = jsonResponse(pedir(), { code: "limite_de_taxa" }, 429, "rid", PERMITIDAS);
  assertExists(limitado.headers.get("Retry-After"));
  const vazio = noContentResponse(pedir(), 204, "rid", PERMITIDAS);
  assertEquals(await vazio.text(), "");
});

Deno.test("segurança: cabeçalhos de resposta trazem Vary e não trazem curinga", () => {
  const c = buildResponseHeaders(pedir("https://invasor.test"), 200, "rid", PERMITIDAS);
  assertEquals(c.Vary, "Origin");
  assertEquals(c["Access-Control-Allow-Origin"], undefined);
});
