# Promo Comex V1 — visão e arquitetura

## 1. Para que serve

O Promo Comex é o sistema de importação da Promo Brindes. Ele responde a quatro perguntas, na ordem em que o negócio precisa delas:

1. **De quem os fornecedores nacionais compram lá fora?** Inteligência de mercado: para cada importador nacional acompanhado (XBZ, Asia Import, Stricker, 88 Brindes, Artfacas, HWJ), quem são os exportadores na China e na Índia, quanto vendem, o quê e desde quando.
2. **Quem é fábrica de verdade e vale a pena?** Fornecedores e compra: cadastro de fornecedores estrangeiros, evidências de fábrica ou trading, diligência, cotação, amostra, inspeção.
3. **Quanto custa trazer e por onde?** Simulador de custo por unidade, com os tributos de cada data, e comparador de porto, estado e modalidade.
4. **Em que pé está cada importação?** Kanban de processos, do planejamento ao encerramento, com documentos, embarque, rastreio, aduana, pagamentos, custos, riscos e alertas.

Por cima dos quatro, o sistema carrega a experiência do setor: manual por etapa, glossário, biblioteca de riscos com mitigação, listas de verificação e alertas, para que uma equipe que nunca importou não erre no que é sabido.

## 2. O que o sistema não faz

- Não transmite declaração de importação nem emite nota fiscal: guarda os dados e os arquivos e confere o que o despachante ou a trading fizeram.
- Não paga: aprova e pede o pagamento. Quem paga é o Finance.
- Não é dono de produto de catálogo, de fornecedor nacional, de estoque nem de frete rodoviário: guarda a chave do sistema dono.
- Não raspa site protegido. Dado de fonte assinada entra por API contratada ou por arquivo exportado pelo usuário; fonte aberta com API ou arquivo público entra por conector.

## 3. Módulos

| Módulo | O que entrega | Contrato |
| --- | --- | --- |
| Inteligência | Importadores, embarques, pares importador e fornecedor, rede, preços por NCM, homologações da Anatel, monitoramentos, fila de nomes, fontes | `dados_04`, `telas_2` |
| Fornecedores e compra | Fornecedores, evidências, diligência, listas de busca, cotação, comparador, amostra, inspeção, mensagens, contratos | `dados_05`, `telas_2` |
| Processos | Kanban, lista, calendário, linha do tempo, mapa, detalhe com 12 abas, pedidos, embarques, free time, documentos, ocorrências, recebimento | `dados_06`, `dados_07`, `dados_08`, `telas_1` |
| Financeiro | Pagamentos ao exterior, câmbio, numerário, despesas, custos, fluxo de caixa, limite do Radar | `dados_08`, `dados_09`, `telas_3` |
| Simuladores | Custo de importação, comparador de cenários, cubagem, prazos, verificador de NCM, amostragem, incoterms, plano de importação | `dados_09`, `motor_de_custo`, `telas_3` |
| Conhecimento | Manual, glossário, riscos, assistente, decisões, lições | `dados_10`, `telas_3` |
| Cadastros e configurações | Produtos, NCM, parceiros, empresas, tradings, locais, tabelas, parâmetros fiscais, Kanban, alertas, usuários, integrações, auditoria | `dados_02`, `dados_03`, `telas_3` |

Números do contrato: 187 tabelas, 100 domínios, 28 visões, 100 funções de banco, 57 funções de borda e 115 telas.

## 4. Arquitetura

```
Navegador (React)
   │  supabase-js: leitura por visões, escrita por funções do banco, Realtime
   ▼
Supabase do Comex ── Postgres (tabelas, RLS, funções, gatilhos, pg_cron)
   │                 Storage (documentos, fotos, importações, relatórios)
   │                 Auth
   │                 Funções de borda (Deno)
   │                    ├─ conectores de fonte ──► Banco Central, Portal Único, Comex Stat, Anatel, CNPJ...
   │                    ├─ conectores pagos ─────► Logcomex, Won.dev, rastreio
   │                    ├─ automações ───────────► alertas, avisos, resumo, IA, PDF
   │                    └─ links públicos ◄────── fornecedor, parceiro
   │
   └─ kit de eventos (outbox → eventos-despachante → eventos-inbox) ◄──► Finance, Estoki, Gifts, Singu, Supply, Zapp
```

Princípios:
- **Regra de negócio no banco.** Mover etapa, liberar pagamento, ratear custo, resolver nome: tudo é função do Postgres, testada no banco. A tela chama.
- **Leitura por visão.** Cada tela lê uma visão desenhada para ela; a visão respeita o RLS de quem consulta.
- **Três camadas de dado externo.** Bruto (o que a fonte mandou), normalizado e consolidado. Trocar de fonte ou reprocessar não perde nada.
- **Fonte é peça trocável.** Todo conector implementa o mesmo contrato, tem teto de gasto e pode ser desligado sem quebrar o sistema.
- **Parâmetro com vigência.** Alíquota, percentual e regra fiscal ficam em tabela com data de início, base legal e data da última conferência.
- **Motor de custo puro.** Uma função em TypeScript, sem banco e sem rede, usada no navegador e no servidor, com casos de referência.
- **Integração por evento.** Com os outros sistemas da empresa, só pelo barramento do kit e por leitura autorizada. O sistema funciona completo sem nenhuma integração ligada.
- **Tudo auditável.** Trilha de auditoria, linha do tempo por entidade, registro de cada chamada externa e de cada consumo de fonte paga.

## 5. Tecnologia

Mesma base do `Promo_Supply_V2`, o molde do ecossistema. As versões são as do molde no dia da execução; as abaixo são as lidas em 27/12/2026.

| Camada | Escolha |
| --- | --- |
| Front | React 19, Vite 8 com SWC, TypeScript 5.9 estrito, Tailwind 4, shadcn/ui com Radix, TanStack Query 5, react-router-dom 7, react-hook-form com zod 4, recharts 3, `@dnd-kit` para o Kanban, date-fns 4, i18next, zustand, lucide-react, sonner, cmdk |
| Mapa | MapLibre GL, com estilo aberto |
| Dados | Supabase: Postgres, Auth, Storage, Realtime, funções de borda em Deno; extensões `pg_cron`, `pg_net`, `pg_trgm`, `unaccent`, `pgcrypto`, `supabase_vault`, `pgtap` |
| Cálculo | `packages/motor-custo`, TypeScript com `decimal.js` |
| Testes | Vitest, Testing Library, Playwright, `deno test`, pgTAP |
| Qualidade | ESLint, auditoria de RLS, verificador de contrato, conferência do kit |
| Publicação | Front na Vercel; funções e migrações por fluxo do GitHub; merge em `main` é produção |
| Observabilidade | Sentry, log estruturado com identificador de requisição, batimento de rotinas, alertas de sistema |
| E-mail e avisos | Resend; WhatsApp a colaboradores pelo Zapp |
| IA | DeepSeek pelo `_shared/ai_gateway.ts` do molde; toda função de IA é opcional e tem teto de gasto |

Diferenças em relação ao molde, decididas aqui e reversíveis:
- **Banco local para desenvolver.** O Supply não tem banco local; o Comex usa o Supabase CLI local para o executor trabalhar sem tocar produção. Produção só recebe migração por PR aprovada.
- **Um gerenciador de pacotes.** Só npm, para não manter dois arquivos de trava.
- **Domínios como texto com restrição**, não enum, salvo `app_role`.
- **Kanban do processo com `@dnd-kit` sobre a própria entidade**, como os Kanbans de domínio do Supply; as tarefas que as etapas geram ficam no kit.

## 6. Estrutura do repositório

```
AGENTS.md  CLAUDE.md  README.md  PROGRESSO.md  .env.example  vercel.json
plano/            este plano
pesquisa/         relatórios de pesquisa
dados/            arquivos de carga do estudo (lista de fábricas)
docs/             agentes/  arquitetura/  banco/  funcoes/  integracoes/  operacao/  usuario/
packages/motor-custo/     src/  casos/  testes
src/
  components/ui/          shadcn
  components/             componentes compartilhados
  features/<domínio>/     components/  hooks/  schemas/  types/
      (acesso, inicio, processos, pedidos, embarques, documentos, aduana, financeiro, custos, simulador,
       inteligencia, fornecedores, cotacoes, amostras, inspecoes, conhecimento, cadastros, config, publico, tarefas)
  pages/<rota>/           uma pasta por rota
  routes/                 AppRoutes.tsx  papeisPorRota.ts
  integrations/supabase/  client.ts  types.ts (gerado)
  dominio/                valores.ts (gerado do contrato)
  lib/  stores/  i18n/  locales/pt|en|zh/  styles/
  vendor/promo-tarefas/   cópia do kit, não editar
supabase/
  config.toml
  migrations/  rollbacks/  seeds/  tests/
  functions/_shared/  functions/<nome>/
  promo-tarefas/          modelos do kit, só referência
scripts/                  gerar-tipos, gerar-dominios, verificar-contrato, rls-audit, check-promo-tarefas
.github/workflows/
```

## 7. Decisões de arquitetura

| Código | Decisão | Motivo |
| --- | --- | --- |
| DEC-01 | Sistema próprio, com dado de terceiros comprado ou aberto | Nenhum sistema de mercado junta inteligência, fornecedor, custo e processo; o dado de quem importa de quem já existe à venda |
| DEC-02 | Molde `Promo_Supply_V2` e kit do ecossistema | Nascer igual aos outros sistemas e já integrado |
| DEC-03 | Projeto Supabase dedicado | Padrão do ecossistema: um banco por sistema |
| DEC-04 | Cobrir importação direta, conta e ordem e encomenda | O dono ainda não decidiu a modalidade; o processo guarda quem registra a declaração |
| DEC-05 | DUIMP como padrão | O registro de DI foi desligado em 11/12/2026 |
| DEC-06 | Motor de custo com regime por data | A cobrança de CBS e IBS começa em 01/03/2027; até lá valem PIS, COFINS e IPI |
| DEC-07 | Fontes pagas por conector trocável e por arquivo | Logcomex e 52wmb são as fontes escolhidas; o 52wmb não tem API |
| DEC-08 | Toda fonte aberta útil vira conector | Pedido do dono: quanto mais informação, melhor |
| DEC-09 | Classificação fábrica ou trading por evidências com peso | Nenhuma plataforma entrega isso pronto |
| DEC-10 | Integração em três níveis, funcionando sem nenhuma | A cadeia de pagamento do ecossistema exige pedido do Supply e CNPJ do favorecido |
| DEC-11 | Exportação desligada por padrão | Decisões DD-07 e DD-97 do ecossistema |
| DEC-12 | Dados bancários de fornecedor em tabela própria, cifrados, com trava de pagamento a cada mudança | Defesa contra o golpe da troca de conta |
| DEC-13 | IA sempre opcional, com revisão humana e teto de gasto | Custo e confiabilidade |

## 8. Decisões do dono

**Fechadas pelo dono em 27/12/2026.** D-14 foi definida como segunda aprovação em todo pagamento ao exterior; as demais ficaram no padrão da tabela. D-12 é decidida depois de simular as três modalidades (E504). A coluna do meio é o que vale. Decisão fechada não dispensa a aprovação de PR com custo, produção ou segredo.

| Nº | Decisão | Padrão adotado no plano | Etapas afetadas |
| --- | --- | --- | --- |
| D-01 | Criar o projeto Supabase do Comex (tem custo mensal) | Criar projeto dedicado | E015 |
| D-02 | Hospedagem e molde: Vercel com o molde do Supply, ou Cloudflare com o molde do Promo 360 | Vercel e Supply | E490 |
| D-03 | Como pagar: (a) fornecedor estrangeiro direto, com evento novo e mudança no Finance; (b) favorecido nacional pela cadeia que já existe, com pedido no Supply; (c) registro no Comex e lançamento manual no Finance | Começar por (c); preparar (a) | E292, E297 |
| D-04 | Onde mora o cadastro do fornecedor estrangeiro: no Comex ou no Singu | No Comex, com proposta de cadastro ao Singu | E298 |
| D-05 | O pedido de importação é do Comex ou vira pedido do Supply | Do Comex, com chave para espelhar no Supply | E300 |
| D-06 | Quem decide o NCM de produto de catálogo quando o parecer de importação diverge | O Gifts decide; o Comex propõe | E296 |
| D-07 | Recebimento: lançado no Comex ou só no Estoki | No Comex até a integração; depois espelho do Estoki | E299, E381 |
| D-08 | Links públicos para despachante e agente de carga | Desligados até o dono ligar | E288, E463 |
| D-09 | Exceções de exportação | Nenhuma | E289 |
| D-10 | Provedor de IA: DeepSeek direto, como o Supply, ou pelo Fator X | DeepSeek direto | E278 |
| D-11 | Quais fontes pagas contratar: Logcomex (rastreio, embarques, NCM), 52wmb, Won.dev, agregador de rastreio | Nenhuma contratada pelo plano; conectores prontos e desligados | E251–E265, E503 |
| D-12 | Modalidade da primeira importação e trading, se houver | Sem padrão: o sistema simula as três | E504 |
| D-13 | Quem pode ver preço de compra: o banco não esconde coluna, então (a) todo papel com acesso ao processo lê os valores do processo e do pedido, e quem não pode ver preço não recebe acesso; ou (b) separar os valores em tabelas próprias, com mais quatro tabelas e ajuste em cerca de doze etapas | (a) | E025, E112, E119, E198 |
| D-14 | Pagar ao exterior exige duas pessoas (uma inclui a conta, outra verifica). Quando pedir segunda aprovação de diretor | **Todo pagamento**, de qualquer valor (`alcada_pagamento_usd = 0`), por pessoa diferente de quem liberou | E182, E423, E460 |

## 9. Fatos de 27/12/2026 que o plano assume

- A cobrança de CBS, IBS e Imposto Seletivo começa em 01/03/2027, por acordo homologado no STF em 21/12/2026 e comunicado da Receita e do Comitê Gestor em 23/12/2026; ainda cabe apreciação do plenário.
- O registro de DI e de DSI foi desligado em 11/12/2026.
- A habilitação limitada no comércio exterior tem faixas de US$ 50 mil e US$ 150 mil por período de seis meses consecutivos, contados pelo valor aduaneiro; o limite vale também para o adquirente na conta e ordem e para o encomendante na encomenda (IN RFB 1.984/2020, art. 17).
- A documentação da Logcomex não lista campo de exportador nos dados marítimos de importação do Brasil do produto de embarques por empresa; há "provável exportador" no produto por NCM e nos dados aéreos. Confirmar com a Logcomex antes de contratar.
- O 52wmb mostrou os cinco maiores fornecedores da XBZ com conta grátis e não tem API documentada.

Tudo isso está nos relatórios de `pesquisa/`, com a fonte. O executor reconfere o que for regra fiscal antes de gravar em carga.
