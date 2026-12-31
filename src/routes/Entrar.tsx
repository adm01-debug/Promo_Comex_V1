import { Link, useLocation, useNavigate } from "react-router-dom";
import { clienteSupabase } from "../lib/supabase/cliente";
import { FormularioEntrar, MENSAGEM_FALHA_ENTRAR } from "../features/acesso/FormularioEntrar";
import { LogoSistema } from "../features/acesso/LogoSistema";

/** Rota pedida antes do login, guardada pelo PortaoDeAcesso. */
function rotaPedida(state: unknown): string {
  const pedida = (state as { de?: unknown } | null)?.de;
  return typeof pedida === "string" && pedida.startsWith("/") ? pedida : "/";
}

export default function Entrar() {
  const navegar = useNavigate();
  const localizacao = useLocation();
  async function entrar(email: string, senha: string): Promise<{ ok: true } | { ok: false; mensagem: string }> {
    const supabase = clienteSupabase();
    if (!supabase) return { ok: false, mensagem: "Sistema sem configuração do Supabase." };
    const { error } = await supabase.auth.signInWithPassword({ email, password: senha });
    if (error) return { ok: false, mensagem: MENSAGEM_FALHA_ENTRAR };

    const { data, error: erroPerfil } = await supabase.rpc("perfil_atual");
    if (erroPerfil) return { ok: false, mensagem: "Não foi possível carregar o seu perfil. Tente de novo." };
    const perfil = data as { papeis?: string[] } | null;
    const papeis = perfil?.papeis ?? [];
    if (papeis.length === 0) {
      navegar("/sem-acesso", { replace: true });
      return { ok: true };
    }
    navegar(rotaPedida(localizacao.state), { replace: true });
    return { ok: true };
  }

  return (
    <main>
      <LogoSistema nome="Promo Comex" />
      <h1>Entrar</h1>
      <FormularioEntrar aoEntrar={entrar} />
      <p>
        <Link to="/recuperar-senha">Esqueci a senha</Link>
      </p>
      <p>O acesso é por convite do administrador.</p>
    </main>
  );
}
