# F07 — Banco: processo de importação

Objetivo da fase: criar no banco o núcleo do Kanban. São 17 tabelas: as etapas configuráveis (`kanban_etapa`), a lista de verificação padrão de cada etapa (`kanban_etapa_item_modelo`), o catálogo de marcos (`marco_tipo`), o cartão (`processo_importacao`) e o que pende dele: participantes, histórico de etapas, lista de verificação viva, marcos, pedido ao exterior e seus itens, itens do processo, acompanhamento da produção, documentos, conferência cruzada, ocorrências, riscos e reclamações. A última etapa publica no Realtime as tabelas que as telas acompanham ao vivo. Antes desta fase precisam estar prontas a F01 (base de segurança, com as funções de autorização da E025), a F02 (`anexo`), a F03 (referência), a F04 (empresas, parceiros e produtos) e a F05 (fornecedores e compra). No fim, cada tabela tem RLS, as políticas do seu grupo de permissões, gatilhos e teste pgTAP; a etapa do processo só muda por função e a saúde só é gravada por função. Não entram aqui: as cargas das 14 etapas, dos itens de verificação e dos marcos (E216), as chaves tardias (E167) e as funções que criam e movem processo (F12). Para conferir a fase inteira: `supabase db reset` sem erro, `npm run teste:banco` verde e a consulta abaixo devolvendo 17.

```sql
select count(*) from pg_tables
 where schemaname = 'public' and rowsecurity
   and tablename in ('kanban_etapa','kanban_etapa_item_modelo','marco_tipo','processo_importacao',
     'processo_participante','processo_etapa_historico','processo_checklist_item','processo_marco',
     'pedido_exterior','pedido_item','processo_item','producao_acompanhamento','processo_documento',
     'conferencia_cruzada','ocorrencia','processo_risco','reclamacao_fornecedor');
```

Contrato desta fase: `plano/contrato/dados_06_processo.md` (tabelas e domínios), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/permissoes.md` (grupos G01, G10, G14 e G15), `plano/contrato/fks_tardias.md`. Para entender o uso de cada tabela: `plano/05_MANUAL_DA_IMPORTACAO.md` e `plano/contrato/dados_11_visoes_e_funcoes.md`.

## Regras comuns da fase

Valem para toda etapa de tabela desta fase. Cada etapa manda aplicá-las e descreve só o que é próprio dela.

1. **Colunas.** Copie as colunas do contrato, na ordem, e some as colunas padrão de `plano/contrato/dados_00_convencoes.md`, seção 3 (`id`, `tenant_id`, `created_at`, `updated_at`, `created_by`, `updated_by`). `CK dom(x)` vira coluna `text` com `CHECK` de nome `ck_<tabela>_<coluna>`, com os valores do bloco `### dominio: x` do contrato. Quando o domínio está em outro arquivo do contrato, a etapa diz qual.
2. **Cancelamento.** Em `plano/contrato/permissoes.md`, "cancela" quer dizer preencher `cancelado_em` com motivo. Por isso toda tabela desta fase, menos a que a etapa excluir, recebe no fim `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, mais a restrição `ck_<tabela>_cancelamento`: `cancelado_em IS NULL OR nullif(btrim(motivo_cancelamento), '') IS NOT NULL`. Quem cancela grava os três campos no mesmo `UPDATE`. Tabela cujo `status` tem o valor `cancelado` liga também o gatilho com `sincronizar_status_cancelado()` (criada na E112), para as duas formas de cancelar darem no mesmo. Nenhuma tabela recebe `GRANT DELETE` nem política de `DELETE`.
3. **Chaves estrangeiras.** `ON DELETE RESTRICT`, salvo onde a etapa mandar `CASCADE`. Coluna listada em `plano/contrato/fks_tardias.md` nasce `uuid` sem `REFERENCES`, com o comentário "chave estrangeira criada na E167".
4. **Índices.** Os do contrato, com nome `idx_<tabela>_<colunas>`, `idx_<tabela>_tenant_id` em toda tabela com `tenant_id`, e um índice para cada coluna de chave estrangeira, inclusive tardia, que não seja a primeira coluna de outro índice ou de uma restrição única. O assessor de desempenho da E206 aponta chave sem índice.
5. **Gatilhos.** Os dois padrão, como no modelo de migração da E017: `a_fill_tenant_id` (`BEFORE INSERT`, executa `fill_tenant_id_from_profile()`) e `trg_<tabela>_updated_at` (`BEFORE UPDATE`, executa `comex_marcar_atualizacao()`). Tabela filha recebe também `trg_fill_tenant_id_from_<tabela>` (`BEFORE INSERT`), que copia o `tenant_id` da mãe com a função `fill_tenant_id_from_<pai>()` indicada na etapa. Assim a filha nunca fica em empresa diferente da mãe, e a gravação por função de borda, sem sessão, funciona. Toda função de gatilho criada nesta fase tem `SET search_path = public, pg_temp` e recebe `REVOKE ALL ON FUNCTION ... FROM PUBLIC, anon, authenticated`: o gatilho dispara do mesmo jeito.
6. **Permissões.** `ENABLE ROW LEVEL SECURITY`. Comece com `REVOKE ALL ON TABLE public.<tabela> FROM PUBLIC, anon, authenticated`: os privilégios padrão do projeto podem conceder tudo a tabela nova, e o `REVOKE` deixa o resultado igual em qualquer ambiente. Depois, `GRANT SELECT, INSERT, UPDATE` para `authenticated` e `GRANT ALL` para `service_role`; nada para `anon`. Quatro políticas: `tenant_isolation_<tabela>` (`AS RESTRICTIVE FOR ALL TO authenticated`, `USING` e `WITH CHECK` com `tenant_in_my_group(tenant_id)`), `<tabela>_leitura` (`SELECT`), `<tabela>_insercao` (`INSERT`) e `<tabela>_alteracao` (`UPDATE`, com `USING` e `WITH CHECK` nos papéis que alteram). Os papéis vêm do grupo de `plano/contrato/permissoes.md` citado na etapa, e o jeito de escrever vem da seção "Como virar política" de `docs/banco/matriz_de_permissoes.md` (E025). Use as funções da E025, sempre dentro de `(select ...)`: `comex_papel_em(ARRAY[...]::app_role[])`, `comex_pode_configurar()`, `comex_ve_financeiro()`. Valores do enum: `admin`, `diretor`, `coordinator`, `buyer`, `finance`, `assistente`, `viewer`. Leitura de "todos da empresa" é `(select comex_papel_em(ARRAY['admin','diretor','coordinator','buyer','finance','assistente','viewer']::app_role[]))`: a empresa é conferida pela política restritiva, e usuário sem papel não lê. O `WITH CHECK` da política de alteração termina com `AND (cancelado_em IS NULL OR <quem cancela no grupo>)`.
7. **Erros de gatilho.** Siga `docs/banco/padrao_de_migracao.md` (E017): falta de permissão levanta `ERRCODE '42501'`; dado inválido, `'22023'`; regra de negócio, o próximo código `CX` livre da tabela "Códigos de erro" daquele documento, registrado lá (código, função e mensagem) na mesma PR. A etapa diz qual dos três usar. Mensagem sempre em português.
8. **Teste pgTAP.** Dentro de `BEGIN ... ROLLBACK`, crie as linhas de apoio do próprio teste com os auxiliares de `supabase/tests/00000_auxiliares.sql`: `testes.criar_empresa`, `testes.criar_usuario(p_email, p_papel, p_tenant_id)`, `testes.entrar_como`, `testes.entrar_como_servico` e `testes.sair`. Não dependa das sementes. Todo teste cobre estrutura, RLS ligada, número de políticas, um caso feliz, os casos de recusa da etapa e "usuário de outro grupo lê zero linhas". Na recusa por RLS: `INSERT` levanta `42501`; `UPDATE` de quem não tem papel para alterar não levanta erro e não muda a linha; `UPDATE` de quem tem papel para alterar mas não para cancelar (preenchendo `cancelado_em`) levanta `42501`. `DELETE` por `authenticated` levanta `42501`.
9. **Fecho.** `<carimbo>` é `AAAAMMDDHHMMSS`, maior que o da última migração. Parta de `docs/banco/modelos/migracao.sql`, `reversao.sql` e `teste.test.sql` (E017). Termine com `supabase db reset`, `npm run gerar:tipos` (commite `src/integrations/supabase/types.ts`) e `npm run teste:banco`. O executor só aplica migração no banco local; para produção vale a regra de `docs/banco/padrao_de_migracao.md`.
10. **Colunas de valor (G14).** Leitor e assistente não devem receber preço, valor nem custo. O Postgres não tem permissão de coluna por papel de aplicação, e as visões do contrato são `security_invoker`. Por isso a tabela entrega a linha a todos da empresa e a máscara é feita nas visões da E194 e da E195, com `comex_ve_financeiro()`. Não use `REVOKE` por coluna: as visões parariam para todos. A etapa lista as colunas de valor da tabela; copie a lista para o `COMMENT ON TABLE`, na frase "Colunas de valor: ...", para a E194, a E197 e a E201 acharem. A leitura direta da tabela pela API ainda devolve essas colunas: o ponto está em "Lacunas percebidas no contrato", no fim deste arquivo, e deve ser anotado em `PROGRESSO.md`, em "Decisões pendentes do dono", na E112.

### E109 — Criar kanban_etapa
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025
- **Contrato:** tabela `kanban_etapa` (`plano/contrato/dados_06_processo.md`); grupo G10 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_kanban_etapa.sql`, `supabase/rollbacks/<carimbo>_revert_kanban_etapa.sql`, `supabase/tests/kanban_etapa.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Colunas novas `sla_origem` e `sistema`. `codigo` e `ordem` são únicos por empresa. As 14 etapas do manual (`sistema`) não são apagadas, desativadas nem reordenadas.

**O que fazer**
1. Abra `### tabela: kanban_etapa` no contrato e as "Regras comuns da fase", no topo deste arquivo.
2. Crie a migração com `CREATE TABLE IF NOT EXISTS public.kanban_etapa`: as 17 colunas do contrato, na ordem, as 6 padrão e as 3 de cancelamento.
3. Crie `artigo_id` só como `uuid`: é chave tardia para `conhecimento_artigo` (E160).
4. Crie as restrições: `uq_kanban_etapa_codigo` em `(codigo)`; índice único parcial `uq_kanban_etapa_ordem_ativa` em `(ordem) WHERE ativo`; `ck_kanban_etapa_macrofase` com os 8 valores do domínio `macrofase`; `ck_kanban_etapa_codigo` com `codigo ~ '^[a-z][a-z0-9_]*$'`; `ck_kanban_etapa_sla` com `sla_dias IS NULL OR sla_critico_dias IS NULL OR sla_critico_dias >= sla_dias`; `ck_kanban_etapa_positivos` com `ordem > 0` e com `sla_dias`, `sla_critico_dias` e `limite_wip` maiores que zero quando preenchidos; `ck_kanban_etapa_modais` com `aplica_modais <@ ARRAY['maritimo_fcl','maritimo_lcl','aereo','courier','rodoviario']`; `ck_kanban_etapa_modalidades` com `aplica_modalidades <@ ARRAY['direta','conta_e_ordem','encomenda']`.
5. Crie a função de gatilho `fill_tenant_id_from_kanban_etapa()`, no padrão `fill_tenant_id_from_<pai>()` do molde (`pesquisa/08_padroes_do_ecossistema.md`, seção 9.8): `SECURITY DEFINER`, `SET search_path = public, pg_temp`, lê o `tenant_id` de `kanban_etapa` pelo `NEW.etapa_id` e grava em `NEW.tenant_id`. A E110 usa.
6. Ligue os gatilhos padrão, a RLS, os `GRANT` e as quatro políticas do grupo G10: leitura para todos da empresa; inserção e alteração com `(select comex_pode_configurar())`.
7. Escreva os comentários em português, o bloco `DO $prova$`, a reversão e o teste pgTAP.

**Detalhes que não podem faltar**
- A tabela nasce vazia. Os 14 códigos citados no comentário do contrato entram na carga da E216.
- Desativar (`ativo = false`) é alteração: coordenador pode. Cancelar é só do administrador: o `WITH CHECK` da política de alteração termina com `AND (cancelado_em IS NULL OR (select comex_papel_em(ARRAY['admin']::app_role[])))`.
- `marco_entrada_codigo` e `marco_saida_codigo` guardam o código de `marco_tipo` como texto, sem chave estrangeira. A carga da E216 confere se o código existe.
- `aplica_modais` e `aplica_modalidades` vazios querem dizer "todos". Os valores vêm dos domínios `modal` (`plano/contrato/dados_02_referencia.md`) e `modalidade_importacao` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`).
- `sla_dias` é a permanência esperada; `sla_critico_dias` é o limite do vermelho. O manual usa o dobro do prazo como crítico, mas isso é valor da carga, não regra da tabela.
- A unicidade de `codigo` e de `ordem` é global, como está no contrato, mesmo havendo `tenant_id`. Não troque por unicidade por empresa.
- Casos do teste: coordenador insere e altera (feliz); duas etapas ativas com a mesma `ordem` (recusa `23505`); mesma `ordem` com uma das duas inativa (aceita); `macrofase` fora do domínio (recusa `23514`); `sla_critico_dias` menor que `sla_dias` (recusa `23514`); comprador insere (recusa `42501`); coordenador preenche `cancelado_em` (recusa `42501`); administrador cancela com motivo (aceita).

**Pronto quando**
- [ ] `kanban_etapa` tem as 17 colunas do contrato na ordem, as 6 padrão e as 3 de cancelamento, todas comentadas.
- [ ] `artigo_id` existe e não tem chave estrangeira.
- [ ] O índice `uq_kanban_etapa_ordem_ativa` é único e parcial (`WHERE ativo`).
- [ ] A função `fill_tenant_id_from_kanban_etapa()` existe e não é executável por `anon`.
- [ ] As quatro políticas existem; coordenador grava, comprador e leitor só leem, só administrador cancela.
- [ ] A tabela está vazia depois de `supabase db reset`.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `kanban_etapa.test.sql` verde). No banco local:
```sql
select policyname from pg_policies where tablename = 'kanban_etapa' order by 1;
-- kanban_etapa_alteracao, kanban_etapa_insercao, kanban_etapa_leitura, tenant_isolation_kanban_etapa
select count(*) from kanban_etapa;  -- 0
```

**Não fazer**
- Não carregar as 14 etapas nem a orientação de cada uma: é a E216.
- Não criar a chave estrangeira de `artigo_id`: é a E167.
- Não criar função que move processo (E172) nem a tela `/config/kanban`.

### E110 — Criar kanban_etapa_item_modelo
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E059, E076, E109
- **Contrato:** tabela `kanban_etapa_item_modelo` (`plano/contrato/dados_06_processo.md`); grupo G10 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_kanban_etapa_item_modelo.sql`, `supabase/rollbacks/<carimbo>_revert_kanban_etapa_item_modelo.sql`, `supabase/tests/kanban_etapa_item_modelo.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Colunas novas `codigo` (única por etapa) e `condicao` (domínio `condicao_item_checklist`).

**O que fazer**
1. Abra `### tabela: kanban_etapa_item_modelo` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 15 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `etapa_id` para `kanban_etapa` com `ON DELETE CASCADE`; `documento_tipo_id` para `documento_tipo`; `verificacao_modelo_id` para `verificacao_modelo`. `risco_catalogo_id` é tardia (E159): só `uuid`.
4. Restrições: `ck_kanban_etapa_item_modelo_tipo` (7 valores do domínio `tipo_item_checklist`, padrão `manual`); `ck_kanban_etapa_item_modelo_papel_responsavel` (10 valores de `papel_no_processo`); `ck_kanban_etapa_item_modelo_documento` com `tipo <> 'documento' OR documento_tipo_id IS NOT NULL`; `ck_kanban_etapa_item_modelo_campo` com `tipo <> 'campo_preenchido' OR campo_referencia ~ '^[a-z_0-9]+\.[a-z_0-9]+$'`; `ck_kanban_etapa_item_modelo_verificacao` com `tipo <> 'verificacao' OR verificacao_modelo_id IS NOT NULL`; `ordem > 0`; `prazo_dias_na_etapa >= 0` quando preenchido; as mesmas restrições de `aplica_modais` e `aplica_modalidades` da E109.
5. Índice `idx_kanban_etapa_item_modelo_etapa_id_ordem` em `(etapa_id, ordem)` e os índices das demais chaves.
6. Gatilhos padrão e `trg_fill_tenant_id_from_kanban_etapa_item_modelo`, com `fill_tenant_id_from_kanban_etapa()` (E109).
7. RLS, `GRANT` e políticas do grupo G10, iguais às da E109 (cancelar: só administrador).
8. Prova, reversão e teste.

**Detalhes que não podem faltar**
- `obrigatorio = true` trava a saída da etapa; `false` só avisa. Quem aplica a trava é `validar_saida_etapa` (E171).
- `campo_referencia` tem o formato `tabela.coluna`. O exemplo do contrato (`embarque.bl_numero`) cita coluna que não existe em `embarque`: valide só o formato. A existência da coluna é conferida na carga da E216 e na E171.
- `documento_tipo_id` aponta o documento que o item cobra; `verificacao_modelo_id`, a lista de conferência que o item abre; `risco_catalogo_id`, o risco que o item mitiga.
- `papel_responsavel` diz quem costuma fazer o item; o usuário de fato é escolhido na cópia viva (E115).
- Ao entrar na etapa, o processo recebe uma cópia destes itens. A cópia é feita por `instanciar_checklist_etapa` (E170), que filtra por modal e modalidade.
- Casos do teste: coordenador insere item `manual` (feliz); item `documento` sem `documento_tipo_id` (recusa `23514`); item `campo_preenchido` com `campo_referencia = 'bl'` (recusa); `tipo` fora do domínio (recusa); comprador insere (recusa `42501`); o item herda o `tenant_id` da etapa.

**Pronto quando**
- [ ] A tabela tem as 15 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `risco_catalogo_id` existe sem chave estrangeira; as outras três chaves existem.
- [ ] As três regras de coerência entre `tipo` e a coluna de apoio recusam o dado incompleto.
- [ ] Um item inserido sem `tenant_id` fica com o `tenant_id` da etapa.
- [ ] As quatro políticas existem e o teste por papel passa.
- [ ] A tabela está vazia depois de `supabase db reset`.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select a.attname from pg_constraint c
  join pg_attribute a on a.attrelid = c.conrelid and a.attnum = c.conkey[1]
 where c.conrelid = 'public.kanban_etapa_item_modelo'::regclass and c.contype = 'f' order by 1;
-- documento_tipo_id, etapa_id, tenant_id, verificacao_modelo_id (nenhuma linha para risco_catalogo_id)
```

**Não fazer**
- Não carregar os itens do manual: é a E216.
- Não criar `instanciar_checklist_etapa` nem `marcar_checklist_item`: são da E170.
- Não criar a chave de `risco_catalogo_id`: é a E167.

### E111 — Criar marco_tipo
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `marco_tipo` (`plano/contrato/dados_06_processo.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_marco_tipo.sql`, `supabase/rollbacks/<carimbo>_revert_marco_tipo.sql`, `supabase/tests/marco_tipo.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Os códigos de marco são os da seção 4 do manual.

**O que fazer**
1. Abra `### tabela: marco_tipo` no contrato e as "Regras comuns da fase".
2. Crie a tabela como `[PADRAO SEM TENANT]` (`plano/contrato/dados_00_convencoes.md`, seção 3): as 9 colunas do contrato, as padrão sem `tenant_id` e as 3 de cancelamento.
3. Restrições: `uq_marco_tipo_codigo`; `ck_marco_tipo_codigo` com `codigo ~ '^[a-z][a-z0-9_]*$'`; `ordem > 0`; `ck_marco_tipo_evento_rastreio_codigo` com `evento_rastreio_codigo IS NULL OR evento_rastreio_codigo IN (...)`, usando os 23 valores do domínio `evento_rastreio` de `plano/contrato/dados_07_logistica.md`; `ck_marco_tipo_rastreio` com `evento_rastreio_codigo IS NULL OR vem_do_rastreio`; a restrição de `aplica_modais` da E109.
4. Índice `idx_marco_tipo_etapa_codigo` em `(etapa_codigo, ordem)`.
5. Ligue só o gatilho `trg_marco_tipo_updated_at`. Não ligue `a_fill_tenant_id`: a tabela não tem empresa.
6. RLS e `GRANT` das regras comuns. Políticas do grupo G01, sem a restritiva de empresa: `marco_tipo_leitura` com `USING (true)` para `authenticated`; `marco_tipo_insercao` e `marco_tipo_alteracao` com `(select comex_papel_em(ARRAY['admin']::app_role[]))`.
7. Prova (3 políticas, RLS ligada), reversão e teste.

**Detalhes que não podem faltar**
- A tabela nasce vazia. Os marcos entram na carga da E216, a partir de `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 4.
- `etapa_codigo` guarda o código da etapa do Kanban como texto, sem chave estrangeira: as etapas são por empresa e os marcos são de todos.
- `vem_do_rastreio = true` com `evento_rastreio_codigo` nulo é válido: há marco que a fonte de rastreio informa sem evento logístico do domínio (por exemplo, registro da declaração).
- `nome_en` é obrigatório: aparece no link público do fornecedor.
- A carga roda com `service_role`, que não passa pelas políticas.
- Casos do teste: administrador insere (feliz); `codigo` repetido (recusa `23505`); `evento_rastreio_codigo` fora do domínio (recusa `23514`); `evento_rastreio_codigo` preenchido com `vem_do_rastreio = false` (recusa); coordenador insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] `marco_tipo` tem as 9 colunas do contrato na ordem e não tem `tenant_id`.
- [ ] A tabela tem 3 políticas e nenhuma se chama `tenant_isolation_marco_tipo`.
- [ ] `evento_rastreio_codigo` só aceita valor do domínio `evento_rastreio`.
- [ ] Só administrador insere, altera e cancela; todo autenticado lê.
- [ ] A tabela está vazia depois de `supabase db reset`.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from information_schema.columns
 where table_name = 'marco_tipo' and column_name = 'tenant_id';      -- 0
select count(*) from pg_policies where tablename = 'marco_tipo';     -- 3
```

**Não fazer**
- Não carregar os marcos: é a E216.
- Não criar `registrar_marco`: é a E173.
- Não ligar `marco_tipo` a `kanban_etapa` por chave estrangeira.

### E112 — Criar processo_importacao, com todos os índices
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041, E042, E043, E045, E055, E058, E061, E062, E063, E067, E071, E081, E109
- **Contrato:** tabela `processo_importacao` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_importacao.sql`, `supabase/rollbacks/<carimbo>_revert_processo_importacao.sql`, `supabase/tests/processo_importacao.test.sql`, `PROGRESSO.md`

**Correções das simulações (valem sobre o texto abaixo)**
- Colunas novas: `tipo_compra`, `cobertura_cambial`, `processo_origem_id`, `data_necessidade`, `data_limite_pedido`, `pausado_em` e `dias_pausado`; `consome_radar` é falso só sem cobertura cambial.
- Leitor e assistente leem a tabela inteira (decisão D-13): não crie máscara de valor.
- `bl_principal`, `numero_declaracao`, `canal` e `nivel_risco` são cópias por gatilho (`plano/contrato/regras_complementares.md`).

**O que fazer**
1. Abra `### tabela: processo_importacao` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 63 colunas do contrato, na ordem, e as padrão. Das colunas de cancelamento, acrescente só `cancelado_em` e `cancelado_por`: `motivo_cancelamento` já está no contrato.
3. Crie as 20 chaves estrangeiras do contrato. `simulacao_id` é tardia (E156): só `uuid`.
4. Crie as restrições de domínio: `modalidade` (`modalidade_importacao`, em `dados_03_empresas_parceiros_produtos.md`), `modal` (em `dados_02_referencia.md`), `status`, `saude`, `prioridade` e `canal` (lista do próprio contrato).
5. Crie as restrições de regra descritas em "Detalhes".
6. Crie os 6 índices do contrato: `(etapa_id, ordem_na_coluna)`, `(status)`, `(eta)`, `(responsavel_id)`, `(fornecedor_principal_id)` e `(free_time_fim)`; mais um índice por chave estrangeira ainda sem índice.
7. Crie a função de gatilho `processo_importacao_guardar()` e o gatilho `trg_processo_importacao_guarda` (`BEFORE INSERT OR UPDATE`), que protege etapa e saúde.
8. Crie a função `processo_importacao_derivar_datas()` e o gatilho `trg_processo_importacao_datas` (`BEFORE INSERT OR UPDATE OF eta, eta_original`): se `eta_original` é nula e `eta` não, copia `eta`; grava `dias_atraso_eta := eta - eta_original`.
9. Crie duas funções de gatilho que outras etapas usam: `fill_tenant_id_from_processo()` (`SECURITY DEFINER`, `SET search_path = public, pg_temp`), que copia o `tenant_id` de `processo_importacao` quando `NEW.processo_id` não é nulo; e `sincronizar_status_cancelado()`, descrita em "Detalhes". Ligue a segunda nesta tabela com `trg_processo_importacao_cancelamento` (`BEFORE INSERT OR UPDATE OF status, cancelado_em`).
10. Gatilhos padrão e `trg_fill_tenant_id_from_processo_importacao`, com `fill_tenant_id_from_empresa()` (criada na E062): o processo é da empresa e herda o `tenant_id` dela. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste. Anote em `PROGRESSO.md`, em "Decisões pendentes do dono", a pendência da regra comum 10.

**Detalhes que não podem faltar**
- **Etapa só por função.** No `UPDATE`, se `etapa_id` ou `etapa_desde` mudou e `current_setting('comex.mover_etapa', true)` é diferente de `'on'`, levante `ERRCODE '42501'` com a mensagem "A etapa do processo só muda pela função mover_processo_etapa." A função da E172 chama `set_config('comex.mover_etapa', 'on', true)` antes do `UPDATE` e volta para `'off'` depois. A regra vale para todos, inclusive `service_role`.
- **Saúde só por função.** No `UPDATE`, se `saude` ou `saude_motivos` mudou e `current_setting('comex.calcular_saude', true)` é diferente de `'on'`, levante `42501` com "A saúde do processo só é gravada por calcular_saude_processo." No `INSERT` sem a variável, force `saude = 'verde'` e `saude_motivos = '{}'`. A função da E174 liga a variável.
- **Restrições de regra.** `ck_processo_importacao_codigo`: `codigo ~ '^IMP-[0-9]{4}-[0-9]{4,}$'`. `ck_processo_importacao_trading`: na modalidade `direta`, `importador_registro_parceiro_id` e `trading_contrato_id` são nulos; nas outras, `importador_registro_parceiro_id` é obrigatório quando `status` é `ativo`, `pausado` ou `concluido`. `ck_processo_importacao_situacao`: `(status = 'cancelado') = (cancelado_em IS NOT NULL)`; `pausado` exige `motivo_pausa`; `concluido` exige `concluido_em`. `ck_processo_importacao_valores`: valores e custos não negativos, `taxa_cambio_prevista > 0`, `nivel_risco BETWEEN 1 AND 25` quando preenchido, `pendencias_abertas >= 0` e `alertas_abertos >= 0`. `ck_processo_importacao_datas`: `eta >= etd` quando as duas existem.
- **Cancelar de dois jeitos.** `sincronizar_status_cancelado()` serve a qualquer tabela com `status`, `cancelado_em` e `cancelado_por`: se `NEW.status = 'cancelado'` e `cancelado_em` é nulo, grava `cancelado_em := now()` e `cancelado_por := coalesce(NEW.cancelado_por, auth.uid())`; se `cancelado_em` vem preenchido e o `status` não é `cancelado`, grava `status := 'cancelado'`. O motivo continua obrigatório pela restrição, e só coordenador e administrador passam na política.
- **Por modalidade.** Em conta e ordem e em encomenda, quem registra a declaração é a trading (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1): `empresa_id` é a adquirente ou a encomendante. `consome_radar` fica `true` nas três modalidades, porque o limite conta para a empresa (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 5.2).
- **Políticas G14.** Leitura: todos da empresa (regra comum 6). Inserção e alteração: `comex_papel_em(ARRAY['buyer','coordinator','admin']::app_role[])`. Cancelar: coordenador e administrador.
- **Colunas de valor** (regra comum 10): `valor_mercadoria`, `frete_internacional`, `seguro_internacional`, `valor_cif_usd`, `taxa_cambio_prevista`, `custo_previsto_brl`, `custo_realizado_brl`.
- **Código.** `codigo` é obrigatório e não tem padrão até a E168 ligar `gerar_codigo('IMP')`. No teste, informe o código.
- **Casos do teste:** comprador insere (feliz); `UPDATE` direto de `etapa_id` (recusa `42501`); o mesmo `UPDATE` depois de `set_config('comex.mover_etapa','on',true)` (aceita); `UPDATE` direto de `saude` (recusa `42501`); `INSERT` com `saude = 'vermelho'` grava `verde`; conta e ordem ativa sem trading (recusa `23514`); coordenador grava `status = 'cancelado'` com motivo e `cancelado_em` fica preenchido; cancelado sem motivo (recusa `23514`); comprador cancela (recusa `42501`); assistente insere (recusa `42501`); `eta` de 01/05/2027 trocada para 09/05/2027 dá `dias_atraso_eta = 8` e mantém `eta_original`.

**Pronto quando**
- [ ] A tabela tem as 63 colunas do contrato na ordem, as 6 padrão, `cancelado_em` e `cancelado_por`.
- [ ] Existem as 20 chaves estrangeiras do contrato, mais a de `tenant_id`, e nenhuma em `simulacao_id`.
- [ ] Os 6 índices do contrato existem.
- [ ] `UPDATE` direto de `etapa_id` e de `saude` é recusado com `42501`; com a variável de sessão ligada, passa.
- [ ] `fill_tenant_id_from_processo()` e `sincronizar_status_cancelado()` existem e não são executáveis por `anon`.
- [ ] As quatro políticas existem e o teste por papel passa.
- [ ] O `COMMENT ON TABLE` lista as colunas de valor e `PROGRESSO.md` tem a pendência anotada.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.processo_importacao'::regclass and contype = 'f';   -- 21 (20 do contrato + tenant_id)
select tgname from pg_trigger
 where tgrelid = 'public.processo_importacao'::regclass and not tgisinternal order by 1;
-- a_fill_tenant_id, trg_fill_tenant_id_from_processo_importacao, trg_processo_importacao_cancelamento,
-- trg_processo_importacao_datas, trg_processo_importacao_guarda, trg_processo_importacao_updated_at
```

**Não fazer**
- Não criar `criar_processo`, `mover_processo_etapa` nem `calcular_saude_processo`: são da E175, da E172 e da E174.
- Não ligar a geração de `codigo`: é a E168.
- Não criar visão nem função de leitura para esconder valores: as visões são da E194.
- Não criar a chave de `simulacao_id` (E167) nem publicar no Realtime (E126).

### E113 — Criar processo_participante
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E064, E072, E112
- **Contrato:** tabela `processo_participante` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_participante.sql`, `supabase/rollbacks/<carimbo>_revert_processo_participante.sql`, `supabase/tests/processo_participante.test.sql`

**O que fazer**
1. Abra `### tabela: processo_participante` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 7 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id` para `processo_importacao`; `parceiro_contato_id` para `parceiro_contato`; `fornecedor_contato_id` para `fornecedor_contato`. `usuario_id` guarda `auth.users.id` sem chave estrangeira, como manda `plano/contrato/dados_00_convencoes.md`, seção 5.
4. Restrições: `ck_processo_participante_papel` (10 valores do domínio `papel_no_processo`); `ck_processo_participante_um_vinculo` com `num_nonnulls(usuario_id, parceiro_contato_id, fornecedor_contato_id) = 1`.
5. Índices: `(processo_id)`, `(usuario_id)`, `(parceiro_contato_id)` e `(fornecedor_contato_id)`.
6. Gatilhos padrão e `trg_fill_tenant_id_from_processo_participante`, com `fill_tenant_id_from_processo()` (E112).
7. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada linha é uma pessoa em um papel: usuário interno, contato de parceiro (despachante, agente de carga, trading, transportadora) ou contato do fornecedor. Exatamente um dos três vínculos.
- Contato externo recebe aviso sem login. Esta tabela só guarda quem recebe; o envio é das etapas E268 e E269.
- `recebe_alertas = false` silencia a pessoa neste processo. `tipos_alerta` vazio quer dizer "todos os tipos".
- A mesma pessoa pode ter mais de um papel no processo: o contrato não pede unicidade. Não crie.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator` e `admin`; cancelar para `coordinator` e `admin`. Assistente não grava aqui.
- `processo_importacao.responsavel_id` continua sendo o responsável do cartão. Esta tabela não o substitui nem é sincronizada com ele.
- Casos do teste: comprador inclui um usuário (feliz); linha sem nenhum vínculo (recusa `23514`); linha com dois vínculos (recusa `23514`); `papel` fora do domínio (recusa); assistente insere (recusa `42501`); usuário de outro grupo lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 7 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] A restrição `ck_processo_participante_um_vinculo` recusa zero e dois vínculos.
- [ ] O participante herda o `tenant_id` do processo.
- [ ] As quatro políticas existem; comprador grava e assistente não.
- [ ] `usuario_id` não tem chave estrangeira.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select pg_get_constraintdef(oid) from pg_constraint
 where conname = 'ck_processo_participante_um_vinculo';
-- CHECK ((num_nonnulls(usuario_id, parceiro_contato_id, fornecedor_contato_id) = 1))
```

**Não fazer**
- Não enviar aviso nem criar notificação: é da E268 e da E269.
- Não criar restrição de unicidade que o contrato não pede.
- Não copiar nome, e-mail ou telefone do contato: fica só a chave.

### E114 — Criar processo_etapa_historico
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E109, E112
- **Contrato:** tabela `processo_etapa_historico` (`plano/contrato/dados_06_processo.md`); grupo G15 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_etapa_historico.sql`, `supabase/rollbacks/<carimbo>_revert_processo_etapa_historico.sql`, `supabase/tests/processo_etapa_historico.test.sql`

**O que fazer**
1. Abra `### tabela: processo_etapa_historico` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 10 colunas do contrato e as padrão. **Sem** as colunas de cancelamento: no grupo G15 ninguém cancela.
3. Chaves estrangeiras: `processo_id` para `processo_importacao`; `de_etapa_id` e `para_etapa_id` para `kanban_etapa`.
4. Restrições: `ck_processo_etapa_historico_origem` com a lista do contrato (`arrastar`, `botao`, `automacao`, `rastreio`, `importacao`); `ck_processo_etapa_historico_justificativa` com `(NOT forcado AND NOT retrocesso) OR nullif(btrim(justificativa), '') IS NOT NULL`; `ck_processo_etapa_historico_permanencia` com `permanencia_horas IS NULL OR permanencia_horas >= 0`; `ck_processo_etapa_historico_etapas` com `de_etapa_id IS DISTINCT FROM para_etapa_id`.
5. Índices: `(processo_id, movido_em)`, `(para_etapa_id)` e `(de_etapa_id)`.
6. Crie a função de gatilho `processo_etapa_historico_somente_insercao()`, que levanta `ERRCODE '42501'` com "O histórico de etapas é só de inserção.", e dois gatilhos: `trg_processo_etapa_historico_somente_insercao` (`BEFORE UPDATE OR DELETE FOR EACH ROW`), no mesmo padrão de `trg_atividade_somente_insercao` (E036), e `trg_processo_etapa_historico_sem_truncate` (`BEFORE TRUNCATE FOR EACH STATEMENT`).
7. Gatilhos padrão e `trg_fill_tenant_id_from_processo_etapa_historico`, com `fill_tenant_id_from_processo()`.
8. RLS; `REVOKE ALL` de `PUBLIC`, `anon`, `authenticated` e `service_role`; depois `GRANT SELECT` para `authenticated` e `GRANT SELECT, INSERT` para `service_role`. Duas políticas: `tenant_isolation_processo_etapa_historico` e `processo_etapa_historico_leitura`. Prova, reversão e teste.

**Detalhes que não podem faltar**
- Só inserção, para todos: usuário, `service_role` e dono do banco. Não há política de inserção, alteração nem exclusão: quem insere é função `SECURITY DEFINER` (`mover_processo_etapa`, E172, e `criar_processo`, E175).
- A primeira linha de um processo tem `de_etapa_id` nulo e `permanencia_horas` nula.
- `forcado = true` quer dizer que o processo saiu com item obrigatório pendente; `retrocesso = true`, que voltou de etapa. Nos dois casos a justificativa é obrigatória. Quem pode forçar é conferido na E172, com `comex_pode_forcar_etapa()`.
- `permanencia_horas` é o tempo na etapa anterior, calculado pela E172 a partir de `processo_importacao.etapa_desde`.
- A visão `vw_lead_time_etapa` (E196) e a tela de linha do tempo leem daqui.
- O gatilho de `updated_at` fica ligado pelo critério geral, mas nunca dispara, porque o `UPDATE` é recusado antes.
- Casos do teste: `INSERT` como dono do banco (feliz); `UPDATE` (recusa `42501`); `DELETE` (recusa `42501`); `TRUNCATE` (recusa `42501`); `INSERT` como comprador (recusa `42501`, sem `GRANT`); `forcado = true` sem justificativa (recusa `23514`); `retrocesso = true` com justificativa (aceita); leitor lê as linhas da própria empresa.

**Pronto quando**
- [ ] A tabela tem as 10 colunas do contrato, as padrão e nenhuma coluna `cancelado_em`.
- [ ] `UPDATE`, `DELETE` e `TRUNCATE` são recusados para qualquer papel.
- [ ] `authenticated` só tem `SELECT`; a tabela tem exatamente 2 políticas.
- [ ] Movimento forçado ou de retrocesso sem justificativa é recusado.
- [ ] O índice `(processo_id, movido_em)` existe.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select privilege_type from information_schema.role_table_grants
 where table_name = 'processo_etapa_historico' and grantee = 'authenticated';   -- só SELECT
select count(*) from pg_policies where tablename = 'processo_etapa_historico';  -- 2
```

**Não fazer**
- Não criar política de `INSERT` para usuário: a gravação é só pela função da E172.
- Não criar `mover_processo_etapa` nem calcular a permanência aqui.
- Não criar a visão de lead time: é a E196.

### E115 — Criar processo_checklist_item
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E109, E110, E112
- **Contrato:** tabela `processo_checklist_item` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_checklist_item.sql`, `supabase/rollbacks/<carimbo>_revert_processo_checklist_item.sql`, `supabase/tests/processo_checklist_item.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `codigo` e única `(processo_id, etapa_id, modelo_item_id)`, parcial. Pendência que seguiu com o cartão continua na etapa em que nasceu.

**O que fazer**
1. Abra `### tabela: processo_checklist_item` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 17 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id` para `processo_importacao` com `ON DELETE CASCADE`; `etapa_id` para `kanban_etapa`; `modelo_item_id` para `kanban_etapa_item_modelo`; `anexo_id` para `anexo`. `documento_id` é tardia (`processo_documento`, E121): só `uuid`.
4. Restrições de domínio: `tipo` (`tipo_item_checklist`), `status` (`status_checklist`, padrão `pendente`) e `papel_responsavel` (`papel_no_processo`).
5. Restrições de regra: `ck_processo_checklist_item_feito` com `status <> 'feito' OR feito_em IS NOT NULL`; `ck_processo_checklist_item_dispensa` com `status <> 'dispensado' OR NOT obrigatorio OR nullif(btrim(motivo_dispensa), '') IS NOT NULL`; `ordem > 0`.
6. Índices do contrato: `(processo_id, etapa_id, ordem)` e o parcial `(prazo) WHERE status = 'pendente'`; mais `(modelo_item_id)`, `(anexo_id)`, `(documento_id)` e `(responsavel_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_processo_checklist_item`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G14 com assistente, prova, reversão e teste.

**Detalhes que não podem faltar**
- É a cópia viva da lista da etapa. As linhas nascem por `instanciar_checklist_etapa` (E170). Linha com `modelo_item_id` nulo é item avulso, criado pela aba Lista de verificação.
- Dispensar item obrigatório exige motivo. A regra está na tabela e é repetida em `marcar_checklist_item` (E170).
- Item do tipo `automatico` é concluído pelo sistema: `feito_por` pode ficar nulo, `feito_em` não.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator`, `admin` e `assistente`; cancelar para `coordinator` e `admin`.
- `processo_importacao.pendencias_abertas` conta os itens obrigatórios pendentes da etapa atual. Quem recalcula são as funções da E170 e `rotina_fechar_dia` (E174), não um gatilho desta etapa.
- Esta tabela é publicada no Realtime na E126: a política de leitura precisa existir, senão ninguém recebe aviso.
- Casos do teste: assistente marca `feito` com `feito_em` (feliz); `status = 'feito'` sem `feito_em` (recusa `23514`); dispensar obrigatório sem motivo (recusa `23514`); dispensar opcional sem motivo (aceita); leitor tenta alterar (linha não muda); comprador preenche `cancelado_em` (recusa `42501`); item herda o `tenant_id` do processo.

**Pronto quando**
- [ ] A tabela tem as 17 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `documento_id` existe sem chave estrangeira; as outras quatro chaves existem.
- [ ] O índice parcial de `prazo` existe com `WHERE status = 'pendente'`.
- [ ] Item obrigatório não pode ser dispensado sem motivo.
- [ ] Assistente insere e altera; leitor só lê.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select indexdef from pg_indexes
 where tablename = 'processo_checklist_item' and indexdef ilike '%where%';
-- 1 linha: índice em (prazo) com WHERE status = 'pendente'
```

**Não fazer**
- Não criar `instanciar_checklist_etapa` nem `marcar_checklist_item`: são da E170.
- Não criar a chave de `documento_id`: é a E167.
- Não recalcular `pendencias_abertas` por gatilho.

### E116 — Criar processo_marco
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E111, E112
- **Contrato:** tabela `processo_marco` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_marco.sql`, `supabase/rollbacks/<carimbo>_revert_processo_marco.sql`, `supabase/tests/processo_marco.test.sql`, `docs/banco/padrao_de_migracao.md`

**O que fazer**
1. Abra `### tabela: processo_marco` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 8 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id` para `processo_importacao`; `marco_tipo_id` para `marco_tipo`.
4. Restrições: `uq_processo_marco_processo_marco_tipo` em `(processo_id, marco_tipo_id)`, como restrição única inteira, não parcial; `ck_processo_marco_origem` (5 valores do domínio `origem_marco`, padrão `estimativa`).
5. Crie a função `processo_marco_proteger()` e o gatilho `trg_processo_marco_protege` (`BEFORE INSERT OR UPDATE`), com as três regras de "Detalhes".
6. Índice `(marco_tipo_id)`. O de `processo_id` já vem da restrição única.
7. Gatilhos padrão e `trg_fill_tenant_id_from_processo_marco`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada marco tem quatro datas: `previsto_original` (primeiro plano), `previsto_atual` (replanejado), `realizado_em` (aceito pelo sistema) e `realizado_rastreio_em` (o que a fonte de rastreio informou).
- Regra 1 do gatilho: no `INSERT`, se `previsto_atual` é nulo, recebe `previsto_original`.
- Regra 2: `previsto_original` é gravado uma vez. `UPDATE` que troca um valor já preenchido levanta erro de regra de negócio (código `CX` novo, regra comum 7) com "O previsto original não muda; replaneje em previsto_atual."
- Regra 3: dado digitado não é sobrescrito pelo rastreio. Se a linha tem `origem = 'manual'` e `realizado_em` preenchido, `UPDATE` com `origem` igual a `rastreio` ou `estimativa` levanta erro de regra de negócio (outro código `CX` novo) com "Data digitada por pessoa não é sobrescrita pelo rastreio." A coluna `realizado_rastreio_em` pode ser gravada sempre: a tela mostra a diferença entre as duas.
- A restrição única é inteira para `registrar_marco` (E173) poder usar `ON CONFLICT (processo_id, marco_tipo_id)`.
- As datas-resumo de `processo_importacao` (`etd`, `eta`, `data_chegada`, `data_registro_declaracao`, `data_desembaraco`, `data_entrega`) são atualizadas por `registrar_marco`, não aqui.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator` e `admin`; cancelar para `coordinator` e `admin`.
- Casos do teste: comprador insere marco previsto (feliz, e `previsto_atual` é copiado); mesmo marco duas vezes no processo (recusa `23505`); troca de `previsto_original` (recusa com o primeiro código `CX` da etapa); marco manual realizado recebe `UPDATE` com `origem = 'rastreio'` (recusa com o segundo); o mesmo marco recebe só `realizado_rastreio_em` (aceita); `origem` fora do domínio (recusa `23514`).

**Pronto quando**
- [ ] A tabela tem as 8 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Um processo não aceita dois registros do mesmo marco.
- [ ] `previsto_original` não muda depois de gravado.
- [ ] Marco realizado por pessoa não aceita troca de origem para rastreio.
- [ ] `realizado_rastreio_em` é gravável em qualquer situação.
- [ ] Os dois códigos `CX` da etapa estão na tabela "Códigos de erro" de `docs/banco/padrao_de_migracao.md`.
- [ ] As quatro políticas existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select conname, contype from pg_constraint
 where conrelid = 'public.processo_marco'::regclass and contype in ('u','f') order by 1;
-- 1 restrição única (u) e 3 chaves estrangeiras (f): processo_id, marco_tipo_id e tenant_id
```

**Não fazer**
- Não criar `registrar_marco` nem `recalcular_previsoes_processo`: são da E173.
- Não criar os marcos previstos de um processo: é `criar_processo` (E175).
- Não atualizar `processo_importacao` por gatilho desta tabela.

### E117 — Criar pedido_exterior
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E043, E061, E062, E071, E072, E083, E085, E090, E112
- **Contrato:** tabela `pedido_exterior` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_pedido_exterior.sql`, `supabase/rollbacks/<carimbo>_revert_pedido_exterior.sql`, `supabase/tests/pedido_exterior.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `prazo_reclamacao_dias`, padrão 30. `data_carga_pronta_atual` é cópia do último andamento.

**O que fazer**
1. Abra `### tabela: pedido_exterior` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 31 colunas do contrato, as padrão e as de cancelamento.
3. Crie as 8 chaves estrangeiras: `empresa_id`, `fornecedor_id`, `contato_id` (`fornecedor_contato`), `cotacao_id` (`cotacao_fornecedor`), `contrato_id` (`contrato_fornecedor`), `moeda_id`, `incoterm_id` e `amostra_de_ouro_id` (`amostra`).
4. Restrições de domínio: `gatilho_sinal` e `gatilho_saldo` (7 valores de `gatilho_pagamento`) e `status` (10 valores de `status_pedido`).
5. Restrições de regra: `ck_pedido_exterior_codigo` com `codigo ~ '^PO-[0-9]{4}-[0-9]{4,}$'`; `ck_pedido_exterior_percentuais` com `pct_sinal BETWEEN 0 AND 100`, `tolerancia_quantidade_pct BETWEEN 0 AND 100` e `multa_atraso_pct_dia >= 0`; `ck_pedido_exterior_valor` com `valor_total >= 0`; `ck_pedido_exterior_dias_apos_bl` com `(gatilho_sinal <> 'dias_apos_bl' AND gatilho_saldo <> 'dias_apos_bl') OR dias_apos_bl > 0`; `ck_pedido_exterior_proforma` com `NOT proforma_conferida OR numero_proforma IS NOT NULL`; `ck_pedido_exterior_situacao` com `(status = 'cancelado') = (cancelado_em IS NOT NULL)`.
6. Índices do contrato: `(fornecedor_id, data_pedido DESC)` e `(status)`; mais um por chave estrangeira e `(supply_pedido_compra_id)`.
7. Crie a função de gatilho `fill_tenant_id_from_pedido()`, igual à da E112, lendo `pedido_exterior` pelo `NEW.pedido_id`. A E118 e a E120 usam.
8. Gatilhos padrão; `trg_fill_tenant_id_from_pedido_exterior`, com `fill_tenant_id_from_empresa()` (E062); e `trg_pedido_exterior_cancelamento` (`BEFORE INSERT OR UPDATE OF status, cancelado_em`), com `sincronizar_status_cancelado()` (E112). RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- Os padrões do contrato são a condição mais comum com fábrica chinesa: 30% de sinal na confirmação e saldo contra cópia do BL (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 7).
- Um pedido pode sair em vários processos e um processo pode juntar vários pedidos. Por isso o pedido não tem `processo_id`: a ligação é `processo_item.pedido_item_id` (E119).
- `supply_pedido_compra_id` é chave de outro sistema: sem chave estrangeira. Só é preenchida se o dono decidir espelhar o pedido no Supply (decisão D-05).
- `exige_inspecao` nasce `true`. `amostra_de_ouro_id` aponta a amostra aprovada que serve de referência do lote.
- Colunas de valor (regra comum 10): `valor_total`, `pct_sinal` e `multa_atraso_pct_dia`.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator` e `admin`; cancelar para `coordinator` e `admin`.
- `codigo` não tem padrão até a E168 ligar `gerar_codigo('PO')`. No teste, informe o código.
- Casos do teste: comprador insere (feliz, com os padrões 30 e `contra_copia_do_bl`); `pct_sinal = 130` (recusa `23514`); `gatilho_saldo = 'dias_apos_bl'` sem `dias_apos_bl` (recusa `23514`); `proforma_conferida = true` sem número (recusa); coordenador grava `status = 'cancelado'` com motivo e `cancelado_em` fica preenchido; o mesmo sem motivo (recusa `23514`); comprador cancela (recusa `42501`); assistente insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] A tabela tem as 31 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 8 chaves estrangeiras do contrato, mais a de `tenant_id`, e nenhuma em `supply_pedido_compra_id`.
- [ ] Os 2 índices do contrato existem.
- [ ] As seis restrições de regra recusam o dado inválido.
- [ ] `fill_tenant_id_from_pedido()` existe.
- [ ] O `COMMENT ON TABLE` lista as colunas de valor.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select column_name, column_default from information_schema.columns
 where table_name = 'pedido_exterior' and column_name in ('pct_sinal','gatilho_sinal','gatilho_saldo','status')
 order by 1;
-- gatilho_saldo 'contra_copia_do_bl', gatilho_sinal 'na_confirmacao', pct_sinal 30, status 'rascunho'
```

**Não fazer**
- Não criar os itens: é a E118.
- Não gerar as parcelas de pagamento: a tabela é da E147.
- Não criar `criar_processo_de_cotacao` (E176) nem espelhar o pedido no Supply (E293).

### E118 — Criar pedido_item
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E044, E050, E068, E117
- **Contrato:** tabela `pedido_item` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_pedido_item.sql`, `supabase/rollbacks/<carimbo>_revert_pedido_item.sql`, `supabase/tests/pedido_item.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Não há máscara de valor por papel (decisão D-13).

**O que fazer**
1. Abra `### tabela: pedido_item` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 20 colunas do contrato, as padrão e as de cancelamento.
3. Declare `valor_total numeric(18,2) GENERATED ALWAYS AS (round(quantidade * preco_unitario, 2)) STORED`.
4. Chaves estrangeiras: `pedido_id` para `pedido_exterior` com `ON DELETE CASCADE`; `produto_id`, `ncm_id` e `unidade_id` com `RESTRICT`.
5. Restrições: `ck_pedido_item_quantidades` com `quantidade > 0`, `quantidade_alocada >= 0` e `quantidade_recebida >= 0`; `ck_pedido_item_preco` com `preco_unitario >= 0`; `ck_pedido_item_embalagem` com `unidades_por_caixa`, `caixa_cbm`, `caixa_peso_bruto_kg` e `peso_liquido_unit_kg` maiores que zero quando preenchidos; `ordem > 0`.
6. Índices: `(pedido_id, ordem)`, `(produto_id)`, `(ncm_id)` e `(unidade_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_pedido_item`, com `fill_tenant_id_from_pedido()` (E117).
8. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- `descricao_en` é obrigatória: é o texto que vai na proforma e na invoice.
- `ncm_id` é a classificação brasileira; `hs_fornecedor` é o código que o fornecedor usa, em texto livre. Os dois ficam para a conferência cruzada (E179) comparar.
- `quantidade_alocada` e `quantidade_recebida` são saldos: quem grava são os gatilhos de saldo da E177. Ninguém digita. Nesta etapa só existem com padrão 0.
- A regra "alocado não passa do pedido mais a tolerância" depende de `pedido_exterior.tolerancia_quantidade_pct` e fica na função `alocar_item_pedido` (E177), não em `CHECK`.
- `caixa_cbm`, `caixa_peso_bruto_kg` e `unidades_por_caixa` alimentam a cubagem e o rateio por peso e por volume.
- Colunas de valor (regra comum 10): `preco_unitario` e `valor_total`.
- Políticas: iguais às da E117.
- Casos do teste: comprador insere item com quantidade 1000,5 e preço 1,2345 e lê `valor_total = 1235.12` (feliz); gravar `valor_total` direto (recusa `428C9`); `quantidade = 0` (recusa `23514`); `preco_unitario` negativo (recusa); assistente insere (recusa `42501`); o item herda o `tenant_id` do pedido.

**Pronto quando**
- [ ] A tabela tem as 20 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `valor_total` é coluna gerada e não aceita valor digitado.
- [ ] `pedido_id` tem `ON DELETE CASCADE`; as outras três chaves têm `RESTRICT`.
- [ ] `quantidade_alocada` e `quantidade_recebida` nascem 0.
- [ ] O `COMMENT ON TABLE` lista as colunas de valor.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select column_name, is_generated from information_schema.columns
 where table_name = 'pedido_item' and is_generated = 'ALWAYS';   -- valor_total
```

**Não fazer**
- Não criar gatilho que atualize `quantidade_alocada`: é a E177.
- Não criar `vw_pedido_saldo`: é a E195.
- Não conferir a soma dos itens contra `pedido_exterior.valor_total` por restrição.

### E119 — Criar processo_item
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041, E044, E050, E068, E071, E112, E118
- **Contrato:** tabela `processo_item` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_item.sql`, `supabase/rollbacks/<carimbo>_revert_processo_item.sql`, `supabase/tests/processo_item.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Não há máscara de valor por papel (decisão D-13).

**O que fazer**
1. Abra `### tabela: processo_item` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 25 colunas do contrato, as padrão e as de cancelamento.
3. Declare as duas colunas geradas:
   - `valor_total numeric(18,2) GENERATED ALWAYS AS (round(quantidade * preco_unitario, 2)) STORED`;
   - `economia_pct numeric(6,2) GENERATED ALWAYS AS (CASE WHEN preco_nacional_ref_brl > 0 AND coalesce(custo_unit_realizado_brl, custo_unit_previsto_brl) IS NOT NULL THEN greatest(round((preco_nacional_ref_brl - coalesce(custo_unit_realizado_brl, custo_unit_previsto_brl)) / preco_nacional_ref_brl * 100, 2), -9999.99) END) STORED`.
4. Chaves estrangeiras: `processo_id` para `processo_importacao` com `ON DELETE CASCADE`; `pedido_item_id`, `produto_id`, `ncm_id`, `fabricante_fornecedor_id` (`fornecedor_exterior`), `pais_origem_id` e `unidade_id` com `RESTRICT`. `conteiner_id` é tardia (E128): só `uuid`.
5. Restrições: `quantidade > 0`; `preco_unitario >= 0`; pesos, `cbm`, `caixas` e `quantidade_recebida` não negativos; `ck_processo_item_pesos` com `peso_bruto_kg >= peso_liquido_kg` quando os dois existem; os três custos e o preço nacional não negativos.
6. Índices do contrato: `(processo_id, ordem)`, `(produto_id)` e `(pedido_item_id)`; mais `(ncm_id)`, `(fabricante_fornecedor_id)`, `(pais_origem_id)`, `(unidade_id)` e `(conteiner_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_processo_item`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada linha aloca parte ou todo de um item de pedido neste processo. `pedido_item_id` nulo é item digitado sem pedido.
- `economia_pct` usa o custo realizado quando existe e o previsto quando não. O piso de -9999,99 evita erro de estouro quando o custo é muito maior que o preço nacional.
- `fabricante_fornecedor_id` só é preenchido quando o fabricante real difere do exportador. A declaração pede os dois.
- `exige_licenca` e `tem_antidumping` são gravados por `verificar_conformidade_processo` (E180). `custo_unit_previsto_brl` e `custo_unit_realizado_brl`, por `ratear_custos_processo` (E184) e pela simulação.
- Colunas de valor (regra comum 10): `preco_unitario`, `valor_total`, `custo_unit_previsto_brl`, `custo_unit_realizado_brl`, `preco_nacional_ref_brl` e `economia_pct`.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator` e `admin`; cancelar para `coordinator` e `admin`.
- Casos do teste: quantidade 250 e preço 3,1999 dão `valor_total = 799.98`; preço nacional 10 e custo previsto 7,50 dão `economia_pct = 25.00`; com custo realizado 8 passa a 20.00; sem preço nacional fica nulo; preço nacional 0,01 e custo 5 dão -9999.99; `quantidade = 0` (recusa `23514`); gravar `economia_pct` direto (recusa `428C9`); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 25 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `valor_total` e `economia_pct` são colunas geradas.
- [ ] `conteiner_id` existe sem chave estrangeira; as outras 7 chaves existem.
- [ ] Os 3 índices do contrato existem.
- [ ] Os cinco cálculos do teste dão os valores esperados.
- [ ] O `COMMENT ON TABLE` lista as colunas de valor.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select column_name from information_schema.columns
 where table_name = 'processo_item' and is_generated = 'ALWAYS' order by 1;   -- economia_pct, valor_total
```

**Não fazer**
- Não criar `alocar_item_pedido` nem gatilho que mexa em `pedido_item.quantidade_alocada`: são da E177.
- Não criar a chave de `conteiner_id`: é a E167.
- Não calcular custo por unidade aqui: é o rateio da E184.

### E120 — Criar producao_acompanhamento
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E086, E112, E117
- **Contrato:** tabela `producao_acompanhamento` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_producao_acompanhamento.sql`, `supabase/rollbacks/<carimbo>_revert_producao_acompanhamento.sql`, `supabase/tests/producao_acompanhamento.test.sql`

**O que fazer**
1. Abra `### tabela: producao_acompanhamento` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 11 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `pedido_id` para `pedido_exterior`; `processo_id` para `processo_importacao`; `interacao_id` para `interacao_fornecedor`.
4. Restrições: `ck_producao_acompanhamento_marco` (8 valores de `marco_producao`); `ck_producao_acompanhamento_fonte` (8 valores de `canal_contato`, em `plano/contrato/dados_05_sourcing.md`); `ck_producao_acompanhamento_pct` com `pct_concluido BETWEEN 0 AND 100`.
5. Crie a função `producao_acompanhamento_calcular_atraso()` e o gatilho `trg_producao_acompanhamento_atraso` (`BEFORE INSERT OR UPDATE OF data_pronta_informada, pedido_id`): `atraso_dias := data_pronta_informada - (select data_carga_pronta_prometida from pedido_exterior where id = NEW.pedido_id)`. Sem uma das duas datas, fica nulo.
6. Índices: o do contrato, `(pedido_id, informado_em DESC)`, mais `(processo_id)` e `(interacao_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_producao_acompanhamento`, com `fill_tenant_id_from_pedido()` (E117).
8. RLS, `GRANT`, políticas do grupo G14 com assistente, prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada linha é uma notícia da produção: marco, percentual, texto e, se o fornecedor mudou a data, a nova previsão de carga pronta.
- `atraso_dias` é sempre contra a data prometida no pedido. Valor negativo quer dizer adiantado.
- As fotos ficam em `anexo`, com `entidade_tipo = 'producao_acompanhamento'` e `entidade_id` igual ao `id` da linha. Esta tabela não tem coluna de arquivo.
- A função de borda `pedido-publico` (E280) grava aqui com `service_role`, em nome do fornecedor: `registrado_por` fica nulo e o `tenant_id` vem do pedido pelo gatilho.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator`, `admin` e `assistente`; cancelar para `coordinator` e `admin`.
- O acompanhamento semanal com foto é item da etapa `producao` do manual (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 5).
- Casos do teste: pedido com data prometida 10/03/2027 e linha com `data_pronta_informada` 17/03/2027 dá `atraso_dias = 7` (feliz); sem `data_pronta_informada`, `atraso_dias` nulo; `pct_concluido = 120` (recusa `23514`); `marco` fora do domínio (recusa); assistente insere (aceita); leitor insere (recusa `42501`); inserção como `service_role` sem `tenant_id` herda o do pedido.

**Pronto quando**
- [ ] A tabela tem as 11 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `atraso_dias` é calculado pelo gatilho nos dois sentidos (atraso e adiantamento).
- [ ] Inserção sem sessão recebe o `tenant_id` do pedido.
- [ ] Assistente grava; leitor não.
- [ ] O índice `(pedido_id, informado_em DESC)` existe.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select tgname from pg_trigger
 where tgrelid = 'public.producao_acompanhamento'::regclass and not tgisinternal order by 1;
-- a_fill_tenant_id, trg_fill_tenant_id_from_producao_acompanhamento,
-- trg_producao_acompanhamento_atraso, trg_producao_acompanhamento_updated_at
```

**Não fazer**
- Não atualizar `pedido_exterior.data_carga_pronta_atual` nem `status` por gatilho: o contrato não define quem faz (ver lacunas).
- Não abrir o alerta `PRODUCAO_ATRASADA`: regras de alerta são da E191 e da E217.
- Não criar a função de borda `pedido-publico`: é a E280.

### E121 — Criar processo_documento
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E059, E112, E117
- **Contrato:** tabela `processo_documento` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_documento.sql`, `supabase/rollbacks/<carimbo>_revert_processo_documento.sql`, `supabase/tests/processo_documento.test.sql`

**O que fazer**
1. Abra `### tabela: processo_documento` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 19 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id`, `documento_tipo_id`, `pedido_id` (`pedido_exterior`) e `anexo_id`. `embarque_id` é tardia (E127): só `uuid`.
4. Restrições de lista: `ck_processo_documento_situacao` com os 8 valores do contrato (`pendente`, `solicitado`, `recebido`, `em_conferencia`, `com_divergencia`, `aprovado`, `substituido`, `nao_se_aplica`); `ck_processo_documento_extraido_por` com `pessoa`, `ia`, `ia_revisada`.
5. Restrições de regra: `ck_processo_documento_aprovacao` com `situacao <> 'aprovado' OR (conferido_por IS NOT NULL AND conferido_em IS NOT NULL)`; `ck_processo_documento_ia` com `situacao <> 'aprovado' OR extraido_por IS DISTINCT FROM 'ia'`; `ck_processo_documento_original` com `NOT original_recebido OR original_recebido_em IS NOT NULL`; `versao >= 1`; `jsonb_typeof(divergencias) = 'array'`; `dados_extraidos IS NULL OR jsonb_typeof(dados_extraidos) = 'object'`.
6. Índices do contrato: `(processo_id, documento_tipo_id)` e `(situacao)`; mais `(embarque_id)`, `(pedido_id)`, `(anexo_id)` e `(documento_tipo_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_processo_documento`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G14 com assistente, prova, reversão e teste.

**Detalhes que não podem faltar**
- O arquivo fica no Storage e em `anexo`; aqui ficam tipo, número, situação, versão e o resultado das conferências.
- Leitura por IA nunca vale sem revisão (decisão DEC-13): documento com `extraido_por = 'ia'` não pode ser aprovado. Depois da revisão, a tela grava `ia_revisada`. A função de borda `documento-extrair` só grava `dados_extraidos` e `extraido_por`.
- Aprovar exige quem conferiu e quando.
- Versão nova é linha nova com `versao` maior; a linha anterior passa a `substituido`. A troca é feita pela tela da aba Documentos (E361); a tabela só guarda.
- `original_recebido` serve aos documentos com via física, como o BL original (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 8).
- `divergencias` recebe o resumo da conferência cruzada (E179). O detalhe campo a campo fica em `conferencia_cruzada` (E122).
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator`, `admin` e `assistente`; cancelar para `coordinator` e `admin`. A função de borda `pedido-publico` grava com `service_role`.
- Casos do teste: assistente insere documento `recebido` (feliz); aprovar sem `conferido_por` (recusa `23514`); aprovar com `extraido_por = 'ia'` (recusa `23514`); aprovar com `ia_revisada` e conferente (aceita); `situacao` fora da lista (recusa); `divergencias = '{}'` (recusa); leitor altera (linha não muda).

**Pronto quando**
- [ ] A tabela tem as 19 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `embarque_id` existe sem chave estrangeira; as outras 4 chaves existem.
- [ ] Documento lido só por IA não pode ficar `aprovado`.
- [ ] Aprovação sem conferente é recusada.
- [ ] Os 2 índices do contrato existem.
- [ ] Assistente grava; leitor só lê.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select conname from pg_constraint
 where conrelid = 'public.processo_documento'::regclass and contype = 'c' and conname like '%_ia';
-- ck_processo_documento_ia
```

**Não fazer**
- Não criar as funções de borda `documento-extrair` (E272) e `documento-conferir` (E273).
- Não criar `vw_documento_pendente`: é a E195.
- Não criar a chave de `embarque_id` nem a de `processo_checklist_item.documento_id`: são da E167.

### E122 — Criar conferencia_cruzada
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E112
- **Contrato:** tabela `conferencia_cruzada` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_conferencia_cruzada.sql`, `supabase/rollbacks/<carimbo>_revert_conferencia_cruzada.sql`, `supabase/tests/conferencia_cruzada.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `valor_pago`.

**O que fazer**
1. Abra `### tabela: conferencia_cruzada` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 16 colunas do contrato, as padrão e as de cancelamento.
3. Chave estrangeira: `processo_id` para `processo_importacao`.
4. Restrições: `ck_conferencia_cruzada_gravidade` (5 valores do domínio `severidade`); `ck_conferencia_cruzada_divergencia` com `confere OR gravidade IS NOT NULL`; `ck_conferencia_cruzada_resolucao` com `NOT resolvido OR nullif(btrim(resolucao), '') IS NOT NULL`.
5. Índices: o do contrato, `(processo_id, confere)`, e `(processo_id, executada_em DESC)`.
6. Gatilhos padrão e `trg_fill_tenant_id_from_conferencia_cruzada`, com `fill_tenant_id_from_processo()`.
7. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada linha é um campo comparado entre pedido, proforma, invoice, packing list, BL e declaração. Os seis valores ficam em texto, como apareceram em cada documento. `campo` é texto livre (quantidade, valor, peso bruto, volumes, NCM, descrição, consignatário, incoterm, porto); `item_ref` identifica o item quando o campo é por item.
- As linhas de uma execução têm o mesmo `executada_em`: a função `executar_conferencia_cruzada` (E179) grava todas na mesma transação.
- Linha que não confere precisa de gravidade: é ela que decide a severidade do alerta `DIVERGENCIA_DOCUMENTAL` (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5).
- `tolerancia_aplicada` registra a tolerância usada, lida de `configuracao_sistema` (`tolerancia_conferencia_peso_pct`, `tolerancia_conferencia_valor_pct`) pela E179.
- Resolver uma divergência exige o texto da resolução. Resolver não apaga a linha.
- Quando `campo` é de preço, as colunas `valor_pedido`, `valor_proforma`, `valor_invoice`, `valor_packing`, `valor_bl` e `valor_declaracao` guardam dinheiro: liste as seis como colunas de valor (regra comum 10).
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator` e `admin`; cancelar para `coordinator` e `admin`.
- Casos do teste: linha que confere, sem gravidade (feliz); linha que não confere, sem gravidade (recusa `23514`); `resolvido = true` sem `resolucao` (recusa `23514`); `gravidade` fora do domínio (recusa); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 16 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Divergência sem gravidade é recusada.
- [ ] Resolução sem texto é recusada.
- [ ] O índice `(processo_id, confere)` existe.
- [ ] O `COMMENT ON TABLE` lista as seis colunas de valor.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.conferencia_cruzada'::regclass and contype = 'c';
-- 4: gravidade, divergencia, resolucao e cancelamento
```

**Não fazer**
- Não criar `executar_conferencia_cruzada`: é a E179.
- Não comparar documentos por gatilho.
- Não abrir alerta nem ocorrência a partir desta tabela.

### E123 — Criar ocorrencia
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E063, E112
- **Contrato:** tabela `ocorrencia` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_ocorrencia.sql`, `supabase/rollbacks/<carimbo>_revert_ocorrencia.sql`, `supabase/tests/ocorrencia.test.sql`

**O que fazer**
1. Abra `### tabela: ocorrencia` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 20 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id` e `parceiro_id`. `embarque_id` (E127) e `risco_catalogo_id` (E159) são tardias: só `uuid`.
4. Restrições de domínio: `tipo` (25 valores de `tipo_ocorrencia`), `severidade` (5 valores, padrão `media`) e `status` (5 valores de `status_ocorrencia`, padrão `aberta`). `ck_ocorrencia_detectada_por` com `pessoa`, `rastreio`, `regra`, `parceiro`.
5. Restrições de regra: `ck_ocorrencia_codigo` com `codigo ~ '^OCO-[0-9]{4}-[0-9]{4,}$'`; `ck_ocorrencia_encerramento` com `(status IN ('resolvida','encerrada_sem_solucao')) = (encerrada_em IS NOT NULL)`; `ck_ocorrencia_solucao` com `status <> 'resolvida' OR solucao_md IS NOT NULL`; `ck_ocorrencia_impacto` com `impacto_dias >= 0` e `impacto_custo_brl >= 0` quando preenchidos.
6. Índices do contrato: `(processo_id)` e `(status, severidade)`; mais `(embarque_id)`, `(parceiro_id)`, `(risco_catalogo_id)` e `(responsavel_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_ocorrencia`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G14 com assistente, prova, reversão e teste.

**Detalhes que não podem faltar**
- Ocorrência é tudo o que sai do previsto: atraso, reprovação, divergência, rolagem, avaria, exigência, canal amarelo, vermelho ou cinza, sobreestadia, custo extra. Os 25 tipos cobrem as exceções levantadas em `pesquisa/04_plataformas_globais.md`, seção B.
- Toda ocorrência tem impacto em dias e em reais; ao resolver, a solução é obrigatória. A lição fica em `licao_aprendida` (E165), que aponta para cá.
- `detectada_por` diz a origem: pessoa na tela, evento de rastreio (E178), regra de alerta com `cria_ocorrencia` (E191) ou parceiro por link. `parceiro_id` é quem precisa agir; `responsavel_id` é quem cobra, do lado da empresa.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator`, `admin` e `assistente`; cancelar para `coordinator` e `admin`.
- Coluna de valor (regra comum 10): `impacto_custo_brl`.
- `codigo` não tem padrão até a E168 ligar `gerar_codigo('OCO')`. No teste, informe o código.
- O tipo `ocorrencia.aberta` do kit de eventos é do Estoki. Não publique evento nesta etapa.
- Casos do teste: assistente abre ocorrência (feliz); `status = 'resolvida'` sem `solucao_md` (recusa `23514`); `status = 'resolvida'` sem `encerrada_em` (recusa `23514`); `encerrada_em` preenchida com `status = 'aberta'` (recusa); `tipo` fora do domínio (recusa); leitor insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 20 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `embarque_id` e `risco_catalogo_id` existem sem chave estrangeira.
- [ ] Encerrar exige data e, quando resolvida, a solução.
- [ ] Os 2 índices do contrato existem.
- [ ] Assistente abre e altera ocorrência; leitor só lê.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.ocorrencia'::regclass and contype = 'f';   -- 3 (processo_id, parceiro_id e tenant_id)
```

**Não fazer**
- Não criar as chaves de `embarque_id` e de `risco_catalogo_id`: são da E167.
- Não criar ocorrência por gatilho de outra tabela.
- Não publicar evento do ecossistema nem criar tarefa.

### E124 — Criar processo_risco
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E112, E123
- **Contrato:** tabela `processo_risco` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processo_risco.sql`, `supabase/rollbacks/<carimbo>_revert_processo_risco.sql`, `supabase/tests/processo_risco.test.sql`

**O que fazer**
1. Abra `### tabela: processo_risco` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 11 colunas do contrato, as padrão e as de cancelamento.
3. Declare `pontuacao smallint GENERATED ALWAYS AS ((probabilidade * impacto)::smallint) STORED`.
4. Chaves estrangeiras: `processo_id` para `processo_importacao`; `ocorrencia_id` para `ocorrencia`. `risco_catalogo_id` é obrigatória e tardia (E159): `uuid NOT NULL`, sem `REFERENCES`.
5. Restrições: `ck_processo_risco_probabilidade` e `ck_processo_risco_impacto` com `BETWEEN 1 AND 5`; `ck_processo_risco_status` (6 valores de `status_risco`, padrão `identificado`); `uq_processo_risco_processo_risco_catalogo` em `(processo_id, risco_catalogo_id)`.
6. Índices: `(risco_catalogo_id)`, `(ocorrencia_id)` e `(processo_id, pontuacao DESC)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_processo_risco`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- `pontuacao` vai de 1 a 25. A aba Riscos monta a matriz de probabilidade por impacto com ela.
- As linhas nascem por `sugerir_riscos_processo` (E181), a partir da biblioteca de riscos, e por pessoa na aba Riscos. A restrição única impede o mesmo risco duas vezes no processo e deixa a função rodar de novo sem duplicar.
- `motivo_md` diz por que o risco entrou neste processo; `mitigacao_md`, o que foi combinado fazer.
- `ocorrencia_id` liga o risco à ocorrência quando ele se materializa.
- `processo_importacao.nivel_risco` é a maior pontuação entre os riscos abertos. O contrato não diz qual função mantém: não crie gatilho para isso nesta etapa (ver lacunas).
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator` e `admin`; cancelar para `coordinator` e `admin`.
- No teste, use um `uuid` qualquer em `risco_catalogo_id`: a tabela `risco_catalogo` ainda não existe.
- Casos do teste: probabilidade 4 e impacto 5 dão `pontuacao = 20` (feliz); mesmo risco duas vezes no processo (recusa `23505`); `probabilidade = 6` (recusa `23514`); `impacto = 0` (recusa); gravar `pontuacao` direto (recusa `428C9`); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 11 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `pontuacao` é coluna gerada.
- [ ] `risco_catalogo_id` é obrigatória e não tem chave estrangeira.
- [ ] O par processo e risco é único.
- [ ] As quatro políticas existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select generation_expression from information_schema.columns
 where table_name = 'processo_risco' and column_name = 'pontuacao';
-- expressão com probabilidade * impacto, convertida para smallint
```

**Não fazer**
- Não criar `sugerir_riscos_processo`: é a E181.
- Não criar a chave de `risco_catalogo_id`: é a E167.
- Não atualizar `processo_importacao.nivel_risco` por gatilho.

### E125 — Criar reclamacao_fornecedor
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E071, E112, E117, E123
- **Contrato:** tabela `reclamacao_fornecedor` (`plano/contrato/dados_06_processo.md`); grupo G14 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_reclamacao_fornecedor.sql`, `supabase/rollbacks/<carimbo>_revert_reclamacao_fornecedor.sql`, `supabase/tests/reclamacao_fornecedor.test.sql`

**O que fazer**
1. Abra `### tabela: reclamacao_fornecedor` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 16 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id`, `pedido_id` (`pedido_exterior`), `fornecedor_id` (`fornecedor_exterior`), `ocorrencia_id` e `moeda_id`.
4. Restrições de lista, com os valores do contrato: `motivo` (7 valores), `status` (5 valores, padrão `aberta`) e `acordo_tipo` (5 valores).
5. Restrições de regra: `ck_reclamacao_fornecedor_codigo` com `codigo ~ '^REC-[0-9]{4}-[0-9]{4,}$'`; `ck_reclamacao_fornecedor_moeda` com `(valor_pleiteado IS NULL AND valor_acordado IS NULL) OR moeda_id IS NOT NULL`; `ck_reclamacao_fornecedor_valores` com `valor_pleiteado`, `valor_acordado` e `quantidade_afetada` não negativos; `ck_reclamacao_fornecedor_acordo` com `status <> 'acordo' OR acordo_tipo IS NOT NULL`; `ck_reclamacao_fornecedor_encerramento` com `status <> 'encerrada' OR encerrada_em IS NOT NULL`.
6. Índices: `(processo_id)`, `(pedido_id)`, `(fornecedor_id, aberta_em DESC)`, `(ocorrencia_id)`, `(moeda_id)` e `(status)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_reclamacao_fornecedor`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G14, prova, reversão e teste.

**Detalhes que não podem faltar**
- A reclamação é o pleito contra o fornecedor por qualidade, falta, atraso, especificação, embalagem ou documento, com o acordo obtido: reembolso, desconto no próximo pedido, reposição, crédito ou nenhum. `acordo_cumprido` fica nulo enquanto não se sabe; `true` ou `false` depois.
- Valor em moeda estrangeira sempre vem com a moeda (`plano/contrato/dados_00_convencoes.md`, seção 2).
- A tela de conferência de recebimento abre reclamação a partir da divergência (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 13). O risco típico é perder o prazo de reclamação: por isso `aberta_em` é obrigatória.
- A visão `vw_fornecedor_placar` (E196) conta as reclamações por fornecedor.
- Colunas de valor (regra comum 10): `valor_pleiteado` e `valor_acordado`.
- Políticas: leitura para todos da empresa; inserção e alteração para `buyer`, `coordinator` e `admin`; cancelar para `coordinator` e `admin`.
- `codigo` não tem padrão até a E168 ligar `gerar_codigo('REC')`. No teste, informe o código.
- Casos do teste: comprador abre reclamação por falta (feliz); `valor_pleiteado` sem `moeda_id` (recusa `23514`); `status = 'acordo'` sem `acordo_tipo` (recusa `23514`); `status = 'encerrada'` sem `encerrada_em` (recusa); `motivo` fora da lista (recusa); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 16 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 5 chaves estrangeiras do contrato, mais a de `tenant_id`.
- [ ] Valor sem moeda, acordo sem tipo e encerramento sem data são recusados.
- [ ] As quatro políticas existem e o teste por papel passa.
- [ ] O `COMMENT ON TABLE` lista as colunas de valor.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.reclamacao_fornecedor'::regclass and contype = 'f';   -- 6 (5 do contrato + tenant_id)
```

**Não fazer**
- Não criar a tela (aba Qualidade, E371) nem redigir mensagem ao fornecedor (E277).
- Não recalcular a nota do fornecedor: é da E189 e da E196.
- Não abrir ocorrência por gatilho.

### E126 — Publicar no Realtime as tabelas que as telas acompanham ao vivo
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E027, E112, E115
- **Contrato:** sem item de tabela novo; orientam a etapa as telas `/`, `/notificacoes`, `/processos` e a aba Lista de verificação (`plano/contrato/telas_1_acesso_inicio_processos.md`) e `plano/contrato/permissoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_realtime_publicacao.sql`, `supabase/rollbacks/<carimbo>_revert_realtime_publicacao.sql`, `supabase/tests/realtime_publicacao.test.sql`, `docs/banco/realtime.md`

**Correções das simulações (valem sobre o texto abaixo)**
- Publique `processo_importacao`, `processo_checklist_item`, `rastreio_evento`, `alerta`, `ocorrencia` e `notifications`.

**O que fazer**
1. Confira em `supabase/config.toml` que o bloco `[realtime]` está com `enabled = true`.
2. Crie a migração com um bloco `DO` que: (a) cria a publicação `supabase_realtime` se ela não existir; (b) percorre a lista `processo_importacao`, `processo_checklist_item`, `notifications`; (c) para cada nome, se `to_regclass('public.' || nome)` não é nulo e a tabela ainda não está em `pg_publication_tables` para `supabase_realtime`, executa `ALTER PUBLICATION supabase_realtime ADD TABLE public.<nome>`.
3. Não altere `REPLICA IDENTITY`: fica o padrão.
4. No bloco `DO $prova$`, levante exceção se alguma das três tabelas estiver fora da publicação, sem RLS ligada ou sem política permissiva de `SELECT`.
5. Na reversão, retire as três tabelas com `ALTER PUBLICATION supabase_realtime DROP TABLE`, só se estiverem lá.
6. Escreva `docs/banco/realtime.md` com a lista final de cinco tabelas e a etapa que publica cada uma: `processo_importacao`, `processo_checklist_item` e `notifications` (E126); `rastreio_evento` (E129); `alerta` (E164). Copie para o documento os cuidados de "Detalhes".
7. Escreva o teste pgTAP.

**Detalhes que não podem faltar**
- `rastreio_evento` e `alerta` ainda não existem. A E129 e a E164 acrescentam cada uma a sua tabela, com o mesmo bloco `DO` do passo 2, na migração da própria tabela.
- **RLS decide quem recebe.** O Realtime só entrega a mudança de uma linha ao assinante que passa na política de `SELECT` daquela tabela. Tabela publicada sem política de leitura não entrega nada; política frouxa entrega dado de outra empresa. Por isso a prova confere as políticas.
- **O aviso leva a linha inteira.** A máscara das colunas de valor feita nas visões não vale no canal: leitor e assistente recebem a linha de `processo_importacao` como está na tabela. A tela usa o aviso só como sinal e busca o dado na visão (E310 e E329). Este ponto está nas lacunas.
- **Sem exclusão.** Aviso de `DELETE` não passa por RLS e leva só a chave. Como nada é apagado, as telas assinam só `INSERT` e `UPDATE`.
- **Identidade de réplica padrão.** Com o padrão, o aviso de `UPDATE` não leva os valores antigos. Não troque para `FULL`.
- **Custo.** Cada mudança é conferida contra a política de cada assinante. Publique só as cinco tabelas da lista.
- `notifications` vem do molde (E027) e mantém as políticas da origem: cada usuário lê só as próprias. Se a E027 já a publicou, o bloco não faz nada.
- `anon` não tem `GRANT` nessas tabelas e não recebe aviso. A migração é idempotente: rodar duas vezes não dá erro nem duplica.

**Pronto quando**
- [ ] `processo_importacao`, `processo_checklist_item` e `notifications` estão na publicação `supabase_realtime`.
- [ ] As três têm RLS ligada e pelo menos uma política permissiva de `SELECT`.
- [ ] Nenhuma das três tem `REPLICA IDENTITY FULL`.
- [ ] Aplicar a migração duas vezes seguidas não dá erro.
- [ ] `docs/banco/realtime.md` lista as cinco tabelas, a etapa de cada uma e os cuidados com RLS.
- [ ] Nenhuma tabela pública está na publicação sem política de leitura.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select tablename from pg_publication_tables
 where pubname = 'supabase_realtime' and schemaname = 'public'
   and tablename in ('processo_importacao','processo_checklist_item','notifications') order by 1;
-- 3 linhas
select p.tablename from pg_publication_tables p
 where p.pubname = 'supabase_realtime' and p.schemaname = 'public'
   and not exists (select 1 from pg_policies pol
                    where pol.schemaname = p.schemaname and pol.tablename = p.tablename
                      and pol.cmd in ('SELECT','ALL') and pol.permissive = 'PERMISSIVE');
-- 0 linhas
select relname, relreplident from pg_class
 where relname in ('processo_importacao','processo_checklist_item','notifications');
-- relreplident = 'd' nas três
```
Prova manual, depois da F21: dois navegadores em `/processos`; mover um cartão em um faz o cartão mudar no outro.

**Não fazer**
- Não publicar tabela fora da lista, nem "todas as tabelas".
- Não criar nem mudar política de `notifications`: são as do molde.
- Não criar os canais nem os ganchos do front: são da E310 e da E329.
- Não aplicar em banco de produção: vale a regra de produção de `docs/banco/padrao_de_migracao.md`.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E112, E117, E118, E119, E122, E123, E125 (grupo G14): `permissoes.md` manda que leitor e assistente não recebam as colunas de valor e "leiam pelas visões", mas o contrato não define o mecanismo. Com visões `security_invoker` (regra de `dados_11_visoes_e_funcoes.md`), a máscara só vale na visão: a leitura direta da tabela pela API e o aviso do Realtime devolvem a linha inteira. Falta decidir entre função `SECURITY DEFINER` de leitura dos valores com `GRANT` por coluna, ou tabela de valores separada com RLS por papel. As etapas gravam a lista de colunas de valor no comentário de cada tabela.
- E112: o contrato não nomeia as variáveis de sessão que liberam a troca de etapa e a gravação da saúde. As etapas adotam `comex.mover_etapa` e `comex.calcular_saude`, com valor `'on'`; a E172 e a E174 precisam usar os mesmos nomes.
- E112, E117, E127 e E133: o contrato tem `status` com o valor `cancelado` e a regra geral de cancelar por `cancelado_em`, mas não diz como os dois convivem. As etapas criam `sincronizar_status_cancelado()`, que mantém os dois iguais.
- E116: as regras "previsto original não muda" e "data digitada não é sobrescrita pelo rastreio" viram gatilho com código de erro próprio; `registrar_marco` e `recalcular_previsoes_processo` (E173) precisam respeitá-las.
- E112: nenhuma função de `dados_11_visoes_e_funcoes.md` diz que mantém `processo_importacao.bl_principal` nem `processo_importacao.nivel_risco`.
- F07 inteira: o contrato não lista por tabela as colunas `cancelado_em`, `cancelado_por` e `motivo_cancelamento` (só `anexo` e `comentario` trazem `cancelado_em`). As etapas aplicam o trio a toda tabela cujo grupo de `permissoes.md` tem quem cancele; `processo_etapa_historico` fica sem. As visões da F12 precisam filtrar `cancelado_em IS NULL`.
- F07 inteira: `dados_00_convencoes.md`, seção 5, cita `comex_pode_ler(tabela)` e `comex_pode_escrever(tabela)`; `permissoes.md` lista `comex_papel_em`, `comex_edita_financeiro` e `comex_pode_configurar`. As etapas usam os nomes de `permissoes.md`, como a E025.
- F07 inteira: `dados_00_convencoes.md` cita só o gatilho `a_fill_tenant_id`. As etapas acrescentam o padrão do molde para tabela filha, com as funções `fill_tenant_id_from_kanban_etapa()`, `fill_tenant_id_from_processo()` e `fill_tenant_id_from_pedido()`, que não estão em `dados_11_visoes_e_funcoes.md`.
- E109: `kanban_etapa` tem `tenant_id`, mas `codigo` e `(ordem) where ativo` são únicos globais. Dois grupos econômicos no mesmo banco não poderiam ter a etapa `planejamento`.
- E110: o exemplo de `campo_referencia` (`embarque.bl_numero`) cita coluna que não existe; `embarque` tem `bl_master` e `bl_house`.
- E111: `marco_tipo` está no grupo G01 de `permissoes.md`. Os códigos de exemplo no comentário do contrato (`chegada_prevista`, `carga_liberada_pelo_armador`) diferem dos do manual, seção 4 (`chegada`, `carga_liberada_pelo_armador`); a E216 precisa escolher uma lista.
- E120: o contrato não diz quem atualiza `pedido_exterior.data_carga_pronta_atual` quando o fornecedor informa nova data em `producao_acompanhamento`.
- E121: o contrato não define restrição única nem função para a troca de versão de `processo_documento`.
