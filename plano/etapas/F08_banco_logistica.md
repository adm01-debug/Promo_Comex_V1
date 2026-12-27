# F08 — Banco: logística, embarque e rastreio

Objetivo da fase: criar no banco o que acompanha a carga depois da fábrica. São 11 tabelas e uma função: o embarque (um conhecimento), os contêineres com a validação do número pela ISO 6346, os eventos de rastreio com gravação idempotente, as cobranças de sobreestadia, as cotações de frete, o seguro, o transporte do porto ao armazém, o recebimento com seus itens, a série de índices de frete e a programação de navios. Antes desta fase precisam estar prontas a F01 (funções de autorização da E025), a F02 (`anexo`), a F03 (moedas, locais, tipos de contêiner), a F04 (`parceiro`), a F06 (`fonte_dados` e `fonte_item_bruto`) e a F07 (`processo_importacao`, `processo_item` e a publicação no Realtime). No fim, cada tabela tem RLS, as políticas do grupo G16 ou G17, gatilhos e teste pgTAP; `rastreio_evento` não aceita o mesmo evento duas vezes e está no Realtime. Não entram aqui: as funções `registrar_evento_rastreio` e `calcular_free_time` (E178), a tradução dos status das fontes de rastreio (E252, E253 e E264), as visões (E195) e as chaves tardias (E167). Para conferir a fase inteira: `supabase db reset` sem erro, `npm run teste:banco` verde e a consulta abaixo devolvendo 11.

```sql
select count(*) from pg_tables
 where schemaname = 'public' and rowsecurity
   and tablename in ('embarque','conteiner','rastreio_evento','sobreestadia','cotacao_frete','seguro_carga',
     'transporte_interno','recebimento','recebimento_item','indice_frete','escala_navio');
```

Contrato desta fase: `plano/contrato/dados_07_logistica.md` (tabelas e domínios), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/permissoes.md` (grupos G16 e G17), `plano/contrato/fks_tardias.md`, `plano/contrato/dados_11_visoes_e_funcoes.md` (funções que usam estas tabelas). Apoio: `pesquisa/01b_logcomex_api_referencia.md` (seções 2.10, 2.13, 2.14 e 2.15), `pesquisa/04_plataformas_globais.md` (seções A, B e C) e `plano/05_MANUAL_DA_IMPORTACAO.md` (etapas 7 a 13).

## Regras comuns da fase

Valem para toda etapa de tabela desta fase. Cada etapa manda aplicá-las e descreve só o que é próprio dela.

1. **Colunas.** Copie as colunas do contrato, na ordem, e some as colunas padrão de `plano/contrato/dados_00_convencoes.md`, seção 3 (`id`, `tenant_id`, `created_at`, `updated_at`, `created_by`, `updated_by`). `CK dom(x)` vira coluna `text` com `CHECK` de nome `ck_<tabela>_<coluna>`, com os valores do bloco `### dominio: x` do contrato. Quando o domínio está em outro arquivo, a etapa diz qual. Coluna `codigo` marcada `UQ` no contrato, em tabela com `tenant_id`, é única por empresa: `uq_<tabela>_codigo` em `(tenant_id, codigo)` (`plano/contrato/regras_complementares.md`). `indice_frete` e `escala_navio` são `[PADRAO SEM TENANT]`: não têm `tenant_id`, `a_fill_tenant_id`, índice de empresa nem política de empresa.
2. **Cancelamento.** Em `plano/contrato/permissoes.md`, "cancela" quer dizer preencher `cancelado_em` com motivo. Toda tabela desta fase recebe no fim `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, mais a restrição `ck_<tabela>_cancelamento`: `cancelado_em IS NULL OR nullif(btrim(motivo_cancelamento), '') IS NOT NULL`. Tabela cujo `status` tem o valor `cancelado` (`embarque` e `transporte_interno`) liga também o gatilho `trg_<tabela>_cancelamento` (`BEFORE INSERT OR UPDATE OF status, cancelado_em`) com `sincronizar_status_cancelado()`, criada na E112: gravar `status = 'cancelado'` preenche `cancelado_em`, e preencher `cancelado_em` grava o status. Nenhuma tabela recebe `GRANT DELETE` nem política de `DELETE`.
3. **Chaves estrangeiras.** `ON DELETE RESTRICT`, salvo onde a etapa mandar `CASCADE`. Coluna listada em `plano/contrato/fks_tardias.md` nasce `uuid` sem `REFERENCES`, com o comentário "chave estrangeira criada na E167".
4. **Índices.** Os do contrato, com nome `idx_<tabela>_<colunas>`, `idx_<tabela>_tenant_id` em toda tabela com `tenant_id`, e um índice para cada coluna de chave estrangeira, inclusive tardia, que não seja a primeira coluna de outro índice ou de uma restrição única.
5. **Gatilhos.** Os dois padrão, como no modelo de migração da E017: `a_fill_tenant_id` (`BEFORE INSERT`, executa `fill_tenant_id_from_profile()`) e `trg_<tabela>_updated_at` (`BEFORE UPDATE`, executa `comex_marcar_atualizacao()`). Tabela filha recebe também `trg_fill_tenant_id_from_<tabela>` (`BEFORE INSERT`), que copia o `tenant_id` da mãe com a função indicada na etapa: `fill_tenant_id_from_processo()` (criada na E112), `fill_tenant_id_from_embarque()` (E127) ou `fill_tenant_id_from_recebimento()` (E134). Os conectores gravam sem sessão e dependem disso. Toda função de gatilho criada nesta fase tem `SET search_path = public, pg_temp` e recebe `REVOKE ALL ON FUNCTION ... FROM PUBLIC, anon, authenticated`; as `fill_tenant_id_from_*` são `SECURITY DEFINER`.
6. **Permissões.** `ENABLE ROW LEVEL SECURITY`. Comece com `REVOKE ALL ON TABLE public.<tabela> FROM PUBLIC, anon, authenticated`: os privilégios padrão do projeto podem conceder tudo a tabela nova. Depois, `GRANT SELECT, INSERT, UPDATE` para `authenticated` e `GRANT ALL` para `service_role`; nada para `anon`. Quatro políticas: `tenant_isolation_<tabela>` (`AS RESTRICTIVE FOR ALL TO authenticated`, `USING` e `WITH CHECK` com `tenant_in_my_group(tenant_id)`), `<tabela>_leitura`, `<tabela>_insercao` e `<tabela>_alteracao` (esta com `USING` e `WITH CHECK` nos papéis que alteram). O jeito de escrever vem da seção "Como virar política" de `docs/banco/matriz_de_permissoes.md` (E025). Grupo G16, salvo indicação: leitura para todos da empresa, com `(select comex_papel_em(ARRAY['admin','diretor','coordinator','buyer','finance','assistente','viewer']::app_role[]))`; inserção e alteração com `(select comex_papel_em(ARRAY['buyer','coordinator','admin']::app_role[]))`; o `WITH CHECK` da alteração termina com `AND (cancelado_em IS NULL OR (select comex_papel_em(ARRAY['coordinator','admin']::app_role[])))`.
7. **Erros de gatilho.** Siga `docs/banco/padrao_de_migracao.md` (E017): falta de permissão levanta `ERRCODE '42501'`; dado inválido, `'22023'`; regra de negócio, `'P0001'` com o código `CX` da etapa em `DETAIL`. O número é o que a etapa diz; a lista completa, com a mensagem, é `plano/contrato/codigos_de_erro.md`, e nenhum código é reaproveitado. Mensagem sempre em português.
8. **Teste pgTAP.** Dentro de `BEGIN ... ROLLBACK`, crie as linhas de apoio do próprio teste com os auxiliares de `supabase/tests/00000_auxiliares.sql`: `testes.criar_empresa`, `testes.criar_usuario(p_email, p_papel, p_tenant_id)`, `testes.entrar_como`, `testes.entrar_como_servico` e `testes.sair`. Não dependa das sementes. Todo teste cobre estrutura, RLS ligada, número de políticas, um caso feliz, os casos de recusa da etapa e "usuário de outro grupo lê zero linhas" (menos nas duas tabelas sem empresa). Na recusa por RLS: `INSERT` levanta `42501`; `UPDATE` de quem não tem papel para alterar não levanta erro e não muda a linha; `UPDATE` de quem tem papel para alterar mas não para cancelar (preenchendo `cancelado_em`) levanta `42501`.
9. **Fecho.** `<carimbo>` é `AAAAMMDDHHMMSS`, maior que o da última migração. Parta de `docs/banco/modelos/migracao.sql`, `reversao.sql` e `teste.test.sql` (E017). Termine com `supabase db reset`, `npm run gerar:tipos` (commite `src/integrations/supabase/types.ts`) e `npm run teste:banco`. O executor só aplica migração no banco local; até existir o fluxo de aplicação na nuvem (E491), mesclar não leva nada a produção, e a PR segue o caminho normal (E017); a partir da E491, PR com migração fica aberta para o dono.

### E127 — Criar embarque
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E045, E063, E091, E112
- **Contrato:** tabela `embarque` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_embarque.sql`, `supabase/rollbacks/<carimbo>_revert_embarque.sql`, `supabase/tests/embarque.test.sql`

**O que fazer**
1. Abra `### tabela: embarque` no contrato e as "Regras comuns da fase", no topo deste arquivo.
2. Crie a tabela com as 59 colunas do contrato, na ordem, as padrão e as de cancelamento.
3. Declare `free_time_fim date GENERATED ALWAYS AS (CASE free_time_contado_de WHEN 'descarga' THEN data_descarga WHEN 'atracacao' THEN ata END + free_time_dias - CASE WHEN free_time_conta_dia_base THEN 1 ELSE 0 END) STORED`.
4. Crie 9 chaves estrangeiras: `processo_id`; `armador_id` e `agente_carga_id` (`parceiro`); `origem_id`, `transbordo_id`, `destino_id` e `terminal_destino_id` (`local_logistico`); `frete_moeda_id`; `rastreio_fonte_id` (`fonte_dados`). `cotacao_frete_id` é tardia (E131): só `uuid`.
5. Restrições de domínio: `modal` (em `plano/contrato/dados_02_referencia.md`), `tipo_conhecimento`, `frete_pagamento` (`tipo_frete_pagamento`), `status` (`status_embarque`, padrão `a_reservar`) `rastreio_situacao` (`desligado`, `verificando`, `ativo`, `nao_encontrado`, `concluido`; padrão `desligado`) e `free_time_contado_de` (`descarga`, `atracacao`, `saida_do_terminal`).
6. Restrições de regra: `uq_embarque_processo_sequencia` em `(processo_id, sequencia)`; `ck_embarque_frete_moeda` com `frete_valor IS NULL OR frete_moeda_id IS NOT NULL`; `ck_embarque_bl` com `(NOT bl_liberado OR bl_liberado_em IS NOT NULL) AND (NOT bl_rascunho_aprovado OR bl_rascunho_aprovado_por IS NOT NULL)`; `ck_embarque_afrmm` com `(afrmm_pago IS NULL OR modal IN ('maritimo_fcl','maritimo_lcl')) AND (afrmm_pago_em IS NULL OR afrmm_pago)`; `ck_embarque_posicao` com as duas coordenadas nulas ou as duas preenchidas, latitude entre -90 e 90 e longitude entre -180 e 180; `ck_embarque_datas` com `eta >= etd` e `ata >= atd` quando as duas existem; `ck_embarque_numeros` com `sequencia > 0` e com `free_time_dias`, `volumes`, `peso_bruto_kg`, `cbm` e `frete_valor` não negativos.
7. Índices do contrato: `(bl_master)`, `(bl_house)`, `(eta)` e o parcial `(rastreio_ativo) WHERE rastreio_ativo`; mais um por chave estrangeira.
8. Crie a função `embarque_derivar_datas()` e o gatilho `trg_embarque_datas` (`BEFORE INSERT OR UPDATE OF eta, eta_original`): se `eta_original` é nula e `eta` não, copia `eta`.
9. Crie a função `embarque_copiar_bl()` (`SECURITY DEFINER`) e o gatilho `trg_embarque_bl` (`AFTER INSERT OR UPDATE OF bl_master, bl_house, awb, sequencia, cancelado_em`): grava em `processo_importacao.bl_principal` o conhecimento do embarque não cancelado de menor `sequencia` (`bl_master`; na falta, `bl_house`; na falta, `awb`); sem nenhum, nulo.
10. Crie a função de gatilho `fill_tenant_id_from_embarque()`, igual à da E112, lendo `embarque` pelo `NEW.embarque_id`. A E128, a E129 e a E130 usam.
11. Gatilhos padrão, `trg_fill_tenant_id_from_embarque` com `fill_tenant_id_from_processo()`, `trg_embarque_cancelamento` com `sincronizar_status_cancelado()` (regra comum 2), RLS, `GRANT`, políticas do grupo G16, prova, reversão e teste.

**Detalhes que não podem faltar**
- Um processo costuma ter um embarque. Embarque parcial vira outra linha, com `sequencia` 2, 3 e assim por diante.
- Identificação por modal: marítimo usa `numero_reserva`, `bl_master` e `bl_house`; aéreo usa `awb`; courier usa `codigo_rastreio_courier`. No aéreo não há AFRMM, contêiner nem free time de contêiner (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 3; `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 1.2).
- `free_time_fim` é calculada pelo banco: data base mais os dias, menos um quando o dia base conta (`free_time_conta_dia_base`, padrão verdadeiro; conferir no contrato do armador). Com `saida_do_terminal` fica nula, porque o embarque não tem essa data: vale o fim por contêiner (`conteiner.free_time_fim`, gravado pela E178).
- `eta_avisada` guarda a última previsão que gerou aviso e `armazenagem_periodo_fim`, o fim do período de armazenagem em curso no terminal, em qualquer modal: quem grava as duas é a E178.
- `data_limite_carga` e `data_limite_documentos` são os cortes do terminal de origem. O alerta `CORTE_DOCUMENTOS` usa o segundo.
- `bl_rascunho_aprovado` registra a aprovação por escrito do rascunho do BL; `bl_liberado`, a entrega do original ou a liberação eletrônica.
- Colunas de rastreio: `rastreio_ativo`, `rastreio_fonte_id`, `rastreio_id_externo` (na Logcomex é o `token` do embarque: `pesquisa/01b_logcomex_api_referencia.md`, seção 2.3), `rastreio_ultima_consulta`, `rastreio_ultima_mudanca`, `rastreio_situacao`, `rastreio_ativado_em` (10 dias em `verificando` sem evento viram `nao_encontrado`), `ultima_latitude` e `ultima_longitude`. Quem grava são a E178 e as funções de borda da E252, da E263 e da E264.
- Data digitada por pessoa não é sobrescrita pelo rastreio. A regra é de `registrar_evento_rastreio` (E178), não desta tabela.
- Casos do teste: comprador cria embarque marítimo (feliz); segunda linha com a mesma `sequencia` no processo (recusa `23505`); `data_descarga` 10/04/2027 e `free_time_dias` 14 dão `free_time_fim` 23/04/2027, e 24/04/2027 com `free_time_conta_dia_base = false`; com `atracacao` e `ata` 08/04/2027 dá 21/04/2027; com `saida_do_terminal` fica nulo; `frete_valor` sem moeda (recusa `23514`); `afrmm_pago = true` em embarque aéreo (recusa); latitude 95 (recusa); coordenador grava `status = 'cancelado'` com motivo e `cancelado_em` fica preenchido; comprador cancela (recusa `42501`); assistente insere (recusa `42501`); gravar `free_time_fim` direto (recusa `428C9`); gravar `bl_master` no embarque 1 aparece em `processo_importacao.bl_principal`, e o do embarque 2 não o troca.

**Pronto quando**
- [ ] A tabela tem as 59 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `free_time_fim` é coluna gerada e dá as quatro respostas do teste.
- [ ] `processo_importacao.bl_principal` acompanha o embarque de menor sequência.
- [ ] `cotacao_frete_id` existe sem chave estrangeira; as 9 chaves do contrato existem.
- [ ] Os 4 índices do contrato existem, o de `rastreio_ativo` parcial.
- [ ] `fill_tenant_id_from_embarque()` existe e não é executável por `anon`.
- [ ] As quatro políticas existem; comprador grava e assistente não.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.embarque'::regclass and contype = 'f';   -- 10 (9 do contrato + tenant_id)
select is_generated from information_schema.columns
 where table_name = 'embarque' and column_name = 'free_time_fim';  -- ALWAYS
```

**Não fazer**
- Não criar `conteiner` (E128) nem `rastreio_evento` (E129).
- Não criar `registrar_evento_rastreio` nem `calcular_free_time`: são da E178.
- Não criar a chave de `cotacao_frete_id` nem as de `ocorrencia.embarque_id` e `processo_documento.embarque_id`: são da E167.
- Não copiar ETD nem ETA para `processo_importacao` por gatilho: é de `recalcular_previsoes_processo` (E173).

### E128 — Criar conteiner e a função validar_numero_conteiner
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E046, E127
- **Contrato:** tabela `conteiner` (`plano/contrato/dados_07_logistica.md`); função `validar_numero_conteiner` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_conteiner.sql`, `supabase/rollbacks/<carimbo>_revert_conteiner.sql`, `supabase/tests/validar_numero_conteiner.test.sql`, `supabase/tests/conteiner.test.sql`

**O que fazer**
1. Crie a função `public.validar_numero_conteiner(numero text) RETURNS boolean`, `LANGUAGE plpgsql IMMUTABLE PARALLEL SAFE`, sem `SECURITY DEFINER` (não lê tabela), com o algoritmo abaixo. `REVOKE ALL ... FROM PUBLIC, anon`; `GRANT EXECUTE` para `authenticated` e `service_role`.
2. Algoritmo, passo a passo:
   1. Se `numero` é nulo ou não casa com `^[A-Z]{4}[0-9]{7}$`, devolva `false`. A função não normaliza: minúscula, espaço e hífen reprovam.
   2. Dê um valor a cada uma das 10 primeiras posições. Dígito vale ele mesmo. Letra vale: A=10, B=12, C=13, D=14, E=15, F=16, G=17, H=18, I=19, J=20, K=21, L=23, M=24, N=25, O=26, P=27, Q=28, R=29, S=30, T=31, U=32, V=34, W=35, X=36, Y=37, Z=38. A sequência começa em 10 e pula 11, 22 e 33.
   3. Multiplique o valor da posição `i` (de 0 a 9, da esquerda para a direita) por `2^i`. Os pesos são 1, 2, 4, 8, 16, 32, 64, 128, 256 e 512.
   4. Some os dez produtos e calcule `resto = soma mod 11`. Se `resto = 10`, o dígito verificador é 0; senão, é o próprio resto.
   5. Devolva `true` se o dígito calculado é igual ao 11º caractere.
3. Crie a tabela `conteiner` com as 17 colunas do contrato, as padrão e as de cancelamento.
4. Declare `dias_excedidos integer GENERATED ALWAYS AS (CASE WHEN data_devolucao_vazio IS NOT NULL AND free_time_fim IS NOT NULL THEN greatest(data_devolucao_vazio - free_time_fim, 0) END) STORED`.
5. Chaves estrangeiras: `embarque_id`, `tipo_conteiner_id` e `tarifa_moeda_id` (`moeda`).
6. Crie a função `conteiner_normalizar_numero()` e o gatilho `trg_conteiner_numero` (`BEFORE INSERT OR UPDATE OF numero`): `numero := upper(regexp_replace(numero, '[^A-Za-z0-9]', '', 'g'))`.
7. Restrições: `ck_conteiner_numero` com `validar_numero_conteiner(numero)`; `uq_conteiner_embarque_numero` em `(embarque_id, numero)`; `ck_conteiner_status` (11 valores de `status_conteiner`, padrão `previsto`); `ck_conteiner_tarifa` com `tarifa_dia IS NULL OR tarifa_moeda_id IS NOT NULL`; `ck_conteiner_datas` com `data_saida_terminal >= data_descarga` e `data_devolucao_vazio >= data_descarga` quando as duas existem; pesos, `volumes` e `tarifa_dia` não negativos.
8. Índices do contrato: `(numero)` e o parcial `(free_time_fim) WHERE data_devolucao_vazio IS NULL`; mais `(tipo_conteiner_id)` e `(tarifa_moeda_id)`. Gatilhos padrão e `trg_fill_tenant_id_from_conteiner`, com `fill_tenant_id_from_embarque()`. RLS, `GRANT`, políticas do grupo G16, prova, reversão e os dois testes.

**Detalhes que não podem faltar**
- Exemplo da conta, para `CSQU305438`: 13×1 + 30×2 + 28×4 + 32×8 + 3×16 + 0×32 + 5×64 + 4×128 + 3×256 + 8×512 = 6185; 6185 mod 11 = 3. `CSQU3054383` é válido.
- Casos válidos do teste da função (soma e resto entre parênteses): `CSQU3054383` (6185, 3), `MSKU6011672` (5832, 2), `OOLU1234567` (5562, 7), `TCLU1234568` (5541, 8), `COSU1234560` (5577, 0) e `MSCU1000070` (3992, resto 10, dígito 0).
- Casos inválidos: `CSQU3054384`, `MSKU6011673`, `TCLU1234567`, `COSU1234567`, `MSCU1000071` (dígito errado); `CSQU3045383` (dois dígitos trocados: soma 6249, resto 1); `CSQU305438` (10 caracteres); `CSQU30543831` (12 caracteres); `CSQ13054383` (dígito entre as letras); `csqu3054383` (minúsculas); texto vazio; nulo.
- A tabela grava o número normalizado: `' msku 601167-2 '` vira `MSKU6011672`. O gatilho roda antes da restrição.
- `dias_excedidos` só tem valor depois da devolução do vazio, porque coluna gerada não pode depender da data de hoje. A contagem corrente (dias restantes e faixa) é da visão `vw_conteiner_free_time` (E195).
- `free_time_fim` do contêiner não é gerada: quem grava é `calcular_free_time` (E178), respeitando `embarque.free_time_contado_de` e `embarque.free_time_conta_dia_base`. `tarifa_dia` é a diária depois do prazo livre.
- De onde vêm os dados na Logcomex (`pesquisa/01b_logcomex_api_referencia.md`, seção 2.13): `unloadDate`, `devolutionDate`, `freeTime`, `portFee`, `exceededDemurrageDays`, `seal`, `grossWeight`. O mapeamento é da E252. Carga fracionada sem número de contêiner e carga aérea não têm linha aqui.
- Casos do teste da tabela: comprador insere `MSKU6011672` (feliz); `MSKU6011673` (recusa `23514`); mesmo número duas vezes no embarque (recusa `23505`); `free_time_fim` 24/04/2027 e devolução 27/04/2027 dão `dias_excedidos = 3`; devolução 20/04/2027 dá 0; sem devolução fica nulo; `tarifa_dia` sem moeda (recusa); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] `validar_numero_conteiner` devolve `true` nos 6 casos válidos e `false` nos 12 inválidos.
- [ ] A função é `IMMUTABLE` e não é executável por `anon`.
- [ ] `conteiner` tem as 17 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Número com dígito verificador errado é recusado; número com espaço e hífen é gravado normalizado.
- [ ] `dias_excedidos` é coluna gerada e dá os três resultados do teste.
- [ ] Os 2 índices do contrato existem, o de `free_time_fim` parcial.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select validar_numero_conteiner('CSQU3054383'), validar_numero_conteiner('MSCU1000070'),
       validar_numero_conteiner('CSQU3054384'), validar_numero_conteiner('csqu3054383');
-- t, t, f, f
select provolatile from pg_proc where proname = 'validar_numero_conteiner';   -- i
```

**Não fazer**
- Não validar o armador pelo prefixo do contêiner: é da função de borda `rastreio-registrar` (E263).
- Não criar a chave de `processo_item.conteiner_id`: é a E167.
- Não calcular `free_time_fim` do contêiner nem a previsão de sobreestadia: é a E178.
- Não consultar serviço externo para validar o número.

### E129 — Criar rastreio_evento, com gravação idempotente
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E045, E091, E093, E126, E127, E128
- **Contrato:** tabela `rastreio_evento` e domínio `evento_rastreio` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_rastreio_evento.sql`, `supabase/rollbacks/<carimbo>_revert_rastreio_evento.sql`, `supabase/tests/rastreio_evento.test.sql`, `docs/banco/realtime.md`

**O que fazer**
1. Abra `### tabela: rastreio_evento` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 16 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `embarque_id`, `conteiner_id`, `local_id` (`local_logistico`), `fonte_id` (`fonte_dados`) e `item_bruto_id` (`fonte_item_bruto`, com `ON DELETE SET NULL`: a limpeza da E191 apaga item bruto antigo e o evento fica).
4. Restrições: `ck_rastreio_evento_codigo` com os 23 valores do domínio `evento_rastreio`; `uq_rastreio_evento_hash_evento` em `(hash_evento)`; `ck_rastreio_evento_hash` com `hash_evento ~ '^[0-9a-f]{64}$'`; `ck_rastreio_evento_origem` com `num_nonnulls(fonte_id, digitado_por) = 1`.
5. Crie a função `rastreio_evento_calcular_hash()` e o gatilho `trg_rastreio_evento_hash` (`BEFORE INSERT`), que sempre grava, lendo cada coluna de `NEW`: `hash_evento := encode(sha256(convert_to(coalesce(fonte_id::text, 'manual') || '|' || embarque_id::text || '|' || coalesce(conteiner_id::text, '') || '|' || codigo || '|' || to_char(ocorrido_em AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"') || '|' || coalesce(nullif(upper(btrim(local_bruto)), ''), local_id::text, ''), 'UTF8')), 'hex')`.
6. Crie a função `rastreio_evento_congelar()` e o gatilho `trg_rastreio_evento_congela` (`BEFORE UPDATE`): levanta `CX132` com "Evento de rastreio não muda; cancele e lance outro." se mudar `fonte_id`, `embarque_id`, `conteiner_id`, `codigo`, `ocorrido_em`, `local_bruto` ou `hash_evento`.
7. Índices: o do contrato, `(embarque_id, ocorrido_em)`, mais `(conteiner_id)`, `(local_id)`, `(fonte_id)` e `(item_bruto_id)`. Gatilhos padrão e `trg_fill_tenant_id_from_rastreio_evento`, com `fill_tenant_id_from_embarque()`.
8. RLS, `GRANT` e políticas do grupo G16, com a política de inserção descrita em "Detalhes".
9. Acrescente a tabela à publicação `supabase_realtime`, repetindo o bloco `DO` da migração da E126 com a lista de um nome (`rastreio_evento`), e marque a linha em `docs/banco/realtime.md`.
10. Prova, reversão (retira da publicação antes de remover a tabela) e teste.

**Detalhes que não podem faltar**
- **Idempotência.** O mesmo evento que chega duas vezes da mesma fonte, por consulta e por aviso, gera o mesmo hash, e a restrição única recusa o segundo. O hash inclui a fonte (`manual` no evento digitado): o mesmo fato vindo de duas fontes fica em duas linhas, e todas aparecem na linha do tempo.
- **Qual evento vale para o marco.** Um só: o evento real (`e_previsao = false`) recebido por último da fonte de menor `fonte_dados.prioridade`; data digitada por pessoa vale sobre qualquer fonte. Quem escolhe é a E178. O hash não depende do fuso da sessão nem de maiúsculas e espaços no local. A função `registrar_evento_rastreio` (E178) insere com `ON CONFLICT (hash_evento) DO NOTHING` e não calcula hash próprio.
- **Política de inserção.** `rastreio_evento_insercao`: papéis `buyer`, `coordinator`, `admin` e `assistente`, e ainda `fonte_id IS NULL AND item_bruto_id IS NULL AND digitado_por = (select auth.uid())`. Usuário só lança evento manual. Evento de fonte entra por função `SECURITY DEFINER` ou por `service_role`.
- **Alteração.** Os campos do passo 6 não mudam. Os demais (por exemplo, `local_id` que estava nulo) podem ser corrigidos por `buyer`, `coordinator` e `admin`, e por `assistente` só em evento manual (`fonte_id IS NULL`); cancelar é de coordenador e administrador. Evento lançado errado é cancelado, com motivo, e lançado de novo.
- `e_previsao = true` marca evento futuro estimado pela fonte. Na Logcomex corresponde a `hasOccurred = false` (`pesquisa/01b_logcomex_api_referencia.md`, seção 2.14).
- `descricao_original` guarda o nome do evento como a fonte mandou; `local_bruto`, o local como veio; `id_externo`, o identificador da fonte. A pesquisa recomenda usar `eventSlug` e não `eventId` como chave do evento da Logcomex.
- A tradução dos 66 status e dos `eventSlug` da Logcomex para o domínio `evento_rastreio` é da E252 e da E253; a do agregador, da E264. Esta etapa não tem tabela de correspondência.
- Realtime: a política de leitura decide quem recebe o aviso. A aba Embarque usa o aviso como sinal e busca os dados de novo.
- Casos do teste: assistente lança evento manual `embarcado` (feliz, hash com 64 caracteres); o mesmo evento outra vez (recusa `23505`); o mesmo com `ON CONFLICT DO NOTHING` (0 linhas); o mesmo instante escrito em outro fuso e `local_bruto = ' cnngb '` contra `'CNNGB'` dão o mesmo hash; como `service_role`, o mesmo evento por duas fontes grava duas linhas; assistente com `fonte_id` preenchido (recusa `42501`); `codigo` fora do domínio (recusa `23514`); `fonte_id` e `digitado_por` nulos (recusa `23514`); `UPDATE` de `ocorrido_em` (recusa `CX132`); `rastreio_evento` aparece em `pg_publication_tables`.

**Pronto quando**
- [ ] A tabela tem as 16 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `hash_evento` é calculado pelo gatilho e é único.
- [ ] O mesmo evento gravado duas vezes resulta em uma linha.
- [ ] Usuário não consegue inserir evento com `fonte_id`.
- [ ] Os campos que entram no hash não mudam depois de gravados, e `CX132` está registrado em `plano/contrato/codigos_de_erro.md`.
- [ ] `rastreio_evento` está na publicação `supabase_realtime` e em `docs/banco/realtime.md`.
- [ ] Apagar o item bruto, como dono do banco, deixa o evento com `item_bruto_id` nulo e o mesmo hash.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_publication_tables
 where pubname = 'supabase_realtime' and tablename = 'rastreio_evento';   -- 1
select count(*), count(distinct hash_evento) from rastreio_evento;        -- números iguais
```

**Não fazer**
- Não criar `registrar_evento_rastreio`: é a E178. Não atualizar `embarque`, `conteiner` nem `processo_marco` por gatilho.
- Não traduzir status de fonte para o domínio: é da E252, da E253 e da E264.
- Não disparar alerta por evento: é da E178 e da E191.

### E130 — Criar sobreestadia
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E112, E127, E128
- **Contrato:** tabela `sobreestadia` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_sobreestadia.sql`, `supabase/rollbacks/<carimbo>_revert_sobreestadia.sql`, `supabase/tests/sobreestadia.test.sql`

**O que fazer**
1. Abra `### tabela: sobreestadia` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 14 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id`, `embarque_id`, `conteiner_id` e `moeda_id`. `custo_lancamento_id` é tardia (E152): só `uuid`.
4. Restrições: `ck_sobreestadia_tipo` (`demurrage`, `detention`, `armazenagem`); `ck_sobreestadia_alvo` com `embarque_id IS NOT NULL OR conteiner_id IS NOT NULL`; `ck_sobreestadia_periodo` com `fim IS NULL OR fim >= inicio`; `ck_sobreestadia_moeda` com `(tarifa_dia IS NULL AND valor_previsto IS NULL AND valor_cobrado IS NULL) OR moeda_id IS NOT NULL`; `ck_sobreestadia_contestacao` com `NOT contestada OR motivo_md IS NOT NULL`; `dias`, `tarifa_dia`, `valor_previsto` e `valor_cobrado` não negativos.
5. Índices: `(processo_id)`, `(embarque_id)`, `(conteiner_id)`, `(moeda_id)` e `(custo_lancamento_id)`.
6. Gatilhos padrão e `trg_fill_tenant_id_from_sobreestadia`, com `fill_tenant_id_from_processo()`.
7. RLS, `GRANT`, políticas do grupo G16, prova, reversão e teste.

**Detalhes que não podem faltar**
- Três cobranças diferentes (`pesquisa/06_riscos_conformidade_glossario.md`, glossário): demurrage é a diária do contêiner além do prazo livre; detention é a diária por devolver o vazio com atraso; armazenagem é a do terminal ou do aeroporto.
- No aéreo só existe armazenagem, por embarque, contada desde a chegada (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 3). Por isso a linha aceita `conteiner_id` nulo com `embarque_id` preenchido.
- A previsão (`dias`, `valor_previsto`) é gerada e atualizada por `calcular_free_time` (E178). A fórmula de referência é dias além do prazo livre vezes a diária (`pesquisa/04_plataformas_globais.md`, seção C, item 17).
- `valor_cobrado` é o da fatura. `contestada` marca cobrança em discussão, com o motivo.
- Quando a cobrança vira custo realizado, `custo_lancamento_id` aponta o lançamento (origem `sobreestadia` no domínio `origem_lancamento`). A criação do lançamento não é desta etapa.
- Valor sempre com moeda.
- Casos do teste: comprador lança demurrage de um contêiner (feliz); linha sem embarque e sem contêiner (recusa `23514`); `fim` anterior a `inicio` (recusa); `valor_previsto` sem moeda (recusa); `contestada = true` sem motivo (recusa); `tipo` fora do domínio (recusa); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 14 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `custo_lancamento_id` existe sem chave estrangeira; as outras 4 chaves existem.
- [ ] As cinco restrições de regra recusam o dado inválido.
- [ ] A linha herda o `tenant_id` do processo.
- [ ] As quatro políticas existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.sobreestadia'::regclass and contype = 'f';   -- 5 (4 do contrato + tenant_id)
```

**Não fazer**
- Não calcular dias nem valor por gatilho: é a E178.
- Não criar lançamento de custo nem a chave de `custo_lancamento_id` (E152 e E167).
- Não criar `vw_conteiner_free_time`: é a E195.

### E131 — Criar cotacao_frete
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E043, E045, E046, E063, E112
- **Contrato:** tabela `cotacao_frete` (`plano/contrato/dados_07_logistica.md`); grupo G17 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_cotacao_frete.sql`, `supabase/rollbacks/<carimbo>_revert_cotacao_frete.sql`, `supabase/tests/cotacao_frete.test.sql`

**O que fazer**
1. Abra `### tabela: cotacao_frete` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 29 colunas do contrato, as padrão e as de cancelamento.
3. Crie 9 chaves estrangeiras: `processo_id`, `parceiro_id`, `origem_id`, `destino_id`, `incoterm_id`, `tipo_conteiner_id`, `moeda_id`, `armador_id` (`parceiro`) e `anexo_id`. `simulacao_id` é tardia (E156): só `uuid`.
4. Restrições de domínio: `modal` (em `plano/contrato/dados_02_referencia.md`) e `frete_pagamento` (`tipo_frete_pagamento`).
5. Restrições de regra: `ck_cotacao_frete_codigo` com `codigo ~ '^FRT-[0-9]{4}-[0-9]{4,}$'`; `ck_cotacao_frete_taxas` com `jsonb_typeof(taxas_origem) = 'array' AND jsonb_typeof(taxas_destino) = 'array'`; `ck_cotacao_frete_rota` com `origem_id <> destino_id`; `ck_cotacao_frete_validade` com `valida_ate IS NULL OR valida_ate >= recebida_em`; `ck_cotacao_frete_escolha` com `NOT escolhida OR nullif(btrim(motivo_escolha), '') IS NOT NULL`; `frete_valor`, `total_usd`, `cbm`, `peso_kg` e `free_time_dias` não negativos; `quantidade_conteineres` e `transit_time_dias` maiores que zero quando preenchidos.
6. Índices do contrato: `(processo_id)` e `(origem_id, destino_id, recebida_em DESC)`; mais um por chave estrangeira restante.
7. Gatilhos padrão e `trg_fill_tenant_id_from_cotacao_frete`, com `fill_tenant_id_from_processo()` (não faz nada quando `processo_id` é nulo).
8. Crie a função `cotacao_frete_somar_usd()` e o gatilho `trg_cotacao_frete_total` (`BEFORE INSERT OR UPDATE OF frete_valor, moeda_id, taxas_origem, taxas_destino, recebida_em`), com a regra de "Detalhes".
9. RLS, `GRANT` e políticas do grupo G17: `cotacao_frete_leitura` para todos da empresa, igual à do G16; inserção e alteração com `buyer`, `coordinator` e `admin`; cancelar com `coordinator` e `admin`. Prova, reversão e teste.

**Detalhes que não podem faltar**
- No grupo G17 todos da empresa leem, inclusive leitor e assistente (decisão D-13). Só comprador, coordenador e administrador gravam.
- A proposta pode nascer ligada a um processo, a uma simulação ou a nenhum dos dois (consulta de rota). O contrato não obriga vínculo.
- `taxas_origem` e `taxas_destino` são listas de objetos `{nome, valor, moeda, base}`. As de destino incluem capatazia, liberação de BL, desconsolidação e ISPS.
- `total_usd` é o frete mais as taxas convertidas para dólar; é ele que ordena o comparador lado a lado. O gatilho converte cada parcela para reais pela `taxa_venda` de `cotacao_moeda` da moeda dela (`fonte = 'bcb_ptax'`, `tipo_boletim = 'fechamento'`) na data `recebida_em` ou na mais recente dos 5 dias anteriores, e divide pela do dólar da mesma data; real vale 1. Taxa cuja `base` depende de quantidade (por contêiner, por tonelada) já vem na proposta com o valor total. Faltando alguma cotação, `total_usd` fica nulo e a tela avisa; valor digitado é sobrescrito.
- `escolhida = true` exige o motivo da escolha. Um processo pode ter mais de uma cotação escolhida, uma por embarque parcial: não crie unicidade.
- O manual pede cotação a dois ou mais agentes de carga na etapa de cotação e a conferência das taxas de destino contra a cotação na chegada (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapas 2 e 9).
- `codigo` não tem padrão até a E168 ligar `gerar_codigo('FRT')`. No teste, informe o código.
- Casos do teste: comprador insere proposta com duas taxas de destino (feliz); frete de US$ 2.000,00 mais taxa de R$ 550,00, com dólar a 5,50 no dia do recebimento, dá `total_usd = 2100.00`; sem cotação do dólar, `total_usd` nulo; `taxas_destino = '{}'` (recusa `23514`); origem igual ao destino (recusa); `escolhida = true` sem motivo (recusa); `valida_ate` anterior a `recebida_em` (recusa); leitor, assistente e financeiro leem e não inserem (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 29 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] `simulacao_id` existe sem chave estrangeira; as 9 chaves do contrato existem.
- [ ] Os 2 índices do contrato existem.
- [ ] Os sete papéis leem; financeiro, diretor, assistente e leitor não gravam.
- [ ] `total_usd` é calculado pelo gatilho nos casos do teste.
- [ ] Cotação escolhida sem motivo é recusada.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select qual from pg_policies where tablename = 'cotacao_frete' and policyname = 'cotacao_frete_leitura';
-- comex_papel_em com os sete papéis
```

**Não fazer**
- Não criar a chave de `simulacao_id` nem a de `embarque.cotacao_frete_id`: são da E167.
- Não buscar cotação em serviço externo.
- Não gerar lançamento de custo previsto a partir da cotação: a tabela `custo_lancamento` é da E152.

### E132 — Criar seguro_carga
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E063, E112
- **Contrato:** tabela `seguro_carga` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_seguro_carga.sql`, `supabase/rollbacks/<carimbo>_revert_seguro_carga.sql`, `supabase/tests/seguro_carga.test.sql`

**O que fazer**
1. Abra `### tabela: seguro_carga` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 15 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id`, `seguradora_id` (`parceiro`), `moeda_id` e `anexo_id`.
4. Restrições: `ck_seguro_carga_contratado_por` com `empresa`, `fornecedor`, `agente_carga`, `trading`; `ck_seguro_carga_cobertura` (5 valores de `cobertura_seguro`); `ck_seguro_carga_vigencia` com `vigencia_fim >= vigencia_inicio` quando as duas existem; `ck_seguro_carga_moeda` com `(valor_segurado IS NULL AND premio IS NULL) OR moeda_id IS NOT NULL`; `valor_segurado` e `premio` não negativos.
5. Índices: `(processo_id)`, `(seguradora_id)`, `(moeda_id)` e `(anexo_id)`.
6. Gatilhos padrão e `trg_fill_tenant_id_from_seguro_carga`, com `fill_tenant_id_from_processo()`.
7. RLS, `GRANT`, políticas do grupo G16, prova, reversão e teste.

**Detalhes que não podem faltar**
- O manual trava a saída da etapa `embarque` sem seguro internacional contratado (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 7). Esta tabela guarda o registro; a trava é de `validar_saida_etapa` (E171).
- `contratado_por` diz de quem é a apólice. Com incoterm em que o seguro é do vendedor (`incoterm.seguro_por_conta = 'vendedor'`), o valor esperado é `fornecedor`. Não é restrição: é dado para a tela avisar.
- `cobre_porta_a_porta` diz se a cobertura vai até o armazém ou acaba no porto. Quando acaba no porto, o transporte interno precisa de seguro próprio (`transporte_interno.seguro_transporte`).
- `sinistro_aberto` marca seguro com sinistro em andamento. O acompanhamento do sinistro fica em `ocorrencia`, tipo `avaria`, `falta` ou `extravio`.
- A apólice fica em `anexo`.
- Um processo pode ter mais de uma linha (por embarque parcial ou por endosso): não crie unicidade.
- Casos do teste: comprador registra seguro `icc_a` contratado pela empresa (feliz); `contratado_por` fora da lista (recusa `23514`); `cobertura` fora do domínio (recusa); `vigencia_fim` anterior a `vigencia_inicio` (recusa); `premio` sem moeda (recusa); assistente insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] A tabela tem as 15 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 4 chaves estrangeiras do contrato, mais a de `tenant_id`.
- [ ] As restrições de lista, vigência e moeda recusam o dado inválido.
- [ ] A linha herda o `tenant_id` do processo.
- [ ] As quatro políticas existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select count(*) from pg_constraint
 where conrelid = 'public.seguro_carga'::regclass and contype = 'f';   -- 5 (4 do contrato + tenant_id)
```

**Não fazer**
- Não criar a trava de saída de etapa: é a E171.
- Não calcular prêmio nem percentual padrão de seguro: é parâmetro fiscal e motor de custo.
- Não criar lançamento de custo.

### E133 — Criar transporte_interno
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E041, E045, E063, E112
- **Contrato:** tabela `transporte_interno` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_transporte_interno.sql`, `supabase/rollbacks/<carimbo>_revert_transporte_interno.sql`, `supabase/tests/transporte_interno.test.sql`

**O que fazer**
1. Abra `### tabela: transporte_interno` no contrato e as "Regras comuns da fase".
2. Crie a tabela com as 19 colunas do contrato, as padrão e as de cancelamento.
3. Chaves estrangeiras: `processo_id`, `transportadora_id` (`parceiro`), `origem_id` (`local_logistico`), `destino_uf_id` (`uf`) e `comprovante_anexo_id` (`anexo`).
4. Restrições: `ck_transporte_interno_tipo` com `conteiner_cheio`, `carga_solta`, `transito_aduaneiro`, `aereo_nacional` (padrão `conteiner_cheio`); `ck_transporte_interno_status` (8 valores de `status_transporte`, padrão `a_contratar`); `ck_transporte_interno_entrega` com `status <> 'entregue' OR entrega_realizada IS NOT NULL`; `ck_transporte_interno_datas` com `entrega_realizada >= coleta_realizada` quando as duas existem; `ck_transporte_interno_contratado` com `status = 'a_contratar' OR status = 'cancelado' OR transportadora_id IS NOT NULL`; `valor >= 0` quando preenchido.
5. Índices: `(processo_id)`, `(transportadora_id)`, `(origem_id)`, `(destino_uf_id)`, `(comprovante_anexo_id)` e `(status)`.
6. Gatilhos padrão, `trg_fill_tenant_id_from_transporte_interno` com `fill_tenant_id_from_processo()` e `trg_transporte_interno_cancelamento` com `sincronizar_status_cancelado()` (regra comum 2).
7. RLS, `GRANT`, políticas do grupo G16, prova, reversão e teste.

**Detalhes que não podem faltar**
- É o registro do trecho do porto ao armazém. O frete rodoviário nacional é do Loggi: quando a integração existir, esta linha espelha a coleta de lá. O contrato não traz coluna para a chave do Loggi: a ligação fica em `vinculo_externo` (`sistema = 'loggi'`, `entidade_local = 'transporte_interno'`), não em coluna nova.
- `transito_aduaneiro` é a remoção da carga para outro recinto antes do desembaraço; os outros tipos acontecem depois da liberação.
- O manual trava a saída da etapa `liberacao` sem transporte contratado com seguro, e a da etapa `transporte` sem coleta realizada e entrega confirmada (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapas 11 e 12). As travas são da E171.
- `cte_numero` e `cte_chave` são texto, sem validação de formato: a pesquisa não traz o formato da chave.
- `placa` e `motorista` são dados operacionais da coleta. Não vão para link público.
- A devolução do contêiner vazio é de `conteiner.data_devolucao_vazio`, não desta tabela.
- Casos do teste: comprador registra transporte `a_contratar` sem transportadora (feliz); `status = 'contratado'` sem transportadora (recusa `23514`); `status = 'entregue'` sem `entrega_realizada` (recusa); entrega anterior à coleta (recusa); `tipo` fora da lista (recusa); coordenador grava `status = 'cancelado'` com motivo e `cancelado_em` fica preenchido; assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 19 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] Existem as 5 chaves estrangeiras do contrato, mais a de `tenant_id`.
- [ ] `destino_endereco` é obrigatório.
- [ ] Entregue sem data de entrega e contratado sem transportadora são recusados.
- [ ] As quatro políticas existem e o teste por papel passa.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select column_default from information_schema.columns
 where table_name = 'transporte_interno' and column_name in ('tipo','status') order by column_name;
-- 'a_contratar' (status) e 'conteiner_cheio' (tipo)
```

**Não fazer**
- Não criar coluna para chave do Loggi nem publicar evento de coleta: a integração é da E300.
- Não validar a chave do conhecimento de transporte.
- Não criar o recebimento: é a E134.

### E134 — Criar recebimento e recebimento_item
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E112, E119, E133
- **Contrato:** tabelas `recebimento` e `recebimento_item` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_recebimento.sql`, `supabase/rollbacks/<carimbo>_revert_recebimento.sql`, `supabase/tests/recebimento.test.sql`, `supabase/tests/recebimento_item.test.sql`

**O que fazer**
1. Abra as duas tabelas no contrato e as "Regras comuns da fase". As duas vão na mesma migração, `recebimento` primeiro.
2. Crie `recebimento` com as 13 colunas do contrato, as padrão e as de cancelamento. Chaves: `processo_id` e `transporte_id` (`transporte_interno`). `conferente_id` e `estoki_recebimento_id` ficam sem chave estrangeira.
3. Restrições de `recebimento`: `ck_recebimento_status` (4 valores de `status_recebimento`, padrão `aguardando`); `ck_recebimento_origem` com `manual`, `estoki` (padrão `manual`); `ck_recebimento_estoki` com `origem <> 'estoki' OR estoki_recebimento_id IS NOT NULL`; `ck_recebimento_conferido` com `status NOT IN ('conferido','conferido_com_divergencia') OR recebido_em IS NOT NULL`; `ck_recebimento_lacre` com `lacre_integro IS NULL OR lacre_conferido IS TRUE`.
4. Crie a função de gatilho `fill_tenant_id_from_recebimento()`, igual à da E112, lendo `recebimento` pelo `NEW.recebimento_id`.
5. Crie `recebimento_item` com as 9 colunas do contrato, as padrão e as de cancelamento. Declare `divergencia numeric(14,3) GENERATED ALWAYS AS (quantidade_recebida - quantidade_esperada) STORED`. Chaves: `recebimento_id` com `ON DELETE CASCADE`; `processo_item_id` e `foto_anexo_id` com `RESTRICT`.
6. Restrições de `recebimento_item`: `uq_recebimento_item_recebimento_processo_item` em `(recebimento_id, processo_item_id)`; quantidades não negativas; `ck_recebimento_item_partes` com `quantidade_recebida IS NULL OR coalesce(quantidade_avariada, 0) + coalesce(quantidade_fora_especificacao, 0) <= quantidade_recebida`.
7. Índices: `recebimento (processo_id)`, `(transporte_id)`, `(estoki_recebimento_id)` e `(status)`; `recebimento_item (processo_item_id)` e `(foto_anexo_id)`.
8. Gatilhos padrão nas duas; `trg_fill_tenant_id_from_recebimento` com `fill_tenant_id_from_processo()`; `trg_fill_tenant_id_from_recebimento_item` com `fill_tenant_id_from_recebimento()`.
9. RLS, `GRANT` e políticas do grupo G16 com assistente nas duas tabelas: inserção e alteração para `buyer`, `coordinator`, `admin` e `assistente`. Prova, reversão e os dois testes.

**Detalhes que não podem faltar**
- O recebimento físico é do Estoki. Sem a integração, a conferência é lançada na tela do Comex (`origem = 'manual'`); com ela, a linha é espelho do que o Estoki conferiu (`origem = 'estoki'`, com `estoki_recebimento_id`). O modo vem do parâmetro `recebimento_modo` de `configuracao_sistema` (decisão D-07).
- O espelho é gravado pelo tratador de eventos (`eventos_tratador_do_sistema`, E295, evento `recebimento.conferido`), idempotente pelo identificador do evento. Não crie unicidade em `estoki_recebimento_id`.
- `divergencia` negativa é falta; positiva é sobra; nula enquanto não se contou.
- `fotos_anexo_ids` é lista de `anexo.id`, sem chave estrangeira; cada item tem a sua foto em `foto_anexo_id`.
- O manual pede lacre conferido, contagem contra o packing list, avarias fotografadas e entrada no estoque (`plano/05_MANUAL_DA_IMPORTACAO.md`, etapa 13). A tela é usada no celular, no armazém: por isso assistente grava.
- `processo_item.quantidade_recebida` e `pedido_item.quantidade_recebida` são atualizadas pelos gatilhos de saldo da E177, não aqui.
- Casos do teste: assistente abre recebimento e lança item com esperado 1000 e recebido 980 (feliz, `divergencia = -20.000`); item sem contagem tem `divergencia` nula; avariado 990 com recebido 980 (recusa `23514`); mesmo item duas vezes no recebimento (recusa `23505`); `origem = 'estoki'` sem a chave (recusa); `status = 'conferido'` sem `recebido_em` (recusa); leitor insere (recusa `42501`); o item herda o `tenant_id` do recebimento.

**Pronto quando**
- [ ] `recebimento` tem as 13 colunas do contrato e `recebimento_item` as 9, na ordem, com as padrão e as de cancelamento.
- [ ] `divergencia` é coluna gerada.
- [ ] O par recebimento e item do processo é único.
- [ ] Assistente insere e altera nas duas tabelas; leitor só lê.
- [ ] `fill_tenant_id_from_recebimento()` existe e o item herda a empresa.
- [ ] As duas tabelas têm quatro políticas cada.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select tablename, count(*) from pg_policies
 where tablename in ('recebimento','recebimento_item') group by 1 order by 1;   -- 4 e 4
select is_generated from information_schema.columns
 where table_name = 'recebimento_item' and column_name = 'divergencia';         -- ALWAYS
```

**Não fazer**
- Não criar o tratador do evento `recebimento.conferido` (E295) nem publicar `importacao.chegada_prevista` (E293).
- Não atualizar quantidades de `processo_item` ou `pedido_item` por gatilho desta etapa.
- Não abrir reclamação ao fornecedor automaticamente.

### E135 — Criar indice_frete
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E091
- **Contrato:** tabela `indice_frete` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_indice_frete.sql`, `supabase/rollbacks/<carimbo>_revert_indice_frete.sql`, `supabase/tests/indice_frete.test.sql`

**O que fazer**
1. Abra `### tabela: indice_frete` no contrato e as "Regras comuns da fase".
2. Crie a tabela como `[PADRAO SEM TENANT]`: as 6 colunas do contrato, as padrão sem `tenant_id` e as de cancelamento.
3. Chave estrangeira: `fonte_id` para `fonte_dados`.
4. Restrições: `uq_indice_frete_codigo_data` em `(codigo, data)`; `ck_indice_frete_codigo` com `codigo ~ '^[A-Z][A-Z0-9_]*$'`; `ck_indice_frete_valor` com `valor >= 0`.
5. Índices: `(fonte_id)` e `(data DESC)`. A busca por código e período usa o índice da restrição única.
6. Ligue só o gatilho `trg_indice_frete_updated_at`.
7. RLS, `GRANT` e três políticas do grupo G16, sem a de empresa: leitura com `USING (true)` para `authenticated`; inserção e alteração com os papéis do G16. Prova, reversão e teste.

**Detalhes que não podem faltar**
- É a série histórica de índices públicos de frete, para a tela dizer se o momento é caro ou barato para embarcar.
- O que existe de graça, segundo `pesquisa/07_fontes_gratuitas_e_apis.md`, item D6: o CCFI, com a rota América do Sul, e o SCFI composto. A rota Xangai–Santos do SCFI vem vazia sem login; FBX e Drewry WCI ficam só como consulta manual. Os códigos gravados e a unidade de cada um são definidos pelo conector `fonte-indice-frete` (E248), não por esta etapa.
- O conector grava com `service_role`. A série é pública e serve a todas as empresas: por isso a tabela não tem `tenant_id`.
- Regravar o mesmo índice na mesma data é atualização: o conector usa `ON CONFLICT (codigo, data) DO UPDATE`.
- `unidade` é texto livre (`USD/TEU`, `USD/FEU`, `pontos`). `rota` é opcional.
- Pessoa também pode lançar valor à mão (comprador, coordenador, administrador), para índice sem conector.
- Casos do teste: comprador lança `CCFI` em uma data (feliz); mesmo código e data de novo (recusa `23505`); `valor` negativo (recusa `23514`); `codigo` em minúsculas (recusa); assistente insere (recusa `42501`); leitor lê.

**Pronto quando**
- [ ] A tabela tem as 6 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] O par código e data é único.
- [ ] Valor negativo é recusado.
- [ ] A tabela não tem `tenant_id`, tem três políticas e o teste por papel passa.
- [ ] A tabela está vazia depois de `supabase db reset`.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select pg_get_constraintdef(oid) from pg_constraint where conname = 'uq_indice_frete_codigo_data';
-- UNIQUE (codigo, data)
```

**Não fazer**
- Não criar o conector nem agendar rotina: é a E248.
- Não carregar valores de exemplo.
- Não acrescentar `tenant_id`.

### E136 — Criar escala_navio
- **Fase:** F08 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E045, E091
- **Contrato:** tabela `escala_navio` (`plano/contrato/dados_07_logistica.md`); grupo G16 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_escala_navio.sql`, `supabase/rollbacks/<carimbo>_revert_escala_navio.sql`, `supabase/tests/escala_navio.test.sql`

**O que fazer**
1. Abra `### tabela: escala_navio` no contrato e as "Regras comuns da fase".
2. Crie a tabela como `[PADRAO SEM TENANT]`: as 12 colunas do contrato, as padrão sem `tenant_id` e as de cancelamento.
3. Chaves estrangeiras: `local_id` para `local_logistico`; `fonte_id` para `fonte_dados`.
4. Crie a função `escala_navio_normalizar()` e o gatilho `trg_escala_navio_normaliza` (`BEFORE INSERT OR UPDATE OF navio, viagem`): `navio := upper(btrim(navio))`; `viagem := nullif(upper(btrim(viagem)), '')`.
5. Restrições: `uq_escala_navio_local_navio_viagem` como `UNIQUE NULLS NOT DISTINCT (local_id, navio, viagem)`; `ck_escala_navio_navio` com `btrim(navio) <> ''`; `ck_escala_navio_saida` com `saida_prevista >= chegada_prevista` quando as duas existem.
6. Índices: `(local_id, chegada_prevista)`, `(navio)` e `(fonte_id)`.
7. Ligue só o gatilho `trg_escala_navio_updated_at`.
8. RLS, `GRANT` e três políticas do grupo G16, sem a de empresa: leitura com `USING (true)` para `authenticated`; inserção e alteração com os papéis do G16. Prova, reversão e teste.

**Detalhes que não podem faltar**
- É a programação pública de navios nos portos de destino. A tela `/cadastros/locais` mostra na ficha do porto, e o usuário compara com o navio do embarque.
- `viagem` pode ser nula. Com `NULLS NOT DISTINCT` (sintaxe do Postgres 15 em diante), duas linhas do mesmo navio no mesmo porto sem viagem são tratadas como a mesma escala. Sem isso a restrição única não pegaria. Se o banco local recusar a sintaxe, pare e registre em `PROGRESSO.md`.
- Fontes possíveis, segundo a pesquisa: a programação da Logcomex (`GET /api/v3/vessel-schedule`, com `vessel`, `voyage`, `shipownerName`, `portCode`, `currentEta` e `currentEtd`: `pesquisa/01b_logcomex_api_referencia.md`, seção 2.7) e as páginas dos portos (`pesquisa/07_fontes_gratuitas_e_apis.md`, item A18: Santos e Paranaguá testados; Itapoá e Portonave NÃO VERIFICADO). Nenhuma função de borda do contrato grava nesta tabela: até existir conector, a entrada é manual.
- `armador_bruto` é o nome como veio da fonte, sem ligação com `parceiro`. `situacao` é texto livre da fonte.
- A programação é pública e serve a todas as empresas: a tabela não tem `tenant_id`.
- `atracacao_real` preenchida é dado útil para conferir o início do free time do embarque, mas esta tabela não atualiza `embarque`.
- Casos do teste: comprador lança escala com viagem (feliz, `navio` gravado em maiúsculas); mesma escala de novo (recusa `23505`); duas escalas do mesmo navio e porto com `viagem` nula (a segunda é recusada, `23505`); `navio` só com espaços (recusa `23514`); saída antes da chegada (recusa); assistente insere (recusa `42501`).

**Pronto quando**
- [ ] A tabela tem as 12 colunas do contrato na ordem, as padrão e as de cancelamento.
- [ ] A restrição única trata `viagem` nula como igual.
- [ ] `navio` e `viagem` são gravados em maiúsculas e sem espaços nas pontas.
- [ ] A tabela não tem `tenant_id`, tem três políticas e o teste por papel passa.
- [ ] A tabela está vazia depois de `supabase db reset`.

**Como verificar**
`supabase db reset` e `npm run teste:banco`. No banco local:
```sql
select pg_get_constraintdef(oid) from pg_constraint where conname = 'uq_escala_navio_local_navio_viagem';
-- UNIQUE NULLS NOT DISTINCT (local_id, navio, viagem)
```

**Não fazer**
- Não criar conector nem leitura de página de porto: não há função de borda no contrato para isso.
- Não ligar a escala ao embarque por chave nem atualizar `embarque` por gatilho.
- Não carregar escalas de exemplo.

## Anotações de quem escreveu a fase

Só o que segue em aberto; o executor relata na PR.

- E129: um evento cancelado continua ocupando o `hash_evento`; relançar o mesmo evento exige mudar algum campo do hash (por exemplo, o local).
- E133: `transporte_interno` não tem coluna para a chave da coleta do Loggi; a etapa manda usar `vinculo_externo`.
- E136: nenhuma função de borda de `integracoes.md` grava em `escala_navio`, e o roteiro não tem etapa de conector para ela; até lá a entrada é manual.
