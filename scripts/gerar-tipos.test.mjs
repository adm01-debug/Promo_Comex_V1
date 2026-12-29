// Garante que o modo --conferir do gerar-tipos nao e decorativo: a comparacao
// normalizada tem de reprovar arquivo desatualizado e aceitar diferenca de
// quebra de linha/espaco no fim (a CLI nao promete esses bytes).
import { describe, expect, it } from "vitest";
import { normalizar, portaLocal } from "./gerar-tipos.mjs";

const TIPOS = "export type Json =\n  | string\n  | number;\n";

describe("gerar-tipos", () => {
  it("le a porta do banco local do config.toml do repo", () => {
    expect(portaLocal()).toBe(54322);
  });

  it("mantem o padrao 54322 quando o config nao declara [db] port", () => {
    expect(portaLocal("package.json")).toBe(54322);
  });

  it("aceita CRLF e espaco no fim como o mesmo conteudo", () => {
    expect(normalizar(TIPOS.replace(/\n/g, "\r\n").replace(/;\r\n/g, ";   \r\n"))).toBe(TIPOS);
  });

  it("reprova quando o banco ganhou tabela e o arquivo ficou velho", () => {
    const noBanco = `${TIPOS}export type Nova = {\n  id: string;\n};\n`;
    expect(normalizar(noBanco)).not.toBe(normalizar(TIPOS));
  });
});
