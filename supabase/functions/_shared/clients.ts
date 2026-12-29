/**
 * Clientes Supabase das funções de borda (E222).
 *
 * Dois construtores, e a diferença entre eles é a autorização:
 *
 * - `clienteDoUsuario(req)` leva o `Authorization` recebido. A RLS vale e o banco
 *   vê exatamente o que aquele usuário pode ver.
 * - `clienteDeServico()` usa `SUPABASE_SERVICE_ROLE_KEY` e **ignora a RLS**. Só pode
 *   ser chamado depois que a função autenticou quem está pedindo (usuário com
 *   papel, segredo de rotina, assinatura de webhook ou token de link público).
 *   Nunca devolva esse cliente em resposta nem escreva em log: o cliente carrega a
 *   chave.
 */
import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";

/** Variável ausente vira erro de configuração, nunca valor vazio em silêncio. */
function exigir(nome: string): string {
  const valor = Deno.env.get(nome);
  if (!valor) throw new ErroDeConfiguracao(nome);
  return valor;
}

/** Erro de variável de ambiente ausente. Não carrega o valor, que não existe. */
export class ErroDeConfiguracao extends Error {
  constructor(readonly variavel: string) {
    super(`variável de ambiente ausente: ${variavel}`);
    this.name = "ErroDeConfiguracao";
  }
}

const OPCOES = {
  auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
} as const;

/**
 * Cliente com a sessão do usuário: respeita a RLS.
 *
 * Sem `Authorization: Bearer <token>` devolve `null` -- quem chama transforma em 401.
 */
export function clienteDoUsuario(req: Request): SupabaseClient | null {
  const cabecalho = req.headers.get("authorization") ?? "";
  const achado = /^Bearer\s+(.+)$/i.exec(cabecalho.trim());
  if (!achado) return null;
  const token = achado[1].trim();
  if (!token) return null;

  return createClient(exigir("SUPABASE_URL"), exigir("SUPABASE_ANON_KEY"), {
    ...OPCOES,
    global: { headers: { Authorization: `Bearer ${token}` } },
  });
}

/** Cliente de serviço: ignora a RLS. Ver a advertência no topo do arquivo. */
export function clienteDeServico(): SupabaseClient {
  return createClient(exigir("SUPABASE_URL"), exigir("SUPABASE_SERVICE_ROLE_KEY"), OPCOES);
}
