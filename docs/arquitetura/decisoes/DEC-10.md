# DEC-10 — Integração em três níveis, funcionando sem nenhuma

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Kit instalado (nível 1); os tratadores por etapa.

## Contexto

A cadeia de pagamento do ecossistema exige pedido de compra do Supply e CNPJ do favorecido; fornecedor estrangeiro e moeda estrangeira não passam por esse caminho. Prender o Comex a isso o impediria de operar antes de o dono decidir (D-03).

## Opções consideradas

1. Esperar a integração para operar.
2. Três níveis: 0 sem integração, 1 kit instalado, 2 eventos e tratadores em cada sistema.

## Decisão

Três níveis. O Comex opera no nível 0, registrando pagamento, câmbio e custo por conta própria; sobe de nível quando o outro sistema tem tratador.

## Consequências

Nenhuma entrega do Comex depende de outro sistema. Tipo de evento novo só existe depois de PR no kit (E292). O preço é manter o espelho de leitura e o caminho manual enquanto o nível 2 não chega.

## Como reverter

Desligar o destino em `evento_destinos`; o fato continua gravado e o evento não é publicado.
