# F01 — Supabase: projeto, molde do ecossistema e base de segurança

Objetivo: banco com a base do molde `Promo_Supply_V2` (multiempresa, perfis, papéis, auditoria, notificações, observabilidade) e com o kit do ecossistema instalado (acessos, eventos, tarefas, chaves mestras), antes de qualquer tabela de negócio. Precisa da F00 pronta: banco local, pgTAP, Deno, integração contínua e `PROGRESSO.md`. No fim, o banco local sobe do zero com `npx supabase db reset`, um usuário de cada papel entra, o teste de rota do barramento passa e os testes da base ficam verdes. Nesta fase nada é aplicado na nuvem: toda migração roda e é testada no banco local; o projeto da nuvem (E015) só nasce com aprovação do dono e fica sem aplicação automática de migração até a E491. Para conferir a fase inteira: `npx supabase db reset && npm run verificar`, e `npm run verificar:contrato` mostrando 37 tabelas, 1 função e 4 funções de borda prontas.

Contrato desta fase: `plano/contrato/dados_00_convencoes.md`, `plano/contrato/dados_01_base_e_transversais.md` (parte A), `plano/contrato/permissoes.md`, `plano/contrato/integracoes.md` (seções 1, 5 e 6) e `pesquisa/08_padroes_do_ecossistema.md` (seções 2, 3, 4, 6 e 9). Onde ler o molde e o kit: `docs/agentes/pre_requisitos.md`.

### E015 — Criar o projeto Supabase do Promo Comex e registrar o ref oficial (exige aprovação do dono: custo)
- **Fase:** F01 · **Tipo:** infra
- **Depende de:** E005, E014
- **Contrato:** `plano/contrato/dados_00_convencoes.md`, seção 1 (projeto próprio e `ref` oficial em `AGENTS.md`); decisão D-01 de `plano/00_VISAO_E_ARQUITETURA.md`
- **Arquivos:** `docs/operacao/projeto_supabase.md`, `AGENTS.md`, `PROGRESSO.md`

**O que fazer**
1. Escreva `docs/operacao/projeto_supabase.md` com o pedido ao dono: nome do projeto (`promo-comex-v1`), organização na Supabase, região, plano, versão maior do Postgres (a mesma que `npx supabase status` mostra no banco local) e as opções de criação da lista abaixo.
2. Abra a PR com esse arquivo, marque "aguarda o dono: custo e infraestrutura" e registre em `PROGRESSO.md`, na seção "Aguardando o dono".
3. Espere a aprovação escrita do dono na PR. Quem cria o projeto é o dono, no painel da Supabase. O executor só cria se o dono mandar por escrito na PR.
4. Com o projeto criado, receba do dono o `ref` (20 caracteres) e a região.
5. Crie `AGENTS.md` na raiz (em branch e PR novas, se a sessão já for outra) com uma só seção, "Projeto Supabase oficial": o `ref`, a região, o endereço `https://<ref>.supabase.co` e a regra "antes de rodar qualquer SQL fora do banco local, conferir que o `ref` de destino é este".
6. Complete `docs/operacao/projeto_supabase.md` com o que foi criado, a data e quem criou, e mova a decisão D-01 para resolvida em `PROGRESSO.md`.

**Detalhes que não podem faltar**
- Esta etapa cria projeto e tem custo mensal: a PR fica aberta para o dono. O valor não está em `pesquisa/`; escreva na PR o plano escolhido e o preço lido na página de preços da Supabase no dia, marcado "a conferir pelo dono".
- Região: a mesma do projeto do Supply; a pesquisa não registra qual é, o dono informa.
- Opções de criação: tabelas novas sem exposição automática à API de dados (é o padrão da Supabase para projeto novo desde 30/05/2026, segundo o registro de mudanças dela); integração do GitHub com o projeto desligada, porque ligada ela aplicaria migração em produção a cada mescla (o fluxo de aplicação nasce na E491).
- A senha do banco é gerada e guardada pelo dono. Não entra em repositório, PR, log nem conversa.
- O `ref` não é segredo. As chaves são: nenhuma chave entra no repositório; os segredos de cada ambiente são da E488.
- Não rode `supabase link`, `supabase login` nem comando com `--remote`.
- As etapas E016 a E032 rodam no banco local e não esperam esta PR.

**Pronto quando**
- [ ] A PR está aberta com o pedido, o custo estimado e a marca de espera pelo dono.
- [ ] Depois da aprovação: `AGENTS.md` tem o `ref`, a região e a regra de conferência.
- [ ] `docs/operacao/projeto_supabase.md` registra plano, região, versão do Postgres, data e quem criou.
- [ ] Nenhuma chave nem senha aparece no repositório ou na PR.
- [ ] `PROGRESSO.md` mostra D-01 resolvida.

**Como verificar**
`grep -E -c '[a-z0-9]{20}\.supabase\.co' AGENTS.md` → `1`. `curl -s -o /dev/null -w '%{http_code}\n' https://<ref>.supabase.co/rest/v1/` → devolve um código HTTP (sem chave, `401`), e não erro de nome não encontrado.

**Não fazer**
- Não criar o projeto sem a aprovação escrita do dono.
- Não aplicar migração na nuvem nem criar os ambientes de homologação e desenvolvimento (E489, E491).
- Não escrever o restante de `AGENTS.md` nem `CLAUDE.md` (E479).

### E016 — Habilitar as extensões: pgcrypto, pg_trgm, unaccent, pg_cron, pg_net, pgtap e supabase_vault
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E005, E010
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md`, seção 5 (extensões); `plano/contrato/dados_00_convencoes.md`, seções 6 e 9
- **Arquivos:** `supabase/migrations/<carimbo>_extensoes.sql`, `supabase/rollbacks/<carimbo>_revert_extensoes.sql`, `supabase/tests/extensoes.test.sql`

**O que fazer**
1. Crie o arquivo com `npx supabase migration new extensoes` (o CLI gera o carimbo; nunca digite o carimbo à mão).
2. Escreva `create schema if not exists extensions;` e sete `create extension if not exists`, sem cláusula de versão: `pgcrypto`, `pg_trgm`, `unaccent`, `pgtap` e `pg_net` com `with schema extensions`; `pg_cron` com `with schema pg_catalog`; `supabase_vault` com `with schema vault`.
3. Feche a migração com o bloco `do $prova$ ... $prova$`, que levanta exceção se alguma das sete não estiver em `pg_extension`.
4. Crie a reversão: `drop extension if exists` só para `pg_trgm`, `unaccent` e `pgtap`, com comentário dizendo por que as outras quatro ficam (a plataforma depende delas).
5. Crie `supabase/tests/extensoes.test.sql` com os casos abaixo.
6. Rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Esta é a primeira migração e já segue a seção 6 de `plano/contrato/dados_00_convencoes.md`: repetível, com prova e com reversão. O modelo formal nasce na E017.
- Se o banco recusar o esquema indicado para alguma extensão, use o esquema da migração equivalente do molde (`grep -rn 'create extension' supabase/migrations` no clone do Supply) e registre na PR.
- As funções das extensões ficam no esquema `extensions`. Dentro de função com `set search_path = public, pg_temp`, chame com o esquema: `extensions.unaccent(...)`, `extensions.digest(...)`, `extensions.similarity(...)`; em índice, `extensions.gin_trgm_ops`. `gen_random_uuid()` é nativa e não precisa de esquema.
- Avisos do registro de mudanças da Supabase que não estão em `pesquisa/`: versão explícita em `create extension` é ignorada desde 05/08/2026; o `pg_net` 1.0.0 deixa de dar acesso a `PUBLIC` no esquema `net`. Rotina que roda como `postgres` continua funcionando. Nunca dê `grant` do esquema `net` a `anon` ou a `authenticated`.
- Esta etapa não agenda rotina (E228), não grava segredo no cofre (E029) e não cria configuração de busca.
- Casos do teste: `has_extension` das sete; `extensions.unaccent('ação')` devolve `acao`; `extensions.similarity('yiwu higift', 'yiwu hi gift')` é maior que 0,5; `encode(extensions.digest('a', 'sha256'), 'hex')` tem 64 caracteres; `select count(*) from cron.job` roda sem erro; existem os esquemas `net` e `vault`.

**Pronto quando**
- [ ] `npx supabase db reset` aplica a migração do zero, duas vezes seguidas, sem erro.
- [ ] As sete extensões aparecem em `pg_extension`.
- [ ] O teste passa com os seis grupos de casos.
- [ ] A reversão existe e não remove `pgcrypto`, `pg_net`, `pg_cron` nem `supabase_vault`.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → tudo verde. Consulta: `select count(*) from pg_extension where extname in ('pgcrypto','pg_trgm','unaccent','pg_cron','pg_net','pgtap','supabase_vault');` → `7`.

**Não fazer**
- Não habilitar extensão fora da lista.
- Não criar tabela, função própria nem agendamento.

### E017 — Criar o padrão de migração (modelo com prova e reversão) e os gatilhos padrão de updated_at e autoria
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E016
- **Contrato:** `plano/contrato/dados_00_convencoes.md`, seções 2, 3, 5, 6 e 7; exemplo do molde em `pesquisa/08_padroes_do_ecossistema.md`, seção 9.8
- **Arquivos:** `docs/banco/padrao_de_migracao.md`, `docs/banco/modelos/migracao.sql`, `docs/banco/modelos/reversao.sql`, `docs/banco/modelos/teste.test.sql`, `supabase/migrations/<carimbo>_gatilhos_padrao.sql`, `supabase/rollbacks/<carimbo>_revert_gatilhos_padrao.sql`, `supabase/tests/gatilhos_padrao.test.sql`

**O que fazer**
1. Crie a migração `gatilhos_padrao` com a função de gatilho `public.comex_marcar_atualizacao()`: em `UPDATE`, grava `new.updated_at := now()`, `new.updated_by := coalesce(auth.uid(), new.updated_by)` e restaura `new.created_at := old.created_at` e `new.created_by := old.created_by`. Use `set search_path = public, pg_temp` e tire a execução de `public`, `anon` e `authenticated`.
2. Escreva `docs/banco/modelos/migracao.sql`: o esqueleto de uma tabela `[PADRAO]`, na ordem de blocos da seção 6 das convenções: tabela → comentários → índices → gatilhos → `enable row level security` → `grant` → política restritiva de empresa → políticas por papel → funções com `revoke` e `grant` → `do $prova$`.
3. No esqueleto, as colunas padrão vêm como na seção 3 das convenções, e os dois gatilhos padrão são: `a_fill_tenant_id` (`before insert`, executa `public.fill_tenant_id_from_profile()`) e `trg_<tabela>_updated_at` (`before update`, executa `public.comex_marcar_atualizacao()`).
4. Escreva `docs/banco/modelos/reversao.sql` (desfaz na ordem inversa) e `docs/banco/modelos/teste.test.sql` (estrutura, um caso feliz e dois de recusa).
5. Escreva `docs/banco/padrao_de_migracao.md` com as regras da lista abaixo e com a seção "Códigos de erro", que aponta para `plano/contrato/codigos_de_erro.md`: a lista mora lá, e código novo entra lá, com o próximo número livre, na mesma PR.
6. Escreva o teste do gatilho e rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Regras do documento: arquivo criado com `npx supabase migration new <slug>`; um assunto por arquivo; tudo repetível (`if not exists`, `drop policy if exists` antes de `create policy`, `create or replace function`); nomes `ck_`, `uq_`, `fk_`, `idx_`, `trg_`; comentário em português na tabela e em cada coluna; índice em `tenant_id` e em cada coluna de chave estrangeira, além dos índices do contrato; em tabela com `tenant_id`, `codigo` é único por empresa (`tenant_id`, `codigo`); políticas com os nomes `<tabela>_leitura`, `<tabela>_insercao`, `<tabela>_alteracao` e `tenant_isolation_<tabela>`.
- `grant` sempre explícito, depois de `revoke all on public.<tabela> from anon, authenticated, service_role`: o banco local concede tudo por padrão e o projeto novo da nuvem não concede nada (aviso da Supabase de 28/04/2026, fora de `pesquisa/`), e a migração tem de dar o mesmo resultado nos dois. `authenticated` recebe `select`, `insert` e `update` conforme o grupo de `plano/contrato/permissoes.md`, e nunca `delete`, salvo onde aquele arquivo permitir; `service_role` recebe `all`; `anon`, nada.
- Política restritiva: `tenant_isolation_<tabela>`, `as restrictive for all to authenticated`, com `using` e `with check` iguais a `public.tenant_in_my_group(tenant_id)`. Em política, escreva `(select auth.uid())`.
- Função que grava: `security definer`, `set search_path = public, pg_temp`, conferência de quem chama nas primeiras linhas. Códigos: sem sessão, sem papel ou outra empresa → `42501`; argumento inválido → `22023`; regra de negócio → o código `CX` da função em `plano/contrato/codigos_de_erro.md`, devolvido em `DETAIL`, com a mensagem do mesmo arquivo: `raise exception '<mensagem>' using errcode = 'P0001', detail = '<código>'`. Recusa por papel usa `errcode = '42501'` com `detail = 'CX000'`. Depois: `revoke all ... from public, anon` e `grant execute ... to authenticated, service_role`.
- A prova confere: tabela existe, RLS ligada, número de políticas, gatilhos presentes e função não executável por `anon`. A reversão traz no cabeçalho: "só rodar em banco sem dado de produção; com dado, pedir decisão do dono".
- Produção: o executor só aplica migração no banco local. Enquanto não existir o fluxo de aplicação na nuvem (E491), a PR de migração é testada no banco local e segue o caminho normal de PR; a partir da E491, PR com migração fica aberta para o dono.
- O esqueleto completo só roda depois da E019, porque usa `tenants` e as funções de empresa. A E032 o prova com uma tabela de teste.
- Caso do teste do gatilho: numa tabela criada dentro da transação, um `update` muda `updated_at`, grava `updated_by` com o usuário de `testes.entrar_como` e não deixa trocar `created_at` nem `created_by`.

**Pronto quando**
- [ ] `public.comex_marcar_atualizacao()` existe e `anon` não a executa.
- [ ] O teste prova as três coisas: `updated_at` muda, `updated_by` é o usuário, `created_*` não mudam.
- [ ] Os três modelos e o documento existem; o documento tem a ordem de blocos e a seção "Códigos de erro", que aponta para o contrato.
- [ ] `docs/banco/modelos/migracao.sql` começa os privilégios com `revoke all`, não tem `delete` no `grant` de `authenticated` e não tem `grant` para `anon`.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select has_function_privilege('anon', 'public.comex_marcar_atualizacao()', 'execute');` → `f`. `grep -c 'to anon' docs/banco/modelos/migracao.sql` → `0`. `grep -c 'revoke all on public' docs/banco/modelos/migracao.sql` → `1` ou mais.

**Não fazer**
- Não criar tabela de negócio nem `fill_tenant_id_from_profile` (E018).
- Não criar `gerar_codigo` (E168) nem o gatilho de auditoria (E205).
- Não pôr os modelos dentro de `supabase/migrations/`.

### E018 — Criar a base multiempresa no molde do Supply: organizations, tenants, user_tenants, user_organizations e funções
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E017
- **Contrato:** tabelas `organizations`, `tenants`, `user_tenants`, `user_organizations` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); funções do molde na seção 5 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_multiempresa.sql`, `supabase/rollbacks/<carimbo>_revert_multiempresa.sql`, `supabase/tests/multiempresa.test.sql`, `supabase/tests/00000_auxiliares.sql`

**O que fazer**
1. No clone do molde, leia a forma atual das quatro tabelas em `Promo_Supply_V2:src/integrations/supabase/types.ts` e a definição (colunas, padrões, índices, restrições) em `Promo_Supply_V2:supabase/migrations/`. Confira com a seção 2.4 da pesquisa 08. Se divergirem, vale o molde.
2. Crie a migração `multiempresa`. Primeiro bloco: o tipo `public.app_role`, criado só se não existir, com os sete valores na ordem do molde: `admin`, `coordinator`, `buyer`, `finance`, `viewer`, `diretor`, `assistente`. `user_tenants.role` precisa dele.
3. Crie, nesta ordem, `organizations`, `tenants`, `user_tenants` e `user_organizations`, com os mesmos nomes, colunas, tipos, padrões, chaves e índices da origem, e comentário em português na tabela e em cada coluna.
4. Crie as funções com o mesmo nome e o mesmo corpo: `current_tenant_id()` e `fill_tenant_id_from_profile()` (corpos na seção 9.8 da pesquisa 08) e `user_belongs_to_tenant` (assinatura e corpo do molde).
5. Ligue RLS nas quatro tabelas. Tire tudo de `anon` e de `authenticated` (`revoke all`), dê `select` a `authenticated` e `all` a `service_role`. Não crie política aqui.
6. Feche com a prova: quatro tabelas, RLS ligada nas quatro, três funções, `app_role` com sete valores.
7. Acrescente em `supabase/tests/00000_auxiliares.sql` a função `testes.criar_empresa(p_nome text) returns uuid`, que insere um grupo e uma empresa e devolve o `id` da empresa.
8. Escreva o teste e rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Tipos `enum` usados por tabela ou função herdada do molde são copiados com o mesmo nome. Exceção: `regime_tributario`. Esse nome é o de uma tabela do contrato (E055) e o Postgres não aceita tipo e tabela com o mesmo nome. A coluna `tenants.regime_tributario` nasce `text` com `CHECK` nos mesmos valores do tipo do molde. Registre na PR.
- Coluna da origem que aponta para tabela que o Comex não tem fica sem a chave estrangeira. Liste essas colunas na PR.
- `get_user_grupo_id()`, `get_my_organization()` e `tenant_in_my_group(uuid)` são de linguagem `sql` e leem `profiles`: o Postgres confere o corpo na criação, então elas nascem na E019, junto com as políticas destas quatro tabelas (que usam `has_role`). Até lá as tabelas ficam com RLS ligada e sem política: fechadas para `authenticated`.
- Se o corpo de `user_belongs_to_tenant` no molde for de linguagem `sql` e ler `profiles`, mova-a para a E019 e anote.
- `user_tenants` tem chave primária (`user_id`, `tenant_id`). `current_tenant_id()` resolve nesta ordem: `tenant_id` do token, vínculo padrão em `user_tenants`, `profiles.tenant_id`.
- Não acrescente coluna do Comex em `tenants`: os dados de importação da empresa ficam em `empresa` (E061).
- Casos do teste: estrutura das quatro tabelas; `current_tenant_id()` devolve o `tenant_id` do token, depois o do vínculo padrão, depois nulo sem vínculo; `user_belongs_to_tenant` verdadeiro e falso; como `authenticated`, `select count(*) from tenants` devolve 0.

**Pronto quando**
- [ ] As quatro tabelas existem com as colunas da origem (comparação com `types.ts` do molde colada na PR).
- [ ] `app_role` tem exatamente os sete valores.
- [ ] As três funções existem, com `search_path` fixo.
- [ ] As quatro tabelas têm RLS ligada e nenhuma política.
- [ ] A PR lista as divergências: `regime_tributario` e as colunas sem chave estrangeira.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from pg_class where relname in ('organizations','tenants','user_tenants','user_organizations') and relrowsecurity;` → `4`. Consulta: `select count(*) from pg_enum e join pg_type t on t.oid = e.enumtypid where t.typname = 'app_role';` → `7`.

**Não fazer**
- Não criar `profiles`, `user_roles` nem políticas (E019).
- Não inserir grupo, empresa ou usuário (E031).
- Não criar o tipo `regime_tributario`.

### E019 — Criar perfis e papéis no molde do Supply: profiles, user_roles, app_role, permissions, role_permissions e funções
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E018
- **Contrato:** tabelas `profiles`, `user_roles`, `permissions`, `role_permissions` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); papéis e funções na seção 5 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_perfis_papeis.sql`, `supabase/rollbacks/<carimbo>_revert_perfis_papeis.sql`, `supabase/tests/perfis_papeis.test.sql`, `supabase/tests/00000_auxiliares.sql`

**O que fazer**
1. No clone do molde, leia a forma atual das quatro tabelas (`types.ts`), a definição e as políticas em `supabase/migrations/`. Leia também as políticas de `organizations`, `tenants`, `user_tenants` e `user_organizations`. Confira com a seção 2.1 da pesquisa 08.
2. Crie a migração `perfis_papeis`. Repita o bloco que garante o tipo `app_role` (não recria se existir).
3. Crie `profiles`, `user_roles`, `permissions` e `role_permissions` como na origem, com comentários em português.
4. Crie as funções com o mesmo nome, assinatura e corpo do molde: `has_role(_user_id uuid, _role app_role)`, `get_user_role(_user_id uuid)`, `get_my_permissions()`, `get_my_organization()`; e, com os corpos da seção 9.8 da pesquisa 08, `get_user_grupo_id()` e `tenant_in_my_group(_tenant_id uuid)`.
5. Se o molde cria o perfil por gatilho em `auth.users`, copie o gatilho e a função com os mesmos nomes.
6. Ligue RLS e copie da origem as políticas das oito tabelas (as quatro desta etapa e as quatro da E018), com os mesmos nomes e expressões. Dê `grant` explícito: `revoke all` de `anon` e de `authenticated`; depois, a `authenticated`, só os comandos cobertos por alguma política copiada; a `service_role`, `all`.
7. Para cada função: `revoke all ... from public, anon` e `grant execute ... to authenticated, service_role`.
8. Acrescente em `supabase/tests/00000_auxiliares.sql` a função `testes.criar_usuario(p_email text, p_papel text, p_tenant_id uuid) returns uuid`, que cria a linha em `auth.users`, o perfil, o papel e os vínculos com a empresa e o grupo.
9. Escreva a prova e o teste; rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Todas as funções são `security definer` com `search_path` fixo. `has_role` devolve falso quando alguém pergunta sobre outro usuário sem ser `service_role` (pesquisa 08, seção 2.1): mantenha.
- Se uma política da origem chamar função fora da lista do contrato (por exemplo `perfil_no_meu_grupo`, pesquisa 08, seção 2.4), copie a função também e liste na PR.
- `get_user_grupo_id()` lê `profiles.current_organization_id`: usuário sem esse campo não enxerga nenhuma tabela com `tenant_id`.
- Usuário sem linha em `user_roles` não tem papel: a tela `/entrar` o manda para `/sem-acesso`.
- Ninguém dá papel a si mesmo: gravar em `user_roles` segue a política da origem (administrador).
- `permissions` e `role_permissions` nascem vazias; a autorização do Comex usa as funções `comex_*` da E025.
- O valor `supplier` existe só no front do molde, não no tipo: não acrescente.
- Casos do teste: `has_role` verdadeiro para o próprio papel, falso para papel de outro usuário, verdadeiro para `service_role`; `tenant_in_my_group` verdadeiro para empresa do próprio grupo e falso para a de outro; usuário do grupo A não lê `tenants`, `profiles` nem `user_tenants` do grupo B; comprador que insere em `user_roles` recebe `42501`; usuário que altera perfil alheio altera 0 linhas; `anon` não executa `has_role`.

**Pronto quando**
- [ ] As quatro tabelas existem como na origem.
- [ ] As seis funções do passo 4 existem e nenhuma é executável por `anon`.
- [ ] As oito tabelas têm RLS ligada e ao menos uma política cada.
- [ ] O teste de isolamento entre dois grupos passa.
- [ ] `testes.criar_usuario` cria um usuário que consegue ler o próprio perfil.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(distinct tablename) from pg_policies where schemaname = 'public' and tablename in ('organizations','tenants','user_tenants','user_organizations','profiles','user_roles','permissions','role_permissions');` → `8`. Consulta: `select has_function_privilege('anon', 'public.has_role(uuid, public.app_role)', 'execute');` → `f`.

**Não fazer**
- Não criar as funções `comex_*` nem `perfil_atual` (E025).
- Não instalar o módulo `acesso_*` (E021).
- Não inserir usuário, papel ou permissão fora dos testes (E031).

### E020 — Instalar o kit promo-tarefas pelo sincronizador, gravar a trava de versão e ligar a conferência na integração contínua
- **Fase:** F01 · **Tipo:** infra
- **Depende de:** E005, E007, E008, E009
- **Contrato:** funções de borda `eventos-despachante`, `eventos-inbox`, `tarefas-inbox`, `tarefas-api` (`plano/contrato/integracoes.md`, seção 2.5); procedimento em `pesquisa/08_padroes_do_ecossistema.md`, seção 9.2
- **Arquivos:** `src/vendor/promo-tarefas/**`, `supabase/functions/_shared/promo-tarefas/**`, `supabase/functions/tarefas-inbox/**`, `supabase/functions/tarefas-api/**`, `supabase/functions/eventos-despachante/**`, `supabase/functions/eventos-inbox/**`, `supabase/promo-tarefas/**`, `scripts/check-promo-tarefas.mjs`, `scripts/check-migrations.mjs`, `.promo-tarefas.lock`, `supabase/config.toml`, `tsconfig.app.json`, `eslint.config.js`, `docs/integracoes/kit_promo_tarefas.md`

**O que fazer**
1. Atualize o clone do kit (`adm01-debug/Promo_Tarefas_Integra-o_Sistemas`), com `main` limpa. Anote a versão (arquivo `VERSION`) e o commit.
2. No clone do kit, rode `node scripts/vendor-sync.mjs <caminho da raiz do Promo_Comex_V1>`, sem `--pastas` (copia tudo) e sem `--permitir-sujo`.
3. Confira o que chegou: `src/vendor/promo-tarefas/`, `supabase/functions/_shared/promo-tarefas/`, as quatro pastas de função, `supabase/promo-tarefas/` (modelos SQL, só referência), `scripts/check-promo-tarefas.mjs`, `scripts/check-migrations.mjs` e `.promo-tarefas.lock`.
4. Na raiz do Comex, rode `node scripts/check-promo-tarefas.mjs`: tem de sair com 0.
5. Em `supabase/config.toml`, crie os quatro blocos `[functions.<nome>]` com `verify_jwt = false`, cada um com o comentário de como a função se autentica, copiado de `Promo_Supply_V2:supabase/config.toml`.
6. Tire `src/vendor/promo-tarefas` do `typecheck` (`exclude` em `tsconfig.app.json`) e confirme que já está fora do ESLint, do Prettier e do Vitest (E007 e E008).
7. Escreva `docs/integracoes/kit_promo_tarefas.md`: versão, commit, data, comando usado, o que foi copiado para onde e como atualizar (rodar o sincronizador de novo a partir de uma versão nova do kit).
8. Abra a PR. Se o fluxo da E011 já estiver em `main`, confira que o passo condicional do kit passou a rodar; se a PR da E011 ainda estiver aberta, anote em `PROGRESSO.md` que essa conferência fica pendente da mescla.

**Detalhes que não podem faltar**
- O sincronizador roda no clone do kit e escreve no Comex. O executor não commita nada no kit.
- A cópia não é editada: nem `src/vendor/promo-tarefas/`, nem as quatro funções, nem `supabase/promo-tarefas/`. O que faltar vira pedido de mudança no repositório do kit, em PR aberta para o dono.
- Nome curto do sistema no ecossistema: `comex`. Ele será usado em `tarefa_quadros.sistema`, `regras_tarefa.sistema`, `acesso_papeis.sistema`, na origem de `eventos_publicar` e no adaptador do front.
- O que o hospedeiro cria à mão e em que etapa: migrações com os modelos embutidos (E021 a E024); adaptador, identidade, página e rota `/tarefas` (E333); componentes que o kit exige (E303); segredos (E488); agendamento do despachante (E228). Até a E333 o código do kit em `src/vendor/` fica fora do `typecheck`.
- O sincronizador não mexe em `package.json`, na integração contínua nem em importações.
- A conferência na integração contínua já está ligada: o fluxo da E011 roda `node scripts/check-promo-tarefas.mjs` quando o arquivo existe. Se o fluxo não tiver esse passo, acrescente em PR própria, aberta para o dono (arquivo em `.github/`).
- `scripts/check-integracao.mjs` do kit reprova chamada de rede com endereço literal de outro sistema fora de `_shared/promo-tarefas/`: nenhuma função do Comex faz isso.
- Esta etapa não publica função na nuvem (E491).

**Pronto quando**
- [ ] `node scripts/check-promo-tarefas.mjs` sai com 0.
- [ ] `.promo-tarefas.lock` está versionado, com versão e commit do kit.
- [ ] As quatro funções aparecem em `supabase/config.toml` com `verify_jwt = false` e comentário.
- [ ] `npm run lint`, `npm run typecheck`, `npm run test` e `deno task verificar` continuam verdes.
- [ ] `node scripts/verificar-contrato.mjs --tipo=borda` mostra 4 de 57 prontas.
- [ ] Editar um arquivo da cópia faz `check-promo-tarefas` falhar (evidência na PR; desfazer depois).

**Como verificar**
`node scripts/check-promo-tarefas.mjs; echo $?` → `0`. `grep -c 'verify_jwt = false' supabase/config.toml` → `4`. `node scripts/verificar-contrato.mjs --tipo=borda | head -1` → `borda: 4 de 57 prontas`.

**Não fazer**
- Não aplicar os modelos SQL no banco (E021 a E024).
- Não criar adaptador, página nem rota de tarefas (E333).
- Não editar a cópia nem abrir PR mesclável no kit.

### E021 — Aplicar o modelo de acessos do kit
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E019, E020
- **Contrato:** tabelas `acesso_usuario`, `acesso_papeis`, `acesso_delegacao`, `acesso_auditoria` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); descrição em `pesquisa/08_padroes_do_ecossistema.md`, seção 2.2
- **Arquivos:** `supabase/migrations/<carimbo>_kit_acessos.sql`, `supabase/rollbacks/<carimbo>_revert_kit_acessos.sql`, `supabase/tests/kit_acessos.test.sql`, `docs/integracoes/kit_promo_tarefas.md`

**O que fazer**
1. Abra `supabase/promo-tarefas/promo_acessos_modelo.sql` e leia o cabeçalho (o que exige antes e se é repetível).
2. Crie a migração `kit_acessos`.
3. Cole nela o texto inteiro do modelo, sem mudar um caractere, entre duas linhas de comentário: `-- INICIO modelo do kit: promo_acessos_modelo.sql (kit <versão>, commit <hash curto>)` e `-- FIM modelo do kit`. O banco não lê arquivo do disco: o modelo tem de estar embutido.
4. Depois da linha de fim, escreva o bloco de prova do hospedeiro: as quatro tabelas existem, RLS ligada nas quatro, e existem as funções `acesso_meu_colaborador_id`, `acesso_meus_papeis`, `acesso_tem_papel` e `acesso_pode`.
5. Escreva a reversão, listando os objetos do modelo na ordem inversa.
6. Rode `node scripts/check-migrations.mjs` (veio do kit): tem de sair com 0.
7. Escreva o teste, rode `npx supabase db reset` e `npm run teste:banco`, e registre em `docs/integracoes/kit_promo_tarefas.md` a migração criada.

**Detalhes que não podem faltar**
- Ordem obrigatória das quatro migrações do kit: acessos → eventos → tarefas → chaves mestras. Os carimbos das etapas E021 a E024 seguem essa ordem.
- O texto do modelo não é ajustado. Se ele falhar no banco local, pare, registre o erro exato em `PROGRESSO.md` e abra o pedido no repositório do kit, para o dono.
- Políticas, `grant` e funções do modelo ficam como vieram: tabelas do kit mantêm as políticas da origem (`plano/contrato/permissoes.md`).
- Nenhuma linha é inserida. As tabelas são alimentadas pelos eventos `colaborador.*`, `acesso.provisionar` e `acesso.revogar` do Departamento Pessoal. Até a Central de Acessos ser ligada, vale `user_roles`.
- `acesso_usuario.colaborador_id` é a pessoa do Departamento Pessoal. É esse valor que o kit usa em `responsavel_id` de tarefa; as tabelas do Comex guardam `auth.users.id`.
- O nome do sistema em `acesso_papeis.sistema` e no argumento `p_sistema` é `comex`.
- Casos do teste: as quatro tabelas e suas chaves primárias (`acesso_usuario` por `colaborador_id`); `acesso_meu_colaborador_id()` é nulo sem vínculo, devolve o `colaborador_id` depois do vínculo por `auth_user_id`, e volta a nulo com `ativo = false`; `acesso_tem_papel` é verdadeiro para papel ativo do sistema `comex` e falso para o mesmo papel em outro sistema; `acesso_auditoria` recusa `update` e `delete`.

**Pronto quando**
- [ ] A migração contém o modelo entre as duas linhas de marcação, idêntico ao arquivo de `supabase/promo-tarefas/`.
- [ ] `node scripts/check-migrations.mjs` e `node scripts/check-promo-tarefas.mjs` saem com 0.
- [ ] As quatro tabelas existem com RLS ligada.
- [ ] O teste passa com os quatro grupos de casos.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from pg_class where relname in ('acesso_usuario','acesso_papeis','acesso_delegacao','acesso_auditoria') and relrowsecurity;` → `4`. `sed -n '/^-- INICIO modelo do kit/,/^-- FIM modelo do kit/p' supabase/migrations/*_kit_acessos.sql | sed '1d;$d' | diff - supabase/promo-tarefas/promo_acessos_modelo.sql` → sem diferença.

**Não fazer**
- Não inserir colaborador nem papel (as sementes de desenvolvimento são da E031).
- Não trocar `has_role` por `acesso_pode` em política nenhuma.
- Não editar o modelo.

### E022 — Aplicar o modelo de eventos do kit e registrar o sistema comex
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E021
- **Contrato:** tabelas `outbox`, `outbox_entregas`, `evento_destinos`, `evento_publicacao_falha`, `evento_inbox`, `evento_inbox_erros`, `contratos_produzidos` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); regras em `plano/contrato/integracoes.md`, seção 5; fluxo em `pesquisa/08_padroes_do_ecossistema.md`, seções 3 e 9.2
- **Arquivos:** `supabase/migrations/<carimbo>_kit_eventos.sql`, `supabase/rollbacks/<carimbo>_revert_kit_eventos.sql`, `supabase/tests/kit_eventos.test.sql`, `supabase/seeds/dev/10_kit_eventos.sql`, `docs/integracoes/kit_promo_tarefas.md`

**O que fazer**
1. Crie a migração `kit_eventos` e embuta nela `supabase/promo-tarefas/promo_eventos_modelo.sql`, entre as linhas `-- INICIO modelo do kit: ...` e `-- FIM modelo do kit`, como na E021.
2. Depois do fim, escreva a prova: as sete tabelas existem, com RLS ligada e nenhuma política; existem `eventos_publicar`, `eventos_receber`, `eventos_reservar_lote`, `eventos_finalizar`, `eventos_reenfileirar`, `eventos_destino_salvar`, `eventos_rota_testar` e `evento_inbox_processar`; `anon` e `authenticated` não executam `eventos_publicar`, `eventos_destino_salvar` nem `eventos_rota_testar`.
3. Registre o sistema em `docs/integracoes/kit_promo_tarefas.md`: o nome curto é `comex` e é o valor de `p_origem` em toda chamada a `eventos_publicar`.
4. Crie `supabase/seeds/dev/10_kit_eventos.sql` com o destino de laço local: `select public.eventos_destino_salvar('comex', '<URL da API local>/functions/v1/eventos-inbox', array['kit.rota.teste'], 'PROMO_EVENTOS_COMEX');`. A URL da API local é a que `npx supabase status` mostra.
5. Escreva a reversão e rode `node scripts/check-migrations.mjs`.
6. Escreva o teste; rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- O kit não tem tabela de sistemas: o nome curto é texto livre, fixado pelo uso coerente (pesquisa 08, seção 9.2). "Registrar o sistema" aqui é documentar o nome e criar o destino de laço do ambiente local.
- Endereço de destino muda por ambiente e nunca entra em migração. Em produção os destinos são cadastrados na E294. `evento_destinos.segredo_env` guarda só o nome da variável (`PROMO_EVENTOS_COMEX` segue o padrão `PROMO_EVENTOS_<DESTINO>` do contrato), nunca o segredo.
- Assinaturas, para conferir com o modelo: `eventos_publicar(p_tipo text, p_origem text, p_dados jsonb, p_ids jsonb, p_chave_unica text, p_versao integer) returns text`; `eventos_destino_salvar(p_nome text, p_url text, p_tipos text[], p_segredo_env text, p_ativo boolean, p_max_tentativas integer) returns text`; `eventos_rota_testar(p_origem text, p_destino text) returns jsonb`.
- As sete tabelas são infraestrutura (grupo G13): só `service_role` e função `security definer` chegam nelas.
- As linhas de `contratos_produzidos`, os tipos de evento do Comex e os gatilhos que publicam são das etapas E292 e E293. O tratador do que chega (`eventos_tratador_do_sistema`) é da E295. O agendamento do despachante é da E228.
- Casos do teste, todos dentro da transação e com um destino criado no próprio teste: (1) com destino ativo que assina o tipo, `eventos_publicar` devolve um `evento_id` e cria uma linha em `outbox` e uma em `outbox_entregas` com `status = 'pendente'`; (2) publicar de novo o mesmo par tipo e chave devolve o mesmo `evento_id`, sem linha nova; (3) chave vazia levanta `chave_negocio_obrigatoria`; (4) sem destino ativo devolve `sem_destino_ativo` e grava `evento_publicacao_falha` com `motivo = 'sem_destino'`; (5) tipo fora do formato `^[a-z0-9_]+(\.[a-z0-9_]+)+$` é recusado; (6) como `authenticated`, `select count(*) from outbox` devolve 0.

**Pronto quando**
- [ ] O modelo está embutido, idêntico ao arquivo do kit.
- [ ] As sete tabelas existem com RLS ligada e zero políticas.
- [ ] Os seis casos do teste passam.
- [ ] Depois de `npx supabase db reset`, existe o destino `comex` ativo, com `segredo_env = 'PROMO_EVENTOS_COMEX'`.
- [ ] Nenhuma migração contém endereço de destino.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from pg_policies where tablename in ('outbox','outbox_entregas','evento_destinos','evento_publicacao_falha','evento_inbox','evento_inbox_erros','contratos_produzidos');` → `0`. Consulta: `select nome, ativo, segredo_env from evento_destinos;` → uma linha: `comex`, `t`, `PROMO_EVENTOS_COMEX`.

**Não fazer**
- Não cadastrar destino de outro sistema nem tipo de evento do Comex (E292 a E294).
- Não criar política nas tabelas do barramento.
- Não gravar segredo nem endereço de produção.

### E023 — Aplicar o modelo de tarefas do kit e criar o quadro Importação
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E022
- **Contrato:** tabelas `tarefas`, `tarefa_quadros`, `tarefa_colunas`, `tarefa_checklist`, `tarefa_eventos`, `tarefa_inbox`, `regras_tarefa` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); descrição em `pesquisa/08_padroes_do_ecossistema.md`, seções 4 e 9.2
- **Arquivos:** `supabase/migrations/<carimbo>_kit_tarefas.sql`, `supabase/rollbacks/<carimbo>_revert_kit_tarefas.sql`, `supabase/tests/kit_tarefas.test.sql`, `docs/integracoes/kit_promo_tarefas.md`, `PROGRESSO.md`

**O que fazer**
1. Ache em `supabase/promo-tarefas/` o arquivo do modelo de tarefas: o `README.md` do kit diz o nome e a ordem (a pesquisa 08 não registra o nome). Veja como o molde o embutiu em `Promo_Supply_V2:supabase/migrations/20270110100000_promo_kit_tarefas_0231.sql`.
2. Crie a migração `kit_tarefas` e embuta o modelo inteiro entre as linhas de marcação, como na E021.
3. Depois do fim, crie o quadro, seguindo a semente do molde em `Promo_Supply_V2:supabase/migrations/20261222120000_promo_tarefas_supply_compras.sql`: em `tarefa_quadros`, as colunas (`sistema`, `time_id`, `nome`, `tipo`, `slug`, `posicao`, `distribuicao`, `exigir_resultado`, `ativo`) recebem (`'comex'`, `'importacao'`, `'Importação'`, `'time'`, `'importacao'`, `0`, `'fila'`, `'regra'`, `true`).
4. Se a semente do molde também grava o time em `tarefa_times_dp`, grave o time `importacao` do mesmo modo.
5. Crie as seis colunas em `tarefa_colunas` para esse quadro, com `nome`, `status` e `posicao`: (Backlog, `backlog`, 0), (A fazer, `todo`, 1), (Em andamento, `doing`, 2), (Aguardando, `waiting`, 3), (Concluído, `done`, 4), (Cancelado, `cancelled`, 5); `ativo = true`, sem `limite_cartoes`.
6. Escreva a prova (sete tabelas, RLS ligada, um quadro `comex` com seis colunas), a reversão e rode `node scripts/check-migrations.mjs`.
7. Escreva o teste e rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- A criação do quadro é repetível: só insere se não existir quadro com `sistema = 'comex'` e `slug = 'importacao'`; só insere coluna se o quadro ainda não tiver coluna com aquele `status`.
- `time_id = 'importacao'` é provisório: tem de ser o identificador do time no Departamento Pessoal, e o contrato não define. Registre em `PROGRESSO.md`, em "Decisões pendentes do dono".
- Este quadro guarda as tarefas que as etapas do processo geram. O Kanban do processo de importação é outra coisa: fica em `kanban_etapa` (E109), sobre a própria entidade.
- Nenhuma regra é criada aqui e `tarefas_regras_semear('comex')` não é chamada: as regras do Comex são da E301.
- As tabelas auxiliares `tarefa_*` que o modelo traz ficam como vieram. O kit não dá `delete` ao aplicativo: nada é apagado.
- `tarefas.responsavel_id` é a pessoa do Departamento Pessoal (`acesso_usuario.colaborador_id`), nunca o login.
- Casos do teste: as sete tabelas do contrato existem; o quadro tem seis colunas, uma para cada um dos seis `status`; `authenticated` não tem privilégio de `delete` em `tarefas`; usuário sem linha em `acesso_usuario` lê 0 tarefas; rodar duas vezes o bloco do quadro não duplica nada.

**Pronto quando**
- [ ] O modelo está embutido, idêntico ao arquivo do kit.
- [ ] Existe um quadro com `sistema = 'comex'`, `slug = 'importacao'` e seis colunas.
- [ ] `regras_tarefa` não tem linha com `sistema = 'comex'`.
- [ ] `PROGRESSO.md` registra a pendência do `time_id`.
- [ ] O teste passa com os cinco grupos de casos.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select q.nome, count(c.*) from tarefa_quadros q join tarefa_colunas c on c.quadro_id = q.id where q.sistema = 'comex' group by q.nome;` → `Importação | 6`. Consulta: `select has_table_privilege('authenticated', 'public.tarefas', 'DELETE');` → `f`.

**Não fazer**
- Não criar regra, robô nem modelo de aviso (E301).
- Não criar a tela de tarefas (E333).
- Não usar este quadro como Kanban do processo.

### E024 — Aplicar o modelo de chaves mestras do kit
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E023
- **Contrato:** tabelas `chave_mestra_registro` e `chave_mestra_alvo` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); descrição em `pesquisa/08_padroes_do_ecossistema.md`, seção 2.3
- **Arquivos:** `supabase/migrations/<carimbo>_kit_chaves_mestras.sql`, `supabase/rollbacks/<carimbo>_revert_kit_chaves_mestras.sql`, `supabase/tests/kit_chaves_mestras.test.sql`, `docs/integracoes/kit_promo_tarefas.md`

**O que fazer**
1. Crie a migração `kit_chaves_mestras` e embuta `supabase/promo-tarefas/modelo_chaves_mestras.sql` entre as linhas de marcação, como na E021.
2. Depois do fim, escreva a prova: as duas tabelas existem com RLS ligada; `chave_mestra_registro` tem nove linhas; existe a função `chaves_mestras_aplicar` e a visão `vw_chaves_sem_dono`.
3. Escreva a reversão e rode `node scripts/check-migrations.mjs`.
4. Em `docs/integracoes/kit_promo_tarefas.md`, crie a seção "Chaves mestras" com a tabela das nove entidades e suas colunas (pesquisa 08, seção 2.3) e com as declarações que o Comex fará: `produto` → entidade produto (`gifts_produto_id`); `importador_nacional` → fornecedor (`singu_fornecedor_id`); `parceiro` → fornecedor ou transportadora; `empresa` → empresa.
5. Escreva o teste; rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Nenhuma linha entra em `chave_mestra_alvo` nesta etapa: as tabelas `produto`, `importador_nacional`, `parceiro` e `empresa` ainda não existem, e `chaves_mestras_aplicar()` cria coluna, índice e comentário na tabela declarada. A declaração é feita depois que cada tabela existe (E061, E063, E068 e E095).
- Dois pontos estão em aberto e vão para "Decisões pendentes do dono" em `PROGRESSO.md`: (a) a chave primária de `chave_mestra_alvo` é `tabela`, então `parceiro` só pode ser declarado como uma entidade; (b) no registro do kit, a entidade empresa é `singu_empresa_id`, mas a tabela `empresa` do Comex usa `finance_empresa_id`, que não está entre as nove.
- As nove entidades do registro e suas colunas: empresa (`singu_empresa_id`), contato (`singu_contato_id`), fornecedor (`singu_fornecedor_id`), transportadora (`singu_transportadora_id`), cliente (`cnpj`, alfanumérico de 14 posições), produto (`gifts_produto_id`), variante (`gifts_variante_id`), técnica (`gifts_tecnica_id`), colaborador (`dp_colaborador_id`).
- Regra que esta etapa documenta para todas as seguintes: o Comex guarda a chave do sistema dono, nunca copia o cadastro, e toda chave de outro sistema tem o formato `<sistema>_<entidade>_id`.
- O modelo não é editado e as políticas ficam como vieram.
- Casos do teste: as duas tabelas e suas chaves primárias (`entidade` e `tabela`); nove linhas no registro; as nove colunas da lista acima estão presentes; `chave_mestra_alvo` está vazia; como `authenticated`, `insert` em `chave_mestra_registro` é recusado.

**Pronto quando**
- [ ] O modelo está embutido, idêntico ao arquivo do kit.
- [ ] `chave_mestra_registro` tem nove linhas e `chave_mestra_alvo` tem zero.
- [ ] A seção "Chaves mestras" existe no documento, com as quatro declarações previstas e os dois pontos em aberto.
- [ ] `node scripts/check-migrations.mjs` sai com 0 com as quatro migrações do kit na ordem certa.
- [ ] `PROGRESSO.md` registra os dois pontos em aberto.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select (select count(*) from chave_mestra_registro), (select count(*) from chave_mestra_alvo);` → `9 | 0`. `ls supabase/migrations | grep -n 'kit_'` → quatro arquivos, na ordem acessos, eventos, tarefas, chaves mestras.

**Não fazer**
- Não chamar `chaves_mestras_aplicar()` nem declarar alvo.
- Não acrescentar entidade ao registro: isso é mudança no kit, em PR aberta para o dono.
- Não criar coluna de chave de outro sistema em tabela alguma.

### E025 — Escrever a matriz de permissões por papel e tabela e criar as funções de autorização do Comex
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E008, E019
- **Contrato:** `plano/contrato/permissoes.md` (grupos G01 a G26 e funções de autorização); função `perfil_atual` (`plano/contrato/dados_11_visoes_e_funcoes.md`); resultado em `docs/banco/matriz_de_permissoes.md`
- **Arquivos:** `scripts/gerar-matriz-permissoes.mjs`, `scripts/gerar-matriz-permissoes.test.mjs`, `docs/banco/matriz_de_permissoes.md`, `supabase/migrations/<carimbo>_funcoes_autorizacao.sql`, `supabase/rollbacks/<carimbo>_revert_funcoes_autorizacao.sql`, `supabase/tests/funcoes_autorizacao.test.sql`

**O que fazer**
1. Crie `scripts/gerar-matriz-permissoes.mjs`. Ele lê a tabela "Grupos" de `plano/contrato/permissoes.md` e os blocos `### tabela:` do contrato, e grava `docs/banco/matriz_de_permissoes.md` com uma linha por tabela: tabela, arquivo do contrato, grupo, lê, cria e altera, cancela, observação.
2. Regras de expansão: tabela citada pelo nome num grupo fica nesse grupo; a exceção escrita em `plano/contrato/regras_complementares.md` ("Exceções e listas") vence o grupo: `custo_categoria` sai com administrador e financeiro em "cria e altera"; o grupo G01 recebe as demais tabelas de `dados_02_referencia.md` e `marco_tipo`; tabela do molde ou do kit sem grupo recebe "origem" (mantém as políticas de onde veio).
3. O script falha se alguma tabela do contrato ficar sem grupo e sem "origem", ou se um grupo citar tabela que não existe. Com `--conferir`, só compara o arquivo gravado com o que geraria e sai com 1 se diferir.
4. No fim do documento gerado, acrescente as seções fixas: correspondência entre papel e valor de `app_role`; tabela-verdade das funções de autorização; e "Como virar política" (item abaixo).
5. Crie a migração `funcoes_autorizacao` com `comex_papel_em(papeis app_role[])` e, apoiadas nela: `comex_ve_financeiro()` (`buyer`, `coordinator`, `finance`, `diretor`, `admin`), `comex_edita_financeiro()` (`finance`, `admin`), `comex_ve_dado_bancario()` (`finance`, `diretor`, `admin`), `comex_pode_forcar_etapa()` (`coordinator`, `diretor`, `admin`) e `comex_pode_configurar()` (`coordinator`, `admin`).
6. Na mesma migração, crie `perfil_atual() returns jsonb`, que devolve, do usuário autenticado, o formato de `plano/contrato/regras_complementares.md`: `{ usuario_id, nome, email, papeis[], tenant_id, empresas: [{ tenant_id, nome }] }`. Lê `profiles`, `user_roles`, `user_tenants` com `tenants`, e `current_tenant_id()` para `tenant_id`.
7. Escreva a prova, a reversão e os testes (do script e do banco).

**Detalhes que não podem faltar**
- Todas as funções são `stable security definer` com `set search_path = public, pg_temp`, sem execução para `public` e `anon`. `comex_papel_em` responde `exists (select 1 from public.user_roles where user_id = (select auth.uid()) and role = any(papeis))`: sem sessão, devolve falso.
- `perfil_atual()` sem sessão levanta `42501`. Usuário sem papel recebe `"papeis": []`. A função só devolve dados do próprio usuário.
- `usuario_pode_exportar` aparece na lista do contrato, mas depende de `excecao_exportacao` e é criada na E192.
- O banco não esconde coluna (decisão D-13): leitor e assistente leem os valores do processo e do pedido. O que é restrito está em tabela que eles não leem (grupos G05, G08, G19 e G20). Escreva isso no topo da seção "Como virar política".
- "Como virar política" fixa o padrão para todas as etapas de tabela: política restritiva de empresa primeiro; leitura "todos da empresa" usa `comex_papel_em` com os sete papéis; leitura "todos os autenticados" usa `using (true)` para `authenticated`; escrita usa `comex_papel_em` com os papéis da coluna "cria e altera"; "só por função" quer dizer nenhuma política de escrita; "cancela" é `update` das colunas de cancelamento, conferido por gatilho ou pela função da etapa; `delete` só onde o contrato disser.
- O documento gerado traz no topo "Gerado por `scripts/gerar-matriz-permissoes.mjs`. Não editar à mão." e tem 187 linhas de tabela: 160 com grupo e 27 de origem.
- Casos do teste de banco: para cada um dos sete papéis, o resultado das cinco funções booleanas (35 asserções, pela tabela-verdade); sem sessão, todas falsas; usuário sem papel, todas falsas; `perfil_atual()` devolve o papel e a empresa criados no teste; `anon` não executa nenhuma.

**Pronto quando**
- [ ] `node scripts/gerar-matriz-permissoes.mjs --conferir` sai com 0.
- [ ] A matriz tem 187 tabelas, nenhuma sem grupo ou origem.
- [ ] As seis funções `comex_*` e `perfil_atual` existem e `anon` não as executa.
- [ ] As 35 asserções da tabela-verdade passam.
- [ ] `node scripts/verificar-contrato.mjs --tipo=funcao` mostra 1 pronta (`perfil_atual`).

**Como verificar**
`node scripts/gerar-matriz-permissoes.mjs --conferir; echo $?` → `0`. ``grep -c '^| `' docs/banco/matriz_de_permissoes.md`` → `187` ou mais. `npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from pg_proc where proname like 'comex\_%' and pronamespace = 'public'::regnamespace;` → `7` (as seis desta etapa e `comex_marcar_atualizacao`).

**Não fazer**
- Não criar política em tabela de negócio: cada etapa de tabela cria as suas.
- Não criar função de autorização fora da lista do fim de `plano/contrato/permissoes.md` (nada de `comex_pode_ler` nem `comex_pode_escrever`).
- Não editar a matriz à mão nem alterar `plano/contrato/permissoes.md`.

### E026 — Criar a trilha de auditoria e o registro de segurança no molde do Supply
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E017, E019
- **Contrato:** tabelas `audit_logs` e `security_logs` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); `plano/contrato/dados_00_convencoes.md`, seções 8 e 10
- **Arquivos:** `supabase/migrations/<carimbo>_auditoria.sql`, `supabase/rollbacks/<carimbo>_revert_auditoria.sql`, `supabase/tests/auditoria.test.sql`

**O que fazer**
1. No clone do molde, leia a forma atual de `audit_logs` e `security_logs` em `types.ts` e a definição em `supabase/migrations/`: colunas, tipos (inclusive o tipo `audit_action_type`, que tem o valor `export`), índices, gatilhos e políticas. As colunas de `security_logs` estão na seção 6 da pesquisa 08, para conferência.
2. Crie a migração `auditoria` com as duas tabelas, iguais às da origem, com comentários em português.
3. Copie do molde, com o mesmo nome e corpo, o que mantém o encadeamento por hash de `audit_logs` (a função e o gatilho que calculam o hash de cada linha a partir da anterior) e, se existir, a função que confere a cadeia.
4. Garanta que a trilha só aceita inserção: `authenticated` sem `update` e sem `delete`; gatilho que recusa `update` e `delete` também para `service_role`, se o molde tiver; se não tiver, crie `trg_audit_logs_somente_insercao` e registre na PR.
5. Ligue RLS, copie as políticas da origem (quem lê é o administrador) e dê `grant` explícito: `revoke all` de `anon`, `authenticated` e `service_role`; a `authenticated`, só `select` e, se alguma política copiada cobrir, `insert`; a `service_role`, `select` e `insert`.
6. Escreva a prova, a reversão e o teste; rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Esta etapa cria as tabelas e a cadeia. O gatilho genérico que copia alterações das tabelas sensíveis para `audit_logs`, e a escolha de quais tabelas, são da E205.
- Regra que a E205 e a E182 vão cumprir e que fica escrita no comentário de `audit_logs`: a coluna cifrada `fornecedor_dado_bancario.conta` nunca é copiada para a trilha (no molde, o gatilho de pagamentos copia a linha inteira; o Comex não repete isso, pesquisa 08, seção 9.10).
- A trilha registra também leitura de dado bancário (E182) e exportação (E289); por isso o valor `export` do tipo de ação é mantido.
- `security_logs` guarda evento de segurança com tipo, severidade, IP e agente; não guarda senha, token nem corpo de requisição.
- Tipos `enum` do molde usados aqui são copiados com o mesmo nome (regra da E018).
- Coluna da origem que aponte para tabela que o Comex não tem fica sem chave estrangeira; liste na PR.
- Casos do teste: três inserções seguidas formam cadeia (o hash anterior de cada linha é o hash da linha de antes); `update` e `delete` em `audit_logs` são recusados para `authenticated` e para `service_role`; leitor não lê nenhuma linha; administrador lê as do próprio grupo; alterar à força o conteúdo de uma linha (como `postgres`, com o gatilho desligado dentro da transação) faz a conferência da cadeia acusar, quando o molde tiver essa função.

**Pronto quando**
- [ ] As duas tabelas existem como na origem, com RLS ligada.
- [ ] A cadeia de hash funciona em três inserções.
- [ ] `update` e `delete` em `audit_logs` falham para todos os papéis do aplicativo.
- [ ] Nenhuma tabela de negócio tem gatilho de auditoria ligado nesta etapa.
- [ ] A PR lista o que foi copiado do molde (tabelas, tipos, funções, gatilhos) e de qual arquivo.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select has_table_privilege('authenticated', 'public.audit_logs', 'UPDATE'), has_table_privilege('authenticated', 'public.audit_logs', 'DELETE');` → `f | f`. Consulta: `select count(*) from pg_class where relname in ('audit_logs','security_logs') and relrowsecurity;` → `2`.

**Não fazer**
- Não ligar auditoria em tabela de negócio nem criar o gatilho genérico por tabela (E205).
- Não copiar as funções de auditoria de tabelas que só existem no Supply.
- Não criar tela de auditoria (E461).

### E027 — Criar notificações no molde do Supply
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E017, E019
- **Contrato:** tabelas `notifications` e `notification_preferences` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1)
- **Arquivos:** `supabase/migrations/<carimbo>_notificacoes.sql`, `supabase/rollbacks/<carimbo>_revert_notificacoes.sql`, `supabase/tests/notificacoes.test.sql`

**O que fazer**
1. No clone do molde, leia a forma atual de `notifications` e `notification_preferences` em `types.ts` e a definição em `supabase/migrations/`: colunas, tipos, padrões, índices, gatilhos, funções ligadas e políticas.
2. Crie a migração `notificacoes` com as duas tabelas, iguais às da origem, com comentários em português na tabela e em cada coluna.
3. Copie, com o mesmo nome e corpo, as funções do molde que estas tabelas usam (criar notificação, marcar como lida), se existirem.
4. Ligue RLS, copie as políticas da origem e dê `grant` explícito: `revoke all` de `anon` e de `authenticated`; a `authenticated`, só os comandos cobertos por alguma política copiada; a `service_role`, `all`.
5. Escreva a prova: duas tabelas, RLS ligada, ao menos uma política em cada, funções copiadas não executáveis por `anon`.
6. Escreva a reversão e o teste; rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Regra de acesso que o teste confere, qualquer que seja o texto da política da origem: o usuário lê e marca como lidas só as próprias notificações; ninguém lê as de outro; quem cria notificação para outra pessoa é função `security definer` ou `service_role`.
- As preferências são por usuário: cada um lê e grava só as suas.
- Se a origem tiver `tenant_id` nessas tabelas, mantenha, com a política restritiva e o gatilho `a_fill_tenant_id` da origem.
- Coluna da origem que aponte para tabela que o Comex não tem fica sem chave estrangeira; liste na PR. Tipos `enum` do molde seguem a regra da E018.
- Não acrescente coluna do Comex. Tipos e canais de aviso do Comex (alerta, resumo diário, WhatsApp) são tratados nas etapas E274 a E277 com o que a origem oferece; o que faltar vira achado em `PROGRESSO.md`.
- A publicação da tabela no Realtime é da E126; o envio por e-mail e por WhatsApp é da E275 e da E276; o sino da tela é da E317.
- Nada é apagado: se a origem dá `delete` ao aplicativo nestas tabelas, mantenha como está e registre na PR para decisão do dono.
- Casos do teste: usuário A insere (por `service_role`) e lê a própria notificação; usuário B não a lê; A marca a sua como lida; B não consegue alterar a de A (0 linhas); A grava a própria preferência; B não lê a preferência de A; `anon` não lê nada.

**Pronto quando**
- [ ] As duas tabelas existem como na origem (comparação com `types.ts` do molde na PR).
- [ ] As duas têm RLS ligada e política.
- [ ] O teste passa com os sete casos.
- [ ] A PR lista funções, gatilhos e tipos copiados e de qual arquivo do molde.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select tablename, count(*) from pg_policies where tablename in ('notifications','notification_preferences') group by tablename;` → duas linhas, contagem maior que zero. `node scripts/verificar-contrato.mjs --tipo=tabela | grep -c 'PENDENTE tabela notification'` → `0` (nenhuma das duas pendente).

**Não fazer**
- Não criar a tabela `alerta` nem regra de alerta (E163, E164).
- Não criar função de borda de envio (E275).
- Não publicar no Realtime (E126).

### E028 — Criar a observabilidade no molde do Supply: batimentos, alertas de sistema, saúde de dependências e idempotência de webhook
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E016, E017, E019
- **Contrato:** tabelas `cron_heartbeats`, `system_alerts`, `dependency_health`, `edge_function_calls`, `webhook_events` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); grupo G13 de `plano/contrato/permissoes.md`; colunas em `pesquisa/08_padroes_do_ecossistema.md`, seções 3.1 e 6
- **Arquivos:** `supabase/migrations/<carimbo>_observabilidade.sql`, `supabase/rollbacks/<carimbo>_revert_observabilidade.sql`, `supabase/tests/observabilidade.test.sql`

**O que fazer**
1. No clone do molde, leia a forma atual das cinco tabelas e de `dependency_health_history` em `types.ts`, e a definição em `supabase/migrations/`. Confira as colunas com as seções 3.1 e 6 da pesquisa 08.
2. Crie a migração `observabilidade` com as cinco tabelas e com `dependency_health_history`, iguais às da origem, com comentários em português.
3. Copie do molde, com o mesmo nome, assinatura e corpo: `upsert_cron_heartbeat`, `cron_watchdog`, `_invoke_edge_function` e `check_rate_limit`, mais a tabela de apoio que `check_rate_limit` usa.
4. Ligue RLS em todas. Em `cron_heartbeats`, `edge_function_calls`, `webhook_events` e na tabela de apoio do limite de taxa, não crie política, tire tudo de `anon` e de `authenticated` (`revoke all`) e dê `grant` só a `service_role` (grupo G13: infraestrutura). Em `system_alerts`, `dependency_health` e `dependency_health_history`, copie as políticas da origem e dê a `authenticated` só os comandos que elas cobrem.
5. Para cada função: `revoke all ... from public, anon`; execução para `service_role` e, só onde a origem der, para `authenticated`.
6. Escreva a prova, a reversão e o teste; rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Chaves da origem: `cron_heartbeats` por `job_name`; `edge_function_calls` por `request_id`; `dependency_health` é linha única (`id` booleano); `webhook_events` tem unicidade por `source` e `idempotency_key`, que é a base da idempotência de toda entrada por webhook (Logcomex, rastreio, Portal Único).
- Se a origem tiver política nas três tabelas do grupo G13, não copie: vale `plano/contrato/permissoes.md`, e a divergência vai na PR.
- `_invoke_edge_function` chama função de borda por `pg_net` e lê segredo em `vault.decrypted_secrets`. Copie o corpo sem trocar o nome dos segredos; os nomes são documentados e criados na E029.
- Nada é agendado aqui: `cron_watchdog` (a cada 15 minutos) e as demais rotinas entram na E228.
- `webhook_events.request_headers` não guarda cabeçalho de autenticação; quem filtra é o módulo de idempotência da E225. Deixe a regra no comentário da coluna.
- `system_alerts` é alerta para o time técnico. O alerta de negócio do Comex é a tabela `alerta` (E164).
- Casos do teste: `upsert_cron_heartbeat` duas vezes para a mesma rotina deixa uma linha com contagem 2; segunda inserção em `webhook_events` com o mesmo par `source` e `idempotency_key` levanta `23505`; como `authenticated`, ler `cron_heartbeats`, `edge_function_calls` ou `webhook_events` levanta `42501`; `cron_watchdog()` com um batimento antigo cria linha em `system_alerts`; `check_rate_limit` libera abaixo do limite e barra acima (com os argumentos da assinatura do molde).

**Pronto quando**
- [ ] As cinco tabelas do contrato e `dependency_health_history` existem como na origem.
- [ ] As três tabelas do grupo G13 têm RLS ligada, zero políticas e nenhum `grant` para `authenticated`.
- [ ] As quatro funções existem e `anon` não as executa.
- [ ] `select count(*) from cron.job` continua 0.
- [ ] O teste passa com os cinco grupos de casos.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from pg_policies where tablename in ('cron_heartbeats','edge_function_calls','webhook_events');` → `0`. Consulta: `select has_table_privilege('authenticated', 'public.webhook_events', 'SELECT');` → `f`.

**Não fazer**
- Não agendar rotina nem gravar segredo no cofre (E228, E029).
- Não criar a função de borda `saude` nem os módulos `_shared` (E221 a E227).
- Não copiar `query_telemetry`, `telemetry_logs` nem outras tabelas do molde que o contrato não lista.

### E029 — Configurar o cofre de segredos do banco e a cifragem dos dados bancários
- **Fase:** F01 · **Tipo:** banco
- **Depende de:** E005, E010, E016, E017, E028
- **Contrato:** `plano/contrato/dados_00_convencoes.md`, seção 10 (dado sensível); segredos `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER` (`plano/contrato/integracoes.md`, seção 6)
- **Arquivos:** `supabase/migrations/<carimbo>_cofre_segredos.sql`, `supabase/rollbacks/<carimbo>_revert_cofre_segredos.sql`, `supabase/tests/cofre_segredos.test.sql`, `supabase/seeds/dev/05_cofre.sql`, `docs/operacao/cofre_de_segredos.md`, `docs/banco/dado_sensivel.md`

**O que fazer**
1. Crie a migração `cofre_segredos`. Primeiro bloco: tire de `anon` e de `authenticated` qualquer privilégio no esquema `vault` e em `vault.decrypted_secrets` (`revoke`, repetível).
2. Na mesma migração, crie `public.cifrar_conta(texto text) returns text` (`language plpgsql`, `volatile`, `security definer`, `set search_path = public, pg_temp`): lê a chave em `vault.decrypted_secrets` com `name = 'DADOS_BANCARIOS_CHAVE'` e devolve `translate(encode(extensions.pgp_sym_encrypt(texto, <chave>, 'cipher-algo=aes256, compress-algo=0'), 'base64'), E'\n', '')`.
3. Crie `public.decifrar_conta(cifra text) returns text`, com os mesmos atributos, mas `stable`: lê a mesma chave e devolve `extensions.pgp_sym_decrypt(decode(cifra, 'base64'), <chave>)`.
4. Nas duas: argumento nulo ou vazio levanta `22023`; chave ausente ou vazia no cofre levanta exceção com a mensagem "Segredo DADOS_BANCARIOS_CHAVE ausente no cofre", sem valor padrão. Depois, `revoke all on function ... from public, anon, authenticated, service_role`: só função `security definer` do mesmo dono chama.
5. Crie `supabase/seeds/dev/05_cofre.sql`, só para o banco local: aborta se `auth.users` tiver e-mail que não termine em `@comex.test`; para `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER`, se não houver linha com o nome em `vault.secrets`, chama `vault.create_secret(encode(extensions.gen_random_bytes(32), 'base64'), '<nome>')`. O valor é gerado na hora e não aparece em arquivo.
6. Leia no corpo de `_invoke_edge_function` (E028) os nomes dos segredos que ela busca no cofre. Escreva `docs/operacao/cofre_de_segredos.md` com esses nomes e os dois do passo 5: para que serve, quem lê, quem cria e como criar com `vault.create_secret` (local: a semente ou o desenvolvedor; produção: o dono, na E488).
7. Escreva `docs/banco/dado_sensivel.md` com as regras da lista abaixo, para as etapas E075, E182, E205 e E409 seguirem.
8. Escreva a prova (as duas funções existem e nenhum dos três papéis as executa; `anon` e `authenticated` sem `usage` em `vault`), a reversão e o teste; rode `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- A cifra é feita dentro do banco, com `pgcrypto` e AES-256. A chave fica só no cofre; nenhuma função de borda, nem o front, a conhece. Não existe módulo de cifragem em `supabase/functions/_shared/`.
- O cofre guarda também os segredos de infraestrutura lidos por rotina do banco, como no molde. Nenhum valor de segredo aparece em migração, semente, teste ou documento: só o nome.
- A migração não cria os segredos: em produção quem cria é o dono. Por isso a prova da migração não exige que eles existam.
- `LINK_PUBLICO_PEPPER` é a chave do HMAC dos tokens públicos, lida por `criar_link_publico` e `validar_link_publico` (E192). Trocar o valor invalida os links já enviados.
- Perder `DADOS_BANCARIOS_CHAVE` torna ilegíveis as contas gravadas: o documento manda o dono guardar uma cópia fora do sistema. Trocar a chave exige decifrar e cifrar de novo todas as linhas na mesma transação; descreva o procedimento no documento, sem implementar.
- Regras de `docs/banco/dado_sensivel.md`: dado bancário fica só em `fornecedor_dado_bancario`, nunca em tabela de processo ou de pagamento; quem cifra é `propor_dado_bancario`, com `cifrar_conta`, e quem decifra é só `fornecedor_dado_bancario_ler`, com `decifrar_conta` (E182); a leitura é restrita a `comex_ve_dado_bancario()` e cada uma grava `audit_logs`; o gatilho de auditoria não copia `conta`; log, atividade, alerta e mensagem de erro nunca trazem a conta; token de link público guarda só o hash; segredo de integração nunca fica em tabela.
- Casos do teste, dentro da transação: se o segredo não existir (a integração contínua pode rodar sem a semente), o teste cria um com valor aleatório. Cifrar e decifrar devolve o texto original; duas cifras do mesmo texto são diferentes; a cifra de um texto de 8 caracteres tem 60 caracteres ou mais e não tem quebra de linha; cifra adulterada em um caractere falha ao decifrar; sem o segredo, `cifrar_conta` levanta erro; `anon`, `authenticated` e `service_role` recebem `42501` nas duas funções; `anon` e `authenticated` sem `usage` em `vault` e sem `select` em `vault.decrypted_secrets`.

**Pronto quando**
- [ ] As duas funções existem, com `search_path` fixo, e nem `authenticated` nem `service_role` as executam.
- [ ] Depois de `npx supabase db reset`, o cofre local tem os dois segredos, e rodar a semente de novo não duplica nem troca o valor.
- [ ] O teste de banco passa com os sete casos.
- [ ] `docs/operacao/cofre_de_segredos.md` lista os nomes dos segredos, sem valor, e `docs/banco/dado_sensivel.md` tem as regras.
- [ ] `git grep -nE '(DADOS_BANCARIOS_CHAVE|LINK_PUBLICO_PEPPER)=.' -- . ':!plano'` não acha nenhuma linha.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select has_function_privilege('authenticated', 'public.decifrar_conta(text)', 'execute'), has_function_privilege('service_role', 'public.decifrar_conta(text)', 'execute'), has_schema_privilege('authenticated', 'vault', 'usage');` → `f | f | f`. Consulta: `select count(*) from vault.secrets where name in ('DADOS_BANCARIOS_CHAVE','LINK_PUBLICO_PEPPER');` → `2`.

**Não fazer**
- Não criar a tabela `fornecedor_dado_bancario` (E075) nem `fornecedor_dado_bancario_ler` (E182).
- Não gravar segredo, nem de exemplo, em arquivo versionado.
- Não cifrar em função de borda nem copiar o módulo de cifragem do molde.

### E030 — Configurar o Auth (e-mail, convites, senha, URLs) e criar os buckets do Storage
- **Fase:** F01 · **Tipo:** infra
- **Depende de:** E005, E017
- **Contrato:** telas `/entrar`, `/recuperar-senha` e `/definir-senha` (`plano/contrato/telas_1_acesso_inicio_processos.md`); coluna `bucket` da tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`); variáveis `APP_URL`, `RESEND_API_KEY` e `ALERT_EMAIL_FROM` (`plano/contrato/integracoes.md`, seção 6)
- **Arquivos:** `supabase/config.toml`, `supabase/templates/convite.html`, `supabase/templates/recuperacao.html`, `supabase/migrations/<carimbo>_storage_buckets.sql`, `supabase/rollbacks/<carimbo>_revert_storage_buckets.sql`, `supabase/tests/storage_buckets.test.sql`, `docs/operacao/auth_e_storage.md`

**O que fazer**
1. Em `supabase/config.toml`, seção `[auth]`: `site_url = "http://localhost:8080"`; `additional_redirect_urls` com `http://localhost:8080/definir-senha`; `enable_signup = false`; `enable_anonymous_sign_ins = false`; `minimum_password_length = 10`.
2. Em `[auth.email]`: entrada por e-mail e senha ligada; cadastro aberto desligado; troca de e-mail com confirmação dupla.
3. Crie os modelos de e-mail em português, `supabase/templates/convite.html` e `supabase/templates/recuperacao.html`, e aponte-os em `[auth.email.template.invite]` e `[auth.email.template.recovery]` (`subject` e `content_path`). O link dos dois leva a `/definir-senha`.
4. Crie a migração `storage_buckets`: insira em `storage.buckets` os cinco buckets `documentos`, `fotos`, `importacoes`, `relatorios` e `publico`, todos com `public = false`, com `on conflict (id) do nothing`.
5. Em todos os buckets, `file_size_limit` de 20 MB (limite de anexo de `plano/contrato/regras_complementares.md`). Restrinja os tipos de arquivo onde o contrato permite deduzir: `fotos` só imagem; `importacoes` só CSV e XLSX; `relatorios` só CSV, XLSX e PDF. `documentos` e `publico` ficam sem restrição de tipo no bucket.
6. Escreva a prova, a reversão e o teste.
7. Escreva `docs/operacao/auth_e_storage.md`: o que está no `config.toml`, o que o dono precisa configurar no projeto da nuvem (URLs com o valor de `APP_URL`, envio de e-mail pelo Resend, modelos) e a convenção de caminho do item abaixo.
8. Rode `npx supabase config validate`, `npx supabase db reset` e `npm run teste:banco`.

**Detalhes que não podem faltar**
- Não existe cadastro aberto: usuário entra por convite do administrador (função de borda `admin-usuarios`, E291) e define a senha em `/definir-senha`, com mínimo de 10 caracteres. Entrada anônima fica desligada, porque usuário anônimo recebe o papel `authenticated` do banco.
- Os cinco buckets são privados, inclusive `publico`: nada é servido a `anon`. O que é público passa por função de borda com token e por URL assinada com prazo. Convenção de caminho, igual à de `anexo.caminho`: `<tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>`.
- As políticas de `storage.objects` são da E204. Até lá, só `service_role` lê e grava arquivo.
- E-mail em produção sai pelo Resend, como no molde. Os dados de SMTP não estão em `pesquisa/`: confira na documentação do Resend antes de preencher, e nunca grave a chave no `config.toml`. Aviso do registro de mudanças da Supabase (03/06/2026): em projeto novo do plano gratuito, os modelos de e-mail só podem ser personalizados com SMTP próprio.
- No banco local os e-mails caem na caixa de teste do CLI (seção `[local_smtp]`, antigo `[inbucket]`).
- Aplicar esta configuração no projeto da nuvem mexe em infraestrutura: fica para o dono, nas etapas E488 e E489. Aqui não se usa `config push`.
- O contrato aceita como anexo PDF, JPG, PNG, WEBP, XLSX e DOCX. Quem recusa os outros tipos é a tela e a função de borda que recebe o arquivo; o bucket `documentos` fica aberto porque a aba Aduana também anexa XML de declaração e de nota (E372 e E373).
- Casos do teste: os cinco buckets existem, todos com limite de 20 MB; nenhum é público; como `authenticated`, `select count(*) from storage.objects` devolve 0.

**Pronto quando**
- [ ] `npx supabase config validate` não aponta erro.
- [ ] `enable_signup = false`, `enable_anonymous_sign_ins = false` e `minimum_password_length = 10` estão no `config.toml`.
- [ ] Os cinco buckets existem, todos privados e com `file_size_limit = 20971520`.
- [ ] Um convite criado no painel local chega à caixa de teste com o texto em português e link para `/definir-senha`.
- [ ] `docs/operacao/auth_e_storage.md` existe, sem chave nem senha.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*), bool_or(public) from storage.buckets where id in ('documentos','fotos','importacoes','relatorios','publico');` → `5 | f`. `grep -n 'minimum_password_length' supabase/config.toml` → `minimum_password_length = 10`.

**Não fazer**
- Não criar política de Storage (E204) nem a tabela `anexo` (E035).
- Não ligar segundo fator, provedor social nem SMS.
- Não aplicar nada no projeto da nuvem.

### E031 — Criar o script de geração de tipos do banco e as sementes de desenvolvimento (grupo, empresa, um usuário por papel)
- **Fase:** F01 · **Tipo:** infra
- **Depende de:** E019, E021, E023, E025, E030
- **Contrato:** `plano/README.md`, seção 5 (tipos TypeScript regenerados e commitados); `plano/00_VISAO_E_ARQUITETURA.md`, seção 6 (`src/integrations/supabase/types.ts`); papéis na seção 5 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `scripts/gerar-tipos.mjs`, `src/integrations/supabase/types.ts`, `supabase/seeds/dev/00_base.sql`, `docs/agentes/banco_local.md`

**O que fazer**
1. Substitua o arquivo provisório `scripts/gerar-tipos.mjs`. Ele chama `npx supabase gen types typescript --schema public` contra o banco local e grava a saída em `src/integrations/supabase/types.ts`. Com `--conferir`, gera em memória, compara com o arquivo e sai com 1 se diferir.
2. Rode `npm run gerar:tipos` e commite `src/integrations/supabase/types.ts`.
3. Crie `supabase/seeds/dev/00_base.sql`, repetível (`on conflict do nothing`), com identificadores fixos: um grupo ("Grupo Promo — desenvolvimento"), uma empresa ("Promo Brindes — desenvolvimento") e sete usuários, um por papel.
4. E-mails dos usuários: `admin@comex.test`, `diretor@comex.test`, `coordenador@comex.test`, `comprador@comex.test`, `financeiro@comex.test`, `assistente@comex.test`, `leitor@comex.test`, com os papéis `admin`, `diretor`, `coordinator`, `buyer`, `finance`, `assistente` e `viewer`.
5. Para cada usuário, grave: `auth.users` e `auth.identities` (provedor `email`, e-mail confirmado); `profiles` com `tenant_id` e `current_organization_id`; `user_roles`; `user_tenants` com `is_default = true`; `user_organizations`; e `acesso_usuario` com um `colaborador_id` fixo e `auth_user_id` do usuário.
6. A senha de cada usuário nasce aleatória: `extensions.crypt(gen_random_uuid()::text, extensions.gen_salt('bf'))`.
7. Em `docs/agentes/banco_local.md`, acrescente: a lista dos sete usuários e como definir uma senha local, com um `update` em `auth.users` digitado pelo desenvolvedor e nunca versionado.
8. Rode `npx supabase db reset`, `npm run teste:banco` e `npm run gerar:tipos -- --conferir`.

**Detalhes que não podem faltar**
- Nenhuma senha em arquivo versionado, nem de desenvolvimento. O domínio `comex.test` não existe na internet: nenhum e-mail real é usado.
- Primeira instrução da semente: abortar com exceção se existir em `auth.users` algum e-mail que não termine em `@comex.test`. Isso impede a semente de rodar em banco que não seja o local.
- A semente é a primeira a rodar (`sql_paths` da E005), antes de `05_cofre.sql` e `10_kit_eventos.sql`. Só roda no `db reset` local, pela configuração `[db.seed]` da E005. Nenhum fluxo de produção usa `supabase/seeds/dev/`.
- Antes de escrever o `insert` em `auth.users` e `auth.identities`, confira as colunas obrigatórias no banco local (`\d auth.users`); os campos de token de texto ficam como texto vazio, não nulos.
- Se o molde cria o perfil por gatilho (E019), a semente atualiza o perfil criado em vez de inserir outro.
- Os identificadores são fixos (por exemplo, terminados em `0001` a `0007`) para que documentos e testes de ponta a ponta possam citá-los. Os testes pgTAP não dependem da semente.
- Com `--conferir`, o script não escreve em disco. O comando do CLI aponta para o banco local por padrão no CLI v3; confira com `npx supabase gen types --help`.
- `types.ts` é gerado: ninguém edita à mão. Toda etapa de banco, daqui em diante, termina com `npm run gerar:tipos` e commita o resultado.

**Pronto quando**
- [ ] `npm run gerar:tipos -- --conferir` sai com 0 logo depois de `npx supabase db reset`.
- [ ] `src/integrations/supabase/types.ts` contém as tabelas `tenants`, `profiles`, `outbox` e `tarefas`.
- [ ] Depois do `db reset` existem 1 grupo, 1 empresa e 7 usuários, cada um com um papel diferente.
- [ ] Rodar a semente duas vezes não duplica nada.
- [ ] `grep -c "crypt('" supabase/seeds/dev/00_base.sql` devolve `0`: nenhuma senha literal é passada a `crypt`.

**Como verificar**
`npx supabase db reset` → sem erro. Consulta: `select count(*), count(distinct r.role) from auth.users u join public.user_roles r on r.user_id = u.id where u.email like '%@comex.test';` → `7 | 7`. Consulta: `select count(*) from acesso_usuario where auth_user_id is not null;` → `7`. `npm run gerar:tipos -- --conferir; echo $?` → `0`.

**Não fazer**
- Não criar dado de demonstração de negócio (processo, fornecedor, produto): isso é da E220.
- Não criar usuário real nem empresa real (E498).
- Não pôr a semente de desenvolvimento em `supabase/seeds/` fora de `dev/`.

### E032 — Testar a base: papéis, isolamento por empresa, auditoria, gatilhos padrão e rota de eventos
- **Fase:** F01 · **Tipo:** teste
- **Depende de:** E017, E018, E019, E022, E023, E025, E026, E028, E031
- **Contrato:** `plano/contrato/dados_00_convencoes.md`, seções 5, 6 e 8; `plano/contrato/permissoes.md` (regras gerais); `plano/contrato/integracoes.md`, seção 5.3 (regras de publicação)
- **Arquivos:** `supabase/tests/base_modelo_padrao.test.sql`, `supabase/tests/base_isolamento.test.sql`, `supabase/tests/base_auditoria.test.sql`, `supabase/tests/base_rota_eventos.test.sql`

**O que fazer**
1. `base_modelo_padrao.test.sql`: dentro da transação, crie a tabela `teste_padrao` copiando `docs/banco/modelos/migracao.sql` (colunas padrão, dois gatilhos, RLS, `grant`, política restritiva e uma política de leitura e escrita para comprador). Prove que o modelo funciona de ponta a ponta.
2. No mesmo arquivo: comprador insere sem informar `tenant_id` e a linha nasce com a empresa dele (`a_fill_tenant_id`) e com `created_by` preenchido; `update` grava `updated_at` e `updated_by`; leitor não insere (`42501`).
3. `base_isolamento.test.sql`: crie dois grupos com `testes.criar_empresa` e um comprador em cada com `testes.criar_usuario`. O comprador do grupo A não lê linha do grupo B em `teste_padrao`, `tenants`, `profiles` e `user_tenants`; inserir com o `tenant_id` do grupo B é recusado (`42501`); alterar linha do grupo B altera 0 linhas.
4. `base_auditoria.test.sql`: a cadeia de `audit_logs` se mantém depois de cinco inserções intercaladas de dois usuários; nenhum papel do aplicativo altera ou apaga a trilha; só administrador lê.
5. `base_rota_eventos.test.sql`: com um destino de teste que assina `kit.rota.teste`, `eventos_rota_testar('comex', '<destino>')` cria o evento em `outbox` e a entrega pendente; `eventos_receber` com o mesmo `evento_id` duas vezes deixa uma linha em `evento_inbox`; evento recebido sem tratador fica com `motivo = 'sem_tratador'` depois de `evento_inbox_processar`.
6. Rode `npx supabase db reset` e `npm run verificar`.
7. Prove a entrada por papel com o roteiro de "Como verificar" e cole a saída na PR.

**Detalhes que não podem faltar**
- Todos os testes criam os próprios dados e terminam em `rollback`. Nenhum depende da semente da E031.
- Cada teste tem de falhar quando a regra é removida: para um caso de cada arquivo, remova a regra dentro da transação (por exemplo, `drop policy` da política restritiva), mostre a falha na PR e desfaça.
- Use as assinaturas de `eventos_receber` e `evento_inbox_processar` que estão no modelo do kit (`supabase/promo-tarefas/promo_eventos_modelo.sql`).
- O teste de rota é de banco: prova publicação, distribuição e recebimento sem duplicar. A entrega por HTTP entre funções de borda é provada na E228 e na E294.
- Achou defeito em objeto do molde ou do kit: não conserte aqui. Registre em "Achados" e, se for do kit, abra o pedido no repositório dele para o dono.
- A entrada por papel usa a senha local que o desenvolvedor definiu conforme `docs/agentes/banco_local.md`, guardada só na variável `SENHA_DEV` do terminal.
- Estes arquivos entram no `npm run verificar` e na tarefa `banco` da integração contínua.

**Pronto quando**
- [ ] Os quatro arquivos passam em `npm run teste:banco`.
- [ ] A PR mostra, para cada arquivo, uma falha provocada pela remoção de uma regra.
- [ ] Os sete usuários da semente entram pela API local e `perfil_atual` devolve o papel certo de cada um.
- [ ] `npm run verificar` termina com código 0.
- [ ] `npm run verificar:contrato` mostra 37 tabelas, 1 função e 4 funções de borda prontas.

**Como verificar**
`npx supabase db reset && npm run verificar` → código 0. Entrada por papel, com `API_URL` e a chave pública vindas de `npx supabase status -o env` (aqui em `CHAVE_PUBLICA`): `for p in admin diretor coordenador comprador financeiro assistente leitor; do curl -s -X POST "$API_URL/auth/v1/token?grant_type=password" -H "apikey: $CHAVE_PUBLICA" -H "Content-Type: application/json" -d "{\"email\":\"$p@comex.test\",\"password\":\"$SENHA_DEV\"}" | grep -c access_token; done` → sete linhas com `1`. `node scripts/verificar-contrato.mjs --tipo=tabela | head -1` → `tabela: 37 de 187 prontas`.

**Não fazer**
- Não testar tabela de negócio: cada etapa de tabela traz o próprio teste, e a auditoria completa por papel é das etapas E197 a E203.
- Não deixar a tabela `teste_padrao` no banco: ela só existe dentro da transação do teste.
- Não corrigir o molde nem o kit.

## Anotações de quem escreveu a fase

Só ficaram os pontos ainda sem resposta em `plano/contrato/`. O executor relata na PR o que encontrar.

- E018: `tenants` do molde tem coluna do tipo `enum` `regime_tributario`, e o contrato tem a tabela `regime_tributario` (E055): os dois nomes não cabem no mesmo esquema. A seção 4 de `dados_00_convencoes.md` só cita `app_role` como `enum`, mas as tabelas herdadas usam outros (`tenant_status`, `audit_action_type`).
- E018 e E019: o roteiro põe `app_role` na E019, mas `user_tenants.role` (E018) precisa do tipo; e as funções `get_user_grupo_id` e `tenant_in_my_group`, listadas com a base multiempresa, leem `profiles` (E019). As etapas resolvem a ordem; o contrato não trata disso.
- E019: nenhuma etapa do roteiro carrega `permissions` e `role_permissions`. A função `perfil_no_meu_grupo` e o gatilho que cria o perfil não estão na lista de funções a copiar.
- Parte A.1 de `dados_01_base_e_transversais.md`: manda copiar `trg_assign_numero_sequencial`, mas nenhuma etapa a cria e nenhuma tabela do Comex tem a coluna `numero` que ela exige (a numeração do Comex é de `gerar_codigo`, E168). Não foi incluída.
- E023: o contrato não define o `time_id` do quadro "Importação" (identificador do time no Departamento Pessoal), e a pesquisa não registra o nome do arquivo do modelo de tarefas do kit.
- E024: `chave_mestra_alvo` tem chave primária `tabela`, o que impede declarar `parceiro` como fornecedor e transportadora; a entidade empresa do kit é `singu_empresa_id`, e a tabela `empresa` usa `finance_empresa_id`, que não está no registro do kit; o roteiro não diz em que etapa cada alvo é declarado (a E024 aponta E061, E063, E068 e E095).
- E025 e E197: `documento_tipo`, `custo_categoria` e as seis tabelas do G02 também cabem no texto do G01 ("todas de `dados_02_referencia.md`"). As etapas usam a regra "grupo que cita a tabela pelo nome vence".
- E028: `check_rate_limit` precisa de tabela de apoio que o contrato não lista; `dependency_health_history` é citada sem bloco de tabela; para `webhook_events`, `edge_function_calls` e `cron_heartbeats` o grupo G13 (sem política) pode divergir de "manter as políticas da origem".
- E030: o contrato não diz se há segundo fator (o molde tem), e não há em `pesquisa/` os dados de SMTP do Resend.
- E031: o contrato não diz como os usuários de desenvolvimento recebem senha sem quebrar a regra de não versionar segredo.
