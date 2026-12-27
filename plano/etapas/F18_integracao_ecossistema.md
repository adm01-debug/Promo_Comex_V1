# F18 — Integração com o ecossistema

Objetivo da fase: ligar o Comex aos outros sistemas da empresa só pelo barramento de eventos do kit e por leitura autorizada, respeitando o dono de cada dado: quem paga é o Finance, o mestre de fornecedor é o Singu, produto e NCM de catálogo são do Gifts, pedido de compra nacional é do Supply, recebimento é do Estoki, frete rodoviário é do Loggi e conversa por WhatsApp sai pelo Zapp. Antes desta fase precisam estar prontos o kit instalado (E020 a E024), o banco completo (F02 a F13) e as funções de borda das fases F14 a F17.

A integração entra em três níveis (`plano/contrato/integracoes.md`, seção 5.1). **Nível 0**: nada ligado; o Comex registra pagamentos, câmbio, custos e recebimento por conta própria e o Finance lança as contas à mão. **Nível 1**: kit instalado, teste de rota, quadro de tarefas, avisos a colaboradores pelo Zapp e espelho de leitura dos produtos do Gifts. **Nível 2**: eventos novos do Comex com tratador nos outros sistemas. O sistema tem de funcionar completo no nível 0: nenhuma etapa desta fase pode fazer uma função ou tela depender de outro sistema.

Toda etapa separa dois blocos. **(a) No repositório do Comex**: o que o executor faz e termina. **(b) Em outro repositório** (kit, Finance, Estoki, Singu, Gifts, Supply, Zapp): PR ou pedido aberto naquele repositório, deixado para o dono, que não bloqueia o nível 0 nem a etapa seguinte. O executor não mescla nada fora do Comex e não grava segredo em lugar nenhum.

No fim da fase: os 11 tipos de evento do Comex têm esquema e exemplo propostos ao kit; os gatilhos publicam com chave de negócio; a rota de laço do Comex passa no teste e um evento do Comex chega à própria `tarefas-inbox`; os destinos dos outros sistemas ficam prontos para cadastro, desligados; o tratador recebe os eventos de volta; e há uma regra de tarefa por etapa do Kanban. Para conferir a fase inteira: `npm run teste:banco` verde, `select eventos_rota_testar('comex', 'comex')` aprovado e um ciclo de pedido de pagamento provado em homologação pela saída (c) da decisão D-03 (E290).

Contrato desta fase: `plano/contrato/integracoes.md` (seções 2.5, 4, 5 e 6), `plano/contrato/dados_01_base_e_transversais.md` (parte A.2 e tabela `vinculo_externo`), `plano/contrato/dados_11_visoes_e_funcoes.md` (`eventos_tratador_do_sistema`), `plano/contrato/dados_00_convencoes.md` (seções 1 e 8), `plano/00_VISAO_E_ARQUITETURA.md` (seção 8) e `pesquisa/08_padroes_do_ecossistema.md` (seções 3, 4, 5 e 9).

### E285 — Registrar no kit os tipos de evento do Comex: linha no registro, esquema e exemplos (PR no repositório do kit)
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E020, E022
- **Contrato:** seções 5, 5.2 e 5.3 de `plano/contrato/integracoes.md`; passo a passo do PR no kit em `pesquisa/08_padroes_do_ecossistema.md`, seções 3.3 e 9.3; decisão D-03 (`plano/00_VISAO_E_ARQUITETURA.md`)
- **Arquivos:** no Comex: `docs/integracoes/kit/registro_comex.json`, `docs/integracoes/kit/eventos/<tipo>/v1.json` (onze), `docs/integracoes/kit/exemplos/<tipo>/v1.json` (onze), `docs/integracoes/kit/PR_KIT.md`, `supabase/functions/tests/eventos_comex_contratos.test.ts`. No kit, pela PR: `contratos/registro.json`, `contratos/eventos/<tipo>/v1.json`, `contratos/exemplos/<tipo>/v1.json`, `edge/_shared/promo-tarefas/contratos.gerado.ts`, `contratos/compat.lock.json`, `VERSION`, `package.json`

**O que fazer**

(a) No repositório do Comex
1. Abrir `supabase/functions/_shared/promo-tarefas/contratos.gerado.ts` (cópia do kit) e conferir se já existe tipo equivalente a cada um dos onze da tabela abaixo. Se existir, reutilizar o do kit, tirar o tipo da lista e anotar em `PROGRESSO.md`.
2. Criar `docs/integracoes/kit/registro_comex.json` com uma entrada por tipo, no formato do `registro.json` do kit: `{"tipo", "versao": 1, "evento_matriz": 0, "dono": "Promo_Comex_V1", "destinos": [...], "schema": "contratos/eventos/<tipo>/v1.json", "chave_negocio": "..."}`.
3. Criar `docs/integracoes/kit/eventos/<tipo>/v1.json` para cada tipo: JSON Schema do par `{ ids, dados }`, com os campos da tabela abaixo. Copiar as linhas `$schema` e `$id` de um esquema já existente no kit.
4. Criar `docs/integracoes/kit/exemplos/<tipo>/v1.json` com as chaves `tipo`, `versao`, `valido`, `invalido` e `por_que_invalido`.
5. Criar `supabase/functions/tests/eventos_comex_contratos.test.ts`, que para cada tipo confere: nome do tipo, nomes de `ids`, palavras do esquema, `valido` aceito e `invalido` recusado.
6. Escrever `docs/integracoes/kit/PR_KIT.md` com o texto da PR: por que os tipos existem, a tabela, e o aviso de que os nomes finais são os que o dono aprovar.

(b) No repositório do kit (`Promo_Tarefas_Integra-o_Sistemas`)
7. Em uma branch nova, copiar os esquemas e exemplos para `contratos/eventos/` e `contratos/exemplos/` e acrescentar as entradas a `contratos/registro.json`.
8. Na mesma branch, acrescentar `comex` ao enum `origem_sistema` dos contratos `conversa.aberta` e `mensagem.status`, e `Promo_Comex_V1` aos `destinos` de `recebimento.conferido`, `pagamento.efetuado`, `pagamento.estornado`, `empresa.criada` e `empresa.atualizada`.
9. Rodar `node scripts/check-contratos.mjs --gravar`, depois `--gravar-lock`, depois `bun run verificar`; subir a versão em `VERSION` e em `package.json`.
10. Abrir a PR com o texto de `PR_KIT.md` e a saída dos comandos, e deixar aberta para o dono. Anotar o endereço em `PROGRESSO.md`.

**Detalhes que não podem faltar**

Campos de cada tipo (`!` = obrigatório; `uuid`, `date` e `date-time` são `format` de `string`):

| Tipo, destinos e chave de negócio | `ids` | `dados` |
| --- | --- | --- |
| `importacao.aberta` → `Promo_Comex_V1` · `importacao:{comex_processo_id}:aberta` | `comex_processo_id:uuid!`, `comex_fornecedor_id:uuid`, `finance_empresa_id:string` | `processo_codigo:string!`, `aberta_em:date-time!`, `etapa_codigo:string!`, `modalidade:enum!`, `modal:enum!`, `eta:date`, `responsavel_colaborador_id:uuid`, `comprador_colaborador_id:uuid`, `financeiro_colaborador_id:uuid` |
| `importacao.etapa_alterada` → `Promo_Comex_V1` · `importacao:{comex_processo_id}:etapa:{codigo}:{sequencia}` | `comex_processo_id:uuid!` | `processo_codigo:string!`, `etapa_codigo:string!`, `etapa_anterior_codigo:string`, `macrofase:enum!`, `sequencia:integer!` (mínimo 1), `alterada_em:date-time!`, `retrocesso:boolean!`, `forcado:boolean!`, `modalidade:enum!`, `modal:enum!`, e os três `*_colaborador_id` do tipo anterior |
| `importacao.chegada_prevista` → `Estoki_V2` · `importacao:{comex_processo_id}:chegada:{sequencia}:{data}` | `comex_processo_id:uuid!`, `supply_pedido_compra_id:uuid`, `finance_empresa_id:string` | `processo_codigo:string!`, `sequencia:integer!` (mínimo 1), `previsao_chegada:date!`, `previsao_anterior:date`, `previsao_entrega_armazem:date`, `modal:enum!`, `destino_unlocode:string`, `volumes:integer`, `peso_bruto_kg:number`, `cbm:number`, `conteineres:integer`, `itens:array!` de `{ comex_processo_item_id:uuid!, gifts_produto_id:uuid, sku:string, quantidade:number! }` |
| `importacao.desembaracada` → `Estoki_V2`, `Promo_Finance_V2` · `importacao:{comex_processo_id}:desembaracada` | os mesmos do tipo anterior | `processo_codigo:string!`, `desembaracada_em:date-time!`, `tipo_declaracao:enum!`, `numero_declaracao:string`, `canal:enum`, `modalidade:enum!`, `previsao_entrega_armazem:date` |
| `importacao.encerrada` → `Promo_Gifts_V4` · `importacao:{comex_processo_id}:encerrada` | `comex_processo_id:uuid!`, `finance_empresa_id:string` | `processo_codigo:string!`, `encerrada_em:date-time!`, `taxa_cambio_media:number`, `fator_nacionalizacao:number`, `itens:array!` de `{ gifts_produto_id:uuid!, gifts_variante_id:uuid, ncm:string!, quantidade:number!, custo_unitario_brl:number!, pais_origem:string }` |
| `pagamento_exterior.solicitado` → `Promo_Finance_V2` · `pagamento_exterior:{comex_pagamento_id}:solicitado:{sequencia}` | `comex_pagamento_id:uuid!`, `comex_processo_id:uuid`, `comex_pedido_id:uuid`, `comex_fornecedor_id:uuid`, `finance_empresa_id:string` | `pagamento_codigo:string!`, `sequencia:integer!` (mínimo 1), `tipo:enum!`, `modalidade:enum!`, `valor:number!` (mínimo 0), `moeda:string!`, `vencimento:date`, `liberado_em:date-time!`, `percentual:number`, `favorecido:object!` `{ tipo:enum!, razao_social:string!, pais:string! }`, `empresa_pagadora:object!` `{ cnpj:string!, razao_social:string! }` |
| `pagamento_exterior.suspenso` → `Promo_Finance_V2` · `pagamento_exterior:{comex_pagamento_id}:suspenso:{sequencia}` | os mesmos do tipo anterior | `pagamento_codigo:string!`, `sequencia:integer!` (a mesma da liberação que está sendo suspensa), `motivo:enum!` (`conta_alterada`, `cancelamento`), `suspenso_em:date-time!` |
| `importacao.cancelada` → `Promo_Comex_V1`, `Estoki_V2`, `Promo_Finance_V2` · `importacao:{comex_processo_id}:cancelada` | `comex_processo_id:uuid!`, `supply_pedido_compra_id:uuid`, `finance_empresa_id:string` | `processo_codigo:string!`, `etapa_codigo:string!`, `cancelada_em:date-time!` |
| `numerario.aprovado` → `Promo_Finance_V2` · `numerario:{comex_numerario_id}:aprovado` | `comex_numerario_id:uuid!`, `comex_processo_id:uuid!`, `finance_empresa_id:string`, `singu_fornecedor_id:string` | `numerario_codigo:string!`, `valor:number!`, `moeda:string!`, `vencimento:date`, `aprovado_em:date-time!`, `favorecido:object!` `{ tipo:string!, cnpj:string, razao_social:string! }`, `empresa_pagadora:object!`, `previsao_itens:array` de `{ categoria:string!, valor:number! }` |
| `fornecedor_exterior.homologado` → `Singu_V2` · `fornecedor_exterior:{comex_fornecedor_id}:homologado` | `comex_fornecedor_id:uuid!`, `singu_fornecedor_id:string` | `fornecedor_codigo:string!`, `razao_social:string!`, `nome_local:string`, `pais:string!`, `cidade:string`, `codigo_registro:string`, `classe:enum!`, `site:string`, `homologado_em:date-time!` |
| `produto.ncm_revisao_proposta` → `Promo_Gifts_V4` · `produto:{gifts_produto_id}:ncm:{ncm}` | `gifts_produto_id:uuid!`, `comex_produto_id:uuid!`, `comex_parecer_id:uuid!` | `ncm_proposto:string!` (8 dígitos), `ncm_atual:string`, `risco:enum`, `consulta_formal_numero:string`, `validado_em:date`, `proposto_em:date-time!` |

- Valores de cada `enum`: os do domínio correspondente no contrato (`modalidade_importacao`, `modal`, `macrofase`, `tipo_declaracao`, `canal_parametrizacao`, `tipo_pagamento_exterior`, `modalidade_pagamento_cambio`, `classe_fornecedor`, `severidade`). Em `favorecido.tipo` do pagamento: `fornecedor_exterior` ou `parceiro`.
- Ordem no destino: solicitado 1, suspenso 1, solicitado 2, suspenso 2. Quem recebe ignora o que vier com sequência menor que a maior já tratada; com sequência igual, a suspensão vale sobre a solicitação. O texto da PR do kit explica isso.
- Regras do kit: nome de tipo `^[a-z0-9_]+(\.[a-z0-9_]+)+$`; nome de id `^[a-z][a-z0-9]*(_[a-z0-9]+)*_id$`; só valem as palavras `$schema`, `$id`, `title`, `description`, `type`, `required`, `properties`, `additionalProperties`, `items`, `minItems`, `enum`, `minLength`, `minimum` e `format`, com os formatos `uuid`, `date-time` e `date`.
- `dados` leva só identificadores, datas, números e códigos. A razão social de favorecido, empresa pagadora e fornecedor entra porque o destino não tem como identificar a empresa de outro jeito, como já faz `pagamento.solicitado`. Nada de contato de pessoa. Dado bancário nunca.
- Exemplo completo de entrada, para `importacao.chegada_prevista`: `{"tipo":"importacao.chegada_prevista","versao":1,"evento_matriz":0,"dono":"Promo_Comex_V1","destinos":["Estoki_V2"],"schema":"contratos/eventos/importacao.chegada_prevista/v1.json","chave_negocio":"importacao:{comex_processo_id}:chegada:{sequencia}:{data}"}`. Conferir a grafia dos destinos nas entradas que já existem no `registro.json`.
- Exemplo de `valido` do mesmo tipo: `{"ids":{"comex_processo_id":"11111111-1111-4111-8111-111111111111"},"dados":{"processo_codigo":"IMP-2027-0001","sequencia":1,"previsao_chegada":"2027-04-18","modal":"maritimo_fcl","itens":[{"comex_processo_item_id":"22222222-2222-4222-8222-222222222222","sku":"MOCH-001","quantidade":1200}]}}`; `invalido`: o mesmo sem `comex_processo_id`; `por_que_invalido`: "falta ids.comex_processo_id".
- Compatibilidade: campo obrigatório novo ou valor de enum removido na mesma versão é recusado pelo kit; acrescentar destino ou campo opcional é aditivo. Se `check-contratos.mjs` recusar o valor novo em `origem_sistema`, subir a versão daquele contrato.
- O tipo só existe de verdade depois da PR mesclada e do `vendor-sync` no Comex. Até lá, manter `PROMO_EVENTOS_CONTRATO` em `avisar`. Se o dono mudar um nome, ajustar a E286 e a E294.
- Nível: preparação do nível 2. Não bloqueia nada.

**Pronto quando**
- [ ] `registro_comex.json` tem as onze entradas, todas com `chave_negocio` igual à da seção 5.3 do contrato.
- [ ] Os onze esquemas usam só as palavras permitidas e todo nome em `ids` casa com a expressão do kit.
- [ ] Cada exemplo tem `valido` aceito e `invalido` recusado pelo teste.
- [ ] A PR no kit está aberta, com a saída de `check-contratos.mjs` e de `bun run verificar`, e o endereço está em `PROGRESSO.md`.
- [ ] A PR do kit inclui `comex` em `origem_sistema` e o Comex como destino dos cinco tipos que ele recebe.
- [ ] Nenhum arquivo de `supabase/functions/_shared/promo-tarefas/` foi alterado no Comex.

**Como verificar**
```
deno test supabase/functions/tests/eventos_comex_contratos.test.ts
node scripts/check-promo-tarefas.mjs          # sai 0: a cópia do kit segue intacta
```
No clone do kit: `node scripts/check-contratos.mjs` sai 0 e `bun run verificar` passa.

**Não fazer**
- Não editar a cópia do kit dentro do Comex.
- Não mesclar a PR do kit.
- Não criar tipo fora da seção 5.3 nem criar tipo novo para o que já existe na seção 5.2.

### E286 — Criar os gatilhos que publicam os eventos do Comex com chave de negócio
- **Fase:** F18 · **Tipo:** banco
- **Depende de:** E021, E022, E033, E068, E071, E112, E114, E138, E142, E146, E147, E154, E169, E172, E175, E182, E183, E184, E285
- **Contrato:** seção 5.3 de `plano/contrato/integracoes.md` (regras de publicação); seção 8 de `plano/contrato/dados_00_convencoes.md`; tabelas `outbox`, `evento_publicacao_falha` e `contratos_produzidos` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); coluna `pagamento_exterior.evento_solicitacao_id`; `pesquisa/08_padroes_do_ecossistema.md`, seções 3.2 e 9.2
- **Arquivos:** `supabase/migrations/<carimbo>_eventos_comex_gatilhos.sql`, `supabase/rollbacks/<carimbo>_revert_eventos_comex_gatilhos.sql`, `supabase/tests/eventos_comex_gatilhos.test.sql`

**O que fazer**
1. Ler as funções do banco que já publicam: `mover_processo_etapa` (E172), `cancelar_processo` (E175), `liberar_pagamento` e o gatilho `registrar_alteracao_dado_bancario` (E182), `aprovar_numerario` (E183) e `fechar_processo` (E184). Para os sete tipos da primeira tabela, não criar gatilho: conferir que a chave, os `ids` e os `dados` são os da E285 e, se não forem, corrigir a função por `CREATE OR REPLACE` nesta migração, sem mudar mais nada nela.
2. Criar uma função de gatilho para cada um dos quatro tipos da segunda tabela, `SECURITY DEFINER` com `SET search_path = public, pg_temp`, que monta `ids` e `dados` conforme a E285 e chama `eventos_publicar(p_tipo, 'comex', p_dados, p_ids, p_chave_unica, 1)`.
3. Criar os gatilhos da segunda tabela, todos `AFTER`, por linha, com `DROP TRIGGER IF EXISTS` antes.
4. Inserir uma linha por tipo em `contratos_produzidos` (`tipo`, `versao = 1`, `dono = 'Promo_Comex_V1'`, `chave_negocio`), sem duplicar ao rodar de novo.
5. Tirar o `EXECUTE` das quatro funções de gatilho de `public`, `anon` e `authenticated`.
6. Escrever o bloco de prova (quatro funções, os gatilhos, 11 linhas em `contratos_produzidos`) e a reversão, que devolve às funções alteradas o corpo anterior.
7. Escrever o teste pgTAP. O destino `comex` só é cadastrado na E287: o teste cria, dentro da própria transação, um destino de teste com `eventos_destino_salvar`, assinando os tipos que vai provar.

Publicados por função (sem gatilho novo):

| Tipo | Função que publica | Publica quando | Chave |
| --- | --- | --- | --- |
| `importacao.aberta` | `mover_processo_etapa`; `criar_processo`, quando o processo já nasce `ativo` | `status` passa de `rascunho` para `ativo`, ou a linha nasce `ativo` | `importacao:<id>:aberta` |
| `importacao.etapa_alterada` | `mover_processo_etapa`; `avancar_processo_por_evento` | cada mudança de etapa | `importacao:<processo_id>:etapa:<código da etapa nova>:<sequência>` |
| `importacao.encerrada` | `fechar_processo` | fechamento | `importacao:<processo_id>:encerrada` |
| `importacao.cancelada` | `cancelar_processo` | cancelamento | `importacao:<id>:cancelada` |
| `pagamento_exterior.solicitado` | `liberar_pagamento` | `status` passa a `liberado` | `pagamento_exterior:<id>:solicitado:<sequência>` |
| `pagamento_exterior.suspenso` | `registrar_alteracao_dado_bancario`; `registrar_envio_pagamento`, quando devolve para `a_liberar`; `cancelar_processo` | pagamento que estava `liberado` ou `cambio_fechado` volta para `a_liberar` ou é cancelado | `pagamento_exterior:<id>:suspenso:<sequência>` |
| `numerario.aprovado` | `aprovar_numerario` | `status` passa a `aprovado` | `numerario:<id>:aprovado` |

Publicados por gatilho desta etapa:

| Tipo | Função e tabela | Publica quando | Chave |
| --- | --- | --- | --- |
| `importacao.chegada_prevista` | `publicar_importacao_chegada_prevista()` em `processo_importacao`, ao inserir ou alterar `eta` | `eta` preenchida, processo `ativo`, e nunca foi avisada ou mudou mais que a tolerância contra a última avisada | `importacao:<id>:chegada:<sequência>:<eta em AAAA-MM-DD>` |
| `importacao.desembaracada` | `publicar_importacao_desembaracada()` em `declaracao_importacao`, ao inserir ou alterar `status` | `status` passa a `desembaracada` | `importacao:<processo_id>:desembaracada` |
| `fornecedor_exterior.homologado` | `publicar_fornecedor_exterior_homologado()` em `fornecedor_exterior`, ao inserir ou alterar `status` | `status` passa a `homologado` | `fornecedor_exterior:<id>:homologado` |
| `produto.ncm_revisao_proposta` | `publicar_produto_ncm_revisao_proposta()` em `classificacao_fiscal_parecer`, ao inserir ou alterar | parecer `vigente`, produto com `gifts_produto_id` e NCM do parecer diferente de `produto.ncm_id` | `produto:<gifts_produto_id>:ncm:<código do NCM do parecer>` |

Nome dos gatilhos: `trg_<tabela>_publica_<fato>`, por exemplo `trg_processo_importacao_publica_chegada_prevista`.

**Detalhes que não podem faltar**
- `eventos_publicar` devolve o identificador do evento em texto ou `sem_destino_ativo`. Sem destino ativo nada entra na `outbox`, o fato fica em `evento_publicacao_falha` com `motivo = 'sem_destino'` e a transação de negócio segue. É o que acontece no nível 0. Não esconder outros erros com `EXCEPTION`.
- A chave nunca pode sair vazia: `eventos_publicar` recusa com `chave_negocio_obrigatoria` e derrubaria a gravação. O teste cobre cada chave. Publicar duas vezes o mesmo par tipo e chave devolve o mesmo evento: reabrir e aprovar de novo o mesmo numerário não duplica.
- Sequência da etapa: número de linhas de `processo_etapa_historico` do processo, contando a nova.
- Sequência da chegada, da liberação e da suspensão: sai da contagem em `atividade` (`integracoes.md`, seção 5.3), porque a `outbox` fica vazia quando não há destino. A cada publicação, gravar com `registrar_atividade` uma linha de tipo `integracao` na entidade, com `detalhe` igual a `{ "evento": "<tipo>", "sequencia": <n> }` (na chegada, mais `"data"`), e calcular `n` como 1 mais o número de linhas dessas já gravadas para o mesmo tipo e registro. `atividade` nunca é apagada e a linha do processo ou do pagamento está travada pela própria alteração, então não há número repetido. A suspensão usa o número da última liberação. Valor de pagamento não entra em `detalhe`.
- Tolerância da chegada: chave `tolerancia_eta_dias` de `configuracao_sistema` da empresa da linha; na falta, 2 dias. A comparação é entre a `eta` nova e a última data avisada (a da última linha de `atividade` do item acima), e não entre o valor antigo e o novo: atraso de 1 dia por vez também avisa quando soma mais que a tolerância. `previsao_entrega_armazem` é o `previsto_atual` do marco `entregue` em `processo_marco`, quando houver.
- Pessoas: converter `auth.users.id` para a pessoa do Departamento Pessoal por `acesso_usuario` (`auth_user_id` → `colaborador_id`). O responsável vem de `processo_importacao.responsavel_id`; comprador e financeiro, de `processo_participante` com esses papéis. Sem vínculo, o campo fica fora de `dados`.
- `supply_pedido_compra_id` só entra em `ids` quando todos os itens do processo vêm de um único pedido que tem essa chave.
- Em `liberar_pagamento`, quando o retorno de `eventos_publicar` é um identificador, gravar `evento_solicitacao_id`.
- Itens de `importacao.encerrada`: só os de `processo_item` cujo produto tem `gifts_produto_id`, com `custo_unit_realizado_brl`. Sem nenhum, publicar com a lista vazia. Nenhum `dados` leva dado bancário, contato de pessoa ou texto livre.

**Pronto quando**
- [ ] Com um destino ativo que assina o tipo, mover um processo de etapa grava uma linha na `outbox` com `tipo = 'importacao.etapa_alterada'`, `origem = 'comex'` e a chave no formato da tabela.
- [ ] Sem destino ativo para o tipo, liberar um pagamento funciona, nada entra na `outbox` e há uma linha em `evento_publicacao_falha` com `motivo = 'sem_destino'`.
- [ ] Repetir o mesmo fato não cria segundo evento, e nenhuma mudança de etapa, fechamento ou aprovação publica duas vezes (função e gatilho).
- [ ] Liberar, trocar a conta e liberar de novo publica solicitado 1, suspenso 1 e solicitado 2.
- [ ] Previsão que vai de 10 para 20 e volta para 10 publica três avisos, com sequências 1, 2 e 3.
- [ ] Cancelar um processo com pagamento liberado publica `importacao.cancelada` e `pagamento_exterior.suspenso`.
- [ ] Mudar `eta` em 1 dia não publica; em 5 dias, publica com a data nova na chave; três mudanças de 1 dia publicam na terceira.
- [ ] Parecer com NCM igual ao do produto não publica; diferente, publica.
- [ ] `contratos_produzidos` tem os 11 tipos.
- [ ] Nenhuma das quatro funções de gatilho é executável por `anon` ou `authenticated`.

**Como verificar**
```
supabase db reset
npm run teste:banco -- supabase/tests/eventos_comex_gatilhos.test.sql
```
```sql
select count(*) from contratos_produzidos where dono = 'Promo_Comex_V1';          -- 11
select tipo, chave_unica from outbox where origem = 'comex' order by ocorrido_em desc limit 3;
select tipo, motivo from evento_publicacao_falha order by criado_em desc limit 3;  -- sem_destino nos tipos sem rota
```

**Não fazer**
- Não publicar evento a partir da tela nem de função de borda: só por gatilho ou função do banco, na transação do fato.
- Não cadastrar destino aqui: é da E287.
- Não publicar tipo do kit que é de outro dono (`compra.emitida`, `pagamento.solicitado`, `compra.coleta_autorizada`).

### E287 — Cadastrar os destinos, ligar as rotas e aprovar o teste de rota de cada uma
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E020, E022, E023, E032, E228, E285, E286
- **Contrato:** seções 4, 5.1, 5.3 e 6 de `plano/contrato/integracoes.md`; tabela `evento_destinos` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); `pesquisa/08_padroes_do_ecossistema.md`, seções 3.2 e 9.2 (assinaturas de `eventos_destino_salvar` e `eventos_rota_testar` e regra do endereço)
- **Arquivos:** `supabase/seeds/dev/10_kit_eventos.sql`, `scripts/integracao/cadastrar-destinos.sql`, `docs/integracoes/rotas.md`, `.env.example`

**O que fazer**

(a) No repositório do Comex
1. Na semente de desenvolvimento da E022 (`supabase/seeds/dev/10_kit_eventos.sql`), manter o destino de laço `comex` (a própria `eventos-inbox`, tipo `kit.rota.teste`) e acrescentar o destino `comex_tarefas`: `select public.eventos_destino_salvar('comex_tarefas', '<URL da API local>/functions/v1/tarefas-inbox', array['importacao.aberta','importacao.etapa_alterada','importacao.cancelada'], 'PROMO_EVENTOS_COMEX');`.
2. Criar `scripts/integracao/cadastrar-destinos.sql`, para rodar com `psql` e uma variável por `ref`, em homologação e em produção. Ele chama `eventos_destino_salvar` para cada linha da tabela abaixo: os dois destinos próprios ativos e os dos outros sistemas com `p_ativo = false`.
3. Acrescentar a `.env.example` os nomes `PROMO_EVENTOS_COMEX`, `PROMO_EVENTOS_ESTOKI`, `PROMO_EVENTOS_FINANCE`, `PROMO_EVENTOS_GIFTS`, `PROMO_EVENTOS_SINGU` e `PROMO_EVENTOS_ZAPP`, sem valor.
4. Provar a rota própria no banco local: `select eventos_rota_testar('comex', 'comex');`, chamar `eventos-despachante` com o `x-cron-secret` de `PROMO_EVENTOS_CRON_SECRET` e conferir a chegada em `evento_rota_saude`.
5. Provar a rota das tarefas com um fato real: mover um processo de etapa, chamar `eventos-despachante` e conferir a linha em `tarefa_inbox` com o tipo `importacao.etapa_alterada`.
6. Escrever `docs/integracoes/rotas.md`: uma linha por rota, nos dois sentidos, com destino, tipos, nome do segredo, nível, situação (ligada, cadastrada e desligada, pendente no outro sistema) e a data do último teste aprovado.

(b) Em outro repositório
7. Em cada sistema da tabela, abrir um pedido com dois itens: guardar o segredo do Comex na lista de entrada daquele sistema (`PROMO_EVENTOS_WEBHOOK_SECRETS`); e, onde o Comex recebe evento, cadastrar lá o destino `comex` com o endereço `https://<ref do Comex>.supabase.co/functions/v1/eventos-inbox`. Tipos que o Comex recebe: do Estoki, `recebimento.conferido`; do Finance, `pagamento.efetuado` e `pagamento.estornado`; do Singu, `empresa.criada` e `empresa.atualizada`; do Departamento Pessoal, `colaborador.*`, `acesso.provisionar` e `acesso.revogar`.
8. Depois que o dono gravar os segredos e ligar cada destino com `eventos_destino_ativar`, rodar `select eventos_rota_testar('comex', '<destino>');` para cada um e registrar o resultado em `docs/integracoes/rotas.md`.

| Destino | Endereço | Tipos assinados | Segredo (só o nome) | Nasce | Nível |
| --- | --- | --- | --- | --- | --- |
| `comex` | a própria `eventos-inbox` | `kit.rota.teste` | `PROMO_EVENTOS_COMEX` | ativo | 1 |
| `comex_tarefas` | a própria `tarefas-inbox` | `importacao.aberta`, `importacao.etapa_alterada`, `importacao.cancelada` | `PROMO_EVENTOS_COMEX` | ativo | 1 |
| `zapp` | `eventos-inbox` do Zapp | `tarefa.aviso` | `PROMO_EVENTOS_ZAPP` | desligado | 1 |
| `estoki` | `eventos-inbox` do Estoki | `importacao.chegada_prevista`, `importacao.desembaracada`, `importacao.cancelada` | `PROMO_EVENTOS_ESTOKI` | desligado | 2 |
| `finance` | `eventos-inbox` do Finance | `importacao.desembaracada`, `importacao.cancelada`, `pagamento_exterior.solicitado`, `pagamento_exterior.suspenso`, `numerario.aprovado` | `PROMO_EVENTOS_FINANCE` | desligado | 2 |
| `gifts` | `eventos-inbox` do Gifts | `importacao.encerrada`, `produto.ncm_revisao_proposta` | `PROMO_EVENTOS_GIFTS` | desligado | 2 |
| `singu` | `eventos-inbox` do Singu | `fornecedor_exterior.homologado` | `PROMO_EVENTOS_SINGU` | desligado | 2 |

**Detalhes que não podem faltar**
- Regra do endereço de um destino: `https://<ref do destino>.supabase.co/functions/v1/eventos-inbox` (pesquisa 08, seção 9.2); o destino `comex_tarefas` troca o fim por `tarefas-inbox`. Os `ref` de Finance e de Gifts estão no cabeçalho da pesquisa 08; os de Estoki, Singu e Zapp não estão: pedir ao dono. Conferir cada `ref` antes de usar. Em homologação, apontar para o ambiente de homologação do outro sistema, se existir; nunca testar rota contra produção sem o dono autorizar.
- Endereço de destino muda por ambiente e nunca entra em migração (regra da E022) nem em código: o kit reprova (`integracao_fora_do_kit`). Fica só em `evento_destinos`, como dado, gravado pela semente local ou pelo script.
- `evento_destinos.segredo_env` guarda só o nome da variável. O valor fica em segredo do Supabase, gravado pelo dono. O mesmo segredo de `PROMO_EVENTOS_COMEX` precisa estar em `PROMO_EVENTOS_WEBHOOK_SECRETS` e em `PROMO_TAREFAS_WEBHOOK_SECRETS` do próprio Comex, senão as duas entradas recusam.
- Evento do Comex que aciona regra de tarefa do Comex usa o destino que aponta para a própria `tarefas-inbox` (contrato, seção 5.3): por isso existem dois destinos próprios.
- Destino desligado conta como sem destino: `eventos_publicar` devolve `sem_destino_ativo` e nada quebra. O que ficou em `evento_publicacao_falha` volta com `eventos_republicar_sem_destino` depois que a rota ligar, com uma trava: fato velho não pode virar ação nova no destino. Para o Finance, seguir a regra da E290 antes de republicar.
- Assinatura e janela: `x-webhook-signature: sha256=HMAC("${x-timestamp}.${corpo}")`, 5 minutos. É do kit; não reimplementar.
- Esta etapa mexe em segredo e em rota entre sistemas: a PR fica aberta para o dono, e o script do passo 2 só roda em homologação e em produção com a aprovação dele.
- `KIT:scripts/ligar-rota.mjs` liga uma rota inteira e espera o teste chegar: pode ser usado pelo dono no lugar dos passos 7 e 8.

**Pronto quando**
- [ ] Depois de `supabase db reset`, `evento_destinos` tem `comex` e `comex_tarefas` ativos, com `segredo_env = 'PROMO_EVENTOS_COMEX'`.
- [ ] `eventos_rota_testar('comex', 'comex')` é aprovado no banco local e a rota aparece em `evento_rota_saude`.
- [ ] Mover um processo de etapa faz chegar uma linha em `tarefa_inbox`.
- [ ] Os destinos, juntos, assinam os 11 tipos da E285.
- [ ] O script cria os cinco destinos externos desligados quando roda no banco local com `ref` de teste.
- [ ] `docs/integracoes/rotas.md` lista todas as rotas de saída e de entrada, com a situação.
- [ ] Os pedidos nos outros repositórios estão abertos e anotados em `PROGRESSO.md`.
- [ ] Nenhuma migração e nenhum arquivo de código contém endereço de destino.

**Como verificar**
```
supabase db reset
```
```sql
select nome, ativo, tipos, segredo_env from evento_destinos order by nome;   -- comex e comex_tarefas, ativos
select eventos_rota_testar('comex', 'comex');
```
Depois: `curl -X POST "$VITE_SUPABASE_URL/functions/v1/eventos-despachante" -H "x-cron-secret: $PROMO_EVENTOS_CRON_SECRET"`; `select * from evento_rota_saude;` mostra a rota `comex` com o teste entregue; e, depois de mover um processo e despachar de novo, `select tipo, processado_em from tarefa_inbox order by recebido_em desc limit 1;` mostra `importacao.etapa_alterada`.

**Não fazer**
- Não gravar endereço de destino em migração.
- Não gravar valor de segredo em arquivo, PR ou `PROGRESSO.md`.
- Não cadastrar destino com `*` em `tipos` nem ligar destino de outro sistema.

### E288 — Criar o tratador dos eventos recebidos pelo Comex
- **Fase:** F18 · **Tipo:** banco
- **Depende de:** E022, E023, E033, E039, E063, E095, E096, E117, E119, E134, E142, E147, E152, E169, E173, E179
- **Contrato:** função `eventos_tratador_do_sistema` (`plano/contrato/dados_11_visoes_e_funcoes.md`); seção 5.2 de `plano/contrato/integracoes.md`; tabelas `evento_inbox` e `vinculo_externo` (`plano/contrato/dados_01_base_e_transversais.md`), `recebimento` (`plano/contrato/dados_07_logistica.md`), `numerario` (`plano/contrato/dados_08_aduana_fiscal.md`), `pagamento_exterior` e `custo_lancamento` (`plano/contrato/dados_09_financeiro_custos.md`); `pesquisa/08_padroes_do_ecossistema.md`, seções 3.2, 9.2 e 9.5
- **Arquivos:** `supabase/migrations/<carimbo>_eventos_tratador_do_sistema.sql`, `supabase/rollbacks/<carimbo>_revert_eventos_tratador_do_sistema.sql`, `supabase/tests/eventos_tratador_do_sistema.test.sql`

**O que fazer**
1. Ler, no modelo de eventos do kit em `supabase/promo-tarefas/`, como `evento_inbox_processar` chama o tratador e o que espera de volta. Ler em `supabase/functions/_shared/promo-tarefas/contratos.gerado.ts` os campos de `recebimento.conferido`, `pagamento.efetuado`, `pagamento.estornado`, `empresa.criada` e `empresa.atualizada`. Anotar na PR os campos usados.
2. Criar `eventos_tratador_do_sistema(evento_id uuid) RETURNS jsonb`, `SECURITY DEFINER`, `SET search_path = public, pg_temp`, com `EXECUTE` só para `service_role`.
3. Ler a linha de `evento_inbox` pelo `evento_id` e encaminhar por `tipo`.
4. `recebimento.conferido`: achar `pedido_exterior` com `supply_pedido_compra_id` igual a `ids.supply_pedido_compra_id`; achar o processo pelos `processo_item` ligados aos itens desse pedido; gravar o espelho em `recebimento` (ver detalhes) e fechar com `confirmar_recebimento(recebimento_id)` (E179), que grava o marco `conferido` e abre a ocorrência e a reclamação quando há divergência. O tratador não repete nada disso.
5. `pagamento.efetuado` e `pagamento.estornado`: procurar o registro do Comex pela conta a pagar do Finance, se o evento a trouxer, em `pagamento_exterior`, `numerario` e `custo_lancamento` (coluna `finance_conta_pagar_id`); atualizar conforme os detalhes.
6. `empresa.criada` e `empresa.atualizada`: quando o evento traz CNPJ, gravar a chave do Singu em `importador_nacional.singu_fornecedor_id` (pelo CNPJ em `importador_cnpj`) e em `parceiro.singu_fornecedor_id` ou `singu_transportadora_id` (pelo `documento`).
7. Em cada tipo tratado: gravar ou atualizar `vinculo_externo` (`sistema`, `entidade_local`, `id_local`, `entidade_externa`, `id_externo`, `direcao = 'recebe'`, `ultimo_evento_id`, `sincronizado_em`, `situacao`) e chamar `registrar_atividade` com o tipo `integracao`.
8. Ao fim, chamar `tarefas_processar_evento(evento_id, tipo, origem, dados)`, como o Supply faz, para as regras de tarefa também rodarem. Devolver `{ status, tipo, detalhe }`.

**Detalhes que não podem faltar**
- Tipo sem tratamento próprio: não gravar nada do Comex, chamar `tarefas_processar_evento` do mesmo jeito (com o tratador declarado, o kit não chama as regras de tarefa sozinho) e devolver `{ "status": "sem_tratador" }`, sem erro, quando nenhuma regra agir; o formato do retorno das regras está no modelo do kit. Idempotente por `evento_id`: se `vinculo_externo.ultimo_evento_id` já é este evento, devolver `{ "status": "ja_processado" }`.
- `recebimento.conferido` exige `supply_pedido_compra_id`: só chega para importação com pedido espelhado no Supply. Campos do evento (pesquisa 08, seção 9.5): `ids.estoki_recebimento_id`, `dados.conferido_em`, `dados.com_divergencia`, `dados.volumes_recebidos`, `dados.quantidade_recebida`.
- Espelho do recebimento: procurar `recebimento` por `estoki_recebimento_id`; senão, o `recebimento` do processo em `aguardando`; senão, inserir. Gravar `estoki_recebimento_id`, `origem = 'estoki'`, `recebido_em = conferido_em` e `status = 'em_conferencia'`; `confirmar_recebimento` leva ao `status` final. O Estoki manda só o total, sem itens: com um item só no processo, gravar `recebimento_item` com `quantidade_recebida`; com mais de um, não ratear, gravar o total em `observacao_md` e deixar o recebimento em `em_conferencia`, com atividade pedindo a conferência por item. Se já existe conferência manual concluída, não sobrescrever: gravar só `estoki_recebimento_id` e marcar o vínculo como `divergente` quando o resultado for diferente.
- `recebimento_modo` aceita `comex` e `estoki`. Em `estoki`, só este tratador confirma. Em `comex`, o evento grava apenas `estoki_recebimento_id` e o vínculo, sem mudar a conferência feita no Comex.
- Pedido que embarca em mais de um processo: usar o processo que está na etapa `transporte` ou `recebimento` sem recebimento conferido. Se não der para decidir, não gravar e devolver `{ "status": "sem_vinculo" }`, com atividade no pedido.
- Pagamento efetuado: em `numerario`, `status = 'pago'`, `pago_em` e `valor_pago`; em `custo_lancamento`, `pago = true` e `pago_em`; em `pagamento_exterior`, `pago_em`. Estorno desfaz: `numerario` volta a `aprovado`, `custo_lancamento.pago = false`, datas limpas, e atividade com o motivo. Sem conta a pagar correspondente, registrar atividade no pedido de mesmo `supply_pedido_compra_id` e devolver `sem_vinculo`.
- O Comex não dá baixa por conta própria: só espelha a volta do Finance.
- `colaborador.*`, `acesso.provisionar` e `acesso.revogar` são do módulo de acessos do kit. Conferir no modelo se continuam tratados quando o sistema declara o tratador; se não, encaminhar para a função do módulo e relatar na PR.
- Erro de dado (evento sem campo obrigatório) levanta exceção com código da série `CX`, para o kit gravar em `evento_inbox_erros`.

**Pronto quando**
- [ ] Evento `recebimento.conferido` de um pedido espelhado com um item, em `recebimento_modo = 'estoki'`, grava `recebimento` com `origem = 'estoki'`, chama `confirmar_recebimento` uma vez e deixa o marco `conferido`.
- [ ] Evento de processo com três itens deixa o recebimento em `em_conferencia`, sem quantidade inventada por item.
- [ ] O mesmo evento processado duas vezes não cria segundo recebimento.
- [ ] Recebimento manual já conferido não é sobrescrito.
- [ ] `pagamento.efetuado` com conta a pagar conhecida marca o numerário como `pago`; `pagamento.estornado` desfaz.
- [ ] Tipo desconhecido devolve `sem_tratador` e não gera linha em `evento_inbox_erros`.
- [ ] `authenticated` não consegue executar a função.

**Como verificar**
```
supabase db reset
npm run teste:banco -- supabase/tests/eventos_tratador_do_sistema.test.sql
```
O teste insere linhas em `evento_inbox` com `eventos_receber` e chama o tratador.
```sql
select has_function_privilege('authenticated', 'eventos_tratador_do_sistema(uuid)', 'execute');  -- false
select sistema, entidade_local, situacao from vinculo_externo order by sincronizado_em desc limit 3;
```

**Não fazer**
- Não criar tarefa direto na tabela `tarefas`: as regras fazem isso.
- Não tratar evento de entrada em função de borda: a `eventos-inbox` é do kit.
- Não alterar `pagamento_exterior.status` para pago sem evento do Finance ou ato de pessoa.

### E289 — Integrar com o Gifts: espelho de produto e NCM, proposta de revisão de NCM e custo importado
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E024, E050, E068, E146, E154, E168, E222, E223, E224, E225, E228, E286, E287
- **Contrato:** borda `sincronizar-produtos-gifts` e variáveis `GIFTS_LEITURA_URL` e `GIFTS_LEITURA_KEY` (`plano/contrato/integracoes.md`, seções 2.5 e 6); tabela `produto` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`) e coluna `ncm.gifts_ncm_id` (`plano/contrato/dados_02_referencia.md`); grupo G06 (`plano/contrato/permissoes.md`); decisão D-06; `pesquisa/08_padroes_do_ecossistema.md`, seções 5.2 e 9.5
- **Arquivos:** `supabase/migrations/<carimbo>_produto_trava_espelho_gifts.sql`, `supabase/rollbacks/<carimbo>_revert_produto_trava_espelho_gifts.sql`, `supabase/functions/sincronizar-produtos-gifts/index.ts`, `supabase/functions/sincronizar-produtos-gifts/schema.ts`, `supabase/functions/sincronizar-produtos-gifts/index.test.ts`, `supabase/functions/sincronizar-produtos-gifts/fixtures/`, `supabase/config.toml`, `supabase/migrations/<carimbo>_cron_sincronizar_produtos_gifts.sql`, `supabase/rollbacks/<carimbo>_revert_cron_sincronizar_produtos_gifts.sql`, `supabase/tests/integracao_gifts.test.sql`, `docs/integracoes/gifts.md`

**O que fazer**

(a) No repositório do Comex
1. Copiar a estrutura de `Promo_Supply_V2:supabase/functions/sincronizar-produtos-gifts/` e adaptar. Declarar `verify_jwt = false` com o comentário de rotina (`x-cron-secret`).
2. Ler o catálogo no Gifts pelas visões feitas para outros sistemas (`v_compras_catalogo`, `v_compras_precos_variante`, `v_compras_precos_faixa`), com `GIFTS_LEITURA_URL` e `GIFTS_LEITURA_KEY`. As colunas dessas visões não estão na pesquisa: fazer uma leitura real, gravar a resposta em `fixtures/` e só então fechar o mapeamento.
3. Para cada produto do catálogo, atualizar ou inserir em `produto` pela chave `gifts_produto_id`, gravando só os campos espelhados: `gifts_produto_id`, `gifts_variante_id`, `sku_promo`, `nome`, `descricao`, `categoria`, `foto_url` e `ncm_id` (pelo código de 8 dígitos em `ncm`).
4. Quando a leitura trouxer o identificador do NCM no Gifts, gravar `ncm.gifts_ncm_id` para o código correspondente.
5. Agendar por migração o job `comex-sincronizar-produtos-gifts`, `0 7 * * *` (4h de Brasília), no padrão da E228, que não o criou; gravar o batimento `sincronizar-produtos-gifts`.
6. Criar a trava dos campos espelhados, pendente desde a E068: gatilho `trg_produto_trava_espelho`, antes de alterar `produto`, que recusa mudança nos campos do passo 3 quando a linha tem `gifts_produto_id` e quem altera não é a sincronização (sessão diferente de `service_role`). Erro com código da série `CX` e a mensagem "Campo do catálogo: altere no Gestão de Produtos.".
7. Escrever `supabase/tests/integracao_gifts.test.sql`: parecer vigente com NCM diferente do espelhado publica `produto.ncm_revisao_proposta`; fechamento publica `importacao.encerrada` com o custo por produto; comprador não altera `nome` de produto espelhado e altera `nome_en`.
8. Escrever `docs/integracoes/gifts.md`: o que o Comex lê, o que propõe, quem decide (D-06) e o texto dos pedidos do bloco (b).

(b) No repositório do Gifts (`Promo_Gifts_V4`)
9. Pedir ao dono a credencial de leitura própria do Comex, limitada às três visões.
10. Abrir PR propondo, no tratador de eventos do Gifts: `produto.ncm_revisao_proposta` vira pendência de revisão para quem cuida do cadastro fiscal; `importacao.encerrada` grava o custo importado por produto. Deixar aberta para o dono.

**Detalhes que não podem faltar**
- Nunca usar chave de serviço do Gifts nem ligação direta entre bancos: só a credencial de leitura própria.
- Sem `GIFTS_LEITURA_URL` ou `GIFTS_LEITURA_KEY`, a função responde `{ ok: true, configurado: false }` e grava o batimento como não configurado. O cadastro de produto do Comex funciona sem o Gifts (nível 0).
- Os campos espelhados só mudam pela sincronização (G06), e a trava do passo 6 garante isso no banco. Os campos de importação do Comex (`nome_en`, `descricao_tecnica_md`, medidas de caixa, marcações de bateria, radiofrequência, alimento e uso infantil, preços) nunca são tocados pela sincronização e seguem editáveis. Ligar um produto do Comex a um do catálogo (preencher `gifts_produto_id` que estava nulo) é permitido a quem edita produto.
- Decisão D-06: o NCM de produto de catálogo é do Gifts. `produto.ncm_id` espelha o do Gifts; a opinião do Comex mora em `classificacao_fiscal_parecer` e vira proposta por evento. O Comex nunca escreve NCM no Gifts.
- Espelho completo, como a cópia `produtos` que o Supply mantém do Gifts: produto novo do catálogo é inserido com `tenant_id` da empresa matriz do grupo (linha ativa de `empresa` com `matriz_id` nulo; havendo mais de uma, a mais antiga), `codigo` gerado pelo gatilho da E168 e o `status` padrão. A função nunca muda `status` de linha que já existe.
- Produto que saiu do catálogo não é apagado nem cancelado no Comex: a função só deixa de atualizá-lo e conta em `ausentes`. Produto do Comex sem `gifts_produto_id` (ainda em estudo) não é tocado.
- Leitura em páginas; cada chamada passa pelo `_shared` de HTTP e grava `integracao_chamada_log` com `destino = 'gifts'`. Resposta: `{ ok, lidos, inseridos, atualizados, sem_mudanca, ausentes, erros }`.
- A frequência desta rotina não está na tabela de rotinas do contrato (ver lacunas).

**Pronto quando**
- [ ] Sem as variáveis, a função responde 200 com `configurado: false` e nenhuma chamada de rede.
- [ ] Com a leitura simulada, um produto novo do catálogo aparece em `produto` com `gifts_produto_id` e os campos espelhados.
- [ ] Rodar duas vezes não duplica produto e conta tudo em `sem_mudanca`.
- [ ] Campo de importação preenchido no Comex continua igual depois da sincronização.
- [ ] Comprador que tenta mudar `nome` de produto espelhado recebe o erro da trava; a sincronização muda sem erro.
- [ ] O teste de banco prova as duas publicações de evento.
- [ ] O pedido de credencial e a PR no Gifts estão abertos e anotados em `PROGRESSO.md`.

**Como verificar**
```
supabase db reset
deno test supabase/functions/sincronizar-produtos-gifts
npm run teste:banco -- supabase/tests/integracao_gifts.test.sql
```
```sql
select count(*) from produto where gifts_produto_id is not null;                    -- igual a "lidos" da última rodada
select job_name, last_status from cron_heartbeats where job_name = 'sincronizar-produtos-gifts';
```

**Não fazer**
- Não criar produto no Gifts nem alterar NCM lá.
- Não copiar preço de venda nem tabela de preço do Gifts para o Comex.
- Não criar a tela de importação do catálogo: é da E439.

### E290 — Integrar com o Finance: empresas, pedido de pagamento em moeda estrangeira, numerário, despesas e a volta do pagamento
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E061, E117, E142, E144, E147, E152, E182, E183, E286, E287, E288
- **Contrato:** seções 5.1, 5.3 e 5.4 de `plano/contrato/integracoes.md`; decisão D-03 (`plano/00_VISAO_E_ARQUITETURA.md`, seção 8); colunas `empresa.finance_empresa_id`, `pagamento_exterior.finance_conta_pagar_id`, `pagamento_exterior.evento_solicitacao_id`, `numerario.finance_conta_pagar_id`, `custo_lancamento.finance_conta_pagar_id` e `nota_fiscal.finance_documento_id`; `pesquisa/08_padroes_do_ecossistema.md`, seções 5.3, 9.4 e 9.11
- **Arquivos:** `supabase/tests/integracao_finance_nivel0.test.sql`, `docs/integracoes/finance.md`, `docs/integracoes/PR_FINANCE.md`

**O que fazer**

(a) No repositório do Comex
1. Escrever em `docs/integracoes/finance.md` as três saídas da decisão D-03, com o que cada uma exige (ver detalhes), e marcar a (c) como a que vale.
2. No mesmo documento, escrever o roteiro da saída (c), passo a passo, para o financeiro: liberar o pagamento no Comex (`liberar_pagamento`, chamada por uma pessoa do financeiro e depois por um diretor diferente: com `alcada_pagamento_usd` em 0, todo pagamento pede a segunda aprovação, decisão D-14); fechar o câmbio e vincular (`vincular_cambio_pagamento`); lançar a conta a pagar à mão no Finance; copiar o identificador da conta para `finance_conta_pagar_id`; anexar o comprovante; registrar o envio por `registrar_envio_pagamento`, que confere a conta de novo e grava `pago_em`; e, depois, a confirmação do fornecedor.
3. Descrever o que digitar no Finance, já que `contas_pagar` não tem coluna de moeda: descrição com o código do pagamento (`PAG-...`) e o nome do favorecido; valor em reais pela taxa do contrato de câmbio; número do documento igual ao código do Comex; moeda, valor em moeda e taxa no campo de observações.
4. Fazer o mesmo roteiro para numerário (`NUM-...`, com o pagamento registrado por `registrar_pagamento_numerario`) e para despesa de parceiro aprovada, que vira `custo_lancamento` realizado.
5. Descrever como preencher `empresa.finance_empresa_id`: o administrador copia o identificador da empresa no Finance, conferindo pelo CNPJ, na tela `/cadastros/empresas`.
6. Escrever `supabase/tests/integracao_finance_nivel0.test.sql`, que prova o ciclo sem nenhum destino ligado (ver "Pronto quando").
7. Escrever `docs/integracoes/PR_FINANCE.md` com a proposta da saída (a).

(b) No repositório do Finance (`Promo_Finance_V2`)
8. Abrir PR ou pedido com `PR_FINANCE.md`: o tratador do Finance passa a aceitar `pagamento_exterior.solicitado` e `numerario.aprovado` de origem `comex`; `pagamento_exterior.suspenso` e `importacao.cancelada` seguram a conta a pagar até chegar novo `pagamento_exterior.solicitado` com sequência maior, e evento atrasado, de sequência menor, é ignorado; favorecido estrangeiro sem CNPJ; valor em moeda estrangeira com taxa; e devolve a conta a pagar e o pagamento por evento que o Comex consiga ligar pelo `comex_pagamento_id`. Deixar aberta para o dono.

**Detalhes que não podem faltar**
- Fato de hoje (pesquisa 08, seção 9.4): o Finance só aceita `pagamento.solicitado` de origem `supply` ou `promo_supply`, exige `supply_pedido_compra_id`, CNPJ do favorecido com 14 dígitos, razão social e CNPJ da empresa pagadora cadastrado. Fornecedor estrangeiro e moeda estrangeira não passam.
- Saída (a), fornecedor estrangeiro direto: evento novo `pagamento_exterior.solicitado` (E285, E286), destino `finance` (E287) e mudança no Finance (passo 8). Fica preparada e desligada.
- Saída (b), favorecido nacional pela cadeia que já existe: vale para trading, despachante e transportadora, que têm CNPJ. Uma pessoa cria o pedido de compra no Supply; o Supply publica `pagamento.solicitado`; o Finance cria a conta a pagar; a volta é `pagamento.efetuado`. O Comex guarda `supply_pedido_compra_id` e `finance_conta_pagar_id` para ligar as pontas (E293, E288). É decisão do dono usar.
- Saída (c), padrão: o Comex registra e o Finance lança à mão. Nenhum destino `finance` ativo; os gatilhos da E286 devolvem `sem_destino_ativo` e nada quebra.
- O Comex aprova e pede; não paga e não dá baixa por conta própria. `pago_em` é informado pelo financeiro com o comprovante, em `registrar_envio_pagamento`, ou vem do Finance por evento.
- Quando o dono ligar a saída (a): gravar o segredo, ativar o destino `finance` e só então tratar o que ficou em `evento_publicacao_falha`. Nunca republicar em bloco: pagamento já lançado à mão pela saída (c) viraria segunda conta a pagar. Republicar só pagamento ainda `liberado`, sem `finance_conta_pagar_id` e sem `pago_em`, e só a última sequência dele; o mesmo vale para numerário `aprovado` sem conta a pagar. Conferir no modelo do kit se `eventos_republicar_sem_destino` aceita escolher o evento; se não aceitar, não usar para estes tipos e relatar.
- Dado bancário do fornecedor não vai ao Finance por evento. Quem paga lê a conta no Comex por `fornecedor_dado_bancario_ler`, com registro em `audit_logs`.
- `finance_conta_pagar_id` só é editado por quem tem papel financeiro ou administrador (G19).

**Pronto quando**
- [ ] O teste de nível 0 passa: liberar um pagamento, com as duas aprovações, e aprovar um numerário, sem destino ativo, funciona e deixa uma linha para cada um em `evento_publicacao_falha` com `motivo = 'sem_destino'`.
- [ ] No mesmo teste, o financeiro grava `finance_conta_pagar_id` e registra o envio por `registrar_envio_pagamento`; o comprador não consegue nenhum dos dois, e `UPDATE` direto de `status` é recusado.
- [ ] Trocar a conta de um pagamento liberado, sem destino ativo, deixa `pagamento_exterior.suspenso` em `evento_publicacao_falha`.
- [ ] `docs/integracoes/finance.md` traz a lista do que pode e do que não pode ser republicado ao ligar o destino.
- [ ] `docs/integracoes/finance.md` descreve as três saídas, marca a (c) como padrão e traz os três roteiros.
- [ ] O ciclo da saída (c) foi executado em homologação por uma pessoa do financeiro e a evidência (código do pagamento e identificador da conta no Finance) está em `PROGRESSO.md`.
- [ ] A PR ou o pedido no Finance está aberto e anotado em `PROGRESSO.md`.
- [ ] Nenhuma tela ou função do Comex exige resposta do Finance para concluir um pagamento.

**Como verificar**
```
supabase db reset
npm run teste:banco -- supabase/tests/integracao_finance_nivel0.test.sql
```
```sql
select codigo, status, finance_conta_pagar_id, evento_solicitacao_id from pagamento_exterior where codigo = '<PAG do teste>';
-- enviado | preenchido à mão | nulo (sem destino ativo)
select tipo, motivo from evento_publicacao_falha where tipo in ('pagamento_exterior.solicitado','numerario.aprovado');
```

**Não fazer**
- Não publicar `pagamento.solicitado` com origem `comex`: o Finance recusa e o tipo é do Supply.
- Não escrever no banco do Finance nem ler o banco dele.
- Não ativar o destino `finance` nesta etapa.

### E291 — Integrar com o Singu: chave do fornecedor nacional e proposta de cadastro do fornecedor estrangeiro
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E024, E063, E071, E095, E096, E286, E287, E288
- **Contrato:** seções 5.2 e 5.3 de `plano/contrato/integracoes.md`; decisão D-04; colunas `importador_nacional.singu_fornecedor_id` (`plano/contrato/dados_04_inteligencia.md`), `parceiro.singu_fornecedor_id` e `parceiro.singu_transportadora_id` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`), `fornecedor_exterior.singu_fornecedor_id` (`plano/contrato/dados_05_sourcing.md`); tabelas `chave_mestra_alvo` e `vinculo_externo`; `pesquisa/08_padroes_do_ecossistema.md`, seções 2.3 e 9.5
- **Arquivos:** `supabase/tests/integracao_singu.test.sql`, `docs/integracoes/singu.md`, `docs/integracoes/PR_SINGU.md`

**O que fazer**

(a) No repositório do Comex
1. Conferir em `chave_mestra_alvo` as declarações da E024: `importador_nacional` → fornecedor; `parceiro` → fornecedor ou transportadora, conforme o tipo. Se faltar alguma, relatar em `PROGRESSO.md`; não corrigir aqui.
2. Escrever `supabase/tests/integracao_singu.test.sql` com três casos: (i) `empresa.criada` com CNPJ de um `importador_cnpj` grava `importador_nacional.singu_fornecedor_id`; (ii) `empresa.atualizada` com CNPJ de um `parceiro` do tipo transportadora grava `singu_transportadora_id`; (iii) passar um `fornecedor_exterior` para `homologado` chama a publicação de `fornecedor_exterior.homologado` com a chave certa.
3. Escrever `docs/integracoes/singu.md`: o cadastro do fornecedor estrangeiro mora no Comex (D-04); o Comex guarda só a chave do Singu para quem é cadastro de lá; o que o Comex recebe e o que propõe.
4. No mesmo documento, descrever o preenchimento manual, que vale enquanto a rota não liga: quem cadastra copia a chave do Singu para o importador ou o parceiro, conferindo pelo CNPJ.
5. Escrever `docs/integracoes/PR_SINGU.md` com a proposta do bloco (b).

(b) No repositório do Singu (`Singu_V2`)
6. Abrir PR ou pedido: tratar `fornecedor_exterior.homologado` criando ou localizando o fornecedor estrangeiro no mestre (cadastro sem CNPJ) e devolvendo a chave por `empresa.criada` com `comex_fornecedor_id` entre os `ids`; e cadastrar o Comex como destino de `empresa.criada` e `empresa.atualizada`. Deixar aberta para o dono.

**Detalhes que não podem faltar**
- Hoje o Singu não tem evento nem fluxo para pedir cadastro de fornecedor novo, e o "busca ou cria por CNPJ" está marcado como a construir (pesquisa 08, seção 9.5). Por isso a proposta de cadastro é nível 2 e fica desligada.
- O Comex nunca copia cadastro do Singu: guarda a chave. Nome, endereço e situação de importador e de parceiro continuam vindo do conector de CNPJ (E241) e do que a pessoa digita.
- `fornecedor_exterior.singu_fornecedor_id` só é preenchido quando o Singu devolver a chave. Enquanto isso fica nulo, e nada no Comex depende dele.
- CNPJ: comparar só os 14 caracteres, sem máscara, aceitando alfanumérico.
- Mais de um cadastro do Comex com o mesmo CNPJ (matriz e filial em `importador_cnpj`): gravar a chave no importador dono daquele CNPJ e registrar o vínculo em `vinculo_externo` com `situacao = 'ok'`. CNPJ que não casa com ninguém: o tratador devolve `sem_vinculo` e não cria cadastro.
- Evento do Singu nunca cria importador nem parceiro no Comex.
- Sem o destino `singu` ativo, homologar um fornecedor funciona e o fato fica em `evento_publicacao_falha`.

**Pronto quando**
- [ ] Os três casos do teste passam.
- [ ] Evento com CNPJ desconhecido devolve `sem_vinculo` e não insere nada em `importador_nacional` nem em `parceiro`.
- [ ] Homologar fornecedor sem destino ativo não dá erro.
- [ ] `docs/integracoes/singu.md` e `PR_SINGU.md` existem.
- [ ] A PR ou o pedido no Singu está aberto e anotado em `PROGRESSO.md`.

**Como verificar**
```
supabase db reset
npm run teste:banco -- supabase/tests/integracao_singu.test.sql
```
```sql
select entidade, tabela from chave_mestra_alvo where tabela in ('importador_nacional','parceiro','produto','empresa');
select count(*) from fornecedor_exterior where singu_fornecedor_id is not null;   -- 0 enquanto a rota não liga
```

**Não fazer**
- Não ler o banco do Singu nem chamar a função `external-data` dele: não há credencial no contrato.
- Não criar fornecedor no Singu por conta própria.
- Não mudar o tratador da E288 nesta etapa; se o teste achar defeito, corrigir na E288 e relatar.

### E292 — Integrar com o Estoki: chegada prevista e espelho do recebimento conferido
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E033, E117, E134, E179, E286, E287, E288
- **Contrato:** seções 5.2 e 5.3 de `plano/contrato/integracoes.md`; decisão D-07; tabelas `recebimento` e `recebimento_item` (`plano/contrato/dados_07_logistica.md`); chave `recebimento_modo` de `configuracao_sistema`; tela `/recebimentos/:id` (`plano/contrato/telas_1_acesso_inicio_processos.md`); `pesquisa/08_padroes_do_ecossistema.md`, seção 9.5 (Estoki)
- **Arquivos:** `supabase/tests/integracao_estoki.test.sql`, `docs/integracoes/estoki.md`, `docs/integracoes/PR_ESTOKI.md`

**O que fazer**

(a) No repositório do Comex
1. Conferir que a chave `recebimento_modo` existe em `configuracao_sistema` com o valor inicial `comex` (lançado no Comex; carga da E033). Valores aceitos: `comex` e `estoki`.
2. Escrever `supabase/tests/integracao_estoki.test.sql` com os casos de "Pronto quando".
3. Escrever `docs/integracoes/estoki.md`: o que o Comex avisa (chegada prevista e desembaraço), o que recebe (recebimento conferido), a regra do pedido espelhado e como o dono troca `recebimento_modo`.
4. No mesmo documento, escrever a regra de decisão por processo: `recebimento_modo = 'comex'`, ou processo sem pedido com `supply_pedido_compra_id`, o recebimento é lançado no Comex (`recebimento.origem = 'manual'`); `recebimento_modo = 'estoki'` e processo com pedido espelhado, a tela mostra o que o Estoki conferiu, só leitura, salvo a conferência por item de processo com mais de um item.
5. Escrever `docs/integracoes/PR_ESTOKI.md` com a proposta do bloco (b).

(b) No repositório do Estoki (`Estoki_V2`)
6. Abrir PR ou pedido: tratar `importacao.chegada_prevista` criando ou atualizando o lote previsto dos itens que trazem `sku`, `importacao.desembaracada` como aviso de retirada próxima e `importacao.cancelada` tirando o lote previsto; e cadastrar o Comex como destino de `recebimento.conferido`. Deixar aberta para o dono.

**Detalhes que não podem faltar**
- Decisão D-07: até a integração ligar, o recebimento é lançado no Comex. Depois, o Comex vira espelho do Estoki.
- `recebimento.conferido` exige `supply_pedido_compra_id` no contrato do kit. Sem pedido espelhado no Supply (E293), o evento não tem como chegar, e o recebimento daquela importação é lançado no Comex, qualquer que seja o `recebimento_modo`.
- O Estoki só cria lote previsto do item que traz `sku`: o gatilho da E286 manda `sku` com `produto.sku_promo`. Item sem código de catálogo vai sem `sku` e não vira lote lá.
- O evento do Estoki traz só o total (`volumes_recebidos`, `quantidade_recebida`, `com_divergencia`): com um item só no processo, o tratador grava esse item e fecha por `confirmar_recebimento` (E179); com mais de um, o recebimento fica em `em_conferencia` e a conferência item a item é feita no Comex.
- Recebimento manual já concluído nunca é sobrescrito pelo evento (regra da E288).
- Chegada prevista que muda de novo publica outro evento, com sequência maior e a data nova na chave; o Estoki atualiza o mesmo lote.
- Trocar `recebimento_modo` para `estoki` é ato do dono, depois do teste de rota aprovado nos dois sentidos. Não trocar em carga nem em migração.

**Pronto quando**
- [ ] Com `recebimento_modo = 'comex'`, o usuário assistente cria e conclui um recebimento com itens, e nada é publicado para o Estoki além dos dois avisos da E286.
- [ ] Evento `recebimento.conferido` de processo com pedido espelhado grava o espelho com `origem = 'estoki'`, com `recebimento_modo = 'estoki'`.
- [ ] Evento de pedido que o Comex não conhece devolve `sem_vinculo` e não cria recebimento.
- [ ] Mudar `eta` além da tolerância gera `importacao.chegada_prevista` com `sku` nos itens de catálogo.
- [ ] `docs/integracoes/estoki.md` traz a regra de decisão por processo.
- [ ] A PR ou o pedido no Estoki está aberto e anotado em `PROGRESSO.md`.

**Como verificar**
```
supabase db reset
npm run teste:banco -- supabase/tests/integracao_estoki.test.sql
```
```sql
select valor from configuracao_sistema where chave = 'recebimento_modo';                 -- "comex"
select origem, status, estoki_recebimento_id from recebimento order by created_at desc limit 2;
```

**Não fazer**
- Não publicar `compra.emitida`: é do Supply.
- Não esconder a conferência manual da tela enquanto `recebimento_modo` for `comex`: a tela é da E374.
- Não criar entrada de estoque no Comex: estoque é do Estoki.

### E293 — Integrar com Supply, Loggi e Zapp: pedido espelhado, coleta rodoviária e avisos
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E117, E133, E269, E285, E287, E288
- **Contrato:** seções 5.1, 5.2 e 5.4 de `plano/contrato/integracoes.md`; decisão D-05; coluna `pedido_exterior.supply_pedido_compra_id` (`plano/contrato/dados_06_processo.md`); tabela `transporte_interno` (`plano/contrato/dados_07_logistica.md`); `pesquisa/08_padroes_do_ecossistema.md`, seções 5.1, 9.2, 9.5 e 9.11
- **Arquivos:** `supabase/tests/integracao_supply.test.sql`, `docs/integracoes/supply.md`, `docs/integracoes/loggi.md`, `docs/integracoes/zapp.md`

**O que fazer**

(a) No repositório do Comex
1. Supply: escrever em `docs/integracoes/supply.md` que o pedido de importação é do Comex (D-05) e que o espelho no Supply é opcional e manual: uma pessoa cria o pedido de compra no Supply, para o favorecido nacional (trading, despachante ou transportadora), e copia o identificador para `pedido_exterior.supply_pedido_compra_id`.
2. No mesmo documento, listar o que o espelho destrava: pagamento pela cadeia que já existe (saída (b) da E290), `recebimento.conferido` (E292) e coleta pelo Loggi.
3. Escrever `supabase/tests/integracao_supply.test.sql`: o comprador grava `supply_pedido_compra_id` em um pedido; o leitor não grava; com a chave gravada, o tratador da E288 acha o processo de um `recebimento.conferido`.
4. Loggi: escrever em `docs/integracoes/loggi.md` que o transporte do porto ao armazém é registrado em `transporte_interno` à mão (nível 0) e que o pedido de coleta ao Loggi é o evento `compra.coleta_autorizada`, do Supply: só existe para importação com pedido espelhado, e quem autoriza a coleta é uma pessoa no Supply.
5. Zapp: completar `docs/integracoes/zapp.md` (criado na E269) com as duas vias: aviso direto a colaborador e grupo pela função `external-send-message` (E269) e aviso de robô de tarefa pelo evento `tarefa.aviso`, com o destino `zapp` cadastrado e desligado na E287.
6. Registrar em `docs/integracoes/rotas.md` (E287) a situação das três ligações.

(b) Em outro repositório
7. Zapp (`Zapp_Web_V2`): confirmar que o pedido da E269 (cadastro de `promo_comex` em `external_projects`) está aberto e acrescentar o cadastro do Comex como origem de `tarefa.aviso`.
8. Loggi (`Loggi_Flow_V2`) e kit: abrir pedido para o Comex ser destino de `coleta.realizada`, o que permitiria espelhar a coleta em `transporte_interno`. Deixar para o dono; nada no Comex depende disso.
9. Supply (`Promo_Supply_V2`): nenhum código. Registrar no pedido que fornecedor estrangeiro só entra lá como fornecedor eventual, sem CNPJ.

**Detalhes que não podem faltar**
- Não existe evento nem função para outro sistema criar pedido no Supply, cotar ou contratar frete rodoviário, nem frete internacional (pesquisa 08, seções 9.5 e 9.11). Por isso o espelho do pedido e o transporte interno são manuais, e isso é o nível 0.
- O Comex não publica `compra.emitida`, `pagamento.solicitado` nem `compra.coleta_autorizada`: são tipos do Supply.
- No barramento o Comex é `comex`; no Zapp o projeto é `promo_comex`, como o Supply usa `supply` e `promo_supply`.
- Conversa com terceiro continua sem envio automático: link do Zapp para telefone brasileiro e texto para copiar para estrangeiro (E269).
- Os eventos `conversa.aberta` e `mensagem.status`, que o Zapp devolve, não têm tratamento no contrato do tratador: chegam e ficam como `sem_tratador`.
- `supply_pedido_compra_id` é editado por comprador, coordenador e administrador (G14). Não criar restrição de unicidade: o contrato não pede.
- `transporte_interno` nunca é preenchido por evento nesta fase.

**Pronto quando**
- [ ] O teste do Supply passa nos três casos.
- [ ] `docs/integracoes/supply.md`, `loggi.md` e `zapp.md` dizem, para cada ligação, o que é manual hoje, o que depende de outro sistema e de qual pedido.
- [ ] `docs/integracoes/rotas.md` mostra `zapp` como cadastrado e desligado e Loggi como pendente.
- [ ] Os pedidos no Zapp e no Loggi estão abertos e anotados em `PROGRESSO.md`.
- [ ] Busca no código do Comex por `compra.emitida`, `pagamento.solicitado` e `compra.coleta_autorizada` não acha nenhuma publicação.

**Como verificar**
```
supabase db reset
npm run teste:banco -- supabase/tests/integracao_supply.test.sql
grep -rn "compra.emitida\|compra.coleta_autorizada" supabase/migrations supabase/functions --include=*.sql --include=*.ts | grep -v "_shared/promo-tarefas"   # nenhuma linha
```
```sql
select codigo, supply_pedido_compra_id from pedido_exterior where supply_pedido_compra_id is not null;  -- o pedido do teste
```

**Não fazer**
- Não criar pedido no Supply por chamada de API ou por escrita no banco dele.
- Não chamar a função de cotação por e-mail do Loggi: é interna de lá.
- Não ativar o destino `zapp`.

### E294 — Criar as regras de tarefa do Comex e o painel de saúde das integrações
- **Fase:** F18 · **Tipo:** integracao
- **Depende de:** E023, E216, E227, E228, E285, E286, E287, E288
- **Contrato:** tabela `regras_tarefa` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); seção 5.3 de `plano/contrato/integracoes.md` (evento próprio acionando regra própria); borda `saude` (seção 2.1); telas `/tarefas` e `/config/integracoes`; `plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2; `pesquisa/08_padroes_do_ecossistema.md`, seções 3.2, 4.2, 4.3 e 9.2
- **Arquivos:** `supabase/migrations/<carimbo>_regras_tarefa_comex.sql`, `supabase/rollbacks/<carimbo>_revert_regras_tarefa_comex.sql`, `supabase/tests/regras_tarefa_comex.test.sql`, `supabase/migrations/<carimbo>_cron_teste_rota_diario.sql`, `supabase/rollbacks/<carimbo>_revert_cron_teste_rota_diario.sql`, `supabase/functions/saude/index.ts`, `supabase/functions/saude/schema.ts`, `supabase/functions/saude/index.test.ts`, `docs/integracoes/tarefas.md`

**O que fazer**

(a) No repositório do Comex
1. Ler o formato real de uma regra na semente do molde, `Promo_Supply_V2:supabase/migrations/20261222120000_promo_tarefas_supply_compras.sql`, e no modelo de tarefas em `supabase/promo-tarefas/`: como se escrevem `condicao`, `responsavel`, `checklist_modelo`, `conclusao`, `evento_conclusao` e `condicao_conclusao`.
2. Criar a migração que insere em `regras_tarefa` as dez regras da tabela abaixo, com `sistema = 'comex'`, `quadro_id` e `time_id` do quadro "Importação" (o de `sistema = 'comex'` e `slug = 'importacao'`, da E023), `ativa = true` e `chave_regra` igual a `comex_etapa_<código>`, sem duplicar ao rodar de novo.
3. Em cada regra: `evento` conforme a tabela; `condicao` filtrando `etapa_codigo`; `titulo_modelo` com o código do processo e o nome da etapa; `responsavel` do tipo campo, apontando para o campo da tabela; `prazo_horas_corridas` igual ao prazo da tabela vezes 24, porque os prazos do manual são em dias corridos; `checklist_modelo` com os itens obrigatórios da etapa no manual, seção 2; `chave_negocio` igual a `importacao:{comex_processo_id}:etapa:{etapa_codigo}:{sequencia}`.
4. Fechamento sozinho: `evento_conclusao = 'importacao.etapa_alterada'` com `condicao_conclusao` em que `etapa_anterior_codigo` é a etapa da regra. A tarefa fecha quando o processo sai da etapa. `importacao.cancelada` também fecha as tarefas abertas do processo: ler no modelo do kit se a regra aceita um segundo evento de conclusão ou se há função própria para cancelar tarefa por chave de negócio, e usar o que existir. Se não existir, abrir pedido no kit e relatar: não fechar tarefa por `UPDATE` direto.
5. Escrever `supabase/tests/regras_tarefa_comex.test.sql`: chamar `tarefas_processar_evento` com um evento `importacao.etapa_alterada` para `sinal` e conferir a tarefa criada, o responsável, o checklist e a chave de idempotência; repetir e conferir que não duplica; mandar o evento de saída e conferir que a tarefa fecha.
6. Criar a migração do teste de rota diário: `cron.schedule('comex-teste-rota-diario', '15 9 * * *', $$select eventos_rota_testar('comex')$$)`, com o nome `comex-teste-rota-diario`, sem duplicar se o kit já agendou.
7. Acrescentar à resposta detalhada da função `saude` (E227; `POST` de administrador) o bloco `integracoes` descrito nos detalhes.
8. Escrever `docs/integracoes/tarefas.md`: a tabela das regras, como ligar e desligar uma regra e como ler o bloco `integracoes`.

(b) Em outro repositório
9. Nenhum. As regras pertencem ao sistema que recebe a tarefa, que aqui é o próprio Comex. Se o formato do kit não permitir algo desta etapa, abrir pedido no repositório do kit e deixar para o dono.

| Etapa (`etapa_codigo`) | Evento | Campo do responsável | Prazo |
| --- | --- | --- | --- |
| `planejamento` | `importacao.aberta` | `comprador_colaborador_id` | 7 dias |
| `cotacao` | `importacao.etapa_alterada` | `comprador_colaborador_id` | 14 dias |
| `pedido` | `importacao.etapa_alterada` | `comprador_colaborador_id` | 5 dias |
| `sinal` | `importacao.etapa_alterada` | `financeiro_colaborador_id` | 3 dias |
| `producao` | `importacao.etapa_alterada` | `comprador_colaborador_id` | sem prazo fixo |
| `inspecao` | `importacao.etapa_alterada` | `comprador_colaborador_id` | 5 dias |
| `embarque` | `importacao.etapa_alterada` | `comprador_colaborador_id` | 10 dias |
| `transito` | `importacao.etapa_alterada` | `financeiro_colaborador_id` | sem prazo fixo |
| `recebimento` | `importacao.etapa_alterada` | `responsavel_colaborador_id` | 2 dias |
| `encerramento` | `importacao.etapa_alterada` | `financeiro_colaborador_id` | 15 dias |

**Detalhes que não podem faltar**
- As etapas `chegada`, `despacho`, `liberacao` e `transporte` são executadas por despachante, agente de carga e transportadora, que não têm tarefa no quadro. Não ganham regra: são acompanhadas pelos alertas do manual, seção 5 (`CARGA_SEM_DECLARACAO`, `DECLARACAO_SEM_DESEMBARACO`, `DESEMBARACO_SEM_RETIRADA`, `FREE_TIME_VENCENDO`).
- A regra é acionada pelo destino `comex_tarefas`, que aponta para a própria `tarefas-inbox` (E287). Não chamar `tarefas_processar_evento` de dentro dos gatilhos da E286.
- `responsavel_id` de tarefa é a pessoa do Departamento Pessoal. Se o evento vier sem o campo (usuário sem vínculo em `acesso_usuario`), vale o comportamento do kit para responsável vago; não inventar pessoa.
- Retrocesso: voltar para uma etapa gera `sequencia` nova e, portanto, tarefa nova. É o esperado. A regra de `planejamento` nasce de `importacao.aberta`; não criar segunda regra de `planejamento` por `importacao.etapa_alterada`, para não duplicar na abertura.
- Etapas sem prazo fixo no manual (`producao` e `transito`, que dependem do pedido e da rota) ficam sem prazo na regra; o atraso delas é coberto pelos alertas `PRODUCAO_ATRASADA` e `ETA_MUDOU`.
- Responsável de cada regra: o primeiro papel interno citado em "Quem faz" no manual, seção 2; em `recebimento`, que é do estoque, o responsável do processo. O Kanban de processos continua sendo o da própria entidade (`processo_importacao`); o quadro do kit guarda só as tarefas que as etapas geram.
- Bloco `integracoes` da função `saude`, lido com o cliente de serviço: as linhas das visões do kit `evento_fila_saude`, `evento_fila_motivos`, `evento_rota_saude`, `evento_rota_entrada` e `evento_inbox_sem_tratador`, como vierem; a contagem de `evento_publicacao_falha` ainda não republicada, por tipo e motivo; os tipos de `contratos_produzidos` sem destino ativo; `vinculo_externo` por sistema e situação; `webhook_events` das últimas 24 horas por origem e status; erros de `integracao_chamada_log` das últimas 24 horas por destino; a lista `eventos_mortos` (até 100, com `outbox_id`, tipo, destino, tentativas, motivo e data), que a tela usa para chamar `reenviar_evento`; e, para cada variável do barramento, só se está configurada.
- O bloco não devolve corpo de evento, segredo nem endereço com credencial. O `GET` público de `saude` continua devolvendo só `ok` e a versão. A tela `/config/integracoes` lê esse bloco (E454); reenviar evento morto é a função do banco `reenviar_evento(outbox_id)` (E192), só do administrador.

**Pronto quando**
- [ ] `regras_tarefa` tem dez regras ativas com `sistema = 'comex'`, uma por linha da tabela.
- [ ] O evento de entrada em `sinal` cria uma tarefa no quadro "Importação", com o financeiro como responsável e o checklist da etapa.
- [ ] O mesmo evento duas vezes cria uma tarefa só.
- [ ] O evento de saída de `sinal` fecha a tarefa.
- [ ] `importacao.cancelada` fecha a tarefa aberta do processo, ou o pedido ao kit está anotado em `PROGRESSO.md`.
- [ ] Evento de entrada em `despacho` não cria tarefa.
- [ ] `cron.job` tem `comex-teste-rota-diario` uma única vez.
- [ ] `POST` em `saude` como administrador devolve o bloco `integracoes`; como comprador, 403; nenhum valor de segredo na resposta.

**Como verificar**
```
supabase db reset
npm run teste:banco -- supabase/tests/regras_tarefa_comex.test.sql
deno test supabase/functions/saude
```
```sql
select chave_regra, evento, ativa from regras_tarefa where sistema = 'comex' order by chave_regra;  -- 10 linhas
select jobname, schedule from cron.job where jobname = 'comex-teste-rota-diario';                         -- 15 9 * * *
```
Roteiro de ponta a ponta no banco local: mover um processo para `sinal` pela função `mover_processo_etapa`, chamar `eventos-despachante` com o `x-cron-secret` e abrir a tela `/tarefas` (quando a E326 existir) ou consultar `select titulo, status from tarefas where sistema = 'comex' order by created_at desc limit 1;`.

**Não fazer**
- Não editar a cópia do kit nem as funções `tarefas_*`.
- Não criar tarefa por `INSERT` direto nem por função nova.
- Não chamar `tarefas_regras_semear('comex')`: as regras prontas do kit são da cadeia de compra nacional; as do Comex são as dez desta etapa.
- Não criar a tela `/config/integracoes`: é da E454. Não criar a tela `/tarefas`: é da E326.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E285: o contrato (seção 5.3) dá nome, momento, chave e destino de cada tipo proposto, mas não os campos de `ids` e `dados`. Os campos desta etapa são proposta do plano e passam a valer só com a aprovação da PR no kit.
- E286: o contrato não diz o valor de `contratos_produzidos.dono` (nome curto ou nome do repositório) nem o nome das funções de gatilho; a etapa usou `Promo_Comex_V1` e o padrão do molde, `publicar_<fato>()`.
- E287: o contrato não dá nome ao destino que aponta para a própria `tarefas-inbox`; a etapa usou `comex_tarefas`, ao lado do destino de laço `comex` criado na E022. Os `ref` dos projetos de Estoki, Singu, Loggi e Zapp não estão na pesquisa. O teste de rota diário, exigido pela adoção do kit, não está na tabela de rotinas (seção 3).
- E288: os campos de `pagamento.efetuado`, `pagamento.estornado`, `empresa.criada` e `empresa.atualizada` não estão na pesquisa; a etapa manda ler a cópia compilada do kit. O contrato não tem tratamento para `conversa.aberta`, `mensagem.status` e `coleta.realizada`.
- E288 e E293: `vinculo_externo` é gravada "só por função" (grupo G26), mas não há função no contrato para uma pessoa registrar à mão o vínculo de um numerário ou de um custo com um registro de outro sistema.
- E289: o contrato não lista quais campos de `produto` são espelhados do Gifts; a etapa adotou `gifts_produto_id`, `gifts_variante_id`, `sku_promo`, `nome`, `descricao`, `categoria`, `foto_url` e `ncm_id`. Também não diz se o espelho traz o catálogo inteiro ou só os produtos já ligados, a qual empresa (`tenant_id`) pertence o produto espelhado nem com que `status` ele nasce; a etapa adotou catálogo inteiro, empresa matriz e `status` padrão. A trava dos campos espelhados (observação do grupo G06) não tem gatilho nem função nomeados no contrato; a etapa criou `trg_produto_trava_espelho`. A frequência de `sincronizar-produtos-gifts` não está na tabela de rotinas. As colunas das visões do Gifts não estão na pesquisa.
- E290: o contrato não diz como `empresa.finance_empresa_id` é preenchido (não há evento nem credencial de leitura do Finance); a etapa adotou preenchimento manual.
- E293: não há evento no kit para espelhar o pedido do Comex no Supply, pedir coleta rodoviária a partir do Comex nem trazer a situação da coleta do Loggi; tudo isso fica manual.
- E294: o formato de `condicao`, `responsavel`, `checklist_modelo` e `condicao_conclusao` de `regras_tarefa` não está na pesquisa; a etapa manda copiar da semente do molde. Também não está na pesquisa se uma regra aceita dois eventos de conclusão.
