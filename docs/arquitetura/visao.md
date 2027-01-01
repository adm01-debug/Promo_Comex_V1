# Visão da arquitetura — Promo Comex

Este documento descreve o que está **construído** no repositório, não o que o plano pede. Onde a
execução mudou algo do plano (`plano/00_VISAO_E_ARQUITETURA.md`), a diferença está apontada na
seção "Diferenças para o plano". O plano aprovado continua sendo a referência de especificação e
não é editado por este documento.

## 1. O que o sistema é

O Promo Comex é o sistema de importação da Promo Brindes. Responde, na ordem em que o negócio
precisa: **de quem os fornecedores nacionais compram lá fora** (inteligência), **quem é fábrica
de verdade** (fornecedores e compra), **quanto custa trazer e por onde** (simuladores) e **em que
pé está cada importação** (processos, embarques, documentos, aduana, financeiro e custos). Por cima
dos quatro, carrega a experiência do setor: manual, glossário, riscos, listas de verificação e
alertas.

O sistema **não** paga, **não** transmite declaração, **não** é dono de produto de catálogo, de
fornecedor nacional, de estoque nem de frete rodoviário, e **não** raspa site protegido.

## 2. Módulos e o que já existe

| Módulo | Contrato | Situação no repositório (01/2027) |
| --- | --- | --- |
| Acesso e base | `dados_01`, `dados_02` | Molde, perfis, papéis, RLS, auditoria, notificações, observabilidade, cofre de segredos, `tenant_id` e empresa |
| Inteligência | `dados_04` | Tabelas de importador nacional, fornecedor exterior, embarque registro, relação comercial, monitoramento, homologação Anatel, preço de referência NCM, fila de resolução de entidade e tabelas de fonte (execução, bruto, consumo) — migrações de 29/12/2026 |
| Fornecedores e compra | `dados_05` | `fornecedor_exterior`, classe e evidência, aliases; demais tabelas (cotação, amostra, inspeção, contrato) ainda no contrato |
| Processos | `dados_06`, `dados_07`, `dados_08` | `embarque_registro`, `anexo`, `link_publico`, `atividade`, `comentario`, `visao_salva`, etiquetas, preferências; o núcleo de processo entra nas fases F07 a F10 |
| Financeiro | `dados_08`, `dados_09` | Ainda no contrato; o banco traz só o cofre e o observável |
| Simuladores | `dados_09`, `motor_de_custo` | `packages/motor-custo` criado como pasta (E429), casos de referência na fase F15/F25 |
| Conhecimento | `dados_10` | Ainda no contrato |
| Front | `telas_1` a `telas_3` | 116 rotas registradas com guarda de papel (E307), telas provisórias; `src/features` com acesso, layout e tarefas (kit) |
| Bordas | `integracoes.md` | Kit `promo-tarefas`: `tarefas-api`, `tarefas-inbox`; kit de eventos: `eventos-despachante`, `eventos-inbox`; `_shared` com autenticação, logger, segurança, telemetria, leitor de página |

A contagem exata do contrato (187 tabelas, 28 visões, 100 funções de banco, 57 funções de borda,
115 telas) está no `plano/ferramentas/validar_plano.py`, que hoje imprime `190 tabelas, 100
domínios, 28 visões, 101 funções, 60 funções de borda, 116 telas` — inclui as domínios e funções
do molde e do kit.

## 3. Arquitetura construída

```
Navegador (React 19 + Vite 8 + TS 5.9)
   │  supabase-js: leitura por visões, escrita por funções do banco, Realtime
   ▼
Supabase do Comex ─ Postgres (tabelas, RLS, funções, gatilhos, pg_cron)
   │                 Storage (documentos, fotos, importações, relatórios)
   │                 Auth
   │                 Funções de borda (Deno)
   │                    ├─ conectores de fonte (Banco Central, Portal Único, Comex Stat, Anatel…)
   │                    ├─ conectores pagos (Logcomex, Won.dev, rastreio)
   │                    ├─ automações (alertas, avisos, resumo, IA, PDF)
   │                    └─ links públicos (fornecedor, parceiro)
   │
   └─ kit de eventos (outbox → eventos-despachante → eventos-inbox) → Finance, Estoki, Gifts, Singu, Supply, Zapp
```

Princípios que o código já segue:

- **Regra de negócio no banco.** `SECURITY DEFINER` com `SET search_path = public, pg_temp`, conferência
  de quem chama na primeira linha, `GRANT` e RLS na mesma migração, bloco `DO $prova$` no fim.
- **Leitura por visão.** `vw_fonte_saude`, `vw_importador_resumo`, `vw_importador_fornecedores`, `vw_matriz_importador_fornecedor`, `vw_fornecedor_resumo`, `vw_preco_ncm_comparado`, `vw_chaves_sem_dono` criadas
  nas migrações de 29 a 31/12/2026 com `security_invoker` (ver `docs/banco/`).
- **Três camadas de dado externo.** `fonte_dados` → `fonte_execucao` → `fonte_item_bruto` →
  normalizado/consolidado (`importador_nacional`, `fornecedor_exterior`, …).
- **Parâmetro com vigência** `regime_tributario` já criado em `20261228170000_multiempresa.sql`.
- **Integração por evento**, pelo kit (`evento_destinos`, `outbox`, `evento_inbox`, `evento_inbox_erros`).
- **Tudo auditável**: `audit_logs`, `atividade`, `integracao_chamada_log`, `edge_function_calls`, `fonte_consumo`.
- **Configuração em `configuracao_sistema`** (`20261231100000`) e exportação desligada por padrão
  (`excecao_exportacao`, `20261231100100`).

## 4. Stack real (lida de `package.json` em 01/01/2027)

| Camada | O que está instalado |
| --- | --- |
| Front | React 19.3.1, Vite 8.4.6, TypeScript 5.9.3, Tailwind 4.3.5, TanStack Query 5.108.9, react-router-dom 7.18.8, zustand 5.1.0, zod 4.6.7, sonner 2.0.8, cmdk 1.1.1, lucide-react 1.94.0, Radix UI, framer-motion 15.0.3 |
| Kanban do kit | `@hello-pangea/dnd` 18.0.1 (quadro do kit `promo-tarefas`) |
| Kanban de processos | `@dnd-kit` previsto (F21) — a biblioteca do kit não se troca |
| Dados | `@supabase/supabase-js` 2.121.0; Supabase CLI 3.8.0 (local), PostgreSQL 17.12.0.012 (imagem do CLI) |
| Testes | Vitest 5.1.2, Testing Library, pgTAP (`supabase test db`), `deno test` |
| Qualidade | ESLint (trava de `service_role`), Prettier, `scripts/verificar-contrato.mjs`, `scripts/check-migrations.mjs`, `scripts/validar-ambiente.mjs`, `scripts/check-promo-tarefas.mjs` |
| Node | >=24.19.0, npm >=11.17.0 (o único gerenciador) |
| Borda | Deno (kit `promo-tarefas` e funções `_shared`) |
| Observabilidade | Sentry (`VITE_SENTRY_DSN`), log estruturado com `request_id`, `cron_heartbeats`, `system_alerts`, `security_logs` |

## 5. Diferenças para o plano

- **Banco local para desenvolver**: o Supabase CLI local está em uso (`supabase db reset`,
  `supabase test db`, `supabase db start`), como decidido; produção só recebe migração por PR aprovada.
- **Um gerenciador de pacotes**: só npm (`packageManager: npm@11.17.0`), mesmo com Deno no kit.
- **Domínios como texto com `CHECK`**, não `enum` (exceção `app_role`), como decidido — ver
  `src/dominio/valores.ts` (gerado de `plano/contrato/`).
- **Kanban do processo com `@dnd-kit`**: a decisão continua válida; o pacote ainda não está em
  `package.json` porque a fase F21 ainda não foi executada. Hoje só existe o quadro do kit com
  `@hello-pangea/dnd`.
- **Tabela e funções de autorização do molde** ficam com o nome original mesmo não sendo do Comex:
  `user_roles`, `tenants`, `organizations`, `get_user_grupo_id()`, `fill_tenant_id_from_profile()`.
- **Nome curto do ecossistema**: `comex`; chaves universais seguem `<sistema>_<entidade>_id`
  (`gifts_produto_id`, `singu_fornecedor_id`, `supply_pedido_compra_id`, `finance_empresa_id`).
- **Políticas auxiliares específicas**: `comex_papel_em`, `comex_ve_financeiro`,
  `comex_edita_financeiro`, `comex_ve_dado_bancario`, `comex_pode_forcar_etapa`,
  `comex_pode_configurar` (fim de `plano/contrato/permissoes.md`).
- **Exportação desligada por padrão** (`excecao_exportacao`, decisões DD-07 e DD-97 do ecossistema).
- **Bitrix24**: não há dependência operacional a desligar neste repositório (varredura em
  `PROGRESSO.md`, D-54); o mapeamento de referência está em `docs/integracoes/bitrix24_mapeamento.md`
  e não há chamada nem campo do Bitrix no código.

## 6. Fatos de data

Fatos assumidos em 27/12/2026 e reconfirmados no contrato. A coluna "Parâmetro" diz o que o
sistema usa como chave. A pesquisa marca com **NÃO VERIFICADO** o que não tem fonte confiável; esse
texto é mantido, não vira afirmação.

| Fato | Última conferência | Parâmetro do sistema que governa | Fonte |
| --- | --- | --- | --- |
| CBS, IBS e Imposto Seletivo começam a ser cobrados em 01/03/2027; antes disso valem PIS/COFINS-Importação, IPI, IOF-Seguros e ICMS. Acordo homologado em 21/12/2026, **sujeito a referendo do plenário do STF (NÃO VERIFICADO)** | 27/12/2026 | regime por data do fato gerador em `regime_tributario` (vigência) | `pesquisa/09_tributos_reforma_e_apis_oficiais.md` §2.1 e §2.3 |
| Registro de DI e DSI desligado em 11/12/2026; em 2027 tudo é DUIMP, LPCO e Catálogo de Produtos. DUIMP é a declaração padrão | 27/12/2026 | `declaracao_importacao.tipo` (valores de `tipo_declaracao`) e `regime_tributario` | `pesquisa/09_...md` §1 (achados) e §3.1 |
| Habilitação Limitada do Radar: faixas de US$ 50 mil e US$ 150 mil por período de seis meses, valor aduaneiro; a Expressa depende do tipo de entidade e não é "Radar de US$ 50 mil" | 27/12/2026 | `empresa_habilitacao` (`radar_modalidade`, `radar_limite_usd`, `radar_valido_ate`) | `pesquisa/09_...md` §5.2 (IN RFB 1.984/2020, art. 17) |
| Logcomex: a documentação não lista exportador nos dados marítimos por empresa; há "provável exportador" no produto por NCM e nos dados aéreos | 27/12/2026 | `embarque_registro.exportador_nome_bruto` (texto bruto, quando a fonte trouxer sinal de exportador); conector `fonte-logcomex-embarques` | `pesquisa/01_logcomex_e_52wmb.md` (dados marítimos) |
| 52wmb sem API documentada; mostra os cinco maiores fornecedores da XBZ com conta grátis | 27/12/2026 | `fonte_dados` (conector por arquivo, não por API) | `pesquisa/01_logcomex_e_52wmb.md` §"52wmb" e `pesquisa/01_logcomex_e_52wmb.md` |

Datas fixas usadas em código: o cronograma constitucional (ADCT, arts. 125 a 129; EC 132/2023)
está descrito na §2.1 da pesquisa 09 e os marcos de vigência pertencem à tabela `regime_tributario`,
não a constantes do front.
