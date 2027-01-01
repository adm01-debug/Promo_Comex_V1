// Teste de regressao: todo `npm run <script>` citado no README.md e em docs/**/*.md
// precisa existir em package.json. Documento que manda rodar comando inexistente
// quebra quem instala o sistema.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { dirname, join, relative, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";

const raiz = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const pacote = JSON.parse(readFileSync(join(raiz, "package.json"), "utf8"));
const scripts = pacote.scripts ?? {};

/** Arquivos de documentacao: README.md na raiz e todo .md dentro de docs/. */
function documentos(dir = join(raiz, "docs"), achados = []) {
  for (const nome of readdirSync(dir)) {
    const caminho = join(dir, nome);
    if (statSync(caminho).isDirectory()) documentos(caminho, achados);
    else if (nome.endsWith(".md")) achados.push(caminho);
  }
  return achados;
}

/** Nomes de script citados em `npm run <nome>`, de qualquer documento. */
function scriptsCitados(texto) {
  return [...texto.matchAll(/npm run ([a-zA-Z0-9:._-]+)/g)].map((m) => m[1]);
}

const arquivos = [join(raiz, "README.md"), ...documentos()];

describe("comandos citados nos documentos existem em package.json", () => {
  it("README.md e docs/**/*.md nao citam script ausente", () => {
    const faltando = [];
    for (const arquivo of arquivos) {
      const texto = readFileSync(arquivo, "utf8");
      for (const nome of scriptsCitados(texto)) {
        if (!(nome in scripts)) faltando.push(`${relative(raiz, arquivo)}: npm run ${nome}`);
      }
    }
    expect(faltando).toEqual([]);
  });

  it("a varredura encontra os documentos da raiz e de docs/", () => {
    expect(arquivos.length).toBeGreaterThan(1);
    expect(arquivos.some((a) => a.endsWith("operacao/instalacao_local.md"))).toBe(true);
  });
});
