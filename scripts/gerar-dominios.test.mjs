// Testes do gerador de constantes de domínio (E038).
import { mkdtempSync, mkdirSync, writeFileSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import {
  CABECALHO,
  DESTINOS,
  PASTA_CONTRATO,
  gerarCodigo,
  lerDominios,
} from "./gerar-dominios.mjs";

/** Pasta de contrato de mentira em diretório temporário. */
function comContrato(arquivos) {
  const pasta = mkdtempSync(join(tmpdir(), "dominios-"));
  for (const [nome, texto] of Object.entries(arquivos)) {
    writeFileSync(join(pasta, nome), texto, "utf8");
  }
  return pasta;
}

describe("lerDominios", () => {
  it("lê domínio simples", () => {
    const pasta = comContrato({ "a.md": "### dominio: tipo_x\nvalor_a | valor_b\n" });
    expect(lerDominios(pasta)).toEqual([
      { nome: "tipo_x", valores: ["valor_a", "valor_b"], arquivo: "a.md" },
    ]);
  });

  it("lê dois arquivos em ordem de nome e ignora bloco que não é domínio", () => {
    const pasta = comContrato({
      "b.md":
        "### dominio: segundo\ndois\n### outro bloco\n### dominio: CK dom(x)\nvalor_a | valor_b\n",
      "a.md": "# Título\n### dominio: primeiro\num | dois\n",
    });
    expect(lerDominios(pasta).map((d) => d.nome)).toEqual(["primeiro", "segundo"]);
  });

  it("recusa valor repetido", () => {
    const pasta = comContrato({ "a.md": "### dominio: tipo_x\nvalor_a | valor_a\n" });
    expect(() => lerDominios(pasta)).toThrow(/valor "valor_a" repetido/);
  });

  it("recusa domínio repetido", () => {
    const pasta = comContrato({
      "a.md": "### dominio: tipo_x\nvalor_a\n",
      "b.md": "### dominio: tipo_x\nvalor_b\n",
    });
    expect(() => lerDominios(pasta)).toThrow(/definido duas vezes/);
  });

  it("recusa valor com maiúscula", () => {
    const pasta = comContrato({ "a.md": "### dominio: tipo_x\nValor_A\n" });
    expect(() => lerDominios(pasta)).toThrow(/fora do formato/);
  });

  it("recusa domínio sem linha de valores", () => {
    const pasta = comContrato({ "a.md": "### dominio: tipo_x\n\n## Próximo\n" });
    expect(() => lerDominios(pasta)).toThrow(/sem linha de valores/);
  });
});

describe("gerarCodigo", () => {
  it("produz const, tipo, mapa e ehValorDe, sem import", () => {
    const codigo = gerarCodigo([{ nome: "tipo_x", valores: ["valor_a", "valor_b"] }]);
    expect(codigo.split("\n")[0]).toBe(CABECALHO);
    expect(codigo).toContain("export const TIPO_X = [");
    expect(codigo).toContain("  'valor_a',");
    expect(codigo).toContain("export type TipoX = (typeof TIPO_X)[number];");
    expect(codigo).toContain("  tipo_x: TIPO_X,");
    expect(codigo).toContain("export type NomeDominio = keyof typeof DOMINIOS;");
    expect(codigo).toContain(
      "export function ehValorDe(dominio: NomeDominio, valor: string): boolean {",
    );
    expect(codigo).not.toMatch(/^import /m);
  });

  it("é determinístico", () => {
    const dominios = lerDominios(PASTA_CONTRATO);
    expect(gerarCodigo(dominios)).toBe(gerarCodigo(lerDominios(PASTA_CONTRATO)));
  });
});

describe("contrato real", () => {
  const dominios = lerDominios(PASTA_CONTRATO);
  const porNome = new Map(dominios.map((d) => [d.nome, d]));

  it("tem 100 domínios em 10 arquivos", () => {
    expect(dominios).toHaveLength(100);
    expect(new Set(dominios.map((d) => d.arquivo)).size).toBe(10);
  });

  it.each([
    ["tipo_atividade", 18],
    ["origem_atividade", 7],
    ["tipo_link_publico", 4],
    ["sistema_externo", 11],
  ])("%s tem %i valores", (nome, total) => {
    expect(porNome.get(nome).valores).toHaveLength(total);
  });

  it("os dois destinos têm o mesmo conteúdo do gerador", () => {
    const codigo = gerarCodigo(dominios);
    for (const destino of DESTINOS) {
      expect(readFileSync(destino, "utf8")).toBe(codigo);
    }
  });
});
