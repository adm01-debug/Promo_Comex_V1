import { lerAmbiente } from "./lib/env";

export default function App() {
  const ambiente = lerAmbiente();
  const nome = ambiente.ok ? ambiente.valores.VITE_APP_NAME : "Promo Comex";

  return (
    <main>
      <h1>{nome}</h1>
      <p>Versão {__APP_VERSION__}</p>
      <p>Ambiente: {ambiente.ok ? ambiente.valores.VITE_APP_ENV : "não configurado"}</p>
      <p>Supabase: {ambiente.ok ? "configurado" : "não configurado"}</p>
      {!ambiente.ok && (
        <section>
          <h2>Variáveis que faltam</h2>
          <ul>
            {ambiente.faltando.map((nomeFaltando) => (
              <li key={nomeFaltando}>
                <code>{nomeFaltando}</code>
              </li>
            ))}
          </ul>
          <p>
            Copie <code>.env.example</code> para <code>.env.local</code> e preencha as variáveis
            públicas.
          </p>
        </section>
      )}
    </main>
  );
}
