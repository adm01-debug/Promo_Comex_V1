# Inventario do garimpo — Promo_Comex_V1

Varredura de tudo que foi descartado neste repositorio: PRs fechadas sem merge, branches fora da
main, refs de resgate, worktrees e codigo desligado. Uma linha por item, com a prova. A regra e
`~/projetos/_docs/ECOSSISTEMA-COORDENACAO` + `~/.copilot/skills/garimpo/SKILL.md`.

Vereditos: **A** ja esta na main igual ou melhor · **B** substituido por algo que faz tudo ·
**C** parcial ou ausente, deveria existir · **D** planejado e nunca iniciado · **E** removido por
ordem registrada do dono.

Base da varredura: `origin/main` em `06178c8` (48 migrations). A fila da F03-F08 vive nas branches
abertas hoje (#60, #65), que ainda esperam o dono por serem DDL.

## Contagem por fonte

| Fonte | Itens vistos | A | B | C | D | E |
|---|---|---|---|---|---|---|
| PRs fechadas sem merge (#13–#59) | 41 | 34 | 2 | 3 | 0 | 2 |
| Branches remotas fora da main | 18 | 16 | 0 | 2 | 0 | 0 |
| Refs de resgate (`arquivo/*`, `autosave/*`) | 44 | 43 | 0 | 0 | 0 | 1 |
| Stashes locais | 4 | 4 | 0 | 0 | 0 | 0 |
| Worktrees locais | 12 | 9 | 0 | 3 | 0 | 0 |
| Banco (migrations sem rollback) | 181 | 175 | 0 | 6 | 0 | 0 |

## PRs fechadas sem merge

| Origem | Item | Veredito | Evidencia | PR de entrega |
|---|---|---|---|---|
| #28 | migrations de monitoramento e layout de importacao | A | `20261229220100_monitoramento.sql` e `20261229220200_layout_importacao.sql` na main, conteudo identico (so o carimbo mudou) | — |
| #29 | idem #28, ajuste de teste | A | `supabase/tests/monitoramento.test.sql` e `layout_importacao.test.sql` na #65 | #65 |
| #32 | renumeracao das migrations de 30/12 | A | os 8 arquivos existem na main e na #65 com o mesmo blob | #65 |
| #34 | F04 logistica (dominios, embarque) | A | `20261230112650_dominios_logistica.sql` na #65, blob `f94800e3` igual | #65 |
| #35 | F05 (ledger) | A | so o `ledger.json` diferia; as migrations estao na #65 | #65 |
| #36 | F05 fornecedores | B | versoes da #65 sao posteriores e mais completas (mesmas tabelas e politicas) | #65 |
| #38 | F06 produto e conformidade | B | idem #36: a #65 tem os mesmos arquivos, evoluidos | #65 |
| #39 | F04 reordenacao | A | renomeacoes do #34, mesmo blob | #65 |
| #40 | rollbacks da F05 | A | os rollbacks da #65 cobrem os mesmos alvos | #65 |
| #41 | rollbacks da F05 (parte 2) | A | 3 de 3 arquivos com blob igual na #65 | #65 |
| #42 | rollbacks da F05 (parte 3) | A | 3 de 3 arquivos com blob igual na #65 | #65 |
| #43 | rollbacks da F06 | A | base da #65; superada pelas versoes posteriores | #65 |
| #44 | doc de conciliacao Loggi | E | removido pela #45 em 31/12 por ordem do coordenador (mural, linha 9604; repo publico) | — |
| #45 | remocao do doc Loggi | E | idem #44 | — |
| #46 | configuracao e excecao com exportacao (E033) | C -> feito | as migrations sao identicas a main; o teste ficou so como `supabase/provas/e033_configuracao_excecao_exportacao.prova.sql` (psql com RAISE NOTICE, fora da CI). O autosave `copilot/feat-e033-config-excecao-311231-1100` tinha o mesmo teste; resgatado como `supabase/tests/e033_configuracao_excecao_exportacao.test.sql` em pgTAP (35 assercoes, 47 arquivos/1168 testes ok no `supabase test db` local) | este ramo |
| #47 | testes de base | A | os 4 testes (`base_auditoria`, `base_isolamento`, `base_modelo_padrao`, `base_rota_eventos`) estao na #65 | #65 |
| #48 | checklist | A | doc vivo, conteudo ja incorporado | — |
| #52 | ledger | A | so `ledger.json`, ja refeito | — |
| #53 | 5 rollbacks da E033/E033b/E036/E037/E040 | C | os 5 existem so na #60, nao na #65: `20261231100000_revert_configuracao_sistema_excecao_exportacao.sql` e irmaos | #60 |
| #54 | teste de visoes fonte importador | B | a #60 tem versao evoluida (cria a empresa pelo helper, cita "credito: PR #54") | #60 |
| #56 | lote de rollbacks | A | conteudo equivalente na #65 | #65 |
| #57 | ledger | A | idem #52 | — |
| #58 | merge de `refs/tmp/garimpo2` | A | 280 arquivos equivalentes na #65 | #65 |
| #59 | achados da E179/E173 e pendencia da E217 no PROGRESSO | C | as duas linhas nao estao no `PROGRESSO.md` da main; a #61 alheia toca o mesmo arquivo, entao fica registrado aqui e a entrega espera a #61 | — |

## Banco: migrations sem rollback (agora fechadas)

| Origem | Item | Veredito | Evidencia | PR de entrega |
|---|---|---|---|---|
| F03 | `20261230095000_habilitacao_empresa` sem rollback | C → feito | era a unica migration da F03 sem reversao; ganhou `20261230095000_revert_habilitacao_empresa.sql`, provado em Postgres 17 descartavel | este ramo |
| F03 | `20261230095100_parceiro` sem rollback | C → feito | idem; `20261230095100_revert_parceiro.sql` derruba as duas tabelas e aborta com mensagem clara se houver filha externa | este ramo |
| F03 | rollbacks orfaos `20261230093001`, `093801`, `094201`, `094500`, `095900`, `096000` | A | nao sao orfaos: renomeacao do alvo. `cotacao_moeda` virou `moeda_cotacao`, `comex_ncm_busca` e gatilho da tabela `ncm`, `e069` e `e070` cobrem `produto_conformidade_catalogo` e `produto_preco_historico`. Os rollbacks por carimbo existem | — |
| F03 | `20261230095200` a `095500` com nome `revert_e062` a `revert_e065` | A | o nome cita a etapa, nao o alvo, mas o carimbo bate com a migration. Nao e perda | — |
| F03 | `20261231100310_visao_salva_e_preferencia` sem rollback na #65 | A | `20261231100800_revert_etiqueta_visao_preferencia.sql` cobre o alvo | #65 |
| F03 | `20261231100420_configuracao_do_sistema_e_rotinas` sem rollback na #65 | A | `20261231100600_configuracao_e_excecao` mais os rollbacks da #60 cobrem o alvo | #65 / #60 |

## Refs de resgate, autosaves e stashes (segunda varredura)

`git ls-remote origin 'refs/autosave/*'` trouxe 44 autosaves (`refs/autosave/branches/*` e `refs/autosave/stash/*`). A varredura anterior
dizia 0 nessa fonte (nao tinha feito `fetch` dos refs). Todos foram abertos e comparados por blob:

| Origem | Item | Veredito | Evidencia | PR de entrega |
|---|---|---|---|---|
| autosave `claude/chore-proof-fix-3-311231-1830` | prova E024 aceita 0 ou 9 chaves | A | a condicao `v_n <> 0 and v_n <> 9` ja esta na migration `20261230210000_corrige_prova_kit_auditoria_e039.sql:51` (main, #60 e #65) | n/a (A na main: `20261230210000_corrige_prova_kit_auditoria_e039.sql:51`) |
| autosave `claude/feat-f06-frete-aduana-311231-2100` | 66 migrations da F06/F08 | B | `20261230112600/12650_dominios_logistica.sql` identica (renomeada 12600->12650); `090000`, `091000` e `092000` sao as versoes antigas de `20261231100000/100000/100100/100200/100300` (mesmas tabelas e objetos, cabecalho e `begin`/`commit` diferentes); demais arquivos com blob igual a #65. O que mais difere sao os rollbacks (sem `begin;` a #65, com `begin;` o autosave) e o `ledger.json` | #65 |
| autosave `claude/fix-escada-fases-311231-2045` | #36 e as 20 rollbacks da F05 | B | migrations com blob igual a #65; rollbacks mesmos alvos (so o `begin;` e as linhas variam) | #65 |
| autosave `copilot/feat-e033-config-excecao-311231-1100` | teste pgTAP da E033 | C -> feito | as duas migrations sao byte a byte iguais as da main; o teste nao existia na main nem nas #60/#65, so em `supabase/provas/` (formato psql, fora da CI). Resgatado em `supabase/tests/e033_configuracao_excecao_exportacao.test.sql` | este ramo |
| autosave `copilot/feat-e036-e037-transversais-311231-0930` | 4 testes de base | A | blob igual a main e a #65 (`base_auditoria`, `base_isolamento`, `base_modelo_padrao`, `base_rota_eventos`) | #65 |
| autosave `copilot/feat-garimpo-f04-f08-0101-1400` | base da #65 | A | os 8 caminhos unicos sao identicos a #65 (1 diff e `perfis_papeis` sem o papel automatico) | #65 |
| autosave `copilot/chore-juncao-plano-3112-2300` | juncao das 11 PRs | A | `monitoramento`/`layout_importacao` com blob igual a #65; so mudava carimbo de nome | #65 |
| autosave `copilot/fix-matriz-conferir-data-311231-1901` | conferencia da matriz ignora a data do rodape | A | `scripts/gerar-matriz-permissoes.mjs:330-334` na main ja parte da data gravada no documento | n/a (A na main: `scripts/gerar-matriz-permissoes.mjs:330-334`) |
| autosave `tmp/merge43` | merge de main na F04-F08 | A | nao cria arquivo novo: identico a #65 no `docs/agentes/banco_local.md` | #65 |
| autosaves `copilot/chore-retira-pedido-loggi-311231-0940` e `copilot/docs-pedido-loggi-311231-0930` | #44 e #45 | E | removidos por ordem do coordenador (mural, linha 9604) | n/a (E: ordem do coordenador no mural, linha 9604) |
| autosaves `copilot/feat-e036...` etc. (demais 31) | base comum | A | os refs apontam para commits que ja estao em #60/#65 (ancestralidade e blob conferidos) | n/a (A: ancestralidade e blob conferidos contra #60/#65) |
| stash `0b7c6da` (f00-estrutura / f16b-tentativa) | rascunho do plano (43 arquivos, todos em `plano/`) | B | rascunho antigo (27/12 17:51) com numeracao velha (E268/E269/E275 no lugar de E274/E275/E276/E277): a main ja renumerou e tem o texto revisado (`plano/etapas/F01_supabase_base.md:488-504`); nenhum arquivo fora de `plano/`, nenhum codigo | n/a (B: texto revisado na main, `plano/etapas/F01_supabase_base.md:488-504`) |
| stash `1da662f` (ledger-local-311231-1900) | ledger local | A | so `ledger.json` local, refeito na #65 | #65 |
| stash `6cb3a0f` (e036-e037-e-gatilhos) | gatilhos e036/e037 | A | conteudo ja em `20261231100200/100300` | #65 |
| stash `d1e5836` (e036-e037-corrigido) | correcao e036/e037 | A | mesmos arquivos da #65 | #65 |

## Branches e worktrees

| Origem | Item | Veredito | Evidencia | PR de entrega |
|---|---|---|---|---|
| `copilot/fix-garimpo-f03-f19-311231-2350` | #60, fila da F03 e F19 | C | aberta e verde (CI 53097191693); espera o dono por ser DDL | #60 |
| `copilot/feat-garimpo-f04-f08-main-0101-1500` | #65, fila da F04 a F08 | C | aberta e verde; espera o dono por ser DDL | #65 |
| 16 demais branches remotas | filas ja absorvidas pela #60 e pela #65 | A | conteudo coberto em comparacao por blob | — |

## Observacoes

- Nenhuma branch, ref ou stash foi apagado por esta varredura.
- A #61 e de outro agente e toca `PROGRESSO.md` e `CHECKLIST.md`: nada aqui escreve nesses dois arquivos.
- Segunda varredura completa ainda pendente: sera feita depois do merge das PRs abertas.