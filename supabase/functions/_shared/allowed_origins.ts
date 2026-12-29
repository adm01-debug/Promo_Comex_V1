/**
 * Lista de origens autorizadas (E221).
 *
 * A lista vem de `ALLOWED_ORIGINS`, separada por vírgula. Sem a variável, só
 * `localhost` e `127.0.0.1` passam. O valor `*` nunca é devolvido, em nenhum
 * ambiente: se alguém o colocar na lista, ele é descartado.
 *
 * Nenhum erro é lançado ao importar o módulo sem a variável: a lista é lida na
 * chamada, para os testes rodarem.
 */

const LOCALHOST = /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

/** Normaliza uma origem: minúscula, sem barra final. */
export function normalizarOrigem(origem: string): string {
  return origem.trim().toLowerCase().replace(/\/+$/, "");
}

/** Origens lidas da variável de ambiente, sem `*` e sem repetição. */
export function origensPermitidas(): string[] {
  const bruto = Deno.env.get("ALLOWED_ORIGINS") ?? "";
  const lista = bruto
    .split(",")
    .map(normalizarOrigem)
    .filter((o) => o.length > 0 && o !== "*");
  return [...new Set(lista)];
}

/**
 * A origem de onde veio a requisição está autorizada?
 *
 * A lista explícita tem precedência; `localhost` e `127.0.0.1` passam sempre,
 * inclusive quando a variável não está configurada.
 */
export function origemPermitida(
  origem: string | null | undefined,
  permitidas: string[] = origensPermitidas(),
): boolean {
  if (!origem) return false;
  const normal = normalizarOrigem(origem);
  if (normal.length === 0 || normal === "*") return false;
  if (permitidas.includes(normal)) return true;
  return LOCALHOST.test(normal);
}
