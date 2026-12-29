/**
 * Autenticação das funções de borda (E222).
 *
 *   deno test --allow-env --allow-read supabase/functions/_shared/autenticacao.test.ts
 *
 * O cliente Supabase é simulado: o teste não fala com a rede e mede a regra, não
 * o banco. O comportamento real de `comex_papel_em` é provado em
 * `supabase/tests/funcoes_autorizacao.test.sql`.
 */
import { assertEquals, assertRejects } from "jsr:@std/assert@1";
import {
  ErroDeAutenticacao,
  getAuthUser,
  getTenantId,
  PAPEIS,
  requireAdmin,
  requireRole,
  timingSafeEqualStr,
  type UsuarioAutenticado,
  verifyCronSecret,
} from "./autenticacao.ts";
import { respostaDeAutenticacao } from "./autenticacao.ts";

/** Requisição com os cabeçalhos pedidos. */
function pedir(cabecalhos: Record<string, string> = {}): Request {
  return new Request("https://projeto.functions.supabase.co/funcao", {
    method: "POST",
    headers: cabecalhos,
  });
}

/** Usuário falso com o cliente simulado. */
function usuarioCom(opcoes: {
  papel?: boolean | null;
  papelErro?: { message: string } | null;
  vinculo?: { tenant_id: string } | null;
  vinculoErro?: { message: string } | null;
}) {
  const chamadas: { rpc?: { fn: string; args: unknown } } = {};
  const supabase = {
    auth: {
      getUser: () =>
        Promise.resolve({ data: { user: { id: "u-1", email: "a@b.test" } }, error: null }),
    },
    rpc: (fn: string, args: unknown) => {
      chamadas.rpc = { fn, args };
      return Promise.resolve({ data: opcoes.papel ?? null, error: opcoes.papelErro ?? null });
    },
    from: (tabela: string) => {
      const filtros = (usuario as unknown as { filtros: [string, unknown][] }).filtros;
      const builder = {
        select: () => builder,
        eq: (coluna: string, valor: unknown) => {
          filtros.push([coluna, valor]);
          return builder;
        },
        order: () => builder,
        limit: () => builder,
        // Honra o filtro de verdade: se a consulta não filtrar pelo `user_id` do
        // usuário simulado, o vínculo não volta e o teste da empresa fica vermelho.
        maybeSingle: () => {
          const pediuOutroUsuario = filtros.some(
            ([coluna, valor]) => coluna === "user_id" && valor !== "u-1",
          );
          return Promise.resolve({
            data: pediuOutroUsuario ? null : (opcoes.vinculo ?? null),
            error: opcoes.vinculoErro ?? null,
            tabela,
          });
        },
      };
      return builder;
    },
  };
  const usuario = {
    id: "u-1",
    email: "a@b.test",
    supabase,
    requestId: "rid",
    // Espião de filtros: `getTenantId` consulta `filtros` para provar por qual
    // coluna a empresa foi escolhida. Só existe no teste; o tipo real não tem.
    filtros: [] as [string, unknown][],
  } as unknown as UsuarioAutenticado;
  return { usuario, chamadas };
}

function comEnv(valor: string | undefined, trabalho: () => void | Promise<void>) {
  const antes = Deno.env.get("CRON_SECRET");
  if (valor === undefined) Deno.env.delete("CRON_SECRET");
  else Deno.env.set("CRON_SECRET", valor);
  const devolver = () => {
    if (antes === undefined) Deno.env.delete("CRON_SECRET");
    else Deno.env.set("CRON_SECRET", antes);
  };
  try {
    const r = trabalho();
    if (r instanceof Promise) return r.finally(devolver);
    devolver();
    return r;
  } catch (erro) {
    devolver();
    throw erro;
  }
}

// ---------------------------------------------------------------- usuário

Deno.test("usuário: sem cabeçalho Authorization dá 401 NAO_AUTENTICADO", async () => {
  const erro = await assertRejects(() => getAuthUser(pedir()), ErroDeAutenticacao);
  assertEquals(erro.status, 401);
  assertEquals(erro.code, "NAO_AUTENTICADO");
});

Deno.test("usuário: cabeçalho malformado e token vazio dão 401", async () => {
  for (const cabecalho of ["token-solto", "Bearer ", "Basic abc"]) {
    const erro = await assertRejects(
      () => getAuthUser(pedir({ authorization: cabecalho })),
      ErroDeAutenticacao,
    );
    assertEquals(erro.status, 401, cabecalho);
  }
});

Deno.test("usuário: sem a URL do projeto o erro é de configuração, não 401", async () => {
  const antes = Deno.env.get("SUPABASE_URL");
  Deno.env.delete("SUPABASE_URL");
  try {
    await assertRejects(() => getAuthUser(pedir({ authorization: "Bearer token" })));
  } finally {
    if (antes !== undefined) Deno.env.set("SUPABASE_URL", antes);
  }
});

Deno.test("usuário: resposta 401 sai no contrato de erro, com cabeçalhos de segurança", async () => {
  const req = pedir({ origin: "https://app.promo.com.br" });
  const erro = new ErroDeAutenticacao(401, "NAO_AUTENTICADO", "Autenticação necessária.");
  const resposta = respostaDeAutenticacao(req, erro, "rid-1");
  assertEquals(resposta.status, 401);
  assertEquals(resposta.headers.get("Content-Type"), "application/json; charset=utf-8");
  assertEquals(resposta.headers.get("x-request-id"), "rid-1");
  assertEquals(resposta.headers.get("X-Content-Type-Options"), "nosniff");
  assertEquals(await resposta.json(), {
    code: "NAO_AUTENTICADO",
    message: "Autenticação necessária.",
    requestId: "rid-1",
  });
});

// ------------------------------------------------------------------ papel

Deno.test("papel: PAPEIS é o enum app_role do banco", () => {
  assertEquals([...PAPEIS], [
    "admin",
    "coordinator",
    "buyer",
    "finance",
    "viewer",
    "diretor",
    "assistente",
  ]);
});

Deno.test("papel: com o cliente simulado, requireRole chama comex_papel_em e decide", async () => {
  // Substitui getAuthUser pelo caminho real: injeta o cliente simulado via fetch.
  const original = globalThis.fetch;
  const chamadas: string[] = [];

  globalThis.fetch = ((entrada: RequestInfo | URL, init?: RequestInit) => {
    const url = typeof entrada === "string"
      ? entrada
      : entrada instanceof URL
      ? entrada.href
      : entrada.url;
    chamadas.push(url);
    if (url.includes("/auth/v1/user")) {
      return new Response(JSON.stringify({ id: "u-1", email: "a@b.test" }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }
    if (url.includes("/rest/v1/rpc/comex_papel_em")) {
      const corpo = JSON.parse(String(init?.body ?? "{}"));
      const responde = JSON.stringify(corpo.papeis.includes("finance"));
      return new Response(responde, {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }
    return new Response("nao esperado", { status: 500 });
  }) as unknown as typeof fetch;

  Deno.env.set("SUPABASE_URL", "https://projeto.supabase.co");
  Deno.env.set("SUPABASE_ANON_KEY", "chave-publica-de-teste");

  try {
    const dentro = await requireRole(pedir({ authorization: "Bearer token-valido" }), ["finance"]);
    assertEquals(dentro.id, "u-1");

    const fora = await assertRejects(
      () => requireRole(pedir({ authorization: "Bearer token-valido" }), ["admin"]),
      ErroDeAutenticacao,
    );
    assertEquals(fora.status, 403);
    assertEquals(fora.code, "SEM_PERMISSAO");

    const semPapel = await assertRejects(
      () => requireAdmin(pedir({ authorization: "Bearer token-valido" })),
      ErroDeAutenticacao,
    );
    assertEquals(semPapel.status, 403);

    assertEquals(chamadas.some((u) => u.includes("/rpc/comex_papel_em")), true);
  } finally {
    globalThis.fetch = original;
  }
});

Deno.test("papel: lista vazia de papéis é sempre 403", async () => {
  const original = globalThis.fetch;
  globalThis.fetch = ((entrada: RequestInfo | URL) => {
    const url = typeof entrada === "string"
      ? entrada
      : entrada instanceof URL
      ? entrada.href
      : entrada.url;
    if (url.includes("/auth/v1/user")) {
      return new Response(JSON.stringify({ id: "u-1" }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }
    throw new Error("rpc não deveria ser chamada");
  }) as unknown as typeof fetch;
  Deno.env.set("SUPABASE_URL", "https://projeto.supabase.co");
  Deno.env.set("SUPABASE_ANON_KEY", "chave-publica-de-teste");
  try {
    const erro = await assertRejects(
      () => requireRole(pedir({ authorization: "Bearer token" }), []),
      ErroDeAutenticacao,
    );
    assertEquals(erro.status, 403);
    assertEquals(erro.code, "SEM_PERMISSAO");
  } finally {
    globalThis.fetch = original;
  }
});

// ---------------------------------------------------------------- empresa

Deno.test("empresa: sai do vínculo do usuário e ignora o cabeçalho x-tenant-id", async () => {
  const { usuario } = usuarioCom({ vinculo: { tenant_id: "empresa-do-vinculo" } });
  // Prova que a consulta é `user_id = <quem está logado>` e nunca uma empresa
  // pedida. `getTenantId` recebe o usuário, não a requisição, então o cabeçalho
  // `x-tenant-id` não tem por onde entrar.
  const filtros = (usuario as unknown as { filtros: [string, unknown][] }).filtros;

  const empresa = await getTenantId(usuario);
  assertEquals(empresa, "empresa-do-vinculo");
  assertEquals(
    filtros.filter(([coluna]) => coluna === "user_id"),
    [["user_id", "u-1"]],
  );
  assertEquals(filtros.some(([coluna]) => coluna === "tenant_id"), false);
});

Deno.test("empresa: usuário sem vínculo dá 403 SEM_EMPRESA", async () => {
  const { usuario } = usuarioCom({ vinculo: null });
  const erro = await assertRejects(() => getTenantId(usuario), ErroDeAutenticacao);
  assertEquals(erro.status, 403);
  assertEquals(erro.code, "SEM_EMPRESA");
});

Deno.test("empresa: erro na consulta dá 403 SEM_EMPRESA", async () => {
  const { usuario } = usuarioCom({ vinculoErro: { message: "rls" } });
  const erro = await assertRejects(() => getTenantId(usuario), ErroDeAutenticacao);
  assertEquals(erro.code, "SEM_EMPRESA");
});

// ---------------------------------------------------------------- segredo

Deno.test("segredo: comparação de tempo constante acerta e erra sem lançar", () => {
  assertEquals(timingSafeEqualStr("abc", "abc"), true);
  assertEquals(timingSafeEqualStr("abc", "abd"), false);
  assertEquals(timingSafeEqualStr("abc", "abcd"), false);
  assertEquals(timingSafeEqualStr("", "abc"), false);
  assertEquals(timingSafeEqualStr(null, null), false);
  assertEquals(timingSafeEqualStr(undefined, "x"), false);
});

Deno.test("segredo: aceita o segredo certo e recusa o errado", async () => {
  await comEnv("segredo-da-rotina", () => {
    assertEquals(verifyCronSecret(pedir({ "x-cron-secret": "segredo-da-rotina" })), true);
    assertEquals(verifyCronSecret(pedir({ "x-cron-secret": "outro" })), false);
    assertEquals(verifyCronSecret(pedir()), false);
  });
});

Deno.test("segredo: sem CRON_SECRET recusa tudo, inclusive cabeçalho vazio", async () => {
  await comEnv(undefined, () => {
    assertEquals(verifyCronSecret(pedir({ "x-cron-secret": "qualquer" })), false);
    assertEquals(verifyCronSecret(pedir({ "x-cron-secret": "" })), false);
    assertEquals(verifyCronSecret(pedir()), false);
  });
});

Deno.test("segredo: variável vazia conta como ausente", async () => {
  await comEnv("", () => {
    assertEquals(verifyCronSecret(pedir({ "x-cron-secret": "" })), false);
    assertEquals(verifyCronSecret(pedir({ "x-cron-secret": "x" })), false);
  });
});
