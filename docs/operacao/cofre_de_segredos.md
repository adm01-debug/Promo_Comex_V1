# Cofre de segredos

O Supabase Vault guarda, cifrado, o que o banco precisa para trabalhar sem que o valor
apareça em código, migração, semente, log ou na interface. Aqui ficam os segredos que o
**banco** lê. Chave de integração usada por função de borda fica em secret do projeto
(`supabase secrets set`), não aqui.

## Nomes

| Segredo | Para que serve | Quem lê | Quem cria |
| --- | --- | --- | --- |
| `DADOS_BANCARIOS_CHAVE` | Chave simétrica AES-256 da conta bancária do fornecedor. | `public.cifrar_conta`, `public.decifrar_conta` (E029), sempre por meio de `public._chave_dados_bancarios()`. | Banco local: a semente `supabase/seeds/dev/05_cofre.sql`. Produção: o dono, com `vault.create_secret`, na E488. |
| `LINK_PUBLICO_PEPPER` | Chave do HMAC dos tokens de link público. | `criar_link_publico` e `validar_link_publico` (E192). | Banco local: a mesma semente. Produção: o dono, na E488. |
| `edge_invoke_service_key` | Chave de serviço com que o banco chama as funções de borda agendadas. | `public._invoke_edge_function` (E028). | O dono, em produção, com `vault.create_secret`. No banco local não é criado: sem ele, `_invoke_edge_function` só emite aviso e não chama nada. |

Nenhum arquivo deste repositório guarda valor de segredo. O que existe é o nome.

## Como criar

```sql
select vault.create_secret('<valor>', 'NOME', 'para que serve');
```

Para trocar o valor de um segredo já criado, use `vault.update_secret(id, novo_valor)` — o
nome não muda, e isso importa (ver abaixo).

No banco local, `npx supabase db reset` roda a semente: se o nome ainda não existir, ela gera
32 bytes aleatórios e grava. Rodar a semente de novo **não** duplica nem troca o valor de um
segredo existente. A semente recusa rodar em banco que tenha usuário fora de `@comex.test`.

## Quem alcança o cofre

- `anon` e `authenticated`: sem `usage` no esquema `vault` e sem `select` em `vault.secrets`
  nem em `vault.decrypted_secrets`. A migração da E029 fecha isso a cada instalação.
- `service_role`: tem `usage` no esquema, mas **não** executa `cifrar_conta` nem
  `decifrar_conta`. Nem os papéis do banco, nem o serviço, cifram conta por conta própria.
- `postgres` (dono): lê e escreve o cofre. É o único caminho de operação.

## Regras de troca

- **`LINK_PUBLICO_PEPPER`** — trocar o valor invalida todos os links públicos já enviados: o
  HMAC antigo deixa de conferir. Troque só se o segredo vazou, e avise quem recebeu link.
- **`DADOS_BANCARIOS_CHAVE`** — perder esta chave torna ilegíveis todas as contas gravadas.
  O dono mantém uma cópia fora do sistema, em cofre de senhas. Trocar a chave exige decifrar e
  cifrar de novo **todas** as linhas de `fornecedor_dado_bancario` na **mesma transação**, com a
  chave antiga em memória do script: não há caminho de volta depois do `update_secret`.
  Procedimento (a ser executado na E182, quando a tabela existir):
  1. Copiar a chave atual para `DADOS_BANCARIOS_CHAVE_ANTERIOR` e criar a nova em
     `DADOS_BANCARIOS_CHAVE`.
  2. Em uma transação, para cada linha, `decifrar_conta` com a chave anterior e `cifrar_conta`
     com a nova.
  3. Conferir a contagem e apagar o segredo anterior.
- `edge_invoke_service_key` — trocar exige atualizar a secret do projeto na mesma janela, senão
  a chamada de borda passa a receber `401`.

## Verificação

```sql
select name, created_at, updated_at from vault.secrets where name like '%CHAVE%' or name in ('LINK_PUBLICO_PEPPER','edge_invoke_service_key');
select has_schema_privilege('authenticated', 'vault', 'usage');  -- f
select public.decifrar_conta(public.cifrar_conta('teste')) = 'teste';  -- t (como postgres)
```