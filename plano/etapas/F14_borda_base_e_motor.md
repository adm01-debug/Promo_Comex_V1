# F14 — Funções de borda: base comum e motor de cálculo

Objetivo: criar a base que toda função de borda do Comex usa, copiada módulo por módulo de `Promo_Supply_V2:supabase/functions/_shared`, o agendamento das rotinas e o motor de custo de importação, com os casos de referência do contrato conferidos centavo a centavo. Antes de começar, precisam estar prontas a F00 (Deno configurado na E009), a F01 (kit instalado na E020, observabilidade da E028, cofre da E029), a F06 (tabelas de fonte) e a F13 (banco fechado e parâmetros fiscais carregados). No fim da fase existem: `supabase/functions/_shared/` completo, a função `saude`, as rotinas agendadas, o pacote `packages/motor-custo` consumido pelo front e pelo Deno, e as funções `calcular-custo` e `comparar-cenarios`. Para conferir a fase inteira: `deno test supabase/functions` verde, `npm run test -- packages/motor-custo` verde com os casos A a H, `npm run teste:banco` verde com o teste do agendamento, e `npm run verificar` sem erro.

Contrato desta fase: `plano/contrato/integracoes.md` (seções 1, 2.1, 3 e 6), `plano/contrato/motor_de_custo.md`, `plano/contrato/dados_01_base_e_transversais.md` (tabelas de observabilidade e `integracao_chamada_log`), `plano/contrato/dados_04_inteligencia.md` (tabelas de fonte), `plano/contrato/dados_09_financeiro_custos.md` (simulações) e, como molde, `pesquisa/08_padroes_do_ecossistema.md`, seções 1.5 e 9.

**Regras comuns da base de borda (E221 a E227)**
- Cada módulo é copiado do arquivo de mesmo nome em `Promo_Supply_V2:supabase/functions/_shared/`, na versão do dia da execução, mantendo os nomes das funções exportadas. Se o molde tiver teste do módulo, copie junto.
- Onde o módulo copiado ler variável de ambiente que não está na seção 6 de `plano/contrato/integracoes.md`, acrescente a variável a `.env.example` e à lista da seção 6, como manda o `plano/README.md`, e diga isso na PR.
- A pasta `supabase/functions/_shared/promo-tarefas/` é do kit e não é editada. `node scripts/check-promo-tarefas.mjs` precisa continuar saindo com código 0.
- Versões de `supabase-js` e de `zod` no Deno são as que o molde usa no dia.
- Esqueleto de toda função, nesta ordem: `Deno.serve` → CORS por lista → `OPTIONS` → log com identificador de requisição → limite de taxa → autenticação → validação com zod → trabalho → resposta com cabeçalhos de segurança.
- Nenhum segredo em código, log, teste ou resposta: só `Deno.env.get`.

### E221 — Criar a estrutura de supabase/functions e o _shared de CORS, cabeçalhos de segurança e resposta padrão
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E005, E009, E012, E020
- **Contrato:** seção 1 de `plano/contrato/integracoes.md`; variável `ALLOWED_ORIGINS` (seção 6); molde em `pesquisa/08_padroes_do_ecossistema.md`, seção 1.5
- **Arquivos:** `supabase/functions/_shared/allowed_origins.ts`, `supabase/functions/_shared/security.ts`, `supabase/functions/_shared/http.ts`, `supabase/functions/_shared/README.md`, `supabase/functions/_shared/allowed_origins.test.ts`, `supabase/functions/_shared/security.test.ts`, `supabase/config.toml`

**O que fazer**
1. Confira a estrutura: `supabase/functions/_shared/` (já com `promo-tarefas/`, da E020), `supabase/functions/tests/` e o `deno.json` criado na E009.
2. Copie `Promo_Supply_V2:supabase/functions/_shared/allowed_origins.ts`: a lista de origens vem de `ALLOWED_ORIGINS`, separada por vírgula.
3. Copie de `Promo_Supply_V2:supabase/functions/_shared/security.ts` a função `buildCorsHeaders(req)` e o que ela usa. As funções de autenticação do mesmo arquivo entram na E222.
4. Copie de `Promo_Supply_V2:supabase/functions/_shared/http.ts` a função `securityHeaders`. O resto do arquivo entra na E224.
5. Copie `buildResponseHeaders` do módulo do molde que a exporta (veja o `import` em `Promo_Supply_V2:supabase/functions/cotacao-followup-request/index.ts`).
6. Se o molde não tiver auxiliar de resposta de sucesso, crie em `http.ts` a função `jsonResponse(req, corpo, status, requestId)`, que junta CORS, cabeçalhos de segurança, `Content-Type: application/json; charset=utf-8` e `x-request-id`.
7. Escreva `supabase/functions/_shared/README.md` com o esqueleto de função (a ordem das "Regras comuns" do início deste arquivo), em um bloco de código copiado do exemplo do molde e adaptado.
8. Em `supabase/config.toml`, deixe um comentário no bloco de funções: o padrão é `verify_jwt = true`; cada exceção é declarada com comentário dizendo como a função se autentica.

**Detalhes que não podem faltar**
- Sem `ALLOWED_ORIGINS`, só `localhost` passa. O valor `*` nunca é devolvido, em nenhum ambiente.
- Origem fora da lista não recebe `Access-Control-Allow-Origin`; a resposta leva `Vary: Origin`.
- `OPTIONS` responde antes de autenticação e de qualquer trabalho.
- Os cabeçalhos permitidos são os do molde. Confira que `x-request-id` está entre eles, porque o cliente do front manda esse cabeçalho em toda chamada.
- Os cabeçalhos de segurança vão em toda resposta, inclusive erro e `OPTIONS`.
- As telas públicas (por token) usam a mesma lista de origens; não há função com CORS aberto.
- Nenhum módulo lança erro ao ser importado sem variável de ambiente: a falta é tratada na chamada, para os testes rodarem.
- Esta etapa mexe em `supabase/config.toml` só com comentário; não declara exceção de `verify_jwt`.

**Pronto quando**
- [ ] `deno test supabase/functions/_shared` passa com os testes de origem e de cabeçalhos.
- [ ] Teste: origem da lista recebe o cabeçalho com a própria origem; origem de fora não recebe; lista vazia aceita só `localhost`.
- [ ] Teste: a resposta de `OPTIONS` não chama o trabalho da função.
- [ ] Teste: resposta de sucesso e de erro trazem os cabeçalhos de segurança do molde.
- [ ] `node scripts/check-promo-tarefas.mjs` sai com código 0.
- [ ] `supabase/functions/_shared/README.md` traz o esqueleto completo.

**Como verificar**
`deno test supabase/functions/_shared` → todos os testes `ok`. `deno lint supabase/functions && deno fmt --check supabase/functions` → sem erro. `grep -rn "Access-Control-Allow-Origin.*\*" supabase/functions/_shared --include=*.ts` → nenhuma linha fora de `promo-tarefas/`.

**Não fazer**
- Não editar nada em `supabase/functions/_shared/promo-tarefas/`.
- Não criar função de borda de negócio aqui: a primeira é `saude`, na E227.
- Não copiar `ai_gateway.ts` nem `notifications.ts`: entram na E271 e na E268.

### E222 — Criar o _shared de autenticação: usuário, papel, empresa, segredo de rotina e cliente de serviço
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E018, E019, E025, E038, E221
- **Contrato:** seção 1 de `plano/contrato/integracoes.md`; variáveis `SUPABASE_SERVICE_ROLE_KEY` e `CRON_SECRET` (seção 6); função `comex_papel_em` (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/functions/_shared/security.ts`, `supabase/functions/_shared/clients.ts`, `supabase/functions/_shared/security.auth.test.ts`

**O que fazer**
1. Complete `security.ts` copiando de `Promo_Supply_V2:supabase/functions/_shared/security.ts`: `getAuthUser`, `requireAdmin`, `verifyCronSecret`, `getTenantId` e `timingSafeEqualStr`.
2. Crie `requireRole(req, papeis)` no mesmo arquivo e no mesmo estilo de `requireAdmin`: autentica o usuário e chama a função do banco `comex_papel_em` com os papéis pedidos, pelo cliente do próprio usuário.
3. Crie `clients.ts` (se o molde tiver módulo equivalente, copie o dele) com dois construtores: o cliente do usuário, que leva o `Authorization` recebido e respeita a RLS, e o cliente de serviço, que usa `SUPABASE_SERVICE_ROLE_KEY`.
4. Faça `getTenantId` resolver a empresa por `user_tenants`, como no molde.
5. Escreva os testes com cliente Supabase simulado.

**Detalhes que não podem faltar**
- Usuário: `Authorization: Bearer <token>` ausente ou inválido dá erro 401.
- Papel: usuário sem nenhum dos papéis pedidos dá erro 403. Os valores de papel são os do enum `app_role`, importados das constantes geradas na E038; não redigite a lista.
- Empresa: o cabeçalho `x-tenant-id` não é lido (foi abolido no molde). A empresa sai sempre do vínculo do usuário.
- Segredo de rotina: `verifyCronSecret` compara o cabeçalho `x-cron-secret` com `CRON_SECRET` por `timingSafeEqualStr`. Sem `CRON_SECRET` configurado, a função recusa todas as chamadas e registra o erro sem imprimir valor.
- Cliente de serviço: só é criado depois que a autenticação da função passou (usuário com papel, segredo de rotina, assinatura de webhook ou token de link público). Nunca é devolvido em resposta nem escrito em log.
- A URL do projeto e a chave anônima usadas pelo cliente do usuário são as variáveis que a plataforma injeta em toda função de borda. Elas não estão na seção 6 do contrato: registre na PR e siga a regra das "Regras comuns" sobre variável faltante.
- `verifyCronSecret` e toda comparação de segredo tratam variável vazia como ausente: segredo vazio contra cabeçalho vazio nunca passa.
- As mensagens de erro não dizem se o usuário existe nem qual papel faltou.
- Autenticação por assinatura de webhook e por token de link público não são desta etapa: nascem com os webhooks (E253, E264) e com os links públicos (E286 a E288).

**Pronto quando**
- [ ] Teste: sem token e com token inválido, a resposta é 401 no contrato de erro.
- [ ] Teste: `requireRole` passa para papel da lista e devolve 403 para papel fora dela.
- [ ] Teste: `verifyCronSecret` aceita o segredo certo, recusa o errado e recusa tudo quando a variável falta.
- [ ] Teste: `getTenantId` ignora o cabeçalho `x-tenant-id`.
- [ ] Nenhum arquivo de `supabase/functions` contém valor de chave: só `Deno.env.get`.

**Como verificar**
`deno test supabase/functions/_shared` → os testes de autenticação `ok`. `grep -rnE "eyJ[A-Za-z0-9_-]{20,}" supabase/functions` → nenhuma linha.

**Não fazer**
- Não criar tabela nem função de banco para autenticar: usa o que a F01 criou.
- Não aceitar papel, empresa ou usuário vindos do corpo da requisição.
- Não usar o cliente de serviço para atender leitura que o usuário poderia fazer com a própria sessão.

### E223 — Criar o _shared de log estruturado, identificador de requisição e registro em integracao_chamada_log
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E039, E092, E221, E222
- **Contrato:** tabela `integracao_chamada_log` (`plano/contrato/dados_01_base_e_transversais.md`); seção 1 de `plano/contrato/integracoes.md`; variável `SENTRY_DSN_EDGE` (seção 6); seção 10 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/functions/_shared/logger.ts`, `supabase/functions/_shared/logLevel.ts`, `supabase/functions/_shared/request_id.ts`, `supabase/functions/_shared/telemetry.ts`, `supabase/functions/_shared/integracao_log.ts`, `supabase/functions/_shared/logger.test.ts`, `supabase/functions/_shared/integracao_log.test.ts`

**O que fazer**
1. Copie do molde `logger.ts` (classe `EdgeLogger`, uma linha JSON por registro), `logLevel.ts`, `request_id.ts` e `telemetry.ts`.
2. Em `request_id.ts`, garanta a regra: usa o `x-request-id` recebido se for um UUID válido; senão gera um novo. O identificador volta no cabeçalho `x-request-id` da resposta e no campo `requestId` do erro.
3. Crie `integracao_log.ts` com `registrarChamada(dados)`, que grava uma linha em `integracao_chamada_log` pelo cliente de serviço.
4. Crie no mesmo arquivo `urlSemSegredo(url)`, usada para preencher `url_sem_segredo`.
5. Acrescente ao `EdgeLogger` a máscara de campos sensíveis, se o molde não tiver.
6. Ligue `telemetry.ts` a `SENTRY_DSN_EDGE`: sem a variável, não faz nada.
7. Escreva os testes.

**Detalhes que não podem faltar**
- Colunas gravadas por `registrarChamada`: `destino` (código da fonte ou do sistema), `operacao`, `metodo`, `url_sem_segredo`, `status_http`, `duracao_ms`, `tentativa`, `erro`, `correlacao_id`, `execucao_id`, `ocorrido_em`.
- `correlacao_id` é o identificador da requisição; `execucao_id` é preenchido quando a chamada acontece dentro de uma execução de fonte (E226).
- `urlSemSegredo` remove usuário e senha da URL e troca por `***` o valor de todo parâmetro de consulta cujo nome contenha `key`, `token`, `secret`, `senha`, `password`, `signature`, `sig`, `auth` ou `code`.
- `erro` guarda mensagem curta, de até 500 caracteres, sem corpo de resposta.
- O log nunca grava: cabeçalhos `authorization`, `apikey`, `cookie`, `x-cron-secret` e de assinatura; corpo de requisição com dado bancário. Chaves mascaradas em qualquer objeto logado: `conta`, `swift`, `beneficiario`, `token`, `senha`, `secret`.
- Falha ao gravar em `integracao_chamada_log` não derruba a função: o erro é capturado, vai para o console e a função segue.
- `integracao_chamada_log` é tabela de infraestrutura, sem política: só o cliente de serviço grava.
- O nível de log vem da variável que o molde usa em `logLevel.ts`; se ela não estiver na seção 6 do contrato, siga a regra das "Regras comuns".

**Pronto quando**
- [ ] Teste: `x-request-id` válido é reaproveitado; inválido ou ausente gera UUID novo.
- [ ] Teste: `urlSemSegredo('https://u:p@exemplo.test/x?api_key=abc&ncm=42029200')` devolve a URL sem `u:p` e com `api_key=***`, mantendo `ncm`.
- [ ] Teste: objeto com `authorization` e `conta` sai mascarado no log.
- [ ] Teste: erro do cliente ao gravar o log não propaga exceção.
- [ ] Teste: `registrarChamada` grava as onze colunas com os nomes do contrato.

**Como verificar**
`deno test supabase/functions/_shared` → testes de log `ok`. Com o banco local no ar e uma chamada de teste a `registrarChamada`:
```sql
SELECT destino, operacao, metodo, url_sem_segredo, status_http, tentativa
  FROM integracao_chamada_log ORDER BY ocorrido_em DESC LIMIT 1;   -- a linha do teste, sem segredo na URL
```

**Não fazer**
- Não gravar corpo de requisição nem de resposta em `integracao_chamada_log`.
- Não criar tabela de log nova.
- Não fazer chamada externa aqui: quem chama é o módulo de HTTP da E224.

### E224 — Criar o _shared de HTTP: tempo limite, novas tentativas, disjuntor e limite de taxa
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E028, E221, E223
- **Contrato:** seção 1 de `plano/contrato/integracoes.md` ("toda chamada de saída passa pelo `_shared/http`"); tabela `integracao_chamada_log`; função do molde `check_rate_limit` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1)
- **Arquivos:** `supabase/functions/_shared/http.ts`, `supabase/functions/_shared/retry.ts`, `supabase/functions/_shared/circuit_breaker.ts`, `supabase/functions/_shared/rate_limit.ts`, `supabase/functions/_shared/http.test.ts`, `supabase/functions/_shared/rate_limit.test.ts`

**O que fazer**
1. Copie do molde: `fetchWithTimeout` (em `http.ts`), `retry.ts`, `circuit_breaker.ts` e `rate_limit.ts`.
2. Crie em `http.ts` a função `fetchExterno(opcoes)`, que junta os três: tempo limite, novas tentativas com espera crescente e disjuntor por destino.
3. Faça `fetchExterno` chamar `registrarChamada` (E223) uma vez por tentativa.
4. Ligue `rate_limit.ts` à função do banco `check_rate_limit`, copiada do molde na F01, para o limite de taxa de entrada.
5. Escreva os testes trocando `fetch` por uma função simulada que devolve a sequência de respostas de cada caso.

**Detalhes que não podem faltar**
- Opções de `fetchExterno`: `destino`, `operacao`, `url`, `init`, `timeoutMs` (padrão 30000), `tentativas` (padrão 3: a primeira mais duas novas), `idempotente`, `intervaloMinimoMs`, `execucaoId`, `correlacaoId`.
- Nova tentativa só em: erro de rede, tempo esgotado e respostas 408, 429 e 5xx. Outras respostas 4xx voltam na hora.
- `GET` e `HEAD` são repetidos por padrão. Os outros métodos só são repetidos se quem chama passar `idempotente: true`.
- A espera cresce a cada tentativa, com variação aleatória; se a resposta trouxer `Retry-After`, vale ele, até o teto de 60 segundos.
- Disjuntor por `destino`: abre depois de 5 falhas seguidas e fica aberto 30 segundos (valores do molde, `pesquisa/08_padroes_do_ecossistema.md`, seção 9.7). Aberto, devolve erro de fonte indisponível sem chamar. O estado fica na memória da instância: é proteção de melhor esforço.
- `intervaloMinimoMs` espaça chamadas ao mesmo destino para fonte com limite baixo. Os limites de cada fonte estão em `pesquisa/07_fontes_gratuitas_e_apis.md` e são passados pelo conector, não fixados aqui.
- Redirecionamento para outro domínio não leva o cabeçalho de autenticação.
- Limite de taxa de entrada: a chave é o usuário autenticado; em função pública, o `id` do link já validado (nunca o token); em `GET` público sem token, o endereço de origem. Estourado, a resposta é 429 com `Retry-After`, no contrato de erro.
- Nenhuma função de borda chama `fetch` direto para serviço externo: só `fetchExterno`. As chamadas do kit, dentro de `_shared/promo-tarefas/`, ficam como estão.

**Pronto quando**
- [ ] Teste: resposta que demora mais que `timeoutMs` é abortada e conta como tentativa.
- [ ] Teste: sequência 500, 500, 200 termina em sucesso com três linhas de log, `tentativa` 1, 2 e 3.
- [ ] Teste: resposta 404 não é repetida; `POST` sem `idempotente` não é repetido depois de 500.
- [ ] Teste: depois de 5 falhas seguidas, a sexta chamada não chega a `fetch`.
- [ ] Teste: `Retry-After: 2` é respeitado.
- [ ] Teste: limite de taxa estourado devolve 429 com `Retry-After`.

**Como verificar**
`deno test supabase/functions/_shared` → testes de HTTP e de limite de taxa `ok`. `grep -rn "fetch(" supabase/functions --include=*.ts | grep -v "_shared/http.ts" | grep -v "promo-tarefas" | grep -v ".test.ts"` → nenhuma linha.

**Não fazer**
- Não guardar estado do disjuntor em tabela.
- Não repetir chamada que grava em serviço externo sem `idempotente: true`.
- Não escrever endereço de API de fonte neste módulo: cada conector traz o seu, da pesquisa.

### E225 — Criar o _shared de validação com zod, contrato único de erro e idempotência de entrada
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E028, E221, E223
- **Contrato:** seção 1 de `plano/contrato/integracoes.md` (erro em formato único, validação 422, entrada idempotente); tabela `webhook_events` (`plano/contrato/dados_01_base_e_transversais.md`); padrões de erro de função em `plano/contrato/dados_11_visoes_e_funcoes.md`
- **Arquivos:** `supabase/functions/_shared/validation.ts`, `supabase/functions/_shared/contrato_erro.ts`, `supabase/functions/_shared/contrato_versao.ts`, `supabase/functions/_shared/contracts.ts`, `supabase/functions/_shared/idempotency.ts`, `supabase/functions/_shared/validation.test.ts`, `supabase/functions/_shared/idempotency.test.ts`

**O que fazer**
1. Copie do molde `validation.ts` (`validateBody`, `errorResponse`, `validateMethod`), `contrato_erro.ts`, `contrato_versao.ts` e `contracts.ts`.
2. Confira o formato do erro: `{ code, message, fields?, requestId }`, com o status HTTP certo. O molde tem ainda o campo `contract`: mantenha, porque em convenção técnica vale o molde, e relate na PR.
3. Acrescente em `contrato_erro.ts` a tradução de erro do banco para resposta HTTP (lista abaixo).
4. Copie do molde `idempotency.ts` (`withIdempotency`, sobre a tabela `webhook_events`).
5. Escreva em `supabase/functions/_shared/README.md` a tabela de códigos de erro e a regra de `schema.ts` por função.
6. Escreva os testes.

**Detalhes que não podem faltar**
- Validação recusada é sempre 422, com `fields` no formato `{ "<campo>": ["<mensagem em português>"] }`.
- Códigos e status, usando os que o molde já tiver e acrescentando os que faltarem: `nao_autenticado` 401; `sem_permissao` 403; `nao_encontrado` 404; `metodo_nao_permitido` 405; `conflito` 409; `validacao` 422; `limite_de_taxa` 429; `erro_interno` 500; `fonte_indisponivel` 502; `nao_configurado` 503.
- Erro do banco: `42501` vira 403; `22023` vira 422; `23505` vira 409; erro com código próprio das funções (série `CX`, que vem em `DETAIL`, campo `details` do cliente Supabase, e não no `SQLSTATE`) vira 422, mantendo o código em `code` e a mensagem em português, com duas exceções: `CX000`, `CX022`, `CX082` e `CX121` (falta de papel) viram 403, e `CX021` (cartão movido por outra pessoa) vira 409; qualquer outro vira 500 sem expor SQL, nome de tabela ou pilha.
- Toda resposta leva o cabeçalho `X-Contract-Version`, como no molde.
- `schema.ts` de cada função exporta o esquema zod de entrada e o de saída. O teste da função valida a resposta com o esquema de saída.
- `withIdempotency`: a primeira chamada com uma chave roda o trabalho e guarda `status` e `response_payload` em `webhook_events`; a repetição com a mesma `source` e a mesma chave devolve a resposta guardada, sem rodar o trabalho; chamada concorrente com a mesma chave recebe 409. Trabalho que falha grava a situação de erro e `error_message`, e a próxima chamada com a mesma chave roda de novo: só resultado de sucesso é repetido da memória. Registro que ficou "em processamento" por mais de 5 minutos (função que caiu no meio) pode ser retomado. Confira os nomes de situação no molde e, se ele não fizer isso, acrescente e relate na PR.
- A chave de idempotência vem do cabeçalho que o molde usa; em webhook, do identificador do evento da origem.
- `webhook_events.request_headers` é gravado sem `authorization`, `cookie`, `x-cron-secret` e cabeçalhos de assinatura.
- Mensagens ao usuário em português; nenhum texto de erro traz valor de variável de ambiente.

**Pronto quando**
- [ ] Teste: corpo inválido devolve 422 com `code`, `message`, `fields` e `requestId`.
- [ ] Teste: método não aceito devolve 405.
- [ ] Teste: erro com `CX001` em `details` vira 422 com o mesmo código; `CX000` e `42501` viram 403; erro desconhecido vira 500 sem detalhe interno.
- [ ] Teste: duas chamadas com a mesma chave executam o trabalho uma vez e devolvem a mesma resposta.
- [ ] Teste: trabalho que falhou roda de novo na segunda chamada com a mesma chave; registro em processamento há mais de 5 minutos é retomado.
- [ ] Teste: `request_headers` gravado não tem `authorization`.
- [ ] `supabase/functions/_shared/README.md` traz a tabela de códigos.

**Como verificar**
`deno test supabase/functions/_shared` → testes de validação e de idempotência `ok`. Depois do teste de idempotência com o banco local:
```sql
SELECT source, idempotency_key, status FROM webhook_events ORDER BY created_at DESC LIMIT 1;  -- uma linha, não duas
```

**Não fazer**
- Não criar formato de erro por função: todas usam o mesmo.
- Não devolver mensagem do Postgres ao cliente, salvo a das funções com código próprio.
- Não usar zod do front (versão 4) no Deno: a versão é a do molde.

### E226 — Criar o executor de fonte: abre a execução, grava o bruto, conta, mede consumo e respeita o teto de gasto
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E018, E028, E033, E039, E091–E094, E222–E225
- **Contrato:** seção 1 de `plano/contrato/integracoes.md` ("conector de fonte usa o executor comum"); tabelas `fonte_dados`, `fonte_execucao`, `fonte_item_bruto`, `fonte_consumo` (`plano/contrato/dados_04_inteligencia.md`); tabela `cron_heartbeats`
- **Arquivos:** `supabase/functions/_shared/fonte.ts`, `supabase/functions/_shared/cronHealth.ts`, `supabase/functions/_shared/fonte.test.ts`

**O que fazer**
1. Copie do molde `cronHealth.ts` (`recordCronHeartbeat`, que chama a função do banco `upsert_cron_heartbeat`).
2. Crie `fonte.ts` com o contrato comum de conector e a função `executarFonte` (bloco abaixo).
3. Implemente as conferências de antes da execução: fonte cadastrada, ligada, configurada e dentro do teto.
4. Implemente a abertura da execução, a gravação do bruto com contagem, o registro de consumo e o fechamento.
5. Escreva `fonte.test.ts` com cliente Supabase simulado e um conector de mentira.
6. Documente o contrato em `supabase/functions/_shared/README.md`, com um conector de exemplo de dez linhas.

```ts
export interface ItemBruto {
  tipo_item: string; id_externo?: string; payload: unknown;   // item que vai para a camada prata: { original, mapeado }
  hash_conteudo?: string;      // sem ele, sha256 do payload canônico
  ja_processado?: boolean;     // verdadeiro grava processado_em = now()
}
export interface ContextoFonte {
  fonte: { id: string; codigo: string; configuracao: Record<string, unknown> };
  execucaoId: string; correlacaoId: string; parametros: Record<string, unknown>;
  http(operacao: string, url: string, init?: RequestInit): Promise<Response>;
  gravarBruto(itens: ItemBruto[]): Promise<{ novos: number; atualizados: number; duplicados: number }>;
  contar(parcial: { lidos?: number; novos?: number; atualizados?: number; duplicados?: number; comErro?: number }): void;
  registrarConsumo(c: { operacao: string; descricao?: string; creditos?: number; custoUsd?: number; resultados?: number }): Promise<void>;
  tetoAtingido(): Promise<boolean>;
}
export type Conector = (ctx: ContextoFonte) => Promise<void>;
export function executarFonte(
  codigo: string,
  opcoes: { gatilho: "cron" | "manual" | "webhook" | "arquivo" | "evento"; parametros?: Record<string, unknown>; solicitadaPor?: string; batimento?: string },
  conector: Conector,
): Promise<{ execucaoId: string | null; situacao: string; motivo?: string; contadores: Record<string, number>; custoUsd: number }>;
```

**Detalhes que não podem faltar**
- Antes de abrir execução: `fonte_dados.codigo` inexistente é erro `nao_encontrado`; `ativa = false` devolve `situacao = 'cancelada'` com `motivo = 'fonte_desligada'`, sem gravar nada; `variavel_segredo` preenchida e variável de ambiente vazia devolve `motivo = 'nao_configurada'`, sem gravar nada. Em nenhum dos três casos a função quebra quem chamou.
- Teto: soma de `fonte_consumo.custo_usd` do mês corrente, no fuso de Brasília, maior ou igual a `fonte_dados.orcamento_mensal_usd`. Atingido antes de começar: abre e fecha a execução com `situacao = 'cancelada'` e `erro_resumo = 'teto_mensal_atingido'`, sem chamar a fonte. Atingido no meio: para de buscar, fecha com `concluida_com_avisos` e o mesmo `erro_resumo`. Fonte sem `orcamento_mensal_usd` não tem teto.
- Abertura: `INSERT` em `fonte_execucao` com `gatilho`, `parametros`, `solicitada_por`, `situacao = 'em_andamento'`. O `correlacao_id` da execução é o identificador da requisição.
- Execução de `gatilho = 'cron'` ou `'manual'` não começa se houver outra `em_andamento` da mesma fonte iniciada há menos de 30 minutos: devolve `motivo = 'ja_em_andamento'`.
- `gravarBruto`: `hash_conteudo` é o SHA-256 do JSON canônico do `payload` (chaves em ordem alfabética), salvo quando o item já traz `hash_conteudo`: os itens de embarque trazem o sha256 só de `mapeado` (E255). Item com `ja_processado` nasce com `processado_em = now()`, fora da fila de `processar_itens_brutos`. `INSERT` em `fonte_item_bruto` com `ON CONFLICT (fonte_id, tipo_item, hash_conteudo) DO NOTHING`. Linha inserida conta como novo; se já existia linha com o mesmo `id_externo` e outro hash, conta como atualizado; conflito conta como duplicado. Lotes de até 500 linhas.
- Empresa da gravação: em chamada de usuário, a empresa dele (`getTenantId`); em rotina e em aviso recebido, a do parâmetro `empresa_padrao_rotinas` de `configuracao_sistema`. O executor informa `tenant_id` ao inserir em `fonte_execucao` e `fonte_consumo`, e grava em `fonte_item_bruto.organization_id` o grupo dessa empresa. Parâmetro vazio: erro `nao_configurado`, sem abrir execução.
- `ctx.http` é `fetchExterno` (E224) já com `destino = codigo`, `execucaoId` e `correlacaoId`: toda chamada da fonte fica em `integracao_chamada_log` ligada à execução.
- `registrarConsumo` grava `fonte_consumo`. Sem `custoUsd` informado e com `fonte_dados.custo_por_consulta_usd` preenchido, o custo é esse valor vezes `resultados` (ou vezes 1).
- Fechamento, sempre, inclusive em erro: `concluida_em`, `situacao` (`concluida`; `concluida_com_avisos` se houve item com erro ou parada por teto; `falhou` se o conector lançou exceção, com `erro_resumo` curto e sem segredo), os cinco contadores, `creditos_consumidos`, `custo_usd`. `fonte_dados.ultima_execucao_em` e `ultima_situacao` são atualizadas pelo gatilho da E092: não grave de novo.
- Com `opcoes.batimento` preenchido, grava o batimento da rotina por `recordCronHeartbeat` no fim, com sucesso ou erro.
- Rodar duas vezes com a mesma resposta da fonte não cria linha nova em `fonte_item_bruto`.

**Pronto quando**
- [ ] Teste: fonte desligada e fonte sem segredo não abrem execução e não chamam o conector.
- [ ] Teste: teto atingido antes fecha a execução como `cancelada` com `teto_mensal_atingido`.
- [ ] Teste: 3 itens, sendo 1 repetido, dão `itens_lidos = 3`, `itens_novos = 2`, `itens_duplicados = 1`.
- [ ] Teste: exceção no conector fecha a execução como `falhou` e não deixa nada `em_andamento`.
- [ ] Teste: `registrarConsumo` grava `fonte_consumo` com `execucao_id`.
- [ ] Teste: execução de rotina grava `tenant_id` da empresa de `empresa_padrao_rotinas` e o grupo dela em `organization_id`.
- [ ] Teste: a segunda execução igual não grava item novo.
- [ ] O `README.md` do `_shared` traz o contrato e o exemplo.

**Como verificar**
`deno test supabase/functions/_shared` → `fonte.test.ts` `ok`. Com o banco local e uma fonte de teste:
```sql
SELECT situacao, itens_lidos, itens_novos, itens_duplicados, itens_com_erro, erro_resumo
  FROM fonte_execucao ORDER BY iniciada_em DESC LIMIT 2;
SELECT count(*) FROM fonte_execucao WHERE situacao = 'em_andamento';   -- 0
```

**Não fazer**
- Não criar nenhum conector aqui: são da F15 e da F16.
- Não processar o bruto para a camada prata: isso é da função do banco `processar_itens_brutos` (E186) e da rotina da E266.
- Não contornar o teto por parâmetro: só o administrador muda `orcamento_mensal_usd`.

### E227 — Criar a função saude e a verificação das variáveis de ambiente
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E012, E028, E196, E222–E226
- **Contrato:** função de borda `saude` (`plano/contrato/integracoes.md`, seção 2.1); variáveis de ambiente (seção 6); tabelas `dependency_health` e `cron_heartbeats`; visão `vw_fonte_saude`
- **Arquivos:** `supabase/functions/saude/index.ts`, `supabase/functions/saude/schema.ts`, `supabase/functions/saude/index.test.ts`, `supabase/functions/_shared/ambiente.ts`, `supabase/functions/_shared/ambiente.test.ts`, `supabase/functions/_shared/versao.ts`, `supabase/config.toml`

**O que fazer**
1. Crie `_shared/ambiente.ts` com a lista das variáveis de servidor da seção 6 de `plano/contrato/integracoes.md`: nome, grupo e se é obrigatória. Ficam fora `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`, que moram no cofre do banco e nenhuma função de borda enxerga, e o modelo `PROMO_EVENTOS_<DESTINO>`, que é um padrão de nome. Exporte `verificarAmbiente()`, que devolve `{ nome, obrigatoria, configurada }` de cada uma.
2. Crie `_shared/versao.ts` com a constante da versão do sistema, igual ao `version` do `package.json` da raiz, e um teste que compara os dois.
3. Crie a função `saude` no molde da função `dependency-health` do Supply: `GET` público e `POST` restrito.
4. `GET`: confere o banco com uma consulta mínima e devolve só `{ ok, versao }`.
5. `POST`: exige papel administrador (`requireAdmin`) e devolve o detalhe: banco, variáveis, rotinas e fontes.
6. No `POST`, grave o retrato em `dependency_health` pelo cliente de serviço.
7. Declare em `supabase/config.toml` o bloco da função com `verify_jwt = false` e o comentário: "GET público devolve só ok e versão; POST confere o token e o papel administrador dentro da função".
8. Escreva os testes da função e o teste que confronta `ambiente.ts` com `.env.example`.

**Detalhes que não podem faltar**
- Entrada: nenhuma no `GET`; corpo vazio no `POST`. Saída do `POST`: `{ ok, versao, banco: { ok, latencia_ms }, variaveis: [{ nome, obrigatoria, configurada }], rotinas: [{ nome, ultima_execucao_em, situacao, erros }], fontes: [...], requestId }`.
- `variaveis` nunca traz valor, tamanho ou trecho da variável: só verdadeiro ou falso.
- `ok` é falso quando o banco não responde ou quando falta variável obrigatória da lista de `ambiente.ts`. As duas chaves do cofre não entram na conta: a função não as lê e diria "faltando" para sempre. Variável opcional faltando não derruba o `ok`: a fonte correspondente aparece como não configurada.
- `rotinas` vem de `cron_heartbeats` (`job_name`, `last_run_at`, `last_status`, `error_count`), lido pelo cliente de serviço. `fontes` vem de `vw_fonte_saude`.
- `GET` tem limite de taxa por endereço de origem e não toca nenhuma tabela de negócio.
- Erros: `POST` sem token, 401; sem papel administrador, 403; banco fora, o `GET` devolve 503 com `ok = false`.
- A função não grava em `integracao_chamada_log` nem chama serviço externo: ela só olha para dentro.
- A lista de `ambiente.ts` e o arquivo `.env.example` têm os mesmos nomes de variável de servidor, menos as duas do cofre; o teste falha se um tiver nome que o outro não tem.
- A tela `/config/integracoes` (E461) lê o `POST` desta função para o componente `ListaVariaveisDeAmbiente`.

**Pronto quando**
- [ ] `GET` devolve 200 com só duas chaves, `ok` e `versao`.
- [ ] `POST` sem token devolve 401; com usuário `buyer`, 403; com `admin`, 200 com as quatro seções.
- [ ] Nenhum valor de variável aparece na resposta nem no log (o teste procura um valor conhecido de teste).
- [ ] Depois do `POST`, `dependency_health` tem o retrato atualizado.
- [ ] O teste de `ambiente.ts` contra `.env.example` passa.
- [ ] `supabase/config.toml` tem o bloco da função com o comentário de autenticação.

**Como verificar**
`deno test supabase/functions/saude` → `ok`. Com `supabase start` e `supabase functions serve`: `curl -s http://127.0.0.1:54321/functions/v1/saude` → `{"ok":true,"versao":"..."}`; `curl -s -X POST http://127.0.0.1:54321/functions/v1/saude` → 401 no contrato de erro. Depois de um `POST` como administrador:
```sql
SELECT updated_at, payload ? 'variaveis' AS tem_variaveis FROM dependency_health;   -- uma linha, true
```

**Não fazer**
- Não devolver detalhe no `GET`.
- Não testar chamada a fonte externa aqui: a saúde de cada fonte vem das execuções registradas.
- Não criar variável de ambiente para a versão.

### E228 — Criar o agendamento: pg_cron chamando funções de borda com segredo, batimentos e vigia das rotinas
- **Fase:** F14 · **Tipo:** banco
- **Depende de:** E016, E020, E028, E029, E174, E191, E222
- **Contrato:** seção 3 de `plano/contrato/integracoes.md` (rotinas agendadas) e seção 1 (portão por `x-cron-secret`, batimento); tabelas `cron_heartbeats` e `edge_function_calls` e funções do molde `_invoke_edge_function`, `upsert_cron_heartbeat`, `cron_watchdog` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); funções `rotina_fechar_dia` e `rotina_atualizar_exposicao_cambial`
- **Arquivos:** `supabase/migrations/<carimbo>_agendamento_rotinas.sql`, `supabase/rollbacks/<carimbo>_revert_agendamento_rotinas.sql`, `supabase/tests/agendamento_rotinas.test.sql`

**O que fazer**
1. Leia como o molde agenda: a função `_invoke_edge_function` (copiada na E028) chama a função de borda por `pg_net`, lê do cofre o endereço das funções e o segredo, e registra a chamada em `edge_function_calls`.
2. Confira que ela manda o cabeçalho `x-cron-secret` com o segredo lido do cofre configurado na E029. Nenhum valor de segredo é escrito na migração.
3. Crie os 23 jobs da tabela abaixo com `cron.schedule(<nome>, <expressão>, <comando>)`. O comando de job de borda é a chamada a `_invoke_edge_function` com o nome da função; o de job de banco é `SELECT public.<rotina>()`.
4. Desative na mesma migração os 18 jobs cuja função de borda ainda não existe (`cron.alter_job` recebe o número do job, não o nome: `select cron.alter_job((select jobid from cron.job where jobname = '<nome>'), active := false);`). Ficam ativos só os cinco marcados na tabela.
5. Escreva a reversão com `cron.unschedule` de cada nome criado.
6. Escreva o teste pgTAP e o bloco `DO $prova$` que conta os jobs.

| Job | Expressão (UTC) | Alvo | Ativo ao criar |
| --- | --- | --- | --- |
| `comex-eventos-despachante` | `* * * * *` | borda `eventos-despachante` | sim |
| `comex-notificacoes-enviar` | `*/5 * * * *` | borda `notificacoes-enviar` | não |
| `comex-processar-itens-brutos` | `*/10 * * * *` | borda `processar-itens-brutos` | não |
| `comex-alertas-avaliar` | `*/30 * * * *` | borda `alertas-avaliar` | não |
| `comex-monitoramentos-rodar` | `0 * * * *` | borda `monitoramentos-rodar` | não |
| `comex-rastreio-atualizar` | `0 */2 * * *` | borda `rastreio-atualizar` | não |
| `comex-fonte-bcb-ptax-1330` | `30 16 * * 1-5` | borda `fonte-bcb-ptax` | não |
| `comex-fonte-bcb-ptax-1900` | `0 22 * * 1-5` | borda `fonte-bcb-ptax` | não |
| `comex-rotina-fechar-dia` | `0 4 * * *` | banco `rotina_fechar_dia` | sim |
| `comex-rotina-exposicao-cambial` | `30 22 * * *` | banco `rotina_atualizar_exposicao_cambial` | sim |
| `comex-rotina-limpar-infra` | `0 6 * * 0` | banco `rotina_limpar_infra` | sim |
| `comex-consolidar-inteligencia` | `0 6 * * *` | borda `consolidar-inteligencia` | não |
| `comex-resumo-diario` | `30 10 * * 1-5` | borda `resumo-diario` | não |
| `comex-fonte-siscomex-ncm` | `0 8 * * 1` | borda `fonte-siscomex-ncm` | não |
| `comex-fonte-siscomex-atributos` | `30 8 * * 1` | borda `fonte-siscomex-atributos` | não |
| `comex-fonte-anatel` | `0 9 * * 1` | borda `fonte-anatel` | não |
| `comex-fonte-defesa-comercial` | `30 9 * * 1` | borda `fonte-defesa-comercial` | não |
| `comex-fonte-sancoes` | `0 10 * * 1` | borda `fonte-sancoes` | não |
| `comex-fonte-indice-frete` | `0 12 * * 6` | borda `fonte-indice-frete` | não |
| `comex-fonte-aliquotas-ncm` | `0 8 2 * *` | borda `fonte-aliquotas-ncm` | não |
| `comex-fonte-comexstat` | `0 8 21 * *` | borda `fonte-comexstat` | não |
| `comex-fonte-feriados` | `0 8 1 * *` | borda `fonte-feriados` | não |
| `comex-cron-watchdog` | `*/15 * * * *` | banco `cron_watchdog` | sim |

**Detalhes que não podem faltar**
- As horas da seção 3 do contrato são de Brasília; as expressões acima já estão em UTC (Brasília mais 3 horas). Confira o fuso do `pg_cron` no banco (`SHOW cron.timezone`); se não for UTC, converta de novo e relate na PR.
- A frequência é a do contrato. O dia e a hora das rotinas semanais e mensais são escolha desta etapa, espaçadas para não rodarem juntas e fora da parada diária do Portal Único, entre 01:00 e 03:00 de Brasília (04:00 a 06:00 em UTC; `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.2); `fonte-comexstat` roda depois do dia 20 (contrato) e `fonte-indice-frete` no sábado (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 11).
- `eventos-despachante` é do kit e usa o segredo próprio dele (`PROMO_EVENTOS_CRON_SECRET`). Se a F01 já agendou o despachante, não crie outro job: mantenha o existente e conte-o no lugar do desta tabela.
- `cron.schedule` com nome repetido atualiza o job: a migração roda duas vezes sem duplicar.
- Cada etapa que criar uma função de rotina ativa o próprio job, em migração própria, com `cron.alter_job(..., active := true)`, achando o `jobid` pelo nome. Nenhuma etapa cria segundo job para rotina que já está nesta tabela: dois jobs para a mesma função rodariam tudo em dobro.
- O nome do batimento é o da função, sem o prefixo `comex-` (`rastreio-atualizar`, `rotina_fechar_dia`).
- Batimento: as rotinas de banco gravam o próprio batimento (a `rotina_fechar_dia` já grava, pelo contrato); as de borda gravam por `recordCronHeartbeat` (E226). `cron_watchdog` avisa em `system_alerts` a rotina sem batimento. Confira no corpo copiado do molde como ele decide o que vigiar: job inativo não pode gerar aviso.
- `_invoke_edge_function` e os comandos de `cron.job` não podem ser executados por `authenticated` nem por `anon`.
- Esta migração agenda rotina e depende de segredo no cofre: é infraestrutura. A PR fica aberta para o dono, que grava os segredos de cada ambiente.

**Pronto quando**
- [ ] `cron.job` tem os 23 jobs com prefixo `comex-`, 5 ativos e 18 inativos.
- [ ] Nenhum comando de job contém segredo nem endereço com chave.
- [ ] Todo job de borda chama `_invoke_edge_function`; os quatro de banco chamam a função certa.
- [ ] A reversão remove os 23 jobs e nada mais.
- [ ] No banco local, depois de um ciclo do `comex-cron-watchdog`, `cron_heartbeats` tem a linha dele ou do `rotina_fechar_dia` chamado à mão.
- [ ] Aplicar a migração duas vezes mantém 23 jobs.
- [ ] O teste pgTAP confere os 23 nomes, a expressão e o comando de cada um, e não a contagem de ativos nem o total: etapas seguintes ativam jobs e criam outros.

**Como verificar**
`supabase db reset && npm run teste:banco` → `agendamento_rotinas` como `ok`. Consultas:
```sql
SELECT count(*) AS total, count(*) FILTER (WHERE active) AS ativos
  FROM cron.job WHERE jobname LIKE 'comex-%';                               -- 23 e 5, no fim desta etapa
SELECT jobname FROM cron.job WHERE jobname LIKE 'comex-%'
   AND command ~* '(secret|token|apikey)\s*[:=]\s*[''"][A-Za-z0-9]';        -- nenhuma linha
SELECT public.rotina_fechar_dia();
SELECT job_name, last_status FROM cron_heartbeats ORDER BY last_run_at DESC LIMIT 3;
```

**Não fazer**
- Não escrever segredo, chave ou endereço de projeto na migração.
- Não criar tabela de agenda própria: a agenda é `cron.job` e a tabela da seção 3 do contrato.
- Não ativar job de função que ainda não existe.

### E229 — Criar o núcleo do motor de custo: tipos, arredondamento, conversão de moeda e memória de cálculo
- **Fase:** F14 · **Tipo:** motor
- **Depende de:** E004, E007, E008
- **Contrato:** seções 1 (princípios), 2 (entradas) e 4 (saída) de `plano/contrato/motor_de_custo.md`
- **Arquivos:** `packages/motor-custo/package.json`, `packages/motor-custo/tsconfig.json`, `packages/motor-custo/README.md`, `packages/motor-custo/src/index.ts`, `packages/motor-custo/src/tipos.ts`, `packages/motor-custo/src/decimal.ts`, `packages/motor-custo/src/moeda.ts`, `packages/motor-custo/src/memoria.ts`, `packages/motor-custo/src/erros.ts`, `packages/motor-custo/src/validar.ts`, `packages/motor-custo/src/versao.ts`, `packages/motor-custo/src/__tests__/`

**O que fazer**
1. Crie o pacote: `package.json` com nome `@promo-comex/motor-custo`, `private`, `type: module`, versão `1.0.0` e uma única dependência, `decimal.js`. Acrescente `decimal.js` também ao `package.json` da raiz.
2. `tipos.ts`: declare os tipos de entrada (seção 2) e de saída (seção 4) com os nomes de campo do contrato, em `snake_case`, sem acrescentar campo.
3. `decimal.ts`: crie o construtor decimal próprio (`Decimal.clone` com precisão 40 e arredondamento meio para cima) e os auxiliares: converter `number` ou `string`; arredondar a centavos; converter percentual em fração; e `distribuir(total, pesos, valores)`, que reparte um total em centavos pelos pesos: arredonda cada parte a centavos, meio para cima, e põe a sobra ou a falta inteira na parte de maior `valores` (o valor aduaneiro do item; empate: a de menor ordem).
4. `moeda.ts`: conversão de valor em moeda estrangeira para reais pela taxa da moeda dele em `taxas_cambio` (reais por unidade). `BRL` não converte. Todo valor monetário da entrada traz a própria moeda.
5. `memoria.ts`: acumulador das linhas da memória de cálculo e a função `anexarOrigens(memoria, origens)`.
6. `erros.ts` e `validar.ts`: classe `ErroMotor` com `codigo` e `campo`, e a validação da entrada sem biblioteca externa.
7. `index.ts`: exporte `calcularCusto(entrada)`, `VERSAO_MOTOR`, `FORMULAS`, `anexarOrigens` e os tipos. Nesta etapa `calcularCusto` valida a entrada e lança `ErroMotor` com código `formula_nao_implementada`.
8. Escreva os testes de arredondamento, distribuição, memória e validação.

**Detalhes que não podem faltar**
- Função pura: o pacote não usa `Date.now`, `new Date()` sem argumento, `Math.random`, `fetch`, `Deno`, `process` nem `window`. Um teste lê os arquivos de `src/` e falha se achar um desses nomes.
- Toda importação entre arquivos do pacote usa caminho relativo com a extensão `.ts`, para o mesmo código rodar no Vite e no Deno.
- Entrada: alíquotas e percentuais em pontos percentuais (20 quer dizer 20%); valores em `number` ou `string`. Saída: `string` com casas fixas: dinheiro com 2, custo por unidade com 4, percentuais e fator com 4.
- Arredondamento do contrato: cada tributo é arredondado a centavos, meio para cima, no total da adição; o valor de cada item sai da distribuição desse total. Nunca some itens arredondados para formar o total. O valor aduaneiro da adição é arredondado a centavos antes de servir de base. Casos do teste: 1391,775 vira 1391,78; 6395,5375 vira 6395,54.
- `distribuir`: a soma das partes é sempre igual ao total, ao centavo. Casos do teste: 100,00 em três pesos iguais dá 33,34, 33,33 e 33,33; 10,00 com pesos e valores 33,33, 33,33 e 33,34 dá 3,33, 3,33 e 3,34. É a mesma regra de `ratear_custos_processo` (E184).
- Ordem de reserva da base de rateio, em função única usada por frete, seguro e despesas: a base indicada; se faltar a medida dela em algum item, valor; se faltar valor, quantidade. A troca de base gera aviso com a base usada.
- Linha da memória: `{ ordem, descricao, formula, valores, resultado, origem }`. `origem` é o caminho do dado de entrada usado na linha (`parametros.afrmm_pct`, `itens[0].aliquotas.ii`). `anexarOrigens` recebe de quem chama um mapa de caminho para `{ chave, vigencia_inicio, vigencia_fim, base_legal, conferido_em }` e acrescenta esses dados a cada linha. É assim que a memória mostra vigência e base legal sem o motor ler o banco.
- `FORMULAS` liga o código do regime à fórmula: `PRE_REFORMA` → `pre_reforma.v1`; `TRANSICAO_2027`, `TRANSICAO_2029_2032` e `POS_2033` → `transicao.v1`. São os mesmos valores de `regime_tributario.versao_formula` carregados na E211. Regime fora do mapa é erro `regime_desconhecido`.
- Validação mínima: lista de itens não vazia; `id` de item único; nenhum valor negativo; `modal`, `modalidade` e `regime` conhecidos. Entradas recusadas pela seção 3.8.1 do contrato, cada uma com mensagem que diz o que falta: quantidade zero ou preço zero; item sem NCM; moeda usada em qualquer valor sem taxa maior que zero em `taxas_cambio`; peso líquido ausente em item com direito antidumping por quilo ou por tonelada. Falta de peso bruto não recusa: o frete cai na ordem de reserva, com aviso.
- Com `preco_inclui_frete` verdadeiro em modal marítimo e frete nulo ou zero: aviso de que o AFRMM sai subestimado e de que falta o frete real.
- Nenhum número de tributo no código: nenhuma alíquota, percentual, faixa ou taxa escrita em `src/`. `VERSAO_MOTOR` é igual ao `version` do `package.json`, conferido por teste.

**Pronto quando**
- [ ] `npm run test -- packages/motor-custo` passa.
- [ ] Os tipos de entrada e de saída têm exatamente os campos das seções 2 e 4 do contrato.
- [ ] Os testes de arredondamento e de distribuição cobrem os quatro casos citados.
- [ ] O teste de pureza passa e falha quando se acrescenta `Date.now()` a um arquivo (provado uma vez).
- [ ] `calcularCusto` com entrada inválida lança `ErroMotor` com `codigo` e `campo`.
- [ ] Há um teste para cada entrada recusada da seção 3.8.1.
- [ ] `npm run typecheck` passa com o pacote incluído.

**Como verificar**
`npm run test -- packages/motor-custo` → todos `ok`. `npm run typecheck` → sem erro. `grep -rnE "Date\.now|Math\.random|fetch\(|process\.|Deno\." packages/motor-custo/src --include=*.ts | grep -v __tests__` → nenhuma linha.

**Não fazer**
- Não implementar fórmula de tributo aqui: começa na E230.
- Não acrescentar campo à entrada ou à saída do contrato; o que faltar é relatado na PR.
- Não usar zod nem outra biblioteca além de `decimal.js`.
- Não ligar o pacote ao front nem ao Deno: é da E233.

### E230 — Implementar no motor o regime anterior à reforma: valor aduaneiro, II, IPI, PIS, COFINS, adicional, AFRMM, Taxa Siscomex e ICMS
- **Fase:** F14 · **Tipo:** motor
- **Depende de:** E229
- **Contrato:** seções 3.1 (passos 1 a 5, 7 e 8) e 3.2 de `plano/contrato/motor_de_custo.md`; casos de referência A, D, E e F (seção 5)
- **Arquivos:** `packages/motor-custo/src/comum.ts`, `packages/motor-custo/src/adicoes.ts`, `packages/motor-custo/src/taxa_siscomex.ts`, `packages/motor-custo/src/regimes/pre_reforma.ts`, `packages/motor-custo/src/index.ts`, `packages/motor-custo/src/__tests__/pre_reforma.test.ts`, `packages/motor-custo/src/__tests__/taxa_siscomex.test.ts`

**O que fazer**
1. `comum.ts`, passo 1: valor da mercadoria do item = quantidade × preço unitário, na `moeda` da operação.
2. Passo 2: rateie o frete internacional pelos itens por peso bruto e o seguro por valor, com a ordem de reserva da E229 (indicada, valor, quantidade). Seguro não informado (nulo) e fora do preço: use `parametros.seguro_padrao_pct` sobre mercadoria mais frete (sem somar o frete de novo quando ele já está no preço) e gere o aviso de seguro estimado. Seguro informado como zero não gera aviso.
3. Passo 3: valor aduaneiro do item = mercadoria + frete + seguro + parte das despesas no exterior, rateadas por valor, cada parcela convertida pela taxa da própria moeda em `taxas_cambio`. Com `preco_inclui_frete`, o frete não é somado; com `preco_inclui_seguro`, o seguro não é somado.
4. `adicoes.ts`, passo 4: com `opcoes.agrupar_adicoes` verdadeiro (padrão), itens com o mesmo `ncm` e as mesmas `aliquotas` formam uma adição; com falso, cada item é uma adição. A ordem das adições é a da primeira aparição.
5. Passo 5: imposto de importação = valor aduaneiro da adição × alíquota de II.
6. Passo 7: AFRMM = `parametros.afrmm_pct` × frete internacional real em reais, também quando ele já está no preço (CIF, CFR), só quando `modal` é `maritimo_fcl` ou `maritimo_lcl`; repartido pelas adições e itens por valor aduaneiro, como manda a seção 3.8 do contrato.
7. `taxa_siscomex.ts`, passo 8: `parametros.tus_base` mais, para cada adição, o valor da faixa de `parametros.tus_faixas` (lista de `{ de, ate, valor }`, com `ate` nulo na última) em que cai a posição dela; o total é repartido pelas adições e itens por valor aduaneiro.
8. `regimes/pre_reforma.ts`, passos 9 a 13: IPI, PIS, COFINS com adicional, base do ICMS, ICMS e FCP.
9. Ligue em `index.ts`: regime `PRE_REFORMA` chama esta fórmula e devolve `regime`, `versao_motor`, `totais`, `itens`, `adicoes`, `avisos` e `memoria`.

**Detalhes que não podem faltar**
- Fórmulas do regime: IPI = (VA + II) × IPI; PIS = VA × PIS; COFINS = VA × (COFINS + adicional); base do ICMS = (VA + II + IPI + PIS + COFINS + antidumping + Taxa Siscomex + AFRMM + despesas marcadas `entra_na_base_icms`) ÷ (1 − ICMS − FCP); ICMS = base × ICMS; FCP = base × FCP.
- Alíquota de PIS e de COFINS: a do item (`aliquotas.pis`, `aliquotas.cofins`) quando informada; senão `parametros.pis_pct` e `parametros.cofins_pct`.
- O ICMS e o FCP são calculados sobre a base sem arredondar; a base mostrada em `totais.base_icms` é arredondada a centavos.
- Antidumping e despesas na base do ICMS entram na fórmula como parcelas que a E232 preenche; nesta etapa valem zero.
- A capatazia e as demais despesas em território nacional não entram no valor aduaneiro: só o que vier em `despesas_no_exterior_ate_destino`.
- Cada passo grava uma linha na memória com a fórmula escrita, os valores usados e a `origem`.
- Números do caso A que o teste desta etapa confere (mercadoria US$ 10.000,00 em 1.000 unidades, frete US$ 2.000,00, seguro US$ 50,00, câmbio 5,50, marítimo, uma adição, II 20%, IPI 10%, PIS 2,1%, COFINS 9,65%, ICMS 18%, sem FCP, AFRMM 8%, Taxa Siscomex 115,67 mais faixas): valor aduaneiro 66.275,00; II 13.255,00; IPI 7.953,00; PIS 1.391,78; COFINS 6.395,54; AFRMM 880,00; Taxa Siscomex 154,23; base do ICMS 117.444,57; ICMS 21.140,02.
- Conta da base para conferir à mão: 66.275,00 + 13.255,00 + 7.953,00 + 1.391,78 + 6.395,54 + 154,23 + 880,00 = 96.304,55; dividido por 0,82 dá 117.444,57.
- Taxa Siscomex por número de adições (caso D): 1 → 154,23; 2 → 192,79; 3 → 223,64; 7 → 331,62; 25 → 593,79; 60 → 825,14.
- `totais.frete_brl` e `totais.seguro_brl` mostram só o que foi somado ao valor aduaneiro: zero quando já estão no preço. Assim, mercadoria, frete, seguro e despesas no exterior somam sempre o valor aduaneiro. O frete real usado no AFRMM aparece na linha da memória.
- Caso E (preço CIF): preço total de US$ 12.050,00, `preco_inclui_frete` e `preco_inclui_seguro` verdadeiros, frete real de US$ 2.000,00: os nove valores do caso A saem iguais. Caso F (duas moedas): mercadoria de CNY 70.000,00 a 0,7800, frete de US$ 2.000,00 e seguro de US$ 50,00 a 5,50: valor aduaneiro 65.875,00.

**Pronto quando**
- [ ] O teste com as entradas do caso A devolve os nove valores listados, ao centavo.
- [ ] O teste da Taxa Siscomex devolve os seis valores do caso D.
- [ ] Os testes dos casos E e F devolvem os valores listados.
- [ ] Item sem peso bruto: o frete é rateado por valor, com o aviso da base usada.
- [ ] Com `modal = 'aereo'`, o AFRMM é zero e não há linha de AFRMM com valor na memória.
- [ ] Dois itens com o mesmo NCM e as mesmas alíquotas formam uma adição; com `agrupar_adicoes = false` formam duas e a Taxa Siscomex passa a 192,79.
- [ ] A soma dos valores por item de cada tributo é igual ao total da adição, ao centavo.
- [ ] Com FCP de 2%, o divisor da base é 1 − ICMS − FCP, e `totais.fcp` é a base vezes 2%.

**Como verificar**
`npm run test -- packages/motor-custo` → `pre_reforma.test.ts` e `taxa_siscomex.test.ts` `ok`. `npm run typecheck` → sem erro.

**Não fazer**
- Não implementar antidumping, despesas, rateio de despesas, recuperáveis nem calendário: são da E232.
- Não escrever 2,1, 9,65, 8, 115,67 ou qualquer outro número fiscal em `src/`: eles só aparecem nos testes, como entrada.
- Não gravar os arquivos de `casos/`: são da E233.

### E231 — Implementar no motor o regime de transição da reforma: CBS, IBS, IPI residual, Imposto Seletivo e as opções ligáveis
- **Fase:** F14 · **Tipo:** motor
- **Depende de:** E230
- **Contrato:** seção 3.3 e princípios 2 e 5 de `plano/contrato/motor_de_custo.md`; opções `cbs_ibs_na_base_icms` e `ipi_residual` (seção 2); caso de referência B (seção 5)
- **Arquivos:** `packages/motor-custo/src/regimes/transicao.ts`, `packages/motor-custo/src/limiares.ts`, `packages/motor-custo/src/index.ts`, `packages/motor-custo/src/__tests__/transicao.test.ts`

**O que fazer**
1. Crie `regimes/transicao.ts` reaproveitando os passos comuns da E230 (valor aduaneiro, adições, II, AFRMM, Taxa Siscomex).
2. IPI residual: IPI = (VA + II) × IPI só para item com `opcoes.ipi_residual[<id do item>]` verdadeiro; zero nos demais.
3. Imposto Seletivo: valor aduaneiro × alíquota `aliquotas.is` do item.
4. Base da CBS e do IBS = VA + II + Imposto Seletivo + Taxa Siscomex + AFRMM + antidumping.
5. CBS = base × alíquota de CBS; IBS = base × alíquota de IBS.
6. Base do ICMS = (VA + II + IPI + antidumping + Taxa Siscomex + AFRMM + despesas marcadas + CBS + IBS, estes dois só com `opcoes.cbs_ibs_na_base_icms`) ÷ (1 − ICMS − FCP). ICMS e FCP como na E230.
7. Calcule a variante com a opção invertida e gere o aviso quando o resultado mudar mais que o limiar do contrato.
8. Ligue em `index.ts` os regimes `TRANSICAO_2027`, `TRANSICAO_2029_2032` e `POS_2033` a esta fórmula.

**Detalhes que não podem faltar**
- PIS e COFINS não existem neste regime: saem zerados em `totais` e a memória diz "não se aplica neste regime", mesmo que o item traga alíquota.
- Alíquota de CBS e de IBS: a do item quando informada; senão `parametros.cbs_pct` e `parametros.ibs_pct`.
- CBS e IBS são calculados por fora: não entram na própria base.
- `opcoes.cbs_ibs_na_base_icms` tem padrão falso. `opcoes.ipi_residual` é um mapa do `id` do item para verdadeiro ou falso; item fora do mapa conta como falso. Itens com valores diferentes dessa opção não entram na mesma adição.
- Aviso de CBS e IBS na base do ICMS: quando a diferença de desembolso entre as duas variantes passa de 1% do desembolso (limiar do contrato, seção 3.10), o aviso traz os dois valores. O limiar fica em `limiares.ts`, com o comentário da seção do contrato; não é parâmetro fiscal.
- A base do Imposto Seletivo não está definida no contrato: quando a alíquota for maior que zero, gere o aviso "base do Imposto Seletivo a conferir". Para brindes típicos a alíquota é zero.
- Regimes `TRANSICAO_2029_2032` e `POS_2033` usam a mesma fórmula e sempre devolvem o aviso de que os parâmetros dependem de regulamentação. Com alíquota de ICMS zero, base e ICMS saem zerados.
- Números do caso B que o teste confere (mesmas entradas do caso A, IPI zero, CBS 10,4%, IBS 0,1%): base da CBS e do IBS 80.564,23; CBS 8.378,68; IBS 80,56. Com CBS e IBS fora da base do ICMS: base 98.249,06 e ICMS 17.684,83. Com dentro: base 108.565,21 e ICMS 19.541,74.
- Conta para conferir à mão: 66.275,00 + 13.255,00 + 154,23 + 880,00 = 80.564,23; fora da base, 80.564,23 ÷ 0,82 = 98.249,06; dentro, (80.564,23 + 8.378,68 + 80,56) ÷ 0,82 = 108.565,21.
- No caso B a diferença entre as variantes é de 1.856,91 sobre 110.208,30, acima de 1%: o aviso tem de aparecer.

**Pronto quando**
- [ ] O teste com as entradas do caso B devolve os sete valores listados, nas duas variantes, ao centavo.
- [ ] O aviso de CBS e IBS na base aparece no caso B e some quando a diferença fica abaixo do limiar (teste com ICMS de 1%).
- [ ] Item com `ipi_residual` verdadeiro paga IPI; o mesmo item sem a opção paga zero.
- [ ] `totais.pis` e `totais.cofins` saem `0.00` neste regime.
- [ ] Os três códigos de regime da transição chegam à mesma fórmula, e os dois últimos trazem o aviso de regulamentação.
- [ ] O teste de pureza e o de "nenhum número fiscal em `src/`" continuam passando.

**Como verificar**
`npm run test -- packages/motor-custo` → `transicao.test.ts` `ok`, com os testes da E230 ainda verdes.

**Não fazer**
- Não decidir por lista de NCM quem mantém IPI: a lista não está no motor; quem preenche `ipi_residual` é quem chama (E234).
- Não escolher o regime pela data dentro do motor: o regime chega em `entrada.regime`.
- Não criar fórmula própria para 2029 em diante.

### E232 — Implementar no motor os benefícios estaduais, as modalidades com trading, o antidumping, as despesas, o rateio e o calendário de desembolso
- **Fase:** F14 · **Tipo:** motor
- **Depende de:** E231
- **Contrato:** seções 3.1 (passo 6), 3.4, 3.5, 3.6, 3.7, 3.8, 3.9 e 3.10 de `plano/contrato/motor_de_custo.md`; casos de referência C e H (seção 5)
- **Arquivos:** `packages/motor-custo/src/antidumping.ts`, `packages/motor-custo/src/despesas.ts`, `packages/motor-custo/src/beneficio.ts`, `packages/motor-custo/src/trading.ts`, `packages/motor-custo/src/recuperaveis.ts`, `packages/motor-custo/src/rateio.ts`, `packages/motor-custo/src/desembolso.ts`, `packages/motor-custo/src/avisos.ts`, `packages/motor-custo/src/index.ts`, `packages/motor-custo/src/__tests__/`

**O que fazer**
1. `antidumping.ts`: direito específico = valor × quantidade na unidade da medida × taxa da moeda do direito em `taxas_cambio`; ad valorem = valor aduaneiro × percentual. Some o resultado nas bases que a E230 e a E231 deixaram preparadas.
2. `despesas.ts`: converta cada despesa para reais, separe as marcadas `entra_na_base_icms` e as `recuperavel`, e devolva o total.
3. `rateio.ts`: distribua cada tributo pelos itens da adição por valor aduaneiro e cada despesa pela `base_rateio` dela, com a ordem de reserva e o resíduo da E229; calcule custo por unidade, custo líquido por unidade, fator de nacionalização, economia e margem.
4. `recuperaveis.ts`: aplique a tabela da seção 3.7 conforme `empresa.regime_tributario` e `empresa.contribuinte_icms`.
5. `beneficio.ts`: aplique a seção 3.4 quando a entrada trouxer `beneficio`.
6. `trading.ts`: aplique a seção 3.5 quando `modalidade` for `conta_e_ordem` ou `encomenda`.
7. `desembolso.ts`: monte a lista de saídas de caixa da seção 3.9 a partir de `calendario`.
8. `avisos.ts`: junte os avisos que o motor consegue dar só com a entrada.
9. Feche `totais` em `index.ts` e escreva um teste por arquivo.

**Detalhes que não podem faltar**
- Antidumping, unidade: `USD/kg` usa `peso_liquido_kg`; `USD/t` usa `peso_liquido_kg ÷ 1000`; `USD/un` e `USD/par` usam `quantidade`. O `valor` está em dólar, como diz a unidade: converta por `taxas_cambio.USD`, mesmo quando a operação é em outra moeda. Sem taxa do dólar, a entrada é recusada. Há antidumping em algum item: aviso.
- Caso C para o teste: caso A mais direito específico de 2,00 por quilo sobre 1.500 kg. Antidumping 16.500,00; base do ICMS 137.566,52; ICMS 24.761,97; total de tributos e taxas 71.291,52.
- Despesas: `moeda` igual a `BRL` não converte; as demais usam a taxa da moeda em `taxas_cambio`; moeda sem taxa é recusada na validação da E229. Rateio por `valor` (valor aduaneiro), `peso` (peso bruto), `volume` (`cbm`) ou `quantidade`; `manual` é tratado como `valor`, com aviso.
- Recuperáveis, padrão da seção 3.7: Simples Nacional, nada; lucro presumido, ICMS (se contribuinte), IPI, CBS e IBS; lucro real, ICMS (se contribuinte), IPI, PIS, COFINS sem o adicional, CBS e IBS. II, AFRMM, Taxa Siscomex, antidumping, Imposto Seletivo, adicional da COFINS e FCP nunca. Com `beneficio`, o ICMS recuperado é só o que foi pago no desembaraço. Despesa marcada `recuperavel` entra na soma.
- Totais: `desembolso_total` = valor aduaneiro + II + IPI + PIS + COFINS + antidumping + Imposto Seletivo + CBS + IBS + Taxa Siscomex + AFRMM + ICMS + FCP + despesas + taxa da trading. `custo_liquido_total` = desembolso − recuperáveis − ganho fiscal repassado. `fator_nacionalizacao` = desembolso ÷ mercadoria em reais.
- Conferência com o caso A: desembolso 120.944,57; custo por unidade 120,94; custo líquido no lucro real 84.064,23 (84,06 por unidade); no lucro presumido 91.851,55 (91,85 por unidade).
- Por item: economia = (preço nacional de referência − custo líquido por unidade) ÷ preço nacional; margem = (preço de venda − custo líquido por unidade) ÷ preço de venda. Sem o preço, o campo sai nulo.
- Benefício, caixa: o ICMS pago no desembaraço é `antecipacao_pct` × base do ICMS (zero quando nulo). É esse valor que vai em `totais.icms`, no desembolso e nos recuperáveis.
- Benefício, custo: ganho fiscal = (alíquota destacada na saída − carga efetiva − `taxa_fundo_pct`) × valor de saída, com as alíquotas e o valor de saída definidos na seção 3.4 do contrato. O ganho diminui o custo líquido; a carga efetiva nunca é somada como custo. Ganho negativo é aceito e aparece como perda. Na importação direta ele também vai em `totais.ganho_fiscal_repassado`. Valor de saída estimado, sem preço de venda: aviso. Carga necessária nula: erro `beneficio_sem_carga`.
- Quem pode usar: o importador de registro tem de estar no estado do benefício: na direta, a empresa; na encomenda, a trading. Na conta e ordem o ICMS é do estado do adquirente (`pesquisa/05_portos_estados_incentivos.md`, Tema 520 do STF): benefício de trading de outro estado é erro `beneficio_nao_se_aplica`. Empresa do Simples Nacional com benefício próprio é recusada com o mesmo erro.
- Caso H para o teste: caso A, lucro real, importação direta, saída interestadual a 4%, carga efetiva 2,6%, fundos 0,4%, antecipação 2,6%, sem preço de venda. ICMS no desembaraço 3.053,56; desembolso 102.858,11; valor de saída estimado 87.566,91; ganho fiscal 875,67; custo líquido 83.188,56. Conferência: 102.858,11 − 3.053,56 − 15.740,32 (IPI, PIS e COFINS) − 875,67 = 83.188,56.
- Conta e ordem: taxa da trading = maior entre `taxa_administracao_pct` × base e `taxa_minima_brl`. Base por `base_taxa`: `cif` é o valor aduaneiro; `fob`, a mercadoria em reais; `valor_nf`, o valor de saída antes da própria taxa, para a conta não ficar circular; `custo_total`, o desembolso antes da taxa.
- Encomenda: nota de venda = (custo líquido da trading + margem) ÷ (1 − alíquota destacada + (alíquota destacada − carga efetiva − fundos) × `repasse_beneficio_pct`), como na seção 3.5; sem benefício, o termo do repasse é zero. A margem é a taxa da trading, pela mesma conta da taxa na conta e ordem. No custo líquido da trading, o ICMS da importação é recuperado por ela, e os demais tributos seguem a linha da tabela 3.7 do regime da `empresa`: o PIS e a COFINS que a empresa não recupera chegam até ela dentro da nota. Custo líquido da empresa = nota − crédito de ICMS da entrada, que é zero se ela é do Simples ou não contribuinte. `desembolso_total` é a nota, com saída de caixa na retirada.
- Ganho repassado = ganho fiscal da trading × `repasse_beneficio_pct`, só na encomenda. A alíquota interestadual de importado vem de `parametros.icms_interestadual_importado_pct`; não escreva 4 no código.
- Todo resultado com `trading` ou `beneficio` leva o aviso "validar com o contador antes de decidir".
- Calendário: embarque = `data_pedido` + `prazo_producao_dias` + `margem_embarque_dias`; registro = embarque + `transit_dias`; desembaraço = registro + `despacho_dias`. Saídas: sinal (`pct_sinal` da mercadoria) no pedido; saldo no embarque; frete e seguro no embarque, só quando não estão no preço (estando, já saem no sinal e no saldo); despesas no exterior no embarque; tributos federais, AFRMM, antidumping e Taxa Siscomex no registro; ICMS e FCP no desembaraço (com `beneficio`, só a antecipação); despesas e taxa da trading no desembaraço. `margem_embarque_dias` chega preenchida por quem chama (padrão 10, na E234); o motor não tem padrão próprio. A soma das saídas é igual a `desembolso_total`. As datas são calculadas sobre texto no formato `AAAA-MM-DD`, sem ler o relógio.
- Avisos do motor: seguro estimado; antidumping; CBS e IBS na base (E231); regulamentação pendente (E231); validar com o contador; rateio manual tratado como valor; base de rateio trocada pela ordem de reserva. Os outros avisos da seção 3.10 dependem de dado que não está na entrada e são acrescentados por quem chama (E234).

**Pronto quando**
- [ ] O teste do caso C devolve os quatro valores, ao centavo.
- [ ] O teste do caso H devolve os cinco valores, ao centavo.
- [ ] Encomenda com empresa de lucro presumido leva para o custo líquido o PIS e a COFINS da importação.
- [ ] Os testes de recuperáveis devolvem os custos líquidos do caso A para lucro real e para lucro presumido; no Simples Nacional o custo líquido é igual ao desembolso.
- [ ] A soma das despesas rateadas pelos itens é igual ao total das despesas, nas quatro bases.
- [ ] A soma de `desembolsos[]` é igual a `totais.desembolso_total`.
- [ ] A mesma soma fecha com preço CIF, sem contar frete e seguro duas vezes.
- [ ] Benefício de trading em conta e ordem é recusado com `beneficio_nao_se_aplica`.
- [ ] Há teste de taxa mínima da trading e de benefício com saída interestadual, com a conta escrita no comentário do teste.
- [ ] Todos os campos de `totais` e de `itens[]` da seção 4 do contrato saem preenchidos.

**Como verificar**
`npm run test -- packages/motor-custo` → todos os arquivos de teste `ok`, inclusive os da E230 e da E231. `npm run typecheck` → sem erro.

**Não fazer**
- Não gravar exemplo de benefício ou de trading em `casos/`: caso de referência novo só entra com a conta conferida fora do motor e aprovada pelo dono.
- Não tratar o trecho de trading e benefício como apuração fiscal: é modelo de comparação entre cenários.
- Não ler `tributo`, `beneficio_fiscal_uf` nem outra tabela: tudo chega pela entrada.

### E233 — Criar os casos de referência do motor e publicar o pacote para o front e para o Deno
- **Fase:** F14 · **Tipo:** teste
- **Depende de:** E006, E008, E009, E232
- **Contrato:** seção 5 de `plano/contrato/motor_de_custo.md` (casos de referência A a H)
- **Arquivos:** `packages/motor-custo/casos/caso_a_pre_reforma.json`, `packages/motor-custo/casos/caso_b_transicao_2027.json`, `packages/motor-custo/casos/caso_c_antidumping.json`, `packages/motor-custo/casos/caso_d_taxa_siscomex.json`, `packages/motor-custo/casos/caso_e_preco_cif.json`, `packages/motor-custo/casos/caso_f_duas_moedas.json`, `packages/motor-custo/casos/caso_g_residuo.json`, `packages/motor-custo/casos/caso_h_beneficio_estadual.json`, `packages/motor-custo/src/__tests__/casos.test.ts`, `scripts/sincronizar-motor.mjs`, `supabase/functions/_shared/motor-custo/`, `supabase/functions/tests/motor_custo.test.ts`, `deno.json`, `vite.config.ts`, `tsconfig.json`, `package.json`, `src/lib/__tests__/motorCusto.alias.test.ts`

**O que fazer**
1. Grave os oito arquivos de caso. Formato: `{ "nome", "fonte", "entrada", "variantes": [{ "nome", "altera", "esperado" }] }`. `entrada` é a entrada completa do motor; `altera` são os campos que a variante troca; `esperado` é um mapa de caminho para valor em texto (`"totais.icms": "21140.02"`).
2. Caso A, variantes `lucro_real` e `lucro_presumido`. Caso B, variantes `cbs_ibs_fora_da_base` e `cbs_ibs_dentro_da_base`. Caso C, uma variante. Caso D, seis variantes, uma por número de adições (1, 2, 3, 7, 25 e 60), em que o teste monta os itens com NCM diferentes. Casos E e F, uma variante cada. Caso G, duas variantes. Caso H, uma.
3. Escreva `casos.test.ts`: lê todos os `casos/*.json`, roda `calcularCusto` em cada variante e compara cada valor esperado como texto com duas casas.
4. Front: acrescente o atalho `@motor-custo` em `vite.config.ts` (`resolve.alias`) e em `tsconfig.json` (`paths`), apontando para `packages/motor-custo/src/index.ts`.
5. Deno: crie `scripts/sincronizar-motor.mjs`, que copia `packages/motor-custo/src/` (sem `__tests__`) para `supabase/functions/_shared/motor-custo/` e grava um arquivo com o hash da cópia.
6. No `deno.json`, acrescente ao mapa de importação: `@motor-custo` apontando para `./supabase/functions/_shared/motor-custo/index.ts` (ajuste o caminho relativo à pasta do `deno.json`) e `decimal.js` apontando para `npm:decimal.js@<mesma versão do package.json>`.
7. Crie em `package.json` o script `motor:sincronizar` e inclua em `npm run verificar` a conferência de que a cópia está em dia.
8. Escreva os dois testes de fumaça: um do Vitest importando `@motor-custo` e um do Deno importando `@motor-custo`, cada um rodando o caso A.

**Detalhes que não podem faltar**
- Entradas comuns dos casos (seção 5 do contrato): mercadoria US$ 10.000,00 em 1.000 unidades; frete US$ 2.000,00; seguro US$ 50,00; câmbio 5,50; marítimo; uma adição; II 20%; ICMS 18%, sem FCP; AFRMM 8%; Taxa Siscomex 115,67 mais 38,56 por adição, com as faixas da tabela 6; despesas de destino R$ 3.500,00 fora da base do ICMS. As alíquotas são de teste, não de NCM real: use NCM `00000000`.
- Esperado do caso A (IPI 10%, PIS 2,1%, COFINS 9,65%): valor aduaneiro 66.275,00; II 13.255,00; IPI 7.953,00; PIS 1.391,78; COFINS 6.395,54; AFRMM 880,00; Taxa Siscomex 154,23; base do ICMS 117.444,57; ICMS 21.140,02; total de tributos e taxas 51.169,57; desembolso 120.944,57; custo por unidade 120,94. Lucro real: custo líquido 84.064,23 e 84,06 por unidade. Lucro presumido: 91.851,55 e 91,85.
- Esperado do caso B (IPI zero, CBS 10,4%, IBS 0,1%): base da CBS e do IBS 80.564,23; CBS 8.378,68; IBS 80,56. Fora da base: base do ICMS 98.249,06; ICMS 17.684,83; total 40.433,30; desembolso 110.208,30. Dentro: 108.565,21; 19.541,74; 42.290,21; 112.065,21. Custo líquido nas duas: 84.064,23.
- Esperado do caso C: antidumping 16.500,00; base do ICMS 137.566,52; ICMS 24.761,97; total de tributos e taxas 71.291,52. O item tem `peso_liquido_kg = 1500` e direito de 2,00 `USD/kg`.
- Esperado do caso D: 154,23; 192,79; 223,64; 331,62; 593,79; 825,14.
- Esperado do caso E: entradas do caso A com preço por unidade de US$ 12,05 (total de US$ 12.050,00), `preco_inclui_frete` e `preco_inclui_seguro` verdadeiros e frete real de US$ 2.000,00; todas as linhas da tabela do caso A, iguais. `mercadoria_brl`, `frete_brl`, `seguro_brl` e `fator_nacionalizacao` não entram na comparação: mudam com o que está no preço.
- Esperado do caso F: moeda `CNY`, `taxas_cambio` com CNY 0,7800 e USD 5,50, mercadoria de CNY 70.000,00, frete de US$ 2.000,00 e seguro de US$ 50,00: `valor_aduaneiro` 65.875,00.
- Esperado do caso G: três itens de uma adição, modal aéreo, frete e seguro zero, `moeda` USD com taxa 1. Variante 1: valores aduaneiros 100,00, 100,00 e 100,01 e II de 20%: total 60,00 e partes 20,00, 20,00 e 20,00. Variante 2: 33,33, 33,33 e 33,34 e II de 10%: total 10,00 e partes 3,33, 3,33 e 3,34.
- Esperado do caso H: entradas do caso A com lucro real, modalidade direta, `uf_importador` diferente de `uf_destino`, `parametros.icms_interestadual_importado_pct` 4 e benefício com carga interestadual 2,6, fundos 0,4 e antecipação 2,6: ICMS 3.053,56; desembolso 102.858,11; ganho fiscal 875,67; custo líquido 83.188,56. O valor de saída estimado, 87.566,91, é conferido na linha da memória.
- "Total de tributos e taxas" não é campo de `totais`: o teste soma II, IPI, PIS, COFINS, antidumping, Imposto Seletivo, CBS, IBS, AFRMM, Taxa Siscomex, ICMS e FCP. "Custo por unidade" é `itens[0].custo_unitario` arredondado a duas casas.
- A comparação é exata, texto contra texto; não há tolerância. Valor que não bater é defeito do motor (corrigir na etapa de origem), nunca motivo para mudar o arquivo de caso.
- O mesmo código-fonte serve aos dois lados: o front lê `packages/motor-custo/src` pelo atalho; o Deno lê a cópia sincronizada pelo mapa de importação. A cópia é gerada, não é editada à mão, e `npm run verificar` falha se ela estiver diferente da origem.
- A cópia existe porque a publicação das funções de borda empacota o que está dentro de `supabase/functions`. Não troque esse caminho por importação direta de fora da pasta sem aprovação do dono.
- Ligar estes testes na integração contínua é da E465; aqui eles entram em `npm run verificar`.

**Pronto quando**
- [ ] Os oito arquivos de caso existem e `casos.test.ts` passa com todas as variantes (2 + 2 + 1 + 6 + 1 + 1 + 2 + 1).
- [ ] Trocar um centavo em um valor esperado faz o teste falhar (provado uma vez e desfeito).
- [ ] `npm run test -- src/lib/__tests__/motorCusto.alias.test.ts` passa: o front importa `@motor-custo`.
- [ ] `deno test supabase/functions/tests/motor_custo.test.ts` passa: o Deno importa `@motor-custo` e reproduz o caso A.
- [ ] `npm run motor:sincronizar` seguido de `git status` não mostra diferença na cópia.
- [ ] `npm run verificar` falha quando se altera um arquivo de `packages/motor-custo/src` sem sincronizar.

**Como verificar**
`npm run test -- packages/motor-custo` → `casos.test.ts` com 16 variantes `ok`. `deno test supabase/functions/tests/motor_custo.test.ts` → `ok`. `npm run typecheck && npm run lint` → sem erro. `npm run verificar` → verde.

**Não fazer**
- Não criar caso de referência além dos oito do contrato.
- Não editar arquivos dentro de `supabase/functions/_shared/motor-custo/`.
- Não mexer em `.github/`: a ligação na integração contínua é da E465 e da E475.

### E234 — Criar as funções calcular-custo e comparar-cenarios
- **Fase:** F14 · **Tipo:** borda
- **Depende de:** E033, E042, E046, E052–E058, E061, E067, E155–E157, E185, E211, E212, E222–E225, E233
- **Contrato:** funções de borda `calcular-custo` e `comparar-cenarios` (`plano/contrato/integracoes.md`, seção 2.1); `plano/contrato/motor_de_custo.md` (seções 1, 2, 3.10 e 4); tabelas `simulacao_custo`, `simulacao_item`, `simulacao_comparacao` e domínio `tipo_cenario` (`plano/contrato/dados_09_financeiro_custos.md`); funções `gravar_resultado_simulacao` e `radar_saldo`
- **Arquivos:** `supabase/functions/calcular-custo/index.ts`, `supabase/functions/calcular-custo/schema.ts`, `supabase/functions/calcular-custo/index.test.ts`, `supabase/functions/comparar-cenarios/index.ts`, `supabase/functions/comparar-cenarios/schema.ts`, `supabase/functions/comparar-cenarios/index.test.ts`, `supabase/functions/_shared/custo_entrada.ts`, `supabase/functions/_shared/custo_entrada.test.ts`

**O que fazer**
1. Crie `_shared/custo_entrada.ts` com a função que monta a entrada do motor a partir de uma simulação ou de um corpo de cenário, lendo o banco pelo cliente do usuário.
2. `calcular-custo`, entrada em dois modos: `{ simulacao_id }` ou o corpo completo do cenário (os campos da seção 2 do motor que o usuário informa, mais `empresa_id`, `beneficio_fiscal_id` e `trading_contrato_id` quando houver). O corpo aceita `salvar: { nome }`: com ele, a função cria a simulação. Autenticação de usuário, com `verify_jwt` no padrão.
3. Monte a entrada: regime pela `data_referencia`; alíquotas por NCM; parâmetros com vigência; ICMS do estado do importador; benefício; contrato da trading; antidumping, pelo país de `origem_id` ou por `pais_origem_id` (sem os dois, calcule sem antidumping e avise); câmbio.
4. Chame `calcularCusto` do `@motor-custo`, aplique `anexarOrigens` e acrescente os avisos que dependem do banco.
5. Com `simulacao_id`, grave a entrada completa do motor em `simulacao_custo.entradas` e o resultado pela função do banco `gravar_resultado_simulacao`. Com corpo e `salvar`, insira antes `simulacao_custo` e `simulacao_item`, faça o mesmo e devolva o `simulacao_id` novo (é o que a tela `/simulador/nova` usa, E432). Com corpo e sem `salvar`, só devolva o resultado (é o que o comparador de cotações usa, E415).
6. `comparar-cenarios`, entrada: `{ simulacao_base_id, tipo, variacoes, criterio }` ou, para comparar simulações que já existem, `{ simulacao_ids (de 1 a 12), tipo, criterio }`. No segundo caso não crie simulação: ligue as existentes por `comparacao_id` e calcule só as que não têm resultado; simulação que já está em outra comparação entra como cópia. No primeiro, crie a linha de `simulacao_comparacao`, uma `simulacao_custo` por variação (com os itens copiados da base), calcule cada uma e grave.
7. Escolha a vencedora pelo `criterio`, escreva `recomendacao_md` e `riscos_md` e grave em `simulacao_comparacao`.
8. Escreva os testes com cliente Supabase simulado e respostas gravadas das tabelas.

**Detalhes que não podem faltar**
- Regime: linha de `regime_tributario` vigente na `data_referencia`; o corpo pode forçar `regime` para simular. `versao_formula` da linha tem de existir em `FORMULAS` do motor; senão, 422.
- Estado do ICMS: na importação direta e na conta e ordem, o da empresa (na conta e ordem ela é a adquirente); na encomenda, o da trading (`trading_contrato.uf_desembaraco_id`). A alíquota e o FCP vêm da linha vigente de `icms_uf`.
- Alíquotas do item: `ncm_aliquota` vigente na data, por tributo, com `ex_codigo` nulo; havendo mais de uma linha vigente, a de `vigencia_inicio` mais recente. Sem linha de II para o NCM, a resposta é 422 com o NCM em `fields`; nunca assuma zero. PIS, COFINS, CBS e IBS sem linha própria ficam nulos no item e o motor usa os parâmetros gerais. Adicional da COFINS: quando o NCM começa por um dos prefixos de `COFINS_ADICIONAL_PCT.valor_json`.
- `ipi_residual` do item, nos regimes da transição: verdadeiro só quando a linha de IPI vigente tem `fonte` igual a `lc214` ou `manual`, isto é, incluída por pessoa com a base legal. Linha com `fonte = 'tipi'` não basta, mesmo sem fim de vigência: nesse caso o IPI é zero e sai o aviso de que a lista de produtos com IPI mantido está a conferir.
- `calendario.margem_embarque_dias`: o do corpo ou de `entradas`; sem ele, 10. Entra também em `prazo_total_dias`.
- Parâmetros, inclusive `ICMS_INTERESTADUAL_IMPORTADO_PCT` → `icms_interestadual_importado_pct`: lidos pela função `parametro_fiscal_vigente` (E054), com os nomes de chave da tabela 6 do contrato.
- Antidumping: linha ativa e vigente de `medida_defesa_comercial` cujo `ncm_prefixo` começa o NCM e cujo país é o de origem. Valor e unidade vão para o motor como estão no cadastro (`USD/kg`, `USD/t`, `USD/un`, `pct`), e `taxas_cambio` leva sempre a taxa do dólar.
- Câmbio: monte `taxas_cambio` com uma taxa para cada moeda usada no preço, no frete, no seguro, nas despesas e no antidumping. A da moeda da operação é `simulacao_custo.taxa_cambio`; as outras vêm do corpo ou de `entradas`; a que faltar é a taxa de venda de `cotacao_moeda` do dia útil anterior à `data_referencia` (regra de `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 7.3), com aviso de taxa estimada.
- `preco_inclui_frete` e `preco_inclui_seguro` saem do incoterm: verdadeiro quando `incoterm.frete_por_conta` ou `incoterm.seguro_por_conta` é `vendedor`. O frete real continua exigido no marítimo: sem ele, a resposta traz o aviso do motor sobre o AFRMM.
- Avisos acrescentados aqui, da seção 3.10 do motor: NCM com linha em `ncm_exigencia`; valor acima do saldo de `radar_saldo`; `data_referencia` em regime diferente do regime de hoje; parâmetro usado com `conferido_em` nulo ou com mais de 90 dias; ocupação do contêiner abaixo de 70% ou acima de 100% (soma de `cbm` contra `tipo_conteiner.volume_util_m3` vezes a quantidade); benefício com `riscos_md`.
- Resposta de `calcular-custo`: `{ simulacao_id (nulo quando não gravou), regime, versao_motor, totais, itens, adicoes, desembolsos, avisos, memoria, requestId }`, com o aviso fixo do contrato: o cálculo é estimativa e o valor devido é o da declaração registrada.
- Erros: 401 sem sessão; 404 quando a simulação não existe ou a RLS não deixa ver; 422 para validação, alíquota ausente, regime sem fórmula e `ErroMotor`; 500 sem detalhe interno. Benefício inativo ou fora da vigência é recusado com 422.
- Simulação `aprovada` não é recalculada: `gravar_resultado_simulacao` recusa com `CX093`, e a função confere isso antes de gravar `entradas`.
- Idempotência: criar com `salvar` usa `withIdempotency`; `gravar_resultado_simulacao` substitui o resultado anterior da mesma simulação; `comparar-cenarios` usa `withIdempotency`, para a repetição da chamada não criar comparação em dobro.
- `comparar-cenarios`: `tipo` é um valor do domínio `tipo_cenario`; no máximo 12 variações; o cenário de referência (desembaraço no estado da sede, importação direta; o estado vem de `configuracao_sistema`, chave `estado_sede`) entra sempre. Critérios: `menor_custo` pelo custo líquido total; `menor_prazo` por `prazo_total_dias`; `menor_caixa` pelo desembolso total; `equilibrado` pela soma das posições nos três.
- `recomendacao_md` é texto montado por regra, sem IA: vencedora, diferença para a referência em reais e em percentual, e a frase de que a diferença está dentro da margem de erro quando for menor que `margem_erro_cenarios_pct` de `configuracao_sistema` (padrão 3): aí é empate, a vencedora é a do cenário de referência, se ele estiver no empate, e o texto diz que o custo não decide. `riscos_md` junta o `riscos_md` de cada benefício usado e o aviso "validar com o contador antes de decidir".
- As gravações usam o cliente do usuário: valem as políticas do grupo G20.

**Pronto quando**
- [ ] `deno test supabase/functions/calcular-custo` e `deno test supabase/functions/comparar-cenarios` passam.
- [ ] Teste: com as entradas do caso A servidas pelas tabelas simuladas, `calcular-custo` devolve desembolso `120944.57`.
- [ ] Teste: `data_referencia` em 2027-02-28 usa `PRE_REFORMA` e em 2027-03-01 usa `TRANSICAO_2027`.
- [ ] Teste: corpo com `salvar` cria uma simulação com `entradas` preenchida e devolve o `simulacao_id`; sem `salvar`, nada é gravado.
- [ ] Teste: linha de IPI com `fonte = 'tipi'` dá IPI zero em 2027-03-01, com o aviso; com `fonte = 'lc214'`, o IPI é cobrado.
- [ ] Teste: compra em yuan com frete em dólar usa as duas taxas.
- [ ] Teste: NCM sem alíquota de II devolve 422 com o NCM em `fields`.
- [ ] Teste: parâmetro com `conferido_em` nulo gera aviso, e a memória traz `base_legal` de cada parâmetro.
- [ ] Teste: `comparar-cenarios` com duas variações grava três simulações (a referência e as duas) e uma comparação com `vencedora_id`.
- [ ] Teste: `comparar-cenarios` com `simulacao_ids` compara as existentes, sem criar cenário.
- [ ] Teste: diferença de 2% entre duas variações sai como empate.
- [ ] Teste: a segunda chamada com a mesma chave de idempotência não cria nova comparação.

**Como verificar**
`deno test supabase/functions/calcular-custo supabase/functions/comparar-cenarios` → `ok`. Com `supabase start`, `supabase functions serve`, as cargas da F13 e os dados de demonstração da E220, chame `calcular-custo` com o `simulacao_id` de uma simulação de teste, como usuário `buyer`, e confira:
```sql
SELECT status, versao_motor, custo_total_brl, jsonb_array_length(avisos) AS avisos
  FROM simulacao_custo WHERE id = '<id da simulação>';          -- status = calculada
SELECT count(*) FROM simulacao_item WHERE simulacao_id = '<id>' AND custo_unitario_brl IS NOT NULL;
```

**Não fazer**
- Não refazer conta de tributo na função: toda conta é do motor.
- Não usar IA para escrever a recomendação.
- Não gravar simulação com o cliente de serviço.
- Não criar a tela do simulador: é da F25.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E222: a seção 6 de `integracoes.md` não lista a URL do projeto e a chave anônima que a plataforma injeta nas funções de borda e que o `_shared` do molde usa.
- E225: `integracoes.md` define o erro como `{ code, message, fields?, requestId }` e o molde tem também o campo `contract`.
- E227: o contrato pede "versão" na resposta da função `saude` e não diz de onde ela vem.
- E228: a seção 3 de `integracoes.md` dá a frequência das rotinas semanais e mensais, sem dia nem hora.
- E229: a seção 2 de `motor_de_custo.md` não tem campo para a origem dos parâmetros (vigência, base legal, data de conferência) que o princípio 4 exige na memória; a etapa resolve com `anexarOrigens`, fora da entrada.
- E229 e E232: a seção 3.7 diz que as marcas de tributo recuperável vêm de `tributo` e que CBS e IBS são "parâmetro", mas a entrada não tem campo para isso; a E232 aplica a tabela da seção 3.7 como padrão fixo.
- E231: o contrato não define a base de cálculo do Imposto Seletivo.
- E232: o contrato não diz o que o motor faz com `base_rateio = 'manual'`; o DIFAL na venda a consumidor final de outro estado (`pesquisa/05_portos_estados_incentivos.md`, seções 4 e 7) não entra na conta do benefício.
- E232 e E234: os avisos da seção 3.10 sobre exigência por NCM, saldo do Radar, regime diferente do atual, parâmetro sem conferência e ocupação do contêiner dependem de dados que não estão na entrada da seção 2; o plano os coloca na função `calcular-custo`.
- E234: o contrato diz que `calcular-custo` roda "para uma simulação ou para um processo", mas a entrada só tem `simulacao_id` ou o corpo do cenário; a fórmula do critério `equilibrado` não está definida.
