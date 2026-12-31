import { useNavigate } from "react-router-dom";
import { Button } from "../ui/button";
import { Alert, AlertDescription } from "../ui/alert";
import type { ErroDeApi } from "../../features/acesso/erros";
import { cn } from "../../lib/utils";
import { TEXTOS_ESTADO, texto } from "./textos";

/** A falha contada em português, com nova tentativa e o código para o suporte. */
export function EstadoErro({
  erro,
  oQueFalhou,
  aoTentarDeNovo,
  compacto = false,
  className,
}: {
  erro: ErroDeApi;
  oQueFalhou: string;
  aoTentarDeNovo?: () => void;
  compacto?: boolean;
  className?: string;
}) {
  const navegar = useNavigate();
  const voltar = () => {
    if (aoTentarDeNovo) aoTentarDeNovo();
    else navegar(0);
  };
  return (
    <Alert variant="destructive" className={cn(compacto ? "p-3" : undefined, className)}>
      <div className="flex flex-col gap-1">
        <p className={compacto ? "text-sm font-medium" : "font-medium"}>
          {texto(TEXTOS_ESTADO.erro.titulo, { oQue: oQueFalhou })}
        </p>
        <AlertDescription>{erro.mensagem}</AlertDescription>
        <div className={cn("flex items-center gap-3", compacto ? "mt-1" : "mt-2")}>
          <Button variant="outline" size="sm" onClick={voltar}>
            {TEXTOS_ESTADO.erro.tentarDeNovo}
          </Button>
          {erro.requestId && (
            <span className="text-xs text-muted-foreground">
              {texto(TEXTOS_ESTADO.erro.codigoSuporte, { codigo: erro.requestId })}
            </span>
          )}
        </div>
      </div>
    </Alert>
  );
}
