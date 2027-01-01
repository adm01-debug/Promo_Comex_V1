# Decisões do dono

Decisões **fechadas pelo dono em 27/12/2026** (seção 8 de `plano/00_VISAO_E_ARQUITETURA.md`).
A coluna "O que foi decidido" é o que vale. Decisão fechada não dispensa a aprovação do dono em PR
com custo, produção ou segredo.

Se alguma mudou durante a execução, a mudança está em `PROGRESSO.md`; a decisão nova vale a partir
da data registrada lá.

| Nº | O que foi decidido (27/12/2026) | Etapas afetadas |
| --- | --- | --- |
| D-01 | Criar o projeto Supabase dedicado do Comex, com custo mensal próprio | E015 |
| D-02 | Hospedagem e molde: Vercel com o molde do Supply, não Cloudflare com o do Promo 360 | E490 |
| D-03 | Como pagar: começar por registro no Comex e lançamento manual no Finance (c); preparar fornecedor estrangeiro direto com evento novo (a) | E292, E297 |
| D-04 | O cadastro do fornecedor estrangeiro mora no Comex, com proposta de cadastro ao Singu | E298 |
| D-05 | O pedido de importação é do Comex, com chave para espelhar no Supply | E300 |
| D-06 | Quem decide o NCM de produto de catálogo é o Gifts quando diverge do parecer de importação; o Comex propõe | E296 |
| D-07 | Recebimento lançado no Comex até a integração; depois, espelho do Estoki | E299, E381 |
| D-08 | Links públicos para despachante e agente de carga ficam desligados até o dono ligar | E288, E463 |
| D-09 | Nenhuma exceção de exportação (ver DEC-11) | E289 |
| D-10 | Provedor de IA: DeepSeek direto, como o Supply, e não pelo Fator X | E278 |
| D-11 | Nenhuma fonte paga contratada pelo plano; conectores de Logcomex, 52wmb, Won.dev e agregador de rastreio prontos e desligados | E251 a E265, E503 |
| D-12 | Modalidade da primeira importação e trading, se houver: o sistema simula as três modalidades e o dono escolhe depois; a modalidade sai na E504 | E504 |
| D-13 | Quem pode ver preço de compra: todo papel com acesso ao processo lê os valores do processo e do pedido, e quem não pode ver preço não recebe acesso ao processo (não se separam os valores em tabelas próprias) | E025, E112, E119, E198 |
| D-14 | **Todo** pagamento ao exterior exige duas pessoas: uma inclui a conta e libera, outra (diretor, pessoa diferente) verifica. `alcada_pagamento_usd = 0`, sem piso de valor | E182, E423, E460 |

## Pendências de decisão

Nada aqui foi decidido por este documento. São pontos que dependem do dono e aparecem no plano:

- Modalidade da primeira importação e existência de trading (D-12) — sai da simulação das três
  modalidades (E504).
- Contratação de fonte paga (D-11) — nenhuma contratada; cada uma é custo recorrente.
- Ligar os links públicos de despachante e agente de carga (D-08).
- Escolha da forma de pagamento definitiva (D-03) e provedor de IA (D-10) ao entrar em uso real.
- Abrir qualquer exceção de exportação (D-09) — hoje nenhuma.
