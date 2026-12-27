import { z } from "zod";

// Só as sete variáveis públicas: as de servidor nunca chegam ao navegador.
const esquema = z.object({
  VITE_SUPABASE_URL: z.string().url({ message: "URL inválida" }),
  VITE_SUPABASE_PUBLISHABLE_KEY: z.string().min(1),
  VITE_APP_NAME: z.string().min(1).default("Promo Comex"),
  VITE_APP_ENV: z.string().min(1).default("development"),
  VITE_SENTRY_DSN: z.string().optional(),
  VITE_ENABLE_DEBUG: z
    .string()
    .transform((v) => v === "true")
    .default(false),
  VITE_MAPA_ESTILO_URL: z.string().optional(),
});

export type Ambiente = z.infer<typeof esquema>;

export type ResultadoAmbiente =
  | { ok: true; valores: Ambiente }
  | { ok: false; faltando: string[] };

const OBRIGATORIAS = ["VITE_SUPABASE_URL", "VITE_SUPABASE_PUBLISHABLE_KEY"] as const;

/**
 * Lê as variáveis públicas do ambiente. Devolve os nomes que faltam, nunca os valores.
 */
export function lerAmbiente(
  fonte: Record<string, string | undefined> = import.meta.env as unknown as Record<
    string,
    string | undefined
  >,
): ResultadoAmbiente {
  const faltando = OBRIGATORIAS.filter((nome) => !fonte[nome]);
  if (faltando.length > 0) return { ok: false, faltando: [...faltando] };

  const analise = esquema.safeParse(fonte);
  if (!analise.success) {
    return {
      ok: false,
      faltando: analise.error.issues
        .map((i) => String(i.path[0] ?? ""))
        .filter((nome) => nome.length > 0),
    };
  }
  return { ok: true, valores: analise.data };
}
