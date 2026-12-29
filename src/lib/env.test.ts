import { describe, expect, it } from "vitest";
import { lerAmbiente } from "./env";

describe("lerAmbiente", () => {
  it("devolve ok: false com os dois nomes obrigatórios quando nada está definido", () => {
    const r = lerAmbiente({});
    expect(r.ok).toBe(false);
    if (!r.ok) {
      expect(r.faltando).toEqual(["VITE_SUPABASE_URL", "VITE_SUPABASE_PUBLISHABLE_KEY"]);
    }
  });

  it("devolve ok: false citando só o nome que falta", () => {
    const r = lerAmbiente({ VITE_SUPABASE_URL: "https://exemplo.supabase.co" });
    expect(r.ok).toBe(false);
    if (!r.ok) expect(r.faltando).toEqual(["VITE_SUPABASE_PUBLISHABLE_KEY"]);
  });

  it("aplica os padrões das opcionais quando as obrigatórias existem", () => {
    const r = lerAmbiente({
      VITE_SUPABASE_URL: "https://exemplo.supabase.co",
      VITE_SUPABASE_PUBLISHABLE_KEY: "sb_publishable_x",
    });
    expect(r.ok).toBe(true);
    if (r.ok) {
      expect(r.valores.VITE_APP_NAME).toBe("Promo Comex");
      expect(r.valores.VITE_APP_ENV).toBe("development");
      expect(r.valores.VITE_ENABLE_DEBUG).toBe(false);
    }
  });

  it("converte VITE_ENABLE_DEBUG=true em booleano", () => {
    const r = lerAmbiente({
      VITE_SUPABASE_URL: "https://exemplo.supabase.co",
      VITE_SUPABASE_PUBLISHABLE_KEY: "sb_publishable_x",
      VITE_ENABLE_DEBUG: "true",
    });
    expect(r.ok).toBe(true);
    if (r.ok) expect(r.valores.VITE_ENABLE_DEBUG).toBe(true);
  });

  it("rejeita URL inválida citando o nome", () => {
    const r = lerAmbiente({
      VITE_SUPABASE_URL: "não é url",
      VITE_SUPABASE_PUBLISHABLE_KEY: "sb_publishable_x",
    });
    expect(r.ok).toBe(false);
    if (!r.ok) expect(r.faltando).toContain("VITE_SUPABASE_URL");
  });

  it("nunca devolve valor de segredo na lista de faltantes", () => {
    const r = lerAmbiente({ VITE_SUPABASE_URL: "nao-e-url", VITE_SUPABASE_PUBLISHABLE_KEY: "" });
    if (!r.ok) expect(r.faltando.join(" ")).not.toContain("nao-e-url");
  });
});
