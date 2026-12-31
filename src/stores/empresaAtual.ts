import { create } from "zustand";
import { persist } from "zustand/middleware";

export type Empresa = { tenant_id: string; nome: string };

type EstadoEmpresa = {
  /** Empresa escolhida pela pessoa; `null` quando ainda não houve escolha. */
  tenantId: string | null;
  empresa: Empresa | null;
  escolher: (empresa: Empresa) => void;
  limpar: () => void;
};

/**
 * Empresa atual como filtro padrão das listas (E307). O isolamento continua
 * sendo do RLS, por grupo de empresas: trocar aqui não abre dado novo.
 */
export const useEmpresaAtual = create<EstadoEmpresa>()(
  persist(
    (set) => ({
      tenantId: null,
      empresa: null,
      escolher: (empresa) => set({ tenantId: empresa.tenant_id, empresa }),
      limpar: () => set({ tenantId: null, empresa: null }),
    }),
    {
      name: "comex.empresa-atual",
      partialize: (estado) => ({ tenantId: estado.tenantId, empresa: estado.empresa }),
    },
  ),
);

/** A empresa salva só vale se ainda estiver entre as empresas do perfil. */
export function empresaValida(empresa: Empresa | null, empresas: Empresa[]): Empresa | null {
  if (!empresa) return null;
  return empresas.find((e) => e.tenant_id === empresa.tenant_id) ?? null;
}
