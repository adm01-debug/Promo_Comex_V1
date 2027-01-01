# Promo_Comex_V1

Sistema de importa??o do ecossistema Promo Brindes.

## O que ? o sistema

O Promo Comex responde a quatro perguntas, na ordem em que o neg?cio precisa delas:

1. **De quem os fornecedores nacionais compram l? fora?** Intelig?ncia de mercado: para cada importador nacional acompanhado, quem s?o os exportadores, quanto vendem e desde quando.
2. **Quem ? f?brica de verdade e vale a pena?** Fornecedores e compra: cadastro de fornecedores estrangeiros, evid?ncias, dilig?ncia, cota??o, amostra, inspe??o.
3. **Quanto custa trazer e por onde?** Simulador de custo por unidade, com os tributos de cada data, e comparador de porto, estado e modalidade.
4. **Em que p? est? cada importa??o?** Kanban de processos, do planejamento ao encerramento, com documentos, embarque, rastreio, aduana, pagamentos, custos, riscos e alertas.

Por cima dos quatro, o sistema carrega a experi?ncia do setor: manual por etapa, gloss?rio, biblioteca de riscos e listas de verifica??o.

## O que ele n?o faz

- N?o transmite declara??o de importa??o nem emite nota fiscal: guarda os dados e os arquivos e confere o que o despachante ou a trading fizeram.
- N?o paga: aprova e pede o pagamento. Quem paga ? o Finance.
- N?o ? dono de produto de cat?logo, de fornecedor nacional, de estoque nem de frete rodovi?rio: guarda a chave do sistema dono.
- N?o raspa site protegido: dado de fonte assinada entra por API contratada ou por arquivo exportado pelo usu?rio.

## M?dulos

| M?dulo | O que entrega | Contrato |
| --- | --- | --- |
| Intelig?ncia | Importadores, embarques, pares importador e fornecedor, rede, pre?os por NCM, homologa??es da Anatel, monitoramentos, fila de nomes, fontes | `dados_04`, `telas_2` |
| Fornecedores e compra | Fornecedores, evid?ncias, dilig?ncia, listas de busca, cota??o, comparador, amostra, inspe??o, mensagens, contratos | `dados_05`, `telas_2` |
| Processos | Kanban, lista, calend?rio, linha do tempo, mapa, detalhe com 12 abas, pedidos, embarques, free time, documentos, ocorr?ncias, recebimento | `dados_06`, `dados_07`, `dados_08`, `telas_1` |
| Financeiro | Pagamentos ao exterior, c?mbio, numer?rio, despesas, custos, fluxo de caixa, limite do Radar | `dados_08`, `dados_09`, `telas_3` |
| Simuladores | Custo de importa??o, comparador de cen?rios, cubagem, prazos, verificador de NCM, amostragem, incoterms, plano de importa??o | `dados_09`, `motor_de_custo`, `telas_3` |
| Conhecimento | Manual, gloss?rio, riscos, assistente, decis?es, li??es | `dados_10`, `telas_3` |
| Cadastros e configura??es | Produtos, NCM, parceiros, empresas, tradings, locais, tabelas, par?metros fiscais, Kanban, alertas, usu?rios, integra??es, auditoria | `dados_02`, `dados_03`, `telas_3` |

N?meros do contrato: 187 tabelas, 100 dom?nios, 28 vis?es, 100 fun??es de banco, 57 fun??es de borda e 115 telas.

## Tecnologia

| Camada | Escolha |
| --- | --- |
| Front | React 19, Vite 8 com SWC, TypeScript 5.9 estrito, Tailwind 4, shadcn/ui com Radix, TanStack Query 5, react-router-dom 7, react-hook-form com zod 4, recharts 3, `@dnd-kit`, date-fns 4, i18next, zustand |
| Mapa | MapLibre GL, com estilo aberto |
| Dados | Supabase: Postgres, Auth, Storage, Realtime, fun??es de borda em Deno; extens?es `pg_cron`, `pg_net`, `pg_trgm`, `unaccent`, `pgcrypto`, `supabase_vault`, `pgtap` |
| C?lculo | `packages/motor-custo`, TypeScript com `decimal.js` |
| Testes | Vitest, Testing Library, Playwright, `deno test`, pgTAP |
| Qualidade | ESLint, auditoria de RLS, verificador de contrato, confer?ncia do kit |
| Publica??o | Front na Vercel; fun??es e migra??es por fluxo do GitHub; merge em `main` ? produ??o |

## Como rodar na m?quina

1. Instale Node, npm, Docker, Supabase CLI e Deno nas vers?es de `docs/agentes/pre_requisitos.md`.
2. `npm ci`.
3. Copie `.env.example` para `.env.local` e preencha com os valores que `npx supabase status` mostra.
4. `npx supabase start` e depois `npx supabase db reset`.
5. `npm run gerar:tipos` e `npm run gerar:dominios`.
6. `npm run dev` e entre com um dos sete usu?rios de desenvolvimento.

Passo a passo em `docs/operacao/instalacao_local.md`.

## Comandos

| Comando | O que faz |
| --- | --- |
| `npm run dev` | Sobe o front em desenvolvimento |
| `npm run build` | Gera o pacote de produ??o em `dist/` |
| `npm run lint` | ESLint com trava de `service_role` e Prettier |
| `npm run typecheck` | `tsc -b` com TypeScript estrito |
| `npm run test` | Vitest: testes de unidade do front e dos scripts |
| `npm run teste:banco` | pgTAP no banco local (`supabase test db`) |
| `npm run e2e` | Playwright contra o Supabase local |
| `npm run gerar:tipos` | Regenera `src/integrations/supabase/types.ts` a partir do banco local |
| `npm run gerar:dominios` | Regenera `src/dominio/valores.ts` a partir do contrato |
| `npm run verificar:contrato` | Lista o que o contrato pede e o c?digo ainda n?o tem |
| `npm run docs:gerar` | Gera `docs/agentes/mapa-repo.md` a partir das pastas do repositório |
| `npm run docs:ci` | Confere o mapa sem gravar; sai com 1 se houver diferença |
| `npm run verificar` | Roda lint, tipos, testes, borda, banco, contagem e documento gerado |
| `npx supabase start` | Sobe os cont?ineres do banco local |
| `npx supabase db reset` | Apaga o banco local e reaplica migra??es e sementes |
| `deno test supabase/functions/<nome>` | Roda os testes de uma fun??o de borda |

## Onde est? cada coisa

| Pasta | Conte?do |
| --- | --- |
| `plano/` | Plano em 500 etapas, contrato do banco, das telas e das integra??es, manual da importa??o e simula??es |
| `pesquisa/` | Relat?rios de pesquisa que vieram antes do plano |
| `dados/` | Arquivos de carga do estudo |
| `docs/` | Documenta??o do sistema (veja a se??o Documenta??o) |
| `packages/motor-custo/` | Motor de custo puro em TypeScript |
| `src/` | Front: componentes, p?ginas, rotas, features, integra??o com o Supabase, dom?nio |
| `supabase/` | Migra??es, rollbacks, sementes, testes pgTAP e fun??es de borda |
| `scripts/` | Geradores e verifica??es (tipos, dom?nios, contrato, kit) |
| `.github/workflows/` | Integra??o cont?nua |

## Documenta??o

- `docs/agentes/` — como um agente de IA trabalha aqui: regras (`AGENTS.md`), pr—-requisitos, banco local e de migra——o, deploy, CI, regras de dom—nio, cat—logo e fornecedores, servi—os externos, ordem de leitura (`contexto-ia.md`) e o `mapa-repo.md` gerado por `npm run docs:gerar`
- `docs/banco/` ? padr?o de migra??o, testes de banco, matriz de permiss?es, dado sens?vel
- `docs/operacao/` ? instala??o local, Auth e Storage, cofre de segredos
- `docs/integracoes/` ? kit de tarefas e mapeamento do Bitrix24
- `docs/arquitetura/`, `docs/funcoes/`, `docs/usuario/` ? em constru??o pelas etapas da fase F28

## Regras

- Nenhum segredo entra no reposit?rio: senha, chave de API ou c?digo de login ficam fora.
- Nada ? apagado.
- Exporta??o de dados fica desligada at? ordem do dono.
- Merge em `main` ? produ??o: o executor nunca mescla PR com migra??o, `.github/`, segredo ou infraestrutura; essas PRs ficam abertas para o dono.
- Fato sem evid?ncia entra marcado como N?O VERIFICADO.
- Atualiza??o por PR.

## Estudo que deu origem ao sistema

| Arquivo | Conte?do |
| --- | --- |
| `plano/README.md` | **Comece aqui para construir.** Plano em 500 etapas, contrato do banco, das telas e das integra??es, manual da importa??o e simula??es. |
| `pesquisa/` | Onze relat?rios: Logcomex (tr?s), sistemas do setor, portos e estados, riscos, fontes gratuitas, padr?es do ecossistema, tributos. |
| `HISTORICO.md` | Mem?ria do estudo: objetivo, decis?es, mapa de fornecedores nacionais e exportadores, sistemas avaliados com ranking, sites de fornecedores, contas abertas, pend?ncias e pr?ximos passos. Ler antes de pesquisar de novo. |
| `dados/fabricas_mochila_made_in_china.csv` | 100 f?bricas auditadas de mochila coletadas no Made-in-China em 27/12/2026, com certificadora, tamanho, tipo de produto, pre?o e pedido m?nimo de dois exemplos. |

- `HISTORICO.md` nasceu do documento no Claude: https://claude.ai/artifact/XQDXSc7SLnWZW96BoEn8By
- O CSV ? c?pia da planilha: https://claude.ai/artifact/5Bf9HqiUx9eKcFfWdQLvbL. A origem e os limites do dado est?o em `dados/FONTE_fabricas_mochila.md`.

Em caso de diverg?ncia, vale o reposit?rio.
