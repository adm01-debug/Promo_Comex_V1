#!/usr/bin/env node
// Confere .env.example contra a seção 6 de plano/contrato/integracoes.md.
// Mostra nomes, nunca valores.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const RAIZ = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const CONTRATO = join(RAIZ, "plano", "contrato", "integracoes.md");
const EXEMPLO = join(RAIZ, ".env.example");
const NO_COFRE = ["DADOS_BANCARIOS_CHAVE", "LINK_PUBLICO_PEPPER"];
const VALOR_PERMITIDO = new Set([
  "VITE_APP_NAME",
  "VITE_APP_ENV",
  "VITE_ENABLE_DEBUG",
  "IA_MODELO_TEXTO",
]);

/** Nomes entre crases da seção 6 do contrato, na ordem em que aparecem. */
export function nomesDoContrato(texto) {
  const inicio = texto.indexOf("## 6.");
  if (inicio === -1) throw new Error("seção 6 não encontrada em integracoes.md");
  const secao = texto.slice(inicio);
  const nomes = [];
  for (const m of secao.matchAll(/`([A-Z][A-Z0-9_<>\-]*)`/g)) {
    const nome = m[1];
    if (nome === "VITE_" || nome === "VITE") continue;
    if (!nomes.includes(nome)) nomes.push(nome);
  }
  return nomes;
}

const ehDoCofre = (nome) => NO_COFRE.includes(nome);
const ehPadraoEventos = (nome) => /^PROMO_EVENTOS_<[^>]+>$/.test(nome);

/** Nomes declarados em .env.example, contando também as linhas comentadas. */
export function nomesDoExemplo(texto) {
  const nomes = [];
  for (const linha of texto.split(/\r?\n/)) {
    const m = linha.match(/^\s*#?\s*([A-Z][A-Z0-9_<>\-]*)=/);
    if (m && !nomes.includes(m[1])) nomes.push(m[1]);
  }
  return nomes;
}

/** Pares nome/valor das linhas não comentadas. */
export function valoresDoExemplo(texto) {
  const valores = new Map();
  for (const linha of texto.split(/\r?\n/)) {
    if (/^\s*#/.test(linha)) continue;
    const m = linha.match(/^\s*([A-Z][A-Z0-9_<>\-]*)=(.*)$/);
    if (m) valores.set(m[1], m[2].trim());
  }
  return valores;
}

export function conferir({ contrato, exemplo, arquivo = null, nomeArquivo = "arquivo" }) {
  const esperados = nomesDoContrato(contrato);
  const declarados = nomesDoExemplo(exemplo);
  const problemas = [];

  for (const nome of NO_COFRE) {
    if (declarados.includes(nome))
      problemas.push(`${nome} é segredo do cofre do banco e não pode estar no arquivo`);
  }

  const esperadosSemCofre = esperados.filter((n) => !ehDoCofre(n));
  for (const nome of esperadosSemCofre) {
    if (ehPadraoEventos(nome)) {
      if (!declarados.some((d) => ehPadraoEventos(d)))
        problemas.push(`${nome} não aparece (nem comentado)`);
      continue;
    }
    if (!declarados.includes(nome)) problemas.push(`falta ${nome}`);
  }

  const eventosConcretos = declarados.filter(
    (n) => n.startsWith("PROMO_EVENTOS_") && !ehPadraoEventos(n) && !esperados.includes(n),
  );
  for (const nome of eventosConcretos)
    problemas.push(`sobra ${nome} (nome de destino nasce na E301)`);
  for (const nome of declarados) {
    if (esperados.includes(nome) || ehDoCofre(nome)) continue;
    if (!problemas.some((p) => p.includes(nome))) problemas.push(`sobra ${nome}`);
  }

  const valores = valoresDoExemplo(exemplo);
  for (const [nome, valor] of valores) {
    if (valor !== "" && !VALOR_PERMITIDO.has(nome) && !ehPadraoEventos(nome)) {
      problemas.push(`${nome} não pode ter valor no modelo`);
    }
  }
  if (/supabase\.co/i.test(exemplo.replace(/^.*VITE_SUPABASE_URL=.*$/m, ""))) {
    problemas.push("o modelo não pode citar URL de projeto");
  }

  if (arquivo) {
    const reais = valoresDoExemplo(arquivo);
    const obrigatoriasServidor = [
      "SUPABASE_SERVICE_ROLE_KEY",
      "SUPABASE_DB_URL",
      "ALLOWED_ORIGINS",
      "CRON_SECRET",
      "APP_URL",
    ];
    for (const nome of obrigatoriasServidor) {
      if (!reais.get(nome)) problemas.push(`${nome} sem valor em ${nomeArquivo}`);
    }
    for (const nome of NO_COFRE) {
      if (reais.has(nome)) problemas.push(`${nome} não pode estar em ${nomeArquivo}`);
    }
  }

  // o contador do modelo não inclui as duas do cofre do banco
  const total = esperados.filter((n) => !ehDoCofre(n)).length;
  return { total, problemas };
}

function principal(argv) {
  const i = argv.indexOf("--arquivo");
  const arquivo = i !== -1 ? argv[i + 1] : null;
  const resultado = conferir({
    contrato: readFileSync(CONTRATO, "utf8"),
    exemplo: readFileSync(EXEMPLO, "utf8"),
    arquivo: arquivo ? readFileSync(arquivo, "utf8") : null,
    nomeArquivo: arquivo ?? "arquivo",
  });

  if (resultado.problemas.length > 0) {
    for (const p of resultado.problemas) console.error(`PROBLEMA ${p}`);
    console.error(`${resultado.problemas.length} problema(s)`);
    return 1;
  }
  console.log(`${resultado.total} variáveis conferidas`);
  return 0;
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(fileURLToPath(import.meta.url))) {
  process.exit(principal(process.argv.slice(2)));
}
