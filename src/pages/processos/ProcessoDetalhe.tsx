import { Link, Outlet, useLocation, useParams } from "react-router-dom";
import { tituloDaRota } from "../../routes/tituloDaRota";

const ABAS = [
  ["resumo", "Resumo"],
  ["itens", "Itens"],
  ["pedidos", "Pedidos"],
  ["embarque", "Embarque"],
  ["documentos", "Documentos"],
  ["aduana", "Aduana"],
  ["financeiro", "Financeiro"],
  ["custos", "Custos"],
  ["qualidade", "Qualidade"],
  ["riscos", "Riscos"],
  ["checklist", "Checklist"],
  ["historico", "Histórico"],
] as const;

/** /processos/:id — rota-mãe das doze abas; a E308 só garante o esqueleto de navegação. */
export default function ProcessoDetalhe() {
  const { id } = useParams();
  const { pathname } = useLocation();
  return (
    <section className="space-y-4 p-4 md:p-6">
      <h1 className="text-xl font-semibold">
        {tituloDaRota("/processos/:id")}{" "}
        <span className="text-sm font-normal text-muted-foreground">{id}</span>
      </h1>
      <nav
        aria-label="Abas do processo"
        className="flex flex-wrap gap-1 border-b border-border pb-2"
      >
        {ABAS.map(([slug, nome]) => {
          const destino = `/processos/${id}/${slug}`;
          const ativa = pathname.endsWith(`/${slug}`);
          return (
            <Link
              key={slug}
              to={destino}
              aria-current={ativa ? "page" : undefined}
              className={
                ativa
                  ? "rounded-md bg-primary px-3 py-1 text-sm text-primary-foreground"
                  : "rounded-md px-3 py-1 text-sm hover:bg-accent"
              }
            >
              {nome}
            </Link>
          );
        })}
      </nav>
      <Outlet />
    </section>
  );
}
