# Contexto para IA — o que ler primeiro, e em que ordem

Ordem recomendada para qualquer agente (humano ou IA) que chega no repositório:

| # | Arquivo | Para quê |
| --- | --- | --- |
| 1 | `AGENTS.md` | Regras do dono: onde trabalhar, postura, Fluxo Git, banco, serviços, fronteiras; `CLAUDE.md` só aponta para ele |
| 2 | `README.md` | O que é o sistema, instalação e comandos |
| 3 | `docs/agentes/pre_requisitos.md` e `docs/agentes/banco_local.md` | Ferramentas e banco local |
| 4 | `docs/agentes/mapa-repo.md` | Pastas, o que há em cada uma e quantos arquivos (gerado; não editar à mão) |
| 5 | `docs/agentes/banco.md` + `docs/banco/padrao_de_migracao.md` | Antes de SQL, migration ou teste de banco |
| 6 | `docs/agentes/regras-dominio.md` | As regras que nenhum agente pode quebrar |
| 7 | `docs/agentes/servicos-externos.md`, `deploy.md`, `github-ci.md`, `catalogo-e-fornecedores.md` | Ao mexer em integração, publicação, CI ou outro sistema |
| 8 | `plano/README.md` + a etapa em `plano/etapas/` + os trechos do contrato que ela cita (`plano/contrato/`) | O roteiro e o contrato; ler a etapa inteira antes de codificar |
| 9 | `plano/00_VISAO_E_ARQUITETURA.md` §8 | Decisões do dono (D-01..D-14); `PROGRESSO.md` "Decisões pendentes" para o que aguarda o dono |
| 10 | `docs/integracoes/kit_promo_tarefas.md` e `docs/integracoes/bitrix24_mapeamento.md` | Kit e mapeamento legado (Bitrix24 em substituição) |

## Documentos gerados

- `docs/agentes/mapa-repo.md`: gerado por `npm run docs:gerar` a partir da árvore do repositório; saída
  ordenada e sem data. `npm run docs:ci` confere sem gravar e sai 1 quando difere (roda no job `banco`).
- Este repositório **não tem** branch `contexto`, inventário ao vivo nem guia gerado de contexto como o
  Supply: aqui a orientação de entrada é este arquivo. Quando houver, nasce com gerador próprio em
  `scripts/gerar-docs.mjs` e esta tabela é atualizada.

## Regras de leitura

- Não sabe? Diga; não invente tabela, coluna, rota, função, alíquota nem endereço externo (regras 2 e 3 de
  `AGENTS.md`).
- Leia só o trecho necessário; para buscar por texto, olhe primeiro o `mapa-repo.md`.
- Abriu o chat sem tarefa dada? Veja a fila do sistema, a fila de tarefas (`exec:copilot` + `estado:pronta`)
  e o mural; achou algo para terminar, avise e faça (regras do ecossistema em `~/REGRAS-DOS-AGENTES.md` §11).
