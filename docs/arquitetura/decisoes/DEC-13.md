# DEC-13 — IA sempre opcional, com revisão humana e teto de gasto

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Contrato pronto; a borda entra em F24.

## Contexto

IA ajuda a classificar fornecedor, ler documento e responder fornecedor, mas erra e tem custo por chamada. Decisão tomada sem revisão em dado fiscal ou financeiro é risco.

## Opções consideradas

1. IA no caminho obrigatório, como parte da regra.
2. IA como sugestão, com revisão humana, teto de gasto e registro de cada chamada.

## Decisão

Sugestão. Nenhuma função de banco depende de IA: a chamada acontece na borda (`fonte-logcomex-agente` e automações), grava proposta com fonte e o humano aceita ou recusa. Teto de gasto por período e provedor definido em D-10.

## Consequências

Sem chave de IA o sistema funciona igual; o que se perde é a sugestão. Custo fica visível e limitado por teto.

## Como reverter

Desligar a função de borda e o provedor; nenhuma tabela de negócio guarda só o resultado de IA.
