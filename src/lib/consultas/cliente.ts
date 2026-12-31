import { QueryClient } from "@tanstack/react-query";

/**
 * Cache único das consultas (E306). Erro de rede não vira tentativa infinita:
 * três tentativas com espera crescente; dado de sessão nunca fica `stale` por acaso.
 */
export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 2,
      staleTime: 30_000,
      refetchOnWindowFocus: true,
    },
    mutations: { retry: 0 },
  },
});

/** Chaves das consultas, num lugar só para invalidar sem adivinhar strings. */
export const chaves = {
  acesso: {
    perfil: (usuarioId: string) => ["acesso", "perfil", usuarioId] as const,
    permissoes: (usuarioId: string) => ["acesso", "permissoes", usuarioId] as const,
  },
} as const;

/** Sai do sistema apagando tudo o que ficou em memória (E307, item 8). */
export function limparCacheDeConsultas(): void {
  queryClient.clear();
}
