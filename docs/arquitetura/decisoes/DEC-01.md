# DEC-01 — Sistema próprio, com dado de terceiros comprado ou aberto

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Construído: banco, funções de borda e telas são do Comex.

## Contexto

Nenhum sistema de mercado junta as quatro perguntas do negócio (quem compra de quem, quem é fábrica, quanto custa trazer e por onde, em que pé está cada importação) com a experiência do setor. O dado de quem importa de quem já existe, mas é vendido como assinatura de plataforma fechada.

## Opções consideradas

1. Assinar uma plataforma de inteligência de comércio, com exportação manual para planilha.
2. Construir o sistema e comprar ou usar dado aberto por conector.
3. Construir sem dado de terceiro, só com o que o time digitar.

## Decisão

Sistema próprio. O dado de inteligência vem de fonte aberta ou comprada, por conector; a base é nossa e o histórico não se perde quando a assinatura termina.

## Consequências

A plataforma paga vira insumo, não dependência: cada fonte é uma linha de  com teto de gasto e pode ser desligada. Exige manter conector, camada bruta e camada de consolidação. Custo recorrente só existe se o dono contratar fonte paga (D-11).

## Como reverter

Desligar as fontes pagas em  () e continuar só com as abertas. O consolidado permanece; o que se perde é a atualização automática.
