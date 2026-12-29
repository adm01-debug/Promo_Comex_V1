/**
 * Autenticação das funções de borda (E222).
 *
 * Autorização de usuário, papel e empresa; segredo de rotina para cron. O contrato
 * é a seção 1 de `plano/contrato/integracoes.md`.
 *
 * Regras que valem em todo este arquivo:
 *
 * - A empresa sai sempre do vínculo do usuário (`user_tenants`). O cabeçalho
 *   `x-tenant-id` não é lido: foi abolido no molde e aqui não volta.
 * - Papel, empresa e usuário nunca vêm do corpo da requisição.
 * - Segredo vazio conta como ausente: variável vazia contra cabeçalho vazio nunca
 *   passa.
 * - A mensagem de erro não diz se o usuário existe nem qual papel faltou.
 * - Nada aqui imprime valor de variável de ambiente.
 */
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { clienteDoUsuario } from "./clients.ts";
import { jsonResponse } from "./http.ts";

/**
 * Valores do enum `public.app_role` do banco.
 *
 * A E038 gera as constantes dos domínios do contrato; `app_role` é enum do
 * Postgres e não aparece lá. Esta é a única cópia no código da borda: cada valor
 * traz o nome da tabela e da coluna de origem, e
 * `supabase/tests/funcoes_autorizacao.test.sql` reprova se o banco divergir.
 */
export const PAPEIS = [
  "admin",
  "coordinator",
  "buyer",
  "finance",
  "viewer",
  "diretor",
  "assistente",
] as const;

/** Papel do enum `public.app_role`. */
export type Papel = (typeof PAPEIS)[number];

/** Usuário autenticado, com a sessão que o banco enxerga. */
export type UsuarioAutenticado = {
  id: string;
  email: string | null;
  /** Cliente com o `Authorization` do usuário: respeita a RLS. */
  supabase: SupabaseClient;
  requestId?: string;
};

/** Erro de autenticação. Cada um carrega o status HTTP do contrato de erro. */
export class ErroDeAutenticacao extends Error {
  constructor(
    readonly status: 401 | 403,
    readonly code: string,
    message: string,
  ) {
    super(message);
    this.name = "ErroDeAutenticacao";
  }
}

/** Corpo de erro no formato único `{ code, message, requestId }`. */
function corpoDeErro(code: string, message: string, requestId?: string) {
  return { code, message, ...(requestId ? { requestId } : {}) };
}

/**
 * Confere o `Authorization` e devolve o usuário.
 *
 * Token ausente, malformado ou recusado pelo banco dá `401 NAO_AUTENTICADO`. A
 * conferência é feita com um `select` no próprio banco sob a sessão do usuário:
 * se a sessão não vale, a RLS não devolve identidade.
 */
export async function getAuthUser(req: Request, requestId?: string): Promise<UsuarioAutenticado> {
  const supabase = clienteDoUsuario(req);
  if (!supabase) {
    throw new ErroDeAutenticacao(401, "NAO_AUTENTICADO", "Autenticação necessária.");
  }

  const { data, error } = await supabase.auth.getUser();
  if (error || !data.user) {
    throw new ErroDeAutenticacao(401, "NAO_AUTENTICADO", "Autenticação necessária.");
  }

  return {
    id: data.user.id,
    email: data.user.email ?? null,
    supabase,
    requestId,
  };
}

/** Monta a resposta HTTP de um erro de autenticação. */
export function respostaDeAutenticacao(
  req: Request,
  erro: ErroDeAutenticacao,
  requestId?: string,
): Response {
  return jsonResponse(req, corpoDeErro(erro.code, erro.message, requestId), erro.status, requestId);
}

/**
 * Exige que o usuário tenha algum dos papéis pedidos.
 *
 * A pergunta é feita no banco (`public.comex_papel_em`), com o cliente do próprio
 * usuário. Papel fora da lista dá `403 SEM_PERMISSAO`; o corpo não diz qual faltou.
 */
export async function requireRole(
  req: Request,
  papeis: readonly Papel[],
  requestId?: string,
): Promise<UsuarioAutenticado> {
  const usuario = await getAuthUser(req, requestId);

  if (papeis.length === 0) {
    throw new ErroDeAutenticacao(403, "SEM_PERMISSAO", "Permissão insuficiente.");
  }

  const { data, error } = await usuario.supabase.rpc("comex_papel_em", { papeis });
  if (error) {
    throw new ErroDeAutenticacao(403, "SEM_PERMISSAO", "Permissão insuficiente.");
  }
  if (data !== true) {
    throw new ErroDeAutenticacao(403, "SEM_PERMISSAO", "Permissão insuficiente.");
  }

  return usuario;
}

/** Atalho: exige `admin`. */
export function requireAdmin(req: Request, requestId?: string): Promise<UsuarioAutenticado> {
  return requireRole(req, ["admin"], requestId);
}

/**
 * Compara duas strings sem vazar o tamanho do prefixo igual pelo tempo de resposta.
 *
 * Devolve `false` na hora quando uma das duas falta; o resto é comparação byte a
 * byte de tempo fixo.
 */
export function timingSafeEqualStr(
  a: string | null | undefined,
  b: string | null | undefined,
): boolean {
  if (!a || !b) return false;
  const bytesA = new TextEncoder().encode(a);
  const bytesB = new TextEncoder().encode(b);
  // O comprimento em si não é segredo; o conteúdo é. Compara sempre o maior
  // comprimento para o laço não encurtar quando a entrada é menor.
  const tamanho = Math.max(bytesA.length, bytesB.length);
  let diferenca = bytesA.length ^ bytesB.length;
  for (let i = 0; i < tamanho; i += 1) {
    diferenca |= (bytesA[i] ?? 0) ^ (bytesB[i] ?? 0);
  }
  return diferenca === 0;
}

/**
 * Confere o segredo da rotina agendada.
 *
 * O cabeçalho `x-cron-secret` é comparado com `CRON_SECRET` em tempo constante.
 * Sem `CRON_SECRET` configurado, recusa **todas** as chamadas e registra o erro
 * sem imprimir valor.
 */
export function verifyCronSecret(req: Request): boolean {
  const segredo = Deno.env.get("CRON_SECRET") ?? "";
  const recebido = req.headers.get("x-cron-secret") ?? "";

  if (!segredo) {
    console.error("autenticacao: CRON_SECRET não configurado; rotina recusada");
    return false;
  }
  if (!recebido) return false;

  return timingSafeEqualStr(recebido, segredo);
}

/**
 * Empresa do usuário, tirada do vínculo dele.
 *
 * Ordem: a marcada como padrão; sem padrão, a mais antiga. Usuário sem vínculo
 * dá `403 SEM_EMPRESA`. O cabeçalho `x-tenant-id` é ignorado mesmo quando a
 * requisição o manda, e há teste para isso.
 */
export async function getTenantId(
  usuario: UsuarioAutenticado,
): Promise<string> {
  const { data, error } = await usuario.supabase
    .from("user_tenants")
    .select("tenant_id, is_default, joined_at")
    .eq("user_id", usuario.id)
    .order("is_default", { ascending: false })
    .order("joined_at", { ascending: true })
    .limit(1)
    .maybeSingle();

  if (error) {
    throw new ErroDeAutenticacao(403, "SEM_EMPRESA", "Usuário sem empresa vinculada.");
  }
  if (!data?.tenant_id) {
    throw new ErroDeAutenticacao(403, "SEM_EMPRESA", "Usuário sem empresa vinculada.");
  }

  return data.tenant_id as string;
}
