/**
 * E223 — `integracao_chamada_log`: sem segredo na URL, erro sem corpo e
 * falha de gravação que não derruba a chamada.
 */
import { assertEquals } from "jsr:@std/assert@1";
import { MAX_ERRO, montarLinha, registrarChamada, urlSemSegredo } from "./integracao_log.ts";

const AGORA = new Date("2026-12-29T12:00:00.000Z");

function base(extra: Partial<Parameters<typeof montarLinha>[0]> = {}) {
  return {
    destino: "singu",
    operacao: "listar_fornecedores",
    metodo: "get",
    url: "https://api.singu.test/fornecedores?pagina=2",
    statusHttp: 200,
    duracaoMs: 123.7,
    tentativa: 1,
    ...extra,
  };
}

Deno.test("urlSemSegredo: remove usuario e senha embutidos", () => {
  const limpa = urlSemSegredo("https://usuario:segredo@api.test/x");
  assertEquals(limpa.includes("usuario"), false);
  assertEquals(limpa.includes("segredo"), false);
  assertEquals(limpa.startsWith("https://api.test/x"), true);
});

Deno.test("urlSemSegredo: mascara parametro de credencial e preserva o resto", () => {
  const limpa = urlSemSegredo(
    "https://api.test/x?api_key=AAA&token=BBB&sig=CCC&pagina=2&busca=brinde",
  );
  assertEquals(limpa.includes("AAA"), false);
  assertEquals(limpa.includes("BBB"), false);
  assertEquals(limpa.includes("CCC"), false);
  assertEquals(limpa.includes("api_key=***"), true);
  assertEquals(limpa.includes("token=***"), true);
  assertEquals(limpa.includes("sig=***"), true);
  assertEquals(limpa.includes("pagina=2"), true);
  assertEquals(limpa.includes("busca=brinde"), true);
});

Deno.test("urlSemSegredo: URL invalida nao leva credencial adiante", () => {
  const limpa = urlSemSegredo("nao-e-url?key=AAA");
  assertEquals(limpa.includes("AAA"), false);
});

Deno.test("montarLinha: grava as onze colunas do contrato", () => {
  const linha = montarLinha(
    base({ erro: "timeout", correlacaoId: "c-1", execucaoId: "e-1" }),
    AGORA,
  );
  assertEquals(Object.keys(linha).sort(), [
    "correlacao_id",
    "destino",
    "duracao_ms",
    "erro",
    "execucao_id",
    "metodo",
    "ocorrido_em",
    "operacao",
    "status_http",
    "tentativa",
    "url_sem_segredo",
  ]);
  assertEquals(linha.metodo, "GET");
  assertEquals(linha.duracao_ms, 124);
  assertEquals(linha.ocorrido_em, AGORA.toISOString());
  assertEquals(linha.tentativa, 1);
});

Deno.test("montarLinha: erro e truncado e corpo nao entra", () => {
  const linha = montarLinha(base({ erro: "x".repeat(900) }), AGORA);
  assertEquals(linha.erro!.length, MAX_ERRO);
  const semErro = montarLinha(base(), AGORA);
  assertEquals(semErro.erro, null);
  assertEquals(semErro.status_http, 200);
});

Deno.test("montarLinha: status ausente vira null", () => {
  const linha = montarLinha(base({ statusHttp: undefined }), AGORA);
  assertEquals(linha.status_http, null);
  assertEquals(linha.erro, null);
});

Deno.test("registrarChamada: falha do gravador nao propaga", async () => {
  const linhas: string[] = [];
  const original = console.error;
  console.error = (m: unknown) => linhas.push(String(m));
  try {
    const ok = await registrarChamada(base(), () => Promise.reject(new Error("banco fora")), AGORA);
    assertEquals(ok, false);
  } finally {
    console.error = original;
  }
  assertEquals(linhas.length, 1);
});

Deno.test("registrarChamada: grava quando o gravador aceita", async () => {
  let recebido: Record<string, unknown> | null = null;
  const ok = await registrarChamada(base(), (linha) => {
    recebido = linha as unknown as Record<string, unknown>;
    return Promise.resolve(true);
  }, AGORA);
  assertEquals(ok, true);
  assertEquals(recebido!.destino, "singu");
});
