# F30 — Carga real e primeira importação assistida

Objetivo: o sistema sai do desenvolvimento com os dados já levantados no estudo e com um processo piloto conferido pelo dono. Precisa existir antes: produção no ar, com a lista da E490 cumprida, e homologação disponível (E482). No fim da fase estão prontos: a empresa, as habilitações e os parceiros reais; os seis importadores nacionais com CNPJs, os exportadores apurados e as evidências de fábrica ou trading; a lista de 100 fábricas de mochila; os produtos piloto com o preço pago hoje; as fontes abertas rodando; a fonte paga escolhida pelo dono ligada e os embarques da XBZ importados; a comparação real de mochila escolar em três cenários; o piloto conduzido com o dono; o time treinado; e o aceite com o plano de evolução. Regras da fase: toda carga real fica em arquivo versionado em `supabase/seeds/reais/` (pasta que não entra em `sql_paths` de `supabase/config.toml`, para o banco local não receber dado real no `supabase db reset`), é aplicada primeiro em homologação e depois em produção pelo fluxo da E484, com `tipo = carga`, disparado pelo dono; as cargas rodam sem sessão de usuário, então toda linha de tabela com `tenant_id` recebe, de forma explícita, a empresa criada na E490, porque o gatilho de preenchimento não tem usuário para consultar; o que o estudo marca como NÃO VERIFICADO entra como indefinido ou "a conferir", nunca como fato; nenhum dado fictício entra em produção. Para conferir a fase inteira: `docs/operacao/aceite.md` tem todos os critérios com evidência e a aprovação do dono.

Contrato desta fase: `HISTORICO.md` (seções "Mapa" e "Sites de fornecedores e busca de fábricas"), `dados/fabricas_mochila_made_in_china.csv`, `plano/contrato/dados_03_empresas_parceiros_produtos.md`, `plano/contrato/dados_04_inteligencia.md`, `plano/contrato/dados_05_sourcing.md`, `plano/contrato/dados_09_financeiro_custos.md`, `plano/contrato/motor_de_custo.md`, `plano/contrato/integracoes.md`, `plano/05_MANUAL_DA_IMPORTACAO.md`, `plano/00_VISAO_E_ARQUITETURA.md` (seção 8, decisões D-11 e D-12), `pesquisa/01_logcomex_e_52wmb.md`, `pesquisa/01b_logcomex_api_referencia.md`, `pesquisa/05_portos_estados_incentivos.md` e `pesquisa/07_fontes_gratuitas_e_apis.md`.

### E491 — Carregar a empresa, as habilitações e os parceiros reais
- **Fase:** F30 · **Tipo:** dados
- **Depende de:** E018, E033, E061, E062, E063, E064, E065, E067, E241, E442, E443, E484, E490
- **Contrato:** tabelas `empresa`, `empresa_habilitacao`, `parceiro`, `parceiro_contato`, `parceiro_tabela_preco` e `trading_contrato` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); tabela `configuracao_sistema` (`plano/contrato/dados_01_base_e_transversais.md`); grupos G03, G04 e G05 (`plano/contrato/permissoes.md`)
- **Arquivos:** `scripts/gerar-carga-real.ts`, `supabase/seeds/reais/empresa.modelo.json`, `supabase/seeds/reais/empresa.json`, `supabase/seeds/reais/01_empresa.sql`, `supabase/tests/carga_real_empresa.test.sql`

**O que fazer**
1. Crie `supabase/seeds/reais/empresa.modelo.json`, sem dados, com as chaves: `grupo`; `empresas` (colunas de `empresa`); `habilitacoes` (colunas de `empresa_habilitacao`); `parceiros` (colunas de `parceiro`); `tabelas_preco`; `contratos_trading`; `parametros` (`estado_sede`, `moeda_padrao`, `alcada_pagamento_usd`, `recebimento_modo`, `empresa_padrao_rotinas`); e `esperado`, com a contagem de cada lista.
2. Peça ao dono os dados e preencha `empresa.json`. De onde sai cada linha: empresa (razão social, CNPJ, inscrição estadual, regime tributário, endereço) do cartão do CNPJ e do contador; `finance_empresa_id` do cadastro de empresas do Finance, informado pelo dono; habilitações, do que a empresa tem hoje; parceiros, dos prestadores já contratados ou escolhidos.
3. Para cada CNPJ (empresa e parceiros nacionais), rode `fonte-cnpj` (E241) e compare razão social, situação e endereço com o que foi informado. Divergência vai para o dono antes da carga.
4. Habilitações: uma linha por tipo que importa para a operação: `radar`, `certificado_digital`, `procuracao_despachante`, `vinculo_adquirente` (se houver trading) e os cadastros em órgãos (`anatel_cadastro`, `inmetro_registro`, `ibama_ctf`, `anvisa_afe`). O que a empresa não tem entra com `situacao = 'nao_possui'`, para o guia e os alertas saberem.
5. Radar: grave `empresa.radar_modalidade`, `radar_limite_usd` e `radar_valido_ate` com o que a Receita deferiu. Sem habilitação, `radar_modalidade = 'nao_habilitada'` e a linha de habilitação fica `nao_possui` ou `em_andamento`.
6. Crie `scripts/gerar-carga-real.ts` com o subcomando `empresa`, que lê o JSON, valida (CNPJ com dígito certo, domínios, datas) e grava `01_empresa.sql`, idempotente: a linha de `empresa`, ligada por `empresa_tenant_id` à empresa que a E490 criou em `tenants` (achada pelo CNPJ), depois `empresa_habilitacao`, `parceiro`, `parceiro_tabela_preco`, `trading_contrato` e as chaves de `configuracao_sistema`. Outra empresa do grupo que também vá importar ganha aqui a sua linha em `tenants` e em `empresa`.
7. Crie o teste pgTAP, que aplica o arquivo duas vezes dentro da transação e confere as contagens de `esperado` e nenhuma linha duplicada.
8. Abra a PR. O dono dispara a carga em homologação e, conferida, em produção.

**Detalhes que não podem faltar**
- Aprovação do dono: é dado real aplicado em produção. A PR fica aberta; o executor não dispara a carga.
- Contagem esperada: a declarada em `esperado`, no próprio arquivo, pelo que o dono informou. No mínimo, 1 empresa e a linha de habilitação `radar`.
- Contatos de pessoas (`parceiro_contato`) não vão para o arquivo versionado: o time digita na tela `/cadastros/parceiros` depois da carga.
- Não invente parceiro. Se ainda não há despachante, agente de carga, banco ou corretora contratados, a lista fica vazia e o passo 3 do guia da primeira importação continua pendente.
- Trading: só entra `trading_contrato` com contrato de verdade. Taxa, base, mínimo e repasse do benefício vêm do contrato; sem contrato, nada é gravado.
- Idempotência: empresa pela coluna `cnpj`; parceiro pelo `documento`; habilitação por empresa, tipo e número; parâmetro pela chave.
- A habilitação limitada tem faixas de US$ 50 mil e de US$ 150 mil por período de seis meses (`plano/00_VISAO_E_ARQUITETURA.md`, seção 9): o limite gravado é o que consta no deferimento, não o da faixa presumida.
- `alcada_pagamento_usd` entra como 0: segunda aprovação de diretor em todo pagamento ao exterior (decisão D-14). Vazio desligaria a segunda aprovação: o gerador recusa vazio. `recebimento_modo` entra como `comex` (D-07). `empresa_padrao_rotinas` é o `id` da matriz importadora, confirmada pelo dono: é em nome dela que as rotinas gravam.
- Dado bancário de fornecedor ou de parceiro nunca entra em arquivo de carga: só por `propor_dado_bancario`, na tela, com verificação por outra pessoa.
- `estado_sede` governa o cenário de referência do comparador (E497): confirme com o dono.

**Pronto quando**
- [ ] `empresa.json` está preenchido com dados conferidos pelo dono e com `esperado`
- [ ] Cada CNPJ passou pela consulta de CNPJ e as divergências foram resolvidas
- [ ] `01_empresa.sql` é gerado pelo script e aplicar duas vezes não duplica
- [ ] O teste pgTAP passa
- [ ] Em homologação e em produção, as contagens batem com `esperado`
- [ ] As telas `/cadastros/empresas` e `/cadastros/parceiros` mostram os dados

**Como verificar**
`npm run teste:banco` mostra `carga_real_empresa.test.sql` verde. Em produção, por leitura: `select (select count(*) from empresa) as empresas, (select count(*) from empresa_habilitacao) as habilitacoes, (select count(*) from parceiro) as parceiros;` devolve os números de `esperado`. `select valor from configuracao_sistema where chave = 'estado_sede';` devolve a sigla confirmada pelo dono, e a mesma consulta com `alcada_pagamento_usd` devolve `0`.

**Não fazer**
- Não convidar usuários aqui (E499).
- Não ler o banco do Finance nem de outro sistema para buscar dado.
- Não gravar parceiro, contrato ou habilitação presumidos.

### E492 — Carregar os seis importadores nacionais, seus CNPJs e os exportadores já apurados no estudo
- **Fase:** F30 · **Tipo:** dados
- **Depende de:** E071, E095, E096, E097, E098, E102, E105, E188, E189, E250, E261, E262, E266, E377, E484, E490, E491
- **Contrato:** `HISTORICO.md`, seção "Mapa: fornecedor nacional, CNPJ e fornecedor estrangeiro"; tabelas `importador_nacional`, `importador_cnpj`, `importador_alias`, `fornecedor_alias`, `fornecedor_classe_evidencia`, `monitoramento` e `monitoramento_achado` (`plano/contrato/dados_04_inteligencia.md`); tabela `fornecedor_exterior` (`plano/contrato/dados_05_sourcing.md`); funções `recalcular_classe_fornecedor` e `consolidar_relacoes_comerciais`
- **Arquivos:** `scripts/gerar-carga-real.ts` (subcomando `inteligencia`), `supabase/seeds/reais/inteligencia.json`, `supabase/seeds/reais/02_inteligencia.sql`, `dados/estudo_embarques_conhecidos.csv`, `supabase/tests/carga_real_inteligencia.test.sql`

**O que fazer**
1. Monte `inteligencia.json` só com o que está na seção "Mapa" do `HISTORICO.md`. Cada linha leva o campo `origem`, com a frase do histórico de onde saiu.
2. `importador_nacional`, 6 linhas, com `papel = 'fornecedor_atual'` e `monitorado = true`: XBZ Brindes (Liu Jiapei Presentes Ltda), Asia Import (Asia Import Comércio de Brindes Ltda), Stricker Brindes (Paul Stricker Comércio de Mercadorias em Geral S.A.), 88 Brindes (88 Brindes Ltda.), Artfacas (Clemir João Schein Ltda) e HWJ Bolsas (H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda).
3. `importador_cnpj`, 12 linhas, CNPJ com 14 caracteres sem pontuação: XBZ `01863445000168` (matriz, São Paulo) e `01863445000249` (filial); Asia Import `01048463000196` (matriz, Joinville/SC) e `01048463000358` (filial em SP); Stricker `15376517000157` (SP) e `15376517000238` (MG); 88 Brindes `31962409000112` (matriz, Goiânia/GO, aberta em 07/11/2018) e `31962409000201` (filial); Artfacas `36853125000101`; HWJ `07842318000169` (matriz, São Paulo, aberta em 24/01/2006), `07842318000240` (filial, Itajaí/SC, aberta em 22/02/2022) e `07842318000320` (filial, São Paulo, aberta em 03/06/2025).
4. `importador_alias`: a razão social de cada um e, na XBZ, também a fantasia "X.B.Z Presentes", com `confirmado = true`. As fontes buscam por razão social.
5. `fornecedor_exterior`, 14 linhas, com `origem = 'inteligencia_embarques'` (a Dongguan Chuangyizhe com `origem = 'anatel'`), `status = 'prospecto'` e o país: os 13 exportadores da tabela "Exportadores: fábrica ou trading" e a Shenzhen Harvest Kang Technology, fabricante declarado em um embarque da Fengnian Lixin. Um `fornecedor_alias` confirmado por nome; na Yiwu Higift, também o nome em chinês.
6. `fornecedor_classe_evidencia`: as evidências da tabela de "Detalhes", com `fonte_url` do histórico, `observado_em = 2026-12-27` e `automatica = false`. Depois rode `recalcular_classe_fornecedor` para cada fornecedor. Não grave `classe` à mão.
7. `monitoramento`: um por importador, tipo `importador`, ativo, sem fonte ligada (a E496 liga). `monitoramento_achado`: um por par importador e exportador conhecido, 13 linhas, tipo `fornecedor_novo`, com a fonte, os números e a data em `dados`.
8. Embarques conhecidos linha a linha (`dados/estudo_embarques_conhecidos.csv`, layout genérico, 2 linhas): HWJ, de Xiamen Real Supply Chain Management Co., Ltd., em 21/07/2018, porto de Ningbo, 18.720 kg, 506 caixas de bolsas, mochilas e carteiras de PVC, fonte 52wmb; Stricker, de Pacific Trade Group Ltd, em 28/08/2022, de Ningbo para Santos, fonte Trademo. Importe pela tela `/inteligencia/importar`, em dois envios, mapeando as colunas na tela: a linha da HWJ com a fonte `wmb52`; a da Stricker com a fonte `trademo`, se a tela aceitar fonte de API em importação de arquivo, ou com `arquivo_generico`, anotando a origem no achado. Depois rode a consolidação.
9. Gere `02_inteligencia.sql` com o subcomando `inteligencia`, crie o teste pgTAP com as contagens e abra a PR.

**Detalhes que não podem faltar**
- Evidências por exportador (`tipo` → `aponta_para`):
  - Dongguan Chuangyizhe Technology Co., Ltd. (XBZ; China): `anatel_fabricante` → `fabrica`. Descrição: fabricante em 6 homologações da Liu Jiapei de dezembro de 2026 (133602618100, 133212618100, 133222618100, 133202618100, 125332618100, 123282618100) e em 7 da Brilhantina Comércio Importação e Exportação Ltda.
  - Fengnian Lixin Industrial Co Ltd (XBZ; Hong Kong): `fabricante_declarado_no_embarque` → `trading` (fabricante declarado: Shenzhen Harvest Kang Technology); `registro_empresarial` → `neutro` (Hong Kong, desde 2014, registro 2125091).
  - Shenzhen Harvest Kang Technology (China): `fabricante_declarado_no_embarque` → `fabrica`. Vínculo de grupo com a Fengnian: NÃO VERIFICADO; `grupo_id` nulo.
  - Lishui Qingtian Action Import & Export Co Ltd (XBZ; China): `nome_razao_social` → `trading`; `variedade_de_ncm` → `trading` (garrafas térmicas, guarda-chuvas, bolsas de ferramentas; sete compradores brasileiros).
  - Zhejiang Paiqile Imp and Exp Co Ltd (XBZ; China, Yiwu): `nome_razao_social` → `trading` (um diretório a lista como agente de carga; 971 embarques para 16 compradores).
  - Yiwu Higift Import and Export Co Ltd (XBZ; China, Yiwu): `registro_empresarial` → `trading` (ramo registrado: atacado; código 91330782MA2E5RDD3G; fundada em 10/12/2018; capital de 1 milhão de yuans); `nome_razao_social` → `trading`.
  - Remo Sports (Stricker; Paquistão): `site_proprio` → `fabrica` (site do grupo e diretório HKTDC).
  - Pacific Trade Group Ltd (Stricker; Hong Kong): `endereco` → `trading` (escritório no Kinwick Centre, Central).
  - Hebei Beautex Trading Co Ltd (Stricker; China, Shijiazhuang): `nome_razao_social` → `trading`.
  - Sem classificação no histórico, entram sem evidência com peso e ficam `indefinido`: Fujian Intercontinental Industries (Stricker; sem dado algum; país inferido do nome, a conferir), Xiamen Real Supply Chain Management Co., Ltd. (HWJ), Baitaixing Supply Chain Co. Ltd. (XBZ; Hong Kong), Yiwu City Defa Trading Co. Ltd. (XBZ) e Yiwu Overflow Import and Export Co Ltd (XBZ). Para estes, a observação do histórico vai em `observacao_md`.
- Pesos: os padrões por tipo definidos na E189. Não ajuste peso para chegar a uma classe. Na PR, ponha lado a lado a classificação do histórico e a classe calculada. "Indício de trading, não confirmado" não pode sair como `trading_confirmada`; se sair, relate e não force.
- Pares que só têm contagem agregada (exemplo: 52wmb, Yiwu Higift com 1.242 transações e 74,73% da XBZ até 01/11/2025) não viram linhas de `embarque_registro`: não se inventa embarque. Ficam como achado, com os números em `dados`, e só aparecem em `relacao_comercial` depois da E496.
- Asia Import, 88 Brindes e Artfacas entram sem exportador. O que o estudo achou vai em `observacao_md` (exemplo: Asia Import, 608 embarques em 2024 e 2025, nomes fechados nas páginas gratuitas).
- NÃO VERIFICADO no histórico e, por isso, fora da carga: outros CNPJs ligados à XBZ; quem fornece hoje para a HWJ; site e contato da Dongguan Chuangyizhe. `grupo_economico` e `singu_fornecedor_id` ficam nulos.
- O tipo (`matriz` ou `filial`) de Stricker e Artfacas não está escrito no histórico: grave o que a consulta de CNPJ devolver na E495; até lá, `matriz` para a ordem 0001 e `filial` para as demais, com `vinculo_evidencia = 'a conferir'`.
- Não corrija os cadastros errados do Supply e do Gifts citados no histórico: são de outros sistemas.
- Aprovação do dono: carga real em produção. A PR fica aberta.

**Pronto quando**
- [ ] `inteligencia.json` tem só linhas com `origem` no `HISTORICO.md`
- [ ] Contagens: 6 importadores, 12 CNPJs, 7 apelidos de importador, 14 fornecedores, 15 apelidos de fornecedor, 12 evidências, 6 monitoramentos, 13 achados
- [ ] Os 2 embarques conhecidos entraram pela importação de arquivo e geraram 2 linhas em `relacao_comercial`
- [ ] Os cinco fornecedores sem classificação estão `indefinido`
- [ ] A PR mostra a tabela "histórico contra classe calculada"
- [ ] Aplicar a carga duas vezes não duplica

**Como verificar**
`npm run teste:banco` mostra `carga_real_inteligencia.test.sql` verde. Depois da carga: `select count(*) from importador_cnpj;` devolve 12; `select classe, count(*) from fornecedor_exterior group by 1 order by 1;` mostra 5 ou mais em `indefinido` e nenhuma classe gravada sem evidência; `select count(*) from monitoramento_achado where tipo = 'fornecedor_novo';` devolve 13. Na tela `/inteligencia/importadores`, os seis aparecem; no perfil da HWJ, a Xiamen Real aparece com 1 embarque.

**Não fazer**
- Não digitar nada direto em `embarque_registro` nem em `relacao_comercial`.
- Não carregar homologações da Anatel à mão: elas vêm do conector, na E495.
- Não acrescentar importador ou exportador que não esteja na seção "Mapa".

### E493 — Carregar a lista de 100 fábricas auditadas de mochila do repositório
- **Fase:** F30 · **Tipo:** dados
- **Depende de:** E035, E080, E190, E404, E484, E490
- **Contrato:** tabelas `lista_sourcing` e `lista_sourcing_item` (`plano/contrato/dados_05_sourcing.md`); `dados/fabricas_mochila_made_in_china.csv`; `HISTORICO.md`, seção "Lista de 100 fábricas auditadas de mochila"; telas `/fornecedores/listas` e `/fornecedores/listas/:id`
- **Arquivos:** `scripts/gerar-carga-real.ts` (subcomando `lista`), `supabase/seeds/reais/03_lista_fabricas_mochila.sql`, `supabase/tests/carga_real_lista.test.sql`

**O que fazer**
1. Acrescente a `scripts/gerar-carga-real.ts` o subcomando `lista`, que lê `dados/fabricas_mochila_made_in_china.csv` (UTF-8, vírgula, 100 linhas) e grava `03_lista_fabricas_mochila.sql`, idempotente pelo nome da lista e pela posição.
2. Uma linha em `lista_sourcing`: `nome` "Fábricas auditadas de mochila — Made-in-China — 27/12/2026"; `produto_buscado` "backpack"; `plataforma` `made_in_china`; `url_busca` `https://www.made-in-china.com/factory/ldfsearch_backpack_1.html`; `coletada_em` 2026-12-27; `total_na_fonte` 252; `total_coletado` 100; `criterios_md` com o método (aba Audited Factory, categoria Bags, Cases & Boxes, ordem de relevância do site, as 100 primeiras, 20 por página); `limites_md` com os limites de "Detalhes".
3. O arquivo de origem não cabe em carga SQL: `lista_sourcing.anexo_id` fica nulo na carga, e `criterios_md` cita o caminho `dados/fabricas_mochila_made_in_china.csv` e o hash SHA-256 do arquivo, calculado pelo script. Depois da carga, se a tela `/fornecedores/listas/:id` tiver a ação de anexar, o administrador anexa o CSV.
4. 100 linhas em `lista_sourcing_item`, coluna do CSV para coluna da tabela: "Ordem no site" → `posicao`; "Fábrica" → `nome_bruto`; "Menor preço visto (US$)" → `menor_preco_usd`; "Menor pedido mínimo" → `menor_moq`; "Funcionários" → `funcionarios`; "Área da fábrica (m²)" → `area_m2`; "Anos no site" → `anos_plataforma`; "Auditoria feita por" → `auditora` (escreva "Bureau Veritas" onde o CSV traz "BV"); "Resposta média (h)" → `tempo_resposta_h`; "Loja no Made-in-China" → `url_perfil`.
5. `exemplos`: dois objetos por linha, com `produto`, `preco_min`, `preco_max`, `moq` e `moq_unidade`, lidos de "Exemplo 1" e "Exemplo 2". Preço "7.89-8.92" vira mínimo e máximo; preço único vira os dois iguais. No exemplo de menor preço, grave `tipo` com o valor de "Tipo do exemplo mais barato".
6. `tem_trading_no_nome`: verdadeiro quando o nome contém, sem diferenciar maiúsculas, `trade`, `trading`, `import and export`, `import & export` ou `imp&exp`.
7. `selos`: o CSV traz só a quantidade de selos verificados. Grave um elemento de texto, no formato "N selos verificados"; em branco no CSV, lista vazia.
8. Todos os itens nascem com `status = 'novo'`. Crie o teste pgTAP com as contagens de "Pronto quando" e abra a PR.

**Detalhes que não podem faltar**
- Limites que vão em `limites_md`, tirados do histórico: a ordem é a de relevância do site e não é nota de qualidade; preço e pedido mínimo vêm de dois produtos de exemplo, sem frete nem imposto, e preço firme só com cotação; é dado de vitrine, declarado pelo próprio fornecedor; o rótulo de fabricante não prova nada, o que pesa é a auditoria presencial; nenhum perfil foi aberto e nenhuma fábrica foi contatada; dez razões sociais trazem Trading ou Import and Export.
- Campo em branco no CSV vira nulo, nunca zero: 31 sem funcionários, 25 sem área, 13 sem anos, 13 sem auditora, 1 sem tempo de resposta.
- Posição 56 (Qingdao Kunpeng Plastic): o preço de US$ 0,01 não é preço real, segundo o histórico. Mantenha o valor em `exemplos`, grave `menor_preco_usd` nulo e escreva o motivo em `motivo`.
- Posição 79: o segundo exemplo traz "Negotiable" no preço. Grave `preco_min` e `preco_max` nulos nesse exemplo.
- Unidade do pedido mínimo: o CSV traz "Pieces", "Piece", "Bags", "Pairs", "Sets", "Set" e "PCS". Guarde o texto em `moq_unidade` e o número em `moq`.
- `produto_id` da lista fica nulo aqui; a E494 liga ao produto piloto.
- Aprovação do dono: carga real em produção. A PR fica aberta.

**Pronto quando**
- [ ] 1 linha em `lista_sourcing` e 100 em `lista_sourcing_item`, posições de 1 a 100 sem repetir
- [ ] Auditora: 45 SGS, 21 Bureau Veritas, 16 TÜV Rheinland, 5 CTI e 13 nulas
- [ ] 15 itens com 100 funcionários ou mais, 22 com 5.000 m² ou mais e 30 com `menor_moq` até 50
- [ ] 10 itens com `tem_trading_no_nome`: posições 5, 13, 16, 21, 22, 33, 41, 46, 79 e 90
- [ ] 99 itens com `menor_preco_usd` preenchido; o menor é 0,30, na posição 86
- [ ] 14 itens com tipo "Escolar" no exemplo de menor preço
- [ ] `criterios_md` traz o caminho e o hash do CSV, e aplicar a carga duas vezes não duplica

**Como verificar**
`npm run teste:banco` mostra `carga_real_lista.test.sql` verde. Consultas depois da carga: `select count(*), count(menor_preco_usd), min(menor_preco_usd) from lista_sourcing_item;` devolve `100, 99, 0.3000`; `select auditora, count(*) from lista_sourcing_item group by 1 order by 2 desc;` devolve 45, 21, 16, 13 e 5; `select array_agg(posicao order by posicao) from lista_sourcing_item where tem_trading_no_nome;` devolve as dez posições. Na tela `/fornecedores/listas/:id`, o filtro por auditora e o `SeloTradingNoNome` mostram os mesmos números.

**Não fazer**
- Não promover item a fornecedor (`promover_item_lista`): é decisão de pessoa, depois de abrir o relatório de auditoria.
- Não corrigir nem completar dado do CSV com pesquisa própria.
- Não coletar fábricas novas nem rodar robô em marketplace.

### E494 — Carregar os produtos piloto com o preço pago hoje ao fornecedor nacional
- **Fase:** F30 · **Tipo:** dados
- **Depende de:** E050, E068, E069, E070, E146, E180, E236, E439, E440, E484, E490, E492, E493
- **Contrato:** tabelas `produto`, `produto_conformidade` e `produto_preco_historico` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); tabela `classificacao_fiscal_parecer` (`plano/contrato/dados_08_aduana_fiscal.md`); função `verificar_conformidade_produto`; `plano/05_MANUAL_DA_IMPORTACAO.md` (seção 1.3, produto piloto)
- **Arquivos:** `scripts/gerar-carga-real.ts` (subcomando `produtos`), `supabase/seeds/reais/produtos_piloto.modelo.json`, `supabase/seeds/reais/produtos_piloto.json`, `supabase/seeds/reais/04_produtos_piloto.sql`, `supabase/tests/carga_real_produtos.test.sql`

**O que fazer**
1. Crie `produtos_piloto.modelo.json`, sem dados, com uma lista de produtos e, em cada um: `nome`, `nome_en`, `sku_promo`, `gifts_produto_id`, `ncm`, `ncm_confianca`, `material`, medidas e peso da unidade, dados da caixa (unidades por caixa, medidas, peso bruto), as cinco marcas de conformidade (`tem_bateria`, `tem_radiofrequencia`, `contato_alimento`, `uso_infantil`, `marca_terceiro`), `fornecedor_nacional` (um dos seis importadores da E492), `preco_nacional_brl`, `preco_nacional_em`, `preco_alvo_usd`, `volume_anual_estimado`; e `esperado`.
2. Peça ao dono a lista dos produtos piloto e preencha `produtos_piloto.json`. O primeiro é a mochila escolar, objeto do estudo e da E497. O preço pago hoje e a data vêm da última compra ao fornecedor nacional, informados pelo dono.
3. NCM da mochila: `42029200` (com a superfície exterior de folhas de plástico ou de matérias têxteis), com `ncm_confianca = 'sugerida'` até o despachante validar. Confira que o código existe em `ncm`. Se a tabela ainda estiver vazia em produção, o administrador roda antes, uma vez, o conector `fonte-siscomex-ncm` (E236); as demais fontes são ligadas na E495.
4. `preco_alvo_usd` da mochila escolar: a faixa do menor preço escolar da lista da E493, US$ 1,82 a US$ 2,74 (posição 27, pedido mínimo de 1.000). Grave o teto e escreva em `observacao` que é preço de vitrine.
5. Gere `04_produtos_piloto.sql` com o subcomando `produtos`, idempotente por `sku_promo` ou por `gifts_produto_id`: uma linha em `produto`, com `status = 'em_estudo'`, e uma em `produto_preco_historico`, com `origem = 'nacional'`, moeda BRL, o importador e a data.
6. Depois da carga, rode `verificar_conformidade_produto` para cada produto: as linhas de `produto_conformidade` nascem das exigências do NCM e das marcas.
7. Ligue `lista_sourcing.produto_id` da lista da E493 ao produto da mochila.
8. Crie o teste pgTAP e abra a PR.

**Detalhes que não podem faltar**
- Aprovação do dono: dado comercial real em produção. A PR fica aberta.
- Contagem esperada: a de `esperado`; no mínimo 1 (a mochila escolar). O manual recomenda piloto sem bateria, sem radiofrequência, sem contato com alimento, sem uso infantil e sem marca de terceiro: mochila, bolsa e caderno costumam atender.
- Mochila escolar e as marcas: `uso_infantil` é decidido pelo produto de verdade, com o dono. A NCM 4202.92.00 tem, no catálogo do Portal Único, o atributo "Estojo de uso escolar?" ligado ao Inmetro e o atributo sobre partes de animais silvestres ligado ao Ibama (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 10.2). O efeito de cada resposta é "a conferir com o despachante", não regra.
- Sem medida e sem peso de caixa, o simulador não calcula cubagem nem rateio por peso. Se o dono não tiver a ficha, meça uma caixa do produto comprado hoje e escreva em `observacao` que a medida é do produto nacional.
- Se o produto já existe no catálogo do Gifts, grave `gifts_produto_id` e não redigite os campos espelhados: eles vêm da sincronização, quando ligada. Sem integração, o produto entra só no Comex.
- O preço pago hoje é a base da economia de cada simulação e de cada processo. Preço sem data não entra.
- Não há parecer de classificação nesta carga: `classificacao_fiscal_parecer` é registrado pela tela quando o despachante validar.

**Pronto quando**
- [ ] `produtos_piloto.json` tem a mochila escolar e os demais produtos que o dono escolheu, com `esperado`
- [ ] Todo produto tem `ncm_id`, `fornecedor_nacional_id`, `preco_nacional_brl` maior que zero e `preco_nacional_em`
- [ ] Há uma linha de `produto_preco_historico` de origem `nacional` por produto
- [ ] `verificar_conformidade_produto` rodou e as exigências aparecem na ficha
- [ ] A lista de fábricas está ligada ao produto da mochila
- [ ] Aplicar a carga duas vezes não duplica

**Como verificar**
`npm run teste:banco` mostra `carga_real_produtos.test.sql` verde. Depois da carga: `select count(*) from produto where preco_nacional_brl > 0 and fornecedor_nacional_id is not null and ncm_id is not null;` devolve o número de `esperado`; `select count(*) from produto_preco_historico where origem = 'nacional';` devolve o mesmo. Na tela `/cadastros/produtos/:id`, as abas "NCM e tributos", "Conformidade" e "Precos" mostram os dados.

**Não fazer**
- Não ler preço do banco do Supply ou do Gifts com chave de serviço.
- Não inventar medida, peso, preço ou volume anual.
- Não marcar `ncm_confianca` como `conferida` sem parecer do despachante.

### E495 — Ligar as fontes abertas e conferir as primeiras execuções
- **Fase:** F30 · **Tipo:** dados
- **Depende de:** E235, E236, E237, E238, E239, E240, E241, E242, E243, E244, E245, E246, E247, E248, E250, E266, E393, E486, E490, E492
- **Contrato:** `plano/contrato/integracoes.md` (seção 2.2, fontes abertas e oficiais; seção 3, rotinas); tabelas `fonte_dados`, `fonte_execucao` e `fonte_item_bruto`; visão `vw_fonte_saude`; `pesquisa/07_fontes_gratuitas_e_apis.md` (fichas A1 a A19, F1 a F6 e seção 10)
- **Arquivos:** `docs/operacao/primeiras_execucoes.md`, `PROGRESSO.md`

**O que fazer**
1. Em homologação e depois em produção, pela tela `/inteligencia/fontes`, o administrador liga uma fonte aberta por vez, roda com `BotaoExecutarAgora` e confere antes de ligar a próxima. Ordem: câmbio, NCM, atributos, alíquotas, feriados, portos, defesa comercial, sanções, Anatel, Comex Stat, Comtrade, índice de frete.
2. `fonte-bcb-ptax`: confira em `cotacao_moeda` o dólar e o euro do dia pela PTAX e o yuan, a rúpia e o dólar de Hong Kong pelo arquivo de fechamento, contra a página do Banco Central. `fonte-siscomex-ncm` e `fonte-siscomex-atributos`: `ncm` com cerca de 15 mil códigos e o código `42029200` presente; `ncm_exigencia` com os órgãos ligados aos atributos.
3. `fonte-aliquotas-ncm`: em `ncm_aliquota`, a NCM 4202.92.00 com imposto de importação de 35% e IPI de 6,5%, e a 9608.10.00 com 18% e 20% (valores do teste de 27/12/2026 em `pesquisa/07_fontes_gratuitas_e_apis.md`, fichas A6 e A7). Se a planilha vigente trouxer outro valor, vale a planilha: anote a diferença.
4. `fonte-feriados`: feriados de 2027 do Brasil, da China e da Índia; confira o Ano Novo Chinês (feriado de 05 a 13/02/2027) e a Semana Dourada (01 a 07/10/2027). `fonte-unlocode`: portos e aeroportos do Brasil, da China, da Índia e de Hong Kong; confira Ningbo e Santos.
5. `fonte-defesa-comercial`: as medidas em vigor entram e cada uma abre alerta de revisão; um administrador revisa antes de a medida valer no cálculo. `fonte-sancoes`: a triagem roda sobre os 14 fornecedores da E492.
6. `fonte-anatel`: confira em `homologacao_anatel` as seis homologações da Liu Jiapei com fabricante Dongguan Chuangyizhe, ligadas ao importador XBZ e ao fornecedor. Se o conector criou a evidência automática do mesmo fato, cancele a evidência manual da E492 com o motivo "substituída pela automática" e rode `recalcular_classe_fornecedor`.
7. `fonte-cnpj`: rode para os 12 CNPJs da E492; razão social, endereço, situação e data de abertura têm de bater com o histórico. Ajuste o tipo de Stricker e Artfacas pelo que a consulta devolver.
8. `fonte-registro-empresa`: rode para as empresas de Hong Kong da E492 (Fengnian Lixin, Baitaixing e Pacific Trade Group).
9. `fonte-comexstat` e `fonte-comtrade`: carregue `preco_referencia_ncm` para o NCM de cada produto piloto, origem China e Índia, últimos 12 meses.
10. Escreva `docs/operacao/primeiras_execucoes.md`: por fonte, data, situação, itens lidos e novos, a conferência feita e o que divergiu da pesquisa.

**Detalhes que não podem faltar**
- Ligar fonte em produção é ato do administrador, com o acordo do dono. Fonte paga e opcional fica desligada (E496). `fonte-portal-unico` fica desligada até a empresa ter chave de acesso.
- Cada execução tem de terminar com `fonte_execucao.situacao` igual a `concluida` ou `concluida_com_avisos`, e a fila de `fonte_item_bruto` da fonte tem de esvaziar.
- A base da Anatel tem cerca de 160 mil linhas: rode fora do horário de uso e acompanhe o tempo. No estudo, Asia Import, Stricker, 88 Brindes, Artfacas e HWJ não tinham homologação: resultado diferente não é erro, é dado novo, e vai para o documento.
- Fontes de consulta manual com link (habilitação no comércio exterior, simuladores com captcha, Inmetro) aparecem na tela como manuais. Não tente automatizar.
- Divergência entre a resposta real e a pesquisa: vale a resposta real; anote no documento e, se mudar regra fiscal, avise o dono antes de usar no cálculo.
- Depois das primeiras execuções, confira em `cron_heartbeats` o primeiro batimento agendado de cada rotina diária (as semanais e mensais batem na data delas) e a situação em `vw_fonte_saude`.
- Parâmetro fiscal carregado na E211 continua exigindo a conferência do administrador: a data em `conferido_em` é de quem conferiu, não do conector.

**Pronto quando**
- [ ] As doze fontes do passo 1 estão ligadas em produção, cada uma com ao menos uma execução concluída
- [ ] Câmbio do dia gravado para USD, EUR, CNY, INR e HKD
- [ ] A NCM 4202.92.00 tem alíquotas de imposto de importação e de IPI vigentes
- [ ] As seis homologações da Liu Jiapei estão ligadas à XBZ e à Dongguan Chuangyizhe, sem evidência contada em dobro
- [ ] Os 12 CNPJs foram consultados e as divergências resolvidas
- [ ] `docs/operacao/primeiras_execucoes.md` tem uma linha por fonte

**Como verificar**
Em produção, por leitura: `select codigo, ultima_situacao, ultima_execucao_em from fonte_dados where ativa order by 1;` mostra as fontes ligadas com situação concluída; `select count(*) from homologacao_anatel h join importador_cnpj c on c.cnpj = h.solicitante_cnpj where c.cnpj like '01863445%';` devolve 6 ou mais; `select t.codigo, a.aliquota_pct from ncm_aliquota a join ncm n on n.id = a.ncm_id join tributo t on t.id = a.tributo_id where n.codigo = '42029200' and a.vigencia_fim is null;` mostra II 35 e IPI 6,5, ou o valor vigente anotado.

**Não fazer**
- Não ligar fonte paga nem gravar chave de fonte.
- Não alterar alíquota ou medida à mão para bater com a pesquisa.
- Não contornar captcha nem bloqueio de site.

### E496 — Ligar a fonte paga escolhida e importar os embarques da XBZ
- **Fase:** F30 · **Tipo:** dados
- **Depende de:** E187, E188, E189, E255, E256, E260, E261, E262, E266, E378, E379, E390, E391, E392, E394, E460, E481, E487, E492, E495
- **Contrato:** decisão D-11 (`plano/00_VISAO_E_ARQUITETURA.md`, seção 8); funções de borda `fonte-logcomex-embarques`, `fonte-logcomex-ncm` e `importar-arquivo-embarques` (`plano/contrato/integracoes.md`); tabelas `fonte_consumo`, `layout_importacao`, `importacao_arquivo` e `cobertura_fonte`; `pesquisa/01b_logcomex_api_referencia.md` (seções 3 e 6); `pesquisa/01_logcomex_e_52wmb.md` (seção "52wmb: API e exportação"); `HISTORICO.md` (seções "Qual sistema assinar" e "Logcomex: o que foi testado")
- **Arquivos:** `docs/operacao/fonte_paga_xbz.md`, as gravações da fonte em `supabase/functions/<conector>/gravacoes/` (E460), `PROGRESSO.md`

**O que fazer**
1. A escolha da fonte é do dono (decisão D-11). Registre em `PROGRESSO.md` qual das duas entradas ele escolheu e a data. Sem escolha, a etapa para aqui.
2. Entrada A, API da Logcomex contratada. Antes de qualquer consulta que gaste o plano: o dono grava `LOGCOMEX_BI_API_KEY` e `LOGCOMEX_BI_PRODUCT_SIGNATURE` (`bi-importacao` para a importação marítima do Brasil); chame `GET /filters`, que não consome pesquisa, e procure o campo de exportador e o filtro por CNPJ do consignatário.
3. Ainda na entrada A, faça uma única chamada `POST /details` com o período de um mês e o consignatário Liu Jiapei. Se a resposta não trouxer o nome do exportador, pare e avise o dono: a documentação lista 35 campos sem exportador. A alternativa é o `fonte-logcomex-ncm`, que devolve provável exportador, com `LOGCOMEX_NCM_API_KEY`.
4. Com o exportador confirmado, defina em `fonte_dados` o teto mensal (`orcamento_mensal_usd`), ligue a fonte e rode `fonte-logcomex-embarques` para os dois CNPJs da XBZ, nos últimos 12 meses fechados, com até 5.000 itens por página e no máximo 60 chamadas por minuto. Regrave as respostas de teste da E460 com a resposta real, sem dado pessoal.
5. Entrada B, arquivo exportado do 52wmb. O dono contrata o plano que permite exportar, entra no site, exporta os embarques da Liu Jiapei e entrega o arquivo. Ninguém automatiza o site.
6. Ainda na entrada B, em `/inteligencia/importar`: envie o arquivo e escolha a fonte `wmb52`. O layout do 52wmb da E262 é um rascunho, sem mapeamento, porque o formato do arquivo não era conhecido: monte o mapeamento com as colunas reais do arquivo, salve o layout, veja a prévia, valide e importe. Se o plano contratado não exportar, digite os embarques que a tela do 52wmb mostra em um arquivo no layout genérico e importe do mesmo jeito.
7. Nas duas entradas: espere `processar-itens-brutos` esvaziar a fila; resolva os nomes em `/inteligencia/deduplicacao`, começando pelos de mais registros; rode `consolidar-inteligencia`.
8. Confira contra o estudo, no perfil da XBZ: os cinco maiores fornecedores do 52wmb até 01/11/2025 eram Yiwu Higift (1.242 transações, 74,73%), Lishui Qingtian Action (252, 15,16%), Baitaixing Supply Chain (42, 2,53%), Yiwu City Defa Trading (41, 2,47%) e Yiwu Overflow (14, 0,84%), de 1.662 transações. Explique no documento cada diferença de contagem (período, fonte, tipo de BL).
9. Ligue o monitoramento da XBZ (E492) à fonte ativa, marque os achados da E492 como vistos, com a ação "confirmado por embarques", e rode a classificação dos fornecedores novos.
10. Escreva `docs/operacao/fonte_paga_xbz.md`: fonte escolhida, plano, período, registros lidos, novos e duplicados, consumo e custo (`fonte_consumo`), cobertura (`cobertura_fonte`) e o que ficou sem resolver.

**Detalhes que não podem faltar**
- Aprovação do dono: contratar fonte tem custo e pode ter fidelidade. Segundo o histórico, o plano da Logcomex com o Brasil custa US$ 599 por mês, com 12 meses de fidelidade, e a regra vigente do dono é não assinar antes de um teste mostrar nome de fábrica; o 52wmb tem plano de 30 dias a US$ 45,90. O executor não contrata nada nem grava chave.
- Na conta atual, a API da Logcomex respondeu "acesso não habilitado" (403): a liberação é pedida pelo dono ao time da Logcomex.
- NÃO VERIFICADO e, portanto, a conferir nesta etapa: se a importação marítima da Logcomex devolve o exportador; o nome do filtro por CNPJ na versão atual da API; se o 52wmb exporta registros de embarque no plano contratado, com que cota e em que formato; como a Logcomex assina o webhook.
- Cada pesquisa na Logcomex consome o plano: o contador `quotas.remaining` da resposta vai para `fonte_consumo`. A fonte para sozinha ao bater o teto.
- Contagem esperada: não é fixa. Na entrada A, o `total_results` da resposta; na entrada B, o número de linhas do arquivo. `importacao_arquivo.linhas_total` e `fonte_execucao.itens_lidos` têm de bater com esse número.
- Limites que a tela mostra e que o documento repete: os nomes vêm do conhecimento marítimo; carga aérea fica fora; o nome pode ser de trading ou de agente de carga; o mês fechado só é confiável depois do dia 20 do mês seguinte.
- Só a XBZ nesta etapa. Os outros cinco importadores só entram quando o dono mandar, porque cada consulta custa.

**Pronto quando**
- [ ] A escolha do dono entre as duas entradas está registrada
- [ ] Na entrada A, a presença do exportador foi provada com uma chamada antes do uso; na entrada B, o layout foi ajustado ao arquivo real e salvo
- [ ] Os embarques da XBZ estão em `embarque_registro`, com a contagem igual à da fonte
- [ ] A fila de nomes da XBZ não tem pendência com mais de 5 registros afetados
- [ ] `relacao_comercial` da XBZ tem os fornecedores com participação, e a diferença para o estudo está explicada
- [ ] `cobertura_fonte` mostra período, data de corte e percentual com exportador
- [ ] O consumo e o custo estão no documento e abaixo do teto

**Como verificar**
Em produção, por leitura: `select f.nome_en, r.qtd_embarques, r.participacao_embarques_pct from relacao_comercial r join fornecedor_exterior f on f.id = r.fornecedor_id join importador_nacional i on i.id = r.importador_id where i.nome_comercial = 'XBZ Brindes' order by 2 desc limit 5;` mostra os maiores fornecedores; `select status, count(*) from resolucao_entidade_fila group by 1;` mostra a fila; `select sum(custo_usd) from fonte_consumo where ocorrido_em >= date_trunc('month', now());` fica abaixo do teto. Na tela `/inteligencia/importadores/:id` da XBZ, a tabela de fornecedores e o `PainelCoberturaPorFonte` mostram os mesmos números.

**Não fazer**
- Não contratar, não pagar e não gravar chave.
- Não automatizar o site do 52wmb nem contornar a proteção dele.
- Não consultar os outros cinco importadores nem outros produtos da Logcomex.
- Não esconder diferença de contagem: explique.

### E497 — Rodar a simulação real de mochila escolar em três cenários de porto, estado e modalidade
- **Fase:** F30 · **Tipo:** dados
- **Depende de:** E210, E211, E212, E213, E234, E424, E425, E426, E427, E428, E429, E491, E493, E494, E495
- **Contrato:** `plano/contrato/motor_de_custo.md` (seções 2 a 4 e 6); funções de borda `calcular-custo` e `comparar-cenarios`; tabelas `simulacao_custo`, `simulacao_item` e `simulacao_comparacao` (`plano/contrato/dados_09_financeiro_custos.md`); telas `/simulador/nova`, `/simulador/:id` e `/simulador/comparar/:id`; decisão D-12 (fechada como "simular as três modalidades e decidir depois": a modalidade sai aqui); `pesquisa/05_portos_estados_incentivos.md` (seções 1, 3, 4, 6 e 7)
- **Arquivos:** `dados/simulacao_mochila_escolar.json`, `docs/operacao/simulacao_mochila_escolar.md`

**O que fazer**
1. Crie `dados/simulacao_mochila_escolar.json` com as premissas, cada uma com valor, unidade, fonte (arquivo e seção, ou "informado pelo dono") e a marca `a_conferir` quando for o caso.
2. Premissas do produto: a mochila escolar da E494; NCM `42029200`; quantidade definida com o dono; preço unitário de US$ 2,74, teto da faixa da Quanzhou Xinwang Bags (posição 27 da lista da E493, faixa de 1,82 a 2,74, pedido mínimo de 1.000); peso e cubagem da ficha do produto; preço nacional de referência da E494.
3. Premissas comuns: incoterm FOB; modal `maritimo_fcl`; câmbio do dia em `cotacao_moeda`; frete real, sempre informado, da cotação de um agente de carga, se houver, ou a referência de US$ 4.000 por contêiner de 40 pés de dezembro de 2026; seguro pelo parâmetro `seguro_padrao_pct`; despesas de destino pelas tarifas carregadas na E210; data de referência igual à data prevista do registro, informada pelo dono.
4. Cenário 1, referência: importação `direta`, desembaraço no estado da sede (`configuracao_sistema.estado_sede`), pelo porto com serviço direto da Ásia que atende a sede.
5. Cenário 2: importação `direta`, mesma empresa, por outro porto com serviço direto e capatazia menor, entre Itapoá, Navegantes, Itajaí, Paranaguá, Rio de Janeiro e Santos, somando o transporte até a sede.
6. Cenário 3: via trading por `encomenda`, em estado com benefício. Use o `trading_contrato` real da E491; sem contrato, use a trading e as taxas que o dono informar, marcadas como premissa. Informe o preço de venda, para o ganho fiscal sair do valor de saída real; sem ele, o motor estima e avisa.
7. Como comprador, crie a simulação do cenário 1 em `/simulador/nova`, abra `/simulador/comparar/:id`, gere os cenários 2 e 3 e a conta e ordem no `GeradorDeCenarios` e rode. Dê à comparação o nome "Mochila escolar — três cenários — <data>" e o tipo `porto_e_estado`; antes de criar, confira que não existe outra com o mesmo nome.
8. Confira o resultado com as regras de "Detalhes" e refaça à mão, em planilha fora do sistema, os tributos do cenário 1: os valores têm de bater centavo a centavo com a memória de cálculo.
9. Se a data de referência for anterior a 01/03/2027, repita a comparação com a data de 01/03/2027, para mostrar o efeito da troca de regime.
10. Escreva `docs/operacao/simulacao_mochila_escolar.md`: premissas com fonte, os três custos por unidade, o fator de nacionalização, a economia contra o preço nacional, o calendário de desembolso, os avisos e os riscos. Apresente ao dono, que registra a decisão no `RegistrarDecisao`.

**Detalhes que não podem faltar**
- Alíquotas esperadas da NCM 4202.92.00, a conferir em `ncm_aliquota` no dia: imposto de importação de 35% e IPI de 6,5% (`pesquisa/07_fontes_gratuitas_e_apis.md`, fichas A6 e A7); PIS de 2,1% e COFINS de 9,65% até 28/02/2027; CBS de 10,4% e IBS de 0,1% a partir de 01/03/2027 (a referência de 10,5% menos o 0,1 cobrado como IBS); adicional da COFINS zero, porque a posição 42.02 não apareceu na lista lida (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 1.3), a conferir; AFRMM de 8% do frete; Taxa Siscomex de R$ 154,23 com uma adição.
- Conferências do resultado: com o mesmo frete, seguro, câmbio e data, o ICMS dos cenários 1 e 2 é igual, porque o porto não muda o estado do imposto (se o frete real dos dois portos for diferente, muda a base, e o que tem de ser igual é a alíquota e o estado: rode os dois com o mesmo frete e anote a diferença de frete à parte); a capatazia e as despesas de destino ficam fora do valor aduaneiro; o cenário 3 mostra em linhas separadas a taxa da trading, o ganho fiscal repassado e o frete interno adicional; o ganho diminui o custo líquido e nunca entra como despesa (`plano/contrato/motor_de_custo.md`, seções 3.4 e 3.5 e caso H); diferença de custo líquido menor que `margem_erro_cenarios_pct` (3%) é empate, e a decisão vai por prazo, caixa e risco; com o texto de risco do benefício e o aviso "validar com o contador antes de decidir"; toda linha da memória tem parâmetro, vigência e base legal; parâmetro sem conferência há mais de 90 dias aparece em amarelo.
- Referências para conferir o que o sistema carregou (`pesquisa/05_portos_estados_incentivos.md`, seções 1 e 3). Capatazia por porto: Santos R$ 1.498, Paranaguá R$ 1.310, Navegantes R$ 1.076, Itapoá R$ 840, Itajaí R$ 811 e Rio de Janeiro R$ 755. Se a empresa tiver ou for abrir estabelecimento no estado do benefício, a importação direta por essa filial é outro cenário possível: só rode se o dono pedir. Benefício de Santa Catarina, se for o do cenário 3: carga efetiva de 2,6% nos 36 primeiros meses e de 1% depois, na saída a 4%, mais 0,4% de fundos. A pesquisa não leu o texto oficial: entra como "a conferir".
- A CBS de 2027 no sistema é 10,4% (`plano/contrato/motor_de_custo.md`, seção 6). A pesquisa 05 cita 10,5%, que é a referência antes de descontar o 0,1 do IBS: não é divergência. O ato oficial continua a conferir pelo contador antes de decidir com data a partir de 01/03/2027.
- Preço de vitrine não é cotação: o documento diz isso na primeira linha. Outras fábricas de mochila escolar da lista, para repetir a conta quando houver cotação: Xiamen Wellgold (1,90 a 7,50; mínimo de 30), Jiangsu Hongtai Luggage (2,50 a 8,00; mínimo de 400) e Dongguan Yaosheng Industrial (2,75 a 5,25; mínimo de 300 a 500).
- Variações: se o volume ficar abaixo de 8 a 10 metros cúbicos, o motor avisa para comparar carga fracionada e aéreo, e o aviso é mostrado ao dono; rode também a conta e ordem, como quarto cenário, porque a decisão D-12 pede as três modalidades simuladas (sem contrato, com as taxas que o dono informar, marcadas como premissa): nela o ICMS é do estado da empresa e o benefício da trading não vale.
- A decisão é do dono (D-12): o sistema e o executor não escolhem a modalidade. Contagem esperada: 1 linha em `simulacao_comparacao` e 4 em `simulacao_custo` (os três cenários e a conta e ordem); com o passo 9, o dobro.

**Pronto quando**
- [ ] `dados/simulacao_mochila_escolar.json` tem todas as premissas com fonte
- [ ] A comparação tem os três cenários e o quarto, de conta e ordem, calculados, com memória e avisos: direta, conta e ordem e encomenda
- [ ] Com o mesmo frete, o ICMS dos cenários 1 e 2 é igual
- [ ] A conta à mão do cenário 1 bate com a memória, centavo a centavo
- [ ] Cada cenário mostra a economia contra o preço nacional da E494
- [ ] O documento foi apresentado e a decisão do dono está registrada, ou a pendência está anotada

**Como verificar**
Em produção, por leitura: `select s.nome, s.modalidade, s.custo_total_brl, s.fator_nacionalizacao, s.totais->>'icms' as icms from simulacao_custo s join simulacao_comparacao c on c.id = s.comparacao_id where c.nome like 'Mochila escolar — três cenários%' order by s.created_at;` devolve quatro linhas por comparação; a da importação direta por outro porto tem o mesmo ICMS da referência. Na tela `/simulador/comparar/:id`, a `TabelaCenariosLadoALado` mostra custo, prazo, caixa e riscos, e o `TextoRecomendacao` traz os riscos de decidir só pelo benefício.

**Não fazer**
- Não fixar alíquota no arquivo de premissas para o cálculo usar: o motor lê do banco.
- Não apresentar o resultado como apuração fiscal.
- Não abrir processo nem pedido a partir desta simulação.

### E498 — Conduzir um processo piloto de ponta a ponta e revisar com o dono
- **Fase:** F30 · **Tipo:** preparo
- **Depende de:** E463, E479, E482, E490, E491, E492, E493, E494, E495, E497
- **Contrato:** `plano/05_MANUAL_DA_IMPORTACAO.md` (seções 2 a 7); telas de processo (`plano/contrato/telas_1_acesso_inicio_processos.md`); guia da primeira importação (E479)
- **Arquivos:** `docs/operacao/piloto_roteiro.md`, `docs/operacao/piloto_revisao.md`, `PROGRESSO.md`

**O que fazer**
1. O piloto roda em homologação. Antes, o dono dispara lá as cargas reais da E491 à E494, e o administrador liga as fontes abertas.
2. Escreva `docs/operacao/piloto_roteiro.md`: o roteiro das 14 etapas, na mesma ordem da E463, para ser conduzido por pessoas. Para cada etapa: quem atua (comprador, financeiro, diretor), o que fazer na tela, o que o sistema deve travar e o que observar.
3. Prepare o material fictício: proforma, invoice, packing list, rascunho de BL, relatório de inspeção, comprovante de remessa e nota de entrada (os PDFs da E463 servem), todos com a palavra "FICTÍCIO".
4. Convide em homologação o dono (diretor) e ao menos um comprador e dois financeiros: um financeiro propõe a conta, o outro verifica, e o diretor dá a segunda aprovação de cada pagamento.
5. Sessão 1, do planejamento ao sinal: abrir o processo "PILOTO — Mochila escolar — fictício" a partir da simulação da E497; cotação com resposta por link público, aberta em outro aparelho; pedido e proforma; verificação da conta bancária por pessoa diferente; sinal com a primeira aprovação do financeiro e a segunda do diretor.
6. Sessão 2, da produção ao encerramento: andamento pelo link do fornecedor; inspeção reprovada e depois aprovada; embarque com contêiner e conferência cruzada; saldo contra cópia do BL, com as duas aprovações; eventos de rastreio lançados à mão; free time com alerta (ponha o fim do free time para daqui a 3 dias e espere a rotina); DUIMP fictícia; nota; devolução do vazio; recebimento pelo celular; custos, rateio e fechamento.
7. Em cada etapa, pergunte ao dono e anote em `docs/operacao/piloto_revisao.md`: o que confundiu, o que faltou, o que sobrou, o ajuste pedido e a prioridade.
8. Classifique cada ajuste: configuração (etapas, listas de verificação, alertas, textos), que vai para a E499; defeito (o sistema não fez o que o contrato manda), que vira PR de correção com teste; ideia nova, que vai para o plano de evolução da E500.
9. Feche a revisão com o dono e registre em `PROGRESSO.md` a data e a frase dele dando o piloto por revisado.

**Detalhes que não podem faltar**
- Nada fictício entra em produção. Se o dono não aprovou o projeto de homologação (E482), o piloto roda na máquina, com o banco local, e isso fica escrito.
- Nenhum dinheiro e nenhum aviso de verdade: integração no nível 0, destinos de eventos inativos, e-mails só para os participantes, fornecedor e parceiros fictícios.
- As travas a mostrar ao dono, uma a uma: saída de etapa com item obrigatório pendente; forçar etapa só com papel e justificativa; pagamento com conta não verificada; pagamento de qualquer valor sem a segunda aprovação, de um diretor; saldo sem cópia do BL; saldo com inspeção reprovada; troca de conta travando pagamento; fechamento com custo previsto sem realizado.
- O dono usa o guia da primeira importação (E479) como apoio; anote onde o guia não ajudou.
- Mostre também o que muda por modalidade: abra um segundo processo, por `encomenda`, só até a etapa `pedido`, para o dono ver as etapas que passam à trading.
- No fim, registre as lições pela tela `/conhecimento/licoes` e transforme ao menos uma em item de lista de verificação, para provar o caminho.
- O executor conduz e anota; quem decide o que muda é o dono.

**Pronto quando**
- [ ] O roteiro das 14 etapas existe e foi seguido nas duas sessões
- [ ] O processo piloto chegou ao encerramento em homologação, sem etapa forçada fora do roteiro
- [ ] As oito travas foram mostradas e funcionaram
- [ ] `docs/operacao/piloto_revisao.md` tem uma linha por ajuste, com tipo e prioridade
- [ ] Cada defeito tem PR aberta, com teste
- [ ] O dono deu o piloto por revisado, por escrito

**Como verificar**
Em homologação: `select p.codigo, p.status, (select count(*) from processo_etapa_historico h where h.processo_id = p.id and h.de_etapa_id is not null) as mudancas from processo_importacao p where p.titulo like 'PILOTO%';` mostra o processo `concluido` com 13 mudanças. `docs/operacao/piloto_revisao.md` tem a data das duas sessões e a aprovação.

**Não fazer**
- Não criar o piloto em produção.
- Não mudar configuração durante a sessão para agradar: anote e trate na E499.
- Não corrigir defeito sem teste que o reproduza.

### E499 — Treinar o time e ajustar etapas, listas de verificação e regras de alerta
- **Fase:** F30 · **Tipo:** preparo
- **Depende de:** E216, E217, E219, E284, E450, E451, E452, E453, E478, E479, E498
- **Contrato:** telas `/config/kanban`, `/config/alertas`, `/config/verificacoes`, `/config/documentos`, `/config/usuarios` e `/config/sistema` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); `plano/contrato/permissoes.md`; `plano/05_MANUAL_DA_IMPORTACAO.md` (seções 2, 5 e 6)
- **Arquivos:** `docs/operacao/treinamento.md`, `docs/operacao/ajustes_pos_piloto.md`, os arquivos de carga da E216, da E217 e da E219 que receberem ajuste

**O que fazer**
1. Com o dono, defina quem usa o sistema e o papel de cada pessoa, pelos grupos de `permissoes.md`. O administrador convida os usuários em produção pela tela `/config/usuarios`.
2. Escreva `docs/operacao/treinamento.md` com seis encontros, cada um com objetivo, telas, exercício e quem participa: (1) painel, pendências, exceções e Kanban; (2) inteligência: importadores, embarques, fila de nomes e fontes; (3) fornecedores, listas, cotação por link e comparador; (4) processo: pedido, produção, inspeção, embarque, documentos e conferência cruzada; (5) financeiro: conta bancária e verificação, pagamentos e travas, câmbio, numerário, custos e fechamento; (6) administrador: usuários, parâmetros fiscais com base legal, parâmetros do sistema, alertas e auditoria.
3. Os exercícios são feitos em homologação, com os manuais por papel (E478) e o guia (E479). Cada pessoa cumpre a lista de tarefas do seu papel sem ajuda; anote onde travou.
4. Aplique os ajustes de configuração pedidos no piloto (E498), em homologação primeiro: prazos e limites das etapas e textos de orientação em `/config/kanban`; itens das listas de cada etapa; parâmetros, severidade, canais e destinatários em `/config/alertas`; modelos em `/config/verificacoes`; tolerâncias em `/config/sistema`. A alçada fica em 0; mudar é decisão do dono, com motivo.
5. Para cada regra de alerta alterada, use o `TestarRegra` e confira o que dispararia hoje.
6. Replique cada ajuste no arquivo de carga correspondente (`supabase/seeds/e216_*.sql`, `e217_*.sql` ou `e219_*.sql`), na mesma PR, para o banco local e os próximos ambientes nascerem iguais à produção.
7. Escreva `docs/operacao/ajustes_pos_piloto.md`: o que mudou, valor anterior, valor novo, quem pediu e a data.
8. Com o dono de acordo, repita os ajustes em produção pelas telas e confira na trilha de auditoria.
9. Transforme as dúvidas repetidas do treinamento em artigos de categoria `perguntas_frequentes`, pela tela `/conhecimento`.

**Detalhes que não podem faltar**
- São precisos ao menos dois usuários que possam verificar conta bancária (papel financeiro ou administrador): quem cadastra a conta não pode verificá-la. É preciso também um diretor para a segunda aprovação de todo pagamento ao exterior, diferente de quem deu a primeira (decisão D-14). Sem essas pessoas nenhum pagamento sai: a tela `/config/sistema` avisa. Se faltar alguém, leve o caso ao dono antes do primeiro pagamento.
- Ajuste de configuração não remove trava de segurança: verificação da conta, segunda aprovação, condição do saldo e inspeção reprovada são regras das funções do banco, não itens de lista. Pedido para afrouxar uma delas não é atendido aqui: vira decisão do dono, registrada.
- Tornar opcional um item obrigatório do manual exige a concordância do dono e fica em `ajustes_pos_piloto.md`, com o motivo.
- Cada pessoa configura as próprias preferências de aviso em `/perfil`; o resumo diário sai nos dias úteis.
- O leitor não vê pagamentos, câmbio, custos nem simulações, mas lê preço e valor do processo e do pedido (decisão D-13): quem não pode ver preço de compra não recebe acesso; o assistente lança e não aprova. Confirme com cada pessoa o que ela vê.
- Nada é apagado: item que saiu de uso é desativado, não excluído. As 14 etapas do manual não são desativadas nem reordenadas; mudam só de nome, cor, prazo, limite e orientação.
- Ajuste em produção é feito pelo administrador, pela tela, e fica na trilha de auditoria. A PR com os arquivos de carga fica aberta para o dono.

**Pronto quando**
- [ ] Todos os usuários definidos pelo dono foram convidados e entraram, cada um com o papel certo
- [ ] Há ao menos duas pessoas aptas a verificar conta bancária e um diretor que não dá a primeira aprovação, ou o caso está com o dono
- [ ] Os seis encontros aconteceram e cada pessoa cumpriu o exercício do seu papel
- [ ] Todos os ajustes de configuração do piloto foram aplicados ou recusados com motivo
- [ ] Os arquivos de carga refletem os ajustes e `supabase db reset` reproduz a configuração nova
- [ ] As perguntas repetidas viraram artigos

**Como verificar**
Em produção, por leitura: `select r.role, count(*) from user_roles r group by 1 order by 1;` mostra os papéis combinados com o dono, com dois ou mais entre `finance` e `admin` e ao menos um `diretor`. No banco local: `supabase db reset` e a consulta `select codigo, sla_dias, sla_critico_dias from kanban_etapa order by ordem;` devolve os prazos ajustados. `docs/operacao/ajustes_pos_piloto.md` tem uma linha por ajuste.

**Não fazer**
- Não treinar em produção com dado fictício.
- Não mudar código para atender pedido de configuração.
- Não dar papel acima do necessário para destravar um exercício.

### E500 — Fazer o aceite do sistema e registrar o plano de evolução
- **Fase:** F30 · **Tipo:** preparo
- **Depende de:** E469, E470, E480, E485, E486, E489, E490, E496, E497, E498, E499
- **Contrato:** `plano/README.md` (seções 2, 3 e 6); `plano/00_VISAO_E_ARQUITETURA.md` (seções 1, 2, 3 e 8); `plano/contrato/integracoes.md` (seção 5.1, níveis de integração); `plano/01_ANALISE_DOS_SISTEMAS.md` (seção 7); tabela `decisao_registro` (`plano/contrato/dados_10_conhecimento_riscos.md`)
- **Arquivos:** `docs/operacao/aceite.md`, `docs/arquitetura/plano_de_evolucao.md`, `PROGRESSO.md`, `plano/CHECKLIST.md`

**O que fazer**
1. Escreva `docs/operacao/aceite.md` com os critérios de "Detalhes". Cada critério tem: como foi conferido, a evidência (comando com saída, consulta ou endereço da tela) e a situação (cumprido, cumprido com ressalva, não cumprido).
2. Rode as conferências automáticas na `main` atual e cole a saída: `npm run verificar`, `npm run e2e`, `node scripts/verificar-contrato --estrito`, `npm run docs:ci` e `python3 plano/ferramentas/validar_plano.py`, mais `python3 plano/ferramentas/simulador/rodar.py --rodada 99`.
3. Confira as quatro perguntas do sistema com dado real, em produção: de quem a XBZ compra (perfil do importador, E496); quem é fábrica (os 14 fornecedores com evidências e a lista de 100 fábricas); quanto custa trazer e por onde (a comparação da E497); em que pé está cada importação (o Kanban pronto e o piloto da E498 em homologação).
4. Confira `plano/CHECKLIST.md` e `PROGRESSO.md`: as 500 etapas marcadas, cada uma com PR e evidência. Liste as que ficaram com ressalva.
5. Liste as decisões D-01 a D-14 com a situação final (fechadas em 27/12/2026; a modalidade, D-12, pela E497) e as PRs que continuam abertas para o dono, em outros repositórios inclusive (kit, manual do ecossistema).
6. Escreva `docs/arquitetura/plano_de_evolucao.md` com o que ficou para depois. Para cada item: o que é, por que ficou fora, o que precisa existir antes (decisão, contrato, chave, PR em outro repositório) e o tamanho (pequeno, médio ou grande). Sem data.
7. Registre cada item do plano de evolução em `decisao_registro`, pela tela `/conhecimento/decisoes`, com `tipo = 'arquitetura'` e `status = 'proposta'`.
8. Abra a PR final com os dois documentos e peça o aceite ao dono. O aceite é a aprovação dele, por escrito, na PR.
9. Depois do aceite, marque a E500 em `plano/CHECKLIST.md` e registre a data em `PROGRESSO.md`.

**Detalhes que não podem faltar**
- Critérios de aceite: (1) contrato inteiro no código: os seis totais de `scripts/verificar-contrato.mjs` iguais aos que `python3 plano/ferramentas/validar_plano.py` imprime, com zero pendência no modo estrito; (2) integração contínua verde em `main`, com as cinco jornadas de ponta a ponta; (3) os casos de referência do motor batendo centavo a centavo; (4) revisão de segurança sem achado crítico aberto, RLS em todas as tabelas, exportação desligada e nenhuma política de exclusão fora do contrato; (5) produção publicada, com os cabeçalhos do front e `saude` respondendo; (6) as rotinas da seção 3 de `integracoes.md` sem alerta de rotina parada por 7 dias seguidos: as diárias com batimento todo dia, as semanais com um batimento e as mensais com uma execução concluída; (7) cópia de segurança ligada e restauração provada depois da carga real; (8) fontes abertas rodando e a fonte paga no estado decidido pelo dono; (9) os seis importadores, os 14 fornecedores, a lista de 100 fábricas e os produtos piloto carregados e conferidos por contagem; (10) a comparação de mochila escolar feita e a decisão do dono registrada ou pendente por escrito; (11) piloto revisado pelo dono; (12) time treinado, com dois aptos a verificar conta bancária e um diretor para a segunda aprovação; (13) documentação completa e gerada sem diferença; (14) dossiê no manual do ecossistema em PR; (15) limitações conhecidas escritas.
- Limitações conhecidas que o aceite declara: os pontos em aberto do motor (referendo do plenário do STF, lista final de produtos com IPI, CBS e IBS na base do ICMS, crédito no Simples Nacional, alíquotas do Imposto Seletivo); o que a pesquisa deixou como NÃO VERIFICADO e ainda não foi conferido; a cobertura dos dados de embarque; o nível de integração em que o sistema está.
- Plano de evolução, itens obrigatórios: (a) transmissão ao Portal Único (declaração, Catálogo de Produtos e licenças por API), hoje só leitura pelo `fonte-portal-unico`, dependente de chave de acesso da empresa ou da trading; (b) e-mail que cria ou atualiza processo pelos anexos, dependente do sistema que é dono da leitura de e-mail no ecossistema; (c) integração de nível 2: pagamento em moeda estrangeira no Finance, chegada prevista no Estoki, cadastro de fornecedor estrangeiro no Singu, revisão de NCM e custo importado no Gifts, cada uma com decisão do dono e PR no repositório do sistema.
- Plano de evolução, demais itens a listar: os regimes tributários de 2029 a 2032 e de 2033; os outros cinco importadores na fonte paga; listas de fábricas de outros produtos; a Central de Acessos como fonte dos papéis; links públicos para despachante e agente (D-08); exceções de exportação (D-09); provedor de IA (D-10); rastreio por agregador contratado; as fontes classificadas como "incorporar depois" na pesquisa 07; a política de retenção (E488); as lacunas do contrato apontadas nos arquivos de `plano/etapas/`.
- O executor não aceita o próprio trabalho. Critério não cumprido fica escrito como não cumprido, com o que falta.
- Sem promessa de prazo e sem estimativa em dias.

**Pronto quando**
- [ ] `docs/operacao/aceite.md` tem os quinze critérios, cada um com evidência e situação
- [ ] As seis conferências automáticas rodaram na `main` atual e a saída está no documento
- [ ] As quatro perguntas do sistema foram respondidas com dado real, com o endereço de cada tela
- [ ] `docs/arquitetura/plano_de_evolucao.md` tem os três itens obrigatórios e os demais, cada um com o que precisa antes
- [ ] Cada item do plano de evolução está em `decisao_registro` como proposta
- [ ] O dono escreveu o aceite na PR, ou a lista do que falta para aceitar
- [ ] As 500 caixas de `plano/CHECKLIST.md` estão marcadas

**Como verificar**
`grep -c "^- \[x\]" plano/CHECKLIST.md` devolve 500. `node scripts/verificar-contrato --estrito` imprime os seis totais, iguais aos de `validar_plano.py`, e nenhuma linha `PENDENTE`. Em produção, por leitura: `select count(*) from decisao_registro where tipo = 'arquitetura' and status = 'proposta';` devolve o número de itens do plano de evolução; `select job_name, last_run_at from cron_heartbeats order by last_run_at;` não mostra rotina fora do próprio intervalo. A PR final tem a aprovação do dono.

**Não fazer**
- Não implementar item do plano de evolução.
- Não marcar critério como cumprido sem evidência colada.
- Não fechar pendência do dono nem mudar decisão fechada por conta própria.

## Anotações de quem escreveu a fase

Pontos ainda sem resposta no contrato. O executor relata na PR o que encontrar.

- E492: não há lugar no contrato para o par importador e exportador conhecido só por contagem agregada (exemplo: 52wmb, 1.242 transações da Yiwu Higift para a Liu Jiapei); a etapa guarda em `monitoramento_achado`.
- E492: o domínio `tipo_evidencia_classe` não tem valor para "quantidade de compradores" nem para "listado como agente de carga em diretório".
- E492: `importador_cnpj.tipo` é obrigatório e o estudo não diz o tipo de todos os CNPJs; falta um valor "a conferir".
- E493: `lista_sourcing_item.selos` é lista de nomes e o CSV traz só a quantidade.
- E494: o contrato não prevê de onde o sistema lê o preço pago hoje ao fornecedor nacional; o valor é informado pelo dono.
- E497: `simulacao_comparacao.tipo` aceita um valor só, e a comparação varia porto, estado e modalidade ao mesmo tempo; foi usado `porto_e_estado`.
