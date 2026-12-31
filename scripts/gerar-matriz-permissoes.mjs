#!/usr/bin/env node
// Gera docs/banco/matriz_de_permissoes.md a partir do contrato. Só leitura do contrato.
//
// Fontes:
//   plano/contrato/permissoes.md  — a tabela "Grupos" (G01 a G26) e a lista de funções
//   plano/contrato/dados_*.md     — os blocos `### tabela: <nome>`
//   plano/contrato/regras_complementares.md — a seção "Exceções e listas"
//
// Regras de expansão, nesta ordem:
//   1. a exceção escrita no contrato vence o grupo;
//   2. tabela citada pelo nome num grupo fica naquele grupo;
//   3. as tabelas de `dados_02_referencia.md` e `marco_tipo` vão para G01;
//   4. tabela do molde ou do kit sem grupo fica com "origem" (mantém as políticas de onde veio).
import { readFileSync, readdirSync, existsSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const RAIZ = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const CONTRATO = join(RAIZ, "plano", "contrato");
const SAIDA = join(RAIZ, "docs", "banco", "matriz_de_permissoes.md");
const REFERENCIA = "dados_02_referencia.md";
const MOLDE_KIT = "dados_01_base_e_transversais.md";

// Exceções de plano/contrato/regras_complementares.md (seção "Exceções e listas"),
// aplicadas depois do grupo e antes de tudo. `cria` sobrescreve só a coluna de escrita.
const EXCECOES = {
  custo_categoria: {
    cria: "administrador, financeiro",
    nota: "**Exceção do contrato** (`regras_complementares.md`, `/config/custos`): administrador e financeiro gravam, embora o G02 diga só administrador.",
  },
};

// Tabelas sem grupo e sem regra de expansão, com o destino que o plano fixa para
// elas (E025) e o porquê. Nenhuma entra aqui por conveniência: só o que o plano decide.
const DESTINO_FIXO = {
  busca_plataforma: {
    grupo: "G07",
    nota: "Busca de fornecedor em plataforma de venda: grava o achado na lista de sourcing (G07).",
  },
  busca_plataforma_passo: {
    grupo: "G07",
    nota: "Cada passo da busca, mesma autorização da busca.",
  },
  marketplace_catalogo: {
    grupo: "G11",
    nota: "Catálogo das plataformas de venda: inteligência de fontes, não cadastro de fornecedor.",
  },
};

// Tabela de infraestrutura que o G13 cita e o contrato não declara em bloco proprio.
// Nao entram na matriz (nao ha bloco `### tabela:` para elas) e a ausencia e conhecida:
// o script avisa, em vez de reprovar, e nenhuma delas some sem que alguem veja.
const CITADAS_SEM_BLOCO = new Set(["codigo_sequencia", "amostragem_aql"]);

const PAPEIS = {
  administrador: "admin",
  diretor: "diretor",
  coordenador: "coordinator",
  comprador: "buyer",
  financeiro: "finance",
  assistente: "assistente",
  leitor: "viewer",
};

const SETE = "administrador, coordenador, comprador, assistente, financeiro, diretor, leitor";

export function lerGrupos(contrato = CONTRATO) {
  const linhas = readFileSync(join(contrato, "permissoes.md"), "utf8").split("\n");
  const inicio = linhas.findIndex((l) => l.startsWith("| Grupo |"));
  if (inicio < 0) throw new Error("permissoes.md: tabela de Grupos não encontrada");
  const grupos = new Map();
  for (let i = inicio + 2; i < linhas.length; i++) {
    const linha = linhas[i];
    if (!linha.startsWith("| G")) break;
    const c = linha
      .split("|")
      .slice(1, -1)
      .map((s) => s.trim());
    const [codigo, ...nome] = c[0].split(" ");
    if (grupos.has(codigo)) throw new Error(`permissoes.md: grupo ${codigo} repetido`);
    grupos.set(codigo, {
      rotulo: c[0],
      nome: nome.join(" ").replace(/\s*\(.*$/, ""),
      tabelas: c[1],
      le: c[2],
      cria: c[3],
      cancela: c[4],
      observacao: c[5] ?? "",
    });
  }
  if (grupos.size !== 26)
    throw new Error(`permissoes.md: esperava 26 grupos, achei ${grupos.size}`);
  return grupos;
}

export function lerTabelas(contrato = CONTRATO) {
  const tabelas = new Map();
  for (const arquivo of readdirSync(contrato)
    .filter((f) => /^dados_\d\d.*\.md$/.test(f))
    .sort()) {
    const texto = readFileSync(join(contrato, arquivo), "utf8");
    for (const m of texto.matchAll(/^### tabela: (\S+)/gm)) {
      if (tabelas.has(m[1])) {
        throw new Error(`${m[1]}: declarada em ${tabelas.get(m[1])} e em ${arquivo}`);
      }
      tabelas.set(m[1], arquivo);
    }
  }
  return tabelas;
}

/** Nome de cada tabela citada dentro da célula "Tabelas" de um grupo. */
function nomesCitados(celula) {
  return [...celula.matchAll(/`([A-Za-z][A-Za-z0-9_]*)`/g)].map((m) => m[1]);
}

/**
 * A célula do grupo pode citar a tabela em CamelCase; o contrato a declara em
 * minúsculas. Quem já existe como declarado fica; o resto cai para minúsculas.
 */
function nomesDaCelula(celula, tabelas) {
  return nomesCitados(celula).map((n) => (tabelas.has(n) ? n : n.toLowerCase()));
}

export function montarMatriz({ contrato = CONTRATO } = {}) {
  const grupos = lerGrupos(contrato);
  const tabelas = lerTabelas(contrato);

  const doGrupo = new Map();
  for (const [codigo, g] of grupos) {
    for (const nome of nomesDaCelula(g.tabelas, tabelas)) {
      if (doGrupo.has(nome)) {
        throw new Error(`${nome}: citada no ${doGrupo.get(nome)} e no ${codigo}`);
      }
      doGrupo.set(nome, codigo);
    }
  }

  const referencia = new Set(
    [...readFileSync(join(contrato, REFERENCIA), "utf8").matchAll(/^### tabela: (\S+)/gm)].map(
      (m) => m[1],
    ),
  );
  referencia.add("marco_tipo");

  const linhas = [];
  for (const [nome, arquivo] of tabelas) {
    let codigo = doGrupo.get(nome);
    let extra = "";
    if (!codigo && referencia.has(nome)) codigo = "G01";
    if (!codigo && DESTINO_FIXO[nome]) {
      codigo = DESTINO_FIXO[nome].grupo;
      extra = DESTINO_FIXO[nome].nota;
    }
    if (!codigo) {
      if (arquivo !== MOLDE_KIT) {
        throw new Error(
          `${nome} (${arquivo}): tabela do contrato sem grupo, fora da referência e sem destino no plano`,
        );
      }
      codigo = "origem";
    }
    const g = grupos.get(codigo);
    const excecao = EXCECOES[nome];
    const observacao = [excecao?.nota, extra, g?.observacao].filter(Boolean).join(" ");
    linhas.push({
      tabela: nome,
      arquivo,
      grupo: codigo === "origem" ? "origem" : `${codigo} ${g.nome}`,
      le: g ? g.le : "como na origem",
      cria: excecao?.cria ?? (g ? g.cria : "como na origem"),
      cancela: g ? g.cancela || "—" : "como na origem",
      observacao,
    });
  }

  // Grupo que cita tabela inexistente no contrato é erro do contrato, não da matriz.
  const fantasma = [...doGrupo.keys()].filter((n) => !tabelas.has(n) && !CITADAS_SEM_BLOCO.has(n));
  if (fantasma.length) {
    throw new Error(`permissoes.md cita tabela que o contrato não declara: ${fantasma.join(", ")}`);
  }
  const semBloco = [...doGrupo.keys()].filter((n) => !tabelas.has(n) && CITADAS_SEM_BLOCO.has(n));

  return { grupos, linhas, semBloco: semBloco.sort() };
}

const esc = (s) => String(s ?? "").replace(/\|/g, "\\|");

export function renderizar({ linhas, semBloco = [] }, dataGeracao) {
  const comGrupo = linhas.filter((l) => l.grupo !== "origem").length;
  const deOrigem = linhas.length - comGrupo;
  const out = [];
  out.push("# Matriz de permissões — quem pode o quê, por tabela");
  out.push("");
  out.push(
    "Gerado por `scripts/gerar-matriz-permissoes.mjs`. Não editar à mão. " +
      "A fonte é `plano/contrato/permissoes.md` (grupos) e os blocos `### tabela:` de `plano/contrato/dados_*.md`.",
  );
  out.push("");
  out.push(
    `Tabelas: **${linhas.length}** (${comGrupo} com grupo, ${deOrigem} com as políticas da origem).`,
  );
  out.push("");
  out.push(
    "Cada etapa de tabela do plano cria as políticas do grupo desta linha. " +
      '"Origem" quer dizer que a tabela veio do molde ou do kit e mantém as políticas de onde veio: ' +
      "esta etapa não as recria nem as altera.",
  );
  out.push("");
  if (semBloco.length) {
    out.push(
      `Lacuna conhecida do contrato: o G13 cita ${semBloco.map((n) => `\`${n}\``).join(" e ")}, ` +
        "mas nenhuma das duas tem bloco `### tabela:` em `plano/contrato/dados_*.md`. " +
        "Elas **não** estão nesta matriz e precisam de bloco no contrato antes de existir política. " +
        "Registrado em `PROGRESSO.md`.",
    );
    out.push("");
  }
  out.push("## Tabelas");
  out.push("");
  out.push("| Tabela | Arquivo do contrato | Grupo | Lê | Cria e altera | Cancela | Observação |");
  out.push("| --- | --- | --- | --- | --- | --- | --- |");
  for (const l of linhas) {
    out.push(
      `| \`${l.tabela}\` | \`${l.arquivo}\` | ${esc(l.grupo)} | ${esc(l.le)} | ${esc(l.cria)} | ` +
        `${esc(l.cancela)} | ${esc(l.observacao)} |`,
    );
  }
  out.push("");
  out.push("## Papel e valor de `app_role`");
  out.push("");
  out.push("| Papel | Valor em `public.app_role` |");
  out.push("| --- | --- |");
  for (const [papel, valor] of Object.entries(PAPEIS)) out.push(`| ${papel} | \`${valor}\` |`);
  out.push("");
  out.push("## Tabela-verdade das funções de autorização");
  out.push("");
  out.push(
    "As colunas são as seis funções `comex_*` da migração `funcoes_autorizacao`. " +
      "`comex_papel_em(papeis)` responde pela interseção dos papéis do usuário com a lista recebida: " +
      "é a base das outras cinco. Sem sessão, todas respondem falso.",
  );
  out.push("");
  out.push(
    "| Papel | `comex_papel_em` | `comex_ve_financeiro` | `comex_edita_financeiro` | " +
      "`comex_ve_dado_bancario` | `comex_pode_forcar_etapa` | `comex_pode_configurar` |",
  );
  out.push("| --- | --- | --- | --- | --- | --- | --- |");
  out.push(
    "| administrador | sim | sim | sim | sim | sim | sim |\n" +
      "| diretor | sim | sim | não | sim | sim | não |\n" +
      "| coordenador | sim | sim | não | não | sim | sim |\n" +
      "| comprador | sim | sim | não | não | não | não |\n" +
      "| financeiro | sim | sim | sim | sim | não | não |\n" +
      "| assistente | sim | não | não | não | não | não |\n" +
      "| leitor | sim | não | não | não | não | não |\n" +
      "| sem papel | não | não | não | não | não | não |\n" +
      "| sem sessão | não | não | não | não | não | não |",
  );
  out.push("");
  out.push("## Como virar política");
  out.push("");
  out.push(
    'Estas regras valem para **todas** as etapas de tabela. A coluna "Cria e altera" desta matriz ' +
      "é a lista de papéis que entra na política de escrita.",
  );
  out.push("");
  out.push(
    "0. **O banco não esconde coluna** (decisão D-13 do dono). Leitor e assistente leem os valores do " +
      "processo e do pedido — preço do item, valor da mercadoria, frete — porque isso é dado de operação. " +
      "O que eles não podem ver está em tabela que eles não leem: condições comerciais (G05), dados " +
      "bancários (G08), financeiro e câmbio (G19) e simulações (G20). A tela que esconde o cartão de valor " +
      "para leitor e assistente é apresentação, não segurança.",
  );
  out.push(
    "1. **Empresa primeiro.** Toda tabela com `tenant_id` recebe a política restritiva " +
      "`tenant_isolation_<tabela>` sobre a empresa do usuário, antes de qualquer outra. " +
      "Política permissiva não substitui essa trava: as duas valem juntas.",
  );
  out.push(
    `2. **Leitura \"todos da empresa\"** → \`using (comex_papel_em(array[${SETE.split(", ")
      .map((p) => `'${PAPEIS[p]}'`)
      .join(", ")}]::public.app_role[]) and tenant_id = public.current_tenant_id())\`. ` +
      'Os sete papéis, porque "todos" é todo mundo que tem acesso ao Comex.',
  );
  out.push(
    '3. **Leitura "todos os autenticados"** (tabela sem `tenant_id`) → `using (true)` para o papel ' +
      "`authenticated`. Não acrescente filtro por empresa onde a tabela não tem `tenant_id`: a referência é " +
      "do ecossistema, não de uma empresa.",
  );
  out.push(
    '4. **Escrita** → `comex_papel_em` com os papéis da coluna "Cria e altera", nas políticas de `insert` e ' +
      'de `update`. A coluna "Cancela" entra separada, restrita às colunas de cancelamento.',
  );
  out.push(
    '5. **"Só por função"** quer dizer **nenhuma** política de escrita: a gravação entra por função ' +
      "`SECURITY DEFINER`, que confere o papel de novo. É assim no histórico do processo (G15), nos alertas " +
      "(G22), na assistente (G23) e nos vínculos externos (G26).",
  );
  out.push(
    "6. **Cancelar** é `update` de `cancelado_em` e do motivo, conferido por gatilho ou pela função da " +
      "etapa. Não é `delete`.",
  );
  out.push(
    "7. **`delete`** só onde o contrato disser: hoje, `etiqueta_vinculo` (tirar etiqueta) e `visao_salva` " +
      "(apagar visão própria). Em nenhuma outra tabela de negócio.",
  );
  out.push(
    "8. **`anon` nunca.** Toda política é `to authenticated`; o acesso público passa por função de borda " +
      "com token. Tabela marcada **infra** tem RLS ligada e nenhuma política: só `service_role` e função " +
      "`SECURITY DEFINER`.",
  );
  out.push("");
  out.push(`<!-- gerado em ${dataGeracao} por scripts/gerar-matriz-permissoes.mjs -->`);
  return out.join("\n") + "\n";
}

function principal(argv) {
  const conferir = argv.includes("--conferir");
  const matriz = montarMatriz();
  if (conferir) {
    if (!existsSync(SAIDA)) {
      console.error(`matriz ausente: ${SAIDA}. Rode sem --conferir.`);
      return 1;
    }
    // A data do rodape muda todo dia: confere o corpo com a data gravada no
    // proprio documento, senao o job Front fica vermelho sem o contrato mudar.
    const gravado = readFileSync(SAIDA, "utf8");
    const dataGravada = (gravado.match(/^<!-- gerado em (\d{4}-\d{2}-\d{2}) /m) || [])[1];
    if (!dataGravada) {
      console.error(`matriz sem marca de geracao: ${SAIDA}. Rode sem --conferir.`);
      return 1;
    }
    const esperado = renderizar(matriz, dataGravada);
    if (gravado !== esperado) {
      console.error(
        "matriz diferente do contrato. Rode `node scripts/gerar-matriz-permissoes.mjs`.",
      );
      return 1;
    }
    console.log(`matriz confere: ${matriz.linhas.length} tabelas`);
    if (matriz.semBloco.length)
      console.warn(`aviso: G13 cita sem bloco no contrato: ${matriz.semBloco.join(", ")}`);
    return 0;
  }
  const conteudo = renderizar(matriz, new Date().toISOString().slice(0, 10));
  mkdirSync(dirname(SAIDA), { recursive: true });
  writeFileSync(SAIDA, conteudo, "utf8");
  const comGrupo = matriz.linhas.filter((l) => l.grupo !== "origem").length;
  console.log(
    `matriz gravada: ${matriz.linhas.length} tabelas (${comGrupo} com grupo, ${matriz.linhas.length - comGrupo} de origem)`,
  );
  if (matriz.semBloco.length)
    console.warn(`aviso: G13 cita sem bloco no contrato: ${matriz.semBloco.join(", ")}`);
  return 0;
}

if (process.argv[1] && resolve(process.argv[1]) === resolve(fileURLToPath(import.meta.url))) {
  process.exitCode = principal(process.argv.slice(2));
}
