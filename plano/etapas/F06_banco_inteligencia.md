# F06 — Banco: inteligência de mercado

Objetivo: criar no banco o módulo que responde de quem cada importador nacional compra lá fora: o catálogo de fontes com as execuções e o consumo, as três camadas do dado externo (bronze `fonte_item_bruto`, prata `embarque_registro`, `homologacao_anatel` e `preco_referencia_ncm`, ouro `relacao_comercial`), os importadores nacionais com CNPJs e apelidos, a função que normaliza nomes de empresa, a fila de nomes a resolver, as evidências de fábrica ou trading, os monitoramentos, a importação por arquivo e o retrato de cobertura de cada fonte. Precisa existir antes: a base da F01 (extensões da E016, padrão de migração da E017, empresas da E018, chaves mestras da E024, funções de autorização da E025), `anexo` (E035), `pais` e `uf` (E041), `local_logistico` (E045), `validar_cnpj` (E061) e `fornecedor_exterior` (E071). No fim da fase existem 20 tabelas e a função `normalizar_nome_empresa`, com restrições, índices, RLS e políticas dos grupos G11, G12 e G13 (e G07 para `fornecedor_alias` e `fornecedor_classe_evidencia`), cada etapa com teste pgTAP. As funções que processam, resolvem e consolidam (E186 a E189), os conectores (F15 e F16) e as cargas (E250, E262 e E499) não são desta fase. Para conferir a fase inteira: `npx supabase db reset` sem erro, `npm run teste:banco` verde, a primeira consulta abaixo devolvendo 20 e a segunda devolvendo `YIWU HIGIFT`.

```sql
select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
  and c.relname in ('fonte_dados','fonte_execucao','fonte_item_bruto','fonte_consumo','importador_nacional','importador_cnpj',
    'importador_alias','fornecedor_alias','embarque_registro','resolucao_entidade_fila','relacao_comercial',
    'fornecedor_classe_evidencia','homologacao_anatel','preco_referencia_ncm','monitoramento','monitoramento_achado',
    'layout_importacao','importacao_arquivo','importacao_arquivo_erro','cobertura_fonte');

select normalizar_nome_empresa('Yiwu Higift Import and Export Co Ltd');
```

Contrato desta fase: `plano/contrato/dados_04_inteligencia.md` (tabelas e domínios), `plano/contrato/dados_11_visoes_e_funcoes.md` (função `normalizar_nome_empresa` e as funções que vão usar estas tabelas), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/dados_02_referencia.md` (legenda das colunas e domínio `modal`), `plano/contrato/permissoes.md` (grupos G07, G11, G12 e G13) e `plano/contrato/fks_tardias.md`.

**Regras comuns das etapas desta fase** (valem para todas as etapas abaixo; cada etapa só escreve o que muda)

1. **Arquivos.** Cada etapa cria três arquivos com o `<slug>` da linha "Arquivos": a migração `supabase/migrations/<carimbo>_<slug>.sql`, a reversão `supabase/rollbacks/<carimbo>_revert_<slug>.sql` e o teste `supabase/tests/<slug>.test.sql`. `<carimbo>` é `AAAAMMDDHHMMSS` da hora da criação, maior que o da última migração da pasta. Regere também `src/integrations/supabase/types.ts` (`npm run gerar:tipos`). Parta do modelo de migração da E017 e siga a ordem de blocos da seção 6 de `plano/contrato/dados_00_convencoes.md`.
2. **Colunas.** Copie as colunas do bloco `### tabela:` do contrato, na ordem, e acrescente as colunas padrão da seção 3 das convenções (`id`, `tenant_id`, `created_at`, `updated_at`, `created_by`, `updated_by`), salvo quando a etapa disser que a tabela é `[PADRAO SEM TENANT]` ou `[SEM PADRAO]`. `CK dom(x)` vira `CHECK (coluna IN (...))` com os valores do bloco `### dominio: x`, copiados sem alterar.
3. **Nomes.** `ck_<tabela>_<assunto>`, `uq_<tabela>_<colunas>`, `fk_<tabela>_<coluna>`, `idx_<tabela>_<colunas>`, `trg_<tabela>_<acao>`. Chave estrangeira com `ON DELETE RESTRICT`, salvo quando a etapa disser `CASCADE`.
4. **Cancelamento.** Só quando a etapa disser "com cancelamento": acrescente `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, depois das colunas do contrato, e a restrição `ck_<tabela>_cancelamento`: `cancelado_em IS NULL OR btrim(coalesce(motivo_cancelamento, '')) <> ''`. As que ficam sem são de dois tipos: as gravadas só por função ou conector, e as que têm fim próprio no `status` ou são registro de fato (`fonte_execucao` termina em `cancelada`; `importacao_arquivo`, em `desfeito`; `resolucao_entidade_fila`, em `ignorado` ou `rejeitado`; `fonte_consumo` e `monitoramento_achado` são histórico). Para as do segundo tipo, registre na PR a diferença em relação à seção 3 das convenções. Nenhuma tabela desta fase dá `DELETE` a `authenticated`.
5. **Gatilhos padrão.** Em tabela com as colunas padrão: `a_fill_tenant_id` (`BEFORE INSERT`, função `fill_tenant_id_from_profile()`) e `trg_<tabela>_updated_at` (`BEFORE UPDATE`, função padrão da E017).
6. **Privilégios.** `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`; `REVOKE ALL ON <tabela> FROM anon, authenticated`; `GRANT SELECT, INSERT, UPDATE ON <tabela> TO authenticated`; `GRANT ALL ON <tabela> TO service_role`. Em tabela "só gravada por função ou conector", `authenticated` recebe só `GRANT SELECT`. A etapa avisa quando muda.
7. **Políticas** (`DROP POLICY IF EXISTS` antes de cada `CREATE POLICY`). Em tabela com `tenant_id`, sempre a restritiva `tenant_isolation_<tabela>`: `AS RESTRICTIVE FOR ALL TO authenticated USING (tenant_in_my_group(tenant_id)) WITH CHECK (tenant_in_my_group(tenant_id))`. Depois as permissivas que a etapa pedir, com estes nomes e formas:
   - `<tabela>_leitura`: `FOR SELECT TO authenticated USING (...)`. "Todos da empresa" é `USING (tenant_in_my_group(tenant_id))`.
   - `<tabela>_insercao`: `FOR INSERT TO authenticated WITH CHECK ((SELECT comex_papel_em(ARRAY[...]::app_role[])))`, mais `AND cancelado_em IS NULL` quando a tabela tem cancelamento.
   - `<tabela>_alteracao`: `FOR UPDATE TO authenticated`, com `USING` e `WITH CHECK` iguais: `(SELECT comex_papel_em(ARRAY[...]::app_role[]))`, mais `AND cancelado_em IS NULL` quando a tabela tem cancelamento.
   - `<tabela>_cancelamento` (só em tabela com cancelamento): `FOR UPDATE TO authenticated`, com `USING` e `WITH CHECK` iguais: `(SELECT comex_papel_em(ARRAY[...]::app_role[]))`.
   Valores do enum `app_role`: administrador `admin`, diretor `diretor`, coordenador `coordinator`, comprador `buyer`, financeiro `finance`, assistente `assistente`, leitor `viewer`.
8. **Gravação sem usuário.** Rotina, conector e função chamada sem sessão não têm o `tenant_id` preenchido pelo gatilho `a_fill_tenant_id`: ele só resolve a empresa quando há usuário (corpo da função em `pesquisa/08_padroes_do_ecossistema.md`, seção 9.8). Nesses casos quem grava informa `tenant_id`, com a empresa do parâmetro `empresa_padrao_rotinas` de `configuracao_sistema` (E033; `plano/contrato/regras_complementares.md`); sem ele o `INSERT` falha com `23502`.
9. **Comentários e prova.** `COMMENT ON TABLE` e `COMMENT ON COLUMN` em português, com o texto do contrato. O bloco `DO $prova$` do fim levanta exceção se faltar a tabela, a RLS, alguma política, gatilho ou índice citado na etapa.
10. **Teste pgTAP.** Estrutura `BEGIN; SELECT plan(n); ... SELECT * FROM finish(); ROLLBACK;`. Códigos de erro esperados: `23514` (`CHECK`), `23505` (único), `23503` (chave estrangeira), `23502` (obrigatório), `42501` (RLS ou privilégio). Cada teste cria os próprios dados e não depende das sementes: para agir como um papel, crie a empresa e o usuário com `testes.criar_empresa` e `testes.criar_usuario` (E018 e E019) e entre com `testes.entrar_como` (E010); para agir como conector, `SET LOCAL ROLE service_role`.
11. **Como verificar.** Em toda etapa: `npx supabase db reset` aplica tudo sem erro e `npm run teste:banco` mostra o arquivo da etapa verde. A etapa acrescenta a consulta de conferência e o resultado esperado.
12. **Produção.** A migração roda só no banco local. Até existir o fluxo de aplicação na nuvem (E491), mesclar não leva nada a produção, e a PR segue o caminho normal (E017); a partir da E491, PR com migração fica aberta para o dono.

### E091 — Criar fonte_dados
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `fonte_dados` e domínios `categoria_fonte`, `tipo_fonte` e `status_execucao` (`plano/contrato/dados_04_inteligencia.md`); seção 3 de `plano/contrato/dados_00_convencoes.md`; grupo G12 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fonte_dados.sql`, `supabase/rollbacks/<carimbo>_revert_fonte_dados.sql`, `supabase/tests/fonte_dados.test.sql`

**O que fazer**
1. Crie `public.fonte_dados` com as colunas do contrato mais `id`, `created_at`, `updated_at`, `created_by` e `updated_by`, com cancelamento. A tabela é `[PADRAO SEM TENANT]`: não tem `tenant_id`.
2. Crie `uq_fonte_dados_codigo` e os `CHECK` de domínio de `categoria`, `tipo` e `ultima_situacao` (esta aceita nulo).
3. Crie as restrições de regra: `ck_fonte_dados_codigo` (`codigo ~ '^[a-z0-9_]+$'`); `ck_fonte_dados_variavel_segredo` (`variavel_segredo IS NULL OR variavel_segredo ~ '^[A-Z][A-Z0-9_]*$'`); `ck_fonte_dados_teto` (`NOT (paga AND ativa) OR orcamento_mensal_usd IS NOT NULL`); `ck_fonte_dados_numeros` (`custo_por_consulta_usd` e `orcamento_mensal_usd` nulos ou maiores ou iguais a zero); `ck_fonte_dados_configuracao` (`jsonb_typeof(configuracao) = 'object'`).
4. Ligue só o gatilho `trg_fonte_dados_updated_at`. Não ligue `a_fill_tenant_id`.
5. Ligue a RLS e os privilégios da regra comum 6. Crie quatro políticas, sem a restritiva de empresa: `fonte_dados_leitura` com `comex_papel_em(ARRAY['coordinator','admin']::app_role[])`; `fonte_dados_insercao`, `fonte_dados_alteracao` e `fonte_dados_cancelamento` com `comex_papel_em(ARRAY['admin']::app_role[])`.
6. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Grupo G12: leem coordenador e administrador; cria, altera e cancela só o administrador. Os demais papéis não leem esta tabela: eles veem só nome, situação e contagens pela `vw_fonte_saude`, visão com dono (E196), inclusive nas telas que mostram a fonte de um embarque. Não abra a leitura aqui.
- Segredo nunca fica nesta tabela. `variavel_segredo` guarda só o nome da variável de ambiente (lista na seção 6 de `plano/contrato/integracoes.md`, por exemplo `WONDEV_API_KEY`). O `CHECK` recusa texto com minúscula, hífen ou ponto, que é como uma chave colada por engano costuma ser.
- Toda fonte nasce desligada (`ativa = false`, decisão D-11). Fonte paga só pode ser ligada com teto mensal em `orcamento_mensal_usd`.
- `codigo` é o identificador usado em `integracao_chamada_log.destino` e nos nomes das funções de borda. Exemplos do contrato: `logcomex`, `wmb52`, `wondev`, `trademo`, `comexstat`, `bcb_ptax`, `anatel`, `brasilapi_cnpj`, `siscomex_ncm`.
- `ultima_execucao_em` e `ultima_situacao` são mantidas pelo gatilho da E092. Ninguém as digita.
- `prioridade` (padrão 100) decide entre duas fontes que trazem o mesmo marco de rastreio: vale a de menor número. Escreva isso no comentário da coluna.
- `frequencia_cron` é texto; não valide a expressão aqui.
- Casos do teste. Feliz: administrador insere `wmb52` (categoria `embarques`, tipo `arquivo`, `paga = true`, `ativa = false`). Recusas: ligar a fonte paga sem teto (`23514`); `variavel_segredo = 'valor-colado-por-engano'` (`23514`); `codigo = 'Logcomex BR'` (`23514`); `codigo` repetido (`23505`); coordenador insere (`42501`); comprador lê (zero linhas).

**Pronto quando**
- [ ] A tabela existe sem `tenant_id`, com as colunas do contrato, as de controle e as de cancelamento.
- [ ] As cinco restrições de regra do passo 3 existem.
- [ ] O gatilho `a_fill_tenant_id` não existe na tabela.
- [ ] Existem exatamente quatro políticas, nenhuma restritiva.
- [ ] O teste cobre o caso feliz e as seis recusas.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select count(*) from information_schema.columns where table_name = 'fonte_dados' and column_name = 'tenant_id';
```
Esperado: 0.
```sql
select policyname from pg_policies where tablename = 'fonte_dados' order by 1;
```
Esperado: `fonte_dados_alteracao`, `fonte_dados_cancelamento`, `fonte_dados_insercao`, `fonte_dados_leitura`.

**Não fazer**
- Não cadastrar as fontes (E250) nem agendar rotinas (E228).
- Não criar `vw_fonte_saude` (E196).
- Não guardar valor de chave, senha ou token em nenhuma coluna, nem em `configuracao`.

### E092 — Criar fonte_execucao
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E091
- **Contrato:** tabela `fonte_execucao` e domínio `status_execucao` (`plano/contrato/dados_04_inteligencia.md`); grupo G12 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fonte_execucao.sql`, `supabase/rollbacks/<carimbo>_revert_fonte_execucao.sql`, `supabase/tests/fonte_execucao.test.sql`

**O que fazer**
1. Crie `public.fonte_execucao` com as colunas do contrato e as padrão, sem cancelamento. Chave `fonte_id` → `fonte_dados`.
2. Crie o `CHECK` de `gatilho` com os cinco valores do contrato (`cron`, `manual`, `webhook`, `arquivo`, `evento`) e o de domínio de `situacao`.
3. Crie as restrições de regra: `ck_fonte_execucao_contadores` (os cinco contadores `itens_*` maiores ou iguais a zero; `creditos_consumidos` e `custo_usd` nulos ou maiores ou iguais a zero); `ck_fonte_execucao_fim` (`(situacao NOT IN ('concluida', 'concluida_com_avisos', 'falhou', 'cancelada') OR concluida_em IS NOT NULL) AND (concluida_em IS NULL OR concluida_em >= iniciada_em)`); `ck_fonte_execucao_erro` (`situacao <> 'falhou' OR btrim(coalesce(erro_resumo, '')) <> ''`).
4. Crie os índices `idx_fonte_execucao_fonte_id_iniciada_em` em `(fonte_id, iniciada_em DESC)` e `idx_fonte_execucao_correlacao_id`.
5. Crie a função de gatilho `fonte_execucao_espelhar_na_fonte()` (`SECURITY DEFINER`, `SET search_path = public, pg_temp`) e o gatilho `trg_fonte_execucao_espelhar` (`AFTER INSERT OR UPDATE OF situacao`): grava em `fonte_dados` `ultima_execucao_em = NEW.iniciada_em` e `ultima_situacao = NEW.situacao`, só quando `ultima_execucao_em` é nula ou menor ou igual a `NEW.iniciada_em`.
6. Ligue os gatilhos padrão, a RLS e os privilégios. Crie quatro políticas: a restritiva de empresa; `fonte_execucao_leitura` com `coordinator` e `admin`; `fonte_execucao_insercao` e `fonte_execucao_alteracao` com `admin`.
7. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Grupo G12. Os conectores gravam com a chave de serviço, que não passa pelas políticas; as políticas valem para a tela de fontes.
- Execução aberta por rotina ou webhook não tem usuário: quem grava informa `tenant_id`, com a empresa de `empresa_padrao_rotinas` (regra comum 8).
- Não há cancelamento por coluna: cancelar é gravar `situacao = 'cancelada'` com `concluida_em`, e só o administrador altera.
- `erro_resumo` nunca leva segredo, cabeçalho de autenticação nem corpo de resposta com dado de fonte paga: só a mensagem curta do erro.
- `correlacao_id` é o mesmo identificador gravado em `integracao_chamada_log.correlacao_id` para as chamadas da execução; por isso o índice.
- `REVOKE ALL ON FUNCTION fonte_execucao_espelhar_na_fonte() FROM PUBLIC, anon, authenticated`.
- Casos do teste. Feliz: como `service_role`, com `tenant_id` informado, abre uma execução `cron` e `fonte_dados.ultima_situacao` vira `em_andamento`; conclui com `itens_lidos = 10` e `itens_novos = 8`, e `ultima_situacao` vira `concluida`. Recusas: abrir sem `tenant_id` e sem sessão (`23502`); `situacao = 'falhou'` sem `erro_resumo` (`23514`); `situacao = 'concluida'` sem `concluida_em` (`23514`); `itens_lidos = -1` (`23514`); `gatilho = 'api'` (`23514`); comprador lê (zero linhas); coordenador insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão, sem colunas de cancelamento.
- [ ] As três restrições de regra existem.
- [ ] Inserir e concluir uma execução atualiza `fonte_dados.ultima_execucao_em` e `ultima_situacao`.
- [ ] Execução mais antiga inserida depois não sobrescreve a situação mais nova da fonte.
- [ ] Existem quatro políticas, com os nomes do passo 6.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select tgname from pg_trigger where tgrelid = 'public.fonte_execucao'::regclass and not tgisinternal order by 1;
```
Esperado: `a_fill_tenant_id`, `trg_fonte_execucao_espelhar` e `trg_fonte_execucao_updated_at`.
```sql
select count(*) from pg_policies where tablename = 'fonte_execucao';
```
Esperado: 4.

**Não fazer**
- Não criar a chave estrangeira `integracao_chamada_log.execucao_id` → `fonte_execucao` (E167).
- Não criar o executor de fonte nem a parada por teto de gasto (E226).
- Não criar índice único que impeça duas execuções em andamento da mesma fonte.

### E093 — Criar fonte_item_bruto (camada bronze)
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E091, E092
- **Contrato:** tabela `fonte_item_bruto` (`plano/contrato/dados_04_inteligencia.md`); grupo G13, infraestrutura (`plano/contrato/permissoes.md`); seção 5 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_fonte_item_bruto.sql`, `supabase/rollbacks/<carimbo>_revert_fonte_item_bruto.sql`, `supabase/tests/fonte_item_bruto.test.sql`

**O que fazer**
1. Crie `public.fonte_item_bruto`. A tabela é `[SEM PADRAO]`: tem `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`, `organization_id uuid NOT NULL REFERENCES organizations(id)` e as colunas do contrato, na ordem. Não tem `tenant_id`, `created_at`, `updated_at`, `created_by` nem `updated_by`.
2. Crie as chaves `fonte_id` → `fonte_dados` e `execucao_id` → `fonte_execucao`.
3. Crie a única `uq_fonte_item_bruto_fonte_id_tipo_item_hash_conteudo`, o índice `idx_fonte_item_bruto_execucao_id` e o índice parcial `idx_fonte_item_bruto_processado_em` em `(processado_em) WHERE processado_em IS NULL`.
4. Crie `ck_fonte_item_bruto_hash` (`hash_conteudo ~ '^[0-9a-f]{64}$'`) e `ck_fonte_item_bruto_tipo_item` (`tipo_item ~ '^[a-z0-9_]+$'`).
5. Ligue a RLS e não crie política nenhuma.
6. Privilégios, diferentes da regra comum 6: `REVOKE ALL ON fonte_item_bruto FROM PUBLIC, anon, authenticated, service_role`; `GRANT SELECT, INSERT, DELETE ON fonte_item_bruto TO service_role`; `GRANT UPDATE (processado_em, erro_processamento) ON fonte_item_bruto TO service_role`.
7. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Infraestrutura (grupo G13): RLS ligada e sem política. Só `service_role` e função `SECURITY DEFINER` chegam na tabela.
- O `payload` nunca é alterado, nem pela chave de serviço. A única mudança permitida é marcar o processamento (`processado_em`, `erro_processamento`). Reprocessar é limpar `processado_em`; é isso que permite refazer a camada prata sem pagar a fonte de novo.
- Linha só é apagada em dois casos, previstos em `plano/contrato/regras_complementares.md`: ao desfazer a importação de um arquivo (E261, pela chave de serviço; por isso o `DELETE` do passo 6) e pela limpeza de item já processado há mais de 180 dias (`rotina_limpar_infra`, E191). Escreva isso no `COMMENT ON TABLE`.
- O `payload` tem a forma `{ original, mapeado }`: `original` é o que a fonte mandou e `mapeado` usa os nomes de coluna da tabela de destino. `processar_itens_brutos` (E186) lê só `mapeado`. Escreva no comentário; não crie `CHECK`, porque item guardado só para consulta não tem `mapeado`.
- Não ligue `a_fill_tenant_id` nem o gatilho de `updated_at`: a função `fill_tenant_id_from_profile()` lê `NEW.tenant_id`, que não existe aqui, e falharia.
- Quem insere informa `organization_id`: o grupo da empresa da execução (`tenants.organization_id` do `tenant_id` de `fonte_execucao`), que em rotina é a empresa de `empresa_padrao_rotinas`. Escreva isso no `COMMENT ON COLUMN`.
- `hash_conteudo` é o sha256, em hexadecimal minúsculo, do conteúdo canônico (JSON com chaves ordenadas e sem espaços): de `payload.mapeado` quando `tipo_item = 'embarque'`, e do `payload` inteiro nos demais tipos. Quem calcula é o executor de fonte (E226); a tabela só confere o formato. No teste, calcule com `encode(sha256(convert_to(payload::text, 'UTF8')), 'hex')`.
- O mesmo conteúdo da mesma fonte e do mesmo tipo entra uma vez só: a repetição é recusada com `23505`, e o conector trata isso como item duplicado.
- `tipo_item` é texto livre em minúsculas; exemplos do contrato: `embarque`, `empresa`, `cotacao`, `evento_rastreio`.
- Casos do teste. Feliz: como `service_role`, insere um item `embarque` e depois marca `processado_em`. Recusas: mesmo conteúdo de novo (`23505`); `UPDATE` de `payload` (`42501`); `DELETE` por usuário logado (`42501`); `hash_conteudo = 'abc'` (`23514`); `organization_id` nulo (`23502`); administrador logado faz `SELECT` (`42501`).

**Pronto quando**
- [ ] A tabela tem só `id`, `organization_id` e as nove colunas do contrato.
- [ ] A RLS está ligada e não há política.
- [ ] `service_role` não tem `UPDATE` em `payload`, e nenhum usuário logado tem privilégio na tabela.
- [ ] A unicidade e os dois índices do passo 3 existem, o segundo com o predicado `processado_em IS NULL`.
- [ ] O teste cobre o caso feliz e as seis recusas.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select (select count(*) from pg_policies where tablename = 'fonte_item_bruto') as politicas,
       has_table_privilege('authenticated', 'public.fonte_item_bruto', 'DELETE') as usuario_apaga,
       has_column_privilege('service_role', 'public.fonte_item_bruto', 'payload', 'UPDATE') as altera_payload,
       has_table_privilege('authenticated', 'public.fonte_item_bruto', 'SELECT') as usuario_le;
```
Esperado: `0`, `f`, `f`, `f`.

**Não fazer**
- Não criar `processar_itens_brutos` (E186) nem o executor de fonte (E226).
- Não criar política "para a tela ler": tela nenhuma lê a camada bronze.
- Não criar partição nem rotina de limpeza: a limpeza de 180 dias é da E191.

### E094 — Criar fonte_consumo
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E091, E092
- **Contrato:** tabela `fonte_consumo` (`plano/contrato/dados_04_inteligencia.md`); grupo G12 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fonte_consumo.sql`, `supabase/rollbacks/<carimbo>_revert_fonte_consumo.sql`, `supabase/tests/fonte_consumo.test.sql`

**O que fazer**
1. Crie `public.fonte_consumo` com as colunas do contrato e as padrão, sem cancelamento.
2. Crie as chaves `fonte_id` → `fonte_dados` e `execucao_id` → `fonte_execucao`.
3. Crie `ck_fonte_consumo_numeros`: `creditos`, `custo_usd` e `resultados` nulos ou maiores ou iguais a zero.
4. Crie `ck_fonte_consumo_operacao`: `btrim(operacao) <> ''`.
5. Crie o índice do contrato `idx_fonte_consumo_fonte_id_ocorrido_em` em `(fonte_id, ocorrido_em DESC)`.
6. Ligue os gatilhos padrão, a RLS e os privilégios. Crie quatro políticas: a restritiva de empresa; `fonte_consumo_leitura` com `coordinator` e `admin`; `fonte_consumo_insercao` e `fonte_consumo_alteracao` com `admin`.
7. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Grupo G12. Quem grava no dia a dia é o executor de fonte (E226), com a chave de serviço e com `tenant_id` informado: em rotina, a empresa de `empresa_padrao_rotinas` (regra comum 8).
- Uma linha por consulta cobrada. A soma de `custo_usd` do mês de uma fonte é comparada com `fonte_dados.orcamento_mensal_usd`; a tabela só guarda, quem para a fonte no teto é a E226 e quem mostra é `vw_fonte_saude` (E196).
- `custo_usd` tem seis casas decimais porque há fonte que cobra fração de centavo por registro: a Won.dev cobra US$ 0,008 por registro de embarque (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 1, Won.dev). Não arredonde.
- Consulta que não devolveu nada entra com `resultados = 0` e `custo_usd = 0`: a linha é válida e serve para medir.
- `usuario_id` é quem pediu a consulta manual; em rotina fica nulo.
- `creditos` serve às fontes que cobram em crédito, não em dólar; os dois campos podem vir juntos.
- Casos do teste. Feliz: como `service_role`, insere um consumo da fonte `wondev` de teste com `operacao = 'shipments_search'`, `resultados = 250` e `custo_usd = 2.000000`; a soma do mês da fonte dá 2. Recusas: `custo_usd = -1` (`23514`); `operacao` em branco (`23514`); `fonte_id` inexistente (`23503`); sem `tenant_id` e sem sessão (`23502`); comprador lê (zero linhas); coordenador insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão, sem colunas de cancelamento.
- [ ] `custo_usd` é `numeric(12,6)`.
- [ ] As duas restrições de regra existem.
- [ ] O índice do contrato existe.
- [ ] Existem quatro políticas, e comprador, financeiro, assistente e leitor não leem.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select numeric_precision, numeric_scale from information_schema.columns
where table_name = 'fonte_consumo' and column_name = 'custo_usd';
```
Esperado: 12 e 6.
```sql
select count(*) from pg_policies where tablename = 'fonte_consumo';
```
Esperado: 4.

**Não fazer**
- Não criar a parada por teto (E226), o painel de consumo (E401) nem a regra de alerta `FONTE_PERTO_DO_TETO` (E217).
- Não criar gatilho que some o consumo em `fonte_execucao`.

### E095 — Criar importador_nacional
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E024, E025
- **Contrato:** tabela `importador_nacional` e domínio `papel_importador` (`plano/contrato/dados_04_inteligencia.md`); `chave_mestra_alvo` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_importador_nacional.sql`, `supabase/rollbacks/<carimbo>_revert_importador_nacional.sql`, `supabase/tests/importador_nacional.test.sql`

**O que fazer**
1. Crie `public.importador_nacional` com as colunas do contrato e as padrão, com cancelamento.
2. Crie `uq_importador_nacional_codigo` em `(tenant_id, codigo)` e o `CHECK` de domínio de `papel`.
3. Crie `ck_importador_nacional_prioridade`: `prioridade BETWEEN 1 AND 5`.
4. Crie os índices `idx_importador_nacional_monitorado_prioridade` em `(monitorado, prioridade)` e `idx_importador_nacional_singu_fornecedor_id` (`WHERE singu_fornecedor_id IS NOT NULL`).
5. Declare a chave mestra: `INSERT INTO chave_mestra_alvo (tabela, entidade) VALUES ('importador_nacional', 'fornecedor') ON CONFLICT (tabela) DO NOTHING`. Confira os nomes das colunas no modelo do kit, em `supabase/promo-tarefas/`. Não chame `chaves_mestras_aplicar()` nesta etapa (mesma regra da E063 e da E068): a coluna e o índice já nascem aqui. Se o modelo exigir a chamada, relate na PR.
6. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas.
7. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G11: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `singu_fornecedor_id` é a chave do fornecedor nacional no Singu, dono desse cadastro: `uuid` sem chave estrangeira. O Comex não copia o cadastro, só guarda a chave.
- `codigo` (exemplo do contrato: `IMPN-0001`) é obrigatório e único por empresa; quem gera é o gatilho da E168. No teste, informe o código.
- `prioridade` vai de 1 a 5 e nasce 3. Escreva no `COMMENT ON COLUMN` que 1 é a mais alta.
- `monitorado` nasce verdadeiro: é o sinal que as rotinas de monitoramento usam para saber quem acompanhar.
- Um importador pode operar com vários CNPJs, inclusive de sócios diferentes (`HISTORICO.md`, seção "Informadas pelo dono"). Os CNPJs ficam em `importador_cnpj` (E096), nunca nesta tabela.
- `razao_social_principal` é a razão social usada nas buscas das fontes, que procuram por razão social e não por nome comercial.
- Casos do teste. Feliz: comprador insere `nome_comercial = 'XBZ Brindes'`, `razao_social_principal = 'Liu Jiapei Presentes Ltda'`, `papel = 'fornecedor_atual'`; a linha nasce com `monitorado = true` e `prioridade = 3`. Recusas: `papel = 'parceiro'` (`23514`); `prioridade = 9` (`23514`); `codigo` repetido na mesma empresa (`23505`); leitor insere (`42501`); comprador preenche `cancelado_em` (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `chave_mestra_alvo` tem a linha `importador_nacional` → `fornecedor`.
- [ ] `singu_fornecedor_id` não tem chave estrangeira.
- [ ] Os dois índices do passo 4 existem.
- [ ] Existem cinco políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select entidade from chave_mestra_alvo where tabela = 'importador_nacional';
```
Esperado: `fornecedor`.
```sql
select count(*) from pg_policies where tablename = 'importador_nacional';
```
Esperado: 5.

**Não fazer**
- Não carregar os seis importadores do estudo (E499).
- Não criar as chaves estrangeiras de `produto.fornecedor_nacional_id` e `produto_preco_historico.importador_nacional_id`, que apontam para esta tabela (E167).
- Não gerar `codigo` por gatilho (E168).

### E096 — Criar importador_cnpj
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041, E061, E091, E095
- **Contrato:** tabela `importador_cnpj` (`plano/contrato/dados_04_inteligencia.md`); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_importador_cnpj.sql`, `supabase/rollbacks/<carimbo>_revert_importador_cnpj.sql`, `supabase/tests/importador_cnpj.test.sql`

**O que fazer**
1. Crie `public.importador_cnpj` com as colunas do contrato e as padrão, com cancelamento.
2. Crie as chaves `importador_id` → `importador_nacional`, `uf_id` → `uf` e `fonte_id` → `fonte_dados`.
3. Crie `uq_importador_cnpj_cnpj` e o `CHECK` de `tipo` com os três valores do contrato (`matriz`, `filial`, `ligada`).
4. Crie `ck_importador_cnpj_formato`: `cnpj ~ '^[0-9A-Z]{12}[0-9]{2}$'`.
5. Crie `ck_importador_cnpj_digitos`: `public.validar_cnpj(cnpj)`, a mesma forma usada em `empresa.cnpj` (E061).
6. Crie `ck_importador_cnpj_vinculo`: `tipo <> 'ligada' OR btrim(coalesce(vinculo_evidencia, '')) <> ''`.
7. Crie o índice do contrato `idx_importador_cnpj_importador_id`.
8. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G11: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `cnpj` guarda as 14 posições sem ponto, barra nem traço, em maiúsculas. Aceita letra nas doze primeiras posições (CNPJ alfanumérico, `pesquisa/08_padroes_do_ecossistema.md`, seção 7). Quem formata para mostrar é a tela.
- Um CNPJ pertence a um só importador: a unicidade é em `cnpj` sozinho.
- CNPJ do tipo `ligada` (empresa de outro sócio ligada ao grupo) exige dizer por que foi ligado: endereço, telefone ou sócio em comum.
- `radar_situacao` e `radar_modalidade` guardam o resultado da consulta pública de habilitação como veio; são texto livre.
- Os campos de cadastro (`razao_social`, `situacao_cadastral`, `cnae_principal`) são preenchidos pelo conector de CNPJ (E241), que grava também `consultado_em` e `fonte_id`.
- Casos do teste, com CNPJs reais do estudo (`HISTORICO.md`, seção "Fornecedores nacionais"). Feliz: comprador insere `01863445000168` como `matriz` e `01863445000249` como `filial` do mesmo importador. Recusas: `12345678000199`, o CNPJ de preenchimento que o estudo achou no cadastro do Supply, recusado pelo dígito verificador (`23514`); `01.863.445/0001-68` com pontuação (`23514`); `01863445000168` de novo, para outro importador (`23505`); `tipo = 'ligada'` sem `vinculo_evidencia` (`23514`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `cnpj` é único e só aceita 14 posições sem pontuação.
- [ ] O dígito verificador é conferido por `validar_cnpj`, da mesma forma que em `empresa`.
- [ ] CNPJ `ligada` sem evidência é recusado.
- [ ] Existem cinco políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select conname from pg_constraint where conrelid = 'public.importador_cnpj'::regclass and contype in ('c','u') order by 1;
```
Esperado: as restrições de formato, dígitos, vínculo, tipo e cancelamento e `uq_importador_cnpj_cnpj`.

**Não fazer**
- Não consultar CNPJ em serviço externo (E241).
- Não carregar os CNPJs do estudo (E499).
- Não reescrever `validar_cnpj`: use a da E061 como está.

### E097 — Criar a função normalizar_nome_empresa, com testes de nomes reais
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E016, E017
- **Contrato:** função `normalizar_nome_empresa(nome text) → text` (`plano/contrato/dados_11_visoes_e_funcoes.md`); seção 9 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_normalizar_nome_empresa.sql`, `supabase/rollbacks/<carimbo>_revert_normalizar_nome_empresa.sql`, `supabase/tests/normalizar_nome_empresa.test.sql`

**O que fazer**
1. A E016 instalou `unaccent` no esquema `extensions`; confira com `select extnamespace::regnamespace from pg_extension where extname = 'unaccent'` e, se for outro, use-o no passo 3.
2. Crie `public.normalizar_nome_empresa(nome text) RETURNS text`, `LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE SET search_path = ''`. Com `STRICT`, entrada nula devolve nulo.
3. Passo A do corpo: tire os acentos e passe para maiúsculas: `upper(extensions.unaccent('extensions.unaccent'::regdictionary, nome))`.
4. Passo B: troque por um espaço o texto entre parênteses, com eles, `regexp_replace(t, '[(（][^)）]*[)）]', ' ', 'g')`; depois a forma `I/E`, `regexp_replace(t, '\mI\s*/\s*E\M', ' ', 'g')`; depois troque `&` por ` AND ` (com espaços).
5. Passo C: troque por um espaço tudo o que não é letra nem dígito, `regexp_replace(t, '[^[:alnum:]]+', ' ', 'g')`, e aplique `btrim`.
6. Passo D: junte letras isoladas seguidas, `regexp_replace(t, '\m([[:alnum:]]) (?=[[:alnum:]]\M)', '\1', 'g')`. Assim `S A` vira `SA`, `H W J` vira `HWJ` e `L T D A` vira `LTDA`.
7. Passo E: remova, em qualquer posição, as palavras inteiras da lista 1, `regexp_replace(t, '\m(<lista 1>)\M', ' ', 'g')`, e junte os espaços repetidos em um. Em seguida remova, também em qualquer posição, `\m(IMPORT|IMP) AND (EXPORT|EXP)\M`, e junte os espaços de novo, com `btrim`.
8. Passo F: remova só do fim do nome a sequência de sufixos da lista 2, `regexp_replace(t, '( (<lista 2>))+$', '')`. Aplique `btrim` e devolva.
9. `REVOKE ALL ON FUNCTION normalizar_nome_empresa(text) FROM PUBLIC, anon`; `GRANT EXECUTE ... TO authenticated, service_role`. `COMMENT ON FUNCTION` com o resumo dos passos.
10. Escreva a reversão e o teste com todos os pares da tabela abaixo.

**Detalhes que não podem faltar**
- Lista 1, a do contrato, sai em qualquer posição: `LTDA`, `SA`, `EIRELI`, `ME`, `CO`, `COMPANY`, `LTD`, `LIMITED`, `INC`, `CORP`, `CORPORATION`, `LLC`, `GMBH`, `CITY`, mais as expressões de importar e exportar dos passos B e E (`IMPORT AND EXPORT`, `IMPORT & EXPORT`, `IMP AND EXP`, `IMP & EXP`, `I/E`). As formas com ponto, vírgula ou barra (`S.A.`, `S/A`, `CO., LTD.`, `Imp&Exp`) caem nelas depois dos passos B, C e D.
- Lista 2, complemento desta etapa, sai só no fim, porque no meio pode fazer parte do nome: `LIMITADA`, `EPP`, `MEI`, `INCORPORATED`, `LLP`, `PLC`, `PTE`, `PVT`, `PRIVATE`, `IMPORTACAO E EXPORTACAO`, `IMPORTADORA E EXPORTADORA`, `IMP E EXP`, `IMPORT EXPORT`, `IMP EXP`.
- `TRADING`, `TECHNOLOGY` e `INDUSTRIAL` ficam, como manda o contrato: distinguem empresas. Também ficam `SUPPLY CHAIN`, `GROUP`, `MANUFACTURE`, `COMERCIO` e qualquer palavra fora das listas.
- Tirar o texto entre parênteses iguala nomes que só diferem na cidade. Por isso nome igual depois de normalizado é sempre sugestão para uma pessoa confirmar, nunca junção automática (`processar_itens_brutos`, E186).
- A função é `IMMUTABLE` porque entra em índice e em gatilho (E098 a E100). Por isso chama `unaccent` com o dicionário qualificado. Mudar as listas depois exige nova migração com `REINDEX` dos índices que usam a função e novo cálculo de `nome_normalizado` e de `hash_dedup`.
- Caracteres não latinos (nome em chinês) são preservados. Se no banco local o último par da tabela devolver vazio, a classe `[:alnum:]` não reconhece esses caracteres: troque-a, nos passos C e D, por uma lista explícita de pontuação e relate na PR.
- Nome só com pontuação, ou só com palavras das listas, devolve texto vazio; quem usa a função recusa o vazio (E098, E100).
- Os testes são a especificação: se uma expressão acima não produzir a saída da tabela, ajuste a expressão, nunca a tabela.

| Entrada | Saída esperada |
| --- | --- |
| `Yiwu Higift Import and Export Co Ltd` | `YIWU HIGIFT` |
| `YIWU HIGIFT IMPORT & EXPORT CO., LTD.` | `YIWU HIGIFT` |
| `LIU JIAPEI PRESENTES LTDA` | `LIU JIAPEI PRESENTES` |
| `Liu Jiapei Presentes Ltda.` | `LIU JIAPEI PRESENTES` |
| `Lishui Qingtian Action Import & Export Co Ltd` | `LISHUI QINGTIAN ACTION` |
| `Zhejiang Paiqile Imp and Exp Co Ltd` | `ZHEJIANG PAIQILE` |
| `Zhejiang Paiqile Import and Export Co., Ltd.` | `ZHEJIANG PAIQILE` |
| `Dongguan Chuangyizhe Technology Co., Ltd.` | `DONGGUAN CHUANGYIZHE TECHNOLOGY` |
| `Fengnian Lixin Industrial Co Ltd` | `FENGNIAN LIXIN INDUSTRIAL` |
| `Yiwu City Defa Trading Co. Ltd.` | `YIWU DEFA TRADING` |
| `Dongguan City Tiansheng Outdoor Products Co., Ltd` | `DONGGUAN TIANSHENG OUTDOOR PRODUCTS` |
| `Hanqi (Guangdong) International Trade Co., Ltd.` | `HANQI INTERNATIONAL TRADE` |
| `LITAI(QUANZHOU)BAGS CORP., LIMITED` | `LITAI BAGS` |
| `Firstar Healthcare Company Limited (Guangzhou)` | `FIRSTAR HEALTHCARE` |
| `Cheng Yi Creation Company Ltd` | `CHENG YI CREATION` |
| `Hebei Beautex Trading Co Ltd` | `HEBEI BEAUTEX TRADING` |
| `Baitaixing Supply Chain Co. Ltd.` | `BAITAIXING SUPPLY CHAIN` |
| `Xiamen Real Supply Chain Management Co., Ltd.` | `XIAMEN REAL SUPPLY CHAIN MANAGEMENT` |
| `Pacific Trade Group Ltd` | `PACIFIC TRADE GROUP` |
| `Hangzhou Initi Imp&Exp` | `HANGZHOU INITI` |
| `Changrun Bag & Case Manufacture Co., Ltd.` | `CHANGRUN BAG AND CASE MANUFACTURE` |
| `Remo Sports` | `REMO SPORTS` |
| `Paul Stricker Comércio de Mercadorias em Geral S.A.` | `PAUL STRICKER COMERCIO DE MERCADORIAS EM GERAL` |
| `Asia Import Comércio de Brindes Ltda` | `ASIA IMPORT COMERCIO DE BRINDES` |
| `88 Brindes Ltda.` | `88 BRINDES` |
| `Clemir João Schein Ltda` | `CLEMIR JOAO SCHEIN` |
| `H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda` | `HWJ COMERCIO E IMPORTACAO E EXPORTACAO DE VESTUARIOS E PRESENTES` |
| `Brilhantina Comércio Importação e Exportação Ltda` | `BRILHANTINA COMERCIO` |
| `X.B.Z Presentes` | `XBZ PRESENTES` |
| `Stricker S/A` | `STRICKER` |
| `  yiwu   higift  import and export co.,ltd  ` | `YIWU HIGIFT` |
| `...` | texto vazio |
| `义乌市概顺进出口有限公司` | `义乌市概顺进出口有限公司` |

Os nomes vêm de `HISTORICO.md` (seções "Fornecedores nacionais", "Exportadores: fábrica ou trading" e "Lista de 100 fábricas auditadas de mochila") e de `dados/fabricas_mochila_made_in_china.csv`.

**Pronto quando**
- [ ] A função existe com a assinatura do contrato e é `IMMUTABLE`, `STRICT` e `PARALLEL SAFE`.
- [ ] Os 33 pares da tabela passam no teste, um `is()` por par.
- [ ] `normalizar_nome_empresa(NULL)` devolve nulo.
- [ ] Aplicar a função duas vezes dá o mesmo resultado de aplicar uma (teste com os 33 pares).
- [ ] `anon` não executa a função; `authenticated` e `service_role` executam.
- [ ] O teste prova que a função pode ser usada em índice: cria uma tabela temporária com índice sobre `normalizar_nome_empresa(nome)` sem erro.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select provolatile, proisstrict, proparallel from pg_proc where proname = 'normalizar_nome_empresa';
```
Esperado: `i`, `t`, `s`.
```sql
select normalizar_nome_empresa('Zhejiang Paiqile Imp and Exp Co Ltd') = normalizar_nome_empresa('Zhejiang Paiqile Import and Export Co., Ltd.');
```
Esperado: `t`.

**Não fazer**
- Não remover `TRADING`, `TECHNOLOGY`, `INDUSTRIAL` nem palavra fora das duas listas.
- Não usar a função para alterar o nome guardado: `nome_bruto` e `nome_en` nunca são reescritos.
- Não criar aqui tabela, gatilho ou índice (E098 a E100) nem a resolução de nomes (E187).

### E098 — Criar importador_alias e fornecedor_alias, com índices de semelhança
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E016, E017, E018, E025, E071, E091, E095, E097
- **Contrato:** tabelas `importador_alias` e `fornecedor_alias` (`plano/contrato/dados_04_inteligencia.md`); grupos G11 e G07 (`plano/contrato/permissoes.md`); seção 9 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_importador_alias_fornecedor_alias.sql`, `supabase/rollbacks/<carimbo>_revert_importador_alias_fornecedor_alias.sql`, `supabase/tests/importador_alias_fornecedor_alias.test.sql`

**O que fazer**
1. Crie `public.importador_alias` (chaves `importador_id` → `importador_nacional` e `fonte_id` → `fonte_dados`) e `public.fornecedor_alias` (chaves `fornecedor_id` → `fornecedor_exterior` e `fonte_id` → `fonte_dados`), com as colunas do contrato e as padrão, as duas com cancelamento.
2. Crie a função de gatilho `preencher_nome_normalizado()` (`LANGUAGE plpgsql`, `SET search_path = public, pg_temp`): `NEW.nome_normalizado := normalizar_nome_empresa(NEW.nome_bruto); RETURN NEW;`. Ligue-a nas duas tabelas com `trg_<tabela>_normalizar` (`BEFORE INSERT OR UPDATE`).
3. Crie, em cada tabela, `ck_<tabela>_nome_normalizado`: `nome_normalizado <> ''`.
4. Crie as unicidades do contrato: `uq_importador_alias_nome_normalizado_importador_id` e `uq_fornecedor_alias_nome_normalizado_fornecedor_id`.
5. Crie os índices de semelhança do contrato: `idx_importador_alias_nome_normalizado_trgm` e `idx_fornecedor_alias_nome_normalizado_trgm`, os dois `USING gin (nome_normalizado gin_trgm_ops)`.
6. Crie os índices únicos parciais `uq_importador_alias_confirmado` e `uq_fornecedor_alias_confirmado`, em `(nome_normalizado) WHERE confirmado AND cancelado_em IS NULL`, e os índices `idx_importador_alias_importador_id` e `idx_fornecedor_alias_fornecedor_id`.
7. Ligue, nas duas tabelas, os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas iguais nas duas tabelas (`importador_alias` é do grupo G11 e `fornecedor_alias` do G07, com os mesmos papéis): `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `nome_bruto` guarda o nome como a fonte escreveu e nunca é corrigido. `nome_normalizado` é sempre calculado pelo gatilho: o valor mandado por quem insere é ignorado.
- Nome que normaliza para vazio (só pontuação) é recusado com `23514`.
- Um nome confirmado aponta para um cadastro só: o índice do passo 6 recusa confirmar o mesmo nome normalizado para dois importadores ou para dois fornecedores. É isso que deixa a resolução automática por apelido confirmado sem ambiguidade (`processar_itens_brutos`, E186). Dois cadastros com o mesmo nome confirmado são duplicata e se resolvem por `mesclar_fornecedores` (E187).
- Apelido não confirmado é sugestão; pode repetir entre cadastros.
- A busca por semelhança usa o operador `%` de `pg_trgm` sobre `nome_normalizado`. Qualifique `gin_trgm_ops` com o esquema em que a E016 instalou a extensão, se preciso.
- Casos do teste. Feliz: o apelido `LIU JIAPEI PRESENTES LTDA` de um importador de teste sai com `nome_normalizado = 'LIU JIAPEI PRESENTES'`; o apelido `Yiwu Higift Import and Export Co Ltd` de um fornecedor de teste sai `YIWU HIGIFT`, e a consulta `WHERE nome_normalizado % normalizar_nome_empresa('Yiwu Higifts Imp. & Exp. Co., Ltd')` o encontra. Recusas: `Liu Jiapei Presentes Ltda.` para o mesmo importador (`23505`); o mesmo nome, confirmado, para um segundo importador quando o primeiro já está confirmado (`23505`); `nome_bruto = '...'` (`23514`); leitor insere (`42501`); comprador preenche `cancelado_em` (`42501`).

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `nome_normalizado` é preenchido pelo gatilho na inserção e recalculado quando `nome_bruto` muda.
- [ ] Os dois índices GIN de semelhança existem.
- [ ] Os dois índices únicos parciais de apelido confirmado existem.
- [ ] Cada tabela tem cinco políticas.
- [ ] O teste cobre os dois casos felizes, a busca por semelhança e as cinco recusas.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select indexname from pg_indexes where tablename in ('importador_alias', 'fornecedor_alias') and indexdef like '%gin_trgm_ops%' order by 1;
```
Esperado: `idx_fornecedor_alias_nome_normalizado_trgm` e `idx_importador_alias_nome_normalizado_trgm`.

**Não fazer**
- Não criar `nome_normalizado` como coluna gerada: as funções da E187 inserem informando a coluna, e coluna gerada recusaria.
- Não criar `resolver_entidade`, `desfazer_resolucao` nem `mesclar_fornecedores` (E187).
- Não carregar apelidos do estudo (E499).

### E099 — Criar embarque_registro (camada prata), com todos os índices
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041, E045, E071, E091, E092, E093, E095, E097
- **Contrato:** tabela `embarque_registro` e domínios `tipo_bl` e `origem_valor` (`plano/contrato/dados_04_inteligencia.md`); domínio `modal` (`plano/contrato/dados_02_referencia.md`); grupo G11 (`plano/contrato/permissoes.md`); `pesquisa/03_plataformas_de_dados_de_comercio.md`, seções 4 e A
- **Arquivos:** `supabase/migrations/<carimbo>_embarque_registro.sql`, `supabase/rollbacks/<carimbo>_revert_embarque_registro.sql`, `supabase/tests/embarque_registro.test.sql`

**O que fazer**
1. Crie `public.embarque_registro` com as colunas do contrato e as padrão, sem cancelamento. Chaves: `fonte_id` → `fonte_dados`, `execucao_id` → `fonte_execucao`, `item_bruto_id` → `fonte_item_bruto` com `ON DELETE SET NULL`, `pais_reportante_id` e `pais_origem_id` → `pais`, `importador_id` → `importador_nacional`, `fornecedor_id` → `fornecedor_exterior`, `porto_origem_id` e `porto_destino_id` → `local_logistico`.
2. Declare `preco_por_kg_usd` como coluna gerada: `numeric(14,4) GENERATED ALWAYS AS (CASE WHEN valor_usd IS NOT NULL AND COALESCE(NULLIF(peso_liquido_kg, 0), NULLIF(peso_bruto_kg, 0)) IS NOT NULL THEN round(valor_usd / COALESCE(NULLIF(peso_liquido_kg, 0), NULLIF(peso_bruto_kg, 0)), 4) END) STORED`.
3. Crie os `CHECK` de domínio de `tipo_bl`, `modal` (aceita nulo) e `origem_valor`, e o de `fcl_lcl` (`fcl` ou `lcl`, aceita nulo).
4. Crie as restrições de regra: `ck_embarque_registro_ncm` (`ncm_codigo IS NULL OR (ncm_codigo ~ '^[0-9]{2,8}$' AND ncm_digitos = length(ncm_codigo))`); `ck_embarque_registro_valor` (`(origem_valor = 'ausente') = (valor_total IS NULL AND valor_usd IS NULL)`); `ck_embarque_registro_cnpj` (`importador_cnpj IS NULL OR importador_cnpj ~ '^[0-9A-Z]{14}$'`); `ck_embarque_registro_numeros` (`quantidade`, `volumes`, `peso_bruto_kg`, `peso_liquido_kg`, `teus`, `valor_total`, `valor_usd` e `frete_usd` nulos ou maiores ou iguais a zero); `ck_embarque_registro_hash` (`hash_dedup ~ '^[0-9a-f]{64}$'`).
5. Crie a função de gatilho `embarque_registro_preparar()` (`LANGUAGE plpgsql`, `SET search_path = public, pg_temp`) e o gatilho `trg_embarque_registro_preparar` (`BEFORE INSERT OR UPDATE OF hash_dedup, fonte_id, id_externo, data_registro, importador_nome_bruto, exportador_nome_bruto, ncm_codigo, ncm_digitos, codigo_hs, peso_bruto_kg, peso_liquido_kg, bl_numero`). A função grava `ncm_digitos := length(NEW.ncm_codigo)` quando há NCM e calcula `hash_dedup` pela fórmula dos detalhes, sempre, ignorando o valor recebido.
6. Crie a única `uq_embarque_registro_hash_dedup`, o índice único parcial `uq_embarque_registro_fonte_id_id_externo` em `(fonte_id, id_externo) WHERE id_externo IS NOT NULL` e os índices do contrato: `idx_embarque_registro_importador_id_data_registro` em `(importador_id, data_registro DESC)`; `idx_embarque_registro_fornecedor_id_data_registro` em `(fornecedor_id, data_registro DESC)`; `idx_embarque_registro_ncm_codigo`; `idx_embarque_registro_data_registro`; `idx_embarque_registro_descricao_produto_busca` `USING gin (to_tsvector('portuguese'::regconfig, coalesce(descricao_produto, '')))`.
7. Crie os índices de apoio às funções da F12: `idx_embarque_registro_fonte_id_data_registro`; `idx_embarque_registro_item_bruto_id` (`WHERE item_bruto_id IS NOT NULL`); `idx_embarque_registro_importador_norm_pendente` em `(normalizar_nome_empresa(importador_nome_bruto)) WHERE importador_id IS NULL`; `idx_embarque_registro_exportador_norm_pendente` em `(normalizar_nome_empresa(exportador_nome_bruto)) WHERE fornecedor_id IS NULL AND exportador_nome_bruto IS NOT NULL`.
8. Ligue os gatilhos padrão e a RLS. Privilégios: `authenticated` recebe só `GRANT SELECT`; `service_role` recebe `GRANT ALL`. Crie duas políticas: a restritiva de empresa e `embarque_registro_leitura` (todos da empresa).
9. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Fórmula do `hash_dedup` (contrato: `sha256(fonte|data|importador_norm|exportador_norm|ncm|peso|bl)`), em hexadecimal minúsculo: `encode(sha256(convert_to(concat_ws('|', fonte_id::text, to_char(data_registro, 'YYYY-MM-DD'), coalesce(normalizar_nome_empresa(importador_nome_bruto), ''), coalesce(normalizar_nome_empresa(exportador_nome_bruto), ''), coalesce(ncm_codigo, regexp_replace(codigo_hs, '\D', '', 'g'), ''), coalesce(trim_scale(coalesce(peso_bruto_kg, peso_liquido_kg))::text, ''), coalesce(upper(regexp_replace(bl_numero, '[^A-Za-z0-9]', '', 'g')), '')), 'UTF8')), 'hex')`. Os sete campos entram sempre, vazios quando faltam, para as posições não mudarem.
- A fonte entra na fórmula porque o mesmo embarque visto por duas fontes fica em duas linhas, uma por fonte; as contagens nunca somam fontes diferentes.
- Essa fórmula vale só para registro sem `id_externo`. Com `id_externo`, quem identifica a linha é `(fonte_id, id_externo)`, e o gatilho grava em `hash_dedup` o sha256 de `<fonte_id>|id|<id_externo>`. Sem isso, dois embarques diferentes do mesmo dia, do mesmo par e sem BL colidiriam no hash, e o segundo seria recusado mesmo com identificador próprio.
- A fórmula mora só no gatilho. Conector e função não a repetem: mandam qualquer texto em `hash_dedup` (a coluna é obrigatória). Registro com `id_externo` usa `ON CONFLICT (fonte_id, id_externo) WHERE id_externo IS NOT NULL DO UPDATE` (o reenvio corrige a linha); sem ele, `ON CONFLICT (hash_dedup) DO NOTHING`.
- `item_bruto_id` usa `ON DELETE SET NULL` porque o item bruto processado é apagado depois de 180 dias (`rotina_limpar_infra`, E191) e o embarque fica. Com `RESTRICT`, a limpeza falharia.
- Importador ou exportador que a fonte dá como "provável" (Logcomex) é gravado com `provavel_importador` ou `provavel_exportador` em `campos_ausentes`; a tela mostra o selo "provável".
- Gravação só por função ou conector (grupo G11): `authenticated` não tem `INSERT`, `UPDATE` nem `DELETE`. Como não há usuário, quem grava informa `tenant_id` (regra comum 8). O `DELETE` só existe para a chave de serviço e só é usado ao desfazer a importação de um arquivo (E261).
- `preco_por_kg_usd` usa o peso líquido quando existe e o bruto quando não. Coluna gerada não aceita valor: quem grava não a envia.
- O nome bruto nunca é sobrescrito: `importador_nome_bruto`, `exportador_nome_bruto`, `fabricante_nome_bruto`, `notify_nome_bruto` e `agente_carga_nome_bruto` ficam como a fonte mandou; o vínculo vai em `importador_id` e `fornecedor_id` (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção A, regra de modelagem).
- `ncm_codigo` guarda só dígitos, de 2 a 8, e `ncm_digitos` diz quantos vieram: o conhecimento marítimo pode trazer NCM de 4 dígitos (mesma pesquisa, seção 4). `codigo_hs` guarda o código como a fonte escreveu.
- Valor sem moeda é aceito: o 52wmb mostra valor por quilo sem dizer a moeda (`HISTORICO.md`, seção "Ranking para o dado de quem importa de quem"). Nesse caso grava-se `valor_total`, `valor_usd` fica nulo, `origem_valor` não é `ausente` e `moeda_codigo` entra em `campos_ausentes`.
- O índice de texto usa a configuração `portuguese` sem `unaccent`, porque expressão de índice tem de ser imutável. Escreva a expressão no `COMMENT ON INDEX`: quem busca usa a mesma expressão.
- Casos do teste, como `service_role` e com `tenant_id` informado. A fonte de teste é criada com `id = '00000000-0000-4000-8000-000000000099'`, para o hash ser conferível. Feliz: o embarque real da HWJ (`HISTORICO.md`): `data_registro = '2018-07-21'`, `importador_nome_bruto = 'H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda'`, `exportador_nome_bruto = 'Xiamen Real Supply Chain Management Co., Ltd.'`, `porto_origem_bruto = 'NINGBO'`, `peso_bruto_kg = 18720`, `volumes = 506`, `origem_valor = 'ausente'`. O `hash_dedup` gravado é o sha256 de `00000000-0000-4000-8000-000000000099|2018-07-21|HWJ COMERCIO E IMPORTACAO E EXPORTACAO DE VESTUARIOS E PRESENTES|XIAMEN REAL SUPPLY CHAIN MANAGEMENT||18720|`, que é `1aa4c567e1fcdda9708d1beec2edbb202cad615e4c8e6603927bd50da1b86e55`, e `preco_por_kg_usd` é nulo. Segundo caso feliz: `valor_usd = 1000`, `peso_liquido_kg = 400`, `origem_valor = 'declarado'` dá `preco_por_kg_usd = 2.5000`. Terceiro: o mesmo embarque da HWJ em outra fonte entra como segunda linha. Quarto: dois registros iguais em tudo, sem BL, com `id_externo` `EXT-1` e `EXT-2` entram os dois. Quinto: apagar o item bruto de um embarque deixa `item_bruto_id` nulo e a linha fica. Recusas: o mesmo `id_externo` na mesma fonte (`23505`); o mesmo embarque com os nomes escritos `H W J COMERCIO E IMPORTACAO E EXPORTACAO DE VESTUARIOS E PRESENTES LTDA.` e `XIAMEN REAL SUPPLY CHAIN MANAGEMENT CO LTD` (`23505`); informar `preco_por_kg_usd` (`428C9`); `origem_valor = 'declarado'` sem valor (`23514`); `ncm_codigo = '4202.92.00'` (`23514`); `tipo_bl = 'filho'` (`23514`); comprador insere (`42501`). Comprador lê a linha.

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão, e `preco_por_kg_usd` é coluna gerada.
- [ ] O gatilho calcula `hash_dedup` e `ncm_digitos`, e o hash do embarque de teste é o valor acima.
- [ ] As duas unicidades (`hash_dedup`; `fonte_id` com `id_externo`) e os cinco índices do contrato existem.
- [ ] Os quatro índices de apoio do passo 7 existem.
- [ ] `authenticated` tem só `SELECT` na tabela, e há duas políticas.
- [ ] O teste cobre os cinco casos felizes e todas as recusas.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select count(*) from pg_indexes where schemaname = 'public' and tablename = 'embarque_registro';
```
Esperado: 12 (chave primária, as duas únicas, cinco do contrato e quatro de apoio).
```sql
select attgenerated from pg_attribute where attrelid = 'public.embarque_registro'::regclass and attname = 'preco_por_kg_usd';
```
Esperado: `s`.
```sql
select has_table_privilege('authenticated', 'public.embarque_registro', 'INSERT');
```
Esperado: `f`.

**Não fazer**
- Não criar `processar_itens_brutos` (E186), `resolver_entidade` (E187) nem `consolidar_relacoes_comerciais` (E188).
- Não tirar a fonte da fórmula do hash nem mudar a ordem dos campos: a fórmula é a do contrato.
- Não criar colunas de cancelamento nem dar `DELETE` a `authenticated`.
- Não importar embarques reais (E503).

### E100 — Criar resolucao_entidade_fila
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E091, E097, E098
- **Contrato:** tabela `resolucao_entidade_fila` e domínio `status_resolucao` (`plano/contrato/dados_04_inteligencia.md`); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_resolucao_entidade_fila.sql`, `supabase/rollbacks/<carimbo>_revert_resolucao_entidade_fila.sql`, `supabase/tests/resolucao_entidade_fila.test.sql`

**O que fazer**
1. Crie `public.resolucao_entidade_fila` com as colunas do contrato e as padrão, sem cancelamento. Chave `fonte_id` → `fonte_dados`.
2. Crie o `CHECK` de `tipo` com os quatro valores do contrato (`importador`, `fornecedor`, `porto`, `parceiro`) e o de domínio de `status`.
3. Ligue o gatilho `trg_resolucao_entidade_fila_normalizar` (`BEFORE INSERT OR UPDATE`), com a função `preencher_nome_normalizado()` criada na E098, e crie `ck_resolucao_entidade_fila_nome_normalizado` (`nome_normalizado <> ''`).
4. Crie a unicidade do contrato com nulos iguais: `CONSTRAINT uq_resolucao_entidade_fila_tipo_nome_normalizado_fonte_id UNIQUE NULLS NOT DISTINCT (tipo, nome_normalizado, fonte_id)`.
5. Crie as restrições de regra: `ck_resolucao_entidade_fila_numeros` (`similaridade IS NULL OR similaridade BETWEEN 0 AND 1`, e `registros_afetados >= 0`); `ck_resolucao_entidade_fila_resolvido` (`status NOT IN ('confirmado', 'criado_novo') OR resolvido_id IS NOT NULL`).
6. Crie o índice do contrato `idx_resolucao_entidade_fila_status_registros_afetados` em `(status, registros_afetados DESC)`.
7. Ligue os gatilhos padrão, a RLS e os privilégios. Crie quatro políticas: a restritiva de empresa; `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`.
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Grupo G11. Não há cancelamento: o nome que não deve ser ligado a nada recebe `status = 'ignorado'` ou `rejeitado`.
- `sugestao_id` e `resolvido_id` não têm chave estrangeira: o alvo depende de `tipo`. Escreva no `COMMENT ON COLUMN`: `importador` aponta para `importador_nacional`, `fornecedor` para `fornecedor_exterior`, `porto` para `local_logistico` e `parceiro` para `parceiro`.
- A unicidade usa `NULLS NOT DISTINCT` porque `fonte_id` aceita nulo: sem isso o mesmo nome sem fonte entraria várias vezes.
- Quem enche a fila é `processar_itens_brutos` (E186) e o conector da Anatel (E242); quem resolve é `resolver_entidade` e quem desfaz é `desfazer_resolucao` (E187). A política de escrita direta existe porque a matriz G11 a dá, mas a tela (E397) só chama as funções.
- A fila é ordenada por `registros_afetados`, do maior para o menor: resolve-se primeiro o nome que destrava mais embarques.
- `similaridade` é o resultado de `similarity()` do `pg_trgm`, de 0 a 1, com quatro casas.
- Sem sessão, quem grava informa `tenant_id` (regra comum 8).
- Casos do teste. Feliz: entra `tipo = 'fornecedor'`, `nome_bruto = 'Baitaixing Supply Chain Co. Ltd.'`, `registros_afetados = 42`; `nome_normalizado` sai `BAITAIXING SUPPLY CHAIN` e `status` nasce `pendente`. Recusas: `BAITAIXING SUPPLY CHAIN CO., LTD` do mesmo tipo e da mesma fonte (`23505`); o mesmo com `fonte_id` nulo nas duas linhas (`23505`); `similaridade = 1.2` (`23514`); `status = 'confirmado'` sem `resolvido_id` (`23514`); `tipo = 'navio'` (`23514`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão, sem colunas de cancelamento.
- [ ] `nome_normalizado` é calculado pelo gatilho com a função da E098.
- [ ] A unicidade trata `fonte_id` nulo como igual.
- [ ] O índice do contrato existe.
- [ ] Existem quatro políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select indnullsnotdistinct from pg_index
where indexrelid = 'public.uq_resolucao_entidade_fila_tipo_nome_normalizado_fonte_id'::regclass;
```
Esperado: `t`.
```sql
select count(*) from pg_policies where tablename = 'resolucao_entidade_fila';
```
Esperado: 4.

**Não fazer**
- Não criar `resolver_entidade`, `desfazer_resolucao` nem `mesclar_fornecedores` (E187).
- Não criar chave estrangeira em `sugestao_id` nem em `resolvido_id`.
- Não calcular sugestão nem semelhança por gatilho: quem sugere é a E186.

### E101 — Criar relacao_comercial (camada ouro)
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E071, E091, E095
- **Contrato:** tabela `relacao_comercial` (`plano/contrato/dados_04_inteligencia.md`); função `consolidar_relacoes_comerciais` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_relacao_comercial.sql`, `supabase/rollbacks/<carimbo>_revert_relacao_comercial.sql`, `supabase/tests/relacao_comercial.test.sql`

**O que fazer**
1. Crie `public.relacao_comercial` com as colunas do contrato e as padrão, sem cancelamento.
2. Crie as chaves `importador_id` → `importador_nacional`, `fornecedor_id` → `fornecedor_exterior` e `fonte_principal_id` → `fonte_dados`, e a única `uq_relacao_comercial_importador_id_fornecedor_id`.
3. Crie `ck_relacao_comercial_numeros`: `qtd_embarques >= 0`; `peso_total_kg` e `valor_total_usd` nulos ou maiores ou iguais a zero; `participacao_embarques_pct` e `participacao_valor_pct` nulas ou entre 0 e 100.
4. Crie `ck_relacao_comercial_datas`: `primeiro_embarque IS NULL OR ultimo_embarque IS NULL OR primeiro_embarque <= ultimo_embarque`.
5. Crie `ck_relacao_comercial_json`: `jsonb_typeof(ncms_principais) = 'array' AND jsonb_typeof(portos_origem) = 'array' AND jsonb_typeof(serie_mensal) = 'array' AND jsonb_typeof(contagem_por_fonte) = 'object'`.
6. Crie os índices `idx_relacao_comercial_fornecedor_id` e `idx_relacao_comercial_fonte_principal_id`.
7. Ligue os gatilhos padrão e a RLS. Privilégios: `authenticated` recebe só `GRANT SELECT`; `service_role` recebe `GRANT ALL`. Crie duas políticas: a restritiva de empresa e `relacao_comercial_leitura` (todos da empresa).
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Ninguém edita esta tabela à mão. Ela é recalculada pela função `consolidar_relacoes_comerciais` (E188) a partir de `embarque_registro`. Por isso `authenticated` não tem `INSERT`, `UPDATE` nem `DELETE`, e não há política de escrita.
- Há uma linha por par importador e fornecedor. Quando um par deixa de existir (por exemplo, depois de desfazer uma resolução de nome), quem remove ou zera a linha é a função da E188, que roda como dona.
- As fontes divergem na contagem de fornecedores e de embarques (`HISTORICO.md`: 3, 13 e 19 fornecedores da XBZ conforme a base). `contagem_por_fonte` guarda o número de cada fonte lado a lado, e `fontes` lista os códigos de `fonte_dados`. A tela mostra os números por fonte e não soma (`plano/contrato/telas_2_inteligencia_fornecedores.md`, tela `/inteligencia/importadores/:id`).
- `fonte_principal_id` é a fonte com mais registros do par no período. `qtd_embarques`, `peso_total_kg` e `valor_total_usd` vêm só dela: fontes diferentes nunca são somadas. Escreva isso no comentário das quatro colunas.
- Formatos dos campos JSON, como no contrato: `ncms_principais` é `[{ncm, embarques, peso, valor}]`; `serie_mensal` é `[{mes, embarques, peso, valor}]`; `portos_origem` é lista; `contagem_por_fonte` é objeto com o código da fonte como chave.
- `ativa_ultimos_12m` e `recalculada_em` são gravados pela função; não crie gatilho para eles.
- Sem sessão, quem grava informa `tenant_id` (regra comum 8).
- Casos do teste, como dono do banco. Feliz: o par XBZ e Yiwu Higift do estudo, com `qtd_embarques = 1242`, `participacao_embarques_pct = 74.73`, `fontes = '{wmb52}'`, `fonte_principal_id` da fonte `wmb52` de teste e `contagem_por_fonte = '{"wmb52": 1242}'`; comprador e leitor leem a linha. Recusas: o mesmo par de novo (`23505`); `participacao_valor_pct = 120` (`23514`); `serie_mensal = '{}'` (`23514`); `ultimo_embarque` anterior a `primeiro_embarque` (`23514`); comprador insere (`42501`); administrador altera (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão.
- [ ] O par `(importador_id, fornecedor_id)` é único.
- [ ] As três restrições de regra existem.
- [ ] `authenticated` tem só `SELECT`; nenhum papel logado insere nem altera.
- [ ] Existem duas políticas: a de empresa e a de leitura.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select has_table_privilege('authenticated', 'public.relacao_comercial', 'SELECT') as le,
       has_table_privilege('authenticated', 'public.relacao_comercial', 'INSERT') as insere,
       has_table_privilege('authenticated', 'public.relacao_comercial', 'UPDATE') as altera;
```
Esperado: `t`, `f`, `f`.
```sql
select count(*) from pg_policies where tablename = 'relacao_comercial';
```
Esperado: 2.

**Não fazer**
- Não criar `consolidar_relacoes_comerciais` nem `comparar_periodos_importador` (E188).
- Não criar gatilho em `embarque_registro` que atualize esta tabela a cada linha.
- Não criar as visões `vw_importador_fornecedores` e `vw_matriz_importador_fornecedor` (E196).

### E102 — Criar fornecedor_classe_evidencia
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E071, E091
- **Contrato:** tabela `fornecedor_classe_evidencia` e domínio `tipo_evidencia_classe` (`plano/contrato/dados_04_inteligencia.md`); grupo G07 (`plano/contrato/permissoes.md`); `pesquisa/03_plataformas_de_dados_de_comercio.md`, seção C
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_classe_evidencia.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_classe_evidencia.sql`, `supabase/tests/fornecedor_classe_evidencia.test.sql`

**O que fazer**
1. Crie `public.fornecedor_classe_evidencia` com as colunas do contrato e as padrão, com cancelamento.
2. Crie as chaves `fornecedor_id` → `fornecedor_exterior`, `fonte_id` → `fonte_dados` e `anexo_id` → `anexo`.
3. Crie o `CHECK` de domínio de `tipo`, o de `aponta_para` com os quatro valores do contrato (`fabrica`, `trading`, `agente_de_carga`, `neutro`) e `ck_fornecedor_classe_evidencia_peso` (`peso BETWEEN -5 AND 5`).
4. Crie `ck_fornecedor_classe_evidencia_sinal`: `(aponta_para = 'fabrica' AND peso > 0) OR (aponta_para IN ('trading', 'agente_de_carga') AND peso < 0) OR (aponta_para = 'neutro' AND peso = 0)`.
5. Crie `ck_fornecedor_classe_evidencia_descricao` (`btrim(descricao) <> ''`) e `ck_fornecedor_classe_evidencia_url` (`fonte_url IS NULL OR fonte_url ~* '^https?://'`).
6. Crie o índice do contrato `idx_fornecedor_classe_evidencia_fornecedor_id`.
7. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07, com a exceção da matriz: `_leitura`, todos da empresa; `_insercao`, `buyer`, `coordinator`, `admin` e `assistente` (o assistente cria evidência); `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`. Na `_insercao`, acrescente ao `WITH CHECK`: `AND (registrado_por IS NULL OR registrado_por = (SELECT auth.uid()))`.
- Convenção de sinal: a classe do fornecedor é a soma dos pesos. Evidência de fábrica soma (1 a 5), evidência de trading ou de agente de carga subtrai (-1 a -5) e evidência neutra vale 0. O `CHECK` do passo 4 garante isso. Escreva a convenção no `COMMENT ON COLUMN` de `peso`.
- Nenhum sinal isolado decide, e o estado `indefinido` é aceito (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção C). Esta etapa não soma nem muda `fornecedor_exterior.classe`: quem faz isso é `recalcular_classe_fornecedor` (E189).
- Nome com "Trading", "Import & Export" ou "Supply Chain" é sinal de peso baixo (a mesma seção C chama de heurística sem fonte). Capital social não é evidência.
- Evidência cancelada sai da soma: a função da E189 considera só linhas com `cancelado_em IS NULL`.
- `automatica = true` marca a evidência criada por regra (`gerar_evidencias_automaticas`, E189) ou por conector; a de pessoa tem `registrado_por`.
- Casos do teste, com evidências reais do estudo (`HISTORICO.md`, seção "Exportadores: fábrica ou trading"). Feliz: para a Dongguan Chuangyizhe, `tipo = 'anatel_fabricante'`, `aponta_para = 'fabrica'`, `peso = 5`, `descricao = 'Fabricante em 6 homologações Anatel da Liu Jiapei, dezembro de 2026'`; para a Yiwu Higift, `tipo = 'registro_empresarial'`, `aponta_para = 'trading'`, `peso = -4`, `descricao = 'Ramo registrado: atacado'`; assistente insere uma evidência `nome_razao_social`, `trading`, `peso = -1`. Recusas: `aponta_para = 'trading'` com `peso = 3` (`23514`); `peso = 6` (`23514`); `tipo = 'capital_social'` (`23514`); `aponta_para = 'neutro'` com `peso = 1` (`23514`); assistente altera evidência (a alteração não atinge linha nenhuma); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] O `CHECK` de `tipo` tem os catorze valores do domínio.
- [ ] A restrição de sinal recusa peso com sinal contrário a `aponta_para`.
- [ ] A política de criar aceita `assistente`; a de alterar não.
- [ ] O teste usa as três evidências do caso feliz e cobre as seis recusas.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select pg_get_constraintdef(oid) from pg_constraint where conname = 'ck_fornecedor_classe_evidencia_sinal';
```
Esperado: a expressão do passo 4.
```sql
select count(*) from pg_policies where tablename = 'fornecedor_classe_evidencia';
```
Esperado: 5.

**Não fazer**
- Não criar `recalcular_classe_fornecedor` nem `gerar_evidencias_automaticas` (E189).
- Não criar gatilho que recalcule a classe a cada evidência.
- Não carregar as evidências do estudo (E499).

### E103 — Criar homologacao_anatel
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E016, E017, E018, E025, E071, E092, E095
- **Contrato:** tabela `homologacao_anatel` (`plano/contrato/dados_04_inteligencia.md`); grupo G11 (`plano/contrato/permissoes.md`); `pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A14
- **Arquivos:** `supabase/migrations/<carimbo>_homologacao_anatel.sql`, `supabase/rollbacks/<carimbo>_revert_homologacao_anatel.sql`, `supabase/tests/homologacao_anatel.test.sql`

**O que fazer**
1. Crie `public.homologacao_anatel` com as colunas do contrato e as padrão, sem cancelamento.
2. Crie as chaves `importador_id` → `importador_nacional`, `fornecedor_id` → `fornecedor_exterior` e `execucao_id` → `fonte_execucao`.
3. Crie `uq_homologacao_anatel_numero_homologacao`.
4. Crie `ck_homologacao_anatel_cnpj` (`solicitante_cnpj ~ '^[0-9A-Z]+$'`) e `ck_homologacao_anatel_fabricante` (`btrim(fabricante_nome) <> ''`).
5. Crie os índices do contrato: `idx_homologacao_anatel_solicitante_cnpj`, `idx_homologacao_anatel_fornecedor_id` e `idx_homologacao_anatel_fabricante_nome_trgm` (`USING gin (fabricante_nome gin_trgm_ops)`); mais `idx_homologacao_anatel_importador_id`.
6. Ligue os gatilhos padrão e a RLS. Privilégios: `authenticated` recebe só `GRANT SELECT`; `service_role` recebe `GRANT ALL`. Crie duas políticas: a restritiva de empresa e `homologacao_anatel_leitura` (todos da empresa).
7. Escreva nos `COMMENT ON COLUMN` de qual coluna do arquivo da Anatel cada campo vem (lista nos detalhes).
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Gravação só por função ou conector (grupo G11): quem grava é o conector da Anatel (E242), com a chave de serviço e `tenant_id` informado: a empresa de `empresa_padrao_rotinas` (regra comum 8). O botão de vincular fornecedor da tela não altera a tabela direto: passa pela fila de nomes.
- Colunas do arquivo aberto, conforme `pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A14: "Data da Homologação" → `data_homologacao`; "Número de Homologação" → `numero_homologacao`; "Nome do Solicitante" → `solicitante_nome`; "CNPJ do Solicitante" → `solicitante_cnpj`; "Nome do Fabricante" → `fabricante_nome`; "Modelo" → `modelo`; "Nome Comercial" → `nome_comercial`; "Tipo do Produto" → `tipo_produto`; "País do Fabricante" → `fabricante_pais`. `validade` e `categoria` não vêm no arquivo e ficam nulas.
- `solicitante_cnpj` guarda só letras e dígitos, sem pontuação. Não valide dígito verificador nem tamanho: o dado é da fonte.
- `fabricante_nome` fica como a Anatel escreveu. O vínculo com o cadastro vai em `fornecedor_id`, preenchido por semelhança de nome pelo conector ou pela fila de nomes; por isso o índice de trigramas.
- Cada linha liga um CNPJ brasileiro a um fabricante estrangeiro: é evidência oficial de fábrica. A evidência em `fornecedor_classe_evidencia` é criada pelo conector (E242) e pela E189, não aqui.
- O arquivo tem cerca de 160 mil linhas (mesma ficha A14). Não crie índice além dos listados.
- Casos do teste, como `service_role`, com homologações reais do estudo (`HISTORICO.md`, seção "Homologações Anatel da Liu Jiapei"). Feliz: `numero_homologacao = '133602618100'`, `data_homologacao = '2026-12-15'`, `solicitante_cnpj = '01863445000168'`, `solicitante_nome = 'LIU JIAPEI PRESENTES LTDA'`, `fabricante_nome = 'Dongguan Chuangyizhe Technology Co., Ltd.'`, `modelo = '04061/CLWXC008'`, `tipo_produto = 'Carregador indutivo para celular'`; segunda linha com `numero_homologacao = '133212618100'` e `modelo = '04363/CLKG01'`; a busca `WHERE fabricante_nome % 'Dongguan Chuangyizhe Technology'` devolve as duas; comprador lê. Recusas: `numero_homologacao` repetido (`23505`); `solicitante_cnpj = '01.863.445/0001-68'` (`23514`); `fabricante_nome` em branco (`23514`); comprador insere (`42501`); comprador altera `fornecedor_id` (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão.
- [ ] `numero_homologacao` é único.
- [ ] Os três índices do contrato e o de `importador_id` existem.
- [ ] Os comentários das colunas dizem de qual coluna do arquivo cada campo vem.
- [ ] `authenticated` tem só `SELECT`, e há duas políticas.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select indexname from pg_indexes where tablename = 'homologacao_anatel' order by 1;
```
Esperado: a chave primária, os quatro índices do passo 5 e `uq_homologacao_anatel_numero_homologacao`.
```sql
select has_table_privilege('authenticated', 'public.homologacao_anatel', 'UPDATE');
```
Esperado: `f`.

**Não fazer**
- Não baixar nem ler o arquivo da Anatel (E242).
- Não criar evidência de classe nem linha na fila de nomes por gatilho.
- Não acrescentar coluna para "Situação do Requerimento": o contrato não tem (ver o fim do arquivo).

### E104 — Criar preco_referencia_ncm
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041, E091
- **Contrato:** tabela `preco_referencia_ncm` (`plano/contrato/dados_04_inteligencia.md`); grupo G11 (`plano/contrato/permissoes.md`); `pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A1
- **Arquivos:** `supabase/migrations/<carimbo>_preco_referencia_ncm.sql`, `supabase/rollbacks/<carimbo>_revert_preco_referencia_ncm.sql`, `supabase/tests/preco_referencia_ncm.test.sql`

**O que fazer**
1. Crie `public.preco_referencia_ncm` com as colunas do contrato e as padrão, sem cancelamento.
2. Crie as chaves `pais_origem_id` → `pais`, `uf_id` → `uf` e `fonte_id` → `fonte_dados`, e o `CHECK` de `origem` com os quatro valores do contrato (`comexstat`, `comtrade`, `embarques`, `outro`).
3. Crie a unicidade do contrato com nulos iguais: `CONSTRAINT uq_preco_referencia_ncm_chave UNIQUE NULLS NOT DISTINCT (ncm_codigo, pais_origem_id, ano_mes, via, uf_id, urf, origem)`.
4. Crie `ck_preco_referencia_ncm_ncm` (`ncm_codigo ~ '^[0-9]{2,8}$'`) e `ck_preco_referencia_ncm_mes` (`EXTRACT(DAY FROM ano_mes) = 1`).
5. Crie `ck_preco_referencia_ncm_numeros`: `valor_fob_usd`, `frete_usd`, `seguro_usd`, `peso_liquido_kg`, `quantidade_estatistica`, `preco_medio_kg_usd` e `preco_medio_unid_usd` nulos ou maiores ou iguais a zero.
6. Crie o índice `idx_preco_referencia_ncm_ncm_codigo_ano_mes` em `(ncm_codigo, ano_mes)`.
7. Ligue os gatilhos padrão e a RLS. Privilégios: `authenticated` recebe só `GRANT SELECT`; `service_role` recebe `GRANT ALL`. Crie duas políticas: a restritiva de empresa e `preco_referencia_ncm_leitura` (todos da empresa).
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Gravação só por função ou conector (grupo G11): o conector do Comex Stat (E239), o do UN Comtrade (E240) e o cálculo a partir dos embarques. Cada um grava a própria `origem`: `comexstat`, `comtrade` e `embarques`. Sem sessão, quem grava informa `tenant_id`, com a empresa de `empresa_padrao_rotinas` (regra comum 8).
- A unicidade usa `NULLS NOT DISTINCT` porque `via`, `uf_id` e `urf` aceitam nulo: sem isso a recarga do mesmo mês duplicaria linhas. A recarga usa `ON CONFLICT` nessa restrição.
- `ano_mes` é sempre o primeiro dia do mês.
- De onde vem cada número do Comex Stat (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A1): `valor_fob_usd` de `metricFOB`; `peso_liquido_kg` de `metricKG`; `quantidade_estatistica` de `metricStatistic`; `frete_usd` de `metricFreight`; `seguro_usd` de `metricInsurance`. Escreva isso nos comentários das colunas.
- `preco_medio_kg_usd` é o FOB dividido pelo peso líquido, e `preco_medio_unid_usd` é o FOB dividido pela quantidade estatística. São colunas comuns, calculadas por quem grava; não as declare como geradas.
- A estatística oficial é agregada e não identifica empresa (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 4). Escreva isso no `COMMENT ON TABLE`.
- `ncm_codigo` guarda só dígitos, sem ponto.
- Casos do teste, como `service_role`. Feliz: NCM `42029200` (o das bolsas e mochilas do estudo), país China, `ano_mes = '2026-11-01'`, `origem = 'comexstat'`, com valores de teste (`valor_fob_usd = 100000`, `peso_liquido_kg = 40000`, `preco_medio_kg_usd = 2.5`); comprador e leitor leem. Recusas: a mesma chave de novo, com `via`, `uf_id` e `urf` nulos (`23505`); `ano_mes = '2026-11-15'` (`23514`); `ncm_codigo = '4202.92.00'` (`23514`); `origem = 'estimado'` (`23514`); `valor_fob_usd = -1` (`23514`); comprador insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão.
- [ ] A unicidade de sete colunas existe e trata nulo como igual.
- [ ] `ano_mes` só aceita dia 1.
- [ ] `preco_medio_kg_usd` e `preco_medio_unid_usd` não são colunas geradas.
- [ ] `authenticated` tem só `SELECT`, e há duas políticas.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select indnullsnotdistinct from pg_index where indexrelid = 'public.uq_preco_referencia_ncm_chave'::regclass;
```
Esperado: `t`.
```sql
select count(*) from pg_attribute
where attrelid = 'public.preco_referencia_ncm'::regclass and attgenerated <> '';
```
Esperado: 0.

**Não fazer**
- Não consultar o Comex Stat nem o UN Comtrade (E239 e E240).
- Não criar `vw_preco_ncm_comparado` (E196).
- Não acrescentar valor ao `CHECK` de `origem`: a lista é a do contrato.

### E105 — Criar monitoramento e monitoramento_achado
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E071, E095
- **Contrato:** tabelas `monitoramento` e `monitoramento_achado` e domínios `tipo_monitoramento` e `tipo_achado` (`plano/contrato/dados_04_inteligencia.md`); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_monitoramento.sql`, `supabase/rollbacks/<carimbo>_revert_monitoramento.sql`, `supabase/tests/monitoramento.test.sql`

**O que fazer**
1. Crie `public.monitoramento` com as colunas do contrato e as padrão, com cancelamento. Chaves `importador_id` → `importador_nacional` e `fornecedor_id` → `fornecedor_exterior`; `CHECK` de domínio de `tipo`.
2. Crie `ck_monitoramento_alvo`, que exige o alvo de cada tipo: `(tipo = 'importador' AND importador_id IS NOT NULL) OR (tipo = 'fornecedor' AND fornecedor_id IS NOT NULL) OR (tipo = 'ncm' AND ncm_codigo IS NOT NULL) OR (tipo = 'palavra_chave' AND btrim(coalesce(palavra_chave, '')) <> '') OR (tipo = 'par_importador_fornecedor' AND importador_id IS NOT NULL AND fornecedor_id IS NOT NULL)`.
3. Crie `ck_monitoramento_ncm` (`ncm_codigo IS NULL OR ncm_codigo ~ '^[0-9]{2,8}$'`) e o índice `idx_monitoramento_ativo` em `(ativo) WHERE cancelado_em IS NULL`.
4. Crie `public.monitoramento_achado` com as colunas do contrato e as padrão, sem cancelamento. Chaves `monitoramento_id` → `monitoramento`, `importador_id` → `importador_nacional` e `fornecedor_id` → `fornecedor_exterior`; `CHECK` de domínio de `tipo`.
5. Crie `ck_monitoramento_achado_visto` (`(visto_por IS NULL) = (visto_em IS NULL)`) e `ck_monitoramento_achado_dados` (`jsonb_typeof(dados) = 'object'`).
6. Crie os índices `idx_monitoramento_achado_monitoramento_id_detectado_em` em `(monitoramento_id, detectado_em DESC)` (do contrato), `idx_monitoramento_achado_nao_visto` em `(detectado_em DESC) WHERE visto_em IS NULL` e `idx_monitoramento_achado_importador_id`.
7. Ligue os gatilhos padrão, a RLS e os privilégios nas duas tabelas. `monitoramento` tem as cinco políticas; `monitoramento_achado` tem quatro (sem a de cancelar).
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G11. `monitoramento`: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`. `monitoramento_achado`: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`.
- `fontes` é uma lista de `id` de `fonte_dados`. Coluna de lista não aceita chave estrangeira; escreva no comentário o que ela guarda.
- `frequencia_cron` nasce `0 6 * * 1` (segunda-feira, 6h), como no contrato. A rotina que roda os monitoramentos vencidos é a `monitoramentos-rodar` (E266); esta etapa não agenda nada.
- Os achados são criados pela rotina, com a chave de serviço e `tenant_id` informado (regra comum 8). A pessoa só marca como visto (`visto_por`, `visto_em`) e registra `acao_tomada`.
- Achado não é cancelado nem apagado: é o histórico do que mudou. Desligar um monitoramento é `ativo = false`.
- `dados` guarda os números que sustentam o achado (por exemplo, embarques antes e depois).
- O índice parcial dos não vistos serve ao contador de achados não vistos de `vw_importador_resumo` (E196).
- Casos do teste. Feliz: comprador cria o monitoramento "Fornecedores novos da XBZ", `tipo = 'importador'`, com o importador de teste; como `service_role`, entra um achado `fornecedor_novo` com `titulo = 'Baitaixing Supply Chain apareceu como fornecedor'`; o comprador marca como visto e grava `acao_tomada = 'virou cotação'`. Recusas: `tipo = 'importador'` sem `importador_id` (`23514`); `tipo = 'par_importador_fornecedor'` só com o importador (`23514`); achado com `tipo = 'boato'` (`23514`); `visto_em` preenchido sem `visto_por` (`23514`); leitor cria monitoramento (`42501`); assistente marca achado como visto (a alteração não atinge linha nenhuma).

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato e as padrão; só `monitoramento` tem cancelamento.
- [ ] `ck_monitoramento_alvo` recusa monitoramento sem o alvo do tipo.
- [ ] O padrão de `frequencia_cron` é `0 6 * * 1`.
- [ ] Os três índices do achado existem, um deles parcial.
- [ ] `monitoramento` tem cinco políticas e `monitoramento_achado` tem quatro.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select tablename, count(*) from pg_policies where tablename in ('monitoramento', 'monitoramento_achado') group by 1 order by 1;
```
Esperado: `monitoramento` 5, `monitoramento_achado` 4.
```sql
select column_default from information_schema.columns where table_name = 'monitoramento' and column_name = 'frequencia_cron';
```
Esperado: `'0 6 * * 1'::text`.

**Não fazer**
- Não criar a rotina `monitoramentos-rodar` (E266) nem a regra de alerta `FORNECEDOR_NOVO_DETECTADO` (E217).
- Não enviar notificação por gatilho ao inserir achado (E275).
- Não criar chave estrangeira para os itens de `fontes` nem de `notificar_usuarios`.

### E106 — Criar layout_importacao
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E091
- **Contrato:** tabela `layout_importacao` (`plano/contrato/dados_04_inteligencia.md`); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_layout_importacao.sql`, `supabase/rollbacks/<carimbo>_revert_layout_importacao.sql`, `supabase/tests/layout_importacao.test.sql`

**O que fazer**
1. Crie `public.layout_importacao` com as colunas do contrato e as padrão, com cancelamento.
2. Crie a chave `fonte_id` → `fonte_dados`, o `CHECK` de `formato` com os três valores do contrato (`csv`, `xlsx`, `json`) e a única `uq_layout_importacao_fonte_id_nome`.
3. Crie `ck_layout_importacao_json`: `jsonb_typeof(mapeamento) = 'object' AND mapeamento <> '{}'::jsonb AND jsonb_typeof(transformacoes) = 'object'`.
4. Crie `ck_layout_importacao_csv` (`formato <> 'csv' OR separador IS NOT NULL`), `ck_layout_importacao_decimal` (`separador_decimal IN ('.', ',')`) e `ck_layout_importacao_cabecalho` (`linha_cabecalho >= 1`).
5. Crie o índice único parcial `uq_layout_importacao_padrao` em `(fonte_id) WHERE padrao AND cancelado_em IS NULL`.
6. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas.
7. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G11: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `mapeamento` é um objeto `{coluna_do_arquivo: campo_de_destino}`. O destino é o nome de uma coluna de `embarque_registro` que quem importa pode preencher: ficam de fora `id`, `tenant_id`, `hash_dedup`, `preco_por_kg_usd`, `importador_id`, `fornecedor_id` e as colunas de controle. O banco não confere os nomes; quem confere é a função de importação (E260). Escreva a regra no `COMMENT ON COLUMN`.
- `transformacoes` guarda regras por campo (por exemplo, tirar pontos do NCM ou converter tonelada em quilo); o formato das regras é definido na E260.
- Cada fonte tem no máximo um layout padrão ativo: o segundo é recusado com `23505`.
- `formato_data` é o formato das datas do arquivo (por exemplo `DD/MM/YYYY`); `codificacao` nasce `utf-8` e `separador_decimal` nasce `.`.
- O 52wmb não documenta o formato do arquivo exportado (`pesquisa/01_logcomex_e_52wmb.md`, seção "52wmb: API e exportação", marcado como NÃO VERIFICADO). Por isso esta etapa não cria layout nenhum: os layouts prontos entram na E262, depois de conferidos com um arquivo real.
- Casos do teste, com cabeçalhos de teste, não reais. Feliz: comprador cria o layout "Planilha de teste" da fonte `wmb52` de teste, `formato = 'csv'`, `separador = ';'`, `mapeamento = '{"Exportador": "exportador_nome_bruto", "Data": "data_registro", "NCM": "ncm_codigo", "Peso (kg)": "peso_bruto_kg"}'` e `padrao = true`. Recusas: segundo layout padrão da mesma fonte (`23505`); mesmo `nome` na mesma fonte (`23505`); `mapeamento = '{}'` (`23514`); `formato = 'csv'` sem separador (`23514`); `formato = 'pdf'` (`23514`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `(fonte_id, nome)` é único.
- [ ] Há no máximo um layout padrão ativo por fonte.
- [ ] `mapeamento` vazio é recusado.
- [ ] Existem cinco políticas na tabela.
- [ ] A migração não insere layout nenhum.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select indexdef from pg_indexes where indexname = 'uq_layout_importacao_padrao';
```
Esperado: índice único em `(fonte_id)` com o predicado `padrao AND cancelado_em IS NULL`.
```sql
select count(*) from layout_importacao;
```
Esperado: 0.

**Não fazer**
- Não criar os layouts do 52wmb, da Volza, da Logcomex e o genérico (E262).
- Não ler arquivo nem aplicar mapeamento (E260).
- Não inventar nome de coluna de arquivo de fonte: só entra depois de visto em arquivo real.

### E107 — Criar importacao_arquivo e importacao_arquivo_erro
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E091, E092, E095, E106
- **Contrato:** tabelas `importacao_arquivo` e `importacao_arquivo_erro` e domínio `status_importacao_arquivo` (`plano/contrato/dados_04_inteligencia.md`); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_importacao_arquivo.sql`, `supabase/rollbacks/<carimbo>_revert_importacao_arquivo.sql`, `supabase/tests/importacao_arquivo.test.sql`

**O que fazer**
1. Crie `public.importacao_arquivo` com as colunas do contrato e as padrão, sem cancelamento. Chaves: `fonte_id` → `fonte_dados`, `layout_id` → `layout_importacao`, `execucao_id` → `fonte_execucao`, `anexo_id` → `anexo`, `alvo_importador_id` → `importador_nacional`.
2. Crie o `CHECK` de domínio de `status` e o índice único parcial `uq_importacao_arquivo_fonte_id_hash_arquivo` em `(fonte_id, hash_arquivo) WHERE status <> 'desfeito'`.
3. Crie as restrições de regra: `ck_importacao_arquivo_hash` (`hash_arquivo ~ '^[0-9a-f]{64}$'`); `ck_importacao_arquivo_linhas` (as quatro contagens nulas ou maiores ou iguais a zero, e `coalesce(linhas_ok, 0) + coalesce(linhas_duplicadas, 0) + coalesce(linhas_com_erro, 0) <= linhas_total` quando `linhas_total` existe); `ck_importacao_arquivo_periodo` (`periodo_inicio IS NULL OR periodo_fim IS NULL OR periodo_inicio <= periodo_fim`); `ck_importacao_arquivo_fim` (`status NOT IN ('concluido', 'concluido_com_erros') OR concluido_em IS NOT NULL`).
4. Crie os índices `idx_importacao_arquivo_status` e `idx_importacao_arquivo_alvo_importador_id`.
5. Ligue os gatilhos padrão, a RLS e os privilégios. Crie quatro políticas: a restritiva de empresa; `_leitura`, todos da empresa; `_insercao` (com `AND enviado_por = (SELECT auth.uid())` no `WITH CHECK`) e `_alteracao`, `buyer`, `coordinator` e `admin`.
6. Crie `public.importacao_arquivo_erro`. A tabela é `[SEM PADRAO]`: `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`, as colunas do contrato e `created_at timestamptz NOT NULL DEFAULT now()`. Chave `importacao_id` → `importacao_arquivo` com `ON DELETE CASCADE`; `ck_importacao_arquivo_erro_linha` (`linha >= 1`); índice `idx_importacao_arquivo_erro_importacao_id_linha`.
7. Na tabela de erros: RLS ligada; `authenticated` recebe só `GRANT SELECT, INSERT`; duas políticas, `importacao_arquivo_erro_leitura` (`USING (EXISTS (SELECT 1 FROM importacao_arquivo i WHERE i.id = importacao_id))`) e `importacao_arquivo_erro_insercao` (`WITH CHECK` com `comex_papel_em(ARRAY['buyer','coordinator','admin']::app_role[])` e o mesmo `EXISTS`).
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Grupo G11. A tabela de erros não tem `tenant_id`: o isolamento por empresa vem do `EXISTS`, que só enxerga a importação que o usuário pode ler.
- O mesmo arquivo não entra duas vezes na mesma fonte: a unicidade recusa com `23505`. A exceção é o arquivo cuja importação anterior foi desfeita, que pode entrar de novo em linha nova (`plano/contrato/regras_complementares.md`); por isso o índice é parcial. `hash_arquivo` é o sha256 do arquivo em hexadecimal minúsculo, calculado pela função de borda (E260).
- O arquivo fica no Storage, no bucket `importacoes`, pela linha de `anexo`; por isso `anexo_id` é obrigatória.
- Não há cancelamento: importação errada é desfeita pela função de borda (E261), que apaga as linhas derivadas do arquivo em `embarque_registro` e `fonte_item_bruto` e grava `status = 'desfeito'`; o arquivo guardado, a linha da importação e os erros ficam. Esta etapa não desfaz nada.
- `alvo_importador_id` é preenchido quando o arquivo é de um importador só (por exemplo, a página de um importador exportada de uma fonte).
- Linha de erro não se altera: por isso `authenticated` não tem `UPDATE` na tabela de erros. `valor` guarda o conteúdo que falhou, como veio no arquivo.
- Casos do teste. Feliz: comprador registra o arquivo `xbz_2025.csv` da fonte de teste, com `hash_arquivo` de 64 caracteres, e grava dois erros (linhas 7 e 9); depois grava `status = 'concluido_com_erros'`, `linhas_total = 100`, `linhas_ok = 96`, `linhas_duplicadas = 2`, `linhas_com_erro = 2` e `concluido_em`; depois a importação passa a `desfeito` e o mesmo arquivo entra de novo em outra linha. Recusas: o mesmo `hash_arquivo` na mesma fonte, sem desfazer a anterior (`23505`); `enviado_por` de outra pessoa (`42501`); `linhas_ok = 200` com `linhas_total = 100` (`23514`); `status = 'concluido'` sem `concluido_em` (`23514`); erro com `linha = 0` (`23514`); leitor insere (`42501`); comprador altera uma linha de erro (`42501`).

**Pronto quando**
- [ ] As duas tabelas existem; a de erros tem só `id`, as cinco colunas do contrato e `created_at`.
- [ ] `(fonte_id, hash_arquivo)` é único entre as importações não desfeitas.
- [ ] As quatro restrições de regra da importação existem.
- [ ] `importacao_arquivo` tem quatro políticas e `importacao_arquivo_erro` tem duas.
- [ ] Usuário de outro grupo de empresas não lê os erros (teste com o `EXISTS`).

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select tablename, count(*) from pg_policies where tablename like 'importacao_arquivo%' group by 1 order by 1;
```
Esperado: `importacao_arquivo` 4, `importacao_arquivo_erro` 2.
```sql
select has_table_privilege('authenticated', 'public.importacao_arquivo_erro', 'UPDATE');
```
Esperado: `f`.

**Não fazer**
- Não criar a função de borda `importar-arquivo-embarques` (E260 e E261) nem a tela (E398).
- Não criar gatilho que apague ou altere `embarque_registro` quando o status vira `desfeito`.
- Não tirar a unicidade nem reaproveitar a linha desfeita: o reenvio é linha nova.

### E108 — Criar cobertura_fonte
- **Fase:** F06 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E091, E095
- **Contrato:** tabela `cobertura_fonte` (`plano/contrato/dados_04_inteligencia.md`); função `consolidar_relacoes_comerciais` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G11 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_cobertura_fonte.sql`, `supabase/rollbacks/<carimbo>_revert_cobertura_fonte.sql`, `supabase/tests/cobertura_fonte.test.sql`

**O que fazer**
1. Crie `public.cobertura_fonte` com as colunas do contrato e as padrão, sem cancelamento.
2. Crie as chaves `fonte_id` → `fonte_dados` e `importador_id` → `importador_nacional`.
3. Crie a unicidade do contrato com nulos iguais: `CONSTRAINT uq_cobertura_fonte_fonte_id_importador_id UNIQUE NULLS NOT DISTINCT (fonte_id, importador_id)`.
4. Crie `ck_cobertura_fonte_numeros`: `registros >= 0`; `fornecedores_distintos` nulo ou maior ou igual a zero; `pct_com_valor`, `pct_com_exportador` e `pct_com_ncm8` nulos ou entre 0 e 100.
5. Crie `ck_cobertura_fonte_periodo`: `periodo_inicio IS NULL OR periodo_fim IS NULL OR periodo_inicio <= periodo_fim`.
6. Crie o índice `idx_cobertura_fonte_importador_id`.
7. Ligue os gatilhos padrão e a RLS. Privilégios: `authenticated` recebe só `GRANT SELECT`; `service_role` recebe `GRANT ALL`. Crie duas políticas: a restritiva de empresa e `cobertura_fonte_leitura` (todos da empresa).
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Gravação só por função ou conector (grupo G11): quem recalcula é `consolidar_relacoes_comerciais` (E188), junto com `relacao_comercial`. Sem sessão, quem grava informa `tenant_id` (regra comum 8).
- Há uma linha por fonte e importador. `importador_id` nulo é o retrato geral da fonte; por isso a unicidade usa `NULLS NOT DISTINCT`.
- A tabela existe para mostrar a lacuna antes que alguém conclua errado: período coberto, data de corte, quantos registros têm valor, exportador e NCM de oito dígitos, e se a fonte cobre carga aérea. É o que o aviso de cobertura das telas de inteligência lê (`plano/contrato/telas_2_inteligencia_fornecedores.md`, tela `/inteligencia`).
- `data_corte` é o último dado que a fonte tinha, não a data da consulta. No estudo, o 52wmb tinha dados da XBZ até 01/11/2025 (`HISTORICO.md`).
- `cobre_aereo` aceita nulo, que quer dizer "não se sabe". As bases de origem marítima não trazem carga aérea (`pesquisa/03_plataformas_de_dados_de_comercio.md`, seção 4).
- `pct_com_ncm8` é a parte dos registros com NCM de oito dígitos (`embarque_registro.ncm_digitos = 8`).
- Casos do teste, como `service_role`, com o retrato real do estudo. Feliz: fonte `wmb52` de teste e o importador de teste da XBZ, `registros = 1662`, `fornecedores_distintos = 25`, `data_corte = '2025-11-01'`, `cobre_aereo` nulo; comprador e leitor leem. Recusas: a mesma fonte e o mesmo importador de novo (`23505`); duas linhas da mesma fonte com `importador_id` nulo (`23505`); `pct_com_valor = 140` (`23514`); `periodo_fim` anterior a `periodo_inicio` (`23514`); comprador insere (`42501`); administrador altera (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as padrão.
- [ ] A unicidade `(fonte_id, importador_id)` trata nulo como igual.
- [ ] As duas restrições de regra existem.
- [ ] `authenticated` tem só `SELECT`.
- [ ] Existem duas políticas: a de empresa e a de leitura.

**Como verificar**
Rode os comandos da regra comum 11. Depois:
```sql
select indnullsnotdistinct from pg_index
where indexrelid = 'public.uq_cobertura_fonte_fonte_id_importador_id'::regclass;
```
Esperado: `t`.
```sql
select has_table_privilege('authenticated', 'public.cobertura_fonte', 'INSERT');
```
Esperado: `f`.

**Não fazer**
- Não calcular a cobertura por gatilho em `embarque_registro`: o cálculo é da E188.
- Não criar o componente de aviso de cobertura (E382).
- Não gravar cobertura de fonte que ainda não foi consultada.

## Anotações de quem escreveu a fase

Só ficaram os pontos ainda sem resposta em `plano/contrato/`. O executor relata na PR o que encontrar.

- E107: o bloco de `importacao_arquivo` no contrato traz `UQ (fonte_id, hash_arquivo)` total, e `regras_complementares.md` deixa o arquivo desfeito entrar de novo. A etapa usa índice parcial, que atende às duas.
- E100: a fila aceita `tipo` `porto` e `parceiro`, mas só existem tabelas de apelido para importador e fornecedor; o contrato não diz o que `resolver_entidade` grava nos outros dois casos (a E187 aceita neles só `escolher_outro` e `ignorar`).
- E100 e E105: o grupo G11 dá escrita direta em `resolucao_entidade_fila` e `monitoramento_achado` a comprador, coordenador e administrador, embora a regra de resolver nomes esteja em `resolver_entidade`. Pela política, o status pode ser alterado sem passar pela função.
- E103: o arquivo da Anatel traz "Situação do Requerimento" (`pesquisa/07_fontes_gratuitas_e_apis.md`, ficha A14), que não tem coluna; e a tabela tem `validade` e `categoria`, que o arquivo não traz.
- E095: o contrato não define a escala de `prioridade`. A etapa adotou 1 a 5, com 1 como a mais alta.
- E097: a lista 2 (sufixos que saem só no fim do nome) não está no contrato; é complemento da etapa.
- E098: a unicidade de apelido confirmado por nome normalizado (um nome confirmado aponta para um cadastro só) não está no contrato; foi criada para a resolução automática da E186 não ficar ambígua.
- E092, E094, E100, E105 e E107: os grupos G11 e G12 têm papel na coluna "Cancela", e a seção 3 das convenções daria a estas tabelas as colunas de cancelamento. A fase não as cria, pelas razões da regra comum 4.
