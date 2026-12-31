import { vi } from "vitest";

/**
 * Cliente Supabase de teste: o mínimo que `useAuth`/`usePermissoes` usam, sem
 * rede. O comportamento de cada resposta é definido no próprio teste.
 */
export type ClienteFalso = {
  rpc: ReturnType<typeof vi.fn>;
  auth: {
    getSession: ReturnType<typeof vi.fn>;
    onAuthStateChange: ReturnType<typeof vi.fn>;
    refreshSession: ReturnType<typeof vi.fn>;
    signInWithPassword: ReturnType<typeof vi.fn>;
    signOut: ReturnType<typeof vi.fn>;
  };
};

export type OpcoesClienteFalso = {
  session?: { user: { id: string; email?: string } } | null;
  /** Ausente = `{ data: true, error: null }` (as cinco funções de permissão). */
  respostasRpc?: Record<string, { data?: unknown; error?: { message: string } | null } | undefined>;
};

export function criarClienteFalso(opcoes: OpcoesClienteFalso = {}): ClienteFalso {
  const session = (opcoes.session ?? null) as never;
  const respostas = opcoes.respostasRpc ?? {};
  const rpc = vi.fn(async (nome: string) => {
    if (Object.prototype.hasOwnProperty.call(respostas, nome)) return respostas[nome];
    return { data: true, error: null };
  });
  const auth = {
    getSession: vi.fn(async () => ({ data: { session } })),
    onAuthStateChange: vi.fn(() => ({ data: { subscription: { unsubscribe: vi.fn() } } })),
    refreshSession: vi.fn(async () => ({ data: { session } })),
    signInWithPassword: vi.fn(async () => ({ error: null })),
    signOut: vi.fn(async () => ({ error: null })),
  };
  return { rpc, auth };
}

const UUID_EMPRESA_PADRAO = "11111111-1111-4111-8111-111111111111";
const UUID_USUARIO_PADRAO = "22222222-2222-4222-8222-222222222222";

export const UUID_USUARIO = UUID_USUARIO_PADRAO;
export const UUID_EMPRESA = UUID_EMPRESA_PADRAO;

/** Perfil no formato exato de `perfil_atual()` no banco (uuid real, não texto curto). */
export function perfilFalso(
  papeis: string[] = ["viewer"],
  empresas: Array<{ tenant_id: string; nome: string }> = [
    { tenant_id: UUID_EMPRESA_PADRAO, nome: "Promo Brindes" },
  ],
  tenantId: string | null = empresas[0]?.tenant_id ?? null,
) {
  return {
    usuario_id: UUID_USUARIO_PADRAO,
    nome: "Pessoa de Teste",
    email: "pessoa@comex.test",
    papeis,
    tenant_id: tenantId,
    empresas,
  };
}

export function respostasDePerfil(
  perfil: unknown,
): Record<string, { data?: unknown; error?: null }> {
  return { perfil_atual: { data: perfil, error: null } };
}
