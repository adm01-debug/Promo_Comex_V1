import type { AppRole } from "../../../routes/papeisPorRota";

export type { AppRole };

/** Nome do papel em português, do jeito que aparece na tela. */
export const ROTULO_DO_PAPEL: Record<AppRole, string> = {
  admin: "administrador",
  coordinator: "coordenador",
  buyer: "comprador",
  finance: "financeiro",
  viewer: "leitor",
  diretor: "diretor",
  assistente: "assistente",
};

export const PAPEIS_CONHECIDOS = Object.keys(ROTULO_DO_PAPEL) as AppRole[];

export function ehPapel(valor: string): valor is AppRole {
  return (PAPEIS_CONHECIDOS as string[]).includes(valor);
}
