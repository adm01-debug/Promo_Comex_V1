import { Suspense, type ReactNode } from "react";

export type FormatoEsqueleto = "dashboard" | "table" | "kanban" | "form";

/** Esqueleto com a forma do conteúdo que vai chegar (regra das telas: nada de giro sozinho). */
function Esqueleto({ formato }: { formato: FormatoEsqueleto }) {
  const bloco = "rounded-md bg-muted motion-reduce:animate-none animate-pulse";
  if (formato === "table") {
    return (
      <div className="space-y-2" aria-hidden>
        <div className={`${bloco} h-9 w-full`} />
        {Array.from({ length: 6 }, (_, i) => (
          <div key={i} className={`${bloco} h-8 w-full`} />
        ))}
      </div>
    );
  }
  if (formato === "kanban") {
    return (
      <div className="grid grid-cols-2 gap-3 md:grid-cols-4" aria-hidden>
        {Array.from({ length: 4 }, (_, coluna) => (
          <div key={coluna} className="space-y-2">
            <div className={`${bloco} h-7 w-2/3`} />
            {Array.from({ length: 3 }, (_, card) => (
              <div key={card} className={`${bloco} h-20 w-full`} />
            ))}
          </div>
        ))}
      </div>
    );
  }
  if (formato === "form") {
    return (
      <div className="max-w-xl space-y-3" aria-hidden>
        {Array.from({ length: 4 }, (_, i) => (
          <div key={i} className="space-y-1">
            <div className={`${bloco} h-4 w-24`} />
            <div className={`${bloco} h-9 w-full`} />
          </div>
        ))}
        <div className={`${bloco} h-9 w-32`} />
      </div>
    );
  }
  return (
    <div className="space-y-4" aria-hidden>
      <div className="grid grid-cols-1 gap-3 md:grid-cols-4">
        {Array.from({ length: 4 }, (_, i) => (
          <div key={i} className={`${bloco} h-24 w-full`} />
        ))}
      </div>
      <div className={`${bloco} h-64 w-full`} />
    </div>
  );
}

/** Segura a página durante o carregamento do pedaço de tela (E308). */
export function RouteSkeleton({
  children,
  variant = "dashboard",
}: {
  children: ReactNode;
  variant?: FormatoEsqueleto;
}) {
  return (
    <Suspense
      fallback={
        <div className="p-4 md:p-6" role="status" aria-busy="true">
          <span className="sr-only">Carregando tela…</span>
          <Esqueleto formato={variant} />
        </div>
      }
    >
      {children}
    </Suspense>
  );
}
