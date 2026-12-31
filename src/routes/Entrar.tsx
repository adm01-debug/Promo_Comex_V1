import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { FormularioEntrar, MENSAGEM_FALHA_ENTRAR } from "../features/acesso/FormularioEntrar";
import { LogoSistema } from "../features/acesso/LogoSistema";
import { useAuth } from "../features/acesso/hooks/useAuth";

/** Rota pedida antes do login; só caminho interno entra (E307: `?redirect=`). */
function rotaPedida(redirect: string | null): string {
  if (!redirect) return "/";
  const texto = redirect.startsWith("/") ? redirect : `/${redirect}`;
  // `//host` sairia do site: fica só o painel.
  return texto.startsWith("//") ? "/" : texto;
}

export default function Entrar() {
  const navegar = useNavigate();
  const [parametros] = useSearchParams();
  const { entrar } = useAuth();

  async function aoEntrar(
    email: string,
    senha: string,
  ): Promise<{ ok: true } | { ok: false; mensagem: string }> {
    const resultado = await entrar(email, senha);
    if (!resultado.ok) return { ok: false, mensagem: MENSAGEM_FALHA_ENTRAR };
    navegar(rotaPedida(parametros.get("redirect")), { replace: true });
    return { ok: true };
  }

  return (
    <main className="mx-auto flex min-h-screen max-w-md flex-col justify-center gap-4 p-6">
      <LogoSistema nome="Promo Comex" />
      <h1 className="text-2xl font-semibold">Entrar</h1>
      <FormularioEntrar aoEntrar={aoEntrar} />
      <p className="text-sm">
        <Link className="underline" to="/recuperar-senha">
          Esqueci a senha
        </Link>
      </p>
      <p className="text-sm text-muted-foreground">O acesso é por convite do administrador.</p>
    </main>
  );
}
