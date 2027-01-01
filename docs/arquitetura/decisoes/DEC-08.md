# DEC-08 — Toda fonte aberta útil vira conector

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Em execução: os conectores entram por etapa; a camada comum está construída.

## Contexto

Pedido do dono: quanto mais informação, melhor. Fonte aberta é gratuita, mas tem limite de requisição e formato instável.

## Opções consideradas

1. Só a fonte necessária ao cálculo.
2. Toda fonte aberta útil, com conector próprio.

## Decisão

Toda fonte aberta útil, cada uma com a etapa dela em F03, sob o mesmo contrato do DEC-07, com frequência, teto e desligamento.

## Consequências

Muitos conectores para manter e um quadro de saúde que precisa ser lido (`vw_fonte_saude`). Fonte aberta que cai não pode derrubar tela: o consolidado continua e o campo fica nulo.

## Como reverter

Desligar a fonte em `fonte_dados`; nenhum consumidor depende dela para funcionar.
