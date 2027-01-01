# DEC-12 — Dado bancário em tabela própria, cifrado, com trava de pagamento a cada mudança

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Contrato pronto (`fornecedor_dado_bancario`, funções e gatilho); as funções entram em F13.

## Contexto

Golpe de troca de conta é o risco financeiro mais direto: quem invade o e-mail do fornecedor manda conta nova e recebe o pagamento. O banco não esconde coluna, então a conta precisa de tabela com RLS e de trava no fluxo.

## Opções consideradas

1. Conta como coluna do fornecedor, com aviso na tela.
2. Tabela própria, cifrada, cada alteração é linha nova e toda mudança derruba os pagamentos para liberar de novo.

## Decisão

Tabela própria. `propor_dado_bancario` grava não verificada; `registrar_alteracao_dado_bancario` abre alerta crítico e devolve os pagamentos não enviados para `a_liberar`; `verificar_dado_bancario` exige outra pessoa e evidência; `registrar_envio_pagamento` confere de novo no envio.

## Consequências

Duas pessoas passam a ser necessárias para pagar com conta nova ou alterada (junto com D-14). A conta do comprador não volta legível para ele. O preço é o tempo de conferência, aceito por causa do risco.

## Como reverter

Não se reverte para coluna solta. Para suspender um excesso, pode-se relaxar o método de conferência, sempre por PR com registro de quem aprovou.
