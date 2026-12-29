#!/usr/bin/env node
// Gerador das constantes de domínio (E038).
//
// Lê os blocos `### dominio: <nome>` de plano/contrato/*.md, valida e grava o
// mesmo conteúdo em src/dominio/valores.ts (front) e em
// supabase/functions/_shared/dominio_valores.ts (Deno). O arquivo gerado não
// importa nada, para servir aos dois sem mudança.
//
//   node scripts/gerar-dominios.mjs             grava os dois arquivos
//   node scripts/gerar-dominios.mjs --conferir  não grava; sai com 1 se diferir
//
// Fontes: blocos `### dominio:` de plano/contrato/*.md e a seção 4 de
// plano/contrato/dados_00_convencoes.md.

import { readdirSync, readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const RAIZ = join(dirname(fileURLToPath(import.meta.url)), "..");
export const PASTA_CONTRATO = join(RAIZ, "plano", "contrato");
export const DESTINOS = [
  join(RAIZ, "src", "dominio", "valores.ts"),
  join(RAIZ, "supabase", "functions", "_shared", "dominio_valores.ts"),
];
export const CABECALHO =
  "// Gerado por scripts/gerar-dominios.mjs a partir de plano/contrato. Não editar à mão.";

const NOME_VALIDO = /^[a-z][a-z0-9_]*$/;

/** Erro de contrato: nome do arquivo, domínio e motivo. */
class ErroDeContrato extends Error {
  constructor(arquivo, dominio, motivo) {
    super(`${arquivo}: domínio "${dominio}": ${motivo}`);
    this.name = "ErroDeContrato";
  }
}

/**
 * Lê os domínios de uma pasta de contrato.
 *
 * Percorre os `.md` em ordem de nome. Para cada linha `### dominio: <nome>`, a
 * primeira linha não vazia seguinte é a lista de valores separada por `|`.
 * Devolve `[{ nome, valores, arquivo }]` na ordem do contrato.
 */
export function lerDominios(pasta) {
  const arquivos = readdirSync(pasta)
    .filter((n) => n.endsWith(".md"))
    .sort();
  const dominios = [];
  const vistos = new Map();

  for (const arquivo of arquivos) {
    const linhas = readFileSync(join(pasta, arquivo), "utf8").split(/\r?\n/);
    for (let i = 0; i < linhas.length; i += 1) {
      const achado = /^###\s+dominio:\s*(.+?)\s*$/.exec(linhas[i]);
      if (!achado) continue;

      const nome = achado[1];
      // Legenda, não domínio: `dados_02_referencia.md` documenta a marca CK como
      // `### dominio: CK dom(x)`. Só conta bloco cujo nome é um domínio de verdade.
      if (!NOME_VALIDO.test(nome)) continue;
      if (vistos.has(nome)) {
        throw new ErroDeContrato(
          arquivo,
          nome,
          `definido duas vezes (a primeira em ${vistos.get(nome)})`,
        );
      }
      vistos.set(nome, arquivo);

      let j = i + 1;
      while (j < linhas.length && linhas[j].trim() === "") j += 1;
      if (j >= linhas.length || linhas[j].startsWith("#")) {
        throw new ErroDeContrato(arquivo, nome, "sem linha de valores");
      }

      const valores = linhas[j].split("|").map((v) => v.trim());
      if (valores.some((v) => v === "")) {
        throw new ErroDeContrato(arquivo, nome, "valor vazio na linha de valores");
      }

      const repetidos = new Map();
      for (const valor of valores) {
        if (!NOME_VALIDO.test(valor)) {
          throw new ErroDeContrato(
            arquivo,
            nome,
            `valor "${valor}" fora do formato ^[a-z][a-z0-9_]*$`,
          );
        }
        if (repetidos.has(valor)) {
          throw new ErroDeContrato(arquivo, nome, `valor "${valor}" repetido`);
        }
        repetidos.set(valor, true);
      }

      dominios.push({ nome, valores, arquivo });
    }
  }

  return dominios;
}

const maiusculas = (nome) => nome.toUpperCase();
const pascal = (nome) =>
  nome
    .split("_")
    .map((p) => p.charAt(0).toUpperCase() + p.slice(1))
    .join("");

/**
 * Gera o texto TypeScript a partir dos domínios, na ordem recebida.
 *
 * Saída determinística: mesmo contrato, mesmos bytes.
 */
export function gerarCodigo(dominios) {
  const partes = [
    CABECALHO,
    "//",
    "// Fonte: blocos `### dominio:` de plano/contrato/*.md e a seção 4 de",
    "// plano/contrato/dados_00_convencoes.md. Front e funções de borda importam os",
    "// valores daqui e nunca redigitam uma lista.",
    "",
  ];

  for (const { nome, valores } of dominios) {
    partes.push(`export const ${maiusculas(nome)} = [`);
    for (const valor of valores) partes.push(`  '${valor}',`);
    partes.push("] as const;");
    partes.push("");
    partes.push(`export type ${pascal(nome)} = (typeof ${maiusculas(nome)})[number];`);
    partes.push("");
  }

  partes.push("export const DOMINIOS = {");
  for (const { nome } of dominios) partes.push(`  ${nome}: ${maiusculas(nome)},`);
  partes.push("} as const;");
  partes.push("");
  partes.push("export type NomeDominio = keyof typeof DOMINIOS;");
  partes.push("");
  partes.push("/** O valor pertence ao domínio? */");
  partes.push("export function ehValorDe(dominio: NomeDominio, valor: string): boolean {");
  partes.push("  return (DOMINIOS[dominio] as readonly string[]).includes(valor);");
  partes.push("}");
  partes.push("");

  return partes.join("\n");
}

/** Executa o gerador. Devolve o código de saída do processo. */
export function main(argv = process.argv.slice(2)) {
  const conferir = argv.includes("--conferir");

  let dominios;
  try {
    dominios = lerDominios(PASTA_CONTRATO);
  } catch (erro) {
    console.error(`gerar-dominios: ${erro.message}`);
    return 1;
  }

  const codigo = gerarCodigo(dominios);
  const totalValores = dominios.reduce((soma, d) => soma + d.valores.length, 0);
  let diferencas = 0;

  for (const destino of DESTINOS) {
    if (conferir) {
      let atual = null;
      try {
        atual = readFileSync(destino, "utf8");
      } catch {
        atual = null;
      }
      if (atual !== codigo) {
        console.error(
          `gerar-dominios: ${destino.slice(RAIZ.length + 1)} difere do contrato. ` +
            "Rode `npm run gerar:dominios`.",
        );
        diferencas += 1;
      }
      continue;
    }
    mkdirSync(dirname(destino), { recursive: true });
    writeFileSync(destino, codigo, "utf8");
  }

  if (conferir) return diferencas === 0 ? 0 : 1;

  console.log(`${dominios.length} domínios, ${totalValores} valores`);
  return 0;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  process.exit(main());
}
