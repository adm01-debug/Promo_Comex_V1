# DEC-05 — DUIMP como padrão

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Construído na tabela, no domínio e no texto do processo.

## Contexto

O registro de DI e DSI foi desligado em 11/12/2026 (Notícia Siscomex 113/2026, em `pesquisa/09_tributos_reforma_e_apis_oficiais.md` §3.1). Em 2027 a declaração é DUIMP, com LPCO e Catálogo de Produtos.

## Opções consideradas

1. Modelo genérico de declaração, sem padrão.
2. DUIMP como padrão, com o tipo antigo aceito em histórico.

## Decisão

DUIMP como padrão; `declaracao_importacao.tipo` usa o domínio `tipo_declaracao`, que ainda aceita o tipo antigo para processo iniciado antes da mudança.

## Consequências

O sistema não oferece tela de DI nova. Processo antigo continua legível. O campo de tipo precisa de conferência se o Siscomex voltar a mudar o cronograma.

## Como reverter

Trocar o valor padrão do domínio e da tela; a tabela e as visões não mudam.
