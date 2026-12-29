import { describe, expect, it, beforeAll, afterAll } from "vitest";
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { lerContrato, compararComCodigo } from "./verificar-contrato.mjs";

const RAIZ_REPO = join(dirname(fileURLToPath(import.meta.url)), "..");
let raiz;

beforeAll(() => {
  raiz = mkdtempSync(join(tmpdir(), "contrato-"));
  mkdirSync(join(raiz, "plano", "contrato"), { recursive: true });
  mkdirSync(join(raiz, "supabase", "migrations"), { recursive: true });
  mkdirSync(join(raiz, "supabase", "functions", "pronta"), { recursive: true });
  mkdirSync(join(raiz, "src", "routes"), { recursive: true });

  writeFileSync(
    join(raiz, "plano", "contrato", "a.md"),
    [
      "### tabela: anexo",
      "### tabela: anexo_versao",
      "### tabela: pendente_tabela",
      "### visao: vw_anexo",
      "### funcao: criar_anexo(p_id uuid)",
      "### borda: pronta",
      "### borda: falta_borda",
      "### tela: /processos",
      "### tela: /processos/lista",
    ].join("\n"),
  );
  writeFileSync(
    join(raiz, "supabase", "migrations", "001.sql"),
    [
      'CREATE TABLE IF NOT EXISTS public."anexo" (id uuid);',
      "create table public.anexo_versao (id uuid);",
      'create table "vw_anexo" (id uuid); -- nao e view, so parecido',
      "create or replace view vw_anexo as select 1;",
      'CREATE OR REPLACE FUNCTION public."criar_anexo"(p_id uuid) returns void as $$ begin end; $$ language plpgsql;',
    ].join("\n"),
  );
  writeFileSync(join(raiz, "supabase", "functions", "pronta", "index.ts"), "export {};\n");
  writeFileSync(join(raiz, "src", "routes", "processos.tsx"), 'const rota = "/processos";\n');
});

afterAll(() => rmSync(raiz, { recursive: true, force: true }));

describe("lerContrato", () => {
  it("lê os cinco tipos e corta a assinatura da função", () => {
    const itens = lerContrato(join(raiz, "plano", "contrato"));
    expect(itens).toHaveLength(9);
    const funcao = itens.find((i) => i.tipo === "funcao");
    expect(funcao.nome).toBe("criar_anexo");
  });
});

describe("compararComCodigo", () => {
  const decidir = () => compararComCodigo(lerContrato(join(raiz, "plano", "contrato")), raiz);
  const pronto = (tipo, nome) => decidir().find((i) => i.tipo === tipo && i.nome === nome).pronto;

  it("acha tabela com maiúscula e aspas", () => expect(pronto("tabela", "anexo")).toBe(true));
  it("acha tabela sem if not exists", () => expect(pronto("tabela", "anexo_versao")).toBe(true));
  it("não confunde anexo com anexo_versao", () =>
    expect(pronto("tabela", "pendente_tabela")).toBe(false));
  it("acha visão criada com create or replace view", () =>
    expect(pronto("visao", "vw_anexo")).toBe(true));
  it("acha função seguida de parênteses", () => expect(pronto("funcao", "criar_anexo")).toBe(true));
  it("acha borda pelo index.ts", () => expect(pronto("borda", "pronta")).toBe(true));
  it("marca borda sem pasta como pendente", () =>
    expect(pronto("borda", "falta_borda")).toBe(false));
  it("acha tela por texto literal da rota", () => expect(pronto("tela", "/processos")).toBe(true));
  it("não confunde /processos com /processos/lista", () =>
    expect(pronto("tela", "/processos/lista")).toBe(false));
  it("tudo pendente quando não há código", () => {
    const vazio = compararComCodigo(
      lerContrato(join(raiz, "plano", "contrato")),
      mkdtempSync(join(tmpdir(), "vazio-")),
    );
    expect(vazio.every((i) => !i.pronto)).toBe(true);
  });
});

describe("contrato real do repositório", () => {
  it("lê pelo menos 400 itens", () => {
    expect(lerContrato(join(RAIZ_REPO, "plano", "contrato")).length).toBeGreaterThan(400);
  });
});
