# Banco de dados — referência para agentes

Ler **antes** de rodar SQL, criar ou aplicar migration, ou rodar qualquer teste que fale com o Supabase.
Resumo das regras no `AGENTS.md`; aqui está o detalhe.

## Onde se trabalha

| Situação | Banco | Como |
| --- | --- | --- |
| Desenvolvimento, testes, tipos | **banco local** | `npx supabase db start`, `npm run teste:banco`, `npm run gerar:tipos` |
| Migration nova | arquivo em `supabase/migrations/` | PR aberta para o dono; o apply na nuvem é a E491 |
| Destrutivo, segredos, rotação de chaves | **só com o dono** | — |

O banco local é descrito em `docs/agentes/banco_local.md`. O projeto Supabase oficial ainda não existe:
está pendente da **E015** (D-01, depende de aprovação escrita do dono pelo custo mensal). Enquanto isso:

- não existe `ref` oficial a citar; o `project_id` em `supabase/config.toml` é o do banco local;
- nenhum SQL é rodado fora do banco local (a regra de conferir o `ref` antes de qualquer SQL está em
  `AGENTS.md`, seção "Projeto Supabase oficial");
- `docs/operacao/projeto_supabase.md` nasce na E015.

## Banco oficial

Nada a preencher ainda. A E015 registra o `ref`, a região, o endereço `https://<ref>.supabase.co`, o plano,
a versão do Postgres, a data e quem criou em `docs/operacao/projeto_supabase.md` e preenche a seção
"Projeto Supabase oficial" do `AGENTS.md`.

## Regras de migration

O padrão completo está em `docs/banco/padrao_de_migracao.md`. O essencial:

1. **Nome e carimbo.** `npx supabase migration new <slug>` cria `supabase/migrations/AAAAMMDDHHMMSS_<slug>.sql`
   com o carimbo do momento; o `check-migrations.mjs` recusa carimbo posterior ao último commit. A reversão
   fica em `supabase/rollbacks/<mesmo carimbo>_revert_<slug>.sql`, na ordem inversa dos blocos.
2. **Ordem dos blocos.** tabela → comentários → índices → gatilhos → `alter table ... enable row level
   security` → `grant` → política restritiva de empresa (`tenant_isolation_<tabela>`) → políticas por papel →
   funções da etapa com `revoke`/`grant` → bloco `do $prova$` que prova o que criou. A reversão desfaz na
   ordem inversa.
3. **Idempotência.** `create table if not exists`, `create index if not exists`, `drop ... if exists`,
   `create or replace function`; reexecutar um arquivo antigo continua perigoso: só rode migração nova.
4. **Privilégios.** Todo objeto nasce com `revoke all ... from anon, authenticated, service_role` antes dos
   grants. `anon` nunca recebe acesso a tabela de negócio; `authenticated` recebe `select`/`insert`/`update`
   conforme `plano/contrato/permissoes.md` (a matriz gerada é `docs/banco/matriz_de_permissoes.md`);
   `delete` só onde o contrato disser; `service_role` recebe o que a etapa precisar; função `SECURITY
   DEFINER` tem `set search_path = ''` (ou o esquema explícito) e confere o papel de quem chama.
5. **RLS.** Toda tabela com `tenant_id` tem a política restritiva `tenant_isolation_<tabela>` (`restrictive
   for all to authenticated`) com `tenant_in_my_group(tenant_id)` e `(select auth.uid())`. Tabela marcada
   **infra** tem RLS ligada e **nenhuma** política: só `service_role` e função `SECURITY DEFINER`. Nenhuma
   tabela de negócio fica sem política (a auditoria de RLS reprova).
6. **Tipos gerados.** `src/integrations/supabase/types.ts` é gerado por `npm run gerar:tipos` a partir do
   banco local; nunca editar à mão. No CI: `npm run gerar:tipos -- --conferir`.
7. **Testes pgTAP.** Cada tabela ou função ganha seu `supabase/tests/<nome>.test.sql`; rodam com
   `npm run teste:banco` (`supabase test db`). Como escrever: `docs/banco/testes_de_banco.md`.
8. **Dados sensíveis.** Bancos, auditoria e chaves ficam em tabelas que o papel não lê; ver
   `docs/banco/dado_sensivel.md`, `docs/banco/modelos/` e `docs/operacao/cofre_de_segredos.md`.
9. **Extensões.** `pgcrypto`, `pg_trgm`, `unaccent`, `pg_cron`, `pg_net`, `supabase_vault` e `pgtap`
   (E016).
10. **Kit e infraestrutura.** `promo_eventos`, `promo_tarefas` e as demais tabelas do molde do kit vêm
    dos modelos em `supabase/promo-tarefas/`, copiados sem edição; os modelos não são editados.
11. **Nada é apagado.** Cancelamento é `update` de `cancelado_em` com motivo; exportação de dados fica
    desligada (DEC-11).
