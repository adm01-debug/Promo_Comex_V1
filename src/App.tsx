import { BrowserRouter, Navigate, Route, Routes, useLocation } from "react-router-dom";
import { lerAmbiente } from "./lib/env";
import { SessaoProvider, useSessao } from "./features/acesso/Sessao";
import Entrar from "./routes/Entrar";
import RecuperarSenha from "./routes/RecuperarSenha";
import DefinirSenha from "./routes/DefinirSenha";
import SemAcesso from "./routes/SemAcesso";
import NaoEncontrada from "./routes/NaoEncontrada";
import Tarefas from "./routes/Tarefas";

function Portao({ children }: { children: React.ReactNode }) {
  const sessao = useSessao();
  const localizacao = useLocation();

  if (sessao.estado === "carregando") return <p role="status">Carregando…</p>;
  if (sessao.estado === "sem-configuracao") return <ConfiguracaoFaltando />;
  if (sessao.estado === "erro") {
    return (
      <main>
        <p role="alert">
          {sessao.mensagem} <button type="button" onClick={() => window.location.reload()}>Tentar de novo</button>
        </p>
      </main>
    );
  }
  if (sessao.estado === "anonimo") {
    return <Navigate to="/entrar" replace state={{ de: localizacao.pathname + localizacao.search }} />;
  }
  if (sessao.perfil.papeis.length === 0) return <SemAcesso />;
  return <>{children}</>;
}

function ConfiguracaoFaltando() {
  const ambiente = lerAmbiente();
  return (
    <main>
      <h1>Promo Comex</h1>
      <p>Supabase: não configurado</p>
      {!ambiente.ok && (
        <section>
          <h2>Variáveis que faltam</h2>
          <ul>
            {ambiente.faltando.map((nome) => (
              <li key={nome}>
                <code>{nome}</code>
              </li>
            ))}
          </ul>
        </section>
      )}
    </main>
  );
}

function Painel() {
  const sessao = useSessao();
  return (
    <main>
      <h1>Promo Comex</h1>
      <p>{sessao.estado === "autenticado" ? `Olá, ${sessao.perfil.nome ?? sessao.perfil.email ?? ""}` : ""}</p>
      <p>O painel de indicadores chega quando as tabelas de processo existirem.</p>
    </main>
  );
}

export function Rotas() {
  return (
    <Routes>
      <Route path="/entrar" element={<Entrar />} />
      <Route path="/recuperar-senha" element={<RecuperarSenha />} />
      <Route path="/definir-senha" element={<DefinirSenha />} />
      <Route path="/sem-acesso" element={<SemAcesso />} />
      <Route
        path="/"
        element={
          <Portao>
            <Painel />
          </Portao>
        }
      />
      <Route
        path="/tarefas"
        element={
          <Portao>
            <Tarefas />
          </Portao>
        }
      />
      <Route path="/nao-encontrada" element={<NaoEncontrada />} />
      <Route path="*" element={<NaoEncontrada />} />
    </Routes>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <SessaoProvider>
        <Rotas />
      </SessaoProvider>
    </BrowserRouter>
  );
}
