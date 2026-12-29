#!/usr/bin/env node
/**
 * gerar-tipos â€” grava `src/integrations/supabase/types.ts` a partir do banco
 * local (E031). Modos:
 *   npm run gerar:tipos                gera e sobrescreve o arquivo
 *   npm run gerar:tipos -- --conferir gera em memoria e sai 1 se o arquivo
 *                                      em disco estiver diferente (job "Banco")
 *
 * Sem servidor no ar (ex.: build de front sem Docker) ele avisa e sai 0: nao
 * inventa tipo nem apaga o arquivo commitado.
 */
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

export const DESTINO = "src/integrations/supabase/types.ts";
const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

/** Le a porta do banco local do `supabase/config.toml`. */
export function portaLocal(configToml = "supabase/config.toml") {
  const texto = fs.readFileSync(path.resolve(RAIZ, configToml), "utf8");
  const bloco = texto.split(/^\[/m).find((b) => b.startsWith("db]"));
  const achado = /^\s*port\s*=\s*(\d+)/m.exec(bloco ?? "");
  return achado ? Number(achado[1]) : 54322;
}

/** Gera os tipos no stdout da CLI do Supabase. */
export function gerarTipos({ porta } = {}) {
  return execFileSync(
    "npx",
    [
      "--no-install",
      "supabase",
      "gen",
      "types",
      "typescript",
      "--db-url",
      `postgresql://postgres:postgres@127.0.0.1:${porta ?? portaLocal()}/postgres`,
    ],
    { cwd: RAIZ, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], maxBuffer: 64 * 1024 * 1024 },
  );
}

/** SÃ³ compara conteudo util: a CLI muda espaco em volta sem mudar o tipo. */
export function normalizar(texto) {
  return (
    texto
      .replace(/\r\n/g, "\n")
      .replace(/[ \t]+$/gm, "")
      .trimEnd() + "\n"
  );
}

if (process.argv[1] && fileURLToPath(import.meta.url) === path.resolve(process.argv[1])) {
  let tipos;
  try {
    tipos = normalizar(gerarTipos());
  } catch (erro) {
    const detalhe = `${erro.stderr ?? ""}`.trim().split("\n").slice(-1)[0] ?? "";
    console.log(
      `gerar-tipos: banco local indisponivel, nada a conferir${detalhe ? ` (${detalhe})` : ""}`,
    );
    process.exit(0);
  }
  const destino = path.resolve(RAIZ, DESTINO);
  const conferir = process.argv.includes("--conferir");
  const atual = fs.existsSync(destino) ? normalizar(fs.readFileSync(destino, "utf8")) : null;
  if (conferir) {
    if (atual !== tipos) {
      console.error(
        `gerar-tipos: ${DESTINO} desatualizado â€” rode "npm run gerar:tipos" e commite`,
      );
      process.exit(1);
    }
    console.log(`gerar-tipos: ${DESTINO} confere`);
    process.exit(0);
  }
  fs.mkdirSync(path.dirname(destino), { recursive: true });
  fs.writeFileSync(destino, tipos);
  console.log(`gerar-tipos: ${DESTINO} gravado (${tipos.split("\n").length} linhas)`);
}
