import type { ReactNode } from "react";
import { useNavigate } from "react-router-dom";
import { Button } from "../ui/button";
import { cn } from "../../lib/utils";

export type AcaoDoEstado =
  { rotulo: string; para?: string } | { rotulo: string; aoClicar: () => void };

function BotaoAcao({ acao, variante }: { acao: AcaoDoEstado; variante: "default" | "outline" }) {
  const navegar = useNavigate();
  if ("para" in acao && acao.para) {
    return (
      <Button variant={variante} onClick={() => navegar(acao.para as string)}>
        {acao.rotulo}
      </Button>
    );
  }
  const aoClicar = "aoClicar" in acao ? acao.aoClicar : undefined;
  return (
    <Button variant={variante} onClick={aoClicar}>
      {acao.rotulo}
    </Button>
  );
}

/** Nada por aqui: a frase é específica da tela e vem de quem chama. */
export function EstadoVazio({
  titulo,
  descricao,
  acao,
  acaoSecundaria,
  icone,
  compacto = false,
  className,
}: {
  titulo: string;
  descricao: string;
  acao?: AcaoDoEstado;
  acaoSecundaria?: AcaoDoEstado;
  icone?: ReactNode;
  compacto?: boolean;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "flex flex-col items-center justify-center gap-2 rounded-lg border border-dashed border-border text-center",
        compacto ? "p-4" : "p-8",
        className,
      )}
    >
      {icone && <div aria-hidden>{icone}</div>}
      <h2 className={compacto ? "text-sm font-semibold" : "text-base font-semibold"}>{titulo}</h2>
      <p className="text-sm text-muted-foreground">{descricao}</p>
      {(acao || acaoSecundaria) && (
        <div className="mt-1 flex gap-2">
          {acao && <BotaoAcao acao={acao} variante="default" />}
          {acaoSecundaria && <BotaoAcao acao={acaoSecundaria} variante="outline" />}
        </div>
      )}
    </div>
  );
}
