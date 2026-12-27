# F29 — Segurança, publicação e operação

Objetivo: levar o sistema do banco local para homologação e produção com segredos no lugar certo, publicação por fluxo aprovado, cópia de segurança provada, monitoramento ligado e rotas públicas protegidas. Precisa existir antes: o sistema testado (F27) e documentado (F28), e o projeto Supabase oficial criado na E015. No fim da fase estão prontos: a tabela de variáveis por ambiente; os três ambientes; o front publicado na Vercel no molde do Supply; os fluxos de publicação das funções e de aplicação das migrações; uma restauração provada em projeto de teste; alertas chegando ao time; limite de taxa, assinatura e tamanho de corpo nas rotas públicas e nos webhooks; a revisão de privacidade; o teste de carga leve; e a lista de entrada em produção cumprida. Regra da fase: tudo o que toca produção, segredo, `.github/`, infraestrutura ou custo fica em PR aberta para o dono; o executor prepara, o dono aprova e dispara. Para conferir a fase inteira: `docs/operacao/entrada_em_producao.md` tem todos os itens com evidência e a aprovação do dono.

Contrato desta fase: `plano/contrato/integracoes.md` (seções 1, 3, 4 e 6), `plano/contrato/dados_00_convencoes.md` (seções 6 e 10), `plano/contrato/permissoes.md`, `plano/00_VISAO_E_ARQUITETURA.md` (seções 5 e 8), `plano/README.md` (seção 3, regras 5, 6 e 10) e `pesquisa/08_padroes_do_ecossistema.md` (seções 1.7, 1.8, 6, 7, 9.9 e 9.10).

### E481 — Definir e gravar as variáveis de ambiente e os segredos de cada ambiente
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E012, E015, E029, E227, E228, E287, E468, E476
- **Contrato:** `plano/contrato/integracoes.md` (seção 6, variáveis de ambiente; seção 1, regra de segredo); função de borda `saude`
- **Arquivos:** `docs/operacao/variaveis_por_ambiente.md`, `docs/integracoes/variaveis_de_ambiente.md` (coluna "onde é gravada"), `.env.example`

**O que fazer**
1. Escreva `docs/operacao/variaveis_por_ambiente.md` com uma linha por variável da seção 6 e as colunas: nome; para que serve; obrigatória; onde é gravada; em quais ambientes; quem fornece o valor; como trocar; o que quebra se faltar.
2. Preencha "onde é gravada" pela regra de "Detalhes": variável da Vercel, segredo do Supabase, cofre do banco ou segredo do GitHub.
3. Para cada segredo gerado pela própria empresa, escreva o comando que o dono roda para gerar um valor aleatório de 32 bytes e gravá-lo direto no destino, sem passar por arquivo, PR ou conversa. Destino `supabase secrets`: `CRON_SECRET`, `PROMO_EVENTOS_CRON_SECRET` e os segredos de webhook. Destino cofre do banco (Vault), por `vault.create_secret`: `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`, que nenhuma função de borda lê.
4. Para cada segredo combinado com outro sistema (`PROMO_EVENTOS_<DESTINO>`, `PROMO_EVENTOS_WEBHOOK_SECRETS`, `PROMO_TAREFAS_WEBHOOK_SECRETS`, `ZAPP_MENSAGENS_SECRET`, `GIFTS_LEITURA_KEY`), escreva com qual sistema o valor tem de ser igual.
5. Prepare, no documento, os comandos com o valor em branco: `supabase secrets set NOME=<valor> --project-ref <ref>` para cada segredo do Supabase, a lista para o painel da Vercel e a lista para os ambientes `homologacao` e `producao` do GitHub.
6. Confira `.env.example` com `node scripts/validar-ambiente.mjs` (E012): tem 48 nomes da seção 6 (7 públicos e 41 de servidor), todos sem valor real. Os outros dois, `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`, são só do cofre e não aparecem nele.
7. Copie a coluna "onde é gravada" para `docs/integracoes/variaveis_de_ambiente.md` (E476).
8. Abra a PR com o documento e peça ao dono que grave os valores. Depois que ele gravar, chame `saude` em POST, como administrador, em cada ambiente, e cole na PR a lista de variáveis configuradas, que traz nome e situação, nunca valor.

**Detalhes que não podem faltar**
- Variável da Vercel (ambientes Production e Preview) e `.env.local` na máquina: `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `VITE_APP_NAME`, `VITE_APP_ENV`, `VITE_SENTRY_DSN`, `VITE_ENABLE_DEBUG`, `VITE_MAPA_ESTILO_URL`. Tudo `VITE_` é público: nunca ponha segredo com esse prefixo.
- Segredo do Supabase, obrigatórias: `ALLOWED_ORIGINS`, `CRON_SECRET`, `APP_URL`, `PROMO_EVENTOS_CRON_SECRET`, `PROMO_EVENTOS_WEBHOOK_SECRETS`, `PROMO_EVENTOS_<DESTINO>` (uma por destino ativo em `evento_destinos`), `PROMO_TAREFAS_WEBHOOK_SECRETS`, `PROMO_EVENTOS_CONTRATO`, `PROMO_EVENTOS_ENVELOPE`, `RESEND_API_KEY`, `ALERT_EMAIL_FROM`.
- Segredo do Supabase, opcionais: `ZAPP_MENSAGENS_URL`, `ZAPP_MENSAGENS_SECRET`, `ZAPP_GRUPO_COMEX`, `DEEPSEEK_API_KEY`, `IA_MODELO_TEXTO`, `IA_TETO_USD_MES`, `LOGCOMEX_LOGMANAGER_BASE_URL`, `LOGCOMEX_LOGMANAGER_CLIENT_SECRET`, `LOGCOMEX_WEBHOOK_SECRET`, `LOGCOMEX_BI_API_KEY`, `LOGCOMEX_BI_PRODUCT_SIGNATURE`, `LOGCOMEX_NCM_API_KEY`, `LOGCOMEX_AGENTE_API_KEY`, `LOGCOMEX_AGENTE_ID`, `WONDEV_API_KEY`, `TRADEMO_API_KEY`, `RASTREIO_BASE_URL`, `RASTREIO_API_KEY`, `RASTREIO_WEBHOOK_SECRET`, `PORTAL_UNICO_AMBIENTE`, `PORTAL_UNICO_CLIENT_ID`, `PORTAL_UNICO_CLIENT_SECRET`, `PORTAL_UNICO_ROLE_TYPE`, `COMTRADE_API_KEY`, `APIFY_TOKEN`, `GIFTS_LEITURA_URL`, `GIFTS_LEITURA_KEY`, `SENTRY_DSN_EDGE`. Sem a variável, a fonte ou a função aparece como "não configurada" e o resto funciona.
- `SUPABASE_SERVICE_ROLE_KEY` e `SUPABASE_DB_URL`: confira na documentação do Supabase se a plataforma já entrega as duas às funções de borda; se entregar, não grave de novo. No GitHub, `SUPABASE_DB_URL` entra como segredo dos ambientes `homologacao` e `producao`, para os fluxos da E484.
- Cofre do banco (Vault), obrigatórias: `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`. São lidas só por função do banco; nunca vão para `supabase secrets`, `.env`, Vercel nem GitHub. Sem a primeira, propor e ler conta bancária falham; sem a segunda, criar e validar link público falham.
- Também no cofre: os segredos que o agendamento usa para chamar funções de borda estão listados, por nome, em `docs/operacao/cofre_de_segredos.md` (E029). O dono cria cada um no cofre de cada ambiente com `vault.create_secret`, com o mesmo valor do segredo correspondente do Supabase.
- Trocar `LINK_PUBLICO_PEPPER` invalida todos os links públicos já enviados. Perder ou trocar `DADOS_BANCARIOS_CHAVE` torna ilegíveis as contas bancárias gravadas: o dono guarda uma cópia fora do sistema antes de a primeira conta ser cadastrada. Sem ela, as contas não abrem depois de uma restauração.
- `ALLOWED_ORIGINS` lista só os endereços do front de cada ambiente; nunca `*`. `VITE_ENABLE_DEBUG` é `false` em produção.
- Aprovação do dono: gravar segredo é ato do dono. O executor nunca vê, pede, copia ou escreve valor de segredo. A PR fica aberta.

**Pronto quando**
- [ ] O documento tem os 50 nomes, cada um com o lugar em que é gravado
- [ ] Todo segredo gerado pela empresa tem o comando de geração, sem valor
- [ ] Todo segredo combinado diz com qual sistema tem de bater
- [ ] `.env.example` tem os 48 nomes que não são do cofre e nenhum valor real, e o cofre de cada ambiente tem os segredos listados na E029
- [ ] `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER` não aparecem em `supabase secrets list`, e o dono confirmou por escrito que guardou a cópia da primeira
- [ ] `saude` em homologação e em produção mostra todas as obrigatórias como configuradas
- [ ] Nenhum valor de segredo aparece em arquivo, commit, PR ou log

**Como verificar**
`node scripts/validar-ambiente.mjs` sai com código 0, e a tabela do documento tem uma linha para cada um dos 50 nomes. `supabase secrets list --project-ref <ref>` (rodado pelo dono) mostra os nomes das obrigatórias. A resposta de `saude` em POST lista como configuradas as 13 obrigatórias que as funções leem: as 11 gravadas pelo dono, `SUPABASE_SERVICE_ROLE_KEY` e `SUPABASE_DB_URL`. No banco, rodado pelo dono, `select name from vault.secrets order by 1;` mostra os nomes do cofre, sem valor.

**Não fazer**
- Não gravar valor nenhum: só o nome e o lugar.
- Não criar variável fora da seção 6; se faltar alguma, registre a lacuna.
- Não reaproveitar em homologação um segredo de produção.

### E482 — Criar os ambientes de desenvolvimento, homologação e produção
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E005, E015, E030, E228, E250, E472, E481
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md` (seção 5, diferenças em relação ao molde; seção 8, decisões D-01 e D-02); `plano/contrato/dados_00_convencoes.md` (seções 1 e 6)
- **Arquivos:** `docs/operacao/ambientes.md`, `AGENTS.md` (seção "Banco"), `docs/agentes/banco.md`, `docs/agentes/deploy.md`

**O que fazer**
1. Escreva `docs/operacao/ambientes.md` com a tabela dos três ambientes: desenvolvimento (Supabase CLI local e `npm run dev`; dados das sementes; uso do executor); homologação (projeto Supabase próprio, front em implantação de Preview da Vercel; dados de referência e dados fictícios; uso do dono e do time para aceitar); produção (projeto oficial da E015, front na Vercel a partir de `main`; dados reais).
2. Homologação precisa de um segundo projeto Supabase. A decisão D-01 aprovou o projeto do Comex, não este segundo, que também tem custo: descreva na PR o que é pedido (um projeto dedicado, mesmas extensões da E016) e espere a aprovação do dono. O dono cria o projeto e informa o `ref`.
3. Com o `ref` de homologação, registre em `AGENTS.md`, seção "Banco", os dois projetos, cada um com nome, `ref` e a palavra "produção" ou "homologação".
4. Prepare para o dono a configuração de cada projeto remoto, igual à do local, seguindo `docs/operacao/auth_e_storage.md` (E030): Auth (endereço do site igual a `APP_URL`, endereços de retorno, cadastro aberto desligado, senha mínima de 10 caracteres, convite por e-mail, envio pelo Resend) e os cinco buckets (`documentos`, `fotos`, `importacoes`, `relatorios`, `publico`), todos privados, criados pela migração da E030.
5. Defina a branch `homologacao`: nasce de `main`, só recebe merge de `main` e gera a implantação de Preview da Vercel que aponta para o projeto de homologação. Ela não recebe commit direto.
6. Peça ao dono os dois ambientes do GitHub, `homologacao` e `producao`, o segundo com aprovação obrigatória dele antes de qualquer tarefa rodar.
7. Defina o que roda em cada ambiente: em homologação, as rotinas de fontes pagas ficam desligadas, os destinos de eventos ficam inativos e os e-mails só saem para uma lista interna de teste; em produção, as rotinas ligam na E490.
8. Defina os valores de `VITE_APP_ENV`: `development` (o que a E012 já usa), `staging` para homologação e `production`.

**Detalhes que não podem faltar**
- Aprovação do dono: criar projeto tem custo e é infraestrutura. A PR fica aberta; o executor não cria projeto, não muda plano e não configura painel.
- Se o dono não aprovar o segundo projeto, registre em `PROGRESSO.md`, seção "Decisões pendentes do dono", e siga com homologação na máquina (banco local), sem Preview. As etapas E485, E498 e E499 dependem dessa decisão.
- Homologação nunca recebe cópia de produção com dado bancário, nem contato real de fornecedor.
- As sementes de `supabase/seeds/dev/` (usuários da E031 e demonstração da E220) só rodam no banco local, pelo `[db.seed]`. Em homologação, o time entra por convite, como em produção, e a demonstração só entra se o dono mandar. Em produção, nunca: o fluxo da E484 recusa arquivo de `supabase/seeds/dev/`, `supabase/seeds/e2e/` e `supabase/seeds/carga/` no ambiente `producao`.
- Todo SQL em projeto remoto confere o `ref` antes de rodar (`docs/agentes/banco.md` ganha o roteiro de conferência).
- As branches de agente não geram implantação (E483); só `main` e `homologacao` geram.

**Pronto quando**
- [ ] `docs/operacao/ambientes.md` descreve os três ambientes, com o que roda e que dado tem em cada um
- [ ] `AGENTS.md` lista os dois projetos com `ref` e rótulo
- [ ] A PR pede ao dono, em lista, o que só ele pode criar: projeto de homologação, ambientes do GitHub e configuração de Auth e Storage
- [ ] A regra da branch `homologacao` está escrita
- [ ] A regra do que cada ambiente recebe de carga está escrita no documento

**Como verificar**
Depois da aprovação e da criação pelo dono: `supabase projects list` (rodado pelo dono) mostra os dois projetos; `saude` em GET responde `ok` nos dois; o front de homologação abre com `VITE_APP_ENV = staging`. Antes disso, a verificação é a PR aberta com a lista completa.

**Não fazer**
- Não criar projeto, contratar plano nem ligar complemento pago.
- Não aplicar migração em projeto remoto aqui (E484 e E490).
- Não usar o projeto de produção como homologação.

### E483 — Publicar o front na Vercel no molde do Supply
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E295, E315, E316, E374, E468, E470, E481, E482
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md` (seções 1.8 e 9.9); `plano/00_VISAO_E_ARQUITETURA.md` (seção 5 e decisão D-02); `plano/contrato/integracoes.md` (seção 6, variáveis públicas)
- **Arquivos:** `vercel.json`, `docs/agentes/deploy.md`, `scripts/conferir-csp.mjs` (da E470)

**O que fazer**
1. Leia no molde `Promo_Supply_V2:vercel.json` e `Promo_Supply_V2:docs/agentes/deploy.md`. Crie `vercel.json` com as mesmas três chaves.
2. `git.deploymentEnabled`: `false` para `claude/**`, `copilot/**`, `codex/**`, `devin/**`, `dependabot/**`, `automation/**` e `cursor/**`. Se o dono definiu outro nome para as branches do executor, acrescente o prefixo.
3. `rewrites`: `/(.*)` para `/index.html`, para a aplicação de página única abrir em qualquer rota.
4. `headers` para `/(.*)`: `Content-Security-Policy`, `Content-Security-Policy-Report-Only`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy` e `X-Frame-Options: DENY`.
5. Monte a CSP do Comex a partir da do molde: `default-src 'self'`; `script-src 'self'`; `connect-src` com o endereço do projeto Supabase em `https` e `wss`, o destino do Sentry e o endereço do estilo do mapa; `img-src` com `'self'`, `data:`, `blob:`, o Storage do projeto e as imagens do mapa; `frame-ancestors 'none'`; `base-uri 'self'`; `form-action 'self'`; sem `unsafe-eval`.
6. `headers` próprio para `/publico/(.*)`: `Referrer-Policy: no-referrer`, `X-Robots-Tag: noindex, nofollow` e `Cache-Control: no-store`, porque o token do link vai no endereço.
7. Prepare para o dono a lista do projeto na Vercel: repositório `Promo_Comex_V1`; framework Vite; instalação `npm ci`; build `npm run build`; saída `dist`; versão do Node igual à da E004; branch de produção `main`; variáveis públicas da E481 em Production e em Preview; o time da Vercel em que o projeto fica.
8. Atualize `docs/agentes/deploy.md`: como o front é publicado, como desfazer (voltar à implantação anterior pelo painel), o que cada cabeçalho faz e como mudar a CSP.
9. Depois que o dono criar o projeto e mesclar: confira os cabeçalhos, a abertura direta de uma rota funda e o console sem violação de CSP nas rotas principais.

**Detalhes que não podem faltar**
- Aprovação do dono: a decisão D-02 está fechada: Vercel, com o molde do Supply. Criar o projeto na Vercel continua sendo ato dele, por ser infraestrutura e poder ter custo. A PR fica aberta; merge em `main` passa a ser produção.
- `Permissions-Policy`: o molde nega câmera, microfone, geolocalização, pagamento, USB e bluetooth. A conferência de recebimento no celular (E374, `CameraAnexo`) tira foto: se o componente usa a câmera pelo navegador, a política precisa de `camera=(self)`; se usa campo de arquivo com captura, mantenha a câmera negada como no molde. Confira no código e escreva na PR qual foi o caso.
- Mapa: o MapLibre usa processos de fundo e imagens do servidor do estilo. Confira na documentação do MapLibre as diretivas de CSP que ele exige e inclua só essas, com o endereço de `VITE_MAPA_ESTILO_URL`.
- Comece com a política nova também em `Content-Security-Policy-Report-Only` e só aperte a política efetiva depois de ver o console limpo em homologação.
- Depois de publicar, `ALLOWED_ORIGINS` e o endereço do site no Auth precisam ter o domínio do front (E481 e E482).
- Nenhuma variável de servidor na Vercel: só as sete `VITE_`.

**Pronto quando**
- [ ] `vercel.json` tem as três chaves, com os sete prefixos de branch de agente desligados
- [ ] `scripts/conferir-csp.mjs` passa sobre o `vercel.json`
- [ ] O bloco de `/publico/(.*)` existe com os três cabeçalhos
- [ ] A PR lista o que o dono precisa criar e configurar na Vercel
- [ ] Depois da publicação: uma rota funda abre direto, os seis cabeçalhos chegam e o console não mostra violação de CSP
- [ ] Uma branch `claude/**` enviada ao repositório não gera implantação

**Como verificar**
`node scripts/conferir-csp.mjs` sai com código 0. Depois da publicação pelo dono: `curl -sI https://<domínio>/processos` devolve 200 com `content-security-policy`, `x-frame-options: DENY` e `x-content-type-options: nosniff`; `curl -sI https://<domínio>/publico/cotacao/teste` traz `referrer-policy: no-referrer` e `x-robots-tag`. No navegador, abra `/`, `/processos`, `/processos/mapa`, `/simulador/nova` e `/recebimentos`: console sem violação.

**Não fazer**
- Não criar o projeto, o domínio nem as variáveis na Vercel.
- Não afrouxar a CSP com `*` ou `unsafe-eval` para uma tela funcionar: descubra o endereço exato.
- Não publicar funções nem migrações aqui (E484).

### E484 — Criar o fluxo de publicação das funções de borda e de aplicação das migrações
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E017, E020, E227, E468, E469, E481, E482
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md` (seções 1.6, 1.7 e 7); `plano/contrato/dados_00_convencoes.md` (seção 6, padrão de migração); `plano/README.md` (seção 3, regra 5)
- **Arquivos:** `.github/workflows/deploy-edge-functions.yml`, `.github/workflows/aplicar-migration-prod.yml`, `.github/workflows/ledger-drift.yml`, `supabase/migrations/ledger.json`, `docs/agentes/deploy.md`, `docs/agentes/banco.md`

**O que fazer**
1. Leia no molde `Promo_Supply_V2:.github/workflows/deploy-edge-functions.yml`, `aplicar-migration-prod.yml`, `ledger-drift.yml`, `supabase/migrations/ledger.json` e o trecho de migrações de `Promo_Supply_V2:AGENTS.md`. Copie a estrutura.
2. `deploy-edge-functions.yml`: roda em push em `main` que toque `supabase/functions/**` e por disparo manual com a entrada `ambiente` (`homologacao` ou `producao`). Publica as funções alteradas com o `ref` do ambiente, respeitando o `verify_jwt` de `supabase/config.toml`; inclui as quatro funções do kit; no fim chama `saude` em GET e falha se a resposta não for `ok`. Um grupo de concorrência impede duas publicações ao mesmo tempo.
3. `aplicar-migration-prod.yml`: só por disparo manual, com as entradas `ambiente`, `tipo` (`migracao`, `reversao` ou `carga`), `arquivo` (um arquivo por vez) e `confirmacao`, que tem de ser a palavra `APLICAR`. Passos: conferir que o arquivo existe em `main`; conferir que o `ref` do banco é o do ambiente; para `migracao`, conferir que não há migração anterior sem aplicar; rodar o arquivo em uma transação; conferir que o bloco de prova não levantou erro; atualizar `ledger.json` por commit em PR.
4. `tipo = reversao` roda o arquivo de `supabase/rollbacks/` de mesmo carimbo. `tipo = carga` roda um arquivo de `supabase/seeds/` (as cargas de referência da F13 e as cargas reais de `supabase/seeds/reais/`, da F30). No ambiente `producao`, o fluxo recusa arquivo de `supabase/seeds/dev/`, de `supabase/seeds/e2e/` e de `supabase/seeds/carga/`.
5. `ledger-drift.yml`: semanal e em toda PR que toque `supabase/migrations/**`; compara as migrações aplicadas no banco de produção com os arquivos e com `ledger.json`; diferença falha o fluxo.
6. As tarefas que tocam produção usam o ambiente `producao` do GitHub, que exige a aprovação do dono a cada execução.
7. Os nomes dos segredos de publicação (acesso do Supabase CLI e `ref` do projeto) são os do molde: use exatamente os mesmos, acrescente-os a `.env.example` e à seção 6 de `plano/contrato/integracoes.md`, como manda o critério de borda do `plano/README.md`, e a `docs/operacao/variaveis_por_ambiente.md`.
8. Atualize `docs/agentes/deploy.md` e `docs/agentes/banco.md`: como publicar, como aplicar, como reverter uma função (publicar o commit anterior) e uma migração (arquivo de reversão), e em que ordem.
9. Prove os fluxos em homologação: publique uma função, aplique uma migração de teste e reverta.

**Detalhes que não podem faltar**
- Aprovação do dono: mexe em `.github/` e em produção. A PR fica aberta. O executor nunca dispara fluxo no ambiente `producao`.
- No molde, a migração também é aplicada no merge por um aplicativo do Supabase instalado no GitHub, e o fluxo manual é o caminho de reserva. No Comex, o projeto nasceu com essa integração desligada (E015). Ligá-la é decisão do dono: descreva as duas opções na PR. O padrão deste plano é o fluxo manual, um arquivo por vez, porque mantém a aprovação explícita a cada migração.
- Migração é idempotente e tem bloco de prova: aplicar duas vezes não muda nada e não falha.
- Ordem em produção: migração antes da função que depende dela; função antes do front que a chama.
- O fluxo de PR da E468 continua sem segredo. Só estes fluxos usam segredo, e só dentro dos ambientes do GitHub.
- Nenhum fluxo escreve o valor de um segredo no log; a saída do comando de publicação é filtrada.
- Falha no meio: a transação desfaz a migração; o fluxo termina vermelho e não atualiza `ledger.json`.

**Pronto quando**
- [ ] Os três fluxos existem e passam na conferência de sintaxe
- [ ] Em homologação, uma função foi publicada pelo fluxo e `saude` respondeu `ok`
- [ ] Em homologação, uma migração de teste foi aplicada, registrada em `ledger.json` e revertida
- [ ] Sem a palavra `APLICAR`, o fluxo de migração para antes de tocar o banco
- [ ] `ledger-drift.yml` acusa uma migração aplicada à mão fora do fluxo (prova em homologação)
- [ ] Com o ambiente `producao`, o fluxo recusa um arquivo de `supabase/seeds/dev/` antes de tocar o banco
- [ ] Os documentos de publicação e de banco descrevem os três fluxos
- [ ] A PR está aberta para o dono

**Como verificar**
No GitHub, a aba de fluxos mostra os três. A execução de prova em homologação termina verde, com o endereço colado na PR. Consulta em homologação depois da prova: `select count(*) from supabase_migrations.schema_migrations;` bate com o número de entradas de `ledger.json` daquele ambiente.

**Não fazer**
- Não aplicar nada em produção: a primeira aplicação é a E490, disparada pelo dono.
- Não instalar aplicativo no GitHub nem mudar permissão do repositório.
- Não criar fluxo que aplique várias migrações de uma vez sem a confirmação.

### E485 — Configurar cópia de segurança e provar uma restauração
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E029, E204, E228, E287, E477, E482, E484
- **Contrato:** `plano/contrato/dados_00_convencoes.md` (seções 9 e 10: arquivos no Storage e dado sensível); `pesquisa/08_padroes_do_ecossistema.md` (seções 1.7 e 6)
- **Arquivos:** `docs/operacao/restauracao.md`, `scripts/conferir-restauracao.sql`, `.github/workflows/backup-sentinela.yml`

**O que fazer**
1. Peça ao dono que confira no painel do projeto de produção: se a cópia automática diária está ligada, por quantos dias ela é guardada no plano contratado e se a recuperação a um ponto no tempo está disponível. Escreva a resposta em `docs/operacao/restauracao.md`.
2. Confira na documentação do Supabase se a cópia do banco inclui os arquivos do Storage. Se não incluir, descreva na PR a necessidade de copiar os buckets `documentos` e `fotos` e deixe a escolha do destino para o dono.
3. Crie `scripts/conferir-restauracao.sql`, só de leitura, que devolve: número de tabelas, de políticas, de funções e de visões em `public`; contagem de linhas das tabelas centrais (`processo_importacao`, `pedido_exterior`, `embarque`, `pagamento_exterior`, `fornecedor_exterior`, `fornecedor_dado_bancario`, `importador_nacional`, `embarque_registro`, `relacao_comercial`, `anexo`, `audit_logs`); a última linha de `audit_logs`; as extensões instaladas.
4. Rode o script na origem e guarde a saída.
5. O dono cria um projeto de teste separado e restaura nele a cópia mais recente. Não se restaura por cima de homologação nem de produção.
6. Logo depois de restaurar, antes de qualquer outra coisa, no projeto de teste: desative todos os agendamentos do `pg_cron` e marque todos os destinos de `evento_destinos` como inativos, para a cópia não enviar e-mail, aviso nem evento.
7. Rode `scripts/conferir-restauracao.sql` no projeto de teste e compare com a saída da origem: tudo igual.
8. Prove a chave da conta bancária. Ela fica no cofre do banco (Vault), não nas funções de borda. Confira na documentação do Supabase se o cofre continua legível quando a cópia é restaurada em outro projeto e escreva a resposta. No projeto de teste, o dono grava no cofre a `DADOS_BANCARIOS_CHAVE` da cópia que guarda fora do sistema, no lugar da que veio, e chama `fornecedor_dado_bancario_ler` para uma conta: abre. Com outra chave no cofre, não abre. Isso prova que a cópia guardada serve; sem ela, as contas podem ficar ilegíveis depois de uma restauração. Se ainda não houver conta em produção, faça a prova com uma conta fictícia em homologação e anote.
9. Anote em `docs/operacao/restauracao.md`: data, quem fez, de quando era a cópia (ponto de recuperação), quanto tempo levou (tempo de restauração), o resultado da comparação e o que deu errado.
10. Copie do molde `Promo_Supply_V2:.github/workflows/backup-sentinela.yml` e adapte ao Comex.

**Detalhes que não podem faltar**
- Aprovação do dono: projeto de teste tem custo e é infraestrutura; o fluxo mexe em `.github/`. A PR fica aberta. Quem cria e quem remove o projeto de teste é o dono.
- `LINK_PUBLICO_PEPPER` também fica no cofre. Se for perdido em uma restauração, os links públicos já enviados deixam de valer e são gerados de novo; nenhum dado se perde.
- Nenhuma cópia do banco sai do Supabase para outro lugar (arquivo no repositório, artefato do GitHub, disco de alguém) sem ordem escrita do dono: a regra do ecossistema é que nenhuma informação sai do sistema.
- O projeto de teste restaurado contém dado real. Ele não recebe usuário novo, não tem front apontado para ele e é removido pelo dono depois da prova.
- Se a prova for feita antes da carga real (F30), ela vale como prova do procedimento; repita depois da E496, com dado real, e anote a segunda data.
- Refazer a prova a cada seis meses e depois de qualquer mudança de plano do projeto: escreva a regra no documento.
- Se a restauração falhar, a etapa não está pronta: registre o erro exato em `PROGRESSO.md` e avise o dono.

**Pronto quando**
- [ ] O documento diz se a cópia diária está ligada, a retenção e se o Storage entra na cópia
- [ ] Uma restauração foi feita em projeto de teste separado
- [ ] Os agendamentos e os destinos de eventos foram desativados na cópia antes de qualquer uso
- [ ] A comparação do script entre origem e cópia deu igual
- [ ] A leitura de uma conta bancária na cópia funcionou com a chave guardada
- [ ] O tempo de restauração e o ponto de recuperação estão anotados
- [ ] O dono removeu o projeto de teste

**Como verificar**
`diff saida_origem.txt saida_copia.txt` não mostra diferença. No projeto de teste: `select count(*) from cron.job where active;` devolve 0 e `select count(*) from evento_destinos where ativo;` devolve 0. O documento tem a data e a evidência.

**Não fazer**
- Não restaurar em homologação nem em produção.
- Não exportar cópia do banco para fora do Supabase.
- Não ligar rotina, fonte ou destino de eventos no projeto de teste.

### E486 — Ligar o monitoramento: erros do front, logs das funções, batimentos e alertas ao time
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E028, E223, E227, E228, E267, E268, E269, E294, E316, E454, E477, E481, E484
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md` (seção 6, observabilidade e saúde); tabelas `cron_heartbeats`, `system_alerts`, `dependency_health` e `edge_function_calls` (`plano/contrato/dados_01_base_e_transversais.md`); função de borda `notificacoes-enviar` (`plano/contrato/integracoes.md`); visão `vw_fonte_saude`; regras `FONTE_FALHANDO` e `FONTE_PERTO_DO_TETO` (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5)
- **Arquivos:** `supabase/functions/notificacoes-enviar/index.ts`, `supabase/functions/notificacoes-enviar/alertas_de_sistema.ts`, `supabase/functions/notificacoes-enviar/alertas_de_sistema.test.ts`, o arquivo de telemetria do front criado na E316, `.github/workflows/notifica-falha-main.yml`, `.github/workflows/teste-diario-barramento-kit.yml`, `.github/workflows/monitor-saude.yml`, `docs/operacao/alertas.md`

**O que fazer**
1. Erros do front: com `VITE_SENTRY_DSN` gravada pelo dono, confira que a telemetria da E316 envia o erro com o ambiente (`VITE_APP_ENV`), a versão (o commit) e o identificador de requisição. Antes de enviar, o filtro troca o token dos endereços `/publico/.../<token>` por um marcador e remove qualquer campo de conta bancária.
2. Erros das funções de borda: com `SENTRY_DSN_EDGE`, confira que o registro estruturado da E223 envia os erros com o mesmo identificador de requisição, do navegador até a função.
3. Batimentos: confira que cada rotina da seção 3 de `integracoes.md` (24 nomes) grava em `cron_heartbeats`, rodando à mão as semanais e as mensais, e que `cron_watchdog`, a cada 15 minutos, grava em `system_alerts` quando uma rotina passa do prazo.
4. Entrega dos alertas de sistema ao time: a E268 deixou esse envio para esta etapa. No molde quem envia é a função `alert-dispatcher`, que não está no contrato do Comex. Não crie função nova: copie a lógica de `Promo_Supply_V2:supabase/functions/alert-dispatcher/index.ts` para `supabase/functions/notificacoes-enviar/alertas_de_sistema.ts` e chame-a no fim de cada rodada da `notificacoes-enviar`.
5. O envio lê as linhas de `system_alerts` com `dispatched_at` nulo, reserva cada uma com `dispatch_lease_until`, envia por e-mail aos usuários de papel administrador (Resend, com `ALERT_EMAIL_FROM`) e, quando `ZAPP_GRUPO_COMEX` está configurado, ao grupo de trabalho pelo Zapp (módulo da E269); grava `dispatched_at` e `dispatch_status`; em falha, grava `dispatch_error` e tenta na rodada seguinte.
6. Fontes: confira que as regras `FONTE_FALHANDO` (3 execuções com erro) e `FONTE_PERTO_DO_TETO` (80% do teto mensal) disparam e aparecem na tela `/config/integracoes` e em `/inteligencia/fontes`.
7. Copie do molde e adapte: `notifica-falha-main.yml` (avisa quando um fluxo falha em `main`) e `teste-diario-barramento-kit.yml` (prova diária da rota de eventos com `eventos_rota_testar`).
8. Crie `monitor-saude.yml`: a cada 15 minutos chama `saude` em GET em produção; duas falhas seguidas avisam o dono.
9. Atualize `docs/operacao/alertas.md`: para cada alerta de sistema, quem recebe, por qual canal e o primeiro passo.
10. Prove em homologação: desligue uma rotina por 20 minutos e veja o alerta chegar; force um erro no front e veja no Sentry com o identificador de requisição; force um erro em uma função e veja o mesmo.

**Detalhes que não podem faltar**
- Aprovação do dono: criar o projeto no Sentry, gravar as duas variáveis e os fluxos em `.github/` são atos dele. A PR fica aberta.
- Divergência a relatar na PR: o contrato descreve a `notificacoes-enviar` só com notificações a pessoas; esta etapa acrescenta a ela o envio de `system_alerts`.
- Nada sensível vai para fora: sem corpo de requisição com dado bancário, sem cabeçalho de autenticação, sem token de link público, sem conteúdo de documento. O teste da etapa procura esses campos no que seria enviado.
- Sem `VITE_SENTRY_DSN` e sem `SENTRY_DSN_EDGE` o sistema funciona; os erros ficam só no registro do Supabase.
- Alerta repetido não vira enxurrada: o mesmo alerta de sistema aberto não é reenviado a cada rodada; só volta a ser enviado quando muda de situação.
- Casos do teste `alertas_de_sistema.test.ts`: alerta novo é enviado uma vez; duas rodadas ao mesmo tempo não enviam em dobro (reserva); falha do Resend deixa o alerta para a rodada seguinte, com o erro gravado; sem administrador cadastrado, o alerta fica pendente e nada quebra.
- Quem é "o time": os usuários com papel administrador. O dono pode pedir outra lista; registre a decisão.
- O envio de mapas de código ao Sentry fica fora: exigiria uma credencial de build que o contrato não lista.

**Pronto quando**
- [ ] Um erro forçado no front de homologação aparece no Sentry com ambiente, versão e identificador de requisição, sem token no endereço
- [ ] Um erro forçado em uma função aparece com o mesmo identificador
- [ ] Todas as rotinas da seção 3 têm batimento em `cron_heartbeats` em homologação
- [ ] Uma rotina parada gera linha em `system_alerts` e o aviso chega ao time, uma vez só
- [ ] `deno test supabase/functions/notificacoes-enviar` passa com os quatro casos novos
- [ ] Os três fluxos existem e a PR está aberta
- [ ] `docs/operacao/alertas.md` diz quem recebe cada alerta de sistema

**Como verificar**
`deno test supabase/functions/notificacoes-enviar` termina verde. Em homologação: `select job_name, last_run_at, last_status from cron_heartbeats order by 1;` mostra as rotinas da seção 3, cada uma com data dentro do próprio intervalo (um dia para as diárias, uma semana para as semanais, um mês para as mensais). Depois de parar uma rotina: `select alert_type, severity, dispatch_status, dispatched_at from system_alerts order by created_at desc limit 1;` mostra o alerta com envio concluído. No Sentry, o evento de teste traz a etiqueta do ambiente.

**Não fazer**
- Não criar função de borda nem tabela nova para alertas.
- Não enviar dado de negócio ao Sentry.
- Não ligar aviso por WhatsApp a contato externo: o aviso de sistema é interno.

### E487 — Proteger as rotas públicas e os webhooks: limite de taxa, assinatura e tamanho de corpo
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E221, E222, E224, E225, E249, E253, E264, E279, E280, E281, E470, E484
- **Contrato:** `plano/contrato/integracoes.md` (seção 1, regras; seção 2.4, links públicos; seção 4, webhooks de entrada); limites (`plano/contrato/regras_complementares.md`); funções `criar_link_publico` e `validar_link_publico`; tabelas `link_publico`, `webhook_events` e `security_logs`
- **Arquivos:** `supabase/functions/_shared/limites_publicos.ts`, o `index.ts` de `cotacao-publica`, `pedido-publico`, `processo-publico`, `despesa-publica`, `saude`, `webhook-logcomex`, `webhook-rastreio` e `webhook-portal-unico`, `supabase/functions/tests/protecao_publica.test.ts`, `docs/integracoes/webhooks.md`

**O que fazer**
1. Crie `supabase/functions/_shared/limites_publicos.ts` com os limites de "Detalhes", em um só lugar, e troque os números escritos dentro de cada função (E279 a E281) pela leitura desse arquivo. Use o limite de taxa do molde (`_shared/rate_limit.ts`, função `check_rate_limit`) e a comparação em tempo constante (`timingSafeEqualStr`).
2. Em cada rota pública, na ordem: método aceito; tamanho do corpo pelo cabeçalho, antes de ler; limite por endereço de origem; validação do token com `validar_link_publico`; limite por token; validação do corpo com zod; trabalho.
3. Token inválido, vencido, revogado ou de outro tipo: a mesma resposta (404 com `LINK_INVALIDO`) e o mesmo texto; sem o cabeçalho `x-link-token`, 401. Dez tentativas com token inválido do mesmo endereço em 10 minutos bloqueiam o endereço por 30 minutos: conte com a mesma função de limite, na chave `link_invalido:<endereço>`, e grave uma linha em `security_logs` com `event_type = 'link_publico_bloqueio'`, sem o token.
4. Anexos enviados por link: confira que o arquivo não passa pelo corpo da função e segue os dois passos do `_shared/link_publico.ts` (E279), com endereço assinado de validade curta, tipo conferido pelo conteúdo e nome limpo. Traga para o arquivo único os limites de `plano/contrato/regras_complementares.md`: até 20 MB por arquivo; PDF, JPG, PNG, WEBP, XLSX e DOCX (foto, só JPG, PNG e WEBP); até 5 arquivos por cotação e 10 fotos por envio. As fotos vão em lista, em uma chamada de preparar e uma de confirmar: conta a chamada, não a foto.
5. Webhooks: confira a assinatura antes de ler o corpo como JSON. `webhook-rastreio`: assinatura HMAC do provedor, com `RASTREIO_WEBHOOK_SECRET`. `webhook-logcomex`: segredo combinado, com `LOGCOMEX_WEBHOOK_SECRET`. `webhook-portal-unico`: conforme a documentação oficial (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.10). Sem o segredo configurado, a função recusa tudo.
6. Entrega repetida: a chave de idempotência em `webhook_events` (seção 4 do contrato) faz a segunda entrega devolver 200 sem gravar de novo.
7. `webhook-portal-unico` grava e responde em menos de 3,5 segundos; o processamento vem depois.
8. Respostas: 429 com `Retry-After` no limite de taxa; 413 no corpo grande; 401 na assinatura; nunca pilha de execução, nome de tabela ou texto de erro do banco; sempre o `requestId`.
9. Escreva `protecao_publica.test.ts` com um caso por regra e por rota, e atualize `docs/integracoes/webhooks.md` com os limites.
10. Prove em homologação com um roteiro de chamadas: estouro de leitura, estouro de gravação, corpo grande, token inválido repetido, assinatura errada e entrega repetida.

**Detalhes que não podem faltar**
- Limites do contrato (`plano/contrato/regras_complementares.md`), iguais nas quatro rotas de link: leitura 30 por minuto por token, gravação 6 por minuto por token, corpo JSON de 200 kB; `processo-publico` não grava. Limites desta etapa, que o contrato não fixa e o dono pode mudar no arquivo único: 60 requisições por minuto por endereço nas rotas de link e em `saude` por GET; webhooks, 600 por minuto por origem e corpo de 2 MB.
- As funções do kit (`eventos-inbox`, `tarefas-inbox`, `tarefas-api`, `eventos-despachante`) não são editadas. Aqui só se confere que recusam chamada sem a assinatura `x-webhook-signature` (HMAC de `x-timestamp` mais o corpo, janela de 5 minutos) ou sem `x-cron-secret`.
- A forma de assinatura do webhook da Logcomex é NÃO VERIFICADA: fica como "a conferir na contratação" e é revista na E496.
- Os links de processo e de despesa continuam desligados por padrão (decisão D-08), pelas chaves `link_publico_processo_ativo` e `link_publico_despesa_ativo` de `configuracao_sistema`: desligado responde igual a token inválido, 404 `LINK_INVALIDO`, e conta nas tentativas do mesmo jeito.
- CORS das rotas públicas: só a origem de `APP_URL`. Webhook não responde a CORS.
- O endereço de origem vem do cabeçalho que a plataforma preenche; não confie em valor que o cliente pode forjar sem conferir como a plataforma o entrega.
- A E030 não fixou tamanho máximo por bucket: o limite de 20 MB por arquivo vale na função, pelo arquivo único.
- Aprovação do dono: a mudança chega a produção pela publicação das funções (E484). A PR fica aberta.

**Pronto quando**
- [ ] Os limites estão em um arquivo só e as oito funções o usam
- [ ] Cada rota pública tem teste de limite de leitura, de gravação, de corpo e de token inválido repetido
- [ ] Cada webhook tem teste de sem assinatura, assinatura errada, sem segredo configurado e entrega repetida
- [ ] Dez fotos em um envio passam, e a sétima gravação no mesmo minuto recebe 429
- [ ] O bloqueio por tentativas grava em `security_logs`
- [ ] Nenhuma resposta de erro traz detalhe interno
- [ ] O roteiro de homologação foi executado e o resultado está na PR

**Como verificar**
`deno test supabase/functions/tests/protecao_publica.test.ts` termina verde. Em homologação: 31 leituras seguidas de `cotacao-publica` com o mesmo token devolvem 429 na última, com `Retry-After`; um corpo de 300 kB devolve 413; `select event_type, severity from security_logs order by created_at desc limit 1;` mostra o bloqueio depois das tentativas com token inválido.

**Não fazer**
- Não editar as funções do kit.
- Não criar captcha nem serviço externo de proteção sem decisão do dono.
- Não registrar em log o token, a assinatura nem o corpo recebido.

### E488 — Revisar privacidade e retenção: dados bancários, anexos, logs e exportações
- **Fase:** F29 · **Tipo:** infra
- **Depende de:** E026, E035, E039, E075, E182, E191, E192, E204, E205, E228, E282, E470, E486, E487
- **Contrato:** `plano/contrato/dados_00_convencoes.md` (seção 3, exportação e "nada é apagado"; seção 10, dado sensível); grupos G08, G13, G23, G24 e G26 (`plano/contrato/permissoes.md`); tabelas `excecao_exportacao`, `anexo`, `integracao_chamada_log` e `link_publico` (`plano/contrato/dados_01_base_e_transversais.md`); `pesquisa/08_padroes_do_ecossistema.md` (seções 9.1 e 9.10)
- **Arquivos:** `docs/operacao/privacidade_e_retencao.md`, `supabase/tests/privacidade.test.sql`

**O que fazer**
1. Escreva `docs/operacao/privacidade_e_retencao.md` com um inventário: para cada tabela e bucket que guarda dado sensível ou de pessoa, o que guarda, quem lê (pelo grupo de `permissoes.md`), como é protegido e por quanto tempo fica.
2. Dados bancários: confira que `fornecedor_dado_bancario.conta` está cifrada; que a leitura só acontece por `fornecedor_dado_bancario_ler`, com registro em `audit_logs`; que o gatilho de auditoria não copia a coluna; que o anexo de carta bancária e de câmbio segue G08 e G19. Liste os usuários de produção com papel financeiro, diretor e administrador, para o dono confirmar um por um.
3. Anexos: todos os buckets privados; acesso por endereço assinado de validade curta; `compartilhavel = true` só no que o dono do processo marcou; anexo que entrou por link fica ligado ao link (`enviado_por_link_id`).
4. Logs: `integracao_chamada_log` sem corpo e sem cabeçalho de autenticação; `webhook_events.request_headers` sem assinatura, sem `x-cron-secret` e sem `authorization`; `security_logs` com endereço de origem só pelo tempo da política; `assistente_consulta` guarda a pergunta do usuário e é lida só por ele e pelo administrador.
5. Bruto das fontes: `fonte_item_bruto.payload` pode trazer e-mail e telefone de empresa consignatária vindos de fonte paga. Registre no inventário e confira que nenhuma tela mostra esses campos fora do contexto da inteligência.
6. Exportações: confira que `excecao_exportacao` está vazia em produção, que `exportar-relatorio` recusa sem exceção e que toda exportação feita fica em `audit_logs`. Escreva o roteiro de como a exceção é concedida e revogada em `/config/usuarios` (E453), com a autorização escrita do dono anexada, motivo e prazo.
7. Links públicos: liste os links ativos, com validade e último acesso; os de validade longa ou sem uso vão para o dono decidir revogar.
8. Escreva a tabela de retenção em duas partes. **Executada:** `rotina_limpar_infra` (E191, domingo às 3h) apaga, com mais de 180 dias, `fonte_item_bruto` já processado, `integracao_chamada_log`, `edge_function_calls` e `webhook_events`; confira no banco local que ela só toca nessas quatro e que está agendada. **Sem prazo no contrato:** histórico de `dependency_health`, `security_logs` e `assistente_consulta` não são limpos; proponha prazo e motivo, com a coluna "prazo decidido" em branco para o dono.
9. Crie `supabase/tests/privacidade.test.sql` com as conferências dos passos 2 a 6 que cabem em teste.

**Detalhes que não podem faltar**
- Nenhum dado de negócio é apagado. A única limpeza é a de `rotina_limpar_infra`, com o prazo e as quatro tabelas do contrato; esta etapa não cria outra rotina e não muda o prazo. Ampliar a limpeza é mudança de contrato, decidida pelo dono.
- Não escreva prazo legal de guarda de documento fiscal ou aduaneiro: a pesquisa não cobre. A linha fica "a conferir com o contador e com o despachante".
- Documentos do processo, declarações, notas e trilha de auditoria não entram em proposta de descarte.
- Dado de pessoa no sistema: contatos de fornecedores e de parceiros, usuários e quem respondeu por link. O inventário diz onde cada um está e quem vê.
- O que a revisão achar fora do contrato (campo sensível em tabela principal, log com corpo, bucket público sem motivo) é corrigido em PR própria, aberta para o dono, com teste.
- Aprovação do dono: a lista de quem tem papel sensível e a política de retenção são decisões dele. A PR fica aberta.

**Pronto quando**
- [ ] O inventário cobre dados bancários, anexos, logs, bruto das fontes, exportações e links públicos
- [ ] O teste `privacidade.test.sql` passa
- [ ] A lista de usuários com papel financeiro, diretor e administrador está na PR para confirmação
- [ ] `excecao_exportacao` está vazia em produção, ou cada linha tem a autorização escrita anexada
- [ ] O teste prova que `rotina_limpar_infra` apaga linha de 181 dias das quatro tabelas, mantém a de 179 e não toca em tabela de negócio
- [ ] A tabela de retenção separa o que já é executado do que espera decisão do dono
- [ ] Nenhum achado crítico ficou sem PR

**Como verificar**
`supabase db reset && npm run teste:banco` mostra `privacidade.test.sql` verde. Em produção, por consulta de leitura aprovada: `select count(*) from excecao_exportacao where revogada_em is null and valida_ate > now();` devolve 0. `select count(*) from storage.buckets where public;` devolve 0.

**Não fazer**
- Não apagar nem truncar tabela de log à mão.
- Não conceder nem revogar exceção de exportação.
- Não ler conta bancária real para testar: use o banco local.

### E489 — Fazer o teste de carga leve e ajustar índices
- **Fase:** F29 · **Tipo:** teste
- **Depende de:** E099, E186, E188, E191, E194, E195, E196, E206, E234, E267, E279, E467, E482
- **Contrato:** visões e funções de `plano/contrato/dados_11_visoes_e_funcoes.md`; índices declarados nas tabelas de `plano/contrato/dados_04_inteligencia.md`, `dados_06_processo.md` e `dados_07_logistica.md`; rotinas da seção 3 de `plano/contrato/integracoes.md`
- **Arquivos:** `supabase/seeds/carga/gerar_volume.sql`, `carga/consultas.sql`, `carga/cenario.yml`, `package.json` (script `teste:carga`), `docs/operacao/teste_de_carga.md`, `supabase/migrations/<carimbo>_indices_pos_carga.sql`, `supabase/rollbacks/<carimbo>_revert_indices_pos_carga.sql`

**O que fazer**
1. Crie `gerar_volume.sql`, com dados fictícios gerados por série: 300 processos espalhados pelas 14 etapas, com itens, checklist, marcos e documentos; 60 embarques com contêineres e 50.000 eventos de rastreio; 200.000 linhas em `embarque_registro` de 50 importadores e 3.000 fornecedores; 160.000 linhas em `homologacao_anatel` (o tamanho da base aberta, segundo `pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A14); 100.000 linhas em `atividade`; 5.000 alertas.
2. Rode só no banco local ou em homologação. O script aborta em produção.
3. Em `carga/consultas.sql`, meça com `EXPLAIN (ANALYZE, BUFFERS)`, com sessão de comprador: `vw_kanban_processo` inteira; `vw_painel_contadores`; `vw_excecoes`; `vw_minhas_pendencias`; `vw_processo_prazos`; `vw_conteiner_free_time`; `vw_pagamento_agenda`; `vw_importador_fornecedores` de um importador; `embarque_registro` com período, importador e texto na descrição, paginado; `vw_matriz_importador_fornecedor`; `resolucao_entidade_fila` ordenada por registros afetados; `busca_global` com um código, um nome e um NCM.
4. Meça as rotinas: `processar_itens_brutos` com lote de 1.000; `consolidar_relacoes_comerciais` de um importador e de todos; `rotina_avaliar_alertas`; `rotina_fechar_dia`.
5. `carga/cenario.yml` (Artillery, como no molde): 20 usuários por 5 minutos alternando Kanban, detalhe do processo, explorador de embarques, `calcular-custo` e a leitura de `cotacao-publica`.
6. Limites: consulta de tela com percentil 95 até 300 ms no banco; chamada pela rede com percentil 95 até 1 s; nenhuma resposta 5xx; cada rotina termina em menos da metade do seu intervalo de agenda.
7. Para cada consulta acima do limite: leia o plano, ache a leitura sequencial ou a ordenação cara e proponha o índice. Crie a migração `indices_pos_carga` com `CREATE INDEX IF NOT EXISTS`, o comentário do motivo e o bloco de prova; crie a reversão.
8. Rode de novo os assessores de desempenho do Supabase (E206): chave estrangeira sem índice e política que chama `auth.uid()` linha a linha entram na lista de correção.
9. Escreva `docs/operacao/teste_de_carga.md`: volume, medida antes e depois de cada consulta, índices criados e o que ficou acima do limite.

**Detalhes que não podem faltar**
- Índice além do contrato é permitido aqui, com justificativa. Liste na PR cada índice novo e o plano de execução antes e depois, como divergência do contrato a relatar.
- Não remova índice do contrato, mesmo sem uso no teste: liste para o dono.
- A medição roda com RLS ligada e com usuário comum, não com o papel de serviço: a política faz parte do custo.
- A migração de índices chega a produção: a PR fica aberta para o dono.
- Em tabela grande de produção, criar índice trava escrita: escreva na PR que a aplicação é em horário sem uso.
- Dado fictício: nomes gerados, nenhum CNPJ real, nenhuma cópia de produção.

**Pronto quando**
- [ ] O volume foi gerado e as contagens batem com o passo 1
- [ ] As doze consultas e as quatro rotinas foram medidas e estão no documento
- [ ] O cenário de 20 usuários terminou sem 5xx
- [ ] Cada consulta acima do limite tem índice proposto ou explicação
- [ ] A migração de índices tem reversão e passa no `supabase db reset`
- [ ] Os assessores de desempenho não apontam chave estrangeira sem índice

**Como verificar**
`supabase db reset && psql "<banco local>" -f supabase/seeds/carga/gerar_volume.sql` termina sem erro; `select count(*) from embarque_registro;` devolve 200000. `npm run teste:carga` imprime o resumo com percentil 95 e zero erro. O documento mostra a tabela de antes e depois.

**Não fazer**
- Não rodar carga em produção.
- Não mudar regra de visão ou de função para ganhar tempo: se a consulta precisa mudar, relate.
- Não mesclar a PR.

### E490 — Cumprir a lista de entrada em produção
- **Fase:** F29 · **Tipo:** preparo
- **Depende de:** E015, E206, E220, E250, E285, E287, E468, E469, E470, E480, E481, E482, E483, E484, E485, E486, E487, E488, E489
- **Contrato:** `plano/README.md` (seção 3, regras 5, 8 e 10); `plano/00_VISAO_E_ARQUITETURA.md` (seção 8, decisões do dono); `plano/contrato/integracoes.md` (seções 3 e 5.1)
- **Arquivos:** `docs/operacao/entrada_em_producao.md`, `supabase/seeds/reais/00_grupo_e_empresa.sql`, `PROGRESSO.md`

**O que fazer**
1. Crie `docs/operacao/entrada_em_producao.md` com a lista de "Detalhes". Cada item tem: o que conferir, como conferir, a evidência e quem conferiu.
2. Liste as PRs abertas para o dono, na ordem em que precisam ser mescladas, com o que cada uma libera.
3. Peça ao dono que dispare, pelo fluxo da E484, com o ambiente `producao`, nesta ordem: as migrações, uma por vez, na ordem do carimbo; a carga `supabase/seeds/reais/00_grupo_e_empresa.sql`, que cria o grupo em `organizations` e a empresa em `tenants` com o nome, o CNPJ e a UF informados pelo dono, repetível pelo CNPJ; depois as cargas de referência de `supabase/seeds/` (as da E210 à E219, os feriados da E220 e o guia da E479), uma por vez, na ordem do nome do arquivo. Acompanhe cada execução e anote o resultado.
4. Depois das migrações, confira no banco de produção, só com leitura: o `ref`; as extensões; o número de tabelas, políticas, funções e visões igual ao do banco local; as contagens de cada carga iguais às declaradas na etapa da carga.
5. Peça a publicação das funções (E484) e do front (E483). Confira `saude` em GET e em POST.
6. Confira os agendamentos: as rotinas da seção 3 de `integracoes.md` (24 nomes) estão no `pg_cron` de produção, com as fontes pagas e opcionais desligadas.
7. Primeiro acesso: o dono cria o primeiro usuário administrador, ligado ao grupo e à empresa do passo 3 (perfil, papel `admin` e vínculo com a empresa, como a semente da E031 faz no banco local); os demais são convidados depois, pela tela `/config/usuarios` (E499).
8. Faça a prova de fumaça em produção, só de leitura e de tela: entrar, abrir o painel vazio com o roteiro de primeiros passos, abrir o Kanban vazio com as 14 colunas, abrir `/conhecimento` e um artigo, abrir `/ferramentas/ncm`, abrir `/inteligencia/fontes`.
9. Preencha o documento, cole as evidências e peça ao dono a decisão de seguir ou não seguir, por escrito na PR.

**Detalhes que não podem faltar**
- Itens da lista: (1) decisões D-01 a D-14 fechadas (`plano/00_VISAO_E_ARQUITETURA.md`, seção 8) e refletidas no sistema: `alcada_pagamento_usd` em 0, links de parceiro desligados, nenhuma exceção de exportação, `recebimento_modo` em `comex`; a modalidade (D-12) sai na E497; (2) PRs do dono mescladas na ordem; (3) migrações aplicadas e sem divergência no `ledger-drift`; (4) cargas de referência com contagem conferida; (5) variáveis obrigatórias configuradas, pela resposta de `saude`; (6) 57 funções publicadas; (7) todas as rotinas da seção 3 agendadas, com o primeiro batimento das que rodam todo dia ou mais vezes e, das semanais e mensais, uma execução à mão ou a data da próxima; (8) Auth e Storage configurados; (9) front publicado com os cabeçalhos; (10) revisão de segurança sem achado crítico aberto; (11) cópia de segurança ligada e restauração provada; (12) monitoramento ligado e alerta de teste recebido; (13) rotas públicas protegidas; (14) revisão de privacidade feita; (15) teste de carga dentro dos limites; (16) exportação desligada, com `excecao_exportacao` vazia; (17) links públicos de processo e de despesa desligados; (18) fontes pagas desligadas; (19) nível de integração com o ecossistema declarado, com os destinos de eventos no estado correspondente; (20) plano de volta escrito; (21) `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER` no cofre do banco de produção e a cópia da primeira guardada pelo dono; (22) pessoas para pagar definidas: quem propõe a conta, quem a verifica e um diretor para a segunda aprovação de todo pagamento, ou o aviso escrito de que nenhum pagamento ao exterior sai até haver as pessoas.
- Plano de volta: front, voltar à implantação anterior; função, publicar o commit anterior; migração, rodar o arquivo de reversão pelo fluxo; e o critério para abortar a entrada (migração que falha, `saude` que não responde `ok`, erro em tela da prova de fumaça).
- Aprovação do dono: toda ação em produção desta etapa é disparada por ele. O executor prepara, acompanha e confere. Nenhum SQL é rodado à mão em produção.
- O grupo e a empresa precisam existir antes das cargas de referência, porque várias delas gravam para a empresa mais antiga de `tenants` (etapas do Kanban, regras de alerta, modelos de lista, parâmetros do sistema). Por isso essas duas linhas entram aqui; os dados de importação da empresa (regime, Radar, habilitações) entram na E491.
- Produção não recebe a carga de demonstração nem processo de teste: a numeração `IMP-AAAA-NNNN` começa na primeira importação de verdade. O piloto fictício roda em homologação (E498).
- Nenhuma integração com outro sistema liga aqui: o sistema entra no nível 0, e o pagamento ao fornecedor é lançado à mão no Finance (decisão D-03).
- "Pronto" quer dizer: PR mesclada, publicação confirmada e comportamento conferido. Nunca escreva "conferido" sem ter conferido.

**Pronto quando**
- [ ] O documento tem os vinte e dois itens, cada um com evidência
- [ ] As migrações e as cargas de referência estão aplicadas em produção, com contagem conferida
- [ ] `saude` responde `ok` e mostra as obrigatórias configuradas
- [ ] As rotinas diárias e mais frequentes têm batimento em produção, e as semanais e mensais estão agendadas
- [ ] A prova de fumaça passou nas seis telas
- [ ] O dono escreveu na PR a decisão de seguir
- [ ] `PROGRESSO.md` registra a data da entrada em produção

**Como verificar**
Em produção, por leitura: `select count(*) from pg_tables where schemaname = 'public';` e `select count(*) from pg_policies where schemaname = 'public';` batem com os números do banco local; `select count(*) from kanban_etapa where ativo;` devolve 14; `select count(*) from regra_alerta;` devolve 49 (uma empresa); `select valor from configuracao_sistema where chave = 'alcada_pagamento_usd';` devolve `0`; `select jobname, active from cron.job where jobname like 'comex-%' order by 1;` mostra todos os jobs da E228 e da E250. `curl -s https://<ref>.supabase.co/functions/v1/saude` devolve `ok` e a versão.

**Não fazer**
- Não disparar fluxo no ambiente `producao` nem rodar SQL à mão em produção.
- Não carregar aqui outro dado real além do grupo e da empresa do passo 3: habilitações, parceiros, importadores, fábricas e produtos entram na F30.
- Não ligar fonte paga, link público de parceiro nem destino de eventos: pelas decisões fechadas, os três ficam desligados até o dono mandar ligar.

## Anotações de quem escreveu a fase

Pontos ainda sem resposta no contrato. O executor relata na PR o que encontrar.

- E481 e E484: a seção 6 de `plano/contrato/integracoes.md` não lista os segredos do GitHub usados pelos fluxos de publicação; a E484 manda usar os nomes do molde e acrescentá-los à seção 6.
- E486: a descrição de `notificacoes-enviar` no contrato não fala em `system_alerts`; a etapa pôs o envio dentro dela.
- E487: o contrato não fixa limite por endereço de origem, bloqueio por tentativas nem limite dos webhooks; os valores são desta etapa.
- E485: o contrato não trata de cópia de segurança dos buckets do Storage.
