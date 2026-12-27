#!/usr/bin/env node
// Lista o que o contrato pede e o código ainda não tem. Só leitura.
import { readFileSync, readdirSync, existsSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const TIPOS = ["tabela", "visao", "funcao", "borda", "tela"];
const RAIZ_PADRAO = resolve(dirname(fileURLToPath(import.meta.url)), "..");

/** Lê os blocos `### <tipo>: <nome>` de plano/contrato/*.md. */
export function lerContrato(pasta) {
  const itens = [];
  for (const arquivo of readdirSync(pasta)
    .filter((f) => f.endsWith(".md"))
    .sort()) {
    const texto = readFileSync(join(pasta, arquivo), "utf8");
    for (const m of texto.matchAll(/^### (tabela|visao|funcao|borda|tela): (\S+)/gm)) {
      const tipo = m[1];
      let nome = m[2];
      if (tipo === "funcao") nome = nome.split("(")[0];
      itens.push({ tipo, nome, arquivo });
    }
  }
  return itens;
}

const normalizar = (s) => s.replace(/"/g, "").trim().toLowerCase();

function existeTabela(nome, migracoes) {
  const alvo = normalizar(nome);
  for (const sql of migracoes) {
    for (const m of sql.matchAll(
      /create\s+table\s+(?:if\s+not\s+exists\s+)?(?:public\.)?"?([A-Za-z0-9_]+)"?/gi,
    )) {
      if (normalizar(m[1]) === alvo) return true;
    }
  }
  return false;
}

function existeVisao(nome, migracoes) {
  const alvo = normalizar(nome);
  for (const sql of migracoes) {
    for (const m of sql.matchAll(
      /create\s+(?:or\s+replace\s+)?(?:materialized\s+)?view\s+(?:public\.)?"?([A-Za-z0-9_]+)"?/gi,
    )) {
      if (normalizar(m[1]) === alvo) return true;
    }
  }
  return false;
}

function existeFuncao(nome, migracoes) {
  const alvo = normalizar(nome);
  for (const sql of migracoes) {
    for (const m of sql.matchAll(
      /create\s+(?:or\s+replace\s+)?function\s+(?:public\.)?"?([A-Za-z0-9_]+)"?\s*\(/gi,
    )) {
      if (normalizar(m[1]) === alvo) return true;
    }
  }
  return false;
}

function existeBorda(nome, raiz) {
  return existsSync(join(raiz, "supabase", "functions", nome, "index.ts"));
}

/** Compara rotas por segmento inteiro: /processos não casa com /processos/lista. */
function existeTela(rota, raiz) {
  const pasta = join(raiz, "src", "routes");
  if (!existsSync(pasta)) return false;
  const arquivos = [];
  const visitar = (dir) => {
    for (const entrada of readdirSync(dir, { withFileTypes: true })) {
      const caminho = join(dir, entrada.name);
      if (entrada.isDirectory()) visitar(caminho);
      else if (/\.(tsx?|jsx?)$/.test(entrada.name)) arquivos.push(caminho);
    }
  };
  visitar(pasta);
  const alvo = rota.replace(/\/+$/, "");
  for (const arquivo of arquivos) {
    const texto = readFileSync(arquivo, "utf8");
    for (const m of texto.matchAll(/["'`](\/[^"'`\s]*)["'`]/g)) {
      if (m[1].replace(/\/+$/, "") === alvo) return true;
    }
  }
  return false;
}

/** Decide item a item o que já existe. Devolve os pendentes. */
export function compararComCodigo(itens, raiz) {
  const pastaMigracoes = join(raiz, "supabase", "migrations");
  const migracoes = existsSync(pastaMigracoes)
    ? readdirSync(pastaMigracoes)
        .filter((f) => f.endsWith(".sql"))
        .sort()
        .map((f) => readFileSync(join(pastaMigracoes, f), "utf8"))
    : [];

  const decidir = {
    tabela: (n) => existeTabela(n, migracoes),
    visao: (n) => existeVisao(n, migracoes),
    funcao: (n) => existeFuncao(n, migracoes),
    borda: (n) => existeBorda(n, raiz),
    tela: (n) => existeTela(n, raiz),
  };

  return itens.map((item) => ({ ...item, pronto: decidir[item.tipo](item.nome) }));
}

function principal(argv) {
  const raiz = RAIZ_PADRAO;
  const tipo = (argv.find((a) => a.startsWith("--tipo=")) ?? "").split("=")[1] ?? null;
  const todos = lerContrato(join(raiz, "plano", "contrato"));
  const filtrados = tipo ? todos.filter((i) => i.tipo === tipo) : todos;
  const resultado = compararComCodigo(filtrados, raiz);

  const resumos = TIPOS.filter((t) => !tipo || t === tipo).map((t) => {
    const doTipo = resultado.filter((i) => i.tipo === t);
    return { tipo: t, prontas: doTipo.filter((i) => i.pronto).length, total: doTipo.length };
  });

  if (argv.includes("--json")) {
    console.log(
      JSON.stringify({ resumos, pendentes: resultado.filter((i) => !i.pronto) }, null, 2),
    );
  } else {
    for (const r of resumos) console.log(`${r.tipo}: ${r.prontas} de ${r.total} prontas`);
    const pendentes = resultado
      .filter((i) => !i.pronto)
      .sort((a, b) => a.tipo.localeCompare(b.tipo) || a.nome.localeCompare(b.nome));
    for (const p of pendentes) console.log(`PENDENTE ${p.tipo} ${p.nome} (${p.arquivo})`);
  }

  return argv.includes("--estrito") && resultado.some((i) => !i.pronto) ? 1 : 0;
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(fileURLToPath(import.meta.url))) {
  process.exit(principal(process.argv.slice(2)));
}
