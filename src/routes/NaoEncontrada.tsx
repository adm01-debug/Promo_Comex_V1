import { Link } from "react-router-dom";

export default function NaoEncontrada() {
  return (
    <main>
      <h1>Página não encontrada</h1>
      <p>O endereço não existe ou foi movido.</p>
      <p>
        <Link to="/">Voltar ao painel</Link>
      </p>
    </main>
  );
}
