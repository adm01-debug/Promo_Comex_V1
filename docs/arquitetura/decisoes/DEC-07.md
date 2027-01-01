# DEC-07 — Fontes pagas por conector trocável e por arquivo

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Construído: cadastro de fonte, consumo, camada bruta e conectores na borda.

## Contexto

Logcomex e 52wmb são as fontes escolhidas (D-11). O 52wmb não tem API documentada; a Logcomex tem API e webhook. A assinatura pode mudar, o preço pode subir e a fonte pode acabar.

## Opções consideradas

1. Integração direta no código, uma por fonte.
2. Conector com contrato comum, mais um caminho de importação por arquivo para a fonte sem API.

## Decisão

Conector com contrato comum para todas as fontes, cadastrado em `fonte_dados`, com teto de gasto (`orcamento_mensal_usd`) e registro de consumo; a fonte sem API entra por arquivo, com a mesma camada bruta (`fonte_item_bruto`).

## Consequências

Trocar de fonte não mexe em tela nem em tabela de negócio: muda a linha de `fonte_dados` e o conector. O custo fica visível por execução. Em troca, cada conector novo é um artefato a manter.

## Como reverter

Desligar a fonte em `fonte_dados`; o consolidado continua e some só a atualização. O conector pode ser apagado sem afetar a camada bruta já gravada.
