# F09 — Banco: aduana, licenças e fiscal

Objetivo da fase: criar no banco o que registra a nacionalização da carga e o dinheiro que passa pelo despachante ou pela trading. São 11 tabelas: licenças e anuências, a declaração de importação (DUIMP como padrão; DI só para declaração antiga) com adições e itens, exigências da fiscalização, notas fiscais, numerário, prestação de contas, despesas de parceiro, movimentos do limite do Radar e o parecer de classificação fiscal do produto. Antes desta fase precisam estar prontas a F01 (funções de autorização da E025), a F02 (`anexo`), a F03 (NCM, órgãos, exigências, categorias de custo), a F04 (`empresa`, com `validar_cnpj`, `parceiro` e `produto`), a F05 (`fornecedor_exterior`) e a F07 (`processo_importacao`, `processo_item` e `ocorrencia`). No fim, cada tabela tem RLS, as políticas do seu grupo (G18, G19 ou G06), gatilhos e teste pgTAP; a declaração confere quem é o importador de registro conforme a modalidade do processo. Não entram aqui: o verificador de conformidade que cria as licenças (E180), a janela de seis meses e o saldo do Radar (E185), as visões (E195), as chaves tardias (E167), a leitura da situação da DUIMP nas fontes (E249 e E254) e os eventos para o Finance (F18). Para conferir a fase inteira: `supabase db reset` sem erro, `npm run teste:banco` verde e a consulta abaixo devolvendo 11.

```sql
select count(*) from pg_tables
 where schemaname = 'public' and rowsecurity
   and tablename in ('licenca','declaracao_importacao','declaracao_adicao','declaracao_item','exigencia_fiscal',
     'nota_fiscal','numerario','prestacao_contas','despesa_parceiro','radar_movimento','classificacao_fiscal_parecer');
```

Contrato desta fase: `plano/contrato/dados_08_aduana_fiscal.md` (tabelas e domínios), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/permissoes.md` (grupos G18, G19 e G06), `plano/contrato/fks_tardias.md`, `plano/contrato/dados_11_visoes_e_funcoes.md`. Apoio: `pesquisa/09_tributos_reforma_e_apis_oficiais.md` (seções 3, 4.4, 4.5, 5 e 6), `pesquisa/01b_logcomex_api_referencia.md` (seções 2.3 e 2.15) e `plano/05_MANUAL_DA_IMPORTACAO.md` (seção 1.1 e etapas 8 a 14).

## Regras comuns da fase

Valem para toda etapa desta fase. Cada etapa manda aplicá-las e descreve só o que é próprio dela.

1. **Colunas.** Copie as colunas do contrato, na ordem, e some as colunas padrão de `plano/contrato/dados_00_convencoes.md`, seção 3 (`id`, `tenant_id`, `created_at`, `updated_at`, `created_by`, `updated_by`). `CK dom(x)` vira coluna `text` com `CHECK` de nome `ck_<tabela>_<coluna>`, com os valores do bloco `### dominio: x` do contrato.
2. **Cancelamento.** Em `plano/contrato/permissoes.md`, "cancela" quer dizer preencher `cancelado_em` com motivo. Toda tabela desta fase recebe no fim `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, mais a restrição `ck_<tabela>_cancelamento`: `cancelado_em IS NULL OR nullif(btrim(motivo_cancelamento), '') IS NOT NULL`. Nenhuma tabela recebe `GRANT DELETE` nem política de `DELETE`. Cancelar a linha no sistema (lançada por engano) é diferente de um status de negócio como `cancelada`, que continua sendo valor de domínio.
3. **Chaves estrangeiras.** `ON DELETE RESTRICT`, salvo onde a etapa mandar `CASCADE`. Coluna listada em `plano/contrato/fks_tardias.md` nasce `uuid` sem `REFERENCES`, com o comentário "chave estrangeira criada na E167". Chave de outro sistema (`finance_*`) é `uuid` sem chave estrangeira, com índice.
4. **Índices.** Os do contrato, com nome `idx_<tabela>_<colunas>`, `idx_<tabela>_tenant_id` em toda tabela com `tenant_id`, e um índice para cada coluna de chave estrangeira, inclusive tardia, que não seja a primeira coluna de outro índice ou de uma restrição única.
5. **Gatilhos.** Os dois padrão, como no modelo de migração da E017: `a_fill_tenant_id` (`BEFORE INSERT`, executa `fill_tenant_id_from_profile()`) e `trg_<tabela>_updated_at` (`BEFORE UPDATE`, executa `comex_marcar_atualizacao()`). Tabela filha recebe também `trg_fill_tenant_id_from_<tabela>` (`BEFORE INSERT`), que copia o `tenant_id` da mãe com a função indicada na etapa: `fill_tenant_id_from_processo()` (criada na E112), `fill_tenant_id_from_declaracao()` (E138), `fill_tenant_id_from_adicao()` (E139), `fill_tenant_id_from_empresa()` (E062) ou `fill_tenant_id_from_produto()` (E069). Toda função de gatilho criada nesta fase tem `SET search_path = public, pg_temp` e recebe `REVOKE ALL ON FUNCTION ... FROM PUBLIC, anon, authenticated`; as `fill_tenant_id_from_*` são `SECURITY DEFINER`.
6. **Permissões.** `ENABLE ROW LEVEL SECURITY`. Comece com `REVOKE ALL ON TABLE public.<tabela> FROM PUBLIC, anon, authenticated`: os privilégios padrão do projeto podem conceder tudo a tabela nova. Depois, `GRANT SELECT, INSERT, UPDATE` para `authenticated` e `GRANT ALL` para `service_role`; nada para `anon`. Quatro políticas: `tenant_isolation_<tabela>` (`AS RESTRICTIVE FOR ALL TO authenticated`, `USING` e `WITH CHECK` com `tenant_in_my_group(tenant_id)`), `<tabela>_leitura`, `<tabela>_insercao` e `<tabela>_alteracao` (esta com `USING` e `WITH CHECK` nos papéis que alteram). Use as funções da E025 dentro de `(select ...)`; o jeito de escrever vem da seção "Como virar política" de `docs/banco/matriz_de_permissoes.md`.
   - **G18** (aduana): leitura para todos da empresa, com `comex_papel_em(ARRAY['admin','diretor','coordinator','buyer','finance','assistente','viewer']::app_role[])`; inserção e alteração com `comex_papel_em(ARRAY['buyer','coordinator','finance','admin']::app_role[])`; cancelar com `comex_papel_em(ARRAY['coordinator','admin']::app_role[])`.
   - **G19** (`numerario`, `prestacao_contas`, `despesa_parceiro`): leitura com `comex_ve_financeiro()`; inserção e alteração com `comex_edita_financeiro()`; cancelar com `comex_edita_financeiro()`. Leitor e assistente não leem.
   - O `WITH CHECK` da política de alteração termina com `AND (cancelado_em IS NULL OR <quem cancela no grupo>)`.
7. **Erros de gatilho.** Siga `docs/banco/padrao_de_migracao.md` (E017): falta de permissão levanta `ERRCODE '42501'`; dado inválido, `'22023'`; regra de negócio, o próximo código `CX` livre da tabela "Códigos de erro" daquele documento, registrado lá (código, função e mensagem) na mesma PR. A etapa diz qual dos três usar. Mensagem sempre em português.
8. **Teste pgTAP.** Dentro de `BEGIN ... ROLLBACK`, crie as linhas de apoio do próprio teste com os auxiliares de `supabase/tests/00000_auxiliares.sql`: `testes.criar_empresa`, `testes.criar_usuario(p_email, p_papel, p_tenant_id)`, `testes.entrar_como`, `testes.entrar_como_servico` e `testes.sair`. Não dependa das sementes. Todo teste cobre estrutura, RLS ligada, número de políticas, um caso feliz, os casos de recusa da etapa e "usuário de outro grupo lê zero linhas". Na recusa por RLS: `INSERT` levanta `42501`; `UPDATE` de quem não tem papel para alterar não levanta erro e não muda a linha; `UPDATE` de quem tem papel para alterar mas não para cancelar (preenchendo `cancelado_em`) levanta `42501`.
9. **Fecho.** `<carimbo>` é `AAAAMMDDHHMMSS`, maior que o da última migração. Parta de `docs/banco/modelos/migracao.sql`, `reversao.sql` e `teste.test.sql` (E017). Termine com `supabase db reset`, `npm run gerar:tipos` (commite `src/integrations/supabase/types.ts`) e `npm run teste:banco`. O executor só aplica migração no banco local; para produção vale a regra de `docs/banco/padrao_de_migracao.md`.
10. **Valores de tributo (G18).** Em `permissoes.md`, os valores de tributo são só para comprador, coordenador, financeiro, diretor e administrador. O Postgres não tem permissão de coluna por papel de aplicação e o contrato não traz visão que mascare estas tabelas: a aba Aduana lê as tabelas direto. Nesta fase, a tabela entrega a linha a todos da empresa. A etapa lista as colunas de valor; copie a lista para o `COMMENT ON TABLE`, na frase "Colunas de valor: ...". Não use `REVOKE` por coluna. O ponto está em "Lacunas percebidas no contrato", no fim deste arquivo; anote em `PROGRESSO.md`, em "Decisões pendentes do dono", na E138.
11. **CNPJ.** Coluna de CNPJ guarda 14 posições, sem pontuação, aceitando letra (CNPJ alfanumérico). O gatilho de normalização da etapa aplica `upper(regexp_replace(valor, '[^0-9A-Za-z]', '', 'g'))` e a restrição chama `validar_cnpj` (E061; confira a assinatura na migração da E061).

### E137 — Criar licenca
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E056, E063, E112, E119
- **Contrato:** tabela `licenca` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G18 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_licenca.sql`, `supabase/rollbacks/<carimbo>_revert_licenca.sql`, `supabase/tests/licenca.test.sql`

**O que fazer**
1. Abra `### tabela: licenca` no contrato e as "Regras comuns da fase", no topo deste arquivo.
2. Crie a tabela com as 16 colunas do contrato, na ordem, as padrão e as de cancelamento.
3. Crie as 6 chaves estrangeiras: `processo_id`, `processo_item_id`, `ncm_exigencia_id`, `orgao_id` (`orgao_anuente`), `responsavel_parceiro_id` (`parceiro`) e `anexo_id`.
4. Restrições de domínio: `tipo` (5 valores de `tipo_licenca`) e `status` (9 valores de `status_licenca`, padrão `a_solicitar`).
5. Restrições de regra: `ck_licenca_deferimento` com `status <> 'deferida' OR deferida_em IS NOT NULL`; `ck_licenca_solicitacao` com `status NOT IN ('solicitada','em_analise','em_exigencia') OR solicitada_em IS NOT NULL`; `ck_licenca_validade` com `valida_ate >= deferida_em` quando as duas existem; `ck_licenca_numero_lpco` com `tipo <> 'lpco' OR numero IS NULL OR numero ~ '^I[0-9]{10}$'`; `ck_licenca_custo` com `custo_brl >= 0` quando preenchido.
6. Índices do contrato: `(processo_id)`, `(status)` e `(valida_ate)`; mais um por chave estrangeira restante.
7. Gatilhos padrão e `trg_fill_tenant_id_from_licenca`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G18, prova, reversão e teste.

**Detalhes que não podem faltar**
- As linhas nascem por `verificar_conformidade_processo` (E180), a partir de `ncm_exigencia`: ninguém precisa lembrar. Pessoa também pode incluir.
- LPCO substitui a licença de importação. O número do LPCO tem 11 caracteres: `I`, dois dígitos do ano e oito de sequência (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 3.3). O tipo `li` fica para licença antiga.
- `bloqueia_embarque = true` com `status` diferente de `deferida` trava a saída da etapa `embarque`: a trava é de `validar_saida_etapa` (E171). O manual lista embarcar sem licença como risco com multa (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapas 3, 7 e 10).
- `valida_para_embarque_ate` é a data até a qual a licença precisa existir antes do embarque; `valida_ate` é a validade, usada pelo alerta `LICENCA_VENCENDO` (30, 15 e 7 dias).
- As 18 situações de LPCO do Portal Único (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.4) são traduzidas para os 9 valores do domínio pelo conector da E249, não aqui.
- Exigência feita pelo órgão sobre a licença fica nesta tabela: `status = 'em_exigencia'` e o texto em `exigencia_md`. A tabela `exigencia_fiscal` (E140) é só da declaração.
- `custo_brl` não é valor de tributo: não entra na regra comum 10.
- Casos do teste: comprador inclui LPCO `a_solicitar` (feliz); `status = 'deferida'` sem `deferida_em` (recusa `23514`); `tipo = 'lpco'` com `numero = '123'` (recusa); `numero = 'I2700000123'` (aceita); `status` fora do domínio (recusa); financeiro altera (aceita); assistente insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] A tabela tem as 16 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 6 chaves estrangeiras do contrato, mais a de `tenant_id`.
- [ ] Os 3 índices do contrato existem.
- [ ] Licença deferida sem data e LPCO com número fora do formato são recusados.
- [ ] As quatro políticas existem; financeiro grava e assistente não.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.licenca'::regclass and contype = 'f';   -- 7 (6 do contrato + tenant_id)
```

**Não fazer**
- Não criar `verificar_conformidade_processo`: é a E180.
- Não consultar o Portal Único nem traduzir situação de LPCO: é a E249.
- Não criar a trava de embarque: é a E171.

### E138 — Criar declaracao_importacao
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E045, E061, E063, E112
- **Contrato:** tabela `declaracao_importacao` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G18 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_declaracao_importacao.sql`, `supabase/rollbacks/<carimbo>_revert_declaracao_importacao.sql`, `supabase/tests/declaracao_importacao.test.sql`, `docs/banco/padrao_de_migracao.md`, `PROGRESSO.md`

**Correções das simulações (valem sobre o texto abaixo)**
- Não há máscara de valor por papel (decisão D-13).

**O que fazer**
1. Abra `### tabela: declaracao_importacao` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 43 colunas do contrato, as padrão e as de cancelamento. Em `tipo`, use `DEFAULT 'duimp'` (decisão DEC-05; o contrato não traz padrão: relate na PR).
3. Crie as 5 chaves estrangeiras: `processo_id`, `despachante_id` (`parceiro`), `recinto_id` (`local_logistico`), `xml_anexo_id` e `extrato_anexo_id`.
4. Restrições de domínio: `tipo` (4 valores de `tipo_declaracao`), `canal` (4 de `canal_parametrizacao`), `status` (10 de `status_declaracao`, padrão `em_elaboracao`) e `icms_forma` (`recolhido`, `diferido`, `exonerado`, `credito_presumido`).
5. Restrições de regra: `uq_declaracao_importacao_numero`; `ck_declaracao_importacao_numero_duimp` com `tipo <> 'duimp' OR numero IS NULL OR numero ~ '^[0-9]{2}BR[0-9]{11}$'`; `ck_declaracao_importacao_registro` com `status NOT IN ('registrada','em_conferencia','em_exigencia','desembaracada','entregue','retificada') OR (numero IS NOT NULL AND data_registro IS NOT NULL)`; `ck_declaracao_importacao_desembaraco` com `status NOT IN ('desembaracada','entregue') OR data_desembaraco IS NOT NULL`; `ck_declaracao_importacao_canal_registro` com `canal IS NULL OR data_registro IS NOT NULL`; `ck_declaracao_importacao_cnpj` com `validar_cnpj` nos três CNPJs (os dois opcionais só quando preenchidos); `ck_declaracao_importacao_valores` com todos os valores, `versao` e `retificacoes` não negativos; `jsonb_typeof(taxas_cambio) = 'object'`.
6. Crie a função `declaracao_importacao_preparar()` e o gatilho `trg_declaracao_importacao_prepara` (`BEFORE INSERT OR UPDATE`): normaliza `numero` e os três CNPJs (regra comum 11) e confere as partes pela modalidade do processo, como em "Detalhes".
7. Crie a função `declaracao_importacao_copiar_para_processo()` (`SECURITY DEFINER`, `SET search_path = public, pg_temp`) e o gatilho `trg_declaracao_importacao_resumo` (`AFTER INSERT OR UPDATE OF numero, canal, cancelado_em`): grava em `processo_importacao.numero_declaracao` e `processo_importacao.canal` os valores da declaração não cancelada mais recente do processo; sem nenhuma, grava nulo.
8. Crie a função de gatilho `fill_tenant_id_from_declaracao()`, igual à da E112, lendo `declaracao_importacao` pelo `NEW.declaracao_id`. A E139 e a E140 usam.
9. Índices do contrato: `(processo_id)`, `(data_registro)` e `(canal)`; mais um por chave estrangeira restante.
10. Gatilhos padrão, `trg_fill_tenant_id_from_declaracao_importacao` com `fill_tenant_id_from_processo()`, RLS, `GRANT`, políticas do grupo G18, prova, reversão e teste. Anote em `PROGRESSO.md` a pendência da regra comum 10.

**Detalhes que não podem faltar**
- **DUIMP é o padrão.** O registro de DI e de DSI foi desligado em 11/12/2026 (cabeçalho do contrato; `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 3.1). Os tipos `di` e `dsi` ficam só para guardar declaração antiga. Não crie restrição com essa data.
- **Número da DUIMP.** 15 caracteres: dois dígitos do ano, `BR`, dez de sequência e um dígito (`pesquisa/09`, seção 4.5). Guarde sem hífen: `27BR0000000123-4` vira `27BR00000001234`.
- **Importador de registro por modalidade** (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1; `pesquisa/09`, seção 6). O gatilho lê `processo_importacao.modalidade` e o `cnpj` de `empresa` pelo `empresa_id` do processo, e levanta erro de regra de negócio (código `CX` novo, regra comum 7) quando:
  - `direta`: `importador_cnpj` é diferente do CNPJ da empresa, ou `adquirente_cnpj` ou `encomendante_cnpj` vem preenchido;
  - `conta_e_ordem`: `adquirente_cnpj` é diferente do CNPJ da empresa, `encomendante_cnpj` vem preenchido, ou `importador_cnpj` é igual ao da empresa (quem registra é a trading);
  - `encomenda`: `encomendante_cnpj` é diferente do CNPJ da empresa, `adquirente_cnpj` vem preenchido, ou `importador_cnpj` é igual ao da empresa.
  Compare os CNPJs já normalizados dos dois lados (regra comum 11). Mensagem: "Importador, adquirente e encomendante não batem com a modalidade do processo."
- **Dois cancelamentos.** `status = 'cancelada'` é a declaração cancelada na Receita. `cancelado_em` é a linha lançada por engano no sistema.
- **De onde vêm situação e canal.** De pessoa, do conector do Portal Único (E249: situações e `canalConsolidado` em `pesquisa/09`, seção 4.5) ou do rastreio da Logcomex (E254: status 51 a 64 em `pesquisa/01b_logcomex_api_referencia.md`, seção 2.15). A tradução para o domínio é dessas etapas; aqui só `consultada_fonte_em` registra a última leitura.
- **Totais.** São os tributos efetivamente recolhidos. `total_cbs`, `total_ibs` e `total_is` ficam nulos nas declarações registradas antes de 01/03/2027. `total_ibs` soma a parte estadual e a municipal.
- **Colunas de valor** (regra comum 10): `valor_mercadoria_local_embarque_brl`, `frete_brl`, `seguro_brl`, `valor_aduaneiro_brl`, `total_ii`, `total_ipi`, `total_pis`, `total_cofins`, `total_antidumping`, `total_cbs`, `total_ibs`, `total_is`, `taxa_siscomex`, `afrmm`, `base_icms`, `total_icms`, `icms_diferido`, `multas` e `juros`.
- **Casos do teste:** processo direto com `importador_cnpj` da empresa (feliz, `tipo = 'duimp'` por padrão); processo direto com `adquirente_cnpj` (recusa com o código `CX` da etapa); conta e ordem sem `adquirente_cnpj` (mesma recusa); conta e ordem com `importador_cnpj` igual ao da empresa (mesma recusa); encomenda com trading e `encomendante_cnpj` da empresa (aceita); número com hífen é gravado sem hífen; DUIMP com `numero = '123'` (recusa `23514`); `status = 'registrada'` sem número (recusa); `canal` sem `data_registro` (recusa); número repetido (recusa `23505`); depois do `INSERT`, `processo_importacao.numero_declaracao` e `canal` têm os valores da declaração; financeiro insere (aceita); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 43 colunas do contrato na ordem, as padrão e as de cancelamento, e `tipo` nasce `duimp`.
- [ ] Existem as 5 chaves estrangeiras do contrato, mais a de `tenant_id`, e os 3 índices do contrato.
- [ ] As três modalidades aceitam só a combinação certa de importador, adquirente e encomendante, e o código `CX` da recusa está registrado em `docs/banco/padrao_de_migracao.md`.
- [ ] Número e CNPJs são gravados normalizados.
- [ ] O número e o canal aparecem em `processo_importacao` depois de gravados na declaração.
- [ ] `fill_tenant_id_from_declaracao()` existe e não é executável por `anon`.
- [ ] O `COMMENT ON TABLE` lista as colunas de valor e `PROGRESSO.md` tem a pendência anotada.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select column_default from information_schema.columns
 where table_name = 'declaracao_importacao' and column_name = 'tipo';   -- 'duimp'::text
select tgname from pg_trigger
 where tgrelid = 'public.declaracao_importacao'::regclass and not tgisinternal order by 1;
-- a_fill_tenant_id, trg_declaracao_importacao_prepara, trg_declaracao_importacao_resumo,
-- trg_declaracao_importacao_updated_at, trg_fill_tenant_id_from_declaracao_importacao
```

**Não fazer**
- Não transmitir nem consultar declaração: o sistema guarda e confere. A leitura nas fontes é da E249 e da E254.
- Não criar adições e itens (E139) nem o movimento do Radar (E145).
- Não copiar datas para `processo_importacao`: `data_registro_declaracao` e `data_desembaraco` são gravadas por `registrar_marco` (E173).
- Não publicar `importacao.desembaracada`: o gatilho de publicação é da E286.

### E139 — Criar declaracao_adicao e declaracao_item
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041, E044, E050, E071, E119, E137, E138
- **Contrato:** tabelas `declaracao_adicao` e `declaracao_item` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G18 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_declaracao_adicao_item.sql`, `supabase/rollbacks/<carimbo>_revert_declaracao_adicao_item.sql`, `supabase/tests/declaracao_adicao.test.sql`, `supabase/tests/declaracao_item.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Não há máscara de valor por papel (decisão D-13).

**O que fazer**
1. Abra as duas tabelas no contrato e as "Regras comuns da fase". As duas vão na mesma migração, `declaracao_adicao` primeiro.
2. Crie `declaracao_adicao` com as 25 colunas do contrato, as padrão e as de cancelamento. Chaves: `declaracao_id` com `ON DELETE CASCADE`; `ncm_id`, `fornecedor_id` e `fabricante_fornecedor_id` (`fornecedor_exterior`), `pais_origem_id` e `licenca_id` com `RESTRICT`.
3. Restrições de `declaracao_adicao`: `uq_declaracao_adicao_declaracao_numero` em `(declaracao_id, numero)`; `numero > 0`; `ck_declaracao_adicao_valores` com todas as alíquotas, valores, `quantidade_estatistica` e `peso_liquido_kg` não negativos.
4. Crie a função de gatilho `fill_tenant_id_from_adicao()`, igual à da E112, lendo `declaracao_adicao` pelo `NEW.adicao_id`.
5. Crie `declaracao_item` com as 9 colunas do contrato, as padrão e as de cancelamento. Chaves: `adicao_id` com `ON DELETE CASCADE`; `processo_item_id` e `unidade_id` com `RESTRICT`.
6. Restrições de `declaracao_item`: `uq_declaracao_item_adicao_sequencia` em `(adicao_id, sequencia)`; `sequencia > 0`; `quantidade > 0`; `valor_unitario` e `valor_total_moeda` não negativos.
7. Índices: em `declaracao_adicao`, `(ncm_id)`, `(fornecedor_id)`, `(fabricante_fornecedor_id)`, `(pais_origem_id)` e `(licenca_id)`; em `declaracao_item`, `(processo_item_id)` e `(unidade_id)`.
8. Gatilhos padrão nas duas; `trg_fill_tenant_id_from_declaracao_adicao` com `fill_tenant_id_from_declaracao()` (E138); `trg_fill_tenant_id_from_declaracao_item` com `fill_tenant_id_from_adicao()`.
9. RLS, `GRANT`, políticas do grupo G18 nas duas tabelas, prova, reversão e os dois testes.

**Detalhes que não podem faltar**
- Na DI, a adição é o agrupamento por NCM e regime. Na DUIMP a declaração é por item, e o sistema da Receita agrupa os itens em adições para cobrar a Taxa Siscomex: juntam-se itens com a mesma NCM e o mesmo exportador, fabricante, ex-tarifário, aplicação, método de valoração, incoterm, cobertura cambial e fundamento legal (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 1.4). O número de adições muda a taxa.
- `regime_ii` é texto livre: recolhimento integral, ex-tarifário, redução ou suspensão. `incoterm_codigo` é o código como veio na declaração, sem chave estrangeira.
- `licenca_id` liga a adição ao LPCO que a ampara.
- `codigo_catalogo` do item é o código do produto no Catálogo do Portal Único (`pesquisa/09`, seção 3.2), o mesmo de `produto_catalogo_pu.codigo_catalogo`.
- `processo_item_id` liga o item declarado ao item do processo, para a conferência entre declaração, invoice e rateio. `valor_cbs` e `valor_ibs` ficam nulos nas declarações anteriores a 01/03/2027.
- A soma das adições não é conferida por restrição contra os totais da declaração: a diferença é informação para a tela `ComparativoTributos`.
- Colunas de valor (regra comum 10): em `declaracao_adicao`, `valor_aduaneiro_brl`, as cinco alíquotas (`aliq_ii`, `aliq_ipi`, `aliq_pis`, `aliq_cofins`, `aliq_icms`) e os oito valores (`valor_ii`, `valor_ipi`, `valor_pis`, `valor_cofins`, `valor_antidumping`, `valor_icms`, `valor_cbs`, `valor_ibs`); em `declaracao_item`, `valor_unitario` e `valor_total_moeda`.
- Casos do teste: financeiro inclui adição 1 e item 1 (feliz); adição com o mesmo `numero` na declaração (recusa `23505`); item com a mesma `sequencia` na adição (recusa `23505`); `aliq_ii` negativa (recusa `23514`); `quantidade = 0` no item (recusa); assistente insere (recusa `42501`); a adição herda o `tenant_id` da declaração e o item, o da adição.

**Pronto quando**
- [ ] `declaracao_adicao` tem as 25 colunas do contrato e `declaracao_item` as 9, na ordem, com as padrão e as de cancelamento.
- [ ] As duas restrições únicas do contrato existem.
- [ ] `declaracao_id` e `adicao_id` têm `ON DELETE CASCADE`.
- [ ] `fill_tenant_id_from_adicao()` existe e os dois níveis herdam a empresa.
- [ ] As duas tabelas têm quatro políticas cada.
- [ ] Os comentários das duas tabelas listam as colunas de valor.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select conrelid::regclass, conname from pg_constraint
 where contype = 'u' and conrelid in ('public.declaracao_adicao'::regclass, 'public.declaracao_item'::regclass)
 order by 1;
-- uq_declaracao_adicao_declaracao_numero e uq_declaracao_item_adicao_sequencia
```

**Não fazer**
- Não importar XML nem extrato da declaração: é da aba Aduana (E365) e das fontes (E249).
- Não recalcular os totais da declaração por gatilho.
- Não calcular a Taxa Siscomex: é do motor de custo.

### E140 — Criar exigencia_fiscal
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E123, E138
- **Contrato:** tabela `exigencia_fiscal` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G18 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_exigencia_fiscal.sql`, `supabase/rollbacks/<carimbo>_revert_exigencia_fiscal.sql`, `supabase/tests/exigencia_fiscal.test.sql`

**O que fazer**
1. Abra `### tabela: exigencia_fiscal` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 10 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `declaracao_id` para `declaracao_importacao`; `ocorrencia_id` para `ocorrencia`.
4. Restrições: `ck_exigencia_fiscal_tipo` com os 8 valores do contrato (`documento`, `classificacao`, `valoracao`, `origem`, `licenca`, `conferencia_fisica`, `laudo`, `outro`); `ck_exigencia_fiscal_status` (5 valores de `status_exigencia`, padrão `aberta`); `ck_exigencia_fiscal_atendida` com `status <> 'atendida' OR (atendida_em IS NOT NULL AND resposta_md IS NOT NULL)`; `ck_exigencia_fiscal_multa` com `status <> 'convertida_em_multa' OR multa_brl IS NOT NULL`; `ck_exigencia_fiscal_datas` com `atendida_em IS NULL OR atendida_em >= aberta_em`; `multa_brl >= 0` quando preenchida.
5. Índices do contrato: `(declaracao_id)` e `(status, prazo)`; mais `(ocorrencia_id)`.
6. Gatilhos padrão e `trg_fill_tenant_id_from_exigencia_fiscal`, com `fill_tenant_id_from_declaracao()` (E138).
7. RLS, `GRANT`, políticas do grupo G18, prova, reversão e teste.

**Detalhes que não podem faltar**
- Exigência é o que a fiscalização pede durante o despacho, em canal amarelo, vermelho ou cinza: documento, revisão de classificação, de valor ou de origem, licença, conferência física ou laudo.
- `prazo` alimenta o alerta `EXIGENCIA_VENCENDO`, crítico, dois dias antes (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5). O manual trava a saída da etapa `despacho` com exigência sem resposta (etapa 10); a trava é da E171.
- Atender exige a resposta e a data. `prorrogada` é exigência com prazo novo: atualize `prazo` no mesmo `UPDATE`.
- `convertida_em_multa` exige o valor em `multa_brl`. O manual cita multa de 1% do valor aduaneiro por classificação errada e de 30% por licença faltando (etapa 10); o valor de cada caso é digitado, não calculado.
- `ocorrencia_id` liga a exigência à ocorrência do tipo `exigencia_fiscal`. Abrir a ocorrência é ato da tela ou de regra de alerta, não de gatilho.
- Exigência de órgão anuente sobre LPCO não entra aqui: fica em `licenca` (E137). O status `em_exigencia` de `declaracao_importacao` não é trocado por gatilho desta tabela.
- Coluna de valor (regra comum 10): `multa_brl`.
- Casos do teste: comprador lança exigência de `documento` com prazo (feliz); `status = 'atendida'` sem `resposta_md` (recusa `23514`); `atendida_em` anterior a `aberta_em` (recusa); `convertida_em_multa` sem valor (recusa); `tipo` fora da lista (recusa); assistente insere (recusa `42501`); a linha herda o `tenant_id` da declaração.

**Pronto quando**
- [ ] A tabela tem as 10 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Os 2 índices do contrato existem.
- [ ] Atender sem resposta e converter em multa sem valor são recusados.
- [ ] A exigência herda o `tenant_id` da declaração.
- [ ] As quatro políticas existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select indexname from pg_indexes where tablename = 'exigencia_fiscal' order by 1;
-- inclui idx_exigencia_fiscal_declaracao_id e idx_exigencia_fiscal_status_prazo
```

**Não fazer**
- Não abrir ocorrência nem alerta por gatilho: regras de alerta são da E191.
- Não mudar o status da declaração.
- Não ler exigência de fonte externa: é da E249 e da E254.

### E141 — Criar nota_fiscal
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E061, E112
- **Contrato:** tabela `nota_fiscal` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G18 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_nota_fiscal.sql`, `supabase/rollbacks/<carimbo>_revert_nota_fiscal.sql`, `supabase/tests/nota_fiscal.test.sql`

**O que fazer**
1. Abra `### tabela: nota_fiscal` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 19 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id`, `xml_anexo_id` e `pdf_anexo_id` (`anexo`). `finance_documento_id` é chave de outro sistema: `uuid` sem chave estrangeira, com índice.
4. Crie a função `nota_fiscal_normalizar()` e o gatilho `trg_nota_fiscal_normaliza` (`BEFORE INSERT OR UPDATE`): normaliza `emitente_cnpj` e `destinatario_cnpj` (regra comum 11) e tira espaços e pontuação de `chave_acesso`.
5. Restrições: `ck_nota_fiscal_tipo` (8 valores de `tipo_nota_fiscal`); `uq_nota_fiscal_chave_acesso`; `ck_nota_fiscal_cnpj` com `validar_cnpj(emitente_cnpj)` e, quando preenchido, `validar_cnpj(destinatario_cnpj)`; `ck_nota_fiscal_valores` com `valor_total >= 0` e os demais valores não negativos quando preenchidos; `ck_nota_fiscal_numero` com `btrim(numero) <> ''`.
6. Índices: o do contrato, `(processo_id, tipo)`, mais `(emitente_cnpj, numero)`, `(xml_anexo_id)`, `(pdf_anexo_id)` e `(finance_documento_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_nota_fiscal`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G18, prova, reversão e teste.

**Detalhes que não podem faltar**
- O sistema não emite nota: guarda os dados e os arquivos e confere o que foi emitido.
- Que nota esperar por modalidade (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1; `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 6): na importação direta, a nota de entrada da própria empresa (`entrada_importacao`); em conta e ordem, a nota de saída da trading com mercadoria, frete, seguro e tributos (`trading_remessa`) e a nota de serviço (`trading_servico`); em encomenda, a nota de venda da trading (`trading_venda`). `cte` é o conhecimento do transporte interno; `nota_servico`, a de prestadores; `complementar` e `filhote`, as notas ligadas à de entrada. Não é restrição: é o que a tela cobra.
- `conferida = true` quer dizer que a nota bate com a declaração e com o rateio. O manual trava a saída da etapa `liberacao` sem a nota de entrada conferida ou a nota da trading recebida (etapa 11); a trava é da E171. As diferenças ficam em `divergencias_md`.
- `chave_acesso` é única quando preenchida. A pesquisa não traz o formato da chave: não valide tamanho nem dígito.
- XML e PDF ficam em `anexo`.
- O tipo `nf.autorizada` do kit de eventos é da nota de venda do Finance. Não use nem publique evento aqui.
- Colunas de valor (regra comum 10): `valor_produtos`, `valor_total`, `valor_icms` e `valor_ipi`.
- Casos do teste: financeiro lança nota de entrada (feliz); `emitente_cnpj` com pontuação é gravado sem pontuação; CNPJ com dígito errado (recusa `23514`); mesma `chave_acesso` duas vezes (recusa `23505`); `tipo` fora do domínio (recusa); `valor_total` negativo (recusa); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 19 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `chave_acesso` é única e `finance_documento_id` não tem chave estrangeira.
- [ ] Os CNPJs são gravados normalizados e validados.
- [ ] O índice `(processo_id, tipo)` existe.
- [ ] As quatro políticas existem e o `COMMENT ON TABLE` lista as colunas de valor.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.nota_fiscal'::regclass and contype = 'f';   -- 4 (3 do contrato + tenant_id)
```

**Não fazer**
- Não emitir, transmitir nem consultar nota em serviço externo.
- Não conferir a nota contra a declaração por gatilho.
- Não ligar ao Finance: a integração é da E290.

### E142 — Criar numerario
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E063, E112
- **Contrato:** tabela `numerario` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_numerario.sql`, `supabase/rollbacks/<carimbo>_revert_numerario.sql`, `supabase/tests/numerario.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Aprovar, recusar, pagar e conferir são funções da E183; a tabela recusa troca de `status` por `UPDATE` direto.

**O que fazer**
1. Abra `### tabela: numerario` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 17 colunas do contrato, as padrão e as de cancelamento.
3. Declare `diferenca_pct numeric(6,2) GENERATED ALWAYS AS (CASE WHEN valor_estimado_sistema > 0 THEN least(greatest(round((valor_solicitado - valor_estimado_sistema) / valor_estimado_sistema * 100, 2), -9999.99), 9999.99) END) STORED`.
4. Chaves estrangeiras: `processo_id`, `parceiro_id` e `comprovante_anexo_id` (`anexo`). `finance_conta_pagar_id` é chave de outro sistema: sem chave estrangeira, com índice.
5. Restrições: `ck_numerario_codigo` com `codigo ~ '^NUM-[0-9]{4}-[0-9]{4,}$'`; `ck_numerario_status` (7 valores de `status_numerario`, padrão `solicitado`); `ck_numerario_previsao` com `jsonb_typeof(previsao_itens) = 'array'`; `ck_numerario_valores` com `valor_solicitado > 0` e `valor_estimado_sistema` e `valor_pago` não negativos; `ck_numerario_aprovacao` com `status NOT IN ('aprovado','pago','prestado_contas','encerrado') OR (aprovado_por IS NOT NULL AND aprovado_em IS NOT NULL)`; `ck_numerario_pagamento` com `status NOT IN ('pago','prestado_contas','encerrado') OR (pago_em IS NOT NULL AND valor_pago IS NOT NULL)`.
6. Índices do contrato: `(processo_id)` e `(status, vencimento)`; mais `(parceiro_id)`, `(comprovante_anexo_id)` e `(finance_conta_pagar_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_numerario`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT`, políticas do grupo G19, prova, reversão e teste.

**Detalhes que não podem faltar**
- Numerário é o adiantamento que o despachante ou a trading pede para pagar tributos e despesas. Em conta e ordem e em encomenda ele é o fluxo financeiro principal (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 3).
- `previsao_itens` é a lista `[{categoria, valor}]` que o parceiro mandou; `categoria` usa o código de `custo_categoria`.
- `valor_estimado_sistema` é o que a simulação previa. `diferenca_pct` positiva quer dizer que o parceiro pediu mais que o previsto; o alerta `NUMERARIO_ACIMA_DO_PREVISTO` dispara acima de 10% (manual, seção 5). Sem estimativa, fica nula.
- O sistema não paga. `pago_em` e `valor_pago` registram o que o Finance pagou; `finance_conta_pagar_id` guarda a conta a pagar de lá.
- Políticas G19: leitura com `comex_ve_financeiro()`; gravação e cancelamento com `comex_edita_financeiro()`. Comprador e coordenador leem e não gravam; leitor e assistente não leem.
- O manual trava a saída da etapa `transito` sem numerário estimado e aprovado (etapa 8); a trava é da E171.
- `codigo` não tem padrão até a E168 ligar `gerar_codigo('NUM')`. No teste, informe o código.
- Casos do teste: financeiro lança numerário de 11.500 com estimativa de 10.000 e lê `diferenca_pct = 15.00` (feliz); sem estimativa, `diferenca_pct` nula; estimativa 0, nula; `status = 'aprovado'` sem aprovador (recusa `23514`); `status = 'pago'` sem `pago_em` (recusa); `previsao_itens = '{}'` (recusa); comprador lê e não insere (recusa `42501`); leitor e assistente leem zero linhas.

**Pronto quando**
- [ ] A tabela tem as 17 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `diferenca_pct` é coluna gerada e dá os três resultados do teste.
- [ ] Os 2 índices do contrato existem.
- [ ] Aprovar sem aprovador e pagar sem data são recusados.
- [ ] Leitor e assistente não leem; comprador lê e não grava; financeiro grava.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select policyname, cmd from pg_policies where tablename = 'numerario' order by 1;
-- numerario_alteracao (UPDATE), numerario_insercao (INSERT), numerario_leitura (SELECT), tenant_isolation_numerario (ALL)
```

**Não fazer**
- Não publicar `numerario.aprovado` nem criar conta a pagar: o gatilho de publicação é da E286 e a integração com o Finance, da E290.
- Não criar lançamento de custo a partir do numerário.
- Não criar a prestação de contas: é a E143.

### E143 — Criar prestacao_contas
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E112, E142
- **Contrato:** tabela `prestacao_contas` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_prestacao_contas.sql`, `supabase/rollbacks/<carimbo>_revert_prestacao_contas.sql`, `supabase/tests/prestacao_contas.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Aprovar, recusar, pagar e conferir são funções da E183; a tabela recusa troca de `status` por `UPDATE` direto.

**O que fazer**
1. Abra `### tabela: prestacao_contas` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 12 colunas do contrato, as padrão e as de cancelamento.
3. Declare `saldo numeric(18,2) GENERATED ALWAYS AS (total_adiantado - total_despesas) STORED`.
4. Chaves estrangeiras: `numerario_id`, `processo_id` e `anexo_id`.
5. Restrições: `ck_prestacao_contas_status` com os 5 valores do contrato (`recebida`, `em_conferencia`, `aprovada`, `contestada`, `encerrada`; padrão `recebida`); `ck_prestacao_contas_totais` com `total_despesas >= 0 AND total_adiantado >= 0`; `ck_prestacao_contas_conferencia` com `status NOT IN ('aprovada','encerrada') OR (conferida_por IS NOT NULL AND conferida_em IS NOT NULL)`; `ck_prestacao_contas_contestacao` com `status <> 'contestada' OR contestacao_md IS NOT NULL`; `ck_prestacao_contas_liquidacao` com `status <> 'encerrada' OR total_adiantado = total_despesas OR saldo_liquidado_em IS NOT NULL`.
6. Crie a função `prestacao_contas_conferir_processo()` e o gatilho `trg_prestacao_contas_processo` (`BEFORE INSERT OR UPDATE OF numerario_id, processo_id`): se `processo_id` é diferente do `processo_id` do numerário, levanta `22023` com "A prestação de contas é do mesmo processo do numerário."
7. Índices: `(numerario_id)`, `(processo_id)`, `(anexo_id)` e `(status)`.
8. Gatilhos padrão, `trg_fill_tenant_id_from_prestacao_contas` com `fill_tenant_id_from_processo()`, RLS, `GRANT`, políticas do grupo G19, prova, reversão e teste.

**Detalhes que não podem faltar**
- É o fechamento do numerário: o que foi gasto de fato, com comprovante, e o saldo. `saldo` positivo é dinheiro a devolver pelo parceiro; negativo, a complementar pela empresa.
- As despesas da prestação são as linhas de `despesa_parceiro` com `prestacao_id` (E144). `total_despesas` é o total informado pelo parceiro; comparar com a soma das despesas ligadas é trabalho da tela `ConferenciaPrestacao`, não de restrição.
- Encerrar com saldo diferente de zero exige a data em que o saldo foi liquidado.
- Aprovar ou encerrar exige quem conferiu e quando. Contestar exige o texto da contestação.
- O manual trava a saída da etapa `encerramento` sem a prestação de contas do despachante recebida e conferida (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 14); a trava é da E171.
- Um numerário pode ter mais de uma prestação (parcial e final): não crie unicidade. O status `prestado_contas` de `numerario` não é trocado por gatilho desta tabela.
- Políticas G19, iguais às da E142.
- Casos do teste: financeiro lança prestação com adiantado 10.000 e despesas 9.200 e lê `saldo = 800.00` (feliz); despesas 10.350 dão `saldo = -350.00`; `processo_id` diferente do numerário (recusa `22023`); `status = 'aprovada'` sem conferente (recusa `23514`); `status = 'encerrada'` com saldo e sem `saldo_liquidado_em` (recusa); `status = 'contestada'` sem texto (recusa); gravar `saldo` direto (recusa `428C9`); leitor lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 12 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `saldo` é coluna gerada, com sinal positivo para devolução.
- [ ] Prestação de processo diferente do numerário é recusada.
- [ ] Encerrar com saldo pendente é recusado.
- [ ] As quatro políticas do grupo G19 existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select generation_expression from information_schema.columns
 where table_name = 'prestacao_contas' and column_name = 'saldo';   -- (total_adiantado - total_despesas)
```

**Não fazer**
- Não somar despesas por gatilho para gravar `total_despesas`.
- Não mudar o status do numerário.
- Não criar lançamentos de custo: a tabela `custo_lancamento` é da E152 e o rateio, da E184.

### E144 — Criar despesa_parceiro
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E060, E063, E112, E143
- **Contrato:** tabela `despesa_parceiro` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G19 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_despesa_parceiro.sql`, `supabase/rollbacks/<carimbo>_revert_despesa_parceiro.sql`, `supabase/tests/despesa_parceiro.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- Aprovar, recusar, pagar e conferir são funções da E183; a tabela recusa troca de `status` por `UPDATE` direto.

**O que fazer**
1. Abra `### tabela: despesa_parceiro` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 17 colunas do contrato, as padrão e as de cancelamento.
3. Crie 6 chaves estrangeiras: `processo_id`, `parceiro_id`, `prestacao_id` (`prestacao_contas`), `custo_categoria_id`, `moeda_id` e `anexo_id`. `custo_lancamento_id` é tardia (E152): só `uuid`.
4. Restrições: `ck_despesa_parceiro_status` (5 valores de `status_despesa`, padrão `lancada`); `ck_despesa_parceiro_valores` com `valor > 0` e `valor_tabela >= 0` quando preenchido; `ck_despesa_parceiro_glosa` com `status <> 'glosada' OR nullif(btrim(motivo_glosa), '') IS NOT NULL`; `ck_despesa_parceiro_aprovacao` com `status NOT IN ('aprovada','paga') OR (aprovada_por IS NOT NULL AND aprovada_em IS NOT NULL)`.
5. Crie a função `despesa_parceiro_auditar_tabela()` e o gatilho `trg_despesa_parceiro_tabela` (`BEFORE INSERT OR UPDATE OF valor, valor_tabela`): `acima_da_tabela := (valor_tabela IS NOT NULL AND valor > valor_tabela)`.
6. Índices do contrato: `(processo_id)` e `(status)`; mais um por chave estrangeira restante, inclusive `(custo_lancamento_id)`.
7. Gatilhos padrão e `trg_fill_tenant_id_from_despesa_parceiro`, com `fill_tenant_id_from_processo()`.
8. RLS, `GRANT` e políticas: `despesa_parceiro_leitura` com `comex_ve_financeiro()`; `despesa_parceiro_insercao` com `comex_papel_em(ARRAY['buyer','coordinator','finance','admin']::app_role[])`; `despesa_parceiro_alteracao` com `comex_edita_financeiro()`; cancelar com `comex_edita_financeiro()`. Prova, reversão e teste.

**Detalhes que não podem faltar**
- No grupo G19, comprador e coordenador criam despesa, mas só financeiro e administrador alteram, aprovam, glosam e cancelam.
- A despesa entra por usuário ou pelo prestador, pelo link público (função de borda `despesa-publica`, E281, com `service_role`). O link de despesa nasce desligado (decisão D-08). Sem sessão, o `tenant_id` vem do processo pelo gatilho.
- `valor_tabela` é o que a tabela de preço do parceiro (`parceiro_tabela_preco`) previa para o serviço, na mesma moeda da despesa. O contrato não define função que o busque (ver lacunas): quem lança informa. `acima_da_tabela` é calculada pelo gatilho e alimenta o alerta `DESPESA_ACIMA_DA_TABELA` (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 5).
- Glosar exige motivo. Aprovar exige quem aprovou e quando.
- Despesa aprovada vira `custo_lancamento` realizado, com origem `despesa_parceiro`. Esta etapa só deixa a coluna `custo_lancamento_id`; a criação do lançamento depende de tabela e função posteriores.
- `prestacao_id` liga a despesa à prestação de contas do numerário, quando ela veio por prestação.
- O comprovante fica em `anexo`. Anexo de despesa segue as regras de leitura do grupo G19.
- Casos do teste: comprador lança despesa de 1.200 com `valor_tabela` 1.000 (feliz, `acima_da_tabela = true`); com `valor_tabela` 1.500, `false`; sem `valor_tabela`, `false`; comprador tenta aprovar (linha não muda); financeiro aprova sem `aprovada_por` (recusa `23514`); `status = 'glosada'` sem motivo (recusa); `valor = 0` (recusa); leitor e assistente leem zero linhas; inserção como `service_role` sem `tenant_id` herda o do processo.

**Pronto quando**
- [ ] A tabela tem as 17 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `custo_lancamento_id` existe sem chave estrangeira; as 6 chaves do contrato existem.
- [ ] `acima_da_tabela` é calculada pelo gatilho nos três casos do teste.
- [ ] Comprador e coordenador inserem e não alteram; financeiro altera.
- [ ] Leitor e assistente não leem nenhuma linha.
- [ ] Os 2 índices do contrato existem.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select policyname, with_check from pg_policies
 where tablename = 'despesa_parceiro' and cmd = 'INSERT';
-- despesa_parceiro_insercao, com buyer, coordinator, finance e admin
```

**Não fazer**
- Não criar `custo_lancamento` nem a chave de `custo_lancamento_id`: são da E152 e da E167.
- Não buscar preço em `parceiro_tabela_preco` por gatilho.
- Não criar a função de borda `despesa-publica`: é a E281.

### E145 — Criar radar_movimento
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E061, E062, E112, E138
- **Contrato:** tabela `radar_movimento` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G18 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_radar_movimento.sql`, `supabase/rollbacks/<carimbo>_revert_radar_movimento.sql`, `supabase/tests/radar_movimento.test.sql`

**Correções das simulações (valem sobre o texto abaixo)**
- `valor_usd` é o valor aduaneiro. Conta direta, conta e ordem (adquirente) e encomenda (encomendante); não conta sem cobertura cambial. Matriz e filiais somam. Trocar previsto por realizado é de `registrar_declaracao` (E185).

**O que fazer**
1. Abra `### tabela: radar_movimento` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 7 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `empresa_id`, `processo_id` e `declaracao_id` (`declaracao_importacao`).
4. Restrições: `ck_radar_movimento_valor` com `valor_usd >= 0`; `ck_radar_movimento_realizado` com `previsto OR declaracao_id IS NOT NULL`.
5. Índices: o do contrato, `(empresa_id, data_referencia)`, mais `(processo_id)` e `(declaracao_id)`.
6. Gatilhos padrão e `trg_fill_tenant_id_from_radar_movimento`, com `fill_tenant_id_from_empresa()` (E062): o movimento é da empresa e herda o `tenant_id` dela.
7. RLS, `GRANT`, políticas do grupo G18, prova, reversão e teste.

**Detalhes que não podem faltar**
- Cada linha é um consumo do limite da habilitação da empresa. A habilitação limitada permite importar até US$ 50 mil ou até US$ 150 mil a cada período de seis meses consecutivos; o que conta é o valor aduaneiro (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 5.2). Os limites não ficam nesta tabela: estão em `empresa.radar_limite_usd`.
- Por modalidade (mesma seção, parágrafo 3º): em conta e ordem o limite se aplica ao adquirente; em encomenda, ao importador e ao encomendante. Como a empresa é sempre a adquirente ou a encomendante, `empresa_id` é o `empresa_id` do processo nas três modalidades.
- Importação sem cobertura cambial não conta. Processo com `consome_radar = false` não gera linha; quem decide é `criar_processo` (E175).
- `previsto = true` é movimento de processo em andamento, com `data_referencia` igual à data prevista do registro. Depois do registro da declaração, a linha passa a `previsto = false`, com `declaracao_id` e a data do registro. O contrato não define quem faz essa troca nem como o valor aduaneiro em reais vira dólar (ver lacunas): não crie gatilho para isso.
- `valor_usd` é informado, não calculado. A pesquisa diz que a forma de apuração da Receita não está na norma lida: trate o saldo como estimativa.
- A janela móvel de seis meses, o usado, o comprometido e o saldo são de `radar_saldo` (E185) e de `vw_radar_uso` (E195).
- Um processo pode ter mais de um movimento (embarques parciais com declarações diferentes): não crie unicidade.
- Casos do teste: comprador lança movimento previsto de um processo (feliz); `previsto = false` sem `declaracao_id` (recusa `23514`); `valor_usd` negativo (recusa); financeiro altera para realizado com declaração (aceita); assistente insere (recusa `42501`); leitor lê; usuário de outro grupo lê zero linhas.

**Pronto quando**
- [ ] A tabela tem as 7 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 3 chaves estrangeiras do contrato, mais a de `tenant_id`.
- [ ] O índice `(empresa_id, data_referencia)` existe.
- [ ] Movimento realizado sem declaração é recusado.
- [ ] Nenhuma função de saldo nem visão foi criada nesta etapa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select indexdef from pg_indexes
 where tablename = 'radar_movimento' and indexname = 'idx_radar_movimento_empresa_id_data_referencia';
-- índice em (empresa_id, data_referencia)
select count(*) from pg_proc where proname = 'radar_saldo';   -- 0 nesta etapa
```

**Não fazer**
- Não criar `radar_saldo` nem a janela de seis meses: é a E185.
- Não criar `vw_radar_uso`: é a E195.
- Não bloquear pedido nem processo por estouro de limite: o aviso é do alerta `RADAR_PERTO_DO_LIMITE` e de `criar_processo`.
- Não gravar limites de habilitação como constante.

### E146 — Criar classificacao_fiscal_parecer
- **Fase:** F09 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E050, E063, E068, E069
- **Contrato:** tabela `classificacao_fiscal_parecer` (`plano/contrato/dados_08_aduana_fiscal.md`); grupo G06 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_classificacao_fiscal_parecer.sql`, `supabase/rollbacks/<carimbo>_revert_classificacao_fiscal_parecer.sql`, `supabase/tests/classificacao_fiscal_parecer.test.sql`

**O que fazer**
1. Abra `### tabela: classificacao_fiscal_parecer` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 10 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `produto_id`, `ncm_id`, `validado_por_parceiro_id` (`parceiro`) e `anexo_id`.
4. Restrições: `ck_classificacao_fiscal_parecer_risco` com os 5 valores do domínio `severidade` (`plano/contrato/dados_06_processo.md`); `ck_classificacao_fiscal_parecer_fundamento` com `btrim(fundamento_md) <> ''`.
5. Crie o índice único parcial `uq_classificacao_fiscal_parecer_vigente` em `(produto_id) WHERE vigente AND cancelado_em IS NULL`.
6. Crie a função `classificacao_fiscal_parecer_um_vigente()` e o gatilho `trg_classificacao_fiscal_parecer_um_vigente` (`BEFORE INSERT OR UPDATE OF vigente`): quando `NEW.vigente` é verdadeiro, grava `vigente = false` nos outros pareceres não cancelados do mesmo produto (`cancelado_em IS NULL`).
7. Índices: `(produto_id)`, `(ncm_id)`, `(validado_por_parceiro_id)` e `(anexo_id)`.
8. Gatilhos padrão e `trg_fill_tenant_id_from_classificacao_fiscal_parecer`, com `fill_tenant_id_from_produto()` (E069). RLS, `GRANT` e políticas do grupo G06: leitura para todos da empresa; inserção e alteração com `comex_papel_em(ARRAY['buyer','coordinator','admin']::app_role[])`; cancelar com `comex_papel_em(ARRAY['coordinator','admin']::app_role[])`. Prova, reversão e teste.

**Detalhes que não podem faltar**
- Esta tabela está no grupo G06 (Produtos) de `permissoes.md`, não no G18. Financeiro lê e não grava.
- O parecer registra como se chegou à NCM do produto: regra de interpretação aplicada, notas de seção e de capítulo, alternativas descartadas (`ncm_alternativas`, códigos de 8 dígitos em texto), consulta formal quando houver e quem validou (despachante ou consultoria). Protege a empresa em caso de questionamento.
- O manual trava a saída da etapa `planejamento` sem NCM definida e parecer de classificação, e cita multa de 1% do valor aduaneiro por classificação contestada (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapas 1 e 10).
- Um produto tem um parecer vigente por vez. Parecer novo desliga o anterior, que fica no histórico. Nada é apagado.
- `risco` usa o domínio `severidade`: quanto a classificação é discutível.
- O parecer não altera `produto.ncm_id` nem `produto.ncm_confianca`. Para produto de catálogo, quem decide a NCM é o Gifts (decisão D-06); a proposta de revisão sai por evento na E289.
- Sugestão da função de borda `ia-sugerir-ncm` não é parecer: só vira parecer depois de uma pessoa escrever o fundamento.
- Casos do teste: comprador grava o primeiro parecer do produto (feliz, `vigente = true`); segundo parecer do mesmo produto deixa o primeiro com `vigente = false`; `fundamento_md` só com espaços (recusa `23514`); `risco` fora do domínio (recusa); financeiro insere (recusa `42501`); assistente insere (recusa `42501`); comprador preenche `cancelado_em` (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 10 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 4 chaves estrangeiras do contrato, mais a de `tenant_id`.
- [ ] Nunca há dois pareceres vigentes para o mesmo produto.
- [ ] Parecer sem fundamento é recusado.
- [ ] As quatro políticas do grupo G06 existem; financeiro e assistente não gravam.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select produto_id, count(*) filter (where vigente and cancelado_em is null) as vigentes
  from classificacao_fiscal_parecer group by 1 having count(*) filter (where vigente and cancelado_em is null) > 1;
-- 0 linhas
```

**Não fazer**
- Não alterar `produto` por gatilho.
- Não publicar `produto.ncm_revisao_proposta`: é da E286 e da E289.
- Não gravar parecer a partir de resposta de IA sem pessoa.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E138, E139, E140, E141 (grupo G18): `permissoes.md` reserva os valores de tributo a comprador, coordenador, financeiro, diretor e administrador, mas o contrato não traz visão nem função que mascare essas colunas, e a tela `/processos/:id/aduana` lê as tabelas direto. Leitor e assistente recebem os valores pela API. Falta decidir entre visão ou função de leitura por papel, ou restringir a leitura das tabelas de valor.
- E138: o contrato não traz valor padrão para `declaracao_importacao.tipo`; a etapa usa `duimp`, pela decisão DEC-05.
- E138: `processo_importacao.numero_declaracao` é "cópia para busca e para o cartão", mas nenhuma função do contrato faz a cópia; a etapa copia número e canal por gatilho.
- E141: a pesquisa não traz o formato da chave de acesso de nota fiscal nem de conhecimento de transporte; a etapa não valida formato.
- E142, E143, E144: `dados_11_visoes_e_funcoes.md` não tem função para aprovar numerário, conferir prestação de contas nem aprovar ou glosar despesa. Como a tela não pode ter regra de negócio, falta definir quem faz essas trocas de status e quem cria o `custo_lancamento` da despesa aprovada.
- E144: `despesa_parceiro.valor_tabela` é "o que a tabela do parceiro previa", mas não há função que consulte `parceiro_tabela_preco`.
- E145: o contrato não define quem troca `radar_movimento.previsto` para falso quando a declaração é registrada, nem como o valor aduaneiro em reais vira dólar; a pesquisa 09, seção 5.3, diz que a forma de apuração não está na norma lida.
- E146: `classificacao_fiscal_parecer` pertence ao grupo G06 de `permissoes.md`. O contrato não diz que só um parecer é vigente por produto; a etapa garante isso por índice único parcial e gatilho.
- F09 inteira: valem as lacunas gerais descritas em `plano/etapas/F07_banco_processo.md` (colunas de cancelamento não listadas por tabela, nomes das funções de autorização e funções `fill_tenant_id_from_*` fora do contrato; nesta fase, `fill_tenant_id_from_declaracao()` e `fill_tenant_id_from_adicao()`).
