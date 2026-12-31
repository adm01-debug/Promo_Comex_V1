import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { ConteudoApp } from "./App";
import { renderComProvedores } from "./test/renderComProvedores";

describe("App — a árvore de rotas do contrato monta", () => {
  it("em /entrar mostra o formulário de entrada, sem cadastro livre", async () => {
    renderComProvedores(<ConteudoApp />, { rota: "/entrar" });
    expect(await screen.findByLabelText(/e-mail|email/i)).toBeInTheDocument();
    expect(screen.getByText(/convite do administrador/i)).toBeInTheDocument();
  });

  it("num endereço desconhecido mostra a página de não encontrada", async () => {
    renderComProvedores(<ConteudoApp />, { rota: "/isto-nao-existe" });
    expect(await screen.findByRole("heading", { level: 1 })).toBeInTheDocument();
  });
});
