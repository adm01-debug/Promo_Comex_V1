import { BrowserRouter, Routes } from "react-router-dom";
import { QueryClientProvider } from "@tanstack/react-query";
import { queryClient } from "./lib/consultas/cliente";
import { AuthProvider } from "./features/acesso/hooks/useAuth";
import { elementosDeRota } from "./routes/AppRoutes";

/** Árvore de rotas do contrato, dentro dos provedores de consulta e de sessão (E308). */
export function Rotas() {
  return <Routes>{elementosDeRota()}</Routes>;
}

export function ConteudoApp() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <Rotas />
      </AuthProvider>
    </QueryClientProvider>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <ConteudoApp />
    </BrowserRouter>
  );
}
