import { useState, type FormEvent } from "react";
import { Link } from "react-router-dom";
import { clienteSupabase } from "../lib/supabase/cliente";

export const TAMANHO_MINIMO_SENHA = 10;

export default function DefinirSenha() {
  const [senha, setSenha] = useState("");
  const [confirmacao, setConfirmacao] = useState("");
  const [erro, setErro] = useState<string | null>(null);
  const [salvo, setSalvo] = useState(false);
  const [salvando, setSalvando] = useState(false);

  async function salvar(evento: FormEvent) {
    evento.preventDefault();
    setErro(null);
    if (senha.length < TAMANHO_MINIMO_SENHA) {
      setErro(`A senha precisa de pelo menos ${TAMANHO_MINIMO_SENHA} caracteres.`);
      return;
    }
    if (senha !== confirmacao) {
      setErro("As duas senhas precisam ser iguais.");
      return;
    }
    const supabase = clienteSupabase();
    if (!supabase) {
      setErro("Sistema sem configuração do Supabase.");
      return;
    }
    setSalvando(true);
    try {
      const { error } = await supabase.auth.updateUser({ password: senha });
      if (error) {
        setErro("O link venceu ou já foi usado. Peça um novo em “Recuperar senha”.");
        return;
      }
      setSalvo(true);
    } finally {
      setSalvando(false);
    }
  }

  return (
    <main>
      <h1>Definir senha</h1>
      {salvo ? (
        <p role="status">
          Senha definida. <Link to="/entrar">Entrar</Link>
        </p>
      ) : (
        <form onSubmit={salvar} noValidate aria-label="Definir senha">
          <label htmlFor="senha-nova">
            Nova senha
            <input
              id="senha-nova"
              name="senha"
              type="password"
              autoComplete="new-password"
              minLength={TAMANHO_MINIMO_SENHA}
              required
              value={senha}
              onChange={(e) => setSenha(e.target.value)}
            />
          </label>
          <label htmlFor="senha-confirmar">
            Repita a senha
            <input
              id="senha-confirmar"
              name="confirmacao"
              type="password"
              autoComplete="new-password"
              required
              value={confirmacao}
              onChange={(e) => setConfirmacao(e.target.value)}
            />
          </label>
          {erro && <p role="alert">{erro}</p>}
          <button type="submit" disabled={salvando || senha === "" || confirmacao === ""}>
            {salvando ? "Salvando…" : "Definir senha"}
          </button>
          <p>
            <Link to="/recuperar-senha">Pedir outro link</Link>
          </p>
        </form>
      )}
      <p>
        <Link to="/entrar">Voltar para entrar</Link>
      </p>
    </main>
  );
}
