import comum from "../../locales/pt/comum.json";

/** Substitui `{{chave}}` no texto do JSON (sem depender do i18next, que chega na E303). */
export function texto(modelo: string, valores: Record<string, string | number> = {}): string {
  return modelo.replace(/\{\{(\w+)\}\}/g, (_, chave: string) => String(valores[chave] ?? ""));
}

export const TEXTOS_ESTADO = comum.estado;
export const TEXTOS_PROVISORIA = comum.provisoria;
