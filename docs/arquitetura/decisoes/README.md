# Registro de decisões de arquitetura

Uma decisão por arquivo, de `DEC-01` a `DEC-13`, cada uma com contexto, opções consideradas,
decisão, consequências e como reverter. A fonte é a seção 7 de `plano/00_VISAO_E_ARQUITETURA.md`;
aqui ficou registrado **o que foi construído** e o que ainda depende de etapa. As decisões que o
dono fechou estão em `../decisoes_do_dono.md`.

Decisão fechada **não** dispensa a aprovação do dono em PR com custo, produção ou segredo. Ponto
novo que apareça sem decisão entra como pendente na PR da etapa que o revelou; este documento não
decide por ele.

| Código | Decisão | Situação no repositório |
| --- | --- | --- |
| [DEC-01](DEC-01.md) | Sistema próprio, com dado de terceiros comprado ou aberto | Construído: banco, bordas e telas do Comex |
| [DEC-02](DEC-02.md) | Molde `Promo_Supply_V2` e kit do ecossistema | Construído |
| [DEC-03](DEC-03.md) | Projeto Supabase dedicado | Construído (`promo-comex-v1`) |
| [DEC-04](DEC-04.md) | Importação direta, conta e ordem e encomenda | Contrato pronto; processo ainda em F07 |
| [DEC-05](DEC-05.md) | DUIMP como padrão | Construído na tabela e no domínio |
| [DEC-06](DEC-06.md) | Motor de custo com regime por data | `regime_tributario` criado; motor em F15 |
| [DEC-07](DEC-07.md) | Fonte paga por conector trocável e por arquivo | Construído na borda e no cadastro de fonte |
| [DEC-08](DEC-08.md) | Toda fonte aberta útil vira conector | Em execução; conectores por etapa |
| [DEC-09](DEC-09.md) | Fábrica ou trading por evidência com peso | Contrato pronto; motor de nota em F05 |
| [DEC-10](DEC-10.md) | Integração em três níveis, funcionando sem nenhuma | Kit instalado; tratadores por etapa |
| [DEC-11](DEC-11.md) | Exportação desligada por padrão | Construído (`excecao_exportacao`) |
| [DEC-12](DEC-12.md) | Dado bancário em tabela própria, cifrado, com trava a cada mudança | Contrato pronto; funções em F13 |
| [DEC-13](DEC-13.md) | IA opcional, com revisão humana e teto de gasto | Contrato pronto; borda em F24 |
