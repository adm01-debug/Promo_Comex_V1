import { useQuery } from "@tanstack/react-query";
import { clienteSupabase } from "../../../lib/supabase/cliente";
import { chaves } from "../../../lib/consultas/cliente";
import { useAuth } from "./useAuth";

export type Permissoes = {
  veFinanceiro: boolean;
  editaFinanceiro: boolean;
  veDadoBancario: boolean;
  podeForcarEtapa: boolean;
  podeConfigurar: boolean;
};

const NADA: Permissoes = {
  veFinanceiro: false,
  editaFinanceiro: false,
  veDadoBancario: false,
  podeForcarEtapa: false,
  podeConfigurar: false,
};

/** As cinco perguntas de negócio do banco, na ordem em que são chamadas. */
const FUNCOES = {
  veFinanceiro: "comex_ve_financeiro",
  editaFinanceiro: "comex_edita_financeiro",
  veDadoBancario: "comex_ve_dado_bancario",
  podeForcarEtapa: "comex_pode_forcar_etapa",
  podeConfigurar: "comex_pode_configurar",
} as const;

/**
 * E307 — uma chamada por função por sessão (o cache é infinito e a chave leva o
 * usuário). Enquanto carrega, tudo é falso: esconder é o lado seguro.
 */
export function usePermissoes(): Permissoes {
  const { user } = useAuth();
  const usuarioId = user?.id ?? "";
  const consulta = useQuery({
    queryKey: chaves.acesso.permissoes(usuarioId || "sem-sessao"),
    enabled: !!usuarioId,
    staleTime: Infinity,
    gcTime: Infinity,
    retry: 0,
    queryFn: async (): Promise<Permissoes> => {
      const supabase = clienteSupabase();
      if (!supabase) return NADA;
      const nomes = Object.entries(FUNCOES) as Array<[keyof Permissoes, string]>;
      const respostas = await Promise.all(nomes.map(([, funcao]) => supabase.rpc(funcao)));
      const resultado = { ...NADA };
      respostas.forEach((resposta, indice) => {
        if (resposta.error) return;
        const chave = nomes[indice][0];
        resultado[chave] = resposta.data === true;
      });
      return resultado;
    },
  });
  return consulta.data ?? NADA;
}
