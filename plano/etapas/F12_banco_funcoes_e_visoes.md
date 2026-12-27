# F12 — Banco: chaves tardias, funções, gatilhos e visões (E167–E196)

Nesta fase as regras de negócio viram função do banco. Antes dela precisam existir todas as tabelas (F01 a F11). No fim, qualquer tela ou função de borda consegue conduzir um processo inteiro chamando só funções, e as visões entregam o que as telas leem. Confira a fase com `npm run teste:banco`.

Contrato desta fase: `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/regras_complementares.md`, `plano/contrato/codigos_de_erro.md`, `plano/contrato/permissoes.md`, `plano/contrato/fks_tardias.md`.

Regras de todas as funções da fase:
- Assinatura igual à do contrato. Função que grava é `SECURITY DEFINER` com `SET search_path = public, pg_temp`; `REVOKE ALL FROM public, anon` e `GRANT EXECUTE` a `authenticated` (rotina e função interna, só a `service_role`).
- Primeira linha: conferir o papel com as funções da E025 e a empresa com `tenant_in_my_group`. Sem papel, erro `CX000`.
- Erro com `RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = <mensagem>, DETAIL = <código CX>`; os códigos estão em `codigos_de_erro.md`.
- Quem grava registra a atividade com `registrar_atividade`. Evento sai por `eventos_publicar`, na mesma transação; sem destino ativo, nada quebra.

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

**Pronto quando**
- [ ] Total de restrições criadas igual ao total de `fks_tardias.md`.
- [ ] Todas com `convalidated = true`.
- [ ] Toda coluna de origem tem índice.
- [ ] Rodar a migração duas vezes não dá erro.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, insira uma linha com id inexistente em cada uma de três tabelas da lista e espere o erro `23503`. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não mude coluna de tabela: se faltar coluna, a correção é na etapa da tabela.

### E168 — Criar gerar_codigo e os gatilhos de código automático nas tabelas com coluna codigo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E060, E109, E111, E163, E167
- **Contrato:** `gerar_codigo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_gerar_codigo.sql`, `supabase/rollbacks/<carimbo>_revert_gerar_codigo.sql`, `supabase/tests/gerar_codigo.test.sql`

**O que fazer**
1. Crie a tabela de apoio `codigo_sequencia (tenant_id, prefixo, ano, ultimo)` com chave única nas três primeiras colunas, sem política (infraestrutura).
2. Crie `gerar_codigo(prefixo text)`: `INSERT ... ON CONFLICT DO UPDATE SET ultimo = ultimo + 1 RETURNING ultimo`, na empresa da sessão ou da linha.
3. Monte o texto: `PREFIXO-AAAA-0001` para documento e processo; `PREFIXO-000123`, sem ano, para `FOR`, `PRD` e `RSC`.
4. Procure nos arquivos `plano/contrato/dados_*.md` toda tabela com coluna `codigo` e comentário de formato e crie nela o gatilho `trg_<tabela>_codigo` (`BEFORE INSERT`), que preenche só quando `codigo` vier nulo.

**Detalhes que não podem faltar**
- O ano é o de Brasília, não o do instante em UTC.
- A linha da sequência fica travada até o fim da transação: não há código repetido; transação desfeita também desfaz o número.
- Tabela de catálogo com `codigo` semântico (`kanban_etapa`, `marco_tipo`, `regra_alerta`, `custo_categoria`) não recebe gatilho.
- Erros: `CX001` em `gerar_codigo` ("Prefixo de código desconhecido.").

**Pronto quando**
- [ ] Duas inserções seguidas geram números consecutivos.
- [ ] Fornecedor sai `FOR-000001`; processo, `IMP-AAAA-0001`.
- [ ] Empresas diferentes têm numeração própria.
- [ ] Código informado à mão é respeitado.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, abra duas sessões, insira em paralelo e confira que os códigos não se repetem. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não reaproveite número de registro cancelado.

### E169 — Criar registrar_atividade e os gatilhos de atividade nas tabelas principais
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E036, E071, E081, E088, E112, E117, E121, E123, E127, E138, E147, E167
- **Contrato:** `registrar_atividade` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_atividade.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_atividade.sql`, `supabase/tests/registrar_atividade.test.sql`

**O que fazer**
1. Crie `registrar_atividade(entidade_tipo, entidade_id, tipo, titulo, detalhe)`, que insere em `atividade` com o usuário da sessão.
2. Leia `detalhe->>'origem'` e `detalhe->>'ator_externo'`; sem origem, use `tela` quando há usuário e `rotina` quando não há.
3. Crie a função de gatilho `registrar_atividade_auto()`, que grava `criado`, `alterado` (com a lista das colunas mudadas) e `cancelado`.
4. Ligue o gatilho em `processo_importacao`, `pedido_exterior`, `embarque`, `processo_documento`, `pagamento_exterior`, `declaracao_importacao`, `ocorrencia`, `fornecedor_exterior`, `rfq` e `inspecao`.

**Detalhes que não podem faltar**
- Nunca grave conta bancária, token nem valor de pagamento no texto da atividade: `atividade` é lida por todos da empresa.
- Mudança só de coluna calculada (`saude`, `pendencias_abertas`, `alertas_abertos`, `updated_at`) não gera atividade.
- `tipo` e `origem` seguem os domínios `tipo_atividade` e `origem_atividade`.
- Erros: `CX002` em `registrar_atividade` ("Tipo de entidade não reconhecido.").

**Pronto quando**
- [ ] Criar, alterar e cancelar um processo geram três linhas.
- [ ] Alterar só `saude` não gera linha.
- [ ] `authenticated` não consegue inserir direto em `atividade`.
- [ ] Linha criada por rotina aparece com origem `rotina`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, altere o título de um processo e consulte `select tipo, titulo from atividade order by created_at desc limit 1`. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não substitua a trilha de `audit_logs`, que é da E026 e da E205.

### E170 — Criar instanciar_checklist_etapa e marcar_checklist_item
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E110, E112, E115, E167, E169
- **Contrato:** `instanciar_checklist_etapa`, `marcar_checklist_item`, `adicionar_item_checklist`, `atribuir_item_checklist`, `licao_virar_item` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_instanciar_checklist_etapa.sql`, `supabase/rollbacks/<carimbo>_revert_instanciar_checklist_etapa.sql`, `supabase/tests/instanciar_checklist_etapa.test.sql`

**O que fazer**
1. Crie a função interna `avaliar_condicao_item(processo_id, condicao)`, com um caso por valor do domínio `condicao_item_checklist`, exatamente como o domínio descreve.
2. Crie `instanciar_checklist_etapa`: percorra `kanban_etapa_item_modelo` ativo da etapa e insira em `processo_checklist_item` o item em que valem juntos `aplica_modais`, `aplica_modalidades` e `condicao`.
3. Insira com `ON CONFLICT DO NOTHING` sobre `(processo_id, etapa_id, modelo_item_id)`; item pendente cuja condição deixou de valer vira `nao_se_aplica`; o que voltou a valer volta a `pendente`.
4. Crie `marcar_checklist_item`, `atribuir_item_checklist`, `adicionar_item_checklist` e `licao_virar_item`, conforme os blocos do contrato.
5. Depois de cada gravação, atualize `processo_importacao.pendencias_abertas` com os obrigatórios pendentes da etapa atual e das anteriores.

**Detalhes que não podem faltar**
- Vetor vazio em `aplica_modais` ou `aplica_modalidades` quer dizer todos.
- Dispensar item obrigatório exige motivo e papel comprador, coordenador ou administrador.
- Item `documento` só fica feito com documento aprovado; item `pagamento`, com pagamento enviado; item `automatico` não é marcado à mão.
- Item já `feito` nunca é reaberto pela instanciação.
- Avulso recebe `modelo_item_id` nulo e pode repetir título.
- Erros: `CX010` em `marcar_checklist_item` ("Item obrigatório só pode ser dispensado com motivo."); `CX011` em `marcar_checklist_item` ("Falta a evidência deste item: documento aprovado ou pagamento enviado.").

**Pronto quando**
- [ ] Processo aéreo não recebe item de contêiner.
- [ ] Recompra recebe o item de recompra e não os de primeira compra.
- [ ] Chamar duas vezes não duplica.
- [ ] Dispensa de obrigatório sem motivo é recusada.
- [ ] `pendencias_abertas` confere com a contagem.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie três processos (marítimo com sinal, aéreo sem sinal, recompra) e compare as listas com a seção 2 do manual. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não mova o processo de etapa aqui (E172).

### E171 — Criar validar_saida_etapa
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E127, E137, E167, E169
- **Contrato:** `validar_saida_etapa` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_validar_saida_etapa.sql`, `supabase/rollbacks/<carimbo>_revert_validar_saida_etapa.sql`, `supabase/tests/validar_saida_etapa.test.sql`

**O que fazer**
1. Crie `validar_saida_etapa(processo_id)`, somente leitura.
2. Junte as pendências: itens obrigatórios `pendente` ou `bloqueado` da etapa atual e das de ordem menor; documentos exigidos não aprovados; pagamentos condicionados da etapa; inspeção reprovada sem decisão; `licenca` com `bloqueia_embarque` não deferida quando a etapa é `embarque`.
3. Monte a saída no formato de `regras_complementares.md`: `{ pode_sair, pendencias: [...] }`.
4. Preencha `o_que_fazer` com a ajuda do item ou com um texto fixo por tipo de trava.

**Detalhes que não podem faltar**
- Pendência herdada traz a `etapa_codigo` onde nasceu.
- Não repita a mesma falta em duas linhas: item do tipo documento e o próprio documento viram uma só.
- Financeiro restrito: para leitor e assistente, a trava de pagamento sai sem valor.
- Erros: `CX012` em `validar_saida_etapa` ("Processo não encontrado.").

**Pronto quando**
- [ ] Processo sem pendência devolve `pode_sair = true` e lista vazia.
- [ ] Cada tipo de trava tem um teste que a produz.
- [ ] Pendência de etapa anterior aparece com a etapa de origem.
- [ ] A função não grava nada.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, deixe um item obrigatório pendente e confira que ele aparece uma vez, com responsável e o que fazer. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não decida aqui se pode forçar: é da E172.

### E172 — Criar mover_processo_etapa e avancar_processo_por_evento
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E114, E167, E169, E170, E171
- **Contrato:** `mover_processo_etapa`, `avancar_processo_por_evento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_mover_processo_etapa.sql`, `supabase/rollbacks/<carimbo>_revert_mover_processo_etapa.sql`, `supabase/tests/mover_processo_etapa.test.sql`

**O que fazer**
1. Crie `mover_processo_etapa(processo_id, de_etapa_id, para_etapa_id, forcar, justificativa)`.
2. Trave a linha do processo (`FOR UPDATE`) e recuse se a etapa atual não for `de_etapa_id`, se o status não for `ativo` ou `rascunho`, ou se o destino for terminal.
3. Classifique o movimento: avanço para a próxima etapa que se aplica ao modal; pulo; ou retrocesso.
4. No avanço, chame `validar_saida_etapa`; com pendência, só siga com `forcar`, `comex_pode_forcar_etapa()` e justificativa. No pulo, exija o mesmo e instancie a lista das etapas puladas. No retrocesso, exija justificativa.
5. Ligue `set_config('comex.mover_etapa','on',true)`, atualize `etapa_id` e `etapa_desde` e insira em `processo_etapa_historico` com a permanência, descontada a pausa.
6. Grave o marco de saída, chame `instanciar_checklist_etapa` e `calcular_saude_processo` e publique `importacao.etapa_alterada`.
7. Crie `avancar_processo_por_evento(processo_id, marco_codigo)`: ache a etapa que vem depois da que tem o marco como saída; se estiver adiante, mova com origem `rastreio` e `forcado` quando houver pendência; limite o destino a `despacho`; com seguro, inspeção, licença ou saldo pendente, abra o alerta `EMBARCOU_COM_PENDENCIA`.

**Detalhes que não podem faltar**
- Quem move: comprador, coordenador e administrador. Quem força: coordenador, diretor e administrador.
- Rascunho que avança vira `ativo` e publica `importacao.aberta`.
- Retrocesso não apaga marco nem item feito.
- Evento físico nunca move para trás e não mexe em processo pausado ou cancelado: grava só o marco.
- A chave do evento leva a sequência da mudança.
- Erros: `CX020` em `mover_processo_etapa` ("Há itens obrigatórios pendentes nesta etapa."); `CX021` em `mover_processo_etapa` ("Este cartão já foi movido por outra pessoa. Atualize o quadro."); `CX022` em `mover_processo_etapa` ("Só coordenador, diretor ou administrador pode forçar a etapa."); `CX023` em `mover_processo_etapa` ("Escreva a justificativa."); `CX024` em `mover_processo_etapa` ("Processo pausado, concluído ou cancelado não muda de etapa."); `CX025` em `mover_processo_etapa` ("O encerramento é feito pelo fechamento do processo.").

**Pronto quando**
- [ ] Origem desatualizada é recusada com `CX021`.
- [ ] Pular sem forçar é recusado.
- [ ] Forçar grava justificativa e quem forçou.
- [ ] Carga que chega com original pendente move o cartão e mantém a pendência.
- [ ] Alterar `etapa_id` por `UPDATE` direto é recusado.
- [ ] O histórico tem uma linha por mudança.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, rode os casos: avanço limpo, com pendência, forçado por papel sem direito, pulo, retrocesso, origem trocada, pausado e evento de chegada. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não feche o processo aqui: a etapa final é de `fechar_processo` (E184).

### E173 — Criar registrar_marco e recalcular_previsoes_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E049, E063, E116, E127, E145, E167, E169, E172
- **Contrato:** `registrar_marco`, `recalcular_previsoes_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_marco.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_marco.sql`, `supabase/tests/registrar_marco.test.sql`

**O que fazer**
1. Crie `registrar_marco(processo_id, marco_codigo, data, origem)`, com `INSERT ... ON CONFLICT` em `processo_marco`.
2. Origem `manual`, `sistema` ou `parceiro` grava `realizado_em`; origem `rastreio` grava `realizado_rastreio_em` e só preenche `realizado_em` se estiver vazio ou se veio do próprio rastreio.
3. Atualize as datas-resumo do processo (`etd`, `data_chegada`, `data_desembaraco`, `data_entrega`), convertendo instante em dia pelo fuso do local.
4. Se o marco é físico, chame `avancar_processo_por_evento`.
5. Crie `recalcular_previsoes_processo`: a partir do último marco realizado, some as durações da rota, do pedido e dos prazos das etapas e atualize `previsto_atual` dos marcos seguintes.
6. Na mesma função, copie `embarque.eta` para o processo, mova a data do `radar_movimento` previsto, recalcule vencimentos ligados a marco e reavalie os alertas de prazo.

**Detalhes que não podem faltar**
- `previsto_original` é gravado uma vez e nunca muda.
- Marco realizado não é recalculado.
- Dias de fábrica parada (`feriado` tipo `parada_fabrica`) não contam como produção.
- Previsão nunca vira realizado.
- Erros: `CX030` em `registrar_marco` ("Marco desconhecido."); `CX031` em `registrar_marco` ("A data do marco não pode estar no futuro.").

**Pronto quando**
- [ ] Data digitada não muda quando chega o rastreio.
- [ ] Atrasar a chegada em 5 dias empurra os marcos seguintes em 5.
- [ ] O movimento previsto do Radar muda de data junto.
- [ ] Descarga às 22h em Santos grava o dia local.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, digite a data de atracação, envie um evento com outra data e confira que as duas ficam guardadas. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não escolha aqui entre eventos de fontes diferentes: é da E178.

### E174 — Criar calcular_saude_processo, rotina_fechar_dia, pausar_processo e retomar_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E167, E169
- **Contrato:** `calcular_saude_processo`, `rotina_fechar_dia`, `pausar_processo`, `retomar_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_calcular_saude_processo.sql`, `supabase/rollbacks/<carimbo>_revert_calcular_saude_processo.sql`, `supabase/tests/calcular_saude_processo.test.sql`

**O que fazer**
1. Crie `calcular_saude_processo` seguindo a regra do contrato, na ordem: cinza se pausado; vermelho; amarelo; verde.
2. Calcule a permanência como dias desde `etapa_desde` menos os dias de pausa; na etapa com `sla_origem = 'marco_saida'`, compare hoje com a previsão do marco de saída.
3. Grave `saude` e `saude_motivos` com `set_config('comex.calcular_saude','on',true)`; cada motivo é um texto pronto para a tela.
4. Crie `pausar_processo` e `retomar_processo`, com motivo, `pausado_em` e soma em `dias_pausado`.
5. Crie `rotina_fechar_dia`: para cada processo ativo ou pausado, recalcule free time, pendências, alertas abertos e saúde, em lotes de 100, e grave o batimento.

**Detalhes que não podem faltar**
- Alerta aberto é `aberto`, `reconhecido` ou `em_tratamento`, e não adiado para depois de hoje.
- Pausar não para free time, exigência nem vencimento de pagamento.
- Erro em um processo não derruba a rotina: registre e siga.
- Erros: `CX032` em `pausar_processo` ("Informe o motivo da pausa."); `CX033` em `retomar_processo` ("Este processo não está pausado.").

**Pronto quando**
- [ ] Existe um teste para cada motivo de vermelho e de amarelo.
- [ ] Processo pausado por 10 dias não conta esses 10 na etapa.
- [ ] Retomar recalcula as previsões.
- [ ] A rotina grava batimento e a contagem de processos.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie um processo com free time vencido e confira `saude = 'vermelho'` com o motivo escrito. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não crie alertas aqui (E191).

### E175 — Criar criar_processo, duplicar_processo e cancelar_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E145, E147, E167, E169
- **Contrato:** `criar_processo`, `duplicar_processo`, `cancelar_processo`, `seguir_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_criar_processo.sql`, `supabase/rollbacks/<carimbo>_revert_criar_processo.sql`, `supabase/tests/criar_processo.test.sql`

**O que fazer**
1. Crie `criar_processo(dados jsonb)`: valide os campos obrigatórios, insira o processo e os itens e ligue ao pedido quando houver.
2. Defina `tipo_compra` (recompra se o fornecedor está homologado e há processo concluído dele com o mesmo produto) e `consome_radar` (falso só sem cobertura cambial).
3. Sem `etapa_inicial_codigo`, comece em `planejamento`, com status `rascunho`. Com ela, exija justificativa, copie do pedido os marcos já feitos e comece `ativo`.
4. Crie os marcos previstos, instancie a lista da etapa e chame `verificar_conformidade_processo` e `sugerir_riscos_processo`.
5. Insira o movimento previsto em `radar_movimento`, com o valor aduaneiro estimado em dólar.
6. Crie `duplicar_processo`, que reaproveita `criar_processo` com partes, rota e itens do original.
7. Crie `cancelar_processo` com as recusas e devoluções do contrato, e `seguir_processo`.

**Detalhes que não podem faltar**
- Na conta e ordem e na encomenda, a trading e o contrato vigente são obrigatórios.
- Estourar o limite do Radar não impede criar: devolve aviso; a trava é o item obrigatório da etapa.
- Cancelar com pagamento já enviado exige o tratamento registrado (reembolso, crédito ou perda).
- Cancelar publica `importacao.cancelada` e, para cada pagamento que estava liberado, `pagamento_exterior.suspenso`.
- Erros: `CX040` em `criar_processo` ("Faltam dados obrigatórios para abrir o processo."); `CX041` em `criar_processo` ("Esta modalidade exige trading com contrato vigente."); `CX042` em `cancelar_processo` ("Há pagamento já enviado sem tratamento registrado."); `CX043` em `cancelar_processo` ("Carga embarcada não pode ser cancelada."); `CX044` em `duplicar_processo` ("O fornecedor não está homologado ou a cotação venceu.").

**Pronto quando**
- [ ] Tudo ou nada: erro em um item desfaz o processo.
- [ ] Segundo embarque nasce em `embarque`, com sinal e produção já marcados.
- [ ] Cancelar devolve a quantidade ao pedido e tira o previsto do Radar.
- [ ] Duplicar não copia datas, pagamentos nem documentos.
- [ ] Leitor recebe recusa.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie, duplique e cancele um processo e confira o saldo do pedido e o `radar_movimento` antes e depois. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não gere parcelas de pagamento aqui (E177).

### E176 — Criar criar_processo_de_cotacao e criar_processo_de_simulacao
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E167, E169, E175
- **Contrato:** `criar_processo_de_cotacao`, `criar_processo_de_simulacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_criar_processo_de_cotacao.sql`, `supabase/rollbacks/<carimbo>_revert_criar_processo_de_cotacao.sql`, `supabase/tests/criar_processo_de_cotacao.test.sql`

**O que fazer**
1. Crie `criar_processo_de_cotacao(cotacao_id, dados)`: confira que a cotação está `aprovada` e dentro da validade.
2. Chame `criar_pedido` com itens, preços, embalagem, incoterm e condição de pagamento da cotação.
3. Chame `criar_processo` com os itens do pedido e grave `rfq_id` e a cotação de origem.
4. Crie `criar_processo_de_simulacao(simulacao_id)`: confira que está `aprovada`, chame `criar_processo` com o cenário e depois `importar_custos_simulacao`.
5. Mude a simulação para `virou_processo` e grave `processo_id` nela.

**Detalhes que não podem faltar**
- Produto da cotação sem NCM impede criar: diga qual item falta.
- A mesma simulação não vira dois processos.
- Preço, moeda e quantidade vêm da origem, não do que a tela mandar.
- Erros: `CX045` em `criar_processo_de_cotacao` ("A cotação não está aprovada ou já venceu."); `CX046` em `criar_processo_de_simulacao` ("A simulação não está aprovada ou já virou processo.").

**Pronto quando**
- [ ] Os itens do processo batem com os da cotação.
- [ ] Cotação vencida é recusada.
- [ ] Os custos previstos somam o total da simulação.
- [ ] Chamar duas vezes com a mesma simulação é recusado.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, use uma cotação aprovada com dois itens e compare `processo_item` com `cotacao_fornecedor_item`. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não altere a cotação nem o pedido de cotação: escolher é da E190.

### E177 — Criar alocar_item_pedido, cancelar_pedido, gerar_parcelas_pedido, recalcular_saldo_pedido e os gatilhos de saldo do pedido
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E118, E119, E147, E167, E169
- **Contrato:** `alocar_item_pedido`, `cancelar_pedido`, `gerar_parcelas_pedido`, `recalcular_saldo_pedido`, `criar_pedido` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_alocar_item_pedido.sql`, `supabase/rollbacks/<carimbo>_revert_alocar_item_pedido.sql`, `supabase/tests/alocar_item_pedido.test.sql`

**O que fazer**
1. Crie `criar_pedido(dados)`, que grava pedido e itens juntos.
2. Crie `alocar_item_pedido`: trave a linha de `pedido_item`, calcule saldo mais tolerância e crie, ajuste ou zere o `processo_item`.
3. Crie os gatilhos que mantêm `quantidade_alocada` e o status do pedido (`parcialmente_embarcado`, `embarcado`).
4. Crie `gerar_parcelas_pedido`: sinal e saldo em `pagamento_exterior`, conforme percentual e gatilhos.
5. Crie `recalcular_saldo_pedido(pedido_id, embarque_id)` com a fórmula do contrato e grave `valor_base_invoice`.
6. Crie `cancelar_pedido`, com motivo e as recusas do contrato.

**Detalhes que não podem faltar**
- Quantidade zero em `alocar_item_pedido` devolve tudo ao saldo.
- Item de processo já embarcado não muda de quantidade.
- Parcela já liberada ou enviada não é alterada por `gerar_parcelas_pedido`.
- No último embarque, o saldo fecha o total das invoices menos todo o sinal pago.
- Diferença acima da tolerância abre a divergência e não mexe na parcela.
- Erros: `CX050` em `alocar_item_pedido` ("A quantidade passa do saldo do pedido."); `CX051` em `alocar_item_pedido` ("Este item já embarcou."); `CX052` em `cancelar_pedido` ("O pedido tem pagamento enviado sem tratamento registrado."); `CX053` em `criar_pedido` ("O pedido precisa de fornecedor, moeda, incoterm e ao menos um item.").

**Pronto quando**
- [ ] Sinal de 0% gera só o saldo; de 100%, só o sinal.
- [ ] Duas alocações ao mesmo tempo não passam do saldo.
- [ ] Pedido em dois embarques: sinal mais saldos somam as invoices.
- [ ] Cancelar com pagamento enviado é recusado.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, pedido de US$ 10.000 com 30% de sinal, embarques de US$ 6.000 e US$ 4.000: saldos de US$ 4.200 e US$ 2.800. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não libere pagamento aqui (E182).

### E178 — Criar registrar_evento_rastreio e calcular_free_time
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E127, E128, E129, E130, E167, E169, E173
- **Contrato:** `registrar_evento_rastreio`, `calcular_free_time`, `criar_embarque` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_evento_rastreio.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_evento_rastreio.sql`, `supabase/tests/registrar_evento_rastreio.test.sql`

**O que fazer**
1. Crie `criar_embarque(processo_id, dados)`, que grava embarque e contêineres e valida cada número com `validar_numero_conteiner`.
2. Crie `registrar_evento_rastreio(evento)`, com as chaves de `regras_complementares.md`: insira em `rastreio_evento` com `ON CONFLICT (hash_evento) DO NOTHING` e devolva o id existente se repetido.
3. Escolha o evento que vale para o marco: real, da fonte de menor `prioridade`, o recebido por último. Atualize embarque e contêiner e chame `registrar_marco`.
4. Trate `eta_alterada`: grave `embarque.eta`; se a diferença contra `eta_avisada` passar de `tolerancia_eta_dias`, avise, grave a nova e chame `recalcular_previsoes_processo`.
5. Troca de navio ou viagem dispara `CARGA_ROLADA`, venha da fonte ou da tela.
6. Crie `calcular_free_time(embarque_id)`: data base por contêiner, `free_time_conta_dia_base`, previsão de `sobreestadia` e `armazenagem_periodo_fim`.

**Detalhes que não podem faltar**
- Primeiro evento muda `rastreio_situacao` para `ativo`; `entregue` ou `vazio_devolvido` de todos os contêineres muda para `concluido`.
- Evento atrasado não faz o status do embarque voltar.
- Com o dia base contando, o fim é a data base mais os dias menos um.
- O hash é calculado no banco, pelo gatilho da E129.
- Erros: `CX060` em `criar_embarque` ("Número de contêiner inválido: confira o dígito."); `CX061` em `registrar_evento_rastreio` ("Embarque não encontrado para este evento.").

**Pronto quando**
- [ ] Reenviar o mesmo evento não cria linha.
- [ ] Duas fontes para a mesma descarga: vale a prioritária.
- [ ] Deriva de 1 dia por vez avisa ao somar a tolerância.
- [ ] Descarga em 10/03 com 14 dias contando o dia base termina em 23/03.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, envie a sequência embarcado, eta_alterada (três vezes), atracado e descarregado fora de ordem e confira as datas finais. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não chame fonte externa: quem chama são os conectores (E252 a E264).

### E179 — Criar executar_conferencia_cruzada e confirmar_recebimento
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E033, E122, E167, E169
- **Contrato:** `executar_conferencia_cruzada`, `confirmar_recebimento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_executar_conferencia_cruzada.sql`, `supabase/rollbacks/<carimbo>_revert_executar_conferencia_cruzada.sql`, `supabase/tests/executar_conferencia_cruzada.test.sql`

**O que fazer**
1. Crie `executar_conferencia_cruzada`: leia `dados_extraidos` dos documentos vigentes (proforma, invoice, packing list, BL), o pedido, a declaração e a soma dos pagamentos.
2. Compare campo a campo: importador e CNPJ, itens, quantidades, preços, total, pesos, volumes, NCM, incoterm, portos, contêiner e lacre.
3. Aplique as tolerâncias de `configuracao_sistema` e grave uma linha por campo em `conferencia_cruzada`, mantendo as execuções antigas.
4. Marque o documento como `com_divergencia` e abra o alerta `DIVERGENCIA_DOCUMENTAL` quando houver gravidade alta.
5. Crie `confirmar_recebimento(recebimento_id)`: some o recebido nos itens do processo e do pedido, grave o marco `conferido` e abra ocorrência e reclamação na divergência.

**Detalhes que não podem faltar**
- Documento ausente deixa a coluna nula; não é divergência.
- Nome de empresa é comparado normalizado.
- Valor pago diferente da invoice é sempre gravidade alta.
- A reclamação nasce com prazo de `prazo_reclamacao_dias`.
- Confirmar duas vezes não soma duas vezes.
- Erros: `CX062` em `executar_conferencia_cruzada` ("Não há ao menos dois documentos com dados lidos para comparar."); `CX063` em `confirmar_recebimento` ("Este recebimento já foi confirmado.").

**Pronto quando**
- [ ] Quantidade dentro da tolerância confere; fora, não.
- [ ] Peso do BL diferente do packing list aparece.
- [ ] Recebimento com falta abre reclamação ligada ao fornecedor.
- [ ] Com `recebimento_modo = 'estoki'`, só o tratador do evento confirma.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, monte invoice com 1.000 e packing list com 980 unidades e confira a linha `quantidade` com `confere = false`. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não extraia texto de documento aqui (E272).

### E180 — Criar verificar_conformidade_produto e verificar_conformidade_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E056, E057, E069, E137, E167, E169
- **Contrato:** `verificar_conformidade_produto`, `verificar_conformidade_processo` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_verificar_conformidade_produto.sql`, `supabase/rollbacks/<carimbo>_revert_verificar_conformidade_produto.sql`, `supabase/tests/verificar_conformidade_produto.test.sql`

**O que fazer**
1. Crie `verificar_conformidade_produto(produto_id)`: ache em `ncm_exigencia` a linha vigente de prefixo mais longo para cada órgão e tipo.
2. Acrescente as exigências das marcações do produto (`tem_bateria`, `tem_radiofrequencia`, `contato_alimento`, `uso_infantil`, `marca_terceiro`).
3. Crie ou atualize `produto_conformidade`, sem rebaixar item já concluído.
4. Junte à resposta as alíquotas vigentes e as medidas de `medida_defesa_comercial` do NCM e do país.
5. Crie `verificar_conformidade_processo`: rode para cada item, crie as linhas de `licenca` que faltam e marque `exige_licenca` e `tem_antidumping`.
6. Item com antidumping dispara `ANTIDUMPING_NO_ITEM`.

**Detalhes que não podem faltar**
- Exigência com `condicao` escrita entra como "a avaliar", não como certa.
- Exigência sem conferência recente sai marcada na resposta.
- NCM vazio devolve erro claro, não resultado vazio.
- Mudança de NCM reavalia: licença ainda não pedida que deixou de valer é cancelada com motivo.
- Erros: `CX070` em `verificar_conformidade_produto` ("Informe o NCM do produto antes de verificar.").

**Pronto quando**
- [ ] Produto com bateria recebe a exigência correspondente.
- [ ] Prefixo de 8 dígitos vence o de 4.
- [ ] Rodar duas vezes não duplica licença.
- [ ] Caneca de cerâmica da China sai com antidumping.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, use um NCM com exigência por prefixo e outro com medida em vigor e confira as duas respostas. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não consulte o Portal Único aqui (E249).

### E181 — Criar sugerir_riscos_processo e decidir_inspecao
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E159, E167, E169
- **Contrato:** `sugerir_riscos_processo`, `decidir_inspecao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_sugerir_riscos_processo.sql`, `supabase/rollbacks/<carimbo>_revert_sugerir_riscos_processo.sql`, `supabase/tests/sugerir_riscos_processo.test.sql`

**O que fazer**
1. Crie `sugerir_riscos_processo`: percorra `risco_catalogo` ativo e avalie `aplica_modais`, `aplica_modalidades` e `aplica_quando`.
2. Chaves aceitas em `aplica_quando`: `primeira_compra`, `sem_auditoria`, `tem_bateria`, `tem_transbordo`, `valor_minimo_usd`, `exige_licenca`, `tem_antidumping`, `marca_terceiro`; todas as presentes precisam valer.
3. Insira com `ON CONFLICT DO NOTHING`, com probabilidade e impacto padrão e o motivo escrito.
4. Crie `decidir_inspecao(inspecao_id, decisao, parecer)` com `liberar`, `liberar_com_ressalva` e `barrar`.
5. Grave `libera_embarque`, `decidido_por` e `decidido_em`, atualize o status e reavalie a lista da etapa.

**Detalhes que não podem faltar**
- Risco já tratado por pessoa não é sobrescrito.
- Chave desconhecida em `aplica_quando` não aplica o risco e registra aviso.
- Barrar abre ocorrência `reprovacao_qualidade` e mantém o saldo travado.
- Ressalva depois de reprovação: só coordenador, diretor ou administrador, com parecer.
- Erros: `CX071` em `decidir_inspecao` ("O relatório da inspeção ainda não foi registrado."); `CX072` em `decidir_inspecao` ("Liberar inspeção reprovada exige coordenador, diretor ou administrador, com parecer.").

**Pronto quando**
- [ ] Primeira compra de fornecedor sem auditoria traz os riscos de fornecedor.
- [ ] Chamar de novo não duplica.
- [ ] Comprador não libera inspeção reprovada.
- [ ] Liberar destrava o saldo em `liberar_pagamento`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, reprove uma inspeção, tente liberar como comprador (recusa) e como coordenador (aceita). Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não calcule amostragem aqui (E190).

### E182 — Criar o gatilho registrar_alteracao_dado_bancario e as funções propor_dado_bancario, verificar_dado_bancario, fornecedor_dado_bancario_ler, liberar_pagamento e registrar_envio_pagamento
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E026, E147, E167, E169
- **Contrato:** `registrar_alteracao_dado_bancario`, `fornecedor_dado_bancario_ler`, `liberar_pagamento`, `propor_dado_bancario`, `verificar_dado_bancario`, `registrar_envio_pagamento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_registrar_alteracao_dado_bancario.sql`, `supabase/rollbacks/<carimbo>_revert_registrar_alteracao_dado_bancario.sql`, `supabase/tests/registrar_alteracao_dado_bancario.test.sql`

**O que fazer**
1. Crie `propor_dado_bancario(dados)`: cifre `conta` com `pgp_sym_encrypt` e a chave `DADOS_BANCARIOS_CHAVE` lida do Vault e insira linha nova com `alterado_por`.
2. Crie o gatilho `registrar_alteracao_dado_bancario`: inative a anterior, grave `substitui_id`, marque não verificada, abra `DADO_BANCARIO_ALTERADO`, devolva a `a_liberar` todo pagamento não enviado do favorecido, apague as aprovações e atualize `tem_conta_verificada`.
3. Crie `verificar_dado_bancario`: recuse se quem chama é `created_by` ou `alterado_por`; exija método e anexo; resolva o alerta.
4. Crie `fornecedor_dado_bancario_ler`: confira `comex_ve_dado_bancario()`, decifre e grave a leitura em `audit_logs`.
5. Crie `liberar_pagamento`: junte todas as travas do contrato; sem trava, libere, ou passe a `aguardando_segunda_aprovacao` acima da alçada.
6. Crie `registrar_envio_pagamento`: confira de novo a conta e só então grave `enviado`.
7. Publique `pagamento_exterior.solicitado` na liberação e `pagamento_exterior.suspenso` quando um liberado voltar.

**Detalhes que não podem faltar**
- `UPDATE` direto de `conta`, `swift`, `banco` ou `beneficiario` é recusado: alterar é propor de novo.
- A segunda aprovação é de pessoa diferente, com papel diretor.
- A alçada compara o valor convertido em dólar pela cotação do dia.
- A conta decifrada nunca vai para log, atividade, alerta ou mensagem de erro.
- Titular diferente da razão social exige exceção escrita de diretor.
- Status `liberado` e `enviado` só mudam por função: um gatilho recusa o resto.
- Erros: `CX080` em `verificar_dado_bancario` ("Quem incluiu ou alterou a conta não pode verificá-la."); `CX081` em `verificar_dado_bancario` ("Informe como a conta foi conferida e anexe a evidência."); `CX082` em `fornecedor_dado_bancario_ler` ("Seu papel não permite ver dados bancários."); `CX083` em `liberar_pagamento` ("O pagamento tem travas pendentes."); `CX084` em `registrar_envio_pagamento` ("A conta mudou ou não está verificada. O pagamento voltou para liberação.").

**Pronto quando**
- [ ] Trocar a conta depois da liberação trava o envio.
- [ ] Quem alterou não consegue verificar.
- [ ] Acima da alçada, uma pessoa só não libera.
- [ ] Comprador propõe e recebe recusa ao ler.
- [ ] A leitura aparece em `audit_logs`.
- [ ] Uma consulta direta à coluna devolve só o texto cifrado.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, rode a sequência cadastrar, verificar, liberar, alterar a conta e tentar enviar: o envio é recusado com `CX084`. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não feche câmbio aqui (E183).
- Não ponha a chave em migração nem em teste: use uma chave só do ambiente local.

### E183 — Criar vincular_cambio_pagamento, aprovar_numerario, aprovar_despesa_parceiro e os gatilhos de saldo do contrato de câmbio
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E142, E152, E167, E169
- **Contrato:** `vincular_cambio_pagamento`, `aprovar_numerario`, `aprovar_despesa_parceiro`, `conferir_prestacao_contas`, `registrar_pagamento_numerario` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_vincular_cambio_pagamento.sql`, `supabase/rollbacks/<carimbo>_revert_vincular_cambio_pagamento.sql`, `supabase/tests/vincular_cambio_pagamento.test.sql`

**O que fazer**
1. Crie `vincular_cambio_pagamento`: trave o contrato, confira moeda e saldo, insira o vínculo e passe o pagamento liberado a `cambio_fechado`.
2. Crie os gatilhos que mantêm `saldo_a_vincular`.
3. Lance em `custo_lancamento` a tarifa e a diferença de taxa, proporcionais ao valor vinculado.
4. Crie `aprovar_numerario`, `registrar_pagamento_numerario` e `conferir_prestacao_contas`.
5. Crie `aprovar_despesa_parceiro`: aprove ou glose; aprovada, crie o custo realizado e grave `custo_lancamento_id`.
6. Publique `numerario.aprovado` na aprovação.

**Detalhes que não podem faltar**
- Glosa e recusa exigem motivo.
- Numerário acima da alçada pede também diretor, pessoa diferente.
- A despesa acima da tabela do parceiro mostra a diferença antes da aprovação.
- Contrato com vínculo não é cancelado sem desfazer o vínculo; vínculo de pagamento enviado não se desfaz.
- Erros: `CX085` em `vincular_cambio_pagamento` ("O valor passa do saldo do contrato de câmbio."); `CX086` em `vincular_cambio_pagamento` ("A moeda do contrato é diferente da moeda do pagamento."); `CX087` em `aprovar_numerario` ("Este numerário já foi decidido."); `CX088` em `aprovar_despesa_parceiro` ("A glosa exige motivo.").

**Pronto quando**
- [ ] Vincular acima do saldo é recusado.
- [ ] Moeda diferente é recusada.
- [ ] Aprovar a mesma despesa duas vezes não duplica o custo.
- [ ] Prestação aprovada encerra o numerário com o saldo.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, contrato de US$ 10.000 com dois pagamentos de US$ 6.000: o segundo vínculo é recusado. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não escreva no Finance: o caminho é a E290.

### E184 — Criar ratear_custos_processo e fechar_processo
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E070, E114, E119, E153, E154, E167, E169
- **Contrato:** `ratear_custos_processo`, `fechar_processo`, `importar_custos_simulacao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_ratear_custos_processo.sql`, `supabase/rollbacks/<carimbo>_revert_ratear_custos_processo.sql`, `supabase/tests/ratear_custos_processo.test.sql`

**O que fazer**
1. Crie `ratear_custos_processo(processo_id, tipo)`: apague e refaça o rateio do tipo pedido em `custo_rateio`.
2. Use a base do lançamento; na falta de medida em algum item, siga a ordem de reserva: indicada, valor, quantidade.
3. Arredonde a centavos e ponha o resíduo no item de maior valor.
4. Grave o custo por unidade em `processo_item`.
5. Crie `importar_custos_simulacao`.
6. Crie `fechar_processo`: confira etapa `encerramento`, lista completa, custos realizados e prestação de contas; rateie; grave `fechamento_processo`, `produto_preco_historico` e o marco `encerrado`; mude o status para `concluido`; publique `importacao.encerrada`.

**Detalhes que não podem faltar**
- `custo_rateio` é a exceção de `DELETE` interno: é resultado, refeito a cada rateio.
- Tributo recuperável entra no custo e sai no custo líquido.
- Processo fechado não aceita lançamento novo; reabrir não existe nesta versão: diferença posterior entra como ocorrência.
- O tempo por etapa vem de `processo_etapa_historico`, sem as pausas.
- Erros: `CX090` em `ratear_custos_processo` ("O processo não tem itens para ratear."); `CX091` em `fechar_processo` ("Ainda há pendências para fechar o processo."); `CX092` em `fechar_processo` ("Este processo já foi fechado.").

**Pronto quando**
- [ ] A soma do rateio é igual ao lançamento em todos os casos.
- [ ] R$ 10,00 entre pesos 33,33, 33,33 e 33,34 dá 3,33, 3,33 e 3,34.
- [ ] Fechar com pendência devolve a lista do que falta.
- [ ] O preço por unidade aparece no histórico do produto.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, compare o rateio do banco com o do pacote `packages/motor-custo` nos mesmos números quando ele existir (E233). Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não recalcule tributo aqui: os realizados vêm da declaração.

### E185 — Criar gravar_resultado_simulacao, radar_saldo e registrar_declaracao
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E167, E169
- **Contrato:** `gravar_resultado_simulacao`, `radar_saldo`, `registrar_declaracao`, `registrar_nova_vigencia`, `registrar_decisao` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_gravar_resultado_simulacao.sql`, `supabase/rollbacks/<carimbo>_revert_gravar_resultado_simulacao.sql`, `supabase/tests/gravar_resultado_simulacao.test.sql`

**O que fazer**
1. Crie `gravar_resultado_simulacao`: grave totais, itens, memória, avisos, versão do motor e status `calculada`.
2. Crie `radar_saldo(empresa_id, na_data)`: some `valor_usd` da matriz e das filiais, com `data_referencia` maior que a data menos seis meses e até a data; separe realizado de previsto.
3. Devolva limite, usado, comprometido, saldo, margem e a próxima data em que um valor sai da janela.
4. Crie `registrar_declaracao(processo_id, dados)`: grave a declaração, troque o movimento previsto pelo realizado e registre os marcos.
5. Canal diferente de verde dispara `CANAL_NAO_VERDE`.
6. Crie `registrar_nova_vigencia` e `registrar_decisao`.

**Detalhes que não podem faltar**
- Habilitação ilimitada devolve saldo nulo, não zero.
- A empresa importadora de registro na conta e ordem não consome; o adquirente consome.
- Na encomenda, consome o encomendante.
- O dólar da conversão é a taxa da declaração.
- Simulação `aprovada` não é recalculada por cima: duplique.
- Erros: `CX093` em `gravar_resultado_simulacao` ("Simulação aprovada não pode ser recalculada. Duplique."); `CX094` em `radar_saldo` ("Informe a modalidade de habilitação da empresa."); `CX095` em `registrar_declaracao` ("Já existe declaração com este número."); `CX096` em `registrar_nova_vigencia` ("Informe a base legal da mudança.").

**Pronto quando**
- [ ] Declaração de seis meses e um dia atrás não conta.
- [ ] Filial soma na matriz.
- [ ] Amostra sem cobertura cambial não conta.
- [ ] Registrar a declaração deixa um só movimento, realizado.
- [ ] Nova vigência fecha a anterior no dia anterior.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, com limite de US$ 50.000 e declarações de US$ 30.000 e US$ 15.000 na janela, o saldo é US$ 5.000. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não calcule custo em SQL: o cálculo é do motor (E229 a E232).

### E186 — Criar processar_itens_brutos
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E100, E167, E169
- **Contrato:** `processar_itens_brutos` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_processar_itens_brutos.sql`, `supabase/rollbacks/<carimbo>_revert_processar_itens_brutos.sql`, `supabase/tests/processar_itens_brutos.test.sql`

**O que fazer**
1. Crie `processar_itens_brutos(fonte_id, limite)`: pegue lotes com `FOR UPDATE SKIP LOCKED`.
2. Leia só `payload->'mapeado'` e grave na tabela do `tipo_item`.
3. Em embarque, use `(fonte_id, id_externo)` quando existir; senão, `hash_dedup`.
4. Resolva importador por CNPJ e depois por apelido confirmado; fornecedor, só por apelido confirmado.
5. Nome não resolvido entra em `resolucao_entidade_fila` com até cinco candidatos por semelhança (`pg_trgm`, a partir de 0,45).
6. Marque o item como processado; em erro, grave a mensagem e siga.

**Detalhes que não podem faltar**
- Nome igual depois de normalizado continua sendo sugestão, nunca junção automática.
- Nome de até 35 caracteres que é começo de outro sai com aviso de nome cortado.
- A mesma grafia entra uma vez na fila, com a contagem de registros.
- Consignatário reconhecido como agente de carga marca `consignatario_e_agente`.
- Item com três erros sai da fila e aparece em `vw_fonte_saude`.
- Erros: `CX100` em `processar_itens_brutos` ("Fonte desconhecida ou desligada.").

**Pronto quando**
- [ ] Reprocessar não duplica.
- [ ] Registro reenviado com peso corrigido atualiza a linha.
- [ ] Dois processos ao mesmo tempo não pegam o mesmo item.
- [ ] Um item com erro não derruba o lote.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, carregue dez itens, um deles inválido, e espere nove gravados e um com erro. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não consolide pares aqui (E188).

### E187 — Criar resolver_entidade, desfazer_resolucao e mesclar_fornecedores
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E099, E103, E167, E169
- **Contrato:** `resolver_entidade`, `desfazer_resolucao`, `mesclar_fornecedores` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_resolver_entidade.sql`, `supabase/rollbacks/<carimbo>_revert_resolver_entidade.sql`, `supabase/tests/resolver_entidade.test.sql`

**O que fazer**
1. Crie `resolver_entidade(fila_id, acao, alvo_id)`, com as ações `confirmar`, `escolher_outro`, `criar_novo` e `ignorar`.
2. Atualize `embarque_registro` e `homologacao_anatel` das linhas com aquele nome normalizado e grave o apelido confirmado.
3. Guarde na fila os ids atualizados, para desfazer.
4. Crie `desfazer_resolucao(fila_id)`, que limpa só o que aquela resolução gravou.
5. Crie `mesclar_fornecedores(manter_id, remover_id)`: mova todas as chaves estrangeiras para o cadastro mantido, junte apelidos e evidências e cancele o removido com motivo.
6. Chame `consolidar_relacoes_comerciais` para os importadores atingidos.

**Detalhes que não podem faltar**
- Descubra as chaves estrangeiras por `pg_constraint`, para não esquecer tabela nova.
- Fornecedor com pagamento em aberto não pode ser o removido.
- `ignorar` não volta à fila quando o nome aparecer de novo.
- Nomes de tipo porto e parceiro só aceitam `escolher_outro` e `ignorar`.
- Erros: `CX101` em `resolver_entidade` ("Este nome já foi resolvido."); `CX102` em `mesclar_fornecedores` ("O cadastro a remover tem pagamento em aberto.").

**Pronto quando**
- [ ] Resolver um nome atualiza todos os registros dele.
- [ ] Desfazer volta ao estado anterior.
- [ ] Depois de mesclar, nenhuma tabela aponta para o removido.
- [ ] Assistente e leitor recebem recusa.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, resolva, desfaça e resolva de novo o mesmo nome e compare a contagem de registros ligados. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não mude a classe do fornecedor aqui (E189).

### E188 — Criar consolidar_relacoes_comerciais e comparar_periodos_importador
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E099, E108, E167, E169
- **Contrato:** `consolidar_relacoes_comerciais`, `comparar_periodos_importador` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_consolidar_relacoes_comerciais.sql`, `supabase/rollbacks/<carimbo>_revert_consolidar_relacoes_comerciais.sql`, `supabase/tests/consolidar_relacoes_comerciais.test.sql`

**O que fazer**
1. Crie `consolidar_relacoes_comerciais(importador_id)`; nulo recalcula todos.
2. Agrupe `embarque_registro` resolvido por importador, fornecedor e fonte e grave `contagem_por_fonte`.
3. Escolha `fonte_principal_id`: a de mais registros no período; no empate, a de menor `prioridade`.
4. Tire só dela quantidade, peso, valor, série mensal, NCM e portos; calcule as participações.
5. Recalcule `cobertura_fonte` e remova pares que ficaram sem registro.
6. Crie `comparar_periodos_importador`, com as classes `novo`, `sumiu`, `cresceu`, `caiu` e `estavel`.

**Detalhes que não podem faltar**
- Nunca some fontes diferentes.
- Variação de até 15% é `estavel`.
- A comparação usa a mesma fonte nos dois períodos e avisa se a cobertura de um deles é menor.
- Registro de importação desfeita não entra.
- Erros: `CX103` em `comparar_periodos_importador` ("Os períodos se sobrepõem ou estão invertidos.").

**Pronto quando**
- [ ] Mesmo embarque em duas fontes conta um.
- [ ] As participações de um importador somam 100%.
- [ ] Fornecedor só no segundo período sai como `novo`.
- [ ] Rodar duas vezes dá o mesmo resultado.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, carregue 10 registros na fonte A e 7 na B para o mesmo par e espere 10, com as duas contagens guardadas. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não crie alerta de fornecedor novo aqui: é do monitoramento (E266).

### E189 — Criar recalcular_classe_fornecedor e gerar_evidencias_automaticas
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E102, E103, E167, E169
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
- Evidência forte dos dois lados resulta em fábrica com trading.
- `TRADING` ou `IMPORT AND EXPORT` no nome é indício, não prova.
- Erros: `CX104` em `recalcular_classe_fornecedor` ("Fornecedor não encontrado.").

**Pronto quando**
- [ ] Dongguan Chuangyizhe, com homologação da Anatel, sai fábrica confirmada.
- [ ] Fornecedor sem evidência sai indefinido.
- [ ] Rodar duas vezes não duplica evidência.
- [ ] Revisão humana é preservada.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, use os fornecedores da XBZ do `HISTORICO.md` e compare com a classificação apurada lá. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não consulte a web aqui.

### E190 — Criar promover_item_lista, pontuar_cotacoes e tamanho_amostra_aql
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E167, E169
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

**Pronto quando**
- [ ] Promover duas vezes não duplica.
- [ ] Resposta corrigida atualiza a mesma proposta.
- [ ] Pesos que não somam 100 são normalizados.
- [ ] Item crítico reprovado reprova a verificação.
- [ ] Lote de 1.000, nível II, devolve letra J e amostra de 80.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie uma cotação com três propostas em duas moedas e confira a ordem pela nota. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não envie e-mail nem mensagem aqui (E268 e E269).

### E191 — Criar rotina_avaliar_alertas, reconhecer_alerta, resolver_alerta, rotina_atualizar_exposicao_cambial e rotina_limpar_infra
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E027, E164, E167, E169
- **Contrato:** `rotina_avaliar_alertas`, `reconhecer_alerta`, `resolver_alerta`, `rotina_atualizar_exposicao_cambial`, `rotina_limpar_infra`, `atribuir_alerta`, `adiar_alerta`, `converter_alerta_em_ocorrencia`, `testar_regra_alerta` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_rotina_avaliar_alertas.sql`, `supabase/rollbacks/<carimbo>_revert_rotina_avaliar_alertas.sql`, `supabase/tests/rotina_avaliar_alertas.test.sql`

**O que fazer**
1. Crie a função interna `avaliar_regra_alerta(regra_id)`, com um caso por `codigo` da seção 5 do manual, que devolve entidade, processo, limiar, título, mensagem e dados.
2. Crie `rotina_avaliar_alertas`: rode as regras agendadas ativas e insira em `alerta` com `chave_dedup = regra|entidade|limiar`.
3. Repetição de regra diária renova `renovado_em` e `dados`; alerta cuja condição sumiu vira `expirado`.
4. Enfileire em `notifications` uma linha por pessoa, processo e dia, com o id dos alertas nos metadados.
5. Crie `reconhecer_alerta`, `resolver_alerta`, `atribuir_alerta`, `adiar_alerta`, `converter_alerta_em_ocorrencia` e `testar_regra_alerta`.
6. Crie `rotina_atualizar_exposicao_cambial` e `rotina_limpar_infra`.

**Detalhes que não podem faltar**
- "Hoje" é o dia de Brasília.
- Processo pausado não gera alerta de permanência; os de prazo externo continuam.
- Alerta de pagamento e de conta não leva valor nem número da conta.
- Com `cria_tarefa`, publique `tarefa.solicitada`; com `cria_ocorrencia`, abra a ocorrência.
- Resolver exige texto. Alerta de conta alterada só se resolve verificando a conta.
- `rotina_limpar_infra` só toca nas quatro tabelas citadas no contrato.
- Erros: `CX110` em `resolver_alerta` ("Escreva como o alerta foi resolvido."); `CX111` em `resolver_alerta` ("Este alerta só se resolve com a verificação da conta."); `CX112` em `adiar_alerta` ("Informe a data e o motivo; alerta crítico adia no máximo 3 dias.").

**Pronto quando**
- [ ] As 49 regras do manual têm um teste que dispara e um que não dispara.
- [ ] Free time a 7, 3 e 1 dia gera três alertas.
- [ ] Contêiner vencido há 10 dias tem um alerta só.
- [ ] Testar regra não grava.
- [ ] Alerta adiado volta na data.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, rode a rotina duas vezes seguidas: a segunda não cria alerta novo. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não envie e-mail nem WhatsApp aqui (E268 e E269).

### E192 — Criar criar_link_publico, validar_link_publico e usuario_pode_exportar
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E033, E167, E169
- **Contrato:** `criar_link_publico`, `validar_link_publico`, `usuario_pode_exportar`, `revogar_link_publico`, `reenviar_evento` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_criar_link_publico.sql`, `supabase/rollbacks/<carimbo>_revert_criar_link_publico.sql`, `supabase/tests/criar_link_publico.test.sql`

**O que fazer**
1. Crie `criar_link_publico`: gere 32 bytes aleatórios, devolva o token em base64url e guarde o HMAC-SHA256 com `LINK_PUBLICO_PEPPER`, lido do Vault.
2. Crie `validar_link_publico(tipo, token)`: confira hash, tipo, validade e revogação, some o acesso e devolva o id do link.
3. Crie `revogar_link_publico`, com motivo.
4. Crie `usuario_pode_exportar(escopo)`, que lê `excecao_exportacao` vigente do usuário.
5. Crie `reenviar_evento(outbox_id)`, só para administrador, que zera as tentativas do evento esgotado.

**Detalhes que não podem faltar**
- Token errado, vencido, revogado ou de outro tipo devolve o mesmo resultado nulo.
- Links de `processo` e `despesa` só são criados e validados com o parâmetro correspondente ligado.
- `validar_link_publico` só é executável por `service_role`.
- Validade máxima de 90 dias; padrão de 30.
- Exceção de exportação vencida ou cancelada não vale; escopo `*` cobre tudo.
- Erros: `CX120` em `criar_link_publico` ("Este tipo de link está desligado nas configurações."); `CX121` em `reenviar_evento` ("Só o administrador reenvia eventos.").

**Pronto quando**
- [ ] O token não aparece em nenhuma tabela nem log.
- [ ] Link vencido é recusado.
- [ ] Desligar o parâmetro invalida os links já criados.
- [ ] Usuário sem exceção recebe falso.
- [ ] `anon` não executa nenhuma destas funções.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, crie um link, valide, revogue e valide de novo: o último resultado é nulo. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não crie rota pública aqui (E279 a E281).

### E193 — Criar busca_global e painel_indicadores
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E167, E169
- **Contrato:** `busca_global`, `painel_indicadores` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_busca_global.sql`, `supabase/rollbacks/<carimbo>_revert_busca_global.sql`, `supabase/tests/busca_global.test.sql`

**O que fazer**
1. Crie `busca_global(termo)`: com menos de 2 caracteres, devolva vazio.
2. Procure primeiro igualdade de código, BL, contêiner, declaração, CNPJ e NCM; depois texto e semelhança em nomes, títulos, artigos e glossário.
3. Devolva até 8 linhas por tipo, com tipo, id, título, subtítulo e a rota da tela.
4. Crie `painel_indicadores(inicio, fim)`: um objeto JSON com uma chave por indicador da tela `/relatorios`, cada uma com valor, valor do período anterior e quantidade de casos.
5. Inclua `processos_por_etapa`, usado pelo gráfico do painel.

**Detalhes que não podem faltar**
- `busca_global` é `SECURITY INVOKER`: cada um acha só o que pode ler.
- Contêiner e CNPJ são comparados sem pontuação.
- Indicador financeiro sai nulo para quem não vê financeiro.
- Divisão por zero devolve nulo, nunca erro.
- As fórmulas são as da seção C de `pesquisa/04_plataformas_globais.md`.
- Erros: `CX122` em `painel_indicadores` ("O período é inválido.").

**Pronto quando**
- [ ] Buscar parte do BL acha o embarque.
- [ ] Leitor não recebe pagamento na busca.
- [ ] Período sem dados devolve chaves com nulo.
- [ ] Busca com 10 mil processos responde em menos de 300 ms, conferido com `EXPLAIN ANALYZE`.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, busque por código, contêiner com hífen e nome com erro de uma letra. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não crie tela (E325 e E447).

### E194 — Criar as visões de processo e de início
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E109, E112, E137, E142, E166, E167
- **Contrato:** `vw_kanban_processo`, `vw_processo_resumo`, `vw_processo_publico`, `vw_processo_prazos`, `vw_painel_contadores`, `vw_excecoes`, `vw_minhas_pendencias` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_visoes_de_processo.sql`, `supabase/rollbacks/<carimbo>_revert_visoes_de_processo.sql`, `supabase/tests/visoes_de_processo.test.sql`

**O que fazer**
1. Crie cada visão com `CREATE VIEW ... WITH (security_invoker = true)`, na ordem do contrato.
2. `vw_kanban_processo`: base em `processo_importacao` com `kanban_etapa`; inclua `status`, `tipo_compra`, `origem`, `destino`, `etd`, `data_chegada`, `conteineres`, `data_desembaraco`, `despachante` e `agente`, pedidas pela lista.
3. `vw_processo_resumo` e `vw_processo_publico`: a segunda sem nenhuma coluna de valor.
4. `vw_processo_prazos`: união com `tipo_prazo` em `item`, `corte_carga`, `corte_documentos`, `etd`, `eta`, `free_time`, `pagamento`, `licenca`, `exigencia`, `numerario`.
5. `vw_painel_contadores`, `vw_excecoes` (com `ordem_severidade` de 1 a 5) e `vw_minhas_pendencias`.
6. Dê `GRANT SELECT` a `authenticated`, menos em `vw_processo_publico`, que é só de `service_role`.

**Detalhes que não podem faltar**
- Filtro fixo: `cancelado_em IS NULL`. O quadro mostra ativos e pausados; a lista filtra pelo `status`.
- Tabela restrita entra por junção opcional.
- `dias_restantes` usa o dia de Brasília.
- `vw_minhas_pendencias` casa responsável direto ou papel no processo; inclui próxima ação de fornecedor vencida.
- Alerta adiado não aparece até a data.

**Pronto quando**
- [ ] Leitor vê o quadro e não vê pagamento nos prazos.
- [ ] Usuário de outra empresa não vê nada.
- [ ] `vw_processo_publico` não tem coluna de preço ou custo.
- [ ] Processo cancelado não aparece no quadro.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, entre como leitor e como financeiro e compare `select tipo_prazo, count(*) from vw_processo_prazos group by 1`. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não ponha regra de negócio nova na visão.

### E195 — Criar as visões de operação e de financeiro
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E071, E166, E167, E182, E185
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

**Pronto quando**
- [ ] Assistente não recebe linha das visões financeiras.
- [ ] As travas da agenda são iguais às de `liberar_pagamento` para o mesmo pagamento.
- [ ] Contêiner devolvido não aparece no free time.
- [ ] Crédito de reclamação cumprido some da visão.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, compare `vw_radar_uso.saldo` com `radar_saldo` para a mesma empresa. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não grave nada a partir de visão.

### E196 — Criar as visões de inteligência, fornecedores e indicadores
- **Fase:** F12 · **Tipo:** banco
- **Depende de:** E025, E166, E167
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

**Pronto quando**
- [ ] Todos os papéis leem o nome da fonte.
- [ ] Comprador recebe nulo no custo da fonte.
- [ ] A auditoria da E197 acha exatamente duas visões com dono.
- [ ] A matriz só traz fornecedor com dois ou mais importadores.

**Como verificar**
Rode `supabase db reset` e `npm run teste:banco`. No teste pgTAP, consulte `select relname, reloptions from pg_class where relkind='v'` e confira que só duas não têm `security_invoker=true`. Inclua o caso feliz e uma recusa para cada erro da etapa, entrando com um papel permitido e um não permitido.

**Não fazer**
- Não crie visão materializada nesta versão.

## Lacunas percebidas no contrato

Nenhuma.
