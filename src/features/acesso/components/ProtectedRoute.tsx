import type { ReactNode } from "react";
import { Navigate, useLocation } from "react-router-dom";
import { useAuth } from "../hooks/useAuth";
import { ROTULO_DO_PAPEL, type AppRole } from "../types/authRoles";
import { EstadoCarregando, EstadoErro } from "../../../components/estado";
import { paraErroDeApi } from "../erros";

/**
 * E307/E310 — guarda de rota do Comex. Ordem: carregando → sem sessão (vai para
 * `/entrar?redirect=`) → sessão sem papel (vai para `/sem-acesso`) → papel fora
 * da lista (mensagem no lugar da página) → página.
 */
export function ProtectedRoute({
  children,
  requiredRole,
}: {
  children: ReactNode;
  requiredRole?: AppRole[];
}) {
  const {
    loading,
    user,
    perfil,
    perfilCarregando,
    papeis,
    erroPerfil,
    requestIdPerfil,
    hasRole,
    recarregarPerfil,
  } = useAuth();
  const localizacao = useLocation();

  if (loading) {
    return (
      <div className="p-4 md:p-6">
        <EstadoCarregando formato="detalhe" oQue="a sessão" />
      </div>
    );
  }

  if (!user) {
    const pedida = encodeURIComponent(localizacao.pathname + localizacao.search);
    return <Navigate to={`/entrar?redirect=${pedida}`} replace />;
  }

  if (erroPerfil) {
    return (
      <div className="p-4 md:p-6">
        <EstadoErro
          erro={{
            mensagem: erroPerfil,
            requestId: requestIdPerfil ?? paraErroDeApi({ message: erroPerfil }).requestId,
          }}
          oQueFalhou="o seu perfil"
          aoTentarDeNovo={recarregarPerfil}
        />
      </div>
    );
  }

  // O perfil pode chegar depois da primeira pintura; enquanto ele não voltou, a
  // sessão com papel não é "conta sem papel" e não pode ser empurrada para
  // `/sem-acesso` (senão a página certa fica inalcançável até recarregar).
  if (papeis.length === 0) {
    if (!perfil && perfilCarregando) {
      return (
        <div className="p-4 md:p-6">
          <EstadoCarregando formato="detalhe" oQue="o seu acesso" />
        </div>
      );
    }
    if (localizacao.pathname === "/sem-acesso") return <>{children}</>;
    return <Navigate to="/sem-acesso" replace />;
  }

  if (requiredRole && !hasRole(requiredRole)) {
    const quem = requiredRole.map((papel) => ROTULO_DO_PAPEL[papel] ?? papel).join(", ");
    return (
      <div className="p-4 md:p-6">
        <p role="alert" className="rounded-lg border border-border bg-card p-6 text-sm">
          Seu papel não alcança esta tela. Quem entra aqui: {quem}.
        </p>
      </div>
    );
  }

  return <>{children}</>;
}
