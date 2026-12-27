# Sistema de importação — histórico e mapa da conversa

27 de dez. de 2026 · @Juca05

Nasceu em 27/12/2026 como cópia do documento no Claude (https://claude.ai/artifact/XQDXSc7SLnWZW96BoEn8By) e tem o mesmo conteúdo dele, conferido em 27/12/2026. Se um dia divergirem, vale este arquivo.

## Como usar este documento

Este documento é a memória de trabalho do estudo do sistema de importação. Quem continuar o trabalho, pessoa ou agente de IA, lê aqui antes de pesquisar de novo.

- Todo fato listado foi verificado em fonte, banco ou tela. O que não foi verificado está marcado como **NÃO VERIFICADO**.
- Regra do dono do projeto: resposta tem de ser certeza, nunca “acho”. Sem evidência, marque NÃO VERIFICADO e diga o motivo.
- Decisões do dono e recomendações do Claude ficam separadas na seção de decisões. Recomendação não é decisão.
- Nenhum segredo fica aqui. A chave de API da Logcomex existe, mas não está neste documento.
- Ao acrescentar algo, atualize a seção do assunto e registre a data no fim, em “Registro de atualizações”.

## Qual sistema assinar: ranking e recomendação

Recomendação atualizada em 27/12/2026, depois do teste do 52wmb: não assinar plano anual; se for pagar algo, começar por 30 dias do 52wmb (US$ 45,90), que já mostrou os nomes com conta grátis. Texto anterior, de antes desse teste: Nenhuma plataforma provou em teste que mostra os fornecedores da XBZ, a necessidade atual é pontual (seis fornecedores nacionais) e os contratos são anuais. Assina-se a primeira do ranking que provar o dado na tela.

### Ranking para o dado de quem importa de quem

| Posição | Plataforma | Prova já obtida | Custo mínimo para ter o Brasil | Amarração | Integração com os sistemas próprios | Próximo teste |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Trademo | Mostra em página pública o vínculo Lishui Qingtian Action para Liu Jiapei | Não publicado | Não publicada | API e conector oficial para o Claude | Demonstração pedida em 27/12/2026; falta escolher o horário |
| 2 | Volza | Dois nomes em página pública; a conta grátis confirma 431 embarques e 3 fornecedores em 6 meses, com nomes borrados | US$ 4.500 por ano; a inclusão do Brasil nesse plano não está verificada | Só anual; queixas de reembolso negado | API só por US$ 24.000 por ano | Demonstração, exigindo ver os nomes da Liu Jiapei |
| 3 | Tendata | Maior contagem: 19 fornecedores, nomes fechados | Sob consulta | Não publicada | API sob consulta | Demonstração ao vivo com a Liu Jiapei na tela |
| 4 | Logcomex | Nenhuma: módulo bloqueado e teste padrão anonimiza | US$ 7.188, que são 12 meses de US$ 599 | Fidelidade de 12 meses; queixas de cancelamento | Conector MCP; API bloqueada hoje | Teste pedido em 27/12/2026; pedir o cupom de 3 horas com acesso completo |
| 5 | Datamar | Nenhuma; só marítimo | Não publicado | Mínimo de 6 meses | API | Demonstração |
| Aposta barata | Won.dev | Nenhuma para exportador | US$ 0,008 por embarque; US$ 1 grátis | Sem contrato | API e MCP | Testar com o crédito grátis |

Fonte nova, achada em 27/12/2026: 52wmb (en.52wmb.com). Sem cadastro, a página da Liu Jiapei mostra embarques com nome do fornecedor, data, porto, peso, valor e NCM. Os nove primeiros, de 01/11/2025 em Santos, são todos da Yiwu Higift: bolsas e maletas (NCM 4202.92.00) declaradas entre 1,61 e 2,22 por kg e cadernos (NCM 4820.10.00) entre 1,46 e 2,14 por kg; a página não informa a moeda. Ela conta 1.543 transações em 2025 e 25 fornecedores. Cadastro gratuito feito pelo dono em 27/12/2026. A conta grátis abre os cinco maiores fornecedores, que somam 95,7% das 1.662 transações registradas até 01/11/2025: Yiwu Higift (1.242 transações, 74,73%), Lishui Qingtian Action (252, 15,16%), Baitaixing Supply Chain, de Hong Kong (42, 2,53%), Yiwu City Defa Trading (41, 2,47%) e Yiwu Overflow Import and Export (14, 0,84%). Os outros 20 fornecedores e a lista completa de embarques exigem plano pago: Blue Diamond mensal a US$ 45,90 por 30 dias, Blue Diamond anual a US$ 539,90 ou Diamond Pro a US$ 1.069 por ano, todos com relatórios de empresa ilimitados em 41 países. Com isso o 52wmb passa à frente do ranking: é o único que já mostrou os nomes na tela e o mais barato. Não verificado: renovação automática do plano mensal e se há dado da XBZ depois de 01/11/2025.

### Regra de decisão

- Assinar a primeira que, em teste ou demonstração, mostrar na tela os nomes dos fornecedores da Liu Jiapei nos últimos 12 meses e couber no orçamento.
- Em cada demonstração ao vivo, pedir que abram os seis fornecedores nacionais. Os nomes aparecem na tela sem assinar nada.
- Se nenhuma mostrar, não assinar: seguir com as fontes gratuitas (Anatel e páginas públicas), que já renderam cinco nomes da XBZ.

### Sistema para operar a importação

Não assinar nada agora. Se a importação for por trading, nenhum sistema é necessário. Se for no CNPJ próprio, a Mainô Flex cobra por processo (R$ 450 por um, R$ 2.000 por cinco), sem mensalidade nem contrato.

## Objetivo e contexto

O objetivo é um sistema de importação integrado ao ecossistema da empresa de brindes, que responda primeiro a uma pergunta: quem são os vendedores na China ou na Índia de cada fornecedor nacional, para negociar direto com eles.

- **Empresa:** distribuidora de brindes com cerca de 20 sistemas próprios, iniciados no Lovable e evoluídos com Claude. Código na organização GitHub `adm01-debug`; bancos no Supabase. A conta na Logcomex está em nome de PROMO BRINDES.
- **Escopo do sistema:** (1) descobrir os fornecedores estrangeiros por trás dos fornecedores nacionais; (2) guardar esses fornecedores e contatos; (3) acompanhar o trâmite de cada importação.
- **Prazo:** as importações começam em 2027.
- **Em aberto:** importar no CNPJ próprio ou por meio de uma trading.
- **Divisão de trabalho:** este estudo corre em um chat dedicado; o desenvolvimento dos sistemas corre em outras sessões do Claude Code.

## Decisões e regras de trabalho

Nada foi contratado até agora. A decisão vigente é não assinar plano pago da Logcomex antes de um teste mostrar nome de fábrica.

### Decididas pelo dono do projeto

| Decisão ou regra | Detalhe |
| --- | --- |
| Início das importações | 2027 |
| Fornecedores nacionais a investigar | XBZ Brindes, HWJ Bolsas, 88 Brindes, Artfacas, Asia Import e Stricker; só esses por enquanto |
| Prioridade da investigação | Primeiro saber se cada exportador identificado é fábrica ou trading |
| Contato dos exportadores | Basta o link do site de cada um |
| Padrão de resposta | Só certeza; o que não foi verificado é marcado como NÃO VERIFICADO |
| Logcomex paga | Não assinar antes de um teste mostrar nome de fábrica; achou os preços altos |
| Chave de API colada no chat | Não é repetida nem gravada em código, commit ou documento |

### Informadas pelo dono, ainda sem verificação independente

- A XBZ é o maior fornecedor nacional de brindes e opera com vários CNPJs de sócios diferentes. Por isso mapear o grupo pelos sócios não funciona.

### Recomendações do Claude, sem decisão

- Comprar o dado de quem importa de quem em uma plataforma e construir dentro do ecossistema só a camada própria: cadastro de fornecedores, contatos e painel do processo.
- Usar um ERP de importador (Mainô, planos Flex ou Xpert) só se a importação for no CNPJ próprio.
- Começar por uma trading (conta e ordem) foi discutido por voz, sem decisão.
- A ideia de começar pelo plano de US$ 99 da Logcomex perdeu efeito: esse plano não cobre o Brasil.

## Mapa: fornecedor nacional, CNPJ e fornecedor estrangeiro

Dos seis fornecedores nacionais, dois têm fornecedores estrangeiros identificados (XBZ e Stricker) e só duas fábricas estão confirmadas: Dongguan Chuangyizhe (XBZ) e Remo Sports (Stricker).

### Fornecedores nacionais

| Nome comercial | Razão social | CNPJ | Importação apurada | Fornecedores estrangeiros apurados |
| --- | --- | --- | --- | --- |
| XBZ Brindes | Liu Jiapei Presentes Ltda (fantasia X.B.Z Presentes) | 01.863.445/0001-68, matriz, Rua Climaco Barbosa 600, Cambuci, São Paulo; 01.863.445/0002-49, filial | Importa no próprio nome: 2.581 embarques e US$ 9,43 milhões de dez/2024 a nov/2025 (Market Inside). Tendata conta 19 fornecedores e 4.141 embarques. | Fengnian Lixin Industrial; Lishui Qingtian Action Import & Export; Zhejiang Paiqile Imp and Exp; Dongguan Chuangyizhe Technology; Yiwu Higift Import and Export |
| Asia Import | Asia Import Comércio de Brindes Ltda | 01.048.463/0001-96, matriz, Joinville/SC; 01.048.463/0003-58, filial em SP | 608 embarques e US$ 4,43 milhões em 2024–2025 | Nomes fechados nas páginas gratuitas |
| Stricker Brindes | Paul Stricker Comércio de Mercadorias em Geral S.A. | 15.376.517/0001-57, SP; 15.376.517/0002-38, MG | NBD lista 12 fornecedores | Remo Sports; Fujian Intercontinental Industries; Pacific Trade Group; Hebei Beautex Trading; mais três ocultos |
| 88 Brindes | 88 Brindes Ltda. | 31.962.409/0001-12, matriz, Goiânia/GO, aberta em 07/11/2018; 31.962.409/0002-01, filial, armazém geral na BR-060 | O site se declara importadora; sem perfil público em bases de embarque | Nenhum |
| Artfacas | Clemir João Schein Ltda | 36.853.125/0001-01 | Não pesquisada | Nenhum |
| HWJ Bolsas | H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda | 07.842.318/0001-69, matriz, Rua Maria Joaquina 326, Brás, São Paulo, aberta em 24/01/2006; 07.842.318/0002-40, filial, Itajaí/SC, aberta em 22/02/2022; 07.842.318/0003-20, filial, Brás, São Paulo, aberta em 03/06/2025. As três ativas | Importa mochilas, segundo o dono. Em dado aberto, um único embarque no próprio nome: 21/07/2018, porto de Ningbo, 18.720 kg, 506 caixas de bolsas, mochilas e carteiras de PVC (52wmb). A Panjiva lista 2 fornecedores, com nomes fechados. Anatel: nenhum registro. Páginas públicas de Volza, Trademo e Tendata: não achadas por busca | Xiamen Real Supply Chain Management Co., Ltd., só no embarque de 2018 |

Se outros CNPJs ligados à XBZ também importam: NÃO VERIFICADO.

### Exportadores: fábrica ou trading

| Exportador | Vende para | Classificação | Evidência | Link |
| --- | --- | --- | --- | --- |
| Dongguan Chuangyizhe Technology Co., Ltd. | XBZ | Fábrica | Campo “Nome do Fabricante” em 6 homologações Anatel da Liu Jiapei, de dezembro de 2026; também fabricante em 7 homologações da Brilhantina Comércio Importação e Exportação Ltda (CNPJ 11.186.619/0001-59) | Nenhum site ou cadastro público encontrado em três buscas na web |
| Fengnian Lixin Industrial Co Ltd | XBZ | Intermediária, provada em um embarque | 170 embarques (Eximpedia; a página saiu do ar em 27/12/2026). Fabricante declarado no embarque: Shenzhen Harvest Kang Technology. Registrada em Hong Kong desde 2014 (CR 2125091, 38 Pitt Street); embarca de Ningbo e Xangai. Vínculo de grupo com a Harvest: NÃO VERIFICADO | [Trademo](https://www.trademo.com/companies/fengnian-lixin-industrial-co-ltd/33304898) |
| Lishui Qingtian Action Import & Export Co Ltd | XBZ | Indício de trading, não confirmado | US$ 136 mil para a XBZ em 2023, Ningbo para Santos: garrafas térmicas, guarda-chuvas, bolsas de ferramentas. Sete compradores brasileiros (Tendata) | [Trademo](https://www.trademo.com/companies/LISHUI-QINGTIAN-ACTION-IMPORT-AND-EXPORT-CO-LTD/31843730) |
| Zhejiang Paiqile Imp and Exp Co Ltd | XBZ | Indício de trading, não confirmado | Um embarque para a XBZ. Sede em Yiwu; um diretório a lista como agente de carga; 971 embarques para 16 compradores | [Volza](https://www.volza.com/company-profile/zhejiang-paiqile-import-and-export-co-ltd-85510167/) |
| Remo Sports | Stricker | Fábrica, Paquistão | US$ 98,59 mil em 2024, bolas de vôlei. Site do grupo e diretório HKTDC | [sethi.com](https://www.sethi.com), site da empresa-irmã H. Wahidsons Mfg. Corp., Sialkot |
| Pacific Trade Group Ltd | Stricker | Indício de trading, não confirmado | Escritório no Kinwick Centre, Central, Hong Kong; embarque Ningbo para Santos em 28/08/2022 | [Trademo](https://www.trademo.com/companies/pacific-trade-group-ltd/40772653) |
| Hebei Beautex Trading Co Ltd | Stricker | Indício de trading, não confirmado | Endereço: No. 351 Xinhua Rd, Shijiazhuang | [Panjiva](https://panjiva.com/Hebei-Beautex-Trading-Co-Ltd/5463560) |
| Fujian Intercontinental Industries | Stricker | Sem dados | Nada encontrado | Nenhum |
| Yiwu Higift Import and Export Co Ltd | XBZ | Trading: registrada como atacadista | Listada entre os principais fornecedores na página pública da Volza sobre a Liu Jiapei. Nome chinês 义乌市概顺进出口有限公司, fundada em 10/12/2018 em Yiwu, capital de 1 milhão de yuans, código 91330782MA2E5RDD3G, ramo registrado: atacado. 5.053 embarques para 11 compradores, segundo a Tendata | Sem site informado; contatos só para assinante da Tendata |
| Xiamen Real Supply Chain Management Co., Ltd. | HWJ | Não classificada; o nome é de empresa de gestão de cadeia de suprimentos, não de fábrica | Um embarque para a HWJ em 21/07/2018, porto de Ningbo, 18.720 kg, 506 caixas de bolsas, mochilas e carteiras de PVC | https://en.52wmb.com/buyer/66789781 |
| Baitaixing Supply Chain Co. Ltd. | XBZ | Não classificada; empresa de cadeia de suprimentos em Hong Kong | Terceiro maior fornecedor da Liu Jiapei no 52wmb: 42 transações, 2,53%, última em 01/05/2025 | https://en.52wmb.com/buyer/117011162 |
| Yiwu City Defa Trading Co. Ltd. | XBZ | Não classificada; o nome é de trading | Quarto maior fornecedor da Liu Jiapei no 52wmb: 41 transações, 2,47%, última em 01/05/2025 | https://en.52wmb.com/buyer/117011162 |
| Yiwu Overflow Import and Export Co Ltd | XBZ | Não classificada | Quinto maior fornecedor da Liu Jiapei no 52wmb: 14 transações, 0,84%, última em 01/05/2025 | https://en.52wmb.com/buyer/117011162 |

Site oficial, e-mail e telefone não foram encontrados para os exportadores sem site próprio na tabela; os contatos ficam atrás de assinatura nas bases de embarque.

### Homologações Anatel da Liu Jiapei (fabricante Dongguan Chuangyizhe)

| Data | Homologação | Modelo | Produto |
| --- | --- | --- | --- |
| 15/12/2026 | 133602618100 | 04061/CLWXC008 | Carregador indutivo para celular |
| 15/12/2026 | 133212618100 | 04363/CLKG01 | Transceptor de radiação restrita |
| 15/12/2026 | 133222618100 | 08298/CLWXC33 | Carregador indutivo |
| 16/12/2026 | 133202618100 | 08021/CLMZH01 | Não registrado neste histórico |
| 16/12/2026 | 125332618100 | 04362/CLCD00M6 | Mini rádio, caixa de som bluetooth |
| 24/12/2026 | 123282618100 | 04067/CLPPD01 | Luminária com som sem fio |

Fonte: base aberta `Produtos_Homologados_Anatel.csv`, baixada de `https://www.anatel.gov.br/dadosabertos/paineis_de_dados/certificacao_de_produtos/produtos_certificados.zip`. Busca por raiz de CNPJ na coluna 4. Asia Import, Stricker, 88 Brindes e Artfacas não têm homologação na base.

## Logcomex: o que foi testado

O plano grátis da Logcomex não mostra fornecedor estrangeiro. O módulo de importação do Brasil só aparece a partir do plano Advanced, de US$ 599 (R$ 3.385) por mês “por visão”.

### Conta

- Plataforma nova: `logcomex.ai`, operada por agentes de IA que respondem em chat e consomem créditos.
- Conta PROMO BRINDES, plano grátis, 5.000 créditos iniciais (4.974 depois do primeiro teste), 1 usuário, um agente (“Agente PROMO BRINDES”, capacidade Supply Chain).
- A tela de assinatura mostra ciclo mensal ativo de 27/12/2026 a 27/01/2027, “Skills Contrato: 0” e “Skills Trial: 0”.

### Testes feitos em 27/12/2026

| Teste | Resultado |
| --- | --- |
| Chave de API (`ldi_`) na API pública `https://api.logcomex.ai/v1` | Sem chave: 401. Com a chave: 403 `api_access_disabled`, API não habilitada para a empresa; a liberação é pedida ao time da Logcomex |
| Uso da chave | Ela pertence à aba API de um agente e só executa missões publicadas dele: `POST /agent-api-execute/{agent_id}/{prompt_id}`, cabeçalho `Authorization: Bearer ldi_...` |
| Conector da Logcomex para o Claude | Endereço `mcp.logcomex.ai`, login com a conta Logcomex; exige “Integração MCP habilitada na conta”. Se o plano grátis inclui: NÃO VERIFICADO |
| Chat do agente, pelo Chrome do dono, já logado | Pergunta pelos exportadores da Liu Jiapei (CNPJ 01.863.445/0001-68). Resposta: não há ferramenta para isso na sessão; as capacidades consultam DUIMP, órgãos governamentais, status de embarque e fretes |
| Créditos | O saldo caiu de 5.000 para 4.974 depois dessa única pergunta: 26 créditos |

### Planos (tela “Planos e Addons” da conta)

| Plano | Por mês | Anual | Usuários / agentes / créditos por mês | Capacidades |
| --- | --- | --- | --- | --- |
| Start | US$ 99 (R$ 560) | US$ 998 (R$ 5.639) | 1 / 3 / 5 mil | Supply Chain; inteligência de Colômbia, Chile, Peru, Argentina, Paraguai e Uruguai |
| Pro | US$ 399 (R$ 2.255) | US$ 4.022 (R$ 22.724) | 3 / 5 / 10 mil | As do Start, mais México |
| Advanced | US$ 599 (R$ 3.385), “por visão” | US$ 6.038 (R$ 34.115) | 5 / 10 / 10 mil | As do Pro, mais Inteligência de Importação Brasil, de Exportação Brasil e de Embarques Brasil |
| Ultimate | Sob consulta | Sob consulta | 10 / 50 / 20 mil | As do Advanced, mais Análise de Competitividade de Preços |

Extras: usuário adicional R$ 282 por mês; 10 mil créditos R$ 1.125 por mês; 50 mil créditos R$ 4.515 por mês. O plano anual tem 16% de desconto. Os planos listam três visões: Produtos, Embarques e Empresas.

### Documentação e relatos de usuários

O catálogo oficial confirma que as capacidades do Brasil só existem no Advanced e no Ultimate, e o Advanced exige fidelidade de 12 meses. Pesquisa feita em 27/12/2026.

| Ponto | O que foi encontrado |
| --- | --- |
| Onde está o módulo Brasil | Importação, Embarques e Exportação Brasil estão ligadas só a Advanced e Ultimate no catálogo que a tela de planos carrega (`https://backend.logcomex.ai/functions/v1/api-catalog/packages`). O Pro lista “brasil” em um campo de dados e uma capacidade que o catálogo não detalha; o que isso libera: NÃO VERIFICADO |
| Fidelidade | O Advanced exige 12 meses mesmo no plano mensal: no mínimo US$ 7.188, ou US$ 6.038 no anual. Start e Pro não têm fidelidade |
| Ultimate | O catálogo traz US$ 2.999 por mês, com fidelidade |
| “Por visão” | Visão é um segmento de mercado. O Advanced inclui 1 e vai até 5; cada segmento extra custa o preço cheio menos 10% a 30%, cerca de US$ 1.138 por mês com 2. Tipos: Produtos (44 setores por capítulo de NCM; brindes se espalham por vários), Embarques (4, entre eles Importação Marítima Brasil e Importação Aérea Brasil) e Empresas (7 categorias) |
| Créditos por execução | Mensagem simples 20 a 70; análise básica de mercado 80 a 200; inteligência avançada 300 a 600; leads e fornecedores 200 a 400. Os 10 mil créditos do Advanced dão de 16 a 33 análises avançadas por mês. Extra: US$ 199 por 10 mil |
| Teste | Todos os planos estão com teste desativado no catálogo. As regras de teste do módulo Brasil anonimizam importador e exportador, com ranking de 10, 6 meses de histórico e 48 horas. Existe um cupom “Trial 3 horas — acesso completo”, criado pelo time da Logcomex |
| Nome do exportador | A página inicial e a documentação do agente prometem, com exemplo de ranking de fornecedores por CNPJ do importador. O [blog oficial](https://blog.logcomex.com/artigo/como-monitorar-importacoes-dos-seus-concorrentes-no-brasil-guia-passo-a-passo) diz que aparecem “quando disponíveis”: os nomes vêm do manifesto marítimo, e carga aérea, rodoviária e cabotagem podem não aparecer |
| Cancelamento | Vale ao fim do período vigente, sem reembolso do que já foi cobrado |
| Reclame Aqui | 12 reclamações no total, 5 entre junho e novembro de 2026, todas respondidas ([lista](https://www.reclameaqui.com.br/empresa/logcomex/lista-reclamacoes/)). Das 5 lidas: três sobre cancelamento recusado por prazo contratual ou fidelidade, uma delas com negativação; uma sobre aviso de protesto por erro de configuração da Logcomex, resolvida; uma sobre suporte de outro produto. Nenhuma diz que o exportador não aparece |
| Outros sites | G2 sem avaliações; elogios independentes de clientes não encontrados; Capterra, Reddit, LinkedIn e YouTube sem resultado |

Alternativas de dado que apareceram, ainda não testadas: Volza, com teste grátis de 7 dias sem cartão e plano a partir de US$ 1.500 por ano; Won.dev, API que diz cobrir importações do Brasil com nomes de importador e exportador, segundo artigo do próprio fornecedor.

### Não verificado

- Se o Advanced mostra o nome do exportador a partir do CNPJ do importador. O módulo está bloqueado na conta.
- Qual segmento (visão) é preciso contratar para ver os exportadores de um CNPJ.
- Se o cupom de teste de 3 horas mostra os nomes das empresas; o teste padrão do módulo os anonimiza.
- Quantos créditos uma consulta de importação consome; a única medida até agora é 26 créditos por uma pergunta sem resultado.

## Outros sistemas e fontes de comércio exterior

Das cinco plataformas avaliadas, só a Logcomex vende o dado de quem importa de quem; as outras quatro gerenciam a operação de importação.

| Sistema | O que faz | Observações |
| --- | --- | --- |
| Logcomex | Dado de quem importa de quem, rastreio de embarques, agentes de IA | Ver a seção própria |
| Narwal | Gestão da operação para empresas médias e grandes, integra com SAP | Um plano listado a R$ 40 mil na SAP Store; outro com mínimo de 2 anos |
| Fazcomex | DUIMP, LI e DI, catálogo de produtos, rastreio, API | Preço não apurado |
| Mainô | ERP de importador; planos Flex, Xpert, Operação, Gestão e Comando; tem API e conector MCP | Flex com preço publicado, sem mensalidade; planos mensais sem preço. O conector MCP vem nos planos mensais. Detalhe na comparação dos sistemas |
| TheOper | Operador de comércio exterior com IA | Só por demonstração |

### Bases de embarque com página gratuita

Trademo, Tendata, Eximpedia, Panjiva, Market Inside, Volza, ImportGenius e NBD mostram de graça contagens e alguns nomes; a lista completa de fornecedores e os contatos ficam atrás de assinatura.

- A busca funciona por razão social do importador, não pelo nome comercial, ou por NCM e produto.
- O dado brasileiro de importação não é público por nome de importador. Os nomes vêm de conhecimentos de embarque marítimo cruzados pelas plataformas.
- O nome que aparece muitas vezes é de trading ou agente de carga, e a carga aérea é mal coberta.
- A Tendata conta 19 fornecedores da XBZ e só abre os nomes para assinante.

### Volza: opção em teste

A Volza é a alternativa mais barata encontrada até agora para o dado de quem importa de quem, e entrou em teste em 27/12/2026 por decisão do dono.

| Ponto | Situação |
| --- | --- |
| O que anuncia | Dados de importação do Brasil com importador e embarcador, de abril de 2021 a outubro de 2026, atualização mensal, segundo o fornecedor ([tabela de países](https://www.volza.com/global-trade-data/)) |
| Preço | O plano de entrada, de US$ 1.500 por ano, não inclui o Brasil. SME custa US$ 4.500 e Corporate US$ 9.600 por ano, só anual, pela tabela de preços da Volza. Ressalvas de uso em [análise de terceiros](https://marketintelligencetools.com/reviews/volza/) |
| Teste | O site oferece cadastro grátis com US$ 15 em créditos válidos por 7 dias, sem cartão; a conta grátis não expira |
| Ressalva | A mesma análise relata nomes de importador faltando em parte da base |
| Conta de teste | Login com Google pela conta adm01@promobrindes.com.br, autorizado pelo dono. O dono digitou o código de login em 27/12/2026 e a conta grátis está ativa: plano Free Forever, US$ 15 em créditos, 25 pontos de busca e 2 visualizações de perfil |
| Teste com a Liu Jiapei | Feito em 27/12/2026. Na conta grátis, a busca por comprador contendo LIU JIAPEI na base detalhada do Brasil, de 02/05 a 31/10/2026, devolveu 431 embarques, 49 códigos HS, 1 nome de comprador, 3 fornecedores, 2 portos e 1 país de origem. As descrições dos produtos aparecem (chaveiro, garrafa, caderno, marmita); os nomes dos fornecedores ficam borrados e o download pede plano pago. A página pública da empresa na Volza mostra dois nomes: Lishui Qingtian Action e Yiwu Higift |

### Fonte oficial de fábrica: Anatel

A base aberta de produtos homologados da Anatel traz o fabricante de cada eletrônico homologado, por CNPJ do solicitante. Foi ela que confirmou a primeira fábrica da XBZ. Só cobre produtos com rádio ou telecomunicação.

### Fontes oficiais fechadas

- O MDIC deixou de divulgar a lista de empresas importadoras por CNPJ; o recurso para reavê-la foi negado em dezembro de 2024 ([decisão CMRI 473/2024](https://www.gov.br/casacivil/pt-br/assuntos/colegiados/comissao-mista-de-reavaliacao-de-informacoes-cmri/decisoes-de-recurso-de-4a-instancia/2024/decisao-473-2024-nup-52016-000080-2024-11.pdf)).
- Resta a consulta pública de habilitados a operar no comércio exterior, feita CNPJ a CNPJ, sem login. Ainda não foi rodada neste estudo.

## Comparação dos sistemas

Nenhuma plataforma entrega de graça a lista completa de fornecedores da XBZ. Para esse dado, as opções mais fortes são Volza, Trademo e Tendata; para operar a importação, só a Mainô Flex tem preço publicado e sem fidelidade. Análise de 27/12/2026; o que vem do site do fornecedor vale como “segundo o fornecedor”.

### Dado de quem importa de quem

| Plataforma | Mostra o exportador de um importador brasileiro | Preço e contrato | Teste | API ou conector | Ressalva |
| --- | --- | --- | --- | --- | --- |
| Logcomex | Promete; módulo bloqueado na conta e teste padrão anonimiza | US$ 599 por mês por segmento, fidelidade de 12 meses | Pedido de teste enviado | API bloqueada na conta; conector MCP | Reclamações de cancelamento |
| Volza | Sim, em página pública: dois nomes de 13 fornecedores e 249 embarques da Liu Jiapei. Na conta grátis, contagens e descrições; nomes borrados | Startup de US$ 1.500 por ano não inclui o Brasil; SME US$ 4.500; Corporate US$ 9.600; só anual; reembolso em 3 dias | Conta grátis com US$ 15 de crédito | API à parte, US$ 24.000 por ano | Queixas de reembolso, créditos e nomes faltando |
| Trademo | Sim, em página pública: Lishui Qingtian Action para Liu Jiapei, US$ 136 mil em 2023 | Sob consulta | Existe; limites não verificados | APIs e conector MCP oficial para o Claude | Preço e contrato opacos |
| Tendata | Parcial: 19 fornecedores e 4.141 embarques, nomes fechados | Sob consulta | Só demonstração | API sob consulta | Nada publicado |
| Datamar DataLiner, nacional | Sim, segundo o fornecedor; só marítimo, Brasil desde 2006 | Não publicado; mínimo de 6 meses | Demonstração ao vivo | API com atualização semanal | Se cada registro traz o embarcador estrangeiro: NÃO VERIFICADO |
| Won.dev | Não verificado para exportador; os registros nomeiam o importador, de out/2023 a nov/2025 | US$ 0,008 por embarque, sem contrato | US$ 1 grátis | API e MCP | Novo, sem avaliações |
| Topease | Não verificado para o Brasil | Sob consulta, anual | Sem teste | MCP de código aberto com chave paga | Sem reembolso depois de ativar |
| Panjiva | Parcial: 3 fornecedores, nomes fechados | Sob consulta | Demonstração | Não verificado | Menor contagem |
| Descartes Datamyne | Não verificado; a página do Brasil cita campos de importador e fornecedor, dado marítimo | Sob consulta | Demonstração | API citada | Sem prova pública |
| Eximpedia | Não verificado; a página da Liu Jiapei saiu do ar | US$ 2.400 por ano | Demonstração | API citada | Queixas de pós-venda |
| Market Inside | Não na página pública | Sob consulta | Não verificado | Só no plano sob medida | Sem nomes |
| ImportGenius | Não: o Brasil não está entre os países cobertos | US$ 229 por mês só EUA | Sem teste | Só com plano de API | Não serve |
| Export Genius, Seair, NBD, ShipScout, BraTradeData | Não verificado, ou sem empresa na amostra | Variado | Variado | Variado | Sem prova para o Brasil |

As contagens de fornecedores da XBZ divergem entre as bases (3, 13 e 19), então nenhuma é completa. Nenhuma documenta busca por CNPJ; a busca é por razão social. Carga aérea do Brasil: NÃO VERIFICADO em todas.

### Fontes oficiais gratuitas, sem nome de empresa

Comex Stat, a base bruta do MDIC, a cópia na Base dos Dados e a cópia no Kaggle (1997 a 2021) trazem só agregados: por NCM, país, UF, via e unidade da Receita, e por município com SH4. Não há CNPJ nem nome de importador ou exportador. Servem para medir o tamanho do mercado e o preço médio de cada produto, não para achar fornecedor. A página do Ipeadata não abriu.

### Sistemas para operar a importação

| Sistema | Para quem | Preço e contrato | Teste ou demonstração | API ou conector | Ressalva |
| --- | --- | --- | --- | --- | --- |
| Mainô | Importadores de todos os portes | Flex: R$ 450 por 1 processo ou R$ 2.000 por 5, sem mensalidade nem contrato. Planos mensais sem preço publicado | Demonstração interativa e agendada | API e conector MCP nos planos mensais | 11 reclamações no Reclame Aqui: cobrança, bloqueio de conta e erro de cálculo em nota |
| Fazcomex | Feito para despachantes e comissárias; o importador acessa o que for liberado | Sob consulta | Demonstração com especialista | API com documentação dentro do sistema | Sem avaliações públicas |
| Narwal | Clientes grandes | Sem preço | Demonstração agendada e duas interativas | Integra SAP, TOTVS, Senior e Sankhya | Porte acima do caso |
| TheOper | Não informado | Sem preço | Só demonstração agendada | Não citados | Sem clientes públicos |
| Conexos, da NTT DATA | Importadores e tradings | Não publicado | Apresentação agendada; diagnóstico gratuito por formulário | Integra ERPs por API | É o sistema que a trading costuma usar |
| Kestraa | Não declarado | Não publicado | Demonstração por formulário | API aberta | Pressupõe ERP corporativo |
| Gett | Pequenos importadores e tradings | Paga por processo, valor não publicado | Demonstração agendada | API não citada | Sem preço público |
| Serpro Integra Comex | Consulta das próprias declarações e cargas | R$ 1.106,77 por mês até 999 consultas | Não citado | API oficial | Não mostra dado de concorrente |

### Recomendação da análise, sem decisão

- **Dado:** testar antes de pagar, nesta ordem: Volza (conta grátis já aberta), Trademo (pedir teste; tem conector para o Claude) e Tendata (demonstração). Logcomex só se o teste pedido mostrar nomes, por causa da fidelidade de 12 meses.
- **Importação por trading em 2027:** não contratar sistema de operação. Manter produto, NCM e atributos no banco próprio e exigir da trading um portal de acompanhamento. DUIMP, catálogo e nota de importação ficam com a trading.
- **Importação no CNPJ próprio:** Mainô Flex nas primeiras importações, migrando para plano mensal só com volume.
- **Nas duas modalidades com trading**, o adquirente continua responsável solidário pelo imposto e precisa de habilitação no Siscomex e de vínculo no Portal Único.

## Sites de fornecedores e busca de fábricas

Frente aberta em 27/12/2026 para achar fabricantes chineses direto, sem depender só dos dados de embarque. Os quatro sites foram acessados pelo Chrome do dono, já logado em cada um. Tudo o que eles mostram é dado de vitrine, declarado pelo próprio fornecedor.

| Site | O que entrega na busca | Diz se é fábrica ou trading | Situação |
| --- | --- | --- | --- |
| Made-in-China | Tipo de empresa, cidade, produtos principais, preço em dólar e pedido mínimo | Sim. Filtro por tipo, com 1.185 fabricantes e 2.286 tradings para mochila, e aba Audited Factory, com a certificadora que visitou a fábrica | Testado; fonte principal para achar fábrica |
| Global Sources | 440 fornecedores de mochila, com funcionários, mercados de exportação e presença em feiras | Sim. 295 marcados como fabricante, com selo Verified Manufacturer | Testado |
| Alibaba | Cerca de 20 fornecedores por página, com anos, funcionários, área, faturamento online, nota, pedido mínimo e preço em reais | Não no cartão da busca | Testado |
| DHgate | 248.609 produtos de mochila, vendidos por lojas identificadas só por apelido | Não. Não serve para achar fábrica | Testado e descartado |
| 1688 | Atacado interno da China | NÃO VERIFICADO | Não testado |

### Como achar fábrica auditada no Made-in-China

1. Buscar o produto em inglês e abrir a aba Audited Factory. O endereço segue o padrão https://www.made-in-china.com/factory/ldfsearch_backpack_1.html, trocando a palavra do produto.
2. Filtrar a categoria pela barra lateral. Para mochila, Bags, Cases & Boxes reduz a lista a 252 fábricas. Sem esse filtro entram máquinas e outros setores.
3. Ler o cartão de cada fábrica: anos no site, funcionários, área, certificadora (SGS, Bureau Veritas, TÜV Rheinland ou CTI), selos verificados, tempo de resposta e dois produtos de exemplo com preço e pedido mínimo.
4. Trocar o número final do endereço para as páginas seguintes. São 20 fábricas por página.

O rótulo de fabricante na vitrine não prova nada. O que pesa é a auditoria presencial, e ainda assim dez das 100 razões sociais coletadas trazem Trading ou Import and Export.

### Lista de 100 fábricas auditadas de mochila

Planilha: https://claude.ai/artifact/5Bf9HqiUx9eKcFfWdQLvbL. Cópia no repositório em `dados/fabricas_mochila_made_in_china.csv`.

- São as 100 primeiras das 252, na ordem de relevância do site. A ordem não é nota de qualidade.
- Certificadora: SGS em 45, Bureau Veritas em 21, TÜV Rheinland em 16, CTI em 5. Em 13 cartões o dado não aparecia.
- 15 têm 100 funcionários ou mais, 22 têm 5.000 m² ou mais e 30 aceitam pedido mínimo de até 50 peças.
- A coluna de tipo foi classificada pelo Claude a partir do título do exemplo mais barato: notebook 17, escolar 14, trilha e tática 12, mochila saco 7, dobrável 4.
- Preço e pedido mínimo vêm de dois produtos de exemplo por fábrica, sem frete nem imposto. Preço firme só com cotação.
- Nenhum perfil foi aberto e nenhuma fábrica foi contatada.

Menores preços por tipo, em 27/12/2026:

| Tipo | Fábrica e ordem na planilha | Preço (US$) | Pedido mínimo | Estrutura no cartão |
| --- | --- | --- | --- | --- |
| Mochila saco | Wenzhou Hongtao Packing (86) | 0,30 a 0,50 | 500 | Não informada |
| Mochila saco | Quanzhou Hotly Supply Chain Management (60) | 0,39 | 5.000 | 2.552 m², SGS |
| Mochila saco | Shanghai Tongjie Printing (99) | 0,45 a 0,98 | 100 | 123 funcionários, 5.609 m², TÜV Rheinland |
| Dobrável | Hangzhou Initi Imp&Exp (41) | 0,77 a 1,52 | 100 | SGS |
| Escolar | Quanzhou Xinwang Bags (27) | 1,82 a 2,74 | 1.000 | 2.156 m², SGS |
| Escolar | Xiamen Wellgold (45) | 1,90 a 7,50 | 30 | 19 funcionários, 840 m², SGS |
| Escolar | Jiangsu Hongtai Luggage (55) | 2,50 a 8,00 | 400 | 35 funcionários, 3.787 m², SGS |
| Escolar | Dongguan Yaosheng Industrial (8) | 2,75 a 5,25 | 300 a 500 | 100 funcionários, 7.000 m², CTI |
| Promocional | Shanghai Touch Industrial (61) | 2,00 a 4,00 | 1.000 | 24 funcionários, 1.655 m², TÜV Rheinland |

O preço de US$ 0,01 da Qingdao Kunpeng Plastic (56) não é preço real.

### Apify e automação da busca

- Conector da Apify ligado nesta conta em 27/12/2026. O teste não rodou: a Apify respondeu 403 com a mensagem “Too many outstanding invoices. Please upgrade your subscription or contact support@apify.com”. A conta tem faturas em aberto.
- O conector padrão só roda quatro ferramentas genéricas: busca na web, leitura de página, captura de tela e varredura de site. Os robôs da loja pedem um conector personalizado criado em mcp.apify.com.
- Robôs vistos na loja, com o preço do plano grátis: `haketa/made-in-china-scraper` a US$ 0,0025 por resultado, com filtro de só fabricantes; `scrapesage/made-in-china-scraper` a US$ 0,005 por fornecedor; `scrapewise/alibaba-1688-scraper` a US$ 0,001 por produto; `zen-studio/alibaba-scraper` a US$ 0,00499 por resultado; `piotrv1001/alibaba-listings-scraper` a US$ 0,003 por produto.
- Enquanto a conta não é regularizada, a busca funciona pelo Chrome do dono, sem custo.
- NÃO VERIFICADO: a franquia mensal do plano grátis da Apify e o servidor pronto da Zen Studio para 1688 e Alibaba, citados só em conversa.

### Contas e acessos desta frente

Nenhuma senha, chave ou código fica neste documento.

| Serviço | Situação em 27/12/2026 |
| --- | --- |
| Logcomex | Plano grátis, conta PROMO BRINDES. Pedido de teste enviado ao especialista, sem retorno registrado |
| Volza | Conta grátis aberta com o login Google do ADM01 |
| Trademo | Demonstração pedida pelo formulário. A agenda de 30 minutos não foi marcada, por decisão do dono |
| 52wmb | Conta grátis criada pelo dono com o e-mail do ADM01. O site não tem login social |
| Alibaba, Made-in-China, Global Sources e DHgate | Logados no Chrome do dono |
| Apify | Conector ligado, conta bloqueada por faturas em aberto |

## Quem compra de quem no mercado nacional

A informação existe, mas em pedaços: nenhuma fonte é uma base aberta de notas fiscais com vendedor e comprador.

| Fonte | O que mostra | Limite |
| --- | --- | --- |
| Empresômetro, empresa ligada ao IBPT | Único que apareceu vendendo dado de nota fiscal. Produto de prateleira: planilha de 500 empresas que compraram os NCMs que você vende, com CNPJ, sócios e contato, por R$ 1.497 ([Empresômetro Express](https://empresometroexpress.com.br/)). A [página comercial](https://www.empresometro.com.br/salesclube/) promete apontar os CNPJs que compram de um concorrente e o volume | Um texto institucional trata compradores e vendedores como anônimos, em agregados. Se responde “quem vende para o CNPJ X”: NÃO VERIFICADO. Como captura as notas: não explicado no site |
| Serasa Experian | O relatório Credit Rating tem o bloco “Fornecedores informados”: CNPJ, razão social e percentual de compras de quem fornece para a empresa consultada. O Relato lista até cinco fornecedores ([relatórios](https://www.serasaexperian.com.br/solucoes/relatorios/)) | Só entra fornecedor que reporta à Serasa; no Relato, só com três ou mais informantes. Preço e quem pode contratar: NÃO VERIFICADO |
| Base oficial de NF-e, Receita e Sefaz | Nada para terceiros | Sigilo fiscal; até dado agregado por município foi negado |
| Portal da Transparência | Notas fiscais das compras do governo federal, de janeiro de 2020 em diante | Só vendas ao governo |
| Registradoras de duplicatas: B3, CERC, Núclea, SPC Grafeno | Guardam o par vendedor e comprador de cada duplicata | Consulta só para credor, devedor e financiador |
| Cartório de protesto | A certidão traz os dados do credor | Só quando houve título não pago |
| Neogrid, Mtrix | Dado compartilhado dentro da própria rede de indústria, distribuidor e varejo | Bens de consumo; brindes não apareceram |
| Qive, antiga Arquivei | Guarda notas de mais de 210 mil CNPJs clientes | Vende gestão das notas do próprio cliente; nenhum produto de dado de terceiros foi encontrado |
| Econodata, Neoway, Cortex, Driva e parecidas | Cadastro da Receita e contatos | Sem transação |

Base vazada de notas com vendedor e comprador não foi encontrada, e não se procurou vendedor desse tipo de dado. Há investigação pública sobre servidores da Receita vendendo dado sigiloso por CPF.

Para a pergunta da XBZ, a fonte na direção certa é a Serasa: consultar o CNPJ que vende e ver quem o abastece.

## Ferramentas e acessos

O único caminho que entra em site logado é a extensão do Claude no Chrome do dono; os demais acessos leem só conteúdo público ou os bancos da empresa.

| Ferramenta | Situação em 27/12/2026 | Serve para |
| --- | --- | --- |
| Extensão do Claude no Chrome do dono | Funcionando; pede aprovação no chat antes de usar | Sites em que ele já está logado. Foi por ela que a Logcomex abriu na conta PROMO BRINDES |
| Conector de navegador próprio (`chrome-browser-mcp-server.adm01.workers.dev`) | Funcionando | Abrir página pública por endereço e ler o conteúdo. Não clica, não digita, não faz login. Falhou no registro do Inmetro e na plataforma do Empresômetro (erro 422); a Tendata bloqueou |
| Busca e leitura de páginas na web | Funcionando | Pesquisa aberta. Páginas montadas por JavaScript, como as da Logcomex, vêm vazias por esse caminho |
| Terminal da sessão | Rede liberada pelo dono; `anatel.gov.br` e `logcomex.ai` respondem; `www.gov.br` e `registro.inmetro.gov.br` não responderam | Baixar e processar bases, como a da Anatel |
| Supabase Promo Supply V2 | Leitura feita | Tabela `fornecedores` (cnpj, nome\_fantasia, razao\_social) |
| Supabase Gestão de Produtos | Leitura feita | Tabelas `suppliers` e `supplier_branches` (CNPJs de matriz e filiais) |
| GitHub da organização `adm01-debug` | Não usado neste estudo | Escrita só pelo conector `GITHUB - MCP - FOREVER`; o conector padrão devolve 403 |

Os arquivos baixados nesta sessão (base da Anatel e código público do site da Logcomex) são temporários. Quem continuar baixa de novo pelos endereços citados neste documento.

## Pendências e pontos não verificados

O que falta saber para decidir a contratação é se o módulo pago da Logcomex mostra o exportador pelo CNPJ do importador; os demais pontos abertos estão abaixo, por assunto.

### Fornecedores

- Razão social e CNPJ da HWJ Bolsas: identificados em 27/12/2026, na tabela de fornecedores nacionais. Quem fornece hoje para a HWJ: NÃO VERIFICADO; em dado aberto só aparece um embarque de 2018.
- Importações da Artfacas: não pesquisadas.
- Fornecedores estrangeiros da Asia Import e da 88 Brindes: nenhum nome aberto.
- Outros CNPJs ligados à XBZ e se importam: NÃO VERIFICADO.
- Site e contato da Dongguan Chuangyizhe: nada encontrado em três buscas na web em 27/12/2026.
- Cinco exportadores com indício de trading sem confirmação; Fujian Intercontinental sem dado algum.
- Registro do Inmetro tem registros da Paul Stricker (exemplo: 004471/2018), mas a página não abriu. Se mostra o fabricante: NÃO VERIFICADO.

### Plataformas

- Logcomex: quatro pontos listados na seção própria.
- Mainô: quais planos incluem o conector MCP.
- Empresômetro: se entrega o par vendedor e comprador por CNPJ, e como captura as notas.
- Serasa: preço e condições do Credit Rating.

### Dados da empresa com erro, não corrigidos

Corrigir exige alteração em banco de produção, ainda não aprovada.

- Promo Supply, tabela `fornecedores`: “XBZ Brindes LTDA” com CNPJ de preenchimento 12345678000199; um registro “XBZ BRINDES” com a razão social Green Card S/A Refeições Comércio e Serviços (CNPJ 92559830001305); “Stricker S.A.” com CNPJ de preenchimento 98765432000188.
- Gestão de Produtos, tabela `suppliers`: XBZ Brindes e 88 Brindes sem CNPJ.
- CNPJs corretos estão no mapa deste documento.

## Próximos passos em aberto

Nenhum destes passos foi aprovado ainda; os três primeiros são os propostos por último, em ordem de impacto.

- [ ] Pedir à Logcomex um teste do módulo Inteligência de Importação Brasil, pelo botão “Falar com Especialista” da conta. Pedido enviado em 27/12/2026 com o sim do dono; a Logcomex confirmou o recebimento e disse que um especialista vai chamar. Aguardando contato.
- [ ] Mapear os CNPJs ligados à XBZ por endereço, telefone e e-mail, nos dados abertos da Receita.
- [ ] Checar quais desses CNPJs estão habilitados a importar, na consulta pública de habilitação.
- [ ] Pesquisar a Dongguan Chuangyizhe: site, contato e o que mais fabrica.
- [ ] Varrer a base da Anatel por tipo de produto para listar fábricas e seus importadores brasileiros.
- [ ] Redigir o pedido de teste ao Empresômetro com a pergunta “quem vende para estes CNPJs”.
- [ ] Pedir demonstração da Tendata para abrir os 19 fornecedores da XBZ.
- [ ] Procurar os exportadores já identificados no Alibaba, Made-in-China e 1688.
- [ ] Razão social da HWJ Bolsas achada em 27/12/2026. Falta descobrir quem importa as mochilas hoje: a própria HWJ por terceiros ou outro CNPJ.
- [ ] Corrigir os CNPJs de fornecedores nos dois bancos, depois de aprovação.
- [ ] Pedir à Logcomex a liberação da API, se a contratação avançar.

* [ ] Rodar no 52wmb, com a conta grátis, Asia Import, Stricker, 88 Brindes e Artfacas.
* [ ] Classificar como fábrica ou trading os três nomes novos da XBZ: Baitaixing Supply Chain, Yiwu City Defa Trading e Yiwu Overflow Import and Export.
* [ ] Achar quem fabrica para a Yiwu Higift, que concentra 75% das transações da XBZ.
* [ ] Abrir o relatório de auditoria das fábricas de mochila mais baratas de cada tipo e conferir se a fábrica é própria.
* [ ] Cruzar a lista de fábricas de mochila com os fornecedores que aparecem no 52wmb.
* [ ] Repetir a coleta de fábricas auditadas para garrafa térmica e caderno.
* [ ] Decidir se paga um mês do 52wmb (US$ 45,90) para ver os outros 20 fornecedores da XBZ.
* [ ] Marcar a demonstração da Trademo, quando o dono quiser.
* [ ] Regularizar as faturas da Apify, se a busca automática for usada.

## Registro de atualizações

| Data | O que entrou |
| --- | --- |
| 27/12/2026 | Documento criado. Cobre a conversa até o teste da Logcomex pelo Chrome: comparação das cinco plataformas, mapa dos seis fornecedores nacionais, exportadores e classificação fábrica ou trading, fábrica confirmada pela Anatel, teste da chave de API, planos e preços da Logcomex, fontes de quem compra de quem no mercado nacional. |
| 27/12/2026 | Em andamento: pesquisa sobre o que usuários dizem da Logcomex e o que a documentação dela informa sobre o acesso ao dado de importação do Brasil. O resultado entra na seção da Logcomex. |
| 27/12/2026 | Pedido de teste do módulo Inteligência de Importação Brasil enviado à Logcomex pelo formulário “Fale com um especialista” da conta, com três perguntas: se mostra o exportador pelo CNPJ do importador, como funciona o preço por visão e quantos créditos cada consulta consome. Saldo de créditos corrigido para 4.974. |
| 27/12/2026 | Repositório privado adm01-debug/Promo\_Comex\_V1 criado no GitHub a pedido do dono. Cópia deste histórico gravada em HISTORICO.md na raiz, pelo PR 1 (squash). A cópia é da revisão 16 deste documento; o que entrar depois precisa ser copiado de novo. |
| 27/12/2026 | Demonstrações dos outros sistemas: Fazcomex oferece demonstração gratuita com especialista; Mainô tem demonstração interativa das telas no site e demonstração agendada, e o plano Flex não tem mensalidade; Narwal e TheOper só por demonstração agendada. Nenhum dos quatro anuncia teste grátis de uso próprio. Entre as bases de embarque, a Volza anuncia teste grátis de 7 dias sem cartão, plano a partir de US$ 1.500 por ano e dado de importação do Brasil com importador e embarcador; ainda não testada. |
| 27/12/2026 | Pesquisa sobre documentação e relatos de usuários da Logcomex concluída e incluída na seção da Logcomex: módulo Brasil só no Advanced e no Ultimate, fidelidade de 12 meses, significado de “por visão”, consumo de créditos, regras de teste e reclamações. |
| 27/12/2026 | Volza incluída como opção em teste, na seção de outros sistemas e fontes. Análise exaustiva de sistemas nacionais e internacionais em andamento, em duas frentes. |
| 27/12/2026 | Análise exaustiva concluída e gravada na seção Comparação dos sistemas: 14 bases internacionais, fontes nacionais de dado, fontes oficiais gratuitas e sistemas de operação. Teste da Volza feito na conta grátis. Novo exportador da XBZ no mapa: Yiwu Higift Import and Export. |
| 27/12/2026 | Seção de ranking e recomendação criada no topo. Demonstração gratuita pedida à Trademo pelo formulário do site, em nome do dono, com a opção de sourcing; a Trademo abriu uma agenda para marcar 30 minutos e o horário não foi marcado. Yiwu Higift classificada como trading. Dongguan Chuangyizhe: nada encontrado na web. |
| 27/12/2026 | HWJ identificada pelos CNPJs passados pelo dono: razão social, matriz e duas filiais. Um embarque de 2018 achado no 52wmb, com o nome do fornecedor. 52wmb registrado como fonte gratuita com nomes de fornecedor e valor por embarque. O dono adiou a marcação da demonstração da Trademo. |
| 27/12/2026 | Cadastro gratuito no 52wmb iniciado com adm01@promobrindes.com.br: o site não tem login social, só e-mail, código e senha; o código foi pedido e o dono digita código e senha. Conector da Apify ligado, mas o teste de mochila não rodou: a Apify respondeu 403 «Too many outstanding invoices», conta com faturas em aberto. O conector padrão só roda quatro ferramentas genéricas; os robôs de Alibaba, 1688 e Made-in-China pedem conector personalizado em mcp.apify.com. Preços vistos na loja, plano grátis: Made-in-China US$ 0,0025 por resultado, 1688 US$ 0,001 por produto, Alibaba de US$ 0,003 a 0,005 por resultado. |
| 27/12/2026 | Dono concluiu o cadastro gratuito no 52wmb. Lidos os cinco maiores fornecedores da XBZ, com contagem e participação; três nomes novos entraram na tabela de exportadores. Os outros 20 pedem plano pago, a partir de US$ 45,90 por 30 dias. Recomendação do ranking atualizada. |
| 27/12/2026 | Teste de busca de fornecedor de mochila (backpack) pelo Chrome do dono, logado em Alibaba, Made-in-China e Global Sources; os três funcionaram sem a Apify. Alibaba: cerca de 20 fornecedores por página, com anos, funcionários, área, faturamento online, nota, pedido mínimo e preço em reais; o cartão não diz se é fábrica ou trading. Made-in-China: informa o tipo de empresa e tem filtro, com 1.185 fabricantes e 2.286 tradings para mochila; preços em dólar. Global Sources: 440 fornecedores, 295 marcados como fabricante, com funcionários e mercados de exportação. São dados de vitrine, declarados pelo fornecedor; nenhum perfil foi aberto. DHgate também testado: 248.609 produtos de mochila, vendidos por lojas identificadas só por apelido, sem razão social nem tipo de empresa; não serve para achar fábrica. |
| 27/12/2026 | Lista de 100 fábricas auditadas de mochila coletada na aba Audited Factory do Made-in-China, categoria Bags, Cases & Boxes (252 no total), na ordem do site. Planilha: https://claude.ai/artifact/5Bf9HqiUx9eKcFfWdQLvbL. Traz certificadora (SGS 45, BV 21, TÜV Rheinland 16, CTI 5, sem dado 13), funcionários, área, anos, e preço e pedido mínimo de dois produtos de exemplo. Dez razões sociais trazem Trading ou Import and Export. Nenhum perfil foi aberto e nenhuma fábrica foi contatada. Para repetir com outro produto: buscar na aba Audited Factory e filtrar a categoria pela barra lateral. |
| 27/12/2026 | Planilha de fábricas ganhou o nome dos dois produtos de exemplo e a coluna de tipo. Criada a seção Sites de fornecedores e busca de fábricas, com o método do Made-in-China, os menores preços por tipo, a situação da Apify e as contas abertas. Próximos passos ampliados. Repositório atualizado com o histórico, a lista de fábricas em CSV e o README. |
| 27/12/2026 | Plano de construção do sistema publicado em `plano/`: 500 etapas para o DeepSeek executar, contrato do banco, das telas e das integrações, manual da importação e simulações de mais de 105 mil cenários. As 14 decisões do dono estão fechadas. Cinco revisores independentes conferiram o texto; nenhum código foi executado. Falta a resposta do contador sobre benefício fiscal e ICMS (`plano/PERGUNTAS_AO_CONTADOR.md`). |
