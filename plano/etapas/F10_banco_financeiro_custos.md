# F10 — Banco: financeiro, câmbio, custos e simulações

Objetivo da fase: criar no banco as 12 tabelas do dinheiro da importação: o que se deve pagar ao exterior (`pagamento_exterior`), os contratos de câmbio e seus vínculos, as cotações de câmbio, a fotografia diária da exposição em moeda estrangeira, os lançamentos de custo previstos e realizados, o rateio por item, o fechamento do processo, as simulações de custo com seus itens, o comparador de cenários e o plano de importação. Antes desta fase precisam estar prontas a F01 (base de segurança, com as funções de autorização da E025), a F02 (`anexo`), a F03 (moeda, cotação, categorias de custo, NCM, regimes), a F04 (empresa, parceiro, produto, contrato com trading), a F05 (fornecedor, dado bancário, cotação de fornecedor) e a F07 (processo, pedido, item e documento do processo). No fim, cada tabela tem RLS, as políticas do seu grupo (G19 ou G20), gatilhos, colunas geradas e teste pgTAP. Não entram aqui: as travas de liberação de pagamento (E182), os saldos do contrato de câmbio (E183), o rateio e o fechamento (E184), a gravação do resultado do motor (E185), a rotina da exposição cambial (E191), as chaves tardias (E167) e a geração de `codigo` (E168). Para conferir a fase inteira: `supabase db reset` sem erro, `npm run teste:banco` verde e a consulta abaixo devolvendo 12.

```sql
select count(*) from pg_tables
 where schemaname = 'public' and rowsecurity
   and tablename in ('pagamento_exterior','contrato_cambio','contrato_cambio_vinculo','cotacao_cambio_instituicao',
     'exposicao_cambial','custo_lancamento','custo_rateio','fechamento_processo','simulacao_comparacao',
     'simulacao_custo','simulacao_item','plano_importacao');
```

Contrato desta fase: `plano/contrato/dados_09_financeiro_custos.md` (tabelas e domínios), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/permissoes.md` (grupos G19 e G20), `plano/contrato/fks_tardias.md`. Para entender o uso: `plano/contrato/motor_de_custo.md`, `plano/contrato/dados_11_visoes_e_funcoes.md` e `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 7.

## Regras comuns da fase

Valem para toda etapa desta fase. Cada etapa manda aplicá-las e descreve só o que é próprio dela. São as mesmas regras da fase F07 (`plano/etapas/F07_banco_processo.md`), com os grupos G19 e G20.

1. **Arquivos.** Migração `supabase/migrations/<carimbo>_<slug>.sql`, reversão `supabase/rollbacks/<carimbo>_revert_<slug>.sql` e teste `supabase/tests/<slug>.test.sql`, com o `<slug>` da linha "Arquivos". `<carimbo>` é `AAAAMMDDHHMMSS`, maior que o da última migração. Parta do modelo de migração da E017 e siga a ordem de blocos de `plano/contrato/dados_00_convencoes.md`, seção 6.
2. **Colunas.** Copie as colunas do bloco `### tabela:` do contrato, na ordem, e some as colunas padrão (`id`, `tenant_id`, `created_at`, `updated_at`, `created_by`, `updated_by`). `CK dom(x)` vira `CHECK` de nome `ck_<tabela>_<coluna>`, com os valores do bloco `### dominio: x`, copiados sem alterar. Quando o domínio está em outro arquivo do contrato, a etapa diz qual.
3. **Cancelamento.** Salvo quando a etapa disser o contrário, a tabela recebe no fim `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, com a restrição `ck_<tabela>_cancelamento`: `cancelado_em IS NULL OR nullif(btrim(motivo_cancelamento), '') IS NOT NULL`. Nenhuma tabela recebe `GRANT DELETE` nem política de `DELETE`.
4. **Chaves estrangeiras.** Nome `fk_<tabela>_<coluna>`, `ON DELETE RESTRICT`, salvo onde a etapa mandar `CASCADE`. Coluna listada em `plano/contrato/fks_tardias.md` nasce `uuid` sem `REFERENCES`, com o comentário "chave estrangeira criada na E167".
5. **Índices.** Os do contrato, com nome `idx_<tabela>_<colunas>`, e um índice para cada coluna de chave estrangeira, inclusive tardia, que não seja a primeira coluna de outro índice ou de restrição única.
6. **Gatilhos.** `a_fill_tenant_id` e `trg_<tabela>_updated_at`, como no modelo da E017. Tabela com `processo_id` recebe também `trg_fill_tenant_id_from_<tabela>` (`BEFORE INSERT`), com a função `fill_tenant_id_from_processo()` criada na E112, que copia o `tenant_id` do processo quando `processo_id` não é nulo. Toda função de gatilho criada nesta fase é `SECURITY DEFINER`, tem `SET search_path = public, pg_temp` e recebe `REVOKE ALL ON FUNCTION ... FROM PUBLIC, anon, authenticated`.
7. **Permissões.** `ENABLE ROW LEVEL SECURITY`; `REVOKE ALL ON TABLE public.<tabela> FROM PUBLIC, anon, authenticated`; `GRANT SELECT, INSERT, UPDATE` para `authenticated` e `GRANT ALL` para `service_role`, salvo quando a etapa der menos. Quatro políticas, com `DROP POLICY IF EXISTS` antes: `tenant_isolation_<tabela>` (`AS RESTRICTIVE FOR ALL TO authenticated`, `USING` e `WITH CHECK` com `tenant_in_my_group(tenant_id)`), `<tabela>_leitura`, `<tabela>_insercao` e `<tabela>_alteracao`. Chame as funções da E025 dentro de `(select ...)`.
   - **G19** (financeiro): leitura com `comex_ve_financeiro()` (comprador, coordenador, financeiro, diretor, administrador); inserção e alteração com `comex_edita_financeiro()` (financeiro, administrador), que também são os que cancelam. Leitor e assistente não leem nada.
   - **G20** (simulações e plano): leitura, inserção e alteração com `comex_ve_financeiro()`; o `WITH CHECK` da alteração termina com `AND (cancelado_em IS NULL OR created_by = (select auth.uid()) OR (select comex_papel_em(ARRAY['coordinator','admin']::app_role[])))`.
8. **Colunas geradas.** `GENERATED ALWAYS AS (...) STORED`, com a fórmula da etapa. O teste grava a coluna direto e espera o erro `428C9`.
9. **Erros de gatilho.** `ERRCODE '42501'` para falta de permissão e `'22023'` para dado inválido, com mensagem em português, como no molde (`pesquisa/08_padroes_do_ecossistema.md`, seção 9.8).
10. **Valores.** Todas as tabelas desta fase só são lidas por quem passa em `comex_ve_financeiro()`. No `COMMENT ON TABLE`, termine com a frase "Leitura restrita aos papéis de comex_ve_financeiro()."
11. **Teste pgTAP.** Um arquivo por etapa, dentro de `begin` e `rollback`, criando os próprios dados com `testes.criar_empresa` e `testes.criar_usuario` e trocando de usuário com `testes.entrar_como` (`supabase/tests/00000_auxiliares.sql`, E010). Todo teste cobre: estrutura, RLS ligada, número de políticas, um caso feliz, as recusas da etapa, "leitor lê zero linhas" e "usuário de outro grupo lê zero linhas". Na recusa por RLS, `INSERT` levanta `42501`; `UPDATE` não levanta erro: confira que a linha não mudou.
12. **Fecho.** Termine com `supabase db reset`, o gerador de tipos da E031 e `npm run teste:banco`. A migração roda só no banco local; a PR fica aberta para o dono, sem mesclar (regra 5 de `plano/README.md`).

### E147 — Criar pagamento_exterior
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E063, E071, E075, E112, E117, E121
- **Contrato:** tabela `pagamento_exterior` e domínios `tipo_pagamento_exterior`, `status_pagamento` e `modalidade_pagamento_cambio` (`plano/contrato/dados_09_financeiro_custos.md`); domínio `gatilho_pagamento` (`plano/contrato/dados_06_processo.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_pagamento_exterior.sql`, `supabase/rollbacks/<carimbo>_revert_pagamento_exterior.sql`, `supabase/tests/pagamento_exterior.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Colunas novas: `embarque_id`, `valor_base_invoice`, `segundo_aprovador_id`, `segundo_aprovado_em` e `conta_conferida_no_envio_em`.
- O domínio ganhou `aguardando_segunda_aprovacao`: é esse o estado depois da primeira aprovação, e não `a_liberar` com `liberado_por` preenchido.
- `liberado` e `enviado` só entram pelas funções da E182.

**O que fazer**
1. Abra `### tabela: pagamento_exterior` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 25 colunas do contrato, na ordem, as padrão e as três de cancelamento.
3. Crie 8 das 9 chaves estrangeiras: `processo_id`, `pedido_id`, `fornecedor_id`, `parceiro_id`, `moeda_id`, `dado_bancario_id` (para `fornecedor_dado_bancario`), `condicao_evidencia_id` (para `processo_documento`) e `swift_anexo_id` (para `anexo`). `contrato_cambio_id` é tardia (E148): só `uuid`.
4. Crie as restrições de domínio de `tipo`, `modalidade` (padrão `antecipado`), `gatilho` e `status` (padrão `previsto`) e a única `uq_pagamento_exterior_codigo`.
5. Crie as restrições de regra listadas em "Detalhes".
6. Crie os índices do contrato, `(processo_id)` e `(status, vencimento_previsto)`, e um por chave estrangeira ainda sem índice (`pedido_id`, `fornecedor_id`, `parceiro_id`, `moeda_id`, `dado_bancario_id`, `condicao_evidencia_id`, `contrato_cambio_id`, `swift_anexo_id`).
7. Gatilhos padrão e `trg_fill_tenant_id_from_pagamento_exterior`; RLS, `GRANT` e as quatro políticas do grupo G19; prova, reversão e teste.

**Detalhes que não podem faltar**
- Restrições de regra: `ck_pagamento_exterior_favorecido` (`fornecedor_id IS NOT NULL OR parceiro_id IS NOT NULL`, do contrato); `ck_pagamento_exterior_codigo` (`codigo ~ '^PAG-[0-9]{4}-[0-9]{4,}$'`); `ck_pagamento_exterior_valor` (`valor > 0` e `percentual` nulo ou entre 0 e 100); `ck_pagamento_exterior_situacao` (`(status = 'cancelado') = (cancelado_em IS NOT NULL)`); `ck_pagamento_exterior_liberacao` (status em `liberado`, `cambio_fechado`, `enviado` ou `confirmado_pelo_fornecedor` exige `liberado_por` e `liberado_em`); `ck_pagamento_exterior_envio` (`enviado` e `confirmado_pelo_fornecedor` exigem `pago_em`; `confirmado_pelo_fornecedor` exige `confirmado_em`).
- `status = 'a_liberar'` com `liberado_por` preenchido é estado válido: quer dizer "primeira aprovação dada, falta o segundo aprovador" (regra da alçada, E182). Não crie restrição que proíba.
- `evento_solicitacao_id` e `finance_conta_pagar_id` são chaves de outro sistema: sem chave estrangeira.
- `codigo` é obrigatório e não tem padrão até a E168 ligar `gerar_codigo('PAG')`. No teste, informe o código.
- Nesta etapa a tabela aceita qualquer mudança de `status` feita por financeiro. A trava que só deixa liberar pela função `liberar_pagamento` é o gatilho de guarda da E182.
- Por modalidade: em conta e ordem a empresa paga o exterior; em encomenda quem paga é a trading (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1). A tabela aceita as três; a recusa na encomenda é regra da E182.
- Dado sensível: `observacao` não recebe dado bancário. Escreva isso no `COMMENT ON COLUMN`.
- Casos do teste: financeiro insere sinal de 30% em dólar para fornecedor (feliz); linha sem fornecedor e sem parceiro (recusa `23514`); `valor = 0` (recusa `23514`); `status = 'liberado'` sem `liberado_por` (recusa `23514`); `status = 'cancelado'` sem `cancelado_em` (recusa `23514`); `codigo` repetido (recusa `23505`); comprador insere (recusa `42501`); comprador lê a linha; leitor e assistente leem zero linhas; o pagamento herda o `tenant_id` do processo.

**Pronto quando**
- [ ] A tabela tem as 25 colunas do contrato na ordem, as 6 padrão e as 3 de cancelamento.
- [ ] Existem 8 chaves estrangeiras do contrato, mais a de `tenant_id`, e nenhuma em `contrato_cambio_id`.
- [ ] As seis restrições de regra e as quatro de domínio existem com os nomes da etapa.
- [ ] As quatro políticas existem; leitor e assistente não leem.
- [ ] O teste passa com o caso feliz e as recusas listadas.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local (endereço em `supabase status`):
```sql
select count(*) from pg_constraint
 where conrelid = 'public.pagamento_exterior'::regclass and contype = 'f';       -- 9 (8 do contrato + tenant_id)
select policyname from pg_policies where tablename = 'pagamento_exterior' order by 1;
-- pagamento_exterior_alteracao, pagamento_exterior_insercao, pagamento_exterior_leitura, tenant_isolation_pagamento_exterior
```

**Não fazer**
- Não criar `liberar_pagamento` nem o gatilho de guarda da liberação: são da E182.
- Não criar a chave de `contrato_cambio_id` (E167) nem o gatilho de código (E168).
- Não publicar evento para o Finance: é a E286.

### E148 — Criar contrato_cambio, com as colunas calculadas
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E061, E063
- **Contrato:** tabela `contrato_cambio` e domínios `tipo_contrato_cambio`, `status_contrato_cambio` e `modalidade_pagamento_cambio` (`plano/contrato/dados_09_financeiro_custos.md`); tabela `cotacao_moeda` (`plano/contrato/dados_02_referencia.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_contrato_cambio.sql`, `supabase/rollbacks/<carimbo>_revert_contrato_cambio.sql`, `supabase/tests/contrato_cambio.test.sql`

**O que fazer**
1. Crie a tabela com as 22 colunas do contrato, as padrão e as de cancelamento. Chaves: `empresa_id` → `empresa`, `instituicao_id` → `parceiro`, `moeda_id` → `moeda`, `contrato_anexo_id` e `swift_anexo_id` → `anexo`.
2. Declare as duas colunas geradas: `valor_brl numeric(18,2) GENERATED ALWAYS AS (round(valor_moeda * taxa, 2)) STORED` e `spread_pct numeric(8,4) GENERATED ALWAYS AS (CASE WHEN ptax_do_dia > 0 THEN round((taxa - ptax_do_dia) / ptax_do_dia * 100, 4) END) STORED`.
3. Crie as restrições de domínio de `tipo` (padrão `pronto`), `modalidade` e `status` (padrão `contratado`) e as de regra de "Detalhes".
4. Crie a função de gatilho `contrato_cambio_preencher()` e o gatilho `trg_contrato_cambio_preenche` (`BEFORE INSERT OR UPDATE`), com as quatro regras de "Detalhes".
5. Crie o índice do contrato `idx_contrato_cambio_empresa_id_data_contratacao` em `(empresa_id, data_contratacao DESC)` e os das chaves `instituicao_id`, `moeda_id`, `contrato_anexo_id` e `swift_anexo_id`.
6. Gatilhos padrão, RLS, `GRANT`, políticas do grupo G19, prova, reversão e teste.

**Detalhes que não podem faltar**
- `spread_pct` guarda percentual: 1,25 quer dizer 1,25%. Por isso a fórmula do contrato, `(taxa − ptax) / ptax`, é multiplicada por 100, como as outras colunas `_pct` do banco. Com `ptax_do_dia` nula, fica nula.
- Regra 1 do gatilho (PTAX): se `ptax_do_dia` é nula, copie `taxa_venda` de `cotacao_moeda` da mesma `moeda_id`, com `fonte = 'bcb_ptax'` e `tipo_boletim = 'fechamento'`, na `data_contratacao`; se não houver linha nesse dia (fim de semana, feriado ou boletim ainda não publicado), use a mais recente dos 5 dias anteriores; se não houver, deixe nula. Valor informado pela pessoa não é trocado.
- Regra 2 (custo efetivo): se `vet` é nulo, grave `round((valor_moeda * taxa + coalesce(iof_brl, 0) + coalesce(tarifas_brl, 0)) / valor_moeda, 6)`.
- Regra 3 (saldo): no `INSERT`, `saldo_a_vincular := valor_moeda`. Depois disso quem mantém o saldo são os gatilhos da E183.
- Regra 4 (instituição): se o `parceiro` de `instituicao_id` não tem `tipo` em (`banco`, `corretora_cambio`), levante `22023` com "A instituição do contrato de câmbio precisa ser parceiro do tipo banco ou corretora de câmbio."
- Restrições de regra: `ck_contrato_cambio_codigo` (`codigo ~ '^CAM-[0-9]{4}-[0-9]{4,}$'`); `ck_contrato_cambio_valores` (`valor_moeda > 0`, `taxa > 0`, `iof_brl`, `tarifas_brl` e `vet` nulos ou não negativos); `ck_contrato_cambio_saldo` (`saldo_a_vincular IS NULL OR saldo_a_vincular BETWEEN 0 AND valor_moeda`); `ck_contrato_cambio_situacao` (`(status = 'cancelado') = (cancelado_em IS NOT NULL)` e `status <> 'liquidado' OR data_liquidacao IS NOT NULL`).
- Um contrato pode liquidar pagamentos de vários processos: por isso não tem `processo_id`. A ligação é `contrato_cambio_vinculo` (E149).
- `codigo` sem padrão até a E168 (`gerar_codigo('CAM')`).
- Casos do teste: financeiro insere 10.000,00 a 5,50 com PTAX do dia 5,40 carregada em `cotacao_moeda` e lê `valor_brl = 55000.00`, `ptax_do_dia = 5.400000`, `spread_pct = 1.8519` e `saldo_a_vincular = 10000.00` (feliz); sem cotação nos 5 dias, `ptax_do_dia` e `spread_pct` ficam nulos; gravar `valor_brl` direto (recusa `428C9`); instituição do tipo `despachante` (recusa `22023`); `taxa = 0` (recusa `23514`); `status = 'liquidado'` sem `data_liquidacao` (recusa `23514`); comprador insere (recusa `42501`); leitor lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 22 colunas do contrato na ordem, com `valor_brl` e `spread_pct` geradas.
- [ ] `contrato_cambio_preencher()` existe, não é executável por `anon` nem por `authenticated`, e o gatilho está ligado.
- [ ] O caso de teste de 10.000,00 a 5,50 devolve os quatro valores esperados.
- [ ] As quatro restrições de regra existem.
- [ ] As quatro políticas existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select attname, attgenerated from pg_attribute
 where attrelid = 'public.contrato_cambio'::regclass and attgenerated = 's' order by 1;   -- spread_pct, valor_brl
```

**Não fazer**
- Não criar os gatilhos de saldo nem `vincular_cambio_pagamento`: são da E183.
- Não buscar cotação em serviço externo: a PTAX vem de `cotacao_moeda`, alimentada pela E235.
- Não ligar o gatilho de código (E168).

### E149 — Criar contrato_cambio_vinculo
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E147, E148
- **Contrato:** tabela `contrato_cambio_vinculo` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_contrato_cambio_vinculo.sql`, `supabase/rollbacks/<carimbo>_revert_contrato_cambio_vinculo.sql`, `supabase/tests/contrato_cambio_vinculo.test.sql`

**O que fazer**
1. Crie a tabela com as 3 colunas do contrato (`contrato_id`, `pagamento_id`, `valor_moeda`), as padrão e as de cancelamento.
2. Chaves: `contrato_id` → `contrato_cambio` e `pagamento_id` → `pagamento_exterior`, as duas `ON DELETE RESTRICT`.
3. Restrições: `uq_contrato_cambio_vinculo_contrato_id_pagamento_id` em `(contrato_id, pagamento_id)`, inteira, não parcial; `ck_contrato_cambio_vinculo_valor` (`valor_moeda > 0`).
4. Índice `idx_contrato_cambio_vinculo_pagamento_id`. O de `contrato_id` já vem da restrição única.
5. Crie a função de gatilho `fill_tenant_id_from_contrato_cambio()`, que copia o `tenant_id` de `contrato_cambio` quando `NEW.contrato_id` não é nulo, e o gatilho `trg_fill_tenant_id_from_contrato_cambio_vinculo` (`BEFORE INSERT`).
6. Gatilhos padrão, RLS, `GRANT`, políticas do grupo G19, prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada linha liga parte do valor de um contrato de câmbio a um pagamento. A soma dos vínculos de um contrato não pode passar do valor dele, e a de um pagamento não pode passar do valor do pagamento: quem confere é a E183 (função `vincular_cambio_pagamento` e gatilhos de saldo). Nesta etapa a tabela só guarda.
- A restrição única é inteira para a E183 poder usar `ON CONFLICT (contrato_id, pagamento_id)`. Par cancelado e refeito reaproveita a mesma linha.
- Desfazer um vínculo é cancelar com motivo, nunca apagar.
- A moeda do contrato tem de ser a do pagamento: a conferência também é da E183, porque depende de duas tabelas.
- Casos do teste: financeiro vincula 3.000,00 de um contrato a um pagamento (feliz); mesmo par duas vezes (recusa `23505`); `valor_moeda = 0` (recusa `23514`); comprador insere (recusa `42501`); cancelar sem motivo (recusa `23514`); o vínculo herda o `tenant_id` do contrato; `DELETE` por financeiro (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 3 colunas do contrato, as padrão e as de cancelamento.
- [ ] A restrição única é inteira e as duas chaves estrangeiras existem.
- [ ] `fill_tenant_id_from_contrato_cambio()` existe e não é executável por `anon` nem por `authenticated`.
- [ ] As quatro políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select conname, contype from pg_constraint
 where conrelid = 'public.contrato_cambio_vinculo'::regclass and contype in ('u','f') order by 1;
-- 1 única (contrato_id, pagamento_id) e 3 chaves (contrato_id, pagamento_id, tenant_id)
```

**Não fazer**
- Não criar gatilho que atualize `contrato_cambio.saldo_a_vincular` nem o status do pagamento: é a E183.
- Não dar `DELETE` a ninguém.

### E150 — Criar cotacao_cambio_instituicao
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E063, E147
- **Contrato:** tabela `cotacao_cambio_instituicao` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G19 (`plano/contrato/permissoes.md`); `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 7
- **Arquivos:** `supabase/migrations/<carimbo>_cotacao_cambio_instituicao.sql`, `supabase/rollbacks/<carimbo>_revert_cotacao_cambio_instituicao.sql`, `supabase/tests/cotacao_cambio_instituicao.test.sql`

**O que fazer**
1. Crie a tabela com as 12 colunas do contrato, as padrão e as de cancelamento.
2. Chaves: `instituicao_id` → `parceiro`, `moeda_id` → `moeda`, `pagamento_id` → `pagamento_exterior`.
3. Restrições: `ck_cotacao_cambio_instituicao_valores` (`valor_moeda > 0`, `taxa_ofertada > 0`, `tarifas_brl`, `iof_brl`, `vet` e `ptax_referencia` nulos ou não negativos); `ck_cotacao_cambio_instituicao_validade` (`valida_ate IS NULL OR valida_ate >= cotada_em`).
4. Crie a função de gatilho `cotacao_cambio_instituicao_preencher()` e o gatilho `trg_cotacao_cambio_instituicao_preenche` (`BEFORE INSERT OR UPDATE`): preenche `vet` e `ptax_referencia` quando vierem nulos, com as mesmas contas da E148.
5. Índices: `(instituicao_id)`, `(moeda_id)` e `(pagamento_id)`.
6. Gatilhos padrão e `a_fill_tenant_id`; RLS, `GRANT`, políticas do grupo G19; prova, reversão e teste.

**Detalhes que não podem faltar**
- A tabela serve para comparar instituições pelo custo efetivo total, não pela taxa (manual, seção 7). `vet` nulo recebe `round((valor_moeda * taxa_ofertada + coalesce(iof_brl, 0) + coalesce(tarifas_brl, 0)) / valor_moeda, 6)`.
- `ptax_referencia` nula recebe a `taxa_venda` de `cotacao_moeda` (`fonte = 'bcb_ptax'`, `tipo_boletim = 'fechamento'`) da data de `cotada_em` no fuso `America/Sao_Paulo`, ou a mais recente dos 5 dias anteriores.
- A instituição precisa ser parceiro do tipo `banco` ou `corretora_cambio`: mesma recusa `22023` da E148.
- `escolhida = true` marca a cotação que virou contrato. O contrato não pede unicidade por pagamento: não crie índice único.
- `pagamento_id` é opcional: pode-se cotar antes de existir o pagamento.
- Casos do teste: financeiro registra duas cotações do mesmo valor, uma a 5,50 com tarifa de R$ 150,00 e outra a 5,48 com tarifa de R$ 400,00, e lê o `vet` das duas (5,515000 e 5,520000 para 10.000,00): a de taxa menor sai mais cara (feliz); `taxa_ofertada = 0` (recusa `23514`); `valida_ate` anterior a `cotada_em` (recusa `23514`); instituição do tipo `transportadora` (recusa `22023`); comprador insere (recusa `42501`); assistente lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 12 colunas do contrato, as padrão e as de cancelamento.
- [ ] `vet` e `ptax_referencia` são preenchidos pelo gatilho quando vêm nulos e respeitados quando vêm informados.
- [ ] As duas restrições de regra existem.
- [ ] As quatro políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local, depois de inserir as duas cotações do teste fora da transação de teste:
```sql
select taxa_ofertada, vet from cotacao_cambio_instituicao order by vet;   -- 5.500000 | 5.515000 e 5.480000 | 5.520000
```

**Não fazer**
- Não criar o contrato de câmbio a partir da cotação escolhida: isso é ação da tela `/financeiro/cambio` (E417).
- Não consultar instituição por API: as cotações são digitadas.

### E151 — Criar exposicao_cambial
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E061
- **Contrato:** tabela `exposicao_cambial` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_exposicao_cambial.sql`, `supabase/rollbacks/<carimbo>_revert_exposicao_cambial.sql`, `supabase/tests/exposicao_cambial.test.sql`

**O que fazer**
1. Crie a tabela com as 8 colunas do contrato e as padrão. **Sem** as colunas de cancelamento: é fotografia gravada por rotina.
2. Declare a coluna gerada `variacao_brl numeric(18,2) GENERATED ALWAYS AS (round((valor_em_aberto - valor_protegido) * (taxa_do_dia - taxa_media_orcada), 2)) STORED`.
3. Chaves: `empresa_id` → `empresa`, `moeda_id` → `moeda`.
4. Restrições: `uq_exposicao_cambial_data_empresa_id_moeda_id` em `(data, empresa_id, moeda_id)`; `ck_exposicao_cambial_valores` (`valor_em_aberto >= 0`, `valor_protegido >= 0`, `valor_protegido <= valor_em_aberto`, taxas nulas ou maiores que zero).
5. Índices: `(empresa_id)` e `(moeda_id)`.
6. Gatilhos padrão; RLS; `GRANT SELECT` para `authenticated` e `GRANT ALL` para `service_role`. Duas políticas: `tenant_isolation_exposicao_cambial` e `exposicao_cambial_leitura` (`comex_ve_financeiro()`). Prova, reversão e teste.

**Detalhes que não podem faltar**
- Uma linha por dia, empresa e moeda. `valor_em_aberto` é quanto ainda se deve em moeda estrangeira; `valor_protegido` é a parte com câmbio já fechado; a diferença é o que está exposto à variação.
- `variacao_brl` é o efeito, em reais, de a taxa do dia estar diferente da taxa orçada, só sobre a parte exposta. Positivo quer dizer que ficou mais caro. Com taxa nula, a coluna fica nula.
- Quem grava é só `rotina_atualizar_exposicao_cambial` (E191), que é `SECURITY DEFINER` e informa o `tenant_id` da empresa. Por isso não há `INSERT` nem `UPDATE` para `authenticated`. A matriz do grupo G19 dá escrita a financeiro e administrador; anote na linha desta tabela em `docs/banco/matriz_de_permissoes.md` a observação "gravada só por rotina".
- A unicidade deixa a rotina rodar duas vezes no mesmo dia com `ON CONFLICT (data, empresa_id, moeda_id) DO UPDATE`.
- Casos do teste: dono do banco insere aberto 100.000,00, protegido 30.000,00, orçada 5,40 e do dia 5,50 e lê `variacao_brl = 7000.00` (feliz); mesma data, empresa e moeda duas vezes (recusa `23505`); `valor_protegido` maior que `valor_em_aberto` (recusa `23514`); gravar `variacao_brl` direto (recusa `428C9`); financeiro insere (recusa `42501`, sem `GRANT`); comprador lê; leitor lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 8 colunas do contrato e as padrão, sem as de cancelamento.
- [ ] `variacao_brl` é gerada e o caso de teste devolve 7000.00.
- [ ] `authenticated` só tem `SELECT`; existem exatamente duas políticas.
- [ ] A matriz de permissões tem a observação "gravada só por rotina".

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select has_table_privilege('authenticated', 'public.exposicao_cambial', 'INSERT');   -- f
select count(*) from pg_policies where tablename = 'exposicao_cambial';              -- 2
```

**Não fazer**
- Não criar a rotina que calcula a fotografia (E191) nem o agendamento (E228).
- Não criar a visão `vw_exposicao_cambial_atual`: é a E195.

### E152 — Criar custo_lancamento
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E060, E063, E112, E119
- **Contrato:** tabela `custo_lancamento` e domínios `tipo_lancamento` e `origem_lancamento` (`plano/contrato/dados_09_financeiro_custos.md`); domínio `base_rateio` (`plano/contrato/dados_02_referencia.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_custo_lancamento.sql`, `supabase/rollbacks/<carimbo>_revert_custo_lancamento.sql`, `supabase/tests/custo_lancamento.test.sql`

**O que fazer**
1. Crie a tabela com as 22 colunas do contrato, as padrão e as de cancelamento.
2. Declare a coluna gerada `valor_brl numeric(18,2) GENERATED ALWAYS AS (round(valor * taxa_cambio, 2)) STORED`.
3. Chaves: `processo_id` → `processo_importacao`, `categoria_id` → `custo_categoria`, `moeda_id` → `moeda`, `parceiro_id` → `parceiro`, `processo_item_id` → `processo_item`, `anexo_id` → `anexo`.
4. Restrições de domínio de `tipo`, `origem` (padrão `manual`) e `base_rateio`; restrições de regra de "Detalhes".
5. Crie a função de gatilho `custo_lancamento_conferir()` e o gatilho `trg_custo_lancamento_confere` (`BEFORE INSERT OR UPDATE`), com as três regras de "Detalhes".
6. Índice do contrato `(processo_id, tipo, categoria_id)` e os das chaves `categoria_id`, `moeda_id`, `parceiro_id`, `processo_item_id` e `anexo_id`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_custo_lancamento`; RLS e `GRANT`; as quatro políticas do grupo G19 e a quinta, `custo_lancamento_insercao_previsto` (`FOR INSERT`, `WITH CHECK (tipo = 'previsto' AND (select comex_papel_em(ARRAY['buyer','coordinator']::app_role[])))`). Prova, reversão e teste.

**Detalhes que não podem faltar**
- Toda linha de custo de um processo passa por aqui, prevista ou realizada, na moeda original. `valor_brl` é a base do rateio (E184) e das visões de custo (E195).
- Restrições de regra: `ck_custo_lancamento_valores` (`valor >= 0` e `taxa_cambio > 0`); `ck_custo_lancamento_pago` (`NOT pago OR pago_em IS NOT NULL`); `ck_custo_lancamento_rateio_manual` (`base_rateio IS DISTINCT FROM 'manual' OR processo_item_id IS NOT NULL`).
- Regra 1 do gatilho: se `base_rateio` vem nula, copie `custo_categoria.base_rateio_padrao`.
- Regra 2: se `processo_item_id` não é nulo e o item é de outro processo, levante `22023` com "O item informado não pertence a este processo."
- Regra 3: se o processo está com `status = 'concluido'` ou `'cancelado'`, levante `22023` com "Processo concluído ou cancelado não recebe lançamento de custo." A regra não vale quando a alteração só preenche `pago`, `pago_em` ou `finance_conta_pagar_id`.
- Comprador e coordenador criam só lançamento `previsto` (observação do grupo G19); não alteram nem cancelam. Financeiro e administrador fazem tudo.
- `origem` diz de onde a linha veio; `origem_id` guarda o registro de origem (simulação, cotação de frete, declaração, prestação de contas, despesa de parceiro, vínculo de câmbio, sobreestadia). É referência sem chave estrangeira.
- `recuperavel` e `compoe_valor_aduaneiro` vêm marcados por quem lança; o padrão de cada categoria está em `custo_categoria`.
- `finance_conta_pagar_id` é chave de outro sistema: sem chave estrangeira.
- Casos do teste: financeiro lança frete realizado de 2.000,00 dólares a 5,50 e lê `valor_brl = 11000.00` (feliz); comprador lança `previsto` (aceita); comprador lança `realizado` (recusa `42501`); categoria com padrão `peso` e `base_rateio` nula grava `peso`; item de outro processo (recusa `22023`); `base_rateio = 'manual'` sem item (recusa `23514`); `pago = true` sem `pago_em` (recusa `23514`); lançamento em processo concluído (recusa `22023`); gravar `valor_brl` direto (recusa `428C9`); assistente lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 22 colunas do contrato na ordem, com `valor_brl` gerada.
- [ ] Existem cinco políticas, com `custo_lancamento_insercao_previsto` entre elas.
- [ ] `custo_lancamento_conferir()` aplica as três regras e não é executável por `anon` nem por `authenticated`.
- [ ] O teste passa com os dez casos.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select policyname, cmd from pg_policies where tablename = 'custo_lancamento' order by 1;   -- 5 linhas
```

**Não fazer**
- Não ratear aqui: `custo_rateio` é gravado por `ratear_custos_processo` (E184).
- Não criar lançamento automático a partir de despesa de parceiro, declaração ou câmbio: cada origem tem a sua etapa (E183, E184 e telas da F22).

### E153 — Criar custo_rateio
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E060, E112, E119
- **Contrato:** tabela `custo_rateio` e domínio `tipo_lancamento` (`plano/contrato/dados_09_financeiro_custos.md`); domínio `base_rateio` (`plano/contrato/dados_02_referencia.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_custo_rateio.sql`, `supabase/rollbacks/<carimbo>_revert_custo_rateio.sql`, `supabase/tests/custo_rateio.test.sql`

**O que fazer**
1. Crie a tabela com as 7 colunas do contrato e as padrão. **Sem** as colunas de cancelamento: é resultado calculado.
2. Chaves: `processo_id` → `processo_importacao`, `processo_item_id` → `processo_item`, `categoria_id` → `custo_categoria`.
3. Restrições: domínio de `tipo` e de `base_usada`; `uq_custo_rateio_processo_item_categoria_tipo` em `(processo_id, processo_item_id, categoria_id, tipo)`; `ck_custo_rateio_valor` (`valor_brl >= 0`).
4. Índices: `(processo_item_id)` e `(categoria_id)`.
5. Gatilhos padrão e `trg_fill_tenant_id_from_custo_rateio`; RLS; `GRANT SELECT` para `authenticated` e `GRANT ALL` para `service_role`. Duas políticas: `tenant_isolation_custo_rateio` e `custo_rateio_leitura` (`comex_ve_financeiro()`). Prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada linha é a parte de uma categoria de custo que coube a um item do processo, para o tipo `previsto` ou `realizado`. `valor_brl` tem 4 casas para a soma das partes fechar com o lançamento.
- Só `ratear_custos_processo` (E184) grava, com `ON CONFLICT` na restrição única. Ninguém digita: não há `INSERT` nem `UPDATE` para `authenticated`. Anote na matriz de permissões a observação "gravada só por função".
- Linha de categoria que deixou de ter lançamento não é apagada: a função grava `valor_brl = 0`.
- `base_usada` guarda a base que valeu no cálculo (`valor`, `peso`, `volume`, `quantidade` ou `manual`).
- Casos do teste: dono do banco insere uma linha (feliz); mesma chave duas vezes (recusa `23505`); `tipo` fora do domínio (recusa `23514`); `valor_brl` negativo (recusa `23514`); financeiro insere (recusa `42501`); comprador lê; leitor lê zero linhas; a linha herda o `tenant_id` do processo.

**Pronto quando**
- [ ] A tabela tem as 7 colunas do contrato e as padrão, sem as de cancelamento.
- [ ] A restrição única de quatro colunas existe.
- [ ] `authenticated` só tem `SELECT` e há exatamente duas políticas.
- [ ] A matriz de permissões tem a observação "gravada só por função".

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select has_table_privilege('authenticated', 'public.custo_rateio', 'UPDATE');   -- f
```

**Não fazer**
- Não criar a função de rateio (E184).
- Não criar gatilho em `custo_lancamento` que refaça o rateio sozinho.

### E154 — Criar fechamento_processo
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E112
- **Contrato:** tabela `fechamento_processo` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_fechamento_processo.sql`, `supabase/rollbacks/<carimbo>_revert_fechamento_processo.sql`, `supabase/tests/fechamento_processo.test.sql`

**O que fazer**
1. Crie a tabela com as 18 colunas do contrato e as padrão. **Sem** as colunas de cancelamento: fechamento não se cancela.
2. Chave `processo_id` → `processo_importacao` e a restrição única `uq_fechamento_processo_processo_id`.
3. Restrições: `ck_fechamento_processo_valores` (custos, tributos e `taxa_cambio_media` nulos ou não negativos; `lead_time_total_dias` nulo ou não negativo); `ck_fechamento_processo_json` (`jsonb_typeof(lead_time_por_etapa) = 'object'` e `jsonb_typeof(memoria) = 'object'`).
4. Gatilhos padrão e `trg_fill_tenant_id_from_fechamento_processo`.
5. RLS; `GRANT SELECT` e `GRANT UPDATE (licoes_md)` para `authenticated`; `GRANT ALL` para `service_role`. Três políticas: `tenant_isolation_fechamento_processo`, `fechamento_processo_leitura` (`comex_ve_financeiro()`) e `fechamento_processo_alteracao` (`comex_edita_financeiro()`).
6. Prova, reversão e teste.

**Detalhes que não podem faltar**
- É a fotografia final do processo: custo previsto e realizado, variação, taxa média de câmbio, fator de nacionalização, tributos, custo logístico, custos extras, economia contra a compra nacional, tempos e a memória de cálculo.
- Só `fechar_processo` (E184) insere. Depois de fechado, os números não mudam: por isso `authenticated` só pode alterar a coluna `licoes_md`, por privilégio de coluna. Anote na matriz de permissões "inserida só por função; só licoes_md é editável".
- Um fechamento por processo: a restrição única impede fechar duas vezes.
- `fator_nacionalizacao` é custo final dividido pelo valor da mercadoria em reais; `economia_vs_nacional_pct` pode ser negativa.
- O evento `importacao.encerrada` é publicado por gatilho desta tabela, criado na E286.
- Casos do teste: dono do banco insere o fechamento de um processo (feliz); segundo fechamento do mesmo processo (recusa `23505`); `memoria = '[]'` (recusa `23514`); financeiro altera `licoes_md` (aceita); financeiro altera `custo_realizado_brl` (recusa `42501`); financeiro insere (recusa `42501`); comprador lê; assistente lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 18 colunas do contrato e as padrão.
- [ ] `has_column_privilege('authenticated', 'public.fechamento_processo', 'licoes_md', 'UPDATE')` é verdadeiro e o de `custo_realizado_brl` é falso.
- [ ] Existem três políticas e nenhuma de inserção.
- [ ] A matriz de permissões tem a observação desta etapa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select column_name from information_schema.column_privileges
 where table_name = 'fechamento_processo' and grantee = 'authenticated' and privilege_type = 'UPDATE';   -- licoes_md
```

**Não fazer**
- Não criar `fechar_processo` (E184) nem o gatilho que publica o evento (E286).
- Não criar a visão `vw_economia_importacao`: é a E196.

### E155 — Criar simulacao_comparacao
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025
- **Contrato:** tabela `simulacao_comparacao` e domínio `tipo_cenario` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G20 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_simulacao_comparacao.sql`, `supabase/rollbacks/<carimbo>_revert_simulacao_comparacao.sql`, `supabase/tests/simulacao_comparacao.test.sql`

**O que fazer**
1. Crie a tabela com as 10 colunas do contrato, as padrão e as de cancelamento.
2. `vencedora_id` é tardia (`simulacao_custo`, E156): só `uuid`, com o comentário "chave estrangeira criada na E167".
3. Restrições: `uq_simulacao_comparacao_codigo`; domínio de `tipo`; `ck_simulacao_comparacao_criterio` com a lista do contrato (`menor_custo`, `menor_prazo`, `menor_caixa`, `equilibrado`; padrão `menor_custo`); `ck_simulacao_comparacao_codigo` (`codigo ~ '^CMP-[0-9]{4}-[0-9]{4,}$'`); `ck_simulacao_comparacao_decisao` (`(decidida_por IS NULL) = (decidida_em IS NULL)` e `decidida_em IS NULL OR vencedora_id IS NOT NULL`).
4. Índice `idx_simulacao_comparacao_vencedora_id`.
5. Gatilhos padrão; RLS, `GRANT` e as quatro políticas do grupo G20; prova, reversão e teste.

**Detalhes que não podem faltar**
- Uma comparação junta simulações da mesma compra em cenários diferentes (porto e estado, modalidade, modal, incoterm, fornecedor, quantidade, câmbio, regime tributário). As simulações apontam para cá por `simulacao_custo.comparacao_id` (E156).
- `recomendacao_md` e `riscos_md` são escritos pela função de borda `comparar-cenarios` (E234); `decidida_por` e `decidida_em` registram a decisão de uma pessoa, e só valem com a vencedora escolhida.
- Cancelar: quem criou, coordenador ou administrador (grupo G20).
- `codigo` sem padrão até a E168 (`gerar_codigo('CMP')`).
- No teste, use um `uuid` qualquer em `vencedora_id`: `simulacao_custo` ainda não existe.
- Casos do teste: comprador cria comparação do tipo `porto_e_estado` (feliz); `tipo` fora do domínio (recusa `23514`); `criterio = 'mais_barato'` (recusa `23514`); `decidida_em` sem vencedora (recusa `23514`); financeiro cancela comparação criada por comprador (linha não muda); coordenador cancela com motivo (aceita); leitor insere (recusa `42501`); leitor lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 10 colunas do contrato, as padrão e as de cancelamento.
- [ ] Não há chave estrangeira em `vencedora_id`.
- [ ] As cinco restrições da etapa existem.
- [ ] As quatro políticas do grupo G20 existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.simulacao_comparacao'::regclass and contype = 'f';   -- 1 (só tenant_id)
```

**Não fazer**
- Não criar a chave de `vencedora_id` (E167) nem o gatilho de código (E168).
- Não gerar cenários no banco: é a função de borda `comparar-cenarios` (E234).

### E156 — Criar simulacao_custo
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041, E042, E043, E045, E046, E055, E058, E061, E067, E071, E083, E112, E155
- **Contrato:** tabela `simulacao_custo` e domínio `status_simulacao` (`plano/contrato/dados_09_financeiro_custos.md`); domínios `modalidade_importacao` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`) e `modal` (`plano/contrato/dados_02_referencia.md`); `plano/contrato/motor_de_custo.md`, seções 2 e 4; grupo G20 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_simulacao_custo.sql`, `supabase/rollbacks/<carimbo>_revert_simulacao_custo.sql`, `supabase/tests/simulacao_custo.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `entradas`; o item de `despesas` traz também `entra_na_base_icms` e `recuperavel`.

**O que fazer**
1. Crie a tabela com as 35 colunas do contrato, as padrão e as de cancelamento.
2. Crie as 15 chaves estrangeiras do contrato: `comparacao_id`, `empresa_id`, `trading_contrato_id`, `fornecedor_id`, `cotacao_id` (para `cotacao_fornecedor`), `incoterm_id`, `origem_id` e `destino_id` (para `local_logistico`), `uf_desembaraco_id` e `uf_destino_id` (para `uf`), `beneficio_fiscal_id`, `tipo_conteiner_id`, `moeda_id`, `regime_tributario_id` e `processo_id`.
3. Restrições de domínio de `modalidade`, `modal` e `status` (padrão `rascunho`); `uq_simulacao_custo_codigo`; restrições de regra de "Detalhes".
4. Índices: um por chave estrangeira e `idx_simulacao_custo_status`.
5. Crie a função de gatilho `fill_tenant_id_from_simulacao_custo()`, que copia o `tenant_id` da simulação quando `NEW.simulacao_id` não é nulo. A E157 usa.
6. Gatilhos padrão; RLS, `GRANT` e as quatro políticas do grupo G20; prova, reversão e teste.

**Detalhes que não podem faltar**
- A simulação guarda as entradas do motor de custo (`motor_de_custo.md`, seção 2) e o que ele devolve (seção 4): `totais`, `memoria`, `custo_total_brl`, `fator_nacionalizacao`, `desembolso_caixa` e `avisos`. Quem grava o resultado é `gravar_resultado_simulacao` (E185), chamada pela função de borda `calcular-custo` (E234).
- `data_referencia` escolhe o regime tributário: até 28/02/2027 vale `PRE_REFORMA`; a partir de 01/03/2027, `TRANSICAO_2027` (`motor_de_custo.md`, seção 1). `regime_tributario_id` é obrigatório.
- Restrições de regra: `ck_simulacao_custo_codigo` (`codigo ~ '^SIM-[0-9]{4}-[0-9]{4,}$'`); `ck_simulacao_custo_valores` (`taxa_cambio > 0`; frete, seguro, `custo_total_brl` e `prazo_total_dias` nulos ou não negativos; `quantidade_conteineres` nula ou maior que zero); `ck_simulacao_custo_json` (`despesas`, `desembolso_caixa` e `avisos` são listas; `totais` é objeto; `memoria` é objeto ou lista); `ck_simulacao_custo_aprovada` (status `aprovada` ou `virou_processo` exige `custo_total_brl`); `ck_simulacao_custo_processo` (`status <> 'virou_processo' OR processo_id IS NOT NULL`); `ck_simulacao_custo_descarte` (`(status = 'descartada') = (cancelado_em IS NOT NULL)`).
- Descartar é o cancelamento desta tabela: grava `status = 'descartada'` e as três colunas no mesmo `UPDATE`.
- Por modalidade: `direta` não usa `trading_contrato_id`; em `conta_e_ordem` e `encomenda` o contrato da trading é opcional na simulação, porque se pode comparar antes de contratar.
- `versao_motor` é obrigatória: é o que permite refazer a conta com a mesma fórmula.
- `codigo` sem padrão até a E168 (`gerar_codigo('SIM')`).
- Casos do teste: comprador cria simulação em rascunho, modalidade `direta`, modal `maritimo_fcl` (feliz); `status = 'aprovada'` sem `custo_total_brl` (recusa `23514`); `status = 'virou_processo'` sem `processo_id` (recusa `23514`); `despesas = '{}'` (recusa `23514`); `taxa_cambio = 0` (recusa `23514`); descartar sem motivo (recusa `23514`); assistente insere (recusa `42501`); leitor lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 35 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 15 chaves estrangeiras do contrato, mais a de `tenant_id`.
- [ ] As seis restrições de regra existem.
- [ ] `fill_tenant_id_from_simulacao_custo()` existe e não é executável por `anon` nem por `authenticated`.
- [ ] As quatro políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.simulacao_custo'::regclass and contype = 'f';   -- 16
```

**Não fazer**
- Não calcular custo no banco: o cálculo é do motor em TypeScript (E229 a E233).
- Não criar `gravar_resultado_simulacao` (E185) nem `criar_processo_de_simulacao` (E176).
- Não ligar o gatilho de código (E168).

### E157 — Criar simulacao_item
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E050, E068, E156
- **Contrato:** tabela `simulacao_item` (`plano/contrato/dados_09_financeiro_custos.md`); `plano/contrato/motor_de_custo.md`, seção 4; grupo G20 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_simulacao_item.sql`, `supabase/rollbacks/<carimbo>_revert_simulacao_item.sql`, `supabase/tests/simulacao_item.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `peso_liquido_kg`.

**O que fazer**
1. Crie a tabela com as 26 colunas do contrato, as padrão e as de cancelamento.
2. Chaves: `simulacao_id` → `simulacao_custo` com `ON DELETE CASCADE` (tabela `*_item`); `produto_id` → `produto`; `ncm_id` → `ncm`.
3. Restrições: `ck_simulacao_item_entradas` (`ordem > 0`, `quantidade > 0`, `preco_unitario >= 0`, `peso_bruto_kg` e `cbm` nulos ou não negativos); `ck_simulacao_item_resultados` (os valores de tributo, despesa e custo nulos ou não negativos).
4. Índices: `(simulacao_id, ordem)`, `(produto_id)` e `(ncm_id)`.
5. Gatilhos padrão e `trg_fill_tenant_id_from_simulacao_item`, com `fill_tenant_id_from_simulacao_custo()` (E156).
6. RLS, `GRANT` e as quatro políticas do grupo G20; prova, reversão e teste.

**Detalhes que não podem faltar**
- As colunas se dividem em entradas, que a pessoa informa (`ordem`, `produto_id`, `descricao`, `ncm_id`, `quantidade`, `preco_unitario`, `peso_bruto_kg`, `cbm`, `preco_nacional_ref_brl`, `preco_venda_sugerido_brl`), e resultados, que só `gravar_resultado_simulacao` (E185) preenche (`valor_aduaneiro_brl`, os tributos, `despesas_rateadas_brl`, `custo_total_brl`, `custo_unitario_brl`, `custo_unitario_liquido_brl`, `economia_pct`, `margem_pct`). Escreva essa divisão no `COMMENT ON TABLE`.
- `valor_pis` e `valor_cofins` só têm valor no regime `PRE_REFORMA`; `valor_cbs` e `valor_ibs`, no regime `TRANSICAO_2027` em diante. O que não se aplica fica nulo.
- `custo_unitario_liquido_brl` é o custo sem os tributos recuperáveis (`motor_de_custo.md`, seção 3.7). `economia_pct` e `margem_pct` podem ser negativas.
- Item retirado de uma simulação em rascunho é cancelado com motivo; o motor ignora item com `cancelado_em` preenchido.
- `ncm_id` é obrigatório: sem NCM não há alíquota.
- Casos do teste: comprador inclui item de 1.000 unidades a 10,0000 (feliz); `quantidade = 0` (recusa `23514`); `preco_unitario` negativo (recusa `23514`); item sem `ncm_id` (recusa `23502`); assistente insere (recusa `42501`); o item herda o `tenant_id` da simulação; `DELETE` por comprador (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 26 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] A chave de `simulacao_id` tem `ON DELETE CASCADE`.
- [ ] As duas restrições de regra existem.
- [ ] O `COMMENT ON TABLE` separa entradas e resultados.
- [ ] As quatro políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select confdeltype from pg_constraint
 where conrelid = 'public.simulacao_item'::regclass and conname = 'fk_simulacao_item_simulacao_id';   -- c
```

**Não fazer**
- Não criar gatilho que some os itens na simulação: os totais vêm do motor.
- Não gravar resultado pela tela: só por `gravar_resultado_simulacao` (E185).

### E158 — Criar plano_importacao
- **Fase:** F10 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E061, E068, E112, E156, E157
- **Contrato:** tabela `plano_importacao` (`plano/contrato/dados_09_financeiro_custos.md`); grupo G20 (`plano/contrato/permissoes.md`); tela `/planejamento` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_plano_importacao.sql`, `supabase/rollbacks/<carimbo>_revert_plano_importacao.sql`, `supabase/tests/plano_importacao.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Colunas novas `prazo_total_dias` e `rfq_id`; a data limite sai da necessidade menos `prazo_total_dias`.

**O que fazer**
1. Crie a tabela com as 12 colunas do contrato, as padrão e as de cancelamento.
2. Chaves: `empresa_id` → `empresa`, `produto_id` → `produto`, `processo_id` → `processo_importacao`.
3. Restrições: `ck_plano_importacao_mes` (`mes BETWEEN 1 AND 12`); `ck_plano_importacao_ano` (`ano BETWEEN 2020 AND 2100`); `ck_plano_importacao_status` com a lista do contrato (`planejado`, `em_cotacao`, `pedido_feito`, `cancelado`; padrão `planejado`); `ck_plano_importacao_valores` (quantidade, `valor_usd_estimado` e `verba_brl` nulos ou não negativos); `ck_plano_importacao_item` (`produto_id IS NOT NULL OR nullif(btrim(descricao), '') IS NOT NULL`); `ck_plano_importacao_situacao` (`(status = 'cancelado') = (cancelado_em IS NOT NULL)`).
4. Crie a função de gatilho `plano_importacao_data_limite()` e o gatilho `trg_plano_importacao_data_limite` (`BEFORE INSERT OR UPDATE OF data_necessidade, produto_id`), com a regra de "Detalhes".
5. Índice do contrato `(empresa_id, ano, mes)` e os das chaves `produto_id` e `processo_id`.
6. Gatilhos padrão; RLS, `GRANT` e as quatro políticas do grupo G20; prova, reversão e teste.

**Detalhes que não podem faltar**
- O contrato marca `data_limite_pedido` como "gerada: necessidade − prazo total da rota", mas a tabela não tem rota nem prazo, e coluna gerada do Postgres só enxerga a própria linha. Por isso ela é coluna comum, mantida pelo gatilho. A tela não envia esse campo.
- Regra do gatilho: com `data_necessidade` e `produto_id` preenchidos, busque o `prazo_total_dias` da `simulacao_custo` mais recente (por `created_at`) com status `calculada`, `aprovada` ou `virou_processo` que tenha `simulacao_item` desse produto sem cancelamento. Achou: `data_limite_pedido := data_necessidade - prazo_total_dias`. Não achou, ou falta algum dos dois campos: `data_limite_pedido := NULL`.
- Com a data nula, a tela mostra "—" e manda calcular no planejador de prazos (`/ferramentas/prazos`).
- O alerta `DATA_LIMITE_PEDIDO` (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5) lê esta coluna na rotina da E191.
- Cancelar é gravar `status = 'cancelado'` e as três colunas no mesmo `UPDATE`.
- Casos do teste: comprador planeja 5.000 unidades de um produto para o mês 9 de 2027, com necessidade em 15/09/2027 e simulação calculada de 95 dias: `data_limite_pedido = 2027-06-12` (feliz); o mesmo produto sem simulação fica com a data nula; `mes = 13` (recusa `23514`); linha sem produto e sem descrição (recusa `23514`); `status = 'cancelado'` sem `cancelado_em` (recusa `23514`); assistente insere (recusa `42501`); leitor lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 12 colunas do contrato, as padrão e as de cancelamento.
- [ ] `data_limite_pedido` não é coluna gerada e é mantida pelo gatilho.
- [ ] O caso de 15/09/2027 menos 95 dias devolve 12/06/2027.
- [ ] As seis restrições existem.
- [ ] As quatro políticas existem e o teste passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select tgname from pg_trigger
 where tgrelid = 'public.plano_importacao'::regclass and not tgisinternal order by 1;
-- a_fill_tenant_id, trg_plano_importacao_data_limite, trg_plano_importacao_updated_at
```

**Não fazer**
- Não acrescentar coluna de rota ou de prazo: a lacuna está registrada no fim deste arquivo.
- Não criar a regra de alerta nem a rotina (E191 e E217).
- Não ligar o plano a pedido de cotação: o contrato não tem essa coluna.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E147 e E182: `pagamento_exterior` só tem `liberado_por` e `liberado_em`. Não há coluna para a primeira aprovação quando o valor passa da alçada. A E182 usa `status = 'a_liberar'` com `liberado_por` preenchido como "falta o segundo aprovador" e guarda o primeiro aprovador em `atividade`.
- E147: o pagamento a parceiro no exterior (`parceiro_id` sem `fornecedor_id`) não tem tabela de dado bancário: `dado_bancario_id` aponta só para `fornecedor_dado_bancario`. Para esse pagamento a trava de conta verificada não se aplica.
- E148: o contrato escreve a fórmula de `spread_pct` sem multiplicar por 100. A etapa grava percentual, como as outras colunas `_pct`.
- E148 e E150: o contrato não diz se `vet` é digitado ou calculado. As etapas calculam quando vem nulo.
- E151, E153 e E154: o grupo G19 dá escrita a financeiro e administrador em todas as tabelas, mas `exposicao_cambial`, `custo_rateio` e `fechamento_processo` são resultado de função. As etapas tiram a escrita do usuário (em `fechamento_processo`, sobra `licoes_md`).
- E156: o contrato não diz quem aprova a simulação nem trava a edição depois de aprovada. A etapa só exige o custo calculado para aprovar.
- E158: `plano_importacao.data_limite_pedido` é "gerada: necessidade − prazo total da rota", mas a tabela não tem rota nem prazo. A etapa usa o prazo da simulação mais recente do produto e deixa a data nula quando não há. Também não há coluna que ligue o item do plano ao pedido de cotação.
- Toda a fase: os blocos `### tabela:` não trazem `cancelado_em`, `cancelado_por` e `motivo_cancelamento`. A fase aplicou as três colunas às tabelas em que alguém cancela (9 das 12) e deixou de fora as três gravadas só por função.
