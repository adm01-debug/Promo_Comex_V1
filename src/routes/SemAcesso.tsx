import { Link } from "react-router-dom";

export default function SemAcesso() {
  return (
    <main>
      <h1>Sem acesso</h1>
      <p>
        Sua conta ainda não tem liberação no Promo Comex. Peça ao administrador do sistema para incluir
        o seu perfil de acesso.
      </p>
      <p>
        <Link to="/entrar">Sair e entrar com outra conta</Link>
      </p>
    </main>
  );
}
