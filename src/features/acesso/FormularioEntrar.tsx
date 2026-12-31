import { useState, type FormEvent } from "react";

export type AoEntrar = (email: string, senha: string) => Promise<{ ok: true } | { ok: false; mensagem: string }>;

/** Mensagem única para qualquer falha de login: não revela se o e-mail existe. */
export const MENSAGEM_FALHA_ENTRAR = "E-mail ou senha incorretos.";

export function FormularioEntrar({ aoEntrar }: { aoEntrar: AoEntrar }) {
  const [email, setEmail] = useState("");
  const [senha, setSenha] = useState("");
  const [enviando, setEnviando] = useState(false);
  const [erro, setErro] = useState<string | null>(null);

  async function enviar(evento: FormEvent) {
    evento.preventDefault();
    setEnviando(true);
    setErro(null);
    try {
      const resultado = await aoEntrar(email.trim(), senha);
      if (!resultado.ok) setErro(resultado.mensagem);
    } finally {
      setEnviando(false);
    }
  }

  return (
    <form onSubmit={enviar} noValidate aria-label="Entrar">
      <label htmlFor="email">
        E-mail
        <input
          id="email"
          name="email"
          type="email"
          autoComplete="email"
          required
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
      </label>
      <label htmlFor="senha">
        Senha
        <input
          id="senha"
          name="senha"
          type="password"
          autoComplete="current-password"
          required
          value={senha}
          onChange={(e) => setSenha(e.target.value)}
        />
      </label>
      {erro && (
        <p role="alert">{erro}</p>
      )}
      <button type="submit" disabled={enviando || email.trim() === "" || senha === ""}>
        {enviando ? "Entrando…" : "Entrar"}
      </button>
    </form>
  );
}
