import { screen, waitFor } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { Route, Routes, useLocation } from "react-router-dom";
import { useIsFetching } from "@tanstack/react-query";

const { falso } = vi.hoisted(() => ({ falso: { atual: null as unknown as import("../../../test/supabaseFalso").ClienteFalso } }));
vi.mock("../../../lib/supabase/cliente", () => ({ clienteSupabase: () => falso.atual }));

import { ProtectedRoute } from "../components/ProtectedRoute";
import { AuthProvider } from "../hooks/useAuth";
import { useEmpresaAtual } from "../../../stores/empresaAtual";
import { renderComProvedores } from "../../../test/renderComProvedores";
import { limparCacheDeConsultas } from "../../../lib/consultas/cliente";
import { UUID_USUARIO, criarClienteFalso, perfilFalso, respostasDePerfil } from "../../../test/supabaseFalso";

function OndeEstou() {
  const { pathname, search } = useLocation();
  return <p>{`estou em ${pathname}${search}`}</p>;
}

let consultasPendentes = 0;
function ContadorDePendentes() {
  const { isLoading } = useIsFetching();
  consultasPendentes = isLoading;
  return null;
}

function RotasDeTeste() {
  return (
    <AuthProvider>
      <OndeEstou />
      <ContadorDePendentes />
      <Routes>
        <Route path="/entrar" element={<p>tela de entrar</p>} />
        <Route path="/sem-acesso" element={<p>sua conta ainda não tem papel</p>} />
        <Route
          path="/processos/:id"
          element={
            <ProtectedRoute requiredRole={["admin"]}>
              <p>conteúdo secreto</p>
            </ProtectedRoute>
          }
        />
      </Routes>
    </AuthProvider>
  );
}

function montar(rota: string) {
  return renderComProvedores(<RotasDeTeste />, { rota });
}

/**
 * O primeiro carregamento terminou. A rota não muda mais depois disso, então a
 * conferência fica no que está na tela, não numa espera às cegas.
 */
async function aguardarCarregamento() {
  await waitFor(() => expect(consultasPendentes).toBeFalsy());
}

describe("ProtectedRoute — os cinco caminhos da E307", () => {
  beforeEach(() => {
    limparCacheDeConsultas();
    useEmpresaAtual.getState().limpar();
    window.history.replaceState({}, "", "/");
  });

  it("1. sem sessão vai para /entrar?redirect= com o caminho pedido", async () => {
    falso.atual = criarClienteFalso();
    montar("/processos/abc");
    expect(await screen.findByText("tela de entrar")).toBeInTheDocument();
    expect(screen.getByText(/^estou em \/entrar\?redirect=%2Fprocessos%2Fabc$/)).toBeInTheDocument();
  });

  it("2. sessão com papel vê a página", async () => {
    falso.atual = criarClienteFalso({ session: { user: { id: UUID_USUARIO } }, respostasRpc: respostasDePerfil(perfilFalso(["admin"])) });
    const tela = montar("/processos/abc");
    await aguardarCarregamento();
    await waitFor(() => expect(tela.container.textContent).toContain("conteúdo secreto"));
  });

  it("3. sessão sem papel vai para /sem-acesso", async () => {
    falso.atual = criarClienteFalso({ session: { user: { id: UUID_USUARIO } }, respostasRpc: respostasDePerfil(perfilFalso([])) });
    const tela = montar("/processos/abc");
    await aguardarCarregamento();
    await waitFor(() => expect(tela.container.textContent).toContain("sua conta ainda não tem papel"));
  });

  it("4. papel fora da lista deixa a mensagem no lugar da página", async () => {
    falso.atual = criarClienteFalso({ session: { user: { id: UUID_USUARIO } }, respostasRpc: respostasDePerfil(perfilFalso(["viewer"])) });
    montar("/processos/abc");
    await aguardarCarregamento();
    await waitFor(() => expect(screen.getByRole("alert")).toHaveTextContent("Seu papel não alcança esta tela"));
    expect(screen.queryByText("conteúdo secreto")).not.toBeInTheDocument();
  });

  it("5. erro ao ler o perfil mostra o erro com botão de tentar de novo", async () => {
    falso.atual = criarClienteFalso({
      session: { user: { id: UUID_USUARIO } },
      respostasRpc: { perfil_atual: { error: { message: "requestId=abc-123" } } },
    });
    montar("/processos/abc");
    await waitFor(() => expect(screen.getByText(/abc-123/)).toBeInTheDocument());
    expect(screen.getByRole("button", { name: /tentar de novo/i })).toBeInTheDocument();
    await waitFor(() => expect(screen.queryByText("conteúdo secreto")).not.toBeInTheDocument());
  });
});
