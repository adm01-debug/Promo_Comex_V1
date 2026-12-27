# Motor de custo de importação — contrato

Especificação do cálculo que responde "quanto custa, por unidade, trazer este produto". O motor é uma função pura em TypeScript, em `packages/motor-custo`, usada pelo front e pelas funções de borda. Não lê banco nem relógio: recebe tudo por parâmetro e devolve o resultado com a memória de cálculo. As fontes das regras estão em `pesquisa/09_tributos_reforma_e_apis_oficiais.md` e `pesquisa/05_portos_estados_incentivos.md`.

Aviso que o sistema mostra em toda simulação: o cálculo é estimativa para decisão de compra; o valor devido é o da declaração registrada pelo despachante. Parâmetro fiscal sem conferência há mais de 90 dias aparece em amarelo.

## 1. Princípios

1. Nenhum número fixo no código: alíquota, percentual, faixa e taxa vêm de `ncm_aliquota`, `parametro_fiscal`, `icms_uf`, `beneficio_fiscal_uf` e `medida_defesa_comercial`, sempre pela vigência na `data_referencia`.
2. A `data_referencia` escolhe o regime tributário em `regime_tributario`. Hoje há dois regimes com fórmula: `PRE_REFORMA`, até 28/02/2027, e `TRANSICAO_2027`, a partir de 01/03/2027. Os regimes de 2029 a 2032 e de 2033 ficam cadastrados com a mesma fórmula da transição e parâmetros a preencher quando a regulamentação sair.
3. Aritmética decimal (biblioteca `decimal.js`), nunca ponto flutuante. Cada tributo é arredondado a centavos, meio para cima, no total da adição.
4. Cada linha da memória de cálculo traz: descrição, fórmula escrita, valores usados, resultado, parâmetro de origem com vigência e base legal.
5. O que a lei ainda não definiu vira opção explícita de entrada, com o padrão declarado aqui, e aparece nos avisos do resultado.

## 2. Entradas

```
data_referencia: date
regime: codigo do regime (derivado da data; pode ser forçado para simular)
empresa: { regime_tributario: simples_nacional|lucro_presumido|lucro_real, uf, contribuinte_icms }
modalidade: direta|conta_e_ordem|encomenda
trading?: { uf, taxa_administracao_pct, base_taxa, taxa_minima_brl, repasse_beneficio_pct }
beneficio?: { tipo, carga_efetiva_interna_pct, carga_efetiva_interestadual_pct, antecipacao_pct, taxa_fundo_pct, aliquota_destacada_interna_pct? }
uf_importador, uf_destino
modal: maritimo_fcl|maritimo_lcl|aereo|courier
incoterm, moeda
taxas_cambio: { USD: taxa, CNY: taxa, EUR: taxa }   (reais por unidade de cada moeda usada; todo valor de entrada vem com a sua moeda)
preco_inclui_frete: boolean    (verdadeiro em CFR, CIF, CPT, CIP e nos de entrega)
preco_inclui_seguro: boolean   (verdadeiro só em CIF, CIP e nos de entrega; em CFR e CPT o seguro é por nossa conta)
itens[]: { id, ncm, quantidade, preco_unitario, peso_bruto_kg, peso_liquido_kg, cbm,
           aliquotas: { ii, ipi, pis, cofins, cofins_adicional, icms, fcp, cbs, ibs, is },
           antidumping?: { tipo: especifica|ad_valorem, valor, unidade },
           preco_nacional_ref_brl?, preco_venda_brl? }
frete_internacional, seguro_internacional  (cada um com a sua moeda; o frete real é sempre informado, mesmo quando já está no preço)
despesas_no_exterior_ate_destino            (entram no valor aduaneiro)
despesas[]: { categoria, valor, moeda, base_rateio, entra_na_base_icms: boolean, recuperavel: boolean }
parametros: { afrmm_pct, tus_base, tus_faixas[], pis_pct, cofins_pct, cbs_pct, ibs_pct, iof_cambio_pct, seguro_padrao_pct, icms_interestadual_importado_pct }
opcoes: { cbs_ibs_na_base_icms: boolean (padrão false), ipi_residual: boolean por item (padrão pela lista), agrupar_adicoes: boolean (padrão true) }
calendario: { data_pedido, pct_sinal, prazo_producao_dias, transit_dias, despacho_dias, margem_embarque_dias }
```

O motor recebe o antidumping já escolhido. Quem o escolhe é `calcular-custo`, pelo país de origem: o corpo e a simulação levam `origem_id` (local de embarque) e, quando o país de origem da mercadoria é outro, `pais_origem_id`. Sem nenhum dos dois, a função calcula sem antidumping e avisa que a conta pode estar incompleta. `ganho_fiscal_proprio` é o da importação direta com benefício (caso H); `ganho_fiscal_repassado`, o da encomenda.

## 3. Passos do cálculo

### 3.1 Comum aos regimes

1. **Valor da mercadoria por item** = quantidade × preço unitário.
2. **Frete e seguro por item**: rateio do frete por peso bruto e do seguro por valor, salvo base informada. Ordem de reserva quando falta a medida da base em algum item: a base indicada, depois valor, depois quantidade; o resultado avisa qual base foi usada. Se o seguro não foi informado, usar `seguro_padrao_pct` sobre mercadoria mais frete e avisar.
3. **Valor aduaneiro (VA)** = mercadoria + frete internacional + seguro + despesas no exterior até o porto ou aeroporto de descarga, cada parcela convertida pela taxa da sua moeda em `taxas_cambio`. Com `preco_inclui_frete`, o frete não é somado de novo; com `preco_inclui_seguro`, o seguro não é somado de novo. A capatazia e as demais despesas em território nacional não entram.
4. **Adições**: itens com o mesmo NCM e as mesmas alíquotas formam uma adição quando `agrupar_adicoes` é verdadeiro.
5. **Imposto de importação** = VA × alíquota de II.
6. **Antidumping**: específico = valor × quantidade na unidade da medida (quilo líquido ou unidade) × taxa de câmbio; ad valorem = VA × percentual.
7. **AFRMM** = `afrmm_pct` × frete internacional em reais. Só nos modais marítimos. Incide sobre o frete real também quando ele já está no preço (CIF, CFR): por isso o frete é sempre informado.
8. **Taxa Siscomex** = `tus_base` + soma do valor de cada adição pelas faixas de `tus_faixas`. Rateada pelos itens por valor aduaneiro.

### 3.2 Regime `PRE_REFORMA`

9. **IPI** = (VA + II) × alíquota de IPI.
10. **PIS-Importação** = VA × alíquota de PIS.
11. **COFINS-Importação** = VA × (alíquota de COFINS + adicional, quando o NCM tiver adicional).
12. **Base do ICMS** = (VA + II + IPI + PIS + COFINS + antidumping + Taxa Siscomex + AFRMM + despesas marcadas `entra_na_base_icms`) ÷ (1 − alíquota de ICMS − FCP).
13. **ICMS** = base × alíquota de ICMS. **FCP** = base × percentual de FCP.

### 3.3 Regime `TRANSICAO_2027`

9. **IPI** = (VA + II) × alíquota de IPI, só para item com `ipi_residual`; zero nos demais.
10. **Imposto Seletivo** = conforme alíquota do item; zero para brindes típicos.
11. **Base da CBS e do IBS** = VA + II + Imposto Seletivo + Taxa Siscomex + AFRMM + antidumping.
12. **CBS** = base × `cbs_pct`. **IBS** = base × `ibs_pct`.
13. **Base do ICMS** = (VA + II + IPI + antidumping + Taxa Siscomex + AFRMM + despesas marcadas + [CBS + IBS, se `cbs_ibs_na_base_icms`]) ÷ (1 − alíquota de ICMS − FCP).
14. **ICMS** e **FCP** como no regime anterior.

### 3.4 ICMS conforme o estado e o benefício

- O ICMS da importação é do estado do importador de registro: da própria empresa na importação direta; do adquirente na conta e ordem; da trading na encomenda. O porto de descarga não muda o ICMS.
- Sem benefício: vale o cálculo dos passos 12 a 14 com a alíquota interna do estado do importador.
- Com benefício estadual (importador estabelecido no estado do benefício), mudam duas coisas:
  - **Caixa**: o ICMS no desembaraço é `antecipacao_pct` × base do ICMS, ou zero quando só há diferimento.
  - **Custo**: ganho fiscal = (alíquota destacada na saída − carga efetiva − fundos) × valor de saída. A alíquota destacada é `icms_interestadual_importado_pct` (4%) na saída para outro estado e, na saída dentro do estado, a alíquota que o regime manda destacar (`aliquota_destacada_interna_pct` do benefício; vazia, o ganho é zero, com aviso: nunca use a alíquota interna cheia); a carga efetiva é a correspondente. É a fórmula da pesquisa 05, seção 7. O ganho **diminui** o custo líquido; nunca some a carga efetiva como custo, porque o ICMS da saída não aparece no cenário sem benefício.
- Custo líquido com benefício = custo líquido do mesmo cenário sem benefício − ganho fiscal. Ganho negativo é possível e aparece como perda.
- Valor de saída = preço de venda informado × quantidade; sem preço, custo líquido sem benefício ÷ (1 − alíquota destacada), com aviso de que é estimado.
- Empresa do Simples Nacional não usa estes benefícios na importação direta: o motor recusa a combinação. Na encomenda o benefício é da trading e pode existir.
- Tipos `financiamento` (FUNDAP) e `quitacao_com_precatorio` (Alagoas) não reduzem a alíquota: o ganho vem do prazo ou do deságio, que o motor não calcula. O cenário sai com ganho zero e aviso.
- Venda a consumidor final de outro estado, comum em brinde, tem diferencial de alíquota: o motor avisa que o ganho pode sumir.

### 3.5 Modalidades com trading

- **Conta e ordem**: os tributos federais são os mesmos; soma-se a taxa de administração da trading (`taxa_administracao_pct` × base, respeitado o mínimo). A empresa é quem paga o exterior.
- **Encomenda**: a trading compra e revende. Nota de venda = (custo líquido da trading + margem) ÷ (1 − alíquota destacada + (alíquota destacada − carga efetiva − fundos) × `repasse_beneficio_pct`). A margem é a taxa da trading. Sem benefício, o termo do repasse é zero.
- O custo líquido da empresa é a nota menos o crédito de ICMS que ela toma na entrada (a alíquota destacada; zero para Simples ou não contribuinte). PIS e COFINS seguem o regime da empresa pela tabela 3.7: no lucro presumido e no Simples não voltam, e o custo tem de mostrá-los. A conferir com o contador.
- **Ganho repassado** = (alíquota destacada − carga efetiva − fundos) × nota de venda × `repasse_beneficio_pct`. Só existe na encomenda: na conta e ordem o ICMS é do estado do adquirente e o benefício da trading não vale.
- O resultado mostra em linhas separadas: taxa da trading, ganho fiscal repassado, frete interno adicional do estado de desembaraço até a sede, e o risco fiscal associado (texto vindo de `beneficio_fiscal_uf.riscos_md`).
- Este trecho é modelo de comparação entre cenários, não apuração fiscal: o resultado traz o aviso "validar com o contador antes de decidir".

### 3.6 Despesas

Lista padrão que o simulador pré-preenche e o usuário edita: capatazia no destino, liberação do conhecimento, desconsolidação (carga fracionada), armazenagem (percentual sobre o CIF por período, pelas tarifas do terminal), escaneamento, honorários do despachante, taxa do sindicato dos despachantes, transporte do porto ao armazém, seguro do transporte interno, inspeção na origem, amostras, licenças e certificações, tarifa e diferença de taxa no câmbio, IOF do câmbio (pelo parâmetro), taxa da trading. Cada despesa tem moeda, base de rateio e as marcas `entra_na_base_icms` e `recuperavel`.

### 3.7 Tributos recuperáveis

O resultado traz dois custos: o **desembolso** e o **custo líquido**, que desconta o que a empresa recupera como crédito.

| Tributo | Simples Nacional | Lucro presumido | Lucro real |
| --- | --- | --- | --- |
| ICMS da importação | não | sim, se contribuinte | sim, se contribuinte |
| IPI | não | sim, na revenda com débito de IPI | sim, na revenda com débito de IPI |
| PIS e COFINS (até 28/02/2027) | não | não | sim, exceto o adicional |
| CBS e IBS (a partir de 01/03/2027) | parâmetro, padrão não | parâmetro, padrão sim | parâmetro, padrão sim |
| II, AFRMM, Taxa Siscomex, antidumping | não | não | não |

A tabela é o padrão das marcas `recuperavel_*` em `tributo`; o administrador ajusta com o contador.

### 3.8 Rateio e custo por unidade

- Cada tributo já nasce por adição e é distribuído pelos itens da adição por valor aduaneiro.
- Resíduo: cada parte é arredondada a centavos; o centavo que sobra ou falta vai para o item de maior valor aduaneiro da adição (empate: o de menor ordem). A soma das partes é sempre igual ao total. A função do banco `ratear_custos_processo` usa a mesma regra.
- Cada despesa é distribuída pela base indicada: valor, peso bruto, volume ou quantidade.
- **Custo por unidade** = (mercadoria + frete + seguro + tributos + despesas do item) ÷ quantidade. **Custo líquido por unidade** desconta os recuperáveis.
- **Fator de nacionalização** = custo total ÷ valor da mercadoria em reais. Só compara cenários do mesmo incoterm: em CIF o frete já está no valor da mercadoria.
- **Economia** = (preço nacional de referência − custo líquido por unidade) ÷ preço nacional de referência.
- **Margem** = (preço de venda − custo líquido por unidade) ÷ preço de venda.

### 3.8.1 Entradas recusadas

O motor recusa, com mensagem dizendo o que falta, em vez de calcular errado: item com quantidade zero ou preço zero (amostra sem valor comercial tem fluxo próprio, fora do simulador); peso líquido obrigatório quando o NCM do item tem direito antidumping por quilo; moeda sem taxa em `taxas_cambio`; item sem NCM.

### 3.9 Calendário de desembolso

A partir de `calendario`, o motor devolve a lista de saídas de caixa com data e valor: sinal na data do pedido; saldo na data da cópia do conhecimento (pedido + produção + `margem_embarque_dias`, padrão 10); frete e seguro no embarque; tributos e Taxa Siscomex na data prevista do registro; ICMS no desembaraço; despesas de destino e transporte na retirada.

### 3.10 Avisos

O motor devolve avisos quando: o NCM tem exigência de órgão; há antidumping; o valor aduaneiro estoura o saldo do Radar informado; a data cai em regime diferente do atual; a base de rateio indicada não pôde ser usada e outra entrou no lugar; algum parâmetro está sem conferência recente; a opção `cbs_ibs_na_base_icms` muda o resultado em mais de 1%; a carga não ocupa 70% do contêiner (avaliar carga fracionada) ou passa de 100%; o seguro foi estimado.

## 4. Saída

```
{ regime, versao_motor, totais: { mercadoria_brl, frete_brl, seguro_brl, valor_aduaneiro, ii, ipi, pis, cofins, antidumping, is, cbs, ibs,
    taxa_siscomex, afrmm, base_icms, icms, fcp, despesas, taxa_trading, ganho_fiscal_proprio, ganho_fiscal_repassado,
    desembolso_total, recuperaveis, custo_liquido_total, fator_nacionalizacao },
  itens[]: { id, ...mesmos campos por item, custo_unitario, custo_unitario_liquido, economia_pct, margem_pct },
  adicoes[], desembolsos[], avisos[], memoria[] }
```

## 5. Casos de referência

As alíquotas dos casos são de teste, não as do NCM real. Entradas comuns: mercadoria US$ 10.000,00 (1.000 unidades); frete US$ 2.000,00; seguro US$ 50,00; taxa de câmbio 5,50; modal marítimo; uma adição; II 20%; ICMS 18%, sem FCP; AFRMM 8%; Taxa Siscomex R$ 115,67 + R$ 38,56 por adição; despesas de destino R$ 3.500,00 fora da base do ICMS.

**Caso A — regime `PRE_REFORMA`** (IPI 10%, PIS 2,1%, COFINS 9,65%)

| Linha | Valor (R$) |
| --- | --- |
| Valor aduaneiro | 66.275,00 |
| II | 13.255,00 |
| IPI | 7.953,00 |
| PIS | 1.391,78 |
| COFINS | 6.395,54 |
| AFRMM | 880,00 |
| Taxa Siscomex | 154,23 |
| Base do ICMS | 117.444,57 |
| ICMS | 21.140,02 |
| Total de tributos e taxas | 51.169,57 |
| Desembolso com as despesas | 120.944,57 |
| Custo por unidade | 120,94 |
| Custo líquido, lucro real (recupera ICMS, IPI, PIS e COFINS) | 84.064,23 |
| Custo líquido por unidade, lucro real | 84,06 |
| Custo líquido, lucro presumido (recupera ICMS e IPI) | 91.851,55 |
| Custo líquido por unidade, lucro presumido | 91,85 |

**Caso B — regime `TRANSICAO_2027`** (IPI zero, CBS 10,4%, IBS 0,1%)

| Linha | CBS e IBS fora da base do ICMS (R$) | CBS e IBS dentro da base do ICMS (R$) |
| --- | --- | --- |
| Base da CBS e do IBS | 80.564,23 | 80.564,23 |
| CBS | 8.378,68 | 8.378,68 |
| IBS | 80,56 | 80,56 |
| Base do ICMS | 98.249,06 | 108.565,21 |
| ICMS | 17.684,83 | 19.541,74 |
| Total de tributos e taxas | 40.433,30 | 42.290,21 |
| Desembolso com as despesas | 110.208,30 | 112.065,21 |
| Custo líquido (recupera CBS, IBS e ICMS) | 84.064,23 | 84.064,23 |

**Caso C — antidumping no regime `PRE_REFORMA`**: mesmo cenário do caso A, com direito específico de US$ 2,00 por quilo sobre 1.500 kg. Antidumping R$ 16.500,00; base do ICMS R$ 137.566,52; ICMS R$ 24.761,97; total de tributos e taxas R$ 71.291,52.

**Caso E — preço CIF**: mesmo cenário do caso A, com preço CIF de US$ 12.050,00 (a mercadoria de US$ 10.000,00 mais o frete e o seguro), `preco_inclui_frete` e `preco_inclui_seguro` verdadeiros e frete real informado de US$ 2.000,00. O resultado é idêntico ao do caso A em todas as linhas: valor aduaneiro R$ 66.275,00 e AFRMM R$ 880,00. Com frete informado zero, o AFRMM sairia zero e o custo, subestimado.

**Caso F — duas moedas**: mercadoria de CNY 70.000,00 a 0,7800; frete de US$ 2.000,00 e seguro de US$ 50,00 a 5,50. Valor aduaneiro = 54.600,00 + 11.000,00 + 275,00 = R$ 65.875,00.

**Caso G — resíduo**: adição com três itens de valor aduaneiro R$ 100,00, R$ 100,00 e R$ 100,01 e II de 20% (R$ 60,00 no total da adição). As partes arredondadas dão 20,00, 20,00 e 20,00; a soma já fecha. Com valor aduaneiro de R$ 33,33, R$ 33,33 e R$ 33,34 e II de 10% (R$ 10,00), as partes dão 3,33, 3,33 e 3,33: falta um centavo, que vai para o terceiro item (maior valor aduaneiro): 3,33, 3,33 e 3,34.

**Caso H — benefício estadual**: mesmo cenário do caso A, lucro real, importação direta por filial no estado do benefício, saída interestadual a 4%, carga efetiva 2,6%, fundos 0,4%, antecipação de 2,6%, sem preço de venda. ICMS no desembaraço R$ 3.053,56; desembolso R$ 102.858,11; valor de saída estimado R$ 87.566,91; ganho fiscal R$ 875,67; custo líquido R$ 83.188,56, contra R$ 84.064,23 sem benefício. Regra a validar com o contador antes de decidir estado.

**Caso D — Taxa Siscomex por faixas**: 1 adição R$ 154,23; 2 adições R$ 192,79; 3 adições R$ 223,64; 7 adições R$ 331,62; 25 adições R$ 593,79; 60 adições R$ 825,14.

O executor grava estes casos em `packages/motor-custo/casos/*.json` e o teste confere centavo a centavo. Caso novo só entra com a conta conferida fora do motor.

## 6. Parâmetros iniciais e base legal

| Chave em `parametro_fiscal` | Valor | Vigência | Fonte |
| --- | --- | --- | --- |
| `PIS_IMP_PCT` | 2,1 | até 28/02/2027 | Lei 10.865/2004, art. 8º |
| `COFINS_IMP_PCT` | 9,65 | até 28/02/2027 | Lei 10.865/2004, art. 8º |
| `COFINS_ADICIONAL_PCT` | 0,6 em 2026; 0,4 em janeiro e fevereiro de 2027; só para NCM da lista | por ano | Lei 10.865/2004, art. 8º, §21-A |
| `AFRMM_PCT_LONGO_CURSO` | 8 | vigente | Lei 10.893/2004, com a Lei 14.301/2022 |
| `TUS_BASE` | 115,67 | desde 01/06/2021 | Portaria ME 4.131/2021 |
| `TUS_FAIXAS` | 38,56 (1ª e 2ª); 30,85 (3ª a 5ª); 23,14 (6ª a 10ª); 15,42 (11ª a 20ª); 7,71 (21ª a 50ª); 3,86 (51ª em diante) | desde 01/06/2021 | Portaria ME 4.131/2021, por fonte secundária: conferir |
| `CBS_PCT` | 10,4 | a partir de 01/03/2027 | Resolução do Senado 61/2026 e LC 214/2025, art. 347 |
| `SEGURO_PADRAO_PCT` | a definir na carga, sobre mercadoria mais frete; marcar "a conferir" | parâmetro da empresa | Cotação da seguradora |
| `IBS_PCT` | 0,1 | a partir de 01/03/2027 | LC 214/2025, art. 344 |
| `IOF_CAMBIO_IMPORTACAO_PCT` | 0 | conferir | Decreto 6.306/2007: conferir a redação vigente |
| `ICMS_INTERESTADUAL_IMPORTADO_PCT` | 4 | vigente | Resolução do Senado 13/2012 |

Pontos em aberto que o administrador reconfere antes do primeiro uso real: referendo do adiamento da reforma pelo plenário do STF; lista final de produtos que continuam com IPI; inclusão da CBS e do IBS na base do ICMS; crédito de CBS e IBS no Simples Nacional; alíquotas do Imposto Seletivo.
