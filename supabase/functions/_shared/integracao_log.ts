/**
 * Registro de chamada a sistema externo (E223), gravado em
 * `integracao_chamada_log`.
 *
 * `urlSemSegredo` tira da URL o que não pode ir para o banco: usuário e senha
 * embutidos, e o valor de qualquer parâmetro cujo nome sugira credencial.
 * `registrarChamada` grava as onze colunas do contrato e nunca deixa a falha do
 * registro virar falha da chamada: o erro vai para o `console` e a função segue.
 */
import { safeTruncate } from "./logLevel.ts";

/** Teto de `erro` no banco; o corpo da resposta não entra. */
export const MAX_ERRO = 500;

/** Nomes de parâmetro que carregam credencial e têm o valor trocado por `***`. */
const PARAMETROS_SENSIVEIS: readonly string[] = [
  "key",
  "token",
  "secret",
  "senha",
  "password",
  "signature",
  "sig",
  "auth",
  "code",
];

export interface DadosDaChamada {
  destino: string;
  operacao: string;
  metodo: string;
  url: string;
  statusHttp?: number | null;
  duracaoMs: number;
  tentativa?: number;
  erro?: string | null;
  correlacaoId?: string | null;
  execucaoId?: string | null;
}

export interface LinhaDaChamada {
  destino: string;
  operacao: string;
  metodo: string;
  url_sem_segredo: string;
  status_http: number | null;
  duracao_ms: number;
  tentativa: number;
  erro: string | null;
  correlacao_id: string | null;
  execucao_id: string | null;
  ocorrido_em: string;
}

/** Grava a linha; devolve `true` quando a inserção deu certo. */
export type Gravador = (linha: LinhaDaChamada) => Promise<boolean>;

const SEGREDO = "***";

/**
 * URL pronta para o banco: sem `u:p@`, e com o valor dos parâmetros sensíveis
 * trocado por `***`. URL que não parseia volta só com a parte anterior à `?`.
 */
export function urlSemSegredo(bruta: string): string {
  const corte = bruta.indexOf("?");
  const semQuery = corte === -1 ? bruta : bruta.slice(0, corte);
  const query = corte === -1 ? "" : bruta.slice(corte + 1);

  let base = semQuery;
  try {
    const url = new URL(semQuery);
    url.username = "";
    url.password = "";
    base = url.toString();
    if (base.endsWith("/") && !semQuery.endsWith("/")) base = base.slice(0, -1);
  } catch {
    base = semQuery.replace(/\/\/[^/@]*@/, "//");
  }

  if (!query) return base;

  const limpos = query.split("&").map((par) => {
    const igual = par.indexOf("=");
    const nome = igual === -1 ? par : par.slice(0, igual);
    if (igual === -1) return par;
    const nomeBaixo = decodeURIComponent(nome).toLowerCase();
    if (PARAMETROS_SENSIVEIS.some((p) => nomeBaixo.includes(p))) return `${nome}=${SEGREDO}`;
    return par;
  });
  return `${base}?${limpos.join("&")}`;
}

/** Linha pronta para `integracao_chamada_log`, com `erro` truncado e sem corpo. */
export function montarLinha(dados: DadosDaChamada, agora: Date = new Date()): LinhaDaChamada {
  return {
    destino: dados.destino,
    operacao: dados.operacao,
    metodo: dados.metodo.toUpperCase(),
    url_sem_segredo: urlSemSegredo(dados.url),
    status_http: dados.statusHttp ?? null,
    duracao_ms: Math.max(0, Math.round(dados.duracaoMs)),
    tentativa: dados.tentativa ?? 1,
    erro: dados.erro ? safeTruncate(dados.erro, MAX_ERRO) : null,
    correlacao_id: dados.correlacaoId ?? null,
    execucao_id: dados.execucaoId ?? null,
    ocorrido_em: agora.toISOString(),
  };
}

/**
 * Registra a chamada. Devolve `true` se gravou; nunca lança — o registro é
 * observabilidade, não pode derrubar a integração que ele observa.
 */
export async function registrarChamada(
  dados: DadosDaChamada,
  gravar: Gravador,
  agora: Date = new Date(),
): Promise<boolean> {
  try {
    return await gravar(montarLinha(dados, agora));
  } catch (erro) {
    console.error(
      JSON.stringify({
        message: "falha ao registrar integracao_chamada_log",
        destino: dados.destino,
        operacao: dados.operacao,
        erro: safeTruncate(erro instanceof Error ? erro.message : String(erro), MAX_ERRO),
      }),
    );
    return false;
  }
}

/** Converte um cliente Supabase no `Gravador` esperado por `registrarChamada`. */
export function gravadorSupabase(cliente: {
  from: (tabela: string) => { insert: (linha: LinhaDaChamada) => PromiseLike<{ error: unknown }> };
}): Gravador {
  return async (linha) => {
    const { error } = await cliente.from("integracao_chamada_log").insert(linha);
    if (error) {
      console.error(
        JSON.stringify({
          message: "insert rejeitado em integracao_chamada_log",
          erro: safeTruncate(JSON.stringify(error), MAX_ERRO),
        }),
      );
      return false;
    }
    return true;
  };
}
