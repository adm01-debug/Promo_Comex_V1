#!/usr/bin/env node
// Gera os documentos marcados em docs/agentes/ a partir do proprio repositorio.
//
// Subcomandos:
//   mapa-repo   docs/agentes/mapa-repo.md -- pastas, o que ha em cada uma e quantos arquivos
//
// Sem subcomando, roda todos (o mesmo que `npm run docs:gerar`).
// `--conferir` nao grava: gera em memoria e sai com 1 se o arquivo gravado diferir (ou nao existir).
// A saida e sempre ordenada e SEM DATA: o mesmo repositorio gera sempre o mesmo texto.
import { existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

export const RAIZ = resolve(dirname(fileURLToPath(import.meta.url)), "..");
export const DESTINO_MAPA = join("docs", "agentes", "mapa-repo.md");

// Pastas que nao entram no mapa: artefatos de instalacao, build, cobertura e ferramentas locais.
export const IGNORADAS = new Set([
  ".git",
  "node_modules",
  "dist",
  "coverage",
  ".vite",
  "playwright-report",
  "test-results",
  ".impeccable",
  ".worktrees",
  // Criadas pela CLI do Supabase (`db start`, `test db`): estao no .gitignore e nao sao do repo.
  ".branches",
  ".temp",
]);

// Arquivos gerados em tempo de execucao do TypeScript (`tsc -b`) e similares, fora do git.
const ARQUIVOS_IGNORADOS = [/^tsconfig\..*\.tsbuildinfo$/];

// O que ha em cada pasta: mapa explícito (as principais) e regras por prefixo para os restantes.
// A lista de pastas e conferida contra o disco: pasta sem descricao vira `(descrever)` no documento
// e o gerador avisa no stderr (nao reprova sozinho).
export const DESCRICAO = {
  ".github": "Workflows do GitHub Actions",
  ".github/workflows": "Integracao continua (plano, front, borda, banco)",
  dados: "Bases de dados de referencia e listas usadas pelo contrato",
  docs: "Documentacao do projeto",
  "docs/agentes": "Guia para agentes de IA (este conjunto)",
  "docs/arquitetura": "Visao, modulos e arquitetura",
  "docs/banco": "Padrao de migracao, testes de banco, matriz de permissoes, dado sensivel",
  "docs/funcoes": "Referencia das funcoes de banco e borda",
  "docs/integracoes": "Integracoes do ecossistema (kit promo-tarefas, Bitrix24)",
  "docs/operacao": "Operacao: cofre de segredos, projeto Supabase, runbook",
  "docs/usuario": "Manual do usuario",
  packages: "Pacotes independentes do front",
  "packages/motor-custo": "Motor de custo puro (TypeScript + decimal.js, sem banco e sem rede)",
  "packages/motor-custo/casos": "Casos de referencia do motor",
  "packages/motor-custo/src": "Codigo-fonte do motor",
  pesquisa: "Pesquisa das fontes externas que sustentam aliquotas, APIs e regras",
  plano: "Roteiro de implementacao, etapas, contrato e ferramentas de validacao",
  "plano/etapas": "Etapas por fase (F01..F29)",
  "plano/contrato": "Contrato de dados, regras, permissoes, integracoes e codigos de erro",
  "plano/ferramentas": "Ferramentas de validacao do plano e do contrato",
  scripts: "Geradores, verificadores e testes dos scripts",
  "supabase/migrations": "Migracoes SQL (ordem de aplicacao pelo carimbo do nome)",
  "supabase/rollbacks": "Reversao de cada migracao",
  "supabase/tests": "Testes pgTAP",
  "supabase/functions": "Funcoes de borda (Deno): kit promo-tarefas e integracoes",
  "supabase/functions/_shared": "Codigo compartilhado das funcoes de borda",
  "supabase/functions/tests": "Testes das funcoes de borda",
  "supabase/promo-tarefas": "Modelos do kit promo-tarefas (nao editar)",
  "supabase/provas": "Provas SQL de que as migracoes funcionam",
  "supabase/seeds": "Dados iniciais de desenvolvimento",
  "supabase/templates": "Modelos de e-mail do Supabase Auth",
  supabase: "Banco, funcoes de borda e modelos do Supabase",
  "supabase/seeds/dev": "Dados iniciais para desenvolvimento local",
  src: "Front (Vite + React + TypeScript)",
  "src/components": "Componentes compartilhados (UI e estados)",
  "src/components/estado": "Estados de tela (carregando, vazio, erro)",
  "src/components/ui": "Componentes de interface reutilizaveis",
  "src/dominio": "Valores de dominio gerados (nao editar a mao)",
  "src/features": "Modulos de funcionalidade",
  "src/features/acesso": "Entrar, sessao e permissoes do usuario",
  "src/features/layout": "Estrutura de tela (menu, cabecalho)",
  "src/features/tarefas": "Integracao com o kit promo-tarefas",
  "src/integrations": "Integracoes do front",
  "src/integrations/supabase": "Cliente do Supabase e tipos gerados do banco",
  "src/lib": "Utilitarios do front",
  "src/lib/consultas": "Consultas compartilhadas",
  "src/lib/supabase": "Cliente Supabase configurado",
  "src/locales": "Textos por idioma",
  "src/locales/pt": "Textos em portugues",
  "src/pages": "Telas do sistema (a rota fica em src/routes)",
  "src/routes": "Mapa de rotas",
  "src/stores": "Estado global (Zustand)",
  "src/test": "Utilitarios de teste",
  "src/vendor": "Codigo de terceiros copiado para o repositorio",
  "src/vendor/promo-tarefas": "Copia instalada do kit promo-tarefas (nao editar)",
};

// Pastas que sao o proprio destino dos documentos gerados: nao entram no mapa, senao o
// documento contaria a si mesmo e mudaria de texto a cada gravacao.
const PASTAS_GERADAS = new Set(["docs/agentes"]);

export function ehIgnorada(nome, relativo = "") {
  return IGNORADAS.has(nome) || PASTAS_GERADAS.has(`${relativo}/${nome}`.replace(/^\//, ""));
}

/** Conta arquivos e subpastas de uma pasta, sem entrar nas ignoradas. */
export function contar(caminho, relativo = "") {
  let arquivos = 0;
  let pastas = 0;
  for (const nome of readdirSync(caminho).sort()) {
    if (ehIgnorada(nome, relativo)) continue;
    const filho = join(caminho, nome);
    const info = statSync(filho);
    if (info.isDirectory()) {
      pastas += 1;
      const r = contar(filho, `${relativo}/${nome}`.replace(/^\//, ""));
      arquivos += r.arquivos;
      pastas += r.pastas;
    } else if (info.isFile()) {
      arquivos += 1;
    }
  }
  return { arquivos, pastas };
}

/** Lista de pastas (relativas, com `/`, ordenadas) ate `profundidade` niveis. */
export function listarPastas(raiz = RAIZ, profundidade = 3, atual = "", saida = []) {
  const caminho = atual ? join(raiz, atual) : raiz;
  if (!existsSync(caminho)) return saida;
  for (const nome of readdirSync(caminho).sort()) {
    if (ehIgnorada(nome, atual)) continue;
    const filho = join(caminho, nome);
    if (!statSync(filho).isDirectory()) continue;
    const relativo = atual ? `${atual}/${nome}` : nome;
    saida.push(relativo);
    if (relativo.split("/").length < profundidade)
      listarPastas(raiz, profundidade, relativo, saida);
  }
  return saida;
}

/** Arquivos da raiz do repositorio (nome simples, ordenados), sem as pastas. */
export function arquivosDaRaiz(raiz = RAIZ) {
  return readdirSync(raiz)
    .filter(
      (nome) =>
        !ehIgnorada(nome) &&
        !ARQUIVOS_IGNORADOS.some((padrao) => padrao.test(nome)) &&
        statSync(join(raiz, nome)).isFile(),
    )
    .sort();
}

/**
 * Monta o texto de docs/agentes/mapa-repo.md. Sem data: saida deterministica.
 * `ignorarPasta` tira do mapa a propria pasta gerada (docs/agentes), para que o documento nao
 * conte a si mesmo e o mesmo repositorio gere sempre o mesmo texto antes e depois de gravar.
 */
export function renderizarMapa(raiz = RAIZ, { profundidade = 4 } = {}) {
  const linhas = [];
  linhas.push("# Mapa do repositorio");
  linhas.push("");
  linhas.push("Gerado por `npm run docs:gerar` (subcomando `mapa-repo`). Nao edite a mao:");
  linhas.push("`npm run docs:ci` confere sem gravar e reprova quando este arquivo difere.");
  linhas.push(
    "A contagem de arquivos inclui tudo o que ha dentro da pasta, inclusive nas subpastas.",
  );
  linhas.push("");
  linhas.push("## Arquivos da raiz");
  linhas.push("");
  linhas.push("| arquivo |");
  linhas.push("| --- |");
  for (const nome of arquivosDaRaiz(raiz)) linhas.push(`| ${nome} |`);
  linhas.push("");
  linhas.push("## Pastas");
  linhas.push("");
  linhas.push("| pasta | o que tem | arquivos |");
  linhas.push("| --- | --- | --- |");
  const pastas = listarPastas(raiz, profundidade);
  const avisos = [];
  for (const pasta of pastas) {
    const caminho = join(raiz, ...pasta.split("/"));
    const { arquivos } = contar(caminho, pasta);
    let descricao = DESCRICAO[pasta];
    if (!descricao) {
      const prefixo = Object.keys(DESCRICAO)
        .filter((chave) => `${pasta}/`.startsWith(`${chave}/`) && chave !== pasta)
        .sort((a, b) => b.length - a.length)[0];
      descricao = prefixo ? `${DESCRICAO[prefixo].replace(/^./, (c) => c.toLowerCase())}` : null;
    }
    if (!descricao) {
      avisos.push(pasta);
      descricao = "(descrever)";
    }
    linhas.push(`| \`${pasta}/\` | ${descricao} | ${arquivos} |`);
  }
  linhas.push("");
  return { texto: linhas.join("\n"), avisos };
}

export const GERADORES = {
  "mapa-repo": (raiz) => ({ destino: DESTINO_MAPA, ...renderizarMapa(raiz) }),
};

/** Gera um subcomando: grava ou, com `conferir`, compara. Devolve 0 (ok), 1 (diferente) ou 2 (erro). */
export function gerar(
  subcomando,
  { raiz = RAIZ, conferir = false, avisar = (m) => process.stderr.write(`${m}\n`) } = {},
) {
  const gerador = GERADORES[subcomando];
  if (!gerador) {
    avisar(`subcomando desconhecido: ${subcomando} (use: ${Object.keys(GERADORES).join(", ")})`);
    return 2;
  }
  const { destino, texto, avisos } = gerador(raiz);
  // So avisa pasta que nao deveria existir: a gerada dentro do proprio destino nao e pasta do repo.
  for (const pasta of avisos) {
    const gerada = destino
      .replace(/\\/g, "/")
      .replace(/\/[^/]+$/, "")
      .split("/");
    if (!gerada.includes(pasta)) avisar(`aviso: pasta sem descricao no mapa: ${pasta}`);
  }
  const arquivo = join(raiz, ...destino.split("/"));
  // O arquivo gravado termina com a quebra de linha do ultimo item da tabela: o texto gerado nao
  // precisa de outra, e a conferencia compara exatamente o que a gravacao escreve.
  const esperado = texto.endsWith("\n") ? texto : `${texto}\n`;
  if (conferir) {
    const atual = existsSync(arquivo) ? readFileSync(arquivo, "utf8") : null;
    if (atual === esperado) {
      avisar(`conferido: ${destino.replace(/\\/g, "/")}`);
      return 0;
    }
    avisar(`${destino.replace(/\\/g, "/")} difere do gerado. Rode \`npm run docs:gerar\`.`);
    if (atual !== null) {
      const a = atual.split("\n");
      const e = esperado.split("\n");
      const total = Math.max(a.length, e.length);
      let mostradas = 0;
      for (let i = 0; i < total && mostradas < 8; i++) {
        if (a[i] !== e[i]) {
          avisar(
            `linha ${i + 1}: atual=${JSON.stringify(a[i] ?? "<sem linha>")} esperado=${JSON.stringify(e[i] ?? "<sem linha>")}`,
          );
          mostradas++;
        }
      }
    } else {
      avisar("arquivo ainda nao existe");
    }
    return 1;
  }
  mkdirSync(dirname(arquivo), { recursive: true });
  writeFileSync(arquivo, esperado, "utf8");
  avisar(`gravado: ${destino.replace(/\\/g, "/")}`);
  return 0;
}

export function principal(argv = process.argv.slice(2), opcoes = {}) {
  // As opcoes (conferir, raiz, avisar) podem vir em `opcoes`; aqui so se le o que sobrou da linha de comando.
  const conferir = opcoes.conferir ?? argv.includes("--conferir");
  const nomes = argv.filter((arg) => !arg.startsWith("--"));
  const subcomandos = nomes.length > 0 ? nomes : Object.keys(GERADORES);
  let codigo = 0;
  for (const sub of subcomandos) {
    const resultado = gerar(sub, { ...opcoes, conferir });
    if (resultado !== 0) codigo = resultado;
  }
  return codigo;
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(fileURLToPath(import.meta.url))) {
  process.exitCode = principal(process.argv.slice(2));
}
