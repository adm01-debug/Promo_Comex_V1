# F13 — Banco: auditoria de permissões, testes e cargas iniciais

Objetivo: fechar o banco. As políticas nasceram com cada tabela (F02 a F11) e as regras de negócio com cada função (F12); aqui se prova, papel por papel, que cada um lê e grava só o que `plano/contrato/permissoes.md` permite, liga-se a trilha de auditoria, zeram-se os avisos dos assessores do Supabase e carrega-se o conhecimento do setor: portos, rotas, parâmetros fiscais, exigências por NCM, etapas do Kanban, riscos, alertas, glossário, manual e modelos. Antes de começar, todas as etapas E001 a E196 precisam estar marcadas em `PROGRESSO.md`. No fim da fase: `npm run auditoria:rls` sai com zero pendência, `npm run teste:banco` fica verde, o relatório dos assessores não tem aviso de segurança em aberto e cada carga bate a contagem declarada. Para conferir a fase inteira: `supabase db reset && npm run teste:banco && npm run auditoria:rls`, e depois as consultas de contagem de cada etapa de carga.

Contrato desta fase: `plano/contrato/permissoes.md`, `plano/contrato/dados_00_convencoes.md`, `plano/contrato/dados_02_referencia.md`, `plano/contrato/dados_05_sourcing.md`, `plano/contrato/dados_06_processo.md`, `plano/contrato/dados_10_conhecimento_riscos.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/motor_de_custo.md` (seção 6) e `plano/05_MANUAL_DA_IMPORTACAO.md`.

**Regras comuns dos testes por papel (E198 a E203)**
- Um arquivo pgTAP por grupo de `permissoes.md`, em `supabase/tests/permissoes_gNN_<nome>.test.sql`, dentro de `BEGIN ... ROLLBACK`. O teste cria as próprias linhas; não depende das cargas E210 a E220 e nunca conta o total de uma tabela de referência (filtra pelas linhas que criou).
- Os sete papéis, pelo valor do enum `app_role`: `admin`, `diretor`, `coordinator`, `buyer`, `finance`, `assistente`, `viewer`. O teste cria a empresa e um usuário por papel com `testes.criar_empresa` e `testes.criar_usuario` (`supabase/tests/00000_auxiliares.sql`, E018 e E019); não depende das sementes da E031.
- Troca de sessão com `testes.entrar_como`, `testes.entrar_como_servico` e `testes.sair` (E010).
- Para cada tabela: (1) leitura pelos sete papéis; (2) `INSERT` e `UPDATE` pelos sete papéis; (3) cancelar (preencher `cancelado_em` com motivo ou, na tabela sem essa coluna, o fim próprio dela, dito na etapa); (4) `DELETE` dá erro `42501`, porque não há `GRANT DELETE`, salvo no grupo G25 e em `etiqueta_vinculo`; (5) `anon` recebe erro `42501`; (6) usuário de outro grupo de empresas não lê nem grava.
- Recusa de `INSERT` é erro `42501`. Recusa de `SELECT` e `UPDATE` por política é zero linha: confira com contagem depois do comando. Em tabela sem `GRANT` para o comando (gravada só por função, infraestrutura), a recusa é erro `42501`.
- O banco não esconde coluna (decisão D-13): quem lê a linha lê os valores. Não escreva teste de máscara nem crie visão para esconder valor.
- Duas empresas para provar isolamento: `testes.criar_empresa` cria cada uma em um grupo próprio. A política `tenant_in_my_group` libera empresas do mesmo grupo: isso é o comportamento do molde e entra como caso positivo.

**Regras comuns das cargas (E210 a E220)**
- Arquivo `supabase/seeds/e<número>_<assunto>.sql`, aplicado pelo `supabase db reset` na ordem alfabética. `sql_paths` já está certo (E005): base de desenvolvimento, depois `./seeds/*.sql`, depois a demonstração. Não mude `supabase/config.toml`.
- Formato: um comando por tabela, `INSERT INTO <tabela> (...) SELECT ... FROM jsonb_to_recordset($dados$[ ... ]$dados$::jsonb) AS d(...)`, com junção pelos códigos (`sigla`, `codigo`, `codigo_iso2`, `unlocode`) para achar cada `id`. Idempotência por `ON CONFLICT (<chave única>) DO NOTHING`; onde a tabela não tem chave única, `WHERE NOT EXISTS (...)` com as colunas ditas na etapa. Rodar duas vezes não duplica nem altera.
- Tabelas com `tenant_id` (`kanban_etapa`, `kanban_etapa_item_modelo`, `regra_alerta`, `verificacao_modelo`, `verificacao_modelo_item`, `modelo_mensagem`): grave para uma empresa por vez, a **empresa da carga**: `current_setting('comex.carga_tenant_id', true)`, se preenchida; senão, a da chave `empresa_padrao_rotinas` de `configuracao_sistema` (a importadora); senão, a mais antiga de `tenants`. `codigo` é único por empresa: a idempotência é `ON CONFLICT (tenant_id, codigo) DO NOTHING`, e as contagens da prova e do teste filtram pela empresa da carga. Empresa nova recebe a sua cópia rodando os mesmos arquivos com `comex.carga_tenant_id` preenchida. Sem nenhuma empresa, o bloco termina com `RAISE NOTICE` e não grava; a carga é repetida quando a empresa real existir (E491).
- "A conferir": o que a pesquisa marca NÃO VERIFICADO, fonte secundária, inferência ou cálculo próprio nunca entra como fato. A linha entra com `conferido_em = NULL` e com o texto `A CONFERIR: <o que falta>` no início da coluna de texto livre indicada na etapa; o que nem número tem fica fora e é listado no cabeçalho do arquivo. Quando o executor abre a fonte oficial e confirma, grava `conferido_em` com a data da conferência.
- Cabeçalho do arquivo, em comentário: fonte de cada bloco (arquivo e seção), data da pesquisa (27/12/2026), contagem esperada e o que ficou de fora. No fim, bloco `DO $prova$` que levanta exceção se a contagem mínima não for atingida.
- Cada carga tem teste em `supabase/tests/carga_e<número>.test.sql` com a contagem e duas ou três linhas-chave.
- A aplicação das cargas em produção não é desta fase: acontece pelo fluxo aprovado pelo dono (E484 e E490).

### E197 — Criar a auditoria de RLS no molde do Supply e confrontar pg_policies com a matriz de permissões
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E010, E025, E032, E196
- **Contrato:** regras gerais, grupos G01 a G26 e funções de autorização (`plano/contrato/permissoes.md`); seção 5 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `scripts/rls-audit.ts`, `docs/banco/matriz_de_permissoes.json`, `package.json`, `supabase/migrations/<carimbo>_correcoes_auditoria_rls.sql`, `supabase/rollbacks/<carimbo>_revert_correcoes_auditoria_rls.sql`

**O que fazer**
1. Copie `Promo_Supply_V2:scripts/rls-audit.ts` para `scripts/rls-audit.ts`. Mantenha a opção `--strict` (sai com código 1 se houver pendência). Troque a conexão para o banco local, lida da variável `SUPABASE_DB_URL`.
2. Gere `docs/banco/matriz_de_permissoes.json` a partir da tabela "Grupos" de `plano/contrato/permissoes.md`: uma entrada por tabela com `grupo`, `infra`, `le`, `escreve`, `cancela`, `delete_fisico` e `so_por_funcao`. Se a E025 já gravou a matriz em formato legível por máquina, use a dela e não crie outra.
3. Faça o script ler do catálogo: `pg_class.relrowsecurity`, `pg_policies`, `information_schema.columns` (coluna `tenant_id`), `information_schema.role_table_grants`, `pg_proc` (`prosecdef`, `proconfig`) e `pg_class.reloptions` das visões.
4. Implemente as dez verificações da lista abaixo, cada uma com um código.
5. Imprima uma linha por pendência (código, tabela, política, esperado, achado) e o total no fim.
6. Crie em `package.json` o script `auditoria:rls`, que roda `scripts/rls-audit.ts --strict` com o mesmo executor de TypeScript dos outros scripts do repositório, e inclua-o em `npm run verificar`.
7. Rode. Corrija cada pendência real em `supabase/migrations/<carimbo>_correcoes_auditoria_rls.sql`, com reversão; nunca edite migração já aplicada. Pendência que for erro do contrato vai para "Achados" em `PROGRESSO.md`.

**Detalhes que não podem faltar**
- `RLS01`: toda tabela de `public` tem RLS ligada.
- `RLS02`: toda tabela com coluna `tenant_id` tem a política `tenant_isolation_<tabela>`, `RESTRICTIVE`, `FOR ALL`, `TO authenticated`, `USING (tenant_in_my_group(tenant_id))`.
- `RLS03`: nenhuma política tem `anon` ou `public` em `roles`; nenhum `GRANT` a `anon` em tabela, visão ou função de `public`.
- `RLS04`: tabela do grupo G13 tem zero política.
- `RLS05`: toda tabela de `public` está na matriz ou é uma das 27 tabelas do molde e do kit da parte A de `plano/contrato/dados_01_base_e_transversais.md` (mais as auxiliares `tarefa_*` que o kit trouxer) ou uma das duas tabelas de apoio da F12, `codigo_sequencia` (E168) e `amostragem_aql` (E190), tratadas como G13.
- `RLS06`: política permissiva de `DELETE` ou `FOR ALL` só existe em `visao_salva` e `preferencia_usuario` (G25) e em `etiqueta_vinculo` (G24). `GRANT DELETE` a `authenticated`, também só nas três.
- `RLS07`: tabela "só por função" não tem política permissiva de `INSERT` nem de `UPDATE`: `processo_etapa_historico`, `atividade`, `alerta`, `assistente_consulta`, `vinculo_externo`, `embarque_registro`, `relacao_comercial`, `homologacao_anatel`, `preco_referencia_ncm`, `cobertura_fonte`, `fornecedor_dado_bancario`, `link_publico`, `custo_rateio`, `exposicao_cambial` e `fechamento_processo`. Exceção: `fechamento_processo` tem política de `UPDATE`, com privilégio só na coluna `licoes_md` (E154).
- `RLS08`: os papéis extraídos do texto de `qual` e `with_check` de cada política de escrita são os da coluna "Cria e altera" da matriz. Política que chama `comex_edita_financeiro()`, `comex_pode_configurar()` ou outra função de autorização conta pelos papéis da tabela "Funções de autorização" de `permissoes.md`.
- `RLS09`: toda função `SECURITY DEFINER` de `public` tem `search_path` fixo e não é executável por `anon`.
- `RLS10`: toda visão `vw_*` tem `security_invoker=true`, menos exatamente duas, que ficam com dono: `vw_fonte_saude` e `vw_ncm_atributos`.
- Confira o comportamento (comando, papéis e condição), não o nome da política: nome fora do padrão vira aviso, não pendência.
- Na matriz, grupo que cita a tabela pelo nome vence o grupo genérico: G01 cobre as tabelas de `dados_02_referencia.md` que não estão em G02 nem em G10, mais `marco_tipo`.

**Pronto quando**
- [ ] `npm run auditoria:rls` termina com "0 pendências" e código 0 depois de `supabase db reset`.
- [ ] As dez verificações aparecem no relatório, mesmo quando sem pendência.
- [ ] `docs/banco/matriz_de_permissoes.json` tem uma entrada para cada tabela citada nos grupos G01 a G26.
- [ ] `npm run verificar` passa a rodar a auditoria.
- [ ] A PR lista cada pendência achada e a correção ou o achado registrado.

**Como verificar**
`supabase db reset && npm run auditoria:rls` → última linha "0 pendências". Prova de que a auditoria falha quando deve: rode `psql "$SUPABASE_DB_URL" -c "ALTER TABLE public.etiqueta DISABLE ROW LEVEL SECURITY"` e depois `npm run auditoria:rls` → sai com código 1 e uma linha `RLS01 etiqueta`. Desfaça com `supabase db reset`.

**Não fazer**
- Não mexer em `.github/`: ligar a auditoria na integração contínua é da E468.
- Não afrouxar a matriz nem criar exceção no script para fazer a auditoria passar.
- Não testar comportamento por papel aqui: isso é das etapas E198 a E203.

### E198 — Testar por papel as permissões de referência, empresas, parceiros e produtos
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E031, E032, E041–E070, E111, E146, E197
- **Contrato:** grupos G01 a G06 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/tests/00000_auxiliares.sql`, `supabase/tests/permissoes_g01_referencia.test.sql`, `supabase/tests/permissoes_g02_parametros_fiscais.test.sql`, `supabase/tests/permissoes_g03_empresas.test.sql`, `supabase/tests/permissoes_g04_parceiros.test.sql`, `supabase/tests/permissoes_g05_condicoes_comerciais.test.sql`, `supabase/tests/permissoes_g06_produtos.test.sql`

**O que fazer**
1. Acrescente em `supabase/tests/00000_auxiliares.sql` a função `testes.conferir_papeis`, que recebe tabela, comando, filtro da linha de teste e a lista de papéis esperados e emite uma asserção por papel. Empresa, usuário e troca de sessão já têm função nesse arquivo.
2. Escreva um arquivo por grupo seguindo as "Regras comuns dos testes por papel" do início deste arquivo.
3. G01, 16 tabelas (`pais`, `uf`, `moeda`, `cotacao_moeda`, `incoterm`, `unidade_medida`, `local_logistico`, `tipo_conteiner`, `rota_logistica`, `tarifa_local`, `feriado`, `ncm`, `tributo`, `ncm_aliquota`, `orgao_anuente`, `marco_tipo`): os sete leem; só `admin` cria, altera e cancela.
4. G02 (`parametro_fiscal`, `regime_tributario`, `icms_uf`, `beneficio_fiscal_uf`, `ncm_exigencia`, `medida_defesa_comercial`, `custo_categoria`): os sete leem; `admin` e `finance` criam e alteram; só `admin` cancela.
5. G03 (`empresa`, `empresa_habilitacao`): todos da empresa leem; `admin` e `diretor` criam e alteram; `admin` cancela.
6. G04 (`parceiro`, `parceiro_contato`, `parceiro_avaliacao`): todos da empresa leem; `buyer`, `coordinator` e `admin` criam e alteram; `coordinator` e `admin` cancelam.
7. G05 (`parceiro_tabela_preco`, `trading_contrato`): leem `buyer`, `coordinator`, `finance`, `diretor`, `admin`; `assistente` e `viewer` recebem zero linha; criam e alteram `coordinator`, `finance`, `admin`; cancela `admin`.
8. G06 (`produto`, `produto_conformidade`, `produto_catalogo_pu`, `produto_preco_historico`, `classificacao_fiscal_parecer`): todos da empresa leem; `buyer`, `coordinator`, `admin` criam e alteram; `coordinator` e `admin` cancelam.

**Detalhes que não podem faltar**
- G01 e G02 não têm `tenant_id`: o usuário da empresa B também lê. Não há caso de isolamento nesses dois grupos.
- G01: `cotacao_moeda`, `ncm`, `ncm_aliquota` e `feriado` são gravadas por conector. Prove que `service_role` insere e que os seis papéis que não são `admin` não inserem.
- G02: fechar vigência (`UPDATE ... SET vigencia_fim`) por `finance` passa; `DELETE` por `admin` dá `42501` (regra "nunca apaga a vigência anterior").
- G06: tente, como `buyer`, alterar `produto.gifts_produto_id` de um produto espelhado. A regra é "campos espelhados do Gifts só mudam pela sincronização"; se a alteração passar, registre em "Achados" e não corrija aqui.
- G03 a G06: uma linha da empresa B é invisível para os sete papéis da empresa A, e `INSERT` com `tenant_id` da empresa B por usuário da empresa A dá `42501`.

**Pronto quando**
- [ ] Os seis arquivos de grupo existem e passam em `npm run teste:banco`.
- [ ] Cada uma das 35 tabelas dos seis grupos tem asserção de leitura, de gravação e de cancelamento para os sete papéis.
- [ ] Há caso de `anon` recusado em pelo menos uma tabela por grupo.
- [ ] G03 a G06 têm caso de isolamento nos dois sentidos (A não vê B, B não vê A).
- [ ] Uma política removida de propósito fez o teste falhar, e a evidência está na PR.

**Como verificar**
`supabase db reset && npm run teste:banco` → os arquivos `permissoes_g01` a `permissoes_g06` aparecem como `ok`. Prova de falha: rode `psql "$SUPABASE_DB_URL" -c "DROP POLICY tenant_isolation_parceiro ON public.parceiro"` e `npm run teste:banco` → `permissoes_g04_parceiros` falha no caso de isolamento. Desfaça com `supabase db reset`.

**Não fazer**
- Não alterar política para o teste passar: divergência entre política e matriz se corrige em migração própria, citando a etapa que criou a tabela.
- Não testar as tabelas do molde e do kit (`profiles`, `user_roles`, `tarefas`): elas mantêm as políticas da origem e foram testadas na E032.

### E199 — Testar por papel as permissões de fornecedores e compra, inclusive o acesso restrito aos dados bancários
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E071–E090, E098, E102, E182, E198
- **Contrato:** grupos G07, G08 e G09 (`plano/contrato/permissoes.md`); funções `fornecedor_dado_bancario_ler`, `propor_dado_bancario`, `verificar_dado_bancario`, `registrar_excecao_titular`, `desativar_dado_bancario` e `registrar_alteracao_dado_bancario` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/tests/permissoes_g07_fornecedores.test.sql`, `supabase/tests/permissoes_g08_dados_bancarios.test.sql`, `supabase/tests/permissoes_g09_compra.test.sql`

**O que fazer**
1. G07, 11 tabelas (`fornecedor_exterior`, `fornecedor_contato`, `fornecedor_perfil_plataforma`, `fornecedor_certificacao`, `fornecedor_avaliacao`, `fornecedor_oferta`, `fornecedor_classe_evidencia`, `fornecedor_alias`, `contrato_fornecedor`, `lista_sourcing`, `lista_sourcing_item`): todos da empresa leem; `buyer`, `coordinator`, `admin` criam e alteram; `coordinator` e `admin` cancelam.
2. G07, exceção do assistente: `assistente` cria linha em `fornecedor_contato`, `fornecedor_oferta` e `fornecedor_classe_evidencia`, e é recusado nas outras oito.
3. G08, `fornecedor_dado_bancario`: `INSERT`, `UPDATE` e `DELETE` diretos são recusados para os sete papéis; nenhum lê a coluna `conta` em claro por `SELECT` direto.
4. G08, leitura pela função: `fornecedor_dado_bancario_ler(<id>)` devolve os dados para `finance`, `diretor` e `admin` e levanta `CX082` (erro `42501`) para `coordinator`, `buyer`, `assistente` e `viewer`. Cada leitura que passa grava uma linha em `audit_logs`.
5. G08, gravação por função: `propor_dado_bancario` passa para `buyer`, `coordinator`, `finance` e `admin` e é recusada aos outros três; `buyer` e `coordinator` não leem de volta o que incluíram; `desativar_dado_bancario` passa para `finance`, `diretor` e `admin`, com motivo; `registrar_excecao_titular`, só para `diretor` que não incluiu nem alterou a conta.
6. G08, verificação por pessoa diferente: `verificar_dado_bancario` chamada pelo `finance` que incluiu a conta dá `CX080`; por um segundo usuário `finance`, com método e anexo, passa; `buyer` é recusado.
7. G09, 12 tabelas (`rfq`, `rfq_item`, `rfq_convite`, `cotacao_fornecedor`, `cotacao_fornecedor_item`, `amostra`, `inspecao`, `inspecao_item`, `interacao_fornecedor`, `modelo_mensagem`, `verificacao_execucao`, `verificacao_execucao_item`): todos da empresa leem; `buyer`, `coordinator`, `admin` criam e alteram; `assistente` cria e altera só em `interacao_fornecedor`, `amostra` e `inspecao_item`; `coordinator` e `admin` cancelam.

**Detalhes que não podem faltar**
- A conta bancária do teste é fictícia e gravada por `propor_dado_bancario`, que cifra com a chave local do Vault; nenhum dado real entra no arquivo de teste.
- Propor conta nova para fornecedor com conta verificada inativa a antiga, e a nova nasce com `verificado = false`: confirme isso aqui só como efeito visível; o teste completo do gatilho é da E208.
- Confira que a linha gravada em `audit_logs` pela leitura não contém o valor de `conta`.
- "Comprador vê só se há conta verificada, nunca os dados": prove que `buyer` lê `fornecedor_exterior.tem_conta_verificada` e recebe zero linha de `fornecedor_dado_bancario`.
- G09: resposta por link público grava por função de borda. Prove que `service_role` insere em `cotacao_fornecedor` e `cotacao_fornecedor_item` e que `anon` é recusado.
- Isolamento: fornecedor, pedido de cotação e conta bancária da empresa B são invisíveis para a empresa A, inclusive pela função de leitura da conta.

**Pronto quando**
- [ ] Os três arquivos passam em `npm run teste:banco`.
- [ ] As 24 tabelas têm asserção de leitura, gravação e cancelamento pelos sete papéis.
- [ ] Há asserção de que `conta` não sai em claro para nenhum papel por consulta direta.
- [ ] Há asserção da linha em `audit_logs` a cada leitura pela função.
- [ ] O caso "quem cadastrou não verifica" está coberto com dois usuários `finance`.
- [ ] Há caso de isolamento entre as empresas A e B nos três grupos.

**Como verificar**
`supabase db reset && npm run teste:banco` → `permissoes_g07`, `permissoes_g08` e `permissoes_g09` como `ok`. Consulta de apoio, que deve devolver zero linha para qualquer papel diferente de `service_role`:
```sql
SELECT grantee, privilege_type FROM information_schema.column_privileges
 WHERE table_name = 'fornecedor_dado_bancario' AND column_name = 'conta' AND grantee = 'anon';
```

**Não fazer**
- Não testar aqui a trava de pagamento por troca de conta: é da E208 (banco) e da E466 (ponta a ponta).
- Não escrever dado bancário real nem chave de cifragem em arquivo de teste.

### E200 — Testar por papel as permissões da inteligência
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E022, E028, E039, E091–E108, E187, E196, E198
- **Contrato:** grupos G11, G12 e G13 (`plano/contrato/permissoes.md`); visão `vw_fonte_saude` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/tests/permissoes_g11_inteligencia.test.sql`, `supabase/tests/permissoes_g12_fontes.test.sql`, `supabase/tests/permissoes_g13_infra.test.sql`

**O que fazer**
1. G11, 14 tabelas (`importador_nacional`, `importador_cnpj`, `importador_alias`, `embarque_registro`, `relacao_comercial`, `homologacao_anatel`, `preco_referencia_ncm`, `monitoramento`, `monitoramento_achado`, `resolucao_entidade_fila`, `layout_importacao`, `importacao_arquivo`, `importacao_arquivo_erro`, `cobertura_fonte`): todos da empresa leem; `buyer`, `coordinator`, `admin` criam e alteram; `coordinator` e `admin` cancelam. Sem coluna de cancelamento, o fim próprio: `monitoramento_achado`, ser ignorado; `resolucao_entidade_fila`, `ignorado` ou desfeita por função; `importacao_arquivo`, ser desfeito (E106). `importacao_arquivo_erro` só recebe inserção.
2. G11, tabelas só gravadas por função ou conector (`embarque_registro`, `relacao_comercial`, `homologacao_anatel`, `preco_referencia_ncm`, `cobertura_fonte`): `INSERT` e `UPDATE` diretos são recusados para os sete papéis; `service_role` grava.
3. G12 (`fonte_dados`, `fonte_execucao`, `fonte_consumo`): `coordinator` e `admin` leem as tabelas; os outros cinco recebem zero linha nelas e leem nome e situação pela visão `vw_fonte_saude`; só `admin` cria, altera e cancela `fonte_dados`. `fonte_execucao` e `fonte_consumo` são registro de fato: não têm cancelamento.
4. G13, infraestrutura (`fonte_item_bruto`, `integracao_chamada_log`, `outbox`, `outbox_entregas`, `evento_destinos`, `evento_inbox`, `evento_inbox_erros`, `evento_publicacao_falha`, `contratos_produzidos`, `webhook_events`, `edge_function_calls`, `cron_heartbeats`): para os sete papéis, `SELECT` devolve zero linha (ou `42501`, na tabela sem `GRANT`) e `INSERT` é recusado; `service_role` lê e grava.
5. Crie as linhas de teste das tabelas de G13 como `service_role` antes de trocar de papel, para que "zero linha" prove a política e não a tabela vazia.

**Detalhes que não podem faltar**
- `importacao_arquivo_erro` não tem `tenant_id`: a leitura segue a da `importacao_arquivo` mãe. Prove que o usuário da empresa B não lê os erros de um arquivo da empresa A.
- `fonte_dados` não tem `tenant_id`; `fonte_execucao` e `fonte_consumo` têm. Teste o isolamento nas duas últimas.
- `vw_fonte_saude` é visão com dono, porque lê tabela que cinco papéis não leem: não a recrie com `security_invoker`. `vw_ncm_atributos` também fica com dono. Confira que `viewer` recebe as colunas de nome e situação e que nenhuma coluna de `fonte_dados.configuracao` nem `variavel_segredo` sai pela visão.
- `embarque_registro` é a tabela mais lida do módulo: inclua asserção de que os sete papéis da empresa A leem a linha de teste e que `assistente` e `viewer` não alteram nenhuma coluna dela.
- `resolucao_entidade_fila`: confirmar, rejeitar e desfazer passam pelas funções `resolver_entidade` e `desfazer_resolucao`. Aqui se prova só quem chama: `buyer`, `coordinator`, `admin` passam; `assistente`, `viewer`, `finance` e `diretor` recebem `42501`.

**Pronto quando**
- [ ] Os três arquivos passam em `npm run teste:banco`.
- [ ] As 14 tabelas de G11, as 3 de G12 e as 12 de G13 têm asserções pelos sete papéis.
- [ ] As cinco tabelas "só por função" de G11 têm caso de recusa de gravação direta para os sete papéis.
- [ ] Há asserção de que `viewer` lê `vw_fonte_saude` e não lê `fonte_dados`.
- [ ] Há caso de isolamento entre as empresas A e B em G11 e em `fonte_execucao`.

**Como verificar**
`supabase db reset && npm run teste:banco` → `permissoes_g11`, `permissoes_g12` e `permissoes_g13` como `ok`. Consulta de conferência, que deve devolver zero linha:
```sql
SELECT tablename, policyname FROM pg_policies
 WHERE schemaname = 'public'
   AND tablename IN ('fonte_item_bruto','integracao_chamada_log','outbox','evento_inbox','webhook_events','cron_heartbeats');
```

**Não fazer**
- Não testar o resultado de `processar_itens_brutos`, `resolver_entidade` e `consolidar_relacoes_comerciais`: é da E209.
- Não criar política em tabela de G13 para facilitar o teste.

### E201 — Testar por papel as permissões de processo, logística e aduana
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E036, E109–E141, E145, E172, E178, E194, E198
- **Contrato:** grupos G14 a G18 (`plano/contrato/permissoes.md`); funções `mover_processo_etapa` e `registrar_evento_rastreio`; visões `vw_kanban_processo` e `vw_processo_resumo`, lidas por todos os papéis (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/tests/permissoes_g14_processo.test.sql`, `supabase/tests/permissoes_g15_historico.test.sql`, `supabase/tests/permissoes_g16_logistica.test.sql`, `supabase/tests/permissoes_g17_cotacao_frete.test.sql`, `supabase/tests/permissoes_g18_aduana.test.sql`

**O que fazer**
1. G14, 13 tabelas (`processo_importacao`, `processo_participante`, `processo_item`, `pedido_exterior`, `pedido_item`, `producao_acompanhamento`, `processo_documento`, `conferencia_cruzada`, `ocorrencia`, `processo_risco`, `reclamacao_fornecedor`, `processo_marco`, `processo_checklist_item`): todos da empresa leem; `buyer`, `coordinator`, `admin` criam e alteram; `assistente` cria e altera só em `processo_documento`, `producao_acompanhamento`, `ocorrencia` e `processo_checklist_item`; `finance` cria e altera só em `processo_checklist_item`; `coordinator` e `admin` cancelam.
2. G14, etapa só pela função: `UPDATE processo_importacao SET etapa_id = ...` direto é recusado para os sete papéis. `mover_processo_etapa(processo_id, de_etapa_id, para_etapa_id, forcar, justificativa, origem)` com `forcar => true` e justificativa passa para `coordinator`, `diretor` e `admin`; dá erro `42501` para os outros, com `CX022` no `buyer` e `CX000` em `finance`, `assistente` e `viewer`.
3. G15 (`processo_etapa_historico`, `atividade`): todos da empresa leem; `INSERT` direto é recusado para os sete; `UPDATE` e `DELETE` diretos também.
4. G16, 10 tabelas (`embarque`, `conteiner`, `rastreio_evento`, `sobreestadia`, `seguro_carga`, `transporte_interno`, `recebimento`, `recebimento_item`, `escala_navio`, `indice_frete`): todos da empresa leem; `buyer`, `coordinator`, `admin` criam e alteram; `assistente` cria em `rastreio_evento` digitado, `recebimento` e `recebimento_item`; `coordinator` e `admin` cancelam.
5. G17 (`cotacao_frete`): todos da empresa leem; criam e alteram `buyer`, `coordinator`, `admin`; cancelam `coordinator` e `admin`.
6. G18, 7 tabelas (`licenca`, `declaracao_importacao`, `declaracao_adicao`, `declaracao_item`, `exigencia_fiscal`, `nota_fiscal`, `radar_movimento`): todos da empresa leem; `buyer`, `coordinator`, `finance`, `admin` criam e alteram; `coordinator` e `admin` cancelam.

**Detalhes que não podem faltar**
- O teste cria as próprias etapas do Kanban (códigos começados por `t_`, `ordem` acima de 9000) e as apaga no `ROLLBACK`; não use as etapas da E216, que ainda não existem nesta ordem de execução. As etapas são da empresa criada pelo teste.
- `rastreio_evento` digitado tem `digitado_por` preenchido e `fonte_id` nulo. Evento de fonte entra só por `registrar_evento_rastreio`: prove que `assistente` não insere linha com `fonte_id` preenchido.
- `assistente` e `viewer` leem os valores de processo e pedido: é a decisão D-13, não um defeito. O que eles não leem são as tabelas de G05, G08, G19 e G20.
- `indice_frete` e `escala_navio` não têm `tenant_id`: não há caso de isolamento nelas.
- Isolamento: processo, embarque e declaração da empresa B são invisíveis para a empresa A; `mover_processo_etapa` em processo da empresa B, chamada por `admin` da empresa A, dá erro.

**Pronto quando**
- [ ] Os cinco arquivos passam em `npm run teste:banco`.
- [ ] As 33 tabelas de G14 a G18 têm asserções de leitura, gravação e cancelamento pelos sete papéis.
- [ ] Há asserção de que a etapa não muda por `UPDATE` direto e de quem pode forçar.
- [ ] `viewer` lê as duas visões da própria empresa, com os valores, e zero linha da outra.
- [ ] G15 tem asserção de só inserção por função.
- [ ] Há caso de isolamento entre as empresas A e B em cada grupo.

**Como verificar**
`supabase db reset && npm run teste:banco` → `permissoes_g14` a `permissoes_g18` como `ok`. Prova de falha: troque no teste o papel esperado de "forçar etapa" de `coordinator` para `buyer` e rode: o caso falha; desfaça a troca.

**Não fazer**
- Não testar a lógica de `validar_saida_etapa`, checklist, marcos e saúde: é da E207.
- Não criar visão nem política para esconder coluna.

### E202 — Testar por papel as permissões de financeiro, custos e simulações
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E142–E144, E147–E158, E182, E184, E198
- **Contrato:** grupos G19 e G20 (`plano/contrato/permissoes.md`); funções `liberar_pagamento`, `comex_ve_financeiro` e `comex_edita_financeiro`
- **Arquivos:** `supabase/tests/permissoes_g19_financeiro.test.sql`, `supabase/tests/permissoes_g20_simulacoes.test.sql`

**O que fazer**
1. G19, 11 tabelas (`pagamento_exterior`, `contrato_cambio`, `contrato_cambio_vinculo`, `cotacao_cambio_instituicao`, `exposicao_cambial`, `numerario`, `prestacao_contas`, `despesa_parceiro`, `custo_lancamento`, `custo_rateio`, `fechamento_processo`): leem `buyer`, `coordinator`, `finance`, `diretor`, `admin`; `assistente` e `viewer` recebem zero linha.
2. G19, gravação: `finance` e `admin` criam, alteram e cancelam em oito das 11. `custo_rateio` e `exposicao_cambial` não recebem gravação direta de nenhum papel; em `fechamento_processo`, `finance` e `admin` só alteram `licoes_md`. Linha nova de `pagamento_exterior`, `numerario`, `prestacao_contas` e `despesa_parceiro` só entra na situação inicial, e a troca direta de situação dá `42501`, mesmo para `finance` e `admin`: quem troca são as funções da E182 e da E183.
3. G19, exceção de comprador e coordenador: `buyer` e `coordinator` inserem `custo_lancamento` com `tipo = 'previsto'` e inserem `despesa_parceiro`; `INSERT` de `custo_lancamento` com `tipo = 'realizado'` por eles dá `42501`; nas outras nove tabelas a gravação direta é recusada. `gerar_parcelas_pedido`, chamada por `buyer`, cria as parcelas em `pagamento_exterior`.
4. G19, liberação: `liberar_pagamento(<id>)` chamada por `buyer`, `coordinator`, `assistente` e `viewer` dá erro de permissão; chamada por `finance` passa da conferência de papel e, sem travas, deixa o pagamento em `aguardando_segunda_aprovacao`.
5. G20 (`simulacao_custo`, `simulacao_item`, `simulacao_comparacao`, `plano_importacao`): leem, criam e alteram `buyer`, `coordinator`, `finance`, `diretor`, `admin`; `assistente` e `viewer` recebem zero linha e são recusados na gravação.
6. G20, cancelamento: quem criou a simulação cancela a própria; `coordinator` e `admin` cancelam qualquer uma; outro `buyer` não cancela a de um colega.
7. Confira as duas funções de autorização: `comex_ve_financeiro()` é verdadeira para os cinco papéis de leitura; `comex_edita_financeiro()` só para `finance` e `admin`.

**Detalhes que não podem faltar**
- A alçada vem de `configuracao_sistema`, chave `alcada_pagamento_usd`: ela nasce `0`, que pede segunda aprovação em todo pagamento (decisão D-14). Aqui só se prova quem pode chamar; as travas de `liberar_pagamento` (conta não verificada, condição, inspeção, segundo aprovador) são da E208.
- `custo_rateio` e `fechamento_processo` nascem de função: `INSERT` direto é recusado para os sete papéis.
- `exposicao_cambial` é gravada pela rotina `rotina_atualizar_exposicao_cambial`: prove que `service_role` grava e que `diretor` lê e não altera.
- Isolamento: pagamento, contrato de câmbio e simulação da empresa B são invisíveis para a empresa A; `INSERT` com `tenant_id` da empresa B dá `42501`.
- O simulador é dos cinco papéis do G20: `assistente` e `viewer` não leem nem gravam simulação.

**Pronto quando**
- [ ] Os dois arquivos passam em `npm run teste:banco`.
- [ ] As 15 tabelas têm asserções pelos sete papéis.
- [ ] O caso `custo_lancamento` previsto contra realizado está coberto para `buyer` e `coordinator`.
- [ ] O caso "cancela a própria simulação e não a do colega" está coberto.
- [ ] As duas funções de autorização têm sete asserções cada.
- [ ] Há caso de isolamento entre as empresas A e B nos dois grupos.

**Como verificar**
`supabase db reset && npm run teste:banco` → `permissoes_g19` e `permissoes_g20` como `ok`. Consulta de conferência, que deve devolver zero linha:
```sql
SELECT tablename, policyname, cmd FROM pg_policies
 WHERE schemaname = 'public' AND cmd IN ('DELETE','ALL') AND permissive = 'PERMISSIVE'
   AND tablename IN ('pagamento_exterior','contrato_cambio','custo_lancamento','numerario','simulacao_custo');
```

**Não fazer**
- Não testar rateio, fechamento, câmbio e Radar: é da E208.
- Não conceder leitura de G19 a `assistente` ou `viewer` por visão auxiliar.

### E203 — Testar por papel as permissões de conhecimento, alertas e tabelas transversais, e o isolamento entre empresas
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E033–E037, E039, E059, E060, E076, E109, E110, E159–E166, E191, E192, E198
- **Contrato:** grupos G10 e G21 a G26 (`plano/contrato/permissoes.md`); funções `reconhecer_alerta`, `resolver_alerta`, `criar_link_publico` e `usuario_pode_exportar` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/tests/permissoes_g10_configuracao.test.sql`, `supabase/tests/permissoes_g21_conhecimento.test.sql`, `supabase/tests/permissoes_g22_alertas_licoes.test.sql`, `supabase/tests/permissoes_g23_assistente.test.sql`, `supabase/tests/permissoes_g24_colaboracao.test.sql`, `supabase/tests/permissoes_g25_pessoal.test.sql`, `supabase/tests/permissoes_g26_acesso_externo.test.sql`, `supabase/tests/isolamento_entre_empresas.test.sql`

**O que fazer**
1. G10 (`verificacao_modelo`, `verificacao_modelo_item`, `kanban_etapa`, `kanban_etapa_item_modelo`, `regra_alerta`, `documento_tipo`, `configuracao_sistema`, `etiqueta`): todos da empresa leem (`documento_tipo`, sem `tenant_id`, todos os autenticados); `coordinator` e `admin` criam e alteram; `admin` cancela. `configuracao_sistema` não tem cancelamento: é parâmetro. `custo_categoria` é do G02 e está na E198.
2. G21 (`conhecimento_artigo`, `glossario_termo`, `dica_contextual`, `risco_catalogo`): os sete leem; `coordinator` e `admin` criam e alteram; `admin` cancela.
3. G22: `alerta` só nasce por função (`INSERT` direto recusado para os sete); `reconhecer_alerta` e `resolver_alerta` mudam o status. `licao_aprendida`: todos menos `viewer` criam. `decisao_registro`: `coordinator`, `diretor`, `admin` criam e alteram. `admin` cancela nos três.
4. G23 (`assistente_consulta`): cada usuário lê só as próprias linhas; `admin` lê todas; ninguém insere direto (só `service_role`); ninguém cancela.
5. G24 (`anexo`, `comentario`, `etiqueta_vinculo`): todos da empresa leem; todos menos `viewer` criam; cancelam o autor, `coordinator` e `admin`. Em `etiqueta_vinculo`, tirar a etiqueta é `DELETE` permitido.
6. G25 (`visao_salva`, `preferencia_usuario`): só o próprio usuário lê, grava e apaga; `visao_salva` com `compartilhada = true` é lida por todos da empresa; `DELETE` físico do próprio dono remove a linha.
7. G26 (`link_publico`, `excecao_exportacao`, `vinculo_externo`): leem `coordinator`, `diretor`, `admin`, e quem criou o `link_publico` lê e revoga o próprio; `link_publico` nasce só por `criar_link_publico`, chamada por `buyer`, `coordinator`, `admin`; `excecao_exportacao` é gravada por `admin` e `diretor`; `vinculo_externo` só por função; `admin` cancela. O fim de `excecao_exportacao` e de `link_publico` é a revogação.
8. Em `isolamento_entre_empresas.test.sql`, percorra todas as tabelas de `public` com coluna `tenant_id` e, como usuário da empresa B, conte as linhas com `tenant_id` da empresa A: o resultado é zero em todas.

**Detalhes que não podem faltar**
- `configuracao_sistema`: cada chave tem papel mínimo em `editavel_por`. `coordinator` alterando chave com `editavel_por = 'admin'` é recusado.
- `anexo` de dado bancário (`entidade_tipo = 'fornecedor_dado_bancario'`) segue G08: só `finance`, `diretor`, `admin` leem. `anexo` de câmbio (`entidade_tipo` igual a `contrato_cambio` ou `pagamento_exterior`) segue G19: `assistente` e `viewer` não leem.
- `usuario_pode_exportar('<escopo>')`: falso sem linha em `excecao_exportacao`; verdadeiro com linha vigente; falso depois de `valida_ate` e depois de `revogada_em`; escopo `'*'` vale para qualquer escopo.
- `link_publico` guarda só `token_hash`: prove que o token devolvido por `criar_link_publico` não aparece em nenhuma coluna da tabela.
- No teste geral de isolamento, a lista de tabelas vem de `information_schema.columns`, não de lista escrita à mão: tabela nova entra sozinha.
- Nas tabelas com `tenant_id`, `codigo` é único por empresa: o mesmo código na empresa A e na B é aceito. As linhas de teste usam códigos começados por `t_`.

**Pronto quando**
- [ ] Os oito arquivos passam em `npm run teste:banco`.
- [ ] As 24 tabelas de G10 e G21 a G26 têm asserções pelos sete papéis.
- [ ] `usuario_pode_exportar` tem os cinco casos listados.
- [ ] Os dois casos de anexo sensível (dado bancário e câmbio) estão cobertos.
- [ ] O teste geral de isolamento percorre todas as tabelas com `tenant_id` e mostra o número de tabelas percorridas.
- [ ] Somando E198 a E203, os 26 grupos de `permissoes.md` têm arquivo de teste.

**Como verificar**
`supabase db reset && npm run teste:banco` → todos os arquivos `permissoes_g*` e `isolamento_entre_empresas` como `ok`. Conferência de cobertura: `ls supabase/tests/permissoes_g*.test.sql | wc -l` → 26.

**Não fazer**
- Não ligar exportação nem criar exceção fora da transação do teste.
- Não testar a rotina `rotina_avaliar_alertas`: a lógica das regras é coberta na E191 e nas etapas de alerta da F17.

### E204 — Criar as políticas do Storage por bucket e testá-las
- **Fase:** F13 · **Tipo:** banco
- **Depende de:** E025, E030, E035, E198
- **Contrato:** tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`); grupo G24 e sua observação sobre G08 e G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_storage_politicas.sql`, `supabase/rollbacks/<carimbo>_revert_storage_politicas.sql`, `supabase/tests/storage_politicas.test.sql`

**O que fazer**
1. Confira que os cinco buckets criados na E030 existem e são privados: `documentos`, `fotos`, `importacoes`, `relatorios`, `publico` (são os valores aceitos em `anexo.bucket`).
2. Crie as políticas em `storage.objects`, com `DROP POLICY IF EXISTS` antes de cada uma, todas `TO authenticated`.
3. Leitura, igual nos cinco buckets: o objeto é lido quando existe linha visível em `anexo` com `bucket = bucket_id`, `caminho = name` e `cancelado_em IS NULL`. Como a subconsulta roda com a RLS de `anexo`, a regra de G24, G08 e G19 vale também para o arquivo.
4. Escrita (`INSERT`) em `documentos` e `fotos`: a primeira pasta do caminho é um `tenant_id` do grupo do usuário (`tenant_in_my_group`) e o usuário não é `viewer`.
5. Escrita, pastas sensíveis de `documentos`: quando a segunda pasta é `fornecedor_dado_bancario`, só `finance` e `admin`; quando é `contrato_cambio` ou `pagamento_exterior`, só quem passa em `comex_edita_financeiro()`.
6. Escrita em `importacoes`: `buyer`, `coordinator`, `admin`, na pasta da própria empresa.
7. `relatorios` e `publico`: nenhuma política de escrita; só as funções de borda, com cliente de serviço, gravam.
8. Escreva o teste pgTAP inserindo linhas em `storage.objects` como cada papel.

**Detalhes que não podem faltar**
- Caminho do objeto, igual ao de `anexo.caminho`: `<tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>`. As pastas são lidas com a função auxiliar do Storage que devolve as partes do caminho (`storage.foldername(name)`); confira que ela existe no banco local antes de usar.
- Nenhuma política para `anon`, em nenhum bucket. O bucket `publico` guarda o que chega por link público e não é bucket aberto: a leitura externa passa por função de borda com token.
- Nenhuma política de `UPDATE` nem de `DELETE`: arquivo novo é objeto novo (`anexo.versao` e `anexo.substitui_id`); cancelar é preencher `anexo.cancelado_em`.
- O envio acontece antes de existir a linha em `anexo`; por isso a escrita confere o caminho e a leitura confere `anexo`.
- Bloco `DO $prova$` da migração: levanta exceção se algum dos cinco buckets estiver público ou se existir política de `storage.objects` com `anon` em `roles`.
- Esta migração muda política de Storage: a PR fica aberta para o dono.

**Pronto quando**
- [ ] A migração aplica do zero e a reversão remove só as políticas criadas aqui.
- [ ] `viewer` não envia arquivo em nenhum bucket; `buyer` envia em `documentos`, `fotos` e `importacoes`.
- [ ] `buyer` não envia para a pasta `fornecedor_dado_bancario`; `finance` envia.
- [ ] Usuário da empresa B não lê nem envia na pasta da empresa A.
- [ ] Nenhum papel autenticado grava em `relatorios` nem em `publico`.
- [ ] `anon` não lê nem grava em nenhum bucket.

**Como verificar**
`supabase db reset && npm run teste:banco` → `storage_politicas` como `ok`. Consultas de conferência:
```sql
SELECT id, public FROM storage.buckets ORDER BY id;               -- 5 linhas, todas public = false
SELECT count(*) FROM pg_policies WHERE schemaname = 'storage'
   AND tablename = 'objects' AND 'anon' = ANY (roles);            -- 0
```

**Não fazer**
- Não criar bucket novo nem mudar limite de tamanho e tipos aceitos: isso é da E030.
- Não gerar URL assinada aqui: quem gera é o front (E307) e as funções de borda.

### E205 — Ligar a trilha de auditoria nas tabelas sensíveis
- **Fase:** F13 · **Tipo:** banco
- **Depende de:** E018, E019, E026, E033, E034, E039, E053–E058, E061, E062, E065, E067, E075, E091, E109, E110, E112, E117, E121, E137, E138, E141–E145, E147–E149, E152, E154, E163, E182
- **Contrato:** tabela `audit_logs` (`plano/contrato/dados_01_base_e_transversais.md`); seções 8 e 10 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_auditoria_tabelas_sensiveis.sql`, `supabase/rollbacks/<carimbo>_revert_auditoria_tabelas_sensiveis.sql`, `supabase/tests/auditoria_tabelas_sensiveis.test.sql`, `docs/banco/tabelas_auditadas.md`

**O que fazer**
1. Localize a função de gatilho de auditoria que a E026 copiou do molde junto com `audit_logs` (no molde, o exemplo é `audit_pagamento_changes`, ligado por `trg_audit_pagamentos`). Use essa função; não crie outra trilha.
2. Se a função copiada só servir a uma tabela, generalize-a na mesma migração, no molde do Supply: recebe em `TG_ARGV` a lista de colunas a omitir, grava ação, tabela, id da linha, antes, depois e ator, e mantém o encadeamento por hash de `audit_logs`.
3. Ligue em cada tabela da lista abaixo um gatilho `AFTER INSERT OR UPDATE OR DELETE` chamado `trg_<tabela>_auditoria`, com `DROP TRIGGER IF EXISTS` antes.
4. Em `fornecedor_dado_bancario`, passe `conta` na lista de colunas omitidas.
5. Grave `docs/banco/tabelas_auditadas.md` com a lista e o motivo de cada tabela.
6. Escreva o teste pgTAP e o bloco `DO $prova$` que conta os gatilhos criados.

**Detalhes que não podem faltar**
- Lista mínima, 36 tabelas. Acesso e configuração: `user_roles`, `user_tenants`, `configuracao_sistema`, `excecao_exportacao`, `link_publico`, `fonte_dados`, `kanban_etapa`, `kanban_etapa_item_modelo`, `regra_alerta`. Fiscal: `parametro_fiscal`, `regime_tributario`, `icms_uf`, `beneficio_fiscal_uf`, `ncm_exigencia`, `medida_defesa_comercial`. Empresas e condições: `empresa`, `empresa_habilitacao`, `parceiro_tabela_preco`, `trading_contrato`. Fornecedor: `fornecedor_dado_bancario`. Processo e aduana: `processo_importacao`, `pedido_exterior`, `processo_documento`, `licenca`, `declaracao_importacao`, `nota_fiscal`, `radar_movimento`. Financeiro: `pagamento_exterior`, `contrato_cambio`, `contrato_cambio_vinculo`, `numerario`, `prestacao_contas`, `despesa_parceiro`, `custo_lancamento`, `fechamento_processo`. Acesso externo: `vinculo_externo`.
- A coluna cifrada `conta` nunca vai para a trilha, nem em `antes` nem em `depois`; o teste procura o valor de teste no texto inteiro da linha de `audit_logs` e espera não achar.
- O ator é `auth.uid()`; em gravação por `service_role` ou rotina, o ator fica nulo e a origem fica registrada como o molde faz.
- O gatilho não pode impedir a gravação de negócio: erro na auditoria segue o comportamento do molde, sem tratamento novo.
- `audit_logs` continua só inserção: nenhum `GRANT` de `UPDATE` ou `DELETE` a `authenticated`.
- `user_roles` e `user_tenants` vêm do molde: se já tiverem gatilho de auditoria trazido da origem, não crie outro; registre isso em `docs/banco/tabelas_auditadas.md`.
- Esta lista é decisão desta etapa, porque o contrato fala em "tabelas sensíveis" sem enumerar: qualquer acréscimo ou retirada é registrado na PR.

**Pronto quando**
- [ ] As 36 tabelas têm o gatilho `trg_<tabela>_auditoria`.
- [ ] `INSERT`, `UPDATE` e cancelamento em uma tabela de cada bloco geram uma linha em `audit_logs` com ação, tabela e ator.
- [ ] O valor de `conta` não aparece em `audit_logs`.
- [ ] O encadeamento por hash segue íntegro depois de três gravações seguidas.
- [ ] `docs/banco/tabelas_auditadas.md` lista as 36 tabelas.

**Como verificar**
`supabase db reset && npm run teste:banco` → `auditoria_tabelas_sensiveis` como `ok`. Consulta de conferência:
```sql
SELECT count(DISTINCT event_object_table) FROM information_schema.triggers
 WHERE trigger_schema = 'public' AND trigger_name LIKE 'trg\_%\_auditoria';   -- 36
```

**Não fazer**
- Não auditar tabela de volume alto e sem dado sensível (`rastreio_evento`, `embarque_registro`, `fonte_item_bruto`, `atividade`): a linha do tempo delas é a tabela `atividade`.
- Não criar tela nem visão de auditoria: a tela `/config/auditoria` é da E454.

### E206 — Rodar os assessores de segurança e de desempenho do Supabase e corrigir cada apontamento
- **Fase:** F13 · **Tipo:** banco
- **Depende de:** E005, E197, E204, E205
- **Contrato:** seções 5 e 6 de `plano/contrato/dados_00_convencoes.md`; padrões de visão e função de `plano/contrato/dados_11_visoes_e_funcoes.md`
- **Arquivos:** `docs/banco/assessores_supabase.md`, `supabase/migrations/<carimbo>_correcoes_assessores.sql`, `supabase/rollbacks/<carimbo>_revert_correcoes_assessores.sql`

**O que fazer**
1. Rode os lints de função do Supabase CLI no banco local: `supabase db lint --level warning`.
2. Rode os assessores de segurança e de desempenho do Supabase contra o banco local. Descubra o comando na versão do CLI instalada na E005 (`supabase db --help`). Se a versão não tiver comando para isso, execute com `psql "$SUPABASE_DB_URL"` o arquivo de lints do repositório público `supabase/splinter`, que é a origem desses assessores.
3. Grave a saída bruta em `docs/banco/assessores_supabase.md`, com data, versão do CLI e uma tabela: apontamento, objeto, nível, decisão.
4. Corrija cada apontamento de segurança e cada apontamento de desempenho de nível erro ou aviso em `supabase/migrations/<carimbo>_correcoes_assessores.sql`, com reversão.
5. Rode de novo os assessores, `npm run auditoria:rls` e `npm run teste:banco`. Repita até não sobrar apontamento de segurança.
6. Para apontamento aceito sem correção, escreva o motivo na tabela do relatório.

**Detalhes que não podem faltar**
- Correções esperadas, pelo tipo de apontamento: política que chama `auth.uid()` a cada linha passa a usar `(select auth.uid())`, como o molde faz em `has_role((select auth.uid()), ...)`; chave estrangeira sem índice ganha `CREATE INDEX IF NOT EXISTS idx_<tabela>_<coluna>`; função sem `search_path` fixo ganha `SET search_path = public, pg_temp`; visão sem `security_invoker` é recriada com `security_invoker = true`, menos `vw_fonte_saude` e `vw_ncm_atributos`, que ficam com dono e entram no relatório como aceitas; índice duplicado é removido; extensão criada em `public` sem necessidade é movida conforme o molde.
- Apontamento aceito por desenho: "tabela com RLS ligada e sem política" nas tabelas do grupo G13 e nas tabelas de infraestrutura do molde e do kit. É a regra de `permissoes.md`; registre como aceito e cite a regra.
- Várias políticas permissivas para o mesmo papel e ação só são unidas se o resultado continuar igual para os sete papéis: prove rodando os testes E198 a E203 depois da mudança.
- Nenhuma correção pode afrouxar permissão. Se a única forma de zerar um aviso for abrir acesso, o aviso fica aceito com justificativa.
- Índice "sem uso" não é removido nesta etapa: o banco ainda não tem carga real; a revisão é da E489.
- A cópia do kit e as tabelas dele não são alteradas: apontamento em objeto do kit vira pedido de mudança no repositório do kit, com a PR aberta para o dono.

**Pronto quando**
- [ ] `docs/banco/assessores_supabase.md` tem a saída da primeira e da última rodada.
- [ ] Zero apontamento de segurança em aberto: cada um está corrigido ou aceito com motivo escrito.
- [ ] Cada apontamento de desempenho de nível erro ou aviso está corrigido ou aceito com motivo.
- [ ] `supabase db lint --level warning` não devolve erro.
- [ ] `npm run auditoria:rls` e `npm run teste:banco` seguem verdes depois das correções.

**Como verificar**
`supabase db reset`, depois o comando dos assessores usado no passo 2 → nenhuma linha de segurança fora das aceitas no relatório; `supabase db lint --level warning` → sem erro; `npm run auditoria:rls && npm run teste:banco` → verdes.

**Não fazer**
- Não rodar os assessores contra o banco de produção nesta etapa.
- Não editar migração antiga: toda correção entra em migração nova.
- Não mexer em `.github/`: ligar esta checagem na integração contínua é da E468.

### E207 — Testar no banco as funções do processo: criar, mover etapa, checklist, marcos e saúde
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E031, E109–E116, E168–E177, E184, E198
- **Contrato:** funções `criar_processo`, `criar_processo_de_cotacao`, `criar_processo_de_simulacao`, `validar_saida_etapa`, `mover_processo_etapa`, `instanciar_checklist_etapa`, `marcar_checklist_item`, `registrar_marco`, `recalcular_previsoes_processo`, `calcular_saude_processo`, `rotina_fechar_dia`, `pausar_processo`, `retomar_processo`, `cancelar_processo`, `duplicar_processo`, `avancar_processo_por_evento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/tests/funcoes_processo.test.sql`, `supabase/tests/funcoes_processo_saude.test.sql`

**O que fazer**
1. No início de cada arquivo, dentro da transação, crie uma empresa com `testes.criar_empresa` e, nela, seis etapas com os códigos do manual (`planejamento`, `cotacao`, `inspecao` sem `courier`, `embarque`, `transito` e `encerramento`, terminal), com `ordem` de 10 em 10, prazos e marco de saída. As funções procuram etapa pelo código, e etapa é por empresa: as da carga ficam em outra e não atrapalham. Insira os marcos que faltarem em `marco_tipo` com `ON CONFLICT DO NOTHING`. Lista modelo da primeira etapa: um item obrigatório, um opcional, um só para `aereo` e um com `condicao = 'recompra'`.
2. Crie os cadastros mínimos: empresa, fornecedor, NCM de teste, e use país, moeda, incoterm e unidade das cargas da F03.
3. `criar_processo`: caso feliz e duas recusas.
4. `instanciar_checklist_etapa` e `marcar_checklist_item`: concluir, dispensar, reabrir.
5. `validar_saida_etapa` e `mover_processo_etapa`: avanço, recusa, força, retrocesso.
6. `registrar_marco` e `recalcular_previsoes_processo`.
7. `calcular_saude_processo` e `rotina_fechar_dia`, em `funcoes_processo_saude.test.sql`.
8. `criar_processo_de_cotacao` e `criar_processo_de_simulacao`: um caso feliz e uma recusa cada.
9. `pausar_processo`, `retomar_processo`, `cancelar_processo`, `duplicar_processo` e `avancar_processo_por_evento`.

**Detalhes que não podem faltar**
- `criar_processo`, caso feliz: devolve `uuid`; `codigo` no formato `IMP-AAAA-NNNN`; a etapa é `planejamento` e o status, `rascunho`; a lista de verificação tem dois itens (o de `aereo` e o de `recompra` não entram em primeira compra marítima); há linhas em `processo_marco` com `previsto_original`; há linha em `radar_movimento` com `previsto = true`; há linha em `atividade` do tipo `criado`. Recusas: chamada por `viewer` (`CX000`); `dados` sem `empresa_id` (`CX040`). Os códigos são os de `plano/contrato/codigos_de_erro.md`, conferidos com `testes.erro_cx`.
- `marcar_checklist_item`: dispensar item obrigatório sem motivo dá `CX010`; concluir item `documento` sem documento aprovado dá `CX011`; com motivo grava `status = 'dispensado'` e `motivo_dispensa`; concluir grava `feito_por` e `feito_em`.
- `validar_saida_etapa` devolve cada impedimento: item obrigatório pendente; documento obrigatório não aprovado; pagamento condicionado; inspeção reprovada; licença com `bloqueia_embarque`. Monte um cenário por impedimento e um cenário limpo.
- `mover_processo_etapa`: com tudo feito, move e grava `processo_etapa_historico` (`de_etapa_id`, `para_etapa_id`, `movido_por`, `permanencia_horas`), atualiza `etapa_desde`, grava os marcos de saída e de entrada, instancia a lista da nova etapa e grava `atividade` do tipo `etapa_mudou`. Com pendência e `forcar = false`, dá `CX020`, com a lista no `HINT`. Com `forcar = true`: `buyer` recebe `CX022`; `coordinator` sem justificativa, `CX023`; com justificativa, move e grava `forcado = true`. Voltar etapa exige justificativa e grava `retrocesso = true`. Pular etapa pede força e justificativa e instancia a lista das puladas; pular para `encerramento` dá `CX025`, e chegar nele pela etapa anterior é avanço normal. `de_etapa_id` diferente da etapa atual dá `CX021`. Etapa inativa ou que não se aplica ao modal dá `22023`; processo pausado ou cancelado, `CX024`. O primeiro avanço passa `rascunho` a `ativo`.
- `registrar_marco`: origem `manual` grava `realizado_em`; origem `rastreio` grava `realizado_rastreio_em` e não sobrescreve `realizado_em` digitado; marco inexistente dá `CX030`; data no futuro, `CX031`.
- `recalcular_previsoes_processo`: mudar `previsto_atual` de um marco desloca os seguintes; `previsto_original` não muda.
- `avancar_processo_por_evento`: o marco `embarcado` do rastreio leva o cartão de `cotacao` a `transito` com `origem = 'rastreio'`, guarda as pendências e abre `EMBARCOU_COM_PENDENCIA`; repetido, não faz nada; nunca move para trás.
- Pausar sem motivo dá `CX032`; retomar processo não pausado, `CX033`; a pausa não conta na permanência. Cancelar por `buyer` dá `CX000`; com pagamento enviado sem tratamento, `CX042`; embarcado, `CX043`; o caso feliz devolve a quantidade ao pedido e cancela o movimento previsto do Radar. Duplicar com fornecedor não homologado dá `CX044`; o caso feliz nasce `recompra`, com `processo_origem_id`, e recebe o item de `recompra`.
- `calcular_saude_processo`: `verde`; `amarelo` com `etapa_desde` além de `sla_dias`; `vermelho` além de `sla_critico_dias` e com alerta crítico aberto; `cinza` com `status = 'pausado'`; `saude_motivos` preenchido em cada caso. `rotina_fechar_dia` recalcula os processos ativos e grava batimento em `cron_heartbeats`.

**Pronto quando**
- [ ] Os dois arquivos passam em `npm run teste:banco`.
- [ ] As 16 funções do contrato desta etapa têm ao menos um caso feliz e uma recusa.
- [ ] Os cinco impedimentos de `validar_saida_etapa` têm cenário próprio.
- [ ] Os quatro valores de saúde têm caso, com o motivo conferido.
- [ ] O teste passa com as etapas da E216 carregadas e sem elas.

**Como verificar**
`supabase db reset && npm run teste:banco` → `funcoes_processo` e `funcoes_processo_saude` como `ok`. Prova de falha: comente em uma cópia local a conferência de papel de `mover_processo_etapa` e rode: o caso "`buyer` não força" falha; descarte a cópia.

**Não fazer**
- Não corrigir função aqui: defeito achado vira correção na migração de origem (E170 a E177), em PR própria, e achado em `PROGRESSO.md`.
- Não afirmar nada sobre evento publicado no barramento: os gatilhos de evento são da E286.

### E208 — Testar no banco as funções financeiras: liberar pagamento, câmbio, rateio, fechamento e Radar
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E075, E145, E147–E157, E163, E164, E177, E182–E185, E198
- **Contrato:** funções `liberar_pagamento`, `registrar_envio_pagamento`, `cumprir_condicao_pagamento`, `cancelar_pagamento`, `registrar_excecao_titular`, `desativar_dado_bancario`, `registrar_alteracao_dado_bancario`, `recalcular_saldo_pedido`, `vincular_cambio_pagamento`, `ratear_custos_processo`, `fechar_processo`, `gravar_resultado_simulacao`, `radar_saldo` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas de `plano/contrato/dados_09_financeiro_custos.md`
- **Arquivos:** `supabase/tests/funcoes_pagamento.test.sql`, `supabase/tests/funcoes_cambio.test.sql`, `supabase/tests/funcoes_custos_fechamento.test.sql`, `supabase/tests/funcoes_radar.test.sql`

**O que fazer**
1. Monte o cenário base: empresa, fornecedor com conta bancária verificada, processo com dois itens, pedido, pagamento de sinal e de saldo, e a regra `DADO_BANCARIO_ALTERADO` em `regra_alerta` (criada no teste, porque a carga é da E217).
2. `liberar_pagamento`: um caso por trava, a segunda aprovação e o caso feliz.
3. Gatilho `registrar_alteracao_dado_bancario`: altere a conta e confira os quatro efeitos.
4. `vincular_cambio_pagamento` e as colunas calculadas de `contrato_cambio`.
5. `ratear_custos_processo`: as quatro bases de rateio.
6. `fechar_processo`: duas recusas e o caso feliz, com o processo na etapa `encerramento`.
7. `radar_saldo`: janela de seis meses.
8. `gravar_resultado_simulacao`: grava e regrava.

**Detalhes que não podem faltar**
- Travas de `liberar_pagamento`, cada uma devolvida na lista, sem exceção: `CONTA_NAO_VERIFICADA` (não verificada; inativa); `TITULAR_DIVERGENTE`, que some com `registrar_excecao_titular`; `CONDICAO_NAO_CUMPRIDA`; `INSPECAO_REPROVADA`; `FALTA_SEGUNDA_APROVACAO`. Papel errado dá `CX000`; pagamento já liberado, `CX083`.
- Segunda aprovação: com `alcada_pagamento_usd` em `0`, um pagamento de US$ 10 fica em `aguardando_segunda_aprovacao`; a mesma pessoa de novo recebe `FALTA_SEGUNDA_APROVACAO`; `finance` como segunda pessoa, também; outro usuário, `diretor`, libera (`status = 'liberado'`, `liberado_por`, `segundo_aprovador_id` e as datas preenchidos). Com a chave em 1000, US$ 999 libera na primeira chamada e US$ 1.001 pede a segunda pessoa. Com `null`, nunca pede.
- Condição: a cópia do BL recebida cumpre sozinha a do saldo `contra_copia_do_bl`; `cumprir_condicao_pagamento` sem o fato dá `CX099`. Marcar `condicao_cumprida` por `UPDATE` direto dá `42501`.
- Conta trocada depois da liberação: o pagamento volta a `a_liberar`, sem as duas aprovações, publica `pagamento_exterior.suspenso`, e `registrar_envio_pagamento` dá `CX084` sem gravar nada. Desativar a conta faz o mesmo.
- Parcela pela invoice: pedido de US$ 10.000 com 30% de sinal pago e invoice de US$ 9.500 deixa o saldo em US$ 6.500 (`recalcular_saldo_pedido`).
- Alteração de conta (nova chamada de `propor_dado_bancario`): a linha nova fica com `verificado = false`; a conta anterior fica com `ativo = false`; nasce um alerta crítico; os pagamentos pendentes do fornecedor ficam travados (`liberar_pagamento` devolve a trava de conta).
- Câmbio: `valor_brl = valor_moeda × taxa`; `spread_pct = (taxa − ptax_do_dia) ÷ ptax_do_dia × 100`. `vincular_cambio_pagamento` recusa moeda diferente da do pagamento (`CX086`) e valor acima de `saldo_a_vincular` (`CX085`); ao vincular, baixa `saldo_a_vincular` e grava o custo de câmbio no processo.
- Rateio: lançamento de R$ 100,00 com base `valor` entre itens de R$ 1.000,00 e R$ 3.000,00 dá R$ 25,00 e R$ 75,00; repita com `peso`, `volume` e `quantidade`. A soma das linhas de `custo_rateio` de cada lançamento é igual ao valor do lançamento, ao centavo, inclusive em divisão que não fecha: R$ 10,00 entre itens de R$ 33,33, R$ 33,33 e R$ 33,34 dá 3,33, 3,33 e 3,34, com o resíduo no item de maior valor.
- `fechar_processo`: recusa com custo previsto sem realizado e recusa com pendência obrigatória aberta (`CX091`, com a lista no `HINT`); o item `encerramento_processo_fechado` não conta como pendência; no caso feliz grava `fechamento_processo` com `memoria`, grava `produto_preco_historico` com `origem = 'importacao_realizada'` e conclui o processo. Fechar duas vezes dá `CX092`.
- `radar_saldo(empresa, data)`: movimento de sete meses atrás fica fora; movimento com `previsto = false` conta como usado; com `previsto = true` conta como comprometido; saldo é o limite menos os dois. Use `empresa.radar_limite_usd = 150000`. Movimento da filial soma no da matriz; o da encomenda consome o encomendante; amostra sem cobertura cambial não gera movimento; na conta e ordem consome o adquirente.
- `gravar_resultado_simulacao`: grava `totais`, `memoria`, os valores por item em `simulacao_item` e muda o `status` para `calculada`; chamar de novo com outro resultado substitui o anterior sem duplicar item.

**Pronto quando**
- [ ] Os quatro arquivos passam em `npm run teste:banco`.
- [ ] As cinco travas de `liberar_pagamento`, os três valores da alçada (0, positivo, `null`) e o caso feliz com duas pessoas estão cobertos.
- [ ] A conta trocada depois da liberação, a parcela recalculada pela invoice e a condição cumprida pelo documento estão cobertas.
- [ ] Os quatro efeitos da alteração de conta estão cobertos.
- [ ] As quatro bases de rateio e o caso de centavo que sobra estão cobertos.
- [ ] `fechar_processo` tem duas recusas, o caso feliz e a segunda chamada recusada.
- [ ] `radar_saldo` tem os casos de dentro e de fora da janela, da filial, da encomenda e da amostra.

**Como verificar**
`supabase db reset && npm run teste:banco` → `funcoes_pagamento`, `funcoes_cambio`, `funcoes_custos_fechamento` e `funcoes_radar` como `ok`.

**Não fazer**
- Não calcular tributo aqui: o cálculo é do motor de custo (E229 a E233).
- Não usar dado bancário real nem a chave `DADOS_BANCARIOS_CHAVE` de outro ambiente: a chave fica no Vault, e a local vem de `supabase/seeds/dev/05_cofre.sql` (E029).
- Não corrigir função aqui: defeito vira correção na migração de origem (E182 a E185).

### E209 — Testar no banco as funções de inteligência: normalização, resolução de nomes, consolidação e classe
- **Fase:** F13 · **Tipo:** teste
- **Depende de:** E091–E105, E108, E186–E189, E198
- **Contrato:** funções `normalizar_nome_empresa`, `processar_itens_brutos`, `resolver_entidade`, `desfazer_resolucao`, `mesclar_fornecedores`, `consolidar_relacoes_comerciais`, `comparar_periodos_importador`, `gerar_evidencias_automaticas`, `recalcular_classe_fornecedor` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas de `plano/contrato/dados_04_inteligencia.md`
- **Arquivos:** `supabase/tests/funcoes_inteligencia_normalizacao.test.sql`, `supabase/tests/funcoes_inteligencia_resolucao.test.sql`, `supabase/tests/funcoes_inteligencia_consolidacao.test.sql`

**O que fazer**
1. Cenário base, com nomes fictícios: uma fonte em `fonte_dados`, uma execução, um importador com um apelido confirmado, dois fornecedores e doze itens em `fonte_item_bruto` do tipo `embarque`, espalhados em dois períodos.
2. `normalizar_nome_empresa`: tabela de casos de entrada e saída.
3. `processar_itens_brutos`: primeira e segunda passada.
4. `resolver_entidade`, `desfazer_resolucao` e `mesclar_fornecedores`.
5. `consolidar_relacoes_comerciais` e `comparar_periodos_importador`.
6. `gerar_evidencias_automaticas` e `recalcular_classe_fornecedor`.

**Detalhes que não podem faltar**
- Normalização: maiúsculas; sem acento; sem pontuação; sem texto entre parênteses e sem as palavras de forma societária e de atividade genérica da lista do contrato (`LTDA`, `S.A.`, `EIRELI`, `ME`, `CO`, `COMPANY`, `LTD`, `LIMITED`, `INC`, `CORP`, `CORPORATION`, `LLC`, `GMBH`, `IMPORT AND EXPORT`, `IMP & EXP`, `I/E`, `CITY` e as variações); `TRADING`, `TECHNOLOGY` e `INDUSTRIAL` são mantidas. Dois nomes que só diferem por sufixo e pontuação dão o mesmo resultado. A função é imutável: `SELECT provolatile FROM pg_proc WHERE proname = 'normalizar_nome_empresa'` devolve `i`.
- `processar_itens_brutos(fonte, limite)`: grava `embarque_registro` com `hash_dedup`; preenche `processado_em` no item bruto; liga `importador_id` quando há apelido confirmado; nome sem apelido vai para `resolucao_entidade_fila` com `sugestao_id` e `similaridade`; item com erro grava `erro_processamento` e não para o lote. A segunda passada não cria nenhuma linha nova. Nome de até 35 caracteres que é começo de outro já conhecido entra na fila com o aviso de nome cortado, sem ser ligado sozinho.
- `resolver_entidade(fila_id, acao, alvo_id)`: `confirmar` usa a sugestão e `escolher_outro`, o `alvo_id`; as duas deixam a fila em `confirmado`. Atualiza os registros afetados, grava apelido com `confirmado = true` e devolve o número de registros; `ignorar` não liga nada; `criar_novo` cria o cadastro. Nome já resolvido dá `CX101`. `desfazer_resolucao` limpa os vínculos, grava `desfeito_em` e devolve a fila a `pendente`. Chamada por `viewer` dá `CX000`.
- `mesclar_fornecedores(manter, remover)`: apelidos, evidências e embarques passam para `manter`; o cadastro removido não é apagado: fica cancelado, com motivo. Com pagamento em aberto, `CX102`.
- Consolidação: para um par importador e fornecedor com cinco embarques, confira `qtd_embarques`, `primeiro_embarque`, `ultimo_embarque`, `peso_total_kg`, `participacao_embarques_pct`, `serie_mensal`, `fontes` e `contagem_por_fonte`; Com o mesmo par em duas fontes (cinco registros em uma, três em outra), `qtd_embarques` é 5, da fonte principal, e não 8. `cobertura_fonte` ganha uma linha com `registros` e `pct_com_exportador`. Rodar de novo não muda nada além de `recalculada_em`.
- `comparar_periodos_importador`: um fornecedor de cada classificação (`novo`, `sumiu`, `cresceu`, `caiu`, `estavel`).
- Evidências: fornecedor com `TRADING` no nome ganha evidência `nome_razao_social` apontando para `trading`; fabricante presente em `homologacao_anatel` ganha `anatel_fabricante` apontando para `fabrica`; todas com `automatica = true`; rodar duas vezes não duplica.
- Classe: só evidências fracas somadas não chegam a `fabrica_confirmada`; com uma evidência forte (`anatel_fabricante`, `auditoria_presencial_marketplace`, `visita` ou `registro_empresarial` com escopo de fabricação) chega. `classe_pontuacao` é a soma dos pesos.

**Pronto quando**
- [ ] Os três arquivos passam em `npm run teste:banco`.
- [ ] A tabela de normalização tem pelo menos 15 pares de entrada e saída.
- [ ] As nove funções do contrato desta etapa têm caso feliz, e as que gravam têm caso de repetição sem duplicar.
- [ ] As cinco classificações de `comparar_periodos_importador` aparecem.
- [ ] Há caso que prova que evidência fraca não confirma fábrica.

**Como verificar**
`supabase db reset && npm run teste:banco` → os três arquivos `funcoes_inteligencia_*` como `ok`. Consulta de apoio:
```sql
SELECT normalizar_nome_empresa('Ningbo Exemplo Imp. & Exp. Co., Ltd.') = normalizar_nome_empresa('NINGBO EXEMPLO IMP & EXP CO LTD');  -- true
```

**Não fazer**
- Não usar nome de empresa real nem dado de fonte paga nos testes.
- Não chamar função de borda: `processar-itens-brutos` e `consolidar-inteligencia` são da E266.

### E210 — Carregar portos, terminais, tarifas e rotas com tempo de trânsito (Brasil, China e Índia)
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E041, E042, E045–E048
- **Contrato:** tabelas `local_logistico`, `rota_logistica`, `tarifa_local` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/seeds/e210_locais_rotas_tarifas.sql`, `supabase/tests/carga_e210.test.sql`

**O que fazer**
1. Leia `pesquisa/05_portos_estados_incentivos.md`, seções 1, 2, 5 e 8, e as "Regras comuns das cargas" do início deste arquivo.
2. Carregue `local_logistico` com os 14 portos brasileiros da tabela da seção 1 (`tipo = 'porto'`): Santos, Paranaguá, Itapoá, Navegantes, Itajaí, Imbituba, Rio Grande, Rio de Janeiro, Itaguaí, Vitória, Salvador, Suape, Pecém, Manaus.
3. Carregue os 12 terminais (`tipo = 'terminal'`, `pai_id` do porto, `operador` preenchido): em Santos, BTP, Santos Brasil, DP World e Ecoporto Santos; TCP em Paranaguá; Portonave em Navegantes; JBS Terminais em Itajaí; Tecon Imbituba (Santos Brasil); Tecon Rio Grande (Wilson Sons); Sepetiba Tecon em Itaguaí; TVV em Vitória; APM Terminals em Pecém.
4. Carregue as 12 origens (`tipo = 'porto'`, com o `pais_id` de cada uma): na China, Xangai, Ningbo, Shekou, Yantian, Qingdao, Xiamen, Taicang e Nansha; Hong Kong; na Índia, Vizhinjam, Mundra e Nhava Sheva. E os aeroportos de Guarulhos e Viracopos (`tipo = 'aeroporto'`, seção 5).
5. Carregue `rota_logistica` com `modal = 'maritimo_fcl'`: 40 rotas da China (tabela da seção 1) e 5 de Vizhinjam (19 dias até o Rio de Janeiro, 22 até Santos, 24 até Paranaguá, 25 até Itapoá, 26 até Itajaí).
6. Carregue `tarifa_local` com as 35 linhas descritas abaixo, em reais.
7. Escreva o bloco de prova e o teste.

**Detalhes que não podem faltar**
- `unlocode`: só aparecem escritos na pesquisa e no contrato `BRSSZ`, `BRPNG`, `BRIOA`, `BRNVT`, `CNYTN`, `INNSA` e `CNNGB`. Os demais são lidos do arquivo do UN/LOCODE (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha D5), buscando por nome e país. Não digite código de memória; o que não achar fica com `unlocode` nulo e `observacao = 'A CONFERIR: UN/LOCODE'`. Terminais não têm `unlocode`.
- `recebe_asia_direto`: verdadeiro onde a coluna "Direto da Ásia" diz "Sim" ou "Sim, via Panamá" (neste caso escreva "via Panamá" em `observacao`); falso em Manaus; nulo com `A CONFERIR` em Imbituba e Vitória.
- `url_programacao_navios`: Santos, Paranaguá, Itapoá e Portonave, com os endereços da ficha A18 da pesquisa 07.
- Rotas: quando a tabela dá faixa ("34–40"), os extremos vão em `transit_min_dias` e `transit_max_dias` e `transit_tipico_dias` é a média arredondada para cima; quando dá um número, ele vai em `transit_tipico_dias` e os outros ficam nulos. A coluna "Shenzhen" é Shekou para Sul e Sudeste e Yantian para Salvador, Suape e Pecém. Navegantes não tem rota de Qingdao; Imbituba, Itaguaí e Vitória não têm rota; Manaus tem uma, de Xangai, com `com_transbordo = true` (40 a 55 dias). `servico` = "MSC, tabela 2026 indicativa"; `fonte_url` é o endereço da tabela da MSC citado na pesquisa; `conferido_em` nulo em todas. Idempotência por `WHERE NOT EXISTS` em origem, destino, modal e serviço.
- Tarifas: 14 de capatazia (coluna THC, `servico = 'capatazia'`, `base = 'por_conteiner'`, `vigencia_inicio = 2026-11-01`; Suape é da ONE, `vigencia_inicio = 2026-08-21`); armazenagem de Itapoá (4 faixas), Tecon Imbituba (2), Ecoporto Santos (5: o 1º período com mínimo para `20DV`, `40DV` e `40HC`, mais o 2º e o 3º) e Viracopos (3 faixas mais R$ 0,0675 por quilo, gravado como 67,50 em `base = 'por_tonelada'`); escaneamento em Itapoá, Tecon Imbituba e Ecoporto (3); desova para vistoria em Itapoá (1); remoção por DTA em Tecon Imbituba e Ecoporto (2).
- Armazenagem em percentual do CIF usa `base = 'pct_cif'`, uma linha por faixa, com `ordem_periodo` e `periodo_dias` igual à duração da faixa. Faixa cobrada pelo período inteiro usa `servico = 'armazenagem'`; faixa cobrada por dia usa `servico = 'armazenagem_dia'`. A última faixa, sem fim, fica com `periodo_dias` nulo.
- `vigencia_inicio` de cada tarifa é a data do documento da fonte; se a pesquisa não der e a fonte não abrir, use 2026-12-27 e deixe `conferido_em` nulo. Idempotência por `WHERE NOT EXISTS` em local, serviço, base, `ordem_periodo`, tipo de contêiner e `vigencia_inicio`.
- Ficam fora, listados no cabeçalho: armazenagem de BTP, Tecon Santos, DP World, Portonave e TCP; tarifas de porto seco; trânsito para Itaguaí e a partir de Xiamen e de Mundra; remoção por DTA de Itapoá (valor a confirmar); posicionamento para vistoria (a pesquisa não diz o terminal). Taxas de armador (liberação de BL, ISPS, sobreestadia) não são de `tarifa_local`: entram com os parceiros reais na E491.

**Pronto quando**
- [ ] `local_logistico` tem pelo menos 40 linhas desta carga: 14 portos, 12 terminais, 12 origens e 2 aeroportos.
- [ ] `rota_logistica` tem pelo menos 45 linhas, todas com `fonte_url`.
- [ ] `tarifa_local` tem pelo menos 35 linhas, todas com `fonte_url` e `vigencia_inicio`.
- [ ] Nenhuma linha traz valor que a pesquisa marca NÃO VERIFICADO.
- [ ] Rodar a carga duas vezes mantém as três contagens.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e210` como `ok`. Consulta:
```sql
SELECT (SELECT count(*) FROM local_logistico WHERE tipo = 'porto')    AS portos,     -- >= 26
       (SELECT count(*) FROM local_logistico WHERE tipo = 'terminal') AS terminais,  -- >= 12
       (SELECT count(*) FROM rota_logistica)                          AS rotas,      -- >= 45
       (SELECT count(*) FROM tarifa_local)                            AS tarifas;    -- >= 35
```
Linha-chave: a rota de Xangai para Santos tem mínimo 34, típico 37 e máximo 40.

**Não fazer**
- Não carregar a lista completa de portos do UN/LOCODE: é do conector `fonte-unlocode` (E244).
- Não inventar tempo de trânsito, tarifa ou código para preencher lacuna.
- Não cadastrar armadores em `parceiro` para ligar `armador_parceiro_id`: fica nulo até a E491.

### E211 — Carregar parâmetros fiscais e regimes tributários com vigência e base legal
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E051, E054, E055
- **Contrato:** tabelas `parametro_fiscal` e `regime_tributario` (`plano/contrato/dados_02_referencia.md`); seção 6 de `plano/contrato/motor_de_custo.md`
- **Arquivos:** `supabase/seeds/e211_parametros_fiscais_regimes.sql`, `supabase/tests/carga_e211.test.sql`

**O que fazer**
1. Leia a tabela da seção 6 de `plano/contrato/motor_de_custo.md` e as seções 1 e 2 de `pesquisa/09_tributos_reforma_e_apis_oficiais.md`.
2. Carregue os quatro regimes em `regime_tributario`, sem buraco entre as vigências.
3. Carregue os parâmetros da tabela 6 em `parametro_fiscal`, uma linha por chave e vigência.
4. Abra a `fonte_url` de cada linha antes de gravar: confirmado, grave `conferido_em` com a data do dia; não confirmado, deixe nulo e comece `observacao` por `A CONFERIR:`.
5. Escreva o bloco de prova e o teste, com consultas por data pela função `parametro_fiscal_vigente` criada na E054.

**Detalhes que não podem faltar**
- Regimes: `PRE_REFORMA`, de 2022-06-08 (data em que a capatazia de destino saiu do valor aduaneiro, pesquisa 09, seção 1.1) a 2027-02-28, tributos `II`, `IPI`, `PIS_IMP`, `COFINS_IMP`, `ICMS`, `FCP`, `AFRMM`, `TUS`, `ANTIDUMPING`, `versao_formula = 'pre_reforma.v1'`. `TRANSICAO_2027`, de 2027-03-01 a 2028-12-31, tributos `II`, `IPI`, `IS`, `CBS`, `IBS`, `ICMS`, `FCP`, `AFRMM`, `TUS`, `ANTIDUMPING`, `versao_formula = 'transicao.v1'`. `TRANSICAO_2029_2032`, de 2029-01-01 a 2032-12-31, mesmos tributos e mesma fórmula. `POS_2033`, de 2033-01-01 sem fim, os mesmos sem `ICMS` e `FCP`, mesma fórmula.
- `base_legal` dos regimes: Decreto 6.759/2009 e Lei 10.865/2004 no primeiro; EC 132/2023 (ADCT, arts. 125 a 129), LC 214/2025 (arts. 65 a 76) e o acordo nas ADIs 8.053 e 8.071, homologado em 21/12/2026, nos demais. Em `descricao_md` dos três últimos, comece por `A CONFERIR:` e liste o que a pesquisa 09, seção 2.7, deixa em aberto: referendo do plenário do STF, lista final do IPI, CBS e IBS na base do ICMS, alíquota da CBS de 2028, alíquotas do IBS de 2029 em diante.
- Parâmetros, 12 linhas: `PIS_IMP_PCT` 2,1 e `COFINS_IMP_PCT` 9,65, até 2027-02-28; `COFINS_ADICIONAL_PCT` 0,6 de 2026-01-01 a 2026-12-31 e 0,4 de 2027-01-01 a 2027-02-28; `AFRMM_PCT_LONGO_CURSO` 8; `TUS_BASE` 115,67 desde 2021-06-01; `TUS_FAIXAS` desde 2021-06-01; `CBS_PCT` 10,4 e `IBS_PCT` 0,1, de 2027-03-01 a 2028-12-31; `IOF_CAMBIO_IMPORTACAO_PCT` 0; `ICMS_INTERESTADUAL_IMPORTADO_PCT` 4; `SEGURO_PADRAO_PCT` 0,5.
- `TUS_FAIXAS` vai em `valor_json`: `[{"de":1,"ate":2,"valor":38.56},{"de":3,"ate":5,"valor":30.85},{"de":6,"ate":10,"valor":23.14},{"de":11,"ate":20,"valor":15.42},{"de":21,"ate":50,"valor":7.71},{"de":51,"ate":null,"valor":3.86}]`.
- `COFINS_ADICIONAL_PCT` leva em `valor_json` a lista de prefixos de NCM da pesquisa 09, seção 1.3 (`{"ncm_prefixos":[...],"gera_credito":false}`): incisos VII, VIII, IX, X, XII e XVIII. Os incisos XIV e XVII não têm NCM na pesquisa: escreva isso em `observacao` como `A CONFERIR`.
- Entram sempre como "a conferir", com o motivo em `observacao`: `TUS_FAIXAS` (fonte secundária); `COFINS_ADICIONAL_PCT` de 2027 (inferência); `IOF_CAMBIO_IMPORTACAO_PCT` (conferir a redação vigente do Decreto 6.306/2007); `CBS_PCT` e `IBS_PCT` (referendo pendente); `SEGURO_PADRAO_PCT` (valor de trabalho: teto da faixa de 0,1% a 0,5% da pesquisa 05, seção 6; troca pela cotação da seguradora).
- Parâmetro sem início de vigência na tabela 6 usa 2022-06-08 e diz em `observacao`: `A CONFERIR: início real da vigência`. `unidade` é `pct` ou `BRL`. `base_legal` é a da coluna "Fonte" da tabela 6; `fonte_url` é o endereço da norma na pesquisa 09, seção 1.2.
- Os nomes das chaves são os da tabela 6.
- IPI a partir de 01/03/2027 não é parâmetro: o item só continua com IPI se houver linha de IPI em `ncm_aliquota` vigente nessa data, incluída por pessoa com a base legal (`plano/contrato/regras_complementares.md`). Sem linha, IPI é zero e o simulador avisa que a lista está a conferir.

**Pronto quando**
- [ ] `regime_tributario` tem 4 linhas e toda data a partir de 2022-06-08 cai em exatamente um regime.
- [ ] `parametro_fiscal` tem 12 linhas, todas com `base_legal`.
- [ ] `parametro_fiscal_vigente` devolve 9,65 para `COFINS_IMP_PCT` em 2027-02-28 e levanta `P0002` em 2027-03-01; devolve 10,4 para `CBS_PCT` em 2027-03-01 e levanta `P0002` em 2027-02-28 (o teste usa `throws_ok`).
- [ ] Toda linha "a conferir" tem `conferido_em` nulo e `observacao` começando por `A CONFERIR:`.
- [ ] Rodar a carga duas vezes mantém as contagens.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e211` como `ok`. Consultas:
```sql
SELECT codigo, vigencia_inicio, vigencia_fim, versao_formula FROM regime_tributario ORDER BY vigencia_inicio;  -- 4 linhas
SELECT chave, valor_numero, vigencia_inicio, vigencia_fim, conferido_em IS NULL AS a_conferir
  FROM parametro_fiscal ORDER BY chave, vigencia_inicio;                                                        -- 12 linhas
```

**Não fazer**
- Não gravar alíquota por NCM (`ncm_aliquota`): é do conector da E238.
- Não escrever alíquota do Imposto Seletivo nem parâmetro de 2029 em diante: a regulamentação não saiu.
- Não pôr nenhum destes números em código: o motor lê da tabela.

### E212 — Carregar ICMS por estado e benefícios fiscais estaduais
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E041, E053, E058
- **Contrato:** tabelas `icms_uf` e `beneficio_fiscal_uf`; domínios `tipo_beneficio_fiscal` e `publico_beneficio` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/seeds/e212_icms_beneficios_uf.sql`, `supabase/tests/carga_e212.test.sql`

**O que fazer**
1. Leia `pesquisa/05_portos_estados_incentivos.md`, seções 3, 4, 7 e 8.
2. `icms_uf`: a pesquisa não traz a alíquota interna nem o fundo de combate à pobreza de cada estado (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 1.2, marca NÃO VERIFICADO). Para cada uma das 27 unidades da federação, abra a legislação do ICMS no site da secretaria da fazenda do estado, copie a alíquota interna geral e o percentual do fundo, e grave com `base_legal` e `fonte_url`.
3. Grave `aliquota_interestadual_importado_pct = 4` em todas (Resolução do Senado 13/2012).
4. `beneficio_fiscal_uf`: carregue os 15 regimes da tabela da seção 3, com os códigos da lista abaixo.
5. Preencha `requisitos_md` com a coluna "Quem usa e exigências" e `riscos_md` com os riscos da seção 7 ("Riscos de escolher só pelo benefício") e, quando houver, os casos de autuação da seção 4.
6. Escreva o bloco de prova e o teste.

**Detalhes que não podem faltar**
- Único número de alíquota interna que a pesquisa dá: Mato Grosso do Sul sobe de 17% para 19% em 2027 (seção 3). Grave duas linhas para MS, com a virada na data que a lei estadual trouxer, e confira na fonte.
- Estado cuja legislação não abrir fica sem linha e entra na lista do cabeçalho e em "Decisões pendentes do dono" em `PROGRESSO.md`. Nunca grave alíquota de memória ou de site de terceiro.
- Linha tirada do texto legal recebe `conferido_em` com a data do dia. Tirada de outra fonte oficial do estado, fica com `conferido_em` nulo e `base_legal` começando por `A CONFERIR — `: o simulador avisa.
- Códigos e números de `beneficio_fiscal_uf`: `SC_TTD_409` (interestadual 2,6; antecipação 2,6; fundo 0,4), `SC_TTD_410` (2,6; antecipação 0; fundo 0,4), `SC_TTD_411` (2,6; antecipação 0; fundo 0,4; `exige_garantia = true`), `ES_FUNDAP`, `ES_COMPETE_ATACADISTA` (interestadual 1,1; interna 7), `ES_INVEST_IMPORTACAO` (interestadual 1,2), `PR_LEI_14985`, `AL_LEI_6410`, `RO_LEI_1473` (interestadual 0,6; fundo 0,2; `exige_garantia = true`), `TO_LEI_1201` (fundo 0,3), `GO_COMEXPRODUZIR` (interestadual 1,4), `MG_CORREDOR_IMPORTACAO`, `PE_PRODEPE_IMPORTACAO` (interestadual 2,1), `RJ_LEI_9025`, `MS_ATACADISTA`.
- Em Santa Catarina, 2,6% é a carga dos 36 primeiros meses na saída a 4%; o 1% posterior e os 3,6% das saídas a 7% ou 12% vão em `requisitos_md`.
- `tipo`: `diferimento_com_credito` para os três TTD, `ES_INVEST_IMPORTACAO`, `MG_CORREDOR_IMPORTACAO` e `PE_PRODEPE_IMPORTACAO`; `credito_presumido` para os demais. FUNDAP (financiamento) e Alagoas (quitação com precatório) não cabem no domínio: use `credito_presumido` e explique o mecanismo em `requisitos_md`.
- `publico`: `filial_propria_no_estado` em todos, com a frase "trading estabelecida no estado também usa" em `requisitos_md`.
- `ativo = false` e `requisitos_md` começando por `A CONFERIR:` em `ES_FUNDAP`, `PR_LEI_14985`, `AL_LEI_6410`, `TO_LEI_1201`, `MG_CORREDOR_IMPORTACAO`, `RJ_LEI_9025` (a pesquisa não diz se 1,10% é carga interna ou interestadual) e `MS_ATACADISTA` (prazo até 31/12/2026). Os outros oito entram com `ativo = true` e `conferido_em` nulo, porque os números vêm de fonte secundária ou de cálculo próprio.
- `vigencia_fim = 2032-12-31` nos regimes convalidados (LC 160/2017, art. 3º), menos em `MS_ATACADISTA`, que termina em 2026-12-31; `base_legal` é a lei citada na tabela. Idempotência por `WHERE NOT EXISTS` em `codigo`.
- Em `riscos_md` de todos: o benefício cai para 90%, 80%, 70% e 60% de 2029 a 2032 e acaba em 2033; na conta e ordem o ICMS é do estado do adquirente.

**Pronto quando**
- [ ] `icms_uf` tem linha vigente para as 27 unidades da federação, ou a lista do que faltou está no cabeçalho e em `PROGRESSO.md`.
- [ ] Toda linha de `icms_uf` tem `base_legal` e `fonte_url`.
- [ ] `beneficio_fiscal_uf` tem 15 linhas; 8 com `ativo = true`.
- [ ] Nenhum benefício com número NÃO VERIFICADO está ativo.
- [ ] Rodar a carga duas vezes mantém as contagens.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e212` como `ok`. Consultas:
```sql
SELECT count(DISTINCT uf_id) FROM icms_uf WHERE vigencia_fim IS NULL OR vigencia_fim >= current_date;  -- 27
SELECT count(*) AS total, count(*) FILTER (WHERE ativo) AS ativos FROM beneficio_fiscal_uf;            -- 15 e 8
```

**Não fazer**
- Não usar benefício inativo no comparador de cenários.
- Não calcular carga efetiva nova a partir de percentual de crédito: só entram as cargas que a pesquisa escreve.
- Não cadastrar regime dos estados que a pesquisa só cita pelo nome (PB, MA, DF, SE, RN, PI, AC, AP, PA).

### E213 — Carregar órgãos anuentes, exigências por NCM de brindes e medidas de defesa comercial
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E041, E056, E057
- **Contrato:** tabelas `orgao_anuente`, `ncm_exigencia`, `medida_defesa_comercial`; domínios `tipo_exigencia`, `momento_exigencia`, `tipo_medida_defesa`, `tipo_aliquota` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/seeds/e213_orgaos_exigencias_defesa.sql`, `supabase/tests/carga_e213.test.sql`

**O que fazer**
1. Leia `pesquisa/06_riscos_conformidade_glossario.md`, seções 5 e 6, e `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seções 10.2 e 10.3.
2. Acrescente a `orgao_anuente` só `DFPC` e `MIN_DEFESA`, com `ON CONFLICT (sigla) DO NOTHING`: os outros seis já vieram completos da E056. `orientacao_md` dos dois vem da seção 10.3 da pesquisa 09; `site` é o endereço oficial citado na pesquisa.
3. Carregue `ncm_exigencia` em nove blocos, 69 linhas (lista abaixo). `ncm_prefixo` vai sem pontos.
4. Carregue `medida_defesa_comercial` com 27 linhas da tabela da seção 6 da pesquisa 06, todas com origem China (`pais.codigo_iso2 = 'CN'`), uma linha por NCM.
5. Abra a página oficial de cada medida (endereços na seção 6) e copie `ato_normativo` e `vigencia_inicio`.
6. Escreva o bloco de prova e o teste.

**Detalhes que não podem faltar**
- Bloco 1, 37 linhas, `tipo = 'cadastro'`: uma por par NCM e órgão da tabela da seção 10.2 da pesquisa 09. `descricao` = "Atributo obrigatório no Catálogo de Produtos: <nome do atributo>"; `momento = 'antes_do_registro'`; `condicao` = "a resposta do atributo define se há licença; simular o tratamento administrativo". NCM com "Nenhum" não gera linha.
- Bloco 2, 11 linhas, Anatel, `tipo = 'homologacao'`, `momento = 'antes_do_embarque'`, `bloqueia_embarque = true`: prefixos `85044010`, `8506`, `85171`, `85176`, `85269200`, `85287`, `85437011`, `85442000`, `85444200`, `85444900`, `854470`. `base_legal`: Notícia Siscomex Importação 047/2026. O prefixo `85437011` só aparece na pesquisa 09: marque a conferir.
- Bloco 3, 4 linhas, Inmetro, brinquedos, `tipo = 'lpco'`, `bloqueia_embarque = true`: `9503`, `9504`, `9505`, `9506`; `condicao` = "produto para menores de 14 anos"; `base_legal` = Portarias Inmetro 302/2021 e 159/2021.
- Bloco 4, 2 linhas, Inmetro, artigos escolares, `tipo = 'lpco'`: `9608` e `9609`; `condicao` = "de uso escolar"; Portaria 423/2021.
- Bloco 5, 1 linha, Inmetro, isqueiros a gás, `tipo = 'lpco'`: `96131000`; Portaria 63/2026.
- Bloco 6, 4 linhas, Inmetro, etiqueta têxtil, `tipo = 'rotulagem'`: `61091000`, `65050090`, `63079090`, `42029200`; Portaria 118/2021.
- Bloco 7, 6 linhas, Anvisa, contato com alimento, `tipo = 'laudo'`: `39241000`, `39233090`, `96170010`, `70133700`, `69111010`, `69120000`; `condicao` = "produto em contato com alimento"; `base_legal` = RDC 91/2001.
- Bloco 8, 2 linhas, Anvisa, cosméticos, `tipo = 'registro'`, `momento = 'antes_do_pedido'`: `33049990`, `34011190`.
- Bloco 9, 2 linhas, Ibama, pilhas e baterias, `tipo = 'cadastro'`, `momento = 'apos_desembaraco'`: `8506`, `85076000`.
- `momento = 'antes_do_embarque'` nos blocos 3 a 6 e `antes_do_pedido` no bloco 7. Nos blocos 3 a 5, `prazo_tipico_dias = 16` e `custo_tipico_brl = 53.53` (pesquisa 09, seção 10.3), a conferir.
- "A conferir" em `ncm_exigencia`: `conferido_em` nulo e `condicao` começando por `A CONFERIR:` em tudo o que as pesquisas marcam NÃO VERIFICADO (exigência de licença para têxtil, para garrafa e copo, para cosmético, ato técnico de power bank, isenção de caneta promocional). O bloco 1 recebe `conferido_em` só se o executor reabrir o arquivo público de atributos. Idempotência por `ON CONFLICT ON CONSTRAINT uq_ncm_exigencia_chave DO NOTHING` (prefixo, órgão, tipo e `fonte_url`). O bloco 9 usa o endereço do cadastro do Ibama, diferente do endereço do arquivo de atributos do bloco 1: sem isso a linha de `85076000` poderia colidir. Par de NCM e órgão com mais de um atributo no bloco 1 vira uma linha, com os nomes juntos em `descricao`.
- Medidas, 27 linhas, todas com `tipo = 'antidumping'` e, salvo os alto-falantes, `tipo_direito = 'especifica'`: louça (4 NCM, 5,14 `USD/kg`, até 2030-12-22); canetas esferográficas (`96081000`, 6,07 `USD/kg`, até 2027-02-19); lápis (`96091000`, 5,55 `USD/kg`, `vigencia_fim` nulo, em revisão); escovas de cabelo (`96032900`, 8,78 `USD/kg`, até 2030-10-24); alto-falantes (3 NCM, `tipo_direito = 'ad_valorem'`, 78,3 `pct`, até 2030-11-28); cadeados (`83011000`, 10,11 `USD/kg`, até 2030-10-24); chaves de latão (`83017000`, 24,57 `USD/kg`, até 2029-07-15); calçados (prefixos `6402`, `6403`, `6404`, `6405`, 10,22 `USD/par`, até 2027-02-25); ventiladores de mesa (`84145110`, 11,76 `USD/un`, até 2030-05-20); malhas de viscose (9 NCM, 3,65 `USD/kg`, até 2028-02-17); espelhos (`70099100`, 211,98 `USD/t`, até 2027-02-17, em revisão).
- Onde a pesquisa dá faixa por exportador (louça, lápis), `valor` é o das "demais empresas" e `excecoes` recebe `[{"observacao":"direito menor para exportadores listados no ato"}]`. Em calçados, grave em `produto_descricao` e em `excecoes` os quatro NCM excluídos (`64021200`, `64022000`, `64031200`, `64032000`).
- "A conferir" nas medidas, com `conferido_em` nulo e a nota em `produto_descricao`: data final das canetas (17 ou 19/02/2027), alcance dos alto-falantes sobre caixa de som Bluetooth, lápis e espelhos em revisão. Se a página oficial não abrir, `ato_normativo` recebe `A CONFERIR — ato não lido` e `vigencia_inicio` recebe 2026-12-19 (data da cópia lida). Malhas de poliéster (cobrança suspensa, NCM não listados) e as medidas contra a Índia (só insumos) ficam fora, citadas no cabeçalho.

**Pronto quando**
- [ ] `orgao_anuente` tem pelo menos 8 linhas.
- [ ] `ncm_exigencia` tem pelo menos 69 linhas desta carga, nos nove blocos.
- [ ] `medida_defesa_comercial` tem pelo menos 27 linhas, todas com `ato_normativo` e `fonte_url`.
- [ ] Nenhuma linha afirma exigência de licença que a pesquisa marca NÃO VERIFICADO sem a marca de conferir.
- [ ] Rodar a carga duas vezes mantém as contagens.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e213` como `ok`. Consultas:
```sql
SELECT (SELECT count(*) FROM orgao_anuente) AS orgaos,                    -- >= 8
       (SELECT count(*) FROM ncm_exigencia) AS exigencias,                -- >= 69
       (SELECT count(*) FROM medida_defesa_comercial) AS medidas;         -- >= 27
SELECT tipo_direito, valor, unidade FROM medida_defesa_comercial WHERE ncm_prefixo = '85182100';  -- ad_valorem, 78.3, pct
```

**Não fazer**
- Não baixar o arquivo completo de atributos por NCM: é do conector `fonte-siscomex-atributos` (E237).
- Não raspar a página de medidas em vigor: é do conector `fonte-defesa-comercial` (E245).
- Não afirmar em que NCM cada brinde cai: a classificação é do despachante.

### E214 — Carregar os tipos de documento com os campos de conferência
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E059
- **Contrato:** tabela `documento_tipo`; domínio `emissor_documento` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/seeds/e214_documento_tipo.sql`, `supabase/tests/carga_e214.test.sql`

**O que fazer**
1. Leia a seção 6 de `plano/05_MANUAL_DA_IMPORTACAO.md` (listas de conferência), a seção 2 (em que etapa cada documento é cobrado) e o bloco "Documentos" do glossário (`pesquisa/06_riscos_conformidade_glossario.md`, seção 9), de onde saem `nome`, `nome_en` e a base de `descricao_md`.
2. Carregue os 28 tipos da tabela abaixo, com `ordem` na sequência da tabela.
3. Monte `campos_conferencia` como lista de objetos `{"chave","rotulo","dica"}`.
4. Preencha `aplica_modais`, `aplica_modalidades` e `original_fisico` conforme a tabela.
5. Escreva o bloco de prova e o teste.

| `codigo` | `emissor` | `etapa_exigida_codigo` | Campos de conferência |
| --- | --- | --- | --- |
| `PO` | `empresa` | `pedido` | especificação, tolerâncias, embalagem, marcação das caixas, prazo, multa por atraso, direito de inspeção |
| `PI` | `fornecedor` | `pedido` | os 8 da lista "Conferência de proforma" |
| `CONTRATO` | `fornecedor` | `pedido` | carimbo da empresa, partes, foro, multa por atraso |
| `CAMBIO` | `banco` | `sinal` | valor, moeda, taxa, beneficiário |
| `SWIFT` | `banco` | `sinal` | valor, beneficiário, banco, data |
| `MSDS` | `fornecedor` | `pedido` | produto, composição, data |
| `UN38_3` | `fornecedor` | `pedido` | modelo da bateria, laboratório, data |
| `LAUDO` | `inspetora` | nulo | laboratório, modelo, norma, data |
| `REL_INSPECAO` | `inspetora` | `inspecao` | resultado, amostragem, quantidade, embalagem, marcação, rótulo em português |
| `CI` | `fornecedor` | `embarque` | importador com CNPJ, descrição igual à do pedido, NCM, quantidades, preços, país de origem, fabricante |
| `PL` | `fornecedor` | `embarque` | descrição igual à do pedido, quantidades, pesos bruto e líquido, volumes, marcação |
| `BL_DRAFT` | `agente_carga` | `embarque` | os 11 da lista "Conferência do rascunho de BL" |
| `APOLICE` | `seguradora` | `embarque` | cobertura, valor segurado, vigência |
| `LPCO` | `orgao_publico` | `embarque` | número, órgão, validade, deferimento antes do embarque |
| `LI` | `orgao_publico` | nulo | número, validade |
| `BL` | `armador` | `transito` | os 11 da lista do rascunho de BL |
| `HBL` | `agente_carga` | nulo | os 11 da lista do rascunho de BL |
| `AWB` | `agente_carga` | `transito` | os da lista do rascunho de BL, sem contêiner e lacre |
| `CO` | `fornecedor` | nulo | país de origem, descrição, exportador |
| `NUMERARIO` | `despachante` | `transito` | itens previstos, valor, vencimento |
| `DUIMP` | `despachante` | `despacho` | número, itens, NCM, valor aduaneiro, tributos, canal |
| `DI` | `despachante` | nulo | número, data de registro |
| `CI_RFB` | `orgao_publico` | `despacho` | número da declaração, data do desembaraço |
| `NF_ENTRADA` | `empresa` | `liberacao` | itens, quantidades, valor, tributos iguais aos da declaração |
| `NF_TRADING` | `trading` | `liberacao` | itens, quantidades, valor, tributos |
| `CTE` | `transportadora` | nulo | remetente, destinatário, volumes, peso, valor |
| `PREST_CONTAS` | `despachante` | `encerramento` | cada despesa com comprovante, total, saldo |
| `PROCURACAO` | `empresa` | nulo | outorgado, poderes, validade |

**Detalhes que não podem faltar**
- **Etapa exigida trava.** `validar_saida_etapa` (E171) cobra todo tipo com `etapa_exigida_codigo` que se aplica ao modal e à modalidade, sem olhar mais nada, fora os seis tipos condicionais que ela trata pelo código (`MSDS`, `UN38_3`, `LPCO`, `CAMBIO`, `SWIFT` e `REL_INSPECAO`). Por isso só tem etapa o documento que o manual torna obrigatório. `LAUDO`, `HBL`, `CO` e `CTE` são documentos que nem toda carga tem: ficam sem etapa, e a `descricao_md` diz quando pedir.
- A `chave` de cada campo é o nome que `executar_conferencia_cruzada` (E179) usa: `importador`, `cnpj_importador`, `consignatario`, `embarcador`, `descricao`, `ncm`, `quantidade`, `preco_unitario`, `valor`, `moeda`, `peso_bruto`, `peso_liquido`, `volumes`, `incoterm`, `porto_embarque`, `porto_destino`, `conteiner`, `lacre`, `pais_origem`. Campo que ela não compara recebe chave nova em `snake_case`.
- A `dica` de cada campo diz o que olhar e vem do manual e do catálogo de riscos (bloco H, "Documentos", da pesquisa 06, seção 1). Exemplo: consignatário, "razão social e CNPJ iguais aos da habilitação".
- `aplica_modais`: `BL_DRAFT`, `BL` e `HBL` só `maritimo_fcl` e `maritimo_lcl`; `AWB` só `aereo`; `APOLICE`, `NUMERARIO`, `DUIMP`, `CI_RFB` e `PREST_CONTAS`, todos menos `courier` (`maritimo_fcl`, `maritimo_lcl`, `aereo`, `rodoviario`), como as marcas do manual; os demais vazios (todos).
- `aplica_modalidades`: `NF_ENTRADA` só `direta`; `NF_TRADING` só `conta_e_ordem` e `encomenda`; `CAMBIO` e `SWIFT` só `direta` e `conta_e_ordem` (na encomenda quem fecha o câmbio é a trading); os demais vazios.
- `original_fisico = true` só em `BL`.
- `DI` e `LI` são do sistema desligado em 11/12/2026: entram para guardar documento antigo, sem etapa exigida, e a `descricao_md` diz isso.
- `MSDS` e `UN38_3` só valem para produto com bateria e `LPCO` só para item com licença: escreva a condição em `descricao_md`; a cobrança por processo é decidida pelas funções de conformidade, não por esta tabela.
- Idempotência por `ON CONFLICT (codigo) DO NOTHING`.

**Pronto quando**
- [ ] `documento_tipo` tem 28 linhas, todas com `descricao_md` e `emissor` do domínio.
- [ ] `PI` tem 8 campos de conferência; `BL_DRAFT`, `BL` e `HBL` têm 11.
- [ ] Todo `etapa_exigida_codigo` preenchido é um dos 14 códigos de etapa do manual.
- [ ] Todo objeto de `campos_conferencia` tem `chave`, `rotulo` e `dica`.
- [ ] Rodar a carga duas vezes mantém a contagem.
- [ ] Processo `courier` de teste não recebe cobrança de `NUMERARIO`, `DUIMP`, `CI_RFB` nem `PREST_CONTAS`, e carga marítima sem `HBL`, `CO` e `LAUDO` não fica travada por eles.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e214` como `ok`. Consultas:
```sql
SELECT count(*) FROM documento_tipo;                                                    -- 28
SELECT codigo, jsonb_array_length(campos_conferencia) FROM documento_tipo
 WHERE codigo IN ('PI','BL_DRAFT','BL','HBL') ORDER BY codigo;                          -- 11, 11, 11, 8
```

**Não fazer**
- Não ligar documento a item da lista de verificação: isso é da E216.
- Não criar tipo fora da tabela acima sem registrar na PR.

### E215 — Carregar as categorias de custo
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E051, E060
- **Contrato:** tabela `custo_categoria`; domínios `grupo_custo` e `base_rateio` (`plano/contrato/dados_02_referencia.md`); seções 3.6 e 3.7 de `plano/contrato/motor_de_custo.md`
- **Arquivos:** `supabase/seeds/e215_custo_categoria.sql`, `supabase/tests/carga_e215.test.sql`

**O que fazer**
1. Carregue as 34 categorias da tabela abaixo, com `ordem` na sequência da tabela.
2. Ligue `tributo_id` pelo código do tributo carregado na E051, nas 12 categorias de tributo.
3. Escreva `nome` em português claro e `ajuda_md` com uma ou duas frases: o que é a despesa, quem cobra e quando.
4. Escreva o bloco de prova e o teste.

| `codigo` | `grupo` | Valor aduaneiro | Rateio | Recuperável | Tributo |
| --- | --- | --- | --- | --- | --- |
| `MERCADORIA` | `mercadoria` | sim | `valor` | não | |
| `FRETE_INT` | `frete_internacional` | sim | `peso` | não | |
| `SEGURO` | `seguro` | sim | `valor` | não | |
| `THC_ORIGEM` | `origem` | sim | `volume` | não | |
| `THC_DESTINO` | `porto_destino` | não | `volume` | não | |
| `ARMAZENAGEM` | `porto_destino` | não | `valor` | não | |
| `ESCANEAMENTO` | `porto_destino` | não | `volume` | não | |
| `LIBERACAO_BL` | `porto_destino` | não | `valor` | não | |
| `DESCONSOLIDACAO` | `porto_destino` | não | `volume` | não | |
| `DESPACHANTE` | `aduana` | não | `valor` | não | |
| `SDA` | `aduana` | não | `valor` | não | |
| `LICENCAS` | `aduana` | não | `valor` | não | |
| `II` | `tributos` | não | `valor` | não | `II` |
| `IPI` | `tributos` | não | `valor` | sim | `IPI` |
| `PIS` | `tributos` | não | `valor` | sim | `PIS_IMP` |
| `COFINS` | `tributos` | não | `valor` | sim | `COFINS_IMP` |
| `ICMS` | `tributos` | não | `valor` | sim | `ICMS` |
| `FCP` | `tributos` | não | `valor` | não | `FCP` |
| `CBS` | `tributos` | não | `valor` | sim | `CBS` |
| `IBS` | `tributos` | não | `valor` | sim | `IBS` |
| `IS` | `tributos` | não | `valor` | não | `IS` |
| `ANTIDUMPING` | `tributos` | não | `valor` | não | `ANTIDUMPING` |
| `AFRMM` | `tributos` | não | `peso` | não | `AFRMM` |
| `TUS` | `tributos` | não | `valor` | não | `TUS` |
| `TRANSPORTE_INTERNO` | `transporte_interno` | não | `volume` | não | |
| `SEGURO_TRANSPORTE_INTERNO` | `transporte_interno` | não | `valor` | não | |
| `INSPECAO` | `qualidade` | não | `valor` | não | |
| `AMOSTRA` | `qualidade` | não | `valor` | não | |
| `CAMBIO_TARIFA` | `financeiro` | não | `valor` | não | |
| `IOF` | `financeiro` | não | `valor` | não | |
| `TAXA_TRADING` | `servicos` | não | `valor` | não | |
| `DEMURRAGE` | `extras` | não | `volume` | não | |
| `DETENTION` | `extras` | não | `volume` | não | |
| `MULTAS` | `extras` | não | `valor` | não | |

**Detalhes que não podem faltar**
- Os 25 códigos do comentário da coluna `codigo` no contrato estão todos na tabela. Os outros nove vêm de: lista de despesas da seção 3.6 do motor (`ESCANEAMENTO`, `LICENCAS`, `SEGURO_TRANSPORTE_INTERNO`), códigos da tabela `tributo` (`FCP`, `CBS`, `IBS`, `IS`), domínio `tipo_cobranca_sobreestadia` (`DETENTION`) e comentário de `fechamento_processo.custos_extras_brl` (`MULTAS`).
- `compoe_valor_aduaneiro` é verdadeiro só para mercadoria, frete internacional, seguro e despesa de origem. A capatazia de destino não entra no valor aduaneiro (Decreto 11.090/2022; pesquisa 09, seção 1.1).
- A coluna `recuperavel` é o padrão do lançamento no lucro real; o que a empresa recupera de fato sai de `tributo.recuperavel_lucro_real`, de `tributo.recuperavel_presumido` e do regime da empresa (seção 3.7 do motor). Escreva isso na `ajuda_md` das categorias de tributo. O adicional da COFINS não gera crédito: diga na `ajuda_md` de `COFINS`.
- `entra_na_base_icms`: `false` nas 34 linhas. As categorias `MERCADORIA`, `FRETE_INT`, `SEGURO` e `THC_ORIGEM` já entram pelo valor aduaneiro, e os tributos já estão na fórmula (motor, seção 3): marcá-los contaria duas vezes. Quais despesas de destino e de aduana entram depende do estado: a `ajuda_md` delas termina com `A CONFERIR com o contador: se entra na base do ICMS`, e o administrador ou o financeiro liga a marca em `/config/custos`.
- `AFRMM` rateia por peso, como o frete que lhe serve de base; `TUS` por valor aduaneiro.
- Se um código de tributo não existir na tabela `tributo` da E051, pare e registre em "Achados": não crie o tributo aqui.
- Idempotência por `ON CONFLICT (codigo) DO NOTHING`.

**Pronto quando**
- [ ] `custo_categoria` tem 34 linhas, com `grupo` e `base_rateio_padrao` dos domínios.
- [ ] 12 linhas têm `tributo_id` preenchido.
- [ ] Só 4 linhas têm `compoe_valor_aduaneiro = true`.
- [ ] Toda linha tem `ajuda_md`.
- [ ] Rodar a carga duas vezes mantém a contagem.
- [ ] Nenhuma categoria tem `entra_na_base_icms = true`, e as dos grupos `porto_destino` e `aduana` trazem a nota de conferir na `ajuda_md`.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e215` como `ok`. Consulta:
```sql
SELECT count(*) AS total,
       count(tributo_id) AS com_tributo,
       count(*) FILTER (WHERE compoe_valor_aduaneiro) AS no_valor_aduaneiro
  FROM custo_categoria;   -- 34, 12, 4
```

**Não fazer**
- Não criar categoria genérica de "outros".
- Não gravar valor de despesa aqui: os valores padrão do simulador vêm de `tarifa_local` (E210) e de `parceiro_tabela_preco` (E491).

### E216 — Carregar as etapas do Kanban, os marcos e a lista de verificação de cada etapa
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E031, E109, E110, E111, E170, E171, E184, E214
- **Contrato:** tabelas `kanban_etapa`, `kanban_etapa_item_modelo`, `marco_tipo`; domínios `macrofase`, `tipo_item_checklist`, `papel_no_processo` (`plano/contrato/dados_06_processo.md`); domínio `evento_rastreio` (`plano/contrato/dados_07_logistica.md`)
- **Arquivos:** `supabase/seeds/e216_kanban_marcos_checklists.sql`, `supabase/tests/carga_e216.test.sql`

**O que fazer**
1. Leia as seções 2, 3 e 4 de `plano/05_MANUAL_DA_IMPORTACAO.md`.
2. Carregue os 30 marcos em `marco_tipo`, na ordem da seção 4, com `ordem` de 1 a 30.
3. Carregue as 14 etapas em `kanban_etapa`, com `ordem` de 10 em 10, de 10 a 140 (a folga deixa a empresa pôr etapa própria entre duas do manual), para a empresa da carga, com `sistema = true`.
4. Carregue os 80 itens da seção 2 em `kanban_etapa_item_modelo`: `titulo` é o texto do item sem `[obrigatório]` e sem as marcas entre chaves; `obrigatorio` é verdadeiro nos 62 itens marcados `[obrigatório]`; `ordem` é a posição do item na etapa.
5. Preencha `codigo`, `tipo`, `documento_tipo_id`, `campo_referencia`, `aplica_modais`, `aplica_modalidades`, `condicao` e `papel_responsavel` pela tabela do fim de "Detalhes".
6. Escreva `orientacao_md` de cada etapa com "Quem faz", "Riscos típicos" e o que muda por modalidade e por modal (seção 3).
7. Escreva o bloco de prova e o teste.

**Detalhes que não podem faltar**
- Etapas (código, nome, macrofase, `sla_dias`, marco de saída): `planejamento`, Planejamento, `planejar`, 7, `planejamento_aprovado`; `cotacao`, Cotação, `comprar`, 14, `fornecedor_escolhido`; `pedido`, Pedido e proforma, `comprar`, 5, `pedido_confirmado`; `sinal`, Sinal, `comprar`, 3, `sinal_pago`; `producao`, Produção, `produzir`, nulo, `producao_concluida`; `inspecao`, Inspeção, `produzir`, 5, `inspecao_aprovada`; `embarque`, Reserva e embarque, `embarcar`, 10, `embarcado`; `transito`, Em trânsito, `transitar`, nulo, `chegada`; `chegada`, Chegada, `nacionalizar`, 3, `presenca_de_carga`; `despacho`, Despacho aduaneiro, `nacionalizar`, 5, `desembaracado`; `liberacao`, Liberação e retirada, `entregar`, 3, `retirada`; `transporte`, Transporte interno, `entregar`, 3, `entregue`; `recebimento`, Recebimento, `entregar`, 2, `conferido`; `encerramento`, Encerramento, `encerrar`, 15, `encerrado`.
- `producao` e `transito` têm `sla_origem = 'marco_saida'`, com `sla_dias` e `sla_critico_dias` nulos; as outras, `fixo`. A linha "Não se aplica ao modal: courier" do manual (`inspecao`, `embarque`, `chegada`, `liberacao` e `transporte`) vira `aplica_modais = {maritimo_fcl,maritimo_lcl,aereo,rodoviario}` na etapa; nas outras nove, vazio.
- `sla_critico_dias` é o dobro de `sla_dias` (regra do manual: passou do dobro, fica vermelho). `terminal = true` só em `encerramento`. `cor`, `limite_wip`, `marco_entrada_codigo` e `artigo_id` ficam nulos (o artigo é ligado na E218).
- Marcos, `etapa_codigo`: `planejamento_aprovado` em `planejamento`; `fornecedor_escolhido` e `amostra_aprovada` em `cotacao`; `pedido_confirmado` em `pedido`; `sinal_pago` em `sinal`; `producao_iniciada`, `amostra_pre_producao_aprovada` e `producao_concluida` em `producao`; `inspecao_aprovada` em `inspecao`; `reserva_confirmada`, `carga_entregue_no_porto` e `embarcado` em `embarque`; `bl_emitido`, `saldo_pago`, `documentos_originais_recebidos`, `transbordo` e `chegada` em `transito`; `atracado`, `descarregado` e `presenca_de_carga` em `chegada`; `declaracao_registrada`, `canal_definido`, `desembaracado` e `icms_recolhido` em `despacho`; `carga_liberada_pelo_armador` e `retirada` em `liberacao`; `entregue` e `vazio_devolvido` em `transporte`; `conferido` em `recebimento`; `encerrado` em `encerramento`.
- Marcos que vêm do rastreio (`vem_do_rastreio = true`, com `evento_rastreio_codigo`): `embarcado` → `embarcado`; `transbordo` → `chegada_transbordo`; `chegada` → `chegada_destino`; `atracado` → `atracado`; `descarregado` → `descarregado`; `presenca_de_carga` → `presenca_de_carga`; `carga_liberada_pelo_armador` → `liberado_pelo_armador`; `retirada` → `saida_do_terminal`; `entregue` → `entregue`; `vazio_devolvido` → `vazio_devolvido`. Os outros 20 ficam falsos.
- Marcos com `obrigatorio = false`: `transbordo` e `producao_iniciada`. `aplica_modais`: `transbordo`, `atracado` e `carga_liberada_pelo_armador` só marítimos; `vazio_devolvido` só `maritimo_fcl`. `nome_en` usa o termo da seção A de `pesquisa/04_plataformas_globais.md` quando houver (por exemplo, `Loaded on Vessel`, `Discharged`, `Empty Returned`); senão, tradução direta.
- Marcas do manual: `maritimo` vira `{maritimo_fcl,maritimo_lcl}`; `conteiner_cheio`, `{maritimo_fcl}`; `nao_courier`, `{maritimo_fcl,maritimo_lcl,aereo,rodoviario}`; `courier`, `{courier}`; todas em `aplica_modais`. `declaracao_propria` vira `aplica_modalidades = {direta}` e `encomenda`, `{encomenda}`. As demais são valores de `condicao`.
- **Item de verificação entra como `manual`.** A E110 recusa `tipo = 'verificacao'` sem `verificacao_modelo_id`, e os modelos só chegam na E219. Os quatro itens marcados `verificacao` na tabela são gravados aqui com `tipo = 'manual'`; a E219 troca o tipo e liga o modelo da coluna "Apoio".
- `encerramento_processo_fechado` é o único `automatico`: quem o marca é `fechar_processo` (E184), que o procura por esse código.
- Coluna "Apoio": código do documento em `documento`; `tabela.coluna` em `campo_preenchido`, sempre entre as tabelas que `marcar_checklist_item` (E170) sabe ler.
- `transito_bl_recebido` é `manual`, porque no aéreo o documento é o `AWB`: o próprio documento já é cobrado por `documento_tipo.etapa_exigida_codigo` (E214). `liberacao_nota_de_entrada` também, porque a nota pode ser a da trading.
- `risco_catalogo_id` e `verificacao_modelo_id` ficam nulos aqui; são ligados na E217 e na E219. Idempotência: `ON CONFLICT (codigo) DO NOTHING` nos marcos, `(tenant_id, codigo)` nas etapas e `(etapa_id, codigo)` nos itens.
- Tabela dos itens:

| Etapa | Ordem | `codigo` | Começo do item no manual | Obrig. | `tipo` | Apoio | Só vale para | Papel |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| planejamento | 1 | `planejamento_ncm_definido` | Produto com NCM definido e… | sim | `manual` |  |  | `comprador` |
|  | 2 | `planejamento_conformidade_rodada` | Verificação de conformidade rodada: licenças… | sim | `manual` |  |  | `comprador` |
|  | 3 | `planejamento_simulacao_aprovada` | Simulação de custo aprovada, com… | sim | `aprovacao` |  |  | `financeiro` |
|  | 4 | `planejamento_modalidade_escolhida` | Modalidade escolhida e, se houver… | sim | `manual` |  |  | `comprador` |
|  | 5 | `planejamento_radar_suficiente` | Saldo do Radar suficiente para… | sim | `manual` |  |  | `financeiro` |
|  | 6 | `planejamento_data_limite_calculada` | Data de necessidade informada e… | não | `manual` |  |  | `comprador` |
|  | 7 | `planejamento_riscos_revisados` | Riscos do processo revisados… | não | `manual` |  |  | `comprador` |
| cotacao | 1 | `cotacao_tres_fornecedores` | Pedido de cotação enviado a… | sim | `manual` |  | condição: `primeira_compra` | `comprador` |
|  | 2 | `cotacao_diligencia_aprovada` | Diligência do fornecedor escolhido aprovada… | sim | `verificacao` | `DILIGENCIA_FORNECEDOR` | condição: `primeira_compra` | `comprador` |
|  | 3 | `cotacao_classe_registrada` | Classe do fornecedor registrada com… | sim | `manual` |  | condição: `primeira_compra` | `comprador` |
|  | 4 | `cotacao_amostra_aprovada` | Amostra aprovada e guardada como… | sim | `manual` |  | condição: `primeira_compra` | `comprador` |
|  | 5 | `cotacao_cotacao_escolhida` | Cotação vencedora escolhida pelo custo… | sim | `manual` |  |  | `comprador` |
|  | 6 | `cotacao_recompra_conferida` | Recompra: fornecedor homologado, amostra de… | sim | `manual` |  | condição: `recompra` | `comprador` |
|  | 7 | `cotacao_frete_cotado` | Cotações de frete pedidas a… | não | `manual` |  |  | `comprador` |
| pedido | 1 | `pedido_pedido_enviado` | Pedido de compra enviado com… | sim | `documento` | `PO` |  | `comprador` |
|  | 2 | `pedido_proforma_conferida` | Proforma recebida e conferida contra… | sim | `verificacao` | `CONFERENCIA_PROFORMA` |  | `comprador` |
|  | 3 | `pedido_contrato_carimbado` | Contrato ou pedido com carimbo… | sim | `documento` | `CONTRATO` |  | `comprador` |
|  | 4 | `pedido_conta_verificada` | Dados bancários do fornecedor verificados… | sim | `manual` |  |  | `financeiro` |
|  | 5 | `pedido_arte_rotulo_aprovada` | Arte do rótulo e da… | sim | `manual` |  |  | `comprador` |
|  | 6 | `pedido_bateria_documentos` | Bateria: relatório UN 38.3 e… | sim | `documento` | `UN38_3` | condição: `tem_bateria` | `comprador` |
|  | 7 | `pedido_incoterm_fob` | Incoterm recomendado para começar: FOB… | não | `manual` |  |  | `comprador` |
|  | 8 | `pedido_catalogo_iniciado` | Cadastro do produto no Catálogo… | não | `manual` |  |  | `despachante` |
| sinal | 1 | `sinal_sinal_liberado` | Pagamento do sinal liberado no… | sim | `pagamento` |  | condição: `tem_sinal` | `financeiro` |
|  | 2 | `sinal_cambio_fechado` | Câmbio fechado e comprovante da… | sim | `documento` | `SWIFT` | condição: `tem_sinal_com_cambio` | `financeiro` |
|  | 3 | `sinal_recebimento_confirmado` | Confirmação de recebimento pelo fornecedor… | sim | `manual` |  | condição: `tem_sinal` | `financeiro` |
|  | 4 | `sinal_adiantamento_encomenda` | Encomenda: adiantamento à trading dentro… | sim | `manual` |  | modalidades: `encomenda` | `financeiro` |
|  | 5 | `sinal_cambio_cotado` | Cotação de câmbio em pelo… | não | `manual` |  |  | `financeiro` |
| producao | 1 | `producao_pre_producao_aprovada` | Amostra de pré-produção aprovada antes… | sim | `manual` |  | condição: `primeira_compra_ou_personalizado` | `comprador` |
|  | 2 | `producao_carga_pronta_confirmada` | Data de carga pronta confirmada… | sim | `campo_preenchido` | `pedido_exterior.data_carga_pronta_atual` |  | `comprador` |
|  | 3 | `producao_acompanhamento_semanal` | Acompanhamento semanal com foto: matéria-prima… | não | `manual` |  |  | `comprador` |
|  | 4 | `producao_inspecao_durante` | Inspeção durante a produção no… | não | `manual` |  |  | `comprador` |
|  | 5 | `producao_pre_embarque_agendada` | Inspeção pré-embarque agendada para quando… | não | `manual` |  |  | `comprador` |
|  | 6 | `producao_reserva_pedida` | Reserva de frete pedida duas… | não | `manual` |  |  | `comprador` |
| inspecao | 1 | `inspecao_inspecao_realizada` | Inspeção pré-embarque realizada por terceiro… | sim | `manual` |  | condição: `exige_inspecao` | `comprador` |
|  | 2 | `inspecao_relatorio_decidido` | Relatório recebido e decisão registrada… | sim | `documento` | `REL_INSPECAO` | condição: `exige_inspecao` | `comprador` |
|  | 3 | `inspecao_reprovacao_tratada` | Reprovação tratada: retrabalho e nova… | sim | `manual` |  | condição: `inspecao_reprovada` | `comprador` |
|  | 4 | `inspecao_quantidade_e_rotulo` | Conferência de quantidade, embalagem, marcação… | não | `manual` |  |  | `comprador` |
| embarque | 1 | `embarque_reserva_confirmada` | Reserva confirmada, com navio, data… | sim | `campo_preenchido` | `embarque.numero_reserva` | modais: todos menos courier | `agente_carga` |
|  | 2 | `embarque_seguro_contratado` | Seguro internacional contratado antes do… | sim | `documento` | `APOLICE` | modais: todos menos courier | `comprador` |
|  | 3 | `embarque_rascunhos_conferidos` | Rascunhos de invoice, packing list… | sim | `verificacao` | `CONFERENCIA_INVOICE_PACKING` |  | `comprador` |
|  | 4 | `embarque_bl_rascunho_aprovado` | Rascunho do BL aprovado por… | sim | `campo_preenchido` | `embarque.bl_rascunho_aprovado` | modais: marítimos | `comprador` |
|  | 5 | `embarque_licenca_deferida` | Licença deferida, se o item… | sim | `documento` | `LPCO` | condição: `exige_licenca_antes_do_embarque` | `despachante` |
|  | 6 | `embarque_saldo_antes_do_embarque` | Saldo pago antes do embarque… | sim | `pagamento` |  | condição: `saldo_antes_do_embarque` | `financeiro` |
|  | 7 | `embarque_madeira_ippc` | Embalagem de madeira com marca… | sim | `manual` |  | modais: todos menos courier | `comprador` |
|  | 8 | `embarque_free_time_negociado` | Free time negociado e registrado… | não | `manual` |  |  | `comprador` |
| transito | 1 | `transito_bl_recebido` | BL emitido e cópia recebida… | sim | `manual` |  | modais: todos menos courier | `agente_carga` |
|  | 2 | `transito_saldo_contra_bl` | Saldo pago contra cópia do… | sim | `pagamento` |  | condição: `saldo_contra_bl` | `financeiro` |
|  | 3 | `transito_bl_original_liberado` | BL original recebido ou liberação… | sim | `campo_preenchido` | `embarque.bl_liberado` | modais: marítimos | `agente_carga` |
|  | 4 | `transito_documentos_ao_despachante` | Documentos enviados ao despachante: invoice… | sim | `manual` |  | modais: todos menos courier | `comprador` |
|  | 5 | `transito_numerario_aprovado` | Numerário estimado e aprovado… | sim | `aprovacao` |  | modais: todos menos courier | `financeiro` |
|  | 6 | `transito_rastreio_ativo` | Rastreio ativo; mudança de previsão… | não | `manual` |  |  | `comprador` |
|  | 7 | `transito_rascunho_declaracao` | Rascunho da declaração conferido contra… | sim | `manual` |  | modalidades: `direta`; modais: todos menos courier | `despachante` |
| chegada | 1 | `chegada_descarga_registrada` | Atracação e descarga registradas; início… | sim | `campo_preenchido` | `embarque.data_descarga` | modais: todos menos courier | `agente_carga` |
|  | 2 | `chegada_afrmm_pago` | AFRMM pago e conhecimento eletrônico… | sim | `campo_preenchido` | `embarque.afrmm_pago` | modais: marítimos | `despachante` |
|  | 3 | `chegada_presenca_de_carga` | Presença de carga informada pelo… | sim | `campo_preenchido` | `embarque.data_presenca_carga` | modais: todos menos courier | `despachante` |
|  | 4 | `chegada_taxas_conferidas` | Taxas do agente no destino… | não | `manual` |  |  | `agente_carga` |
| despacho | 1 | `despacho_declaracao_registrada` | Declaração registrada (DUIMP) e número… | sim | `campo_preenchido` | `processo_importacao.numero_declaracao` | modais: todos menos courier | `despachante` |
|  | 2 | `despacho_tributos_recolhidos` | Tributos recolhidos; comprovantes anexados… | sim | `manual` |  | modais: todos menos courier | `despachante` |
|  | 3 | `despacho_canal_informado` | Canal informado; exigências respondidas no… | sim | `campo_preenchido` | `processo_importacao.canal` | modais: todos menos courier | `despachante` |
|  | 4 | `despacho_icms_resolvido` | ICMS recolhido ou exonerado, conforme… | sim | `campo_preenchido` | `declaracao_importacao.icms_forma` | modais: todos menos courier | `despachante` |
|  | 5 | `despacho_desembaraco_registrado` | Desembaraço registrado, com o comprovante… | sim | `documento` | `CI_RFB` | modais: todos menos courier | `despachante` |
|  | 6 | `despacho_tributos_courier` | Tributos da remessa expressa pagos… | sim | `manual` |  | modais: `courier` | `financeiro` |
|  | 7 | `despacho_tributos_comparados` | Tributos recolhidos comparados com a… | não | `manual` |  |  | `financeiro` |
| liberacao | 1 | `liberacao_armazenagem_paga` | Armazenagem e taxas do terminal… | sim | `manual` |  | modais: todos menos courier | `despachante` |
|  | 2 | `liberacao_liberada_pelo_armador` | Carga liberada pelo armador… | sim | `manual` |  | modais: marítimos | `despachante` |
|  | 3 | `liberacao_nota_de_entrada` | Nota fiscal de entrada emitida… | sim | `manual` |  |  | `despachante` |
|  | 4 | `liberacao_transporte_contratado` | Transporte contratado, com seguro… | sim | `manual` |  | modais: todos menos courier | `transportadora` |
| transporte | 1 | `transporte_entrega_confirmada` | Coleta realizada e entrega confirmada… | sim | `campo_preenchido` | `transporte_interno.entrega_realizada` |  | `transportadora` |
|  | 2 | `transporte_vazio_devolvido` | Contêiner vazio devolvido dentro do… | sim | `campo_preenchido` | `conteiner.data_devolucao_vazio` | modais: `maritimo_fcl` | `transportadora` |
| recebimento | 1 | `recebimento_lacre_conferido` | Lacre conferido… | sim | `manual` |  | modais: `maritimo_fcl` | `responsavel` |
|  | 2 | `recebimento_itens_contados` | Itens contados contra o packing… | sim | `verificacao` | `RECEBIMENTO` |  | `responsavel` |
|  | 3 | `recebimento_avarias_registradas` | Avarias e faltas fotografadas e… | sim | `manual` |  |  | `responsavel` |
|  | 4 | `recebimento_entrada_no_estoque` | Entrada no estoque feita… | sim | `campo_preenchido` | `recebimento.entrada_estoque_em` |  | `responsavel` |
|  | 5 | `recebimento_reclamacao_aberta` | Reclamação ao fornecedor aberta, se… | não | `manual` |  |  | `comprador` |
| encerramento | 1 | `encerramento_prestacao_conferida` | Prestação de contas do despachante… | sim | `documento` | `PREST_CONTAS` | modais: todos menos courier | `financeiro` |
|  | 2 | `encerramento_custos_lancados` | Todos os custos realizados lançados… | sim | `manual` |  |  | `financeiro` |
|  | 3 | `encerramento_processo_fechado` | Processo fechado: custo por unidade… | sim | `automatico` |  |  | `financeiro` |
|  | 4 | `encerramento_avaliacoes_feitas` | Fornecedor e parceiros avaliados… | sim | `manual` |  |  | `comprador` |
|  | 5 | `encerramento_licoes_registradas` | Lições aprendidas registradas; o que… | não | `manual` |  |  | `comprador` |
|  | 6 | `encerramento_dossie_arquivado` | Dossiê do processo arquivado… | não | `manual` |  |  | `comprador` |

**Pronto quando**
- [ ] `kanban_etapa` tem 14 linhas ativas, com `ordem` de 10 a 140, de 10 em 10, e uma só com `terminal = true`.
- [ ] `kanban_etapa_item_modelo` tem 80 linhas, 62 obrigatórias, na distribuição 7, 7, 8, 5, 6, 4, 8, 7, 4, 7, 4, 2, 5 e 6.
- [ ] `marco_tipo` tem 30 linhas, 10 com `vem_do_rastreio = true`.
- [ ] Todo `marco_saida_codigo` de etapa existe em `marco_tipo` e todo `campo_referencia` aponta para tabela e coluna do contrato.
- [ ] `instanciar_checklist_etapa` em um processo marítimo de teste copia os itens da etapa `planejamento` (7 itens); em `courier`, a lista de `transito` recebe só o rastreio ativo e, conforme a condição, o saldo.
- [ ] Rodar a carga duas vezes mantém as três contagens.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e216` e os testes da E207 como `ok`. Consulta:
```sql
SELECT (SELECT count(*) FROM kanban_etapa WHERE ativo)                         AS etapas,       -- 14
       (SELECT count(*) FROM kanban_etapa_item_modelo)                         AS itens,        -- 80
       (SELECT count(*) FROM kanban_etapa_item_modelo WHERE obrigatorio)       AS obrigatorios, -- 62
       (SELECT count(*) FROM marco_tipo)                                       AS marcos,       -- 30
       (SELECT count(*) FROM marco_tipo WHERE vem_do_rastreio)                 AS do_rastreio;  -- 10
```

**Não fazer**
- Não criar item que o manual não traz, nem item próprio para aéreo.
- Não criar regra de tarefa nem quadro do kit: é da E294.
- Não alterar `validar_saida_etapa` para aceitar um tipo novo.

### E217 — Carregar a biblioteca de riscos e as regras de alerta
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E031, E159, E163, E167, E178, E179, E181, E182, E185, E191, E216
- **Contrato:** tabelas `risco_catalogo` e `regra_alerta`; domínios `categoria_risco` e `tipo_regra_alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`); domínio `severidade` (`plano/contrato/dados_06_processo.md`)
- **Arquivos:** `supabase/seeds/e217_riscos_regras_alerta.sql`, `supabase/tests/carga_e217.test.sql`

**O que fazer**
1. Carregue as 49 regras da seção 5 de `plano/05_MANUAL_DA_IMPORTACAO.md` em `regra_alerta`, para a empresa da carga, com a tabela abaixo. `nome` é um título curto em português; `descricao_md` junta as colunas "Dispara quando" e "Padrão" do manual.
2. Carregue os 77 riscos da tabela da seção 1 de `pesquisa/06_riscos_conformidade_glossario.md` em `risco_catalogo`, com `codigo` de `RSC-001` a `RSC-077` na ordem da tabela.
3. Copie as colunas da pesquisa: "Risco" → `titulo`; "Como acontece" → `como_acontece_md`; "Sinal de alerta" → `sinal_de_alerta_md`; "Como mitigar" → `mitigacao_md`; "Dado ou controle no sistema" → `controle_no_sistema_md`. O endereço que aparecer na linha vai em `fonte_url`.
4. Ligue `risco_catalogo.regra_alerta_id` nos pares da lista abaixo.
5. Atualize `kanban_etapa_item_modelo.risco_catalogo_id` nos itens da lista abaixo.
6. Escreva `orientacao_md` de cada regra: o que fazer ao receber o alerta, em duas ou três frases tiradas do manual.
7. Escreva o bloco de prova e o teste.

| `codigo` | `tipo` | `gatilho` | `parametros` | `severidade` |
| --- | --- | --- | --- | --- |
| `PARADO_NA_ETAPA` | `permanencia_em_etapa` | agendado | `{"multiplos_do_prazo":[1,2],"severidade_no_ultimo":"alta"}` | `media` |
| `DATA_LIMITE_PEDIDO` | `prazo` | agendado | `{"dias_antes":[7,2]}` | `media` |
| `PRODUCAO_ATRASADA` | `mudanca_de_data` | evento | `{}` | `alta` |
| `FERIADO_CHINA` | `prazo` | agendado | `{"dias_antes":[45]}` | `media` |
| `INSPECAO_REPROVADA` | `conformidade` | evento | `{}` | `critica` |
| `DOC_OBRIGATORIO_FALTANDO` | `documento_faltando` | agendado | `{"dias":[3]}` | `alta` |
| `CORTE_DOCUMENTOS` | `prazo` | agendado | `{"dias_antes":[3,1]}` | `alta` |
| `ETA_MUDOU` | `mudanca_de_data` | evento | `{}` | `media` |
| `CARGA_ROLADA` | `evento_rastreio` | evento | `{}` | `alta` |
| `SALDO_SEM_CONDICAO` | `seguranca` | evento | `{}` | `critica` |
| `DADO_BANCARIO_ALTERADO` | `seguranca` | evento | `{}` | `critica` |
| `PAGAMENTO_VENCENDO` | `vencimento` | agendado | `{"dias_antes":[5,1]}` | `alta` |
| `ORIGINAL_NAO_RECEBIDO` | `documento_faltando` | agendado | `{"dias_antes":[7]}` | `alta` |
| `NUMERARIO_NAO_APROVADO` | `prazo` | agendado | `{"dias_antes":[5]}` | `alta` |
| `NUMERARIO_ACIMA_DO_PREVISTO` | `custo` | evento | `{"limite_pct":10}` | `media` |
| `FREE_TIME_VENCENDO` | `prazo` | agendado | `{"dias_antes":[7,3,1],"severidade_no_ultimo":"critica"}` | `alta` |
| `FREE_TIME_VENCIDO` | `prazo` | agendado | `{"repetir":"diario"}` | `critica` |
| `CARGA_SEM_DECLARACAO` | `prazo` | agendado | `{"dias":[6]}` | `alta` |
| `DECLARACAO_SEM_DESEMBARACO` | `prazo` | agendado | `{"dias":[11]}` | `alta` |
| `DESEMBARACO_SEM_RETIRADA` | `prazo` | agendado | `{"dias":[6]}` | `alta` |
| `RISCO_ABANDONO` | `prazo` | agendado | `{"dias":[60,75]}` | `critica` |
| `EXIGENCIA_VENCENDO` | `vencimento` | agendado | `{"dias_antes":[2]}` | `critica` |
| `LICENCA_VENCENDO` | `vencimento` | agendado | `{"dias_antes":[30,15,7]}` | `alta` |
| `HABILITACAO_VENCENDO` | `vencimento` | agendado | `{"dias_antes":[60,30]}` | `alta` |
| `RADAR_PERTO_DO_LIMITE` | `limite` | agendado | `{"limite_pct":80}` | `alta` |
| `CUSTO_ACIMA_DO_PREVISTO` | `custo` | agendado | `{"limite_pct":10}` | `media` |
| `DESPESA_ACIMA_DA_TABELA` | `custo` | evento | `{}` | `media` |
| `DIVERGENCIA_DOCUMENTAL` | `divergencia` | evento | `{}` | `alta` |
| `ANTIDUMPING_NO_ITEM` | `conformidade` | evento | `{}` | `alta` |
| `FORNECEDOR_EM_SANCAO` | `seguranca` | evento | `{}` | `critica` |
| `FORNECEDOR_NOVO_DETECTADO` | `inteligencia` | evento | `{}` | `informativa` |
| `PARAMETRO_FISCAL_SEM_CONFERENCIA` | `vencimento` | agendado | `{"dias":[90]}` | `baixa` |
| `FONTE_FALHANDO` | `limite` | agendado | `{"execucoes":3}` | `media` |
| `FONTE_PERTO_DO_TETO` | `limite` | agendado | `{"limite_pct":80}` | `media` |
| `CARGA_PRONTA_VENCIDA` | `prazo` | agendado | `{"dias":[1,5]}` | `alta` |
| `PRODUCAO_SEM_NOTICIA` | `prazo` | agendado | `{"dias":[10]}` | `media` |
| `COTACAO_VENCENDO` | `vencimento` | agendado | `{"dias_antes":[5,1]}` | `media` |
| `LICENCA_PENDENTE` | `prazo` | agendado | `{"dias_antes":[21,7]}` | `alta` |
| `EMBARCOU_COM_PENDENCIA` | `conformidade` | evento | `{}` | `critica` |
| `CATALOGO_PENDENTE` | `conformidade` | agendado | `{"dias_antes":[15,7]}` | `alta` |
| `ARMAZENAGEM_MUDA_DE_PERIODO` | `prazo` | agendado | `{"dias_antes":[2]}` | `alta` |
| `CAMBIO_ACIMA_DO_ORCADO` | `custo` | agendado | `{"limite_pct":5}` | `media` |
| `ANTECIPADO_SEM_EMBARQUE` | `prazo` | agendado | `{"dias":[300,340]}` | `critica` |
| `ADIANTAMENTO_NA_ENCOMENDA` | `conformidade` | evento | `{}` | `alta` |
| `PRAZO_DE_RECLAMACAO_VENCENDO` | `prazo` | agendado | `{"dias_antes":[5]}` | `alta` |
| `PRECO_ABAIXO_DA_REFERENCIA` | `custo` | agendado | `{"limite_pct":40}` | `media` |
| `PRODUTO_COM_FORNECEDOR_UNICO` | `inteligencia` | agendado | `{}` | `informativa` |
| `RADAR_SEM_OPERACAO` | `prazo` | agendado | `{"dias_antes":[60,30]}` | `alta` |
| `CANAL_NAO_VERDE` | `conformidade` | evento | `{}` | `alta` |

**Detalhes que não podem faltar**
- São 34 agendadas e 15 de evento. As chaves de `parametros` são só as da E163; listas (`dias_antes`, `dias`, `multiplos_do_prazo`) são sempre listas, mesmo com um valor. `ETA_MUDOU` lê a tolerância de `configuracao_sistema`, chave `tolerancia_eta_dias`.
- `evento_origem` das 15 (a função acha a regra pelo `codigo`; esta coluna só descreve de onde o fato vem): `PRODUCAO_ATRASADA` `producao_acompanhamento.data_adiada`; `INSPECAO_REPROVADA` `inspecao.reprovada`; `ETA_MUDOU` `rastreio.eta_alterada`; `CARGA_ROLADA` `rastreio.rolagem`; `SALDO_SEM_CONDICAO` `pagamento_exterior.saldo_sem_condicao`; `DADO_BANCARIO_ALTERADO` `fornecedor_dado_bancario.alterado`; `NUMERARIO_ACIMA_DO_PREVISTO` `numerario.acima_do_previsto`; `DESPESA_ACIMA_DA_TABELA` `despesa_parceiro.acima_da_tabela`; `DIVERGENCIA_DOCUMENTAL` `conferencia_cruzada.divergencia`; `ANTIDUMPING_NO_ITEM` `processo_item.antidumping`; `FORNECEDOR_EM_SANCAO` `fornecedor_exterior.sancao`; `FORNECEDOR_NOVO_DETECTADO` `monitoramento.fornecedor_novo`; `EMBARCOU_COM_PENDENCIA` `processo_importacao.embarcou_com_pendencia`; `ADIANTAMENTO_NA_ENCOMENDA` `numerario.adiantamento_encomenda`; `CANAL_NAO_VERDE` `declaracao_importacao.canal`.
- `canais`: severidade `critica` → `{sistema,email,whatsapp}`; `alta` → `{sistema,email}`; as demais → `{sistema}`. `cria_tarefa = true` nas regras `alta` e `critica`. `avisa_externos = false` em todas.
- `cria_ocorrencia = true` em `PRODUCAO_ATRASADA`, `INSPECAO_REPROVADA`, `CARGA_ROLADA`, `DADO_BANCARIO_ALTERADO`, `FREE_TIME_VENCIDO`, `DIVERGENCIA_DOCUMENTAL` e `CANAL_NAO_VERDE`.
- `papeis_destino` (valor de `papel_no_processo` ou, com `papel:`, de `app_role`): regras de processo, `{responsavel}`; de pagamento, câmbio, numerário e despesa, mais `ADIANTAMENTO_NA_ENCOMENDA`, `CAMBIO_ACIMA_DO_ORCADO` e `ANTECIPADO_SEM_EMBARQUE`, `{responsavel,financeiro}`; `PARAMETRO_FISCAL_SEM_CONFERENCIA`, `FONTE_FALHANDO` e `FONTE_PERTO_DO_TETO`, `{papel:admin}`; `DADO_BANCARIO_ALTERADO`, `{papel:finance,papel:diretor}`; `FORNECEDOR_EM_SANCAO`, `{papel:coordinator,papel:finance}`; `HABILITACAO_VENCENDO`, `RADAR_PERTO_DO_LIMITE` e `RADAR_SEM_OPERACAO`, `{papel:coordinator,papel:admin}`; `FORNECEDOR_NOVO_DETECTADO` e `PRODUTO_COM_FORNECEDOR_UNICO`, `{papel:buyer}`.
- Riscos, `categoria` pelo bloco da pesquisa: A `fornecedor`; B `contrato`; C `pagamento_cambio`; D `producao`; E `qualidade`; F `embalagem_rotulagem`; G `embarque_frete`; H `documentos`; I `licencas`; J `despacho_aduaneiro`; K `tributos_fiscal`; L `logistica_interna`; M `pos_venda`; N `propriedade_intelectual`; O `reputacao`.
- Riscos, `etapa_codigo` pelo bloco: A, N e O `cotacao`; B e F `pedido`; C `sinal`; D `producao`; E `inspecao`; G e H `embarque`; I e K `planejamento`; J `despacho`; M `encerramento`. No bloco L: "Armazenagem cara" `liberacao`; "Falta ou avaria" `recebimento`; "Roubo no trajeto" `transporte`; "Estoque parado" `planejamento`.
- `probabilidade_padrao` e `impacto_padrao`: a pesquisa não traz. Padrão 3 e 3. Impacto 5 em: Empresa de fachada, Troca de conta por e-mail, Sinal perdido, Embarque sem licença, Eletrônico sem Anatel, Brinquedo ou artigo escolar sem Inmetro, Subfaturamento, Abandono, Ocultação do comprador, Antidumping ignorado, Recall, Cópia de marca ou design. Probabilidade 4 em: Trading que se passa por fábrica, Atraso de produção, Feriados, Rolagem de carga, Canal vermelho ou cinza, Variação cambial. São valores iniciais, editáveis na tela `/conhecimento/riscos`.
- `aplica_quando` usa só as chaves que `sugerir_riscos_processo` (E181) lê; chave desconhecida faz o risco nunca se aplicar. Riscos com condição: bloco A e "Sinal perdido", `{"primeira_compra":true}`; "Trabalho irregular", `{"sem_auditoria":true}`; "Lítio recusado" e "Eletrônico sem Anatel", `{"tem_bateria":true}`; "Rolagem de carga", `{"tem_transbordo":true}`. Os demais, `{}`. `aplica_modais`: "Demurrage e detention" e "Rolagem de carga" só marítimos; "Carga fracionada" só `maritimo_lcl`.
- Risco → regra: Troca de conta por e-mail → `DADO_BANCARIO_ALTERADO`; Sinal perdido → `SALDO_SEM_CONDICAO`; Atraso de produção → `PRODUCAO_ATRASADA`; Feriados → `FERIADO_CHINA`; Amostra perfeita, lote ruim → `INSPECAO_REPROVADA`; Rolagem de carga → `CARGA_ROLADA`; Demurrage e detention → `FREE_TIME_VENCENDO`; Documentos divergentes → `DIVERGENCIA_DOCUMENTAL`; Documento faltante → `DOC_OBRIGATORIO_FALTANDO`; BL retido → `ORIGINAL_NAO_RECEBIDO`; Abandono → `RISCO_ABANDONO`; Antidumping ignorado → `ANTIDUMPING_NO_ITEM`; Custo mal calculado → `CUSTO_ACIMA_DO_PREVISTO`; Transição tributária → `PARAMETRO_FISCAL_SEM_CONFERENCIA`; Limite de habilitação → `RADAR_PERTO_DO_LIMITE`; Armazenagem cara → `DESEMBARACO_SEM_RETIRADA`.
- Item da lista de verificação → risco: NCM e parecer → NCM errada; conformidade rodada → Embarque sem licença; simulação aprovada → Custo mal calculado; saldo do Radar → Limite de habilitação; diligência → Empresa de fachada; classe do fornecedor → Trading que se passa por fábrica; amostra de ouro → Amostra perfeita, lote ruim; pedido com especificação → Especificação vaga; carimbo → Contrato inexequível; dados bancários por outro canal → Troca de conta por e-mail; amostra de pré-produção → Erro de personalização; data de carga pronta → Atraso de produção; inspeção por terceiro → AQL não combinado; reserva confirmada → Rolagem de carga; seguro → Avaria ou extravio; rascunhos conferidos → Documentos divergentes; os dois itens de saldo pago → Sinal perdido; BL original → BL retido; início do free time e vazio devolvido → Demurrage e detention; declaração registrada → Abandono; canal informado → Canal vermelho ou cinza; armazenagem paga → Armazenagem cara; nota de entrada → Nota de entrada errada; avarias e faltas → Falta ou avaria.

**Pronto quando**
- [ ] `regra_alerta` tem 49 linhas na empresa da carga, 34 agendadas e 15 de evento com `evento_origem`, todas com `orientacao_md`.
- [ ] `risco_catalogo` tem 77 linhas, de `RSC-001` a `RSC-077`, nas 15 categorias.
- [ ] Pelo menos 16 riscos têm `regra_alerta_id` e pelo menos 24 itens de `kanban_etapa_item_modelo` têm `risco_catalogo_id`.
- [ ] Toda regra tem `tipo` e `severidade` dos domínios.
- [ ] `rotina_avaliar_alertas()` roda sem erro com as regras carregadas.
- [ ] Rodar a carga duas vezes mantém as contagens.
- [ ] Os 49 códigos são os da seção 5 do manual, e toda chave de `parametros` é uma das da E163.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e217` como `ok`. Consultas:
```sql
SELECT (SELECT count(*) FROM regra_alerta) AS regras,                            -- 49
       (SELECT count(*) FROM risco_catalogo) AS riscos,                          -- 77
       (SELECT count(DISTINCT categoria) FROM risco_catalogo) AS categorias;     -- 15
SELECT rotina_avaliar_alertas();                                                 -- sem erro
```

**Não fazer**
- Não reescrever o texto dos riscos nem juntar riscos: a contagem é 77.
- Não ligar nem desligar regra por conta própria: todas entram com `ativo = true` e o coordenador ajusta em `/config/alertas`.
- Não usar a categoria `planejamento` do domínio nesta carga: a pesquisa não tem bloco para ela.

### E218 — Carregar o glossário, os artigos do manual e as dicas contextuais
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E160, E161, E162, E167, E216
- **Contrato:** tabelas `glossario_termo`, `conhecimento_artigo`, `dica_contextual`; domínios `categoria_termo` e `categoria_artigo` (`plano/contrato/dados_10_conhecimento_riscos.md`)
- **Arquivos:** `supabase/seeds/e218_glossario_artigos_dicas.sql`, `supabase/tests/carga_e218.test.sql`

**O que fazer**
1. Carregue os artigos em `conhecimento_artigo`: 14 de etapa, 3 de decisão e 3 complementares (lista abaixo).
2. Ligue cada etapa ao seu artigo: `UPDATE kanban_etapa SET artigo_id = ... WHERE codigo = ...`, só onde `artigo_id` estiver nulo.
3. Carregue os 144 termos da seção 9 de `pesquisa/06_riscos_conformidade_glossario.md` em `glossario_termo`.
4. Carregue as dicas em `dica_contextual`: 14 de etapa e 17 de campo (lista abaixo).
5. Preencha `fontes` de cada artigo com a lista `[{"titulo","url","conferido_em"}]`.
6. Escreva o bloco de prova e o teste, com uma busca textual que ache um artigo e um termo.

**Detalhes que não podem faltar**
- Artigos de etapa: `slug = 'etapa-<codigo>'`, `categoria = 'manual_da_etapa'`, `etapa_codigo` preenchido, `ordem` de 1 a 14. O `corpo_md` traz, nesta ordem: quem faz e prazo; itens obrigatórios; demais itens; riscos típicos; o que muda por modalidade e por modal (seção 3 do manual). Fonte: seção 2 do manual.
- Artigos de decisão, `categoria = 'guia'`: `decisao-modalidade` (seção 1.1, com a tabela comparativa), `decisao-porto-e-estado` (seção 1.2), `decisao-produto-piloto` (seção 1.3).
- `decisao-modalidade` diz, sobre o Radar: o limite vale também na encomenda, em que consome o do encomendante, e conta pelo valor aduaneiro das declarações na janela de seis meses.
- Artigos complementares: `modalidade-e-modal` (seção 3, `guia`), `cambio-e-pagamento` (seção 7, `cambio`), `primeira-importacao` (os 23 passos da seção 10 da pesquisa 06, `guia`; é o que a tela `/conhecimento` mostra como trilha).
- Nenhum artigo acrescenta fato que não esteja no manual ou na pesquisa citada. Artigo com regra fiscal ou aduaneira termina com a frase do manual: antes de decidir com dinheiro, confirmar com o despachante e com o contador.
- `fontes`: o primeiro item é o arquivo do repositório (`plano/05_MANUAL_DA_IMPORTACAO.md` e a seção); os seguintes são os endereços externos que a pesquisa cita para aquele assunto, com `conferido_em` nulo quando o executor não reabrir.
- Glossário, leitura de cada linha `- **Termo (Inglês, SIGLA):** definição`: `termo` é o texto antes do parêntese; `termo_en` é o inglês dentro do parêntese; `sigla` é a sigla em maiúsculas dentro do parêntese; `definicao` é o texto depois dos dois-pontos. Linha sem parêntese em que o termo é a própria sigla (`SWIFT`, `NCM`, `DUIMP`) grava `termo` e `sigla` iguais; linha sem parêntese e sem sigla grava só `termo` e `definicao`. Texto em chinês no parêntese (`营业执照`, `公章`, `发票`) vai em `termo_zh`. Palavra do parêntese que não é inglês nem sigla (`Radar`, `Pucomex`) vai em `ver_tambem`.
- `categoria` pelo bloco: Documentos `documento`; Logística `logistica`; Aduana `aduana`; Tributos `tributos`; Câmbio e pagamento `cambio`; Qualidade e certificação `qualidade`; Negociação com China e Índia `negociacao`. Contagem por bloco: 20, 30, 36, 11, 15, 17 e 15.
- `ver_tambem` liga termos vizinhos pelo nome (`CIF` e `CFR`; `Demurrage` e `Detention`; `LPCO` e `LI`). `exemplo` fica nulo quando a pesquisa não dá.
- Dicas de etapa: `chave = 'etapa.<codigo>'`, `texto_md` com os riscos típicos da etapa, `artigo_id` do artigo da etapa.
- Dicas de campo, chave e fonte: `processo.modalidade` (manual 1.1, pontos que o sistema lembra); `processo.incoterm` (manual, etapa 3, e pesquisa 06, seção 3, "Qual escolher"); `processo.destino` (manual 1.2: o porto não define o ICMS); `processo.beneficio_fiscal` (manual 1.2: só com estabelecimento no estado; cai de 2029 a 2032); `processo.radar` (manual 1.1: limites da habilitação); `simulador.icms` (manual 1.2); `simulador.data_referencia` (motor, princípio 2); `simulador.aviso` (motor, aviso do início do contrato); `simulador.lcl_ou_fcl` (manual 1.2: 8 a 10 metros cúbicos); `produto.piloto` (manual 1.3); `produto.antidumping` (manual 1.3); `fornecedor.dado_bancario` (manual, etapa 3); `fornecedor.classe` (pesquisa 06, seção 2, "Fábrica × trading"); `pagamento.saldo` (manual 7); `pagamento.cambio` (manual 7); `embarque.free_time` (pesquisa 05, seção 2); `inspecao.aql` (manual, etapa 6, e pesquisa 06, seção 4).
- `gravidade`: `alta` em `fornecedor.dado_bancario` e `pagamento.saldo`; `media` em `produto.antidumping`, `processo.beneficio_fiscal` e `embarque.free_time`; `informativa` nas demais. Quando a dica cita um termo do glossário, preencha `glossario_termo_id`.
- Idempotência: `ON CONFLICT (slug)`, `(termo)` e `(chave)` com `DO NOTHING`. A coluna `busca` é mantida pelo gatilho das tabelas; não a preencha à mão.

**Pronto quando**
- [ ] `conhecimento_artigo` tem pelo menos 20 linhas publicadas, 14 delas com `etapa_codigo`.
- [ ] As 14 etapas de `kanban_etapa` têm `artigo_id`.
- [ ] `glossario_termo` tem 144 linhas, nas 7 categorias, com as contagens por bloco.
- [ ] `dica_contextual` tem pelo menos 31 linhas, 14 com chave `etapa.<codigo>`.
- [ ] Todo artigo tem ao menos uma fonte em `fontes`.
- [ ] Rodar a carga duas vezes mantém as contagens.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e218` como `ok`. Consultas:
```sql
SELECT (SELECT count(*) FROM conhecimento_artigo WHERE publicado) AS artigos,     -- >= 20
       (SELECT count(*) FROM kanban_etapa WHERE artigo_id IS NULL AND ativo) AS etapas_sem_artigo,  -- 0
       (SELECT count(*) FROM glossario_termo) AS termos,                          -- 144
       (SELECT count(*) FROM dica_contextual) AS dicas;                           -- >= 31
SELECT categoria, count(*) FROM glossario_termo GROUP BY 1 ORDER BY 1;            -- 36, 15, 20, 30, 15, 17, 11
```

**Não fazer**
- Não copiar para os artigos os relatórios de `pesquisa/` inteiros: o artigo é o texto do manual, com a fonte citada.
- Não traduzir os artigos para outro idioma.
- Não criar tela nem componente: o leitor de artigos e as dicas na tela são da E312 e da F26.

### E219 — Carregar os modelos de lista de verificação e os modelos de mensagem em inglês e chinês
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E031, E076, E087, E216, E217
- **Contrato:** tabelas `verificacao_modelo`, `verificacao_modelo_item`, `modelo_mensagem`; domínio `finalidade_mensagem` (`plano/contrato/dados_05_sourcing.md`)
- **Arquivos:** `supabase/seeds/e219_verificacoes_mensagens.sql`, `supabase/tests/carga_e219.test.sql`

**O que fazer**
1. Carregue os 8 modelos da seção 6 de `plano/05_MANUAL_DA_IMPORTACAO.md` em `verificacao_modelo`, para a empresa da carga.
2. Carregue os 79 itens em `verificacao_modelo_item`, um por item separado por ponto e vírgula no manual; o modelo "Primeira importação" recebe os 23 passos da seção 10 de `pesquisa/06_riscos_conformidade_glossario.md`, na ordem.
3. Escreva `ajuda_md` de cada item da diligência com o "como conferir e onde" da seção 2 da pesquisa 06.
4. Ligue `verificacao_modelo_item.risco_catalogo_id` pelo título do risco, onde a lista abaixo indicar.
5. Nos quatro itens da lista abaixo, que a E216 gravou como `manual`, grave no mesmo `UPDATE` `verificacao_modelo_id` e `tipo = 'verificacao'` (a restrição da E110 exige os dois juntos), só onde o modelo estiver nulo.
6. Carregue 24 modelos de mensagem em `modelo_mensagem`: os 12 valores do domínio `finalidade_mensagem`, cada um em inglês (`idioma = 'en'`) e em chinês simplificado (`idioma = 'zh'`).
7. Escreva o bloco de prova e o teste.

**Detalhes que não podem faltar**
- Modelos (código, finalidade, itens): `DILIGENCIA_FORNECEDOR`, `due_diligence_fornecedor`, 10; `CONFERENCIA_PROFORMA`, `conferencia_proforma`, 8; `CONFERENCIA_INVOICE_PACKING`, `conferencia_invoice_packing`, 10; `CONFERENCIA_BL`, `conferencia_bl`, 11; `PRE_EMBARQUE`, `pre_embarque`, 6; `PRIMEIRA_IMPORTACAO`, `primeira_importacao`, 23; `RECEBIMENTO`, `recebimento`, 5; `ENCERRAMENTO`, `encerramento`, 6.
- `critico = true` na diligência em: registro e código empresarial conferidos; nome fora das listas de sanções; conta bancária em nome da mesma empresa. No pré-embarque: inspeção aprovada; licença deferida. `exige_evidencia = true` nos itens críticos e em "auditoria por terceiro" e "certificados conferidos no emissor". `peso = 1` nos demais; `pontuacao_minima` fica nula.
- Item → risco: registro conferido → Empresa de fachada; escopo com fabricação e endereço de fábrica → Trading que se passa por fábrica; certificados conferidos no emissor → Certificado falso ou vencido; conta bancária em nome da mesma empresa → Conta de pessoa física ou offshore; dados bancários da proforma → Troca de conta por e-mail; itens das conferências de invoice e de BL → Documentos divergentes.
- Lista de verificação da etapa → modelo: `cotacao_diligencia_aprovada` → `DILIGENCIA_FORNECEDOR`; `pedido_proforma_conferida` → `CONFERENCIA_PROFORMA`; `embarque_rascunhos_conferidos` → `CONFERENCIA_INVOICE_PACKING`; `recebimento_itens_contados` → `RECEBIMENTO`.
- Mensagens: `codigo = '<FINALIDADE>_<IDIOMA>'` em maiúsculas (exemplo, `PEDIDO_COTACAO_EN`); `corpo` usa `{{variavel}}`; `variaveis` lista os nomes usados. O par em inglês e em chinês de uma finalidade usa as mesmas variáveis.
- Conteúdo obrigatório por finalidade: `primeiro_contato` (apresenta a empresa; pergunta se fabrica, linha de produtos, auditoria e pedido mínimo; não informa preço-alvo); `pedido_cotacao` (itens, faixas de quantidade, incoterm, porto, prazo e `{{link_resposta}}`); `cobranca_resposta` (lembra o pedido e o prazo); `pedido_amostra` (tipo, quantidade, endereço, custo e frete); `negociacao` (preço, pedido mínimo, prazo e pagamento de 30% de sinal e 70% contra cópia do BL); `confirmacao_pedido` (pede proforma com carimbo, prazo de produção e data de carga pronta); `confirmacao_dados_bancarios` (pede confirmação por chamada de vídeo ou telefone já conhecido e conta em nome da mesma empresa; nunca traz os dados da conta no texto); `acompanhamento_producao` (pede andamento com fotos e a data de carga pronta); `reclamacao_qualidade` (descreve o problema, a quantidade afetada e pede proposta); `cobranca_prazo` (cita a data prometida e a multa do contrato); `agendamento_inspecao` (inspeção com produção concluída e 80% embalada; nível II, crítico 0, maior 2,5, menor 4,0); `pedido_documentos` (rascunhos de invoice, packing list e BL, com consignatário e CNPJ).
- Variáveis padronizadas: `fornecedor_nome`, `contato_nome`, `empresa_nome`, `empresa_cnpj`, `usuario_nome`, `produto_descricao`, `quantidade`, `rfq_codigo`, `prazo_resposta`, `link_resposta`, `pedido_codigo`, `incoterm`, `porto_embarque`, `data_carga_pronta`, `data_inspecao`, `lista_documentos`.
- `orientacao_md` de cada mensagem: quando usar e o que nunca dizer, a partir do catálogo de riscos (não aceitar troca de conta por e-mail; não aceitar "invoice menor"; não pagar saldo antes do relatório de inspeção).
- O texto em chinês é redigido pelo executor e entra com `orientacao_md` começando por `A CONFERIR: revisar com pessoa fluente antes do primeiro envio`.
- Idempotência: `ON CONFLICT (tenant_id, codigo) DO NOTHING` em modelos e mensagens; `WHERE NOT EXISTS` por modelo e `ordem` nos itens.

**Pronto quando**
- [ ] `verificacao_modelo` tem 8 linhas, uma por finalidade.
- [ ] `verificacao_modelo_item` tem 79 linhas, na distribuição 10, 8, 10, 11, 6, 23, 5 e 6.
- [ ] `modelo_mensagem` tem 24 linhas: 12 finalidades × 2 idiomas.
- [ ] Os 4 itens de `tipo = 'verificacao'` de `kanban_etapa_item_modelo` têm `verificacao_modelo_id`.
- [ ] Toda variável `{{...}}` do `corpo` está em `variaveis`, e a mensagem de dados bancários não contém campo de conta.
- [ ] Rodar a carga duas vezes mantém as contagens.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e219` como `ok`. Consultas:
```sql
SELECT m.codigo, count(i.id) FROM verificacao_modelo m
  LEFT JOIN verificacao_modelo_item i ON i.modelo_id = m.id GROUP BY 1 ORDER BY 1;   -- 8 linhas, soma 79
SELECT count(*) AS total, count(DISTINCT finalidade) AS finalidades, count(DISTINCT idioma) AS idiomas
  FROM modelo_mensagem;                                                              -- 24, 12, 2
```

**Não fazer**
- Não enviar mensagem a ninguém: aqui só se grava o modelo.
- Não criar modelo em português ou espanhol nesta carga.
- Não chamar IA para redigir: a função `ia-redigir-mensagem` é da E277.

### E220 — Carregar feriados e paradas de 2027 e os dados de demonstração para desenvolvimento
- **Fase:** F13 · **Tipo:** dados
- **Depende de:** E031, E041, E042, E049, E050, E052, E061, E063, E068, E071, E081–E084, E127, E128, E172, E175, E210, E216
- **Contrato:** tabela `feriado` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `supabase/seeds/e220_feriados_2027.sql`, `supabase/seeds/dev/e220_demonstracao.sql`, `supabase/tests/carga_e220.test.sql`

**O que fazer**
1. Carregue em `feriado` as cinco linhas da China tiradas de `pesquisa/05_portos_estados_incentivos.md`, seção 6 (lista abaixo).
2. Baixe os feriados nacionais do Brasil de 2027 no endereço da ficha A19 de `pesquisa/07_fontes_gratuitas_e_apis.md` e transcreva todas as linhas devolvidas (`tipo = 'feriado'`, `uf_id` nulo, `fonte` com o endereço).
3. Baixe o calendário oficial da China de 2027 no endereço da ficha D7 da pesquisa 07 e transcreva cada dia com `isOffDay` verdadeiro, agrupando dias seguidos do mesmo nome em uma linha (`data_inicio` e `data_fim`).
4. Índia: a pesquisa não dá endereço utilizável para o calendário. Não carregue; registre no cabeçalho.
5. Crie `supabase/seeds/dev/e220_demonstracao.sql` com os dados de demonstração. O nome já cai no último padrão de `sql_paths` (E005), depois das cargas: não mude `supabase/config.toml`.
6. Escreva o bloco de prova e o teste.

**Detalhes que não podem faltar**
- Linhas da China vindas da pesquisa 05: "Ano Novo Chinês (feriado oficial)", de 2027-02-05 a 2027-02-13, `feriado`; "Ano Novo Chinês — parada de fábricas", mesmas datas, `parada_fabrica`; "Semana Dourada (feriado oficial)", de 2027-10-01 a 2027-10-07, `feriado`; "Semana Dourada — parada de fábricas", mesmas datas, `parada_fabrica`; "Alta temporada de frete", de 2027-07-01 a 2027-10-31, `alta_temporada`.
- `impacto_md` das paradas: as fábricas param por semanas em torno do Ano Novo Chinês (pesquisa 06, seção 1, risco "Feriados"), e o texto começa por `A CONFERIR: confirmar com cada fornecedor a data real de parada e de retorno`. `impacto_md` do feriado diz para antecipar pedidos fechados em dezembro e janeiro.
- Dia de compensação da China (`isOffDay` falso) não é feriado: não vira linha; cite-o no `impacto_md` do feriado ao lado.
- Se as datas do arquivo oficial divergirem das da pesquisa 05, vale o arquivo oficial, e a divergência entra na PR.
- Idempotência: `ON CONFLICT (pais_id, data_inicio, nome) DO NOTHING`.
- Demonstração: o arquivo inteiro fica dentro de um bloco `DO` que só grava se existir a empresa de desenvolvimento criada na E031; sem ela, termina com `RAISE NOTICE`. Assim o arquivo não grava nada em banco que não seja o de desenvolvimento.
- Conteúdo da demonstração, tudo fictício e com o nome começado por `DEMO`: a linha de `empresa` da empresa de desenvolvimento; 6 parceiros (despachante, agente de carga, trading, banco, inspetora, transportadora); 3 fornecedores no exterior; 2 produtos; 4 NCM (`42029200`, `96081000`, `96170010`, `69120000`) com as alíquotas de imposto de importação e de IPI testadas na pesquisa 07, fichas A6 e A7 (35%, 18%, 18% e 20%; IPI de 6,5% e 20% nos dois primeiros); as cotações de 23/12/2026 de dólar, yuan, rúpia e euro da pesquisa 09, seção 7.2; um pedido de cotação com duas propostas; 3 processos criados por `criar_processo` e levados por `mover_processo_etapa` até `producao`, `transito` e `despacho`; um embarque com contêiner no processo em trânsito.
- O bloco entra na sessão do coordenador da semente (`set_config('request.jwt.claims', ...)`, só dentro da transação) e avança etapa por etapa, com `forcar` e a justificativa `DEMO`: sem usuário na sessão, `comex_pode_forcar_etapa()` é falso, e pular etapa pede o mesmo.
- A demonstração chama as funções do banco em vez de inserir direto em `processo_importacao`, para exercitar listas de verificação e marcos. As alíquotas de demonstração entram em `ncm_aliquota` com `fonte = 'manual'` e só se o NCM ainda não tiver alíquota do mesmo tributo.

**Pronto quando**
- [ ] `feriado` tem as 5 linhas curadas da China, os feriados oficiais da China de 2027 e os feriados nacionais do Brasil de 2027, todos com `fonte`.
- [ ] Nenhuma linha da Índia foi inventada; a pendência está no cabeçalho.
- [ ] Depois de `supabase db reset`, o Kanban tem 3 processos de demonstração em etapas diferentes.
- [ ] Em banco sem a empresa de desenvolvimento, o arquivo de demonstração não grava nenhuma linha.
- [ ] Rodar as duas cargas duas vezes não duplica nada.

**Como verificar**
`supabase db reset && npm run teste:banco` → `carga_e220` como `ok`. Consultas:
```sql
SELECT p.codigo_iso2, f.tipo, count(*) FROM feriado f JOIN pais p ON p.id = f.pais_id
 WHERE f.data_inicio BETWEEN '2027-01-01' AND '2027-12-31' GROUP BY 1, 2 ORDER BY 1, 2;
-- CN: alta_temporada 1, parada_fabrica 2, feriado >= 2; BR: feriado = número de linhas devolvidas pela fonte
SELECT e.codigo, count(*) FROM processo_importacao p JOIN kanban_etapa e ON e.id = p.etapa_id
 WHERE p.titulo LIKE 'DEMO%' GROUP BY 1;                                    -- producao 1, transito 1, despacho 1
```

**Não fazer**
- Não aplicar o arquivo de demonstração em homologação nem em produção.
- Não usar nome de empresa, fornecedor ou pessoa real na demonstração: os dados reais entram na F30.
- Não criar o conector de feriados: é da E243.

## Anotações de quem escreveu a fase

Só o que segue em aberto; o executor relata na PR.

- E205: a lista de tabelas auditadas é decisão da etapa; o contrato fala em "tabelas sensíveis" sem enumerar.
- E210: `tarifa_local` não tem coluna para dizer se o percentual de armazenagem é do período inteiro ou por dia; a carga usa dois valores de `servico` (`armazenagem` e `armazenagem_dia`).
- E212: nenhuma pesquisa traz a alíquota interna de ICMS nem o fundo de combate à pobreza por estado: a carga depende de abrir a legislação de cada um.
- E212: `tipo_beneficio_fiscal` não tem valor para financiamento (FUNDAP) nem para quitação com precatório (Alagoas), e `publico_beneficio` não junta "filial ou trading no estado".
- E213: `medida_defesa_comercial` não tem campo para NCM excluído de uma faixa (calçados): a exclusão fica em `excecoes`. Exigência de transporte (UN 38.3) não tem órgão e por isso não entra em `ncm_exigencia`.
- E215: quais despesas entram na base do ICMS, por estado: a conferir com o contador.
- E217: a pesquisa 06 não traz probabilidade nem impacto dos riscos; os da carga são valores iniciais.
- E220: a pesquisa 07 não dá o endereço do calendário de feriados da Índia.
