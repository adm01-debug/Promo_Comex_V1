# Padrão de migração

Regras de toda migração do Promo Comex. Fonte das regras: seções 2, 3, 5, 6 e 7 de `plano/contrato/dados_00_convencoes.md`. Os modelos prontos para copiar estão em `docs/banco/modelos/`.

## Como nasce o arquivo

- Sempre com `npx supabase migration new <slug>`. O carimbo (`AAAAMMDDHHMMSS`) é gerado pelo CLI; nunca digitar à mão, porque dois arquivos com o mesmo carimbo aplicam fora de ordem.
- Um assunto por arquivo. Tabela nova e a função que a usa podem estar juntas; duas tabelas sem relação, não.
- Nome do arquivo em português, `snake_case`, no singular: `processo_importacao`, `extensoes`, `gatilhos_padrao`.
- Toda migração tem reversão em `supabase/rollbacks/<mesmo carimbo>_revert_<slug>.sql`. A reversão começa com: "só rodar em banco sem dado de produção; com dado, pedir decisão do dono".
- Os modelos de `docs/banco/modelos/` ficam fora de `supabase/migrations/`: são molde, não migração.

## Tudo repetível

- `create table if not exists`, `create index if not exists`, `create or replace function`, `create or replace trigger`.
- `drop policy if exists` antes de todo `create policy`.
- `drop trigger if exists` antes de `create trigger`, quando o gatilho não puder ser recriado com `or replace`.
- Migração que roda duas vezes tem de dar o mesmo resultado.

## Ordens que não mudam

1. Tabela.
2. Comentários (`comment on table`, `comment on column`), em português.
3. Índices.
4. Gatilhos.
5. `alter table ... enable row level security`.
6. `grant`.
7. Política restritiva de empresa.
8. Políticas por papel.
9. Funções da etapa, com `revoke` e `grant`.
10. Bloco `do $prova$`.

A ordem inversa vale para a reversão: primeiro o que depende, depois o que é dependido.

## Nomes

- `idx_<tabela>_<colunas>` para índice, `ck_<tabela>_<regra>` para `check`, `uq_<tabela>_<regra>` para `unique`, `fk_<tabela>_<coluna>` para chave estrangeira, `trg_<tabela>_<acao>` para gatilho.
- Política: `tenant_isolation_<tabela>` na restritiva, `<tabela>_leitura`, `<tabela>_insercao`, `<tabela>_alteracao` e `<tabela>_cancelamento` nas por papel.
- Colunas: as da seção 3 das convenções. Em tabela com `tenant_id`, `codigo` é único por empresa: `unique (tenant_id, codigo)`.

## Privilégios

- Sempre explícitos, e sempre depois de `revoke all on public.<tabela> from anon, authenticated, service_role`. O banco local concede tudo por padrão; o projeto novo da nuvem não concede nada (aviso da Supabase de 28/04/2026). Só com `revoke` explícito os dois ficam iguais.
- `authenticated` recebe `select`, `insert` e `update` conforme o grupo em `plano/contrato/permissoes.md`. Nunca `delete`, salvo onde aquele arquivo permitir. `service_role` recebe `all`. `anon` não recebe nada.

## RLS

- Toda tabela com `tenant_id` tem a política restritiva `tenant_isolation_<tabela>`, `as restrictive for all to authenticated`, com `using` e `with check` iguais a `public.tenant_in_my_group(tenant_id)`.
- Nas políticas, escreva `(select auth.uid())`, e não `auth.uid()` direto: o subselect é avaliado uma vez por consulta.
- Tabela de infraestrutura fica com RLS ligada e **sem** política: só `service_role` e função `security definer` chegam nela.
- Tabela nova tem `grant`, RLS e políticas na **mesma** migração. Sem isso, o teste de permissão do front e a consulta do app divergem.

## Funções

- Função que grava dado: `security definer`, `set search_path = public, pg_temp`, e conferência de quem chama nas primeiras linhas.
- Depois de criar: `revoke all on function ... from public, anon;` e `grant execute ... to authenticated, service_role;`, conforme o papel que a chama.
- Gatilho e função interna (que ninguém chama à mão) não recebem `grant` para `authenticated`: só `service_role`, ou nenhum.

## Códigos de erro

A lista mora em `plano/contrato/codigos_de_erro.md`. Código novo entra **lá**, com o próximo número livre do bloco da função, na mesma PR da função que o usa.

| Situação | Como volta |
| --- | --- |
| Sem sessão, sem papel, outra empresa | `raise exception ... using errcode = '42501'` |
| Argumento inválido | `errcode = '22023'` |
| Regra de negócio | `raise exception '<mensagem do contrato>' using errcode = 'P0001', detail = '<CXnnn>'` |
| Recusa por papel | `errcode = '42501'` e `detail = 'CX000'` |

A mensagem vai para a tela, então é escrita para quem não é dev. O código vai em `DETAIL` e é o que o front usa para decidir o que mostrar.

## Prova

- O bloco `do $prova$` confere o que a migração criou e levanta exceção com mensagem clara se faltar: tabela existe, RLS ligada, número de políticas, gatilhos presentes, e função não executável por `anon`.
- A prova é o que impede a migração de aplicar "pela metade" numa base nova. Já pegou um grant errado na E017: com `grant execute ... to authenticated` na função de gatilho, o `db reset` parou com `ERROR: E017: authenticated nao pode executar`.

## Produção

- O executor só aplica migração no banco local. Enquanto o fluxo de aplicação na nuvem não existir (E491), a PR com migração é testada no banco local e segue o caminho normal de revisão.
- A partir da E491, PR com migração fica aberta para o dono mesclar, porque o merge passa a aplicar no projeto da nuvem.
- `npx supabase db reset` é o teste de verdade: base do zero, toda migração em ordem, todo teste. Rodar antes de cada commit que toca `supabase/migrations/`.
