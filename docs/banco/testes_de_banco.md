# Testes de banco

O banco é testado com **pgTAP**, rodando as funções de teste dentro do próprio Postgres.
Nada aqui é migração: os arquivos vivem em `supabase/tests/` e são aplicados só no banco local.

## Como rodar

```bash
npx supabase start      # sobe o banco local (exige Docker ligado)
npm run teste:banco     # aplica supabase/tests/*.sql em ordem alfabética
npx supabase stop
```

A saída esperada termina em `All tests successful.` e na linha `Files=N`. Qualquer `not ok` ou
`Result: FAIL` derruba o comando com código diferente de zero.

## Convenções

1. **Um arquivo por assunto, nome ordenável.** `supabase/tests/<assunto>.test.sql`; `00000_` e
   `00001_` são a base (auxiliares e ambiente). O CLI roda em ordem alfabética, então arquivo que
   depende do auxiliar precisa de nome maior que `00000`.

2. **Todo teste abre transação e desfaz tudo no fim.** O arquivo começa com `begin;` e termina com
   `select * from finish(); rollback;`. O teste cria os próprios dados (empresas, usuários, notas) e
   não enxerga nada depois de sair. Nunca se apoia nas sementes nem deixa lixo no banco.

3. **Recusa se prova pelo código do erro, não pela mensagem.** Use `throws_ok(expressão, 'mensagem?',
   'código', 'descrição')` com o código SQLSTATE: `42501` é falta de permissão, `23514` é violação
   de CHECK, `23505` é unicidade, `23503` é chave estrangeira, `P0001` é `raise` do próprio sistema.
   Mensagem muda, código não.

4. **RLS barrando leitura devolve zero linhas, não erro.** Para provar isolamento, entre como o
   usuário (`testes.entrar_como`) e use `is((select count(*) from ...), 0::bigint, 'não vê o de outra empresa')`.
   Use `throws_ok` só quando a operação é gravação ou quando o `raise` é intencional.

5. **O esquema `testes` é do banco local e nunca vira migração.** `supabase/tests/00000_auxiliares.sql`
   cria `extensions.pgtap`, o esquema `testes` e as funções de troca de identidade. Se um dia isso for
   preciso em produção, entra como migração nomeada e revisada — não como cópia deste arquivo.

## Trocar de identidade dentro do teste

`testes.entrar_como(uuid)` assume a role `authenticated` com aquele `sub` no JWT; é assim que se testa
política de RLS. `testes.entrar_como_servico()` assume `service_role`, sem `sub`. `testes.sair()` volta
para `postgres`. Sempre em pares, dentro da transação:

```sql
begin;
create extension if not exists pgtap with schema extensions;
select plan(2);

-- como anônimo, a tabela de empresas não entrega nenhuma linha
set local role anon;
select is((select count(*) from public.empresas), 0::bigint, 'anon não lê empresas');
reset role;

-- como usuário comum, a sessão é reconhecida
select testes.entrar_como('00000000-0000-0000-0000-000000000001');
select is(current_user::text, 'authenticated', 'entrou como authenticated');
select testes.sair();

select * from finish();
rollback;
```

## O que a F00 entrega

| Arquivo | Prova |
| --- | --- |
| `00000_auxiliares.sql` | a extensão `pgtap`, o esquema `testes` e as três funções de identidade existem e respondem |
| `00001_ambiente.test.sql` | os esquemas `public` e `testes` existem e a troca de identidade funciona |

As funções de fábrica de dados (`testes.criar_empresa`, `testes.criar_usuario`) entram junto com as
tabelas correspondentes, nas etapas E018 e E019, no mesmo arquivo de auxiliares.

## Trocar de sessão e medir na mesma instrução

O `testes.entrar_como(uid)` faz dois `set_config` com escopo de transação. Separar a troca da
medição em dois comandos funciona enquanto o primeiro comando realmente roda antes do segundo, mas
não dá para confiar nisso:

- `pg_prove` fecha cada comando em transação própria. O `set_config(..., true)` da troca morre no
  `commit` do comando, e a asserção seguinte mede a sessão de `postgres`, sem `auth.uid()`. O teste
  fica verde por acidente: tudo responde falso.
- Um `insert ... select` guarda o valor medido, mas o valor guardado é só a prova do passado. Quando a
  troca anterior morre, o `insert` grava a sessão errada e nenhuma asserção percebe.

Padrão adotado (E025, `supabase/tests/funcoes_autorizacao.test.sql`): a troca vai na cláusula `where`
e a medição no `select`, na **mesma** instrução, com asserções que pedem verdadeiro e falso. Só assim
uma pergunta que responde sempre falso é denunciada. Toda prova com troca de papel tem de ter prova
negativa: alterar o papel na migração e ver o teste ficar vermelho.

## Troca de sessão dentro da consulta: o valor não é atualizado

Medido na E026, no teste da trilha de auditoria. `select testes.entrar_como(...)` funciona como comando
solto: o comando seguinte já roda na sessão nova. Mas dentro da **mesma** instrução o valor não muda:

```sql
-- devolve 0: a política enxerga a sessão anterior
select count(*) from public.audit_logs
 where testes.entrar_como((select uid from quem where chave = 'admin')) is null;

-- devolve 3: troca como comando, medição no comando seguinte
select testes.entrar_como((select uid from quem where chave = 'admin'));
select count(*) from public.audit_logs;
```

Em E025 a troca dentro do `where` bastou porque as funções `comex_*` são `security definer` e leem
`auth.uid()` por conta própria; a leitura de **tabela** com RLS, que usa o papel da sessão, exige a troca
antes da consulta. Para asserção de política, o formato que funciona é o de baixo.
