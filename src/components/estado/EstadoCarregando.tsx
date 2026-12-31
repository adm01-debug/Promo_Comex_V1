import { Skeleton } from "../ui/skeleton";
import { cn } from "../../lib/utils";
import { TEXTOS_ESTADO, texto } from "./textos";

export type FormatoEstado =
  "tabela" | "lista" | "cartoes" | "formulario" | "detalhe" | "kanban" | "painel";

const LINHAS: Record<FormatoEstado, number> = {
  tabela: 8,
  lista: 6,
  cartoes: 6,
  formulario: 5,
  detalhe: 4,
  kanban: 12,
  painel: 4,
};

/** Esqueleto com a forma do conteúdo. Gira só o aviso: `prefers-reduced-motion` desliga o pulso. */
export function EstadoCarregando({
  formato = "lista",
  oQue = "os dados",
  compacto = false,
  className,
}: {
  formato?: FormatoEstado;
  oQue?: string;
  compacto?: boolean;
  className?: string;
}) {
  const altura = compacto ? "h-2.5" : "h-3";
  const conteudo =
    formato === "cartoes" || formato === "kanban" ? (
      <div
        className={cn("grid gap-2", compacto ? "grid-cols-2" : "grid-cols-2 md:grid-cols-4")}
        aria-hidden
      >
        {Array.from({ length: LINHAS[formato] }, (_, i) => (
          <Skeleton key={i} className={compacto ? "h-12" : "h-20"} />
        ))}
      </div>
    ) : formato === "formulario" ? (
      <div className="space-y-3" aria-hidden>
        {Array.from({ length: LINHAS.formulario }, (_, i) => (
          <div key={i} className="space-y-1">
            <Skeleton className={`${altura} w-24`} />
            <Skeleton className={compacto ? "h-6" : "h-9"} />
          </div>
        ))}
      </div>
    ) : formato === "painel" ? (
      <div className="space-y-3" aria-hidden>
        <div className={cn("grid gap-2", compacto ? "grid-cols-2" : "grid-cols-2 md:grid-cols-4")}>
          {Array.from({ length: 4 }, (_, i) => (
            <Skeleton key={i} className={compacto ? "h-10" : "h-20"} />
          ))}
        </div>
        <Skeleton className={compacto ? "h-24" : "h-48"} />
      </div>
    ) : formato === "detalhe" ? (
      <div className="space-y-2" aria-hidden>
        <Skeleton className={compacto ? "h-5 w-1/3" : "h-7 w-1/3"} />
        {Array.from({ length: LINHAS.detalhe }, (_, i) => (
          <Skeleton key={i} className={`${altura} w-full`} />
        ))}
      </div>
    ) : (
      <div className="space-y-2" aria-hidden>
        <Skeleton className={compacto ? "h-6" : "h-9"} />
        {Array.from({ length: LINHAS[formato] }, (_, i) => (
          <Skeleton key={i} className={compacto ? "h-5" : "h-8"} />
        ))}
      </div>
    );

  return (
    <div role="status" aria-busy="true" className={cn("w-full", className)}>
      <span className="sr-only">{texto(TEXTOS_ESTADO.carregando, { oQue })}</span>
      {conteudo}
    </div>
  );
}
