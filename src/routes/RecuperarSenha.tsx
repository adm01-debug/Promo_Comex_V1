import { useState, type FormEvent } from "react";
import { Link } from "react-router-dom";
import { clienteSupabase } from "../lib/supabase/cliente";

export const MENSAGEM_ENVIO =
  "Se o e-mail estiver cadastrado, você receberá um link para redefinir a senha.";

export default function RecuperarSenha() {
  const [email, setEmail] = useState("");
  const [enviado, setEnviado] = useState(false);
  const [enviando, setEnviando] = useState(false);

  async function enviar(evento: FormEvent) {
    evento.preventDefault();
    setEnviando(true);
    try {
      const supabase = clienteSupabase();
      if (supabase) {
        await supabase.auth.resetPasswordForEmail(email.trim(), {
          redirectTo: `${window.location.origin}/definir-senha`,
        });
      }
    } finally {
      setEnviando(false);
      setEnviado(true);
    }
  }

  return (
    <main>
      <h1>Recuperar senha</h1>
      {enviado ? (
        <p role="status">{MENSAGEM_ENVIO}</p>
      ) : (
        <form onSubmit={enviar} noValidate aria-label="Recuperar senha">
          <label htmlFor="email-recuperar">
            E-mail
            <input
              id="email-recuperar"
              name="email"
              type="email"
              autoComplete="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />
          </label>
          <button type="submit" disabled={enviando || email.trim() === ""}>
            {enviando ? "Enviando…" : "Enviar link"}
          </button>
        </form>
      )}
      <p>
        <Link to="/entrar">Voltar para entrar</Link>
      </p>
    </main>
  );
}
