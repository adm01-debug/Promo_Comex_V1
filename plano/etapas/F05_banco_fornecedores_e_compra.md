# F05 — Banco: fornecedores no exterior e compra

Objetivo: criar no banco as 24 tabelas do módulo de fornecedores e compra: o cadastro do fornecedor estrangeiro e o que pende dele (contatos, perfis em marketplaces, certificações, dados bancários), as listas de verificação, a avaliação, as ofertas, as listas de busca, o pedido de cotação com convites e propostas, as amostras, as conversas, os modelos de mensagem, as inspeções e os contratos. Precisa existir antes: a base da F01 (extensões da E016, padrão de migração da E017, empresas da E018, funções de autorização da E025, cifragem da E029), as transversais `link_publico` (E034) e `anexo` (E035), as referências `pais` (E041), `moeda` (E042), `incoterm` (E043), `unidade_medida` (E044) e `local_logistico` (E045), e `empresa` (E061), `parceiro` (E063) e `produto` (E068). No fim da fase as 24 tabelas existem com restrições, índices, RLS e políticas dos grupos G07, G08, G09 e G10, cada uma com teste pgTAP. Função de negócio, código automático, atividade, evento e carga inicial não são desta fase (ficam nas fases F12, F13 e F18). Para conferir a fase inteira: `npx supabase db reset` sem erro, `npm run teste:banco` verde e a consulta abaixo devolvendo 24.

```sql
select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and c.relrowsecurity
  and c.relname in ('fornecedor_exterior','fornecedor_contato','fornecedor_perfil_plataforma','fornecedor_certificacao',
    'fornecedor_dado_bancario','verificacao_modelo','verificacao_modelo_item','verificacao_execucao','verificacao_execucao_item',
    'fornecedor_avaliacao','fornecedor_oferta','lista_sourcing','lista_sourcing_item','rfq','rfq_item','rfq_convite',
    'cotacao_fornecedor','cotacao_fornecedor_item','amostra','interacao_fornecedor','modelo_mensagem','inspecao','inspecao_item',
    'contrato_fornecedor');
```

Contrato desta fase: `plano/contrato/dados_05_sourcing.md` (tabelas e domínios), `plano/contrato/dados_04_inteligencia.md` (domínio `classe_fornecedor`), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/dados_02_referencia.md` (legenda das colunas), `plano/contrato/permissoes.md` (grupos G07, G08, G09 e G10) e `plano/contrato/fks_tardias.md`.

**Regras comuns das etapas desta fase** (valem para todas as etapas abaixo; cada etapa só escreve o que muda)

1. **Arquivos.** Cada etapa cria três arquivos com o `<slug>` da linha "Arquivos": a migração `supabase/migrations/<carimbo>_<slug>.sql`, a reversão `supabase/rollbacks/<carimbo>_revert_<slug>.sql` e o teste `supabase/tests/<slug>.test.sql`. `<carimbo>` é `AAAAMMDDHHMMSS` da hora da criação, maior que o da última migração da pasta. Regere também `src/integrations/supabase/types.ts` (`npm run gerar:tipos`). Parta do modelo de migração da E017 e siga a ordem de blocos da seção 6 de `plano/contrato/dados_00_convencoes.md`.
2. **Colunas.** Copie as colunas do bloco `### tabela:` do contrato, na ordem, e acrescente as colunas padrão da seção 3 das convenções (`id`, `tenant_id`, `created_at`, `updated_at`, `created_by`, `updated_by`). `CK dom(x)` vira `CHECK (coluna IN (...))` com os valores do bloco `### dominio: x`, copiados sem alterar. `CK 1..5` vira `BETWEEN 1 AND 5`. Onde o contrato marca `codigo` como `UQ`, a unicidade é por empresa: `(tenant_id, codigo)` (`plano/contrato/regras_complementares.md`).
3. **Nomes.** `ck_<tabela>_<assunto>`, `uq_<tabela>_<colunas>`, `fk_<tabela>_<coluna>`, `idx_<tabela>_<colunas>`, `trg_<tabela>_<acao>`. Chave estrangeira com `ON DELETE RESTRICT`, salvo quando a etapa disser `CASCADE`.
4. **Cancelamento.** Todas as tabelas desta fase, menos `fornecedor_dado_bancario` (gravada só por função, E075), recebem `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, depois das colunas do contrato, e a restrição `ck_<tabela>_cancelamento`: `cancelado_em IS NULL OR btrim(coalesce(motivo_cancelamento, '')) <> ''`. Nenhuma tabela desta fase dá `DELETE` a `authenticated`.
5. **Gatilhos padrão.** `a_fill_tenant_id` (`BEFORE INSERT`, função `fill_tenant_id_from_profile()`) e `trg_<tabela>_updated_at` (`BEFORE UPDATE`, função padrão da E017). Sem usuário na sessão, `a_fill_tenant_id` não resolve a empresa: função ou rotina que grava informa `tenant_id`, copiado da linha mãe; sem ele o `INSERT` falha com `23502`.
6. **Privilégios.** `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`; `REVOKE ALL ON <tabela> FROM anon, authenticated`; `GRANT SELECT, INSERT, UPDATE ON <tabela> TO authenticated`; `GRANT ALL ON <tabela> TO service_role`. A etapa avisa quando o `GRANT` é menor.
7. **Políticas** (`DROP POLICY IF EXISTS` antes de cada `CREATE POLICY`). Sempre a restritiva `tenant_isolation_<tabela>`: `AS RESTRICTIVE FOR ALL TO authenticated USING (tenant_in_my_group(tenant_id)) WITH CHECK (tenant_in_my_group(tenant_id))`. Depois quatro permissivas, com os papéis que a etapa indicar:
   - `<tabela>_leitura`: `FOR SELECT TO authenticated USING (...)`. "Todos da empresa" é `USING (tenant_in_my_group(tenant_id))`.
   - `<tabela>_insercao`: `FOR INSERT TO authenticated WITH CHECK ((SELECT comex_papel_em(ARRAY[...]::app_role[])) AND cancelado_em IS NULL)`.
   - `<tabela>_alteracao`: `FOR UPDATE TO authenticated`, com `USING` e `WITH CHECK` iguais: `(SELECT comex_papel_em(ARRAY[...]::app_role[])) AND cancelado_em IS NULL`.
   - `<tabela>_cancelamento`: `FOR UPDATE TO authenticated`, com `USING` e `WITH CHECK` iguais: `(SELECT comex_papel_em(ARRAY[...]::app_role[]))`. É por ela que passa quem preenche `cancelado_em` ou desfaz um cancelamento.
   Valores do enum `app_role`: administrador `admin`, diretor `diretor`, coordenador `coordinator`, comprador `buyer`, financeiro `finance`, assistente `assistente`, leitor `viewer`.
8. **Comentários e prova.** `COMMENT ON TABLE` e `COMMENT ON COLUMN` em português, com o texto do contrato. O bloco `DO $prova$` do fim levanta exceção se faltar a tabela, a RLS, alguma política, gatilho ou índice citado na etapa.
9. **Teste pgTAP.** Estrutura `BEGIN; SELECT plan(n); ... SELECT * FROM finish(); ROLLBACK;`. Códigos de erro esperados: `23514` (`CHECK`), `23505` (único), `23503` (chave estrangeira), `23502` (obrigatório), `42501` (RLS ou privilégio). Cada teste cria os próprios dados e não depende das sementes: para agir como um papel, crie a empresa e o usuário com `testes.criar_empresa` e `testes.criar_usuario` (E018 e E019) e entre com `testes.entrar_como` (E010).
10. **Como verificar.** Em toda etapa: `npx supabase db reset` aplica tudo sem erro e `npm run teste:banco` mostra o arquivo da etapa verde. A etapa acrescenta a consulta de conferência e o resultado esperado.
11. **Produção.** A migração roda só no banco local. Até existir o fluxo de aplicação na nuvem (E491), mesclar não leva nada a produção, e a PR segue o caminho normal (E017); a partir da E491, PR com migração fica aberta para o dono.

### E071 — Criar fornecedor_exterior, com busca e índices de semelhança
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E016, E017, E018, E025, E041, E045
- **Contrato:** tabela `fornecedor_exterior` e domínios `tipo_declarado_fornecedor`, `status_fornecedor` e `origem_fornecedor` (`plano/contrato/dados_05_sourcing.md`); domínio `classe_fornecedor` (`plano/contrato/dados_04_inteligencia.md`); grupo G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_exterior.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_exterior.sql`, `supabase/tests/fornecedor_exterior.test.sql`

**O que fazer**
1. Crie `public.fornecedor_exterior` com as colunas do contrato, as colunas padrão e as de cancelamento (regras comuns 2 e 4).
2. Crie os `CHECK` de domínio de `tipo_declarado`, `classe`, `status` e `origem`. Os valores de `classe` estão no domínio `classe_fornecedor`, em `dados_04_inteligencia.md`.
3. Crie as chaves `pais_id` → `pais`, `porto_embarque_id` → `local_logistico` e `grupo_id` → a própria tabela, e a restrição única `uq_fornecedor_exterior_codigo` em `(tenant_id, codigo)`.
4. Crie as restrições de regra: `ck_fornecedor_exterior_grupo` (`grupo_id IS NULL OR grupo_id <> id`); `ck_fornecedor_exterior_bloqueio` (`status <> 'bloqueado' OR btrim(coalesce(motivo_bloqueio, '')) <> ''`); `ck_fornecedor_exterior_numeros` (`funcionarios`, `area_m2` e `prazo_producao_dias` nulos ou maiores ou iguais a zero).
5. Crie a função de gatilho `fornecedor_exterior_atualizar_busca()` e o gatilho `trg_fornecedor_exterior_busca` (`BEFORE INSERT OR UPDATE`). A função grava em `busca` um `tsvector` na configuração `portuguese`, com `unaccent`: peso A para `codigo`, `nome_en`, `nome_local` e `nome_curto`; peso B para `produtos_principais`, `categorias` e `certificacoes` (com `array_to_string(coluna, ' ')`); peso C para `cidade`, `provincia` e `codigo_registro`. Copie a forma do gatilho de busca da migração da E050.
6. Crie a função de gatilho `fornecedor_exterior_proteger_espelho()`, **sem** `SECURITY DEFINER`, e o gatilho `trg_fornecedor_exterior_espelho` (`BEFORE INSERT OR UPDATE`): quando `current_user` é `authenticated`, levanta `42501` se a linha nova entra com `tem_conta_verificada = true` ou `sancao_resultado` diferente de `nao_triado`, ou se muda o valor de `tem_conta_verificada`, `sancao_resultado` ou `sancao_triado_em`.
7. Crie os índices `idx_fornecedor_exterior_classe`, `idx_fornecedor_exterior_status`, `idx_fornecedor_exterior_pais_id_cidade`, `idx_fornecedor_exterior_busca` (`USING gin (busca)`), `idx_fornecedor_exterior_nome_en_trgm` (`USING gin (nome_en gin_trgm_ops)`) e `idx_fornecedor_exterior_grupo_id` (`WHERE grupo_id IS NOT NULL`).
8. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas (regras comuns 5 a 7).
9. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `gin_trgm_ops` e `unaccent` ficam no esquema em que a E016 instalou as extensões. Qualifique o nome com esse esquema se ele não estiver no `search_path` da migração.
- `tem_conta_verificada` é cópia do que está em `fornecedor_dado_bancario`: diz só que há conta ativa e verificada, e é por ela que o comprador sabe. Só muda pelas funções e pelo gatilho da E182, que são `SECURITY DEFINER` e por isso rodam como dono do banco, não como `authenticated`. Se a função do passo 6 fosse `SECURITY DEFINER`, ela nunca veria `authenticated` e a trava não funcionaria.
- `sancao_resultado` nasce `nao_triado`; `sancao_resultado` e `sancao_triado_em` são gravadas pelo conector `fonte-sancoes` (E247). `capacidade_mensal` é texto, com a unidade.
- `codigo` (formato `FOR-000123`, sem ano) é obrigatório e único por empresa, mas não é gerado aqui: até a E168, quem insere informa o código (no teste, `FOR-TESTE-0001`).
- `classe` nasce `indefinido` e `classe_pontuacao` nasce 0. Nada desta etapa calcula esses campos.
- `singu_fornecedor_id` é chave de outro sistema: `uuid` sem chave estrangeira. Não declare a tabela em `chave_mestra_alvo`: pela decisão D-04 de `plano/00_VISAO_E_ARQUITETURA.md` o cadastro mora no Comex.
- `nome_en` guarda a razão social como está no documento. Não normalize nem passe para maiúsculas.
- Casos do teste. Feliz: comprador insere "Dongguan Chuangyizhe Technology Co., Ltd." e a linha sai com `classe = 'indefinido'`, `status = 'prospecto'` e `busca` casando com `to_tsquery('portuguese', 'chuangyizhe')`. Recusas: leitor insere (`42501`); `origem` fora do domínio (`23514`); `codigo` repetido na mesma empresa (`23505`); comprador grava `tem_conta_verificada = true`, na inserção ou na alteração (`42501`); comprador grava `sancao_resultado = 'limpo'` (`42501`); `status = 'bloqueado'` sem motivo (`23514`); comprador preenche `cancelado_em` (`42501`); coordenador cancela sem motivo (`23514`).

**Pronto quando**
- [ ] A tabela tem todas as colunas do contrato, na ordem, mais as padrão e as três de cancelamento.
- [ ] Os seis índices do passo 7 existem com os nomes dados.
- [ ] `tem_conta_verificada`, `sancao_resultado` e `sancao_triado_em` não mudam por gravação direta de usuário, e mudam quando quem grava é o dono do banco ou o `service_role`.
- [ ] `busca` é preenchida na inserção e atualizada quando `nome_en` muda.
- [ ] Existem exatamente cinco políticas na tabela, uma delas restritiva.
- [ ] O teste cobre o caso feliz e todas as recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select indexname from pg_indexes where schemaname = 'public' and tablename = 'fornecedor_exterior' order by 1;
```
Esperado: os seis índices do passo 7, a chave primária e `uq_fornecedor_exterior_codigo`.
```sql
select count(*) from pg_policies where tablename = 'fornecedor_exterior';
```
Esperado: 5.

**Não fazer**
- Não gerar `codigo` por gatilho (E168) nem gravar atividade (E169).
- Não criar as chaves estrangeiras de `produto_catalogo_pu.fabricante_fornecedor_id` e `produto_preco_historico.fornecedor_exterior_id`, que apontam para esta tabela (E167).
- Não calcular `classe` nem `classe_pontuacao` (E189) e não publicar evento de homologação (E293).

### E072 — Criar fornecedor_contato
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E071
- **Contrato:** tabela `fornecedor_contato` (`plano/contrato/dados_05_sourcing.md`); grupo G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_contato.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_contato.sql`, `supabase/tests/fornecedor_contato.test.sql`

**O que fazer**
1. Crie `public.fornecedor_contato` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie a chave `fornecedor_id` → `fornecedor_exterior` com `ON DELETE CASCADE` (tabela `*_contato`, seção 7 das convenções).
3. Crie `ck_fornecedor_contato_email`: `email IS NULL OR email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'`.
4. Crie o índice `idx_fornecedor_contato_fornecedor_id` e o índice único parcial `uq_fornecedor_contato_principal` em `(fornecedor_id) WHERE principal AND ativo AND cancelado_em IS NULL`.
5. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas.
6. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07, com a exceção da matriz: `_leitura`, todos da empresa; `_insercao`, `buyer`, `coordinator`, `admin` e `assistente` (o assistente cria contato); `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- Um fornecedor tem no máximo um contato principal ativo. O segundo é recusado com `23505`; para trocar, desmarca-se o atual e marca-se o novo na mesma transação.
- `telefone` e `whatsapp` guardam o número como foi informado, com o código do país. Não aplique máscara nem validação de formato brasileiro: os números são da China e da Índia.
- Mantenha os padrões do contrato: `idioma` nasce `en` e `fuso_horario` nasce `Asia/Shanghai`. Não valide o fuso contra lista.
- `wechat_id` e `plataforma_id` são texto livre; não crie unicidade neles.
- Casos do teste. Feliz: assistente insere um contato com e-mail e WeChat. Recusas: e-mail sem `@` (`23514`); segundo contato principal ativo do mesmo fornecedor (`23505`); contato para fornecedor inexistente (`23503`); assistente altera contato (a alteração não atinge linha nenhuma); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] A chave para `fornecedor_exterior` é `ON DELETE CASCADE`.
- [ ] O índice único parcial do contato principal existe e recusa o segundo principal ativo.
- [ ] A política `fornecedor_contato_insercao` aceita `assistente`; a `fornecedor_contato_alteracao` não.
- [ ] O teste cobre o caso feliz e as cinco recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select confdeltype from pg_constraint where conname = 'fk_fornecedor_contato_fornecedor_id';
```
Esperado: `c`.
```sql
select count(*) from pg_policies where tablename = 'fornecedor_contato';
```
Esperado: 5.

**Não fazer**
- Não criar gatilho que desmarque o contato principal anterior: a regra é a recusa pelo índice único.
- Não guardar aqui dado bancário nem senha de plataforma do contato.
- Não criar tela nem formulário (E404).

### E073 — Criar fornecedor_perfil_plataforma
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E071
- **Contrato:** tabela `fornecedor_perfil_plataforma` e domínio `plataforma_fornecedor` (`plano/contrato/dados_05_sourcing.md`); grupo G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_perfil_plataforma.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_perfil_plataforma.sql`, `supabase/tests/fornecedor_perfil_plataforma.test.sql`

**O que fazer**
1. Crie `public.fornecedor_perfil_plataforma` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie o `CHECK` de domínio de `plataforma` e as chaves `fornecedor_id` → `fornecedor_exterior` e `relatorio_auditoria_anexo_id` → `anexo`.
3. Crie a restrição única `uq_fornecedor_perfil_plataforma_fornecedor_id_plataforma` em `(fornecedor_id, plataforma)`.
4. Crie as restrições de regra: `ck_fornecedor_perfil_plataforma_url` (`url ~* '^https?://'`); `ck_fornecedor_perfil_plataforma_numeros` (`anos_na_plataforma`, `tempo_resposta_h`, `nota`, `funcionarios` e `area_m2` nulos ou maiores ou iguais a zero); `ck_fornecedor_perfil_plataforma_dados` (`jsonb_typeof(dados) = 'object'`).
5. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas.
6. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- A restrição única vale também para linha cancelada: para recolocar o perfil de uma plataforma, o coordenador desfaz o cancelamento. Não troque por índice parcial: a unicidade total é a do contrato, e é nela que a função `promover_item_lista` (E190) se apoia para não duplicar perfil.
- `auditada` verdadeira não obriga `auditora`: na coleta do estudo, 13 de 100 cartões de fábrica auditada não mostravam a certificadora (`HISTORICO.md`, seção "Lista de 100 fábricas auditadas de mochila").
- `auditora` e `selos` são texto livre. Os nomes vistos no estudo são SGS, Bureau Veritas, TÜV Rheinland e CTI; não crie `CHECK` com eles.
- O que o site declara (`tipo_empresa_declarado`, `selos`) não é prova de fábrica. Esta etapa não gera evidência de classe; quem gera é a E189.
- `coletado_em` é obrigatória e não tem padrão: quem grava informa a data em que leu o perfil.
- Casos do teste. Feliz: comprador insere um perfil `made_in_china` com `auditada = true`, `auditora = 'SGS'` e `anos_na_plataforma = 15`. Recusas: `plataforma = 'dhgate'` (`23514`); `url` sem `http` (`23514`); segundo perfil da mesma plataforma para o mesmo fornecedor (`23505`); `dados = '[]'` (`23514`); assistente insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] A restrição única `(fornecedor_id, plataforma)` existe e é total, não parcial.
- [ ] As três restrições de regra do passo 4 existem.
- [ ] Existem cinco políticas, sem `assistente` em nenhuma.
- [ ] O teste cobre o caso feliz e as cinco recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select conname from pg_constraint where conrelid = 'public.fornecedor_perfil_plataforma'::regclass and contype in ('c','u') order by 1;
```
Esperado: as restrições de domínio, as três do passo 4, a de cancelamento e a única.

**Não fazer**
- Não baixar nem ler perfil de marketplace (E265 e E411).
- Não criar evidência em `fornecedor_classe_evidencia` a partir do selo (E189).

### E074 — Criar fornecedor_certificacao
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E071
- **Contrato:** tabela `fornecedor_certificacao` (`plano/contrato/dados_05_sourcing.md`); grupo G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_certificacao.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_certificacao.sql`, `supabase/tests/fornecedor_certificacao.test.sql`

**O que fazer**
1. Crie `public.fornecedor_certificacao` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `fornecedor_id` → `fornecedor_exterior` e `anexo_id` → `anexo`.
3. Crie `ck_fornecedor_certificacao_datas`: `emitido_em IS NULL OR valido_ate IS NULL OR valido_ate >= emitido_em`.
4. Crie `ck_fornecedor_certificacao_verificacao`: `NOT verificado OR btrim(coalesce(verificado_como, '')) <> ''`.
5. Crie os índices `idx_fornecedor_certificacao_valido_ate` (do contrato) e `idx_fornecedor_certificacao_fornecedor_id`.
6. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `tipo` é texto livre. Os valores do comentário do contrato (`licenca_comercial`, `registro_exportador`, `BSCI`, `SEDEX_SMETA`, `ISO_9001`, `ISO_14001`, `FSC`, `relatorio_auditoria`, `laudo_produto`) vão para o `COMMENT ON COLUMN`; não crie `CHECK`.
- Marcar `verificado` exige dizer como foi conferido. A pesquisa manda conferir o certificado no emissor, não em PDF solto (`pesquisa/06_riscos_conformidade_glossario.md`, seção 2, "Auditorias").
- `valido_ate` alimenta a regra de alerta `LICENCA_VENCENDO` (30, 15 e 7 dias antes; `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5). Por isso o índice.
- Certificado vencido não é apagado nem cancelado: fica como histórico, e o novo entra em outra linha.
- Casos do teste. Feliz: comprador insere `tipo = 'BSCI'` com emissão e validade e depois marca `verificado = true` com `verificado_como = 'consulta na plataforma amfori'`. Recusas: `valido_ate` anterior a `emitido_em` (`23514`); `verificado = true` sem `verificado_como` (`23514`); leitor insere (`42501`); coordenador cancela sem motivo (`23514`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] As duas restrições de regra existem e recusam os casos do teste.
- [ ] Os dois índices existem.
- [ ] Não há `CHECK` na coluna `tipo`.
- [ ] Existem cinco políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select count(*) from pg_constraint where conrelid = 'public.fornecedor_certificacao'::regclass and contype = 'c';
```
Esperado: 3 (datas, verificação e cancelamento).
```sql
select count(*) from pg_policies where tablename = 'fornecedor_certificacao';
```
Esperado: 5.

**Não fazer**
- Não criar a regra de alerta de vencimento (E163 e E217) nem a rotina que a avalia (E191).
- Não consultar site de emissor de certificado.

### E075 — Criar fornecedor_dado_bancario, com a conta cifrada e acesso restrito
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E026, E029, E035, E041, E042, E063, E071
- **Contrato:** tabela `fornecedor_dado_bancario` (`plano/contrato/dados_05_sourcing.md`); seção 10 de `plano/contrato/dados_00_convencoes.md`; grupo G08 e função `comex_ve_dado_bancario()` (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_dado_bancario.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_dado_bancario.sql`, `supabase/tests/fornecedor_dado_bancario.test.sql`

**O que fazer**
1. Leia `docs/banco/dado_sensivel.md` e a migração da E029 (`cifrar_conta` e `decifrar_conta`).
2. Crie `public.fornecedor_dado_bancario` com as colunas do contrato e as padrão, sem as de cancelamento. Chaves: `fornecedor_id` → `fornecedor_exterior`, `parceiro_id` → `parceiro`, `pais_banco_id` → `pais`, `moeda_id` → `moeda`, `anexo_id` → `anexo`, `substitui_id` → a própria tabela. `fornecedor_id` e `parceiro_id` aceitam nulo.
3. Crie as restrições: `ck_fornecedor_dado_bancario_favorecido` (`num_nonnulls(fornecedor_id, parceiro_id) = 1`); `ck_fornecedor_dado_bancario_conta_cifrada` (`length(conta) >= 60 AND conta !~ '^[0-9 .\-]+$'`); `ck_fornecedor_dado_bancario_swift` (`swift = upper(swift) AND length(swift) IN (8, 11)`); `ck_fornecedor_dado_bancario_substitui` (`substitui_id IS NULL OR substitui_id <> id`); `ck_fornecedor_dado_bancario_verificacao` (`NOT verificado OR (verificado_por IS NOT NULL AND verificado_em IS NOT NULL AND btrim(coalesce(metodo_verificacao, '')) <> '' AND verificado_por IS DISTINCT FROM created_by AND verificado_por IS DISTINCT FROM alterado_por)`); `ck_fornecedor_dado_bancario_excecao` (`(excecao_titular_por IS NULL) = (btrim(coalesce(excecao_titular_motivo, '')) = '')`).
4. Crie os índices `idx_fornecedor_dado_bancario_fornecedor_id_ativo` em `(fornecedor_id, ativo)`, `idx_fornecedor_dado_bancario_parceiro_id_ativo` em `(parceiro_id, ativo)` e os de apoio em `tenant_id` e `substitui_id`.
5. Ligue os gatilhos padrão e a RLS. Privilégios, diferentes da regra comum 6: `REVOKE ALL ... FROM PUBLIC, anon, authenticated, service_role`; `GRANT SELECT (id, tenant_id, fornecedor_id, parceiro_id, moeda_id, verificado, verificado_por, verificado_em, metodo_verificacao, beneficiario_confere_razao_social, excecao_titular_por, ativo, substitui_id, alterado_por, created_by, created_at) ON fornecedor_dado_bancario TO authenticated`; `GRANT SELECT ON fornecedor_dado_bancario TO service_role`. Ninguém recebe `INSERT`, `UPDATE` nem `DELETE`.
6. Crie só duas políticas: a restritiva de empresa e `fornecedor_dado_bancario_leitura` (`FOR SELECT`, `USING ((SELECT comex_ve_dado_bancario()))`).
7. Grave em `COMMENT ON COLUMN ... conta`: "Texto cifrado no banco (pgcrypto, AES-256; chave DADOS_BANCARIOS_CHAVE no Vault). Nunca gravar em claro. Não copiar para audit_logs."
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Quem grava são só as funções da E182, que são `SECURITY DEFINER` do dono do banco: `propor_dado_bancario` inclui e `verificar_dado_bancario` verifica. Nenhum papel da tela, nem a chave de serviço, insere ou altera direto. Por isso a tabela não tem política de escrita nem colunas de cancelamento.
- Cada alteração é linha nova: a anterior fica com `ativo = false` e a nova aponta para ela em `substitui_id`. Quem faz isso é o gatilho da E182.
- As colunas liberadas no passo 5 são a situação e o histórico (existe conta, de quem, quem incluiu, quem verificou, quando), só para financeiro, diretor e administrador. `beneficiario`, `banco`, `swift`, `conta`, `endereco_banco`, `pais_banco_id`, `anexo_id` e o motivo da exceção saem só pela função `fornecedor_dado_bancario_ler` (E182), que registra cada leitura.
- Comprador e coordenador propõem a conta e não leem esta tabela: `SELECT` devolve zero linhas. Eles sabem que há conta verificada por `fornecedor_exterior.tem_conta_verificada`. Assistente e leitor também recebem zero linhas.
- A cifra é a de `cifrar_conta` (E029). O número 60 do `CHECK` recusa conta gravada em claro: o texto cifrado de uma conta de 8 dígitos passa disso com folga.
- Verificar é ato de pessoa diferente de quem incluiu e de quem alterou (grupo G08): o `CHECK` de verificação repete a regra no banco, além da função.
- A conta é de um fornecedor ou de um parceiro pago por remessa ao exterior (inspetora, laboratório), nunca dos dois nem de nenhum.
- `service_role` lê porque a triagem de sanções (E247) confere o nome do banco; ele não decifra a conta.
- O gatilho genérico de auditoria (ligado na E205) não pode copiar a coluna `conta` para `audit_logs`. O teste desta etapa já deixa a guarda: guarde a cifra gravada numa variável e, depois de inserir e alterar a linha, prove que nenhuma linha de `audit_logs`, convertida em texto, contém essa cifra nem a conta de teste.
- Nenhum valor de chave ou de conta real entra em migração, teste ou semente. Peça ao dono, na PR, que olhe esta etapa com atenção.
- Casos do teste. As linhas são gravadas como dono do banco, com `tenant_id` e `alterado_por` informados e `conta = cifrar_conta('00001234')`; se o segredo não existir no cofre local, o teste cria um dentro da transação. Feliz: conta de fornecedor; conta de parceiro; a mesma linha verificada por outra pessoa; financeiro lê `verificado` e `ativo`. Recusas: comprador lê a situação (zero linhas); financeiro lê `conta` ou `banco` (`42501`); financeiro, administrador e `service_role` inserem ou alteram direto (`42501`); `conta = '6222 0212 3456 7890'` (`23514`); linha com fornecedor e parceiro, e linha sem nenhum (`23514`); `verificado_por` igual a `created_by` (`23514`); `verificado_por` igual a `alterado_por` (`23514`); `swift` com 9 caracteres (`23514`); exceção de titular sem motivo (`23514`).

**Pronto quando**
- [ ] `has_column_privilege('authenticated', 'public.fornecedor_dado_bancario', 'conta', 'SELECT')` devolve falso, e o mesmo para `beneficiario`, `banco` e `swift`.
- [ ] `anon` não tem privilégio nenhum; `authenticated` e `service_role` não têm `INSERT`, `UPDATE` nem `DELETE`.
- [ ] As seis restrições do passo 3 e os quatro índices do passo 4 existem.
- [ ] Existem duas políticas, com os nomes do passo 6.
- [ ] O teste da guarda de auditoria passa.
- [ ] Nenhum arquivo da etapa contém conta real nem valor de chave.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select column_name from information_schema.column_privileges
where table_name = 'fornecedor_dado_bancario' and grantee = 'authenticated' and privilege_type = 'SELECT' order by 1;
```
Esperado: só as dezesseis colunas do passo 5.
```sql
select has_table_privilege('authenticated', 'public.fornecedor_dado_bancario', 'INSERT') as usuario_insere,
       has_table_privilege('service_role', 'public.fornecedor_dado_bancario', 'UPDATE') as servico_altera,
       (select count(*) from pg_policies where tablename = 'fornecedor_dado_bancario') as politicas;
```
Esperado: `f`, `f`, `2`.

**Não fazer**
- Não criar o gatilho `registrar_alteracao_dado_bancario`, as funções `propor_dado_bancario`, `verificar_dado_bancario` e `fornecedor_dado_bancario_ler`, nem `liberar_pagamento` (E182).
- Não ligar o gatilho de auditoria nesta tabela (E205).
- Não criar índice único de conta ativa: quem desativa a conta anterior é o gatilho da E182.
- Não criar visão nem tela que mostre a conta (E409).

### E076 — Criar verificacao_modelo e verificacao_modelo_item
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025
- **Contrato:** tabelas `verificacao_modelo` e `verificacao_modelo_item` (`plano/contrato/dados_05_sourcing.md`); grupo G10 e função `comex_pode_configurar()` (`plano/contrato/permissoes.md`); `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_verificacao_modelo.sql`, `supabase/rollbacks/<carimbo>_revert_verificacao_modelo.sql`, `supabase/tests/verificacao_modelo.test.sql`

**O que fazer**
1. Crie `public.verificacao_modelo` com as colunas do contrato, as padrão e as de cancelamento; `uq_verificacao_modelo_codigo` em `(tenant_id, codigo)`; o `CHECK` de `finalidade` com os nove valores escritos no contrato.
2. Crie `ck_verificacao_modelo_numeros`: `versao >= 1 AND (pontuacao_minima IS NULL OR pontuacao_minima >= 0)`.
3. Crie `public.verificacao_modelo_item` com as colunas do contrato, as padrão e as de cancelamento; chave `modelo_id` → `verificacao_modelo` com `ON DELETE CASCADE`.
4. Deixe `risco_catalogo_id` como `uuid` sem chave estrangeira: a tabela `risco_catalogo` só nasce na E159 e a restrição entra na E167 (`plano/contrato/fks_tardias.md`).
5. Crie `ck_verificacao_modelo_item_peso` (`peso >= 0`) e o índice `idx_verificacao_modelo_item_modelo_id_ordem` em `(modelo_id, ordem)`.
6. Ligue, nas duas tabelas, os gatilhos padrão, a RLS, os privilégios e as cinco políticas.
7. Escreva a reversão (apaga primeiro o item) e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G10, iguais nas duas tabelas: `_leitura`, todos da empresa; `_insercao` e `_alteracao` com `comex_pode_configurar()` no lugar de `comex_papel_em(...)` (coordenador e administrador); `_cancelamento`, `admin`.
- As finalidades são as do contrato: `due_diligence_fornecedor`, `conferencia_proforma`, `conferencia_invoice_packing`, `conferencia_bl`, `pre_embarque`, `primeira_importacao`, `recebimento`, `encerramento`, `outro`.
- Item retirado de um modelo é cancelado, nunca apagado: as execuções antigas (E077) continuam apontando para ele.
- `critico = true` quer dizer que a reprovação do item reprova o conjunto; `exige_evidencia = true` quer dizer que a resposta precisa de anexo. Esta etapa só guarda os dois sinais; nenhuma regra os aplica aqui.
- Não crie unicidade em `(modelo_id, ordem)`: reordenar itens não pode falhar por colisão.
- Casos do teste. Feliz: coordenador cria o modelo `DILIGENCIA_TESTE`, finalidade `due_diligence_fornecedor`, com dois itens, um deles crítico. Recusas: finalidade `auditoria` (`23514`); `codigo` repetido (`23505`); item com `modelo_id` inexistente (`23503`); comprador cria modelo (`42501`); coordenador cancela modelo (`42501`); `peso = -1` (`23514`).

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `verificacao_modelo_item.risco_catalogo_id` existe sem chave estrangeira.
- [ ] O `CHECK` de `finalidade` tem exatamente os nove valores do contrato.
- [ ] Cada tabela tem cinco políticas, e as de criar e alterar usam `comex_pode_configurar()`.
- [ ] O teste cobre o caso feliz e as seis recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select count(*) from pg_constraint
where conrelid = 'public.verificacao_modelo_item'::regclass and contype = 'f';
```
Esperado: 2 (`modelo_id` e `tenant_id`); nenhuma para `risco_catalogo_id`.
```sql
select tablename, count(*) from pg_policies where tablename like 'verificacao_modelo%' group by 1 order by 1;
```
Esperado: 5 em cada tabela.

**Não fazer**
- Não carregar os modelos iniciais (E219).
- Não criar a chave estrangeira de `risco_catalogo_id` (E167).
- Não criar `aplicar_verificacao` nem `concluir_verificacao`, que usam estes modelos (E190).

### E077 — Criar verificacao_execucao e verificacao_execucao_item
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E076
- **Contrato:** tabelas `verificacao_execucao` e `verificacao_execucao_item` e domínio `resposta_checklist` (`plano/contrato/dados_05_sourcing.md`); seção 7 de `plano/contrato/dados_00_convencoes.md`; grupo G09 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_verificacao_execucao.sql`, `supabase/rollbacks/<carimbo>_revert_verificacao_execucao.sql`, `supabase/tests/verificacao_execucao.test.sql`

**O que fazer**
1. Crie `public.verificacao_execucao` com as colunas do contrato, as padrão e as de cancelamento; chave `modelo_id` → `verificacao_modelo`; `CHECK` de `status` com os quatro valores do contrato.
2. Crie `ck_verificacao_execucao_entidade_tipo`: `entidade_tipo IN ('fornecedor_exterior', 'pedido_exterior', 'embarque', 'processo_importacao')`. `entidade_id` fica sem chave estrangeira (referência polimórfica).
3. Crie as restrições de regra: `ck_verificacao_execucao_conclusao` (`status NOT IN ('concluida', 'reprovada') OR concluida_em IS NOT NULL`); `ck_verificacao_execucao_pontuacao` (`pontuacao` e `pontuacao_maxima` nulas ou maiores ou iguais a zero, e `pontuacao <= pontuacao_maxima` quando as duas existem); `ck_verificacao_execucao_status_cancelamento` (`(status = 'cancelada') = (cancelado_em IS NOT NULL)`).
4. Crie o índice `idx_verificacao_execucao_entidade` em `(entidade_tipo, entidade_id)`.
5. Crie `public.verificacao_execucao_item` com as colunas do contrato, as padrão e as de cancelamento; chaves `execucao_id` → `verificacao_execucao` (`ON DELETE CASCADE`), `modelo_item_id` → `verificacao_modelo_item` e `anexo_id` → `anexo`; `CHECK` de domínio de `resposta`; única `uq_verificacao_execucao_item_execucao_id_modelo_item_id`.
6. Ligue, nas duas tabelas, os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09, iguais nas duas tabelas: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `entidade_tipo` é sempre nome de tabela do contrato (`plano/contrato/regras_complementares.md`). Escreva no `COMMENT ON COLUMN` de `entidade_tipo` a qual tabela cada valor aponta.
- Cancelar uma execução é gravar, na mesma alteração, `status = 'cancelada'`, `cancelado_em` e o motivo; por isso só coordenador e administrador cancelam.
- Abrir a execução com a cópia dos itens é da função `aplicar_verificacao`; calcular a pontuação e aplicar `critico` e `exige_evidencia` é da `concluir_verificacao` (as duas na E190). Aqui o teste insere os itens à mão.
- Nada garante no banco que `modelo_item_id` é do mesmo modelo da execução. Não invente gatilho: `aplicar_verificacao` copia os itens do modelo certo.
- Casos do teste. Feliz: comprador abre uma execução do modelo de teste para um `fornecedor_exterior`, insere dois itens e responde um com `ok`. Recusas: `entidade_tipo = 'fornecedor'` (`23514`); `resposta = 'talvez'` (`23514`); mesmo item duas vezes na execução (`23505`); `status = 'concluida'` sem `concluida_em` (`23514`); `status = 'cancelada'` sem `cancelado_em` (`23514`); leitor insere (`42501`).

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `entidade_tipo` aceita só os quatro nomes de tabela.
- [ ] As três restrições de regra do passo 3 existem.
- [ ] A unicidade `(execucao_id, modelo_item_id)` existe.
- [ ] Cada tabela tem cinco políticas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select pg_get_constraintdef(oid) from pg_constraint where conname = 'ck_verificacao_execucao_entidade_tipo';
```
Esperado: a lista com `fornecedor_exterior`, `pedido_exterior`, `embarque` e `processo_importacao`.

**Não fazer**
- Não criar chave estrangeira em `entidade_id`.
- Não criar `aplicar_verificacao` nem `concluir_verificacao` (E190), nem gatilho de instanciar itens ou de pontuar.
- Não criar o componente que executa a lista na tela (E402).

### E078 — Criar fornecedor_avaliacao
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E071
- **Contrato:** tabela `fornecedor_avaliacao` (`plano/contrato/dados_05_sourcing.md`); grupo G07 (`plano/contrato/permissoes.md`); `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_avaliacao.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_avaliacao.sql`, `supabase/tests/fornecedor_avaliacao.test.sql`

**O que fazer**
1. Crie `public.fornecedor_avaliacao` com as colunas do contrato, as padrão e as de cancelamento; chave `fornecedor_id` → `fornecedor_exterior`.
2. Deixe `processo_id` como `uuid` sem chave estrangeira: `processo_importacao` nasce na E112 e a restrição entra na E167.
3. Crie um `CHECK` `BETWEEN 1 AND 5` para cada uma das seis notas (`nota_qualidade`, `nota_prazo`, `nota_comunicacao`, `nota_preco`, `nota_documentos`, `nota_flexibilidade`) e `ck_fornecedor_avaliacao_conteudo`: `num_nonnulls(nota_qualidade, nota_prazo, nota_comunicacao, nota_preco, nota_documentos, nota_flexibilidade, compraria_de_novo) >= 1`.
4. Crie os índices `idx_fornecedor_avaliacao_fornecedor_id`, `idx_fornecedor_avaliacao_processo_id` e o único parcial `uq_fornecedor_avaliacao_processo_avaliador` em `(fornecedor_id, processo_id, avaliado_por) WHERE processo_id IS NOT NULL AND cancelado_em IS NULL`.
5. Crie a função de gatilho `fornecedor_avaliacao_atualizar_nota_geral()` (`SECURITY DEFINER`, `SET search_path = public, pg_temp`) e o gatilho `trg_fornecedor_avaliacao_nota_geral` (`AFTER INSERT OR UPDATE`). A função grava em `fornecedor_exterior.nota_geral` a média, arredondada a uma casa, de todas as notas preenchidas das avaliações não canceladas do fornecedor; sem nota nenhuma, grava `NULL`.
6. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`. Na `_insercao`, acrescente ao `WITH CHECK`: `AND avaliado_por = (SELECT auth.uid())`, para ninguém avaliar em nome de outro.
- Cada pessoa avalia o fornecedor uma vez por processo; a segunda tentativa é recusada com `23505`. Avaliação sem processo (por exemplo, depois de uma cotação) não tem esse limite.
- Avaliação cancelada sai da média: o gatilho recalcula também quando `cancelado_em` muda.
- `REVOKE ALL ON FUNCTION fornecedor_avaliacao_atualizar_nota_geral() FROM PUBLIC, anon, authenticated`: ela só roda pelo gatilho.
- A avaliação do fornecedor é item obrigatório da etapa de encerramento (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 14). Esta etapa não cria a cobrança; só a tabela.
- Casos do teste. Feliz: comprador avalia com notas 5, 4 e 3 e `nota_geral` do fornecedor passa a 4.0; outra pessoa avalia com nota 2 e a média passa a 3.5; o coordenador cancela a segunda e a média volta a 4.0. Recusas: nota 6 (`23514`); avaliação sem nota e sem `compraria_de_novo` (`23514`); `avaliado_por` de outro usuário (`42501`); segunda avaliação da mesma pessoa no mesmo processo (`23505`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento, e `processo_id` não tem chave estrangeira.
- [ ] As seis notas recusam valor fora de 1 a 5.
- [ ] `fornecedor_exterior.nota_geral` muda sozinha ao inserir, alterar e cancelar avaliação.
- [ ] A função do gatilho não é executável por `authenticated` nem por `anon`.
- [ ] O teste cobre os três momentos do caso feliz e as cinco recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select has_function_privilege('authenticated', 'public.fornecedor_avaliacao_atualizar_nota_geral()', 'EXECUTE');
```
Esperado: `f`.
```sql
select count(*) from pg_policies where tablename = 'fornecedor_avaliacao';
```
Esperado: 5.

**Não fazer**
- Não criar a chave estrangeira de `processo_id` (E167).
- Não criar o placar de fornecedores (`vw_fornecedor_placar`, E196).
- Não mexer em `parceiro_avaliacao`, que é da E066.

### E079 — Criar fornecedor_oferta
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E044, E068, E071
- **Contrato:** tabela `fornecedor_oferta` (`plano/contrato/dados_05_sourcing.md`); grupo G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fornecedor_oferta.sql`, `supabase/rollbacks/<carimbo>_revert_fornecedor_oferta.sql`, `supabase/tests/fornecedor_oferta.test.sql`

**O que fazer**
1. Crie `public.fornecedor_oferta` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `fornecedor_id` → `fornecedor_exterior`, `produto_id` → `produto`, `moeda_id` → `moeda` e `unidade_id` → `unidade_medida`.
3. Crie o `CHECK` de `origem` com os quatro valores do contrato (`vitrine`, `cotacao`, `catalogo`, `feira`).
4. Crie as restrições de regra: `ck_fornecedor_oferta_precos` (`preco_min` e `preco_max` nulos ou maiores ou iguais a zero, e `preco_min <= preco_max` quando os dois existem); `ck_fornecedor_oferta_moeda` (`(preco_min IS NULL AND preco_max IS NULL) OR moeda_id IS NOT NULL`); `ck_fornecedor_oferta_numeros` (`moq` nulo ou maior que zero; `prazo_producao_dias` nulo ou maior ou igual a zero).
5. Crie os índices do contrato: `idx_fornecedor_oferta_fornecedor_id` e `idx_fornecedor_oferta_produto_id`.
6. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07, com a exceção da matriz: `_leitura`, todos da empresa; `_insercao`, `buyer`, `coordinator`, `admin` e `assistente` (o assistente cria oferta); `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- Preço sempre com moeda (seção 2 das convenções): o `CHECK` do passo 4 recusa preço sem `moeda_id`.
- Preço de vitrine não é preço firme e não inclui frete nem imposto (`HISTORICO.md`, seção "Lista de 100 fábricas auditadas de mochila"). Escreva isso no `COMMENT ON TABLE`.
- Uma oferta com faixa (por exemplo, 2,75 a 5,25) usa `preco_min` e `preco_max`; preço único repete o valor nos dois.
- `produto_id` é opcional: oferta coletada de vitrine nasce sem produto ligado, só com `descricao`.
- `coletado_em` é obrigatória e não tem padrão.
- Casos do teste. Feliz: assistente insere oferta de vitrine "School backpack" com `preco_min = 2.75`, `preco_max = 5.25`, moeda dólar e `moq = 300`. Recusas: `preco_min` maior que `preco_max` (`23514`); preço sem moeda (`23514`); `origem = 'email'` (`23514`); `moq = 0` (`23514`); assistente altera a oferta (a alteração não atinge linha nenhuma); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] As três restrições de regra do passo 4 existem.
- [ ] Os dois índices do contrato existem.
- [ ] A política de criar aceita `assistente`; a de alterar não.
- [ ] O teste cobre o caso feliz e as seis recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select indexname from pg_indexes where tablename = 'fornecedor_oferta' order by 1;
```
Esperado: a chave primária, `idx_fornecedor_oferta_fornecedor_id` e `idx_fornecedor_oferta_produto_id`.
```sql
select count(*) from pg_policies where tablename = 'fornecedor_oferta';
```
Esperado: 5.

**Não fazer**
- Não gravar nada em `produto_preco_historico` a partir da oferta.
- Não criar a função `promover_item_lista`, que cria ofertas a partir de lista (E190).

### E080 — Criar lista_sourcing e lista_sourcing_item
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E068, E071
- **Contrato:** tabelas `lista_sourcing` e `lista_sourcing_item` e domínio `plataforma_fornecedor` (`plano/contrato/dados_05_sourcing.md`); grupo G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_lista_sourcing.sql`, `supabase/rollbacks/<carimbo>_revert_lista_sourcing.sql`, `supabase/tests/lista_sourcing.test.sql`

**O que fazer**
1. Crie `public.lista_sourcing` com as colunas do contrato, as padrão e as de cancelamento; chaves `produto_id` → `produto` e `anexo_id` → `anexo`; `CHECK` de domínio de `plataforma`.
2. Crie `ck_lista_sourcing_totais`: `total_na_fonte` e `total_coletado` nulos ou maiores ou iguais a zero, e `total_coletado <= total_na_fonte` quando os dois existem.
3. Crie `public.lista_sourcing_item` com as colunas do contrato, as padrão e as de cancelamento; chaves `lista_id` → `lista_sourcing` (`ON DELETE CASCADE`) e `fornecedor_id` → `fornecedor_exterior`; `CHECK` de `status` com os quatro valores do contrato.
4. Crie as restrições do item: `ck_lista_sourcing_item_descarte` (`status <> 'descartado' OR btrim(coalesce(motivo, '')) <> ''`); `ck_lista_sourcing_item_promocao` (`status <> 'promovido' OR fornecedor_id IS NOT NULL`); `ck_lista_sourcing_item_exemplos` (`jsonb_typeof(exemplos) = 'array'`).
5. Crie os índices `idx_lista_sourcing_item_lista_id_posicao` (do contrato) e `idx_lista_sourcing_item_fornecedor_id` (`WHERE fornecedor_id IS NOT NULL`).
6. Ligue, nas duas tabelas, os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07, iguais nas duas tabelas: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `nome_bruto` guarda o nome como veio da fonte e nunca é reescrito.
- `tem_trading_no_nome` é preenchido por quem carrega a lista. Escreva a regra no `COMMENT ON COLUMN`: verdadeiro quando o nome, sem diferenciar maiúsculas, contém "trading", "trade", "import and export", "import & export" ou "imp&exp" (a mesma regra da E411). No estudo, 10 das 100 fábricas auditadas tinham esses termos (`HISTORICO.md`).
- Descartar pede motivo; promover pede o fornecedor. Quem promove é a função `promover_item_lista` (E190); esta etapa só garante a coerência.
- `limites_md` existe para registrar o que o dado não garante (preço de vitrine, ordem do site não é nota de qualidade). Não o torne obrigatório.
- Use no teste a lista real do estudo: `nome = 'Fábricas auditadas de mochila'`, `plataforma = 'made_in_china'`, `total_na_fonte = 252`, `total_coletado = 100`, e como item a primeira linha de `dados/fabricas_mochila_made_in_china.csv` ("Shenzhen Lebon Handbags Luggage Co., Ltd", posição 1, 51 funcionários, 1.600 m², 15 anos, auditora SGS, menor preço 7,89, menor pedido 200).
- Casos de recusa: `total_coletado = 300` com `total_na_fonte = 252` (`23514`); item `descartado` sem motivo (`23514`); item `promovido` sem fornecedor (`23514`); `plataforma = 'dhgate'` (`23514`); leitor insere item (`42501`).

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato, as padrão e as de cancelamento.
- [ ] A chave `lista_id` é `ON DELETE CASCADE`.
- [ ] As restrições dos passos 2 e 4 existem.
- [ ] Os dois índices do item existem.
- [ ] O teste usa a lista e a linha reais do estudo e cobre as cinco recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select conname from pg_constraint where conrelid = 'public.lista_sourcing_item'::regclass and contype = 'c' order by 1;
```
Esperado: as restrições de `status`, descarte, promoção, exemplos e cancelamento.
```sql
select tablename, count(*) from pg_policies where tablename like 'lista_sourcing%' group by 1 order by 1;
```
Esperado: 5 em cada tabela.

**Não fazer**
- Não carregar as 100 fábricas do arquivo `dados/fabricas_mochila_made_in_china.csv` (E500).
- Não criar `promover_item_lista` (E190) nem a leitura de arquivo de lista (E411).

### E081 — Criar rfq e rfq_item
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E043, E045, E061, E068
- **Contrato:** tabelas `rfq` e `rfq_item` e domínio `status_rfq` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`); `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_rfq.sql`, `supabase/rollbacks/<carimbo>_revert_rfq.sql`, `supabase/tests/rfq.test.sql`

**O que fazer**
1. Crie `public.rfq` com as colunas do contrato, as padrão e as de cancelamento; `uq_rfq_codigo` em `(tenant_id, codigo)`; `CHECK` de domínio de `status`.
2. Crie as chaves de `rfq`: `empresa_id` → `empresa`, `incoterm_id` → `incoterm`, `porto_embarque_id` e `destino_id` → `local_logistico`, `moeda_id` → `moeda`.
3. Deixe `cotacao_vencedora_id` e `processo_id` como `uuid` sem chave estrangeira: apontam para `cotacao_fornecedor` (E083) e `processo_importacao` (E112), e as restrições entram na E167.
4. Crie as restrições de regra de `rfq`: `ck_rfq_decisao` (`cotacao_vencedora_id IS NULL OR btrim(coalesce(decisao_md, '')) <> ''`); `ck_rfq_status_cancelamento` (`(status = 'cancelado') = (cancelado_em IS NOT NULL)`).
5. Crie `public.rfq_item` com as colunas do contrato, as padrão e as de cancelamento; chaves `rfq_id` → `rfq` (`ON DELETE CASCADE`), `produto_id` → `produto` e `foto_referencia_anexo_id` → `anexo`.
6. Crie `ck_rfq_item_quantidades` (`cardinality(quantidades) >= 1 AND array_position(quantidades, NULL) IS NULL AND 0 < ALL (quantidades)`) e `ck_rfq_item_preco_alvo` (`preco_alvo IS NULL OR preco_alvo >= 0`).
7. Crie os índices `idx_rfq_status`, `idx_rfq_responsavel_id` e `idx_rfq_item_rfq_id_ordem`.
8. Ligue, nas duas tabelas, os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09, iguais nas duas tabelas: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `codigo` (formato `RFQ-2027-0001`) é obrigatório e único, mas quem gera é o gatilho da E168; no teste, informe o código.
- Escolher a vencedora exige a justificativa em `decisao_md`: o manual pede a cotação vencedora escolhida pelo custo nacionalizado, com a justificativa (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 2).
- Cancelar o pedido de cotação é gravar junto `status = 'cancelado'`, `cancelado_em` e o motivo; por isso só coordenador e administrador cancelam.
- `quantidades` são as faixas a cotar (por exemplo `{500,1000,3000}`): pelo menos uma, todas maiores que zero.
- Os padrões do contrato `exige_amostra = true` e `exige_inspecao = true` ficam como estão.
- O fornecedor lê o pedido pelo link público por função de borda com chave de serviço (E286). Não crie política para `anon`.
- Casos do teste. Feliz: comprador cria `RFQ-TESTE-0001` em dólar com um item de quantidades `{500,1000,3000}`. Recusas: `quantidades = '{}'` (`23514`); quantidade 0 na lista (`23514`); `cotacao_vencedora_id` preenchida sem `decisao_md` (`23514`); `status = 'cancelado'` sem `cancelado_em` (`23514`); `codigo` repetido (`23505`); leitor cria (`42501`).

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `rfq.cotacao_vencedora_id` e `rfq.processo_id` existem sem chave estrangeira.
- [ ] As restrições dos passos 4 e 6 existem.
- [ ] Os três índices do passo 7 existem.
- [ ] Cada tabela tem cinco políticas e nenhuma cita `anon`.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select a.attname from pg_attribute a
where a.attrelid = 'public.rfq'::regclass and a.attname in ('cotacao_vencedora_id','processo_id')
  and not exists (select 1 from pg_constraint c where c.conrelid = a.attrelid and c.contype = 'f' and a.attnum = any (c.conkey));
```
Esperado: duas linhas (`cotacao_vencedora_id` e `processo_id`).

**Não fazer**
- Não criar as chaves estrangeiras tardias (E167) nem o gatilho de código (E168).
- Não criar `pontuar_cotacoes` (E190) nem `criar_processo_de_cotacao` (E176).

### E082 — Criar rfq_convite
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E034, E071, E072, E081
- **Contrato:** tabela `rfq_convite` e domínios `canal_contato` e `status_convite` (`plano/contrato/dados_05_sourcing.md`); tabela `link_publico` (`plano/contrato/dados_01_base_e_transversais.md`); grupo G09 (`plano/contrato/permissoes.md`); `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_rfq_convite.sql`, `supabase/rollbacks/<carimbo>_revert_rfq_convite.sql`, `supabase/tests/rfq_convite.test.sql`

**O que fazer**
1. Crie `public.rfq_convite` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `rfq_id` → `rfq`, `fornecedor_id` → `fornecedor_exterior`, `contato_id` → `fornecedor_contato` e `link_publico_id` → `link_publico`.
3. Deixe `modelo_mensagem_id` como `uuid` sem chave estrangeira: `modelo_mensagem` nasce na E087 e a restrição entra na E167.
4. Crie os `CHECK` de domínio de `canal` e `status`, e a única `uq_rfq_convite_rfq_id_fornecedor_id`.
5. Crie o índice único parcial `uq_rfq_convite_link_publico_id` em `(link_publico_id) WHERE link_publico_id IS NOT NULL`.
6. Crie `ck_rfq_convite_lembretes`: `lembretes_enviados >= 0 AND ((lembretes_enviados = 0) = (ultimo_lembrete_em IS NULL))`.
7. Crie os índices `idx_rfq_convite_fornecedor_id` e `idx_rfq_convite_status`.
8. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- O link de resposta sem login é uma linha de `link_publico`, uma por fornecedor convidado: `tipo = 'cotacao'`, `entidade_tipo = 'rfq_convite'` e `entidade_id` igual ao `id` do convite. Quem cria o link e grava `link_publico_id` é a função `enviar_rfq` (E190), uma vez por convidado. O índice do passo 5 impede que dois convites usem o mesmo link.
- Esta tabela nunca guarda token nem endereço do link. O token existe só no momento da criação (função `criar_link_publico`, E192) e o banco guarda apenas o hash, em `link_publico.token_hash`.
- Um fornecedor é convidado uma vez por pedido de cotação: o segundo convite é recusado com `23505`.
- O contato tem de ser do mesmo fornecedor do convite. O banco não confere isso nesta etapa; registre a observação no `COMMENT ON COLUMN` de `contato_id`.
- Quando o fornecedor abre ou responde pelo link, quem muda `status` para `visualizado` ou `respondido` é a função de borda `cotacao-publica` (E286), com chave de serviço. Não crie política para `anon`.
- Casos do teste. Feliz: comprador convida um fornecedor por `email`, com `status = 'pendente'`; depois, como dono do banco (é como roda `enviar_rfq`), o teste grava `link_publico_id` de um link criado nele mesmo. Recusas: mesmo fornecedor duas vezes no mesmo pedido (`23505`); mesmo `link_publico_id` em dois convites (`23505`); `canal = 'sms'` (`23514`); `lembretes_enviados = 2` com `ultimo_lembrete_em` nulo (`23514`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `modelo_mensagem_id` existe sem chave estrangeira; `link_publico_id` tem chave para `link_publico`.
- [ ] As duas unicidades (par pedido e fornecedor; link) existem.
- [ ] Nenhuma coluna da tabela guarda token.
- [ ] Existem cinco políticas, nenhuma para `anon`.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select indexname from pg_indexes where tablename = 'rfq_convite' and indexname like 'uq_%' order by 1;
```
Esperado: `uq_rfq_convite_link_publico_id` e `uq_rfq_convite_rfq_id_fornecedor_id`.
```sql
select count(*) from information_schema.columns where table_name = 'rfq_convite' and column_name ilike '%token%';
```
Esperado: 0.

**Não fazer**
- Não gerar token nem criar linha em `link_publico` por gatilho (E192).
- Não enviar mensagem nem lembrete (E268 e E414).
- Não criar a chave estrangeira de `modelo_mensagem_id` (E167).

### E083 — Criar cotacao_fornecedor
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E043, E045, E071, E081
- **Contrato:** tabela `cotacao_fornecedor` e domínio `status_cotacao` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_cotacao_fornecedor.sql`, `supabase/rollbacks/<carimbo>_revert_cotacao_fornecedor.sql`, `supabase/tests/cotacao_fornecedor.test.sql`

**O que fazer**
1. Crie `public.cotacao_fornecedor` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `rfq_id` → `rfq`, `fornecedor_id` → `fornecedor_exterior`, `moeda_id` → `moeda`, `incoterm_id` → `incoterm`, `porto_embarque_id` → `local_logistico` e `anexo_id` → `anexo`.
3. Crie o `CHECK` de `origem_resposta` com os quatro valores do contrato, o `CHECK` de domínio de `status` e a única `uq_cotacao_fornecedor_rfq_id_fornecedor_id_recebida_em`.
4. Crie `ck_cotacao_fornecedor_numeros`: `pct_sinal` nulo ou entre 0 e 100; `custo_molde`, `custo_amostra`, `prazo_producao_dias` e `prazo_amostra_dias` nulos ou maiores ou iguais a zero.
5. Crie o índice único parcial `uq_cotacao_fornecedor_aprovada` em `(rfq_id) WHERE status = 'aprovada' AND cancelado_em IS NULL`.
6. Crie os índices `idx_cotacao_fornecedor_fornecedor_id` e `idx_cotacao_fornecedor_rfq_id_status`.
7. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- Até o prazo, resposta corrigida atualiza a mesma proposta (`registrar_resposta_cotacao`, E190). Proposta nova, de uma renegociação, é outra linha: por isso a unicidade inclui `recebida_em`. Não reduza a unicidade ao par pedido e fornecedor.
- Um pedido de cotação tem no máximo uma proposta `aprovada`: a segunda é recusada com `23505`. É a mesma proposta que `rfq.cotacao_vencedora_id` aponta.
- `origem_resposta = 'link_publico'` é gravada pela função de borda `cotacao-publica` (E286), com chave de serviço; `lida_por_ia` vem de leitura de documento com revisão humana; `digitada` e `importada` vêm da tela.
- `pontuacao` é preenchida pela função `pontuar_cotacoes` (E190). Nesta etapa é só uma coluna.
- Os valores da proposta (`custo_molde`, `custo_amostra`) estão na moeda de `moeda_id`, que é obrigatória.
- Casos do teste. Feliz: comprador grava uma proposta `digitada` de um fornecedor convidado, em dólar, com `pct_sinal = 30`; grava uma segunda proposta do mesmo fornecedor com outro `recebida_em`. Recusas: mesma proposta com o mesmo `recebida_em` (`23505`); `pct_sinal = 130` (`23514`); `origem_resposta = 'telefone'` (`23514`); segunda proposta `aprovada` no mesmo pedido (`23505`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] A unicidade do contrato tem as três colunas (`rfq_id`, `fornecedor_id`, `recebida_em`).
- [ ] O índice único parcial da proposta aprovada existe.
- [ ] `ck_cotacao_fornecedor_numeros` recusa percentual fora de 0 a 100.
- [ ] Existem cinco políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select indexdef from pg_indexes where indexname = 'uq_cotacao_fornecedor_aprovada';
```
Esperado: índice único em `(rfq_id)` com o predicado `status = 'aprovada' AND cancelado_em IS NULL`.

**Não fazer**
- Não criar a chave estrangeira `rfq.cotacao_vencedora_id` → `cotacao_fornecedor` (E167).
- Não calcular `pontuacao` nem custo nacionalizado (E190 e E234).
- Não criar a visão `vw_cotacao_comparativo` (E196).

### E084 — Criar cotacao_fornecedor_item
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E081, E083
- **Contrato:** tabela `cotacao_fornecedor_item` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_cotacao_fornecedor_item.sql`, `supabase/rollbacks/<carimbo>_revert_cotacao_fornecedor_item.sql`, `supabase/tests/cotacao_fornecedor_item.test.sql`

**O que fazer**
1. Crie `public.cotacao_fornecedor_item` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `cotacao_id` → `cotacao_fornecedor` (`ON DELETE CASCADE`) e `rfq_item_id` → `rfq_item` (`ON DELETE RESTRICT`).
3. Crie a única `uq_cotacao_fornecedor_item_cotacao_id_rfq_item_id_quantidade`.
4. Crie `ck_cotacao_fornecedor_item_numeros`: `quantidade > 0`; `preco_unitario >= 0`; `moq` e `unidades_por_caixa` nulos ou maiores que zero; `caixa_comprimento_cm`, `caixa_largura_cm`, `caixa_altura_cm` e `caixa_peso_bruto_kg` nulos ou maiores que zero; `custo_nacionalizado_unit_brl` nulo ou maior ou igual a zero.
5. Crie o índice `idx_cotacao_fornecedor_item_rfq_item_id`.
6. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- Há uma linha por item do pedido e por faixa de quantidade: o fornecedor cota 500, 1.000 e 3.000 peças em três linhas. A unicidade do contrato garante isso.
- `preco_unitario` está na moeda da proposta (`cotacao_fornecedor.moeda_id`). Não repita a moeda aqui.
- `custo_nacionalizado_unit_brl` é preenchido pelo simulador (função de borda `calcular-custo`, E234), em reais. Ninguém digita esse valor.
- `desvio_especificacao_md` registra o que o fornecedor mudou em relação ao pedido (material, medida, embalagem). É o campo que protege contra "preço bom com especificação trocada" (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 2). Mantenha opcional.
- As medidas da caixa são as declaradas pelo fornecedor; não crie coluna gerada de cubagem, porque o contrato não tem essa coluna nesta tabela.
- O banco não confere que `rfq_item_id` é do mesmo pedido de cotação da proposta. Não invente gatilho; o ponto está no fim do arquivo.
- Casos do teste. Feliz: comprador grava três linhas do mesmo item, para 500, 1.000 e 3.000 peças, com preços 3,10, 2,90 e 2,75. Recusas: mesma quantidade duas vezes para o mesmo item (`23505`); `quantidade = 0` (`23514`); `preco_unitario` negativo (`23514`); `rfq_item_id` inexistente (`23503`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] A chave `cotacao_id` é `ON DELETE CASCADE` e a `rfq_item_id` é `ON DELETE RESTRICT`.
- [ ] A unicidade de três colunas existe.
- [ ] Não existe coluna gerada na tabela.
- [ ] Existem cinco políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select conname, confdeltype from pg_constraint
where conrelid = 'public.cotacao_fornecedor_item'::regclass and contype = 'f' order by 1;
```
Esperado: `fk_cotacao_fornecedor_item_cotacao_id` com `c`, `fk_cotacao_fornecedor_item_rfq_item_id` com `r` e a de `tenant_id`.

**Não fazer**
- Não calcular custo nacionalizado (E234) nem nota da proposta (E190).
- Não criar o comparador de cotações (E415).

### E085 — Criar amostra
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E063, E068, E071, E081, E083
- **Contrato:** tabela `amostra` e domínios `tipo_amostra`, `status_amostra` e `resultado_avaliacao` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`); `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_amostra.sql`, `supabase/rollbacks/<carimbo>_revert_amostra.sql`, `supabase/tests/amostra.test.sql`

**O que fazer**
1. Crie `public.amostra` com as colunas do contrato, as padrão e as de cancelamento; `uq_amostra_codigo` em `(tenant_id, codigo)`.
2. Crie as chaves `fornecedor_id` → `fornecedor_exterior`, `produto_id` → `produto`, `rfq_id` → `rfq`, `cotacao_id` → `cotacao_fornecedor`, `moeda_id` → `moeda` e `courier_parceiro_id` → `parceiro`. Deixe `processo_id` sem chave estrangeira (alvo criado na E112; restrição na E167).
3. Crie os `CHECK` de domínio de `tipo`, `status` e `resultado`.
4. Crie as restrições de regra: `ck_amostra_numeros` (`quantidade > 0`; `custo`, `custo_frete`, `valor_declarado_usd` e `tributos_pagos_brl` nulos ou maiores ou iguais a zero); `ck_amostra_moeda` (`(custo IS NULL AND custo_frete IS NULL) OR moeda_id IS NOT NULL`); `ck_amostra_datas` (`enviada_em` nula ou maior ou igual a `solicitada_em`; `recebida_em` nula ou maior ou igual a `enviada_em`, quando esta existe).
5. Crie as restrições de avaliação: `ck_amostra_avaliacao` (`resultado = 'pendente' OR (avaliada_em IS NOT NULL AND avaliada_por IS NOT NULL)`); `ck_amostra_status_avaliada` (`status <> 'avaliada' OR resultado <> 'pendente'`); `ck_amostra_reprovacao` (`resultado <> 'reprovada' OR btrim(coalesce(avaliacao_md, '')) <> ''`); `ck_amostra_ouro_guardada` (`NOT (tipo = 'amostra_de_ouro' AND resultado IN ('aprovada', 'aprovada_com_ressalva')) OR btrim(coalesce(guardada_em, '')) <> ''`).
6. Crie `ck_amostra_status_cancelamento` (`(status = 'cancelada') = (cancelado_em IS NOT NULL)`) e `ck_amostra_avaliacao_objeto` (`jsonb_typeof(avaliacao) = 'object'`).
7. Crie os índices do contrato `idx_amostra_fornecedor_id` e `idx_amostra_status`, mais `idx_amostra_processo_id`.
8. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09, com a exceção da matriz: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator`, `admin` e `assistente`; `_cancelamento`, `coordinator` e `admin`.
- `codigo` (formato `AMO-2027-0001`) é gerado na E168; no teste, informe o código.
- Reprovar pede o motivo em `avaliacao_md` (`plano/contrato/telas_2_inteligencia_fornecedores.md`, tela `/amostras/:id`).
- Amostra de ouro aprovada precisa dizer onde está guardada: é a referência física contra o lote ("amostra perfeita, lote ruim", `pesquisa/06_riscos_conformidade_glossario.md`, seção 2). `lacrada_e_assinada` marca a contraprova assinada pelas duas partes.
- Amostra viaja por courier: `courier_parceiro_id` aponta para um `parceiro` e `codigo_rastreio` é texto livre. Não valide o parceiro pelo tipo.
- Casos do teste. Feliz: assistente registra uma amostra `inicial` solicitada hoje; comprador a marca `recebida` e depois `avaliada` com `resultado = 'aprovada'`. Recusas: `resultado = 'reprovada'` sem `avaliacao_md` (`23514`); `amostra_de_ouro` aprovada sem `guardada_em` (`23514`); `enviada_em` anterior a `solicitada_em` (`23514`); `status = 'avaliada'` com resultado pendente (`23514`); `custo` sem moeda (`23514`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento, e `processo_id` não tem chave estrangeira.
- [ ] As restrições dos passos 4, 5 e 6 existem com os nomes dados.
- [ ] Os três índices do passo 7 existem.
- [ ] As políticas de criar e de alterar aceitam `assistente`; a de cancelar não.
- [ ] O teste cobre o caso feliz e as seis recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select count(*) from pg_constraint where conrelid = 'public.amostra'::regclass and contype = 'c' and conname like 'ck_amostra_%';
```
Esperado: 13 (três de domínio, nove de regra dos passos 4 a 6 e a de cancelamento).

**Não fazer**
- Não criar a chave estrangeira de `processo_id` (E167) nem o gatilho de código (E168).
- Não ligar a amostra ao pedido: `pedido_exterior.amostra_de_ouro_id` é da E117.
- Não registrar marco `amostra_aprovada` (E173).

### E086 — Criar interacao_fornecedor
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E071, E072
- **Contrato:** tabela `interacao_fornecedor` e domínio `canal_contato` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_interacao_fornecedor.sql`, `supabase/rollbacks/<carimbo>_revert_interacao_fornecedor.sql`, `supabase/tests/interacao_fornecedor.test.sql`

**O que fazer**
1. Crie `public.interacao_fornecedor` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `fornecedor_id` → `fornecedor_exterior` e `contato_id` → `fornecedor_contato`.
3. Crie o `CHECK` de domínio de `canal` e o `CHECK` de `direcao` com os três valores do contrato (`enviada`, `recebida`, `interna`).
4. Crie `ck_interacao_fornecedor_entidade`: `(entidade_tipo IS NULL AND entidade_id IS NULL) OR (entidade_id IS NOT NULL AND entidade_tipo IN ('rfq', 'cotacao_fornecedor', 'pedido_exterior', 'processo_importacao', 'amostra'))`.
5. Crie `ck_interacao_fornecedor_proxima_acao`: `(proxima_acao_em IS NULL AND proxima_acao_feita_em IS NULL) OR btrim(coalesce(proxima_acao, '')) <> ''`.
6. Crie os índices do contrato: `idx_interacao_fornecedor_fornecedor_id_ocorrida_em` em `(fornecedor_id, ocorrida_em DESC)` e `idx_interacao_fornecedor_proxima_acao_em` em `(proxima_acao_em) WHERE proxima_acao_em IS NOT NULL`.
7. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09, com a exceção da matriz: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator`, `admin` e `assistente`; `_cancelamento`, `coordinator` e `admin`. Na `_insercao`, acrescente ao `WITH CHECK`: `AND (usuario_id IS NULL OR usuario_id = (SELECT auth.uid()))`.
- `entidade_tipo` guarda nome de tabela (`plano/contrato/regras_complementares.md`). O comentário do contrato cita os assuntos pelo nome curto; os cinco valores são os do passo 4: `rfq`, `cotacao_fornecedor`, `pedido_exterior`, `processo_importacao` e `amostra`. `entidade_id` não tem chave estrangeira.
- `proxima_acao_feita_em` marca a próxima ação cumprida. Vazia, com `proxima_acao_em` vencida, a ação aparece em `vw_minhas_pendencias` (E194).
- `resumo` é obrigatório; `texto` guarda a mensagem inteira e é opcional. `compromisso_assumido` guarda o que o fornecedor prometeu.
- `ocorrida_em` nasce com a hora atual, mas aceita data passada: a pessoa pode registrar depois uma conversa antiga.
- A tabela é a memória da negociação: conversa registrada errada é cancelada com motivo, não apagada.
- Mensagem enviada pela tela de mensagens vira uma linha aqui (`plano/contrato/telas_2_inteligencia_fornecedores.md`, tela `/mensagens`); essa gravação é da E419.
- Não grave em `texto` conta bancária recebida por mensagem: dado bancário vai só para `fornecedor_dado_bancario`. Escreva o aviso no `COMMENT ON COLUMN` de `texto`.
- Casos do teste. Feliz: assistente registra uma conversa `recebida` por `wechat` com `proxima_acao = 'cobrar proforma'` e data para daqui a três dias. Recusas: `entidade_tipo = 'rfq'` sem `entidade_id` (`23514`); `entidade_tipo = 'embarque'` (`23514`); `entidade_tipo = 'pedido'` (`23514`); `proxima_acao_em` ou `proxima_acao_feita_em` sem `proxima_acao` (`23514`); `usuario_id` de outra pessoa (`42501`); `canal = 'fax'` (`23514`); leitor insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `entidade_tipo` aceita só os cinco nomes de tabela e exige `entidade_id` junto.
- [ ] Os dois índices do contrato existem, o segundo parcial.
- [ ] As políticas de criar e de alterar aceitam `assistente`.
- [ ] O teste cobre o caso feliz e todas as recusas.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select indexdef from pg_indexes where indexname = 'idx_interacao_fornecedor_proxima_acao_em';
```
Esperado: índice em `(proxima_acao_em)` com `WHERE (proxima_acao_em IS NOT NULL)`.
```sql
select count(*) from pg_policies where tablename = 'interacao_fornecedor';
```
Esperado: 5.

**Não fazer**
- Não criar o lembrete de próxima ação (E421) nem o envio de mensagem (E419).
- Não criar chave estrangeira em `entidade_id`.
- Não ligar `reclamacao_fornecedor.interacao_id` aqui: essa tabela é da E125.

### E087 — Criar modelo_mensagem
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025
- **Contrato:** tabela `modelo_mensagem` e domínio `finalidade_mensagem` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_modelo_mensagem.sql`, `supabase/rollbacks/<carimbo>_revert_modelo_mensagem.sql`, `supabase/tests/modelo_mensagem.test.sql`

**O que fazer**
1. Crie `public.modelo_mensagem` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie `uq_modelo_mensagem_codigo` em `(tenant_id, codigo)`, o `CHECK` de domínio de `finalidade` e o `CHECK` de `idioma` com os quatro valores do contrato (`en`, `zh`, `pt`, `es`).
3. Crie `ck_modelo_mensagem_corpo`: `btrim(corpo) <> ''`.
4. Crie `ck_modelo_mensagem_variaveis`: `array_position(variaveis, NULL) IS NULL`.
5. Crie o índice `idx_modelo_mensagem_finalidade_idioma` em `(finalidade, idioma) WHERE ativo AND cancelado_em IS NULL`.
6. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas.
7. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09 (a matriz põe `modelo_mensagem` neste grupo): `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `corpo` usa variáveis no formato `{{variavel}}`, e `variaveis` lista os nomes sem as chaves (por exemplo `{fornecedor_nome,produto,quantidade}`). O banco não confere se o corpo e a lista batem; quem confere é a carga (E219) e a tela.
- O mesmo assunto tem um modelo por idioma: `PRIMEIRO_CONTATO_EN` e `PRIMEIRO_CONTATO_ZH` são linhas diferentes, com `codigo` diferente.
- `orientacao_md` diz quando usar e o que nunca dizer. Mantenha opcional.
- Modelo desligado fica com `ativo = false`; modelo criado por engano é cancelado. Nenhum é apagado, porque `rfq_convite.modelo_mensagem_id` pode apontar para ele.
- A tabela tem `tenant_id`: cada empresa do grupo vê os modelos do grupo pela política de empresa.
- As doze finalidades são as do domínio `finalidade_mensagem`; a de dados bancários é `confirmacao_dados_bancarios`, usada para confirmar a conta por outro canal.
- Casos do teste. Feliz: comprador cria `PRIMEIRO_CONTATO_EN`, finalidade `primeiro_contato`, idioma `en`, com corpo "Dear {{contato_nome}}, ..." e `variaveis = '{contato_nome}'`. Recusas: `idioma = 'fr'` (`23514`); `finalidade = 'spam'` (`23514`); `codigo` repetido (`23505`); `corpo` só com espaços (`23514`); leitor cria (`42501`); comprador cancela (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] O `CHECK` de `finalidade` tem os doze valores do domínio e o de `idioma` tem quatro.
- [ ] `codigo` é único.
- [ ] O índice parcial por finalidade e idioma existe.
- [ ] Existem cinco políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select pg_get_constraintdef(oid) from pg_constraint
where conrelid = 'public.modelo_mensagem'::regclass and contype = 'c' and pg_get_constraintdef(oid) like '%idioma%';
```
Esperado: a lista `en`, `zh`, `pt`, `es`.
```sql
select count(*) from pg_policies where tablename = 'modelo_mensagem';
```
Esperado: 5.

**Não fazer**
- Não carregar os modelos em inglês e chinês (E219).
- Não criar a chave estrangeira `rfq_convite.modelo_mensagem_id` → `modelo_mensagem` (E167).
- Não criar a redação por IA (E284).

### E088 — Criar inspecao
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E063, E071
- **Contrato:** tabela `inspecao` e domínios `tipo_inspecao` e `status_inspecao` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`); `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_inspecao.sql`, `supabase/rollbacks/<carimbo>_revert_inspecao.sql`, `supabase/tests/inspecao.test.sql`

**O que fazer**
1. Crie `public.inspecao` com as colunas do contrato, as padrão e as de cancelamento; `uq_inspecao_codigo` em `(tenant_id, codigo)`.
2. Crie as chaves `fornecedor_id` → `fornecedor_exterior`, `parceiro_id` → `parceiro`, `moeda_id` → `moeda`, `relatorio_anexo_id` → `anexo` e `reinspecao_de_id` → a própria tabela. Deixe `processo_id` e `pedido_id` sem chave estrangeira (alvos criados na E112 e na E117; restrições na E167).
3. Crie os `CHECK` de domínio de `tipo` e `status`.
4. Crie `ck_inspecao_numeros`: `aql_critico`, `aql_maior`, `aql_menor`, `tamanho_lote`, `tamanho_amostra`, `aceite_maior`, `aceite_menor`, `defeitos_criticos`, `defeitos_maiores`, `defeitos_menores` e `custo` nulos ou maiores ou iguais a zero; `pct_produzido` e `pct_embalado` nulos ou entre 0 e 100; `tamanho_amostra <= tamanho_lote` quando os dois existem.
5. Crie as restrições de regra: `ck_inspecao_resultado_data` (`status NOT IN ('aprovada', 'aprovada_condicional', 'reprovada') OR data_realizada IS NOT NULL`); `ck_inspecao_decisao` (`libera_embarque IS NULL OR (decidido_por IS NOT NULL AND decidido_em IS NOT NULL)`); `ck_inspecao_reinspecao` (`reinspecao_de_id IS NULL OR reinspecao_de_id <> id`); `ck_inspecao_moeda` (`custo IS NULL OR moeda_id IS NOT NULL`); `ck_inspecao_status_cancelamento` (`(status = 'cancelada') = (cancelado_em IS NOT NULL)`).
6. Crie a função de gatilho `inspecao_proteger_decisao()`, **sem** `SECURITY DEFINER`, e o gatilho `trg_inspecao_decisao` (`BEFORE INSERT OR UPDATE`): quando `current_user` é `authenticated`, levanta `42501` se `libera_embarque`, `decidido_por` ou `decidido_em` entram preenchidas ou mudam.
7. Crie os índices `idx_inspecao_fornecedor_id`, `idx_inspecao_processo_id_status`, `idx_inspecao_pedido_id` e `idx_inspecao_status_data_agendada`.
8. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`. O assistente não escreve nesta tabela, só em `inspecao_item` (E089).
- Mantenha os padrões de amostragem do contrato: nível `II`, crítico 0, maior 2,5 e menor 4,0. É o usual em bens de consumo (`pesquisa/06_riscos_conformidade_glossario.md`, seção 4).
- `tamanho_amostra`, `aceite_maior` e `aceite_menor` são calculados pela função `tamanho_amostra_aql` (E190). Aqui são colunas simples.
- A decisão final é gravada só por `decidir_inspecao` (E181), que confere o papel e o parecer. Sem o gatilho do passo 6, o comprador liberaria pela tabela uma inspeção reprovada, porque a política deixa ele alterar a linha. A função é `SECURITY DEFINER` e roda como dono do banco; por isso passa.
- Inspeção reprovada pode ter `libera_embarque = true`: é a decisão de liberar com ressalva, e ela exige quem decidiu e quando. Não proíba essa combinação.
- Não crie `CHECK` que exija 80% embalado para agendar a pré-embarque: a regra tem exceção, escrita em `excecao_agendamento_md` pela tela (E418).
- O índice `(processo_id, status)` serve à trava de pagamento, que procura inspeção reprovada sem decisão (`liberar_pagamento`, E182).
- Casos do teste. Feliz: comprador cria uma inspeção `pre_embarque` com lote de 4.000 peças e amostra de 200; registra `reprovada` com `data_realizada`; depois, como dono do banco, o teste grava a decisão `libera_embarque = false`, com `decidido_por` e `decidido_em`. Recusas: `status = 'aprovada'` sem `data_realizada` (`23514`); comprador grava `libera_embarque = true` direto (`42501`); como dono do banco, `libera_embarque = true` sem `decidido_por` (`23514`); `pct_embalado = 120` (`23514`); `tamanho_amostra` maior que `tamanho_lote` (`23514`); `custo` sem moeda (`23514`); assistente insere (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] `processo_id` e `pedido_id` existem sem chave estrangeira.
- [ ] Os padrões de `aql_nivel_inspecao`, `aql_critico`, `aql_maior` e `aql_menor` são os do contrato.
- [ ] As restrições dos passos 4 e 5 existem.
- [ ] Os quatro índices do passo 7 existem.
- [ ] Nenhum papel da tela grava `libera_embarque`, `decidido_por` ou `decidido_em` direto na tabela.
- [ ] Existem cinco políticas, sem `assistente`.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select column_name, column_default from information_schema.columns
where table_name = 'inspecao' and column_name like 'aql_%' order by 1;
```
Esperado: `aql_critico` 0, `aql_maior` 2.5, `aql_menor` 4.0, `aql_nivel_inspecao` 'II'.

**Não fazer**
- Não criar as chaves estrangeiras de `processo_id` e `pedido_id` (E167) nem o gatilho de código (E168).
- Não criar `decidir_inspecao` (E181), `tamanho_amostra_aql` (E190), a trava de pagamento (E182) nem o alerta `INSPECAO_REPROVADA` (E191 e E217).

### E089 — Criar inspecao_item
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E088
- **Contrato:** tabela `inspecao_item` e domínio `resposta_checklist` (`plano/contrato/dados_05_sourcing.md`); grupo G09 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_inspecao_item.sql`, `supabase/rollbacks/<carimbo>_revert_inspecao_item.sql`, `supabase/tests/inspecao_item.test.sql`

**O que fazer**
1. Crie `public.inspecao_item` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `inspecao_id` → `inspecao` (`ON DELETE CASCADE`) e `foto_anexo_id` → `anexo`.
3. Crie o `CHECK` de domínio de `resultado` (domínio `resposta_checklist`) e o `CHECK` de `gravidade` (`gravidade IS NULL OR gravidade IN ('critico', 'maior', 'menor')`).
4. Crie `ck_inspecao_item_reprovado`: `resultado <> 'reprovado' OR gravidade IS NOT NULL`.
5. Crie `ck_inspecao_item_criterio`: `btrim(criterio) <> ''`.
6. Crie o índice `idx_inspecao_item_inspecao_id_ordem` em `(inspecao_id, ordem)`.
7. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas.
8. Escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G09, com a exceção da matriz: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator`, `admin` e `assistente`; `_cancelamento`, `coordinator` e `admin`.
- `grupo` é texto livre. Os grupos sugeridos pelo contrato vão para o `COMMENT ON COLUMN`: quantidade, embalagem, marcação, aparência, função, medidas, teste.
- Item reprovado precisa da gravidade, porque é ela que entra na contagem de defeitos críticos, maiores e menores da inspeção. A contagem em `inspecao.defeitos_*` é digitada ou vem do relatório; nenhum gatilho soma os itens.
- `especificado` é o que o pedido pede e `encontrado` é o que o inspetor achou. Os dois são texto, para aceitar medida, cor e descrição.
- `foto_anexo_id` aponta para uma linha de `anexo`; a foto fica no Storage, nunca no banco.
- Um defeito crítico reprova o lote (`pesquisa/06_riscos_conformidade_glossario.md`, seção 4). Esta etapa não aplica a regra: só guarda a gravidade.
- A unicidade de `(inspecao_id, ordem)` não é criada: reordenar critérios não pode falhar.
- Casos do teste. Feliz: assistente insere três critérios (quantidade, embalagem, aparência) e marca um como `reprovado` com `gravidade = 'maior'`. Recusas: `resultado = 'reprovado'` sem gravidade (`23514`); `gravidade = 'leve'` (`23514`); `resultado = 'talvez'` (`23514`); `inspecao_id` inexistente (`23503`); `criterio` em branco (`23514`); leitor insere (`42501`); assistente preenche `cancelado_em` (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] A chave `inspecao_id` é `ON DELETE CASCADE`.
- [ ] `resultado` nasce `pendente` e só aceita os cinco valores do domínio.
- [ ] Item reprovado sem gravidade é recusado.
- [ ] As políticas de criar e de alterar aceitam `assistente`; a de cancelar não.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select confdeltype from pg_constraint where conname = 'fk_inspecao_item_inspecao_id';
```
Esperado: `c`.
```sql
select count(*) from pg_policies where tablename = 'inspecao_item'
  and (qual like '%assistente%' or with_check like '%assistente%');
```
Esperado: 2 (criar e alterar).

**Não fazer**
- Não somar defeitos em `inspecao` por gatilho.
- Não mudar `inspecao.status` a partir dos itens.
- Não criar a lista de critérios na tela (E418).

### E090 — Criar contrato_fornecedor
- **Fase:** F05 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E071
- **Contrato:** tabela `contrato_fornecedor` e domínio `tipo_contrato_fornecedor` (`plano/contrato/dados_05_sourcing.md`); grupo G07 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_contrato_fornecedor.sql`, `supabase/rollbacks/<carimbo>_revert_contrato_fornecedor.sql`, `supabase/tests/contrato_fornecedor.test.sql`

**O que fazer**
1. Crie `public.contrato_fornecedor` com as colunas do contrato, as padrão e as de cancelamento.
2. Crie as chaves `fornecedor_id` → `fornecedor_exterior` e `anexo_id` → `anexo`.
3. Crie o `CHECK` de domínio de `tipo`.
4. Crie `ck_contrato_fornecedor_numeros`: `multa_atraso_pct_dia` nula ou maior ou igual a zero; `multa_atraso_teto_pct` e `tolerancia_quantidade_pct` nulas ou entre 0 e 100; `garantia_meses` nula ou maior ou igual a zero.
5. Crie `ck_contrato_fornecedor_datas`: `assinado_em IS NULL OR vigencia_fim IS NULL OR vigencia_fim >= assinado_em`.
6. Crie os índices `idx_contrato_fornecedor_fornecedor_id` e `idx_contrato_fornecedor_vigencia_fim`.
7. Ligue os gatilhos padrão, a RLS, os privilégios e as cinco políticas; escreva a reversão e o teste.

**Detalhes que não podem faltar**
- Políticas do grupo G07: `_leitura`, todos da empresa; `_insercao` e `_alteracao`, `buyer`, `coordinator` e `admin`; `_cancelamento`, `coordinator` e `admin`.
- `idiomas` nasce `{en}`; contrato bilíngue grava `{en,zh}`. Não crie `CHECK` nos valores.
- `tem_carimbo_empresa` registra se o documento tem o carimbo da empresa do fornecedor. O manual trata o carimbo como item obrigatório da etapa de pedido (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 3), e a pesquisa explica que documento carimbado vincula a empresa chinesa (`pesquisa/06_riscos_conformidade_glossario.md`, seção 3). A coluna nasce falsa e esta etapa não a torna obrigatória.
- `multa_atraso_pct_dia` é percentual por dia de atraso e `multa_atraso_teto_pct` é o teto da multa; `tolerancia_quantidade_pct` é a variação de quantidade aceita. Escreva isso nos comentários das colunas.
- O tipo `confidencialidade_nnn` é o acordo de não divulgar, não usar e não contornar; `molde_ferramental` cobre a propriedade de moldes e artes.
- O arquivo do contrato fica no Storage, pela linha de `anexo`. Não exija `anexo_id` para registrar um contrato ainda não digitalizado.
- A tabela é apontada por `pedido_exterior.contrato_id`, criada na E117.
- Casos do teste. Feliz: comprador registra um contrato `pedido_contrato` assinado hoje, com `multa_atraso_pct_dia = 0.5`, `multa_atraso_teto_pct = 10`, `tolerancia_quantidade_pct = 3` e `tem_carimbo_empresa = true`. Recusas: `tipo = 'aluguel'` (`23514`); `multa_atraso_teto_pct = 150` (`23514`); `vigencia_fim` anterior a `assinado_em` (`23514`); `fornecedor_id` inexistente (`23503`); leitor insere (`42501`); comprador cancela (`42501`).

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato, as padrão e as de cancelamento.
- [ ] O `CHECK` de `tipo` tem os seis valores do domínio.
- [ ] As restrições de números e de datas existem.
- [ ] Os dois índices existem.
- [ ] Existem cinco políticas na tabela.

**Como verificar**
Rode os comandos da regra comum 10. Depois:
```sql
select column_default from information_schema.columns where table_name = 'contrato_fornecedor' and column_name = 'idiomas';
```
Esperado: `'{en}'::text[]`.
```sql
select count(*) from pg_policies where tablename = 'contrato_fornecedor';
```
Esperado: 5.

**Não fazer**
- Não criar modelos de cláusula nem a tela de contratos (E420).
- Não criar alerta de vencimento de contrato: não está no contrato de regras de alerta.
- Não criar a chave `pedido_exterior.contrato_id` (E117).

## Anotações de quem escreveu a fase

Só ficaram os pontos ainda sem resposta em `plano/contrato/`. O executor relata na PR o que encontrar.

- E082, E084 e E086: nada no contrato garante que `contato_id` é do mesmo fornecedor do convite ou da conversa, nem que `rfq_item_id` é do mesmo pedido de cotação da proposta.
- E075: nenhuma função do contrato desativa uma conta sem trocar por outra (`ativo = false`), embora a E409 preveja esse botão para o administrador.
