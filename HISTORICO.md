# Sistema de importação — histórico e mapa da conversa

27 de dez. de 2026 · @Juca05

Cópia exportada em 27/12/2026 do documento vivo no Claude: https://claude.ai/artifact/XQDXSc7SLnWZW96BoEn8By. Em caso de divergência, vale o documento vivo.

## Como usar este documento

Este documento é a memória de trabalho do estudo do sistema de importação. Quem continuar o trabalho, pessoa ou agente de IA, lê aqui antes de pesquisar de novo.

- Todo fato listado foi verificado em fonte, banco ou tela. O que não foi verificado está marcado como **NÃO VERIFICADO**.
- Regra do dono do projeto: resposta tem de ser certeza, nunca “acho”. Sem evidência, marque NÃO VERIFICADO e diga o motivo.
- Decisões do dono e recomendações do Claude ficam separadas na seção de decisões. Recomendação não é decisão.
- Nenhum segredo fica aqui. A chave de API da Logcomex existe, mas não está neste documento.
- Ao acrescentar algo, atualize a seção do assunto e registre a data no fim, em “Registro de atualizações”.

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
| XBZ Brindes | Liu Jiapei Presentes Ltda (fantasia X.B.Z Presentes) | 01.863.445/0001-68, matriz, Rua Climaco Barbosa 600, Cambuci, São Paulo; 01.863.445/0002-49, filial | Importa no próprio nome: 2.581 embarques e US$ 9,43 milhões de dez/2024 a nov/2025 (Market Inside). Tendata conta 19 fornecedores e 4.141 embarques. | Fengnian Lixin Industrial; Lishui Qingtian Action Import & Export; Zhejiang Paiqile Imp and Exp; Dongguan Chuangyizhe Technology |
| Asia Import | Asia Import Comércio de Brindes Ltda | 01.048.463/0001-96, matriz, Joinville/SC; 01.048.463/0003-58, filial em SP | 608 embarques e US$ 4,43 milhões em 2024–2025 | Nomes fechados nas páginas gratuitas |
| Stricker Brindes | Paul Stricker Comércio de Mercadorias em Geral S.A. | 15.376.517/0001-57, SP; 15.376.517/0002-38, MG | NBD lista 12 fornecedores | Remo Sports; Fujian Intercontinental Industries; Pacific Trade Group; Hebei Beautex Trading; mais três ocultos |
| 88 Brindes | 88 Brindes Ltda. | 31.962.409/0001-12, matriz, Goiânia/GO, aberta em 07/11/2018; 31.962.409/0002-01, filial, armazém geral na BR-060 | O site se declara importadora; sem perfil público em bases de embarque | Nenhum |
| Artfacas | Clemir João Schein Ltda | 36.853.125/0001-01 | Não pesquisada | Nenhum |
| HWJ Bolsas | Não encontrada | Não encontrado | Importa mochilas, segundo o dono; sem dado público | Nenhum |

Se outros CNPJs ligados à XBZ também importam: NÃO VERIFICADO.

### Exportadores: fábrica ou trading

| Exportador | Vende para | Classificação | Evidência | Link |
| --- | --- | --- | --- | --- |
| Dongguan Chuangyizhe Technology Co., Ltd. | XBZ | Fábrica | Campo “Nome do Fabricante” em 6 homologações Anatel da Liu Jiapei, de dezembro de 2026; também fabricante em 7 homologações da Brilhantina Comércio Importação e Exportação Ltda (CNPJ 11.186.619/0001-59) | Site e contato não pesquisados |
| Fengnian Lixin Industrial Co Ltd | XBZ | Intermediária, provada em um embarque | 170 embarques (Eximpedia). Fabricante declarado no embarque: Shenzhen Harvest Kang Technology. Registrada em Hong Kong desde 2014 (CR 2125091, 38 Pitt Street); embarca de Ningbo e Xangai. Vínculo de grupo com a Harvest: NÃO VERIFICADO | [Trademo](https://www.trademo.com/companies/fengnian-lixin-industrial-co-ltd/33304898) |
| Lishui Qingtian Action Import & Export Co Ltd | XBZ | Indício de trading, não confirmado | US$ 136 mil para a XBZ em 2023, Ningbo para Santos: garrafas térmicas, guarda-chuvas, bolsas de ferramentas. Sete compradores brasileiros (Tendata) | [Trademo](https://www.trademo.com/companies/LISHUI-QINGTIAN-ACTION-IMPORT-AND-EXPORT-CO-LTD/31843730) |
| Zhejiang Paiqile Imp and Exp Co Ltd | XBZ | Indício de trading, não confirmado | Um embarque para a XBZ. Sede em Yiwu; um diretório a lista como agente de carga; 971 embarques para 16 compradores | [Volza](https://www.volza.com/company-profile/zhejiang-paiqile-import-and-export-co-ltd-85510167/) |
| Remo Sports | Stricker | Fábrica, Paquistão | US$ 98,59 mil em 2024, bolas de vôlei. Site do grupo e diretório HKTDC | [sethi.com](https://www.sethi.com), site da empresa-irmã H. Wahidsons Mfg. Corp., Sialkot |
| Pacific Trade Group Ltd | Stricker | Indício de trading, não confirmado | Escritório no Kinwick Centre, Central, Hong Kong; embarque Ningbo para Santos em 28/08/2022 | [Trademo](https://www.trademo.com/companies/pacific-trade-group-ltd/40772653) |
| Hebei Beautex Trading Co Ltd | Stricker | Indício de trading, não confirmado | Endereço: No. 351 Xinhua Rd, Shijiazhuang | [Panjiva](https://panjiva.com/Hebei-Beautex-Trading-Co-Ltd/5463560) |
| Fujian Intercontinental Industries | Stricker | Sem dados | Nada encontrado | Nenhum |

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

### Não verificado

- Se o Advanced mostra o nome do exportador a partir do CNPJ do importador. O módulo está bloqueado na conta.
- Se o preço de US$ 599 se multiplica por visão e qual visão traz o exportador.
- Se existe teste grátis do módulo de importação do Brasil.
- Quantos créditos uma consulta de importação consome; a única medida até agora é 26 créditos por uma pergunta sem resultado.

## Outros sistemas e fontes de comércio exterior

Das cinco plataformas avaliadas, só a Logcomex vende o dado de quem importa de quem; as outras quatro gerenciam a operação de importação.

| Sistema | O que faz | Observações |
| --- | --- | --- |
| Logcomex | Dado de quem importa de quem, rastreio de embarques, agentes de IA | Ver a seção própria |
| Narwal | Gestão da operação para empresas médias e grandes, integra com SAP | Um plano listado a R$ 40 mil na SAP Store; outro com mínimo de 2 anos |
| Fazcomex | DUIMP, LI e DI, catálogo de produtos, rastreio, API | Preço não apurado |
| Mainô | ERP de importador; planos Flex, Xpert, Operação, Gestão e Comando; tem API e conector MCP | Preços não publicados. Quais planos incluem o conector: NÃO VERIFICADO |
| TheOper | Operador de comércio exterior com IA | Só por demonstração |

### Bases de embarque com página gratuita

Trademo, Tendata, Eximpedia, Panjiva, Market Inside, Volza, ImportGenius e NBD mostram de graça contagens e alguns nomes; a lista completa de fornecedores e os contatos ficam atrás de assinatura.

- A busca funciona por razão social do importador, não pelo nome comercial, ou por NCM e produto.
- O dado brasileiro de importação não é público por nome de importador. Os nomes vêm de conhecimentos de embarque marítimo cruzados pelas plataformas.
- O nome que aparece muitas vezes é de trading ou agente de carga, e a carga aérea é mal coberta.
- A Tendata conta 19 fornecedores da XBZ e só abre os nomes para assinante.

### Fonte oficial de fábrica: Anatel

A base aberta de produtos homologados da Anatel traz o fabricante de cada eletrônico homologado, por CNPJ do solicitante. Foi ela que confirmou a primeira fábrica da XBZ. Só cobre produtos com rádio ou telecomunicação.

### Fontes oficiais fechadas

- O MDIC deixou de divulgar a lista de empresas importadoras por CNPJ; o recurso para reavê-la foi negado em dezembro de 2024 ([decisão CMRI 473/2024](https://www.gov.br/casacivil/pt-br/assuntos/colegiados/comissao-mista-de-reavaliacao-de-informacoes-cmri/decisoes-de-recurso-de-4a-instancia/2024/decisao-473-2024-nup-52016-000080-2024-11.pdf)).
- Resta a consulta pública de habilitados a operar no comércio exterior, feita CNPJ a CNPJ, sem login. Ainda não foi rodada neste estudo.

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

- Razão social e CNPJ da HWJ Bolsas: não encontrados nos dois bancos nem na web, onde só a marca aparece em marketplaces.
- Importações da Artfacas: não pesquisadas.
- Fornecedores estrangeiros da Asia Import e da 88 Brindes: nenhum nome aberto.
- Outros CNPJs ligados à XBZ e se importam: NÃO VERIFICADO.
- Site e contato da Dongguan Chuangyizhe: não pesquisados.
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
- [ ] Achar a razão social da HWJ Bolsas.
- [ ] Corrigir os CNPJs de fornecedores nos dois bancos, depois de aprovação.
- [ ] Pedir à Logcomex a liberação da API, se a contratação avançar.

## Registro de atualizações

| Data | O que entrou |
| --- | --- |
| 27/12/2026 | Documento criado. Cobre a conversa até o teste da Logcomex pelo Chrome: comparação das cinco plataformas, mapa dos seis fornecedores nacionais, exportadores e classificação fábrica ou trading, fábrica confirmada pela Anatel, teste da chave de API, planos e preços da Logcomex, fontes de quem compra de quem no mercado nacional. |
| 27/12/2026 | Em andamento: pesquisa sobre o que usuários dizem da Logcomex e o que a documentação dela informa sobre o acesso ao dado de importação do Brasil. O resultado entra na seção da Logcomex. |
| 27/12/2026 | Pedido de teste do módulo Inteligência de Importação Brasil enviado à Logcomex pelo formulário “Fale com um especialista” da conta, com três perguntas: se mostra o exportador pelo CNPJ do importador, como funciona o preço por visão e quantos créditos cada consulta consome. Saldo de créditos corrigido para 4.974. |
