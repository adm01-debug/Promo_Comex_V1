# Pesquisa 09 — Tributos, reforma tributária, DUIMP, Radar e APIs oficiais

Pesquisa feita em 27/12/2026. Fontes oficiais sempre que possível; o que veio só de fonte secundária ou não foi confirmado está indicado.

**Como ler.** "NÃO VERIFICADO" = não achei fonte confiável; não suponha. "Fonte secundária" = site de escritório, consultoria ou imprensa, não o ato oficial. "Testado" = chamei o endereço nesta data e copiei a resposta. As APIs do Portal Único que exigem login **não** foram chamadas (não há credencial); os caminhos e campos vêm das especificações OpenAPI publicadas na documentação oficial.

**Correções e acréscimos em relação ao resumo enviado por mensagem**

1. **Correção.** A API de Tratamento Tributário do Portal Único devolve *tratamentos* (tributo, regime, fundamento legal e atributos) por NCM, origem e destino. A especificação e os dois guias lidos **não mostram campo de alíquota**. O resumo dizia que ela servia de fonte de alíquotas da TEC; isso não está confirmado. Alíquotas numéricas vêm da planilha da TEC (MDIC), da TIPI (Receita) ou do valor calculado pela própria DUIMP em rascunho (seção 4.5).
2. **Acréscimo.** Existe um arquivo público, sem login, com os atributos exigidos por NCM e o órgão que os exige (seção 4.7). Com ele, parte do item 10 (anuentes) deixou de ser "NÃO VERIFICADO".
3. **Acréscimo.** Estados da DUIMP, canais, situações de LPCO e eventos de webhook (seção 4), úteis para o Kanban.

---

## Três achados que mudam o plano

1. **CBS, IBS e Imposto Seletivo só passam a ser cobrados em 1º/3/2027.** Acordo nas ADIs 8.053 e 8.071, homologado pelo ministro Dias Toffoli em 21/12/2026, sujeito a referendo do plenário; comunicado conjunto do Comitê Gestor do IBS e da Receita de 23/12/2026. Até 28/2/2027 a importação continua pagando PIS/COFINS-Importação e IPI. Resultado do referendo do plenário do STF: NÃO VERIFICADO. https://cgibs.gov.br/comite-gestor-do-ibs-e-receita-federal-emitem-comunicado-conjunto-sobre-adiamento-da-reforma-tributaria
2. **A DI acabou.** O registro de DI e DSI foi desligado em 11/12/2026 (Notícia Siscomex Importação 113/2026). Em 2027 tudo é DUIMP, LPCO e Catálogo de Produtos. https://www.gov.br/siscomex/pt-br/noticias/noticias-siscomex-importacao/Comunicados/importacao-no-2026-113
3. **A API PTAX do Banco Central não entrega CNY nem INR** (testado). Essas moedas saem do CSV diário de fechamento (seção 7).

---

## 1. Tributos na importação (regime vigente até 28/2/2027)

Notação: VA = valor aduaneiro em R$; "alíq." = alíquota em fração (10% = 0,10).

### 1.1 Valor aduaneiro (VA)

- VA = valor da mercadoria + frete internacional + seguro + gastos de carga, descarga e manuseio ligados ao transporte até o porto, aeroporto ou ponto de fronteira alfandegado de descarga.
- Ficam **fora** os gastos de carga, descarga e manuseio feitos em território nacional e destacados do custo de transporte (capatazia/THC de destino). A exclusão vale para gastos incorridos a partir de 8/6/2022.
- Norma: Decreto 6.759/2009 (Regulamento Aduaneiro), art. 77, incisos I a III, com a redação do Decreto 11.090/2022.
- Fontes: https://www.planalto.gov.br/ccivil_03/_ato2007-2010/2009/decreto/d6759.htm · https://www.planalto.gov.br/ccivil_03/_ato2019-2022/2022/decreto/D11090.htm

### 1.2 Fórmulas

| Tributo | Fórmula | Norma | Fonte |
|---|---|---|---|
| II | II = VA × alíq. II (TEC) | Decreto 6.759/2009, art. 75 | https://www.planalto.gov.br/ccivil_03/_ato2007-2010/2009/decreto/d6759.htm |
| IPI | IPI = (VA + II) × alíq. IPI (TIPI) | Decreto 7.212/2010, art. 190, I, "a" (base = valor dos tributos aduaneiros, mais esses tributos e encargos cambiais) | https://www.planalto.gov.br/ccivil_03/_ato2007-2010/2010/decreto/d7212.htm |
| PIS-Importação | PIS = VA × 2,1% | Lei 10.865/2004, arts. 7º, I, e 8º, I | https://www.planalto.gov.br/ccivil_03/_ato2004-2006/2004/lei/l10.865.htm |
| COFINS-Importação | COFINS = VA × 9,65% | Lei 10.865/2004, arts. 7º, I, e 8º, II | idem |
| Adicional da COFINS | COFINS adicional = VA × percentual do ano, **só** para NCM listada (1.3) | Lei 10.865/2004, art. 8º, §§ 21 e 21-A (Lei 14.973/2024) | idem |
| AFRMM | AFRMM = 8% × remuneração do transporte aquaviário de longo curso | Lei 10.893/2004, arts. 5º e 6º (redação da Lei 14.301/2022) | https://www.planalto.gov.br/ccivil_03/_ato2004-2006/2004/lei/l10.893.htm |
| Taxa Siscomex | R$ 115,67 por declaração + valor por adição (1.4) | Portaria ME 4.131/2021 | https://www.ibet.com.br/portaria-me-no-4131-de-14-de-abril-de-2021/ |
| ICMS | Base = (VA + II + IPI + PIS + COFINS + Taxa Siscomex + AFRMM + demais despesas aduaneiras) ÷ (1 − alíq. ICMS); ICMS = Base × alíq. ICMS | LC 87/1996, art. 13, V e § 1º, I | https://www.planalto.gov.br/ccivil_03/leis/lcp/lcp87.htm |

Observações:

- **AFRMM.** A "remuneração do transporte aquaviário" é o frete porto a porto, incluídas as despesas portuárias de manipulação de carga que constam do conhecimento de embarque, antes e depois do transporte, e outras despesas ligadas ao transporte. Cabotagem também 8%. Só existe no modal marítimo; não há AFRMM no aéreo.
- **ICMS.** O art. 13, V, soma valor da mercadoria, II, IPI, IOF (quando houver) e "quaisquer outros impostos, taxas, contribuições e despesas aduaneiras"; o § 1º, I, manda incluir o próprio imposto. A conversão cambial usa a mesma taxa do II (art. 14). Alíquota de cada UF e benefícios estaduais: NÃO VERIFICADO.
- **Fato gerador e data.** Para cálculo, considera-se ocorrido o fato gerador do II na data do registro da declaração para consumo (Decreto 6.759/2009, art. 73, I).

### 1.3 Adicional da COFINS-Importação

- **Não é geral.** Só alcança os bens da TIPI listados no art. 8º, § 21. Pela leitura da página do Planalto (incisos em vigor):
  - VII: 3926.20, 40.15, 42.03, 43.03, 4818.50, 65.05, 6812.91, 88.04 e capítulos 61 a 63 (vestuário e têxteis confeccionados);
  - VIII: 64.01 a 64.06 (calçados);
  - IX: 41.04 a 41.07 e 41.14 (couros);
  - X: 8308.10.00, 8308.20.00, 96.06 e 96.07 (ilhoses, botões, fechos);
  - XII: 87.02 (exceto 8702.90.10) e 87.07;
  - XIV: lista longa de máquinas, equipamentos e aparelhos dos capítulos 73, 84, 85, 86, 87, 90 e 95 (**conferir NCM a NCM**, pode alcançar eletrônicos e brinquedos);
  - XVII: carnes, pescados e laticínios;
  - XVIII: têxteis dos capítulos 50 a 60.
- **Percentuais:** 1 ponto percentual até 31/12/2024; 0,8% em 2025; 0,6% em 2026; 0,4% em 2027 (§ 21-A).
- **Não gera crédito** (art. 15, § 1º-A, e art. 17, § 2º-A).
- **Fim:** some junto com a COFINS-Importação. O art. 542 da LC 214/2025 revoga os arts. 1º a 20 da Lei 10.865/2004 a partir de 1º/1/2027; com o acordo no STF, essa revogação ficou suspensa até 28/2/2027. Logo, por inferência, o 0,4% vale em janeiro e fevereiro de 2027.
- A posição 42.02 (mochilas e bolsas) **não** apareceu na lista lida; a 42.03 (vestuário de couro) sim.
- Fonte secundária para o cronograma: https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/tributario-ij/reducao-gradual-do-adicional-de-cofins-importacao-comeca-este-ano

### 1.4 Taxa de Utilização do Siscomex

| Item | Valor |
|---|---|
| Por DI ou DUIMP | R$ 115,67 |
| 1ª e 2ª adição | R$ 38,56 cada |
| 3ª a 5ª | R$ 30,85 cada |
| 6ª a 10ª | R$ 23,14 cada |
| 11ª a 20ª | R$ 15,42 cada |
| 21ª a 50ª | R$ 7,71 cada |
| 51ª em diante | R$ 3,86 cada |

- Uma declaração com uma adição paga R$ 154,23.
- Portaria ME 4.131/2021, em vigor desde 1º/6/2021 (substituiu a Portaria MF 257/2011); base legal Lei 9.716/1998, art. 3º. Os dois valores principais (R$ 115,67 e R$ 38,56) foram conferidos no texto da portaria; as **faixas** vêm de fonte secundária (IN RFB 2.024/2021 citada por terceiros). A página do manual da Receita não abriu.
- **DUIMP:** a declaração é por item, mas o sistema agrupa itens em "adições de DUIMP" para cobrar a taxa. Agrupam-se itens com a mesma NCM e o mesmo exportador, fabricante, ex-tarifário, aplicação, método de valoração, Incoterm, cobertura cambial e fundamento legal. A especificação da API da DUIMP traz `TAXA_UTILIZACAO` entre os tributos calculados.
- Fontes: https://www.fazcomex.com.br/npi/duimp-taxa-de-utilizacao-do-siscomex/ · https://toexceed.com.br/blog/2026/10/15/taxa-siscomex-o-que-e-qual-o-valor-e-como-calcular-na-importacao/ (artigo de 15/10/2026, confirma que os valores seguiam vigentes)

---

## 2. Reforma tributária (EC 132/2023, LC 214/2025) aplicada à importação

### 2.1 Linha do tempo

| Período | O que vale na importação | Situação |
|---|---|---|
| 2026 | Ano de teste: CBS 0,9% + IBS 0,1% (ADCT, art. 125), compensáveis com PIS/COFINS. Na importação, Receita e Secex informaram que não haveria cobrança de CBS/IBS antes de 1º/1/2027 (comunicado de 23/9/2026, fonte secundária) | Definido |
| 1º/1 a 28/2/2027 | Regras atuais mantidas: PIS/COFINS-Importação, IPI, IOF-Seguros, ICMS. CBS e IBS aparecem nos documentos fiscais só como destaque de teste (CBS 10,4% e IBS 0,1%), sem recolhimento | Acordo homologado em 21/12/2026; referendo do plenário NÃO VERIFICADO |
| De 1º/3/2027 em diante | CBS 10,4% + IBS 0,1% (0,05% estadual + 0,05% municipal); fim de PIS/COFINS (inclusive importação); IPI a zero, salvo produtos com fabricação incentivada na Zona Franca de Manaus; início do Imposto Seletivo; ICMS continua integral | Alíquotas definidas; lista final do IPI não publicada; a data de 1º/3 para o IPI zero é inferência do comunicado (ele diz que o IPI segue o regime atual até 28/2) |
| 2028 | Mesma estrutura: IBS 0,1% e CBS com redução de 0,1 p.p. A alíquota de referência da CBS será recalculada (a Receita envia proposta ao TCU até 31/7/2027) | Depende de nova resolução do Senado |
| 2029 a 2032 | ICMS e ISS cobrados a 9/10, 8/10, 7/10 e 6/10 das alíquotas (ADCT, art. 128); o IBS sobe na mesma medida | Alíquotas de referência do IBS ainda não fixadas |
| 2033 | ICMS e ISS extintos (ADCT, art. 129); LC 87/1996 revogada (LC 214, art. 543) | Definido |

### 2.2 O que está definido em lei

- **Cronograma constitucional** (ADCT, arts. 125 a 129, incluídos pela EC 132/2023): teste em 2026; em 2027 cobrança da CBS e do Imposto Seletivo, extinção de PIS e COFINS e IPI a zero exceto produtos com industrialização incentivada na Zona Franca; 2027 e 2028 com IBS de 0,05% + 0,05% e CBS reduzida em 0,1 p.p.; 2029 a 2032 com redução de ICMS e ISS; 2033 extinção. https://www.planalto.gov.br/ccivil_03/constituicao/emendas/emc/emc132.htm
- **Alíquota da CBS em 2027:** o TCU calculou 11,3% em 28/10/2026; o Senado fixou **10,5%** pela Resolução nº 61/2026 (publicada no DOU em 11/12/2026), com redutor de 39,7% para compras públicas. Aplicado o art. 347 da LC 214 (menos 0,1 p.p. em 2027 e 2028), a alíquota efetiva é **10,4%**. O IBS de 2027 e 2028 está no art. 344: 0,05% estadual + 0,05% municipal. https://www.reformatributaria.com/reforma-tributaria-congresso-nacional/resolucao-senado-fixa-cbs-105-redutor-397-compras-publicas/ · https://www.reformatributaria.com/reforma-tributaria-congresso-nacional/cbs-10-4-2027-2028-lc-214/ · https://www12.senado.leg.br/noticias/materias/2026/10/28/reforma-tributaria-tcu-calcula-aliquota-da-cbs-em-11-3-para-2027
- **Revogações:** o art. 542 da LC 214 revoga, a partir de 1º/1/2027, entre outros, os arts. 1º a 20 e 22 a 42 da Lei 10.865/2004 (com exceções), além de dispositivos das Leis 10.637/2002 e 10.833/2003. O art. 544 fixa a produção de efeitos por data (2025, 2026, 2027, 2029, 2033). https://www2.camara.leg.br/legin/fed/leicom/2025/leicomplementar-214-16-janeiro-2025-796905-publicacaooriginal-174141-pl.html
- **Regulamentos:** Decreto 13.194/2026 (regulamento da CBS, "versão 2.0") e Resolução CGIBS 23/2026 (regulamento do IBS), publicados em 2/12/2026 (fonte secundária). https://documentacao.senior.com.br/exigenciaslegais/noticias/federal/2026/2026-12-03-reforma-tributaria-resolucao-cgibs-no-23-2026-e-decreto-no-13-194-2026-publicada-a-versao-2-0-dos-regulamentos-do-ibs-e

### 2.3 O adiamento para 1º/3/2027

- **Origem:** Acordo de Composição Judicial entre a União, o Comitê Gestor do IBS e confederações (CNA, CNC e CNT na ADI 8.053; CNS na ADI 8.071), homologado pelo relator, ministro Dias Toffoli, em 21/12/2026, sujeito a referendo do plenário em sessão virtual. Houve manifestação crítica do ministro Flávio Dino. Resultado do referendo: NÃO VERIFICADO.
- **Efeito:** suspensão, de 1º/1 a 28/2/2027, da eficácia das normas que mudariam o regime em 1º/1/2027, inclusive as cláusulas de revogação do art. 22 da EC 132 e do art. 542 da LC 214.
- **Comunicado conjunto CGIBS/Receita (23/12/2026), pontos para a importação:**
  - cobrança definitiva de CBS, IBS e Imposto Seletivo em 1º/3/2027, "sem possibilidade de prorrogação";
  - declarações de importação seguem sujeitas a PIS/COFINS-Importação até 28/2/2027;
  - IPI e IOF-Seguros seguem no regime atual até 28/2/2027; o destaque do Imposto Seletivo só é obrigatório a partir de 1º/3/2027;
  - de 1º/1 a 28/2/2027 os documentos fiscais trazem CBS 10,4% e IBS 0,1% como teste, sem recolhimento (cronograma do Ato Conjunto RFB/CGIBS nº 4, alterado pelos Atos nº 7 e nº 27); Simples Nacional dispensado;
  - erros de destaque não geram punição se cumprido o Programa de Conformidade (Ato nº 5), prorrogado até 28/2/2027;
  - créditos de PIS/COFINS apurados em janeiro e fevereiro de 2027 poderão ser usados na CBS a partir de março.
- Fontes: https://cgibs.gov.br/comite-gestor-do-ibs-e-receita-federal-emitem-comunicado-conjunto-sobre-adiamento-da-reforma-tributaria · https://cesconbarrieu.com.br/stf-adia-reforma-tributaria-para-01-03-2027/ · https://www.band.com.br/economia/receita-e-comite-do-ibs-detalham-adiamento-da-reforma-tributaria-para-marco

### 2.4 CBS e IBS na importação de bens (LC 214/2025, arts. 65 a 76)

- **Fato gerador (art. 65):** entrada de bem de procedência estrangeira no território nacional.
- **Momento (art. 67):** liberação dos bens submetidos a despacho para consumo.
- **Local (art. 68):** local da entrega ao destinatário final. A DUIMP pede UF e município de consumo por item (campo `localConsumo`, em produção desde 27/9/2026 segundo fonte secundária).
- **Base de cálculo (art. 69):**
  - Base = VA + II + Imposto Seletivo + Taxa Siscomex + AFRMM + Cide-Combustíveis + direitos antidumping + direitos compensatórios + salvaguardas + quaisquer outros tributos cobrados até a liberação.
  - **Não integram** a base: IPI, ICMS e ISS (§ 2º). CBS e IBS são calculados "por fora" (não entram na própria base). Material de curso da Receita lista ainda outras taxas na base (TSA, TFVS, TUSM, TFFA) e rateio por peso para o AFRMM.
  - CBS = Base × 10,4%; IBS = Base × 0,1% (2027 e 2028).
- **Câmbio (art. 70):** mesma taxa usada para o II, sem ajuste posterior.
- **Alíquota (art. 71):** a mesma da compra do bem no País; para o IBS, o destino é o local da importação.
- **Sujeitos (arts. 72 a 74):** contribuinte é o importador; na importação por conta e ordem, é o adquirente; quem registra a declaração em nome próprio para bens de outra pessoa e o encomendante predeterminado respondem solidariamente.
- **Pagamento (art. 76):** até a entrega dos bens; pode ser antecipado para o registro da declaração; pagamento é condição para a entrega; operador OEA pode ter prazo posterior por regulamento.
- Fontes: https://www2.camara.leg.br/legin/fed/leicom/2025/leicomplementar-214-16-janeiro-2025-796905-publicacaooriginal-174141-pl.html · https://www.planalto.gov.br/ccivil_03/leis/lcp/lcp214.htm · https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/acoes-e-programas/programas-e-atividades/reforma-tributaria-do-consumo/curso/material-de-apoio/cbs-no-comercio-exterior-curso-cfc-rfb-26-05-2026.pdf

### 2.5 IPI a partir de 2027

- Regra: alíquotas a zero, exceto produtos que também tenham industrialização incentivada na Zona Franca de Manaus (ADCT, art. 126; LC 214, art. 454, este não relido nesta pesquisa). O IPI não é extinto: o campo permanece.
- A Receita publicou **listas preliminares**, em consulta pública em dezembro de 2026 (de 1º a 9/12 segundo uma fonte; até 14/12 segundo outra), com 288 itens: 64 códigos da TIPI que mantêm a alíquota e 224 "Ex". As listas "não produzem efeito jurídico". Exemplos citados: isqueiros de bolso descartáveis (40%), televisores, relógios digitais e secadores (20%), smartphones, notebooks e caixas de som (15%), lâminas de barbear (12%). Quem importa esses itens continua pagando IPI.
- **Decreto final com a lista: NÃO VERIFICADO.**
- Fontes: https://www.reformatributaria.com/opiniao/ipi-em-2027-lista-zona-franca/ · https://guiatributario.net/2026/12/09/ipi-2027-quais-produtos-continuarao-tributados/ · https://netcpa.com.br/colunas/ipi-listas-preliminares-dos-produtos-que-nao-ficarao-sujeitos-a-aliquota-0-a-partir-de-2027/28750

### 2.6 Imposto Seletivo

- A EC 143/2026 (promulgada em 11/12/2026, publicada em 13/12/2026) desvinculou o início do IS do ano de 2027: ele começa quando as alíquotas fixadas em lei ordinária produzirem efeito; até lá, o IPI continua sobre os bens sujeitos ao IS.
- Alíquotas: MP 1.399/2026 (novembro de 2026), cujo conteúdo foi levado ao PL 6.155/2026, aprovado pelo Congresso em 11/12/2026. **Sanção e número da lei: NÃO VERIFICADO.**
- Alcance: cigarros e fumígenos, bebidas alcoólicas, bebidas açucaradas, veículos, embarcações e aeronaves, bens minerais e apostas. Nenhum item típico de brinde.
- Integra a base de CBS/IBS na importação (art. 69).
- Fontes: https://www.mattosfilho.com.br/unico/reforma-tributaria-ipi-imposto-seletivo/ · https://www.reformatributaria.com/pec-26-promulgada-ipi-imposto-seletivo/ · https://fenacon.org.br/reforma-tributaria/medida-provisoria-regulamenta-o-imposto-seletivo-para-2027/

### 2.7 O que ainda depende de regulamentação ou decisão

| Ponto | Situação em 27/12/2026 |
|---|---|
| Referendo do acordo de adiamento pelo plenário do STF | NÃO VERIFICADO |
| CBS e IBS dentro da base do ICMS (2027 a 2032) | Em aberto. O PLP 16/2025, que os excluiria das bases de ICMS, ISS e IPI, não foi votado; a reunião de 15/12/2026 foi cancelada e o tema deve ficar para 2027. https://www.reformatributaria.com/iva/camara-cancela-reuniao-sobre-exclusao-de-ibs-cbs-da-base-de-outros-tributos-projeto-deve-ficar-para-2027/ |
| Lista final de produtos com IPI mantido | Não publicada (só listas preliminares) |
| Lei das alíquotas do Imposto Seletivo | Aprovada no Congresso; sanção NÃO VERIFICADA |
| Alíquota de referência da CBS para 2028 | A recalcular em 2027 |
| Alíquotas de referência do IBS de 2029 em diante | Não fixadas |
| Crédito da CBS/IBS paga na importação e efeito para optante do Simples Nacional | NÃO VERIFICADO nesta pesquisa; define se o tributo é custo ou crédito |

**Consequência para o simulador:** as regras precisam ser parametrizadas por data do fato gerador (até 28/2/2027; de 1º/3/2027 a 31/12/2028; 2029 a 2032; 2033 em diante), com chaves ligáveis para "CBS/IBS na base do ICMS" e "IPI mantido para esta NCM".

---

## 3. DUIMP, Catálogo de Produtos e LPCO

### 3.1 Cronograma de substituição da DI

- **Situação final:** a Notícia Siscomex Importação nº 113/2026 (10/12/2026) comunicou o desligamento do registro de DI e DSI e da consulta Visão Integrada a partir de **11/12/2026**. Para o uso de LI depois do desligamento há um PDF de orientações. https://www.gov.br/siscomex/pt-br/noticias/noticias-siscomex-importacao/Comunicados/importacao-no-2026-113 · https://www.gov.br/siscomex/pt-br/programa-portal-unico/Orientacoes_LI_apos_desligamento_Siscomex_Importacao_DI.pdf
- **Etapas** (PDF oficial "desligamento"; a tabela foi lida sem formatação, então a associação de cada etapa a cada data pode ter erro): 17/11/2025, 15/12/2025, 19/1/2026, 23/2/2026, 22/4/2026 e 27/4/2026 (marítimo e aéreo, sem e com controle administrativo, em ondas); 31/8/2026; 11/10/2026 (granel marítimo, Radar limitado, Zona Franca e áreas de livre comércio, órgãos que usam SIAFI, Suframa); 1º/12/2026 (terrestre e ferroviário, carga de projeto, meios próprios, em mãos); 10/12/2026 (demais operações, DI e DSI eletrônica). https://www.gov.br/siscomex/pt-br/programa-portal-unico/desligamento.pdf
- A página "Cronograma de implementação" do Portal Único está "em revisão" e sem datas. https://www.gov.br/siscomex/pt-br/programa-portal-unico/cronograma-de-implementacao
- Notícias recentes relacionadas: nº 114/2026 (procedimento para importações sujeitas ao Mapa depois do desligamento), nº 117/2026 (nacionalização de bens em admissão temporária automática pela DUIMP), nº 118/2026 (modelos de LPCO da Polícia Federal). https://www.gov.br/siscomex/pt-br/noticias/noticias-siscomex-importacao
- Contexto: o MDIC havia adiado a migração integral de início de 2026 para dezembro de 2026. https://diariodocomercio.com.br/economia/portal-unico-de-comex-passara-a-valer-de-forma-integral-no-final-de-2026/

### 3.2 Catálogo de Produtos

- É um cadastro por empresa (CNPJ raiz) de **produtos** e de **operadores estrangeiros** (exportadores e fabricantes), reutilizado nas declarações. O item da DUIMP aponta para `produto.codigo` + `produto.versao` e para o código do exportador e do fabricante; sem catálogo não há DUIMP.
- **Produto** (campos da API): `denominacao` (1 a 120 caracteres), `descricao` (até 3.700), `ncm` (8 dígitos), `modalidade` (`IMPORTACAO` ou `EXPORTACAO`), `codigosInterno` (códigos próprios da empresa, até 60 caracteres), `situacao` (`ATIVADO`, `DESATIVADO`, `RASCUNHO`), e quatro listas de atributos (`atributos`, `atributosMultivalorados`, `atributosCompostos`, `atributosCompostosMultivalorados`). Só entram atributos cujo objetivo é "Produto".
- **Atributos por NCM:** definidos pelos órgãos; mudam com o tempo; os códigos são diferentes entre validação e produção. A lista vigente é pública (seção 4.7).
- **Versões:** alterar um produto gera nova versão (`1`, `2`…) ou retificação (`1.1`). Quando um órgão cria atributo obrigatório novo, o gestor pode desativar os produtos daquela NCM até a empresa gerar nova versão (há webhook para isso).
- **Operador estrangeiro:** obrigatórios `nome` (até 150), `logradouro` (até 70), `nomeCidade` (até 35) e o país (ISO 3166, duas letras); opcionais `tin` (identificação fiscal no país de origem, até 35), `codigoSubdivisaoPais`, `cep`, `email`, `codigoInterno`.
- **Vínculo fabricante–produto:** `codigoPais` e `conhecido` são obrigatórios; informa-se `codigoOperadorEstrangeiro` (ou CPF/CNPJ, se fabricante nacional) e `codigoProduto`.
- Fonte: especificação em https://docs.portalunico.siscomex.gov.br/api/catp/

### 3.3 LPCO

- LPCO = Licenças, Permissões, Certificados e Outros documentos. Substitui a LI. É pedido no módulo TALPCO, em um **modelo** de formulário próprio de cada órgão (código `I` + 5 dígitos na importação), e depois vinculado ao item da DUIMP (`lpcos[].numero`).
- Número do LPCO: 11 caracteres, `I` + ano (2) + sequencial (8).
- Um LPCO pode valer para mais de uma operação, pode ter cotas e pode impedir o desembaraço enquanto não deferido; isso varia por modelo.
- Se um produto exige ou não LPCO é resultado do **tratamento administrativo**, que depende da NCM, do país, da condição da mercadoria, do fundamento legal e dos atributos informados. A API tem simulação (seção 4.4).
- Exemplo de transição: a DFPC (Exército) fixou 10/4/2026 como data em que LPCO antigos não vinculados a DUIMP perderam validade. https://www.gov.br/siscomex/pt-br/arquivos-e-imagens/transicao-para-o-novo-catalogo-de-produtos-e-prazos-para-lpco.pdf

---

## 4. APIs do Portal Único Siscomex

Documentação: https://docs.portalunico.siscomex.gov.br/ (REST; JSON e, em alguns serviços, XML; UTF-8). Próxima versão: https://docs-proxima.portalunico.siscomex.gov.br/

### 4.1 Ambientes

| Ambiente | Endereço | Acesso |
|---|---|---|
| Produção | https://portalunico.siscomex.gov.br | Geral |
| Validação (treinamento) | https://val.portalunico.siscomex.gov.br | Geral; cadastros quase iguais aos de produção; recebe as versões novas antes; pode ter manutenção das 18:00 às 07:00 e nos fins de semana |
| Homologação | https://hom.pucomex.serpro.gov.br | Restrito a autorizados |

Fonte: https://docs.portalunico.siscomex.gov.br/ambientes/

### 4.2 Autenticação

Especificação: https://docs.portalunico.siscomex.gov.br/api/plat/ (versão 75.0.0). URL base: `{ambiente}/portal`.

| Forma | Chamada | Cabeçalhos de entrada |
|---|---|---|
| Certificado digital (mTLS) | `POST {ambiente}/portal/api/autenticar` | `Role-Type`; o certificado ICP-Brasil (e-CPF ou e-CNPJ, A1 ou A3) vai no handshake TLS |
| Par de chaves de acesso | `POST {ambiente}/portal/api/autenticar/chave-acesso` | `Client-Id`, `Client-Secret`, `Role-Type` |

- **Chaves de acesso:** geradas no próprio portal pelo usuário logado com certificado ("Perfil do usuário" → "Chaves de acesso" → Incluir). Escolhe-se tipo (pessoa física ou jurídica), perfis permitidos, descrição e tempo de expiração; podem ser revogadas. Servem para um sistema terceiro agir com a identidade do dono da chave sem guardar o certificado A1. A documentação recomenda não armazenar a chave ou, se armazenar, criptografar. https://docs.portalunico.siscomex.gov.br/pages/chaves-acesso/
- **Resposta (cabeçalhos):** `Set-Token` (JWT com dados do usuário), `X-CSRF-Token` (vale 60 minutos; cada resposta de qualquer chamada devolve um token novo, que deve ser usado na chamada seguinte), `X-CSRF-Expiration` (data de expiração em milissegundos).
- **Chamadas seguintes:** cabeçalhos `Authorization: <JWT>` e `X-CSRF-Token: <token>`.
- **Perfis (`Role-Type`):** `IMPEXP` (declarante importador/exportador), `AJUDESPAC`, `AGECARGA`, `DEPOSIT`, `TRANSPORT`, `OPERPORT`, `AGEREMESS`, `EMPRCOMEL`, `HABILITAD`, `INSTFINANC`, `CONTATOOEA`, `RESPLEGAL`, `TRANSPEST`, `TERCEIROS`. A tabela indica `IMPEXP` com certificado e-CPF (do representante); conferir na primeira integração.
- **Erros úteis:** `PUCX-ER0101`/`0102` (Role-Type ausente ou inválido); `PUCX-ER0401` (parada programada diária entre 01:00 e 03:00); `PLAT-ER2001` (certificado não identificado); `PLAT-ER2008` (perfil exige e-CPF); `PLAT-ER2013` (usuário sem representação no perfil); `PLAT-ER2023` (CNPJ sem habilitação no perfil); `PLAT-ER2033` (nova autenticação em menos de 60 segundos: reutilize o token); `PLAT-ER8008` (falha na autenticação por chave).
- **Limites:** há teto de execuções por funcionalidade em janela de 1 hora (números não publicados). Estourou: bloqueio até o fim da hora; reincidência: hora corrente mais 6 horas; da terceira em diante: 24 horas. Erro `PUCX-ER1001`. https://docs.portalunico.siscomex.gov.br/pages/limites-acesso/

### 4.3 Catálogo de Produtos (CATP)

Base: `{ambiente}/catp/api`. Especificação: https://docs.portalunico.siscomex.gov.br/api/catp/catp.json

| Método e caminho | Função |
|---|---|
| `POST /ext/produto/{cpfCnpjRaiz}` | Incluir produto |
| `PUT /ext/produto/{cpfCnpjRaiz}/{codigo}` | Nova versão de produto |
| `PUT /ext/produto/{cpfCnpjRaiz}/{codigo}/{versao}` | Retificar uma versão |
| `GET /ext/produto?cpfCnpjRaiz=…` | Consultar (filtros: `codigo`, `codigoInterno`, `ncm`, `denominacao`, `situacao` 0/1/2, `modalidade`, `paisOrigem`, `operadorEstrangeiroCodigo`, períodos de registro e de alteração, `dataReferencia`) |
| `GET /ext/produto/{cpfCnpjRaiz}/{codigo}/{versao}` | Detalhar versão |
| `GET /ext/produto/exportar/{cpfCnpjRaiz}/{exibirDesativados}` | Exportar o catálogo inteiro |
| `PUT /ext/produto/desativar/{cpfCnpjRaiz}/{codigo}` | Desativar |
| `GET /ext/produto/historico/{cpfCnpjRaiz}/{codigo}` | Histórico (data, versão, situação, CPF do usuário, observação) |
| `POST`/`DELETE /ext/produto/codigo-interno/{cpfCnpjRaiz}/{codigo}/{versao}` | Incluir ou remover código interno |
| `POST /ext/operador-estrangeiro/{cpfCnpjRaiz}/{codigoPais}` | Incluir operador estrangeiro |
| `PUT /ext/operador-estrangeiro/{cpfCnpjRaiz}/{codigoPais}/{codigo}` | Nova versão de operador |
| `GET /ext/operador-estrangeiro` · `GET /ext/operador-estrangeiro/exportar/{cpfCnpjRaiz}/{exibirDesativados}` | Consultar e exportar operadores |
| `POST`/`PUT /ext/fabricante/{cpfCnpjRaiz}` | Vincular ou desvincular fabricante a produto |
| `GET /ext/fabricante/exportar/{cpfCnpjRaiz}` | Exportar vínculos |

Exemplo de corpo para incluir produto (montado a partir dos campos da especificação; os códigos de atributo são ilustrativos):

```json
{
  "denominacao": "Mochila de poliéster 20 L",
  "descricao": "Mochila com alças, superfície exterior de matéria têxtil",
  "modalidade": "IMPORTACAO",
  "ncm": "42029200",
  "codigosInterno": ["MOCH-020"],
  "atributos": [
    {"atributo": "ATT_2574", "valor": "02"},
    {"atributo": "ATT_10445", "valor": "false"},
    {"atributo": "ATT_13200", "valor": "04"}
  ]
}
```

Resposta 200: o mesmo objeto acrescido de `cpfCnpjRaiz`, `codigo` (até 10 dígitos), `versao`, `situacao`, `inicioVigencia`. Erros: 422 (validação de negócio), 401, 403.

### 4.4 Tratamento Administrativo e LPCO (TALPCO)

Base: `{ambiente}/talpco/api`. Especificação: https://docs.portalunico.siscomex.gov.br/api/talp/talpco.json

| Método e caminho | Função |
|---|---|
| `POST /ext/simular-ta/importacao` | **Simular tratamento administrativo de importação** |
| `GET /ext/lpco/modelo/consulta/{codigoOrgao}` | Modelos de LPCO de um órgão |
| `GET /ext/lpco/modelo/{codigoModelo}/{ncm}` | Campos a preencher para a NCM naquele modelo |
| `POST /ext/lpco` | Cadastrar pedido de LPCO |
| `PUT /ext/lpco/{numero}` · `GET /ext/lpco/{numero}` | Alterar e detalhar |
| `GET /ext/lpco/consulta` · `GET /ext/lpco/consulta-completa` | Listar (filtros: `tipo-operacao` obrigatório, `situacao`, `codigo-modelo`, `orgao-anuente`, `importador-exportador`, `due` [nº da DUIMP], NCM inicial e final, datas de registro) |
| `GET /ext/lpco/{numero}/historico` · `POST /ext/lpco/{numero}/mensagem` | Histórico e mensagem ao órgão |
| `GET /ext/lpco/exigencia/{numeroLpco}` · `PUT /ext/lpco/exigencia/cumprir/{numeroLpco}/{numeracaoExigencia}` | Exigências |
| `POST /ext/lpco/{numero}/pagamento-taxa` · `POST /ext/lpco/{numeroLpco}/nova-tentativa-pagamento` | Taxa do órgão |
| `POST /ext/lpco/{numeroLpco}/embarque-carga` · `POST /ext/lpco/{numeroLpco}/presenca-carga` | Datas de embarque e de presença de carga |
| `POST`/`GET /ext/lpco/compatibilizacao/{numeroLpco}` | Compatibilizar LPCO com nova versão de produto |

Simulação — corpo (todos obrigatórios): `pais` (ISO, 2 letras), `condicaoMercadoria`, `ncm`, `atributos` (lista código/valor), `fundamentoLegal`, `camposAdicionais`. Resposta: lista de tratamentos, cada um com `numeroTa`, `tipoTratamento`, `orgao`, `modelos` (código, nome e forma de preenchimento do LPCO exigido), `mensagem`, `passivelInspecao`, `validoParaMaisDeUmaOperacao`, `impedeDesembaraco`, `permiteRetificacao` e `efeitos` (descrição e condições).

Situações de LPCO (filtro `situacao`): `PARA_ANALISE`, `EM_ANALISE`, `EM_EXIGENCIA`, `RESPOSTA_EXIGENCIA`, `DEFERIDO`, `INDEFERIDO`, `CANCELADO`, `VENCIDO`, `ANULADO_REVOGADO`, `EM_VERIFICACAO`, `EM_INSPECAO`, `AGUARDANDO_PAGAMENTO`, `AUTORIZACAO_IMPORTACAO_EMITIDA`, `PARAMETRIZADO`, `CONFERENCIA_DOCUMENTAL`, `INSPECAO_FISICA`, `RECURSO_INDEFERIMENTO`, `RECURSO_DIVERSO`.

Campos da consulta resumida: `numero`, `dataRegistro`, `situacao`, `codigoModelo`, `nome`, `dataInicioVigencia`, `dataFimVigencia`, `dataSituacaoAtual`, `prorrogacaoPendente`, `retificacaoPendente`. O detalhe acrescenta `orgao`, `chaveAcesso` (consulta pública), `listaCamposFormulario`, `listaNcm` (itens), `listaVinculos` (DUIMP vinculadas), `saldos` (cotas), `situacaoPagamentoTaxa`.

### 4.5 DUIMP — API do importador

Base: `{ambiente}/duimp-api/api/ext`. Especificação (versão 79.0.0): https://docs.portalunico.siscomex.gov.br/api/dimp/intervenientes-privados.json

| Passo | Método e caminho | Resposta |
|---|---|---|
| 1. Criar rascunho | `POST /duimp` | 201: `identificacao.numero`, `identificacao.versao`, `message`, `links` |
| 2. Incluir itens | `POST /duimp/{numero-duimp}/{versao-duimp}/itens` (também `PUT`, `DELETE`, `GET`) | Itens criados |
| 3. Diagnóstico | `POST /duimp/{n}/{v}/diagnosticos` (assíncrono) · `GET` do resultado | 201 com `situacao`; resultado por webhook ou consulta |
| 4. Valores calculados | `GET /duimp/{n}/{v}/valores-calculados` · por item: `…/itens/{numero-item}/valores-calculados` | Tributos em R$ |
| 5. Registrar | `POST /duimp/{n}/{v}/registros` (assíncrono) | 201; desfecho por webhook |
| 6. Acompanhar | `GET /duimp/{n}/{v}` · `GET /duimp/{n}/versoes` | Situação, canal, pagamentos |
| Retificar | `POST /duimp/{n}/{v}` (cria solicitação de retificação) · `PUT` · `DELETE` | — |
| Modelos | `GET /modelo/duimp/{n}/{v}` · `…/itens` · `…/registros` | JSON-modelo para preencher |
| Chaves | `GET /duimp/chaves-acesso` · `GET /duimp/chaves-acesso/importadores/{ni-importador}` | Chave de acesso das DUIMP |

Número da DUIMP: 15 caracteres, `AA` (ano) + `BR` + 10 sequenciais + dígito (na API, sem hífen: `20BR00000000198`; um comunicado oficial exibe com hífen: `25BR0000006241-5`). Versão: 0 a 9999.

**Capa (corpo do passo 1):**

- `identificacao.importador` (`tipoImportador` CNPJ/CPF, `ni`), `identificacao.informacaoComplementar` (até 7.800);
- `carga`: `tipoIdentificacaoCarga` (CE ou RUC), `identificacao` (CE com 15 dígitos), `unidadeDeclarada.codigo` (unidade da Receita, 7 dígitos), `frete` e `seguro` (`codigoMoedaNegociada` ISO 4217 + `valorMoedaNegociada`), `paisProcedencia`, `motivoSituacaoEspecial`, `indicadores`;
- `documentos.documentosInstrucao` (tipo e palavras-chave), `processos`.

**Item (corpo do passo 2), campos principais:**

- `identificacao.numeroItem`;
- `produto` (`codigo`, `versao`, `niResponsavel`) — vem do Catálogo;
- `caracterizacaoImportacao.indicador`: `IMPORTACAO_DIRETA`, `IMPORTACAO_POR_CONTA_E_ORDEM` ou `IMPORTACAO_POR_ENCOMENDA`; `ni` = CNPJ do adquirente ou encomendante;
- `exportador` e `fabricante` (`codigo`, `versao`, `niOperador`, `pais`) — vêm do Catálogo; `indicadorExportadorFabricante`; `indicadorCompradorVendedor` (vinculação);
- `mercadoria`: `tipoAplicacao`, `condicao` (nova ou usada), `unidadeComercial`, `quantidadeComercial`, `quantidadeMedidaEstatistica`, `pesoLiquido` (kg), `moedaNegociada`, `valorUnitarioMoedaNegociada` (até 7 casas), `descricao` (até 4.000);
- `condicaoVenda`: `metodoValoracao`, `incoterm.codigo` (EXW, FCA, FAS, FOB, CFR, CIF, CPT, CIP, DAP, DAT…), `frete`, `seguro`, `acrescimosDeducoes`;
- `dadosCambiais.coberturaCambial.codigo`: `ATE_180_DIAS`, `DE_180_ATE_360`, `ACIMA_360`, `SEM_COBERTURA`;
- `lpcos[].numero`; `declaracoesVinculadas`; `certificadoMercosul`;
- `atributosDuimp[]` (código e valor) e `atributosFundamentoLegalDuimp[]`;
- `tributos[]`: `tributo.codigo` (`II`, `IPI`, `PIS`, `COFINS`, `CBS`, `IBS_ESTADUAL`, `IBS_MUNICIPAL`, `CIDE`, `ANTIDUMPING`, `MEDIDAS_COMPENSATORIAS`, `SALVAGUARDA`), `regime.codigo`, `fundamento.codigo`, `atributos`;
- `localConsumo`: `uf` e `municipio` (código IBGE).

**Valores calculados (passo 4), resposta resumida:**

```json
{
  "identificacao": {"numero": "27BR00000000000", "versao": "0"},
  "carga": {"frete": {}, "seguro": {}},
  "adicoes": [{"numero": 1, "itens": 1}],
  "mercadoriaLocalEmbarque": {"valorTotalBRL": 0},
  "tributosCalculados": [
    {"tipo": "II", "valoresBRL": {"calculado": 0, "aReduzir": 0, "devido": 0, "suspenso": 0, "aRecolher": 0, "recolhido": 0}}
  ]
}
```

`tipo` pode ser `II`, `IPI`, `PIS`, `COFINS`, `CBS`, `IBS_ESTADUAL`, `IBS_MUNICIPAL`, `CIDE`, `ANTIDUMPING`, `MEDIDAS_COMPENSATORIAS`, `SALVAGUARDA` e `TAXA_UTILIZACAO`. É a fonte oficial dos valores devidos; serve para conferir o simulador próprio. (Estrutura da especificação; os zeros são marcadores.)

**Registro (passo 5), corpo:** `totalItem`, `pagamentos[]` (tributo, valor, juros, multas), `dadosPagamento` (`banco`, `agencia`, `conta`, `contaDV` — débito em conta), `confirmacaoAlertaErrosNaoImpeditivos`, `dataBaseMultaMora`.

**Diagnóstico:** cada resultado tem `tipo` (`MENSAGEM_ALERTA`, `ERRO_NAO_IMPEDITIVO`, `ERRO_IMPEDITIVO`), `item`, `mensagem` (código e texto) e `sistemaOrigem`.

**Consulta (passo 6), campos para acompanhamento:**

| Campo | Valores |
|---|---|
| `situacao.situacaoDuimp` | `REGISTRADA_AGUARDANDO_CANAL`, `EM_CONFERENCIA_SELECIONADA`, `DESEMBARACADA_AGUARDANDO_PENDENCIA_TRIBUTOS_ESTADUAIS`, `DESEMBARACADA_AGUARDANDO_ENTREGA_CARGA`, `DESEMBARACADA_CARGA_ENTREGUE`, `ENTREGA_ANTECIPADA_AGUARDANDO_PENDENCIA_TRIBUTOS_ESTADUAIS`, `ENTREGA_ANTECIPADA_AGUARDANDO_ENTREGA_CARGA`, `ENTREGA_ANTECIPADA_CARGA_ENTREGUE`, `CANCELADA_PELA_ADUANA`, `CANCELADA_POR_APURACAO` |
| Estados anteriores ao registro (só no webhook) | `EM_ELABORACAO`, `ELABORADA_AGUARDANDO_CRIACAO_ESTOQUE`, `ELABORADA_AGUARDANDO_VINCULACAO_CARGA`, `ELABORADA_AGUARDANDO_PCCE`, `ELABORADA_AGUARDANDO_PROCESSAMENTO_DRAWBACK`, e os de retificação (`SOLICITACAO_RETIFICACAO_…`) |
| `resultadoAnaliseRisco.canalConsolidado` | `VERDE`, `AMARELO`, `VERMELHO`, `CINZA` |
| `resultadoRFB[].resultado` | `DESEMBARACO_AUTORIZADO`, `DESEMBARACO_CONDICIONADO`, `EXAME_DOCUMENTAL`, `EXAME_DOCUMENTAL_VERIFICACAO_FISICA`, `EXAME_DOCUMENTAL_VERIFICACAO_FISICA_APURACAO_INDICIOS_FRAUDE` |
| `resultadoAnuente[].resultado` | `DISPENSADO`, `EXAME_DOCUMENTAL`, `EXAME_DOCUMENTAL_INSPECAO_FISICA`, `PROCEDIMENTO_AUDITORIA_INVESTIGACAO` |
| `situacao.situacaoLicenciamento` | `DISPENSADO`, `DEFERIDO`, `PENDENTE`, `IMPEDIDO` |
| `situacao.controleCarga` | `DESVINCULADA`, `VINCULADA`, `ATRACADA`, `ENTREGUE`, `DESCARGA_DIRETA_AUTORIZADA`, `DESCARGA_DIRETA_AUTORIZADA_MEDIANTE_CONCLUSAO_CONFERENCIA` |
| `situacaoConferenciaAduaneira[].situacao` | `AGUARDANDO_ANALISE_RISCO`, `CONCLUIDA_AUTOMATICAMENTE`, `AGUARDANDO_DOC`, `AGUARDANDO_DISTRIBUICAO`, `EM_ANALISE_FISCAL`, `INTERROMPIDA`, `CONCLUIDA`, `DESEMBARACO_CONDICIONADO_CONCLUSAO_CONFERENCIA_ANUENTE`, `CONCLUIDA_SEM_PROSSEGUIMENTO_DESPACHO`, `CANCELADA` |
| `situacaoConferenciaAnuente[].situacao` | `AGUARDANDO_ANALISE_RISCO`, `CONCLUIDA_AUTOMATICAMENTE`, `AGUARDANDO_DOC`, `AGUARDANDO_DISTRIBUICAO`, `EM_CONFERENCIA`, `EM_EXIGENCIA`, `CONCLUIDA`, `CANCELADA`, `INTERROMPIDA_ITEM_INDEFERIDO` |
| `tratamentoAdministrativo.itensTratamentoAdministrativo[].tipoTratamento` | `IMPEDE_REGISTRO`, `REQUER_LPCO`, `ALERTA` (com `orgao`, `lpco`, `descricao`) |
| `tratamentoAdministrativo.resultadoProcessamentoTA.resultadoConsolidadoTA` | `DISPENSADO`, `DEFERIDO`, `ALERTA`, `PENDENTE`, `IMPEDIDO` |
| Outros | `identificacao.dataRegistro`, `situacao.dataDesembaraco`, `pagamentos[]`, `quantidadeItens`, AFRMM (`valorDevido`, `valorPago`, `quitado`) |

### 4.6 Tratamento Tributário (TTCE)

Base: `{ambiente}/ttce`. Especificação (versão 79.1.1): https://docs.portalunico.siscomex.gov.br/api/ttce/ttce.json

| Método e caminho | Função |
|---|---|
| `GET /api/ext/importacao/ncm-capitulos/hashes` | Hash do arquivo de cada capítulo na data atual (atualizado todo dia às 5h); `status` C = concluído, G = gerando |
| `GET /api/ext/importacao/ncm-capitulos/{capitulo}/hash?data=AAAA-MM-DD` | Hash de um capítulo em data passada, atual ou futura |
| `GET /api/ext/importacao/ncm-capitulos/{capitulo}/tratamentos-tributarios?data=AAAA-MM-DD&hash=…` | **Download** do JSON do capítulo |
| `GET /api/ext/importacao/fundamentos-legais/nomenclaturas-alternativas/hashes` e correlatos | O mesmo para nomenclaturas alternativas, por fundamento legal |
| `/api/ext/tratamentos-tributarios/importacao/` (consulta individual por NCM) | **Descontinuada**, em substituição pela consulta em lote |

Todos exigem `Authorization` e `X-CSRF-Token`.

Uso previsto: baixar uma vez o arquivo de cada capítulo da NCM, guardar os hashes e, todo dia, comparar com `…/hashes` para baixar de novo só o que mudou.

Estrutura do arquivo (exemplo da documentação, capítulo 40, 23/3/2026, resumido):

```json
{
  "dataFatoGerador": "2026-03-23",
  "capitulo": "40",
  "hash": "DFB773EB…821C",
  "intervalosNcm": [{
    "intervaloInicialNcm": "40000000",
    "intervaloFinalNcm": "40082099",
    "origensDestinosTratamentos": [{
      "todosPaisesOrigem": true,
      "destinosTratamentos": [{
        "destinos": [{"todasUfsMunicipios": false,
                      "ufsMunicipios": [{"ufDestino": "RS", "todosMunicipios": false, "municipioDestino": ["4304606"]}]}],
        "chavesTratamentos": [1, 2, 3]
      }]
    }]
  }],
  "listaChavesTratamentos": [{
    "chave": 1,
    "tratamentos": {
      "tributo": {"codigo": "1", "nome": "IMPOSTO DE IMPORTAÇÃO"},
      "regime": {"codigo": "3", "nome": "ISENCAO"},
      "fundamentoLegal": {"codigo": "1005", "nome": "PARTES, PECAS E COMPS. …", "tipo": "Opcional"},
      "atributos": []
    }
  }]
}
```

- Códigos de tributo: 1 II, 2 IPI, 3 antidumping, 4 Cide-Combustíveis, 5 medida compensatória, 6 PIS-Importação, 7 COFINS-Importação, 9 salvaguarda, 20 CBS, 21 IBS estadual, 22 IBS municipal. Na DUIMP o código é textual (`II`, `IPI`…). https://docs.portalunico.siscomex.gov.br/pages/exemplos/ttce/dados-apoio/
- Tipo de fundamento legal: `Normal`, `Teto` ou `Opcional`. Tabelas de apoio: `REGIME_TRIBUTARIO` e `FUNDAMENTO_LEGAL_TT` (via Tabelas Comex).
- **Limite importante:** o arquivo diz *quais* tributos, regimes e fundamentos se aplicam a cada NCM, origem e destino, e quais atributos preencher. **Não há campo de alíquota** na especificação nem nos guias lidos. Para valor, use `valores-calculados` da DUIMP.
- Guias: https://docs.portalunico.siscomex.gov.br/pages/exemplos/ttce/documentacao-adicional-api-consulta-lote/ · https://docs.portalunico.siscomex.gov.br/pages/exemplos/ttce/documentacao-adicional-api-consulta-individual/

### 4.7 Cadastro de Atributos (CADA) — inclui arquivo público

Base: `{ambiente}/cadatributos/api`. Especificação: https://docs.portalunico.siscomex.gov.br/api/cada/cadatributos.json

| Método e caminho | Função |
|---|---|
| `GET /ext/atributo-ncm/{codigo-ncm}` | Atributos de uma NCM (filtros: `data`, `modalidade`, `objetivos`, `orgaosDemandantes`) |
| `GET /ext/atributo-ncm/download/{tipo}` (`json` ou `xml`) | Relação completa por NCM, em ZIP |
| `GET /ext/atributo-fundamento-legal/{codigo-fundamento-legal}` · `…/download/{tipo}` | Atributos por fundamento legal |
| `POST /ext/atributo/consulta-codigo` · `POST /ext/atributo/consulta-nome` | Detalhe de até 100 atributos por chamada |
| `GET /ext/atributo-ncm/historico-versoes` | O que mudou em cada versão |

**Arquivo público, sem login (testado em 27/12/2026):**

```
GET https://portalunico.siscomex.gov.br/cadatributos/api/atributo-ncm/download/json
→ HTTP 200, application/zip, 487.634 bytes
→ contém ATRIBUTOS_POR_NCM_2026_12_27.json (14.754.959 bytes)
```

(O endereço equivalente de validação é `https://val.portalunico.siscomex.gov.br/cadatributos/api/atributo-ncm/download/json`. Os dois links constam da documentação do Catálogo. Atualização diária à meia-noite.)

Estrutura real do arquivo:

```json
{
  "versao": 372,
  "listaNcm": [
    {"codigoNcm": "0101.21.00",
     "listaAtributos": [
       {"codigo": "ATT_9332", "modalidade": "Importação", "obrigatorio": false, "multivalorado": false, "dataInicioVigencia": "2023-11-06"}
     ]}
  ],
  "detalhesAtributos": [
    {"codigo": "ATT_12960", "nome": "Destaque vaso de pressão", "nomeApresentacao": "Detalhamento",
     "formaPreenchimento": "LISTA_ESTATICA", "dataInicioVigencia": "2024-11-13", "dataFimVigencia": "",
     "dominio": [{"codigo": "01", "descricao": "Vaso de pressão - produção seriada…"}, {"codigo": "999", "descricao": "Outros"}],
     "objetivos": [{"codigo": 3, "descricao": "Tratamento administrativo"}, {"codigo": 7, "descricao": "Produto"}],
     "orgaos": ["INMETRO"], "atributoCondicionante": false, "condicionados": [], "listaSubatributos": [], "filtros": []}
  ]
}
```

- Na data: 10.529 NCM com atributos e 1.310 atributos. `codigoNcm` vem com pontos.
- `formaPreenchimento`: `LISTA_ESTATICA`, `BOOLEANO`, `DATA`, `DATA_HORA`, `NUMERO_INTEIRO`, `NUMERO_REAL`, `TEXTO`, `DOMINIO_DINAMICO`, `COMPOSTO`, `LISTA_TABX_FILTRO`.
- `objetivos`: "Produto" (vai no Catálogo), "Tratamento administrativo", "Duimp", "LPCO".
- Atributos por órgão na data: SECEX 415, IBAMA 310, MCT 301, INMETRO 289, DFPC 179, MIN.DEFESA 119, ANVISA 88, DPF 66, MAPA 36, RECEITA 35, CNEN 29, ANP 18, DECEX 9, SPC-MA 7, ECT 2, DNPM 1. **Nenhum atributo com órgão ANATEL.**

### 4.8 Tabelas Comex (TABX) e NCM

- **Tabelas:** base `{ambiente}/tabx/api/ext`. `GET /tabela` (lista: `nome`, `rotulo`, `descricao`), `GET /tabela/{nomeTabela}` (dados; parâmetros `filtros`, `camposRetorno`, `camposOrdenacao`, `nivel`, `offset`), `GET /tabela/{nomeTabela}/metadado` (campos). Exigem login. Tabelas citadas na documentação: `REGIME_TRIBUTARIO`, `FUNDAMENTO_LEGAL_TT`; a DUIMP remete a elas para unidade da Receita, moedas e motivos. https://docs.portalunico.siscomex.gov.br/api/tabx/
- **NCM, pública e sem login (testado em 27/12/2026):**

```
GET https://portalunico.siscomex.gov.br/classif/api/publico/nomenclatura/download/json
→ HTTP 200, application/json, 3.149.568 bytes
```

```json
{
  "Data_Ultima_Atualizacao_NCM": "Vigente em 27/12/2026",
  "Ato": "Resolução Gecex nº 948/2026",
  "Nomenclaturas": [
    {"Codigo": "4202.92.00", "Descricao": "-- Com a superfície exterior de folhas de plástico ou de matérias têxteis",
     "Data_Inicio": "01/04/2022", "Data_Fim": "31/12/9999",
     "Tipo_Ato_Ini": "Res Gecex", "Numero_Ato_Ini": "272", "Ano_Ato_Ini": "2021"}
  ]
}
```

  15.157 registros (capítulos, posições, subposições e itens), dos quais 10.516 com 8 dígitos. Atualização diária de madrugada. Especificação: https://docs.portalunico.siscomex.gov.br/api/clsf/
- **TEC (alíquotas do II):** não achei API pública. Há planilha oficial: "Anexos I a XI da Resolução Gecex nº 272/2021" (Excel, atualizada em 10/12/2026), com a TEC, a LETEC e demais listas de exceção, em https://www.gov.br/mdic/pt-br/assuntos/camex/se-camex/strat/tarifas/vigentes — arquivo: https://www.gov.br/mdic/pt-br/assuntos/camex/estrategia-comercial/arquivos-listas/10-12-2026-anexos-i-a-x-resolucao-gecex-272-21.xlsx (o nome do arquivo muda a cada atualização).
- **TIPI (alíquotas do IPI):** API pública NÃO VERIFICADA. Há um documento no site da Receita que apareceu na busca como TIPI, mas **não foi aberto** nesta pesquisa (conferir se é a versão vigente): https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/legislacao/documentos-e-arquivos/tipi.docx/@@download/file
- **Consulta pública de fundamentos legais (tela):** https://portalunico.siscomex.gov.br/ttce/#/fundamento-legal/consultar?perfil=publico

### 4.9 Pagamento Centralizado (PCCE) e Controle de Carga

- **PCCE**, base `{ambiente}/pcce/api`: `POST /ext/priv/icms` (pedir pagamento ou exoneração do ICMS da DUIMP), `GET /ext/priv/icms/{numeroDuimp}` (declaração de tributos estaduais ativa), `GET /ext/priv/icms/{numeroDuimp}/ufs-favorecidas`, `PUT /ext/priv/icms/{numeroDuimp}/{versaoDuimp}/analisesefaz`, `PUT …/cancelamento`, `GET /ext/priv/pagamentos/consulta` e `/consulta/{id}`. https://docs.portalunico.siscomex.gov.br/api/pcce/
- **Controle de Carga de importação, modal aquaviário**, base `{ambiente}/cct`: `POST /api/ext/imp/carga/recepcao/duimp`, `POST /api/ext/imp/carga/entrega/duimp`, `POST /api/ext/imp/conteiner/desunitizar`, `GET /api/ext/imp/estoque/pos-acd`. É voltado a depositários (recinto), não ao importador. **Não achei API pública para o importador consultar o CE Mercante ou a posição do contêiner**; a situação da carga chega pelo campo `controleCarga` da DUIMP. https://docs.portalunico.siscomex.gov.br/api/cctr/aquaviario/

### 4.10 Webhooks (notificação push)

Fonte: https://docs.portalunico.siscomex.gov.br/pages/webhooks/

| Chamada | Função |
|---|---|
| `POST {ambiente}/portal/api/ext/webhook` | Assinar evento. Corpo: `evento` (até 40), `endpoint` (https, porta 443, até 500), `chaveSecreta` (opcional, volta no cabeçalho `Secret`), `chaveAutenticacao` (opcional, volta em `Authorization`) |
| `GET {ambiente}/portal/api/ext/webhook` | Listar assinaturas (`exibirInativos=true` mostra as canceladas e o motivo) |
| `PUT`/`DELETE {ambiente}/portal/api/ext/webhook/{id}` | Alterar ou excluir |
| `GET {ambiente}/portal/api/ext/webhook/falhas?data=DDMMAAAA` | Falhas de entrega do dia (`id`, `data`, `descricao`, `evento`, `conteudo`) |

- **Requisitos do receptor:** HTTPS na porta 443; TLS 1.2 ou superior; responder em até 3.500 ms (acima disso conta como erro; grave primeiro e processe depois). As chamadas saem das faixas 161.148.0.0/16, 189.9.0.0/16 e 200.198.192.0/18.
- **Cabeçalhos recebidos:** `event-type`, `destinatario-tipo` (CPF, CNPJ ou ORGAO), `destinatario-id`, `secret`, `authorization`.
- A notificação vai para todos os representantes do CNPJ; duas assinaturas para o mesmo endereço geram entrega em dobro. Assinatura com 30 dias só de erros é excluída automaticamente.

| Evento | Quando |
|---|---|
| `dimp-diag-import` | Resultado do diagnóstico pedido por API |
| `dimp-registro-import` | Resultado do pedido de registro |
| `dimp-retifica-import` | Resultado do pedido de retificação |
| `dimp-situacao-import` | Mudança de situação da DUIMP (traz `situacaoDuimp` e `canal`) |
| `dimp-icms-import` | Andamento do ICMS |
| `catp-prod-desativado` | Produto do Catálogo desativado por ofício |
| `talp-altsit-lpco-anu` | Situação do LPCO alterada pelo órgão |
| `talp-inclusao-exig` · `talp-cancela-exig` | Exigência incluída ou cancelada no LPCO |
| `talp-analise-prorrog` · `talp-analise-retif` · `talp-analise-compat` | Resultado de prorrogação, retificação e compatibilização |
| `talp-retif-automat` | Retificação automática por nova versão de produto |
| `talp-msg-lpco-anu` · `talp-falha-pagamento` | Mensagem do órgão; falha no pagamento de taxa |
| `pcce-cria-icms` · `pcce-cancela-icms` | Declaração de ICMS criada ou cancelada |
| `coad-mensagem-nova` | Mensagem de servidor da Receita ou de órgão no chat da conferência |
| `coad-agendamento-verificacao` · `coad-reagendamento-verificacao` · `coad-cancelamento-agendamento-verificacao` | Inspeção física agendada, reagendada ou cancelada |

Exemplo de corpo de `dimp-situacao-import` (da documentação; lá o campo `situacaoDuimp` aparece como marcador, aqui preenchido com um valor do enum):

```json
{
  "code": "DIMP-INXXXX",
  "message": "A sua Duimp se encontra em conferência.",
  "identificacao": {"numero": "20BR00000000198", "versao": "1"},
  "niImportador": "00000000000191",
  "situacaoDuimp": "EM_CONFERENCIA_SELECIONADA",
  "evento": ["Solicitação de Registro"],
  "dataEvento": "2020-04-28T14:50:29-0300",
  "canal": "VERMELHO"
}
```

Exemplo de `catp-prod-desativado`:

```json
{
  "titulo": "Produtos desativados no catálogo da empresa 00000000",
  "mensagem": "Os produtos catalogados para o código NCM 02011000 foram desativados … novos atributos obrigatórios …",
  "cpfCnpjRaiz": "00000000",
  "ncm": "02011000",
  "codigosProduto": []
}
```

Exemplo dos eventos de conferência (`coad-…`): `{"identificacaoImportador": "00000000000191", "numeroDocumento": "23BR00001082381", "numeroCarga": "132305005770722", "numeroViagemCarga": null, "dataEmissaoCarga": null}`.

Páginas dos eventos: https://docs.portalunico.siscomex.gov.br/pages/duimp_eventos_intervenientes_privados/ · https://docs.portalunico.siscomex.gov.br/pages/lpco_eventos_intervenientes/ · https://docs.portalunico.siscomex.gov.br/pages/prd_produto_eventos/ · https://docs.portalunico.siscomex.gov.br/pages/pcce_eventos_intervenientes/ · https://docs.portalunico.siscomex.gov.br/pages/coad_eventos/

---

## 5. Radar (habilitação para operar no comércio exterior)

Norma: IN RFB 1.984/2020 (em vigor desde 1º/12/2020), Portaria Coana 72/2020 (cálculo da capacidade financeira). A IN RFB 2.292/2025 (DOU de 19/11/2025) alterou a 1.984, mas não as modalidades nem os limites. Texto lido em https://www.normasbrasil.com.br/norma/instrucao-normativa-1984-2020_403421.html (reprodução; o portal oficial de normas da Receita não foi aberto).

### 5.1 Art. 16 — modalidades, item a item

- **I – Expressa**, em dois casos:
  - a) sociedade anônima de capital aberto, com ações negociadas em bolsa ou em mercado de balcão, e suas subsidiárias integrais;
  - b) empresa pública ou sociedade de economia mista.
- **II – Limitada:** declarante que não se enquadra na Expressa e cuja capacidade financeira estimada é igual ou inferior ao teto do inciso II do art. 17 (US$ 150.000).
- **III – Ilimitada:** declarante que não se enquadra na Expressa e cuja capacidade financeira estimada supera esse teto.

**A modalidade Expressa não inclui a pessoa jurídica que importa até US$ 50.000 por semestre.** Ela depende só do tipo de entidade. Quem tem capacidade estimada de até US$ 50.000 fica na **Limitada**, na faixa de US$ 50.000. (Material de mercado ainda fala em "Radar expresso de US$ 50 mil"; isso viria da norma anterior, IN RFB 1.603/2015, que cito de memória e não reabri nesta pesquisa.)

### 5.2 Art. 17 — limites da modalidade Limitada

- Caput: operações de importação, em cada período consecutivo de seis meses, até:
  - I – US$ 50.000,00 (ou equivalente em outra moeda), se a capacidade estimada for igual ou inferior a esse valor;
  - II – US$ 150.000,00, se a capacidade estimada for superior a US$ 50.000,00 e igual ou inferior a US$ 150.000,00.
- § 1º: para apurar o limite, as importações contam pelo **valor aduaneiro** das mercadorias.
- § 2º: **não** entram no limite: I – exportação; II – internação de mercadorias da Zona Franca de Manaus; III – importação por conta e ordem de terceiros, em relação à pessoa jurídica importadora; IV – importação sem cobertura cambial.
- § 3º: o limite **se aplica**: I – ao adquirente, na importação por sua conta e ordem; II – ao importador e ao encomendante predeterminado, na importação por encomenda.
- § 4º: Expressa e Ilimitada não têm limite.

### 5.3 Capacidade financeira e outros pontos

- **Art. 18:** a estimativa segue sistemática definida pela Coana; a Receita pode revê-la de ofício a qualquer tempo.
- **Portaria Coana 72/2020, art. 2º:** soma dos recolhimentos de IRPJ, CSLL, PIS/Pasep, COFINS e contribuição previdenciária no ano corrente e nos quatro anos-calendário anteriores. Não contam tributos não recolhidos, parcelados ou lançados de ofício. Cálculo: o **maior** entre (IRPJ + CSLL + PIS + COFINS) e (contribuição previdenciária), dividido pela cotação média do dólar dos cinco anos-calendário anteriores. https://www.normasbrasil.com.br/norma/portaria-72-2020_403981.html
- **Cotação de referência:** R$ 5,3076 para 2021 a 2025 (Portaria Coana 180/2026; **fonte secundária**). Com ela, o teto de US$ 150.000 corresponde a cerca de R$ 796.140 de tributos recolhidos. https://diretolegaliza.com/radar-siscomex-2026/
- **Revisão de estimativa** (Portaria Coana 72, arts. 4º a 12): cabe, entre outros casos, para empresa com menos de cinco anos, optante do Simples, desonerada ou com recursos de livre movimentação que comprovem capacidade maior. Serviço: https://www.gov.br/pt-br/servicos/solicitar-revisao-de-estimativa-da-capacidade-financeira-de-pessoa-juridica
- **Art. 47:** desabilitação automática se nenhum ato for praticado nos sistemas em doze meses, contados da habilitação ou da última operação; cabe novo requerimento.
- **IN RFB 2.292/2025**, principais mudanças: prazo de saneamento de dez dias improrrogáveis; não há reenquadramento de ofício para modalidade mais restrita ou limite menor que o vigente na revisão de estimativa; a Receita pode intimar o declarante a comprovar origem e disponibilidade dos recursos; operador de transporte multimodal como representante. https://www.normasbrasil.com.br/norma/instrucao-normativa-2292-2025_486544.html
- **Para o sistema:** o consumo do limite é a soma do valor aduaneiro (em US$) das declarações registradas nos últimos seis meses consecutivos (janela móvel). A forma exata como o Siscomex converte e apura no sistema não está descrita na norma lida.

---

## 6. Importação por conta e ordem e por encomenda

Norma: IN RFB 1.861/2018 (alterada pela IN RFB 1.937/2020, em vigor desde 4/5/2020); Portaria Coana 6/2019 (vinculação); base legal Lei 11.281/2006, art. 11. https://www.normasbrasil.com.br/norma/instrucao-normativa-1861-2018_373070.html · https://www.gov.br/pt-br/servicos/vincular-importador-ao-adquirente-ou-encomendante

| | Conta e ordem de terceiro | Encomenda |
|---|---|---|
| Definição | O importador (trading) é contratado para despachar, em seu nome, mercadoria que o **adquirente** comprou no exterior com recursos próprios (art. 2º) | O importador compra no exterior com recursos próprios e revende ao **encomendante** predeterminado (art. 3º) |
| Recursos | Do adquirente | Do importador; contam como recursos próprios os valores recebidos do encomendante, inclusive antecipados (art. 3º, § 3º, redação de 2020) |
| Antes do registro | Adquirente habilitado no Radar e vinculado ao importador no Portal Único | Encomendante habilitado e vinculado |
| Na declaração | CNPJ do adquirente e cópia do contrato | CNPJ do encomendante e cópia do contrato |
| Na DUIMP | `caracterizacaoImportacao.indicador = IMPORTACAO_POR_CONTA_E_ORDEM`, `ni` = CNPJ do adquirente | `IMPORTACAO_POR_ENCOMENDA`, `ni` = CNPJ do encomendante |
| Notas fiscais do importador | Nota de entrada após o desembaraço; nota de saída ao adquirente (valor da mercadoria, frete, seguro e tributos); nota de serviço pela remuneração (art. 7º) | Nota de entrada; nota de venda ao encomendante pelo preço de venda (art. 8º) |
| Limite do Radar | Conta para o adquirente, não para o importador | Conta para os dois |
| Contabilidade | ECD obrigatória, com conta específica por adquirente (arts. 9º e 10) | Idem, por encomendante |
| CBS/IBS (LC 214, arts. 72 e 74) | Contribuinte é o adquirente; quem registra a declaração responde solidariamente | Contribuinte é o importador; o encomendante responde solidariamente |

- **Como vincular** (serviço gratuito): a importadora cria dossiê no Portal Único e anexa o contrato (um dossiê por CNPJ adquirente; alterações também anexadas); o adquirente ou encomendante, pelo responsável legal, registra a vinculação no módulo Cadastro de Intervenientes, informando o número do dossiê. O contrato precisa estar anexado antes do registro das declarações. Conta gov.br prata ou ouro. Prazo de vigência do vínculo: a página não informa.
- **Tributos atuais (II, IPI, PIS/COFINS):** o contribuinte é o importador que registra a declaração, e adquirente e encomendante são responsáveis solidários (Decreto 6.759/2009, arts. 104 e 106 — **não reabertos nesta pesquisa**).
- A IN 1.937/2020 retirou a exigência de destacar ICMS e IPI nas notas de saída e de venda previstas nos arts. 7º e 8º.
- IN RFB 2.101/2022: não aparece no texto lido; efeito NÃO VERIFICADO.

---

## 7. Banco Central: PTAX e taxa de câmbio aduaneira

### 7.1 Serviço OData PTAX (Olinda)

Base: `https://olinda.bcb.gov.br/olinda/servico/PTAX/versao/v1/odata/` — sem autenticação. Metadados: `…/odata/$metadata`. Página do serviço: https://olinda.bcb.gov.br/olinda/servico/PTAX/versao/v1/aplicacao#!/recursos

| Recurso | Parâmetros (todos texto; datas em `'MM-DD-AAAA'`) | Campos devolvidos |
|---|---|---|
| `CotacaoDolarDia` | `dataCotacao` | `cotacaoCompra`, `cotacaoVenda`, `dataHoraCotacao` |
| `CotacaoDolarPeriodo` | `dataInicial`, `dataFinalCotacao` | idem |
| `CotacaoMoedaDia` | `moeda`, `dataCotacao` | `paridadeCompra`, `paridadeVenda`, `cotacaoCompra`, `cotacaoVenda`, `dataHoraCotacao`, `tipoBoletim` |
| `CotacaoMoedaPeriodo` | `moeda`, `dataInicial`, `dataFinalCotacao` | idem |
| `CotacaoMoedaPeriodoFechamento` | `codigoMoeda`, `dataInicialCotacao`, `dataFinalCotacao` | `cotacaoCompra`, `cotacaoVenda`, `dataHoraCotacao`, `tipoBoletim` |
| `CotacaoMoedaAberturaOuIntermediario` | `codigoMoeda`, `dataCotacao` | idem |
| `Moedas` | — | `simbolo`, `nomeFormatado`, `tipoMoeda` |

Opções OData usuais: `$format=json`, `$top`, `$select`, `$orderby`.

**Chamadas reais (27/12/2026):**

```
GET …/odata/CotacaoDolarDia(dataCotacao=@dataCotacao)?@dataCotacao='12-23-2026'&$format=json
```
```json
{"@odata.context":"https://was-p.bcnet.bcb.gov.br/olinda/servico/PTAX/versao/v1/odata$metadata#_CotacaoDolarDia",
 "value":[{"cotacaoCompra":5.65620,"cotacaoVenda":5.65680,"dataHoraCotacao":"2026-12-23 13:09:22.115922"}]}
```

```
GET …/odata/CotacaoDolarPeriodo(dataInicial=@dataInicial,dataFinalCotacao=@dataFinalCotacao)?@dataInicial='12-21-2026'&@dataFinalCotacao='12-23-2026'&$top=5&$format=json&$select=cotacaoCompra,cotacaoVenda,dataHoraCotacao
```
```json
{"value":[
 {"cotacaoCompra":5.67530,"cotacaoVenda":5.67590,"dataHoraCotacao":"2026-12-21 13:03:25.727464"},
 {"cotacaoCompra":5.66290,"cotacaoVenda":5.66350,"dataHoraCotacao":"2026-12-22 13:11:21.128598"},
 {"cotacaoCompra":5.65620,"cotacaoVenda":5.65680,"dataHoraCotacao":"2026-12-23 13:09:22.115922"}]}
```

```
GET …/odata/CotacaoMoedaDia(moeda=@moeda,dataCotacao=@dataCotacao)?@moeda='EUR'&@dataCotacao='12-23-2026'&$top=2&$format=json
```
```json
{"value":[
 {"paridadeCompra":1.06770,"paridadeVenda":1.06780,"cotacaoCompra":6.02910,"cotacaoVenda":6.03030,"dataHoraCotacao":"2026-12-23 10:05:16.151828","tipoBoletim":"Abertura"},
 {"paridadeCompra":1.06660,"paridadeVenda":1.06680,"cotacaoCompra":6.04760,"cotacaoVenda":6.04940,"dataHoraCotacao":"2026-12-23 11:04:15.075115","tipoBoletim":"Intermediário"}]}
```

```
GET …/odata/CotacaoMoedaPeriodoFechamento(codigoMoeda=@codigoMoeda,dataInicialCotacao=@dataInicialCotacao,dataFinalCotacao=@dataFinalCotacao)?@codigoMoeda='EUR'&@dataInicialCotacao='12-22-2026'&@dataFinalCotacao='12-23-2026'&$format=json
```
```json
{"value":[{"cotacaoCompra":6.03400,"cotacaoVenda":6.03580,"dataHoraCotacao":"2026-12-23 13:09:22.115922","tipoBoletim":"Fechamento"}]}
```
(Resposta completa: mesmo com período de dois ou três dias, este recurso devolveu **só o fechamento da data final**. Para a série de fechamentos, use `CotacaoMoedaPeriodo` com filtro, como abaixo.)

```
GET …/odata/CotacaoMoedaPeriodo(moeda=@moeda,dataInicial=@dataInicial,dataFinalCotacao=@dataFinalCotacao)?@moeda='EUR'&@dataInicial='12-21-2026'&@dataFinalCotacao='12-23-2026'&$filter=tipoBoletim%20eq%20'Fechamento'&$select=cotacaoCompra,cotacaoVenda,dataHoraCotacao,tipoBoletim&$format=json
```
```json
{"value":[
 {"cotacaoCompra":6.07770,"cotacaoVenda":6.07950,"dataHoraCotacao":"2026-12-21 13:03:25.727464","tipoBoletim":"Fechamento"},
 {"cotacaoCompra":6.06100,"cotacaoVenda":6.06220,"dataHoraCotacao":"2026-12-22 13:11:21.128598","tipoBoletim":"Fechamento"},
 {"cotacaoCompra":6.03400,"cotacaoVenda":6.03580,"dataHoraCotacao":"2026-12-23 13:09:22.115922","tipoBoletim":"Fechamento"}]}
```
(O espaço do `$filter` precisa ir como `%20`; com os nomes `@parâmetro` codificados pelo cliente HTTP a chamada devolveu erro 400.)

```
GET …/odata/Moedas?$top=100&$format=json
```
```json
{"value":[{"simbolo":"AUD","nomeFormatado":"Dólar australiano","tipoMoeda":"B"},{"simbolo":"CAD","nomeFormatado":"Dólar canadense","tipoMoeda":"A"},
 {"simbolo":"CHF","nomeFormatado":"Franco suíço","tipoMoeda":"A"},{"simbolo":"DKK","nomeFormatado":"Coroa dinamarquesa","tipoMoeda":"A"},
 {"simbolo":"EUR","nomeFormatado":"Euro","tipoMoeda":"B"},{"simbolo":"GBP","nomeFormatado":"Libra Esterlina","tipoMoeda":"B"},
 {"simbolo":"JPY","nomeFormatado":"Iene","tipoMoeda":"A"},{"simbolo":"NOK","nomeFormatado":"Coroa norueguesa","tipoMoeda":"A"},
 {"simbolo":"SEK","nomeFormatado":"Coroa sueca","tipoMoeda":"A"},{"simbolo":"USD","nomeFormatado":"Dólar dos Estados Unidos","tipoMoeda":"A"}]}
```

Comportamentos observados:

- **Só 10 moedas.** `CotacaoMoedaDia` com `moeda='CNY'` devolve `"value":[]`, sem erro. Não há INR.
- **Dia sem expediente** (sábado 26/12/2026): `"value":[]`. O sistema deve recuar até o último dia útil.
- Em um dia há vários boletins (`Abertura`, `Intermediário`, `Fechamento`); a PTAX do dia é a de `Fechamento`.
- Uma chamada foi recusada pelo filtro do site ("Request Rejected") e passou na repetição: prever nova tentativa.

### 7.2 CSV diário de fechamento (todas as moedas, inclusive CNY e INR)

```
GET https://www4.bcb.gov.br/Download/fechamento/AAAAMMDD.csv
```

- Sem autenticação. Testado com `20261223.csv`: HTTP 200, 10.692 bytes, 156 linhas. Dia sem expediente (`20261226.csv`): HTTP 404.
- **Sem linha de cabeçalho. Separador: ponto e vírgula. Decimal: vírgula. 8 colunas, nesta ordem:**

| # | Coluna | Exemplo |
|---|---|---|
| 1 | Data (DD/MM/AAAA) | `23/12/2026` |
| 2 | Código numérico da moeda | `795` |
| 3 | Tipo (`A` ou `B`) | `A` |
| 4 | Símbolo da moeda | `CNY` |
| 5 | Taxa de compra em R$ | `0,84360000` |
| 6 | Taxa de venda em R$ | `0,84380000` |
| 7 | Paridade de compra | `6,70400000` |
| 8 | Paridade de venda | `6,70480000` |

Linhas reais de 23/12/2026:

```
23/12/2026;220;A;USD;5,65620000;5,65680000;1,00000000;1,00000000
23/12/2026;795;A;CNY;0,84360000;0,84380000;6,70400000;6,70480000
23/12/2026;860;A;INR;0,06091000;0,06093000;92,84500000;92,85500000
23/12/2026;978;B;EUR;6,03400000;6,03580000;1,06680000;1,06700000
```

- Tipo `A`: a paridade é a quantidade da moeda por 1 dólar (CNY 6,704 por US$). Tipo `B`: a paridade é a quantidade de dólares por 1 unidade da moeda (EUR 1,0668 US$). As colunas 5 e 6 já estão em reais por unidade da moeda, nos dois tipos. (A leitura dos tipos é inferência a partir dos números; os nomes das colunas não vêm no arquivo.)

### 7.3 Regra da taxa de câmbio para o valor aduaneiro

- Valores em moeda estrangeira são convertidos pela taxa vigente na data em que se considera ocorrido o fato gerador, isto é, a data do registro da declaração (Decreto 6.759/2009, arts. 73, I, e 97). O Ministro da Fazenda define a forma de fixação.
- Na prática, a taxa fiscal de um dia é a PTAX de **venda** do dia útil anterior (Portaria MF 6/1999: a cotação de venda "produz efeitos no dia subsequente"; **fonte secundária**). A taxa oficial usada pelo sistema é a da tabela "Taxa de Conversão de Câmbio" do Siscomex (tabelas aduaneiras da Receita). https://www.fazcomex.com.br/comex/taxa-de-cambio-ptax/
- A mesma taxa serve para o ICMS (LC 87/1996, art. 14) e para CBS/IBS (LC 214, art. 70).
- **Para o simulador:** usar PTAX de venda do dia útil anterior como estimativa; o valor definitivo é o que a DUIMP calcular no registro. O câmbio do contrato de pagamento ao fornecedor é outro número (taxa do banco).

---

## 8. Comex Stat

- **Base:** `https://api-comexstat.mdic.gov.br` — sem autenticação. Documentação: https://api-comexstat.mdic.gov.br/docs · especificação OpenAPI: https://api-comexstat.mdic.gov.br/docs/doc.yaml
- **Dados:** estatísticas mensais de 1997 até o último mês fechado; valor FOB, peso líquido e quantidade estatística; na importação, também frete, seguro e CIF. São agregados: **não identificam importador nem exportador**.
- **Limites:** a documentação diz que valem os mesmos limites das telas do Comex Stat (tempo de execução e número de linhas) e recomenda os dados abertos para consultas grandes (https://www.gov.br/mdic/pt-br/assuntos/comercio-exterior/estatisticas/base-de-dados-bruta). Limite numérico de requisições: NÃO VERIFICADO (a resposta não trouxe cabeçalho de limite).

| Método e caminho | Função |
|---|---|
| `POST /general` | Consulta geral (exportação ou importação) |
| `GET /general/filters` · `/general/filters/{filter}` | Filtros disponíveis e seus valores |
| `GET /general/details` · `/general/metrics` | Detalhamentos (colunas) e métricas |
| `GET /general/dates/updated` · `/general/dates/years` | Última atualização e anos |
| `POST /cities` (+ `/cities/filters`, `/details`, `/metrics`) | Dados por município (produto só em SH4) |
| `POST /historical-data/` | Série 1989–1996 (nomenclatura antiga) |
| `GET /tables/ncm` · `/tables/ncm/{coNcm}` · `/tables/hs` · `/tables/countries` · `/tables/economic-blocks` · `/tables/ways` · `/tables/urf` · `/tables/uf` · `/tables/cities` · `/tables/classifications` · `/tables/product-categories` | Tabelas auxiliares |

Parâmetro comum: `?language=pt` (também `en` e `es`).

**Filtros e detalhamentos** (resposta real de `GET /general/filters`): `country`, `economicBlock`, `state`, `via`, `urf`, `ncm`, `subHeading` (SH6), `heading` (SH4), `chapter` (SH2), `section`, e classificações CGCE, CUCI e ISIC.

**Métricas** (resposta real): `metricFOB`, `metricKG`, `metricStatistic` (depende de filtro por NCM), `metricFreight`, `metricInsurance`, `metricCIF` (as três últimas só na importação).

**Chamada real (27/12/2026):** importações da NCM 4202.92.00 vindas da China, setembro a novembro de 2026.

```
POST https://api-comexstat.mdic.gov.br/general?language=pt
Content-Type: application/json
```
```json
{"flow":"import","monthDetail":true,
 "period":{"from":"2026-09","to":"2026-11"},
 "filters":[{"filter":"country","values":[160]},{"filter":"ncm","values":["42029200"]}],
 "details":["country","ncm"],
 "metrics":["metricFOB","metricKG","metricStatistic","metricFreight","metricInsurance","metricCIF"]}
```

Resposta (HTTP 200 em 0,93 s):

```json
{"data":{"list":[
 {"coNcm":"42029200","year":"2026","monthNumber":"11","country":"China",
  "ncm":"Outros artefatos, com a superfície exterior de folhas de plásticos ou de matérias têxteis",
  "metricFOB":"29818484","metricFreight":"6138963","metricInsurance":"24993","metricCIF":"35982440",
  "metricKG":"8462509","metricStatistic":"27381080"},
 {"coNcm":"42029200","year":"2026","monthNumber":"10","country":"China","ncm":"…",
  "metricFOB":"27650002","metricFreight":"5760465","metricInsurance":"20955","metricCIF":"33431422",
  "metricKG":"8045279","metricStatistic":"66391220"},
 {"coNcm":"42029200","year":"2026","monthNumber":"09","country":"China","ncm":"…",
  "metricFOB":"21534031","metricFreight":"3655858","metricInsurance":"17246","metricCIF":"25207135",
  "metricKG":"6253741","metricStatistic":"21776448"}
]},"success":true,"message":null,"processo_info":null,"language":"pt"}
```

- Os números vêm como **texto**; valores em US$ e kg. A unidade estatística da NCM vem de `GET /tables/ncm?search=42029200` → `{"noNCM":"Outros artefatos…","unit":"NUMERO (UNIDADE)","coNcm":"42029200"}`.
- Códigos de país (reais): `GET /tables/countries?search=china` → `{"id":"160","text":"China"}`; `search=Índia` → `{"id":"361","text":"Índia"}` (a busca exige o acento).
- `GET /general/dates/updated` → `{"data":{"updated":"2026-12-04","year":"2026","monthNumber":"11"}}`.
- Uso típico no sistema: preço médio de referência por NCM e origem (FOB ÷ quantidade estatística ou ÷ kg) e frete médio (frete ÷ kg).

---

## 9. APIs de rastreamento de contêiner

| Serviço | O que entrega | Preço de entrada | Armadores asiáticos | Fonte |
|---|---|---|---|---|
| **ShipsGo** | Marcos (reservado, embarcado, navegando, chegou, descarregado, não liberado, saída do portão), ETA, navio e viagem, portos, transbordos, atraso, posição (latitude e longitude), CO₂; webhooks a cada novo status, marco ou ETA; API v2 com chave | 3 créditos grátis no cadastro; 1 crédito por embarque criado (contêiner, MBL ou AWB), cobrado uma vez; consultas (GET), webhooks, painel e e-mails não gastam crédito; exemplo publicado de 500 créditos por US$ 1.000 (cerca de US$ 2 por embarque), créditos valem 1 ano; há uma taxa única de uso da API "conforme volume", sem valor publicado | "160+"; no diretório: COSCO, OOCL, Evergreen, Yang Ming, Wan Hai, SITC, PIL, ONE, HMM, ZIM, além de MSC, Maersk, CMA CGM e Hapag-Lloyd | https://shipsgo.com/pricing · https://help.shipsgo.com/article/55-api-usage-pricing · https://shipsgo.com/ocean/container-tracking-api · https://shipsgo.com/ocean/carriers |
| **SeaRates** | Eventos, rota, mapa, ETA preditiva, transbordos, dados de demurrage | Tela web: 1 embarque/mês sem cadastro; 5 com cadastro; Pro US$ 29/mês (10), Pro+ US$ 99 (50), Ultra US$ 279 (150); 15% de desconto anual. **API é contratada à parte**; webhooks NÃO VERIFICADOS | "600+" declarados; nomes NÃO VERIFICADOS | https://searates.com/pricing/tracking-system |
| **JSONCargo** | Rastreio de contêiner, API de BL, navio, porto, localizador de terminal | Sem plano grátis. Mariner € 99/mês (1.000 chamadas; teste de 1 semana a € 9); Navigator € 199 (2.500); Admiral € 349 (5.000). Cobra **por chamada** (consulta periódica): 500 contêineres consultados 3 vezes por semana ≈ 6.495 chamadas/mês. Webhooks não mencionados | COSCO, ONE e Evergreen listados; OOCL NÃO VERIFICADO | https://jsoncargo.com/pricing |
| **Vizion** | Eventos padronizados (códigos DCSA), webhook com atualizações várias vezes ao dia, eventos de AIS; ETA ajustada "em breve"; posição do navio só no plano Professional | Plano Core a US$ 119/mês ou US$ 399/mês (a página mostra os dois valores, sem dizer qual vale); Professional sob consulta; teste grátis NÃO VERIFICADO | Cobertura declarada de 98% a 99% dos embarques; nomes NÃO VERIFICADOS | https://vizionapi.com/container-tracking/pricing · https://docs.vizionapi.com/docs/plans |
| **Terminal49** | Marcos, ETA, dados de terminal (retenções, último dia livre, localização no pátio), trilhos; webhooks | Chave gratuita para até 10 contêineres ativos, mas leitura por API e webhooks só no plano pago ou no teste de 7 dias; preço por contêiner não publicado. (Uma página de ajuda fala em plano grátis de 50 embarques por mês: informação conflitante.) | 35+ armadores; **foco em importação nos EUA e Canadá** (terminais e ferrovias de lá). Pouco útil para destino Brasil | https://terminal49.com/api-pricing · https://terminal49.com/docs/api-docs/useful-info/pricing.md · https://help.terminal49.com/articles/4521107167-lite-plan |
| **Portcast** | NÃO VERIFICADO | NÃO VERIFICADO | NÃO VERIFICADO | — |

**Recomendação:** começar pelo ShipsGo — paga por embarque (não por consulta), tem webhook e lista os armadores chineses. Limites de requisição do ShipsGo: NÃO VERIFICADO.

---

## 10. Órgãos anuentes relevantes para brindes

### 10.1 Regra geral

- O que decide é a **NCM mais os atributos** que a empresa declara no Catálogo de Produtos. Conforme a resposta, o tratamento administrativo dispensa, alerta, exige LPCO ou impede o registro.
- O sistema deve: (1) ler o arquivo público de atributos por NCM (seção 4.7) para saber o que cada produto precisa declarar e a qual órgão; (2) com credencial, chamar a simulação de tratamento administrativo (seção 4.4) antes de fechar cada compra.
- A existência de um atributo de um órgão **não** significa, sozinha, que há LPCO: vários atributos têm opção de dispensa ("Produtos dispensados de controle pelo Inmetro", "Não se aplica (produto não sujeito à fiscalização sanitária)").

### 10.2 Atributos obrigatórios na importação, por NCM (arquivo público, versão 372, 27/12/2026)

| NCM | Produto típico | Atributos obrigatórios e órgão |
|---|---|---|
| 3924.10.00 | Copos, squeezes e utensílios de mesa de plástico | Categoria de produto [Anvisa]; Finalidade da importação [Anvisa] |
| 3923.30.90 | Garrafas e frascos de plástico | Tipo [Anvisa]; Categoria de produto [Anvisa]; Finalidade [Anvisa]; Finalidade do cilindro [Inmetro]; Referência de licenciamento [Inmetro] |
| 3926.90.90 | Outras obras de plástico (chaveiros etc.) | Categoria de produto [Anvisa]; "Para acondicionar alimento de uso humano" [Anvisa]; Finalidade [Anvisa]; Detalhamento [Min. Defesa]; Produto controlado pelo Exército [DFPC] |
| 4202.12.20 · 4202.22.20 | Malas, pastas e bolsas de plástico ou têxtil | Detalhamento "confeccionado ou não a partir de animais silvestres" [Ibama] |
| 4202.92.00 | Mochilas, sacolas, necessaires | Detalhamento animais silvestres [Ibama]; "Estojo de uso escolar?" [Inmetro/Receita]; Referência de licenciamento [Inmetro] |
| 4820.10.00 | Cadernos, agendas, blocos | Nenhum |
| 6109.10.00 | Camisetas de algodão | Nenhum |
| 6307.90.90 | Outros artefatos têxteis | Categoria de produto e Finalidade [Anvisa]; Detalhamento [Min. Defesa]; Produto controlado pelo Exército [DFPC] |
| 6505.00.90 | Bonés | Detalhamento couro de animais silvestres [Ibama] |
| 6601.99.00 | Guarda-chuvas | Nenhum |
| 6911.10.10 · 6912.00.00 | Louça de porcelana e canecas de cerâmica | Nenhum |
| 7013.37.00 | Copos de vidro | Nenhum |
| 7323.93.00 · 7615.10.00 | Utensílios de inox e de alumínio | Tipo de utensílio de cozinha (panela de pressão ou outros) [Inmetro]; Referência de licenciamento [Inmetro] |
| 8470.10.00 | Calculadoras | Nenhum |
| 8471.60.53 | Mouse | Nenhum |
| 8504.40.10 | Carregadores | Detalhamento (5 opções, entre elas carregador de pilhas e carregador com saída de extra baixa tensão até 250 V) [Inmetro]; Referência de licenciamento (8 opções) [Inmetro] |
| 8507.60.00 | Baterias de íon de lítio (onde costuma cair o power bank) | Detalhamento (fotovoltaica ou outros) [Inmetro]; Referência de licenciamento [Inmetro]; Categoria de produto e Finalidade [Anvisa] |
| 8513.10.10 | Lanternas | Detalhamento (lanterna infantil ou outros) [Inmetro]; Referência de licenciamento [Inmetro] |
| 8517.62.77 | Aparelhos de transmissão sem fio | Categoria de produto e Finalidade [Anvisa] |
| 8518.21.00 | Alto-falante único em caixa | Categoria de produto e Finalidade [Anvisa] |
| 8518.22.00 | Alto-falantes múltiplos | Nenhum |
| 8518.30.00 | Fones de ouvido | Detalhamento (condução óssea ou outros) [Min. Defesa] |
| 8523.51.10 | Pen drives | Categoria de produto e Finalidade [Anvisa] |
| 9102.11.10 | Relógios de pulso | Pulseira de couro de animal silvestre [Ibama] |
| 9405.42.00 | Luminárias LED | Detalhamento [Inmetro]; Referência de licenciamento [Inmetro] |
| 9503.00.80 · 9503.00.99 | Brinquedos | Detalhamento (lista de tipos de brinquedo) [Inmetro]; Referência de licenciamento [Inmetro]; em 9503.00.99 também Produto controlado pelo Exército [DFPC] |
| 9504.90.90 | Jogos | Tipos de jogos [Inmetro]; Referência de licenciamento [Inmetro] |
| 9506.62.00 | Bolas infláveis | Destaque [Inmetro]; Referência de licenciamento [Inmetro] |
| 9608.10.00 | Canetas esferográficas | Detalhamento (uso escolar ou outros) [Inmetro]; Referência de licenciamento [Inmetro] |
| 9609.10.00 | Lápis | Detalhamento (uso escolar ou outros) [Inmetro]; Referência de licenciamento [Inmetro] |
| 9613.10.00 | Isqueiros a gás | Detalhamento (acendedor elétrico de fogão ou outros) [Inmetro]; Referência de licenciamento [Inmetro] |
| 9617.00.10 | Garrafas térmicas | Nenhum |
| 3304.99.90 | Cosméticos | Categoria de produto e Finalidade [Anvisa]; Protocolo de Montreal (CFC) [Ibama] |
| 3401.11.90 | Sabonetes | Categoria de produto e Finalidade [Anvisa] |

A classificação fiscal de cada produto real precisa ser confirmada por despachante; a tabela mostra a exigência **da NCM**, não diz em que NCM cada brinde cai.

Valores dos atributos mais frequentes:

- **Referência de licenciamento Inmetro** (`ATT_13200`): 01 produtos sujeitos a registro de objeto; 02 registro de objeto por lote; 03 amostras, uso próprio, retorno em garantia, drawback e similares; 04 produtos dispensados de controle pelo Inmetro. A variante `ATT_13241` acrescenta: 05 Programa Brasileiro de Etiquetagem sem registro; 06 certificação compulsória sem registro; 07 certificação compulsória por lote sem registro; 08 instrumentos de medição regulamentados.
- **Categoria de produto – Catálogo Anvisa** (`ATT_14545`): 99 não se aplica (produto não sujeito à fiscalização sanitária); 80 alimento; 81 cosmético, higiene e perfume; 82 dispositivo médico; 83 medicamento; 86 saneante; 89 mamadeiras, bicos, chupetas, mordedores; entre outros.
- **Finalidade da importação – Anvisa** (`ATT_14783`): 32 opções; entre elas 14 "não sujeita à intervenção sanitária" e 3 "comercial".

### 10.3 Por órgão

**Anatel**

- O Ato Anatel nº 18.086, de 25/11/2025, redefiniu o procedimento de importação de produtos de telecomunicações e substituiu o Ato 4.521/2021; a agência passou a atuar na importação a partir de maio de 2026. Segundo resumos de terceiros (não li o ato): exige homologação antes da importação para produtos da lista de referência, informar o número do certificado na declaração, e só o titular do certificado ou seu representante pode importar; há exceções para amostras destinadas a ensaio. https://teletime.com.br/27/11/2025/anatel-atualiza-procedimentos-de-importacao-de-produtos-de-telecom/ · https://www.tuvsud.com/en/knowledge-hub/technical-updates/consumer-products-and-retail-essentials/brazil-establishes-new-import-procedure-for-telecommunications-products-under-siscomex
- **Oficial:** a Notícia Siscomex Importação nº 047/2026 (21/5/2026) colocou sob **monitoramento** da Anatel (tratamento administrativo I1191), desde 1º/6/2026, as NCM 8504.40.10 (carregadores), 8506 (pilhas e baterias), 8517.1 (telefones), 8517.6 (aparelhos de transmissão ou recepção de voz, imagem ou dados, com ou sem fio — onde costumam cair itens Bluetooth e Wi-Fi), 8526.92.00, 8528.7, 8543.70.11 e cabos 8544.20.00, 8544.42.00, 8544.49.00 e 8544.70. A notícia fala em monitoramento, não em LPCO. Bases citadas: Resolução 715/2019, Ato 7.280/2020 e Ato 18.086/2025. https://www.gov.br/siscomex/pt-br/noticias/noticias-siscomex-importacao/Comunicados/importacao-no-2026-047
- **Oficial:** no arquivo público de atributos não há nenhum atributo da Anatel (seção 4.7).
- **Oficial:** carregadores e baterias de celular vendidos no Brasil devem ser homologados. https://www.gov.br/anatel/pt-br/regulado/certificacao-de-produtos/orientacoes-para-uso-seguro-de-telefones-celulares-e-seus-acessorios
- Power bank e fone Bluetooth: obrigação de homologação para **venda** é o esperado (há registros de multas e de homologações de power banks na imprensa), mas **NÃO VERIFICADO** em ato oficial nesta pesquisa. Note que a NCM 8507.60.00 não está na lista de monitoramento da Notícia 047/2026.

**Inmetro**

- Anui em LPCO de produtos com regulamentação compulsória sujeitos a licenciamento não automático (Lei 9.933/1999; Portaria Inmetro 159/2021). Pedido no sistema Orquestra (processo P070) e depois no módulo LPCO do Portal Único. https://www.gov.br/inmetro/pt-br/assuntos/regulamentacao/anuencia-para-importacao
- Modelos de LPCO (fonte secundária): I00013 certificação compulsória (validade de 2 anos); I00014 registro de objeto (4 anos); I00015 Programa Brasileiro de Etiquetagem (180 dias); I00016 instrumentos com aprovação de modelo (4 anos). https://www.fazcomex.com.br/npi/lpco-nas-importacoes-inmetro/
- Página de serviço: taxa de R$ 53,53; prazo médio de cerca de 16 dias corridos; documentos conforme o caso (certificado do organismo certificador, número de registro no Inmetro ou catálogo técnico). A página ainda descreve o fluxo com LI. https://www.gov.br/pt-br/servicos/obter-anuencia-para-importacao
- **Brinquedos:** Portaria Inmetro 302/2021; a Notícia Siscomex Importação 070/2026 incluiu, desde 13/7/2026, o valor 98 "outros brinquedos regulamentados" no atributo de detalhamento da NCM 9503.00.80. https://www.gov.br/siscomex/pt-br/noticias/noticias-siscomex-importacao/Comunicados/importacao-no-2026-070
- **Artigos escolares:** confirmados atributos do Inmetro com opção "de uso escolar" em canetas (9608.10.00), lápis (9609.10.00) e estojos (4202.92.00). Se a resposta for "uso escolar", espera-se exigência de registro; a simulação confirma.
- **Power bank / bateria de lítio (8507.60.00) e carregadores (8504.40.10):** confirmados atributos obrigatórios do Inmetro. Qual resposta gera LPCO: NÃO VERIFICADO (simular).
- **Risco para brindes:** um item promocional com apelo infantil pode ser tratado como brinquedo. Critério de enquadramento: NÃO VERIFICADO.

**Anvisa**

- Norma de importação: RDC 81/2008 e alterações. Cosméticos, alimentos, saneantes e dispositivos médicos são produtos sujeitos à intervenção sanitária (Lei 9.782/1999, art. 8º).
- **Garrafas, copos e utensílios de plástico (3924.10.00, 3923.30.90, 3926.90.90):** a NCM tem atributos obrigatórios da Anvisa, com opção "não se aplica (produto não sujeito à fiscalização sanitária)" e finalidade "não sujeita à intervenção sanitária"; em 3926.90.90 há a pergunta "Para acondicionar alimento de uso humano". Garrafa térmica (9617.00.10), copo de vidro (7013.37.00) e caneca de cerâmica (6912.00.00) **não** têm atributo da Anvisa. Se artigo em contato com alimento exige LPCO da Anvisa quando declarado como tal: NÃO VERIFICADO (simular). Mesmo sem anuência, o material precisa cumprir os regulamentos sanitários de materiais em contato com alimentos.
- Produto que por concepção não é sanitário, mas cuja NCM está marcada para a Anvisa, segue o código de assunto 90368 (antigo 9818): petição com termo de responsabilidade, sem autorização de funcionamento do importador e sem taxa de fiscalização (material de webinar da Anvisa de 2023; pode ter mudado com a DUIMP). https://www.gov.br/anvisa/pt-br/assuntos/educacaoepesquisa/webinar/importacao-e-exportacao/arquivos/Webinarimportaonosujeitaintervenosanitria_final_.pdf
- **Cosméticos:** exigem produto regularizado e procedimento próprio de importação; detalhes (autorização de funcionamento, notificação ou registro, modelo de LPCO): NÃO VERIFICADO. https://www.gov.br/pt-br/servicos/solicitar-licenciamento-de-importacao-de-produto-sujeito-a-vigilancia-sanitaria-por-meio-de-li-lpco-duimp

**Ibama**

- Não estava na pergunta, mas aparece em muitos itens de brinde: bolsas, mochilas, bonés e relógios têm atributo obrigatório sobre couro ou partes de animais silvestres. A resposta usual ("não confeccionado") deve dispensar; confirmar na simulação.

**MAPA**

- Não alcança o brinde típico. Atenção a embalagens e suportes de madeira (paletes), sujeitos a controle fitossanitário: a Notícia Siscomex Importação 116/2026 abriu consulta pública sobre um programa de conformidade, e a 114/2026 trata do procedimento do Mapa depois do desligamento da DI. Itens de origem vegetal ou animal (bambu, madeira, couro): regras específicas NÃO VERIFICADAS. https://www.gov.br/siscomex/pt-br/noticias/noticias-siscomex-importacao

**Exército (DFPC) e Ministério da Defesa**

- Aparecem em NCM genéricas (3926.90.90, 6307.90.90, 9503.00.99, 8518.30.00) com pergunta do tipo "produto controlado pelo Exército?". Para brinde comum a resposta é "não".

---

## 11. Fórmulas consolidadas para o simulador

Entradas: valor FOB, frete e seguro internacionais (em moeda estrangeira), taxa de câmbio (seção 7.3), NCM, UF e município de destino, modal, número de adições, despesas de destino.

**Comum aos dois regimes**

- VA = (FOB + frete + seguro + carga/descarga/manuseio fora do País) × taxa de câmbio
- II = VA × alíq. II
- AFRMM = 8% × frete marítimo em R$ (só marítimo)
- Taxa Siscomex = 115,67 + soma das adições pela tabela 1.4

**Até 28/2/2027**

- IPI = (VA + II) × alíq. IPI
- PIS = VA × 2,1%; COFINS = VA × (9,65% + adicional, se a NCM estiver na lista)
- Base ICMS = (VA + II + IPI + PIS + COFINS + Taxa Siscomex + AFRMM + demais despesas aduaneiras) ÷ (1 − alíq. ICMS); ICMS = Base ICMS × alíq. ICMS

**De 1º/3/2027 a 31/12/2028**

- IPI = (VA + II) × alíq. IPI — zero, salvo NCM na lista da Zona Franca (lista final pendente)
- Base CBS/IBS = VA + II + Taxa Siscomex + AFRMM (+ Imposto Seletivo e direitos de defesa comercial, se houver)
- CBS = Base × 10,4%; IBS = Base × 0,1%
- Base ICMS = (VA + II + IPI + Taxa Siscomex + AFRMM + demais despesas aduaneiras [+ CBS + IBS, **se** os estados exigirem — ponto em aberto]) ÷ (1 − alíq. ICMS); ICMS = Base ICMS × alíq. ICMS

Fora dos tributos (custos a estimar, não pesquisados aqui): capatazia e armazenagem no destino, honorários de despachante, frete interno, taxas de LPCO, demurrage, câmbio do banco.

---

## 12. Limites desta pesquisa

- **Lidos ou chamados diretamente em 27/12/2026:** documentação e especificações OpenAPI do Portal Único; arquivo público de NCM; arquivo público de atributos por NCM; PTAX (Olinda); CSV de fechamento do Banco Central; Comex Stat; comunicado do Comitê Gestor do IBS; notícias Siscomex Importação citadas; texto das leis e decretos no Planalto e na Câmara (por trechos).
- **APIs com login do Portal Único:** não chamadas. Campos e exemplos vêm da documentação; o comportamento real pode diferir.
- **Só fonte secundária:** faixas da Taxa Siscomex; Portaria Coana 180/2026 (dólar de referência do Radar); conteúdo do Ato Anatel 18.086/2025; regra prática da PTAX do dia útil anterior; modelos de LPCO do Inmetro; número e data dos regulamentos da CBS e do IBS; detalhes do acordo no STF além do comunicado oficial.
- **Textos legais em reprodução:** IN RFB 1.984/2020, IN RFB 1.861/2018, IN RFB 2.292/2025 e Portaria Coana 72/2020 foram lidas em site de legislação privado, não no portal de normas da Receita.
- **Inferências do pesquisador, marcadas no texto:** vigência do adicional de 0,4% da COFINS só em janeiro e fevereiro de 2027; IPI a zero a partir de 1º/3/2027; leitura das colunas e dos tipos A e B do CSV do Banco Central.
- **Pontos que mudam rápido e devem ser reconferidos antes de programar:** referendo do STF; sanção da lei do Imposto Seletivo; decreto da lista do IPI; CBS/IBS na base do ICMS; versão dos atributos por NCM (muda toda semana).
