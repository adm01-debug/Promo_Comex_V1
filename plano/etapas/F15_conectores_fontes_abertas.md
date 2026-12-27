# F15 — Conectores de fontes abertas e oficiais

Objetivo da fase: trazer para o banco tudo o que é gratuito e tem API, arquivo aberto ou consulta pública: câmbio, NCM, atributos, alíquotas, estatística, CNPJ, Anatel, feriados, portos, defesa comercial, sanções, registro de empresas e índices de frete. Precisa existir antes: a base das funções de borda (E221 a E226), o agendamento (E228) e as tabelas de referência, de inteligência e de logística (F03, F06 e F08). No fim da fase existem 16 funções de borda de fonte (15 conectores e um receptor de avisos), cada uma com execução registrada em `fonte_execucao` e teste com resposta gravada, e `fonte_dados` tem as 78 fontes do sistema, com as rotinas agendadas. Para conferir a fase inteira: `deno test supabase/functions/` verde; depois da primeira carga (E250), `select codigo, ultima_situacao from fonte_dados where ativa order by 1;` mostra as 27 fontes abertas; as de rotina aparecem com `concluida` ou `concluida_com_avisos`, e as de reserva e as consultadas sob demanda podem estar ainda sem execução.

Contrato desta fase: `plano/contrato/integracoes.md` (seções 1, 2.2, 3, 4 e 6), `plano/contrato/dados_02_referencia.md`, `plano/contrato/dados_04_inteligencia.md`, `plano/contrato/dados_07_logistica.md`, `plano/contrato/permissoes.md`. Pesquisa: `pesquisa/07_fontes_gratuitas_e_apis.md` e `pesquisa/09_tributos_reforma_e_apis_oficiais.md`.

## Regras comuns dos conectores desta fase

Valem para toda etapa de conector abaixo. Cada etapa repete só o que é próprio dela.

1. **Primeiro passo, sempre: chamada real de conferência.** Chamar o endereço da fonte com `curl`, gravar a resposta (recortada, sem dado pessoal) em `supabase/functions/<nome>/fixtures/` e comparar com a ficha da pesquisa citada na etapa. Se a resposta divergir da pesquisa, vale a resposta real: ajustar o mapeamento e listar a divergência na PR. Se o ambiente não alcançar a fonte (bloqueio de origem), registrar o erro exato em `PROGRESSO.md` e montar a fixture com o exemplo da pesquisa, com um comentário no topo dizendo isso.
2. **Arquivos de toda função:** `index.ts`, `schema.ts` (zod de entrada e de saída) e `index.test.ts`, mais a pasta `fixtures/`. Só módulos de `supabase/functions/_shared` (E221 a E226). Os nomes do molde estão em `pesquisa/08_padroes_do_ecossistema.md`, seção 1.5 (`buildCorsHeaders`, `verifyCronSecret`, `getAuthUser`, `EdgeLogger`, `validateBody`, `errorResponse`, `withIdempotency`, `fetchWithTimeout`, `recordCronHeartbeat`); se as etapas E221 a E226 gravaram outro nome, vale o que está no repositório. Ler `_shared/fonte` e `_shared/http` antes de codificar, para usar as assinaturas reais.
3. **Executor de fonte (E226):** toda execução abre uma linha em `fonte_execucao` para o `codigo` da fonte, conta `itens_lidos`, `itens_novos`, `itens_atualizados`, `itens_duplicados` e `itens_com_erro`, e fecha com a situação do domínio `status_execucao`. Só grava em `fonte_item_bruto` a etapa que disser. Item bruto que não é embarque é gravado com `ja_processado: true` (E226), que preenche `processado_em`, para não ficar na fila de `processar_itens_brutos`.
4. **Fonte desligada:** se `fonte_dados.ativa = false` para o código, a função não chama a fonte e responde 200 com `{ ignorada: true, motivo: 'fonte desligada' }` (rotina) ou 409 `FONTE_DESLIGADA` (usuário). A tradução é da função: o executor devolve `situacao = 'cancelada'` com o motivo. Rotina grava o batimento mesmo assim.
5. **Autenticação:** rotina manda `x-cron-secret` igual a `CRON_SECRET`; a função é declarada em `supabase/config.toml` com `verify_jwt = false` e um comentário dizendo "rotina: confere x-cron-secret". Quando o contrato diz "rotina e manual" ou "usuário e rotina", a função aceita também JWT de usuário e confere o papel indicado na etapa. Na execução manual, a função abre a execução com `gatilho = 'manual'` e `solicitada_por`, corpo vazio usa o período padrão da rotina, e ela responde 409 `JA_EM_ANDAMENTO` se houver execução da mesma fonte em andamento há menos de 30 minutos e 429 se a última manual tiver menos de 10 minutos. Todo teste de função "rotina e manual" cobre: segredo certo, administrador, outro papel (403) e sem nenhum dos dois (401).
6. **Erros da fonte, por padrão:** 401 ou 403: não repetir; fechar a execução como `falhou` com `erro_resumo` "fonte recusou o acesso" (em fonte sem chave, costuma ser bloqueio de origem). 429: esperar o `Retry-After`, ou 60 segundos se não vier, e repetir até 3 vezes; persistindo, fechar `concluida_com_avisos` com o que já foi gravado. 5xx, tempo esgotado ou corpo que não é o formato esperado: até 3 tentativas com espera crescente, pelo `_shared/http`; persistindo, `falhou`. A próxima rodada agendada tenta de novo.
7. **Idempotência:** toda gravação é upsert pela chave única do contrato. Rodar duas vezes com a mesma resposta não cria linha nem muda `updated_at`.
8. **Rotina não tem usuário:** tabela com `tenant_id` recebe a empresa que o executor de fonte usou na execução (`fonte_execucao.tenant_id`), que em rotina é a do parâmetro `empresa_padrao_rotinas`. Nunca deixar o gatilho `a_fill_tenant_id` resolver, porque rotina não tem perfil.
9. **Registro de cada chamada:** `integracao_chamada_log` com `destino` igual ao código da fonte e `url_sem_segredo`.
10. **Chamada de usuário com cliente de serviço:** antes de ler ou gravar um registro indicado pelo usuário (fornecedor, importador, parceiro, empresa), a função o lê com o cliente do próprio usuário. Se a RLS não devolver, responde 404: a chave de serviço nunca alcança registro de outra empresa a pedido de alguém.
11. **Agenda:** os jobs nascem desligados na E228, com o prefixo `comex-`. Onde a etapa diz "Agenda (E250)", a E250 só liga o job.
12. **Teste:** `deno test supabase/functions/<nome>` sem rede; a fonte é simulada com as fixtures.

### E235 — Criar o conector de câmbio do Banco Central: PTAX, arquivo de fechamento para yuan, rúpia e dólar de Hong Kong, e câmbio de referência reserva
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E042, E091, E092, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-bcb-ptax` (`plano/contrato/integracoes.md`, seção 2.2); tabelas `cotacao_moeda` e `moeda` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/functions/fonte-bcb-ptax/index.ts`, `supabase/functions/fonte-bcb-ptax/schema.ts`, `supabase/functions/fonte-bcb-ptax/index.test.ts`, `supabase/functions/fonte-bcb-ptax/fixtures/ptax_dolar_periodo.json`, `fixtures/ptax_euro_periodo.json`, `fixtures/ptax_cny_vazio.json`, `fixtures/fechamento_20261223.csv`, `fixtures/frankfurter_latest.json`, `fixtures/open_er_api_latest.json`, `supabase/seeds/moeda_hkd.sql`, `supabase/config.toml`

**O que fazer**
1. Fazer a chamada real de conferência dos quatro serviços e gravar as seis fixtures. Endereços e campos: `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seções 7.1 e 7.2, e `pesquisa/07_fontes_gratuitas_e_apis.md`, seção 9.
2. Criar `supabase/seeds/moeda_hkd.sql`: insere `HKD` em `moeda` se não existir (a carga da E042 traz só USD, CNY, INR, EUR e BRL).
3. Em `schema.ts`, entrada `{ data_inicial?, data_final? }` em `AAAA-MM-DD` (padrão: os últimos 7 dias até hoje, no fuso `America/Sao_Paulo`) e saída `{ execucoes: [{ fonte, situacao, itens_lidos, itens_novos, itens_atualizados, itens_duplicados }] }`.
4. Fonte `bcb_ptax`, dólar: `GET https://olinda.bcb.gov.br/olinda/servico/PTAX/versao/v1/odata/CotacaoDolarPeriodo(dataInicial=@dataInicial,dataFinalCotacao=@dataFinalCotacao)?@dataInicial='MM-DD-AAAA'&@dataFinalCotacao='MM-DD-AAAA'&$format=json`. Euro: recurso `CotacaoMoedaPeriodo(moeda=@moeda,dataInicial=@dataInicial,dataFinalCotacao=@dataFinalCotacao)` com `@moeda='EUR'` e `$filter=tipoBoletim%20eq%20'Fechamento'`. Sem autenticação.
5. Fonte `bcb_fechamento`: para cada dia de segunda a sexta do período, `GET https://www4.bcb.gov.br/Download/fechamento/AAAAMMDD.csv`. Gravar toda moeda ativa de `moeda` que a PTAX não entrega (hoje CNY, INR e HKD).
6. Reserva: só quando a PTAX e o arquivo devolverem erro para a data de hoje depois das tentativas, chamar `GET https://api.frankfurter.dev/v1/latest?base=USD&symbols=BRL,CNY,INR,HKD,EUR` (fonte `frankfurter`); se também falhar, `GET https://open.er-api.com/v6/latest/USD` (fonte `open_er_api`).
7. Gravar em `cotacao_moeda` por upsert na chave `(moeda_id, data, fonte, tipo_boletim)`, com uma execução do executor de fonte para cada código de fonte usado.
8. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Mapeamento da PTAX: `cotacaoCompra` → `taxa_compra`; `cotacaoVenda` → `taxa_venda`; a data de `dataHoraCotacao` → `data`; `tipo_boletim = 'fechamento'`; `fonte = 'bcb_ptax'`. Gravar só o boletim de fechamento.
- Mapeamento do CSV (sem cabeçalho, separador `;`, decimal com vírgula, 8 colunas): coluna 1 (DD/MM/AAAA) → `data`; coluna 4 (símbolo) → acha a `moeda` por `codigo`; coluna 2 (código numérico) → preenche `moeda.codigo_bcb` quando vazio; coluna 5 → `taxa_compra`; coluna 6 → `taxa_venda`; `fonte = 'bcb_fechamento'`; `tipo_boletim = 'fechamento'`. Colunas 3, 7 e 8 não são gravadas.
- Mapeamento da reserva: a resposta traz `base`, `date` e `rates`. Taxa em reais de uma moeda X = `rates.BRL / rates.X`; para o dólar, `rates.BRL`. `taxa_compra = taxa_venda`; `tipo_boletim = 'referencia'`; `fonte` com o código da reserva. Os campos da resposta do `open.er-api.com` não estão na pesquisa: tirar da chamada real.
- A PTAX só tem dez moedas: `CotacaoMoedaDia` com `CNY` devolve `"value":[]` sem erro. Por isso yuan, rúpia e dólar de Hong Kong vêm do arquivo.
- Dia sem expediente: PTAX devolve `"value":[]` e o arquivo devolve 404. Não é erro e não aciona a reserva. Às 13h30 o fechamento pode ainda não ter saído: a rodada das 19h completa.
- Montar a URL da PTAX como texto: o espaço do `$filter` vai como `%20` e os nomes `@parametro` não podem ser codificados pelo cliente HTTP (devolve 400). A fonte às vezes responde "Request Rejected" em HTML: tratar como erro passageiro e repetir.
- Se a PTAX falhar para dólar ou euro e o arquivo do dia existir, gravar essas duas moedas a partir do arquivo, com `fonte = 'bcb_fechamento'`. Linha oficial nunca é sobrescrita por linha de reserva: são fontes diferentes na chave única.
- Agenda (ligada na E250): dias úteis, 13h30 e 19h de Brasília. Variáveis: só `CRON_SECRET`. Autenticação: rotina, ou JWT de administrador ("Executar agora", regra 5). Erros da fonte: 401 ou 403, não repetir e passar à fonte seguinte da cadeia (PTAX, arquivo, reserva); 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente.

**Pronto quando**
- [ ] As seis fixtures vieram de chamada real e a PR lista as divergências em relação à pesquisa, ou diz "nenhuma".
- [ ] Para 23/12/2026 as taxas de venda gravadas são USD 5,6568 e EUR 6,0358 com `fonte = 'bcb_ptax'`, e CNY 0,8438 e INR 0,06093 com `fonte = 'bcb_fechamento'`.
- [ ] A segunda execução do mesmo período termina com `itens_novos = 0`.
- [ ] Sábado, domingo e feriado terminam em `concluida` com zero itens e sem linha de reserva.
- [ ] Com PTAX e arquivo simulando erro 500, a linha gravada tem `fonte = 'frankfurter'` e `tipo_boletim = 'referencia'`.
- [ ] `HKD` existe em `moeda`, com `codigo_bcb` preenchido pelo arquivo de fechamento; os códigos de USD (220), CNY (795), INR (860) e EUR (978) continuam os da carga da E042.
- [ ] Chamada sem `x-cron-secret` e sem JWT responde 401; com JWT que não é de administrador, 403; no contrato único de erro.

**Como verificar**
`deno test supabase/functions/fonte-bcb-ptax` passa. Com o banco local no ar e a função servida, `curl -X POST http://127.0.0.1:54321/functions/v1/fonte-bcb-ptax -H "x-cron-secret: $CRON_SECRET" -H "content-type: application/json" -d '{"data_inicial":"2026-12-21","data_final":"2026-12-23"}'` responde 200. No banco: `select m.codigo, c.taxa_venda, c.fonte from cotacao_moeda c join moeda m on m.id = c.moeda_id where c.data = '2026-12-23' order by 1;` devolve CNY 0.843800 `bcb_fechamento`, EUR 6.035800 `bcb_ptax`, INR 0.060930 `bcb_fechamento`, USD 5.656800 `bcb_ptax`, mais a linha de HKD.

**Não fazer**
- Não calcular a taxa fiscal (PTAX de venda do dia útil anterior): isso é da `calcular-custo` (E234).
- Não ligar o agendamento aqui: é da E250.
- Não gravar boletins de abertura nem intermediários.
- Não desenhar gráfico de câmbio: é da tela `/financeiro/cambio` (E418).

### E236 — Criar o conector da tabela NCM pública do Portal Único
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E050, E091, E092, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-siscomex-ncm` (`plano/contrato/integracoes.md`, seção 2.2); tabela `ncm` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/functions/fonte-siscomex-ncm/index.ts`, `supabase/functions/fonte-siscomex-ncm/schema.ts`, `supabase/functions/fonte-siscomex-ncm/index.test.ts`, `supabase/functions/fonte-siscomex-ncm/fixtures/nomenclatura_recorte.json`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência: `GET https://portalunico.siscomex.gov.br/classif/api/publico/nomenclatura/download/json?perfil=PUBLICO` (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A2; estrutura em `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.8). Gravar `fixtures/nomenclatura_recorte.json` com o cabeçalho do arquivo e umas 30 entradas reais: o capítulo 42, a posição 4202, a subposição 4202.92, o item 4202.92.00 e pelo menos uma entrada com `Data_Fim` no passado, se houver.
2. Em `schema.ts`, entrada `{ forcar?: boolean }` e saída `{ execucao_id, situacao, itens_lidos, itens_novos, itens_atualizados, itens_duplicados, encerrados }`.
3. Baixar o JSON (cerca de 3,1 MB), calcular o sha256 e gravar em `fonte_execucao.parametros` o hash, o campo `Ato`, o campo `Data_Ultima_Atualizacao_NCM` e o total de entradas. Se o hash for igual ao da última execução `concluida` e `forcar` não vier, fechar com zero mudanças.
4. Percorrer `Nomenclaturas[]`. Guardar em memória a descrição das entradas de 2, 4, 5, 6 e 7 dígitos, para montar a hierarquia. Gravar em `ncm` só as entradas de 8 dígitos.
5. Fazer upsert em `ncm` pela coluna `codigo`.
6. Fechar a vigência do que saiu: NCM com `ativo = true` no banco que não veio no arquivo passa a `ativo = false` e `vigencia_fim` igual à data da execução, quando vazia.
7. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte em `fonte_dados`: `siscomex_ncm`. Sem autenticação e sem variável nova. Autenticação da função: rotina, ou JWT de administrador ("Executar agora", regra 5). Agenda (E250): semanal.
- Mapeamento: `Codigo` (vem com pontos, `4202.92.00`) → `codigo` sem pontos; `Descricao` → `descricao`, sem os hifens do começo; `descricao_completa` = descrições do capítulo, da posição, da subposição e do item, nessa ordem, separadas por ` > `; `capitulo` = 2 primeiros dígitos; `posicao` = 4 primeiros; `subposicao` = 6 primeiros; `Data_Inicio` (DD/MM/AAAA) → `vigencia_inicio`; `Data_Fim` → `vigencia_fim`, com `31/12/9999` gravado como nulo; `ativo` = verdadeiro quando `vigencia_fim` é nulo ou futuro. `Tipo_Ato_Ini`, `Numero_Ato_Ini` e `Ano_Ato_Ini` não têm coluna: não gravar.
- Não tocar em `gifts_ncm_id` nem em `unidade_estatistica`. A coluna `busca` é mantida pelo gatilho da E050.
- Trava contra arquivo truncado: se o arquivo tiver menos de 9.000 códigos de 8 dígitos (em 27/12/2026 eram 10.516 de 15.157 entradas), fechar `falhou` sem encerrar nenhuma NCM.
- Nada é apagado: NCM extinta fica com `ativo = false`.
- O Portal Único tem parada diária entre 01:00 e 03:00 (`pesquisa/09`, seção 4.2): a rotina é agendada fora dessa janela.
- Sem gravação em `fonte_item_bruto`: o contrato desta função só grava `ncm`.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`. O arquivo é grande: tempo limite de 60 segundos no download.

**Pronto quando**
- [ ] A fixture vem de chamada real e a PR lista as divergências ou diz "nenhuma".
- [ ] O teste grava `42029200` com `capitulo = '42'`, `posicao = '4202'`, `subposicao = '420292'` e `descricao_completa` com os quatro níveis.
- [ ] Entrada com `Data_Fim` igual a `31/12/9999` fica com `vigencia_fim` nulo e `ativo = true`.
- [ ] Teste: NCM presente no banco e ausente no arquivo fica `ativo = false`, com `vigencia_fim` preenchido, e a linha continua existindo.
- [ ] Teste: arquivo com menos de 9.000 códigos de 8 dígitos termina em `falhou` e não altera `ncm`.
- [ ] Segunda execução com o mesmo arquivo termina com zero novos e zero atualizados.

**Como verificar**
`deno test supabase/functions/fonte-siscomex-ncm` passa. Depois de uma execução real no banco local: `select codigo, capitulo, posicao, subposicao, ativo from ncm where codigo = '42029200';` devolve uma linha `42029200 | 42 | 4202 | 420292 | t`; `select count(*) from ncm where ativo;` devolve um número perto de 10.516 (o valor de 27/12/2026).

**Não fazer**
- Não gravar alíquota: é da E238.
- Não gravar atributo nem exigência: é da E237.
- Não apagar linha de `ncm` nem alterar `gifts_ncm_id` (integração com o Gifts, E289).

### E237 — Criar o conector dos atributos por NCM do Portal Único, que alimenta exigências e o catálogo de produtos
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E050, E056, E091, E092, E093, E196, E221, E222, E223, E224, E225, E226, E228, E236
- **Contrato:** borda `fonte-siscomex-atributos` (`plano/contrato/integracoes.md`, seção 2.2); tabelas `ncm_exigencia` e `orgao_anuente` (`plano/contrato/dados_02_referencia.md`); tabela `fonte_item_bruto` (`plano/contrato/dados_04_inteligencia.md`)
- **Arquivos:** `supabase/functions/fonte-siscomex-atributos/index.ts`, `supabase/functions/fonte-siscomex-atributos/schema.ts`, `supabase/functions/fonte-siscomex-atributos/index.test.ts`, `supabase/functions/fonte-siscomex-atributos/fixtures/atributos_recorte.zip`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência: `GET https://portalunico.siscomex.gov.br/cadatributos/api/atributo-ncm/download/json?perfil=PUBLICO` (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A3; estrutura real em `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.7). A resposta é um ZIP de cerca de 0,5 MB com um JSON de cerca de 14,7 MB. Montar `fixtures/atributos_recorte.zip` com a mesma estrutura e só três NCM: 4202.92.00, 9608.10.00 e 4820.10.00, com os detalhes dos atributos citados.
2. Abrir o ZIP, ler `versao` e comparar com `fonte_execucao.parametros.versao` da última execução `concluida`. Versão igual: fechar com zero mudanças.
3. Gravar o dicionário em `fonte_item_bruto`, de onde a tela lê pela visão `vw_ncm_atributos` (E196): um item por atributo (`tipo_item = 'atributo_pu'`, `id_externo` = `codigo`, por exemplo `ATT_13200`, `payload` = a entrada de `detalhesAtributos`) e um item por NCM (`tipo_item = 'atributo_ncm'`, `id_externo` = NCM de 8 dígitos sem pontos, `payload` = `{ codigoNcm, listaAtributos }` só com `modalidade` de importação). Todos com `processado_em = now()`.
4. Para cada NCM, juntar os atributos com `obrigatorio = true` e modalidade de importação, olhar em `detalhesAtributos` o campo `orgaos` de cada um e agrupar por órgão.
5. Para cada par NCM e órgão, fazer upsert de uma linha em `ncm_exigencia` (mapeamento abaixo).
6. Par que existia na rodada anterior e sumiu do arquivo: preencher `vigencia_fim` com a data da execução. Não apagar.
7. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `siscomex_atributos`. Sem autenticação e sem variável nova (só `CRON_SECRET`). Autenticação da função: rotina, ou JWT de administrador ("Executar agora", regra 5). Agenda (E250): semanal. O arquivo é gerado todo dia e a versão muda toda semana.
- Mapeamento para `ncm_exigencia`: `ncm_prefixo` = `codigoNcm` sem pontos; `orgao_id` = `orgao_anuente` cuja `sigla` é o texto de `orgaos` (`INMETRO`, `ANVISA`, `IBAMA`, `MAPA`, `DECEX`, `SECEX`, `RECEITA` e outros), convertido para a grafia de `orgao_anuente`: `MIN.DEFESA` vira `MIN_DEFESA`; `tipo = 'cadastro'`; `descricao` = "Atributo obrigatório no Catálogo de Produtos: " + nomes dos atributos e códigos entre parênteses + ". Indica dado a declarar; não quer dizer licença. Confirmar pela simulação de tratamento administrativo."; `momento = 'antes_do_registro'`; `bloqueia_embarque = false`; `fonte_url` = o endereço do arquivo; `vigencia_inicio` = a menor `dataInicioVigencia` dos atributos; `conferido_em` = data da execução.
- A linha do conector é achada pela chave única de `ncm_exigencia`: `ncm_prefixo`, `orgao_id`, `tipo = 'cadastro'` e `fonte_url` igual ao endereço do arquivo. Linha criada por carga manual (E213), com outro `fonte_url`, nunca é alterada.
- Órgão do arquivo sem linha em `orgao_anuente`: inserir com `sigla` (em maiúsculas, ponto e espaço trocados por `_`) e `nome` igual ao texto do arquivo e `orientacao_md = 'Criado pelo conector de atributos. A conferir.'`.
- A existência de atributo de um órgão não significa licença (`pesquisa/09`, seção 10.1): por isso `tipo = 'cadastro'` e o texto de aviso na descrição.
- O arquivo não tem nenhum atributo com órgão ANATEL (`pesquisa/09`, seção 4.7): a exigência da Anatel vem da carga manual da E213.
- Se a função estourar memória ao abrir o JSON de 14,7 MB, trocar para leitor de JSON em fluxo e registrar a escolha na PR.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`. Não agendar entre 01:00 e 03:00.

**Pronto quando**
- [ ] A fixture reproduz a estrutura real (`versao`, `listaNcm`, `detalhesAtributos`) e a PR lista divergências ou diz "nenhuma".
- [ ] Teste: 4202.92.00 gera linhas de `ncm_exigencia` com `tipo = 'cadastro'` para os órgãos que o arquivo traz nos atributos obrigatórios; 4820.10.00 não gera linha.
- [ ] Teste: nenhuma linha criada com órgão ANATEL.
- [ ] Teste: órgão `MIN.DEFESA` do arquivo casa com `MIN_DEFESA` e não cria órgão novo.
- [ ] Os itens `atributo_pu` e `atributo_ncm` ficam em `fonte_item_bruto` com `processado_em` preenchido.
- [ ] Segunda execução com a mesma `versao` não grava nada.
- [ ] Teste: linha de `ncm_exigencia` criada à mão para a mesma NCM e o mesmo órgão continua intacta.

**Como verificar**
`deno test supabase/functions/fonte-siscomex-atributos` passa. Depois de uma execução real: `select o.sigla, e.tipo, e.momento from ncm_exigencia e join orgao_anuente o on o.id = e.orgao_id where e.ncm_prefixo = '42029200' and e.tipo = 'cadastro' order by 1;` devolve as linhas de IBAMA e INMETRO (a pesquisa 09, seção 10.2, cita Ibama, Inmetro e Receita para essa NCM); `select count(*) from fonte_item_bruto b join fonte_dados f on f.id = b.fonte_id where f.codigo = 'siscomex_atributos' and b.tipo_item = 'atributo_pu';` devolve cerca de 1.310.

**Não fazer**
- Não chamar a API de atributos que exige login (`/ext/atributo-ncm/{ncm}`): o arquivo público basta.
- Não preencher `produto_catalogo_pu.atributos`: é da ficha do produto (E440), que lê este dicionário.
- Não criar linha em `licenca` nem em `produto_conformidade`: é de `verificar_conformidade_produto` (E180).

### E238 — Criar o conector das alíquotas por NCM: planilha da tarifa externa comum e planilha da TIPI
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E050, E051, E052, E091, E092, E221, E222, E223, E224, E225, E226, E228, E236
- **Contrato:** borda `fonte-aliquotas-ncm` (`plano/contrato/integracoes.md`, seção 2.2); tabela `ncm_aliquota` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/functions/fonte-aliquotas-ncm/index.ts`, `supabase/functions/fonte-aliquotas-ncm/schema.ts`, `supabase/functions/fonte-aliquotas-ncm/index.test.ts`, `supabase/functions/fonte-aliquotas-ncm/fixtures/pagina_tarifas_vigentes.html`, `fixtures/tec_recorte.xlsx`, `fixtures/tipi_recorte.xlsx`, `supabase/functions/_shared/planilha.ts`, `supabase/functions/_shared/planilha.test.ts`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, fichas A6 e A7): abrir a página `https://www.gov.br/mdic/pt-br/assuntos/camex/se-camex/strat/tarifas/vigentes`, achar o link do arquivo XLSX dos anexos da Resolução Gecex 272/2021 e baixá-lo; baixar `https://www.gov.br/receitafederal/pt-br/acesso-a-informacao/legislacao/documentos-e-arquivos/tipi.xlsx/@@download/file`. Anotar na PR o nome de cada aba e de cada coluna dos dois arquivos. Gravar a página e dois recortes de planilha como fixtures.
2. Criar `supabase/functions/_shared/planilha.ts`: lê XLSX e CSV e devolve, por aba, o cabeçalho e as linhas. Usar a biblioteca de planilha que o repositório já tiver; se não houver, fixar uma versão em `deno.json` e registrar na PR. Este módulo é reutilizado na E260 e na E265.
3. Entrada `{ fontes?: ('tec'|'tipi')[], forcar?: boolean }`; saída com uma execução por fonte.
4. Fonte `tec`: baixar a página, extrair o endereço do XLSX (o nome do arquivo muda a cada atualização: nunca fixar no código), baixar e ler o Anexo I (`NCM`, `DESCRIÇÃO`, `TEC (%)`).
5. Fonte `tipi`: baixar o XLSX de aba única (`NCM`, `EX`, `DESCRIÇÃO`, `ALÍQUOTA (%)`).
6. Para cada linha com NCM de 8 dígitos existente em `ncm`, comparar com a linha vigente de `ncm_aliquota` do mesmo `ncm_id`, `tributo_id`, `ex_codigo` e `fonte`. Igual: contar como duplicada. Diferente: fechar a vigente (`vigencia_fim` = nova `vigencia_inicio` menos um dia) e inserir a nova. Inexistente: inserir. Diferente e com a mesma `vigencia_inicio` da vigente: não gravar, contar em `itens_com_erro` e fechar `concluida_com_avisos`, para uma pessoa decidir.
7. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Códigos em `fonte_dados`: `tec` e `tipi`. Sem autenticação e sem variável nova. Autenticação da função: rotina, ou JWT de administrador ou financeiro (grupo G02 de `permissoes.md`). Agenda (E250): mensal.
- Mapeamento da TEC: `NCM` sem pontos → `ncm_id`; `TEC (%)` → `aliquota_pct`; `tributo_id` = tributo `II`; `tipo = 'ad_valorem'`; `ex_codigo` nulo; `fonte = 'tec'`; `fonte_url` = endereço do arquivo baixado; `vigencia_inicio` = a data que vem no nome do arquivo (em 27/12/2026 o nome começava por `10-12-2026`); `conferido_em` = data da execução.
- Mapeamento da TIPI: `NCM` → `ncm_id`; `EX` → `ex_codigo` quando preenchido; `ALÍQUOTA (%)` → `aliquota_pct`; `tributo_id` = tributo `IPI`; `fonte = 'tipi'`; `vigencia_inicio` = data do cabeçalho `Last-Modified` da resposta, ou a data da execução quando o hash do arquivo mudar.
- Abas de exceção da planilha da TEC (Anexo II, desabastecimento, Letec, Lebit/BK e outras): a pesquisa só descreve as colunas do Anexo I. Carregar cada aba que tiver coluna de NCM e de alíquota como linhas à parte, com `ex_codigo` igual ao nome curto da aba em maiúsculas (por exemplo `ANEXO_II`, `LETEC`) e `conferido_em` nulo, que quer dizer "a conferir". Nunca alterar por elas a linha do Anexo I.
- Valor que não é número (texto, `NT`, célula vazia): não gravar como zero; contar em `itens_com_erro` e guardar a linha e o valor em `fonte_execucao.parametros.linhas_ignoradas` (até 200).
- Nunca apagar nem sobrescrever linha anterior: fechar a vigência e inserir. Nunca tocar em linha com `fonte` diferente de `tec` ou `tipi` (por exemplo `manual`, `lc214`).
- Trava: se o Anexo I trouxer menos de 9.000 NCM de 8 dígitos, ou se a página trouxer zero ou mais de um link candidato, fechar `falhou` sem gravar.
- Guardar em `fonte_execucao.parametros` o endereço resolvido, o sha256 e o total de linhas de cada arquivo. Hash igual ao da última execução `concluida`: encerrar sem gravar. Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`.

**Pronto quando**
- [ ] A PR traz o nome das abas e das colunas reais dos dois arquivos.
- [ ] Teste: a função acha o endereço do XLSX na página gravada, sem nome fixo no código.
- [ ] Teste com os recortes: 4202.92.00 fica com II de 35% (`fonte = 'tec'`) e IPI de 6,5% (`fonte = 'tipi'`); 9608.10.00 com II de 18% e IPI de 20%.
- [ ] Teste: mudar a alíquota no recorte e rodar de novo fecha a linha antiga com `vigencia_fim` e cria a nova; as duas existem.
- [ ] Teste: célula com `NT` não vira linha de alíquota zero.
- [ ] Linha com `fonte = 'manual'` para a mesma NCM continua intacta.

**Como verificar**
`deno test supabase/functions/fonte-aliquotas-ncm` e `deno test supabase/functions/_shared/planilha.test.ts` passam. Depois de uma execução real: `select t.codigo, a.aliquota_pct, a.fonte from ncm_aliquota a join ncm n on n.id = a.ncm_id join tributo t on t.id = a.tributo_id where n.codigo = '42029200' and a.vigencia_fim is null and a.ex_codigo is null order by 1;` devolve `II | 35.0000 | tec` e `IPI | 6.5000 | tipi`.

**Não fazer**
- Não gravar PIS, COFINS, CBS, IBS nem a regra do IPI depois de 01/03/2027: são parâmetros da carga E211.
- Não gravar antidumping: é da E245.
- Não encerrar as linhas da TIPI em 28/02/2027: quem decide o IPI da transição é a `calcular-custo`, pela `fonte` da linha.
- Não decidir no conector qual linha o cálculo usa quando há exceção: a `calcular-custo` (E234) usa a linha com `ex_codigo` nulo.

### E239 — Criar o conector do Comex Stat para preço, frete e seguro médios por NCM
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E041, E068, E091, E092, E104, E105, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-comexstat` (`plano/contrato/integracoes.md`, seção 2.2); tabela `preco_referencia_ncm` (`plano/contrato/dados_04_inteligencia.md`)
- **Arquivos:** `supabase/functions/fonte-comexstat/index.ts`, `supabase/functions/fonte-comexstat/schema.ts`, `supabase/functions/fonte-comexstat/index.test.ts`, `supabase/functions/fonte-comexstat/fixtures/general_42029200_china.json`, `fixtures/dates_updated.json`, `fixtures/countries_china.json`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 8; `pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A1): `GET https://api-comexstat.mdic.gov.br/general/dates/updated`, `GET https://api-comexstat.mdic.gov.br/tables/countries?search=china` e o `POST` do passo 4 para a NCM 42029200. Gravar as três fixtures. Conferir se `values` do filtro `country` aceita número ou texto e como vêm `via` e `state`.
2. Entrada `{ ncms?: string[], paises?: string[] (ISO de 2 letras), de?: 'AAAA-MM', ate?: 'AAAA-MM' }`; saída `{ execucao_id, situacao, itens_lidos, itens_novos, itens_atualizados }`.
3. Montar a lista de NCM: as de `produto.ncm_id` com produto não descontinuado, mais as de `monitoramento.ncm_codigo` ativos, mais `ncms` da entrada. Lista vazia: fechar `concluida` com zero.
4. Para cada país e cada lote de até 20 NCM: `POST https://api-comexstat.mdic.gov.br/general?language=pt` com `{"flow":"import","monthDetail":true,"period":{"from":"AAAA-MM","to":"AAAA-MM"},"filters":[{"filter":"country","values":[<id do país>]},{"filter":"ncm","values":[...]}],"details":["country","ncm","via","state"],"metrics":["metricFOB","metricKG","metricStatistic","metricFreight","metricInsurance","metricCIF"]}`.
5. Converter cada item de `data.list` em uma linha de `preco_referencia_ncm` e gravar por atualização ou inserção.
6. Guardar em `fonte_execucao.parametros` o `updated` de `/general/dates/updated`. Na rotina, se for igual ao da última execução `concluida`, encerrar sem consultar.
7. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `comexstat`. Sem autenticação e sem variável nova. Autenticação da função: rotina, ou JWT de comprador, coordenador ou administrador (grupo G11). Agenda (E250): mensal, depois do dia 20.
- Período padrão da rotina: os 3 últimos meses fechados, pelo `year` e `monthNumber` de `/general/dates/updated` (a estatística é revisada). Chamada manual aceita até 36 meses.
- Países padrão: China e Índia. Códigos do Comex Stat: China 160 e Índia 361 (`pesquisa/09`, seção 8), guardados em `fonte_dados.configuracao.paises`. Outro país: achar o código em `GET /tables/countries?search=<nome>` (a busca exige acento).
- Mapeamento: `coNcm` → `ncm_codigo`; país da requisição → `pais_origem_id`; `year` e `monthNumber` → `ano_mes` (primeiro dia do mês); `via` → `via`; `state` → `uf_id`; `metricFOB` → `valor_fob_usd`; `metricFreight` → `frete_usd`; `metricInsurance` → `seguro_usd`; `metricKG` → `peso_liquido_kg`; `metricStatistic` → `quantidade_estatistica`; `preco_medio_kg_usd` = FOB dividido pelo peso, quando o peso for maior que zero; `preco_medio_unid_usd` = FOB dividido pela quantidade estatística, quando maior que zero; `origem = 'comexstat'`; `urf` nulo; `fonte_id` da fonte. Os números vêm como texto: converter antes de dividir.
- A chave única tem colunas que podem ser nulas (`via`, `uf_id`, `urf`): achar a linha existente comparando com `IS NOT DISTINCT FROM`, atualizar se achar e inserir se não. Não apagar e reinserir.
- Limite de requisições não é publicado: uma chamada por vez e pausa de 1 segundo entre elas; os dois números ficam em `fonte_dados.configuracao`, marcados "a conferir".
- Corpo com `"success": false`: tratar como erro e gravar `message` em `erro_resumo`. Demais erros: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente.
- Os dados são agregados: não identificam importador nem exportador. Sem gravação em `fonte_item_bruto`.

**Pronto quando**
- [ ] As fixtures vêm de chamada real e a PR lista divergências ou diz "nenhuma".
- [ ] Teste: a fixture da NCM 42029200 gera uma linha por mês, via e UF, com `origem = 'comexstat'` e preço médio calculado.
- [ ] Teste: `metricKG` igual a zero deixa `preco_medio_kg_usd` nulo, sem erro de divisão.
- [ ] Segunda execução com a mesma resposta não cria linha.
- [ ] Sem produto, sem monitoramento e sem `ncms`, a execução fecha `concluida` com zero itens e nenhuma chamada.
- [ ] Usuário com papel leitor recebe 403.

**Como verificar**
`deno test supabase/functions/fonte-comexstat` passa. Depois de uma execução manual com `{"ncms":["42029200"],"paises":["CN"],"de":"2026-09","ate":"2026-11"}`: `select ano_mes, sum(valor_fob_usd) fob, sum(frete_usd) frete from preco_referencia_ncm where ncm_codigo = '42029200' and origem = 'comexstat' group by 1 order by 1;` devolve três meses; para novembro de 2026 a pesquisa registrou FOB 29.818.484 e frete 6.138.963.

**Não fazer**
- Não calcular preço a partir de embarques (`origem = 'embarques'`).
- Não preencher `ncm.unidade_estatistica`: o contrato desta função só grava `preco_referencia_ncm`.
- Não usar o arquivo bruto anual do Comex Stat: a pesquisa não conseguiu verificar.

### E240 — Criar o conector do UN Comtrade para o preço de exportação declarado na origem
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E041, E068, E091, E092, E104, E105, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-comtrade` (`plano/contrato/integracoes.md`, seção 2.2); tabela `preco_referencia_ncm` (`plano/contrato/dados_04_inteligencia.md`); variável `COMTRADE_API_KEY` (`plano/contrato/integracoes.md`, seção 6)
- **Arquivos:** `supabase/functions/fonte-comtrade/index.ts`, `supabase/functions/fonte-comtrade/schema.ts`, `supabase/functions/fonte-comtrade/index.test.ts`, `supabase/functions/fonte-comtrade/fixtures/preview_china_420292_2025.json`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha C4): `GET https://comtradeapi.un.org/public/v1/preview/C/A/HS?reporterCode=156&period=2025&partnerCode=76&cmdCode=420292&flowCode=X`. Gravar a fixture e conferir os campos `reporterCode`, `partnerCode`, `cmdCode`, `flowCode`, `qty`, `netWgt`, `fobvalue`, `cifvalue` e `primaryValue`.
2. Entrada `{ codigos_hs?: string[] (6 dígitos), paises?: string[], anos?: number[] }`; saída `{ execucao_id, situacao, itens_lidos, itens_novos, itens_atualizados }`.
3. Montar a lista de códigos de 6 dígitos: os 6 primeiros dígitos das NCM de `produto` e de `monitoramento`, sem repetição, mais os da entrada.
4. Para cada país declarante, ano e código, chamar o endereço do passo 1 com `partnerCode=76` (Brasil) e `flowCode=X` (exportação), uma chamada por segundo.
5. Gravar em `preco_referencia_ncm`, por atualização ou inserção.
6. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `comtrade`. Variável: `COMTRADE_API_KEY`, opcional. Autenticação da função: rotina, ou JWT de comprador, coordenador ou administrador. Agenda (E250): mensal.
- Sem chave: 500 registros por chamada e uma chamada por segundo. A chave gratuita (`COMTRADE_API_KEY`, opcional) libera até 100 mil registros por chamada. A pesquisa não diz o cabeçalho em que a chave vai nem o caminho com chave (o `/data/v1/get` devolveu 401 sem chave): conferir no portal `https://comtradedeveloper.un.org/` antes de ligar a chave. Sem a variável, usar o endereço público do passo 1.
- Códigos de país do Comtrade: China 156 como declarante e Brasil 76 como parceiro (`pesquisa/07`, ficha C4). O da Índia não está na pesquisa: conferir na fonte e guardar em `fonte_dados.configuracao.paises`, marcado "a conferir". Anos padrão: o último ano fechado e o anterior.
- Mapeamento: `cmdCode` → `ncm_codigo` (aqui com 6 dígitos); país declarante → `pais_origem_id`; ano → `ano_mes` (1º de janeiro do ano, porque o dado é anual); `fobvalue` → `valor_fob_usd`, usando `primaryValue` quando `fobvalue` vier vazio; `netWgt` → `peso_liquido_kg`; `qty` → `quantidade_estatistica`; `preco_medio_kg_usd` e `preco_medio_unid_usd` calculados como na E239; `origem = 'comtrade'`; `fonte_id` = fonte `comtrade`; `via`, `uf_id`, `urf`, `frete_usd` e `seguro_usd` nulos.
- É o valor que o país de origem declarou ter exportado ao Brasil. Serve para comparar com o Comex Stat; não substitui.
- Erros: 401 com chave configurada: repetir a consulta pelo endereço público e fechar `concluida_com_avisos` com "chave recusada". 429: esperar 2 segundos e repetir até 3 vezes. 403: não repetir, `falhou`. 5xx ou tempo esgotado: até 3 tentativas com espera crescente.
- Linha existente é achada por `ncm_codigo`, `pais_origem_id`, `ano_mes`, `origem = 'comtrade'` e `fonte_id`.

**Pronto quando**
- [ ] A fixture vem de chamada real e a PR lista divergências ou diz "nenhuma".
- [ ] Teste: a fixture de 2025 gera uma linha com `ncm_codigo = '420292'`, `ano_mes = '2025-01-01'` e `origem = 'comtrade'`.
- [ ] Teste: sem `COMTRADE_API_KEY` a função usa o endereço público e respeita uma chamada por segundo.
- [ ] Teste: `fobvalue` nulo usa `primaryValue`.
- [ ] Segunda execução com a mesma resposta não cria linha.

**Como verificar**
`deno test supabase/functions/fonte-comtrade` passa. Depois de uma execução manual com `{"codigos_hs":["420292"],"paises":["CN"],"anos":[2025]}`: `select ncm_codigo, ano_mes, valor_fob_usd, peso_liquido_kg from preco_referencia_ncm p join fonte_dados f on f.id = p.fonte_id where f.codigo = 'comtrade';` devolve uma linha com valor perto de US$ 172,9 milhões e 24,5 mil toneladas (números da pesquisa para 2025).

**Não fazer**
- Não misturar com as linhas do Comex Stat: a origem é `comtrade` e a fonte é `comtrade`.
- Não consultar dado mensal nem outros fluxos: a pesquisa só verificou o anual de exportação.
- Não gravar a chave em `fonte_dados`: lá vai só o nome `COMTRADE_API_KEY` em `variavel_segredo`.

### E241 — Criar o conector de consulta de CNPJ com três provedores e alternância
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E041, E061, E063, E091, E092, E095, E096, E221, E222, E223, E224, E225, E226
- **Contrato:** borda `fonte-cnpj` (`plano/contrato/integracoes.md`, seção 2.2); tabelas `importador_cnpj` (`plano/contrato/dados_04_inteligencia.md`), `parceiro` e `empresa` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`)
- **Arquivos:** `supabase/functions/fonte-cnpj/index.ts`, `supabase/functions/fonte-cnpj/schema.ts`, `supabase/functions/fonte-cnpj/provedores.ts`, `supabase/functions/fonte-cnpj/index.test.ts`, `supabase/functions/fonte-cnpj/fixtures/brasilapi.json`, `fixtures/minhareceita.json`, `fixtures/cnpjws.json`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A13) com o CNPJ da matriz de um dos importadores listados em `HISTORICO.md`: `GET https://brasilapi.com.br/api/cnpj/v1/{cnpj}`, `GET https://minhareceita.org/{cnpj}` e `GET https://publica.cnpj.ws/cnpj/{cnpj}`. Gravar as três fixtures, removendo o quadro de sócios. A pesquisa não lista os campos das respostas: o mapeamento sai das respostas reais e vai descrito na PR.
2. Em `provedores.ts`, criar um adaptador por provedor que devolve o mesmo objeto: `{ cnpj, razao_social, nome_fantasia, situacao_cadastral, data_abertura, cnae_principal, uf, cidade, endereco, cep, matriz: boolean, inscricoes_estaduais?: [] }`.
3. Em `schema.ts`, entrada `{ cnpj, destino: 'importador_cnpj'|'parceiro'|'empresa', destino_id?, importador_id?, forcar?: boolean }` e, para rotina, `{ modo: 'pendentes', limite?: number }`. Saída `{ cnpj, provedor, cache: boolean, gravado: boolean, dados }`.
4. Validar o CNPJ com a mesma regra da função `validar_cnpj` (E061): 14 posições, aceitando letras.
5. Cache: para `importador_cnpj` com `consultado_em` há menos de 30 dias e sem `forcar`, devolver o que está gravado, sem chamar provedor.
6. Alternância: tentar `brasilapi_cnpj`, depois `minhareceita_cnpj`, depois `cnpjws_cnpj`. Passar ao seguinte em 429, 5xx, tempo esgotado ou disjuntor aberto.
7. Gravar no destino pedido e abrir uma execução do executor de fonte para o provedor que respondeu.
8. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Códigos em `fonte_dados`: `brasilapi_cnpj`, `minhareceita_cnpj` e `cnpjws_cnpj`. Nenhum pede chave nem variável nova. O CNPJ.ws aceita 3 consultas por minuto: limitar no `_shared` de limite de taxa e pular para o próximo quando estourar. Os limites dos outros dois não estão verificados.
- Permissão por destino: `importador_cnpj`: comprador, coordenador ou administrador (G11); `parceiro`: comprador, coordenador ou administrador (G04); `empresa`: administrador ou diretor (G03). Outro papel recebe 403.
- Destino `importador_cnpj`: upsert pelo `cnpj`, com `importador_id` obrigatório quando a linha não existe. Preenche `razao_social`, `nome_fantasia`, `uf_id` (pela sigla), `cidade`, `endereco` (logradouro, número, complemento, bairro e CEP em uma linha), `data_abertura`, `situacao_cadastral`, `cnae_principal`, `tipo` (`matriz` ou `filial`), `consultado_em = now()` e `fonte_id`. Não toca em `radar_situacao`, `radar_modalidade`, `radar_consultado_em` (a consulta de habilitação tem captcha e é manual) nem em `vinculo_evidencia`. Nunca grava `tipo = 'ligada'`, e linha que já é `ligada` mantém esse tipo: o vínculo é decisão de pessoa.
- Destino `parceiro` e `empresa`: preencher só coluna vazia (`razao_social`, `nome_fantasia`, `uf_id`, `cidade`, `endereco`; em `parceiro`, `documento` e `pais_id` do Brasil; em `empresa`, também `cep`, `cnae_principal` e `inscricao_estadual`). Com `forcar`, sobrescreve. Nunca altera `finance_empresa_id`, `regime` nem os campos de Radar.
- Matriz ou filial: usar o campo do provedor que diz isso. Se a resposta listar outros estabelecimentos da mesma raiz, inserir em `importador_cnpj` como `filial` do mesmo importador, com `consultado_em` nulo, para o modo `pendentes` completar.
- Modo `pendentes` (rotina): consulta até `limite` (padrão 20) linhas de `importador_cnpj` com `consultado_em` nulo.
- Erros: 404 em um provedor passa ao próximo; 404 nos três responde 404 `CNPJ_NAO_ENCONTRADO`. Falha dos três responde 503 `PROVEDORES_INDISPONIVEIS`. CNPJ inválido responde 422 com `fields.cnpj`.
- Privacidade: não gravar nem registrar em log sócios, telefone ou e-mail de pessoa física.

**Pronto quando**
- [ ] As três fixtures vêm de chamada real, sem sócios, e a PR traz a tabela de mapeamento de cada provedor.
- [ ] Teste: com a BrasilAPI respondendo 429, o resultado vem da Minha Receita e `fonte_id` aponta para `minhareceita_cnpj`.
- [ ] Teste: os três provedores com erro 500 respondem 503 `PROVEDORES_INDISPONIVEIS`.
- [ ] Teste: segunda consulta do mesmo CNPJ em menos de 30 dias devolve `cache: true` sem chamada externa.
- [ ] Teste: `radar_situacao` preenchido à mão continua igual depois da consulta.
- [ ] Teste: papel leitor recebe 403; CNPJ com dígito errado recebe 422.

**Como verificar**
`deno test supabase/functions/fonte-cnpj` passa. Com usuário comprador e um importador de teste: `POST /functions/v1/fonte-cnpj` com `{"cnpj":"<cnpj>","destino":"importador_cnpj","importador_id":"<id>"}` responde 200; `select cnpj, tipo, razao_social, situacao_cadastral, consultado_em from importador_cnpj where cnpj = '<cnpj>';` devolve a linha preenchida.

**Não fazer**
- Não baixar os dados abertos mensais do CNPJ (7,9 GB): a pesquisa classifica como "incorporar depois".
- Não automatizar a consulta de habilitação no comércio exterior: tem captcha e entra só como link (E250).
- Não criar `importador_nacional` nem `parceiro` novo: a função só completa o cadastro que a tela criou.

### E242 — Criar o conector da base aberta de homologações da Anatel
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E091, E092, E095, E096, E097, E098, E100, E102, E103, E189, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-anatel` (`plano/contrato/integracoes.md`, seção 2.2); tabelas `homologacao_anatel`, `fornecedor_classe_evidencia`, `resolucao_entidade_fila` (`plano/contrato/dados_04_inteligencia.md`); funções `normalizar_nome_empresa`, `gerar_evidencias_automaticas`, `recalcular_classe_fornecedor` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/functions/fonte-anatel/index.ts`, `supabase/functions/fonte-anatel/schema.ts`, `supabase/functions/fonte-anatel/index.test.ts`, `supabase/functions/fonte-anatel/fixtures/produtos_certificados_recorte.zip`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A14): baixar `https://www.anatel.gov.br/dadosabertos/paineis_de_dados/certificacao_de_produtos/produtos_certificados.zip` (ZIP de cerca de 6,8 MB com CSV de cerca de 49 MB, UTF-8, 161.590 linhas em 26/12/2026). Conferir separador, as dez colunas, o formato da data e se `Número de Homologação` se repete em mais de uma linha. Montar a fixture com 30 linhas reais.
2. Entrada `{ continuar_de?: number, forcar?: boolean }`; saída `{ execucao_id, situacao, linhas_lidas, proxima_linha }`.
3. Baixar o ZIP e calcular o sha256. Igual ao da última execução `concluida` e sem `forcar`: encerrar.
4. Ler o CSV em fluxo, linha a linha, sem carregar o arquivo inteiro, e gravar em lotes de 1.000 por upsert em `homologacao_anatel` pela coluna `numero_homologacao`.
5. Em cada lote, preencher `importador_id` quando `solicitante_cnpj` existe em `importador_cnpj.cnpj`.
6. Para as linhas com `importador_id`, procurar o fabricante em `fornecedor_alias` por `nome_normalizado = normalizar_nome_empresa(fabricante_nome)` com `confirmado = true`. Achou: preencher `fornecedor_id`. Não achou: upsert em `resolucao_entidade_fila` (`tipo = 'fornecedor'`, `nome_bruto`, `nome_normalizado`, `fonte_id`, somando `registros_afetados`).
7. Para cada fornecedor que ganhou homologação nova na rodada, chamar `gerar_evidencias_automaticas(fornecedor_id)` e `recalcular_classe_fornecedor(fornecedor_id)`.
8. Se o tempo da função estiver acabando, fechar o lote, gravar a linha atual em `fonte_execucao.parametros.proxima_linha` e chamar a si mesma com `continuar_de`. Declarar em `supabase/config.toml` e testar.

**Detalhes que não podem faltar**
- Código da fonte: `anatel`. Sem autenticação e sem variável nova. Autenticação da função: rotina, ou JWT de administrador ("Executar agora", regra 5). Agenda (E250): semanal.
- Mapeamento: `Número de Homologação` → `numero_homologacao`; `Data da Homologação` → `data_homologacao`; `Nome do Solicitante` → `solicitante_nome`; `CNPJ do Solicitante` → `solicitante_cnpj` (só letras e números, 14 posições); `Nome do Fabricante` → `fabricante_nome`; `País do Fabricante` → `fabricante_pais`; `Modelo` → `modelo`; `Nome Comercial` → `nome_comercial`; `Tipo do Produto` → `tipo_produto`; `execucao_id` = execução atual. `Situação do Requerimento` não tem coluna; `validade` e `categoria` não existem no arquivo e ficam nulas.
- Linha sem CNPJ do solicitante ou sem nome do fabricante: não gravar; contar em `itens_com_erro`.
- Se o número de homologação se repetir com modelos diferentes, manter uma linha por número e juntar os modelos distintos em `modelo`, separados por `; `. Relatar na PR.
- Só enfileirar nome de fabricante de linha ligada a importador acompanhado. Enfileirar os fabricantes de todas as 161 mil linhas encheria a fila de nomes sem uso.
- A evidência de fábrica é criada por `gerar_evidencias_automaticas` (tipo `anatel_fabricante`), para existir um caminho só. O conector não insere direto em `fornecedor_classe_evidencia`.
- A função tem limite de tempo e de memória: por isso a leitura em fluxo e a continuação. Se mesmo assim não couber, a saída prevista na pesquisa (`pesquisa/07`, seção 12) é rodar a carga em tarefa agendada do GitHub: isso mexe em `.github/`, então registrar em `PROGRESSO.md` e deixar a PR aberta para o dono.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`. Tempo limite de 120 segundos no download.

**Pronto quando**
- [ ] A fixture vem do arquivo real e a PR diz se o número de homologação se repete.
- [ ] Teste: linha cujo solicitante é CNPJ de importador de teste fica com `importador_id` preenchido.
- [ ] Teste: fabricante com apelido confirmado fica com `fornecedor_id`; sem apelido, entra uma linha em `resolucao_entidade_fila` com `tipo = 'fornecedor'`.
- [ ] Teste: fabricante de linha sem importador acompanhado não entra na fila.
- [ ] Teste: `gerar_evidencias_automaticas` é chamada uma vez por fornecedor ligado.
- [ ] Teste: execução interrompida no meio continua da linha gravada e não duplica homologação.

**Como verificar**
`deno test supabase/functions/fonte-anatel` passa. Depois de uma execução real: `select count(*) from homologacao_anatel;` devolve o número de homologações distintas do arquivo; `select count(*) from homologacao_anatel where importador_id is not null;` devolve as homologações dos importadores acompanhados; `select tipo, status, count(*) from resolucao_entidade_fila group by 1, 2;` mostra os fabricantes pendentes.

**Não fazer**
- Não baixar as bases da Anvisa: a pesquisa classifica como "incorporar depois".
- Não criar `fornecedor_exterior` a partir do nome do fabricante: isso é decisão de pessoa na fila de nomes (`resolver_entidade`).
- Não marcar produto como homologado: a conformidade do produto é da E180.

### E243 — Criar o conector de feriados do Brasil, da China e da Índia
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E041, E049, E091, E092, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-feriados` (`plano/contrato/integracoes.md`, seção 2.2); tabela `feriado` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/functions/fonte-feriados/index.ts`, `supabase/functions/fonte-feriados/schema.ts`, `supabase/functions/fonte-feriados/index.test.ts`, `supabase/functions/fonte-feriados/fixtures/brasilapi_2027.json`, `fixtures/holiday_cn_2027.json`, `fixtures/nager_cn_2027.json`, `fixtures/india.ics`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, fichas A19 e D7): `GET https://brasilapi.com.br/api/feriados/v1/2027`, `GET https://raw.githubusercontent.com/NateScarlet/holiday-cn/master/2027.json` e `GET https://date.nager.at/api/v3/PublicHolidays/2027/CN`. Gravar as fixtures. A pesquisa diz que o calendário público do Google da Índia respondeu em ICS, mas não traz o endereço: localizar, conferir, gravar a fixture e guardar o endereço em `fonte_dados.url_base` da fonte da Índia, marcado "a conferir".
2. Entrada `{ anos?: number[] }` (padrão: o ano atual e o seguinte); saída com uma execução por fonte.
3. Brasil, fonte `brasilapi_feriados`: campos `date`, `name`, `type`, `weekday`. Só feriados nacionais.
4. China, fonte `holiday_cn`: cada entrada tem `name`, `date` e `isOffDay`. Juntar os dias seguidos de folga (`isOffDay = true`) com o mesmo `name` em um período.
5. China, reserva `nager_date`: usar só quando o `holiday_cn` falhar.
6. Índia, fonte `google_calendario_india`: ler os eventos do ICS (data e título).
7. Gravar em `feriado` por upsert na chave `(pais_id, data_inicio, nome)`. Declarar em `supabase/config.toml` e testar.

**Detalhes que não podem faltar**
- Códigos em `fonte_dados`: `brasilapi_feriados`, `holiday_cn`, `nager_date` e `google_calendario_india`. Nenhum pede chave nem variável nova. Autenticação da função: rotina, ou JWT de administrador ("Executar agora", regra 5). Agenda (E250): mensal.
- Mapeamento: `pais_id` do país; `uf_id` nulo; `data_inicio` e `data_fim` (iguais em feriado de um dia); `nome`; `tipo = 'feriado'`; `fonte` = código da fonte.
- Dias de compensação da China (`isOffDay = false`: dia de fim de semana trabalhado): não viram linha. Entram em `impacto_md` do feriado de mesmo `name`, no texto "Dias de compensação trabalhados: AAAA-MM-DD, AAAA-MM-DD".
- Índia: gravar em `impacto_md` "Os feriados da Índia variam por estado. Confirmar com o fornecedor."
- O conector só altera linha cuja coluna `fonte` é um dos quatro códigos. Parada de fábrica, alta temporada e porto fechado carregados pela E220 (outros `tipo` e outra `fonte`) nunca são tocados.
- O arquivo da China do ano seguinte só existe depois do aviso oficial de novembro: 404 no ano seguinte não é erro; fechar `concluida_com_avisos`.
- A raiz do JSON do `holiday_cn` e os campos do Nager.Date não estão descritos na pesquisa: tirar da chamada real.
- Nager.Date não cobre a Índia (devolveu 204). Calendarific fica fora: só se o calendário da Índia falhar. Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`.

**Pronto quando**
- [ ] As fixtures vêm de chamada real e o endereço do calendário da Índia está em `fonte_dados.url_base`, não no código.
- [ ] Teste: uma sequência de dias de folga da China com o mesmo nome vira uma linha, com `data_inicio` e `data_fim` certos.
- [ ] Teste: dia de compensação aparece em `impacto_md` e não vira linha.
- [ ] Teste: linha com `tipo = 'parada_fabrica'` e outra `fonte` continua igual depois da execução.
- [ ] Teste: 404 do arquivo da China do ano seguinte fecha `concluida_com_avisos`.
- [ ] Segunda execução não cria linha.

**Como verificar**
`deno test supabase/functions/fonte-feriados` passa. Depois de uma execução real: `select p.codigo_iso2, f.fonte, count(*) from feriado f join pais p on p.id = f.pais_id where f.data_inicio >= '2027-01-01' and f.data_inicio < '2028-01-01' group by 1, 2 order by 1;` devolve linhas de BR (`brasilapi_feriados`), CN (`holiday_cn`) e IN (`google_calendario_india`).

**Não fazer**
- Não carregar o período de parada de fábrica do Ano Novo Chinês: é da carga E220.
- Não gravar feriado estadual ou municipal do Brasil: a fonte só tem os nacionais.
- Não usar estes feriados para decidir dia útil da PTAX (E235).

### E244 — Criar a carga de portos e aeroportos pelo UN/LOCODE
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E041, E045, E091, E092, E221, E222, E223, E224, E225, E226
- **Contrato:** borda `fonte-unlocode` (`plano/contrato/integracoes.md`, seção 2.2); tabela `local_logistico` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/functions/fonte-unlocode/index.ts`, `supabase/functions/fonte-unlocode/schema.ts`, `supabase/functions/fonte-unlocode/index.test.ts`, `supabase/functions/fonte-unlocode/fixtures/code-list_recorte.csv`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha D5): baixar `https://raw.githubusercontent.com/datasets/un-locode/main/data/code-list.csv` (colunas `Country`, `Location`, `Name`, `Subdivision`, `Function`, `Coordinates`). Montar a fixture com as linhas reais de BRSSZ, BRPNG, BRIOA, BRNVT, CNYTN e INNSA, um aeroporto e um local que não é porto nem aeroporto.
2. Conferir na publicação oficial (`https://unlocode.unece.org/publications/`) o significado de cada posição de `Function` e o formato de `Coordinates`. A pesquisa não descreve nenhum dos dois: anotar na PR o que foi lido.
3. Entrada `{ paises?: string[] }` (padrão `["BR","CN","IN","HK"]`); saída `{ execucao_id, itens_lidos, itens_novos, itens_atualizados, itens_duplicados }`.
4. Ler o CSV em fluxo e ficar só com as linhas dos países pedidos que são porto ou aeroporto.
5. Gravar em `local_logistico` pela regra de inserção e complemento abaixo.
6. Escrever os testes. A função exige JWT: fica com `verify_jwt = true`, sem entrada nova em `supabase/config.toml`.

**Detalhes que não podem faltar**
- Código da fonte: `unlocode`. Sem autenticação na fonte e sem variável nova. Autenticação da função: usuário administrador (o contrato diz "manual"). Sem agenda: a lista tem duas edições por ano e a carga é disparada à mão.
- Mapeamento: `Country` + `Location` → `unlocode` (por exemplo `BR` + `SSZ` = `BRSSZ`); `Name` → `nome` e `cidade`; `Country` → `pais_id`; `Subdivision` → `uf_id` quando o país é Brasil e a sigla existe em `uf`; `Function` → `tipo` (`porto` ou `aeroporto`; local com as duas funções entra como `porto`); `Coordinates` → `latitude` e `longitude` em graus decimais; `ativo = true`.
- Regra de gravação pelo `unlocode`: não existe, insere. Existe: preenche só `latitude`, `longitude` e `uf_id` quando estão vazios, e acrescenta o `Name` em `nome_alternativos` se for diferente do `nome`. Nunca muda `tipo`, `nome`, `operador`, `codigo_urf`, `codigo_recinto`, `pai_id`, `recebe_asia_direto` nem `url_programacao_navios`: esses vêm da carga curada da E210.
- Terminais, portos secos e recintos não existem no UN/LOCODE: continuam vindo da E210.
- A licença do espelho é declarada incerta pelo mantenedor (`pesquisa/07`, ficha D5): gravar isso em `fonte_dados.termos_uso_md` na E250 e preferir a publicação oficial quando o dono pedir.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`. Coordenada ilegível: gravar o local sem latitude e longitude e contar o aviso.

**Pronto quando**
- [ ] A PR traz o significado de `Function` e o formato de `Coordinates` lidos na publicação oficial.
- [ ] Teste: as seis linhas de porto da fixture são gravadas com o `unlocode` certo; o local que não é porto nem aeroporto não entra.
- [ ] Teste: local já existente com `operador` preenchido mantém `operador`, `tipo` e `nome`, e ganha só coordenada e nome alternativo.
- [ ] Teste: papel coordenador recebe 403; administrador recebe 200.
- [ ] Segunda execução termina com zero novos.

**Como verificar**
`deno test supabase/functions/fonte-unlocode` passa. Depois de uma execução real como administrador: `select unlocode, tipo, latitude is not null as tem_coord from local_logistico where unlocode in ('BRSSZ','BRPNG','BRIOA','BRNVT','CNYTN','INNSA') order by 1;` devolve as seis linhas.

**Não fazer**
- Não carregar o mundo inteiro: só os países pedidos.
- Não criar rota, tarifa nem terminal: são da E210.
- Não agendar esta função.

### E245 — Criar o conector das medidas de defesa comercial em vigor
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E041, E057, E091, E092, E093, E163, E164, E217, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-defesa-comercial` (`plano/contrato/integracoes.md`, seção 2.2); tabela `medida_defesa_comercial` (`plano/contrato/dados_02_referencia.md`); tabelas `alerta` e `regra_alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`)
- **Arquivos:** `supabase/functions/fonte-defesa-comercial/index.ts`, `supabase/functions/fonte-defesa-comercial/schema.ts`, `supabase/functions/fonte-defesa-comercial/leitor.ts`, `supabase/functions/fonte-defesa-comercial/index.test.ts`, `supabase/functions/fonte-defesa-comercial/fixtures/medidas_em_vigor.html`, `fixtures/medidas_em_vigor_alterada.html`, `fixtures/produto_canetas.html`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha F6): `GET https://www.gov.br/mdic/pt-br/assuntos/comercio-exterior/defesa-comercial-e-interesse-publico/medidas-em-vigor/medidas-em-vigor`. A página é HTML com uma tabela (`PRODUTO`, `MEDIDA`, `ORIGEM`, `PRAZO DE VIGÊNCIA`; 97 linhas em 27/12/2026). Não há planilha. Abrir também a página de um produto (canetas esferográficas, NCM 9608.10.00). Gravar as fixtures; a segunda é a primeira com uma linha mudada, uma removida e uma nova.
2. Em `leitor.ts`, ler a tabela e devolver uma entrada por linha: `produto`, `medida`, `origem`, `prazo` e o endereço da página do produto.
3. Gravar cada entrada em `fonte_item_bruto` (`tipo_item = 'medida_defesa'`, `id_externo` = endereço da página do produto + `|` + origem, `payload` = a entrada, `processado_em = now()`).
4. Comparar com a rodada anterior da mesma fonte: **nova** (`id_externo` que não existia), **alterada** (mesmo `id_externo`, outro hash) e **removida** (existia e não veio).
5. Para cada nova ou alterada, baixar a página do produto, gravar em `fonte_item_bruto` (`tipo_item = 'medida_defesa_detalhe'`) e tentar extrair NCM, países, direito aplicado e ato.
6. Quando todos os campos obrigatórios foram extraídos, inserir a medida candidata em `medida_defesa_comercial` com `ativo = false` e `conferido_em` nulo.
7. Abrir um alerta de revisão por mudança e por empresa. Declarar a função em `supabase/config.toml` e testar.

**Detalhes que não podem faltar**
- Código da fonte: `mdic_defesa_comercial`. Sem autenticação e sem variável nova. Autenticação da função: rotina, ou JWT de administrador ("Executar agora", regra 5). Agenda (E250): semanal.
- **Mudança não vale no cálculo antes de uma pessoa revisar.** O motor de custo e o verificador só leem medida com `ativo = true`. O conector nunca liga `ativo`, nunca altera valor de medida ativa e nunca encerra medida. Quem revisa confere na página oficial, corrige os campos e marca `ativo = true` e `conferido_em` no cadastro de NCM (tela `/cadastros/ncm`, E441), com papel administrador ou financeiro (grupo G02).
- Campos da candidata: `tipo` (pelo texto de `MEDIDA`: antidumping, compensatória ou salvaguarda); `ncm_prefixo` (uma linha por NCM da página, sem pontos); `produto_descricao`; `pais_origem_id` (uma linha por país de `ORIGEM`); `tipo_direito`, `valor` e `unidade` (do direito aplicado: `ad_valorem` com `unidade = 'pct'`; `especifica` com dinheiro por unidade física, como `USD/kg`); `ato_normativo`; `vigencia_inicio` e `vigencia_fim` (de `PRAZO DE VIGÊNCIA`); `fonte_url` = página do produto. Faltou qualquer campo obrigatório: não inserir; só o alerta.
- Alerta: regra `PARAMETRO_FISCAL_SEM_CONFERENCIA` de `regra_alerta` (carga E217); `entidade_tipo = 'medida_defesa_comercial'` e `entidade_id` = a candidata ou a medida ativa atingida; quando não houver nenhuma das duas, `entidade_tipo = 'fonte_item_bruto'` e `entidade_id` = o item bruto; `severidade = 'alta'`; `titulo` "Medida de defesa comercial nova, alterada ou removida: <produto> (<origem>)"; `dados` com o tipo da mudança, o endereço e o `item_bruto_id`; `chave_dedup = 'PARAMETRO_FISCAL_SEM_CONFERENCIA|medida_defesa:<id_externo>:<hash>|<tenant_id>'`. Uma linha por empresa de `tenants`, com `tenant_id` explícito. `ON CONFLICT (chave_dedup) DO NOTHING`.
- Removida: só alerta "saiu da página oficial: conferir se a medida acabou". A medida continua ativa até a pessoa encerrar.
- Primeira execução (fonte sem item bruto anterior): gravar o bruto e abrir um alerta só, "Conferir as medidas carregadas contra a página oficial (N linhas)". Não criar candidata.
- Leitor quebrado (zero linhas ou cabeçalho diferente): fechar `falhou` sem comparar. Tabela vazia não significa que as medidas acabaram.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`.

**Pronto quando**
- [ ] As fixtures vêm da página real; a PR lista divergências ou diz "nenhuma".
- [ ] Teste: a primeira execução grava 97 itens brutos (ou o número real) e abre um alerta só.
- [ ] Teste: com a fixture alterada, a execução acha uma nova, uma alterada e uma removida, e abre três alertas por empresa.
- [ ] Teste: a candidata nasce com `ativo = false` e `conferido_em` nulo; nenhuma medida ativa muda de valor.
- [ ] Teste: página de produto sem direito legível gera alerta e nenhuma linha em `medida_defesa_comercial`.
- [ ] Teste: HTML sem tabela fecha `falhou` e não abre alerta de remoção.
- [ ] Rodar duas vezes a mesma página não repete alerta.

**Como verificar**
`deno test supabase/functions/fonte-defesa-comercial` passa. Depois de duas execuções locais (a segunda com a página alterada servida pelo teste): `select ativo, conferido_em, count(*) from medida_defesa_comercial where fonte_url like '%medidas-em-vigor%' group by 1, 2;` mostra as candidatas com `ativo = false`; `select titulo, status from alerta where chave_dedup like 'PARAMETRO_FISCAL_SEM_CONFERENCIA|medida_defesa:%' order by created_at desc limit 5;` mostra os alertas abertos.

**Não fazer**
- Não ligar `ativo` nem preencher `conferido_em` pelo conector.
- Não apagar nem encerrar medida que saiu da página.
- Não marcar `tem_antidumping` em item de processo: é de `verificar_conformidade_processo` (E180).
- Não criar regra de alerta nova: usar a que a E217 carregou.

### E246 — Criar o conector de listas de sanções e a triagem de fornecedor
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E063, E071, E075, E091, E092, E093, E097, E098, E163, E164, E182, E217, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-sancoes` (`plano/contrato/integracoes.md`, seção 2.2); tabela `fonte_item_bruto` (`plano/contrato/dados_04_inteligencia.md`); tabela `alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`); função `normalizar_nome_empresa` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/functions/fonte-sancoes/index.ts`, `supabase/functions/fonte-sancoes/schema.ts`, `supabase/functions/fonte-sancoes/listas.ts`, `supabase/functions/fonte-sancoes/triagem.ts`, `supabase/functions/fonte-sancoes/index.test.ts`, `supabase/functions/fonte-sancoes/fixtures/ofac_sdn_recorte.csv`, `fixtures/onu_recorte.xml`, `fixtures/ue_recorte.xml`, `fixtures/eua_csl_recorte.json`, `supabase/migrations/<carimbo>_triagem_sancoes_na_hora.sql`, `supabase/rollbacks/<carimbo>_revert_triagem_sancoes_na_hora.sql`, `supabase/tests/triagem_sancoes_na_hora.test.sql`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, fichas F1 a F4): OFAC `GET https://sanctionslistservice.ofac.treas.gov/api/PublicationPreview/exports/SDN.CSV` e `.../CONS_PRIM.CSV` (CSV sem cabeçalho: número, nome, tipo, programa, observações); ONU `GET https://scsanctions.un.org/resources/xml/en/consolidated.xml`; União Europeia: o endereço completo está na ficha F3 (o parâmetro `token` faz parte do link público; copiar de lá); Estados Unidos `GET https://data.trade.gov/downloadable_consolidated_screening_list/v1/consolidated.json` (`source`, `programs`, `name`, `alt_names`). Gravar um recorte de cada, só com entidades, e conferir os valores do campo de tipo.
2. Em `listas.ts`, criar um leitor por lista que devolve `{ lista, id_externo, nome, nomes_alternativos[], tipo, programa }`. Ficar só com organizações: não guardar pessoa física, navio nem aeronave.
3. Entrada de rotina `{ lista?: 'ofac'|'onu_sancoes'|'ue_sancoes'|'eua_csl' }`: sem `lista`, a função chama a si mesma uma vez para cada uma. Entrada de triagem na hora, de usuário ou de rotina, `{ fornecedor_id }`; só de rotina, `{ dado_bancario_id }`: comparam com as listas já gravadas, sem baixar nada.
4. Para a lista pedida: baixar em fluxo e gravar cada entidade em `fonte_item_bruto` (`tipo_item = 'sancao_entidade'`, `id_externo`, `payload` do passo 2, `processado_em = now()`).
5. Em `triagem.ts`, comparar no banco, em uma consulta pela conexão de serviço, os nomes da lista com os nomes dos fornecedores e dos bancos.
6. Abrir alerta para cada coincidência e gravar em `fornecedor_exterior` `sancao_triado_em = now()` e `sancao_resultado` (`achado` ou `limpo`), também quando nada foi encontrado: triagem limpa é a evidência do item de diligência.
7. Criar a migração da triagem na hora: dois gatilhos `AFTER INSERT`, `trg_fornecedor_exterior_triar_sancoes` e `trg_fornecedor_dado_bancario_triar_sancoes`, cuja função (`SECURITY DEFINER`, com `SET search_path = public, pg_temp`) chama a função de borda por `_invoke_edge_function` só com o identificador. Conferir na migração da E028 como ela recebe o corpo. A chamada é assíncrona: falha nela (segredo ausente no cofre, por exemplo) vira aviso no log do banco e não impede a gravação do fornecedor nem da conta.
8. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Códigos em `fonte_dados`: `ofac`, `onu_sancoes`, `ue_sancoes` e `eua_csl`. Nenhum pede chave; a função usa `SUPABASE_DB_URL`, que já existe. Autenticação da função: rotina, ou JWT de comprador, coordenador ou administrador para a triagem de um fornecedor. Agenda (E250): semanal.
- Nomes comparados, depois de `normalizar_nome_empresa`: do lado do cadastro, `fornecedor_exterior.nome_en`, `nome_local` e `nome_curto`, `fornecedor_alias.nome_normalizado`, e `fornecedor_dado_bancario.banco` e `beneficiario`; do lado da lista, `nome` e `nomes_alternativos` do `payload`. Dados bancários: ler só `id`, `fornecedor_id`, `banco`, `beneficiario` e `tenant_id`. Nunca ler a coluna `conta`, nem mandar banco ou beneficiário no corpo da chamada do gatilho.
- `sancao_resultado` só vai a `limpo` se há lista gravada de cada fonte ligada. Sem nenhuma lista gravada, fica `nao_triado`, sem mudar `sancao_triado_em`. A rodada semanal refaz a comparação depois de cada lista e atualiza as duas colunas. Coincidência acima do limiar conta como `achado` até uma pessoa resolver o alerta.
- Conta de parceiro (`fornecedor_dado_bancario.parceiro_id`): o alerta usa `entidade_tipo = 'parceiro'`; `parceiro` não tem as colunas de triagem.
- Regra de coincidência: nome normalizado igual: alerta com `severidade = 'critica'`. Semelhança do `pg_trgm` igual ou acima de `fonte_dados.configuracao.limiar_semelhanca` (padrão 0,90, ajustável): alerta com `severidade = 'alta'` e título começando por "Possível coincidência".
- Alerta: regra `FORNECEDOR_EM_SANCAO` (carga E217); `entidade_tipo = 'fornecedor_exterior'`; `entidade_id` = o fornecedor; `tenant_id` = o do fornecedor; `titulo` "Fornecedor em lista de sanções: <nome>" ou "Banco do fornecedor em lista de sanções: <banco>"; `dados` com `lista`, `id_externo`, `item_bruto_id`, nome na lista, nome no cadastro, semelhança e alvo (`fornecedor` ou `banco`); `chave_dedup = 'FORNECEDOR_EM_SANCAO|fornecedor_exterior:<id>|<lista>:<id_externo>'`; `ON CONFLICT (chave_dedup) DO NOTHING`. Regra inativa ou ausente: não abrir alerta e fechar `concluida_com_avisos`.
- A comparação roda no banco (`normalizar_nome_empresa` e `similarity`), pela conexão de `SUPABASE_DB_URL`. Não criar função nova no banco.
- O arquivo da União Europeia tem cerca de 32,5 MB e levou 24 segundos no teste da pesquisa: ler em fluxo, com tempo limite de 120 segundos. Se não couber no limite da função, deixar `ue_sancoes` com `ativa = false`, registrar em `PROGRESSO.md` e propor ao dono a tarefa agendada do GitHub (mexe em `.github/`: PR aberta).
- Triagem de um fornecedor: devolve `{ coincidencias: [...], resultado, triado_em }` e abre os mesmos alertas. No modo usuário, o fornecedor é lido antes com o cliente do próprio usuário (regra comum 10): a conexão de `SUPABASE_DB_URL` passa por cima da RLS.
- Erros da fonte, lista por lista: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente. A falha de uma lista não impede as outras.

**Pronto quando**
- [ ] Os quatro recortes vêm de arquivo real e só têm organizações.
- [ ] Teste: fornecedor com `nome_en` igual a um nome da lista gera um alerta `critica` com a regra `FORNECEDOR_EM_SANCAO`.
- [ ] Teste: banco de fornecedor igual a um nome da lista gera alerta com alvo `banco`, e a consulta não seleciona a coluna `conta`.
- [ ] Teste: nome parecido acima do limiar gera alerta `alta` com "Possível coincidência"; abaixo do limiar não gera nada.
- [ ] Teste: segunda execução com a mesma lista não repete alerta nem item bruto.
- [ ] Teste: fornecedor sem coincidência fica com `sancao_resultado = 'limpo'` e `sancao_triado_em` preenchido; sem lista gravada, continua `nao_triado`.
- [ ] Teste de banco: inserir fornecedor e propor conta registram uma chamada cada um em `edge_function_calls`; sem segredo no cofre, a gravação passa do mesmo jeito.
- [ ] Teste: usuário de outra empresa que pede a triagem do fornecedor recebe 404.
- [ ] Teste: a lista da ONU com erro 500 não impede a da OFAC de concluir.
- [ ] Papel leitor recebe 403 na triagem.

**Como verificar**
`deno test supabase/functions/fonte-sancoes` passa. Depois de uma execução local com as fixtures e um fornecedor de teste com nome igual ao de uma entidade do recorte: `select severidade, titulo, status from alerta where chave_dedup like 'FORNECEDOR_EM_SANCAO|%';` devolve um alerta aberto e crítico; `select f.codigo, count(*) from fonte_item_bruto b join fonte_dados f on f.id = b.fonte_id where b.tipo_item = 'sancao_entidade' group by 1;` mostra as quatro listas.

**Não fazer**
- Não bloquear pagamento nem mudar `status` do fornecedor: o alerta é para pessoa decidir.
- Não usar OpenSanctions: uso comercial pede licença (`pesquisa/07`, ficha F5).
- Não guardar pessoa física das listas.

### E247 — Criar o conector de registro de empresas no exterior: Hong Kong e identificador LEI
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E071, E091, E092, E102, E189, E221, E222, E223, E224, E225, E226
- **Contrato:** borda `fonte-registro-empresa` (`plano/contrato/integracoes.md`, seção 2.2); tabela `fornecedor_exterior` (`plano/contrato/dados_05_sourcing.md`); tabela `fornecedor_classe_evidencia` (`plano/contrato/dados_04_inteligencia.md`); função `recalcular_classe_fornecedor` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/functions/fonte-registro-empresa/index.ts`, `supabase/functions/fonte-registro-empresa/schema.ts`, `supabase/functions/fonte-registro-empresa/index.test.ts`, `supabase/functions/fonte-registro-empresa/fixtures/hk_busca_nome.json`, `fixtures/gleif_busca_nome.json`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, fichas B4 e B6): Hong Kong `GET https://data.cr.gov.hk/cr/api/api/v1/api_builder/json/local/search?query[0][key1]=Comp_name&query[0][key2]=begins_with&query[0][key3]=<NOME>`; LEI `GET https://api.gleif.org/api/v1/lei-records?filter[entity.legalName]=<NOME>&page[size]=5`. Gravar as duas fixtures com uma empresa real de Hong Kong citada em `HISTORICO.md`.
2. Em `schema.ts`, entrada `{ fornecedor_id, registro: 'hk'|'lei', termo?: string, aplicar?: { id_externo: string } }`. Saída `{ candidatos: [...] }` na busca e `{ aplicado: true, evidencia_id }` na aplicação.
3. Busca (sem `aplicar`): usar `termo` ou `fornecedor_exterior.nome_en`, chamar o registro e devolver os candidatos, sem gravar nada no fornecedor.
4. Aplicação (com `aplicar`): refazer a consulta, achar o candidato escolhido, preencher o fornecedor e gravar a evidência.
5. Chamar `recalcular_classe_fornecedor(fornecedor_id)`.
6. Escrever os testes. A função fica com `verify_jwt = true`.

**Detalhes que não podem faltar**
- Códigos em `fonte_dados`: `hk_registro` e `gleif`. Nenhum pede chave nem variável nova. Autenticação da função: usuário comprador, coordenador ou administrador (grupo G07).
- Campos de Hong Kong: `Brn`, `English_Company_Name`, `Chinese_Company_Name`, `Address_of_Registered_Office`, `Company_Type`, `Date_of_Incorporation`. Mapeamento na aplicação: `Brn` → `codigo_registro`; `Chinese_Company_Name` → `nome_local`; `Date_of_Incorporation` → `data_fundacao`; `Address_of_Registered_Office` → `endereco`. Preencher só coluna vazia.
- Campos do LEI: `lei`, `entity.legalName`, `otherNames`, `legalAddress`, `status`. O fornecedor não tem coluna para o LEI: o código vai na descrição da evidência; `legalAddress` preenche `endereco` só se estiver vazio.
- Evidência em `fornecedor_classe_evidencia`: `tipo = 'registro_empresarial'`; `aponta_para = 'neutro'`; `peso = 0`; `descricao` "Registro confirmado em Hong Kong: nº <Brn>, tipo <Company_Type>, constituída em <data>" ou "LEI <lei>, situação <status>, nome legal <legalName>"; `fonte_url` = o endereço consultado; `fonte_id`; `observado_em` = hoje; `registrado_por` = o usuário; `automatica = false`. O registro confirma que a empresa existe, não que ela fabrica: por isso peso zero. A pessoa pode editar o peso depois.
- O registro de Hong Kong demora de 3 a 8 segundos: tempo limite de 20 segundos. Limite de requisições não verificado: limitar a 10 chamadas por minuto por usuário. A pesquisa testou busca por nome e por número, mas só publica a consulta por nome: conferir na chamada real a chave da busca por número antes de usar.
- Nada encontrado: responder 200 com `candidatos: []` e a mensagem "Nada encontrado. O registro de Hong Kong só lista empresas ativas." ou "Nada encontrado. Só tem LEI quem pediu o código; costuma ser exportador maior."
- Erros da fonte: 401 ou 403, não repetir; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas. Persistindo, responder ao usuário 502 `FONTE_INDISPONIVEL` no contrato único de erro.
- Empresa da China continental não está aqui: o registro oficial chinês bloqueia acesso automático e entra só como link (E250).

**Pronto quando**
- [ ] As fixtures vêm de chamada real e a PR lista divergências ou diz "nenhuma".
- [ ] Teste: a busca devolve candidatos e não altera `fornecedor_exterior`.
- [ ] Teste: a aplicação preenche `codigo_registro`, `nome_local` e `data_fundacao` quando vazios e não sobrescreve valor já digitado.
- [ ] Teste: a aplicação cria uma evidência `registro_empresarial` com peso 0 e chama `recalcular_classe_fornecedor`.
- [ ] Teste: aplicar duas vezes o mesmo candidato não cria segunda evidência.
- [ ] Papel leitor e papel assistente recebem 403.

**Como verificar**
`deno test supabase/functions/fonte-registro-empresa` passa. Com usuário comprador: buscar com `{"fornecedor_id":"<id>","registro":"hk"}`, aplicar o primeiro candidato e conferir: `select codigo_registro, nome_local, data_fundacao from fornecedor_exterior where id = '<id>';` mostra os campos preenchidos; `select tipo, aponta_para, peso, descricao from fornecedor_classe_evidencia where fornecedor_id = '<id>';` mostra a evidência.

**Não fazer**
- Não consultar o registro chinês, a Qichacha nem os registros da Índia: ficam como link ou "incorporar depois".
- Não definir a classe do fornecedor: quem define é `recalcular_classe_fornecedor`.
- Não usar OpenCorporates: a pesquisa descartou pelo preço.

### E248 — Criar o conector de índices de frete
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E091, E092, E135, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** borda `fonte-indice-frete` (`plano/contrato/integracoes.md`, seção 2.2); tabela `indice_frete` (`plano/contrato/dados_07_logistica.md`)
- **Arquivos:** `supabase/functions/fonte-indice-frete/index.ts`, `supabase/functions/fonte-indice-frete/schema.ts`, `supabase/functions/fonte-indice-frete/index.test.ts`, `supabase/functions/fonte-indice-frete/fixtures/ccfi.json`, `fixtures/scfi.json`, `supabase/config.toml`

**O que fazer**
1. Chamada real de conferência (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha D6): `GET https://en.sse.net.cn/currentIndex?indexName=ccfi` e o mesmo com `indexName=scfi`. Gravar as duas fixtures. A pesquisa não lista os nomes dos campos: anotar na PR a estrutura real (onde vêm a data, o índice composto e as rotas).
2. Em `schema.ts`, validar a resposta com zod. Formato diferente do gravado é erro.
3. CCFI: gravar o índice composto e cada uma das 12 rotas.
4. SCFI: gravar só o composto. As rotas vêm vazias sem login, inclusive a de Santos.
5. Fazer upsert em `indice_frete` pela chave `(codigo, data)`.
6. Declarar a função em `supabase/config.toml` e escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `sse_frete`. Sem autenticação e sem variável nova. Autenticação da função: rotina, ou JWT de administrador ("Executar agora", regra 5). Agenda (E250): semanal, aos sábados (o índice é semanal).
- Códigos gravados em `indice_frete.codigo`: `CCFI` (composto), `SCFI` (composto) e `CCFI_<ROTA>` para cada rota, com o nome da rota em maiúsculas, sem acento e com `_` no lugar de espaço. A rota da América do Sul fica `CCFI_AMERICA_DO_SUL`.
- Mapeamento: data do índice → `data`; valor → `valor`; `unidade = 'pontos'`; nome da rota como veio → `rota`; `fonte_id` da fonte.
- O endereço é o que a própria página da bolsa usa: não tem documentação nem termos publicados (`pesquisa/07`, seção 12). Por isso: uma chamada por índice por semana; formato inesperado fecha `falhou` com `erro_resumo = 'formato inesperado'`, sem gravar parcial.
- Só existe o valor corrente: o histórico se forma semana a semana. Não há carga retroativa.
- Rota vazia ou valor nulo: não gravar a linha.
- A rota Xangai–Santos do SCFI não é pública: o sistema usa `CCFI_AMERICA_DO_SUL` como tendência de frete para o Brasil.
- Erros da fonte: 401 ou 403, não repetir e fechar `falhou`; 429, esperar o `Retry-After` (ou 60 segundos) e repetir até 3 vezes; 5xx ou tempo esgotado, até 3 tentativas com espera crescente e, persistindo, `falhou`. Três execuções seguidas com falha acionam a regra `FONTE_FALHANDO` pela rotina de alertas (E267); este conector não abre alerta.

**Pronto quando**
- [ ] As fixtures vêm de chamada real e a PR descreve a estrutura da resposta.
- [ ] Teste: a fixture do CCFI gera 13 linhas (composto e 12 rotas), entre elas `CCFI_AMERICA_DO_SUL`.
- [ ] Teste: a fixture do SCFI gera uma linha, `SCFI`.
- [ ] Teste: resposta com estrutura diferente fecha `falhou` e não grava nada.
- [ ] Segunda execução na mesma semana não cria linha.

**Como verificar**
`deno test supabase/functions/fonte-indice-frete` passa. Depois de uma execução real: `select codigo, data, valor, unidade from indice_frete where codigo in ('CCFI','SCFI','CCFI_AMERICA_DO_SUL') order by 1;` devolve três linhas (em 25/12/2026 a pesquisa leu 1.244,24 para a América do Sul e 3.881,20 para o SCFI composto).

**Não fazer**
- Não fazer login na bolsa nem tentar ler as rotas fechadas do SCFI.
- Não incluir FBX nem Drewry: sem rota para o Brasil e sem API gratuita; entram só como link (E250).
- Não projetar preço de frete: a tabela guarda só o índice.

### E249 — Criar o conector autenticado do Portal Único: tratamento tributário e administrativo, situação da DUIMP e avisos
- **Fase:** F15 · **Tipo:** borda
- **Depende de:** E028, E056, E185, E091, E092, E093, E138, E163, E164, E169, E173, E221, E222, E223, E224, E225, E226, E228
- **Contrato:** bordas `fonte-portal-unico` e `webhook-portal-unico` (`plano/contrato/integracoes.md`, seções 2.2 e 4); tabelas `ncm_exigencia` (`plano/contrato/dados_02_referencia.md`), `declaracao_importacao` (`plano/contrato/dados_08_aduana_fiscal.md`), `webhook_events` (`plano/contrato/dados_01_base_e_transversais.md`), `alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`); variáveis `PORTAL_UNICO_AMBIENTE`, `PORTAL_UNICO_CLIENT_ID`, `PORTAL_UNICO_CLIENT_SECRET`, `PORTAL_UNICO_ROLE_TYPE`
- **Arquivos:** `supabase/functions/fonte-portal-unico/index.ts`, `supabase/functions/fonte-portal-unico/schema.ts`, `supabase/functions/fonte-portal-unico/cliente.ts`, `supabase/functions/fonte-portal-unico/index.test.ts`, `supabase/functions/fonte-portal-unico/fixtures/ttce_capitulo.json`, `fixtures/simular_ta.json`, `fixtures/duimp_consulta.json`, `fixtures/duimp_valores_calculados.json`, `supabase/functions/webhook-portal-unico/index.ts`, `supabase/functions/webhook-portal-unico/schema.ts`, `supabase/functions/webhook-portal-unico/index.test.ts`, `supabase/functions/webhook-portal-unico/fixtures/dimp_situacao_import.json`, `fixtures/catp_prod_desativado.json`, `supabase/config.toml`

**O que fazer**
1. Conferência: a empresa ainda não tem chave de acesso, então não há chamada real nesta etapa. Montar as fixtures com os exemplos de `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seções 4.4, 4.5, 4.6 e 4.10, com um comentário no topo "montada da documentação, não de chamada real". Quando houver chave, repetir a conferência só no ambiente de validação e trocar as fixtures.
2. `cliente.ts`: escolher o endereço por `PORTAL_UNICO_AMBIENTE` (`validacao` = `https://val.portalunico.siscomex.gov.br`; `producao` = `https://portalunico.siscomex.gov.br`). Autenticar com `POST {ambiente}/portal/api/autenticar/chave-acesso` e os cabeçalhos `Client-Id`, `Client-Secret` e `Role-Type`. Ler da resposta `Set-Token`, `X-CSRF-Token` e `X-CSRF-Expiration`. Nas chamadas seguintes mandar `Authorization: <JWT>` e `X-CSRF-Token`, trocando o token pelo que cada resposta devolver.
3. Operação `tratamento_tributario` (rotina): `GET {ambiente}/ttce/api/ext/importacao/ncm-capitulos/hashes`; para cada capítulo das NCM de `produto` cujo hash mudou, `GET .../ncm-capitulos/{capitulo}/tratamentos-tributarios?data=AAAA-MM-DD&hash=<hash>`; gravar o arquivo em `fonte_item_bruto` (`tipo_item = 'ttce_capitulo'`, `id_externo` = capítulo, `processado_em = now()`).
4. Operação `simular_ta` (usuário): `POST {ambiente}/talpco/api/ext/simular-ta/importacao` com `pais`, `condicaoMercadoria`, `ncm`, `atributos`, `fundamentoLegal` e `camposAdicionais`; gravar cada tratamento devolvido em `ncm_exigencia`.
5. Operação `duimp_situacao` (usuário ou rotina): `GET {ambiente}/duimp-api/api/ext/duimp/{numero}/{versao}` e `GET .../valores-calculados`; atualizar `declaracao_importacao` e os marcos.
6. Operação `assinar_avisos` (administrador): `POST {ambiente}/portal/api/ext/webhook` para cada evento tratado, com `endpoint` = endereço público de `webhook-portal-unico` e `chaveSecreta` derivada (ver detalhes).
7. `webhook-portal-unico`: conferir o cabeçalho `secret`, gravar em `webhook_events`, responder 200 e só depois processar.
8. Declarar as duas funções em `supabase/config.toml` com `verify_jwt = false` e comentário; escrever os testes.

**Detalhes que não podem faltar**
- Código da fonte: `portal_unico`, com `ativa = false` na carga. Sem as quatro variáveis a função responde 409 `FONTE_NAO_CONFIGURADA`. Ligar depende de chave de acesso gerada no portal por usuário habilitado (da empresa ou da trading) e de decisão do dono: a PR desta etapa fica aberta.
- **Chamada real só no ambiente de validação.** A função recusa a operação `assinar_avisos` e qualquer teste manual quando `PORTAL_UNICO_AMBIENTE` não for `validacao`, enquanto `fonte_dados.configuracao.producao_liberada` não for verdadeiro. Os testes automáticos nunca usam rede.
- Token só em memória; nunca em tabela nem em log. Erro `PLAT-ER2033` (nova autenticação em menos de 60 segundos): reutilizar o token. O token CSRF vale 60 minutos. Limites: o portal tem teto por função em janela de uma hora. Erro `PUCX-ER1001`: parar todas as chamadas, fechar `falhou` e não repetir na mesma hora (a reincidência bloqueia por 6 e depois por 24 horas). Erro `PUCX-ER0401` (parada diária entre 01:00 e 03:00): fechar `concluida_com_avisos`. 401, 403, `PLAT-ER8008`, `PLAT-ER2013` e `PLAT-ER2023`: não repetir; `erro_resumo` com o código. 5xx: até 2 tentativas.
- O tratamento tributário diz quais tributos, regimes e fundamentos valem para a NCM; não tem campo de alíquota (`pesquisa/09`, seção 4.6). Alíquota continua vindo da E238.
- `simular_ta` → `ncm_exigencia`: `ncm_prefixo` = `ncm`; `orgao_id` = órgão de `orgao`; `tipo = 'lpco'` quando o tratamento traz `modelos` de LPCO, senão `cadastro`; `descricao` = `mensagem` mais os nomes dos modelos; `condicao` = país e atributos usados na simulação; `momento = 'antes_do_registro'`; `bloqueia_embarque = false`; `base_legal` = `numeroTa`; `fonte_url` = endereço do serviço; `conferido_em` = hoje. Linha achada por `ncm_prefixo`, `orgao_id`, `tipo` e `base_legal`. Papéis: comprador, coordenador, financeiro ou administrador.
- A declaração nasce por `registrar_declaracao` (E185), que também troca o movimento do Radar de previsto para realizado. Este conector só atualiza declaração que já existe; número sem declaração no Comex responde 404 `DECLARACAO_NAO_ENCONTRADA` (no aviso, fica em `webhook_events` como ignorado). Se `data_registro` ou o valor aduaneiro mudar, atualizar também o `radar_movimento` realizado da declaração.
- `duimp_situacao` → `declaracao_importacao`, achada por `numero`: `situacao.situacaoDuimp` → `status` (`REGISTRADA_AGUARDANDO_CANAL` = `registrada`; `EM_CONFERENCIA_SELECIONADA` = `em_conferencia`; `DESEMBARACADA_AGUARDANDO_...` = `desembaracada`; `DESEMBARACADA_CARGA_ENTREGUE` e `ENTREGA_ANTECIPADA_CARGA_ENTREGUE` = `entregue`; `CANCELADA_...` = `cancelada`; os demais estados de entrega antecipada mantêm o `status` atual e vão para `observacao_md`, marcados "a conferir com o despachante"); `resultadoAnaliseRisco.canalConsolidado` → `canal`, em minúsculas; `identificacao.dataRegistro` → `data_registro`; `situacao.dataDesembaraco` → `data_desembaraco`; `consultada_fonte_em = now()`. De `tributosCalculados[]`, campo `valoresBRL.devido`: `II` → `total_ii`; `IPI` → `total_ipi`; `PIS` → `total_pis`; `COFINS` → `total_cofins`; `CBS` → `total_cbs`; `IBS_ESTADUAL` + `IBS_MUNICIPAL` → `total_ibs`; `ANTIDUMPING` → `total_antidumping`; `TAXA_UTILIZACAO` → `taxa_siscomex`; `mercadoriaLocalEmbarque.valorTotalBRL` → `valor_mercadoria_local_embarque_brl`. Marcos: ao gravar registro, canal ou desembaraço pela primeira vez, chamar `registrar_marco(processo_id, <codigo>, <data>, 'sistema')` com `declaracao_registrada`, `canal_definido` ou `desembaracado`.
- Receptor de avisos (`pesquisa/09`, seção 4.10): responder em até 3.500 ms; cabeçalhos recebidos `event-type`, `destinatario-tipo`, `destinatario-id`, `secret` e `authorization`. O contrato não tem variável para o segredo do aviso: usar como `chaveSecreta` o HMAC-SHA256 do texto `webhook-portal-unico` com a chave `PORTAL_UNICO_CLIENT_SECRET`, em hexadecimal, e comparar com o cabeçalho `secret` em tempo constante. Sem `PORTAL_UNICO_CLIENT_SECRET`, recusar tudo com 401. Trocar a chave de acesso muda esse segredo: `assinar_avisos` precisa rodar de novo. Segredo errado: 401, sem gravar. Idempotência do aviso: chave em `webhook_events` = sha256 de `event-type` + corpo (o portal entrega em dobro quando há duas assinaturas). Corpo acima de 256 KB: 413. Falha no processamento depois do 200: situação de erro em `webhook_events` e linha em `system_alerts`; `webhook_events` não guarda o corpo, e quem recupera é a operação `duimp_situacao` da declaração.
- Eventos tratados: `dimp-situacao-import` (atualiza `status`, `canal` e `data_canal` pela mesma tabela de estados), `dimp-registro-import`, `dimp-diag-import`, `dimp-retifica-import` (soma 1 em `retificacoes`), `dimp-icms-import` e `catp-prod-desativado`. Os demais ficam em `webhook_events` sem tratamento. Alerta por aviso: para cada regra de `regra_alerta` com `ativo = true`, `gatilho = 'evento'` e `evento_origem = 'portal_unico.<event-type>'`, inserir um `alerta` com `chave_dedup = '<codigo da regra>|declaracao:<numero>|<event-type>:<dataEvento>'` e o `tenant_id` da declaração. Sem regra com essa origem, não abrir alerta: chamar `registrar_atividade` no processo com `tipo = 'integracao'`.

**Pronto quando**
- [ ] As fixtures trazem o comentário "montada da documentação" e a PR diz que a conferência real fica pendente da chave de acesso.
- [ ] Sem as variáveis, toda operação responde 409 `FONTE_NAO_CONFIGURADA`; com `fonte_dados.ativa = false`, 409 `FONTE_DESLIGADA`.
- [ ] Teste: o cliente manda `Client-Id`, `Client-Secret` e `Role-Type` na autenticação e usa o `X-CSRF-Token` novo a cada chamada.
- [ ] Teste: `PUCX-ER1001` fecha a execução como `falhou` sem nova tentativa.
- [ ] Teste: a fixture de consulta com `EM_CONFERENCIA_SELECIONADA` e canal `VERMELHO` deixa a declaração com `status = 'em_conferencia'` e `canal = 'vermelho'`.
- [ ] Teste: `valores-calculados` soma `IBS_ESTADUAL` e `IBS_MUNICIPAL` em `total_ibs`.
- [ ] Teste: aviso com `secret` errado recebe 401; aviso repetido não processa duas vezes; a resposta sai antes do processamento.
- [ ] Teste: `assinar_avisos` com `PORTAL_UNICO_AMBIENTE = 'producao'` e sem liberação é recusada.

**Como verificar**
`deno test supabase/functions/fonte-portal-unico` e `deno test supabase/functions/webhook-portal-unico` passam. No banco local, com uma declaração de teste de número `20BR00000000198`: enviar a fixture `dimp_situacao_import.json` ao receptor com o cabeçalho `secret` certo e conferir `select status, canal from declaracao_importacao where numero = '20BR00000000198';` → `em_conferencia | vermelho`; `select count(*) from webhook_events;` aumenta em 1 e não aumenta ao reenviar.

**Não fazer**
- Não criar, registrar nem retificar DUIMP (`POST /duimp`, `/registros`): o sistema não transmite declaração.
- Não chamar a API do Catálogo de Produtos nem a de LPCO: fora do contrato desta função.
- Não guardar o JWT, o token CSRF nem a chave de acesso em tabela.
- Não ligar a fonte nem assinar avisos em produção sem a decisão do dono.

### E250 — Registrar todas as fontes em fonte_dados, inclusive as de consulta manual com link, agendar as rotinas e fazer a primeira carga
- **Fase:** F15 · **Tipo:** dados
- **Depende de:** E012, E031, E091, E228, E235, E236, E237, E238, E239, E240, E241, E242, E243, E244, E245, E246, E247, E248, E249
- **Contrato:** tabela `fonte_dados` e domínios `categoria_fonte` e `tipo_fonte` (`plano/contrato/dados_04_inteligencia.md`); rotinas agendadas (`plano/contrato/integracoes.md`, seção 3); classificação das fontes (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 10)
- **Arquivos:** `supabase/seeds/fonte_dados.sql`, `supabase/seeds/dev/e250_fontes_abertas_ligadas.sql`, `supabase/migrations/<carimbo>_agendar_fontes_abertas.sql`, `supabase/rollbacks/<carimbo>_revert_agendar_fontes_abertas.sql`, `supabase/tests/fonte_dados_carga.test.sql`

**O que fazer**
1. Criar `supabase/seeds/fonte_dados.sql` com as 78 linhas da lista abaixo, por `INSERT ... ON CONFLICT (codigo) DO UPDATE`. O conflito atualiza só as colunas descritivas (`nome`, `categoria`, `tipo`, `paga`, `url_base`, `url_documentacao`, `variavel_segredo`, `frequencia_cron`, `limite_requisicoes`, `cobertura_md`, `termos_uso_md`) e nunca `ativa`, `prioridade`, `orcamento_mensal_usd`, `custo_por_consulta_usd` nem `configuracao`.
2. Em cada linha, copiar `nome`, `url_base`, `url_documentacao`, `limite_requisicoes`, `cobertura_md` e `termos_uso_md` da ficha da pesquisa indicada entre parênteses. O que a ficha marca NÃO VERIFICADO entra no texto como "a conferir", nunca como fato.
3. Gravar em `configuracao.classificacao` a classe da seção 10 da pesquisa 07: `mvp`, `depois` ou `manual`. As fontes assinadas, que a pesquisa 07 não classifica, recebem `paga`; `arquivo_generico` recebe `arquivo`.
4. Todas as linhas nascem com `ativa = false`. Fonte paga nasce com `paga = true` e `orcamento_mensal_usd = 0`.
5. Criar `supabase/seeds/dev/e250_fontes_abertas_ligadas.sql`, incluído só nas sementes de desenvolvimento (E031): liga (`ativa = true`) as 27 fontes do grupo A.
6. Criar a migração de agenda: ligar, com `cron.alter_job(..., active := true)`, os 11 jobs das fontes desta fase que a E228 criou desligados (`comex-fonte-bcb-ptax-1330`, `comex-fonte-bcb-ptax-1900`, `comex-fonte-siscomex-ncm`, `comex-fonte-siscomex-atributos`, `comex-fonte-anatel`, `comex-fonte-defesa-comercial`, `comex-fonte-sancoes`, `comex-fonte-indice-frete`, `comex-fonte-feriados`, `comex-fonte-aliquotas-ncm` e `comex-fonte-comexstat`) e criar só o que falta, `comex-fonte-comtrade`, no mesmo mecanismo (`_invoke_edge_function`). Não chamar `cron.schedule` para rotina que já tem job: rodaria em dobro. A reversão desliga os 11 e remove o `comex-fonte-comtrade`. Gravar a mesma expressão em `fonte_dados.frequencia_cron`.
7. Fazer a primeira carga no banco local, nesta ordem: `fonte-siscomex-ncm`, `fonte-aliquotas-ncm`, `fonte-siscomex-atributos`, `fonte-bcb-ptax`, `fonte-feriados`, `fonte-unlocode`, `fonte-defesa-comercial`, `fonte-sancoes`, `fonte-indice-frete`, `fonte-comexstat` e `fonte-comtrade` (com as NCM dos produtos de demonstração) e `fonte-anatel`. Colar na PR a linha de `fonte_execucao` de cada uma.
8. Escrever `supabase/tests/fonte_dados_carga.test.sql`.

**Detalhes que não podem faltar**
- **Grupo A, classe `mvp`, abertas, com conector (27):** `bcb_ptax` (cambio, api, A8) · `bcb_fechamento` (cambio, dados_abertos, A9) · `frankfurter` e `open_er_api` (cambio, api, seção 9) · `siscomex_ncm` (tributos, dados_abertos, A2) · `siscomex_atributos` (conformidade, dados_abertos, A3) · `tec` (tributos, dados_abertos, A6) · `tipi` (tributos, dados_abertos, A7) · `comexstat` (estatistica, api, A1) · `comtrade` (estatistica, api, C4; `variavel_segredo = 'COMTRADE_API_KEY'`) · `brasilapi_cnpj`, `minhareceita_cnpj` e `cnpjws_cnpj` (cadastro_empresa, api, A13) · `anatel` (conformidade, dados_abertos, A14) · `brasilapi_feriados` (calendario, api, A19) · `holiday_cn` (calendario, dados_abertos, D7) · `nager_date` (calendario, api, D7) · `google_calendario_india` (calendario, dados_abertos, D7) · `unlocode` (logistica, dados_abertos, D5) · `mdic_defesa_comercial` (tributos, dados_abertos, F6) · `ofac`, `onu_sancoes`, `ue_sancoes` e `eua_csl` (conformidade, dados_abertos, F1 a F4) · `hk_registro` (cadastro_empresa, api, B4) · `gleif` (cadastro_empresa, api, B6) · `sse_frete` (frete, api, D6).
- **Grupo B, com conector pronto e desligado (9; classe `paga`, salvo indicação):** `portal_unico` (tributos, api, classe `depois`, `PORTAL_UNICO_CLIENT_ID`; pesquisa 09, seção 4) · `logcomex_rastreio` (rastreio, api, paga, `LOGCOMEX_LOGMANAGER_CLIENT_SECRET`) · `logcomex` (embarques, api, paga, `LOGCOMEX_BI_API_KEY`) · `logcomex_ncm` (embarques, api, paga, `LOGCOMEX_NCM_API_KEY`) · `logcomex_agente` (embarques, api, paga, `LOGCOMEX_AGENTE_API_KEY`) · `wondev` (embarques, api, paga, `WONDEV_API_KEY`) · `trademo` (embarques, api, paga, `TRADEMO_API_KEY`) · `rastreio_agregador` (rastreio, api, paga, classe `depois`, `RASTREIO_API_KEY`, `configuracao.provedor = 'shipsgo'`; citar Terminal49 e Vizion em `cobertura_md` como alternativas) · `apify_marketplace` (marketplace, raspagem_terceiro, paga, `APIFY_TOKEN`). Fichas da Logcomex: `pesquisa/01b_logcomex_api_referencia.md`; Won.dev e Trademo: `pesquisa/03_plataformas_de_dados_de_comercio.md`; rastreio: `pesquisa/09`, seção 9.
- **Grupo C, por arquivo (3):** `wmb52` (embarques, arquivo, paga, classe `paga`; `pesquisa/01_logcomex_e_52wmb.md`) · `volza` (embarques, arquivo, paga, classe `paga`; pesquisa 03) · `arquivo_generico` (embarques, arquivo, classe `arquivo`: serve de fonte para arquivo de origem não listada).
- **Grupo D, classe `depois`, sem conector neste plano (15):** `anvisa_produtos` (conformidade, dados_abertos, A15) · `rfb_cnpj_dados_abertos` (cadastro_empresa, dados_abertos, A11) · `bcb_sgs` (cambio, api, A10) · `porto_santos_navios` e `porto_paranagua_navios` (logistica, dados_abertos, A18) · `portais_armadores` (rastreio, api, D1; os 11 portais em `configuracao.portais`) · `qichacha` (cadastro_empresa, api, paga, B2 e B3) · `india_mca_dados_abertos` (cadastro_empresa, api, B7) · `inpi_rpi` (conformidade, dados_abertos, F7) · `antaq` (estatistica, dados_abertos, A17) · `awesomeapi`, `bce_cambio`, `currency_api` e `cfets_paridade` (cambio, seção 9) · `calendarific` (calendario, api, D7).
- **Grupo E, classe `manual`, só link, `tipo = 'manual'` (24):** `siscomex_habilitacao` (cadastro_empresa, A12: a consulta de habilitação no comércio exterior, com captcha) · `siscomex_simulador_ta` (conformidade, A4) · `rfb_simulador_tributos` (tributos, A5) · `inmetro_consulta` (conformidade, A16) · `porto_itapoa_navios` e `portonave_navios` (logistica, A18) · `terminais_outros_navios` (logistica, A18: Suape, BTP, Santos Brasil, DP World Santos, TCP e Tecon Rio Grande, sem endereço confirmado: `url_base` nulo e "a conferir" em `cobertura_md`) · `gsxt` (cadastro_empresa, B1: o registro empresarial chinês) · `tianyancha` (cadastro_empresa, B3) · `alfandega_china` (estatistica, C3) · `india_iec`, `india_gstin` e `india_mca` (cadastro_empresa, B7) · `india_tradestat` (estatistica, C5) · `importyeti` (embarques, C1) · `alibaba`, `made_in_china`, `global_sources`, `c1688`, `indiamart` e `tradeindia` (marketplace, seção 7; gravar em `termos_uso_md` a restrição de coleta automática de cada um) · `fbx` e `drewry_wci` (frete, D6) · `searates` (rastreio, D3).
- Fontes da classe "descartar" da pesquisa não entram na tabela: listar os nomes e o motivo em comentário no topo do arquivo de sementes. O padrão DCSA também não entra: é modelo de eventos, não fonte de dado. Custos conhecidos: `wondev` com `custo_por_consulta_usd = 0.008` (por registro) e `rastreio_agregador` com `2.00` (por embarque), os dois marcados "a conferir" em `cobertura_md`. Os demais ficam nulos.
- Agenda, em UTC (Brasília = UTC−3), a mesma da tabela da E228 mais `fonte-comtrade`: `fonte-bcb-ptax` `30 16 * * 1-5` e `0 22 * * 1-5` (13h30 e 19h); `fonte-siscomex-ncm` `0 8 * * 1`; `fonte-siscomex-atributos` `30 8 * * 1`; `fonte-anatel` `0 9 * * 1`; `fonte-defesa-comercial` `30 9 * * 1`; `fonte-sancoes` `0 10 * * 1`; `fonte-indice-frete` `0 12 * * 6`; `fonte-feriados` `0 8 1 * *`; `fonte-aliquotas-ncm` `0 8 2 * *`; `fonte-comexstat` `0 8 21 * *`; `fonte-comtrade` `0 9 21 * *`. Nenhuma cai entre 01:00 e 03:00 de Brasília, a parada do Portal Único. A migração de agenda é infraestrutura: em produção só entra por PR aprovada pelo dono; a PR fica aberta. Ligar as fontes em produção é da E495.
- Nenhum segredo na tabela: `variavel_segredo` guarda só o nome da variável, e todo nome tem de existir em `.env.example`.

**Pronto quando**
- [ ] `fonte_dados` tem 78 linhas: 27 do grupo A, 9 do B, 3 do C, 15 do D e 24 do E.
- [ ] Nenhuma linha com `paga = true` tem `ativa = true` nem `orcamento_mensal_usd` maior que zero depois de `supabase db reset`.
- [ ] Todo `categoria` e todo `tipo` gravado pertence ao domínio do contrato.
- [ ] Todo valor de `variavel_segredo` aparece em `.env.example`.
- [ ] As 24 fontes de classe `manual` têm `tipo = 'manual'` e, salvo `terminais_outros_navios`, `url_base` preenchido.
- [ ] `select jobname from cron.job where active and jobname like 'comex-fonte-%'` lista os 12 jobs das fontes, e nenhuma função aparece em dois jobs, salvo `fonte-bcb-ptax`, com os dois horários.
- [ ] A PR traz a linha de `fonte_execucao` de cada conector da primeira carga, com a situação e as contagens.
- [ ] Rodar as sementes duas vezes não muda a contagem nem desliga fonte ligada à mão.

**Como verificar**
`supabase db reset` e `npm run teste:banco` passam. `select configuracao->>'classificacao' as classe, count(*) from fonte_dados group by 1 order by 1;` devolve `arquivo | 1`, `depois | 17`, `manual | 24`, `mvp | 27` e `paga | 9`. `select codigo, ultima_situacao from fonte_dados where ativa order by 1;` no banco de desenvolvimento, depois da primeira carga, mostra as 27 fontes abertas (as de reserva e as sob demanda podem estar sem execução). Contagens esperadas da primeira carga (valores de 27/12/2026): `ncm` ativos perto de 10.516; itens `atributo_pu` perto de 1.310; itens `medida_defesa` 97; `cotacao_moeda` com USD, EUR, CNY, INR e HKD do último dia útil.

**Não fazer**
- Não ligar fonte paga nem dar orçamento: depende de contratação (decisão D-11 do dono) e é da E496.
- Não agendar as rotinas da F16 (`processar-itens-brutos`, `consolidar-inteligencia`, `monitoramentos-rodar`, `rastreio-atualizar`): são da E264 e da E266.
- Não criar conector para as fontes dos grupos D e E.
- Não automatizar consulta com captcha: entra só como link.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E235: a carga de `moeda` (E042) não inclui `HKD`, que o contrato de `fonte-bcb-ptax` manda gravar. A etapa insere por semente própria.
- E238: nem o contrato nem a pesquisa dizem a precedência entre a alíquota do Anexo I da TEC e as listas de exceção (Anexo II, Letec, desabastecimento, Lebit/BK), nem as colunas dessas abas.
- E239: `ncm.unidade_estatistica` não tem conector que a preencha (o Comex Stat entrega em `/tables/ncm`, mas `fonte-comexstat` só grava `preco_referencia_ncm`). A chave única de `preco_referencia_ncm` inclui colunas que podem ser nulas e não diz `nulls not distinct`.
- E240: `preco_referencia_ncm` não tem como marcar dado anual nem código de 6 dígitos.
- E242: `homologacao_anatel` não tem coluna para `Situação do Requerimento`; `validade` e `categoria` não existem no arquivo; `numero_homologacao` é único no contrato, mas o arquivo pode repetir o número por modelo.
- E243: `feriado.tipo` não tem valor para dia de compensação trabalhado da China; a etapa guarda em `impacto_md`.
- E245: a lista de regras de alerta do manual não tem regra para "medida de defesa comercial mudou na fonte"; usada `PARAMETRO_FISCAL_SEM_CONFERENCIA`. A ficha de `fonte-defesa-comercial` manda abrir alerta, mas não lista `alerta` em "Grava".
- E247: `fornecedor_exterior` não tem coluna para o código LEI.
- E249: falta variável de ambiente para o segredo do receptor de avisos do Portal Único (a etapa deriva de `PORTAL_UNICO_CLIENT_SECRET`); não há tabela para os tratamentos tributários do TTCE (ficam em `fonte_item_bruto`); não há regra de alerta com `evento_origem` para os avisos do Portal Único; `webhook-portal-unico` recebe aviso de produto desativado no Catálogo, mas não lista `produto_catalogo_pu` em "Grava".
- E250: `fonte_dados` não tem coluna para a classificação da pesquisa (MVP, depois, manual; usado `configuracao.classificacao`), e `variavel_segredo` guarda um nome só, embora algumas fontes usem mais de uma variável.
