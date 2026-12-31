import { createClient, type SupabaseClient } from "@supabase/supabase-js";
import { lerAmbiente } from "../../lib/env";

let instancia: SupabaseClient | null = null;

/** Cliente único do navegador, criado só quando as variáveis públicas existem. */
export function clienteSupabase(): SupabaseClient | null {
  if (instancia) return instancia;
  if (import.meta.env.MODE === "test") return null;
  const ambiente = lerAmbiente();
  if (!ambiente.ok) return null;
  instancia = createClient(ambiente.valores.VITE_SUPABASE_URL, ambiente.valores.VITE_SUPABASE_PUBLISHABLE_KEY, {
    auth: { persistSession: true, autoRefreshToken: true },
  });
  return instancia;
}

/** Só para testes: devolve o singleton ao estado inicial. */
export function zerarClienteSupabase(): void {
  instancia = null;
}
