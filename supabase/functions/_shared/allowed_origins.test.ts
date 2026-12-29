/**
 * Origens autorizadas (E221).
 *
 *   deno test --allow-env --allow-read supabase/functions/_shared/allowed_origins.test.ts
 *
 * A variável `ALLOWED_ORIGINS` é trocada por teste; o valor original é devolvido
 * no fim de cada caso.
 */
import { assertEquals } from "jsr:@std/assert@1";
import { normalizarOrigem, origemPermitida, origensPermitidas } from "./allowed_origins.ts";

function comEnv(valor: string | undefined, trabalho: () => void): void {
  const antes = Deno.env.get("ALLOWED_ORIGINS");
  if (valor === undefined) Deno.env.delete("ALLOWED_ORIGINS");
  else Deno.env.set("ALLOWED_ORIGINS", valor);
  try {
    trabalho();
  } finally {
    if (antes === undefined) Deno.env.delete("ALLOWED_ORIGINS");
    else Deno.env.set("ALLOWED_ORIGINS", antes);
  }
}

Deno.test("origem: normaliza caixa espaços e barra final", () => {
  assertEquals(normalizarOrigem("  HTTPS://App.Promo.com.br/  "), "https://app.promo.com.br");
  assertEquals(normalizarOrigem("http://localhost:8080//"), "http://localhost:8080");
});

Deno.test("origem: a lista sai da variável, sem repetição", () => {
  comEnv(" https://a.test/ , https://b.test,https://a.test ", () => {
    assertEquals(origensPermitidas(), ["https://a.test", "https://b.test"]);
  });
});

Deno.test("origem: `*` na variável nunca vira curinga", () => {
  comEnv("*", () => {
    assertEquals(origensPermitidas(), []);
    assertEquals(origemPermitida("https://qualquer.test"), false);
  });
  comEnv("https://a.test,*", () => {
    assertEquals(origensPermitidas(), ["https://a.test"]);
    assertEquals(origemPermitida("*"), false);
  });
});

Deno.test("origem: sem a variável só localhost e 127.0.0.1 passam", () => {
  comEnv(undefined, () => {
    assertEquals(origensPermitidas(), []);
    assertEquals(origemPermitida("http://localhost:5173"), true);
    assertEquals(origemPermitida("http://127.0.0.1:3000"), true);
    assertEquals(origemPermitida("https://app.promo.com.br"), false);
  });
});

Deno.test("origem: origem da lista recebe autorização, origem de fora não", () => {
  comEnv("https://app.promo.com.br", () => {
    assertEquals(origemPermitida("https://app.promo.com.br"), true);
    assertEquals(origemPermitida("https://APP.promo.com.br/"), true);
    assertEquals(origemPermitida("https://app.promo.com.br.evil.test"), false);
    assertEquals(origemPermitida("https://outro.test"), false);
  });
});

Deno.test("origem: ausente ou vazia é recusada", () => {
  comEnv("https://a.test", () => {
    assertEquals(origemPermitida(null), false);
    assertEquals(origemPermitida(undefined), false);
    assertEquals(origemPermitida(""), false);
    assertEquals(origemPermitida("   "), false);
  });
});
