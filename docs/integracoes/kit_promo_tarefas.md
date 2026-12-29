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
| E022 | `20261228173000_kit_eventos.sql` | `promo_eventos_modelo.sql` | `outbox`, `outbox_entregas`, `evento_destinos`, `evento_publicacao_falha`, `evento_inbox`, `evento_inbox_erros`, `contratos_produzidos`, as views `evento_*` e as funções `eventos_*` |
| E023 | `20261228174000_kit_tarefas.sql` | `promo_tarefas_modelo.sql` | `tarefas`, `tarefa_quadros`, `tarefa_colunas`, `tarefa_checklist`, `tarefa_eventos`, `tarefa_inbox`, `regras_tarefa` e mais 15 tabelas auxiliares do motor, a view `tarefa_inbox_sem_tratador`, as funções `tarefas_*` e o quadro `comex`/`importacao` |
| E024 | `20261228175000_kit_chaves_mestras.sql` | `modelo_chaves_mestras.sql` | `chave_mestra_registro` (as 9 chaves do dono), `chave_mestra_alvo`, as funções `chaves_mestras_aplicar`/`chaves_sem_dono` e a view `vw_chaves_sem_dono` |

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
Comex guardam `auth.users.id`.

## O nome do sistema no kit é `comex`

O kit não tem tabela de sistemas: o nome curto é texto livre, fixado pelo uso
coerente (pesquisa 08, seção 9.2). No Comex ele é **`comex`** e vai em `p_origem`
de toda chamada a `eventos_publicar`. O mesmo nome aparece em
`tarefa_quadros.sistema` e `regras_tarefa.sistema`.

## Barramento de eventos

As sete tabelas do barramento não têm política de RLS: são infraestrutura e só
`service_role` e funções `security definer` chegam nelas. O aplicativo logado nem
tem privilégio de `select`. A prova da E022 aborta a migração se aparecer política
ou se `anon`/`authenticated` ganharem execução em `eventos_publicar`,
`eventos_destino_salvar` ou `eventos_rota_testar`.

Endereço de destino muda por ambiente e nunca entra em migração. No banco local o
destino de laço `comex` vem de `supabase/seeds/dev/10_kit_eventos.sql`
(`http://127.0.0.1:54321/functions/v1/eventos-inbox`, tipo `kit.rota.teste`,
`segredo_env = PROMO_EVENTOS_COMEX`). Em produção os destinos são cadastrados na
E294. `segredo_env` guarda só o NOME da variável, nunca o segredo.

O kit compara o tipo do evento com `evento_destinos.tipos` por **igualdade**: um
destino só recebe o tipo exato que assinou (`'a.b' = any(tipos)`), e não o prefixo
dele. `outbox.tipo` exige o formato `dominio.fato` (com ponto).

O gatilho `trg_evento_inbox_processar` e as views `evento_fila_saude`,
`evento_fila_motivos`, `evento_rota_saude`, `evento_rota_entrada` e
`evento_inbox_sem_tratador` vêm no modelo. A reversão precisa dropar, nesta ordem:
gatilho, views, funções e tabelas.

Limitação do kit 0.23.1 registrada: `eventos_publicar` **não valida o formato do
tipo** antes de procurar destino. Tipo sem ponto sai como `sem_destino_ativo` e
deixa uma linha em `evento_publicacao_falha`; a recusa efetiva é a check de
`outbox.tipo` (`23514`). Nada inválido chega à fila, mas a linha de falha é espúria.
Vale pedido de mudança no repositório do kit.

## Tarefas

`20261228174000_kit_tarefas.sql` (E023) embute `promo_tarefas_modelo.sql` e, depois
do modelo, cria o quadro **Importação** do Comex: `sistema = 'comex'`,
`slug = 'importacao'`, `time_id = 'importacao'`, `tipo = 'time'`, `distribuicao = 'fila'`,
`exigir_resultado = 'regra'`, e as seis colunas (Backlog/`backlog`, A fazer/`todo`,
Em andamento/`doing`, Aguardando/`waiting`, Concluído/`done`, Cancelado/`cancelled`).

O bloco do quadro é repetível e **reafirma** o que está lá: se alguém renomeou uma
coluna, a migração devolve o nome e a posição do plano; se o quadro já existe, não
cria outro. A prova do hospedeiro aborta a migração se faltar uma das seis colunas com
o nome e a posição certos, se `authenticated` tiver `DELETE` em `tarefas` (o kit não
apaga) ou se o quadro não estiver ativo.

`time_id = 'importacao'` é provisório: é o identificador do time no Departamento
Pessoal, que o contrato ainda não define (registrado em `PROGRESSO.md`).

Este quadro recebe as tarefas que as etapas do processo geram. O Kanban do processo
de importação é outro objeto: `kanban_etapa`, sobre a própria entidade (E109).

A reversão segue a ordem que o catálogo manda, porque as 74 funções do motor têm
dependência cruzada e o kit não tem sobrecarga: **gatilho → view → tabelas →
funções presas em `CHECK` (cascade) → todas as `tarefas_*`/`promo_tarefas_*` do
catálogo (cascade) → o que o modelo acrescentou em `acesso_usuario`**. Ela termina com
uma prova que aborta se sobrar função, tabela, gatilho ou view do motor.

## Chaves mestras

`20261228175000_kit_chaves_mestras.sql` (E024) fecha a ordem do kit
(acessos → eventos → tarefas → chaves mestras). Ele não cria tabela de negócio: traz
o **catálogo** que diz, para cada entidade do ecossistema, qual coluna carrega a chave
do sistema dono, de que tipo e quem é o dono.

As nove entidades e suas colunas:

| Entidade | Coluna | Tipo | Dono |
| --- | --- | --- | --- |
| empresa | `singu_empresa_id` | uuid | Singu |
| contato | `singu_contato_id` | uuid | Singu |
| fornecedor | `singu_fornecedor_id` | uuid | Singu |
| transportadora | `singu_transportadora_id` | uuid | Singu |
| cliente | `cnpj` | text | Singu |
| produto | `gifts_produto_id` | uuid | Gifts |
| variante | `gifts_variante_id` | uuid | Gifts |
| tecnica | `gifts_tecnica_id` | uuid | Gifts |
| colaborador | `dp_colaborador_id` | uuid | DP V3 |

O `cnpj` do cliente é **alfanumérico de 14 posições** (IN RFB 2.229/2024): gravar a
chave nunca remove os não-dígitos, porque a letra faz parte dela.

**A regra que vale daqui para frente:** cada sistema guarda a chave do dono e não
copia o cadastro. Toda chave de outro sistema tem o formato `<sistema>_<entidade>_id`
(`gifts_produto_id`, `singu_fornecedor_id`, `dp_colaborador_id`). O que amarra os
sistemas hoje é o id do Bitrix24, que vai ser desligado — esta é a substituição.

`chave_mestra_alvo` começa vazia, de propósito: declarar é dizer "esta minha tabela é
cliente/fornecedor/…", e `chaves_mestras_aplicar()` só cria coluna em tabela que existe.
O Comex declara as suas quando a tabela nasce:

| Declaração prevista | Tabela do Comex | Coluna criada | Etapa |
| --- | --- | --- | --- |
| produto | `produto` | `gifts_produto_id` | E061 |
| fornecedor | `importador_nacional` | `singu_fornecedor_id` | E063 |
| fornecedor **ou** transportadora | `parceiro` | uma das duas | E068 |
| empresa | `empresa` | `singu_empresa_id` | E095 |

O relatório do rombo é `select * from vw_chaves_sem_dono;` — uma linha por tabela
declarada com quantos registros ainda não têm a chave do dono e o percentual. É o
número que dimensiona a migração de dado antes de qualquer integração.

O catálogo é de `service_role`: o app não lê nem escreve. A leitura por `authenticated`
é recusada com `42501` (sem `GRANT`), não devolve zero linha — o app nem descobre o
nome das entidades.

A reversão dropa view → funções → `chave_mestra_alvo` → `chave_mestra_registro` e
aborta se sobrar objeto. Se já houver tabela declarada, ela **não** remove as colunas
de chave (coluna com dado é migração de dado, não rollback): só avisa.

Dois pontos abertos estão em `PROGRESSO.md` (`D-03` e `D-04`): a chave primária de
`chave_mestra_alvo` é `tabela`, o que impede declarar `parceiro` como fornecedor e
transportadora ao mesmo tempo; e a entidade `empresa` do catálogo usa
`singu_empresa_id`, enquanto a tabela `empresa` do Comex usa `finance_empresa_id`,
que não está entre as nove.
