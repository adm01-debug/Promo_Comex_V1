const ambiente = import.meta.env.VITE_APP_ENV ?? "desenvolvimento";
const nome = import.meta.env.VITE_APP_NAME ?? "Promo Comex";
const supabaseConfigurado = Boolean(
  import.meta.env.VITE_SUPABASE_URL && import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY,
);

export default function App() {
  return (
    <main>
      <h1>{nome}</h1>
      <p>Versão {__APP_VERSION__}</p>
      <p>Ambiente: {ambiente}</p>
      <p>Supabase: {supabaseConfigurado ? "configurado" : "não configurado"}</p>
    </main>
  );
}
