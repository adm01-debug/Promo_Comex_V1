import type { ReactNode } from "react";
import type { UseQueryResult } from "@tanstack/react-query";
import type { AppRole } from "../../routes/papeisPorRota";
import { ehSemPermissao, paraErroDeApi } from "../../features/acesso/erros";
import { EstadoCarregando, type FormatoEstado } from "./EstadoCarregando";
import { EstadoErro } from "./EstadoErro";
import { EstadoSemPermissao } from "./EstadoSemPermissao";
import { EstadoVazio, type AcaoDoEstado } from "./EstadoVazio";
import type { ErroDeApi } from "../../features/acesso/erros";

export type ConsultaQualquer<T> = Pick<
  UseQueryResult<T, unknown>,
  "isPending" | "isError" | "error" | "data" | "refetch" | "isFetching"
>;

export type PropsEstadoVazio = {
  titulo: string;
  descricao: string;
  acao?: AcaoDoEstado;
  acaoSecundaria?: AcaoDoEstado;
  icone?: ReactNode;
};

/** Vazio por padrão: nulo, lista sem itens ou objeto sem nenhum campo preenchido. */
export function estaVazioPorPadrao(dado: unknown): boolean {
  if (dado === null || dado === undefined) return true;
  if (Array.isArray(dado)) return dado.length === 0;
  if (typeof dado === "object") return Object.keys(dado as object).length === 0;
  return false;
}

/**
 * Decide o que mostrar, nesta ordem: carregando → sem permissão → erro → vazio → conteúdo (E310).
 * Enquanto refaz a busca com dado anterior, mantém o conteúdo e marca `aria-busy`.
 */
export function ConteudoComEstados<T>({
  consulta,
  formato = "lista",
  vazio,
  estaVazio = estaVazioPorPadrao,
  oQueFalhou,
  papeisQuePodem,
  compacto = false,
  children,
}: {
  consulta: ConsultaQualquer<T>;
  formato?: FormatoEstado;
  vazio: PropsEstadoVazio;
  estaVazio?: (dado: T | undefined) => boolean;
  oQueFalhou: string;
  papeisQuePodem?: readonly AppRole[];
  compacto?: boolean;
  children: (dado: T) => ReactNode;
}) {
  if (consulta.isPending) return <EstadoCarregando formato={formato} oQue={oQueFalhou} compacto={compacto} />;

  if (consulta.isError) {
    const erro = paraErroDeApi(consulta.error as { message?: string; code?: string; status?: number });
    if (ehSemPermissao(erro)) return <EstadoSemPermissao papeisQuePodem={papeisQuePodem} compacto={compacto} />;
    return (
      <EstadoErro
        erro={erro as ErroDeApi}
        oQueFalhou={oQueFalhou}
        aoTentarDeNovo={() => void consulta.refetch()}
        compacto={compacto}
      />
    );
  }

  if (estaVazio(consulta.data)) return <EstadoVazio {...vazio} compacto={compacto} />;

  return (
    <div aria-busy={consulta.isFetching ? "true" : undefined} className="relative">
      {children(consulta.data as T)}
    </div>
  );
}
