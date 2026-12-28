import { describe, it, expect } from "vitest";
import { mkdtempSync, writeFileSync, readdirSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { lerGrupos, lerTabelas, montarMatriz, renderizar } from "./gerar-matriz-permissoes.mjs";

/** Contrato mínimo em pasta temporária, com só o que a matriz precisa. */
function contratoFalso(arquivos) {
  const pasta = mkdtempSync(join(tmpdir(), "matriz-"));
  for (const [nome, texto] of Object.entries(arquivos))
    writeFileSync(join(pasta, nome), texto, "utf8");
  return pasta;
}

const GRUPOS_26 = Array.from({ length: 26 }, (_, i) => {
  const n = String(i + 1).padStart(2, "0");
  return `| G${n} Grupo${n} | \`t${n}\` | todos da empresa | administrador | administrador | |`;
}).join("\n");

const PERMISSOES_OK = `# Permissões

## Grupos

| Grupo | Tabelas | Lê | Cria e altera | Cancela | Observação |
| --- | --- | --- | --- | --- | --- |
${GRUPOS_26}

## Funções de autorização
`;

const TABELAS_26 = Array.from({ length: 26 }, (_, i) => {
  const n = String(i + 1).padStart(2, "0");
  return `### tabela: t${n}\ncoluna text NN\n`;
}).join("\n");

const DESCRICAO = `dados_02_referencia.md e dados_01_base_e_transversais.md em leitura; só os blocos contam.`;

describe("lerGrupos", () => {
  it("lê os 26 grupos com rótulo, tabelas e observação", () => {
    const contrato = contratoFalso({
      "permissoes.md": PERMISSOES_OK,
      "dados_02_referencia.md": "",
      "dados_01_base_e_transversais.md": "",
    });
    const grupos = lerGrupos(contrato);
    expect(grupos.size).toBe(26);
    expect(grupos.get("G07").rotulo).toBe("G07 Grupo07");
    expect(grupos.get("G07").cria).toBe("administrador");
  });

  it("reprova quando o arquivo não tem 26 grupos", () => {
    const contrato = contratoFalso({
      "permissoes.md": PERMISSOES_OK.replace(/^\| G26 .*$/m, ""),
      "dados_02_referencia.md": "",
      "dados_01_base_e_transversais.md": "",
    });
    expect(() => lerGrupos(contrato)).toThrow(/26 grupos/);
  });
});

describe("lerTabelas", () => {
  it("acha o bloco de cada tabela e o arquivo de onde veio", () => {
    const contrato = contratoFalso({
      "dados_01_base_e_transversais.md": "### tabela: profiles\nid uuid\n",
      "dados_06_processo.md": "### tabela: processo_importacao\ncodigo text\n",
    });
    const t = lerTabelas(contrato);
    expect([...t.keys()].sort()).toEqual(["processo_importacao", "profiles"]);
    expect(t.get("profiles")).toBe("dados_01_base_e_transversais.md");
  });

  it("reprova tabela declarada em dois arquivos", () => {
    const contrato = contratoFalso({
      "dados_01_base_e_transversais.md": "### tabela: x\n",
      "dados_03_empresas_parceiros_produtos.md": "### tabela: x\n",
    });
    expect(() => lerTabelas(contrato)).toThrow(/declarada em/);
  });
});

// Bloco de cada `tNN` vai para o arquivo que o grupo cita, senão o grupo citaria
// tabela que o contrato não declara (o que montarMatriz reprova, de propósito).
const BASE = {
  "permissoes.md": PERMISSOES_OK,
  "dados_02_referencia.md": "### tabela: ref1\n",
  "dados_01_base_e_transversais.md": "### tabela: profiles\n### tabela: outbox\n",
  "dados_03_empresas_parceiros_produtos.md": Array.from(
    { length: 26 },
    (_, i) => `### tabela: t${String(i + 1).padStart(2, "0")}\n`,
  ).join(""),
};

describe("montarMatriz", () => {
  it("tabela citada no grupo fica no grupo", () => {
    const contrato = contratoFalso({
      ...BASE,
      // t03 continua no G03; doGrupo entra junto, e o bloco dele está no contrato.
      "permissoes.md": PERMISSOES_OK.replace("| `t03` |", "| `t03`, `doGrupo` |"),
      "dados_06_processo.md": "### tabela: doGrupo\n",
      "dados_05_sourcing.md": "",
    });
    const { linhas } = montarMatriz({ contrato });
    expect(linhas.find((l) => l.tabela === "doGrupo").grupo).toBe("G03 Grupo03");
  });

  it("tabela de dados_02_referencia.md vai para G01, mesmo vinda de outro arquivo", () => {
    const contrato = contratoFalso({
      ...BASE,
      "dados_06_processo.md": "### tabela: marco_tipo\n",
      "dados_05_sourcing.md": "",
    });
    const { linhas } = montarMatriz({ contrato });
    expect(linhas.find((l) => l.tabela === "ref1").grupo).toBe("G01 Grupo01");
    expect(linhas.find((l) => l.tabela === "marco_tipo").grupo).toBe("G01 Grupo01");
  });

  it("custo_categoria recebe financeiro em 'cria e altera', apesar do grupo", () => {
    const contrato = contratoFalso({
      ...BASE,
      "permissoes.md": PERMISSOES_OK.replace("`t02`", "`t02`, `custo_categoria`"),
      "dados_06_processo.md": "### tabela: custo_categoria\n",
      "dados_05_sourcing.md": "",
    });
    const { linhas } = montarMatriz({ contrato });
    const linha = linhas.find((l) => l.tabela === "custo_categoria");
    expect(linha.cria).toBe("administrador, financeiro");
    expect(linha.observacao).toMatch(/Exceção do contrato/);
    expect(linha.le).toBe("todos da empresa");
  });

  it("tabela do molde e do kit sem grupo fica com 'origem'", () => {
    const contrato = contratoFalso({ ...BASE, "dados_05_sourcing.md": "" });
    const { linhas } = montarMatriz({ contrato });
    for (const nome of ["profiles", "outbox"]) {
      const linha = linhas.find((l) => l.tabela === nome);
      expect(linha.grupo).toBe("origem");
      expect(linha.cria).toBe("como na origem");
    }
  });

  it("reprova tabela de negócio sem grupo (não dá 'origem' por conveniência)", () => {
    const contrato = contratoFalso({
      ...BASE,
      "dados_06_processo.md": "### tabela: esquecida\n",
      "dados_05_sourcing.md": "",
    });
    expect(() => montarMatriz({ contrato })).toThrow(/esquecida.*sem grupo/);
  });

  it("reprova grupo que cita tabela inexistente no contrato", () => {
    const contrato = contratoFalso({
      ...BASE,
      "permissoes.md": PERMISSOES_OK.replace("`t04`", "`t04`, `fantasma`"),
      "dados_05_sourcing.md": "",
    });
    expect(() => montarMatriz({ contrato })).toThrow(/fantasma/);
  });

  it("reprova a mesma tabela em dois grupos", () => {
    const contrato = contratoFalso({
      ...BASE,
      "permissoes.md": PERMISSOES_OK.replace("`t05`", "`t05`, `t06`"),
      "dados_05_sourcing.md": "",
    });
    expect(() => montarMatriz({ contrato })).toThrow(/citada no G05 e no G06/);
  });
});

describe("renderizar", () => {
  it("avisa a lacuna conhecida de codigo_sequencia e amostragem_aql", () => {
    const contrato = contratoFalso({
      ...BASE,
      "permissoes.md": PERMISSOES_OK.replace(
        "`t13`",
        "`t13`, `codigo_sequencia`, `amostragem_aql`",
      ),
      "dados_05_sourcing.md": "",
    });
    const matriz = montarMatriz({ contrato });
    expect(matriz.semBloco).toEqual(["amostragem_aql", "codigo_sequencia"]);
    expect(renderizar(matriz, "2026-12-28")).toMatch(/Lacuna conhecida do contrato/);
  });

  it("traz o aviso de não editar, a tabela-verdade e 'Como virar política'", () => {
    const contrato = contratoFalso({ ...BASE, "dados_05_sourcing.md": "" });
    const texto = renderizar(montarMatriz({ contrato }), "2026-12-28");
    expect(texto).toContain("Não editar à mão");
    expect(texto).toContain("Tabela-verdade das funções de autorização");
    expect(texto).toContain("Como virar política");
    expect(texto).toContain("O banco não esconde coluna");
    expect(texto).toContain("só onde o contrato disser");
  });
});

describe("matriz versionada", () => {
  it("está atualizada com o contrato (mesma checagem do --conferir)", () => {
    const texto = readFileSync("docs/banco/matriz_de_permissoes.md", "utf8");
    const atual = renderizar(montarMatriz(), texto.match(/gerado em ([\d-]+)/)[1]);
    expect(atual).toBe(texto);
  });

  it("tem uma linha por tabela do contrato, nenhuma sem grupo ou origem", () => {
    const { linhas } = montarMatriz();
    const tabelas = readdirSync("plano/contrato")
      .filter((f) => /^dados_\d\d.*\.md$/.test(f))
      .flatMap((f) => [
        ...readFileSync(join("plano/contrato", f), "utf8").matchAll(/^### tabela: (\S+)/gm),
      ]);
    expect(linhas).toHaveLength(tabelas.length);
    expect(linhas.filter((l) => !l.grupo)).toHaveLength(0);
    expect(linhas.filter((l) => l.grupo === "origem")).toHaveLength(27);
  });
});
