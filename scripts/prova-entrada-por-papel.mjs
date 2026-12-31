// Prova de entrada por papel (F01, criterio de "Pronto"): os sete usuarios da
// semente precisam entrar de verdade pela API local e `perfil_atual()` precisa
// devolver o papel certo de cada um.
//
// A senha nao esta no repositorio: vem da variavel de ambiente SENHA_DEV. Sem
// ela o script explica e sai com codigo 2, sem falhar a cadeia `npm run verificar`
// por falta de configuracao de quem roda.
//
//   SENHA_DEV="..." node scripts/prova-entrada-por-papel.mjs
//
// Le API_URL e as chaves de `npx supabase status -o env`.

import { execFileSync } from "node:child_process";

const ESPERADO = [
  { email: "admin@comex.test", papel: "admin" },
  { email: "diretor@comex.test", papel: "diretor" },
  { email: "coordenador@comex.test", papel: "coordinator" },
  { email: "comprador@comex.test", papel: "buyer" },
  { email: "financeiro@comex.test", papel: "finance" },
  { email: "assistente@comex.test", papel: "assistente" },
  { email: "leitor@comex.test", papel: "viewer" },
];

const senha = process.env.SENHA_DEV;
if (!senha) {
  console.error(
    "SENHA_DEV nao definida. Defina a senha local dos usuarios da semente antes de rodar:\n" +
      '  SENHA_DEV="a-senha-que-voce-escolher" node scripts/prova-entrada-por-papel.mjs\n' +
      "Como definir a senha no banco local: docs/agentes/banco_local.md",
  );
  process.exit(2);
}

function ambienteSupabase() {
  const saida = execFileSync("npx", ["supabase", "status", "-o", "env"], {
    encoding: "utf8",
    stdio: ["ignore", "pipe", "ignore"],
  });
  const env = {};
  for (const linha of saida.split(/\r?\n/)) {
    const i = linha.indexOf("=");
    if (i > 0)
      env[linha.slice(0, i).trim()] = linha
        .slice(i + 1)
        .trim()
        .replace(/^"|"$/g, "");
  }
  const apiUrl = env.API_URL;
  const chave = env.PUBLISHABLE_KEY ?? env.ANON_KEY;
  if (!apiUrl || !chave) {
    throw new Error(
      "npx supabase status nao devolveu API_URL e chave publica; o banco local esta ligado?",
    );
  }
  return { apiUrl, chave };
}

async function entrar(apiUrl, chave, email, password) {
  const r = await fetch(`${apiUrl}/auth/v1/token?grant_type=password`, {
    method: "POST",
    headers: { apikey: chave, "Content-Type": "application/json" },
    body: JSON.stringify({ email, password }),
  });
  const corpo = await r.json().catch(() => ({}));
  if (!r.ok) {
    throw new Error(
      `${email}: ${r.status} ${corpo.error_code ?? ""} ${corpo.msg ?? corpo.message ?? ""}`.trim(),
    );
  }
  return corpo.access_token;
}

async function perfil(apiUrl, chave, token) {
  const r = await fetch(`${apiUrl}/rest/v1/rpc/perfil_atual`, {
    method: "POST",
    headers: {
      apikey: chave,
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/json",
    },
    body: "{}",
  });
  const corpo = await r.json().catch(() => null);
  if (!r.ok) throw new Error(`perfil_atual: ${r.status} ${JSON.stringify(corpo)}`);
  return corpo;
}

const { apiUrl, chave } = ambienteSupabase();
let falhas = 0;

for (const { email, papel } of ESPERADO) {
  try {
    const token = await entrar(apiUrl, chave, email, senha);
    const p = await perfil(apiUrl, chave, token);
    const papeis = (p?.papeis ?? p?.roles ?? []).map((x) => (typeof x === "string" ? x : x?.role));
    const ok = papeis.includes(papel);
    if (ok) {
      console.log(`ok   ${email} entrou e perfil_atual devolve ${papel}`);
    } else {
      falhas++;
      console.log(
        `FALHA ${email} entrou mas perfil_atual devolveu ${JSON.stringify(papeis)} (esperado ${papel})`,
      );
    }
  } catch (erro) {
    falhas++;
    console.log(`FALHA ${erro.message}`);
  }
}

if (falhas > 0) {
  console.error(`\n${falhas} de ${ESPERADO.length} papeis falharam.`);
  process.exit(1);
}
console.log(`\n7 de 7 papeis entraram pela API local e o perfil de cada um confere.`);
