# DEC-09 — Classificação fábrica ou trading por evidência com peso

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Contrato pronto (classe, evidência, alias); o motor de nota entra em F05.

## Contexto

Nenhuma plataforma entrega pronto se o fornecedor é fábrica ou trading. Errar isso custa margem: trading cobra comissão e não controla produção.

## Opções consideradas

1. Classificação manual, digitada pelo comprador.
2. Evidências com peso somado em nota, com a classificação sugerida e a decisão humana registrada.

## Decisão

Evidências com peso. Cada evidência (área construída, número de funcionários, registro de exportação, certificação, site, linha de produção) é uma linha própria, com fonte e peso; a nota sugere a classe e o comprador decide.

## Consequências

A base de evidência precisa de conferência e a nota é explicável, não caixa-preta. O que não foi verificado fica visível como pendência, não como ausência.

## Como reverter

Ligar a decisão humana sem nota (a classe passa a ser digitada) mantendo a tabela de evidência para consulta.
