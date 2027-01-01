# Instala??o local

Para ter o sistema rodando na sua m?quina: o front no navegador e o banco local com dados de exemplo.

## Pr?-requisitos

Instale o que est? descrito em `docs/agentes/pre_requisitos.md`:

- Node e npm;
- Docker em execu??o;
- Supabase CLI;
- Deno;
- Git.

Confira com `node --version`, `docker --version`, `npx supabase --version` e `deno --version`.

## Passo a passo

1. Clone o reposit?rio e entre na pasta:

   ```bash
   git clone https://github.com/adm01-debug/Promo_Comex_V1
   cd Promo_Comex_V1
   ```

2. Instale as depend?ncias do front:

   ```bash
   npm ci
   ```

3. Suba o Supabase local e prepare o banco:

   ```bash
   npx supabase start
   npx supabase db reset
   ```

   O primeiro comando baixa as imagens e sobe os cont?ineres. O segundo apaga o banco local, aplica todas as migra??es e carrega as sementes de desenvolvimento.

4. Gere os tipos e os dom?nios a partir do banco e do contrato:

   ```bash
   npm run gerar:tipos
   npm run gerar:dominios
   ```

5. Crie o `.env.local`:

   ```bash
   cp .env.example .env.local
   ```

   Preencha com os valores que `npx supabase status` mostra. Para o front, bastam as vari?veis `VITE_*`. As vari?veis de servidor (chave de servi?o, segredos de cron, integra??es) s? s?o necess?rias para rodar as fun??es de borda e podem ficar vazias no front.

6. Rode o front:

   ```bash
   npm run dev
   ```

   Abra o endere?o que o Vite mostrar (normalmente `http://localhost:5173`).

## Usu?rios de desenvolvimento

As sementes criam sete usu?rios, um por papel. Todos usam o dom?nio `@comex.test`.

| E-mail | Nome | Papel |
| --- | --- | --- |
| `admin@comex.test` | Ana Administradora | admin |
| `diretor@comex.test` | Davi Diretor | diretor |
| `coordenador@comex.test` | Carla Coordenadora | coordenador |
| `comprador@comex.test` | Bruno Comprador | comprador |
| `financeiro@comex.test` | Fabia Financeira | financeiro |
| `assistente@comex.test` | Alice Assistente | assistente |
| `leitor@comex.test` | Lucas Leitor | leitor |

Nenhum deles tem senha conhecida: cada um nasce com hash aleat?rio. Para entrar, defina uma senha local para o que voc? quer usar, seguindo o roteiro de `docs/agentes/banco_local.md`:

```sql
update auth.users
set encrypted_password = extensions.crypt('a-senha-que-voce-escolher', extensions.gen_salt('bf'))
where email = 'admin@comex.test';
```

## Fun??es de borda na m?quina

As fun??es de borda ficam em `supabase/functions/`. Para servi-las localmente, use `npx supabase functions serve` e crie `supabase/functions/.env` com as vari?veis que cada fun??o precisa (veja `.env.example`). Esse arquivo ? ignorado pelo Git e nunca vai para o reposit?rio.

## Rodar os testes

- Um teste s?: `npm run test -- caminho/do/arquivo.test.ts`
- Toda a base de unidade: `npm run test`
- Testes de banco (pgTAP): `npm run teste:banco`
- Um teste de borda: `deno test supabase/functions/<nome>`

## Reiniciar o banco local

```bash
npx supabase db reset
```

Isso apaga o banco local e reaplica migra??es e sementes. Use sempre que mudar uma migra??o ou quiser voltar ao estado inicial.

Para parar os cont?ineres: `npx supabase stop`. Para parar sem guardar o volume: `npx supabase stop --no-backup`.

## Problemas comuns

| Sintoma | Causa prov?vel | O que fazer |
| --- | --- | --- |
| `npx supabase start` reclama do Docker | Docker parado ou sem permiss?o | Abra o Docker e repita |
| Porta 54321, 54322 ou 54323 ocupada | Outro Supabase local rodando | `npx supabase stop` em outros projetos ou mude as portas em `supabase/config.toml` |
| `db reset` falha numa migra??o | Banco local corrompido ou migra??o nova quebrada | Rode de novo; se persistir, veja o erro e confira a migra??o apontada |
| O front reclama de tipos desatualizados | `types.ts` n?o bate com o banco | `npm run gerar:tipos` e depois `npm run gerar:dominios` |
| Tarefas agendadas n?o rodam na m?quina | `pg_cron` s? dispara no Supabase hospedado | Normal na m?quina; para testar, chame a fun??o manualmente |
| Fun??o de borda responde erro de configura??o | Falta vari?vel em `supabase/functions/.env` | Preencha a vari?vel indicada no erro e reinicie o `functions serve` |
| `npm run teste:banco` n?o conecta | Banco local parado | `npx supabase start` |
