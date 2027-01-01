# Deploy — referência para agentes

Ler quando for confirmar um deploy, mexer em env var do front, domínio ou publicar edge function.

## O que existe hoje

| O que | Estado |
| --- | --- |
| CI | `.github/workflows/main.yml` com as tarefas `plano`, `front`, `borda` e `banco`; sem nuvem e sem segredo |
| Front | React + Vite; **não há `vercel.json`** nem projeto publicado (E490/E491) |
| Edge functions | `supabase/functions/` (Deno); nenhum fluxo de publicação (E491) |
| Banco | só o banco local; o projeto Supabase oficial não foi criado (E015 pendente) |
| Domínio | nenhum configurado |

- **Merge em `main` = produção** quando o fluxo de publicação existir; até lá o merge só fecha a etapa.
- A parte de publicação recebe o texto na **E490** (front na Vercel) e na **E491** (fluxo de publicação
  das funções de borda e de aplicação das migrações). Até lá, não há alvo de deploy para conferir.
- `docs/operacao/projeto_supabase.md` não existe ainda (E015).

## Regras de env var do front

- `VITE_*` entra no bundle e é **público**: nunca segredo com prefixo `VITE_`.
- `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_URL`, `CRON_SECRET`, `DEEPSEEK_API_KEY`, `RESEND_API_KEY`,
  `ZAPP_MENSAGENS_SECRET` e qualquer outra de servidor vivem em `supabase secrets` (edge) ou secret do
  GitHub (workflow), nunca no repositório e nunca no front.
- Modelo de nomes em `.env.example`; catálogo completo em `docs/agentes/servicos-externos.md` e
  `docs/operacao/cofre_de_segredos.md`. Só nome de variável; nunca valor.
