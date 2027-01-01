# DEC-11 — Exportação desligada por padrão

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Construído (`20261231100100`).

## Contexto

Decisões DD-07 e DD-97 do ecossistema: nenhuma informação sai do sistema sem caminho de permissão aprovado. Neste projeto, dado de importador, fornecedor e preço é sensível a concorrente.

## Opções consideradas

1. Exportação livre em CSV e planilha.
2. Exportação desligada, ligada só por exceção escrita na tabela.

## Decisão

Desligada por padrão. `excecao_exportacao` guarda quem pediu, quem aprovou, o período e o motivo; sem linha ativa, nenhum botão de exportar aparece.

## Consequências

O time pede planilha com mais frequência do que gostaria. Em troca, vazamento só acontece com registro nominal de quem aprovou.

## Como reverter

Desligar as linhas de `excecao_exportacao`. Nunca o contrário: não se abre exportação geral sem ordem do dono.
