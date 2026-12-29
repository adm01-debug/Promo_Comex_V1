/**
 * Nível de log, truncamento sem quebrar par substituto e redação de contexto.
 *
 * O nível vem de `LOG_LEVEL` (padrão `info`); valor desconhecido cai no padrão.
 * `safeTruncate` corta sem gerar `U+FFFD` quando o corte cai entre um high e um
 * low surrogate, e `redactContext` mascara, em qualquer profundidade, as chaves
 * sensíveis que o contrato de log proíbe (conta, swift, token, senha, secret...).
 */

export type CanonicalLogLevel = "info" | "warn" | "error" | "debug";

export const CANONICAL_LEVELS: readonly CanonicalLogLevel[] = ["info", "warn", "error", "debug"];

export const DEFAULT_LEVEL: CanonicalLogLevel = "info";

/** Nível efetivo: `LOG_LEVEL` quando é um nível conhecido, senão `info`. */
export function nivelDoAmbiente(
  env: (nome: string) => string | undefined = Deno.env.get,
): CanonicalLogLevel {
  return normalizeLevel(env("LOG_LEVEL"));
}

/** Mapeia qualquer entrada para um nível canônico; o que não reconhece vira `info`. */
export function normalizeLevel(input: unknown): CanonicalLogLevel {
  if (typeof input !== "string") return DEFAULT_LEVEL;
  const s = input.toLowerCase().trim();
  if (s === "") return DEFAULT_LEVEL;
  if (s === "warning") return "warn";
  return (CANONICAL_LEVELS as readonly string[]).includes(s)
    ? (s as CanonicalLogLevel)
    : DEFAULT_LEVEL;
}

/** Trunca uma string em `maxUnits` code units sem deixar um surrogate solto. */
export function safeTruncate(input: string, maxUnits: number): string {
  if (input.length <= maxUnits) return input;
  let fim = maxUnits;
  const codigo = input.charCodeAt(fim - 1);
  if (codigo >= 0xd800 && codigo <= 0xdbff) fim -= 1;
  return input.slice(0, fim);
}

/** Teto do contexto serializado, em bytes UTF-8. */
export const MAX_CONTEXT_BYTES = 8 * 1024;

/** Profundidade máxima da redação; abaixo dela o valor vira marcador. */
const MAX_REDACT_DEPTH = 8;

export const MARCADOR_REDACAO = "[REDACTED]";

/**
 * Trechos de nome de chave que nunca aparecem em log. Além de segredo e
 * credencial, cobre o dado bancário que o contrato manda mascarar.
 */
export const TRECHOS_SENSIVEIS: readonly string[] = [
  "password",
  "senha",
  "token",
  "secret",
  "apikey",
  "api_key",
  "authorization",
  "cookie",
  "conta",
  "swift",
  "beneficiario",
  "agencia",
  "iban",
];

export function chaveSensivel(chave: string): boolean {
  const baixa = chave.toLowerCase();
  return TRECHOS_SENSIVEIS.some((t) => baixa.includes(t));
}

const ehObjetoSimples = (valor: unknown): valor is Record<string, unknown> => {
  if (typeof valor !== "object" || valor === null) return false;
  const proto = Object.getPrototypeOf(valor);
  return proto === Object.prototype || proto === null;
};

/**
 * Mascara as chaves sensíveis em objetos e vetores aninhados. Valor que não é
 * objeto simples (Date, Error, Map) volta como está: reconstruí-lo perderia o
 * diagnóstico.
 */
export function redactContext(valor: unknown, profundidade = 0): unknown {
  if (profundidade >= MAX_REDACT_DEPTH) return "[TRUNCATED]";
  if (Array.isArray(valor)) return valor.map((item) => redactContext(item, profundidade + 1));
  if (!ehObjetoSimples(valor)) return valor;

  const limpo: Record<string, unknown> = {};
  for (const [chave, item] of Object.entries(valor)) {
    limpo[chave] = chaveSensivel(chave) ? MARCADOR_REDACAO : redactContext(item, profundidade + 1);
  }
  return limpo;
}

/**
 * Redige e limita o contexto ao teto de bytes. Passando do teto, o conteúdo é
 * descartado com marcador: melhor perder o detalhe que deixar um cliente gravar
 * payload ilimitado.
 */
export function clampContext(contexto: Record<string, unknown>): Record<string, unknown> {
  const redigido = redactContext(contexto) as Record<string, unknown>;
  let bytes: number;
  try {
    bytes = new TextEncoder().encode(JSON.stringify(redigido)).length;
  } catch {
    return { _dropped: true, _reason: "not-serializable" };
  }
  if (bytes <= MAX_CONTEXT_BYTES) return redigido;
  return { _dropped: true, _reason: "too-large", _bytes: bytes };
}
