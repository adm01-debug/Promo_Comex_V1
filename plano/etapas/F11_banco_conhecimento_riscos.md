# F11 — Banco: conhecimento, riscos e alertas

Objetivo da fase: criar as 9 tabelas que fazem o sistema carregar a experiência do setor e avisar a tempo: a biblioteca de riscos, o manual em artigos, o glossário, as dicas no ponto de uso, as regras do motor de alertas, os alertas gerados, as lições aprendidas, as decisões registradas e as consultas ao assistente. Antes desta fase precisam estar prontas a F01 (base de segurança e funções de autorização da E025), a F05 (`fornecedor_exterior`) e a F07 (`processo_importacao`, `ocorrencia`, `kanban_etapa_item_modelo` e a publicação no Realtime da E126). No fim, cada tabela tem RLS, as políticas do seu grupo (G10, G21, G22 ou G23), gatilhos e teste pgTAP, e `alerta` está publicada no Realtime. Não entram aqui: as cargas de riscos, regras, glossário, artigos e dicas (E217 e E218), a rotina que avalia as regras e as funções de reconhecer e resolver alerta (E191), a sugestão de riscos por processo (E181), a chave tardia de `risco_catalogo.regra_alerta_id` (E167) e o assistente (E278). Para conferir a fase inteira: `supabase db reset` sem erro, `npm run teste:banco` verde e a consulta abaixo devolvendo 9.

```sql
select count(*) from pg_tables
 where schemaname = 'public' and rowsecurity
   and tablename in ('risco_catalogo','conhecimento_artigo','glossario_termo','dica_contextual','regra_alerta',
     'alerta','licao_aprendida','decisao_registro','assistente_consulta');
```

Contrato desta fase: `plano/contrato/dados_10_conhecimento_riscos.md` (tabelas e domínios), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/permissoes.md` (grupos G10, G21, G22 e G23), `plano/contrato/fks_tardias.md`. Para entender o uso: `plano/05_MANUAL_DA_IMPORTACAO.md` (seções 5 e 8), `pesquisa/06_riscos_conformidade_glossario.md` e `plano/contrato/dados_11_visoes_e_funcoes.md`.

## Regras comuns da fase

Valem para toda etapa desta fase. Cada etapa manda aplicá-las e descreve só o que é próprio dela.

1. **Arquivos.** Migração `supabase/migrations/<carimbo>_<slug>.sql`, reversão `supabase/rollbacks/<carimbo>_revert_<slug>.sql` e teste `supabase/tests/<slug>.test.sql`, com o `<slug>` da linha "Arquivos". Parta do modelo de migração da E017 e siga a ordem de blocos de `plano/contrato/dados_00_convencoes.md`, seção 6.
2. **Colunas.** As do contrato, na ordem, mais as padrão. As quatro tabelas do grupo G21 (`risco_catalogo`, `conhecimento_artigo`, `glossario_termo`, `dica_contextual`) são `[PADRAO SEM TENANT]`: não têm `tenant_id`, nem `a_fill_tenant_id`, nem política de empresa (`dados_00_convencoes.md`, seção 3). As outras cinco têm `tenant_id`. `CK dom(x)` vira `CHECK` de nome `ck_<tabela>_<coluna>`, com os valores do bloco `### dominio: x`, copiados sem alterar.
3. **Cancelamento.** Salvo quando a etapa disser o contrário, a tabela recebe no fim `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, com a restrição `ck_<tabela>_cancelamento`: `cancelado_em IS NULL OR nullif(btrim(motivo_cancelamento), '') IS NOT NULL`. Desativar (`ativo = false`) ou despublicar é alteração; cancelar é do administrador. Nenhuma tabela recebe `GRANT DELETE` nem política de `DELETE`.
4. **Chaves estrangeiras.** Nome `fk_<tabela>_<coluna>`, `ON DELETE RESTRICT`. Coluna listada em `plano/contrato/fks_tardias.md` nasce `uuid` sem `REFERENCES`, com o comentário "chave estrangeira criada na E167".
5. **Índices.** Os do contrato, com nome `idx_<tabela>_<colunas>`, e um para cada coluna de chave estrangeira, inclusive tardia, que não seja a primeira coluna de outro índice ou de restrição única.
6. **Gatilhos.** `trg_<tabela>_updated_at` em todas; `a_fill_tenant_id` nas que têm `tenant_id`. Função de gatilho criada nesta fase é `SECURITY DEFINER`, tem `SET search_path = public, pg_temp` e recebe `REVOKE ALL ON FUNCTION ... FROM PUBLIC, anon, authenticated`.
7. **Permissões.** `ENABLE ROW LEVEL SECURITY`; `REVOKE ALL ON TABLE public.<tabela> FROM PUBLIC, anon, authenticated`; `GRANT SELECT, INSERT, UPDATE` para `authenticated` e `GRANT ALL` para `service_role`, salvo quando a etapa der menos. Políticas com `DROP POLICY IF EXISTS` antes e as funções da E025 dentro de `(select ...)`: `<tabela>_leitura`, `<tabela>_insercao` e `<tabela>_alteracao`; nas tabelas com `tenant_id`, também `tenant_isolation_<tabela>` (`AS RESTRICTIVE FOR ALL TO authenticated`, `USING` e `WITH CHECK` com `tenant_in_my_group(tenant_id)`). O `WITH CHECK` da alteração termina com `AND (cancelado_em IS NULL OR (select comex_papel_em(ARRAY['admin']::app_role[])))`.
   - **G21** (conhecimento, sem empresa): leitura `USING (true)` para todo autenticado; inserção e alteração com `comex_pode_configurar()` (coordenador, administrador).
   - **G10** (`regra_alerta`): leitura para todos da empresa; inserção e alteração com `comex_pode_configurar()`.
   - **G22** e **G23**: a etapa diz.
8. **Busca textual.** Coluna `busca tsvector` mantida por gatilho, configuração `portuguese` com `unaccent`, índice GIN (`dados_00_convencoes.md`, seção 9). Siga o padrão da E050 (`ncm_preparar()`, em `plano/etapas/F03_banco_referencia.md`): `unaccent` não é imutável, por isso é gatilho e não coluna gerada; chame `unaccent` com o esquema em que a E016 instalou a extensão. Consulta padrão: `busca @@ plainto_tsquery('portuguese', unaccent(<termo>))`.
9. **Erros de gatilho.** `ERRCODE '42501'` para falta de permissão e `'22023'` para dado inválido, com mensagem em português.
10. **Teste pgTAP.** Um arquivo por etapa, dentro de `begin` e `rollback`, criando os próprios dados e trocando de usuário com `testes.entrar_como` (`supabase/tests/00000_auxiliares.sql`, E010). Cobre estrutura, RLS ligada, número de políticas, um caso feliz e as recusas da etapa. Na recusa por RLS, `INSERT` levanta `42501`; `UPDATE` não levanta erro: confira que a linha não mudou.
11. **Fecho.** `supabase db reset`, o gerador de tipos da E031 e `npm run teste:banco`. A migração roda só no banco local; a PR fica aberta para o dono, sem mesclar (regra 5 de `plano/README.md`).

### E159 — Criar risco_catalogo
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E017, E019, E025
- **Contrato:** tabela `risco_catalogo` e domínio `categoria_risco` (`plano/contrato/dados_10_conhecimento_riscos.md`); domínios `modal` (`plano/contrato/dados_02_referencia.md`) e `modalidade_importacao` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G21 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_risco_catalogo.sql`, `supabase/rollbacks/<carimbo>_revert_risco_catalogo.sql`, `supabase/tests/risco_catalogo.test.sql`

**O que fazer**
1. Crie a tabela com as 16 colunas do contrato, as padrão sem `tenant_id` e as de cancelamento.
2. `regra_alerta_id` é tardia (`regra_alerta`, E163): só `uuid`, com o comentário "chave estrangeira criada na E167".
3. Restrições: `uq_risco_catalogo_codigo`; domínio de `categoria`; `ck_risco_catalogo_codigo` (`codigo ~ '^RSC-[0-9]{3,}$'`); `ck_risco_catalogo_probabilidade` e `ck_risco_catalogo_impacto` (`BETWEEN 1 AND 5`); `ck_risco_catalogo_aplica_modais` (`aplica_modais <@ ARRAY[...]` com os valores do domínio `modal`); `ck_risco_catalogo_aplica_modalidades` (o mesmo com `modalidade_importacao`); `ck_risco_catalogo_aplica_quando` (`jsonb_typeof(aplica_quando) = 'object'`).
4. Índices: `(categoria)`, `(etapa_codigo)` e `(regra_alerta_id)`.
5. Gatilho padrão de `updated_at`; RLS, `GRANT` e as três políticas do grupo G21; prova, reversão e teste.
6. Grave no `COMMENT ON COLUMN ... aplica_quando` as cinco chaves aceitas, listadas em "Detalhes".

**Detalhes que não podem faltar**
- É a biblioteca de riscos da importação: como acontece, o sinal de alerta, a mitigação e o controle que o sistema oferece. A carga (E217) vem do catálogo de `pesquisa/06_riscos_conformidade_glossario.md`, seção 1.
- `aplica_modais` e `aplica_modalidades` vazios querem dizer "todos".
- Chaves de `aplica_quando`, que `sugerir_riscos_processo` (E181) sabe avaliar: `primeira_compra_do_fornecedor` (booleano), `fornecedor_sem_auditoria` (booleano), `produto_com_bateria` (booleano), `valor_usd_acima_de` (número) e `rota_com_transbordo` (booleano). Objeto vazio quer dizer "sem condição". Todas as chaves presentes precisam ser verdadeiras para o risco entrar no processo; chave desconhecida conta como condição não atendida.
- `etapa_codigo` guarda o código da etapa do Kanban como texto, sem chave estrangeira: as etapas são por empresa e os riscos são de todos.
- `probabilidade_padrao` e `impacto_padrao` são copiados para `processo_risco` quando o risco entra em um processo.
- `codigo` segue o formato `RSC-001`, sem ano. A carga informa o código; para risco criado pela tela, o gatilho da E168 gera.
- Casos do teste: coordenador insere `RSC-900` na categoria `pagamento_cambio` (feliz); leitor lê; `categoria` fora do domínio (recusa `23514`); `impacto_padrao = 6` (recusa `23514`); `aplica_modais = '{trem}'` (recusa `23514`); `aplica_quando = '[]'` (recusa `23514`); `codigo` repetido (recusa `23505`); comprador insere (recusa `42501`); coordenador preenche `cancelado_em` (linha não muda).

**Pronto quando**
- [ ] A tabela tem as 16 colunas do contrato, sem `tenant_id`, com as de cancelamento.
- [ ] Não há chave estrangeira em `regra_alerta_id`.
- [ ] As oito restrições da etapa existem.
- [ ] O comentário de `aplica_quando` lista as cinco chaves.
- [ ] As três políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local (endereço em `supabase status`):
```sql
select count(*) from information_schema.columns
 where table_name = 'risco_catalogo' and column_name = 'tenant_id';        -- 0
select count(*) from pg_policies where tablename = 'risco_catalogo';      -- 3
```

**Não fazer**
- Não carregar os riscos: é a E217.
- Não criar a chave de `regra_alerta_id` (E167) nem o gatilho de código (E168).
- Não criar `sugerir_riscos_processo` (E181).

### E160 — Criar conhecimento_artigo, com busca textual
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E016, E017, E019, E025
- **Contrato:** tabela `conhecimento_artigo` e domínio `categoria_artigo` (`plano/contrato/dados_10_conhecimento_riscos.md`); seção 9 de `plano/contrato/dados_00_convencoes.md`; grupo G21 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_conhecimento_artigo.sql`, `supabase/rollbacks/<carimbo>_revert_conhecimento_artigo.sql`, `supabase/tests/conhecimento_artigo.test.sql`

**O que fazer**
1. Crie a tabela com as 14 colunas do contrato, as padrão sem `tenant_id` e as de cancelamento.
2. Restrições: `uq_conhecimento_artigo_slug`; domínio de `categoria`; `ck_conhecimento_artigo_slug` (`slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'`); `ck_conhecimento_artigo_fontes` (`jsonb_typeof(fontes) = 'array'`); `ck_conhecimento_artigo_aplica_modalidades` (`aplica_modalidades <@ ARRAY[...]` com os valores de `modalidade_importacao`, de `dados_03_empresas_parceiros_produtos.md`).
3. Crie a função de gatilho `conhecimento_artigo_atualizar_busca()` e o gatilho `trg_conhecimento_artigo_busca` (`BEFORE INSERT OR UPDATE`), pela regra comum 8.
4. Índices do contrato: `idx_conhecimento_artigo_busca` (`USING gin (busca)`) e `idx_conhecimento_artigo_categoria_ordem`; mais `(etapa_codigo)`.
5. Gatilho padrão de `updated_at`; RLS, `GRANT` e as três políticas do grupo G21; prova, reversão e teste.

**Detalhes que não podem faltar**
- A busca tem pesos: `titulo` com peso A; `resumo` e `tags` (juntadas com espaço) com peso B; `corpo_md` com peso C. Monte com `setweight(to_tsvector('portuguese', unaccent(coalesce(<campo>, ''))), '<peso>')` e junte com `||`.
- `slug` é o endereço do artigo na tela `/conhecimento/:slug`: minúsculas, números e hífen.
- `fontes` é a lista `[{titulo, url, conferido_em}]` de onde o texto veio. Artigo de regra fiscal sem fonte não deve ser publicado: a conferência é da carga (E218), não da tabela.
- `etapa_codigo` liga o artigo a uma etapa do Kanban, como texto. `kanban_etapa.artigo_id` aponta para cá e ganha a chave estrangeira na E167.
- `publicado = false` esconde o artigo na tela; a política de leitura não filtra, porque a matriz dá leitura a todo autenticado.
- `revisado_por` guarda `auth.users.id`, sem chave estrangeira.
- Casos do teste: coordenador insere artigo com título "Câmbio: taxa e variação" e acha pela consulta sem acento `busca @@ plainto_tsquery('portuguese', unaccent('cambio variacao'))` (feliz); palavra que só está no `corpo_md` também acha; alterar o `corpo_md` atualiza `busca`; `slug = 'Free Time'` (recusa `23514`); `slug` repetido (recusa `23505`); `categoria` fora do domínio (recusa `23514`); `fontes = '{}'` (recusa `23514`); comprador insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] A tabela tem as 14 colunas do contrato, sem `tenant_id`, com as de cancelamento.
- [ ] `busca` é preenchida no `INSERT` e refeita no `UPDATE`, com os três pesos.
- [ ] Os dois índices do contrato existem, o de `busca` do tipo GIN.
- [ ] `conhecimento_artigo_atualizar_busca()` não é executável por `anon` nem por `authenticated`.
- [ ] As três políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select indexname from pg_indexes where tablename = 'conhecimento_artigo' and indexdef ilike '%using gin%';
-- idx_conhecimento_artigo_busca
```

**Não fazer**
- Não carregar artigos: é a E218.
- Não criar a chave de `kanban_etapa.artigo_id` (E167).
- Não usar coluna gerada para `busca`.

### E161 — Criar glossario_termo, com busca textual
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E016, E017, E019, E025, E160
- **Contrato:** tabela `glossario_termo` e domínio `categoria_termo` (`plano/contrato/dados_10_conhecimento_riscos.md`); seção 9 de `plano/contrato/dados_00_convencoes.md`; grupo G21 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_glossario_termo.sql`, `supabase/rollbacks/<carimbo>_revert_glossario_termo.sql`, `supabase/tests/glossario_termo.test.sql`

**O que fazer**
1. Crie a tabela com as 10 colunas do contrato, as padrão sem `tenant_id` e as de cancelamento.
2. Chave `artigo_id` → `conhecimento_artigo`.
3. Restrições: `uq_glossario_termo_termo`; domínio de `categoria`; `ck_glossario_termo_textos` (`btrim(termo) <> ''` e `btrim(definicao) <> ''`).
4. Crie a função de gatilho `glossario_termo_atualizar_busca()` e o gatilho `trg_glossario_termo_busca` (`BEFORE INSERT OR UPDATE`), pela regra comum 8.
5. Índices do contrato: `idx_glossario_termo_busca` (`USING gin (busca)`) e `idx_glossario_termo_sigla`; mais `(artigo_id)`.
6. Gatilho padrão de `updated_at`; RLS, `GRANT` e as três políticas do grupo G21; prova, reversão e teste.

**Detalhes que não podem faltar**
- Pesos da busca: `termo` e `sigla` com peso A; `termo_en` e `termo_zh` com peso B; `definicao` e `exemplo` com peso C. Para `termo_en`, monte também com a configuração `simple`, para a palavra em inglês não ser cortada pelas regras do português.
- O glossário vira dica ao passar o mouse em qualquer tela (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 8) e é uma das fontes da `busca_global` (E193) e do assistente (E278).
- `ver_tambem` é lista de outros termos, em texto. Não há chave estrangeira: a carga (E218) confere se existem.
- A unicidade de `termo` é a do contrato, exata (diferencia maiúsculas). A carga (E218) confere repetição com outra caixa antes de gravar; não crie índice único a mais.
- Casos do teste: coordenador insere o termo "Conhecimento de embarque", sigla "BL", `termo_en` "Bill of Lading" (feliz); a busca acha por "bl", por "lading" e por "embarque"; `termo` repetido (recusa `23505`); `categoria` fora do domínio (recusa `23514`); `definicao` vazia (recusa `23514`); `artigo_id` inexistente (recusa `23503`); assistente insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] A tabela tem as 10 colunas do contrato, sem `tenant_id`, com as de cancelamento.
- [ ] A busca acha o termo pela sigla, pelo nome em inglês e pela definição.
- [ ] Os dois índices do contrato existem, o de `busca` do tipo GIN.
- [ ] As três políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local, com um termo de teste gravado fora da transação:
```sql
select termo from glossario_termo
 where busca @@ plainto_tsquery('portuguese', unaccent('lading')) or busca @@ plainto_tsquery('simple', 'lading');
-- 1 linha
```

**Não fazer**
- Não carregar os 144 termos: é a E218.
- Não criar tabela de ligação para `ver_tambem`.

### E162 — Criar dica_contextual
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E017, E019, E025, E160, E161
- **Contrato:** tabela `dica_contextual` (`plano/contrato/dados_10_conhecimento_riscos.md`); domínio `severidade` (`plano/contrato/dados_06_processo.md`); grupo G21 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_dica_contextual.sql`, `supabase/rollbacks/<carimbo>_revert_dica_contextual.sql`, `supabase/tests/dica_contextual.test.sql`

**O que fazer**
1. Crie a tabela com as 7 colunas do contrato, as padrão sem `tenant_id` e as de cancelamento.
2. Chaves: `artigo_id` → `conhecimento_artigo` e `glossario_termo_id` → `glossario_termo`.
3. Restrições: `uq_dica_contextual_chave`; `ck_dica_contextual_chave` (`chave ~ '^[a-z0-9_]+(\.[a-z0-9_]+)+$'`); `ck_dica_contextual_gravidade` com os cinco valores do domínio `severidade` (padrão `informativa`; a coluna aceita nulo); `ck_dica_contextual_texto` (`btrim(texto_md) <> ''`).
4. Índices: `(artigo_id)` e `(glossario_termo_id)`.
5. Gatilho padrão de `updated_at`; RLS, `GRANT` e as três políticas do grupo G21; prova, reversão e teste.

**Detalhes que não podem faltar**
- A dica aparece no ponto de uso: em uma tela, em um campo ou em uma etapa. A `chave` diz onde, no formato `<lugar>.<item>`, como `processo.incoterm`, `etapa.despacho` e `simulador.icms`. O front procura a dica pela chave (E312).
- `ativo = false` tira a dica da tela sem cancelar a linha.
- A dica pode apontar para um artigo, para um termo do glossário, para os dois ou para nenhum.
- `gravidade` decide a cor: `informativa` é a comum; `alta` e `critica` ficam para armadilha que custa dinheiro.
- Casos do teste: coordenador insere a dica `processo.incoterm` ligada a um termo (feliz); `chave = 'Incoterm'` (recusa `23514`); `chave` repetida (recusa `23505`); `gravidade = 'urgente'` (recusa `23514`); `texto_md` vazio (recusa `23514`); `glossario_termo_id` inexistente (recusa `23503`); comprador insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] A tabela tem as 7 colunas do contrato, sem `tenant_id`, com as de cancelamento.
- [ ] As duas chaves estrangeiras existem.
- [ ] As quatro restrições da etapa existem.
- [ ] As três políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.dica_contextual'::regclass and contype = 'f';   -- 2
```

**Não fazer**
- Não carregar as dicas: é a E218.
- Não criar o componente de dica: é a E312.

### E163 — Criar regra_alerta
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E017, E018, E025
- **Contrato:** tabela `regra_alerta` e domínio `tipo_regra_alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`); domínio `severidade` (`plano/contrato/dados_06_processo.md`); grupo G10 (`plano/contrato/permissoes.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5
- **Arquivos:** `supabase/migrations/<carimbo>_regra_alerta.sql`, `supabase/rollbacks/<carimbo>_revert_regra_alerta.sql`, `supabase/tests/regra_alerta.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- São **49** regras de alerta (manual, seção 5), não 34. `codigo` é único por empresa.

**O que fazer**
1. Crie a tabela com as 15 colunas do contrato, as padrão (com `tenant_id`) e as de cancelamento.
2. Restrições: `uq_regra_alerta_codigo`; domínio de `tipo` e de `severidade`; `ck_regra_alerta_codigo` (`codigo ~ '^[A-Z][A-Z0-9_]*$'`); `ck_regra_alerta_gatilho` (`gatilho IN ('agendado','evento')`); `ck_regra_alerta_evento` (`gatilho <> 'evento' OR nullif(btrim(evento_origem), '') IS NOT NULL`); `ck_regra_alerta_parametros` (`jsonb_typeof(parametros) = 'object'`); `ck_regra_alerta_canais` (`cardinality(canais) >= 1 AND canais <@ ARRAY['sistema','email','whatsapp','tarefa']`); `ck_regra_alerta_papeis` (`cardinality(papeis_destino) >= 1`).
3. Índices: `(ativo, gatilho)` e `(evento_origem)`.
4. Gatilhos padrão; RLS, `GRANT` e as quatro políticas do grupo G10 (leitura para todos da empresa; inserção e alteração com `comex_pode_configurar()`); prova, reversão e teste.
5. Grave nos comentários de `parametros`, `evento_origem` e `papeis_destino` as convenções de "Detalhes": a E191, a E178 e a carga E217 leem dali.

**Detalhes que não podem faltar**
- Cada regra do motor de alertas é uma linha, com parâmetros ajustáveis, e pode ser ligada ou desligada (`ativo`). As 49 regras iniciais estão em `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5, e entram na carga da E217.
- `gatilho = 'agendado'`: a regra é avaliada por `rotina_avaliar_alertas` (E191). `gatilho = 'evento'`: o alerta é aberto na hora, pela função ou pelo conector que produz o fato.
- Convenção de `evento_origem`: `<origem>.<evento>`, em minúsculas. Evento de rastreio usa `rastreio.<valor do domínio evento_rastreio>`, por exemplo `rastreio.eta_alterada` e `rastreio.rolagem`; aviso do Portal Único usa `portal_unico.<tipo do aviso>`.
- Convenção de `parametros`, chaves lidas pela E191: `dias_antes` (lista de inteiros, como `[7,3,1]`), `dias` (inteiro: dias parados ou dias desde o fato), `pct` (número: percentual de limite ou de desvio), `execucoes` (inteiro: falhas seguidas) e `critica_ate_dias` (inteiro: do marco para baixo a severidade vira `critica`). Chave ausente usa o padrão da tabela do manual.
- Convenção de `papeis_destino`: cada valor é um papel no processo (domínio `papel_no_processo`, como `responsavel`) ou um valor do enum `app_role` (como `finance`). O padrão `{responsavel}` é o do contrato.
- `cria_tarefa` e o canal `tarefa` ficam guardados; a criação da tarefa é das regras do kit (E294).
- `codigo` é único global, como está no contrato, mesmo havendo `tenant_id`. Não troque por unicidade por empresa (a lacuna está no fim do arquivo).
- Casos do teste: coordenador insere `TESTE_PRAZO`, agendada, com `parametros = '{"dias_antes":[7,3,1]}'` (feliz); regra `evento` sem `evento_origem` (recusa `23514`); `canais = '{sms}'` (recusa `23514`); `canais = '{}'` (recusa `23514`); `codigo = 'free time'` (recusa `23514`); `codigo` repetido (recusa `23505`); `parametros = '[]'` (recusa `23514`); comprador insere (recusa `42501`); coordenador desliga a regra (aceita); coordenador preenche `cancelado_em` (linha não muda); usuário de outro grupo lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 15 colunas do contrato, as padrão e as de cancelamento.
- [ ] As nove restrições da etapa existem.
- [ ] Os comentários de `parametros`, `evento_origem` e `papeis_destino` trazem as convenções.
- [ ] As quatro políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select col_description('public.regra_alerta'::regclass, attnum) is not null
  from pg_attribute where attrelid = 'public.regra_alerta'::regclass and attname = 'parametros';   -- t
select count(*) from pg_policies where tablename = 'regra_alerta';                                 -- 4
```

**Não fazer**
- Não carregar as regras: é a E217.
- Não criar a rotina nem as funções de alerta (E191).
- Não criar a chave de `risco_catalogo.regra_alerta_id` (E167).

### E164 — Criar alerta, com chave de deduplicação
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E112, E123, E126, E163
- **Contrato:** tabela `alerta` e domínio `status_alerta` (`plano/contrato/dados_10_conhecimento_riscos.md`); domínio `severidade` (`plano/contrato/dados_06_processo.md`); seção 7 de `plano/contrato/dados_00_convencoes.md` (referência polimórfica); grupo G22 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_alerta.sql`, `supabase/rollbacks/<carimbo>_revert_alerta.sql`, `supabase/tests/alerta.test.sql`, `docs/banco/realtime.md`

**Correções das simulações (valem sobre o texto abaixo)**
- Colunas novas: `renovado_em`, `adiado_ate` e `motivo_adiamento`.

**O que fazer**
1. Crie a tabela com as 17 colunas do contrato, as padrão e as de cancelamento.
2. Chaves: `regra_id` → `regra_alerta`, `processo_id` → `processo_importacao`, `ocorrencia_id` → `ocorrencia`.
3. Restrições: `uq_alerta_chave_dedup`; domínio de `severidade` e de `status` (padrão `aberto`); `ck_alerta_entidade_tipo` com a lista de "Detalhes"; `ck_alerta_chave_dedup` (`chave_dedup ~ '^[A-Z][A-Z0-9_]*\|[^|]+\|.+$'`); `ck_alerta_reconhecido` (`status <> 'reconhecido' OR (reconhecido_por IS NOT NULL AND reconhecido_em IS NOT NULL)`); `ck_alerta_resolvido` (`status <> 'resolvido' OR (resolvido_em IS NOT NULL AND nullif(btrim(resolucao), '') IS NOT NULL)`); `ck_alerta_dados` (`jsonb_typeof(dados) = 'object'`).
4. Índices do contrato: `(status, severidade)`, `(processo_id)` e `(responsavel_id, status)`; mais `(regra_id)`, `(ocorrencia_id)` e `(entidade_tipo, entidade_id)`.
5. Gatilhos padrão e `trg_fill_tenant_id_from_alerta`, com `fill_tenant_id_from_processo()` (E112), que só age quando `processo_id` não é nulo.
6. RLS; `GRANT SELECT, UPDATE` para `authenticated` e `GRANT ALL` para `service_role`. Três políticas: `tenant_isolation_alerta`, `alerta_leitura` (`USING (true)`: todos da empresa) e `alerta_alteracao` (só `comex_papel_em(ARRAY['admin']::app_role[])`).
7. Publique a tabela no Realtime com o mesmo bloco `DO` da E126 (passo 2 daquela etapa), só com `alerta` na lista, e acrescente a linha em `docs/banco/realtime.md`.
8. Prova, reversão e teste.

**Detalhes que não podem faltar**
- **Chave de deduplicação.** Formato `<CODIGO DA REGRA>|<entidade>:<id>|<marco>`, como `FREE_TIME_VENCENDO|conteiner:<uuid>|D-3`. O marco é o que distingue dois avisos legítimos da mesma regra para a mesma entidade (o aviso de 7 dias e o de 3 dias, por exemplo). Como a chave é única, abrir o mesmo aviso duas vezes não cria segunda linha: toda inserção usa `ON CONFLICT (chave_dedup) DO NOTHING`.
- **Só por função.** Não há política de inserção: o alerta nasce por função `SECURITY DEFINER` (E178, E179, E180, E182, E191) ou por conector com `service_role` (E245, E246, E249). Reconhecer e resolver são `reconhecer_alerta` e `resolver_alerta` (E191). A política de alteração é só do administrador, que é quem cancela no grupo G22.
- **Tipos aceitos em `entidade_tipo`** (nomes de tabela): `processo_importacao`, `processo_item`, `pedido_exterior`, `embarque`, `conteiner`, `processo_documento`, `licenca`, `declaracao_importacao`, `exigencia_fiscal`, `numerario`, `despesa_parceiro`, `pagamento_exterior`, `inspecao`, `plano_importacao`, `fornecedor_exterior`, `fornecedor_dado_bancario`, `fornecedor_certificacao`, `produto_conformidade`, `empresa`, `empresa_habilitacao`, `importador_nacional`, `monitoramento_achado`, `parametro_fiscal`, `medida_defesa_comercial`, `fonte_dados`, `fonte_item_bruto`.
- `titulo`, `mensagem` e `dados` nunca levam valor em dinheiro, taxa nem dado bancário: o alerta é lido por todos da empresa, inclusive leitor e assistente, e viaja por e-mail (E268). O detalhe financeiro fica na tela protegida.
- `tenant_id`: o do processo, quando há; senão, quem insere informa (o da entidade ou, em entidade sem empresa, o da regra).
- `responsavel_id` guarda `auth.users.id`. `vence_em` é o prazo que o aviso anuncia.
- Realtime: o painel e a tela `/excecoes` atualizam ao vivo. O aviso só chega a quem passa na política de leitura.
- Casos do teste: dono do banco insere alerta da regra de teste para um contêiner (feliz); a mesma `chave_dedup` com `ON CONFLICT DO NOTHING` não cria linha; a mesma chave sem `ON CONFLICT` (recusa `23505`); `chave_dedup = 'sem formato'` (recusa `23514`); `entidade_tipo = 'tabela_inexistente'` (recusa `23514`); `status = 'resolvido'` sem `resolucao` (recusa `23514`); comprador insere (recusa `42501`); comprador altera `status` (linha não muda); leitor lê; usuário de outro grupo lê zero linhas; alerta com `processo_id` herda o `tenant_id` do processo.

**Pronto quando**
- [ ] A tabela tem as 17 colunas do contrato, as padrão e as de cancelamento.
- [ ] `chave_dedup` é única e tem o formato conferido por `CHECK`.
- [ ] `authenticated` não tem `INSERT`; existem três políticas e nenhuma de inserção.
- [ ] `alerta` está em `pg_publication_tables` da publicação `supabase_realtime`.
- [ ] `docs/banco/realtime.md` lista `alerta` com a etapa E164.
- [ ] O teste passa com os onze casos.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_publication_tables
 where pubname = 'supabase_realtime' and tablename = 'alerta';                       -- 1
select has_table_privilege('authenticated', 'public.alerta', 'INSERT');              -- f
```

**Não fazer**
- Não criar `rotina_avaliar_alertas`, `reconhecer_alerta` nem `resolver_alerta` (E191).
- Não criar gatilho que envie notificação: a fila é da E191 e a entrega é da E268.
- Não alterar `REPLICA IDENTITY` nem publicar outra tabela.

### E165 — Criar licao_aprendida e decisao_registro
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E071, E110, E112, E123
- **Contrato:** tabelas `licao_aprendida` e `decisao_registro` e domínio `categoria_risco` (`plano/contrato/dados_10_conhecimento_riscos.md`); grupo G22 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_licao_aprendida_decisao_registro.sql`, `supabase/rollbacks/<carimbo>_revert_licao_aprendida_decisao_registro.sql`, `supabase/tests/licao_aprendida_decisao_registro.test.sql`

**O que fazer**
1. Crie `licao_aprendida` com as 9 colunas do contrato, as padrão e as de cancelamento. Chaves: `processo_id` → `processo_importacao`, `ocorrencia_id` → `ocorrencia`, `fornecedor_id` → `fornecedor_exterior`, `kanban_item_modelo_id` → `kanban_etapa_item_modelo`. `registrada_por` recebe `DEFAULT auth.uid()`.
2. Restrições de `licao_aprendida`: domínio de `categoria`; `ck_licao_aprendida_checklist` (`NOT virou_item_de_checklist OR kanban_item_modelo_id IS NOT NULL`); `ck_licao_aprendida_textos` (os dois campos `_md` não vazios).
3. Crie `decisao_registro` com as 14 colunas do contrato, as padrão e as de cancelamento. Chave `substitui_id` → a própria tabela.
4. Restrições de `decisao_registro`: `uq_decisao_registro_codigo`; `ck_decisao_registro_codigo` (`codigo ~ '^DEC-[0-9]{4,}$'`); `ck_decisao_registro_tipo` (`negocio`, `operacao`, `fiscal`, `arquitetura`, `fornecedor`); `ck_decisao_registro_status` (`proposta`, `vigente`, `substituida`, `revogada`; padrão `vigente`); `ck_decisao_registro_substitui` (`substitui_id IS NULL OR substitui_id <> id`); `ck_decisao_registro_entidade` (`(entidade_tipo IS NULL) = (entidade_id IS NULL)`); `ck_decisao_registro_revisao` (`revisar_em IS NULL OR revisar_em >= decidida_em`).
5. Índices: em `licao_aprendida`, um por chave estrangeira e `(categoria)`; em `decisao_registro`, `(substitui_id)`, `(status)` e `(entidade_tipo, entidade_id)`.
6. Gatilhos padrão nas duas; em `licao_aprendida`, também `trg_fill_tenant_id_from_licao_aprendida`, com `fill_tenant_id_from_processo()`.
7. RLS, `GRANT` e as quatro políticas de cada tabela, com os papéis de "Detalhes"; prova, reversão e teste.

**Detalhes que não podem faltar**
- Políticas de `licao_aprendida` (G22): leitura para todos da empresa; inserção e alteração para todos menos leitor, com `comex_papel_em(ARRAY['admin','diretor','coordinator','buyer','finance','assistente']::app_role[])`; cancelar só administrador.
- Políticas de `decisao_registro` (G22): leitura para todos da empresa; inserção e alteração para `comex_papel_em(ARRAY['coordinator','diretor','admin']::app_role[])`; cancelar só administrador.
- A lição nasce no encerramento do processo ou ao fechar uma ocorrência (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 14). Quando vira regra, entra na lista de verificação da etapa: a tela `/conhecimento/licoes` cria o item em `kanban_etapa_item_modelo` e grava aqui `virou_item_de_checklist = true` com o `kanban_item_modelo_id`.
- A decisão registra contexto, opções, o que foi decidido e as consequências, para não rediscutir. `decidida_por` é texto, com o nome de quem decidiu. Decisão que troca outra aponta a antiga em `substitui_id`; quem grava a nova muda a antiga para `status = 'substituida'` no mesmo ato, pela tela.
- `codigo` de `decisao_registro` segue `DEC-0001`, sem ano, e é gerado pelo gatilho da E168. No teste, informe o código.
- `entidade_tipo` e `entidade_id` ligam a decisão a um registro (processo, fornecedor, simulação), em par.
- Casos do teste. Lição: assistente registra lição de um processo, categoria `documentos` (feliz); leitor insere (recusa `42501`); `virou_item_de_checklist = true` sem item (recusa `23514`); `categoria` fora do domínio (recusa `23514`); a lição herda o `tenant_id` do processo. Decisão: coordenador registra `DEC-9001` do tipo `fiscal` (feliz); comprador insere (recusa `42501`); `tipo = 'pessoal'` (recusa `23514`); `substitui_id` igual ao próprio `id` (recusa `23514`); `entidade_tipo` sem `entidade_id` (recusa `23514`); `codigo` repetido (recusa `23505`); coordenador preenche `cancelado_em` (linha não muda).

**Pronto quando**
- [ ] `licao_aprendida` tem as 9 colunas do contrato e 4 chaves estrangeiras, mais a de `tenant_id`.
- [ ] `decisao_registro` tem as 14 colunas do contrato e a chave para a própria tabela.
- [ ] As restrições das duas tabelas existem com os nomes da etapa.
- [ ] Cada tabela tem quatro políticas, com os papéis do grupo G22.
- [ ] O teste passa com os doze casos.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select tablename, count(*) from pg_policies
 where tablename in ('licao_aprendida','decisao_registro') group by 1 order by 1;   -- 4 e 4
```

**Não fazer**
- Não criar gatilho que transforme lição em item de lista de verificação: é ação da tela (E438).
- Não ligar o gatilho de código de `decisao_registro` (E168).
- Não carregar as decisões DEC-01 a DEC-13 de `plano/00_VISAO_E_ARQUITETURA.md`: não há etapa de carga para elas; registre em `PROGRESSO.md`, em "Achados".

### E166 — Criar assistente_consulta
- **Fase:** F11 · **Tipo:** banco
- **Depende de:** E017, E018, E025
- **Contrato:** tabela `assistente_consulta` (`plano/contrato/dados_10_conhecimento_riscos.md`); grupo G23 (`plano/contrato/permissoes.md`); borda `ia-assistente` (`plano/contrato/integracoes.md`, seção 2.4)
- **Arquivos:** `supabase/migrations/<carimbo>_assistente_consulta.sql`, `supabase/rollbacks/<carimbo>_revert_assistente_consulta.sql`, `supabase/tests/assistente_consulta.test.sql`

**O que fazer**
1. Crie a tabela com as 11 colunas do contrato e as padrão. **Sem** as colunas de cancelamento: no grupo G23 ninguém cancela.
2. Restrições: `ck_assistente_consulta_avaliacao` (`avaliacao IS NULL OR avaliacao IN (-1, 1)`); `ck_assistente_consulta_consumo` (`tokens_entrada`, `tokens_saida` e `custo_usd` nulos ou não negativos); `ck_assistente_consulta_fontes` (`jsonb_typeof(fontes) = 'array'`); `ck_assistente_consulta_pergunta` (`btrim(pergunta) <> ''`).
3. Índice do contrato `idx_assistente_consulta_usuario_id_created_at` em `(usuario_id, created_at DESC)`.
4. Gatilhos padrão.
5. RLS; `GRANT SELECT` para `authenticated` e `GRANT ALL` para `service_role`. Duas políticas: `tenant_isolation_assistente_consulta` e `assistente_consulta_leitura`, com `USING (usuario_id = (select auth.uid()) OR (select comex_papel_em(ARRAY['admin']::app_role[])))`.
6. Prova, reversão e teste.

**Detalhes que não podem faltar**
- Guarda cada pergunta feita ao assistente e a resposta, com as fontes usadas, o modelo, os tokens e o custo. Serve para auditar o que a IA respondeu.
- Só a função de borda `ia-assistente` (E278) grava, com `service_role`: pergunta, resposta e também a nota que a pessoa dá (`avaliacao`, -1 ou 1). Por isso `authenticated` não tem `INSERT` nem `UPDATE`.
- Cada usuário lê só as próprias consultas; o administrador lê todas as da empresa.
- A função de borda informa `tenant_id` e `usuario_id`: o gatilho `a_fill_tenant_id` não resolve sem sessão.
- `contexto_tipo` e `contexto_id` dizem de qual tela ou registro a pergunta saiu. É referência sem chave estrangeira e sem `CHECK` de tipo, porque o contexto pode ser uma rota de tela.
- Dado sensível: `pergunta` e `resposta_md` não entram em log; a função de borda não manda dado bancário ao provedor de IA.
- Casos do teste: dono do banco insere uma consulta do comprador (feliz); o comprador lê a própria; o financeiro não lê a consulta do comprador (zero linhas); o administrador lê; `avaliacao = 2` (recusa `23514`); `fontes = '{}'` (recusa `23514`); `pergunta` vazia (recusa `23514`); comprador insere direto (recusa `42501`); comprador altera `avaliacao` direto (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 11 colunas do contrato e as padrão, sem as de cancelamento.
- [ ] `authenticated` só tem `SELECT`; existem exatamente duas políticas.
- [ ] Usuário comum lê só as próprias linhas e administrador lê todas as da empresa.
- [ ] As quatro restrições existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select has_table_privilege('authenticated', 'public.assistente_consulta', 'INSERT'),
       has_table_privilege('authenticated', 'public.assistente_consulta', 'UPDATE');   -- f | f
```

**Não fazer**
- Não criar a função de borda `ia-assistente` (E278) nem a tela (E437).
- Não guardar o texto enviado ao provedor além de `pergunta` e `resposta_md`.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E163: `regra_alerta` tem `tenant_id` (não está na lista de tabelas sem empresa de `dados_00_convencoes.md`), mas `codigo` é único global. Dois grupos econômicos no mesmo banco não poderiam ter a mesma regra. O mesmo vale para `decisao_registro.codigo` (E165).
- E163: o contrato não define as chaves de `parametros`, o formato de `evento_origem` nem os valores aceitos em `papeis_destino`. A etapa fixou as convenções que a E191, a E178 e a carga E217 precisam seguir.
- E164: o contrato manda `CHECK` nos tipos de `entidade_tipo`, mas não lista os tipos de `alerta`. A etapa adotou nomes de tabela e listou 26.
- E164 e E191: a tela `/excecoes` pede "atribuir", "adiar com motivo" e "converter em ocorrência", mas o grupo G22 diz que `alerta` só muda por função e o contrato só tem `reconhecer_alerta` e `resolver_alerta`. Não há como o coordenador atribuir ou adiar.
- E164: `alerta` é lido por todos da empresa. Alerta de pagamento ou de dado bancário não pode levar valor nem conta no texto; a regra está nas etapas, não no contrato.
- E165: não há etapa de carga para `decisao_registro`, embora `plano/00_VISAO_E_ARQUITETURA.md` traga treze decisões (DEC-01 a DEC-13).
- E166: a nota da resposta (`avaliacao`) precisa de caminho de gravação pelo usuário; o grupo G23 diz "só por função de borda". A etapa deixou a gravação da nota com `ia-assistente`.
- Toda a fase: os blocos `### tabela:` não trazem as colunas de cancelamento. A fase aplicou as três colunas a 8 das 9 tabelas (todas menos `assistente_consulta`).
