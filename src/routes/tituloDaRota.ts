import rotas from "../locales/pt/rotas.json";

const TITULOS = rotas as Record<string, string>;

/**
 * Título visível da rota. Lê o JSON direto porque a chave tem "/" e ":",
 * que o `t()` do i18next não aceita (E308).
 */
export function tituloDaRota(rota: string): string {
  const direto = TITULOS[rota];
  if (direto) return direto;
  const semBarraFinal = rota.replace(/\/+$/, "") || "/";
  return TITULOS[semBarraFinal] ?? rota;
}

/** Nome do documento: "<título> · <nome do app>". */
export function tituloDaAba(rota: string): string {
  const nome = (import.meta.env.VITE_APP_NAME as string | undefined) ?? "Promo Comex";
  return `${tituloDaRota(rota)} · ${nome}`;
}
