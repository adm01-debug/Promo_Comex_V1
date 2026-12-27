# Fontes gratuitas, arquivos abertos e APIs para o sistema de importação

**Data da pesquisa:** 27/12/2026. **Escopo:** fontes gratuitas ou baratas para o sistema próprio (React + Supabase + Edge Functions em Deno). As plataformas pagas de "quem importa de quem" já estão no `HISTORICO.md` e não são repetidas aqui.

## 1. O que muda decisões

- **O custo de importação por NCM sai inteiro de fonte oficial gratuita.** NCM e atributos (Siscomex, JSON), alíquota de II (planilha da TEC), IPI (planilha da TIPI), câmbio (Banco Central) e frete e seguro médios por rota (Comex Stat) responderam nos testes, sem chave.
- **A PTAX da API Olinda não tem yuan nem rúpia.** A lista de moedas devolve só dez (USD, EUR, JPY, GBP e outras seis). CNY e INR vêm do arquivo diário de fechamento do Banco Central, que respondeu.
- **A consulta pública de habilitação no comércio exterior mudou.** Desde 31/08/2026 fica no Portal Único e carrega captcha. Não dá para automatizar por CNPJ.
- **Os simuladores de tratamento tributário e administrativo têm captcha.** As APIs equivalentes exigem certificado digital ou chave de acesso de um CNPJ habilitado.
- **Medidas antidumping não têm arquivo aberto, mas a página é uma tabela simples.** Das 97 medidas em vigor, 66 envolvem China ou Índia, e várias atingem brindes: canetas esferográficas, lápis, louça de mesa, escovas de cabelo, cadeados, alto-falantes, ventiladores de mesa, espelhos e calçados.
- **Anatel e Anvisa publicam o fabricante estrangeiro por CNPJ brasileiro.** São as duas bases oficiais que ajudam a descobrir fábrica de concorrente.
- **Nenhum marketplace oferece API de busca de fornecedor para comprador.** Os termos de Alibaba e IndiaMART proíbem coleta sistemática por robô; os de Made-in-China e Global Sources restringem cópia.
- **O AIS gratuito do aisstream.io acaba em 31/12/2026.** Não entra na arquitetura.
- **Índice de frete gratuito para a rota do Brasil existe só no CCFI** (linha América do Sul). A rota Xangai–Santos do SCFI vem vazia sem login.
- **CNPJ alfanumérico já existe** (primeiro emitido em 31/07/2026, segundo a [Receita](https://www.gov.br/receitafederal/pt-br/assuntos/noticias/2026/julho/receita-federal-gera-o-primeiro-cnpj-em-formato-alfanumerico)). Toda coluna de CNPJ deve ser texto de 14 caracteres.

## 2. Como ler as fichas

Cada ficha traz: o que entrega; documentação; endpoint de exemplo; autenticação, limite e preço; formato e campos; atualização; termos; resultado do teste. O uso no sistema está na classificação (seção 10).

Resultado do teste: **OK** (chamada real devolveu dado); **401** (o serviço existe e pede credencial); **captcha**; **bloqueado** (o site recusou a conexão do ambiente de teste); **NÃO VERIFICADO**. Os testes saíram de um servidor em nuvem, fora do Brasil; alguns sites de governo recusam esse tipo de origem. Onde aparece **cópia em cache**, a página não abriu no teste direto e foi lida em cópia armazenada pela ferramenta de busca, sem data garantida.

## 3. Grupo A — Brasil, fontes oficiais

**A1. Comex Stat (MDIC)** — estatística de importação e exportação por NCM, país, via, UF, unidade da Receita e mês. Não traz CNPJ.
- Documentação: https://api-comexstat.mdic.gov.br/docs
- Exemplo: `POST https://api-comexstat.mdic.gov.br/general` com corpo JSON `{flow:"import", monthDetail:true, period:{from:"2026-01",to:"2026-11"}, filters:[{filter:"ncm",values:["42029200"]},{filter:"country",values:["160"]}], details:["ncm","country","via","state"], metrics:["metricFOB","metricKG","metricStatistic","metricFreight","metricInsurance","metricCIF"]}`. Apoio: `GET /general/filters`, `/general/dates/updated`, `/tables/ncm/{ncm}`, `/tables/countries`, `/cities/filters`.
- Sem autenticação, gratuito. Limite de chamadas: NÃO VERIFICADO (nenhum cabeçalho de limite apareceu).
- JSON: `coNcm, year, monthNumber, country, via, state, metricFOB, metricFreight, metricInsurance, metricCIF, metricKG, metricStatistic`.
- Mensal. No teste, a base ia até novembro de 2026 e tinha sido atualizada em 04/12/2026.
- Termos: conteúdo sob Creative Commons BY-ND 3.0; a API existe para consumo por sistema.
- Teste: **OK**. Em outubro de 2026, mochilas (4202.92.00) da China por Santa Catarina, via marítima: FOB US$ 11,6 milhões, frete US$ 2,8 milhões, 3.622 toneladas, ou US$ 0,77 de frete por quilo.
- Arquivo bruto `https://balanca.economia.gov.br/balanca/bd/comexstat-bd/ncm/IMP_2026.csv`: falhou na verificação do certificado TLS. NÃO VERIFICADO.

**A2. NCM em JSON (Portal Único Siscomex)** — nomenclatura vigente.
- Documentação: https://docs.portalunico.siscomex.gov.br/api/clsf/
- Exemplo: `GET https://portalunico.siscomex.gov.br/classif/api/publico/nomenclatura/download/json?perfil=PUBLICO`
- Sem autenticação. JSON de 3,1 MB, 15.157 entradas: `Codigo, Descricao, Data_Inicio, Data_Fim, Tipo_Ato_Ini, Numero_Ato_Ini, Ano_Ato_Ini`; o cabeçalho informa o ato vigente (Resolução Gecex 948/2026).
- Atualizado a cada alteração; o arquivo se declara vigente na data da consulta. Dado público. Teste: **OK**.

**A3. Atributos por NCM (Portal Único)** — atributos exigidos na DUIMP e no Catálogo de Produtos.
- Documentação: https://docs.portalunico.siscomex.gov.br/api/cada/
- Exemplo: `GET https://portalunico.siscomex.gov.br/cadatributos/api/atributo-ncm/download/json?perfil=PUBLICO`
- Sem autenticação. ZIP de 0,5 MB com JSON de 14,7 MB, versão 372: `listaNcm` (10.529 NCM, cada uma com `codigo, modalidade, obrigatorio, multivalorado, dataInicioVigencia`) e `detalhesAtributos` (1.310 atributos com `nome, formaPreenchimento, dominio, objetivos, orgaos`).
- Arquivo gerado todo dia. O campo `orgaos` mostra o anuente ligado ao atributo (Inmetro, Anvisa), o que serve de alerta de licença. Teste: **OK**.

**A4. Tratamento administrativo (TA e LPCO)** — exigência de licença por NCM.
- Simulador público: https://portalunico.siscomex.gov.br/talpco/#/simular-ta?perfil=publico. A página carrega captcha.
- API: https://docs.portalunico.siscomex.gov.br/api/talp/, só autenticada. Um caminho público tentado devolveu 404.
- Teste: **captcha** na tela; API sem credencial NÃO VERIFICADO.

**A5. Tratamento tributário (TTCE)** — alíquotas, regimes e fundamentos legais por NCM, país e data.
- Documentação: https://docs.portalunico.siscomex.gov.br/api/ttce/. Existe consulta em lote por capítulo, com hash diário, pensada para montar base própria; a consulta individual está sendo descontinuada.
- Autenticação por certificado digital ou [chave de acesso](https://docs.portalunico.siscomex.gov.br/pages/chaves-acesso/) gerada por usuário habilitado. O serviço de tabelas (`/tabx/api/ext/tabela/REGIME_TRIBUTARIO`) devolveu 401 sem token.
- Limite por função em janelas de uma hora; a reincidência bloqueia por 6 e depois 24 horas ([regra](https://docs.portalunico.siscomex.gov.br/pages/limites-acesso/)). Gratuito.
- A lista de tributos já inclui CBS e IBS.
- Simuladores públicos: Portal Único e o antigo https://www4.receita.fazenda.gov.br/simulador/, ambos com captcha.
- Teste: **401** e **captcha**. Caminho exato da consulta em lote: NÃO VERIFICADO.

**A6. TEC em planilha (MDIC/Camex)** — alíquota do imposto de importação por NCM.
- Página: https://www.gov.br/mdic/pt-br/assuntos/camex/se-camex/strat/tarifas/vigentes
- Arquivo em 27/12/2026: `https://www.gov.br/mdic/pt-br/assuntos/camex/estrategia-comercial/arquivos-listas/10-12-2026-anexos-i-a-x-resolucao-gecex-272-21.xlsx`. O nome traz a data; o conector deve ler o link na página.
- Sem autenticação. XLSX de 1,4 MB: Anexo I (`NCM, DESCRIÇÃO, TEC (%)`, 15.562 linhas), Anexo II (alíquota brasileira diferente da TEC), desabastecimento, Letec, Lebit/BK e outros.
- Atualizado a cada resolução Gecex. Teste: **OK** (4202.92.00 = 35%; 9608.10.00 = 18%; 9617.00.10 = 18%; 6912.00.00 = 20%).

**A7. TIPI em planilha (Receita Federal)** — alíquota de IPI por NCM.
- Exemplo: `https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/legislacao/documentos-e-arquivos/tipi.xlsx/@@download/file` (há PDF e DOCX na mesma pasta).
- Sem autenticação. XLSX de 0,7 MB, aba única: `NCM, EX, DESCRIÇÃO, ALÍQUOTA (%)`. Atualização por decreto, sem calendário.
- Teste: **OK** (4202.92.00 = 6,5%; 9608.10.00 = 20%).

**A8. PTAX pela API Olinda (Banco Central)** — cotações de abertura, intermediárias e fechamento.
- Documentação: https://olinda.bcb.gov.br/olinda/servico/PTAX/versao/v1/aplicacao
- Exemplo: `GET https://olinda.bcb.gov.br/olinda/servico/PTAX/versao/v1/odata/CotacaoMoedaPeriodo(moeda=@moeda,dataInicial=@dataInicial,dataFinalCotacao=@dataFinalCotacao)?@moeda='USD'&@dataInicial='12-21-2026'&@dataFinalCotacao='12-24-2026'&$format=json`
- Sem autenticação; limite NÃO VERIFICADO. JSON OData: `cotacaoCompra, cotacaoVenda, paridadeCompra, paridadeVenda, dataHoraCotacao, tipoBoletim`.
- Atualizado nos dias úteis. Teste: **OK** para USD; **vazio para CNY**. O recurso `Moedas` lista dez moedas, sem CNY e sem INR.

**A9. Arquivo diário de fechamento (Banco Central)** — todas as moedas, inclusive yuan, rúpia e dólar de Hong Kong.
- Conjunto: https://dadosabertos.bcb.gov.br/dataset/taxas-de-cambio-todos-os-boletins-diarios
- Exemplo: `GET https://www4.bcb.gov.br/Download/fechamento/20261223.csv`
- Sem autenticação. CSV sem cabeçalho, ponto e vírgula, decimal com vírgula: data; código; tipo; símbolo; compra em R$; venda em R$; paridade de compra; paridade de venda.
- Diário, dias úteis. Teste: **OK** (23/12/2026: CNY 0,8436/0,8438; INR 0,06091/0,06093; USD 5,6562/5,6568).

**A10. Séries SGS (Banco Central)** — séries históricas. `GET https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados/ultimos/3?formato=json` devolve `data, valor`. Sem autenticação. Teste: **OK**.

**A11. Dados abertos do CNPJ (Receita Federal)** — cadastro completo de empresas, estabelecimentos e sócios.
- Portal: https://arquivos.receitafederal.gov.br/ (Nextcloud). Leiaute: https://www.gov.br/receitafederal/dados/cnpj-metadados.pdf
- Exemplo: `PROPFIND https://arquivos.receitafederal.gov.br/public.php/webdav/2026-12/`, com autenticação Basic usando como usuário o código público do compartilhamento e senha vazia.
- Gratuito. 37 arquivos ZIP por mês (Empresas, Estabelecimentos e Sócios em dez partes cada, Simples e tabelas de domínio), 7,9 GB na pasta de dezembro; CSV com ponto e vírgula.
- Mensal (pasta de dezembro gravada em 13/12/2026). O leiaute de sócios mudou em agosto de 2026, segundo o [projeto cnpj-sqlite](https://raw.githubusercontent.com/rictom/cnpj-sqlite/master/README.md).
- Teste: **OK** na listagem. Velocidade de download: NÃO VERIFICADO.

**A12. Habilitação para operar no comércio exterior** — situação por CNPJ.
- A página antiga (https://servicos.receita.fazenda.gov.br/servicos/radar/consultaSituacaoCpfCnpj.asp) avisa que a consulta passou em 31/08/2026 para https://portalunico.siscomex.gov.br/cint/#/habilitacao-situacao?perfil=publico.
- A aplicação nova carrega captcha (reCAPTCHA e hCaptcha). Não há API pública documentada. Teste: **captcha**.

**A13. Consulta de CNPJ por API** — cadastro, CNAE, sócios e situação. Todas em JSON, sem chave, e todas responderam **OK** com um CNPJ público de teste.
- BrasilAPI: `GET https://brasilapi.com.br/api/cnpj/v1/{cnpj}`; documentação em https://brasilapi.com.br/docs; limite NÃO VERIFICADO.
- Minha Receita: `GET https://minhareceita.org/{cnpj}`; a [documentação](https://docs.minhareceita.org/) declara que não há limite nem cadastro, e também que não há garantia de disponibilidade. Código aberto.
- CNPJ.ws: `GET https://publica.cnpj.ws/cnpj/{cnpj}`; [3 consultas por minuto](https://www.cnpj.ws/docs/api-publica/consultando-cnpj); traz inscrições estaduais.
- ReceitaWS (`https://receitaws.com.br/v1/cnpj/{cnpj}`), OpenCNPJ (`https://api.opencnpj.org/{cnpj}`) e CNPJá (`https://open.cnpja.com/office/{cnpj}`): limites NÃO VERIFICADOS.
- Origem: base mensal da Receita; CNPJ.ws e CNPJá mostraram atualização de dezembro de 2026.

**A14. Anatel, produtos homologados** — homologações com solicitante e fabricante.
- Portal: https://www.gov.br/anatel/pt-br/dados/dados-abertos
- Exemplo: `GET https://www.anatel.gov.br/dadosabertos/paineis_de_dados/certificacao_de_produtos/produtos_certificados.zip`
- Sem autenticação. ZIP de 6,8 MB com CSV de 49 MB em UTF-8, 161.590 linhas: `Data da Homologação; Número de Homologação; Nome do Solicitante; CNPJ do Solicitante; Situação do Requerimento; Nome do Fabricante; Modelo; Nome Comercial; Tipo do Produto; País do Fabricante`.
- Arquivo de 26/12/2026 (atualização diária). Dado aberto. Teste: **OK**.

**A15. Anvisa, produtos regularizados** — cosméticos, saneantes e produtos para saúde.
- Índice: https://dados.anvisa.gov.br/dados/ (cerca de 150 arquivos, com dicionários em PDF).
- Exemplos: `https://dados.anvisa.gov.br/dados/TA_PRODUTO_SAUDE_SITE.csv` (`NUMERO_REGISTRO_CADASTRO; NOME_COMERCIAL; CNPJ_DETENTOR_REGISTRO_CADASTRO; NOME_FABRICANTE; NOME_PAIS_FABRIC; VALIDADE_REGISTRO_CADASTRO`) e `https://dados.anvisa.gov.br/dados/CONSULTAS/PRODUTOS/TA_CONSULTA_COSMETICOS.CSV` (232 MB: `NU_PROCESSO; NO_PRODUTO; NU_CNPJ_EMPRESA; NO_RAZAO_SOCIAL_EMPRESA; DT_VENCIMENTO; ST_SITUACAO_PRODUTO`).
- Sem autenticação; CSV em Latin-1. Arquivos de 24 e 25/12/2026.
- Teste: **OK** nos arquivos. A API do site de consultas (`consultas.anvisa.gov.br/api`) devolveu 403: **bloqueado**.

**A16. Inmetro** — registro de objetos e produtos certificados.
- O relatório do [plano de dados abertos 2024–2026](https://www.gov.br/inmetro/pt-br/acesso-a-informacao/dados-abertos) lista seis bases, nenhuma de registro de objetos nem de certificados.
- As consultas (`registro.inmetro.gov.br/consulta`, Prodcert) recusaram a conexão. Teste: **NÃO VERIFICADO**. Não há API documentada.

**A17. ANTAQ, Estatístico Aquaviário** — atracações e cargas por porto. O servidor `web3.antaq.gov.br` não respondeu e as páginas do gov.br não listam os arquivos. Teste: **NÃO VERIFICADO**.

**A18. Programação de navios (portos e terminais)** — não há API oficial; são páginas.
- Santos: https://www.portodesantos.com.br/informacoes-operacionais/operacoes-portuarias/navegacao-e-movimento-de-navios/navios-esperados-carga/ — HTML com 12 tabelas por tipo de carga (`Navio, Bandeira, Chegada, Agência, Operação, Mercadoria, Peso, Viagem, DUV, Terminal, IMO`). Teste: **OK**.
- Paranaguá: https://www.appaweb.appa.pr.gov.br/appaweb/pesquisa.aspx?WCI=relLineUpRetroativo — HTML com atracados e programados (`Programação, DUV, Berço, Embarcação, IMO, Sentido, Agência, Operador, Mercadoria, Atracação, Chegada`). Teste: **OK**.
- Itapoá: https://www.portoitapoa.com/programacao-de-navios/ — a tabela (`Navio, Viagem, Armador, Serviço, Abertura do Gate, Deadline, ETA, ATA, ETB, ATB, ETS, ATS`) é preenchida por uma API do terminal que usa uma chave embutida na página. A chamada direta não foi feita por falta de autorização do terminal. **NÃO VERIFICADO**.
- Portonave: https://extranet.portonave.com.br/line-up/ — aplicação com captcha.
- Suape, BTP, Santos Brasil, DP World Santos, TCP e Tecon Rio Grande: endereços não localizados. **NÃO VERIFICADO**.
- Termos de uso dessas páginas: NÃO VERIFICADO.

**A19. Feriados nacionais e NCM (BrasilAPI)** — `GET https://brasilapi.com.br/api/feriados/v1/2027` devolve `date, name, type, weekday`; `GET https://brasilapi.com.br/api/ncm/v1/42029200` devolve a NCM com vigência. Sem chave. Só feriados nacionais. Teste: **OK**.

## 4. Grupo B — Registros de empresa no exterior

**B1. GSXT (China)** — registro oficial gratuito, sem API. `https://www.gsxt.gov.cn` devolveu 403: **bloqueado**. Acesso a partir do Brasil: NÃO VERIFICADO.

**B2. Qichacha (QCC), plataforma aberta** — registro, sócios, situação.
- Documentação: https://openapi.qcc.com/dataApi
- Exemplo (busca aproximada): `GET https://api.qichacha.com/FuzzySearch/GetList?key=...&searchKey=...`, com cabeçalhos `Token` (MD5 de chave, carimbo de tempo e segredo) e `Timespan`.
- Preço: 0,10 yuan por chamada; pacote de 10 mil chamadas por 1.000 yuans; 20 chamadas grátis. Só para empresa com verificação de identidade e revisão do caso de uso ([página da API](https://openapi.qcc.com/dataApi/886)).
- Campos: `Name, CreditCode, StartDate, OperName, Status, Address`. Teste: **NÃO VERIFICADO** (exige conta). Se empresa estrangeira consegue se cadastrar: NÃO VERIFICADO.

**B3. Tianyancha e QCC Global** — a plataforma aberta da Tianyancha devolveu erro 419; preços e cadastro: NÃO VERIFICADO. A versão internacional da QCC (https://www.qcckyc.com/) está no ar; preço: NÃO VERIFICADO.

**B4. Registro de empresas de Hong Kong** — dados básicos de empresas ativas.
- Portal: https://data.cr.gov.hk/
- Exemplo: `GET https://data.cr.gov.hk/cr/api/api/v1/api_builder/json/local/search?query[0][key1]=Comp_name&query[0][key2]=begins_with&query[0][key3]=NOME`
- Sem autenticação. JSON: `Brn, English_Company_Name, Chinese_Company_Name, Address_of_Registered_Office, Company_Type, Date_of_Incorporation`.
- Resposta em 3 a 8 segundos. Limite e termos: NÃO VERIFICADO. Teste: **OK** por nome e por número.

**B5. OpenCorporates** — a API pede token (**401**). Segundo a [tabela de preços](https://opencorporates.com/pricing/), o plano mais barato custa 2.250 libras por ano para 500 chamadas mensais; o acesso gratuito é só para uso de interesse público, por pedido.

**B6. GLEIF (código LEI), fonte acrescentada** — identificador global de pessoas jurídicas.
- Documentação: https://www.gleif.org/en/lei-data/gleif-api
- Exemplo: `GET https://api.gleif.org/api/v1/lei-records?filter[entity.legalName]=NOME&page[size]=1`
- Sem autenticação. JSON: `lei, entity.legalName, otherNames, legalAddress, status`. Base diária. Só cobre quem tem LEI (exportadores maiores). Teste: **OK**.

**B7. Índia: MCA, IEC e GSTIN**
- MCA: o site devolveu 403 (**bloqueado**). O portal de dados abertos tem API da base mestre de empresas: `GET https://api.data.gov.in/resource/4dbe5667-7b6b-41d7-82af-211562424d9a?api-key=CHAVE&format=json&limit=1` (catálogo em https://www.data.gov.in/apis). Chave gratuita por cadastro; 3.738.721 registros: `CIN, CompanyName, CompanyStatus, CompanyClass, PaidupCapital, CompanyRegistrationdate_date, Registered_Office_Address, CompanyStateCode, CompanyIndustrialClassification`. O único filtro exposto é o estado, sem busca por nome. Recurso atualizado em 13/10/2026. Teste: **OK** com a chave de amostra.
- IEC (DGFT): https://www.dgft.gov.in/CP/?opt=view-any-ice abre; a consulta pede o número do IEC, as três primeiras letras da empresa e captcha, segundo [guia de terceiro](https://cleartax.in/s/iec-code-verification-online), lido em cópia em cache. Não acha exportador por nome.
- GSTIN: https://services.gst.gov.in/services/searchtp abre. Captcha e API oficial: NÃO VERIFICADO.

## 5. Grupo C — Dados de comércio de outros países

**C1. ImportYeti (EUA)** — conhecimentos de embarque marítimo dos EUA, com fornecedor e comprador.
- Site gratuito. As páginas de empresa devolveram 403 com desafio do Cloudflare (**bloqueado** para script). O `robots.txt` veda `/search?q` e `/api/`.
- [Planos](https://www.importyeti.com/features/pricing/supply-chain): gratuito sem exportação; Pro a US$ 600 por usuário ao ano, com exportação de até 25 mil linhas; Enterprise a partir de US$ 1.000 por mês, com API e servidor MCP.
- Robôs de terceiros na Apify cobram de US$ 0,0008 a US$ 0,009 por registro. O que os termos do ImportYeti dizem sobre raspagem: NÃO VERIFICADO.

**C2. Manifestos dos EUA na origem** — a alfândega americana libera dados de manifesto marítimo com base na regra 19 CFR 103.31. Preço e forma de assinatura: NÃO VERIFICADO.

**C3. Alfândega da China** — `stats.customs.gov.cn` devolveu 412 (proteção contra robô). Consulta interativa, sem API conhecida. **NÃO VERIFICADO**.

**C4. UN Comtrade** — comércio declarado por país, parceiro e código HS.
- Limites: https://comtradewiki.azurewebsites.net/?p=78. Portal de chaves: https://comtradedeveloper.un.org/
- Exemplo sem chave: `GET https://comtradeapi.un.org/public/v1/preview/C/A/HS?reporterCode=156&period=2025&partnerCode=76&cmdCode=420292&flowCode=X`
- Sem chave: 500 registros por chamada e uma chamada por segundo. Chave gratuita: até 100 mil registros por chamada. Planos pagos acima disso. O endpoint `/data/v1/get` devolveu 401 sem chave.
- JSON: `reporterCode, partnerCode, cmdCode, flowCode, qty, netWgt, fobvalue, cifvalue, primaryValue`.
- Teste: **OK**. A China declarou em 2025 exportação de US$ 172,9 milhões e 24,5 mil toneladas do código 4202.92 para o Brasil.

**C5. Índia, exportação** — o TradeStat (https://tradestat.commerce.gov.in/eidb/commodity_wise_export) é formulário web, só com agregados e sem API. Dado por embarque não é público.

**C6. Outras** — a API WITS, do Banco Mundial, respondeu **OK** com agregados anuais; a API de comércio do Census dos EUA passou a exigir chave.

## 6. Grupo D — Logística

**D1. Portais de desenvolvedor dos armadores.** Fonte principal: [guia da Dockflow](https://dockflow.com/booking/guides/carrier-booking-channels/), atualizado em 15/12/2026, mais os testes de conexão.

| Armador | Portal | O que exige | Teste |
| --- | --- | --- | --- |
| Maersk | developer.maersk.com | Conta e aplicativo; aprovação ligada a código de cliente. Parte das APIs é paga ([FAQ](https://www.maersk.com/support/faqs/do-i-need-to-pay-to-use-your-api)) | `api.maersk.com`: 401 |
| MSC | developerportal.msc.com | Onboarding com acordo de compartilhamento de dados | Portal no ar |
| CMA CGM | api-portal.cma-cgm.com | Teste grátis de 30 dias nas APIs públicas; as privadas pedem contrato | `apis.cma-cgm.net`: 401 |
| Hapag-Lloyd | api-portal.hlag.com | Identificador e segredo de cliente; rastreio no padrão DCSA. Condições: NÃO VERIFICADO | `api.hlag.com`: 401 |
| COSCO | cop.lines.coscoshipping.com | Cadastro, assinatura do serviço e comissionamento | Portal no ar |
| OOCL | — | NÃO VERIFICADO (site bloqueou o acesso) | bloqueado |
| ONE | developers.one-line.com | Conta e aplicativo aprovados em cerca de dois dias úteis | Portal no ar |
| Evergreen | ShipmentLink | Pedido ao representante comercial e formulário | NÃO VERIFICADO |
| ZIM | api.zim.com | Rastreio e escalas; acesso NÃO VERIFICADO | bloqueado |
| HMM | apiportal.hmm21.com | Cadastro e pedido de uso; rastreio DCSA | Portal no ar |
| PIL | pilship.com | API pública: NÃO VERIFICADO | — |

Os caminhos exatos de cada API ficam atrás do login. O 401 confirma apenas o servidor.

**D2. Padrão DCSA Track & Trace** — a [página de versões](https://reference.dcsa.org/content/standards/releases/track-and-trace) lista a versão 3, sob licença Apache 2.0. O padrão descreve eventos de embarque, de transporte e de equipamento. Vale como modelo da tabela interna de eventos, mesmo sem ligar em nenhum armador.

**D3. Agregadores de rastreio**
- Terminal49: plano gratuito com até 10 contêineres ativos e criação de pedidos de rastreio pela API; leitura completa e webhooks em teste de 7 dias, depois pagamento por uso ([preços](https://terminal49.com/pricing); documentação em https://terminal49.com/docs/home). `api.terminal49.com/v2`: **401**. Cobertura de rotas para o Brasil: NÃO VERIFICADO.
- ShipsGo: 3 créditos grátis; 500 créditos por US$ 1.000; um crédito por embarque, mesmo com vários contêineres no mesmo conhecimento; há taxa única de API de valor não publicado ([preços](https://shipsgo.com/pricing)). `api.shipsgo.com/v2`: **401**.
- Vizion: teste com 10 contêineres; planos de US$ 75, US$ 175 e US$ 300 por mês, com 15, 40 e 60 contêineres ([preços](https://www.vizionapi.com/buy-now/pricing), cópia em cache; a página devolveu 404 no teste direto).
- SeaRates: planos web de US$ 29, US$ 99 e US$ 279 por mês; 5 embarques grátis por mês; API vendida à parte ([preços](https://www.searates.com/pricing/tracking-system), cópia em cache).
- JSONCargo: 99, 199 e 349 euros por mês para 1.000, 2.500 e 5.000 chamadas; sem plano gratuito ([preços](https://jsoncargo.com/pricing/), cópia em cache).
- Portcast e Kpler/MarineTraffic: preço não publicado. NÃO VERIFICADO.

**D4. AIS gratuito** — o [aisstream.io](https://aisstream.io/) informa que encerra o serviço em 31/12/2026. O [AISHub](https://www.aishub.net/) só dá API a quem contribui com estação receptora própria.

**D5. UN/LOCODE** — códigos de portos. Publicação oficial em https://unlocode.unece.org/publications/. Espelho em CSV: `https://raw.githubusercontent.com/datasets/un-locode/main/data/code-list.csv` (`Country, Location, Name, Subdivision, Function, Coordinates`). Duas edições por ano. A licença do dado é declarada incerta pelo mantenedor do espelho. Teste: **OK** (achou BRSSZ, BRPNG, BRIOA, BRNVT, CNYTN, INNSA).

**D6. Índices de frete**
- CCFI e SCFI (Bolsa de Xangai): `GET https://en.sse.net.cn/currentIndex?indexName=ccfi` devolve o índice composto e 12 rotas, entre elas América do Sul (1.244,24 em 25/12/2026). Com `indexName=scfi` vem só o composto (3.881,20); as rotas, inclusive Santos, vêm vazias sem login. Semanal. É o endpoint que a própria página usa, sem documentação nem termos publicados. Teste: **OK**.
- FBX (Freightos): 12 rotas, nenhuma da Ásia para a costa leste da América do Sul; ver é grátis com cadastro, exportar é pago ([página](https://www.freightos.com/enterprise/terminal/freightos-baltic-index-global-container-pricing-index/)).
- Drewry WCI: semanal, oito rotas leste–oeste; a página não cita API (cópia em cache, desatualizada). Rota para o Brasil: NÃO VERIFICADO.

**D7. Feriados da China e da Índia**
- China: `GET https://raw.githubusercontent.com/NateScarlet/holiday-cn/master/2027.json` devolve `name, date, isOffDay`, com os dias de folga e os de compensação, a partir do aviso oficial de novembro de 2026. Teste: **OK**.
- Nager.Date: `GET https://date.nager.at/api/v3/PublicHolidays/2027/CN` respondeu **OK**; para a Índia devolveu 204 (país não coberto).
- Índia: o calendário público do Google em ICS respondeu **OK**; o [Calendarific](https://calendarific.com/pricing) dá 500 chamadas grátis por mês, com chave e atribuição. Os feriados indianos variam por estado.

## 7. Grupo E — Marketplaces e diretórios

Nenhum tem API oficial aberta de busca de fornecedor para comprador. Programa de afiliados com API: NÃO VERIFICADO em todos. Os preços de raspagem são os anunciados na loja da Apify em 27/12/2026, por resultado, no plano gratuito.

| Site | API oficial | Termos sobre coleta automatizada | Raspagem por terceiros |
| --- | --- | --- | --- |
| Alibaba.com | Para vendedores e integradores. API de busca para comprador: NÃO VERIFICADO | A [cláusula 3.2](https://cdn.contract.alibaba.com/terms/b_platform_service_agreement/20260629111612931/20260629111612931.html?lng=en) proíbe recuperar conteúdo de forma sistemática, por robô ou à mão, para montar base, sem permissão escrita | US$ 0,0012 a US$ 0,005 |
| Made-in-China | Não localizada | O [acordo](https://www.made-in-china.com/help/terms/) proíbe copiar ou reproduzir informação sem consentimento escrito e coletar dados de outros usuários | US$ 0,0009 a US$ 0,012 |
| Global Sources | Não localizada | Os [termos](https://www.globalsources.com/STM/help-faq/en/terms-of-use/) só permitem baixar trechos não substanciais para uso interno (cópia em cache) | US$ 0,0019 por produto |
| 1688 | Plataforma aberta para empresa estrangeira: NÃO VERIFICADO | Termos: NÃO VERIFICADO. O `robots.txt` veda quase toda URL com parâmetro | US$ 0,001 por produto |
| IndiaMART | Só a API de leads, para vendedor pagante ([documentação](https://help.indiamart.com/knowledge-base/lms-crm-integration-v2)) | A [seção VI](https://m.indiamart.com/terms-of-use.html) proíbe coleta sistemática por robô para montar base (cópia em cache) | US$ 0,0015 a US$ 0,005 |
| TradeIndia | Não localizada | Termos: NÃO VERIFICADO. O `robots.txt` veda `/search/` | US$ 0,002 a US$ 0,004 |

Leitura para o projeto: coleta sistemática contraria os termos de pelo menos Alibaba e IndiaMART. O caminho seguro é busca manual, com o sistema guardando o endereço e os dados que o usuário escolher. Raspagem por terceiro só pontual e depois de decisão do dono.

## 8. Grupo F — Conformidade e risco

**F1. OFAC (EUA)** — lista SDN e lista consolidada.
- Documentação: https://ofac.treasury.gov/sanctions-list-service
- Exemplos: `GET https://sanctionslistservice.ofac.treas.gov/api/PublicationPreview/exports/SDN.CSV` e `.../CONS_PRIM.CSV`
- Sem autenticação. CSV sem cabeçalho (número, nome, tipo, programa, observações). Publicação de 17/12/2026. Teste: **OK**.

**F2. ONU** — `GET https://scsanctions.un.org/resources/xml/en/consolidated.xml`. XML com pessoas e entidades, gerado em 27/12/2026. Sem autenticação. Teste: **OK**.

**F3. União Europeia** — `GET https://webgate.ec.europa.eu/fsd/fsf/public/files/xmlFullSanctionsList_1_1/content?token=dG9rZW4tMjAxNw` (o token faz parte do link público). XML de 32,5 MB, gerado em 16/12/2026. Teste: **OK** (24 segundos).

**F4. Lista consolidada de triagem dos EUA** — reúne OFAC, Entity List e outras.
- Portal: https://developer.trade.gov/
- Exemplo: `GET https://data.trade.gov/downloadable_consolidated_screening_list/v1/consolidated.json`
- O arquivo não pede chave; a API de busca pede chave gratuita. JSON: `source, programs, name, alt_names`. Teste: **OK**.

**F5. OpenSanctions** — o índice de arquivos respondeu **OK**, e a API devolveu **401**. Uso comercial exige [licença](https://www.opensanctions.org/licensing/). As listas oficiais acima cobrem a necessidade.

**F6. Medidas de defesa comercial em vigor (MDIC)**
- Exemplo: `GET https://www.gov.br/mdic/pt-br/assuntos/comercio-exterior/defesa-comercial-e-interesse-publico/medidas-em-vigor/medidas-em-vigor`
- HTML com uma tabela de 97 linhas (`PRODUTO, MEDIDA, ORIGEM, PRAZO DE VIGÊNCIA`); cada produto tem página própria com NCM, países, direito aplicado e atos. Não há planilha. A pasta tem feed RSS.
- Teste: **OK** (a página de canetas esferográficas traz a NCM 9608.10.00).

**F7. INPI, marcas** — a Revista da Propriedade Industrial sai toda semana em XML: `GET https://revistas.inpi.gov.br/txt/RM2920.zip` (9,6 MB; índice em https://revistas.inpi.gov.br/rpi/). Teste: **OK**. A busca de marcas (https://busca.inpi.gov.br/pePI/) abre; regras de automação: NÃO VERIFICADO.

## 9. Grupo G — Câmbio e mercado

- **Frankfurter**: `GET https://api.frankfurter.dev/v1/latest?base=USD&symbols=CNY,BRL,INR` devolve `base, date, rates`. Sem chave; taxas de referência diárias; documentação em https://frankfurter.dev/. Teste: **OK** (24/12/2026: BRL 5,6492; CNY 6,6791; INR 92,89).
- **ExchangeRate-API, acesso aberto**: `GET https://open.er-api.com/v6/latest/USD`. Sem chave, diário; termos em https://www.exchangerate-api.com/docs/free. Teste: **OK**.
- **currency-api (jsDelivr)**: `GET https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/cny.json`. Sem chave, diário. Teste: **OK**.
- **Banco Central Europeu**: `GET https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml`. Teste: **OK**.
- **Paridade central do yuan (CFETS)**: `GET https://www.chinamoney.com.cn/r/cms/www/chinamoney/data/fx/ccpr.json`. Sem documentação. Teste: **OK**.
- **AwesomeAPI**: sem chave devolveu 429; a [documentação](https://docs.awesomeapi.com.br/api-de-moedas) oferece chave gratuita com até 100 mil requisições.
- **exchangerate.host**: redireciona para login; passou a exigir chave.

Para efeito fiscal vale a taxa do Banco Central (A8 e A9). As demais servem de referência e de reserva.

## 10. Classificação

| Fonte | Classe | Motivo |
| --- | --- | --- |
| Comex Stat API | Incorporar no MVP | Preço, frete e seguro médios por NCM e rota |
| NCM em JSON | Incorporar no MVP | Tabela-base de tudo |
| Atributos por NCM | Incorporar no MVP | Prepara o catálogo de produtos e acusa anuente |
| TEC em planilha | Incorporar no MVP | Alíquota de II para o custo |
| TIPI em planilha | Incorporar no MVP | Alíquota de IPI para o custo |
| PTAX Olinda | Incorporar no MVP | Dólar e euro oficiais |
| Fechamento diário do BC | Incorporar no MVP | Única fonte oficial de yuan e rúpia |
| Frankfurter e open.er-api | Incorporar no MVP | Câmbio de referência e reserva |
| Consulta de CNPJ (BrasilAPI, Minha Receita, CNPJ.ws) | Incorporar no MVP | Cadastro de concorrente, trading e despachante |
| Anatel homologados | Incorporar no MVP | Fabricante estrangeiro por CNPJ |
| Feriados (BrasilAPI, holiday-cn, Nager, calendário da Índia) | Incorporar no MVP | Prazo de produção e de embarque |
| UN/LOCODE | Incorporar no MVP | Padroniza porto de origem e destino |
| Sanções (OFAC, ONU, UE, lista dos EUA) | Incorporar no MVP | Triagem de fornecedor antes do pagamento |
| Medidas antidumping | Incorporar no MVP | Risco direto em itens de brinde |
| UN Comtrade | Incorporar no MVP | Preço de exportação declarado na origem |
| Registro de Hong Kong | Incorporar no MVP | Valida trading de Hong Kong |
| GLEIF | Incorporar no MVP | Identidade de exportador maior, de graça |
| CCFI e SCFI composto | Incorporar no MVP | Tendência de frete para a América do Sul |
| Padrão DCSA | Incorporar no MVP | Modelo da tabela de eventos |
| Anvisa produtos | Incorporar depois | Só para brinde com cosmético ou produto de saúde |
| Dados abertos do CNPJ | Incorporar depois | 7,9 GB por mês; as APIs bastam no começo |
| TTCE e TA por API | Incorporar depois | Depende de certificado e habilitação |
| Séries SGS | Incorporar depois | Histórico; não é necessário no início |
| Santos e Paranaguá | Incorporar depois | Úteis quando houver embarque |
| Terminal49, ShipsGo, Vizion | Incorporar depois | Testar com o primeiro contêiner real |
| Portais Maersk, CMA CGM e Hapag-Lloyd | Incorporar depois | Pedem vínculo de cliente |
| MSC, COSCO, ONE, Evergreen, ZIM, HMM, OOCL e PIL | Incorporar depois | Aprovação caso a caso |
| Qichacha e QCC Global | Incorporar depois | Barato, mas o cadastro pede verificação |
| Base de empresas da Índia | Incorporar depois | Sem busca por nome; exige carga em massa |
| INPI (revista em XML) | Incorporar depois | Vigiar marca própria |
| ANTAQ | Incorporar depois | Estatística, não operação; acesso não confirmado |
| AwesomeAPI, BCE, currency-api e paridade CFETS | Incorporar depois | Redundantes |
| Calendarific | Incorporar depois | Só se o calendário da Índia falhar |
| Habilitação no comércio exterior | Só consulta manual com link | Captcha |
| Simuladores da Receita e do Portal Único | Só consulta manual com link | Captcha |
| Inmetro | Só consulta manual com link | Sem base aberta |
| Itapoá e Portonave | Só consulta manual com link | Chave do terminal ou captcha |
| Suape e demais terminais | Só consulta manual com link | Endereço da programação não confirmado |
| GSXT, Tianyancha e alfândega da China | Só consulta manual com link | Bloqueio e captcha |
| IEC, GSTIN, MCA e TradeStat | Só consulta manual com link | Captcha ou formulário |
| ImportYeti | Só consulta manual com link | Grátis na tela; API só no plano caro |
| Alibaba, Made-in-China, Global Sources, 1688, IndiaMART e TradeIndia | Só consulta manual com link | Sem API de comprador; termos restringem coleta |
| FBX e Drewry WCI | Só consulta manual com link | Sem rota para o Brasil e sem API gratuita |
| SeaRates | Só consulta manual com link | 5 rastreios grátis por mês na tela |
| aisstream.io | Descartar | Encerra em 31/12/2026 |
| AISHub | Descartar | Exige estação receptora própria |
| OpenCorporates | Descartar | 2.250 libras por ano no plano mínimo |
| OpenSanctions | Descartar | Uso comercial pede licença |
| Manifestos dos EUA na origem | Descartar | Dado bruto; as plataformas já o entregam tratado |
| JSONCargo, Portcast e Kpler | Descartar | Pagos e sem ganho sobre as opções acima |
| exchangerate.host, WITS e Census | Descartar | Exigem chave ou repetem outras fontes |
| ReceitaWS, OpenCNPJ e CNPJá | Descartar | Redundantes com as três APIs escolhidas |

## 11. Conectores do MVP

| Conector | Fonte | Sincronização | Tabela de destino |
| --- | --- | --- | --- |
| `sync_comexstat` | A1 | Diária em `/general/dates/updated`; carga quando o mês mudar | `comexstat_importacao` |
| `sync_ncm` | A2 | Semanal | `ncm` |
| `sync_ncm_atributos` | A3 | Semanal | `ncm_atributo`, `atributo` |
| `sync_tec` | A6 | Semanal, relendo o link da página | `ncm_aliquota_ii` |
| `sync_tipi` | A7 | Mensal | `ncm_aliquota_ipi` |
| `sync_ptax` | A8 | Dias úteis, depois do fechamento | `cambio_oficial` |
| `sync_bcb_fechamento` | A9 | Dias úteis, com nova tentativa à noite | `cambio_oficial` |
| `sync_cambio_referencia` | Frankfurter; reserva open.er-api | Diária | `cambio_referencia` |
| `lookup_cnpj` | A13 | Sob demanda, com cache de 30 dias | `empresa_br`, `empresa_br_socio` |
| `sync_anatel` | A14 | Semanal | `anatel_homologacao` |
| `sync_feriados` | A19 e D7 | Mensal | `feriado` |
| `sync_unlocode` | D5 | Semestral | `porto` |
| `sync_sancoes` | F1 a F4 | Diária | `sancao_entidade`, `sancao_nome` |
| `sync_defesa_comercial` | F6 | Semanal | `medida_defesa`, `medida_defesa_ncm` |
| `sync_comtrade` | C4 | Mensal | `comtrade_fluxo` |
| `lookup_hk_empresa` | B4 | Sob demanda | `empresa_exterior` |
| `lookup_lei` | B6 | Sob demanda | `empresa_exterior` |
| `sync_indice_frete` | D6 | Semanal, aos sábados | `indice_frete` |
| `modelo_evento_dcsa` | D2 | Não sincroniza; define o esquema | `embarque_evento` |

## 12. Notas para a arquitetura

- Arquivos grandes (Anatel, União Europeia e, depois, Anvisa e CNPJ) rodam melhor em tarefa agendada do GitHub Actions gravando no Supabase. Edge Functions ficam com as chamadas pequenas em JSON.
- Cada execução deve gravar origem, data, hash do arquivo e total de linhas, para saber quando a fonte mudou ou falhou.
- As fontes com captcha não devem ser contornadas; entram como link com campo para o resultado.
- Endpoints sem documentação (CCFI, CFETS) pedem frequência baixa e tolerância a quebra.
- Chaves (Comtrade, data.gov.in, rastreio) ficam nos segredos do Supabase e do GitHub, fora do repositório.
- A chave de acesso do Portal Único só existirá depois da habilitação da empresa ou por meio da trading.

## 13. O que ficou NÃO VERIFICADO

1. Limite de chamadas do Comex Stat, da API Olinda, da BrasilAPI, da ReceitaWS, do OpenCNPJ, do CNPJá e do registro de Hong Kong.
2. Arquivo bruto do Comex Stat (falha de certificado TLS no ambiente de teste).
3. Caminho exato da consulta em lote do TTCE e qualquer chamada autenticada do Portal Único.
4. Consultas do Inmetro e Estatístico Aquaviário da ANTAQ (servidores não responderam).
5. API de programação de navios de Itapoá (a chamada usaria a chave do terminal sem autorização); páginas de Suape, BTP, Santos Brasil, DP World, TCP e Tecon Rio Grande; termos de uso das páginas de Santos e Paranaguá.
6. Velocidade de download dos dados abertos do CNPJ.
7. GSXT, alfândega da China e MCA a partir do Brasil (bloquearam o ambiente de teste).
8. Preço e cadastro de estrangeiro na Qichacha, na Tianyancha e na QCC Global.
9. Captcha e API oficial do GSTIN; consulta de IEC descrita só por terceiro.
10. Termos do ImportYeti, do 1688 e do TradeIndia sobre raspagem; existência de API de comprador no Alibaba, de plataforma aberta do 1688 para estrangeiro e de programa de afiliados com API em qualquer marketplace.
11. Preço dos manifestos americanos na origem.
12. Condições de acesso de Hapag-Lloyd, OOCL, Evergreen, ZIM e PIL; caminhos das APIs de todos os armadores.
13. Cobertura do Terminal49 para o Brasil; taxa de API do ShipsGo; preços de Portcast e Kpler/MarineTraffic.
14. Rota do Drewry WCI para o Brasil; termos de uso do endpoint da Bolsa de Xangai e da paridade CFETS.
15. Regras de automação da busca de marcas do INPI.
16. Vigência atual do que foi lido em cópia em cache: preços de Vizion, SeaRates e JSONCargo, termos de Global Sources e IndiaMART, guia do IEC e página do Drewry.
