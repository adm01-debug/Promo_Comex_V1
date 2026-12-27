# Progresso

Registro de execução do plano de `plano/`. A rotina de fechamento de cada etapa está em `CONTRIBUINDO.md`, seção "Como marcar uma etapa".

## Etapas

| Etapa | Situação | Data | PR | Evidência |
| --- | --- | --- | --- | --- |
| E001 | aguardando dono | 27/12/2026 | #13 | `docs/pre-requisitos.md`, molde e kit, decisões do dono |
| E002 | aguardando dono | 27/12/2026 | #13 | estrutura de pastas, `.gitignore`, `.editorconfig`, `.gitattributes` |
| E003 | aguardando dono | 27/12/2026 | #13 | `CONTRIBUINDO.md` e modelo de PR |
| E004 | aguardando dono | 27/12/2026 | #13 | `package.json` com 11 scripts, `.npmrc`, `.nvmrc`; `npm run lint` código 0 |
| E005 | aguardando dono | 27/12/2026 | #13 | Supabase CLI 3.8.0, `supabase/config.toml`, `docs/banco/` |
| E006 | aguardando dono | 27/12/2026 | #13 | `vite build` código 0; página de estado em `src/App.tsx` |
| E007 | aguardando dono | 27/12/2026 | #13 | `npx tsc -b` código 0; ESLint com a trava de `service_role` |
| E008 | aguardando dono | 27/12/2026 | #13 | `npx vitest run` código 0 |
| E009 | aguardando dono | 27/12/2026 | #13 | `deno task verificar` código 0 |
| E010 | aguardando dono | 27/12/2026 | #13 | `npm run teste:banco` → `All tests successful. Files=2, Tests=4`; teste destrutivo deu `Result: FAIL` |
| E011 | aguardando dono | 27/12/2026 | #13 | `.github/workflows/main.yml` com 4 tarefas; `actionlint` código 0 |
| E012 | aguardando dono | 27/12/2026 | #13 | `node scripts/validar-ambiente.mjs` → `48 variáveis conferidas`, código 0; `npx vitest run` → 18 testes |
| E013 | aguardando dono | 27/12/2026 | #13 | `node scripts/verificar-contrato.mjs` → 495 pendentes, código 0; `--estrito` código 1; 30 testes |
| E014 | aguardando dono | 27/12/2026 | #13 | este arquivo, a seção "Como marcar uma etapa" e o checklist |

## Aguardando o dono

| PR | Etapa | Motivo | Desde |
| --- | --- | --- | --- |
| #13 | E003 | arquivo em `.github/`, que a regra 8 reserva ao dono | 27/12/2026 |
| #13 | E011 | `.github/workflows/main.yml` é fluxo de integração contínua, reservado ao dono pela regra 8 | 27/12/2026 |

A PR #13 reúne as etapas E001 a E014 e também a fase F16B do plano (as nove plataformas de venda da China). Enquanto ela estiver aberta, as etapas acima ficam em `aguardando dono` e não em `concluída`.

## Achados

- 27/12/2026, E013: a soma dos itens do contrato subiu de 484 para 495 depois da F16B (190 tabelas, 28 visões, 101 funções, 60 funções de borda e 116 telas). O texto da etapa cita 484; a contagem real é do contrato atual.
- 27/12/2026, E012: `plano/contrato/integracoes.md`, seção 6, não lista os nomes concretos de `PROMO_EVENTOS_<DESTINO>` nem os valores aceitos de `VITE_APP_ENV` e de `PORTAL_UNICO_AMBIENTE`. O padrão entrou comentado no `.env.example` e os nomes nascem na E301.
- 27/12/2026, E013: o contrato não diz em que arquivo de `src/routes/` fica a lista de rotas completas. A comparação de telas usa texto literal e pode precisar de ajuste na E308 ou na E476.
- 27/12/2026, E004 e E006: nem o plano nem `pesquisa/08_padroes_do_ecossistema.md` registram a versão do Node do molde. Seguiu-se a LTS ativa (Node 24).
- 27/12/2026, F16B: a `main` já tinha sido renumerada por outra sessão (E267 virava E274). A F16B entrou como E267 a E273 e o plano passou de 500 para 507 etapas.

## Decisões pendentes do dono

- **D-01** — criar o projeto Supabase do Comex (tem custo mensal). Padrão adotado no plano: criar projeto dedicado. Trava a etapa **E015**. O projeto `vmxavgdzulhqdrydkmlj` já existe e a E015 confere o que está lá antes de criar outro.
