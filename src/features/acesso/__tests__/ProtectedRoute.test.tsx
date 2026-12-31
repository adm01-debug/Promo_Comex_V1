import { screen } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { Route, Routes, useLocation } from "react-router-dom";

const { falso } = vi.hoisted(() => ({
  falso: { atual: null as unknown as import("../../../test/supabaseFalso").ClienteFalso },
}));
vi.mock("../../../lib/supabase/cliente", () => ({ clienteSupabase: () => falso.atual }));

import { ProtectedRoute } from "../components/ProtectedRoute";
import { AuthProvider } from "../hooks/useAuth";
import { useEmpresaAtual } from "../../../stores/empresaAtual";
import { renderComProvedores } from "../../../test/renderComProvedores";
import { limparCacheDeConsultas } from "../../../lib/consultas/cliente";
import {
  UUID_USUARIO,
  criarClienteFalso,
  perfilFalso,
  respostasDePerfil,
} from "../../../test/supabaseFalso";

function OndeEstou() {
  const { pathname, search } = useLocation();
  return <p>{`estou em ${pathname}${search}`}</p>;
}

function RotasDeTeste() {
  return (
    <AuthProvider>
      <OndeEstou />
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
 * Cada caso usa um processo diferente: o cache é um só por sessão de teste e a
 * chave do perfil passa a ser distinta quando o id do processo muda.
 */
function caminhoDoCaso(numero: number) {
  return `/processos/caso-${numero}`;
}

// O jsdom tem um navegador só para o arquivo inteiro: a rota do caso anterior fica
// guardada e precisa ser zerada antes da próxima montagem.
beforeEach(() => {
  window.history.replaceState({}, "", "/");
  limparCacheDeConsultas();
  useEmpresaAtual.getState().limpar();
});

describe("ProtectedRoute — os cinco caminhos da E307", () => {
  it("1. sem sessão vai para /entrar?redirect= com o caminho pedido", async () => {
    const caminho = caminhoDoCaso(1);
    falso.atual = criarClienteFalso();
    montar(caminho);
    expect(await screen.findByText("tela de entrar")).toBeInTheDocument();
    expect(
      screen.getByText(`estou em /entrar?redirect=${encodeURIComponent(caminho)}`),
    ).toBeInTheDocument();
  });

  it("2. sessão com papel vê a página", async () => {
    falso.atual = criarClienteFalso({
      session: { user: { id: UUID_USUARIO } },
      respostasRpc: respostasDePerfil(perfilFalso(["admin"])),
    });
    montar(caminhoDoCaso(2));
    expect(await screen.findByText("conteúdo secreto")).toBeInTheDocument();
  });

  it("3. sessão sem papel vai para /sem-acesso", async () => {
    falso.atual = criarClienteFalso({
      session: { user: { id: UUID_USUARIO } },
      respostasRpc: respostasDePerfil(perfilFalso([])),
    });
    montar(caminhoDoCaso(3));
    expect(await screen.findByText("sua conta ainda não tem papel")).toBeInTheDocument();
  });

  it("4. papel fora da lista deixa a mensagem no lugar da página", async () => {
    falso.atual = criarClienteFalso({
      session: { user: { id: UUID_USUARIO } },
      respostasRpc: respostasDePerfil(perfilFalso(["viewer"])),
    });
    montar(caminhoDoCaso(4));
    expect(await screen.findByRole("alert")).toHaveTextContent("Seu papel não alcança esta tela");
    expect(screen.queryByText("conteúdo secreto")).not.toBeInTheDocument();
  });

  it("5. erro ao ler o perfil mostra o erro com botão de tentar de novo", async () => {
    falso.atual = criarClienteFalso({
      session: { user: { id: UUID_USUARIO } },
      respostasRpc: { perfil_atual: { error: { message: "requestId=abc-123" } } },
    });
    montar(caminhoDoCaso(5));

    expect(await screen.findByText(/Não foi possível carregar o seu perfil/)).toBeInTheDocument();
    expect(screen.getByText(/Código para o suporte: abc-123/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Tentar de novo" })).toBeInTheDocument();
  });
});
