# Kit promo-tarefas

Copia do kit `adm01-debug/Promo_Tarefas_Integra-o_Sistemas`, instalada pelo
sincronizador do proprio kit. Nao edite nada do que esta listado aqui: o que
faltar ou estiver errado vira pedido de mudanca no repositorio do kit, em PR
aberta para o dono.

## Versao instalada

| Item | Valor |
| --- | --- |
| Versao | 0.23.1 |
| Commit | 48ae0cbed58fcc0ed24304ac568a7fd127c8b4a0 |
| Data | 29/12/2026 |
| Etapa | E020 |
| Sistema no ecossistema | `comex` |

O arquivo `.promo-tarefas.lock`, na raiz, guarda a versao, o commit e o hash de
cada arquivo copiado. Ele e gerado pelo sincronizador e tambem nao e editado a
mao.

## Comando usado

No clone do kit, com `main` limpa e atualizada:

```bash
node scripts/vendor-sync.mjs /caminho/para/Promo_Comex_V1
```

Sem `--pastas` (copia tudo) e sem `--permitir-sujo`.

## O que foi copiado

| Origem no kit | Destino no Comex | Para que serve |
| --- | --- | --- |
| `vendor/src` | `src/vendor/promo-tarefas/` | Cliente do front: adaptador, identidade e os componentes que a E333 liga |
| `supabase/functions/_shared` | `supabase/functions/_shared/promo-tarefas/` | Codigo comum das funcoes de borda (assinatura, banco, chaves de negocio) |
| `supabase/functions/eventos-despachante` | `supabase/functions/eventos-despachante/` | Esvazia a outbox de eventos |
| `supabase/functions/eventos-inbox` | `supabase/functions/eventos-inbox/` | Recebe evento assinado de outro sistema |
| `supabase/functions/tarefas-inbox` | `supabase/functions/tarefas-inbox/` | Recebe evento e vira tarefa |
| `supabase/functions/tarefas-api` | `supabase/functions/tarefas-api/` | API HMAC para os sistemas donos |
| `supabase/promo-tarefas` | `supabase/promo-tarefas/` | Modelos SQL do kit, **so referencia**: nao sao aplicados pelo sincronizador |
| `scripts/check-promo-tarefas.mjs` | `scripts/check-promo-tarefas.mjs` | Confere a copia contra o `.promo-tarefas.lock` |
| `scripts/check-migrations.mjs` | `scripts/check-migrations.mjs` | Confere carimbos e ordem das migracoes |

## Onde a copia fica de fora das ferramentas

- `tsconfig.app.json` — `exclude: ["src/vendor/promo-tarefas"]` ate a E333.
- `eslint.config.js` — ja ignora `src/vendor/promo-tarefas`.
- `.prettierignore` — ja ignora `src/vendor`.
- `vite.config.ts` — o Vitest ja exclui `src/vendor/**` e `supabase/**`.

## Funcoes de borda no `supabase/config.toml`

As quatro funcoes tem bloco proprio com `verify_jwt = false`, porque cada uma
autentica por conta propria (cron secreto, HMAC ou service role) e o gateway nao
pode derrubar a chamada antes disso. O comentario de cada bloco diz qual e o
criterio.

## Como atualizar

1. No clone do kit: `git switch main && git pull`.
2. Anote a versao (`VERSION`) e o commit (`git rev-parse HEAD`).
3. Rode `node scripts/vendor-sync.mjs <raiz do Promo_Comex_V1>`.
4. Na raiz do Comex: `node scripts/check-promo-tarefas.mjs` tem de sair com 0.
5. Atualize a tabela de versao deste arquivo e abra PR.

## Estado de verificacao

`node scripts/check-promo-tarefas.mjs` sai com 0. A conferencia na integracao
continua ja esta ligada pelo fluxo da E011, que roda esse script quando o
arquivo existe.
## Migrações do kit aplicadas

Ordem obrigatória: acessos -> eventos -> tarefas -> chaves mestras.

| Etapa | Migração | Modelo embutido | O que cria |
| --- | --- | --- | --- |
| E021 | `20261228172000_kit_acessos.sql` | `promo_acessos_modelo.sql` | `acesso_usuario`, `acesso_papeis`, `acesso_delegacao`, `acesso_auditoria` e as funções `acesso_*` |

O texto do modelo entra na migração entre as linhas `-- INICIO modelo do kit: ...` e
`-- FIM modelo do kit`, sem alteração. Depois da linha de fim fica a prova do
hospedeiro, que aborta a migração se faltar tabela, RLS ou função.

Conferência do texto:

```bash
sed -n '/^-- INICIO modelo do kit/,/^-- FIM modelo do kit/p' \
  supabase/migrations/*_kit_acessos.sql | sed '1d;$d' \
  | diff - supabase/promo-tarefas/promo_acessos_modelo.sql
```

O kit também exige `supabase/migrations/ledger.json`: lista fechada das migrações com
o sha256 de cada uma. Migração nova entra com
`node scripts/check-migrations.mjs --registrar`. O carimbo do nome não pode ser
posterior ao último commit, então migração nova usa a data do próprio commit.

`acesso_usuario.colaborador_id` é a pessoa do Departamento Pessoal; as tabelas do
Comex guardam `auth.users.id`. O nome do sistema no kit é `comex`.