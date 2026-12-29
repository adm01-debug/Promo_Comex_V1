# Pré-requisitos da máquina e acessos

Resultado da etapa E001: conferência das ferramentas, dos acessos a molde e kit e das decisões do dono que travam etapa.

## 1. Ferramentas

As sete respondem na máquina de execução. Versões medidas em 27/12/2026:

| Ferramenta | Para que serve | Comando de conferência | Versão medida | Etapa que passa a usar |
| --- | --- | --- | --- | --- |
| git | Versionar, branch por etapa, PR e leitura do molde e do kit | `git --version` | 2.43.0 | E002 |
| node | Rodar o front, os scripts `.mjs` e as ferramentas de teste | `node --version` | v24.19.0 | E004 |
| npm | Único gerenciador de pacotes (sem bun, yarn nem pnpm) | `npm --version` | 11.17.0 | E004 |
| docker | Rodar o banco local do Supabase CLI em contêiner | `docker info` | 29.10.2 | E005 |
| deno | Rodar os scripts e os testes das funções de borda | `deno --version` | 2.9.9 | E009 |
| python | Rodar o validador do plano | `python3 --version` | 3.12.3 | E001 |
| psql | Consultar o banco local e a conferência de migração | `psql --version` | 19.0 | E005 |

Fora das sete, o repositório passa a usar o Supabase CLI como dependência de desenvolvimento (`npm install --save-dev supabase`), fixado em `package-lock.json`. Versão disponível no dia: 3.8.0.

**Saída do validador** (`python3 plano/ferramentas/validar_plano.py`):

```
contrato: 187 tabelas, 100 domínios, 28 visões, 99 funções, 57 funções de borda, 115 telas
roteiro: 500 etapas; chaves tardias: 33; etapas completas: 500
OK
```

Código de saída 0. Os totais são os mesmos da revisão do plano (`plano/REVISAO.md`), então o contrato não mudou depois da revisão.

**Acessos no GitHub** (`git ls-remote`, código de saída 0 em todos):

| Repositório | Papel | `HEAD` em 27/12/2026 |
| --- | --- | --- |
| `adm01-debug/Promo_Comex_V1` | Este projeto: escrita em branch própria, PR sempre | `42f434fd5922416759d760824b33039e963dabd2` |
| `adm01-debug/Promo_Supply_V2` | Molde, só leitura | `2016b6c69c69a0f90955f010dcdbe6488ef3b7ae` |
| `adm01-debug/Promo_Tarefas_Integra-o_Sistemas` | Kit, só leitura | `48ae0cbed58fcc0ed24304ac568a7fd127c8b4a0` |

Molde e kit têm clone local de leitura fora da árvore deste repositório (`~/projetos/Promo_Supply_V2` e `~/projetos/Promo_Tarefas_Integra-o_Sistemas`). Nunca recebem commit, push nem PR por conta deste plano.

**Leitura do plano e do contrato:** feita inteira na E001 — `plano/README.md`, `00_VISAO_E_ARQUITETURA.md`, `01_ANALISE_DOS_SISTEMAS.md`, `05_MANUAL_DA_IMPORTACAO.md`, os 21 arquivos de `plano/contrato/`, as duas partes do roteiro e `pesquisa/08_padroes_do_ecossistema.md`.

**Dúvidas de leitura:** nenhuma que trave etapa. As perguntas de negócio já registradas estão em `plano/PERGUNTAS_AO_CONTADOR.md` e são respondidas pelas decisões da seção 3.

## 2. Molde e kit: onde ler

O molde (`Promo_Supply_V2`) vence em convenção técnica. O kit (`Promo_Tarefas_Integra-o_Sistemas`) vence em regra de troca de arquivo com o ecossistema. Os dois são só leitura.

### Do molde

| O que ler | Onde |
| --- | --- |
| Forma atual das tabelas | `Promo_Supply_V2:src/integrations/supabase/types.ts` |
| Definição de tabela, função e política | `Promo_Supply_V2:supabase/migrations/` — vale a **última** definição, achada com `grep -rn "<nome>" supabase/migrations/` |
| Retrato do banco | branch `contexto`, `docs/contexto/00-INDEX.md`, e `inventario/estado/banco.json` |
| Base das funções de borda | `Promo_Supply_V2:supabase/functions/_shared/` |
| Regras do repositório | `Promo_Supply_V2:AGENTS.md` e `Promo_Supply_V2:docs/agentes/` |
| Versões e scripts do front | `Promo_Supply_V2:package.json` |
| Fluxo de integração contínua e guardas | `Promo_Supply_V2:.github/workflows/main.yml` e `guards.yml` |
| Versões do front, lint, padrões e convenções | `pesquisa/08_padroes_do_ecossistema.md`, seções 1, 7 e 9 |

### Do kit

| O que ler | Onde |
| --- | --- |
| Instruções de instalação e uso | `Promo_Tarefas_Integra-o_Sistemas:README.md` |
| Sincronização de arquivo compartilhado | `Promo_Tarefas_Integra-o_Sistemas:scripts/vendor-sync.mjs` |
| Estrutura de tabela e de evento do kit | `Promo_Tarefas_Integra-o_Sistemas:sql/` |
| Contrato de eventos do ecossistema | `Promo_Tarefas_Integra-o_Sistemas:contratos/registro.json` |

O kit entra no Comex como cópia versionada em `src/vendor/promo-tarefas/` e `supabase/promo-tarefas/`, marcada `linguist-vendored` no `.gitattributes` e fora do lint e do Prettier.

## 3. Decisões do dono que travam etapa

Copiadas da seção 8 de `plano/00_VISAO_E_ARQUITETURA.md` (fechadas pelo dono em 27/12/2026). A coluna do meio é o que vale; decisão fechada não dispensa a aprovação de PR com custo, produção ou segredo.

| Nº | Decisão | Padrão adotado no plano | Etapas afetadas |
| --- | --- | --- | --- |
| D-01 | Criar o projeto Supabase do Comex (tem custo mensal) | Criar projeto dedicado | E015 |
| D-02 | Hospedagem e molde: Vercel com o molde do Supply, ou Cloudflare com o molde do Promo 360 | Vercel e Supply | E483 |
| D-03 | Como pagar ao fornecedor estrangeiro | Começar por (c) — registro no Comex e lançamento manual no Finance; preparar (a) | E285, E290 |
| D-04 | Onde mora o cadastro do fornecedor estrangeiro | No Comex, com proposta de cadastro ao Singu | E291 |
| D-05 | O pedido de importação é do Comex ou vira pedido do Supply | Do Comex, com chave para espelhar no Supply | E293 |
| D-06 | Quem decide o NCM de produto de catálogo quando o parecer diverge | O Gifts decide; o Comex propõe | E289 |
| D-07 | Recebimento lançado no Comex ou só no Estoki | No Comex até a integração; depois espelho do Estoki | E292, E374 |
| D-08 | Links públicos para despachante e agente de carga | Desligados até o dono ligar | E281, E456 |
| D-09 | Exceções de exportação | Nenhuma | E282 |
| D-10 | Provedor de IA: DeepSeek direto ou pelo Fator X | DeepSeek direto | E271 |
| D-11 | Quais fontes pagas contratar | Nenhuma contratada pelo plano; conectores prontos e desligados | E251–E265, E496 |
| D-12 | Modalidade da primeira importação e trading | Sem padrão: o sistema simula as três | E497 |
| D-13 | Quem pode ver preço de compra | (a) todo papel com acesso ao processo lê os valores; quem não pode ver preço não recebe acesso | E025, E112, E119, E198 |
| D-14 | Pagar ao exterior exige duas pessoas | **Todo pagamento**, de qualquer valor (`alcada_pagamento_usd = 0`), por pessoa diferente de quem liberou | E182, E416, E453 |

**Estado de D-01 na execução:** o projeto Supabase do Comex já existe e está provisionado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 8, define a criação em E015). A E015 confere o projeto existente em vez de criar um segundo e registra a evidência na PR; a decisão de custo já está dada pelo dono.
