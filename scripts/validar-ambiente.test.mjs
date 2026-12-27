import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { conferir, nomesDoContrato, nomesDoExemplo } from "./validar-ambiente.mjs";

const RAIZ = join(dirname(fileURLToPath(import.meta.url)), "..");
const contrato = readFileSync(join(RAIZ, "plano", "contrato", "integracoes.md"), "utf8");
const exemplo = readFileSync(join(RAIZ, ".env.example"), "utf8");

describe("validar-ambiente", () => {
  it("o modelo do repositório passa, com 48 variáveis", () => {
    const r = conferir({ contrato, exemplo });
    expect(r.problemas).toEqual([]);
    expect(r.total).toBe(48);
  });

  it("conta 7 públicas e 41 de servidor", () => {
    const nomes = nomesDoExemplo(exemplo);
    expect(nomes.filter((n) => n.startsWith("VITE_"))).toHaveLength(7);
    expect(nomes.filter((n) => !n.startsWith("VITE_"))).toHaveLength(41);
  });

  it("DADOS_BANCARIOS_CHAVE no modelo reprova", () => {
    const r = conferir({ contrato, exemplo: exemplo + "\nDADOS_BANCARIOS_CHAVE=x\n" });
    expect(r.problemas.join(" ")).toContain("DADOS_BANCARIOS_CHAVE");
  });

  it("LINK_PUBLICO_PEPPER no modelo reprova", () => {
    const r = conferir({ contrato, exemplo: exemplo + "\nLINK_PUBLICO_PEPPER=x\n" });
    expect(r.problemas.join(" ")).toContain("LINK_PUBLICO_PEPPER");
  });

  it("apagar uma linha reprova citando o nome", () => {
    const sem = exemplo.replace(/^VITE_SENTRY_DSN=.*$/m, "");
    const r = conferir({ contrato, exemplo: sem });
    expect(r.problemas.join(" ")).toContain("VITE_SENTRY_DSN");
  });

  it("nome fora do contrato reprova", () => {
    const r = conferir({ contrato, exemplo: exemplo + "\nINVENTADA=1\n" });
    expect(r.problemas.join(" ")).toContain("INVENTADA");
  });

  it("linha comentada do padrão PROMO_EVENTOS_<DESTINO> conta", () => {
    expect(nomesDoExemplo(exemplo)).toContain("PROMO_EVENTOS_<DESTINO>");
  });

  it("valor real em variável de servidor reprova", () => {
    const comValor = exemplo.replace(/^ZAPP_GRUPO_COMEX=$/m, "ZAPP_GRUPO_COMEX=120363000000");
    const r = conferir({ contrato, exemplo: comValor });
    expect(r.problemas.join(" ")).toContain("ZAPP_GRUPO_COMEX");
  });

  it("as quatro exceções com valor são aceitas", () => {
    const r = conferir({ contrato, exemplo });
    expect(r.problemas).toEqual([]);
  });

  it("nomesDoContrato lê a seção 6 na ordem", () => {
    const nomes = nomesDoContrato(contrato);
    expect(nomes[0]).toBe("VITE_SUPABASE_URL");
    expect(nomes).toContain("SENTRY_DSN_EDGE");
  });
});
