import { useNavigate } from "react-router-dom";
import { Button } from "../ui/button";
import type { AppRole } from "../../routes/papeisPorRota";
import { ROTULO_DO_PAPEL } from "../../features/acesso/types/authRoles";
import { cn } from "../../lib/utils";
import { TEXTOS_ESTADO, texto } from "./textos";

/** O papel de quem está logado não alcança esta tela: diz quem pode e como pedir. */
export function EstadoSemPermissao({
  papeisQuePodem,
  compacto = false,
  className,
}: {
  papeisQuePodem?: readonly AppRole[];
  compacto?: boolean;
  className?: string;
}) {
  const navegar = useNavigate();
  const rotulos = (papeisQuePodem ?? []).map((papel) => ROTULO_DO_PAPEL[papel] ?? papel).join(", ");
  return (
    <div
      className={cn(
        "flex flex-col items-center justify-center gap-2 rounded-lg border border-border bg-card text-center",
        compacto ? "p-4" : "p-8",
        className,
      )}
      role="region"
      aria-label={TEXTOS_ESTADO.semPermissao.titulo}
    >
      <h2 className={compacto ? "text-sm font-semibold" : "text-base font-semibold"}>
        {TEXTOS_ESTADO.semPermissao.titulo}
      </h2>
      {rotulos && (
        <p className="text-sm text-muted-foreground">
          {texto(TEXTOS_ESTADO.semPermissao.quemPode, { papeis: rotulos })}
        </p>
      )}
      <p className="text-sm text-muted-foreground">{TEXTOS_ESTADO.semPermissao.pedirLiberacao}</p>
      <Button variant="outline" className="mt-1" onClick={() => navegar("/")}>
        {TEXTOS_ESTADO.semPermissao.voltarAoPainel}
      </Button>
    </div>
  );
}
