// Teste de regressao: uma migration nova fora do ledger (ou vazia, ou com data
// que nao existe) reprova a verificacao ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â a mesma que roda no job "Banco".
import { mkdtempSync, mkdirSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { execFileSync } from "node:child_process";
import { describe, expect, it } from "vitest";

/** Repositorio de mentira: config.toml, migrations/ e ledger.json. */
function repo({ migrations = {}, ledger }) {
  const raiz = mkdtempSync(join(tmpdir(), "migrations-"));
  const pasta = join(raiz, "supabase", "migrations");
  mkdirSync(pasta, { recursive: true });
  writeFileSync(join(raiz, "supabase", "config.toml"), 'project_id = "promo-comex-v1"\n');
  for (const [nome, sql] of Object.entries(migrations)) writeFileSync(join(pasta, nome), sql);
  writeFileSync(
    join(pasta, "ledger.json"),
    JSON.stringify({
      confirm_project_ref: "promo-comex-v1",
      migrations_dir: ".",
      config_toml: "../config.toml",
      migrations: ledger,
    }),
  );
  return raiz;
}

function conferir(raiz) {
  const script = join(__dirname, "check-migrations.mjs");
  const ledger = join(raiz, "supabase", "migrations", "ledger.json");
  try {
    execFileSync(
      process.execPath,
      [script, "--ledger", ledger, "--data-commit", "2027-06-01T00:00:00Z"],
      {
        encoding: "utf8",
        stdio: ["ignore", "pipe", "pipe"],
      },
    );
    return { codigo: 0, saida: "", erro: "" };
  } catch (erro) {
    return { codigo: erro.status, saida: erro.stdout ?? "", erro: erro.stderr ?? "" };
  }
}

describe("check-migrations", () => {
  it("aceita quando o diretorio e o ledger batem", () => {
    const raiz = repo({
      migrations: { "20261230120000_ok.sql": "select 2;\n" },
      ledger: [{ arquivo: "20261230120000_ok.sql", aplicada_em: null, sha256: "" }],
    });
    expect(conferir(raiz)).toEqual({ codigo: 0, saida: "", erro: "" });
  });

  it("reprova migration no diretorio que ninguem registrou no ledger", () => {
    const raiz = repo({
      migrations: { "20261230120000_esquecida.sql": "select 2;\n" },
      ledger: [],
    });
    const { codigo, erro: saida } = conferir(raiz);
    expect(codigo).toBe(1);
    expect(saida).toContain("migration_fora_do_ledger 20261230120000_esquecida.sql");
  });

  it("reprova migration vazia ou so comentario", () => {
    const raiz = repo({
      migrations: { "20261230120000_vazia.sql": "-- nada aqui\n\n" },
      ledger: [{ arquivo: "20261230120000_vazia.sql", aplicada_em: null, sha256: "" }],
    });
    expect(conferir(raiz).erro).toContain("migration_vazia 20261230120000_vazia.sql");
  });

  it("reprova data que nao existe no calendario e data futura", () => {
    const raiz = repo({
      migrations: {
        "20260230120000_fevereiro30.sql": "select 2;\n",
        "20280101000000_futura.sql": "select 2;\n",
      },
      ledger: [
        { arquivo: "20260230120000_fevereiro30.sql", aplicada_em: null, sha256: "" },
        { arquivo: "20280101000000_futura.sql", aplicada_em: null, sha256: "" },
      ],
    });
    const saida = conferir(raiz).erro;
    expect(saida).toContain("data_invalida 20260230120000_fevereiro30.sql data_inexistente");
    expect(saida).toContain("data_invalida 20280101000000_futura.sql futura_em_relacao_ao_commit");
  });

  it("reprova ledger que aponta para outro projeto", () => {
    const raiz = repo({
      migrations: { "20261230120000_ok.sql": "select 2;\n" },
      ledger: [{ arquivo: "20261230120000_ok.sql", aplicada_em: null, sha256: "" }],
    });
    const caminho = join(raiz, "supabase", "migrations", "ledger.json");
    writeFileSync(
      caminho,
      JSON.stringify({
        confirm_project_ref: "outro",
        migrations_dir: ".",
        config_toml: "../config.toml",
        migrations: [],
      }),
    );
    expect(conferir(raiz).erro).toContain("project_ref_divergente");
  });
});
