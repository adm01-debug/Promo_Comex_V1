# Banco local (Supabase CLI)

O banco de desenvolvimento do Comex é o banco local do Supabase CLI, em contêineres Docker. Produção não é tocada por aqui.

## Subir, parar e zerar

```bash
npx supabase start          # sobe os contêineres do projeto promo-comex-v1
npx supabase stop           # para; os dados ficam no volume do Docker
npx supabase stop --no-backup # para e apaga o volume do banco local
npx supabase db reset       # apaga o banco local e reaplica todas as migrações e sementes
npx supabase status         # mostra as URLs e as chaves locais
```

O Docker precisa estar ligado. O `start` confere a configuração em `supabase/config.toml` e falha na primeira vez que precisar baixar imagem.

## Como obter a URL do banco

```bash
npx supabase status -o env | grep '^DB_URL='
```

A variável sai pronta para o shell:

```bash
export DB_URL="$(npx supabase status -o env | grep '^DB_URL=' | cut -d= -f2- | tr -d '"')"
```

O resultado esperado é `postgresql://postgres:postgres@127.0.0.1:54322/postgres`. A senha é a local padrão do CLI e não é segredo do projeto.

## Consulta de conferência

O modo padrão de conferir qualquer alteração no banco local:

```bash
psql "$DB_URL" -c "select 1 as ok"
```

Para conferir estrutura:

```bash
psql "$DB_URL" -c "\d public.<tabela>"
psql "$DB_URL" -c "select count(*) from public.<tabela>"
```

Nunca use `psql` sem destino explícito quando houver mais de uma `DB_URL` no ambiente: confira o host e a porta antes de rodar consulta de escrita.

## Regras sobre a nuvem

- Nesta fase o executor **nunca** usa `npx supabase link`, `npx supabase login` nem comando com `--remote`. O CLI, sem `--remote`, atua no banco local.
- Produção só recebe migração por PR aprovada pelo dono; o caminho da nuvem começa na E015.
- Nenhuma chave entra no repositório. As chaves locais aparecem em `npx supabase status` e vão para `.env.local`, que o Git ignora.
- A versão maior do Postgres local é a padrão do CLI (`[db] major_version = 17` em `supabase/config.toml`); o projeto da nuvem usa a mesma versão maior.

## Diferenças de sintaxe do CLI v3.8

O plano foi escrito para o CLI v2. Conferido com `--help` nesta versão:

| Plano escreve | CLI 3.8.0 usa |
| --- | --- |
| `supabase init` cria `config.toml` | cria `config.jsonc`; converter com `supabase config convert --to toml` |
| `[inbucket]` | `[local_smtp]` |
| `--linked`, `--project-ref`, `--db-url` | `--remote` (comando sem `--remote` é local) |
| `supabase test db` | igual, mas exige `supabase start` antes |

Antes de usar um comando novo, confira com `npx supabase <grupo> <comando> --help`. Se divergir do que está no plano, vale o CLI e a divergência vai na PR.

## Sementes

`[db.seed]` está ligado, com a ordem que o plano exige:

```toml
sql_paths = ["./seeds/dev/[0-9]*.sql", "./seeds/*.sql", "./seeds/dev/e*.sql"]
```

Primeiro a base de desenvolvimento (`00_base.sql`, E031; `05_cofre.sql`, E029; `10_kit_eventos.sql`, E022), depois as cargas de `seeds/`, por fim a demonstração (`e220_demonstracao.sql`, E220). Enquanto o arquivo não existe, o `db reset` só avisa `no files matched pattern` e termina sem erro.

## Os sete usuarios da semente

`supabase/seeds/dev/00_base.sql` cria um grupo ("Grupo Promo ? desenvolvimento"), uma empresa
("Promo Brindes ? desenvolvimento") e sete usuarios, um por papel. Os ids sao fixos (`...0001` a
`...0007`), para documentos e testes de ponta a ponta poderem cita-los.

| E-mail | Papel (`user_roles`) |
| --- | --- |
| `admin@comex.test` | `admin` |
| `diretor@comex.test` | `diretor` |
| `coordenador@comex.test` | `coordinator` |
| `comprador@comex.test` | `buyer` |
| `financeiro@comex.test` | `finance` |
| `assistente@comex.test` | `assistente` |
| `leitor@comex.test` | `viewer` |

Nenhuma senha esta em arquivo versionado: cada usuario nasce com hash de um uuid aleatorio. Para entrar
na API local com um deles, defina a senha na hora, no seu terminal, e nao grave o comando:

```bash
export PGPASSWORD=postgres
psql -h 127.0.0.1 -p 54322 -U postgres -d postgres -c \
  "update auth.users set encrypted_password = extensions.crypt('a-senha-que-voce-escolher', extensions.gen_salt('bf')) where email = 'comprador@comex.test';"
```

Depois, `npx supabase db reset` devolve todos ao estado semeado.

A semente recusa rodar em banco que tenha qualquer e-mail fora de `@comex.test`: e o que impede alguem
de aplica-la na nuvem por engano. Ela e repetivel (`on conflict do nothing`), entao rodar duas vezes nao
duplica nada.

O gatilho `handle_new_user` cria o perfil do usuario novo e **nao** concede papel: o papel vem do convite
do administrador (`admin-usuarios`, E291), que grava `user_roles` e `user_tenants`.