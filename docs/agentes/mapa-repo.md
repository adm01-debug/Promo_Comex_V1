# Mapa do repositorio

Gerado por `npm run docs:gerar` (subcomando `mapa-repo`). Nao edite a mao:
`npm run docs:ci` confere sem gravar e reprova quando este arquivo difere.
A contagem de arquivos inclui tudo o que ha dentro da pasta, inclusive nas subpastas.

## Arquivos da raiz

| arquivo |
| --- |
| .editorconfig |
| .env.example |
| .gitattributes |
| .gitignore |
| .npmrc |
| .nvmrc |
| .prettierignore |
| .prettierrc.json |
| .promo-tarefas.lock |
| AGENTS.md |
| CLAUDE.md |
| CONTRIBUINDO.md |
| HISTORICO.md |
| PROGRESSO.md |
| README.md |
| deno.json |
| deno.lock |
| eslint.config.js |
| index.html |
| package-lock.json |
| package.json |
| tsconfig.app.json |
| tsconfig.json |
| tsconfig.node.json |
| vite.config.ts |
| vitest.setup.ts |

## Pastas

| pasta | o que tem | arquivos |
| --- | --- | --- |
| `.github/` | Workflows do GitHub Actions | 1 |
| `.github/workflows/` | Integracao continua (plano, front, borda, banco) | 1 |
| `dados/` | Bases de dados de referencia e listas usadas pelo contrato | 2 |
| `docs/` | Documentacao do projeto | 35 |
| `docs/arquitetura/` | Visao, modulos e arquitetura | 18 |
| `docs/arquitetura/decisoes/` | visao, modulos e arquitetura | 14 |
| `docs/banco/` | Padrao de migracao, testes de banco, matriz de permissoes, dado sensivel | 8 |
| `docs/banco/modelos/` | padrao de migracao, testes de banco, matriz de permissoes, dado sensivel | 3 |
| `docs/funcoes/` | Referencia das funcoes de banco e borda | 1 |
| `docs/integracoes/` | Integracoes do ecossistema (kit promo-tarefas, Bitrix24) | 3 |
| `docs/operacao/` | Operacao: cofre de segredos, projeto Supabase, runbook | 4 |
| `docs/usuario/` | Manual do usuario | 1 |
| `packages/` | Pacotes independentes do front | 2 |
| `packages/motor-custo/` | Motor de custo puro (TypeScript + decimal.js, sem banco e sem rede) | 2 |
| `packages/motor-custo/casos/` | Casos de referencia do motor | 1 |
| `packages/motor-custo/src/` | Codigo-fonte do motor | 1 |
| `pesquisa/` | Pesquisa das fontes externas que sustentam aliquotas, APIs e regras | 12 |
| `plano/` | Roteiro de implementacao, etapas, contrato e ferramentas de validacao | 91 |
| `plano/contrato/` | Contrato de dados, regras, permissoes, integracoes e codigos de erro | 22 |
| `plano/etapas/` | Etapas por fase (F01..F29) | 32 |
| `plano/ferramentas/` | Ferramentas de validacao do plano e do contrato | 16 |
| `plano/ferramentas/simulador/` | ferramentas de validacao do plano e do contrato | 15 |
| `plano/revisao/` | roteiro de implementacao, etapas, contrato e ferramentas de validacao | 5 |
| `plano/simulacoes/` | roteiro de implementacao, etapas, contrato e ferramentas de validacao | 6 |
| `scripts/` | Geradores, verificadores e testes dos scripts | 18 |
| `src/` | Front (Vite + React + TypeScript) | 383 |
| `src/components/` | Componentes compartilhados (UI e estados) | 27 |
| `src/components/estado/` | Estados de tela (carregando, vazio, erro) | 7 |
| `src/components/ui/` | Componentes de interface reutilizaveis | 19 |
| `src/dominio/` | Valores de dominio gerados (nao editar a mao) | 1 |
| `src/features/` | Modulos de funcionalidade | 14 |
| `src/features/acesso/` | Entrar, sessao e permissoes do usuario | 10 |
| `src/features/acesso/__tests__/` | entrar, sessao e permissoes do usuario | 1 |
| `src/features/acesso/components/` | entrar, sessao e permissoes do usuario | 1 |
| `src/features/acesso/hooks/` | entrar, sessao e permissoes do usuario | 2 |
| `src/features/acesso/schemas/` | entrar, sessao e permissoes do usuario | 1 |
| `src/features/acesso/types/` | entrar, sessao e permissoes do usuario | 1 |
| `src/features/layout/` | Estrutura de tela (menu, cabecalho) | 2 |
| `src/features/layout/components/` | estrutura de tela (menu, cabecalho) | 2 |
| `src/features/tarefas/` | Integracao com o kit promo-tarefas | 2 |
| `src/integrations/` | Integracoes do front | 1 |
| `src/integrations/supabase/` | Cliente do Supabase e tipos gerados do banco | 1 |
| `src/lib/` | Utilitarios do front | 5 |
| `src/lib/consultas/` | Consultas compartilhadas | 1 |
| `src/lib/supabase/` | Cliente Supabase configurado | 1 |
| `src/locales/` | Textos por idioma | 2 |
| `src/locales/pt/` | Textos em portugues | 2 |
| `src/pages/` | Telas do sistema (a rota fica em src/routes) | 116 |
| `src/pages/amostras/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/busca/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cadastros/` | telas do sistema (a rota fica em src/routes) | 9 |
| `src/pages/cadastros/empresas/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cadastros/fiscal/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cadastros/locais/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cadastros/ncm/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cadastros/parceiros/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cadastros/produtos/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/cadastros/tabelas/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cadastros/tradings/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/` | telas do sistema (a rota fica em src/routes) | 9 |
| `src/pages/config/alertas/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/auditoria/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/custos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/documentos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/integracoes/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/kanban/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/sistema/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/usuarios/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/config/verificacoes/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/conhecimento/` | telas do sistema (a rota fica em src/routes) | 7 |
| `src/pages/conhecimento/assistente/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/conhecimento/decisoes/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/conhecimento/glossario/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/conhecimento/licoes/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/conhecimento/riscos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/conteineres/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/contratos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/cotacoes/` | telas do sistema (a rota fica em src/routes) | 3 |
| `src/pages/cotacoes/nova/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/definir-senha/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/documentos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/embarques/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/entrar/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/excecoes/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/ferramentas/` | telas do sistema (a rota fica em src/routes) | 5 |
| `src/pages/ferramentas/aql/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/ferramentas/cubagem/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/ferramentas/incoterms/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/ferramentas/ncm/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/ferramentas/prazos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/financeiro/` | telas do sistema (a rota fica em src/routes) | 7 |
| `src/pages/financeiro/cambio/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/financeiro/custos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/financeiro/despesas/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/financeiro/fluxo-de-caixa/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/financeiro/numerarios/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/financeiro/pagamentos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/financeiro/radar/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/fornecedores/` | telas do sistema (a rota fica em src/routes) | 5 |
| `src/pages/fornecedores/comparar/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/fornecedores/listas/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/inicio/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inspecoes/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/inteligencia/` | telas do sistema (a rota fica em src/routes) | 14 |
| `src/pages/inteligencia/anatel/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/comparar-periodos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/deduplicacao/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/embarques/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/exportadores/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/fontes/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/importadores/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/inteligencia/importar/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/matriz/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/monitoramentos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/precos/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/inteligencia/rede/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/mensagens/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/nao-encontrada/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/notificacoes/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/ocorrencias/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/pedidos/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/pendencias/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/perfil/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/planejamento/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/processos/` | telas do sistema (a rota fica em src/routes) | 19 |
| `src/pages/processos/abas/` | telas do sistema (a rota fica em src/routes) | 12 |
| `src/pages/publico/` | telas do sistema (a rota fica em src/routes) | 4 |
| `src/pages/publico/cotacao/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/publico/despesa/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/publico/pedido/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/publico/processo/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/recebimentos/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/recuperar-senha/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/relatorios/` | telas do sistema (a rota fica em src/routes) | 2 |
| `src/pages/sem-acesso/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/pages/simulador/` | telas do sistema (a rota fica em src/routes) | 4 |
| `src/pages/tarefas/` | telas do sistema (a rota fica em src/routes) | 1 |
| `src/routes/` | Mapa de rotas | 8 |
| `src/stores/` | Estado global (Zustand) | 1 |
| `src/test/` | Utilitarios de teste | 2 |
| `src/vendor/` | Codigo de terceiros copiado para o repositorio | 200 |
| `src/vendor/promo-tarefas/` | Copia instalada do kit promo-tarefas (nao editar) | 200 |
| `src/vendor/promo-tarefas/adapters/` | copia instalada do kit promo-tarefas (nao editar) | 10 |
| `src/vendor/promo-tarefas/components/` | copia instalada do kit promo-tarefas (nao editar) | 122 |
| `src/vendor/promo-tarefas/hooks/` | copia instalada do kit promo-tarefas (nao editar) | 48 |
| `src/vendor/promo-tarefas/hospedeiro/` | copia instalada do kit promo-tarefas (nao editar) | 7 |
| `src/vendor/promo-tarefas/lib/` | copia instalada do kit promo-tarefas (nao editar) | 8 |
| `src/vendor/promo-tarefas/test/` | copia instalada do kit promo-tarefas (nao editar) | 3 |
| `supabase/` | Banco, funcoes de borda e modelos do Supabase | 209 |
| `supabase/functions/` | Funcoes de borda (Deno): kit promo-tarefas e integracoes | 55 |
| `supabase/functions/_shared/` | Codigo compartilhado das funcoes de borda | 50 |
| `supabase/functions/_shared/fixtures/` | codigo compartilhado das funcoes de borda | 5 |
| `supabase/functions/_shared/promo-tarefas/` | codigo compartilhado das funcoes de borda | 26 |
| `supabase/functions/eventos-despachante/` | funcoes de borda (Deno): kit promo-tarefas e integracoes | 1 |
| `supabase/functions/eventos-inbox/` | funcoes de borda (Deno): kit promo-tarefas e integracoes | 1 |
| `supabase/functions/tarefas-api/` | funcoes de borda (Deno): kit promo-tarefas e integracoes | 1 |
| `supabase/functions/tarefas-inbox/` | funcoes de borda (Deno): kit promo-tarefas e integracoes | 1 |
| `supabase/functions/tests/` | Testes das funcoes de borda | 1 |
| `supabase/migrations/` | Migracoes SQL (ordem de aplicacao pelo carimbo do nome) | 48 |
| `supabase/promo-tarefas/` | Modelos do kit promo-tarefas (nao editar) | 5 |
| `supabase/provas/` | Provas SQL de que as migracoes funcionam | 3 |
| `supabase/rollbacks/` | Reversao de cada migracao | 42 |
| `supabase/seeds/` | Dados iniciais de desenvolvimento | 5 |
| `supabase/seeds/dev/` | Dados iniciais para desenvolvimento local | 4 |
| `supabase/templates/` | Modelos de e-mail do Supabase Auth | 2 |
| `supabase/tests/` | Testes pgTAP | 46 |
