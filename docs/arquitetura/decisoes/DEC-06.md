# DEC-06 — Motor de custo com regime por data

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** `regime_tributario` criado em `20261228170000_multiempresa.sql`; o motor entra em F15/F25.

## Contexto

A cobrança de CBS e IBS começa em 01/03/2027; até lá valem PIS/COFINS-Importação, IPI e ICMS (acordo de 21/12/2026, sujeito a referendo do plenário do STF — NÃO VERIFICADO). A simulação de dezembro de 2026 e a de março de 2027 não podem usar a mesma alíquota.

## Opções consideradas

1. Alíquota fixa no código, trocada por deploy quando a regra mudar.
2. Alíquota e regra em tabela com vigência (`regime_tributario`), consultada pela data do cálculo.

## Decisão

Tabela com vigência. O motor recebe o regime vigente na data e não conhece data: não tem constante de ano no código.

## Consequências

Trocar a regra é lançar linha nova na tabela, com base legal e data da última conferência; não é deploy. Exige alguém conferindo a data e a fonte — o campo de última conferência existe para isso.

## Como reverter

Apagar as linhas futuras de `regime_tributario` e fixar o regime antigo como única linha vigente; o motor continua igual.
