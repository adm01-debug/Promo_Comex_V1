# F12 — Banco: chaves tardias, funções, gatilhos e visões (E167–E196)

Nesta fase as regras de negócio viram função do banco. Antes dela precisam existir todas as tabelas (F01 a F11). No fim, qualquer tela ou função de borda consegue conduzir um processo inteiro chamando só funções, e as visões entregam o que as telas leem. Confira a fase com `npm run teste:banco`.

Contrato desta fase: `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/regras_complementares.md`, `plano/contrato/codigos_de_erro.md`, `plano/contrato/permissoes.md`, `plano/contrato/fks_tardias.md`.

## Regras comuns da fase

Valem para toda etapa. Cada etapa descreve só o que é próprio dela.

1. **Assinatura.** Igual à do contrato, inclusive o nome dos parâmetros: a tela chama por nome (`supabase.rpc`). Como o nome do parâmetro repete nome de coluna, comece o corpo com `#variable_conflict use_variable`, qualifique toda coluna com o apelido da tabela e, em `INSERT`, use `ON CONFLICT ON CONSTRAINT <nome>` em vez da lista de colunas (com índice único parcial, que não é restrição, deixe o parâmetro com nome diferente em uma função interna `p_...`).
2. **Segurança.** Função que grava é `SECURITY DEFINER` com `SET search_path = public, pg_temp`; `pgcrypto`, `unaccent` e `pg_trgm` são chamados com o esquema em que a E016 instalou a extensão. `REVOKE ALL FROM PUBLIC, anon, authenticated`; depois `GRANT EXECUTE` a `service_role` e, só nas funções das linhas de papel da regra 4, a `authenticated`.
3. **Erros.** Use a função interna `erro_comex(p_codigo, p_mensagem, p_lista jsonb)`, criada na E168: `RAISE EXCEPTION` com `MESSAGE`, `DETAIL = <código CX>` e `HINT = p_lista::text` quando houver lista. `ERRCODE` é `42501` nos códigos de permissão (`CX000`, `CX022`, `CX072`, `CX080`, `CX082`, `CX089`, `CX121`) e `P0001` nos demais. Códigos e mensagens são os de `codigos_de_erro.md`. O teste confere o código com `testes.erro_cx(<comando>)`, também da E168, que executa o comando e devolve o `DETAIL`.
4. **Quem chama.** Primeira linha: `exigir_papel(<papéis>, <tenant_id da linha>)`, função interna da E168. Ela levanta `CX000` quando o usuário não tem um dos papéis ou quando `tenant_in_my_group` é falso. Passa sem conferir em dois casos: não há usuário na sessão (rotina, função de borda com `service_role`) ou `current_setting('comex.chamada_interna', true) = 'on'`. Função que chama outra liga essa variável com `set_config(..., 'on', true)` antes e devolve o valor anterior depois: assim o assistente lança um evento de rastreio e o marco é gravado, sem que ele possa chamar `registrar_marco` direto.

| Papéis | Funções |
| --- | --- |
| todos os sete | `seguir_processo`, `validar_saida_etapa`, `radar_saldo`, `usuario_pode_exportar`, `busca_global`, `painel_indicadores`, `tamanho_amostra_aql` |
| todos menos leitor | `registrar_atividade`, `calcular_saude_processo`, `reconhecer_alerta`, `resolver_alerta`, `atribuir_alerta`, `adiar_alerta` (alerta crítico: coordenador, diretor, administrador), `converter_alerta_em_ocorrencia` |
| comprador, coordenador, administrador, assistente, financeiro | `marcar_checklist_item`, `adicionar_item_checklist`, `atribuir_item_checklist` |
| comprador, coordenador, administrador, assistente | `registrar_evento_rastreio`, `confirmar_recebimento` |
| comprador, coordenador, administrador | `mover_processo_etapa` (com `forcar`: coordenador, diretor, administrador), `instanciar_checklist_etapa`, `registrar_marco`, `recalcular_previsoes_processo`, `pausar_processo`, `retomar_processo`, `criar_processo`, `duplicar_processo`, `criar_processo_de_cotacao`, `criar_processo_de_simulacao`, `criar_pedido`, `alocar_item_pedido`, `criar_embarque`, `calcular_free_time`, `executar_conferencia_cruzada`, `verificar_conformidade_produto`, `verificar_conformidade_processo`, `sugerir_riscos_processo`, `decidir_inspecao` (ressalva depois de reprovação: coordenador, diretor, administrador), `resolver_entidade`, `desfazer_resolucao`, `consolidar_relacoes_comerciais`, `comparar_periodos_importador`, `recalcular_classe_fornecedor`, `gerar_evidencias_automaticas`, `importar_lista_sourcing`, `promover_item_lista`, `pontuar_cotacoes`, `aplicar_verificacao`, `concluir_verificacao`, `enviar_rfq`, `registrar_resposta_cotacao`, `escolher_cotacao`, `criar_link_publico` |
| coordenador, administrador | `cancelar_processo`, `cancelar_pedido`, `mesclar_fornecedores`, `licao_virar_item`, `testar_regra_alerta`; `revogar_link_publico` (e quem criou o link) |
| comprador, coordenador, financeiro, administrador | `gerar_parcelas_pedido`, `recalcular_saldo_pedido`, `cumprir_condicao_pagamento`, `confirmar_pagamento_fornecedor`, `propor_dado_bancario`, `registrar_declaracao`, `importar_custos_simulacao` |
| financeiro, administrador | `cancelar_pagamento`, `verificar_dado_bancario`, `registrar_envio_pagamento`, `vincular_cambio_pagamento`, `aprovar_numerario`, `registrar_pagamento_numerario`, `conferir_prestacao_contas`, `aprovar_despesa_parceiro`, `ratear_custos_processo`, `fechar_processo` |
| financeiro, diretor, administrador | `liberar_pagamento`, `fornecedor_dado_bancario_ler`, `desativar_dado_bancario` |
| diretor | `registrar_excecao_titular` |
| comprador, coordenador, financeiro, diretor, administrador | `gravar_resultado_simulacao` |
| coordenador, diretor, administrador | `registrar_decisao` |
| administrador | `reenviar_evento` |
| só `service_role` ou outra função | `gerar_codigo`, `avancar_processo_por_evento`, `processar_itens_brutos`, `validar_link_publico`, `registrar_alteracao_dado_bancario`, `rotina_*` e toda função interna desta fase |

   `registrar_nova_vigencia` confere pelo grupo da tabela pedida (E185).
5. **Trava e atividade.** Quem confere saldo, quantidade ou situação lê a linha com `SELECT ... FOR UPDATE` antes de conferir. Quem grava chama `registrar_atividade` (E169).
6. **Variáveis de sessão**, sempre com `set_config(<nome>, 'on', true)` antes do `UPDATE` e `'off'` depois: `comex.mover_etapa` (muda `etapa_id` e `etapa_desde`, E112), `comex.calcular_saude` (`saude` e `saude_motivos`, E112), `comex.decidir_financeiro` (situação de numerário, prestação, despesa e pagamento, E142 e E182).
7. **Alerta por evento.** Quando a etapa diz "abra o alerta X", chame a função interna `abrir_alerta` (E169). `regra_alerta` só é carregada na E217: sem a regra, ou com ela desligada, a função devolve nulo e nada quebra. O teste insere a regra de que precisa. O mesmo vale para `custo_categoria`, `documento_tipo`, `kanban_etapa` e `marco_tipo`: o teste cria as próprias linhas.
8. **Evento do ecossistema.** Só seis tipos saem das funções, por `eventos_publicar(<tipo>, 'comex', <dados>, <ids>, <chave>, 1)`, na mesma transação; os outros saem por gatilho na E293. `ids` leva `comex_processo_id` (e `comex_pagamento_id` ou `comex_numerario_id`); `dados`, só códigos, datas e números sem valor em dinheiro nem conta. Sem destino ativo a função devolve `sem_destino_ativo` e nada quebra.

| Tipo | Função | Chave (`plano/contrato/integracoes.md`, seção 5.3) |
| --- | --- | --- |
| `importacao.aberta` | `criar_processo` que nasce `ativo`; `mover_processo_etapa` que tira do rascunho | `importacao:<id>:aberta` |
| `importacao.etapa_alterada` | `mover_processo_etapa`, `avancar_processo_por_evento` | `importacao:<id>:etapa:<código da etapa nova>:<número de linhas do histórico, contando a nova>` |
| `importacao.cancelada` | `cancelar_processo` | `importacao:<id>:cancelada` |
| `pagamento_exterior.suspenso` | gatilho da conta (E182), `cancelar_pagamento`, `cancelar_processo`, `cancelar_pedido`, `registrar_envio_pagamento` | `pagamento_exterior:<id>:suspenso:<quantas vezes o pagamento já foi liberado>` |
| `numerario.aprovado` | `aprovar_numerario` | `numerario:<id>:aprovado` |
| `importacao.encerrada` | `fechar_processo` | `importacao:<id>:encerrada` |

9. **Função que só ganha corpo depois.** Algumas funções se chamam em círculo ou chamam outra de etapa posterior. Quem chama primeiro cria a versão provisória, com a assinatura final, sem efeito e com o comentário "provisória: corpo na E...", e a etapa dona troca por `CREATE OR REPLACE`. O teste do efeito fica na etapa dona.

| Função | Provisória na | Corpo na |
| --- | --- | --- |
| `registrar_marco` | E172 | E173 |
| `calcular_saude_processo` (devolve a `saude` atual) | E172 | E174 |
| `reavaliar_alertas_processo(p_processo_id uuid) → void` (interna) | E173 | E191 |
| `calcular_free_time` | E174 | E178 |
| `verificar_conformidade_processo` (devolve `{}`) | E175 | E180 |
| `sugerir_riscos_processo` (devolve 0) | E175 | E181 |

10. **Teste.** Além do que a etapa pede: um caso feliz, uma recusa por código de erro e a chamada por um papel fora da linha da regra 4. Onde a etapa fala em duas pessoas ao mesmo tempo, o pgTAP não alcança, porque roda em uma transação: faça com dois `psql` no banco local (o primeiro com `BEGIN` e sem `COMMIT`, o segundo espera) e cole a saída na PR.
11. **Hoje** é `(now() AT TIME ZONE 'America/Sao_Paulo')::date`. **Dólar do dia** é a `taxa_venda` de `cotacao_moeda` (`bcb_ptax`, `fechamento`) na data ou na mais recente dos 5 dias anteriores.

### E167 — Criar as chaves estrangeiras tardias listadas em fks_tardias.md
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E166
- **Contrato:** `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_chaves_estrangeiras_tardias.sql`, `supabase/rollbacks/<carimbo>_revert_chaves_estrangeiras_tardias.sql`, `supabase/tests/chaves_estrangeiras_tardias.test.sql`

**O que fazer**
1. Abra `plano/contrato/fks_tardias.md` e crie uma restrição por linha, na ordem do arquivo, com o nome `fk_<tabela>_<coluna>`.
2. Para cada uma: `ALTER TABLE ... ADD CONSTRAINT ... NOT VALID` e, em seguida, `VALIDATE CONSTRAINT`.
3. Crie índice na coluna de origem quando ainda não existir.
4. No bloco `DO` de prova, conte em `pg_constraint` as restrições criadas e compare com o total do arquivo.

**Detalhes que não podem faltar**
- `ON DELETE RESTRICT` em todas: dado de negócio não é apagado.
- A migração é idempotente: confira a existência da restrição antes de criar.
- Se `VALIDATE` falhar em banco com dado, a migração para e mostra a tabela; não apague linha para passar.
- `anexo`, `processo_documento` e as demais tabelas de destino já existem: a E166 é a última etapa de tabela. As etapas seguintes dependem desta e, por ela, de todas as tabelas das F01 a F11.

**Pronto quando**
- [ ] Total de restrições criadas igual ao total de `fks_tardias.md`.
- [ ] Todas com `convalidated = true`.
- [ ] Toda coluna de origem tem índice.
- [ ] Rodar a migração duas vezes não dá erro.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, insira uma linha com id inexistente em cada uma de três tabelas da lista e espere o erro `23503`; a mesma linha com id existente entra.

**Não fazer**
- Não mude coluna de tabela: se faltar coluna, a correção é na etapa da tabela.

### E168 — Criar gerar_codigo e os gatilhos de código automático nas tabelas com coluna codigo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E060, E109, E111, E163, E167
- **Contrato:** `gerar_codigo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_gerar_codigo.sql`, `supabase/rollbacks/<carimbo>_revert_gerar_codigo.sql`, `supabase/tests/gerar_codigo.test.sql`, `supabase/tests/00000_auxiliares.sql`

**O que fazer**
1. Crie as funções internas da fase: `erro_comex` (regra comum 3) e `exigir_papel(p_papeis app_role[], p_tenant_id uuid)` (regra comum 4). Em `supabase/tests/00000_auxiliares.sql`, acrescente `testes.erro_cx(p_comando text) returns text`, que executa o comando, captura a exceção com `GET STACKED DIAGNOSTICS` e devolve o `DETAIL` (ou nulo, se não houve erro).
2. Crie a tabela de apoio `codigo_sequencia (tenant_id uuid, prefixo text, ano smallint, ultimo bigint)`, com `uq_codigo_sequencia` `UNIQUE NULLS NOT DISTINCT (tenant_id, prefixo, ano)`, RLS ligada e nenhuma política (infraestrutura). `tenant_id` nulo serve a `risco_catalogo`, que não tem empresa; `ano` nulo, aos códigos sem ano.
3. Crie a função interna `gerar_codigo_da_empresa(p_prefixo text, p_tenant_id uuid)`: `INSERT ... ON CONFLICT ON CONSTRAINT uq_codigo_sequencia DO UPDATE SET ultimo = codigo_sequencia.ultimo + 1 RETURNING ultimo`, e monte o texto pela tabela de "Detalhes". `gerar_codigo(prefixo text)` só a chama com `current_tenant_id()`.
4. Crie a função de gatilho `preencher_codigo()`, que recebe o prefixo como argumento e preenche `NEW.codigo` só quando vier nulo ou vazio, com o `tenant_id` da linha. Ligue-a nas 18 tabelas de "Detalhes" com o gatilho `z_gerar_codigo` (`BEFORE INSERT`).

**Detalhes que não podem faltar**
- Prefixos com ano, `PREFIXO-AAAA-0001`: `IMP` `processo_importacao`, `PO` `pedido_exterior`, `OCO` `ocorrencia`, `REC` `reclamacao_fornecedor`, `RFQ` `rfq`, `AMO` `amostra`, `INS` `inspecao`, `FRT` `cotacao_frete`, `NUM` `numerario`, `PAG` `pagamento_exterior`, `CAM` `contrato_cambio`, `SIM` `simulacao_custo`, `CMP` `simulacao_comparacao`.
- Prefixos sem ano: `FOR` `fornecedor_exterior`, `PRD` `produto` e `RSC` `risco_catalogo`, com seis dígitos (`FOR-000001`); `DEC` `decisao_registro` e `IMPN` `importador_nacional`, com quatro (`DEC-0001`), como nos comentários do contrato. Outro prefixo: `CX001`.
- O nome do gatilho começa por `z_` de propósito: o Postgres dispara gatilhos em ordem alfabética, e o código precisa do `tenant_id` que `a_fill_tenant_id` e `trg_fill_tenant_id_from_*` preenchem antes.
- O ano é o de Brasília, não o do instante em UTC.
- A linha da sequência fica travada até o fim da transação: não há código repetido; transação desfeita também desfaz o número.
- Tabela de catálogo com `codigo` semântico (`kanban_etapa`, `kanban_etapa_item_modelo`, `marco_tipo`, `regra_alerta`, `custo_categoria`, `documento_tipo`, `beneficio_fiscal_uf`, `regime_tributario`, `fonte_dados`, `verificacao_modelo`, `modelo_mensagem`, `indice_frete`) não recebe gatilho.
- Erros: `CX001` em `gerar_codigo` ("Prefixo de código desconhecido.").

**Pronto quando**
- [ ] Duas inserções seguidas geram números consecutivos.
- [ ] Fornecedor sai `FOR-000001`; processo, `IMP-AAAA-0001`.
- [ ] Empresas diferentes têm numeração própria, inclusive em linha gravada por `service_role` sem sessão.
- [ ] Os 18 gatilhos `z_gerar_codigo` existem e o código gerado passa no `CHECK` de cada tabela.
- [ ] `exigir_papel` recusa papel fora da lista com `CX000` e empresa de outro grupo; sem usuário na sessão, passa.
- [ ] Código informado à mão é respeitado.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, insira uma linha em cada uma das 18 tabelas sem `codigo` e confira o formato. Com dois `psql` (regra comum 10), insira em paralelo e confira que os códigos não se repetem.

**Não fazer**
- Não reaproveite número de registro cancelado.

### E169 — Criar registrar_atividade e os gatilhos de atividade nas tabelas principais
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E036, E071, E081, E088, E112, E117, E121, E123, E127, E138, E147, E163, E164, E167, E168
- **Contrato:** `registrar_atividade` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_atividade.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_atividade.sql`, `supabase/tests/registrar_atividade.test.sql`

**O que fazer**
1. Crie `registrar_atividade(entidade_tipo, entidade_id, tipo, titulo, detalhe)`, que insere em `atividade` com o usuário da sessão. Confira que `entidade_tipo` é tabela de `public` com `id` (senão `CX002`) e leia dela, com `EXECUTE format('... %I ...')`, o `tenant_id` e o `processo_id`, quando existirem; para `processo_importacao`, `processo_id` é o próprio `id`; entidade sem empresa usa `current_tenant_id()` ou `empresa_padrao_rotinas`.
2. Leia `detalhe->>'origem'` e `detalhe->>'ator_externo'`; com usuário na sessão a origem é sempre `tela`; sem usuário, a de `detalhe`, se for do domínio, ou `rotina`. As duas chaves saem do `detalhe` gravado.
3. Crie a função de gatilho `registrar_atividade_auto()`, que grava `criado`, `alterado` (com a lista das colunas mudadas) e `cancelado`.
4. Ligue o gatilho em `processo_importacao`, `pedido_exterior`, `embarque`, `processo_documento`, `pagamento_exterior`, `declaracao_importacao`, `ocorrencia`, `fornecedor_exterior`, `rfq` e `inspecao`. O gatilho é `AFTER INSERT OR UPDATE` e se chama `trg_<tabela>_atividade`.
5. Crie a função interna `abrir_alerta(p_codigo text, p_entidade_tipo text, p_entidade_id uuid, p_processo_id uuid, p_limiar text, p_titulo text, p_mensagem text, p_dados jsonb, p_vence_em timestamptz, p_severidade text) returns uuid`: ache a regra ativa pelo `codigo` na empresa da entidade (sem regra, devolva nulo); monte `chave_dedup = '<codigo>|<entidade_tipo>:<id>|<limiar>'`; insira com `ON CONFLICT (chave_dedup) DO NOTHING`, com a severidade recebida ou a da regra e o responsável do processo; se a regra tem `cria_ocorrencia` e há processo, abra a `ocorrencia` com `detectada_por = 'regra'` e ligue `ocorrencia_id`. Devolve o `id` novo, ou o existente quando a chave já existe.

**Detalhes que não podem faltar**
- Nunca grave conta bancária, token nem valor de pagamento no texto da atividade: `atividade` é lida por todos da empresa.
- Mudança só de coluna calculada (`saude`, `pendencias_abertas`, `alertas_abertos`, `updated_at`) não gera atividade.
- `tipo` e `origem` seguem os domínios `tipo_atividade` e `origem_atividade`.
- Erros: `CX002` em `registrar_atividade` ("Tipo de entidade não reconhecido.").
- `abrir_alerta` não envia nada: a notificação sai na rodada seguinte de `rotina_avaliar_alertas` (E191), que junta os avisos por pessoa e por processo.
- Tipo da ocorrência aberta por alerta: o de mesmo sentido no domínio `tipo_ocorrencia` (`PRODUCAO_ATRASADA` → `atraso_producao`, `INSPECAO_REPROVADA` → `reprovacao_qualidade`, `DIVERGENCIA_DOCUMENTAL` → `divergencia_documental`, `CARGA_ROLADA` → `rolagem_de_embarque`, `FREE_TIME_VENCIDO` → `demurrage`, `DADO_BANCARIO_ALTERADO` → `alteracao_dados_bancarios`, `CANAL_NAO_VERDE` → `canal_amarelo`, `canal_vermelho` ou `canal_cinza`); sem correspondente, `outro`.
- `chave_dedup` é única no banco inteiro, e não colide entre empresas porque leva o `id` da entidade.
- O gatilho automático não roda para mudança só de `etapa_id`: a atividade `etapa_mudou` é gravada pela E172.

**Pronto quando**
- [ ] Criar, alterar e cancelar um processo geram três linhas.
- [ ] Alterar só `saude` não gera linha.
- [ ] `authenticated` não consegue inserir direto em `atividade`.
- [ ] Linha criada por rotina aparece com origem `rotina`.
- [ ] `abrir_alerta` duas vezes com o mesmo limiar cria uma linha; sem a regra, devolve nulo sem erro.
- [ ] `entidade_tipo` desconhecido dá `CX002`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, altere o título de um processo e consulte `select tipo, titulo from atividade order by created_at desc limit 1`.

**Não fazer**
- Não substitua a trilha de `audit_logs`, que é da E026 e da E205.

### E170 — Criar instanciar_checklist_etapa e marcar_checklist_item
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E110, E112, E115, E165, E167, E168, E169
- **Contrato:** `instanciar_checklist_etapa`, `marcar_checklist_item`, `adicionar_item_checklist`, `atribuir_item_checklist`, `licao_virar_item` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_instanciar_checklist_etapa.sql`, `supabase/rollbacks/<carimbo>_revert_instanciar_checklist_etapa.sql`, `supabase/tests/instanciar_checklist_etapa.test.sql`

**O que fazer**
1. Crie a função interna `avaliar_condicao_item(processo_id, condicao)`, com um caso por valor do domínio `condicao_item_checklist`, exatamente como o domínio descreve.
2. Crie `instanciar_checklist_etapa`: percorra `kanban_etapa_item_modelo` ativo da etapa e insira em `processo_checklist_item` o item em que valem juntos `aplica_modais`, `aplica_modalidades` e `condicao`.
3. Insira com `ON CONFLICT DO NOTHING`, que respeita o índice único parcial da E115; copie `codigo`, `ordem`, `titulo`, `tipo`, `obrigatorio` e `papel_responsavel`; `prazo` é hoje mais `prazo_dias_na_etapa`; `responsavel_id` é o `usuario_id` do `processo_participante` com aquele papel ou, na falta, o do processo. Devolva quantos itens entraram; item pendente cuja condição deixou de valer vira `nao_se_aplica`; o que voltou a valer volta a `pendente`.
4. Crie `marcar_checklist_item`, `atribuir_item_checklist`, `adicionar_item_checklist` e `licao_virar_item`, conforme os blocos do contrato.
5. Crie em `processo_importacao` o gatilho `trg_processo_importacao_lista` (`AFTER UPDATE OF modal, modalidade, tipo_compra`), que chama `instanciar_checklist_etapa` da etapa atual quando um dos três mudou. Pedido com `pct_sinal`, gatilho ou `exige_inspecao` alterado, `licenca` com `bloqueia_embarque` alterado e `inspecao` com status alterado fazem o mesmo para os processos ligados.
6. Depois de cada gravação, atualize `processo_importacao.pendencias_abertas` com os obrigatórios pendentes da etapa atual e das anteriores.

**Detalhes que não podem faltar**
- Vetor vazio em `aplica_modais` ou `aplica_modalidades` quer dizer todos.
- Dispensar item obrigatório exige motivo e papel comprador, coordenador ou administrador: assistente e financeiro concluem, mas não dispensam obrigatório.
- Item `documento` só fica feito com documento aprovado; item `pagamento`, com pagamento enviado; item `automatico` não é marcado à mão.
- Item já `feito` nunca é reaberto pela instanciação.
- Avulso recebe `modelo_item_id` nulo e pode repetir título.
- Erros: `CX010` em `marcar_checklist_item` ("Item obrigatório só pode ser dispensado com motivo."); `CX011` em `marcar_checklist_item` ("Falta a evidência deste item: documento aprovado ou pagamento enviado.").
- `marcar_checklist_item`: `status` aceita `feito`, `dispensado` e `pendente` (reabrir). Feito grava `feito_por` e `feito_em`; reabrir limpa os dois e o motivo; na dispensa, `observacao` vai para `motivo_dispensa`. Anexo informado vai para `anexo_id`.
- Evidência por tipo: `documento`, há `processo_documento` do processo com aquele `documento_tipo_id` em `aprovado`, e o `documento_id` é gravado; `pagamento`, há `pagamento_exterior` do processo ou do pedido, do tipo `sinal` ou `saldo` conforme a etapa, em `enviado` ou `confirmado_pelo_fornecedor`; `campo_preenchido`, a coluna de `campo_referencia` da linha do processo não é nula nem falsa; `verificacao`, há `verificacao_execucao` `concluida` do modelo para o processo, o pedido ou o fornecedor dele; `aprovacao` e `manual`, basta marcar.
- `campo_referencia` é lido com `format('%I.%I')`, só de tabela com `processo_id` ou ligada a ele por `embarque_id` ou pelo pedido: `processo_importacao`, `embarque`, `conteiner` (todos os contêineres), `declaracao_importacao`, `transporte_interno`, `recebimento` e `pedido_exterior`.
- `licao_virar_item`: `dados` traz `titulo` e, se quiser, `codigo`, `tipo`, `obrigatorio`, `ajuda_md` e `papel_responsavel`; `ordem` é a última mais 1.
- `pendencias_abertas` conta `status` em `pendente` ou `bloqueado`, não cancelados. Crie a função interna `contar_pendencias_processo(p_processo_id)`, que as outras etapas usam.

**Pronto quando**
- [ ] Processo aéreo não recebe item de contêiner.
- [ ] Recompra recebe o item de recompra e não os de primeira compra.
- [ ] Chamar duas vezes não duplica.
- [ ] Dispensa de obrigatório sem motivo é recusada.
- [ ] Trocar o modal de marítimo para aéreo tira os itens de contêiner pendentes (`nao_se_aplica`) e mantém os feitos.
- [ ] `pendencias_abertas` confere com a contagem.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie três processos (marítimo com sinal, aéreo sem sinal, recompra) e compare as listas com o esperado. As linhas de `kanban_etapa` e `kanban_etapa_item_modelo` são do teste, com uma de cada condição: a carga do manual é da E216.

**Não fazer**
- Não mova o processo de etapa aqui (E172).

### E171 — Criar validar_saida_etapa
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E088, E121, E127, E137, E147, E167, E168, E170
- **Contrato:** `validar_saida_etapa` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_validar_saida_etapa.sql`, `supabase/rollbacks/<carimbo>_revert_validar_saida_etapa.sql`, `supabase/tests/validar_saida_etapa.test.sql`

**O que fazer**
1. Crie `validar_saida_etapa(processo_id)`, `STABLE SECURITY DEFINER`, somente leitura.
2. Junte as pendências: itens obrigatórios `pendente` ou `bloqueado` da etapa atual e das de ordem menor; documentos exigidos não aprovados; pagamentos condicionados da etapa; inspeção reprovada sem decisão; `licenca` com `bloqueia_embarque` não deferida quando a etapa é `embarque`.
3. Monte a saída no formato de `regras_complementares.md`: `{ pode_sair, pendencias: [...] }`.
4. Preencha `o_que_fazer` com a ajuda do item ou com um texto fixo por tipo de trava.

**Detalhes que não podem faltar**
- Pendência herdada traz a `etapa_codigo` onde nasceu.
- Não repita a mesma falta em duas linhas: item do tipo documento e o próprio documento viram uma só.
- Financeiro restrito: para leitor e assistente, a trava de pagamento sai sem valor.
- Erros: `CX012` em `validar_saida_etapa` ("Processo não encontrado.").
- `tipo` da pendência: `checklist`, `documento`, `pagamento`, `inspecao` ou `licenca`. `item_id` é o do item da lista ou, sem item, o do documento, pagamento, inspeção ou licença.
- Documento exigido é o `documento_tipo` ativo com `etapa_exigida_codigo` igual à etapa atual ou de ordem menor, que se aplica ao modal e à modalidade, sem `processo_documento` em `aprovado` ou `nao_se_aplica`. `MSDS` e `UN38_3` só com produto com bateria; `LPCO`, só com linha em `licenca`; `CAMBIO` e `SWIFT`, só com sinal; `REL_INSPECAO`, só com inspeção exigida: use `avaliar_condicao_item` (E170).
- Pagamento condicionado: em `sinal`, o sinal ainda não `enviado`; em `embarque`, o saldo de gatilho `antes_do_embarque`, `antes_da_producao` ou `apos_inspecao`; em `transito`, o de `contra_copia_do_bl`.
- Inspeção reprovada sem decisão: a última inspeção `pre_embarque` do processo (ou do pedido) em `reprovada` com `libera_embarque` diferente de verdadeiro e sem reinspeção aprovada (`reinspecao_de_id`). Trava da etapa `inspecao` em diante.
- Etapa que não se aplica ao modal não gera pendência.

**Pronto quando**
- [ ] Processo sem pendência devolve `pode_sair = true` e lista vazia.
- [ ] Cada tipo de trava tem um teste que a produz.
- [ ] Pendência de etapa anterior aparece com a etapa de origem.
- [ ] A função não grava nada.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, deixe um item obrigatório pendente e confira que ele aparece uma vez, com responsável e o que fazer.

**Não fazer**
- Não decida aqui se pode forçar: é da E172.

### E172 — Criar mover_processo_etapa e avancar_processo_por_evento
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E022, E111, E114, E167, E168, E169, E170, E171
- **Contrato:** `mover_processo_etapa`, `avancar_processo_por_evento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_mover_processo_etapa.sql`, `supabase/rollbacks/<carimbo>_revert_mover_processo_etapa.sql`, `supabase/tests/mover_processo_etapa.test.sql`

**O que fazer**
1. Crie `mover_processo_etapa(processo_id, de_etapa_id, para_etapa_id, forcar, justificativa, origem DEFAULT 'arrastar')`; `origem` aceita os valores de `processo_etapa_historico.origem` e, com usuário na sessão, só `arrastar` e `botao`.
2. Trave a linha do processo (`FOR UPDATE`) e recuse se a etapa atual não for `de_etapa_id`, se o status não for `ativo` ou `rascunho`, ou se o destino terminal vier por pulo. Crie antes as versões provisórias de `registrar_marco` e `calcular_saude_processo` (regra comum 9).
3. Classifique o movimento pela `ordem` das etapas ativas da empresa: avanço, quando o destino é a próxima etapa que se aplica ao modal (`aplica_modais`) e à modalidade; pulo, quando está adiante dela; retrocesso, quando está atrás. A próxima etapa é a de menor `ordem` maior que a atual, entre as que se aplicam: as do manual vão de 10 em 10, então nunca some 1. Destino que não se aplica ao processo ou inativo é recusado com `22023` e a mensagem "Esta etapa não se aplica a este processo."
4. No avanço, chame `validar_saida_etapa`; com pendência, só siga com `forcar`, `comex_pode_forcar_etapa()` e justificativa. No pulo, exija o mesmo e instancie a lista das etapas puladas. No retrocesso, exija justificativa.
5. Ligue `set_config('comex.mover_etapa','on',true)`, atualize `etapa_id` e `etapa_desde` e insira em `processo_etapa_historico` com a permanência em horas desde `etapa_desde` (que `retomar_processo` já corrige pela pausa).
6. Chame `instanciar_checklist_etapa` da etapa nova. No avanço, grave o marco de saída da etapa deixada (`marco_saida_codigo`) e o de entrada da nova (`marco_entrada_codigo`), por `registrar_marco` com origem `sistema` e a data de agora, só se ainda não tiverem realizado. Depois chame `calcular_saude_processo`, grave a atividade `etapa_mudou` e publique `importacao.etapa_alterada`.
7. Crie `avancar_processo_por_evento(processo_id, marco_codigo)`: a etapa de destino é a próxima aplicável depois da que tem o marco como `marco_saida_codigo`; se nenhuma etapa o tem como saída, é a de `marco_tipo.etapa_codigo`. Se estiver adiante da atual, mova com origem `rastreio` e `forcado` quando houver pendência; limite o destino a `despacho`; com seguro, inspeção, licença ou saldo pendente, abra o alerta `EMBARCOU_COM_PENDENCIA`.

**Detalhes que não podem faltar**
- Quem move: comprador, coordenador e administrador. Quem força: coordenador, diretor e administrador.
- Rascunho que avança vira `ativo` e publica `importacao.aberta`, antes de `importacao.etapa_alterada`.
- **Entrada em `encerramento`.** É a única etapa terminal e recebe o cartão por avanço normal, vindo da etapa anterior: a lista dela (prestação de contas, custos, avaliações) precisa nascer para o processo poder ser fechado. O que só `fechar_processo` (E184) faz é concluir o processo. Pular para `encerramento`, mesmo com `forcar`, dá `CX025`.
- Atualize a etapa antes de gravar o marco de saída. `registrar_marco` chama `avancar_processo_por_evento` nos marcos físicos; como o cartão já está na etapa de destino, a chamada não acha etapa adiante e volta sem mover.
- `origem` do histórico: a do parâmetro na chamada da tela, `rastreio` no evento. Justificativa do movimento por evento com pendência: "Fato físico registrado: <nome do marco>".
- Seguro, inspeção, licença e saldo pendentes são reconhecidos assim: sem linha em `seguro_carga`; inspeção reprovada sem decisão ou exigida e não aprovada; `licenca` com `bloqueia_embarque` não deferida; pagamento `saldo` de gatilho anterior ao embarque não enviado. O alerta sai uma vez por processo (limiar `embarque`).
- Devolva `{ processo_id, de, para, forcado, pendencias_levadas }`, com os códigos das etapas. Com pendência e sem `forcar`, levante `CX020` com a lista de `validar_saida_etapa` no terceiro argumento de `erro_comex`.
- Retrocesso não apaga marco nem item feito.
- Evento físico nunca move para trás e não mexe em processo pausado ou cancelado: grava só o marco.
- A chave do evento leva a sequência da mudança.
- Erros: `CX020` em `mover_processo_etapa` ("Há itens obrigatórios pendentes nesta etapa."); `CX021` em `mover_processo_etapa` ("Este cartão já foi movido por outra pessoa. Atualize o quadro."); `CX022` em `mover_processo_etapa` ("Só coordenador, diretor ou administrador pode forçar a etapa."); `CX023` em `mover_processo_etapa` ("Escreva a justificativa."); `CX024` em `mover_processo_etapa` ("Processo pausado, concluído ou cancelado não muda de etapa."); `CX025` em `mover_processo_etapa` ("Não dá para pular para o encerramento: avance a partir da etapa anterior.").

**Pronto quando**
- [ ] Origem desatualizada é recusada com `CX021`.
- [ ] Pular sem forçar é recusado.
- [ ] De `recebimento` se avança para `encerramento`, com a lista instanciada; pular para lá dá `CX025`.
- [ ] Processo courier vai de `producao` direto para `transito`.
- [ ] Forçar grava justificativa e quem forçou.
- [ ] Carga que chega com original pendente move o cartão e mantém a pendência.
- [ ] Alterar `etapa_id` por `UPDATE` direto é recusado.
- [ ] O histórico tem uma linha por mudança.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, rode os casos: avanço limpo, com pendência, forçado por papel sem direito, pulo, retrocesso, origem trocada, pausado e evento de chegada.

**Não fazer**
- Não conclua o processo aqui: `status = 'concluido'` é de `fechar_processo` (E184).
- Não confira aqui a data gravada nos marcos nem a cor do semáforo: as duas funções ainda são provisórias; o teste delas é da E173 e da E174.

### E173 — Criar registrar_marco e recalcular_previsoes_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E047, E049, E111, E116, E120, E127, E137, E145, E147, E167, E168, E169, E172
- **Contrato:** `registrar_marco`, `recalcular_previsoes_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_marco.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_marco.sql`, `supabase/tests/registrar_marco.test.sql`

**O que fazer**
1. Troque a versão provisória de `registrar_marco(processo_id, marco_codigo, data, origem)` pela definitiva, com `INSERT ... ON CONFLICT` em `processo_marco`.
2. Origem `manual`, `sistema` ou `parceiro` grava `realizado_em`; origem `rastreio` grava `realizado_rastreio_em` e só preenche `realizado_em` se estiver vazio ou se veio do próprio rastreio.
3. Atualize as datas-resumo do processo (`embarcado` → `etd`; `chegada` → `data_chegada`; `declaracao_registrada` → `data_registro_declaracao`; `desembaracado` → `data_desembaraco`; `entregue` → `data_entrega`; `pedido_confirmado` → `data_pedido`), convertendo instante em dia pelo fuso do local.
4. Se o marco é físico (`marco_tipo.vem_do_rastreio`), chame `avancar_processo_por_evento`.
5. Crie `recalcular_previsoes_processo`: a partir do último marco realizado, some as durações da rota, do pedido e dos prazos das etapas e atualize `previsto_atual` dos marcos seguintes.
6. Na mesma função: copie `embarque.etd` e `embarque.eta` do embarque de menor sequência para o processo; mova `radar_movimento.data_referencia` do previsto para a nova previsão de `declaracao_registrada`; recalcule `pagamento_exterior.vencimento_previsto` das parcelas em `previsto` ou `a_liberar`, pela função interna `vencimento_por_gatilho(p_pagamento_id)`, que nasce aqui; compare a validade das licenças (`valida_para_embarque_ate` com o embarque previsto, `valida_ate` com o registro previsto) e a produção prevista com `feriado` tipo `parada_fabrica` da China, gravando atividade quando a data nova estoura; e chame `reavaliar_alertas_processo` (provisória até a E191).

**Detalhes que não podem faltar**
- `previsto_original` é gravado uma vez e nunca muda.
- Marco realizado não é recalculado.
- Dias de fábrica parada (`feriado` tipo `parada_fabrica`) não contam como produção.
- Previsão nunca vira realizado.
- Erros: `CX030` em `registrar_marco` ("Marco desconhecido."); `CX031` em `registrar_marco` ("A data do marco não pode estar no futuro.").
- Durações da cascata, em dias corridos: `pedido_confirmado` → `producao_concluida`: a data de carga pronta atual do pedido, quando houver, senão `pedido_exterior.prazo_producao_dias`; `producao_concluida` → `embarcado`: `sla_dias` de `inspecao` mais o de `embarque`; `embarcado` → `chegada`: `embarque.eta` quando houver, senão `rota_logistica.transit_tipico_dias` da origem, do destino e do modal; daí em diante, `sla_dias` de cada etapa que se aplica, pela ordem. Marco intermediário sem duração própria recebe a data do marco de saída da sua etapa. Sem duração conhecida, a previsão fica como está.
- Previsão replanejada por pessoa (`origem = 'manual'`, com `previsto_atual` e sem realizado) não é trocada e vira a base dos marcos seguintes.
- `vencimento_por_gatilho`: `na_confirmacao` e `antes_da_producao`, a data do pedido; `antes_do_embarque` e `apos_inspecao`, a carga pronta atual; `contra_copia_do_bl`, o embarque previsto; `dias_apos_bl`, ele mais `dias_apos_bl`; `na_chegada`, a chegada prevista.
- `chegada` prevista é sempre `embarque.eta`, a não ser que uma pessoa a tenha replanejado: a função nunca escreve em `embarque`.
- A linha com data realizada digitada continua com `origem = 'manual'`: ao gravar o rastreio nela, só `realizado_rastreio_em` muda (o gatilho da E116 recusa o resto com `CX131`).
- `CX031` compara com agora mais 24 horas: o fuso do local pode estar adiante.

**Pronto quando**
- [ ] Data digitada não muda quando chega o rastreio.
- [ ] Atrasar a chegada em 5 dias empurra os marcos seguintes em 5.
- [ ] O movimento previsto do Radar muda de data junto.
- [ ] Previsão replanejada por pessoa fica como está e empurra os marcos seguintes.
- [ ] Produção de 30 dias que atravessa 9 dias de parada de fábrica termina 9 dias depois.
- [ ] Registrar `chegada` com o cartão em `transito` move o cartão para `chegada`.
- [ ] Descarga às 22h em Santos grava o dia local.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, digite a data de atracação, envie um evento com outra data e confira que as duas ficam guardadas.

**Não fazer**
- Não escolha aqui entre eventos de fontes diferentes: é da E178.

### E174 — Criar calcular_saude_processo, rotina_fechar_dia, pausar_processo e retomar_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E028, E033, E128, E147, E164, E167, E168, E169, E170, E173
- **Contrato:** `calcular_saude_processo`, `rotina_fechar_dia`, `pausar_processo`, `retomar_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_calcular_saude_processo.sql`, `supabase/rollbacks/<carimbo>_revert_calcular_saude_processo.sql`, `supabase/tests/calcular_saude_processo.test.sql`

**O que fazer**
1. Troque a versão provisória de `calcular_saude_processo` pela definitiva, seguindo a tabela de "Detalhes", na ordem: cinza se pausado; vermelho; amarelo; verde.
2. Calcule a permanência como dias desde `etapa_desde`, já descontada a pausa ("Detalhes"); na etapa com `sla_origem = 'marco_saida'`, compare hoje com a previsão do marco de saída.
3. Grave `saude` e `saude_motivos` com `set_config('comex.calcular_saude','on',true)`; cada motivo é um texto pronto para a tela.
4. Crie `pausar_processo` e `retomar_processo`, com motivo, `pausado_em` e soma em `dias_pausado`.
5. Crie o gatilho `trg_alerta_contagem` (`AFTER INSERT OR UPDATE OF status, severidade, adiado_ate` em `alerta`): recalcula `processo_importacao.alertas_abertos` e chama `calcular_saude_processo`.
6. Crie `rotina_fechar_dia`, com a versão provisória de `calcular_free_time`: para cada processo ativo ou pausado, recalcule free time, pendências, alertas abertos e saúde, em lotes de 100, e grave o batimento.

**Detalhes que não podem faltar**
- Alerta aberto é `aberto`, `reconhecido` ou `em_tratamento`, e não adiado para depois de hoje.
- Pausar não para free time, exigência nem vencimento de pagamento.
- Erro em um processo não derruba a rotina: registre e siga.
- Erros: `CX032` em `pausar_processo` ("Informe o motivo da pausa."); `CX033` em `retomar_processo` ("Este processo não está pausado.").
- Condições, cada uma com o seu motivo escrito:

| Cor | Condição | Motivo gravado |
| --- | --- | --- |
| vermelho | alerta aberto com severidade `critica` | título do alerta |
| vermelho | contêiner sem `data_devolucao_vazio` com `free_time_fim` anterior a hoje | "Free time vencido há N dias" |
| vermelho | permanência acima de `sla_critico_dias`; com `sla_origem = 'marco_saida'`, hoje mais de 7 dias depois da previsão atual do marco de saída | "N dias na etapa; o limite é M" |
| vermelho | `pagamento_exterior` com `vencimento_previsto` anterior a hoje e ainda não enviado nem cancelado | "Pagamento ao exterior vencido", sem valor |
| amarelo | alerta aberto com severidade `alta` | título do alerta |
| amarelo | permanência acima de `sla_dias`, ou hoje depois da previsão do marco de saída | "N dias na etapa; o esperado é M" |
| amarelo | `dias_atraso_eta` maior que `tolerancia_eta_dias` | "Chegada N dias depois da primeira previsão" |
| amarelo | item obrigatório pendente com `prazo` anterior a hoje | "Pendência vencida: <título>" |

- `dias_pausado` soma as pausas do processo inteiro. Para a permanência da etapa sair certa, `retomar_processo` também avança `etapa_desde` pelos dias da pausa, com `comex.mover_etapa` ligada.
- Processo `concluido` ou `cancelado` não é recalculado. O batimento usa `upsert_cron_heartbeat`, com o nome `rotina_fechar_dia`.

**Pronto quando**
- [ ] Existe um teste para cada motivo de vermelho e de amarelo.
- [ ] Processo pausado por 10 dias não conta esses 10 na etapa.
- [ ] Retomar recalcula as previsões.
- [ ] A rotina grava batimento e a contagem de processos.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie um processo com free time vencido e confira `saude = 'vermelho'` com o motivo escrito.

**Não fazer**
- Não crie alertas aqui (E191).

### E175 — Criar criar_processo, duplicar_processo e cancelar_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E067, E071, E118, E119, E124, E125, E145, E147, E167, E168, E169, E170, E172, E173, E174
- **Contrato:** `criar_processo`, `duplicar_processo`, `cancelar_processo`, `seguir_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_criar_processo.sql`, `supabase/rollbacks/<carimbo>_revert_criar_processo.sql`, `supabase/tests/criar_processo.test.sql`

**O que fazer**
1. Crie `criar_processo(dados jsonb)`: valide os campos obrigatórios, insira o processo e os itens. Item com `pedido_item_id` é criado por `alocar_item_pedido` (E177), que trava a linha do pedido e recusa com `CX050`; os campos que ele não preenche entram em seguida.
2. Defina `tipo_compra` (recompra se o fornecedor está homologado e há processo concluído dele com o mesmo produto) e `consome_radar` (falso só sem cobertura cambial).
3. Sem `etapa_inicial_codigo`, comece em `planejamento`, com status `rascunho`. Com ela, exija justificativa, copie do pedido os marcos já feitos e comece `ativo`.
4. Insira a primeira linha de `processo_etapa_historico` (`de_etapa_id` nulo, origem `botao`), crie os marcos previstos do modal por `recalcular_previsoes_processo`, instancie a lista da etapa e chame `verificar_conformidade_processo` e `sugerir_riscos_processo` (provisórias até a E180 e a E181). Processo que nasce `ativo` publica `importacao.aberta`.
5. Insira o movimento previsto em `radar_movimento`, com o valor aduaneiro estimado em dólar.
6. Crie `duplicar_processo`, que reaproveita `criar_processo` com partes, rota e itens do original.
7. Crie `cancelar_processo` com as recusas e devoluções do contrato, e `seguir_processo`.

**Detalhes que não podem faltar**
- Na conta e ordem e na encomenda, a trading e o contrato vigente são obrigatórios.
- Estourar o limite do Radar não impede criar: a trava é o item obrigatório da etapa. A função devolve só o `uuid`; o aviso é da tela, que chama `radar_saldo` antes de gravar.
- Cancelar com pagamento já enviado exige o tratamento registrado (reembolso, crédito ou perda).
- Cancelar publica `importacao.cancelada` e, para cada pagamento que estava liberado, `pagamento_exterior.suspenso`.
- Erros: `CX040` em `criar_processo` ("Faltam dados obrigatórios para abrir o processo."); `CX041` em `criar_processo` ("Esta modalidade exige trading com contrato vigente."); `CX042` em `cancelar_processo` ("Há pagamento já enviado sem tratamento registrado."); `CX043` em `cancelar_processo` ("Carga embarcada não pode ser cancelada."); `CX044` em `duplicar_processo` ("O fornecedor não está homologado ou a cotação venceu.").
- **Chaves de `dados`** são os nomes das colunas de `processo_importacao`, mais `id` opcional (a abertura por documento gera o id antes), `itens` (lista de objetos com os nomes das colunas de `processo_item`), `etapa_inicial_codigo` e `justificativa`. Obrigatórias: `titulo`, `empresa_id`, `modalidade`, `pais_origem_id`, `modal`, `incoterm_id`, `moeda_id` e ao menos um item com `descricao`, `ncm_id`, `quantidade`, `unidade_id` e `preco_unitario` (item de pedido: só `pedido_item_id` e `quantidade`). Chave desconhecida ou calculada (`codigo`, `etapa_id`, `status`, `saude`, `tipo_compra`, `consome_radar`, contadores e cópias) é recusada com `CX040`, com a lista do que falta ou sobra no terceiro argumento de `erro_comex`.
- Valor do movimento previsto: `valor_cif_usd`, se informado; senão, mercadoria, frete e seguro convertidos pelo dólar do dia. `data_referencia` é a previsão de `declaracao_registrada`; sem ela, a `eta`; sem as duas, hoje mais 90 dias, com a observação "data a conferir". Com `consome_radar` falso, não insira linha.
- `cancelar_processo` cancela com o mesmo motivo os `processo_item` (o gatilho da E177 devolve o saldo ao pedido), os `pagamento_exterior` com o `processo_id` do processo ainda não enviados e o `radar_movimento` previsto, passa a `expirado` os alertas abertos e devolve `{ itens_devolvidos, pagamentos_cancelados, movimentos_cancelados, alertas_expirados }`.
- Carga embarcada: marco `embarcado` realizado ou `embarque.atd` preenchida (`CX043`). Tratamento de pagamento enviado: `reclamacao_fornecedor` do processo ou do pedido com `acordo_tipo` `reembolso`, `credito`, `desconto_proximo_pedido` ou `reposicao`, ou `nenhum` com `status = 'encerrada'`, que é a perda assumida (`CX042`).
- `duplicar_processo`: `dados` traz só o que muda (título, quantidades, preços, datas, responsável). Fornecedor homologado é `fornecedor_exterior.status = 'homologado'`; a cotação conferida é a `rfq.cotacao_vencedora_id` do original ou a do pedido dele, com `valida_ate` nula ou de hoje em diante. O crédito em aberto é mostrado pela tela, por `vw_fornecedor_credito`; a função o cita na atividade, sem valor.
- `seguir_processo` cria ou cancela a linha `observador` do próprio usuário em `processo_participante`, sem mexer nos outros papéis dele.

**Pronto quando**
- [ ] Tudo ou nada: erro em um item desfaz o processo.
- [ ] Segundo embarque nasce em `embarque`, com sinal e produção já marcados.
- [ ] Cancelar cancela os itens, tira o previsto do Radar e expira os alertas.
- [ ] Duplicar não copia datas, pagamentos nem documentos.
- [ ] Leitor recebe recusa.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie, duplique e cancele um processo e confira o `radar_movimento` antes e depois. Item de pedido, `CX050` e a volta do saldo no cancelamento são conferidos no teste da E177, que cria `alocar_item_pedido` e os gatilhos.

**Não fazer**
- Não gere parcelas de pagamento aqui (E177).

### E176 — Criar criar_processo_de_cotacao e criar_processo_de_simulacao
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E081, E083, E084, E156, E157, E167, E168, E169, E175
- **Contrato:** `criar_processo_de_cotacao`, `criar_processo_de_simulacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_criar_processo_de_cotacao.sql`, `supabase/rollbacks/<carimbo>_revert_criar_processo_de_cotacao.sql`, `supabase/tests/criar_processo_de_cotacao.test.sql`

**O que fazer**
1. Crie `criar_processo_de_cotacao(cotacao_id, dados)`: confira que a cotação está `aprovada` e dentro da validade.
2. Chame `criar_pedido` com itens, preços, embalagem, incoterm e condição de pagamento da cotação.
3. Chame `criar_processo` com os itens do pedido e grave `rfq_id` e a cotação de origem.
4. Crie `criar_processo_de_simulacao(simulacao_id, dados DEFAULT '{}')`, em que `dados` aceita só `cobertura_cambial`, `data_necessidade` e `titulo`: confira que está `aprovada`, chame `criar_processo` com o cenário e depois `importar_custos_simulacao`.
5. Mude a simulação para `virou_processo` e grave `processo_id` nela.

**Detalhes que não podem faltar**
- Produto da cotação sem NCM impede criar: diga qual item falta.
- A mesma simulação não vira dois processos.
- Preço, moeda e quantidade vêm da origem, não do que a tela mandar. Em `criar_processo_de_cotacao`, `dados.itens` é a lista `[{ cotacao_fornecedor_item_id }]`, uma linha por item cotado, porque a proposta tem várias faixas de quantidade: linha de outra cotação ou duas faixas do mesmo `rfq_item_id` dão `CX040`. As demais chaves são as de `criar_processo` que a cotação não tem (empresa, modalidade, modal, rota, parceiros, responsável, datas).
- Do que a cotação não traz, o pedido usa: `descricao_en` do `rfq_item.descricao`; `unidade_id` e `ncm_id` do produto; `caixa_cbm` das medidas da caixa; `pct_sinal` da cotação (padrão 30); os gatilhos do padrão da tabela.
- `alocar_item_pedido` e `criar_pedido` nascem na E177 e `importar_custos_simulacao`, na E184. O corpo em `plpgsql` só procura a função ao rodar: as duas funções daqui são criadas agora, com o teste das recusas; o caso feliz de cada uma entra no teste da etapa que completa o caminho.
- Erros: `CX045` em `criar_processo_de_cotacao` ("A cotação não está aprovada ou já venceu."); `CX046` em `criar_processo_de_simulacao` ("A simulação não está aprovada ou já virou processo.").

**Pronto quando**
- [ ] As duas funções existem com a assinatura do contrato.
- [ ] Cotação que não está aprovada e cotação vencida são recusadas com `CX045`.
- [ ] Simulação que não está aprovada e simulação em `virou_processo` são recusadas com `CX046`.
- [ ] Item sem NCM é recusado com o nome do item.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, cubra as recusas acima. A comparação de `processo_item` com `cotacao_fornecedor_item` é da E177 e a soma dos custos previstos, da E184.

**Não fazer**
- Não altere a cotação nem o pedido de cotação: escolher é da E190.

### E177 — Criar alocar_item_pedido, cancelar_pedido, gerar_parcelas_pedido, recalcular_saldo_pedido e os gatilhos de saldo do pedido
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E043, E111, E116, E117, E118, E119, E121, E122, E147, E167, E168, E169, E173, E175, E176
- **Contrato:** `alocar_item_pedido`, `cancelar_pedido`, `gerar_parcelas_pedido`, `recalcular_saldo_pedido`, `criar_pedido` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_alocar_item_pedido.sql`, `supabase/rollbacks/<carimbo>_revert_alocar_item_pedido.sql`, `supabase/tests/alocar_item_pedido.test.sql`, `supabase/tests/criar_processo_de_cotacao.test.sql`

**O que fazer**
1. Crie `criar_pedido(dados)`, que grava pedido e itens juntos.
2. Crie `alocar_item_pedido`: trave a linha de `pedido_item`, calcule saldo mais tolerância e crie, ajuste ou zere o `processo_item`.
3. Crie os gatilhos de saldo: em `processo_item` (`AFTER INSERT OR UPDATE OF quantidade, quantidade_recebida, pedido_item_id, cancelado_em`), que regrava em `pedido_item` a `quantidade_alocada` e a `quantidade_recebida` como soma dos itens não cancelados; e em `processo_marco` (quando `embarcado` recebe `realizado_em`), que passa o pedido a `parcialmente_embarcado` ou a `embarcado`, conforme a soma dos itens de processos já embarcados. Pedido todo recebido vira `concluido`.
4. Crie `gerar_parcelas_pedido`: sinal e saldo em `pagamento_exterior`, conforme percentual e gatilhos.
5. Crie `recalcular_saldo_pedido(pedido_id, embarque_id)` com a fórmula do contrato e grave `valor_base_invoice`. Crie também o gatilho `trg_processo_documento_saldo` em `processo_documento`: quando a invoice (`CI`) passa a `aprovado` com `embarque_id`, chama a função para cada pedido do processo.
6. Crie `cancelar_pedido`, com motivo e as recusas do contrato.

**Detalhes que não podem faltar**
- Quantidade zero em `alocar_item_pedido` devolve tudo ao saldo.
- Item de processo já embarcado não muda de quantidade.
- Parcela já liberada ou enviada não é alterada por `gerar_parcelas_pedido`.
- No último embarque, o saldo fecha o total das invoices menos todo o sinal pago.
- Diferença acima da tolerância abre a divergência e não mexe na parcela.
- Erros: `CX050` em `alocar_item_pedido` ("A quantidade passa do saldo do pedido."); `CX051` em `alocar_item_pedido` ("Este item já embarcou."); `CX052` em `cancelar_pedido` ("O pedido tem pagamento enviado sem tratamento registrado."); `CX053` em `criar_pedido` ("O pedido precisa de fornecedor, moeda, incoterm e ao menos um item.").
- Chaves de `criar_pedido`: nomes das colunas de `pedido_exterior` e, em `itens`, as de `pedido_item`; `valor_total` é a soma dos itens.
- `gerar_parcelas_pedido` e `recalcular_saldo_pedido` são chamadas pelo comprador, que não grava em `pagamento_exterior` direto: a parcela nasce e fica `previsto`. Sinal = `valor_total` × `pct_sinal`, a centavos; saldo = o resto. Grava `gatilho`, `percentual`, o vencimento por `vencimento_por_gatilho` (E173) e, em `dado_bancario_id`, a conta ativa do fornecedor, se houver. Devolve quantas parcelas existem. Pedido só com processos em encomenda devolve 0: quem paga o exterior é a trading.
- Saldo do embarque = invoice − sinal pago × (invoice ÷ `valor_total` do pedido). No último embarque (nada mais a embarcar), saldo = soma das invoices − sinal pago − saldos dos outros embarques. O primeiro cálculo aproveita a parcela de saldo sem `embarque_id`; os embarques seguintes criam a sua.
- Valor da invoice: `dados_extraidos->'campos'->'valor'->>'valor'`. Diferença da invoice contra os itens do embarque acima de `tolerancia_quantidade_pct`: grave a linha em `conferencia_cruzada` (campo `valor`, gravidade `alta`), abra `DIVERGENCIA_DOCUMENTAL` e não mexa na parcela. Devolva `{ saldo, valor_base_invoice, divergencia }`.
- `cancelar_pedido` recusa com `CX052` pelo mesmo critério de tratamento da E175 e só devolve itens de processo não embarcado.

**Pronto quando**
- [ ] Sinal de 0% gera só o saldo; de 100%, só o sinal.
- [ ] Duas alocações ao mesmo tempo não passam do saldo.
- [ ] Pedido em dois embarques: sinal mais saldos somam as invoices.
- [ ] Cancelar com pagamento enviado é recusado.
- [ ] `criar_processo` com item de pedido acima do saldo dá `CX050`; cancelar o processo (E175) devolve a quantidade ao pedido.
- [ ] `criar_processo_de_cotacao` com uma cotação aprovada de dois itens em duas faixas cria pedido e processo com as faixas escolhidas, os preços e a moeda da proposta.
- [ ] Aprovar a invoice de um embarque recalcula o saldo dele sem outra chamada, também quando quem aprova é comprador.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, pedido de US$ 10.000 com 30% de sinal, embarques de US$ 6.000 e US$ 4.000: saldos de US$ 4.200 e US$ 2.800.

**Não fazer**
- Não libere pagamento aqui (E182).

### E178 — Criar registrar_evento_rastreio e calcular_free_time
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E033, E046, E048, E091, E127, E128, E129, E130, E131, E167, E168, E169, E173, E174
- **Contrato:** `registrar_evento_rastreio`, `calcular_free_time`, `criar_embarque` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_evento_rastreio.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_evento_rastreio.sql`, `supabase/tests/registrar_evento_rastreio.test.sql`

**O que fazer**
1. Crie `criar_embarque(processo_id, dados)`, que grava embarque e contêineres e valida cada número com `validar_numero_conteiner`.
2. Crie `registrar_evento_rastreio(evento)`, com as chaves de `regras_complementares.md`: insira em `rastreio_evento` com `ON CONFLICT (hash_evento) DO NOTHING` e devolva o id existente se repetido.
3. Escolha o evento que vale para o marco: real, da fonte de menor `prioridade`, o recebido por último. Atualize embarque e contêiner e chame `registrar_marco`.
4. Trate `eta_alterada`: a nova previsão é a chave `eta` do evento e `ocorrido_em` é o instante da mudança; sem `eta`, recuse com `22023`. Grave `embarque.eta`; se a diferença contra `eta_avisada` passar de `tolerancia_eta_dias`, avise, grave a nova e chame `recalcular_previsoes_processo`.
5. Crie em `embarque` o gatilho `trg_embarque_rolagem` (`AFTER UPDATE OF navio, viagem`): com `numero_reserva` preenchida e valor antigo não nulo, abre `CARGA_ROLADA` (limiar: navio e viagem novos). Vale para a fonte e para a tela.
6. Troque a versão provisória de `calcular_free_time(embarque_id)` pela definitiva: data base por contêiner, `free_time_conta_dia_base`, previsão de `sobreestadia` e `armazenagem_periodo_fim`.

**Detalhes que não podem faltar**
- Primeiro evento muda `rastreio_situacao` para `ativo`; `entregue` ou `vazio_devolvido` de todos os contêineres muda para `concluido`.
- Evento atrasado não faz o status do embarque voltar.
- Com o dia base contando, o fim é a data base mais os dias menos um.
- O hash é calculado no banco, pelo gatilho da E129.
- Erros: `CX060` em `criar_embarque` ("Número de contêiner inválido: confira o dígito."); `CX061` em `registrar_evento_rastreio` ("Embarque não encontrado para este evento.").
- Chaves de `criar_embarque`: colunas de `embarque` e, em `conteineres`, as de `conteiner`. `sequencia` é a próxima do processo.
- Evento para marco: pelo `marco_tipo.evento_rastreio_codigo` igual ao `codigo` do evento. Fato por contêiner (`descarregado`, `saida_do_terminal`, `entregue`, `vazio_devolvido`) só realiza o marco quando todos os contêineres do embarque o têm; vale a data do último.
- Evento para `embarque.status`: `reserva_confirmada` → `reservado`; `entrada_no_terminal_origem` → `carga_entregue_origem`; `embarcado` → `embarcado` (e `atd`); `partida` e `partida_transbordo` → `em_transito`; `chegada_transbordo`, `descarga_transbordo` e `embarque_transbordo` → `em_transbordo`; `chegada_destino` → `chegou` (e `ata`); `descarregado` → `descarregado` (e `data_descarga`); `presenca_de_carga` → `presenca_de_carga` (e `data_presenca_carga`); `liberado_pelo_armador` → `liberado_armador`; `saida_do_terminal` → `retirado`; `entregue` → `entregue`. No contêiner, os equivalentes de `status_conteiner` e as datas de descarga, saída, entrega e devolução.
- Evento digitado: `fonte_id` ausente; grave `digitado_por` com o usuário. Evento com `fonte_id` só entra sem usuário na sessão.
- Evento com `e_previsao = true` não realiza marco: `chegada_destino` previsto é tratado como `eta_alterada`, com `eta` igual ao dia de `ocorrido_em`. Com `eta_avisada` nula, grave a primeira previsão sem avisar.
- Data **realizada** digitada não é trocada pelo rastreio (marco com `origem = 'manual'`); `embarque.eta` é previsão e acompanha a fonte.
- Free time por contêiner: data base é `data_descarga` do contêiner (ou do embarque) em `descarga`, `ata` em `atracacao` e `data_saida_terminal` em `saida_do_terminal`; `free_time_dias` vem do embarque ou, vazio, da `cotacao_frete` escolhida. O menor fim vai para `processo_importacao.free_time_fim`. Em modal sem contêiner não há free time.
- Previsão de `sobreestadia`: uma linha por contêiner e tipo, atualizada e nunca duplicada, com os dias além do prazo e `tarifa_dia`; `demurrage` enquanto o contêiner está no terminal, `detention` depois da saída. Linha com `valor_cobrado` não é tocada.
- `armazenagem_periodo_fim`: data de descarga (aéreo: chegada) mais a soma dos `periodo_dias` das faixas de `tarifa_local` do terminal (`servico = 'armazenagem'`), pela `ordem_periodo`, até a primeira data de hoje em diante. Terminal sem tarifa: nulo.

**Pronto quando**
- [ ] Reenviar o mesmo evento não cria linha.
- [ ] Duas fontes para a mesma descarga: vale a prioritária.
- [ ] Deriva de 1 dia por vez avisa ao somar a tolerância.
- [ ] Descarga em 10/03 com 14 dias contando o dia base termina em 23/03.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, envie a sequência embarcado, eta_alterada (três vezes, a última voltando à primeira data), atracado e descarregado fora de ordem e confira as datas finais.

**Não fazer**
- Não chame fonte externa: quem chama são os conectores (E252 a E264).

### E179 — Criar executar_conferencia_cruzada e confirmar_recebimento
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E033, E121, E122, E123, E125, E134, E138, E147, E167, E168, E169, E173, E177
- **Contrato:** `executar_conferencia_cruzada`, `confirmar_recebimento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_executar_conferencia_cruzada.sql`, `supabase/rollbacks/<carimbo>_revert_executar_conferencia_cruzada.sql`, `supabase/tests/executar_conferencia_cruzada.test.sql`

**O que fazer**
1. Crie `executar_conferencia_cruzada`: leia `dados_extraidos` dos documentos vigentes (proforma, invoice, packing list, BL), o pedido, a declaração e a soma dos pagamentos.
2. Compare campo a campo: importador e CNPJ, itens, quantidades, preços, total, pesos, volumes, NCM, incoterm, portos, contêiner e lacre.
3. Aplique as tolerâncias de `configuracao_sistema` e grave uma linha por campo em `conferencia_cruzada`, mantendo as execuções antigas.
4. Marque o documento como `com_divergencia` e abra o alerta `DIVERGENCIA_DOCUMENTAL` quando houver gravidade alta.
5. Crie `confirmar_recebimento(recebimento_id)`: some o recebido em `processo_item.quantidade_recebida` (o gatilho da E177 leva ao pedido), grave o marco `conferido` e abra ocorrência e reclamação na divergência.

**Detalhes que não podem faltar**
- Documento ausente deixa a coluna nula; não é divergência.
- Nome de empresa é comparado normalizado.
- Valor pago diferente da invoice é sempre gravidade alta.
- Confirmar duas vezes não soma duas vezes.
- Erros: `CX062` em `executar_conferencia_cruzada` ("Não há ao menos dois documentos com dados lidos para comparar."); `CX063` em `confirmar_recebimento` ("Este recebimento já foi confirmado."); `CX064` em `confirmar_recebimento` ("O recebimento é conferido no Estoki.").
- Nomes de `campo`, os mesmos que a E214 usa em `campos_conferencia`: `importador`, `cnpj_importador`, `consignatario`, `embarcador`, `descricao`, `ncm`, `quantidade`, `preco_unitario`, `valor`, `moeda`, `peso_bruto`, `peso_liquido`, `volumes`, `incoterm`, `porto_embarque`, `porto_destino`, `conteiner`, `lacre`, `pais_origem`. Os de item vêm de `dados_extraidos->'itens'`, com `item_ref` pela referência do fornecedor ou, na falta, pela ordem.
- Documento vigente é o de maior `versao` do tipo com situação diferente de `substituido` e `nao_se_aplica`. Cada campo compara só as fontes que o têm; com uma fonte só, não gera linha.
- Tolerâncias: `tolerancia_conferencia_peso_pct` nos pesos, `tolerancia_conferencia_valor_pct` em valor e preço, `pedido_exterior.tolerancia_quantidade_pct` na quantidade contra o pedido. O resto é igualdade sem maiúscula, acento e espaço repetido.
- Gravidade: `alta` em CNPJ, consignatário, NCM, quantidade, valor, moeda e incoterm; `media` nos demais. Todas as linhas de uma execução têm o mesmo `executada_em`.
- Devolva `{ executada_em, campos, conferem, divergentes, divergencias: [{ campo, item_ref, gravidade }] }`.
- `confirmar_recebimento`: todo item precisa de `quantidade_recebida`; falta, avaria ou fora da especificação muda o status para `conferido_com_divergencia`, senão `conferido`; devolve `{ status, ocorrencia_id, reclamacao_id }`. Motivo da reclamação: `falta`, `qualidade` ou `divergencia_especificacao`, nessa ordem. Com `recebimento_modo = 'estoki'`, chamada com usuário na sessão é recusada com `CX064`.
- Prazo de reclamação: `reclamacao_fornecedor` não tem coluna de prazo; ele é `recebido_em` mais `prazo_reclamacao_dias` e vai em `ocorrencia.prazo_solucao`.

**Pronto quando**
- [ ] Quantidade dentro da tolerância confere; fora, não.
- [ ] Peso do BL diferente do packing list aparece.
- [ ] Recebimento com falta abre reclamação ligada ao fornecedor.
- [ ] Com `recebimento_modo = 'estoki'`, só o tratador do evento confirma.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, monte invoice com 1.000 e packing list com 980 unidades e confira a linha `quantidade` com `confere = false`.

**Não fazer**
- Não extraia texto de documento aqui (E279).

### E180 — Criar verificar_conformidade_produto e verificar_conformidade_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E052, E056, E057, E068, E069, E119, E137, E167, E168, E169, E175
- **Contrato:** `verificar_conformidade_produto`, `verificar_conformidade_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_verificar_conformidade_produto.sql`, `supabase/rollbacks/<carimbo>_revert_verificar_conformidade_produto.sql`, `supabase/tests/verificar_conformidade_produto.test.sql`

**O que fazer**
1. Crie `verificar_conformidade_produto(produto_id)`: ache em `ncm_exigencia` a linha vigente de prefixo mais longo para cada órgão e tipo.
2. Acrescente as exigências das marcações do produto (`tem_bateria`, `tem_radiofrequencia`, `contato_alimento`, `uso_infantil`, `marca_terceiro`).
3. Crie ou atualize `produto_conformidade`, sem rebaixar item já concluído.
4. Junte à resposta as alíquotas vigentes e as medidas de `medida_defesa_comercial` do NCM e do país.
5. Troque a versão provisória de `verificar_conformidade_processo` pela definitiva: rode para cada item, crie as linhas de `licenca` que faltam e marque `exige_licenca` e `tem_antidumping`.
6. Item com antidumping dispara `ANTIDUMPING_NO_ITEM`.

**Detalhes que não podem faltar**
- Exigência com `condicao` escrita entra como "a avaliar", não como certa.
- Exigência sem conferência recente sai marcada na resposta.
- NCM vazio devolve erro claro, não resultado vazio.
- Mudança de NCM reavalia: licença ainda não pedida que deixou de valer é cancelada com motivo.
- Erros: `CX070` em `verificar_conformidade_produto` ("Informe o NCM do produto antes de verificar.").
- Resposta do produto: `{ ncm, exigencias: [{ orgao, tipo, descricao, momento, bloqueia_embarque, situacao, a_conferir }], medidas: [{ tipo, descricao, valor, unidade, vigencia_fim, a_conferir }], aliquotas: [{ tributo, aliquota_pct, a_conferir }], avisos: [] }`. A do processo: `{ itens: [...], licencas_criadas, itens_com_antidumping }`. "A conferir" é `conferido_em` nulo ou de mais de 90 dias.
- Marcações do produto → órgão, quando o NCM não trouxe linha: `tem_radiofrequencia` → `ANATEL` (`homologacao`); `contato_alimento` → `ANVISA` (`laudo`); `uso_infantil` → `INMETRO` (`certificacao`), todas "a conferir". `tem_bateria` e `marca_terceiro` não têm órgão certo: entram em `avisos` (ensaio UN 38.3 e ficha de segurança; autorização do dono da marca), sem linha em `produto_conformidade`.
- `licenca` nasce de exigência `li`, `lpco`, `homologacao` ou `registro` com momento até `antes_do_registro`; `tipo` é o mesmo valor. `certificacao`, `rotulagem`, `laudo` e `cadastro` ficam só em `produto_conformidade`. Não repita `processo_item_id` com a mesma `ncm_exigencia_id`. Homologação já em `concluido` no produto não gera licença.
- País da medida: `processo_item.pais_origem_id` ou, vazio, o do processo. No produto avulso, China e Índia.
- Medida ou exigência com `vigencia_fim` anterior a hoje não conta.

**Pronto quando**
- [ ] Produto com radiofrequência recebe a exigência da Anatel; com bateria, o aviso do ensaio.
- [ ] Prefixo de 8 dígitos vence o de 4.
- [ ] Rodar duas vezes não duplica licença.
- [ ] Caneca de cerâmica da China sai com antidumping.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, use um NCM com exigência por prefixo e outro com medida em vigor e confira as duas respostas.

**Não fazer**
- Não consulte o Portal Único aqui (E249).

### E181 — Criar sugerir_riscos_processo e decidir_inspecao
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E074, E088, E123, E124, E159, E167, E168, E169, E170, E173, E175, E180
- **Contrato:** `sugerir_riscos_processo`, `decidir_inspecao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_sugerir_riscos_processo.sql`, `supabase/rollbacks/<carimbo>_revert_sugerir_riscos_processo.sql`, `supabase/tests/sugerir_riscos_processo.test.sql`

**O que fazer**
1. Troque a versão provisória de `sugerir_riscos_processo` pela definitiva: percorra `risco_catalogo` ativo e avalie `aplica_modais`, `aplica_modalidades` e `aplica_quando`.
2. Chaves aceitas em `aplica_quando`: `primeira_compra`, `sem_auditoria`, `tem_bateria`, `tem_transbordo`, `valor_minimo_usd`, `exige_licenca`, `tem_antidumping`, `marca_terceiro`; todas as presentes precisam valer.
3. Insira com `ON CONFLICT DO NOTHING`, com probabilidade e impacto padrão e o motivo escrito.
4. Crie `decidir_inspecao(inspecao_id, decisao, parecer)` com `liberar`, `liberar_com_ressalva` e `barrar`.
5. Grave `libera_embarque`, `decidido_por`, `decidido_em` e o `parecer`, atualize o status e chame `instanciar_checklist_etapa` da etapa atual, porque a condição `inspecao_reprovada` pode ter mudado.

**Detalhes que não podem faltar**
- Risco já tratado por pessoa não é sobrescrito.
- Chave desconhecida em `aplica_quando` não aplica o risco e registra aviso.
- Barrar abre ocorrência `reprovacao_qualidade` e mantém o saldo travado.
- Ressalva depois de reprovação: só coordenador, diretor ou administrador, com parecer.
- Erros: `CX071` em `decidir_inspecao` ("O relatório da inspeção ainda não foi registrado."); `CX072` em `decidir_inspecao` ("Liberar inspeção reprovada exige coordenador, diretor ou administrador, com parecer.").
- Como cada chave se avalia: `primeira_compra`, `processo_importacao.tipo_compra`; `sem_auditoria`, fornecedor sem `fornecedor_certificacao` de `relatorio_auditoria` válida nem `inspecao` `auditoria_fabrica` aprovada; `tem_bateria` e `marca_terceiro`, algum produto do processo; `tem_transbordo`, `embarque.transbordo_id` ou `rota_logistica.com_transbordo`; `valor_minimo_usd`, valor da mercadoria em dólar maior ou igual ao número; `exige_licenca` e `tem_antidumping`, algum `processo_item`.
- Status depois da decisão: `liberar` → `aprovada`; `liberar_com_ressalva` → `aprovada_condicional`; `barrar` → `reprovada`, com `libera_embarque` falso e o alerta `INSPECAO_REPROVADA`. Relatório registrado é `relatorio_anexo_id` preenchido.
- Inspeção já `reprovada` só sai com ressalva ou por reinspeção: `liberar` nela dá `CX072`.
- As duas liberações gravam o marco `inspecao_aprovada`.

**Pronto quando**
- [ ] Primeira compra de fornecedor sem auditoria traz os riscos de fornecedor.
- [ ] Chamar de novo não duplica.
- [ ] Comprador não libera inspeção reprovada.
- [ ] Liberar grava `libera_embarque = true` e tira a pendência de inspeção de `validar_saida_etapa`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, reprove uma inspeção, tente liberar como comprador (recusa) e como coordenador (aceita).

**Não fazer**
- Não calcule amostragem aqui (E190).

### E182 — Criar o gatilho registrar_alteracao_dado_bancario e as funções propor_dado_bancario, verificar_dado_bancario, fornecedor_dado_bancario_ler, liberar_pagamento e registrar_envio_pagamento
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E026, E027, E028, E029, E033, E042, E071, E075, E088, E121, E147, E163, E167, E168, E169, E177, E181
- **Contrato:** `registrar_alteracao_dado_bancario`, `fornecedor_dado_bancario_ler`, `liberar_pagamento`, `propor_dado_bancario`, `verificar_dado_bancario`, `registrar_envio_pagamento`, `cumprir_condicao_pagamento`, `confirmar_pagamento_fornecedor`, `cancelar_pagamento`, `registrar_excecao_titular`, `desativar_dado_bancario` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_alteracao_dado_bancario.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_alteracao_dado_bancario.sql`, `supabase/tests/registrar_alteracao_dado_bancario.test.sql`

**O que fazer**
1. Crie `propor_dado_bancario(dados)`: cifre `conta` com `cifrar_conta` (E029), nunca com `pgp_sym_encrypt` direto, e insira linha nova, não verificada, com `alterado_por` igual ao usuário.
2. Crie a função de gatilho `registrar_alteracao_dado_bancario` e ligue-a em `fornecedor_dado_bancario` (`BEFORE INSERT OR UPDATE` para recusar e preencher; `AFTER INSERT OR UPDATE OF ativo, verificado, cancelado_em` para os efeitos): inative a anterior, grave `substitui_id`, marque não verificada, abra `DADO_BANCARIO_ALTERADO`, devolva a `a_liberar` todo pagamento não enviado do favorecido, apague as aprovações e atualize `tem_conta_verificada`.
3. Crie `verificar_dado_bancario`: recuse se quem chama é `created_by` ou `alterado_por`; exija método e anexo; resolva o alerta.
4. Crie `fornecedor_dado_bancario_ler`: confira `comex_ve_dado_bancario()`, decifre com `decifrar_conta` (E029) e grave a leitura em `audit_logs`.
5. Crie `liberar_pagamento`: trave a linha, junte todas as travas do contrato e, sem trava, siga a tabela da segunda aprovação em "Detalhes". Pelo padrão, a primeira chamada passa o pagamento a `aguardando_segunda_aprovacao` e só a segunda pessoa libera.
6. Crie `registrar_envio_pagamento`: confira de novo a conta e só então grave `enviado`.
7. Crie `cumprir_condicao_pagamento`, `confirmar_pagamento_fornecedor` e `cancelar_pagamento`, e os gatilhos que chamam a primeira sozinhos ("Detalhes").
8. Crie `registrar_excecao_titular` e `desativar_dado_bancario` ("Detalhes").
9. Publique `pagamento_exterior.suspenso` quando um liberado voltar ou for cancelado (`pagamento_exterior.solicitado` sai do gatilho da E293) e crie o gatilho `trg_pagamento_exterior_guarda`, descrito em "Detalhes".

**Detalhes que não podem faltar**
- `UPDATE` direto de `conta`, `swift`, `banco` ou `beneficiario` é recusado: alterar é propor de novo.
- **Segunda aprovação** (decisão D-14), pela chave `alcada_pagamento_usd` de `configuracao_sistema` da empresa do pagamento:

| Valor da chave | Quando pede a segunda pessoa |
| --- | --- |
| `0` (padrão) ou chave ausente | em todo pagamento, de qualquer valor |
| positivo | quando o valor em dólar, pelo dólar do dia, passa dele; sem cotação para converter, também pede |
| `null` do JSON | nunca |

- Primeira chamada: grava `liberado_por` e `liberado_em`, passa a `aguardando_segunda_aprovacao` e cria uma linha em `notifications` para cada diretor da empresa diferente de quem liberou, sem valor no texto. Segunda chamada: confere todas as travas de novo; quem chama tem de ser outra pessoa e ter papel diretor; grava `segundo_aprovador_id` e `segundo_aprovado_em` e passa a `liberado`. A mesma pessoa de novo, ou alguém sem papel diretor, recebe a trava `FALTA_SEGUNDA_APROVACAO` e nada muda. A mensagem diz quem falta; se não há na empresa um diretor diferente de quem liberou, diz isso.
- Retorno `{ liberado, situacao, travas: [{ codigo, mensagem }] }`, com os códigos de `regras_complementares.md`. Trava não é exceção: a função devolve a lista, porque uma exceção desfaria o alerta gravado na mesma transação. `CX083` fica para pagamento em situação que não se libera (`liberado`, `cambio_fechado`, `enviado`, `confirmado_pelo_fornecedor`, `cancelado`). Papel fora da regra comum 4: `CX000`.
- Travas: `CONTA_NAO_VERIFICADA`, sem `dado_bancario_id`, ou conta inativa, não verificada ou de outro favorecido; `TITULAR_DIVERGENTE`, `beneficiario_confere_razao_social` falso sem `excecao_titular_por` de um diretor e motivo; `CONDICAO_NAO_CUMPRIDA`, `condicao_cumprida` falso; `INSPECAO_REPROVADA`, pelo critério da E171. Saldo com uma das duas últimas também abre `SALDO_SEM_CONDICAO`.
- **Condição.** `cumprir_condicao_pagamento(pagamento_id, documento_id)` grava `condicao_cumprida` e `condicao_evidencia_id` e passa `previsto` para `a_liberar`. Só aceita quando o fato do gatilho existe; senão, `CX099`. Fatos: `na_confirmacao` e `antes_da_producao`, pedido em `confirmado` ou adiante; `antes_do_embarque`, marco `producao_concluida` e, se exigida, inspeção com `libera_embarque`; `apos_inspecao`, inspeção com `libera_embarque`; `contra_copia_do_bl` e `dias_apos_bl`, documento `BL`, `HBL` ou `AWB` do processo em `recebido` ou `aprovado`; `na_chegada`, `data_chegada` preenchida; sem gatilho, documento do processo em `aprovado`. O sistema a chama sozinho por gatilho em `pedido_exterior` (status), `processo_documento` (situação), `processo_marco` (realizado) e `inspecao` (`libera_embarque`), para as parcelas ainda em `previsto` daquele pedido ou processo.
- `confirmar_pagamento_fornecedor` aceita só `enviado` (`CX098`) e grava `confirmado_em`. `cancelar_pagamento` exige motivo, recusa `enviado` e `confirmado_pelo_fornecedor` (`CX097`), grava `cancelado_em` e o motivo; se estava em `liberado` ou `cambio_fechado`, publica `pagamento_exterior.suspenso`.
- Cada liberação completa grava atividade `aprovacao` com `detalhe = {"acao": "liberado"}`; a contagem delas é a sequência da chave dos eventos.
- Guarda: com usuário na sessão e `comex.decidir_financeiro` diferente de `'on'`, `pagamento_exterior` recusa com `42501` toda troca de `status`, a mudança de `condicao_cumprida`, `condicao_evidencia_id`, `liberado_por`, `segundo_aprovador_id` (e das datas delas) e `conta_conferida_no_envio_em` e, depois de `a_liberar`, de `valor`, `moeda_id`, `fornecedor_id`, `parceiro_id` e `dado_bancario_id`. Linha nova só entra em `previsto`.
- `registrar_envio_pagamento` aceita `liberado` ou `cambio_fechado`; outra situação dá `CX084`. A volta para `a_liberar`, com as aprovações apagadas, já foi feita pelo gatilho da conta na hora da mudança: uma exceção no envio desfaria a volta feita ali. Se mesmo assim a conta não valer (verificação retirada por fora), a função não grava nada e levanta `CX084`.
- Triagem de sanções da conta nova: chame `_invoke_edge_function` (E028) para `fonte-sancoes` com `{ dado_bancario_id }`. A função de borda nasce na E246; até lá a chamada falha sem derrubar a gravação e a rodada semanal cobre.
- Chaves de `propor_dado_bancario`: colunas de `fornecedor_dado_bancario`, com `conta` em claro. As colunas da exceção de titular não são aceitas aqui.
- `registrar_excecao_titular(dado_bancario_id, motivo)`: só diretor, diferente de `created_by` e de `alterado_por`, com motivo; grava `excecao_titular_por` e `excecao_titular_motivo` e atividade, sem dado da conta. Tira a trava `TITULAR_DIVERGENTE` e não substitui a verificação.
- `desativar_dado_bancario(dado_bancario_id, motivo)`: financeiro, diretor ou administrador, com motivo. Põe `ativo` falso e, com isso, o gatilho do passo 2 atualiza `tem_conta_verificada`, devolve para `a_liberar`, sem aprovações, os pagamentos não enviados e abre `DADO_BANCARIO_ALTERADO` (limiar `desativada`). Nas duas, papel errado ou motivo vazio dá `CX089`.
- A conta decifrada nunca vai para log, atividade, alerta ou mensagem de erro.
- Titular diferente da razão social exige exceção escrita de diretor.
- Erros: `CX080` em `verificar_dado_bancario` ("Quem incluiu ou alterou a conta não pode verificá-la."); `CX081` em `verificar_dado_bancario` ("Informe como a conta foi conferida e anexe a evidência."); `CX082` em `fornecedor_dado_bancario_ler` ("Seu papel não permite ver dados bancários."); `CX083` em `liberar_pagamento` ("O pagamento tem travas pendentes."); `CX084` em `registrar_envio_pagamento` ("A conta mudou ou não está verificada. O pagamento voltou para liberação."); `CX089` em `registrar_excecao_titular` e `desativar_dado_bancario` ("Seu papel não permite, ou falta o motivo."); `CX099` em `cumprir_condicao_pagamento` ("A condição deste pagamento ainda não aconteceu ou falta a evidência."); `CX097` em `cancelar_pagamento` ("Pagamento já enviado não é cancelado."); `CX098` em `confirmar_pagamento_fornecedor` ("Só pagamento enviado pode ser confirmado.").

**Pronto quando**
- [ ] Trocar a conta depois da liberação trava o envio.
- [ ] Quem alterou não consegue verificar.
- [ ] Com `alcada_pagamento_usd = 0`, um pagamento de US$ 10 fica em `aguardando_segunda_aprovacao` na primeira chamada e os outros diretores são notificados; a mesma pessoa de novo e um financeiro recebem `FALTA_SEGUNDA_APROVACAO`; outra pessoa, diretora, libera.
- [ ] Com alçada 5.000, US$ 4.000 libera com uma pessoa e US$ 6.000 pede duas; com a chave em `null`, uma pessoa basta.
- [ ] `UPDATE` direto de `status` e de `condicao_cumprida` é recusado.
- [ ] Aprovar o BL passa o saldo de `previsto` para `a_liberar` sem outra chamada.
- [ ] Inspeção reprovada trava o saldo; depois de `decidir_inspecao` com ressalva, a trava some.
- [ ] Comprador propõe e recebe recusa ao ler.
- [ ] A leitura aparece em `audit_logs`.
- [ ] Diretor que incluiu a conta não registra a exceção de titular; outro diretor registra, e a trava some.
- [ ] Desativar a conta devolve o pagamento liberado para `a_liberar` e abre o alerta crítico, sem conta nova no lugar.
- [ ] Uma consulta direta à coluna devolve só o texto cifrado.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, rode a sequência cadastrar, verificar, liberar com duas pessoas, alterar a conta e tentar enviar: o pagamento já voltou para `a_liberar`, sem aprovações, e o envio é recusado com `CX084`. A chave do cofre é a de teste que a E029 gera no banco local.

**Não fazer**
- Não feche câmbio aqui (E183).
- Não ponha a chave em migração nem em teste: use uma chave só do ambiente local.

### E183 — Criar vincular_cambio_pagamento, aprovar_numerario, aprovar_despesa_parceiro e os gatilhos de saldo do contrato de câmbio
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E060, E067, E142, E143, E144, E147, E148, E149, E152, E167, E168, E169, E182
- **Contrato:** `vincular_cambio_pagamento`, `desfazer_vinculo_cambio`, `aprovar_numerario`, `aprovar_despesa_parceiro`, `conferir_prestacao_contas`, `registrar_pagamento_numerario` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_vincular_cambio_pagamento.sql`, `supabase/rollbacks/<carimbo>_revert_vincular_cambio_pagamento.sql`, `supabase/tests/vincular_cambio_pagamento.test.sql`

**O que fazer**
1. Crie `vincular_cambio_pagamento`: trave o contrato, confira moeda e saldo, insira o vínculo e passe o pagamento liberado a `cambio_fechado`.
2. Crie em `contrato_cambio_vinculo` o gatilho que mantém `contrato_cambio.saldo_a_vincular` (valor menos a soma dos vínculos não cancelados) e recusa vínculo acima do valor do pagamento.
3. Lance em `custo_lancamento` (`realizado`, origem `contrato_cambio`, `origem_id` do vínculo, em reais) a tarifa e a diferença positiva entre `taxa` e `ptax_do_dia` na categoria `CAMBIO_TARIFA`, e o IOF na `IOF`, proporcionais ao valor vinculado. Pagamento sem processo não lança.
4. Crie `aprovar_numerario`, `registrar_pagamento_numerario` e `conferir_prestacao_contas`.
5. Crie `aprovar_despesa_parceiro`: aprove ou glose; aprovada, crie o custo realizado e grave `custo_lancamento_id`.
6. Publique `numerario.aprovado` na aprovação.
7. Crie `desfazer_vinculo_cambio(vinculo_id, motivo)`: trave o contrato e depois o pagamento, na mesma ordem de `vincular_cambio_pagamento`; confira papel, motivo e situação; cancele o vínculo e os lançamentos de custo com `origem_id` dele; se não restar vínculo ativo, passe o pagamento de `cambio_fechado` para `liberado`.
8. Crie o gatilho `contrato_cambio_conferir_cancelamento`: recusa cancelar contrato com vínculo ativo.

**Detalhes que não podem faltar**
- Glosa, recusa e contestação exigem motivo. Valores de `decisao`: numerário, `aprovar` ou `recusar`; prestação, `aprovar` ou `contestar`; despesa, `aprovar` ou `glosar`.
- Numerário é aprovado por uma pessoa só, financeiro ou administrador. `alcada_pagamento_usd` vale para pagamento ao exterior e não é lida aqui.
- `comex.decidir_financeiro` é ligada antes de cada troca de situação (regra comum 6).
- `aprovar_numerario` aceita `solicitado` e `em_analise`. `registrar_pagamento_numerario` aceita só `aprovado`, grava data, valor e comprovante e passa a `pago`.
- `conferir_prestacao_contas`: aprovar passa a prestação a `aprovada` (ou `encerrada`, com saldo zero) e o numerário a `encerrado`; o saldo vai na atividade só como sentido (devolver ou complementar), sem valor. Contestar deixa o numerário em `prestado_contas`.
- Custo da despesa aprovada: `realizado`, origem `despesa_parceiro`, categoria e moeda da despesa, taxa do dia, `data_competencia` igual à data dela. Categoria inexistente: erro `22023`.
- A despesa acima da tabela do parceiro mostra a diferença antes da aprovação.
- Contrato com vínculo não é cancelado sem desfazer o vínculo; vínculo de pagamento enviado não se desfaz. Desfazer não mexe em `liberado_por` nem em `segundo_aprovador_id`: valor, favorecido e conta são os mesmos. Vincular de novo o mesmo par reativa a linha cancelada (E149) e cria lançamentos novos.
- Erros: `CX085` em `vincular_cambio_pagamento` ("O valor passa do saldo do contrato de câmbio."); `CX086` em `vincular_cambio_pagamento` ("A moeda do contrato é diferente da moeda do pagamento."); `CX087` em `aprovar_numerario` ("Este numerário já foi decidido."); `CX088` em `aprovar_despesa_parceiro` ("A glosa exige motivo."); `CX113` e `CX114` em `desfazer_vinculo_cambio`; `CX115` no gatilho de cancelamento do contrato.

**Pronto quando**
- [ ] Vincular acima do saldo é recusado.
- [ ] Moeda diferente é recusada.
- [ ] Desfazer um vínculo devolve o saldo, cancela os custos dele e volta o pagamento a `liberado` com as aprovações; com pagamento enviado ou processo fechado dá `CX113`; sem motivo, `CX114`.
- [ ] Pagamento com dois câmbios só volta a `liberado` quando o segundo vínculo é desfeito.
- [ ] Cancelar contrato com vínculo ativo dá `CX115`.
- [ ] Aprovar a mesma despesa duas vezes não duplica o custo.
- [ ] Prestação aprovada encerra o numerário com o saldo.
- [ ] Financeiro sozinho aprova numerário de qualquer valor; comprador e diretor recebem `CX000`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, contrato de US$ 10.000 com dois pagamentos de US$ 6.000: o segundo vínculo é recusado.

**Não fazer**
- Não escreva no Finance: o caminho é a E297.

### E184 — Criar ratear_custos_processo e fechar_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E060, E070, E114, E119, E143, E152, E153, E154, E156, E157, E167, E168, E169, E171, E172, E173, E176, E183
- **Contrato:** `ratear_custos_processo`, `fechar_processo`, `importar_custos_simulacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_ratear_custos_processo.sql`, `supabase/rollbacks/<carimbo>_revert_ratear_custos_processo.sql`, `supabase/tests/ratear_custos_processo.test.sql`, `supabase/tests/criar_processo_de_simulacao.test.sql`

**O que fazer**
1. Crie `ratear_custos_processo(processo_id, tipo)`: distribua cada lançamento não cancelado do tipo, some por item e categoria e grave em `custo_rateio` com `ON CONFLICT ON CONSTRAINT ... DO UPDATE`; combinação que deixou de ter lançamento recebe `valor_brl = 0`.
2. Use a base do lançamento; na falta de medida em algum item, siga a ordem de reserva: indicada, valor, quantidade.
3. Arredonde a centavos e ponha o resíduo no item de maior valor.
4. Grave em `processo_item` o custo por unidade total (`custo_unit_previsto_brl` ou `custo_unit_realizado_brl`) e o líquido (`custo_unit_liquido_previsto_brl` ou `custo_unit_liquido_realizado_brl`), sem os lançamentos com `recuperavel`. Teste: a economia de um processo de um item só é igual em `processo_item.economia_pct` e no fechamento.
5. Crie `importar_custos_simulacao`.
6. Crie `fechar_processo`: confira processo `ativo` na etapa `encerramento`, lista completa (`validar_saida_etapa` sem pendência além do item automático do próprio fechamento), toda categoria prevista com ao menos um realizado e nenhum numerário aberto; rateie; grave `fechamento_processo`, `produto_preco_historico` e o marco `encerrado`; mude o status para `concluido`; publique `importacao.encerrada`.

**Detalhes que não podem faltar**
- Nada é apagado: linha sem lançamento fica com zero, como diz a E153. `base_usada` é a do maior lançamento da categoria.
- Tributo recuperável entra no custo e sai no custo líquido.
- Processo fechado não aceita lançamento novo; reabrir não existe nesta versão: diferença posterior entra como ocorrência.
- O tempo por etapa vem de `processo_etapa_historico`, sem as pausas.
- Erros: `CX090` em `ratear_custos_processo` ("O processo não tem itens para ratear."); `CX091` em `fechar_processo` ("Ainda há pendências para fechar o processo."); `CX092` em `fechar_processo` ("Este processo já foi fechado.").
- **O item do próprio fechamento.** O manual tem o item obrigatório "Processo fechado", que só se cumpre aqui: ele é `automatico`, com o código `encerramento_processo_fechado` (E216). `fechar_processo` o ignora na conferência e o marca `feito` no fim. Sem isso o processo nunca fecharia.
- Categoria prevista que não vai acontecer: a pessoa cancela o lançamento previsto, com motivo, antes de fechar. `CX091` leva a lista do que falta no terceiro argumento de `erro_comex`.
- Medida por base: `valor`, `processo_item.valor_total`; `peso`, `peso_bruto_kg`; `volume`, `cbm`; `quantidade`, `quantidade`; `manual`, tudo no `processo_item_id`.
- Custo por unidade = mercadoria em reais mais todo o rateio do tipo, dividido pela quantidade (no realizado, pela recebida, quando houver). A mercadoria entra uma vez só: pelo lançamento da categoria `MERCADORIA`, se existir; senão, pelo `valor_total` do item convertido pela taxa média.
- `fechamento_processo`: `taxa_cambio_media`, média dos contratos vinculados ponderada pelo valor ou, sem contrato, a taxa da declaração; `tributos_brl`, grupo `tributos`; `tributos_recuperaveis_brl`, lançamentos com `recuperavel`; `custo_logistico_brl`, grupos `origem`, `frete_internacional`, `seguro`, `porto_destino` e `transporte_interno`; `custos_extras_brl`, grupo `extras`; economia, preço nacional de referência menos o custo **líquido** por unidade (motor, seção 3.8), vezes a quantidade; `lead_time_por_etapa`, dias por código de etapa; `memoria`, os lançamentos, as bases e as partes.
- `importar_custos_simulacao`: um lançamento `previsto`, origem `simulacao`, por tributo e por despesa de `simulacao_custo.totais` e `despesas`, na categoria correspondente. Repetir cancela os anteriores dessa origem, com o motivo "substituído por nova simulação", e insere os novos.
- `fechar_processo` é a única função que grava `status = 'concluido'` e `concluido_em`, e faz isso por último: a E152 recusa lançamento em processo concluído.

**Pronto quando**
- [ ] A soma do rateio é igual ao lançamento em todos os casos.
- [ ] R$ 10,00 entre pesos 33,33, 33,33 e 33,34 dá 3,33, 3,33 e 3,34.
- [ ] Fechar com pendência devolve a lista do que falta.
- [ ] O preço por unidade aparece no histórico do produto.
- [ ] O caminho `recebimento` → `encerramento` → `fechar_processo` termina com `status = 'concluido'` e o item automático `feito`.
- [ ] `criar_processo_de_simulacao` com uma simulação aprovada cria o processo, os custos previstos somam o total da simulação e a segunda chamada dá `CX046`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, compare o rateio do banco com o do pacote `packages/motor-custo` nos mesmos números quando ele existir (E233).

**Não fazer**
- Não recalcule tributo aqui: os realizados vêm da declaração.

### E185 — Criar gravar_resultado_simulacao, radar_saldo e registrar_declaracao
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E052, E054, E061, E065, E138, E145, E155, E156, E157, E164, E165, E167, E168, E169, E173
- **Contrato:** `gravar_resultado_simulacao`, `radar_saldo`, `registrar_declaracao`, `registrar_nova_vigencia`, `registrar_decisao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_gravar_resultado_simulacao.sql`, `supabase/rollbacks/<carimbo>_revert_gravar_resultado_simulacao.sql`, `supabase/tests/gravar_resultado_simulacao.test.sql`

**O que fazer**
1. Crie `gravar_resultado_simulacao`: grave totais, itens, memória, avisos, versão do motor e status `calculada`.
2. Crie `radar_saldo(empresa_id, na_data)`: some `valor_usd` da matriz e das filiais, com `data_referencia` maior que a data menos seis meses e até a data; separe realizado de previsto.
3. Devolva limite, usado, comprometido, saldo, margem e a próxima data em que um valor sai da janela.
4. Crie `registrar_declaracao(processo_id, dados)`: grave a declaração, troque o movimento previsto pelo realizado e registre os marcos.
5. Crie em `declaracao_importacao` o gatilho `trg_declaracao_importacao_canal` (`AFTER INSERT OR UPDATE OF canal`): canal diferente de verde abre `CANAL_NAO_VERDE` (limiar: o canal) e chama `recalcular_previsoes_processo`. Vale para a função, para a tela e para os conectores.
6. Crie `registrar_nova_vigencia` e `registrar_decisao`.

**Detalhes que não podem faltar**
- Habilitação ilimitada devolve saldo nulo, não zero.
- A empresa importadora de registro na conta e ordem não consome; o adquirente consome.
- Na encomenda, consome o encomendante.
- O dólar da conversão é a taxa da declaração.
- Simulação `aprovada` não é recalculada por cima: duplique.
- Erros: `CX093` em `gravar_resultado_simulacao` ("Simulação aprovada não pode ser recalculada. Duplique."); `CX094` em `radar_saldo` ("Informe a modalidade de habilitação da empresa."); `CX095` em `registrar_declaracao` ("Já existe declaração com este número."); `CX096` em `registrar_nova_vigencia` ("Informe a base legal da mudança.").
- `resultado` de `gravar_resultado_simulacao` é a saída do motor (`motor_de_custo.md`, seção 4): `itens[].id` é o `id` de `simulacao_item`; `desembolso_total` vai em `custo_total_brl` e `desembolsos`, em `desembolso_caixa`. Aceita `rascunho` e `calculada`; as outras situações dão `CX093`.
- `radar_saldo` devolve `{ empresa_id, modalidade, limite_usd, usado_usd, comprometido_usd, saldo_usd, margem_pct, janela_inicio, janela_fim, proxima_saida_em, proxima_saida_usd }`. Usado (`previsto = false`) e comprometido (`previsto = true`) são os da janela que termina em `na_data`. A empresa de referência é a matriz (`coalesce(matriz_id, id)`): limite dela, movimentos dela e das filiais. `nao_habilitada`, ou limite vazio em `expressa` e `limitada`: `CX094`.
- A janela é de meses de calendário: `data_referencia > na_data - interval '6 months'` e `<= na_data`.
- Chaves de `registrar_declaracao`: colunas de `declaracao_importacao`. Chamada de novo com o mesmo número no mesmo processo atualiza a linha (o canal costuma sair depois do registro); declaração do processo ainda sem número também é atualizada, em vez de inserir outra. Número de outro processo dá `CX095`. `importador_cnpj` vazio na importação direta é o da empresa.
- Movimento realizado: `valor_usd` = `valor_aduaneiro_brl` ÷ `taxas_cambio->>'USD'`, `data_referencia` é o dia do registro e a linha prevista do processo vira a realizada, com `declaracao_id`. Chamada repetida corrige a mesma linha. Segunda declaração do processo (embarque parcial) insere outra. Sem taxa do dólar em `dados`, use o dólar do dia e escreva em `observacao` que foi estimado.
- Marcos: `declaracao_registrada` com `data_registro`; `canal_definido` com `data_canal`; `desembaracado` com `data_desembaraco`, quando vierem.
- `registrar_nova_vigencia`: lista fechada das oito tabelas do contrato (outra: `22023`). Papéis: financeiro e administrador nas do grupo G02; administrador em `ncm_aliquota` e `tarifa_local`; coordenador, financeiro e administrador em `parceiro_tabela_preco`. A linha nova copia a atual, troca o que veio em `dados` e zera `conferido_em`, quando a tabela o tem; `vigencia_inicio` tem de ser maior que a da atual. Base legal obrigatória nas fiscais (`base_legal`; `ato_normativo` em `medida_defesa_comercial`; `fonte_url` em `ncm_aliquota`, que não tem coluna de base legal): `CX096`.
- `registrar_decisao`: chaves são as colunas de `decisao_registro`, mais `comparacao_id` e `vencedora_id`; com elas, grava `vencedora_id`, `decidida_por` e `decidida_em` em `simulacao_comparacao`. `substitui_id` passa a antiga a `substituida`.

**Pronto quando**
- [ ] Declaração de seis meses e um dia atrás não conta.
- [ ] Filial soma na matriz.
- [ ] Amostra sem cobertura cambial não conta.
- [ ] Registrar a declaração deixa um só movimento, realizado.
- [ ] Nova vigência fecha a anterior no dia anterior.
- [ ] Registrar o número e, depois, o canal do mesmo processo deixa uma declaração só e um movimento só.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, com limite de US$ 50.000 e declarações de US$ 30.000 e US$ 15.000 na janela, o saldo é US$ 5.000.

**Não fazer**
- Não calcule custo em SQL: o cálculo é do motor (E229 a E232).

### E186 — Criar processar_itens_brutos
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E033, E091, E092, E093, E096, E097, E098, E099, E100, E167, E168, E169
- **Contrato:** `processar_itens_brutos` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processar_itens_brutos.sql`, `supabase/rollbacks/<carimbo>_revert_processar_itens_brutos.sql`, `supabase/tests/processar_itens_brutos.test.sql`

**O que fazer**
1. Crie `processar_itens_brutos(fonte_id, limite)`: pegue lotes com `FOR UPDATE SKIP LOCKED`.
2. Pegue só `tipo_item = 'embarque'` com `processado_em` nulo: é o único tipo que esta função passa para a camada prata (`embarque_registro`). Os outros (`sancao_entidade`, `atributo_ncm`, `medida_defesa`, `embarque_rastreado` e os demais) são tratados e marcados pelo próprio conector. Leia só `payload->'mapeado'`, com os nomes de coluna de `embarque_registro`.
3. Em embarque, use `(fonte_id, id_externo)` quando existir; senão, `hash_dedup`.
4. Resolva importador por CNPJ e depois por apelido confirmado; fornecedor, só por apelido confirmado.
5. Nome não resolvido entra em `resolucao_entidade_fila` com até cinco candidatos por semelhança (`pg_trgm`, a partir de 0,45).
6. Marque o item como processado; em erro, grave a mensagem e siga.

**Detalhes que não podem faltar**
- Nome igual depois de normalizado continua sendo sugestão, nunca junção automática.
- Nome de até 35 caracteres que é começo de outro sai com aviso de nome cortado.
- A mesma grafia entra uma vez na fila, com a contagem de registros.
- Consignatário reconhecido como agente de carga marca `consignatario_e_agente`.
- `fonte_item_bruto` não tem contador: grave em `erro_processamento` o prefixo `[1/3] `, `[2/3] ` ou `[3/3] ` antes da mensagem. No terceiro, grave também `processado_em`: o item sai da fila e aparece na contagem de erros de `vw_fonte_saude`.
- `tenant_id` da linha: a empresa de `empresa_padrao_rotinas` do grupo do item (`organization_id`). `ncm_digitos`, `preco_por_kg_usd` (peso líquido; na falta, bruto) e `campos_ausentes` são preenchidos aqui quando a fonte não mandar.
- `(fonte_id, id_externo)` é índice único parcial: em `plpgsql`, `ON CONFLICT (fonte_id, id_externo) WHERE id_externo IS NOT NULL DO UPDATE`.
- `FOR UPDATE SKIP LOCKED` segura o item até o fim da transação; cada item roda em um bloco `BEGIN ... EXCEPTION` próprio.
- Devolva `{ lidos, gravados, atualizados, com_erro, na_fila_de_nomes, restantes }`.
- Erros: `CX100` em `processar_itens_brutos` ("Fonte desconhecida ou desligada.").

**Pronto quando**
- [ ] Reprocessar não duplica.
- [ ] Registro reenviado com peso corrigido atualiza a linha.
- [ ] Dois processos ao mesmo tempo não pegam o mesmo item.
- [ ] Um item com erro não derruba o lote.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, carregue dez itens, um deles inválido, e espere nove gravados e um com erro.

**Não fazer**
- Não consolide pares aqui (E188).

### E187 — Criar resolver_entidade, desfazer_resolucao e mesclar_fornecedores
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E071, E095, E096, E097, E098, E099, E100, E101, E102, E103, E147, E167, E168, E169
- **Contrato:** `resolver_entidade`, `desfazer_resolucao`, `mesclar_fornecedores` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_resolver_entidade.sql`, `supabase/rollbacks/<carimbo>_revert_resolver_entidade.sql`, `supabase/tests/resolver_entidade.test.sql`

**O que fazer**
1. Crie `resolver_entidade(fila_id, acao, alvo_id)`, com as ações `confirmar`, `escolher_outro`, `criar_novo` e `ignorar`.
2. Atualize `embarque_registro` e `homologacao_anatel` das linhas com aquele nome normalizado e grave o apelido confirmado.
3. Grave na fila `status`, `resolvido_id`, `resolvido_por`, `resolvido_em` e `registros_afetados`. `acao` → `status`: `confirmar` (usa `sugestao_id`) e `escolher_outro` (usa `alvo_id`) → `confirmado`; `criar_novo` → `criado_novo`; `ignorar` → `ignorado`.
4. Crie `desfazer_resolucao(fila_id)`: tire o vínculo dos registros cujo nome normalizado é o da fila e que apontam para `resolvido_id`, menos os do importador achado por CNPJ; marque o apelido `confirmado = false`; grave `desfeito_em` e volte a fila a `pendente`. Cadastro criado pela resolução e sem outro vínculo passa a `inativo`.
5. Crie `mesclar_fornecedores(manter_id, remover_id)`: mova todas as chaves estrangeiras para o cadastro mantido, junte apelidos e evidências e cancele o removido com motivo.
6. Chame `consolidar_relacoes_comerciais` para os importadores atingidos; ela nasce na E188: a chamada fica no corpo, dentro de `IF to_regprocedure('public.consolidar_relacoes_comerciais(uuid)') IS NOT NULL`, e o efeito é conferido no teste da E188.

**Detalhes que não podem faltar**
- Descubra as chaves estrangeiras por `pg_constraint`, para não esquecer tabela nova.
- Fornecedor com pagamento em aberto não pode ser o removido.
- `ignorar` não volta à fila quando o nome aparecer de novo.
- Nomes de tipo porto e parceiro só aceitam `escolher_outro` e `ignorar`.
- Erros: `CX101` em `resolver_entidade` ("Este nome já foi resolvido."); `CX102` em `mesclar_fornecedores` ("O cadastro a remover tem pagamento em aberto.").
- `criar_novo` de fornecedor grava `fornecedor_exterior` com `nome_en` igual ao nome bruto, `pais_id` do registro mais recente (sem país, erro `22023`), `origem = 'inteligencia_embarques'` (`anatel` quando o nome veio de lá) e `status = 'prospecto'`; de importador, `importador_nacional` com `papel = 'outro'` e `monitorado` falso.
- Mover chave que bate em restrição única (o mesmo apelido, o mesmo convite, o mesmo par): a linha do removido fica onde está e é cancelada com o motivo "cadastro mesclado". `relacao_comercial` não é movida: é refeita pela consolidação.
- Conta bancária não muda de dono: as contas do removido são inativadas, e o cadastro mantido precisa de conta própria verificada.
- Referência polimórfica (`entidade_tipo = 'fornecedor_exterior'` em `anexo`, `comentario`, `etiqueta_vinculo`, `interacao_fornecedor`, `verificacao_execucao`) também muda; `atividade`, que é só de inserção, fica.

**Pronto quando**
- [ ] Resolver um nome atualiza todos os registros dele.
- [ ] Desfazer volta ao estado anterior.
- [ ] Depois de mesclar, nenhuma linha não cancelada aponta para o removido, fora a linha do tempo.
- [ ] Assistente e leitor recebem recusa.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, resolva, desfaça e resolva de novo o mesmo nome e compare a contagem de registros ligados.

**Não fazer**
- Não mude a classe do fornecedor aqui (E189).

### E188 — Criar consolidar_relacoes_comerciais e comparar_periodos_importador
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E091, E095, E099, E101, E107, E108, E167, E168, E169, E187
- **Contrato:** `consolidar_relacoes_comerciais`, `comparar_periodos_importador` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_consolidar_relacoes_comerciais.sql`, `supabase/rollbacks/<carimbo>_revert_consolidar_relacoes_comerciais.sql`, `supabase/tests/consolidar_relacoes_comerciais.test.sql`

**O que fazer**
1. Crie `consolidar_relacoes_comerciais(importador_id)`; nulo recalcula todos.
2. Agrupe `embarque_registro` resolvido por importador, fornecedor e fonte e grave `contagem_por_fonte`.
3. Escolha `fonte_principal_id`: a de mais registros no período; no empate, a de menor `prioridade`.
4. Tire só dela quantidade, peso, valor, série mensal, NCM e portos; calcule as participações.
5. Recalcule `cobertura_fonte` e, no par que ficou sem registro, zere as contagens e ponha `ativa_ultimos_12m` falso; as visões só mostram par com registro.
6. Crie `comparar_periodos_importador`, com as classes `novo`, `sumiu`, `cresceu`, `caiu` e `estavel`.

**Detalhes que não podem faltar**
- Nunca some fontes diferentes.
- Variação de até 15% é `estavel`.
- A comparação usa a mesma fonte nos dois períodos e avisa se a cobertura de um deles é menor.
- Registro de importação desfeita não entra.
- Erros: `CX103` em `comparar_periodos_importador` ("Os períodos se sobrepõem ou estão invertidos.").
- `comparar_periodos_importador` devolve `(fornecedor_id, fornecedor_nome, embarques_p1, embarques_p2, peso_p1, peso_p2, valor_p1, valor_p2, variacao_pct, classificacao, cobertura_menor)`. A variação é a de embarques. `CX103` cobre fim antes do início e sobreposição.
- Formatos: `contagem_por_fonte` `{ "<codigo da fonte>": n }`; `serie_mensal` `[{ mes, embarques, peso, valor }]`, com `mes` em `AAAA-MM`; `ncms_principais` e `portos_origem`, os 10 maiores.
- Participação é sobre o total do importador na fonte principal de cada par.
- Devolve o número de pares gravados.

**Pronto quando**
- [ ] Mesmo embarque em duas fontes conta um.
- [ ] As participações de um importador somam 100%.
- [ ] Fornecedor só no segundo período sai como `novo`.
- [ ] Rodar duas vezes dá o mesmo resultado.
- [ ] `resolver_entidade` (E187) refaz o par do importador atingido.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, carregue 10 registros na fonte A e 7 na B para o mesmo par e espere 10, com as duas contagens guardadas.

**Não fazer**
- Não crie alerta de fornecedor novo aqui: é do monitoramento (E266).

### E189 — Criar recalcular_classe_fornecedor e gerar_evidencias_automaticas
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E071, E073, E099, E101, E102, E103, E167, E168, E169
- **Contrato:** `recalcular_classe_fornecedor`, `gerar_evidencias_automaticas` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_recalcular_classe_fornecedor.sql`, `supabase/rollbacks/<carimbo>_revert_recalcular_classe_fornecedor.sql`, `supabase/tests/recalcular_classe_fornecedor.test.sql`

**O que fazer**
1. Crie `gerar_evidencias_automaticas(fornecedor_id)`: termo no nome, variedade de capítulos de NCM, número de compradores, selo de marketplace e fabricante em `homologacao_anatel`.
2. Grave em `fornecedor_classe_evidencia` com peso e fonte; positivo aponta para fábrica, negativo para trading ou agente.
3. Não repita evidência automática do mesmo tipo: atualize.
4. Crie `recalcular_classe_fornecedor`: some os pesos das evidências ativas e grave classe e pontuação.
5. Classe confirmada só com evidência forte: auditoria presencial, Anatel, visita ou registro com escopo de fabricação.

**Detalhes que não podem faltar**
- Sem evidência, ou com soma entre −2 e 2, a classe é indefinida.
- Classe revisada por pessoa não é trocada: a divergência aparece na tela.
- Evidência forte dos dois lados: o domínio da classe não tem "fábrica com trading"; fica `fabrica_confirmada`, com a divergência na atividade.
- `TRADING` ou `IMPORT AND EXPORT` no nome é indício, não prova.
- Erros: `CX104` em `recalcular_classe_fornecedor` ("Fornecedor não encontrado.").
- Pesos das evidências automáticas (`tipo`, `aponta_para`, `peso`), valores de partida:

| Sinal | Evidência |
| --- | --- |
| `TRADING`, `IMPORT AND EXPORT` ou `SUPPLY CHAIN` no nome | `nome_razao_social`, `trading`, -2 |
| `LOGISTICS`, `FREIGHT` ou `FORWARDING` no nome | `nome_razao_social`, `agente_de_carga`, -4 |
| fabricante em `homologacao_anatel` ligada ao fornecedor | `anatel_fabricante`, `fabrica`, 5 |
| 8 ou mais capítulos de NCM distintos, com 10 ou mais embarques | `variedade_de_ncm`, `trading`, -2 |
| até 2 capítulos, com 10 ou mais embarques | `variedade_de_ncm`, `fabrica`, 1 |
| perfil com `auditada = true` | `selo_marketplace`, `fabrica`, 2 |

- O número de compradores entra só na descrição da evidência de variedade: sozinho não aponta para nenhum lado.
- Faixas: soma de 3 em diante, `fabrica_provavel`; de -3 para baixo, `trading_provavel`; entre -2 e 2, `indefinido`; `agente_de_carga` quando essa evidência existe e a soma é negativa. Forte são os tipos `auditoria_presencial_marketplace`, `anatel_fabricante`, `visita` e `registro_empresarial`: com uma apontando para fábrica e soma de 3 em diante, `fabrica_confirmada`; com `registro_empresarial` ou `visita` apontando para trading e soma de -3 para baixo, `trading_confirmada`.
- Sinal automático que deixou de valer é cancelado com motivo. Evidência com `automatica = false` nunca é tocada.
- `gerar_evidencias_automaticas` devolve quantas criou ou mudou; `recalcular_classe_fornecedor`, a classe.

**Pronto quando**
- [ ] Dongguan Chuangyizhe, com homologação da Anatel, sai fábrica confirmada.
- [ ] Fornecedor sem evidência sai indefinido.
- [ ] Rodar duas vezes não duplica evidência.
- [ ] Revisão humana é preservada.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, use os fornecedores da XBZ do `HISTORICO.md` e compare com a classificação apurada lá.

**Não fazer**
- Não consulte a web aqui.

### E190 — Criar promover_item_lista, pontuar_cotacoes e tamanho_amostra_aql
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E034, E071, E073, E076, E077, E079, E080, E081, E082, E083, E084, E167, E168, E169
- **Contrato:** `promover_item_lista`, `pontuar_cotacoes`, `tamanho_amostra_aql`, `aplicar_verificacao`, `concluir_verificacao`, `importar_lista_sourcing`, `enviar_rfq`, `registrar_resposta_cotacao`, `escolher_cotacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_promover_item_lista.sql`, `supabase/rollbacks/<carimbo>_revert_promover_item_lista.sql`, `supabase/tests/promover_item_lista.test.sql`

**O que fazer**
1. Crie `importar_lista_sourcing` e `promover_item_lista`; a promoção liga ao cadastro existente quando o usuário escolher, ou cria um novo com perfil e ofertas.
2. Crie `enviar_rfq`, `registrar_resposta_cotacao` e `escolher_cotacao`.
3. Crie `pontuar_cotacoes(rfq_id, pesos)` com as chaves `custo`, `prazo`, `pedido_minimo`, `classe` e `desvio`; cada nota vai de 0 a 100, relativa à melhor proposta.
4. Crie `tamanho_amostra_aql(lote, nivel, aql)`, com a tabela de amostragem simples normal gravada em tabela interna de consulta.
5. Crie `aplicar_verificacao` e `concluir_verificacao`.

**Detalhes que não podem faltar**
- Enviar cotação exige ao menos um convidado; menos de três gera aviso.
- O token aparece uma vez; no banco fica só o hash.
- Moedas diferentes são comparadas pelo custo nacionalizado; proposta sem ele fica sem nota.
- Escolher cotação exige justificativa e rejeita as demais.
- Lote menor que a amostra pede inspeção de 100%.
- A tabela de amostragem não está na pesquisa: confira na norma ABNT NBR 5426 antes de gravar.
- Erros: `CX105` em `enviar_rfq` ("Convide ao menos um fornecedor."); `CX106` em `registrar_resposta_cotacao` ("O prazo desta cotação terminou."); `CX107` em `escolher_cotacao` ("Justifique a escolha."); `CX108` em `concluir_verificacao` ("Há item sem resposta ou sem a evidência obrigatória."); `CX109` em `tamanho_amostra_aql` ("Lote, nível ou limite de defeito fora da tabela.").
- Chaves: `importar_lista_sourcing`, colunas de `lista_sourcing` e `itens` com as de `lista_sourcing_item`; `registrar_resposta_cotacao`, `rfq_id`, `fornecedor_id`, as colunas de `cotacao_fornecedor` e `itens` com as de `cotacao_fornecedor_item`, mais `link_publico_id` quando vem de link (nesse caso `rfq_id` e `fornecedor_id` saem do convite, não do que chegou).
- `promover_item_lista`: sem `fornecedor_id` no item, cria o cadastro com `origem = 'marketplace'` e o país `CN`, se a plataforma for `alibaba`, `made_in_china`, `global_sources` ou `c1688`, ou `IN`, se for `indiamart` ou `tradeindia`; noutra plataforma, exige o fornecedor ligado antes. Muda o item para `promovido`.
- `enviar_rfq` cria os links por `criar_link_publico` (E192) e devolve `{ convites: [{ convite_id, fornecedor_id, token, expira_em }], aviso }`; a validade vai até `prazo_resposta`, no fim do dia, com 30 dias quando não há prazo. A E192 vem depois: aqui se testa a recusa `CX105`, e o caso feliz entra no teste da E192.
- `escolher_cotacao`: vencedora `aprovada`, demais `rejeitada`; em `rfq`, `cotacao_vencedora_id`, `decisao_md` e `status = 'concluido'`.
- Nota: `custo`, `prazo` e `pedido_minimo`, melhor valor ÷ valor da proposta × 100; `classe`, 100, 75, 50, 25 e 0 de `fabrica_confirmada` a `trading_confirmada`, e 0 em `agente_de_carga`; `desvio`, 100 sem desvio, menos 25 por item com `desvio_especificacao_md`, até 0. Peso padrão: 50, 15, 10, 15 e 10. O custo é o da maior quantidade cotada por todas.
- `aplicar_verificacao` recusa modelo inativo; `concluir_verificacao` devolve `{ status, pontuacao, pontuacao_maxima, reprovados_criticos }`. Abaixo de `pontuacao_minima`, `reprovada`.
- `tamanho_amostra_aql` devolve `{ letra, amostra, aceite, rejeicao, inspecao_total }`. AQL 0 usa a amostra da letra com aceite 0 e rejeição 1. A tabela interna se chama `amostragem_aql`, tem RLS ligada e nenhuma política. A mesma tabela está na MIL-STD-105E, de acesso público; confira uma contra a outra e escreva a fonte no comentário.

**Pronto quando**
- [ ] Promover duas vezes não duplica.
- [ ] Resposta corrigida atualiza a mesma proposta.
- [ ] Pesos que não somam 100 são normalizados.
- [ ] Item crítico reprovado reprova a verificação.
- [ ] Lote de 1.000, nível II, devolve letra J e amostra de 80; lote de 4.000, AQL 2,5, letra L, amostra 200, aceite 10 e rejeição 11.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie um pedido de cotação com três propostas em duas moedas e confira a ordem pela nota.

**Não fazer**
- Não envie e-mail nem mensagem aqui (E275 e E276).

### E191 — Criar rotina_avaliar_alertas, reconhecer_alerta, resolver_alerta, rotina_atualizar_exposicao_cambial e rotina_limpar_infra
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E027, E028, E042, E093, E117, E128, E151, E163, E164, E167, E168, E169, E171, E173, E174, E177, E178, E183, E185
- **Contrato:** `rotina_avaliar_alertas`, `reconhecer_alerta`, `resolver_alerta`, `rotina_atualizar_exposicao_cambial`, `rotina_limpar_infra`, `atribuir_alerta`, `adiar_alerta`, `converter_alerta_em_ocorrencia`, `testar_regra_alerta` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_rotina_avaliar_alertas.sql`, `supabase/rollbacks/<carimbo>_revert_rotina_avaliar_alertas.sql`, `supabase/tests/rotina_avaliar_alertas.test.sql`

**O que fazer**
1. Crie a função interna `avaliar_regra_alerta(regra_id)`, com um caso para cada uma das 34 regras agendadas da tabela de "Detalhes", que devolve entidade, processo, limiar, severidade, título, mensagem, dados e vencimento.
2. Crie `rotina_avaliar_alertas`: rode as regras agendadas ativas de cada empresa e abra cada resultado com `abrir_alerta` (E169). Devolva quantos alertas novos nasceram. Troque a versão provisória de `reavaliar_alertas_processo` pela definitiva: a mesma avaliação, só para um processo.
3. Repetição de regra diária renova `renovado_em` e `dados`; alerta cuja condição sumiu vira `expirado`.
4. Enfileire em `notifications` uma linha por pessoa, processo e dia, com o id dos alertas nos metadados.
5. Crie os gatilhos das regras de evento que nenhuma função dispara: `trg_producao_acompanhamento_alerta`, `trg_numerario_alerta`, `trg_despesa_parceiro_alerta` e `trg_inspecao_alerta` (lista em "Detalhes").
6. Crie `reconhecer_alerta`, `resolver_alerta`, `atribuir_alerta`, `adiar_alerta`, `converter_alerta_em_ocorrencia` e `testar_regra_alerta`.
7. Crie `rotina_atualizar_exposicao_cambial` e `rotina_limpar_infra`.

**Detalhes que não podem faltar**
- "Hoje" é o dia de Brasília.
- Processo pausado não gera alerta de permanência; os de prazo externo continuam.
- Alerta de pagamento e de conta não leva valor nem número da conta.
- Com `cria_tarefa`, publique `tarefa.solicitada`; com `cria_ocorrencia`, abra a ocorrência.
- Resolver exige texto. Alerta de conta alterada só se resolve verificando a conta.
- `rotina_limpar_infra` só toca nas quatro tabelas citadas no contrato.
- Erros: `CX110` em `resolver_alerta` ("Escreva como o alerta foi resolvido."); `CX111` em `resolver_alerta` ("Este alerta só se resolve com a verificação da conta."); `CX112` em `adiar_alerta` ("Informe a data e o motivo; alerta crítico adia no máximo 3 dias.").
- **As 34 regras agendadas.** Os limiares ("N dias") vêm de `regra_alerta.parametros` (nomes de chave da E163, valores da E217). Regra com vários limiares gera um alerta por limiar alcançado; quando o fato é visto pela primeira vez já com mais de um limiar passado, só o mais próximo do prazo. Data em falta não gera alerta. Só processos `ativo` ou `pausado`; `PARADO_NA_ETAPA` ignora os pausados.

| Regra | Entidade | Dispara quando |
| --- | --- | --- |
| `PARADO_NA_ETAPA` | processo | permanência acima de `sla_dias` × múltiplo; em etapa `marco_saida`, na data prevista do marco e 7 dias depois |
| `DATA_LIMITE_PEDIDO` | item do plano `planejado` ou `em_cotacao`; processo antes da etapa `pedido` | `data_limite_pedido` a N dias |
| `FERIADO_CHINA` | pedido em aberto | carga pronta ou embarque previsto dentro de `feriado` `parada_fabrica` que começa em até N dias |
| `DOC_OBRIGATORIO_FALTANDO` | processo | documento exigido (critério da E171) faltando há N dias na etapa; limiar com o código do documento |
| `CORTE_DOCUMENTOS` | embarque ainda não embarcado | `data_limite_documentos` a N dias |
| `PAGAMENTO_VENCENDO` | pagamento não enviado | `vencimento_previsto` a N dias |
| `ORIGINAL_NAO_RECEBIDO` | embarque marítimo | `eta` a N dias e `bl_liberado` falso |
| `NUMERARIO_NAO_APROVADO` | processo, menos courier | `eta` a N dias sem numerário `aprovado` ou adiante |
| `FREE_TIME_VENCENDO` | contêiner não devolvido | `free_time_fim` a N dias |
| `FREE_TIME_VENCIDO` | contêiner não devolvido | hoje depois de `free_time_fim`; diária: uma linha, renovada |
| `CARGA_SEM_DECLARACAO` | processo | N dias desde `presenca_de_carga` sem `declaracao_registrada` |
| `DECLARACAO_SEM_DESEMBARACO` | declaração | N dias desde `data_registro` sem `data_desembaraco` |
| `DESEMBARACO_SEM_RETIRADA` | processo | N dias desde `desembaracado` sem `retirada` |
| `RISCO_ABANDONO` | processo | N dias desde `descarregado` (aéreo: `chegada`) sem declaração registrada |
| `EXIGENCIA_VENCENDO` | exigência `aberta`, `em_atendimento` ou `prorrogada` | `prazo` a N dias |
| `LICENCA_VENCENDO` | licença `deferida`; `fornecedor_certificacao`; `produto_conformidade` | `valida_ate` a N dias |
| `HABILITACAO_VENCENDO` | `empresa_habilitacao` ativa; empresa com `radar_valido_ate` | validade a N dias |
| `RADAR_PERTO_DO_LIMITE` | empresa matriz | usado mais comprometido de `radar_saldo` acima de `limite_pct` do limite; limiar com o mês |
| `CUSTO_ACIMA_DO_PREVISTO` | processo | realizado da categoria acima do previsto em `limite_pct`; limiar com a categoria |
| `PARAMETRO_FISCAL_SEM_CONFERENCIA` | parâmetro vigente | `conferido_em` nulo ou de mais de N dias |
| `FONTE_FALHANDO` | fonte ativa | as últimas `execucoes` execuções em `falhou`; limiar com o dia da primeira |
| `FONTE_PERTO_DO_TETO` | fonte paga | consumo do mês acima de `limite_pct` de `orcamento_mensal_usd`; limiar com o mês |
| `CARGA_PRONTA_VENCIDA` | pedido | N dias depois de `data_carga_pronta_atual` sem o marco `producao_concluida` |
| `PRODUCAO_SEM_NOTICIA` | pedido `em_producao` ou `sinal_pago` | N dias desde o último `producao_acompanhamento` ou, sem nenhum, desde o sinal |
| `COTACAO_VENCENDO` | cotação `aprovada` ainda sem pedido; cotação de frete `escolhida` ainda sem embarque | `valida_ate` a N dias |
| `LICENCA_PENDENTE` | licença com `bloqueia_embarque` não deferida | carga pronta a N dias |
| `CATALOGO_PENDENTE` | produto do processo em importação direta | `eta` a N dias e `produto_catalogo_pu` da empresa inexistente ou diferente de `ativado` |
| `ARMAZENAGEM_MUDA_DE_PERIODO` | embarque descarregado e não retirado | `armazenagem_periodo_fim` a N dias |
| `CAMBIO_ACIMA_DO_ORCADO` | processo com parcela em aberto | taxa do dia da moeda acima de `taxa_cambio_prevista` em `limite_pct`; limiar com o mês |
| `ANTECIPADO_SEM_EMBARQUE` | pagamento `antecipado` enviado | N dias desde `pago_em` sem o marco `embarcado` |
| `PRAZO_DE_RECLAMACAO_VENCENDO` | recebimento com divergência e sem `reclamacao_fornecedor` | `recebido_em` mais `prazo_reclamacao_dias` a N dias |
| `PRECO_ABAIXO_DA_REFERENCIA` | item do processo | preço por quilo (líquido; na falta, bruto), em dólar, abaixo da média de 12 meses do NCM e do país em `preco_referencia_ncm` (`comexstat`) por `limite_pct` ou mais |
| `PRODUTO_COM_FORNECEDOR_UNICO` | produto `ativo` | um só fornecedor `homologado` com oferta ou pedido dele; limiar com o mês |
| `RADAR_SEM_OPERACAO` | empresa matriz habilitada | 12 meses do último `radar_movimento` realizado a N dias |

- **As 15 regras de evento** e quem as dispara: `EMBARCOU_COM_PENDENCIA` E172; `ETA_MUDOU` e `CARGA_ROLADA` E178; `DIVERGENCIA_DOCUMENTAL` E177 e E179; `ANTIDUMPING_NO_ITEM` E180; `DADO_BANCARIO_ALTERADO` e `SALDO_SEM_CONDICAO` E182; `CANAL_NAO_VERDE` E185; `FORNECEDOR_EM_SANCAO` E246; `FORNECEDOR_NOVO_DETECTADO` E266; e, por gatilho desta etapa, `PRODUCAO_ATRASADA` (`atraso_dias > 0`; limiar: a data nova), `INSPECAO_REPROVADA` (status passa a `reprovada`), `NUMERARIO_ACIMA_DO_PREVISTO` (`diferenca_pct` acima de `limite_pct`), `DESPESA_ACIMA_DA_TABELA` (`acima_da_tabela`) e `ADIANTAMENTO_NA_ENCOMENDA` (numerário pago à trading de processo em encomenda cuja soma passa de `trading_contrato.pct_sinal_encomenda` do valor da mercadoria, antes da nota `trading_venda`). A chave de deduplicação evita repetição quando a função e o gatilho veem o mesmo fato.
- Severidade: a da regra; com `severidade_no_ultimo`, o último limiar da lista usa essa.
- Expirar: alerta agendado em `aberto` ou `reconhecido` cuja condição não aparece mais na avaliação vira `expirado`. Alerta de evento não expira sozinho, só com o processo cancelado.
- Destinatários: `papeis_destino` sem prefixo busca `processo_participante` com `recebe_alertas` e o `responsavel_id` do processo; `papel:<app_role>` busca os usuários daquele papel na empresa. Sem processo ou sem ninguém no papel, vão os coordenadores. A mesma passada também notifica os alertas de evento ainda sem notificação: o vínculo é o `id` do alerta nos metadados de `notifications` (colunas reais: a migração da E027).
- `reconhecer_alerta` só sai de `aberto`; `resolver_alerta`, de qualquer situação aberta; `atribuir_alerta` grava o responsável e não muda o status. `adiar_alerta` exige data futura; crítico, até 3 dias, por coordenador, diretor ou administrador. `converter_alerta_em_ocorrencia` exige alerta com processo, reaproveita `ocorrencia_id` se já houver e passa o alerta a `em_tratamento`.
- `testar_regra_alerta` devolve `(entidade_tipo, entidade_id, processo_id, limiar, severidade, titulo, mensagem)`; em regra de evento, devolve vazio.
- Exposição: por empresa e moeda, `valor_em_aberto` é a soma dos pagamentos não enviados nem cancelados; `valor_protegido`, a parte com vínculo de câmbio; `taxa_media_orcada`, a de `taxa_cambio_prevista` ponderada pelo valor. Grava com `ON CONFLICT ... DO UPDATE` no dia.
- `rotina_limpar_infra` apaga em lotes de 5.000. De `fonte_item_bruto`, só item com `processado_em` preenchido e recebido há mais de 180 dias, e nunca o mais novo de cada `(fonte_id, tipo_item, id_externo)`: ele é a cópia vigente de sanções, atributos de NCM e medidas de defesa. As chaves que apontam para o item são `ON DELETE SET NULL` (E099 e E129).

**Pronto quando**
- [ ] As 34 regras agendadas e as 5 dos gatilhos desta etapa têm um teste que dispara e um que não dispara; as outras 10 são testadas nas etapas que as disparam.
- [ ] `rotina_limpar_infra` mantém o item mais novo de cada identificador, mesmo com 200 dias, e apaga o anterior a ele.
- [ ] Free time a 7, 3 e 1 dia gera três alertas, um em cada data.
- [ ] Contêiner vencido há 10 dias tem um alerta só.
- [ ] Testar regra não grava.
- [ ] Alerta adiado volta na data.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, rode a rotina duas vezes seguidas: a segunda não cria alerta novo.

**Não fazer**
- Não envie e-mail nem WhatsApp aqui (E275 e E276).

### E192 — Criar criar_link_publico, validar_link_publico e usuario_pode_exportar
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E022, E029, E033, E034, E082, E167, E168, E169, E190
- **Contrato:** `criar_link_publico`, `validar_link_publico`, `usuario_pode_exportar`, `revogar_link_publico`, `reenviar_evento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_criar_link_publico.sql`, `supabase/rollbacks/<carimbo>_revert_criar_link_publico.sql`, `supabase/tests/criar_link_publico.test.sql`, `supabase/tests/enviar_rfq.test.sql`

**O que fazer**
1. Crie `criar_link_publico`: gere 32 bytes aleatórios, devolva o token em base64url e guarde o HMAC-SHA256 com `LINK_PUBLICO_PEPPER`, lido do Vault. Em `cotacao`, na mesma transação, revogue o link anterior do convite (motivo "substituído por link novo") e grave o novo em `rfq_convite.link_publico_id`.
2. Crie `validar_link_publico(tipo, token)`: confira hash, tipo, validade e revogação, some o acesso e devolva o id do link.
3. Crie `revogar_link_publico`, com motivo.
4. Crie `usuario_pode_exportar(escopo)`, que lê `excecao_exportacao` vigente do usuário.
5. Crie `reenviar_evento(outbox_id)`, só para administrador, que zera as tentativas do evento esgotado.

**Detalhes que não podem faltar**
- Token errado, vencido, revogado ou de outro tipo devolve o mesmo resultado nulo.
- Links de `processo` e `despesa` só são criados e validados com o parâmetro correspondente ligado.
- `validar_link_publico` só é executável por `service_role`.
- Validade máxima de 90 dias; padrão de 30.
- Exceção de exportação vencida ou revogada não vale; escopo `*` cobre tudo.
- Erros: `CX120` em `criar_link_publico` ("Este tipo de link está desligado nas configurações."); `CX121` em `reenviar_evento` ("Só o administrador reenvia eventos.").
- Tipo do link → `entidade_tipo`: `cotacao`, `rfq_convite`; `pedido`, `pedido_exterior`; `processo`, `processo_importacao`; `despesa`, `parceiro`. Na `despesa`, o `entidade_id` recebido é o do processo: o parceiro é o despachante dele, `processo_id` é gravado e, sem despachante, erro `22023`. Idioma: `en` em cotação e pedido, `pt` nos demais.
- Parâmetros: `link_publico_processo_ativo` e `link_publico_despesa_ativo`; chave ausente vale desligado.
- `usuario_pode_exportar` olha `usuario_id = auth.uid()`, `revogada_em` nulo e agora entre `valida_de` e `valida_ate`.
- `reenviar_evento` usa `eventos_reenfileirar` do kit; não altere `outbox` direto.
- Quem criou o link lê e revoga o próprio.

**Pronto quando**
- [ ] O token não aparece em nenhuma tabela nem log.
- [ ] Link vencido é recusado.
- [ ] Desligar o parâmetro invalida os links já criados.
- [ ] Usuário sem exceção recebe falso.
- [ ] `anon` não executa nenhuma destas funções.
- [ ] `enviar_rfq` com três convites cria três links do tipo `cotacao`, muda convites e pedido de cotação para `enviado` e devolve cada token uma vez.
- [ ] Segundo link do mesmo convite: o primeiro token passa a ser recusado e `rfq_convite.link_publico_id` aponta para o segundo.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie um link, valide, revogue e valide de novo: o último resultado é nulo. No segundo arquivo, o caso feliz de `enviar_rfq` (E190).

**Não fazer**
- Não crie rota pública aqui (E286 a E288).

### E193 — Criar busca_global e painel_indicadores
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E071, E095, E112, E127, E128, E160, E161, E167, E168, E169
- **Contrato:** `busca_global`, `painel_indicadores` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_busca_global.sql`, `supabase/rollbacks/<carimbo>_revert_busca_global.sql`, `supabase/tests/busca_global.test.sql`

**O que fazer**
1. Crie `busca_global(termo)`: com menos de 2 caracteres, devolva vazio.
2. Procure primeiro igualdade de código, BL, contêiner, declaração, CNPJ e NCM; depois texto e semelhança em nomes, títulos, artigos e glossário.
3. Devolva até 8 linhas por tipo, com tipo, id, título, subtítulo e a rota da tela.
4. Crie `painel_indicadores(inicio, fim)`: um objeto JSON com uma chave por indicador da tabela de "Detalhes".

**Detalhes que não podem faltar**
- `busca_global` é `SECURITY INVOKER`: cada um acha só o que pode ler.
- Contêiner e CNPJ são comparados sem pontuação.
- Indicador financeiro sai nulo para quem não vê financeiro.
- Divisão por zero devolve nulo, nunca erro.
- As fórmulas são as da seção C de `pesquisa/04_plataformas_globais.md`.
- Erros: `CX122` em `painel_indicadores` ("O período é inválido.").
- `busca_global` devolve `(tipo, id, titulo, subtitulo, rota)`. Tipos e rotas: `processo` `/processos/<id>`; `embarque` e `conteiner` `/processos/<processo_id>/embarque`; `declaracao` `/processos/<processo_id>/aduana`; `pedido` `/pedidos/<id>`; `fornecedor` `/fornecedores/<id>`; `importador` `/inteligencia/importadores/<id>`; `artigo` `/conhecimento/<slug>`; e `produto`, `ncm`, `cotacao` e `termo`, com a rota da tela correspondente em `plano/contrato/telas_2_inteligencia_fornecedores.md` e `telas_3_financeiro_simuladores_cadastros.md`. Semelhança (`similarity`) só com 4 caracteres ou mais, a partir de 0,35.
- Formato de cada chave: `{ "valor": n, "valor_anterior": n, "casos": n, "detalhe": [...] }`; o período anterior tem a mesma duração e termina na véspera de `inicio`.

| Chave | Valor | `detalhe` |
| --- | --- | --- |
| `processos_por_etapa` | processos ativos hoje | `[{ etapa_codigo, nome, ordem, quantidade }]` |
| `transito_e_desvio_eta` | média de dias entre `embarcado` e `chegada` | `[{ origem, destino, dias, desvio_dias, pontualidade_pct }]` |
| `permanencia_no_porto` | média de dias entre descarga e saída do terminal | `[{ local, dias }]` |
| `tempo_desembaraco` | média de dias entre registro e desembaraço | `[{ canal, dias }]` |
| `free_time` | dias usados ÷ dias livres × 100 | `[{ armador, uso_pct, estouro_pct }]` |
| `custo_sobreestadia` | soma cobrada em reais (só financeiro) | `[{ tipo, previsto_brl, cobrado_brl }]` |
| `cambio_contra_ptax` | média de `spread_pct` (só financeiro) | `[{ contrato_id, instituicao, spread_pct, vet }]` |
| `desempenho_parceiros` | média das notas | `[{ parceiro_id, nome, tipo, nota }]` |
| `documentacao_em_dia` | embarques com todo documento exigido aprovado até o corte ÷ embarques × 100 | `[{ processo_id, codigo, em_dia }]` |
| `excecoes` | alertas e ocorrências abertos | `[{ tipo, quantidade, idade_media_dias, resolucao_media_dias }]` |
| `consumo_fontes` | gasto do período em dólar (coordenador e administrador) | `[{ fonte, mes, custo_usd }]` |

- Os outros relatórios de `/relatorios` leem as visões da E195 e da E196.
- `painel_indicadores` é `SECURITY INVOKER`; quem vê financeiro é quem passa em `comex_ve_financeiro()`.

**Pronto quando**
- [ ] Buscar parte do BL acha o embarque.
- [ ] Leitor não recebe pagamento na busca.
- [ ] Período sem dados devolve chaves com nulo.
- [ ] Busca com 10 mil processos responde em menos de 300 ms, conferido com `EXPLAIN ANALYZE`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, busque por código, contêiner com hífen e nome com erro de uma letra.

**Não fazer**
- Não crie tela (E332 e E454).

### E194 — Criar as visões de processo e de início
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E109, E112, E137, E142, E147, E164, E166, E167, E171, E178, E182
- **Contrato:** `vw_kanban_processo`, `vw_processo_resumo`, `vw_processo_publico`, `vw_processo_prazos`, `vw_painel_contadores`, `vw_excecoes`, `vw_minhas_pendencias` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_visoes_de_processo.sql`, `supabase/rollbacks/<carimbo>_revert_visoes_de_processo.sql`, `supabase/tests/visoes_de_processo.test.sql`

**O que fazer**
1. Crie cada visão com `CREATE VIEW ... WITH (security_invoker = true)`, na ordem do contrato.
2. `vw_kanban_processo`: base em `processo_importacao` com `kanban_etapa`; uma linha por processo, de qualquer situação, com as colunas da tabela de "Detalhes".
3. `vw_processo_resumo` e `vw_processo_publico`: a segunda sem nenhuma coluna de valor.
4. `vw_processo_prazos`: união com `tipo_prazo` em `item`, `corte_carga`, `corte_documentos`, `etd`, `eta`, `free_time`, `pagamento`, `licenca`, `exigencia`, `numerario`.
5. `vw_painel_contadores`, `vw_excecoes` (com `ordem_severidade` de 1 a 5) e `vw_minhas_pendencias`.
6. Dê `GRANT SELECT` a `authenticated`, menos em `vw_processo_publico`, que é só de `service_role`.

**Detalhes que não podem faltar**
- `vw_kanban_processo` e `vw_processo_resumo` não filtram a situação: a tela filtra por `status` (o quadro pede `rascunho`, `ativo` e `pausado`; a lista, o que a pessoa escolher). Nas linhas filhas de todas as visões, o filtro fixo é `cancelado_em IS NULL`, onde a coluna existe.
- Tabela restrita entra por junção opcional.
- `dias_restantes` usa o dia de Brasília.
- `vw_minhas_pendencias` casa responsável direto ou papel no processo; inclui próxima ação de fornecedor vencida.
- Alerta adiado não aparece até a data.
- Colunas, com estes nomes:

| Visão | Colunas |
| --- | --- |
| `vw_kanban_processo` | `id`, `tenant_id`, `codigo`, `titulo`, `status`, `tipo_compra`, `etapa_id`, `etapa_codigo`, `etapa_nome`, `etapa_ordem`, `macrofase`, `ordem_na_coluna`, `etapa_desde`, `dias_na_etapa`, `sla_dias`, `sla_critico_dias`, `sla_origem`, `prazo_etapa` (data), `saude`, `saude_motivos`, `prioridade`, `empresa_id`, `fornecedor_id`, `fornecedor_nome`, `modal`, `modalidade`, `incoterm`, `origem`, `destino`, `etd`, `eta`, `eta_original`, `dias_atraso_eta`, `data_chegada`, `data_desembaraco`, `bl_principal`, `conteineres text[]`, `numero_declaracao`, `canal`, `free_time_fim`, `valor_mercadoria`, `moeda`, `valor_usd`, `custo_previsto_brl`, `custo_realizado_brl`, `pendencias_abertas`, `pendencias_herdadas jsonb` (`[{ etapa_codigo, etapa_nome, quantidade }]`, `[]` quando não há), `alertas_abertos`, `responsavel_id`, `responsavel_nome`, `despachante`, `agente`, `etiquetas jsonb`, `created_at` |
| `vw_processo_resumo` | todas as de `processo_importacao`, mais os nomes de empresa, fornecedor, trading, despachante, agente, seguradora e transportadora, `rota` por extenso, `itens`, `quantidade_total`, `peso_bruto_total_kg`, `peso_liquido_total_kg`, `cbm_total`, `caixas_total`, `custo_medio_unidade_brl`, `proximo_marco`, `proximo_marco_em` |
| `vw_processo_publico` | `processo_id`, `codigo`, `titulo`, `etapa`, `marcos jsonb` (`nome`, `nome_en`, `previsto`, `realizado`), `embarque jsonb` (navio, viagem, conhecimento, origem, destino, `etd`, `eta`, contêineres), `documentos jsonb` (tipo, número, `anexo_id`; só com `anexo.compartilhavel`) |
| `vw_processo_prazos` | `processo_id`, `processo_codigo`, `processo_titulo`, `tenant_id`, `tipo_prazo`, `entidade_id`, `descricao`, `data`, `dias_restantes`, `responsavel_id`, `responsavel_nome` |
| `vw_painel_contadores` | uma linha por empresa: `tenant_id`, `processos_ativos`, `por_macrofase jsonb`, `em_producao`, `em_transito`, `no_porto`, `em_despacho`, `licencas_pendentes`, `exigencias_abertas`, `alertas_criticos`, `pagamentos_semana`, `free_time_vencendo` |
| `vw_excecoes` | `origem` (`alerta` ou `ocorrencia`), `id`, `tenant_id`, `tipo`, `titulo`, `mensagem`, `severidade`, `ordem_severidade` (1 = `critica`), `status`, `aberta_em`, `idade_dias`, `processo_id`, `processo_codigo`, `responsavel_id`, `responsavel_nome`, `orientacao_md`, `vence_em` |
| `vw_minhas_pendencias` | `tipo` (`checklist`, `documento`, `pagamento`, `despesa`, `numerario`, `nome`, `alerta`, `proxima_acao`), `id`, `titulo`, `processo_id`, `processo_codigo`, `etapa_codigo`, `prazo`, `rota`, `acao` |

- `pendencias_herdadas` agrupa por etapa os obrigatórios `pendente` ou `bloqueado` de etapas de ordem menor que a atual.
- Contadores: `processos_ativos`, `status = 'ativo'`; em produção e em trânsito, macrofases `produzir` e `transitar`; no porto, etapa `chegada`; em despacho, etapa `despacho`; licenças, `bloqueia_embarque` não deferida ou `em_exigencia`; exigências, `aberta`, `em_atendimento` e `prorrogada`; pagamentos da semana, vencidos e até domingo, nulo para quem não vê financeiro.
- `vw_minhas_pendencias` por papel do usuário: documentos `recebido` ou `em_conferencia`, comprador, coordenador, administrador e assistente; pagamentos `a_liberar`, financeiro, diretor e administrador; pagamentos em `aguardando_segunda_aprovacao`, todo diretor diferente de `liberado_por`; despesas e numerários a decidir, financeiro e administrador; nomes a resolver, comprador, coordenador e administrador (uma linha com a contagem). `papel_responsavel` do item casa com o papel da pessoa em `processo_participante`; sem ninguém no papel, `comprador` casa com `buyer` e `financeiro` com `finance`.
- Nome de pessoa vem de `profiles`; se a política do molde não deixar um colega ler o nome do outro, a coluna sai nula e isso vai para a PR.

**Pronto quando**
- [ ] Leitor vê o quadro e não vê pagamento nos prazos.
- [ ] Usuário de outra empresa não vê nada.
- [ ] `vw_processo_publico` não tem coluna de preço ou custo.
- [ ] Processo cancelado e concluído aparecem em `vw_kanban_processo` com o seu `status`, e somem com o filtro do quadro.
- [ ] Carga que chegou com pendência mostra a etapa de origem em `pendencias_herdadas`.
- [ ] Pagamento em `aguardando_segunda_aprovacao` aparece para outro diretor e não para quem liberou.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, entre como leitor e como financeiro e compare `select tipo_prazo, count(*) from vw_processo_prazos group by 1`.

**Não fazer**
- Não ponha regra de negócio nova na visão.

### E195 — Criar as visões de operação e de financeiro
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E071, E166, E167, E171, E177, E178, E182, E185
- **Contrato:** `vw_pedido_saldo`, `vw_embarque_rastreio`, `vw_conteiner_free_time`, `vw_documento_pendente`, `vw_pagamento_agenda`, `vw_fluxo_caixa_previsto`, `vw_custo_previsto_realizado`, `vw_radar_uso`, `vw_exposicao_cambial_atual`, `vw_fornecedor_credito` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_visoes_de_operacao_e_financeiro.sql`, `supabase/rollbacks/<carimbo>_revert_visoes_de_operacao_e_financeiro.sql`, `supabase/tests/visoes_de_operacao_e_financeiro.test.sql`

**O que fazer**
1. Crie as visões de operação: `vw_pedido_saldo`, `vw_embarque_rastreio`, `vw_conteiner_free_time` e `vw_documento_pendente`.
2. Crie as financeiras: `vw_pagamento_agenda`, `vw_fluxo_caixa_previsto`, `vw_custo_previsto_realizado`, `vw_radar_uso`, `vw_exposicao_cambial_atual` e `vw_fornecedor_credito`.
3. Em `vw_pagamento_agenda`, devolva `travas text[]` com os mesmos códigos de `liberar_pagamento`.
4. Em `vw_fluxo_caixa_previsto`, devolva semana, categoria, moeda, valor na moeda e valor em reais.
5. Em `vw_radar_uso`, use `radar_saldo`, para não repetir a conta.

**Detalhes que não podem faltar**
- A trava de conta vem de `fornecedor_exterior.tem_conta_verificada`.
- Faixas do free time: folga acima de 7 dias; atenção de 7 a 4; vencendo de 3 a 0; vencido abaixo de zero.
- Valor em reais usa a última cotação, com a data dela.
- Pagamento cancelado e processo cancelado ficam fora do fluxo.
- Colunas, com estes nomes:

| Visão | Colunas |
| --- | --- |
| `vw_pedido_saldo` | uma linha por pedido: `pedido_id`, `tenant_id`, `codigo`, `fornecedor_id`, `fornecedor_nome`, `data_pedido`, `status`, `situacao_producao`, `pct_producao`, `proxima_data`, `quantidade`, `alocada`, `embarcada`, `recebida`, `saldo`, `itens jsonb` (as mesmas quantidades por item) |
| `vw_embarque_rastreio` | `embarque_id`, `tenant_id`, `processo_id`, `processo_codigo`, `sequencia`, `modal`, `conhecimento`, `armador`, `navio`, `viagem`, `origem_id`, `origem`, `transbordo_id`, `destino_id`, `destino`, `etd`, `atd`, `eta`, `eta_original`, `desvio_dias`, `ata`, `status`, `rastreio_ativo`, `rastreio_situacao`, `ultimo_evento`, `ultimo_evento_em`, `ultima_latitude`, `ultima_longitude`, `conteineres text[]` |
| `vw_conteiner_free_time` | `conteiner_id`, `tenant_id`, `numero`, `tipo`, `embarque_id`, `processo_id`, `processo_codigo`, `armador`, `local`, `data_descarga`, `free_time_fim`, `dias_restantes`, `faixa` (`folga`, `atencao`, `vencendo`, `vencido`), `tarifa_dia`, `moeda`, `valor_acumulado` |
| `vw_documento_pendente` | `processo_id`, `processo_codigo`, `tenant_id`, `documento_tipo_id`, `documento_codigo`, `documento_nome`, `processo_documento_id`, `situacao`, `etapa_exigida_codigo`, `emissor`, `prazo`, `responsavel_id` |
| `vw_pagamento_agenda` | `pagamento_id`, `tenant_id`, `codigo`, `tipo`, `processo_id`, `processo_codigo`, `pedido_id`, `embarque_id`, `favorecido`, `fornecedor_id`, `status`, `vencimento_previsto`, `dias_restantes`, `valor`, `moeda`, `valor_brl`, `taxa_do_dia`, `taxa_em`, `liberado_por`, `segundo_aprovador_id`, `travas text[]` |
| `vw_fluxo_caixa_previsto` | `tenant_id`, `empresa_id`, `processo_id`, `semana` (segunda-feira), `data`, `categoria` (`pagamento_exterior`, `numerario`, `tributo`, `frete`, `despesa`), `moeda`, `valor`, `valor_brl` |
| `vw_custo_previsto_realizado` | `processo_id`, `tenant_id`, `categoria_id`, `categoria_codigo`, `categoria_nome`, `grupo`, `previsto_brl`, `realizado_brl`, `variacao_brl`, `variacao_pct`, `nivel` (`categoria`, `grupo` ou `total`) |
| `vw_radar_uso` | `empresa_id`, `tenant_id`, `modalidade`, `limite_usd`, `usado_usd`, `comprometido_usd`, `saldo_usd`, `proxima_saida_em`, `proxima_saida_usd` |
| `vw_exposicao_cambial_atual` | `tenant_id`, `empresa_id`, `moeda`, `valor_em_aberto`, `valor_protegido`, `taxa_media_orcada`, `taxa_do_dia`, `taxa_em`, `variacao_brl` |
| `vw_fornecedor_credito` | `reclamacao_id`, `tenant_id`, `fornecedor_id`, `codigo`, `acordo_tipo`, `valor_acordado`, `moeda`, `aberta_em` |

- `vw_fluxo_caixa_previsto` não soma duas vezes: tributo e despesa prevista que já estão em um numerário do processo entram pelo numerário.
- `vw_radar_uso` traz uma linha por matriz. Usado e próxima saída vêm de `radar_saldo(empresa, hoje)`. O comprometido aqui é o de todos os processos em andamento, inclusive com registro previsto para depois de hoje, e por isso pode ser maior que o da função; saldo = limite − usado − comprometido.
- `travas` usa `tem_conta_verificada`, `condicao_cumprida`, o critério de inspeção da E171 e `aguardando_segunda_aprovacao` (`FALTA_SEGUNDA_APROVACAO`). A agenda não lê a tabela de contas: `TITULAR_DIVERGENTE` só aparece em `liberar_pagamento`.
- Documento exigido usa o mesmo critério da E171: ponha-o em uma função interna comum às duas.

**Pronto quando**
- [ ] Assistente não recebe linha das visões financeiras.
- [ ] As travas da agenda são as de `liberar_pagamento` para o mesmo pagamento, fora `TITULAR_DIVERGENTE`.
- [ ] Contêiner devolvido não aparece no free time.
- [ ] Crédito de reclamação cumprido some da visão.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, compare `vw_radar_uso.usado_usd` com o `usado_usd` de `radar_saldo` para a mesma empresa e confira que um processo com registro previsto para daqui a 30 dias entra em `comprometido_usd` da visão.

**Não fazer**
- Não grave nada a partir de visão.

### E196 — Criar as visões de inteligência, fornecedores e indicadores
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E092, E093, E094, E101, E104, E166, E167, E177, E184, E188, E190
- **Contrato:** `vw_importador_resumo`, `vw_importador_fornecedores`, `vw_matriz_importador_fornecedor`, `vw_fornecedor_resumo`, `vw_fornecedor_placar`, `vw_cotacao_comparativo`, `vw_preco_ncm_comparado`, `vw_fonte_saude`, `vw_lead_time_etapa`, `vw_economia_importacao`, `vw_ncm_atributos` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_visoes_de_inteligencia.sql`, `supabase/rollbacks/<carimbo>_revert_visoes_de_inteligencia.sql`, `supabase/tests/visoes_de_inteligencia.test.sql`

**O que fazer**
1. Crie as visões de importador: `vw_importador_resumo`, `vw_importador_fornecedores` e `vw_matriz_importador_fornecedor`.
2. Crie as de fornecedor e compra: `vw_fornecedor_resumo`, `vw_fornecedor_placar` e `vw_cotacao_comparativo`.
3. Crie `vw_preco_ncm_comparado`, `vw_lead_time_etapa` e `vw_economia_importacao`.
4. Crie `vw_fonte_saude` com `security_invoker = false`, filtro `auth.uid() is not null` e as colunas `id`, `codigo`, `nome`, `ativa`, situação e contagens; custo e teto só com `comex_pode_configurar()`.
5. Crie `vw_ncm_atributos` do mesmo jeito, só com o dado público do último item de `fonte-siscomex-atributos`.

**Detalhes que não podem faltar**
- Estas duas são as únicas visões com dono; escreva o motivo em comentário.
- `vw_fonte_saude` nunca devolve `configuracao`, `variavel_segredo` nem conteúdo bruto.
- Contagens por fonte ficam lado a lado, nunca somadas.
- A mediana usa `percentile_cont(0.5)`; menos de três casos sai marcado como amostra pequena.
- Colunas, com estes nomes:

| Visão | Colunas |
| --- | --- |
| `vw_importador_resumo` | `id`, `tenant_id`, `codigo`, `nome_comercial`, `razao_social_principal`, `papel`, `monitorado`, `prioridade`, `cnpjs`, `fornecedores`, `embarques_12m`, `valor_12m_usd`, `ultimo_dado`, `fontes text[]`, `achados_novos` |
| `vw_importador_fornecedores` | todas as de `relacao_comercial`, mais `fornecedor_nome`, `pais`, `cidade`, `classe`, `classe_pontuacao`, `status_fornecedor`, `ja_e_nosso`; só pares com `qtd_embarques` maior que zero |
| `vw_matriz_importador_fornecedor` | `importador_id`, `importador_nome`, `fornecedor_id`, `fornecedor_nome`, `classe`, `qtd_embarques`, `ultimo_embarque`, `importadores_atendidos` |
| `vw_fornecedor_resumo` | `id`, `tenant_id`, `codigo`, `nome_en`, `nome_local`, `pais`, `provincia`, `cidade`, `classe`, `classe_pontuacao`, `tipo_declarado`, `status`, `origem`, `categorias`, `contatos`, `perfis jsonb`, `importadores`, `cotacoes`, `pedidos`, `processos`, `nota_geral`, `tem_conta_verificada`, `sancao_resultado` |
| `vw_fornecedor_placar` | `fornecedor_id`, `tenant_id`, `pontualidade_pct`, `atraso_medio_dias`, `confirmacao_media_dias`, `reprovacao_pct`, `reclamacoes`, `resposta_media_h`, `nota_media`, `volume_usd`, `pedidos_no_calculo`, `inspecoes_no_calculo` |
| `vw_cotacao_comparativo` | `rfq_id`, `rfq_item_id`, `item_descricao`, `cotacao_id`, `fornecedor_id`, `fornecedor_nome`, `classe`, `auditada`, `status`, `recebida_em`, `valida_ate`, `moeda`, `incoterm`, `faixas jsonb` (`cotacao_fornecedor_item_id`, `quantidade`, `preco_unitario`, `custo_nacionalizado_unit_brl`), `moq`, `prazo_producao_dias`, `unidades_por_caixa`, `desvio_especificacao_md`, `pontuacao` |
| `vw_preco_ncm_comparado` | `ncm_codigo`, `pais_origem_id`, `pais`, `ano_mes`, `preco_kg_oficial_usd`, `peso_oficial_kg`, `preco_kg_embarques_usd`, `embarques`, `diferenca_pct` |
| `vw_fonte_saude` | `id`, `codigo`, `nome`, `categoria`, `paga`, `ativa`, `ultima_execucao_em`, `ultima_situacao`, `erros_24h`, `itens_na_fila`, `itens_com_erro`, `consumo_mes_usd`, `teto_mes_usd` |
| `vw_lead_time_etapa` | `etapa_id`, `etapa_codigo`, `etapa_nome`, `ordem`, `mes`, `modal`, `fornecedor_id`, `casos`, `media_dias`, `mediana_dias`, `maximo_dias`, `amostra_pequena` |
| `vw_economia_importacao` | `processo_id`, `processo_codigo`, `fechado_em`, `produto_id`, `produto_nome`, `quantidade`, `custo_unitario_brl`, `custo_unitario_liquido_brl`, `preco_nacional_brl`, `economia_unitaria_brl`, `economia_total_brl`, `economia_pct` |
| `vw_ncm_atributos` | `ncm_codigo`, `atributo_codigo`, `nome`, `obrigatorio`, `orgao`, `forma_preenchimento`, `valores jsonb`, `atualizado_em` |

- Fórmulas do placar: as de `pesquisa/04_plataformas_globais.md`, seção C, itens 3, 4, 5 e 8. Carga pronta real é o marco `producao_concluida`; confirmação, o marco `pedido_confirmado` contra `data_pedido`.
- `vw_economia_importacao` lê `fechamento_processo` e `custo_rateio`: quem não vê financeiro recebe zero linha.
- `vw_ncm_atributos` lê o `payload` dos itens gravados pela E237 (`tipo_item` `atributo_ncm` e `atributo_pu`). O conector vem depois: a visão nasce vazia, e a E237 confere os nomes dentro do `payload` e a ajusta por `CREATE OR REPLACE`, se preciso.

**Pronto quando**
- [ ] Todos os papéis leem o nome da fonte.
- [ ] Comprador recebe nulo no custo da fonte.
- [ ] A auditoria da E197 acha exatamente duas visões com dono.
- [ ] A matriz só traz fornecedor com dois ou mais importadores.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, consulte `select relname, reloptions from pg_class where relkind='v'` e confira que só duas não têm `security_invoker=true`.

**Não fazer**
- Não crie visão materializada nesta versão.

## Anotações de quem escreveu a fase

Só o que segue em aberto; o executor relata na PR.

- E168 e E190: as tabelas de apoio `codigo_sequencia` e `amostragem_aql` não estão nos arquivos `dados_*.md` nem no grupo G13 de `permissoes.md`. A auditoria da E197 as conhece pelo nome.
- E189 e E190: pesos das evidências, faixas da classe e notas do comparador são valores de partida, a rever com o uso.
