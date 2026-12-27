# F27 — Testes e qualidade

Objetivo: provar por teste automático que o sistema faz o que o contrato manda e impedir que uma PR futura quebre isso. Precisa existir antes: o banco com as funções e as cargas (F01 a F13), as funções de borda e o motor de custo (F14 a F18) e todas as telas (F19 a F26). No fim da fase estão prontos: os testes de utilitários, do motor, das funções de borda e dos conectores; os testes dos componentes principais; cinco jornadas de ponta a ponta, mais os casos especiais do processo; a medição de acessibilidade e de desempenho; a integração contínua completa, com auditoria de RLS, conferência do kit e verificador de contrato; e a revisão de segurança. Para conferir a fase inteira: em máquina limpa, `supabase db reset`, `npm run verificar` e `npm run e2e` terminam sem falha, e uma PR de prova que remove uma coluna do contrato, altera um caso do motor ou tira uma trava do Kanban fica vermelha na integração contínua.

Contrato desta fase: `plano/README.md` (seção 5, critérios do tipo teste), `plano/contrato/motor_de_custo.md`, `plano/contrato/integracoes.md`, `plano/contrato/permissoes.md`, `plano/contrato/dados_00_convencoes.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, os três arquivos `plano/contrato/telas_*.md`, `plano/05_MANUAL_DA_IMPORTACAO.md` (seção 2) e `pesquisa/08_padroes_do_ecossistema.md` (seções 1.7 e 7).

Convenção das jornadas de ponta a ponta (E469 a E473): os testes ficam em `e2e/`, rodam com Playwright contra o Supabase local e nunca contra homologação ou produção. O preparo comum (`e2e/apoio/preparar.ts`) é criado na E469 e reutilizado nas demais. Todo dado de partida é fictício e fica em `supabase/seeds/e2e/`.

### E464 — Testar os utilitários e as validações: CNPJ, contêiner, NCM, moeda e datas
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E008, E061, E128, E312, E320
- **Contrato:** `plano/contrato/dados_00_convencoes.md` (seção 2: datas e dinheiro); coluna `empresa.cnpj` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); função `validar_numero_conteiner` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabela `ncm` e tabela `moeda` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `src/lib/__tests__/vetores.json`, `src/lib/__tests__/cnpj.test.ts`, `src/lib/__tests__/conteiner.test.ts`, `src/lib/__tests__/ncm.test.ts`, `src/lib/__tests__/moeda.test.ts`, `src/lib/__tests__/datas.test.ts`, `src/lib/__tests__/paridade.test.ts`, `supabase/tests/paridade_validacoes.test.sql`

**O que fazer**
1. Liste em `src/lib/` os utilitários de validação e de formatação criados nas E312 e E320 para CNPJ, número de contêiner, NCM, moeda, percentual e datas. Não crie utilitário novo: se faltar um dos assuntos, anote em `PROGRESSO.md`, seção "Achados".
2. Crie `src/lib/__tests__/vetores.json`, fonte única dos casos. Todos os testes desta etapa leem esse arquivo.
3. CNPJ (`cnpj.test.ts`). Válidos, tirados de `HISTORICO.md`, seção "Mapa": `01863445000168`, `01048463000196`, `15376517000157`, `31962409000112`, `36853125000101`, `07842318000169`. Com máscara, `01.863.445/0001-68` é aceito e normalizado para 14 caracteres sem pontuação. Inválidos: `12345678000199` e `98765432000188` (dígito errado), valor com 13 e com 15 caracteres, vazio.
4. Contêiner (`conteiner.test.ts`), regra ISO 6346. Válidos: `CSQU3054383`, `MSKU1234565`, `TCLU7654320`, `HLXU2000001`, `MSCU0000060` (resto 10 vira dígito 0). Inválidos: `CSQU3054384`, `TCLU1234560`, `MSKU123456` (10 caracteres), `1234MSKU565`. A entrada `msku 123456-5` é normalizada e aceita.
5. NCM (`ncm.test.ts`): `42029200` é válido; `4202.92.00` é aceito e normalizado; formatar `42029200` devolve `4202.92.00`; capítulo `42`, posição `4202` e subposição `420292` saem do código; inválidos: `4202920`, `420292000`, `4202A200`.
6. Moeda e percentual (`moeda.test.ts`): 1234.5 em BRL vira `R$ 1.234,50`; ler `1.234,56` devolve 1234.56; somar 0,10 e 0,20 dá 0,30 exato; arredondar 2,345 dá 2,35 e 2,344 dá 2,34 (meio para cima, como o motor); taxa de câmbio mantém 6 casas; as casas de cada moeda vêm de `moeda.casas_decimais`; percentual `6,5` vira 6.5 e fora de 0 a 100 é recusado.
7. Datas (`datas.test.ts`): coluna `date` `2027-03-01` aparece `01/03/2027` com o processo em `TZ=America/Sao_Paulo` e em `TZ=Asia/Shanghai`; instante `timestamptz` aparece no fuso `America/Sao_Paulo`; diferença em dias entre `2027-04-10` e `2027-04-05` é 5; `29/02/2028` é aceita e `31/02/2027` é recusada com mensagem em português.
8. Paridade com o banco: crie `supabase/tests/paridade_validacoes.test.sql` (pgTAP) chamando `validar_cnpj` (E061) e `validar_numero_conteiner` (E128) com os mesmos vetores de CNPJ e de contêiner; crie `paridade.test.ts`, que lê o arquivo `.sql` e falha se algum vetor de `vetores.json` não estiver nele.

**Detalhes que não podem faltar**
- CNPJ é texto de 14 caracteres e pode ser alfanumérico (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 1). A regra do dígito do CNPJ alfanumérico não está na pesquisa: confira na página da Receita Federal e use os mesmos casos do teste da E061. Sem conferência, deixe o caso como `it.todo` com o motivo; não invente valor.
- Dinheiro nunca passa por `number` em soma ou rateio: se algum utilitário usar ponto flutuante, o teste de 0,10 mais 0,20 tem de falhar e o achado vai para `PROGRESSO.md`.
- Mensagens de erro em português, vindas de `src/locales/pt/`; o teste confere a chave, não o texto solto.
- Front e banco têm de dar a mesma resposta para o mesmo vetor. Divergência é defeito de um dos dois: relate na PR e corrija na etapa dona (E061, E128 ou E312).

**Pronto quando**
- [ ] `vetores.json` tem todos os casos listados e é o único lugar em que eles estão escritos no front
- [ ] Os cinco arquivos de teste passam, com ao menos um caso válido e dois inválidos por assunto
- [ ] O teste de datas passa nos dois fusos
- [ ] O pgTAP de paridade passa e usa os mesmos vetores
- [ ] Trocar um dígito verificador no utilitário faz o teste falhar (prova feita uma vez e descrita na PR)

**Como verificar**
`npm run test -- src/lib` termina com todos os testes verdes. `TZ=Asia/Shanghai npm run test -- src/lib/__tests__/datas.test.ts` também. `supabase db reset && npm run teste:banco` mostra `paridade_validacoes.test.sql` sem falha. Consulta de conferência: `select validar_numero_conteiner('CSQU3054383'), validar_numero_conteiner('CSQU3054384');` devolve `true, false`.

**Não fazer**
- Não reescrever os utilitários nem as funções do banco: só testar e relatar.
- Não testar o motor de custo aqui (E465).
- Não usar CNPJ de pessoa ou empresa que não esteja no repositório.

### E465 — Ligar os casos de referência do motor de custo na integração contínua
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E011, E229, E230, E231, E232, E233
- **Contrato:** `plano/contrato/motor_de_custo.md` (seção 5, casos A a H; seção 1, princípio 3)
- **Arquivos:** `packages/motor-custo/casos/*.json`, `packages/motor-custo/testes/casos_referencia.test.ts`, `packages/motor-custo/testes/casos_referencia.deno.test.ts`, `scripts/conferir-versao-motor.mjs`, `package.json`, `.github/workflows/main.yml`

**O que fazer**
1. Confira que `packages/motor-custo/casos/` tem um arquivo por caso do contrato: A (`PRE_REFORMA`), B com as duas opções de `cbs_ibs_na_base_icms`, C (antidumping), D (Taxa Siscomex com 1, 2, 3, 7, 25 e 60 adições), E (preço CIF), F (duas moedas), G (resíduo, com as duas variantes) e H (benefício estadual). Os arquivos nascem na E233; aqui só entra o que faltar. Cada arquivo tem `entrada`, `esperado` e `conferido_fora_do_motor` (quem conferiu, como e em que data).
2. Em `casos_referencia.test.ts`, percorra todos os arquivos da pasta, rode o motor e compare cada chave de `esperado` com igualdade decimal exata, sem tolerância. A mensagem de falha mostra caso, linha, esperado e obtido.
3. Repita o mesmo percurso em `casos_referencia.deno.test.ts`, porque o motor roda no navegador e no Deno.
4. Crie o script `teste:motor` em `package.json` (Vitest do pacote mais `deno test packages/motor-custo`) e inclua-o em `npm run verificar`.
5. Crie `scripts/conferir-versao-motor.mjs`: se a PR altera `packages/motor-custo/src/**` e a constante de versão do motor (`versao_motor` na saída) não mudou, sai com código 1.
6. No fluxo criado na E011 (`.github/workflows/main.yml`), acrescente a tarefa `motor-custo`, que roda `npm run teste:motor` e o script do passo 5.

**Detalhes que não podem faltar**
- Valores que o teste tem de bater, centavo a centavo: caso A, valor aduaneiro 66.275,00, base do ICMS 117.444,57, desembolso com as despesas 120.944,57, custo por unidade 120,94, custo líquido no lucro real 84.064,23 e no lucro presumido 91.851,55; caso B, base do ICMS 98.249,06 com CBS e IBS fora e 108.565,21 com dentro; caso C, antidumping 16.500,00 e ICMS 24.761,97; caso D, 7 adições 331,62 e 60 adições 825,14; caso E, igual ao caso A nas linhas da tabela, com valor aduaneiro 66.275,00 e AFRMM 880,00; caso F, valor aduaneiro 65.875,00; caso G, partes 20,00, 20,00 e 20,00 na primeira variante e 3,33, 3,33 e 3,34 na segunda; caso H, ICMS no desembaraço 3.053,56, desembolso 102.858,11, ganho fiscal 875,67 e custo líquido 83.188,56. As demais linhas das tabelas da seção 5 entram em `esperado` do mesmo jeito.
- As alíquotas dos casos são de teste. Não troque por alíquota real de NCM.
- Caso novo só entra com `conferido_fora_do_motor` preenchido; o teste falha se o campo estiver vazio.
- O motor não lê banco nem relógio: o teste roda sem Supabase e sem rede. Chamada a `Date.now()` ou a `fetch` dentro do pacote reprova (confira com espião).
- Esta etapa mexe em `.github/`: a PR fica aberta para o dono, sem mesclar.

**Pronto quando**
- [ ] Há arquivo de caso para A, B (duas opções), C, D, E, F, G (duas variantes) e H, todos com `conferido_fora_do_motor`
- [ ] No caso E, trocar o frete real por zero faz o teste falhar no AFRMM; no caso H, somar a carga efetiva como custo faz falhar o custo líquido (provas descritas na PR e desfeitas)
- [ ] O teste passa no Vitest e no `deno test`
- [ ] `npm run verificar` roda `teste:motor`
- [ ] A tarefa `motor-custo` aparece na PR e falha quando um caso falha
- [ ] Alterar `afrmm_pct` de um caso de 8 para 9 faz o teste falhar na linha do AFRMM (prova descrita na PR e desfeita)
- [ ] Mudar um arquivo em `packages/motor-custo/src/` sem subir a versão faz o script do passo 5 falhar

**Como verificar**
`npm run teste:motor` termina verde e lista os casos de A a H. `deno test packages/motor-custo` também. Na PR, a aba de verificações mostra `motor-custo` concluído.

**Não fazer**
- Não ajustar valor esperado para o teste passar: valor divergente é defeito do motor (E230 a E232) ou do caso, e é relatado.
- Não criar caso com NCM real aqui; a simulação real é a E504.
- Não mesclar a PR.

### E466 — Testar as funções de borda com fontes simuladas
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E009, E221, E222, E223, E224, E225, E227, E234, E260, E261, E263, E264, E266, E274, E275, E276, E277, E278, E279, E280, E281, E282, E283, E284, E285, E286, E287, E288, E289, E290, E291, E296
- **Contrato:** `plano/contrato/integracoes.md` (seção 1, regras de toda função de borda; seção 2, funções)
- **Arquivos:** `supabase/functions/tests/_simulados.ts`, `supabase/functions/tests/matriz_transversal.test.ts`, e o `index.test.ts` de cada função listada abaixo

**O que fazer**
1. Crie `supabase/functions/tests/_simulados.ts` com: fábrica de `Request` com JWT de cada papel (administrador, diretor, coordenador, comprador, financeiro, assistente, leitor) e sem token; substituto de `fetch` que devolve respostas registradas por endereço e lança erro em endereço desconhecido; cliente Supabase simulado que registra as gravações; relógio fixo.
2. Aplique a matriz abaixo às 27 funções que não são conector de fonte: `saude`, `calcular-custo`, `comparar-cenarios`, `importar-arquivo-embarques`, `rastreio-registrar`, `rastreio-atualizar`, `processar-itens-brutos`, `consolidar-inteligencia`, `monitoramentos-rodar`, `alertas-avaliar`, `notificacoes-enviar`, `resumo-diario`, `documento-extrair`, `documento-conferir`, `processo-criar-de-documento`, `ia-sugerir-ncm`, `ia-classificar-fornecedor`, `ia-redigir-mensagem`, `ia-assistente`, `cotacao-publica`, `pedido-publico`, `processo-publico`, `despesa-publica`, `exportar-relatorio`, `gerar-pdf`, `admin-usuarios`, `sincronizar-produtos-gifts`.
3. Matriz por função, no `index.test.ts` dela: (a) `OPTIONS` responde com CORS por lista; (b) sem credencial devolve 401 (nas de link público, sem o cabeçalho `x-link-token`); (c) papel sem direito devolve 403; (d) corpo inválido devolve 422 no formato `{ code, message, fields, requestId }`; (e) caso feliz grava só nas tabelas que o contrato lista em "Grava"; (f) repetir a mesma chamada que grava não duplica; (g) falha do serviço externo simulado devolve erro no formato único, sem pilha de execução; (h) a resposta traz os cabeçalhos de segurança.
4. Casos próprios: `exportar-relatorio` devolve 403 sem linha vigente em `excecao_exportacao` e, com exceção, grava em `audit_logs`; as quatro funções `ia-*` e `documento-extrair` respondem `IA_NAO_CONFIGURADA` sem `DEEPSEEK_API_KEY` ou com `teto_ia_usd_mes` em 0, e param com `IA_TETO_ATINGIDO` ao bater o teto; as quatro funções de link público respondem o mesmo 404 `LINK_INVALIDO` a token errado, vencido, revogado, de outro tipo e, em `processo-publico` e `despesa-publica`, com a chave desligada; `calcular-custo` com `salvar: { nome }` cria uma simulação e devolve `simulacao_id`, e sem `salvar` não grava; `documento-extrair` grava só em `processo_documento.dados_extraidos`; `processo-criar-de-documento` não cria processo sem a confirmação; `notificacoes-enviar` simula Resend e Zapp e respeita `notification_preferences`; as rotinas recusam chamada sem `x-cron-secret` e gravam batimento em `cron_heartbeats`; `saude` em GET devolve só `ok` e versão.
5. Em `matriz_transversal.test.ts`, percorra as pastas de `supabase/functions/` e confira: as 53 funções próprias do contrato existem, cada uma com `index.ts`, `schema.ts` e `index.test.ts`; toda função com `verify_jwt = false` em `supabase/config.toml` tem comentário dizendo como se autentica; nenhuma importa módulo fora de `_shared`.

**Detalhes que não podem faltar**
- As quatro funções do kit (`eventos-despachante`, `eventos-inbox`, `tarefas-inbox`, `tarefas-api`) não são editadas nem recebem teste novo: só entram na contagem de 57.
- Nenhum teste toca a rede. O substituto de `fetch` que recebe endereço não registrado falha o teste.
- Nenhum segredo real: as variáveis de teste recebem valores fictícios definidos no próprio teste.
- Papel por função segue a coluna "Aut." do contrato e os grupos de `permissoes.md` (exemplo: `admin-usuarios` só administrador; funções financeiras negam leitor e assistente).
- O que muda por modalidade: `calcular-custo` e `comparar-cenarios` têm um caso para `direta`, um para `conta_e_ordem` e um para `encomenda`.

**Pronto quando**
- [ ] As 27 funções têm os oito casos da matriz ou a justificativa escrita do caso que não se aplica
- [ ] Os casos próprios do passo 4 passam
- [ ] `matriz_transversal.test.ts` conta 53 funções próprias e 4 do kit
- [ ] Nenhum teste usa rede (confirmado rodando com a rede desligada)
- [ ] Remover a conferência de papel de uma função faz o caso (c) dela falhar (prova descrita na PR)

**Como verificar**
`deno test supabase/functions` termina sem falha. `deno test supabase/functions/tests/matriz_transversal.test.ts` imprime 57 funções. Rodar de novo sem rede dá o mesmo resultado.

**Não fazer**
- Não testar aqui o formato das fontes externas (E467).
- Não editar `supabase/functions/_shared/promo-tarefas/` nem as funções do kit.
- Não corrigir função fora do escopo do teste: defeito encontrado vai para "Achados".

### E467 — Testar os conectores contra respostas gravadas (teste de contrato)
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E226, E235, E236, E237, E238, E239, E240, E241, E242, E243, E244, E245, E246, E247, E248, E249, E250, E251, E252, E253, E254, E255, E256, E257, E258, E259, E262, E264, E265
- **Contrato:** `plano/contrato/integracoes.md` (seções 2.2, 2.3 e 4); fichas das fontes em `pesquisa/07_fontes_gratuitas_e_apis.md` (seções 3 a 9), `pesquisa/01b_logcomex_api_referencia.md` (seções 2 a 4) e `pesquisa/09_tributos_reforma_e_apis_oficiais.md` (seções 4.10, 7 e 8)
- **Arquivos:** `supabase/functions/<conector>/gravacoes/`, `supabase/functions/<conector>/contrato.test.ts`, `supabase/functions/tests/regravar.ts`, `supabase/functions/tests/gravacoes.md`

**O que fazer**
1. Para cada um dos 23 conectores `fonte-*` e dos 3 receptores (`webhook-logcomex`, `webhook-rastreio`, `webhook-portal-unico`), crie a pasta `gravacoes/` com a resposta da fonte como ela chega: JSON, CSV, XLSX, XML ou HTML.
2. Fontes abertas (E235 a E248): grave a resposta real com `supabase/functions/tests/regravar.ts`, script que chama o endereço da ficha da pesquisa, corta para o mínimo que cobre os casos (até 50 linhas) e salva. Exemplos de conferência que a gravação precisa conter: arquivo de fechamento do Banco Central com as linhas de CNY, INR e USD; planilha da tarifa com a NCM 4202.92.00; base da Anatel com ao menos uma linha de fabricante estrangeiro.
3. Fontes pagas e autenticadas (Logcomex, Won.dev, Trademo, agregador de rastreio, Portal Único, marketplace): monte a gravação a partir dos esquemas e exemplos da pesquisa e escreva no topo de `gravacoes.md` "montada da documentação, a conferir na contratação". Quando houver contrato e chave, a E503 regrava com resposta real.
4. Em cada `contrato.test.ts`: leia a gravação, rode o conector com o `fetch` simulado e confira (a) a saída contra o zod de `schema.ts`; (b) as linhas gravadas em `fonte_item_bruto` e na tabela de destino do contrato; (c) `fonte_execucao` com `itens_lidos`, `itens_novos` e `itens_duplicados` certos; (d) rodar duas vezes não duplica.
5. Casos de quebra, um por conector: campo obrigatório ausente; página vazia; 429 e 5xx com nova tentativa; coluna renomeada. Em mudança de formato o conector termina com `fonte_execucao.situacao = 'falhou'` e `erro_resumo` dizendo que o formato da fonte mudou, sem gravar linha pela metade.
6. Layouts de arquivo (E262): grave um arquivo de exemplo, com dados fictícios, para cada layout carregado (genérico, os da Logcomex e os da Volza) e teste `importar-arquivo-embarques` com cada um. O layout do 52wmb nasce como rascunho, sem mapeamento: o teste dele confere que a importação exige mapear as colunas antes de validar.
7. Em `gravacoes.md`, liste por conector: endereço, data da gravação, tamanho, se é real ou montada e a seção da pesquisa.

**Detalhes que não podem faltar**
- Gravação sem segredo e sem dado pessoal: tire cabeçalhos de autenticação, chaves em endereço, e-mail e telefone de pessoa.
- `fonte-logcomex-embarques`: a documentação lista 35 campos na importação marítima do Brasil e nenhum de exportador (`pesquisa/01b_logcomex_api_referencia.md`, seção 3.5). O teste cobre os dois formatos: com e sem campo de exportador. Sem o campo, `exportador_nome_bruto` fica nulo e `campos_ausentes` registra a falta.
- `fonte-bcb-ptax`: a API da PTAX não devolve CNY nem INR; o teste prova que essas moedas saem do arquivo de fechamento e que a reserva entra com `fonte` própria quando o oficial falha.
- Webhooks: a mesma entrega repetida devolve 200 e não grava de novo em `rastreio_evento`; assinatura errada devolve 401. A forma de assinatura da Logcomex é NÃO VERIFICADA: o teste usa o segredo combinado e a E503 revisa.
- `regravar.ts` só roda à mão, nunca na integração contínua.
- Divergência entre a resposta real e a pesquisa: vale a resposta real, e a divergência entra na PR.

**Pronto quando**
- [ ] Os 23 conectores e os 3 receptores têm `gravacoes/` e `contrato.test.ts`
- [ ] Cada conector tem o caso feliz e os quatro casos de quebra
- [ ] Todos os layouts de `layout_importacao` têm exemplo e teste
- [ ] `gravacoes.md` lista todas as gravações com data e origem
- [ ] Renomear uma coluna em uma gravação faz o teste do conector falhar com a mensagem de formato mudado

**Como verificar**
`deno test supabase/functions --filter contrato` termina verde, sem rede. `grep -ril "authorization\|x-api-key" supabase/functions/*/gravacoes` não devolve nada.

**Não fazer**
- Não chamar fonte paga para gravar resposta: custo é decisão do dono (E503).
- Não contornar captcha nem proteção contra robô para obter gravação.
- Não corrigir o conector aqui além do que o teste exige; mudança maior volta para a etapa do conector.

### E468 — Testar os componentes principais: Kanban, tabela e formulários
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E008, E305, E310, E311, E312, E324, E337, E338, E339, E340, E345, E346
- **Contrato:** tela `/processos` e regras válidas para todas as telas (`plano/contrato/telas_1_acesso_inicio_processos.md`); funções `validar_saida_etapa` e `mover_processo_etapa` (`plano/contrato/dados_11_visoes_e_funcoes.md`); função `comex_pode_forcar_etapa` (`plano/contrato/permissoes.md`)
- **Arquivos:** `src/test/supabaseSimulado.ts`, `src/features/processos/components/__tests__/kanban.integracao.test.tsx`, `src/components/__tests__/TabelaDados.integracao.test.tsx`, `src/components/__tests__/formularios.integracao.test.tsx`, e os arquivos de teste que as etapas E311, E312, E337 a E340, E345 e E346 já criaram, quando faltar caso

**O que fazer**
1. Cada componente já tem o teste da etapa que o criou (por exemplo `QuadroKanban.test.tsx`, `CartaoProcesso.test.tsx`, `DialogoMoverEtapa.test.tsx`, `arrastarKanban.test.tsx` e `loteETeclado.test.tsx`, em `src/features/processos/components/__tests__/`). Leia esses arquivos e marque, para cada caso da lista abaixo, se já está coberto. Caso que faltar entra no arquivo existente do componente; não crie arquivo duplicado.
2. Complete `src/test/supabaseSimulado.ts`, criado na E305 (já responde a `from`, `rpc`, `functions.invoke`, `storage`, `auth` e canal Realtime e registra as chamadas): acrescente só o que os testes desta etapa precisarem. Não crie outro cliente de teste.
3. Crie `kanban.integracao.test.tsx`, que monta quadro, colunas, cartões e diálogo juntos, sobre o cliente simulado, e percorre o fluxo inteiro dos passos 4 a 7.
4. Quadro: renderiza as 14 colunas na ordem de `kanban_etapa.ordem`, com nome, contagem e soma em dólar; mostra os três estados (carregando, vazio com "Criar o primeiro processo", erro com "Tentar de novo"); ao soltar um cartão em outra coluna chama `validar_saida_etapa` e, sem pendência, `mover_processo_etapa`, com `de_etapa_id` igual à coluna de onde o cartão saiu; em erro do servidor o cartão volta para a coluna de origem; com a recusa `CX021` (outra pessoa moveu antes) o quadro recarrega e mostra a mensagem; uma mensagem do canal Realtime move o cartão sem recarregar.
5. Cartão: mostra todos os campos que o contrato lista (código, título, fornecedor, ícone do modal, semáforo com motivo, ETA com desvio, dias na etapa contra o SLA, BL, declaração e canal, fim do free time, pendências, alertas, responsável, etiquetas); o semáforo tem texto além da cor.
6. Diálogo de mudança de etapa: lista as pendências devolvidas por `validar_saida_etapa`; o botão de forçar só aparece para coordenador, diretor e administrador e exige justificativa; retrocesso exige justificativa; comprador vê a lista e não vê o botão.
7. Teclado (E345): com foco no cartão, espaço pega, as setas levam a outra coluna, espaço solta, e a mudança chama as mesmas funções; `Esc` cancela.
8. `TabelaDados.integracao.test.tsx`: a paginação pede a página ao servidor (confira o intervalo pedido); ordenação e filtros vão para a URL e voltam dela; o seletor de colunas esconde e mostra; estados carregando, vazio e erro; o botão de exportar não aparece quando `usuario_pode_exportar` devolve falso.
9. `formularios.integracao.test.tsx`, com `FormularioEntrar`, `FormularioOcorrencia` e o bloco de itens de `FormularioSimulacao`: campo obrigatório vazio mostra mensagem em português por campo; os campos padrão de moeda, data, NCM, CNPJ e contêiner recusam valor inválido (use os vetores da E464); o envio desabilita o botão; erro do servidor aparece com o `code`.
10. Nos três arquivos de integração, rode a conferência de acessibilidade do `vitest-axe` e exija zero violação.

**Detalhes que não podem faltar**
- A tela não decide regra: o teste prova que a decisão vem do retorno das funções simuladas, não de condição escrita no componente.
- Valores de domínio vêm de `src/dominio/valores.ts`; o teste falha se houver lista redigitada em componente (busca por valor de `status_processo` fora do arquivo gerado).
- Estado sem permissão: leitor abre o quadro, vê os cartões e não consegue arrastar.
- Largura de 360 px: o quadro vira lista por etapa (E346); confira que não há rolagem horizontal da página.
- `FormularioEntrar` não revela se o e-mail existe: a mensagem de erro é a mesma para senha errada e e-mail inexistente.
- Os testes da cópia do kit ficam fora: `src/vendor/**` está excluído na configuração do Vitest (E008).

**Pronto quando**
- [ ] A tabela "caso por caso: coberto em qual arquivo" está na PR, sem caso descoberto
- [ ] Os três arquivos de integração passam
- [ ] Cada componente tem o fluxo principal, o estado de erro e o estado sem permissão cobertos
- [ ] O Kanban por teclado está coberto
- [ ] Zero violação de acessibilidade nos três arquivos de integração
- [ ] Tirar a chamada a `validar_saida_etapa` do arrastar faz o teste de integração do quadro falhar (prova descrita na PR)

**Como verificar**
`npm run test -- src/features/processos src/components` termina verde. `npm run typecheck` e `npm run lint` sem erro.

**Não fazer**
- Não testar aqui a jornada inteira com banco real (E469 e E470).
- Não editar a cópia do kit em `src/vendor/promo-tarefas/` nem testar o `TasksModule`.
- Não trocar componente para facilitar o teste; se o componente não deixa testar, registre em "Achados".

### E469 — Teste de ponta a ponta: entrar e mover cartão no Kanban
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E031, E126, E172, E216, E220, E307, E324, E326, E337, E339, E340, E346
- **Contrato:** telas `/entrar`, `/sem-acesso` e `/processos` (`plano/contrato/telas_1_acesso_inicio_processos.md`); funções `validar_saida_etapa` e `mover_processo_etapa` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G14 e função `comex_pode_forcar_etapa` (`plano/contrato/permissoes.md`)
- **Arquivos:** `playwright.config.ts`, `e2e/apoio/preparar.ts`, `e2e/apoio/usuarios.ts`, `e2e/apoio/banco.ts`, `supabase/seeds/e2e/base.sql`, `supabase/seeds/e2e/mover_cartao.sql`, `e2e/01-entrar-e-mover.spec.ts`, `package.json`, `.gitignore`

**O que fazer**
1. Instale `@playwright/test` na versão do molde (`pesquisa/08_padroes_do_ecossistema.md`, seção 1.1) e o navegador Chromium. Crie `playwright.config.ts`: pasta `e2e/`, `globalSetup` em `e2e/apoio/preparar.ts`, servidor do front por `npm run build` e `npm run preview`, navegador Chromium, um projeto de tela larga e um de 360 px, rastro e captura só em falha. Confirme o script `e2e` em `package.json`.
2. `e2e/apoio/preparar.ts`: lê endereço e chaves do Supabase local com `supabase status`; aborta se o endereço não for `127.0.0.1` ou `localhost`; roda `supabase db reset`, que já aplica as sementes de desenvolvimento; aplica `supabase/seeds/e2e/base.sql`; define, pela API de administração do Auth local, uma senha aleatória gerada na hora para cada usuário de teste, guardada só em `e2e/.auth/` (pasta no `.gitignore`).
3. Usuários de teste: os sete da semente `supabase/seeds/dev/00_base.sql` (E031), um por papel, com os e-mails `admin`, `diretor`, `coordenador`, `comprador`, `financeiro`, `assistente` e `leitor` no domínio `comex.test`; e mais três criados por `base.sql` na mesma empresa: `financeiro2@comex.test`, com papel `finance`, `diretor2@comex.test`, com papel `diretor`, e `sempapel@comex.test`, sem linha em `user_roles`.
4. `e2e/apoio/banco.ts`: cliente de serviço local para as conferências no banco.
5. Dados de partida (`mover_cartao.sql`): quatro processos fictícios, identificados por `referencia_interna`: `MOVER-A` na etapa `planejamento`, com todos os itens obrigatórios de `processo_checklist_item` em `feito`; `MOVER-B` em `planejamento`, com um item obrigatório `pendente`; `MOVER-C` na etapa `cotacao`; `MOVER-D` em `planejamento`, com todos os itens obrigatórios em `feito`. Os quatro com status `ativo`.
6. Roteiro do teste: (1) abrir `/processos` sem sessão leva a `/entrar`; (2) senha errada mostra a mensagem genérica; (3) entrar como `comprador` volta para `/processos`; (4) o quadro mostra as 14 colunas na ordem do manual, de `planejamento` a `encerramento`; (5) arrastar `MOVER-A` para `cotacao`; (6) arrastar `MOVER-B` para `cotacao` abre `DialogoMoverEtapa` com o item pendente e sem botão de forçar; cancelar devolve o cartão; (7) entrar como `coordenador`, repetir e forçar com a justificativa "teste e2e"; (8) arrastar `MOVER-C` de volta para `planejamento` pede justificativa de retrocesso; (9) com `leitor` aberto em outro contexto, o cartão movido pelo coordenador muda de coluna em até 5 segundos, sem recarregar; (10) `leitor` não consegue arrastar; (11) `sempapel` entra e cai em `/sem-acesso`; (12) dois usuários no mesmo cartão: `comprador` e `coordenador` abrem o quadro em contextos separados, com o canal de tempo real do `comprador` bloqueado pelo Playwright; `coordenador` move `MOVER-D` para `cotacao`; `comprador`, que ainda o vê em `planejamento`, tenta mover também: recebe "Este cartão já foi movido por outra pessoa. Atualize o quadro." (`CX021`) e o quadro recarrega com o cartão em `cotacao`.

**Detalhes que não podem faltar**
- Asserções no banco depois do item (5) do roteiro: `processo_importacao.etapa_id` de `MOVER-A` é a etapa `cotacao`; há uma linha nova em `processo_etapa_historico` com `origem = 'arrastar'`, `forcado = false`, `retrocesso = false` e `permanencia_horas` preenchida; o marco `planejamento_aprovado` tem `realizado_em`; o checklist da etapa `cotacao` foi instanciado; há linha em `atividade` com `tipo = 'etapa_mudou'`.
- Depois do item (7): linha com `forcado = true` e `justificativa = 'teste e2e'`. Depois do item (8): `retrocesso = true` e justificativa preenchida.
- Depois do item (12): uma única linha de mudança para `MOVER-D` em `processo_etapa_historico`, feita pelo coordenador.
- Tentativa do comprador de forçar chamando `mover_processo_etapa` direto pelo cliente, com `forcar = true`, é recusada pelo banco: a trava não é só da tela.
- O teste nunca usa senha escrita no repositório nem roda fora do Supabase local. As pastas `supabase/seeds/e2e/` não entram em `sql_paths` de `supabase/config.toml`: só o preparo as aplica.
- No projeto de 360 px, o item (5) usa o menu de mover da versão estreita (E346).

**Pronto quando**
- [ ] `npm run e2e` roda o arquivo `01-entrar-e-mover.spec.ts` nos dois tamanhos de tela, sem falha
- [ ] O preparo aborta com mensagem clara se o endereço do Supabase não for local
- [ ] Os dez usuários de teste recebem senha nova a cada execução, sem senha no repositório
- [ ] As asserções de banco dos itens (5), (7), (8) e (12) do roteiro passam
- [ ] O item (9) prova a atualização em tempo real
- [ ] Rodar duas vezes seguidas dá o mesmo resultado

**Como verificar**
`supabase start && npm run e2e -- e2e/01-entrar-e-mover.spec.ts` termina com todos os passos verdes. Conferência: `select forcado, retrocesso, justificativa, origem from processo_etapa_historico h join processo_importacao p on p.id = h.processo_id where p.referencia_interna like 'MOVER-%' order by movido_em;` devolve quatro linhas: a normal, a forçada, o retrocesso e a do cartão disputado.

**Não fazer**
- Não percorrer as 14 etapas aqui (E470).
- Não apontar o teste para homologação ou produção, nem com variável trocada.
- Não gravar senha dos usuários de desenvolvimento em arquivo, nem do teste nem da semente.

### E470 — Teste de ponta a ponta: um processo do planejamento ao encerramento
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E170, E172, E175, E176, E178, E182, E183, E184, E207, E208, E216, E351, E358, E359, E362, E363, E364, E365, E368, E370, E371, E372, E373, E374, E375, E376, E377, E378, E380, E381, E409, E415, E416, E418, E422, E423, E469
- **Contrato:** `plano/05_MANUAL_DA_IMPORTACAO.md` (seção 2, as 14 etapas, e seção 4, marcos); funções `criar_processo`, `validar_saida_etapa`, `mover_processo_etapa`, `avancar_processo_por_evento`, `duplicar_processo`, `liberar_pagamento`, `cumprir_condicao_pagamento`, `registrar_envio_pagamento`, `confirmar_pagamento_fornecedor`, `executar_conferencia_cruzada`, `calcular_free_time`, `ratear_custos_processo` e `fechar_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); telas `/processos/novo` e `/processos/:id` com as abas (`plano/contrato/telas_1_acesso_inicio_processos.md`)
- **Arquivos:** `supabase/seeds/e2e/processo_completo.sql`, `e2e/arquivos/` (PDFs fictícios de proforma, invoice, packing list, BL, relatório de inspeção, comprovante e nota), `e2e/apoio/etapa.ts`, `e2e/02-processo-completo.spec.ts`, `supabase/seeds/e2e/casos_do_processo.sql`, `e2e/02b-casos-do-processo.spec.ts`

**O que fazer**
1. Dados de partida (`processo_completo.sql`), todos fictícios: empresa das sementes com `radar_modalidade = 'limitada'` e `radar_limite_usd = 150000`; fornecedor "E2E Bags Manufacturing Co., Ltd." (China) com contato e uma conta em `fornecedor_dado_bancario` ativa e não verificada, cadastrada por `financeiro`; produto "Mochila escolar E2E", NCM `42029200`, com parecer vigente; simulação de custo com status `calculada`; pedido de cotação com três convites e três respostas; amostra `recebida` com resultado `pendente`; parceiros despachante, agente de carga, transportadora, inspetora, seguradora e banco; cotação do dólar do dia.
2. Crie `e2e/apoio/etapa.ts` com dois auxiliares: `tentarAvancar(pagina)`, que clica em avançar e devolve a lista de pendências do `DialogoMoverEtapa`, e `resolverItensManuais(processo)`, que conclui pela aba Lista de verificação os itens obrigatórios de tipo `manual` da etapa atual. O teste não fixa o texto dos itens: lê `processo_checklist_item` e resolve cada item conforme o `tipo`.
3. Abertura: `comprador` abre `/processos/novo`, caminho do zero, modalidade `direta`, modal `maritimo_fcl`, incoterm FOB, 1.000 unidades a US$ 2,74, rota e parceiros das sementes. Confira: código no formato `IMP-AAAA-NNNN`, etapa `planejamento`, checklist instanciado, marcos previstos em `processo_marco`, uma linha prevista em `radar_movimento`, riscos sugeridos em `processo_risco`.
4. Percorra as 14 etapas em um `test.step` por etapa, sempre na ordem: tentar avançar e provar a trava; cumprir o que falta; avançar; conferir o marco de saída. Trava e ações de cada etapa:
   - `planejamento`: bloqueia com a simulação ainda `calculada`; aprovar a simulação e rodar a verificação de conformidade; marco `planejamento_aprovado`.
   - `cotacao`: bloqueia sem diligência concluída, sem amostra aprovada e sem vencedora; concluir a lista de diligência, aprovar a amostra como amostra de ouro, escolher a vencedora com justificativa (sem justificativa a tela recusa); marco `fornecedor_escolhido`.
   - `pedido`: criar o pedido com sinal de 30% e saldo contra cópia do BL; registrar e conferir a proforma; bloqueia com a conta bancária não verificada; `financeiro` não consegue verificar a conta que cadastrou; `financeiro2` verifica; marco `pedido_confirmado`.
   - `sinal`: gerar as parcelas (US$ 822,00 e US$ 1.918,00); bloqueia sem pagamento liberado; `financeiro` dá a primeira aprovação (fica em `aguardando_segunda_aprovacao`, e o avanço continua bloqueado) e `diretor` dá a segunda; `financeiro` registra o contrato de câmbio, vincula, anexa o comprovante (`registrar_envio_pagamento`) e registra a confirmação do fornecedor (`confirmar_pagamento_fornecedor`); marco `sinal_pago`.
   - `producao`: bloqueia sem amostra de pré-produção aprovada e sem data de carga pronta confirmada; registrar o andamento em `producao_acompanhamento`; marco `producao_concluida`.
   - `inspecao`: registrar inspeção `pre_embarque` reprovada; o avanço bloqueia, aparece o alerta `INSPECAO_REPROVADA` em `/excecoes` e `liberar_pagamento` do saldo devolve a trava de inspeção; registrar a reinspeção aprovada com `libera_embarque = true`; marco `inspecao_aprovada`.
   - `embarque`: cadastrar o embarque e o contêiner `MSKU1234565` (o número `MSKU1234560` é recusado); contratar o seguro; enviar os rascunhos; a conferência cruzada acusa a divergência de peso semeada e abre `DIVERGENCIA_DOCUMENTAL`; corrigir e rodar de novo; bloqueia com `bl_rascunho_aprovado = false`; aprovar; marco `embarcado`.
   - `transito`: liberar o saldo sem cópia do BL é recusado com a trava `CONDICAO_NAO_CUMPRIDA` e gera `SALDO_SEM_CONDICAO`; anexar a cópia do BL cumpre a condição; `financeiro` e `diretor` dão as duas aprovações; registrar o envio; registrar a liberação do BL; bloqueia sem numerário aprovado; aprovar o numerário; marco `chegada`.
   - `chegada`: lançar os eventos manuais `atracado`, `descarregado` e `presenca_de_carga`; conferir `conteiner.free_time_fim` igual à descarga mais `free_time_dias`; marcar o AFRMM pago; marco `presenca_de_carga`.
   - `despacho`: bloqueia sem número de declaração; registrar a DUIMP fictícia, os tributos, o canal `verde` e o desembaraço; o `ComparativoTributos` mostra simulado contra recolhido; marco `desembaracado`.
   - `liberacao`: bloqueia sem nota de entrada conferida; lançar a nota e as despesas do terminal; marco `retirada`.
   - `transporte`: bloqueia sem devolução do vazio; cadastrar o transporte interno na aba Embarque (`BlocoTransporteInterno`, E364) e registrar a entrega ali; registrar a devolução do vazio dentro do free time (nenhuma linha em `sobreestadia` com valor cobrado); marcos `entregue` e `vazio_devolvido`.
   - `recebimento`: em `/recebimentos/:id`, conferir lacre e contar 998 recebidas e 2 avariadas de 1.000; status `conferido_com_divergencia`; abrir a reclamação; marco `conferido`.
   - `encerramento`: o cartão entra aqui pelo avanço normal, por `mover_processo_etapa`, com a lista da etapa criada e status ainda `ativo`; `fechar_processo` recusa com custo previsto sem realizado; lançar os realizados, ratear, conferir a prestação de contas, avaliar fornecedor e parceiros; `fechar_processo` conclui; marco `encerrado`.
5. No fim, confira o processo inteiro (lista em "Detalhes") e gere o dossiê em PDF pelo cabeçalho.
6. Dê ao arquivo tempo limite de 10 minutos e execução em série.
7. Em `02b-casos-do-processo.spec.ts`, com os dados de `casos_do_processo.sql`, prove três casos:
   - **Carga que chega com original pendente.** Processo marítimo na etapa `transito`, com o item obrigatório do BL original ou liberação eletrônica pendente e o resto feito. Lançar à mão o evento de chegada ao destino: o cartão vai sozinho para `chegada`, o item continua `pendente` e aparece no cartão com a etapa de origem `transito`, e a saída de `chegada` fica travada por ele. Resolver o item e avançar.
   - **Aéreo.** Abrir um processo com modal `aereo` pela tela. Percorrer por `instanciar_checklist_etapa` (cliente de serviço) as etapas de `embarque` a `recebimento`: nenhum item de contêiner, lacre, devolução do vazio, AFRMM ou BL marítimo aparece. A aba Embarque pede AWB e não pede contêiner.
   - **Recompra por duplicação.** Processo concluído de fornecedor homologado, com cotação dentro da validade: "Duplicar" cria outro com `tipo_compra = 'recompra'` e `processo_origem_id`, sem datas, pagamentos, documentos, embarque nem custo realizado. Na etapa `cotacao`, a lista traz o item de recompra e nenhum dos itens só de primeira compra. Com a cotação vencida, a duplicação é recusada com `CX044`.

**Detalhes que não podem faltar**
- Conferência final: 13 linhas de mudança em `processo_etapa_historico`, nenhuma com `forcado = true`; todos os marcos de saída com `realizado_em`; `processo_importacao.status = 'concluido'`; uma linha em `fechamento_processo` com `custo_realizado_brl` e `economia_vs_nacional_pct`; uma linha em `produto_preco_historico` com `origem = 'importacao_realizada'`; o processo sai de `vw_kanban_processo`.
- O teste não fixa o texto dos itens da lista de verificação (eles vêm da carga da E216 e podem ser ajustados): identifica cada item pelo `tipo` e pela etapa.
- Só a modalidade `direta` no marítimo com contêiner cheio percorre as 14 etapas pela tela. O aéreo é provado na abertura e nas listas (passo 7); conta e ordem e encomenda ficam nos testes de banco da E207.
- Todo pagamento ao exterior passa por duas aprovações (decisão D-14). A segunda é sempre do usuário `diretor`; o numerário tem uma aprovação só.

**Pronto quando**
- [ ] O arquivo `02-processo-completo.spec.ts` passa do início ao fim em uma execução
- [ ] Cada uma das 14 etapas tem a tentativa bloqueada antes do avanço
- [ ] As travas de pagamento (conta não verificada, condição não cumprida, inspeção reprovada) são provadas pela tela e pela chamada direta à função
- [ ] O free time é calculado e a devolução no prazo não gera cobrança
- [ ] A conferência final do passo 5 passa
- [ ] O dossiê em PDF é gerado
- [ ] `02b-casos-do-processo.spec.ts` passa nos três casos: original pendente, aéreo e recompra

**Como verificar**
`npm run e2e -- e2e/02-processo-completo.spec.ts e2e/02b-casos-do-processo.spec.ts` termina verde. Conferência: `select count(*) filter (where forcado) as forcadas, count(*) as mudancas from processo_etapa_historico where processo_id = '<id>' and de_etapa_id is not null;` devolve `0, 13`.

**Não fazer**
- Não forçar etapa para o teste andar: toda saída é por pendência cumprida.
- Não usar nome de fornecedor, CNPJ ou documento real.
- Não cobrir aqui cotação por link (E471), importação de arquivo (E472) nem troca de conta (E473).

### E471 — Teste de ponta a ponta: cotação por link público e comparador
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E190, E192, E286, E320, E412, E413, E414, E415, E462, E469
- **Contrato:** telas `/cotacoes/nova`, `/cotacoes/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`) e `/publico/cotacao/:token` (`plano/contrato/telas_1_acesso_inicio_processos.md`); função de borda `cotacao-publica` (`plano/contrato/integracoes.md`); funções `criar_link_publico`, `validar_link_publico` e `pontuar_cotacoes`; visão `vw_cotacao_comparativo`
- **Arquivos:** `supabase/seeds/e2e/cotacao_publica.sql`, `e2e/arquivos/proforma_ficticia.pdf`, `e2e/03-cotacao-publica.spec.ts`

**O que fazer**
1. Dados de partida (`cotacao_publica.sql`), fictícios: três fornecedores ("E2E Fabrica A", "E2E Trading B", "E2E Indefinido C") com classes `fabrica_confirmada`, `trading_provavel` e `indefinido`, cada um com contato; o produto "Mochila escolar E2E"; um convite já vencido de outro pedido de cotação, com `link_publico.expira_em` no passado.
2. Como `comprador`, criar a cotação em `/cotacoes/nova`: um item, quantidades 500, 1.000 e 3.000, incoterm FOB, prazo de resposta em 7 dias, os três fornecedores convidados. Capturar os três endereços `/publico/cotacao/<token>` que a tela mostra uma única vez.
3. Em contexto sem sessão, abrir o link do fornecedor A: a tela vem em inglês, alterna para chinês, mostra só o pedido e os itens dele; preencher preço por faixa, pedido mínimo, prazo e embalagem (unidades por caixa, medidas e peso); enviar; anexar a proforma, que sobe em dois passos (preparar e confirmar).
4. Reabrir o mesmo link: aparece a resposta enviada e é possível corrigir um preço; a correção fica registrada.
5. Abrir o link vencido: estado de token inválido ou vencido. Abrir um token inventado: o mesmo estado, com a mesma mensagem.
6. Fazer 40 leituras seguidas do link do fornecedor B: depois da 30ª no mesmo minuto a resposta é 429 (`plano/contrato/regras_complementares.md`).
7. Como `comprador`, em `/cotacoes/:id`: digitar a resposta do fornecedor B pelo `DigitarResposta`; conferir `TabelaConvites` com A `respondido`, B `respondido` e C `enviado`; abrir o `ComparadorCotacoes` com as duas propostas lado a lado.
8. Simular o custo de cada proposta, rodar a pontuação, marcar as duas como finalistas e escolher a vencedora: sem justificativa a tela recusa; com justificativa grava.

**Detalhes que não podem faltar**
- Asserções no banco: `cotacao_fornecedor.origem_resposta` é `link_publico` para A e `digitada` para B; `cotacao_fornecedor_item` tem três linhas por proposta (uma por faixa); `custo_nacionalizado_unit_brl` preenchido depois da simulação; `cotacao_fornecedor.pontuacao` preenchida; `rfq.cotacao_vencedora_id` e `rfq.decisao_md` gravados; `link_publico.acessos` maior que zero; `link_publico.token_hash` diferente do token; o anexo da proforma tem `enviado_por_link_id`.
- Isolamento: com o token de A, nenhuma resposta da função traz nome, preço ou identificador de B ou de C. O teste procura esses textos no corpo de todas as respostas.
- Sem acesso anônimo ao banco: uma leitura de `rfq` com a chave pública, sem sessão, devolve zero linhas.
- O comparador mostra a classe e a auditoria de cada fornecedor e avisa quando a proposta mais barata é de classe trading.
- Passado o prazo de resposta, o link deixa de aceitar envio e mostra a resposta em leitura.
- Papéis: leitor abre `/cotacoes/:id` e não vê os botões de escolher vencedora.

**Pronto quando**
- [ ] `03-cotacao-publica.spec.ts` passa do convite à escolha da vencedora
- [ ] A resposta por link grava proposta, itens e anexo
- [ ] Token vencido e token inventado dão o mesmo estado
- [ ] O limite de requisições por token devolve 429
- [ ] O teste de isolamento não acha dado de outro fornecedor
- [ ] A vencedora só é gravada com justificativa

**Como verificar**
`npm run e2e -- e2e/03-cotacao-publica.spec.ts` termina verde. Conferência: `select f.nome_en, c.origem_resposta, c.status, c.pontuacao from cotacao_fornecedor c join fornecedor_exterior f on f.id = c.fornecedor_id where c.rfq_id = '<id>';` devolve duas linhas, uma `link_publico` e uma `digitada`, ambas com pontuação.

**Não fazer**
- Não enviar e-mail nem mensagem real a fornecedor: o convite é capturado da tela.
- Não abrir processo a partir da cotação aqui (coberto na E470 pelos dados de partida).
- Não testar os links de pedido, processo e despesa (revisão na E477).

### E472 — Teste de ponta a ponta: importar arquivo de embarques e resolver nomes
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E186, E187, E188, E260, E261, E262, E266, E382, E385, E386, E397, E398, E399, E469
- **Contrato:** telas `/inteligencia/importar`, `/inteligencia/deduplicacao` e `/inteligencia/importadores/:id` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); função de borda `importar-arquivo-embarques` (`plano/contrato/integracoes.md`); funções `processar_itens_brutos`, `resolver_entidade`, `desfazer_resolucao` e `consolidar_relacoes_comerciais`; tabelas de `plano/contrato/dados_04_inteligencia.md`
- **Arquivos:** `supabase/seeds/e2e/inteligencia.sql`, `e2e/arquivos/embarques_ficticios.csv`, `e2e/04-importar-e-resolver.spec.ts`

**O que fazer**
1. Dados de partida (`inteligencia.sql`): importador "Importadora Fictícia E2E Ltda", sem linha em `importador_cnpj` e com o apelido confirmado da razão social; fornecedor "E2E Bags Co., Ltd." já cadastrado, com apelido confirmado; a fonte de arquivo e o layout genérico da E262.
2. Arquivo `embarques_ficticios.csv`, 12 linhas no layout genérico, todas do importador fictício: 5 com exportador "E2E BAGS CO., LTD" (igual ao apelido depois de normalizado); 3 com "E2E BAGS MANUFACTORY CO., LTD" (parecido, não igual); 2 com "NOVA FABRICA E2E LIMITED"; 1 repetida, igual a outra linha; 1 com data inválida. Uma das linhas tem o consignatário igual ao agente de carga e uma não tem valor.
3. Como `comprador`, em `/inteligencia/importar`: escolher a fonte, enviar o arquivo, escolher o layout, conferir o mapeamento, ver a prévia, validar e importar.
4. Conferir o resultado na tela e em `importacao_arquivo`: `linhas_total = 12`, `linhas_ok = 10`, `linhas_duplicadas = 1`, `linhas_com_erro = 1`, `status = 'concluido_com_erros'`; a lista de erros mostra a linha e a mensagem da data.
5. Enviar o mesmo arquivo de novo: a função responde 409 `ARQUIVO_JA_IMPORTADO` e a tela leva à importação anterior.
6. Acionar o processamento (rotina `processar-itens-brutos` com o segredo local) e conferir 10 linhas em `embarque_registro`, todas com `importador_id` preenchido pelo apelido e 5 já com `fornecedor_id`; os outros dois nomes estão em `resolucao_entidade_fila` como `pendente`, com 3 e 2 registros afetados.
7. Em `/inteligencia/deduplicacao`: confirmar a sugestão de "E2E BAGS MANUFACTORY CO., LTD" para o fornecedor cadastrado; criar cadastro novo para "NOVA FABRICA E2E LIMITED".
8. Acionar a consolidação e abrir `/inteligencia/importadores/:id`: a tabela de fornecedores mostra dois fornecedores, com 8 e 2 embarques, e o `AvisoDeCobertura` aparece.
9. Desfazer a resolução do passo 7 para "E2E BAGS MANUFACTORY CO., LTD": os 3 registros perdem o vínculo e o nome volta à fila. Depois, desfazer a importação inteira, com motivo: `status = 'desfeito'` e o perfil deixa de contar esses embarques.

**Detalhes que não podem faltar**
- Asserções no banco depois do passo 7: `fornecedor_alias` com as variantes e `confirmado = true`; `embarque_registro.fornecedor_id` preenchido nas 10 linhas; `resolucao_entidade_fila.status` `confirmado` e `criado_novo`; depois do passo 8, duas linhas em `relacao_comercial` com `qtd_embarques` 8 e 2 e `fontes` com o código da fonte de arquivo.
- A linha com consignatário igual ao agente fica com `consignatario_e_agente = true` e a tela mostra o aviso; a linha sem valor fica com `origem_valor = 'ausente'`.
- O nome bruto nunca é alterado: `exportador_nome_bruto` guarda o texto do arquivo, com as variantes. A igualdade depois de normalizar é a de `normalizar_nome_empresa` (E097); se a função tratar as variantes de outro jeito, ajuste os nomes do arquivo para manter um caso igual e um caso só parecido.
- A fila vem ordenada por `registros_afetados`, do maior para o menor.
- Camadas: nada é digitado direto em `relacao_comercial`; o teste confere que a linha só aparece depois da consolidação.
- Papéis: `leitor` abre o perfil do importador e não acessa `/inteligencia/importar` nem `/inteligencia/deduplicacao`.
- Baixar as linhas com erro é o único arquivo que sai nesta jornada; o botão de exportar da tabela não aparece, porque não há exceção em `excecao_exportacao`.

**Pronto quando**
- [ ] `04-importar-e-resolver.spec.ts` passa do envio ao desfazer
- [ ] As contagens 12, 10, 1 e 1 batem na tela e no banco
- [ ] O mesmo arquivo é recusado na segunda vez
- [ ] A resolução de nomes preenche os vínculos e a consolidação gera os dois pares
- [ ] Desfazer a resolução e desfazer a importação funcionam e ficam registrados
- [ ] O leitor não alcança as telas de importação e de fila

**Como verificar**
`npm run e2e -- e2e/04-importar-e-resolver.spec.ts` termina verde. Conferência antes de desfazer: `select f.nome_en, r.qtd_embarques from relacao_comercial r join fornecedor_exterior f on f.id = r.fornecedor_id order by 2 desc;` devolve 8 e 2.

**Não fazer**
- Não usar nome de importador ou exportador real: os dados reais entram na E499 e na E503.
- Não chamar fonte paga nem site externo.
- Não testar aqui monitoramentos nem a rede de fornecimento.

### E473 — Teste de ponta a ponta: pagamento travado por troca de conta bancária
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E075, E164, E182, E195, E199, E205, E331, E374, E409, E422, E423, E469
- **Contrato:** tabela `fornecedor_dado_bancario` (`plano/contrato/dados_05_sourcing.md`); funções `registrar_alteracao_dado_bancario`, `propor_dado_bancario`, `verificar_dado_bancario`, `fornecedor_dado_bancario_ler`, `registrar_excecao_titular`, `desativar_dado_bancario`, `liberar_pagamento` e `registrar_envio_pagamento` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G08 e G19 (`plano/contrato/permissoes.md`); regra `DADO_BANCARIO_ALTERADO` (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5); telas `/financeiro/pagamentos` e `/fornecedores/:id`
- **Arquivos:** `supabase/seeds/e2e/pagamento_travado.sql`, `e2e/05-pagamento-travado.spec.ts`

**O que fazer**
1. Dados de partida (`pagamento_travado.sql`), fictícios: fornecedor "E2E Bags Manufacturing Co., Ltd." com uma conta ativa, proposta por `financeiro` e verificada por `financeiro2`; pedido confirmado, com proforma anexada; processo na etapa `sinal`; dois pagamentos com status `a_liberar` e `condicao_cumprida = true`: o sinal, de valor baixo (US$ 300,00), e outro de US$ 20.000,00. `alcada_pagamento_usd` fica em 0, como nasce. A semente usa mais um diretor, `diretor2@comex.test`, criado em `base.sql` do mesmo jeito que `financeiro2` (E469).
2. Como `financeiro`, abrir `/financeiro/pagamentos`: o sinal aparece com o selo "falta a aprovação de um diretor", que não bloqueia, e com o botão de liberar ativo. Não liberar ainda.
3. Como `comprador`, abrir `/fornecedores/:id`: a aba Banco mostra só o selo de conta verificada. Uma leitura direta de `fornecedor_dado_bancario` pelo cliente devolve zero linhas, e a chamada a `fornecedor_dado_bancario_ler` é recusada com `CX082`.
4. Como `financeiro`, na aba Banco, propor conta nova (novo banco, SWIFT e número).
5. Conferir o efeito: a conta nova fica com `verificado = false`; a antiga com `ativo = false`; `substitui_id` da nova aponta para a antiga; há um alerta aberto da regra `DADO_BANCARIO_ALTERADO`, severidade `critica`, visível em `/excecoes`.
6. Voltar a `/financeiro/pagamentos`: os dois pagamentos mostram `SeloTrava` de conta não verificada e o botão de liberar travado, com o motivo escrito. Chamar `liberar_pagamento` direto pelo cliente: devolve a trava `CONTA_NAO_VERIFICADA` e o status continua `a_liberar`.
7. `financeiro` tenta verificar a conta que acabou de propor: recusado com `CX080`, também na chamada direta. `financeiro2` verifica, informando o método `video_chamada` e anexando a evidência.
8. Primeira aprovação: `financeiro` abre o `DialogoLiberarPagamento` do sinal, que pede a conferência de beneficiário, banco, SWIFT e valor e a confirmação por outro canal, porque a conta mudou; confirmar. O status passa a `aguardando_segunda_aprovacao`, com `liberado_por` e `liberado_em`, e não a `liberado`, mesmo sendo de US$ 300,00.
9. Segunda aprovação: `financeiro` não consegue dar a segunda, nem pela tela nem pela função; `financeiro2` também não, porque não é diretor. `diretor` refaz a conferência e aprova: status `liberado`, com `segundo_aprovador_id` diferente de `liberado_por`.
10. No pagamento de US$ 20.000,00, `diretor` dá a primeira aprovação e não consegue dar a segunda; `diretor2` dá a segunda e o status vira `liberado`.
11. Conta trocada depois da liberação: com os dois pagamentos em `liberado`, `comprador` propõe outra conta. Os dois voltam a `a_liberar` e as duas aprovações são apagadas. `financeiro` chama `registrar_envio_pagamento` direto, com data e comprovante: é recusado, nenhum pagamento fica `enviado` e a tela mostra "Aprovações anuladas: a conta do favorecido mudou". Depois de `financeiro2` verificar a conta nova, as duas aprovações recomeçam do zero.
12. Titular diferente: `financeiro` propõe conta com `beneficiario_confere_razao_social` falso e `financeiro2` verifica. O pagamento continua travado por `TITULAR_DIVERGENTE`. `financeiro` tenta `registrar_excecao_titular` e é recusado; `diretor` registra a exceção com motivo e a trava some. Suspeita de fraude: `financeiro` desativa essa conta com `desativar_dado_bancario` e motivo; os pagamentos voltam a `a_liberar` e `liberar_pagamento` devolve `CONTA_NAO_VERIFICADA`. Propor e verificar de novo a conta boa.
13. Terminar o sinal: duas aprovações de novo, `financeiro` anexa o comprovante e o status vira `enviado`, com `conta_conferida_no_envio_em` preenchido. Propor mais uma conta depois disso não muda o pagamento já enviado.

**Detalhes que não podem faltar**
- A coluna `conta` nunca aparece em claro: a consulta direta ao banco com o cliente de serviço mostra texto cifrado, com 60 caracteres ou mais (E029), diferente do número digitado.
- `audit_logs` tem uma linha para cada leitura feita por `fornecedor_dado_bancario_ler` e nenhuma linha da trilha contém o valor da conta, cifrado ou não.
- A aba Banco mostra o histórico de alterações, com quem alterou e quando.
- A trava vale para todos os pagamentos pendentes do fornecedor, não só para o do processo aberto: o teste confere os dois pagamentos nos passos 6 e 11.
- O dinheiro só sai com três pessoas diferentes envolvidas quando a conta é nova: quem propôs, quem verificou e, entre as aprovações, um diretor que não deu a primeira. O teste prova cada recusa pela tela e pela chamada direta à função.
- Com um diretor só na empresa e ele tendo dado a primeira aprovação, a segunda fica impossível: o passo 10 prova que a trava `FALTA_SEGUNDA_APROVACAO` continua até outro diretor aprovar.
- O comprador abre `/financeiro/pagamentos` só para ler, sem botão de liberar. Leitor e assistente não abrem `/financeiro/pagamentos` e não recebem linhas de `pagamento_exterior`.
- Depois da verificação, o alerta pode ser resolvido com nota; o teste resolve e confere `status = 'resolvido'`.
- Nenhum evento sai para o Finance: a integração fica no nível 0 no ambiente de teste.

**Pronto quando**
- [ ] `05-pagamento-travado.spec.ts` passa da proposta da conta nova ao envio
- [ ] A troca de conta trava os pagamentos pendentes e abre o alerta crítico
- [ ] A liberação é recusada pela tela e pela chamada direta à função enquanto a conta não é verificada
- [ ] Quem cadastrou não consegue verificar
- [ ] Só diretor registra exceção de titular, e desativar a conta trava os pagamentos na hora
- [ ] A conta fica cifrada no banco e fora da trilha de auditoria
- [ ] Pagamento de qualquer valor exige a segunda aprovação, de um diretor diferente de quem deu a primeira
- [ ] Conta trocada depois da liberação trava o envio, apaga as duas aprovações e não altera pagamento já enviado

**Como verificar**
`npm run e2e -- e2e/05-pagamento-travado.spec.ts` termina verde. Conferência depois do passo 4: `select verificado, ativo, substitui_id is not null as substitui from fornecedor_dado_bancario where fornecedor_id = '<id>' order by created_at;` devolve `true, false, false` e `false, true, true`. No fim: `select count(*) from pagamento_exterior where status in ('liberado','cambio_fechado','enviado') and (segundo_aprovador_id is null or segundo_aprovador_id = liberado_por);` devolve `0`.

**Não fazer**
- Não usar banco, SWIFT ou número de conta real: use valores visivelmente fictícios.
- Não desligar o gatilho para preparar os dados: a conta inicial verificada entra pelas mesmas funções.
- Não testar aqui o câmbio nem o numerário.

### E474 — Medir acessibilidade e desempenho e corrigir o que passar do limite
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E302, E309, E323, E346, E468, E469, E470, E471
- **Contrato:** `plano/README.md` (seção 5, critérios de front e tela: teclado, contraste, rótulos e largura de 360 px); regras válidas para todas as telas (`plano/contrato/telas_1_acesso_inicio_processos.md`)
- **Arquivos:** `e2e/limites.ts`, `e2e/apoio/acessibilidade.ts`, `e2e/apoio/desempenho.ts`, `e2e/06-acessibilidade.spec.ts`, `e2e/07-desempenho.spec.ts`, `supabase/seeds/e2e/volume.sql`, `scripts/conferir-tamanho-pacote.mjs`, `docs/operacao/limites_de_qualidade.md`

**O que fazer**
1. Crie `e2e/limites.ts` com os limites desta etapa, em um só lugar: zero violação de acessibilidade de impacto sério ou crítico; maior elemento visível em até 2,5 s; deslocamento de layout acumulado até 0,1; resposta a clique em até 200 ms; pacote inicial de JavaScript até 350 kB comprimido; Kanban com 200 cartões pronto em até 2 s.
2. `e2e/apoio/acessibilidade.ts`: injeta na página o `axe-core` que já vem com o `vitest-axe` e devolve as violações das regras de nível A e AA.
3. `e2e/apoio/desempenho.ts`: lê do navegador as medidas de carregamento, de maior elemento visível e de deslocamento de layout.
4. `volume.sql`: 200 processos fictícios distribuídos pelas 14 etapas, 2.000 linhas em `embarque_registro` e 300 fornecedores.
5. `06-acessibilidade.spec.ts` percorre, com sessão de `comprador` e de `financeiro`: `/entrar`, `/`, `/processos`, `/processos/:id/resumo`, `/processos/:id/documentos`, `/inteligencia/importadores/:id`, `/inteligencia/embarques`, `/fornecedores/:id`, `/cotacoes/:id`, `/simulador/nova`, `/simulador/:id`, `/financeiro/pagamentos`, `/conhecimento` e `/publico/cotacao/:token`. Em cada rota: violações do passo 2; navegação só por teclado até a ação principal; foco visível; nos dois temas (claro e escuro); no projeto de 360 px, nenhuma rolagem horizontal da página.
6. `07-desempenho.spec.ts` mede as mesmas rotas com os dados de `volume.sql` e compara com `e2e/limites.ts`.
7. `scripts/conferir-tamanho-pacote.mjs`: depois de `npm run build`, soma o tamanho comprimido do pacote inicial e falha acima do limite; lista os dez maiores módulos.
8. Corrija o que passar do limite quando a correção couber nos arquivos da própria tela (rótulo, contraste, ordem de foco, carregamento sob demanda de mapa e gráficos, imagem sem tamanho). O que exigir mudança maior vai para `PROGRESSO.md`, seção "Achados", com a medida.
9. Grave em `docs/operacao/limites_de_qualidade.md` a tabela rota por rota: medido antes, medido depois, limite.

**Detalhes que não podem faltar**
- Os limites são deste plano, não de norma externa. O dono pode mudá-los; a mudança é feita em `e2e/limites.ts` e registrada no documento.
- Medição de desempenho roda sobre `npm run build` com `npm run preview`, nunca sobre o servidor de desenvolvimento.
- Mapa (MapLibre) e gráficos carregam sob demanda: não entram no pacote inicial.
- Semáforo, selos e gráficos não dependem só de cor: há texto ou ícone com rótulo.
- As telas públicas são medidas em inglês e em chinês.
- A cópia do kit em `src/vendor/promo-tarefas/` não é editada: violação achada em `/tarefas` vira pedido de mudança no repositório do kit, registrado em "Achados".
- Medida instável não entra como limite duro: rode três vezes e use a mediana.

**Pronto quando**
- [ ] As 14 rotas passam sem violação séria ou crítica nos dois temas
- [ ] Todas as rotas são operáveis por teclado até a ação principal
- [ ] Nenhuma rota tem rolagem horizontal em 360 px
- [ ] As medidas de desempenho ficam dentro de `e2e/limites.ts` ou o estouro está em "Achados" com número
- [ ] O pacote inicial está abaixo do limite
- [ ] `docs/operacao/limites_de_qualidade.md` tem o antes e o depois

**Como verificar**
`npm run e2e -- e2e/06-acessibilidade.spec.ts e2e/07-desempenho.spec.ts` termina verde. `npm run build && node scripts/conferir-tamanho-pacote.mjs` imprime o tamanho e sai com código 0.

**Não fazer**
- Não subir limite para o teste passar sem registrar a decisão do dono.
- Não fazer teste de carga de banco aqui (E496).
- Não refazer componente inteiro: correção grande é achado, não parte desta etapa.

### E475 — Completar a integração contínua: lint, tipos, testes, build, banco limpo, auditoria de RLS e kit
- **Fase:** F27 · **Tipo:** infra
- **Depende de:** E011, E013, E020, E025, E038, E040, E197, E465, E466, E467, E468, E469, E474
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md` (seções 1.7 e 7); `plano/README.md` (seção 3, regras 4 e 5; seção 5, critério do tipo teste)
- **Arquivos:** `.github/workflows/main.yml`, `.github/workflows/guards.yml`, `scripts/conferir-mensagem-commit.mjs`, `scripts/conferir-chave-no-pacote.mjs`, `package.json`, `docs/agentes/github-ci.md`

**O que fazer**
1. Leia no molde `Promo_Supply_V2:.github/workflows/main.yml`, `Promo_Supply_V2:.github/workflows/guards.yml` e `Promo_Supply_V2:docs/agentes/github-ci.md`. Copie a estrutura; o Comex instala com `npm ci`, porque usa só npm.
2. Reorganize o `main.yml` da E011, que tem as tarefas `plano`, `front`, `borda` e `banco`, em nove: `plano` (o que a E011 já roda, `python3 plano/ferramentas/validar_plano.py` e a conferência de `fks_tardias.md`, mais `python3 plano/ferramentas/simulador/rodar.py --rodada 99`, que sai com código 1 quando sobra achado de gravidade `bloqueio` ou `alta` fora de `plano/simulacoes/aceitos.json`); `lint` (`npm run lint`); `tipos` (`npm run typecheck`); `unidade` (`npm run test`); `motor-custo` (da E465); `borda` (`deno task verificar`); `banco` (sobe o Supabase local, aplica as migrações do zero, roda `npm run teste:banco`, `npm run auditoria:rls` em modo estrito e `npm run gerar:tipos -- --conferir`); `build` (`npm run build`); `e2e` (`npm run e2e`, guardando rastro e capturas quando falha).
3. Os passos que a E011 deixou condicionais passam a ser obrigatórios.
4. Crie `guards.yml`, em toda PR, com seis tarefas: `kit` (`node scripts/check-promo-tarefas.mjs`); `contrato` (`npm run verificar:contrato`, em modo relatório; o modo estrito entra na E476); `gerados` (`npm run gerar:dominios -- --conferir`, `node scripts/gerar-matriz-permissoes.mjs --conferir` e `node scripts/gerar-dicionario.mjs --conferir`); `commits` (`scripts/conferir-mensagem-commit.mjs`); `dependencias` (`npm audit --audit-level=high`); `chave-no-pacote` (`npm run build` e `scripts/conferir-chave-no-pacote.mjs` sobre `dist/`).
5. `scripts/conferir-mensagem-commit.mjs`: cada commit da PR segue `<tipo>(<escopo>): <assunto>`, em português, com assunto de 10 caracteres ou mais e sem ponto final.
6. `scripts/conferir-chave-no-pacote.mjs`: procura em `dist/` o texto `service_role` e o nome de cada variável de servidor da seção 6 de `integracoes.md`; qualquer achado reprova.
7. Atualize `npm run verificar` para rodar, na ordem, o que os dois fluxos rodam e pode ser feito na máquina: lint, tipos, unidade, motor, borda, banco, auditoria de RLS, kit, contrato, gerados e plano. O `e2e` continua fora de `verificar`.
8. Escreva `docs/agentes/github-ci.md`: o que cada tarefa faz, como reproduzir na máquina e a lista dos nomes de verificação que o dono deve marcar como obrigatórios na proteção de `main`.

**Detalhes que não podem faltar**
- Esta etapa mexe em `.github/`: a PR fica aberta para o dono, sem mesclar. A proteção de `main` é configurada pelo dono; o executor só entrega a lista.
- A integração contínua de PR não usa segredo: banco, funções e front rodam no Supabase local da própria tarefa. Nenhuma tarefa de PR fala com homologação ou produção.
- A auditoria de RLS aceita as duas visões com dono do contrato, `vw_fonte_saude` e `vw_ncm_atributos`, e nenhuma outra (E197).
- `rodar.py` grava `plano/simulacoes/rodada_N.json` e, sem `--rodada`, sobrescreve a rodada 1, que é o registro do plano antes das correções: use sempre `--rodada 99` e não commite o arquivo. Aceitar um achado em `aceitos.json` é decisão do dono, nunca do executor.
- A auditoria de RLS roda contra o banco local recém-criado (no molde ela fala com produção; aqui não).
- Ações de terceiros com versão fixada; permissões do fluxo no mínimo (`contents: read`); cancelamento de execução antiga da mesma PR.
- A tarefa `e2e` depende de `banco` e de `build` e instala o navegador do Playwright; tempo limite de 30 minutos.
- Os fluxos não publicam nada: publicação é a E491.

**Pronto quando**
- [ ] `main.yml` tem as nove tarefas e `guards.yml` tem as seis
- [ ] Uma PR de teste roda as quinze tarefas e todas ficam verdes
- [ ] Um achado de gravidade alta no simulador reprova a tarefa `plano`
- [ ] Uma tabela nova sem política reprova a tarefa `banco`
- [ ] Um arquivo alterado em `src/vendor/promo-tarefas/` reprova a tarefa `kit`
- [ ] A palavra `service_role` colocada em um arquivo do front reprova `chave-no-pacote`
- [ ] `docs/agentes/github-ci.md` lista os nomes das verificações para a proteção de `main`
- [ ] A PR está aberta, com a lista do que o dono precisa configurar

**Como verificar**
Na máquina: `npm run verificar` termina sem falha. Na PR: a aba de verificações mostra os quinze nomes. As quatro provas de reprovação estão descritas na PR, cada uma com o endereço da execução que falhou, e foram desfeitas.

**Não fazer**
- Não criar fluxo de publicação nem de migração (E491).
- Não gravar segredo no repositório nem pedir segredo em tarefa de PR.
- Não mesclar a PR nem alterar a proteção de `main`.

### E476 — Ligar o verificar-contrato na integração contínua: toda tabela, tela e função do contrato existe no código
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E013, E038, E040, E196, E291, E301, E308, E463, E475
- **Contrato:** todos os arquivos de `plano/contrato/`; números do contrato em `plano/00_VISAO_E_ARQUITETURA.md` (seção 3): tabelas, domínios, visões, funções de banco, funções de borda e telas
- **Arquivos:** `scripts/verificar-contrato.mjs`, `scripts/verificar-contrato.test.mjs`, `.github/workflows/guards.yml`, `.github/workflows/main.yml`, `package.json`

**O que fazer**
1. O script da E013 já lê os blocos `### tabela:`, `### visao:`, `### funcao:`, `### borda:` e `### tela:` e procura cada item no texto das migrações, nas pastas de funções e nas rotas. Mantenha esse modo, que roda sem banco, e acrescente a leitura de `### dominio:` e o modo `--banco`, que confere contra o banco local.
2. Com `--banco`, tabelas: cada tabela existe; cada coluna do bloco existe com o mesmo nome; RLS ligada; as tabelas `[PADRAO]` têm as colunas padrão. Visões: cada uma existe e tem `security_invoker = true`, menos as duas com dono, `vw_fonte_saude` e `vw_ncm_atributos`. Funções de banco: cada nome existe; as que gravam são `SECURITY DEFINER` com `search_path` fixo.
3. Funções de borda: cada pasta existe em `supabase/functions/` com `index.ts`, `schema.ts` e `index.test.ts`.
4. Telas: cada rota existe em `src/routes/AppRoutes.tsx`, tem a pasta em `src/pages/` e, quando o contrato limita papéis, tem entrada em `src/routes/papeisPorRota.ts`. Cada nome de componente citado em "Componentes" existe como símbolo exportado em `src/`.
5. Domínios: os valores de `src/dominio/valores.ts` e, com `--banco`, os da restrição `CHECK` são iguais aos do contrato, na mesma ordem.
6. Variáveis: todo `Deno.env.get` e `import.meta.env` do código usa nome que está na seção 6 de `integracoes.md` (a conferência de `.env.example` continua no `scripts/validar-ambiente.mjs` da E012).
7. Sentido inverso, só como aviso: tabela de `public`, função de borda ou rota que existe no código e não está no contrato nem vem do molde ou do kit.
8. Saída: mantenha as linhas `PENDENTE <tipo> <nome> (<arquivo do contrato>)` e o resumo por tipo; acrescente o que falta em cada pendência (coluna, política, arquivo, símbolo).
9. Amplie `scripts/verificar-contrato.test.mjs` com três casos sobre o contrato e o código de mentira: coluna faltando, rota faltando e valor de domínio a mais.
10. Em `guards.yml`, a tarefa `contrato` passa a `npm run verificar:contrato -- --estrito`; em `main.yml`, a tarefa `banco` ganha `npm run verificar:contrato -- --estrito --banco`.

**Detalhes que não podem faltar**
- Os totais lidos têm de ser iguais aos que `python3 plano/ferramentas/validar_plano.py` imprime na linha `contrato:` e aos de `plano/00_VISAO_E_ARQUITETURA.md`, seção 3. Não escreva os números no código: o teste compara com a saída do validador. Diferença é erro de leitura do script ou contrato alterado sem atualizar a seção 3: pare e relate.
- `python3 plano/ferramentas/validar_plano.py` e `python3 plano/ferramentas/simulador/rodar.py --rodada 99` já rodam na tarefa `plano` (E475): esta etapa não os repete em outra tarefa, só confere que os dois terminam sem achado de `bloqueio` ou `alta`.
- O script só lê; não cria nem altera nada.
- O modo `--banco` roda contra o banco local depois de `supabase db reset` e aborta se o endereço do banco não for local.
- Pendência real encontrada aqui é falta de uma etapa anterior: liste em `PROGRESSO.md`, seção "Achados", com o código da etapa dona. Não implemente a peça nesta etapa.
- Não existe lista de exceções escondida: se algo do contrato não deve existir, o contrato é que muda, por PR aprovada pelo dono.
- Esta etapa mexe em `.github/`: a PR fica aberta para o dono.

**Pronto quando**
- [ ] O script lê os seis tipos de item e imprime os seis totais, iguais aos de `validar_plano.py`
- [ ] `--estrito` e `--estrito --banco` terminam com zero pendência no repositório atual, ou as pendências estão em "Achados" com a etapa dona
- [ ] O teste do script passa com os três casos novos
- [ ] Remover uma coluna em uma migração de teste faz a tarefa `banco` falhar (prova descrita na PR e desfeita)
- [ ] As duas tarefas rodam em modo estrito

**Como verificar**
`supabase db reset && npm run verificar:contrato -- --estrito --banco` imprime os seis totais, nenhuma linha `PENDENTE` e sai com código 0. `npm run test -- scripts/verificar-contrato.test.mjs` termina verde.

**Não fazer**
- Não editar o contrato para zerar pendência.
- Não criar tabela, tela ou função que falte: isso volta para a etapa dona.
- Não mesclar a PR.

### E477 — Revisar a segurança: políticas, funções, links públicos, webhooks e segredos no pacote do front
- **Fase:** F27 · **Tipo:** teste
- **Depende de:** E197, E204, E205, E206, E221, E222, E253, E264, E286, E287, E288, E289, E466, E475
- **Contrato:** `plano/contrato/permissoes.md` (regras gerais e grupos G01 a G26); `plano/contrato/dados_00_convencoes.md` (seções 5, 6 e 10); `plano/contrato/integracoes.md` (seções 1, 4 e 6); visão `vw_processo_publico` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/tests/seguranca_politicas.test.sql`, `supabase/tests/seguranca_funcoes.test.sql`, `supabase/functions/tests/seguranca_publico.test.ts`, `supabase/functions/tests/seguranca_webhooks.test.ts`, `supabase/functions/tests/seguranca_cors.test.ts`, `scripts/conferir-csp.mjs`, `docs/operacao/revisao_de_seguranca.md`

**O que fazer**
1. Políticas (`seguranca_politicas.test.sql`): toda tabela de `public` tem RLS ligada; nenhuma política e nenhum `GRANT` para `anon`; toda tabela com `tenant_id` tem a política restritiva `tenant_isolation_<tabela>`; as tabelas do grupo G13 têm zero política; só `visao_salva`, `preferencia_usuario` e `etiqueta_vinculo` têm política de `DELETE`; `fornecedor_dado_bancario` não devolve linha a comprador, assistente e leitor.
2. Funções `SECURITY DEFINER` (`seguranca_funcoes.test.sql`): todas têm `search_path` fixo; nenhuma tem `EXECUTE` para `anon` ou `public`; as que gravam recusam chamada sem sessão e chamada de papel errado; as visões têm `security_invoker = true`, menos `vw_fonte_saude` e `vw_ncm_atributos`, que têm dono e só mostram o que o contrato lista; `vw_processo_publico` não tem coluna de preço, custo, margem nem dado bancário.
3. Links públicos (`seguranca_publico.test.ts`), para `cotacao-publica`, `pedido-publico`, `processo-publico` e `despesa-publica`: token inventado, vencido, revogado e de outro tipo recebem a mesma resposta; o banco guarda só o hash; o token de um link não lê o recurso de outro; `processo-publico` só devolve anexo com `compartilhavel = true`; os links de processo e de despesa respondem como token inválido enquanto as chaves `link_publico_processo_ativo` e `link_publico_despesa_ativo` de `configuracao_sistema` (E288) estiverem em `false` (decisão D-08); erro nunca traz pilha de execução nem nome de tabela.
4. Webhooks (`seguranca_webhooks.test.ts`), para `webhook-logcomex`, `webhook-rastreio`, `webhook-portal-unico` e `eventos-inbox`: sem assinatura devolve 401; assinatura errada devolve 401; em `eventos-inbox`, `x-timestamp` fora da janela de 5 minutos é recusado; entrega repetida devolve 200 sem gravar de novo; sem o segredo configurado a função recusa tudo.
5. CORS (`seguranca_cors.test.ts`): origem fora de `ALLOWED_ORIGINS` não recebe cabeçalho de permissão; nunca `*`; `OPTIONS` responde certo; sem a variável, só `localhost` é aceito.
6. CSP (`scripts/conferir-csp.mjs`): lê `vercel.json` e confere que existe `Content-Security-Policy` sem `unsafe-eval`, com `frame-ancestors 'none'`, e que `connect-src` lista só o Supabase do projeto e os serviços do contrato. Enquanto o arquivo não existir, o script avisa e sai com código 0; a E490 precisa fazê-lo passar.
7. Pacote do front e histórico: rode a tarefa `chave-no-pacote` da E475 e confira à mão que `dist/` só traz variáveis `VITE_`; depois procure em todos os commits por padrão de chave e de token (texto `service_role`, chaves com prefixo de provedor, três blocos em base64 separados por ponto, `DADOS_BANCARIOS_CHAVE` ou `LINK_PUBLICO_PEPPER` seguidos de valor). Achado é incidente: avise o dono e não reescreva histórico.
8. Dado sensível: `conta` cifrada no banco (o `CHECK` da E075 recusa texto em claro) e a chave só no cofre, fora de `supabase secrets`, de `.env` e das funções de borda; `cifrar_conta` e `decifrar_conta` sem `EXECUTE` para `authenticated` e `service_role`; `audit_logs` sem a coluna; `integracao_chamada_log.url_sem_segredo` sem chave em endereço; nenhum log com corpo de dado bancário.
9. Rode de novo os assessores do Supabase (E206) e a auditoria de RLS (`npm run auditoria:rls`, E197).
10. Escreva `docs/operacao/revisao_de_seguranca.md`: uma linha por item revisado, com resultado, evidência (arquivo de teste ou consulta), data e o que ficou pendente.

**Detalhes que não podem faltar**
- Lista de itens da revisão, todos com linha no documento: políticas; funções `SECURITY DEFINER`; links públicos; webhooks; CORS; CSP; ausência de chave de serviço no pacote do front; Storage (buckets privados e políticas da E204); exportação desligada; dado bancário; logs.
- Pagamento ao exterior: `alcada_pagamento_usd` é 0 em toda empresa (decisão D-14), nenhum papel muda `status` de `pagamento_exterior` por `update`, e a segunda aprovação é recusada a quem deu a primeira e a quem não é diretor.
- Exportação: `exportar-relatorio` devolve 403 sem exceção vigente e nenhuma tela mostra botão de exportar sem ela.
- A forma de assinatura do webhook da Logcomex é NÃO VERIFICADA: o item fica no documento como "a conferir na contratação".
- Achado pequeno e dentro do contrato é corrigido nesta PR, com teste. Achado que muda política, função ou infraestrutura vira PR própria, aberta para o dono.
- Achado de segredo exposto não é descrito com o valor: só o lugar e o tipo.

**Pronto quando**
- [ ] Os cinco arquivos de teste passam
- [ ] O documento tem uma linha para cada um dos onze itens da lista
- [ ] Nenhuma tabela de `public` está sem RLS e nenhuma tem acesso para `anon`
- [ ] Nenhum achado crítico está aberto, ou cada um tem PR aberta para o dono
- [ ] O histórico do repositório foi conferido e o resultado está no documento
- [ ] Os assessores do Supabase não apontam aviso de segurança

**Como verificar**
`supabase db reset && npm run teste:banco` mostra os dois arquivos `seguranca_*.test.sql` verdes. `deno test supabase/functions/tests --filter seguranca` termina verde. Consulta: `select count(*) from pg_tables t where schemaname = 'public' and not rowsecurity;` devolve 0. `select count(*) from pg_policies where 'anon' = any(roles);` devolve 0.

**Não fazer**
- Não testar contra produção nem com dado real.
- Não afrouxar política ou tirar trava para um teste passar.
- Não criar proteção nova de limite de taxa e de tamanho de corpo aqui: isso é a E494; aqui só se revisa o que existe.

## Anotações de quem escreveu a fase

Pontos ainda sem resposta no contrato. O executor relata na PR o que encontrar.

- E469 a E473: a estrutura de pastas de `plano/00_VISAO_E_ARQUITETURA.md` (seção 6) não prevê `e2e/` nem `supabase/seeds/e2e/`.
- E474: o contrato não fixa limites numéricos de acessibilidade e de desempenho; os desta fase ficam em `e2e/limites.ts` e o dono pode mudá-los.
