/**
 * Erro no formato que as telas entendem (E305/E310): mensagem já em português,
 * código HTTP/função e o identificador da requisição para o suporte.
 */
export type ErroDeApi = {
  mensagem: string;
  codigo?: string;
  httpStatus?: number;
  requestId?: string;
};

type ErroQualquer =
  | { message?: string; code?: string; status?: number; details?: string; hint?: string }
  | null
  | undefined;

/** Converte o erro do Supabase no `ErroDeApi`, sem vazar nome de tabela nem SQL. */
export function paraErroDeApi(erro: ErroQualquer): ErroDeApi {
  const status = typeof erro?.status === "number" ? erro.status : undefined;
  const codigo = erro?.code ?? (status ? String(status) : undefined);
  return {
    mensagem: traduzirErro(erro),
    codigo,
    httpStatus: status,
    requestId: lerRequestId(erro),
  };
}

/** Frase pronta para a tela. Nunca mostra SQL, pilha nem nome de tabela. */
export function traduzirErro(erro: ErroQualquer): string {
  const codigo = erro?.code ?? "";
  if (codigo === "42501" || erro?.status === 401 || erro?.status === 403) {
    return "Você não tem permissão para ver este conteúdo.";
  }
  if (codigo === "PGRST116") return "O registro pedido não existe mais.";
  if (codigo === "23505") return "Já existe um registro com esses dados.";
  if (codigo === "23503")
    return "O registro está sendo usado por outro cadastro e não pode ser alterado.";
  if (codigo === "PGRST301" || erro?.status === 5) return "A sessão expirou. Entre novamente.";
  if (typeof navigator !== "undefined" && navigator.onLine === false)
    return "Sem conexão com a internet.";
  return "O sistema não conseguiu concluir a operação. Tente de novo.";
}

/** Id de requisição que a borda devolve no `details` (formato `requestId=…`). */
function lerRequestId(erro: ErroQualquer): string | undefined {
  const fonte = `${erro?.details ?? ""} ${erro?.hint ?? ""} ${erro?.message ?? ""}`;
  const achado = fonte.match(/(?:request[-_ ]?id|req(?:uest)?)[=:\s]+([A-Za-z0-9-]{6,})/i);
  return achado?.[1];
}

/** Verdadeiro quando o erro significa "seu papel não lê isto" (E310). */
export function ehSemPermissao(erro: ErroDeApi | null | undefined): boolean {
  if (!erro) return false;
  return erro.codigo === "42501" || erro.httpStatus === 401 || erro.httpStatus === 403;
}
