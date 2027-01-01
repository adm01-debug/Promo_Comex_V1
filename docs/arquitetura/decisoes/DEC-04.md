# DEC-04 — Cobrir importação direta, conta e ordem e encomenda

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Contrato pronto (tabela, domínio e checklist por modalidade); o processo em si entra em F07.

## Contexto

O dono ainda não decidiu a modalidade da primeira importação (D-12). O sistema não pode fechar caminho antes da decisão; nas três modalidades, quem registra a declaração pode não ser quem recebe a mercadoria.

## Opções consideradas

1. Só importação direta, como a maioria dos importadores pequenos.
2. As três modalidades, com o processo guardando quem registra, quem adquire e quem encomenda.

## Decisão

As três modalidades. `declaracao_importacao` tem `importador_cnpj`, `adquirente_cnpj` e `encomendante_cnpj`, e o processo tem a modalidade como campo. O sistema simula as três (D-12) e o dono escolhe depois.

## Consequências

Checklist, documento e cálculo variam por modalidade, o que aumenta o modelo. Em troca, nenhuma etapa do processo é refeita se o dono trocar a modalidade da primeira operação.

## Como reverter

Manter a coluna de modalidade preenchida com uma só opção e esconder as outras na tela; nenhuma migração é necessária.
