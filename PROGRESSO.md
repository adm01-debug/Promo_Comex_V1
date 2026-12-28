# Progresso

Registro de execução do plano de `plano/`. A rotina de fechamento de cada etapa está em `CONTRIBUINDO.md`, seção "Como marcar uma etapa".

## Etapas

| Etapa | Situação | Data | PR | Evidência |
| --- | --- | --- | --- | --- |
| E001 | aguardando dono | 27/12/2026 | #13 | `docs/pre-requisitos.md`, molde e kit, decisões do dono |
| E002 | aguardando dono | 27/12/2026 | #13 | estrutura de pastas, `.gitignore`, `.editorconfig`, `.gitattributes` |
| E003 | aguardando dono | 27/12/2026 | #13 | `CONTRIBUINDO.md` e modelo de PR |
| E004 | aguardando dono | 27/12/2026 | #13 | `package.json` com 11 scripts, `.npmrc`, `.nvmrc`; `npm run lint` código 0 |
| E005 | aguardando dono | 27/12/2026 | #13 | Supabase CLI 3.8.0, `supabase/config.toml`, `docs/banco/` |
| E006 | aguardando dono | 27/12/2026 | #13 | `vite build` código 0; página de estado em `src/App.tsx` |
| E007 | aguardando dono | 27/12/2026 | #13 | `npx tsc -b` código 0; ESLint com a trava de `service_role` |
| E008 | aguardando dono | 27/12/2026 | #13 | `npx vitest run` código 0 |
| E009 | aguardando dono | 27/12/2026 | #13 | `deno task verificar` código 0 |
| E010 | aguardando dono | 27/12/2026 | #13 | `npm run teste:banco` → `All tests successful. Files=2, Tests=4`; teste destrutivo deu `Result: FAIL` |
| E011 | aguardando dono | 27/12/2026 | #13 | `.github/workflows/main.yml` com 4 tarefas; `actionlint` código 0 |
| E012 | aguardando dono | 27/12/2026 | #13 | `node scripts/validar-ambiente.mjs` → `48 variáveis conferidas`, código 0; `npx vitest run` → 18 testes |
| E013 | aguardando dono | 27/12/2026 | #13 | `node scripts/verificar-contrato.mjs` → 495 pendentes, código 0; `--estrito` código 1; 30 testes |
| E014 | aguardando dono | 27/12/2026 | #13 | este arquivo, a seção "Como marcar uma etapa" e o checklist |
| E015 | aguardando dono | 28/12/2026 | — | cria projeto Supabase com custo mensal: espera aprovação escrita do dono antes de abrir PR (D-01) |
| E016 | aguardando dono | 28/12/2026 | #13 | `npx supabase db reset` código 0; `npm run teste:banco` → `Tests=23, Result: PASS`; teste negativo com `unaccent` em `lixo` deu `Failed test 10` |
| E017 | aguardando dono | 28/12/2026 | #13 | `db reset` código 0; `npm run teste:banco` → `Tests=43, Result: PASS`; teste negativo sem o `revoke` de `authenticated` deu `ERROR: E017: authenticated nao pode executar`; modelo de migração e de reversão rodados no banco com `psql`, código 0 |
| E018 | aguardando dono | 28/12/2026 | #13 | `db reset` código 0; `npm run teste:banco` → `Files=5, Tests=76, Result: PASS`; consultas do pronto-quando → `4` tabelas com RLS e `7` valores em `app_role`; reversão rodada com `psql` código 0 (0 tabelas e 0 tipos sobraram); teste negativo sem o `revoke` de `anon` deu `ERROR: E018: anon nao pode ler public.tenants` |
| E019 | aguardando dono | 29/12/2026 | #13 | `db reset` código 0; `npm run teste:banco` → `Files=6, Tests=108, Result: PASS`; consultas do pronto-quando → `8` tabelas com política e `f` para `anon` em `has_role`/`get_my_permissions`; reversão rodada com `psql` código 0 e nenhum objeto da E019 sobrando, com `organizations`/`tenants`/`user_tenants`/`user_organizations` e as 4 funções da E018 intactas; teste negativo com `execute` de `has_role` para `anon` deu `ERROR: E019: anon nao executa has_role` |
| E020 | aguardando dono | 29/12/2026 | #13 | kit 0.23.1, commit 48ae0cb, instalado por `vendor-sync.mjs` (235 arquivos, `src/vendor/promo-tarefas`, `_shared/promo-tarefas`, as 4 funcoes de borda, `supabase/promo-tarefas`, os 2 scripts e `.promo-tarefas.lock`); `check-promo-tarefas.mjs` → 0; `grep -c 'verify_jwt = false' supabase/config.toml` → 4; `npm run verificar` → 0 (30 vitest, `Files=6, Tests=108, Result: PASS`); `borda: 4 de 60 prontas`; teste negativo editando um arquivo da copia → exit 1, restaurado |
| E021 | aguardando dono | 28/12/2026 | #13 | `20261228172000_kit_acessos.sql` com o modelo embutido entre as marcas, identico ao `promo_acessos_modelo.sql` (`diff` sem diferenca); `check-migrations.mjs` e `check-promo-tarefas.mjs` → 0; `db reset` → 0; `npm run teste:banco` → `Files=7, Tests=127, Result: PASS` (19 assercoes do `kit_acessos`); consulta do pronto-quando → `4`; reversao rodada com `psql` → 0 funcao e 0 tabela sobrando, E018/E019 intactas; teste negativo com funcao inexistente na prova deu `ERROR: E021: modelo de acessos incompleto: funcao acesso_inexistente` |
| E022 | aguardando dono | 28/12/2026 | #13 | `20261228173000_kit_eventos.sql` com o `promo_eventos_modelo.sql` embutido entre as marcas, identico ao arquivo do kit (`diff` sem diferenca); prova do hospedeiro (7 tabelas com RLS e zero politica, 8 funcoes presentes, `anon`/`authenticated` sem execucao em 3 delas); seed `10_kit_eventos.sql` cria o destino `comex`; `check-migrations.mjs` e `check-promo-tarefas.mjs` → 0; `db reset` → 0; `npx supabase test db` → `Files=8, Tests=154, Result: PASS` (27 assercoes do `kit_eventos`); consultas do pronto-quando → `0` politicas, `comex|t|PROMO_EVENTOS_COMEX`, nenhuma migracao com endereco; reversao corrigida (gatilho -> views -> funcoes -> tabelas) → 0 tabela, 0 view, 0 funcao sobrando, E018/E019/E021 intactas; teste negativo trocando uma tabela na prova deu `ERROR: E022: modelo de eventos incompleto: tabela evento_inbox_erros_xx` |
| E023 | aguardando dono | 28/12/2026 | #13 | `20261228174000_kit_tarefas.sql` com `promo_tarefas_modelo.sql` embutido entre as marcas, identico ao arquivo do kit (o bloco 3 do molde do Supply, comparado com `diff`, so difere nas linhas de comentario que separam os modelos); prova do hospedeiro (tabelas do contrato com RLS, `tarefas_pode`/`tarefas_processar_evento`/`tarefas_varrer_atrasos`, view do inbox, `authenticated` sem `DELETE` em `tarefas`, quadro `comex`/`importacao` com 6 colunas com nome e posicao); quadro repetivel (`insert` do que falta + `update` do que divergiu); `npx supabase db reset` → 0 duas vezes seguidas (idempotente); `npx supabase test db` → `Files=9, Tests=185, Result: PASS` (31 assercoes do `kit_tarefas`); consultas do pronto-quando → `Importação\|6`, `has_table_privilege(...DELETE)` = `f`, `0` regra de `comex`; reversao medida no catalogo (gatilho -> view -> tabelas -> funcoes presas em CHECK -> funcoes -> colunas de `acesso_usuario`) → 0 funcao, 0 tabela, 0 gatilho, 0 view sobrando, E018/E019/E021 intactas; teste negativo renomeando a coluna Aguardando → `ERROR: E023: modelo de tarefas incompleto` e `reset` exit 1 |
| E024 | aguardando dono | 28/12/2026 | #13 | `20261228175000_kit_chaves_mestras.sql` com `modelo_chaves_mestras.sql` embutido entre as marcas (`diff` → sem diferenca); prova do hospedeiro (as duas tabelas com RLS, as duas funcoes, a view, as 9 entidades conferidas por entidade+coluna+tipo e nao so por contagem, `chave_mestra_alvo` vazia, `authenticated` sem grant e sem execucao); `npx supabase db reset` → 0; `npx supabase test db` → `Files=10, Tests=205, Result: PASS` (20 assercoes do `kit_chaves_mestras`); consultas do pronto-quando → `9 | 0`, RLS `2`; reversao → 0 objeto sobrando e reset de novo 0; negativos: coluna do cliente trocada por `cnpj_cpf` → `E024: modelo de chaves mestras incompleto: registro com 8 das 9 entidades`, alvo declarado → `chave_mestra_alvo com 1 linhas (esperado 0)` |
| E025 | aguardando dono | 28/12/2026 | #13 | `scripts/gerar-matriz-permissoes.mjs` le `plano/contrato/permissoes.md` e gera `docs/banco/matriz_de_permissoes.md` (190 tabelas: 163 com grupo proprio, 27 herdando o grupo da origem; `--conferir` → 0; 15 testes do gerador). Bug do gerador encontrado e corrigido: `matchAll` com `/g` ignora `/i` em V8 e o CamelCase do contrato (`doGrupo`) ficava fora da matriz. `20261228180000_funcoes_autorizacao.sql`: `comex_papel_em(app_role[])` mais as cinco perguntas de negocio (`comex_ve_financeiro`, `comex_edita_financeiro`, `comex_ve_dado_bancario`, `comex_pode_forcar_etapa`, `comex_pode_configurar`) e `perfil_atual()` jsonb; todas security definer com `search_path = public, pg_temp`, `revoke` de `public`/`anon`, `execute` so para `authenticated` e `service_role`. `npx supabase db reset` → 0; `npm run verificar` → 0 (lint, typecheck, vitest, deno, banco e contrato); `npx supabase test db` → `Files=11, Tests=252, Result: PASS` (47 assercoes do arquivo, 35 delas a tabela-verdade 7 papeis x 5 funcoes). **Prova negativa:** tirar `buyer` do array de `comex_ve_financeiro` deixa a suite vermelha em `not ok 12 - buyer ve o financeiro` (`FAIL`), e so restaurar a migracao devolve o verde. Reversao `20261228180000_revert_funcoes_autorizacao.sql` executada: 7 funcoes derrubadas, 0 sobra das sete, `current_tenant_id()` preservada, reset de volta → 0. Licao registrada em `docs/banco/testes_de_banco.md`: trocar de sessao e medir na mesma instrucao, nunca em duas — o `insert` guardava o valor de sessao anterior e escondia a troca. |
| E026 | aguardando dono | 28/12/2026 | #13 | `20261228200000_auditoria.sql` copia do molde os tipos `audit_action_type` (10 valores, `export` incluso) e `audit_entity_type` (8), `audit_logs` com as colunas da cadeia, `security_logs` e `audit_logs_ancora`, mais 11 indices; `audit_log_conteudo_canonico(r audit_logs)`, `audit_logs_encadear_hash` (gatilho `z_audit_logs_hash`, advisory lock + `audit_logs_sequencia_seq`, elo inicial `GENESIS` ou o hash da ancora), `audit_logs_bloquear_alteracao` (gatilho `z_audit_logs_append_only`), `audit_logs_bloquear_truncate` (`z_audit_logs_no_truncate`) e `verificar_integridade_audit_logs()`; RLS nas tres tabelas, uma politica de leitura do administrador por tabela (`has_role` + `tenant_in_my_group`), `anon` sem grant, `authenticated` so `select`, `service_role` `select`/`insert`. `npx supabase db reset` -> 0; `npm run verificar` -> 0; `npx supabase test db` -> `Files=12, Tests=286, Result: PASS` (34 assercoes novas: cadeia em 3 insercoes, update/delete/truncate com 42501 tambem para `postgres` e `service_role`, adulteracao detectada com gatilho desligado, administrador le o proprio grupo, administrador de outro grupo nao le, comprador nao le nada). **Provas negativas:** tirar `update` do gatilho append-only deixa `not ok 22` (`no exception`); fazer o verificador confiar no hash gravado (`if false then`) deixa `not ok 25-27`; restaurar a migracao devolve o verde das duas vezes. Reversao `20261228200000_revert_auditoria.sql` executada: 0 tabela, 0 funcao, 0 sequencia, 0 tipo sobrando, `comex_marcar_atualizacao` e `has_role` intactas, reset de volta -> 0. Consultas do pronto-quando: `f | f`, RLS `2`, ancora com RLS `1`. |
| E020b | aguardando dono | 28/12/2026 | #13 | carimbos das migracoes E018/E019/E021 renomeados para a data do commit (o `check-migrations` recusa carimbo posterior ao ultimo commit); `supabase/migrations/ledger.json` criado e registrado |
- **D-05** — o bloco da E025 fala em **187** linhas na matriz, mas a leitura fiel do contrato dá
  **190**: a fase F16B acrescentou `busca_plataforma`, `busca_plataforma_passo` e
  `marketplace_catalogo`. O gerador não foi ensinado a mentir por 3 linhas e a matriz sai com 190; se o
  número do plano for o certo, o ajuste é no gerador (`scripts/gerar-matriz-permissoes.mjs`), não na matriz.
- **D-06** — o "como verificar" da E025 cita sete funções `comex_*`. Seis nascem aqui;
  `comex_marcar_atualizacao` só existe a partir da **E026** (trilha de auditoria), então a asserção que
  conta as funções fechadas pela lista do contrato usa 6 e a de `security definer`/`stable` usa 7
  (as seis mais `perfil_atual`).

- **D-07** — a E026 pede que `update` e `delete` falhem para **todos** os papeis do aplicativo. O gatilho
  `z_audit_logs_append_only` garante isso para `authenticated`, `service_role` e o dono da tabela. O **`postgres`**
  (superusuario, a mesma pessoa que roda migracao e operacao) continua podendo, se desligar o gatilho
  (`session_replication_role` ou `disable trigger`), e desligar o proprio gatilho nao pode ser impedido por gatilho:
  nenhuma tabela do Postgres se protege de superusuario. A prova de adulteracao do teste usa exatamente esse caminho,
  e a defesa que sobra e `verificar_integridade_audit_logs()`, que acusa o registro. Se o dono quiser fechar o
  caminho, o ajuste e tirar do `postgres` o papel de dono da tabela e manter a operacao por `service_role`;
  **nao fiz** por ser mudanca de operacao.
- **D-08** — a etapa 3 do bloco pedia copiar a funcao de encadeamento "e, se existir, a funcao que confere a
  cadeia": existem, ambas vieram do molde. A ancora (`audit_logs_ancora`, de `20261126170000` do molde) veio junto
  do verificador, embora o molde a crie depois, porque o verificador depende dela: sem ancora, o primeiro expurgo
  legal (5 anos, `apply_lgpd_retention`) faria o verificador acusar adulteracao em cima de trilha intacta. O expurgo
  em si **nao** veio: `comex_aplicar_retencao` fica na E205, e o gatilho de delete ja reconhece esse nome na pilha de
  chamada, sem depender de ajuste de sessao.

## Aguardando o dono

| PR | Etapa | Motivo | Desde |
| --- | --- | --- | --- |
| #13 | E003 | arquivo em `.github/`, que a regra 8 reserva ao dono | 27/12/2026 |
| #13 | E011 | `.github/workflows/main.yml` é fluxo de integração contínua, reservado ao dono pela regra 8 | 27/12/2026 |
| — | E015 | criar o projeto Supabase do Comex tem custo mensal; a etapa pede aprovação escrita antes da PR | 28/12/2026 |
| #13 | E016 | migração de banco; o `pg_net` fica aberto para `anon` e a correção depende do dono (ver Achados) | 28/12/2026 |

A PR #13 reúne as etapas E001 a E014 e também a fase F16B do plano (as nove plataformas de venda da China). Enquanto ela estiver aberta, as etapas acima ficam em `aguardando dono` e não em `concluída`.

## Achados

- 28/12/2026, E022: **o kit 0.23.1 não valida o formato do tipo em `eventos_publicar`.** A consulta de destino ativo roda antes de qualquer checagem de formato, então um tipo fora de `^[a-z0-9_]+(\.[a-z0-9_]+)+$` (por exemplo sem ponto) sai como `sem_destino_ativo` e grava uma linha em `evento_publicacao_falha` que não é falha de rota. Nada inválido entra em `outbox` — a check de `outbox.tipo` recusa com `23514` —, mas o diagnóstico fica poluído. Conferido em `psql`: `select public.eventos_publicar('e022errado', 'comex', '{}'::jsonb, '{}'::jsonb, 'nota-2');` → `sem_destino_ativo`. O texto da E022 pede recusa do tipo inválido; o teste prova a recusa pelo banco e registra este comportamento do kit. Vale pedido de mudança no repositório do kit.

- 28/12/2026, E022: **o kit casa tipo por igualdade, não por prefixo.** `evento_destinos.tipos` recebe o tipo exato (`'a.b'` recebe `'a.b'`, nunca `'a.b.c'`). Conferido: `'e022.teste.evento' = any (array['e022.teste'])` → `f`, `'e022.teste' = any (array['e022.teste'])` → `t`. Quem assinar um prefixo não recebe nada; a documentação da E294 tem de listar cada tipo por extenso.

- 28/12/2026, E016: **`pg_net` fica aberto para `anon` e `authenticated` no banco local e não há como fechar pela migração.** O esquema `net` tem uso por PUBLIC e `http_get`, `http_post` e `http_delete` têm `EXECUTE` para `anon`, `authenticated` e `service_role`; as tabelas `net._http_response` e `net.http_request_queue` estão sem RLS. A migração roda como `postgres`, que não é dono do esquema nem das funções (donos: `supabase_admin`), e `revoke` de quem não é dono não tem efeito — conferido: `has_schema_privilege('authenticated','net','usage')` continua `t` depois do `revoke`. Só `psql` como `supabase_admin` fecha, e o CLI não permite escolher o usuário de migração nem o de teste. Na nuvem, o `pg_net` 1.0.0 já nasce fechado, o que só resolve parte: as duas tabelas seguem sem RLS. Quem chama o `net` é função `security definer` de dono próprio, que não depende desse grant. Proposta para o dono: um script `scripts/fechar-net.sh` rodado por ele com a senha do `supabase_admin`, ou aceitar o estado da nuvem e seguir.

- 27/12/2026, E013: a soma dos itens do contrato subiu de 484 para 495 depois da F16B (190 tabelas, 28 visões, 101 funções, 60 funções de borda e 116 telas). O texto da etapa cita 484; a contagem real é do contrato atual.
- 27/12/2026, E012: `plano/contrato/integracoes.md`, seção 6, não lista os nomes concretos de `PROMO_EVENTOS_<DESTINO>` nem os valores aceitos de `VITE_APP_ENV` e de `PORTAL_UNICO_AMBIENTE`. O padrão entrou comentado no `.env.example` e os nomes nascem na E301.
- 27/12/2026, E013: o contrato não diz em que arquivo de `src/routes/` fica a lista de rotas completas. A comparação de telas usa texto literal e pode precisar de ajuste na E308 ou na E476.
- 27/12/2026, E004 e E006: nem o plano nem `pesquisa/08_padroes_do_ecossistema.md` registram a versão do Node do molde. Seguiu-se a LTS ativa (Node 24).
- 27/12/2026, F16B: a `main` já tinha sido renumerada por outra sessão (E267 virava E274). A F16B entrou como E267 a E273 e o plano passou de 500 para 507 etapas.

## Decisões pendentes do dono

- **D-01** — criar o projeto Supabase do Comex (tem custo mensal). Padrão adotado no plano: criar projeto dedicado. Trava a etapa **E015**. O projeto `vmxavgdzulhqdrydkmlj` já existe e a E015 confere o que está lá antes de criar outro.
- **D-02** — o `time_id` do quadro `importacao` é provisório. O contrato não define o identificador dos times no Departamento Pessoal; enquanto o DP não fixar, o quadro usa `time_id = 'importacao'` e o de-para `tarefa_times_dp('importacao' -> 'importacao')`. Trocar é uma linha no de-para e uma no quadro, sem mexer em nenhuma tarefa.
- **D-03** — `chave_mestra_alvo` tem chave primária só em `tabela`, então a mesma tabela
  `parceiro` do Comex não pode ser declarada como fornecedor **e** transportadora. Ou o kit
  passa a aceitar a PK `(tabela, entidade)`, ou o Comex cria duas tabelas (`parceiro_fornecedor`
  e `parceiro_transportadora`). Decidir antes da E068; mudar o kit é PR no repositório dele.
- **D-04** — a entidade `empresa` do catálogo aponta para `singu_empresa_id`, mas a tabela
  `empresa` do Comex (E095) é identificada por `finance_empresa_id`, que **não** está entre as
  nove chaves. Duas saídas: as empresas do Comex passam a ser cadastradas no Singu e o
  `finance_empresa_id` fica só como referência local, ou o kit ganha a nona-primeira entidade.
  Enquanto não decidir, a E095 usa a coluna local e a `singu_empresa_id` fica nula e visível
  em `vw_chaves_sem_dono`.
