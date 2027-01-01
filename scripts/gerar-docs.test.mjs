// Testes do gerador de documentos em docs/agentes/ (E479).
import { existsSync, mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, describe, expect, it } from "vitest";
import { DESTINO_MAPA, GERADORES, gerar, principal, renderizarMapa, RAIZ } from "./gerar-docs.mjs";

const temporarias = [];
afterEach(() => {
  while (temporarias.length) rmSync(temporarias.pop(), { recursive: true, force: true });
});

/** Repositorio de mentira com pastas e arquivos para o mapa. */
function repoDeMentira(
  arquivos = ["src/app.ts", "src/features/a/index.tsx", "docs/x.md", "README.md"],
) {
  const raiz = mkdtempSync(join(tmpdir(), "docs-"));
  temporarias.push(raiz);
  for (const caminho of arquivos) {
    const arquivo = join(raiz, ...caminho.split("/"));
    mkdirSync(join(arquivo, ".."), { recursive: true });
    writeFileSync(arquivo, "x", "utf8");
  }
  return raiz;
}

const silencioso = { avisar: () => {} };

describe("mapa-repo", () => {
  it("lista pastas ordenadas, com o que tem e quantos arquivos ha dentro", () => {
    const raiz = repoDeMentira([
      "z/1.txt",
      "src/app.ts",
      "src/features/a/index.tsx",
      "src/Raiz.md",
    ]);
    const { texto, avisos } = renderizarMapa(raiz, { profundidade: 2 });
    const pastas = texto.split("## Pastas")[1].trim().split("\n").slice(2);
    expect(pastas.map((l) => l.split("|")[1].trim())).toEqual([
      "`src/`",
      "`src/features/`",
      "`z/`",
    ]);
    expect(pastas[0]).toContain("| 3 |");
    expect(pastas[1]).toContain("| 1 |");
    // pasta sem descricao e avisada, nunca escondida
    expect(avisos).toContain("z");
  });

  it("ignora pastas locais da CLI do Supabase (.branches e .temp)", () => {
    const raiz = repoDeMentira([
      "supabase/config.toml",
      "supabase/.temp/x",
      "supabase/.branches/y",
      "README.md",
    ]);
    const texto = renderizarMapa(raiz).texto;
    expect(texto).toMatch(/\| `supabase\/` \|.*\| 1 \|/);
    expect(texto).not.toMatch(/\.temp|supabase\/\.branches/);
  });

  it("nao conta a si mesmo: docs/agentes fica fora do mapa", () => {
    const raiz = repoDeMentira(["docs/x.md", "src/app.ts", "README.md"]);
    const antes = renderizarMapa(raiz, { profundidade: 2 }).texto;
    expect(antes).not.toContain("docs/agentes");
    gerar("mapa-repo", { raiz, ...silencioso, avisar: () => {} });
    expect(existsSync(join(raiz, ...DESTINO_MAPA.split("/")))).toBe(true);
    const depois = renderizarMapa(raiz, { profundidade: 2 }).texto;
    expect(depois).toBe(antes);
  });

  it("ignora node_modules, dist, coverage e tsbuildinfo", () => {
    const raiz = repoDeMentira([
      "node_modules/pkg/a.js",
      "dist/a.js",
      "coverage/a.json",
      "src/app.ts",
      "tsconfig.node.tsbuildinfo",
      "README.md",
    ]);
    const { texto } = renderizarMapa(raiz, { profundidade: 1 });
    expect(texto).not.toMatch(/node_modules|dist\/|coverage\/|tsbuildinfo/);
    expect(texto).toContain("| `src/` |");
  });

  it("a saida e a mesma sempre e nao tem data", () => {
    const raiz = repoDeMentira();
    const a = renderizarMapa(raiz, { profundidade: 2 }).texto;
    const b = renderizarMapa(raiz, { profundidade: 2 }).texto;
    expect(a).toBe(b);
    expect(a).not.toMatch(/\d{4}-\d{2}-\d{2}/);
    expect(a).not.toMatch(/gerado em/i);
  });

  it("todo subcomando tem destino dentro de docs/agentes e declara o texto", () => {
    expect(Object.keys(GERADORES)).toContain("mapa-repo");
    expect(DESTINO_MAPA).toBe(join("docs", "agentes", "mapa-repo.md"));
    const r = GERADORES["mapa-repo"](repoDeMentira());
    expect(r.destino).toBe(DESTINO_MAPA);
    expect(r.texto.startsWith("# Mapa do repositorio")).toBe(true);
  });
});

describe("gerar e --conferir", () => {
  it("grava o arquivo e a conferencia sai 0 logo em seguida", () => {
    const raiz = repoDeMentira();
    expect(gerar("mapa-repo", { raiz, avisar: () => {} })).toBe(0);
    const arquivo = join(raiz, ...DESTINO_MAPA.split("/"));
    expect(existsSync(arquivo)).toBe(true);
    expect(readFileSync(arquivo, "utf8")).toContain("## Pastas");
    expect(gerar("mapa-repo", { raiz, conferir: true, ...silencioso })).toBe(0);
  });

  it("--conferir sai 1 quando o arquivo nao existe ou quando a pasta muda", () => {
    const raiz = repoDeMentira();
    expect(gerar("mapa-repo", { raiz, conferir: true, ...silencioso })).toBe(1);
    expect(gerar("mapa-repo", { raiz, ...silencioso })).toBe(0);
    mkdirSync(join(raiz, "src", "features", "nova"), { recursive: true });
    writeFileSync(join(raiz, "src", "features", "nova", "x.ts"), "x", "utf8");
    expect(gerar("mapa-repo", { raiz, conferir: true, ...silencioso })).toBe(1);
  });

  it("--conferir nao grava nem altera o arquivo", () => {
    const raiz = repoDeMentira();
    gerar("mapa-repo", { raiz, ...silencioso });
    const arquivo = join(raiz, ...DESTINO_MAPA.split("/"));
    writeFileSync(arquivo, "conteudo velho", "utf8");
    expect(gerar("mapa-repo", { raiz, conferir: true, ...silencioso })).toBe(1);
    expect(readFileSync(arquivo, "utf8")).toBe("conteudo velho");
  });

  it("subcomando desconhecido sai 2", () => {
    const raiz = repoDeMentira();
    expect(gerar("nao-existe", { raiz, ...silencioso })).toBe(2);
  });

  it("sem subcomando roda todos; depois de gerar, o mapa do repo confere", () => {
    const raiz = repoDeMentira();
    expect(principal([], { raiz, ...silencioso })).toBe(0);
    expect(principal(["--conferir"], { raiz, ...silencioso })).toBe(0);
    // o documento gravado no repositorio esta em dia (prova real)
    expect(principal(["--conferir"], { raiz: RAIZ, ...silencioso })).toBe(0);
  });
});
