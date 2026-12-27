# F02 — Banco: tabelas transversais

Objetivo: criar os recursos que todos os módulos usam: parâmetros do sistema, exceção de exportação, link público, anexo, comentário, atividade, etiquetas, visões salvas, preferências, vínculo com outros sistemas e registro de chamadas externas, mais dois geradores (constantes de domínio e dicionário de dados). Precisa da F01 pronta: padrão de migração, base multiempresa, perfis, funções de autorização e matriz de permissões. No fim, anexar arquivo, comentar, etiquetar e registrar atividade funcionam no banco para qualquer entidade. Para conferir a fase inteira: `npx supabase db reset && npm run verificar` termina com código 0, e `node scripts/verificar-contrato.mjs --tipo=tabela | head -1` mostra `tabela: 49 de 187 prontas`.

Contrato desta fase: `plano/contrato/dados_01_base_e_transversais.md` (parte B), `plano/contrato/dados_00_convencoes.md`, `plano/contrato/permissoes.md` (grupos G10, G13, G15, G24, G25 e G26) e `plano/contrato/fks_tardias.md`. Apoio criado na F01: `docs/banco/padrao_de_migracao.md`, `docs/banco/modelos/`, `docs/banco/matriz_de_permissoes.md` e `docs/banco/testes_de_banco.md`.

### E033 — Criar configuracao_sistema, com os parâmetros iniciais, e excecao_exportacao
- **Fase:** F02 · **Tipo:** banco
- **Depende de:** E017, E019, E025
- **Contrato:** tabelas `configuracao_sistema` e `excecao_exportacao` (`plano/contrato/dados_01_base_e_transversais.md`, parte B); grupos G10 e G26 de `plano/contrato/permissoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_configuracao_sistema.sql`, `supabase/migrations/<carimbo>_excecao_exportacao.sql`, as duas reversões em `supabase/rollbacks/`, `supabase/tests/configuracao_sistema.test.sql`, `supabase/tests/excecao_exportacao.test.sql`, `src/integrations/supabase/types.ts`

**O que fazer**
1. Crie a migração `configuracao_sistema` a partir de `docs/banco/modelos/migracao.sql`: tabela `[PADRAO]` com as colunas do contrato, o `CHECK` de `tipo_valor` e a restrição única `uq_configuracao_sistema_tenant_chave` em (`tenant_id`, `chave`).
2. Políticas do grupo G10: `configuracao_sistema_leitura` (os sete papéis); `configuracao_sistema_insercao` e `configuracao_sistema_alteracao` com a expressão `comex_pode_configurar() and (editavel_por <> 'admin' or comex_papel_em(array['admin']::app_role[]))`, em `using` e em `with check`. Sem `delete`.
3. Crie `comex_configuracao_inicial(p_tenant_id uuid) returns integer` (`security definer`, sem execução para `anon` e `authenticated`): insere as 14 chaves da tabela abaixo com `on conflict do nothing` e devolve quantas inseriu.
4. Crie o gatilho `trg_tenants_configuracao_inicial` (`after insert` em `tenants`), cuja função de gatilho (`security definer`) chama `comex_configuracao_inicial(new.id)`, e rode a função uma vez para cada empresa que já existir.
5. Crie a migração `excecao_exportacao`: tabela `[PADRAO]` com as colunas do contrato, `ck_excecao_exportacao_prazo` (`valida_ate > valida_de`) e o índice em (`usuario_id`, `valida_ate`).
6. Políticas do grupo G26: leitura para `coordinator`, `diretor` e `admin`; inserção e alteração para `admin` e `diretor`. Sem `delete`.
7. Crie o gatilho `trg_excecao_exportacao_revogacao` (`before update`): preencher `revogada_em` exige administrador e grava `revogada_por` com o usuário; linha já revogada não muda; `usuario_id` e `escopo` não mudam depois de criados.
8. Escreva as provas, as reversões e os testes; rode `npx supabase db reset`, `npm run teste:banco` e `npm run gerar:tipos`.

**Detalhes que não podem faltar**
- Chaves iniciais, todas com `editavel_por = 'admin'`. Os padrões são os de `plano/contrato/regras_complementares.md`; as chaves que só estão no bloco da tabela entram com valor de partida e "a conferir com o dono" na `descricao`:

| Chave | `tipo_valor` | Valor | O que a `descricao` diz |
| --- | --- | --- | --- |
| `empresa_padrao_rotinas` | texto | id da empresa mais antiga do grupo | Empresa em nome de quem as rotinas gravam (a matriz importadora) |
| `recebimento_modo` | texto | `"comex"` | `comex` lança aqui; `estoki` só espelha (decisão D-07) |
| `link_publico_processo_ativo` | booleano | `false` | Decisão D-08 |
| `link_publico_despesa_ativo` | booleano | `false` | Decisão D-08 |
| `alcada_pagamento_usd` | numero | `0` | Segunda aprovação de diretor no pagamento ao exterior: 0 = em todo pagamento; valor positivo = só acima dele; vazio = nunca (decisão D-14) |
| `radar_margem_seguranca_pct` | numero | `5` | Aviso antes do limite do Radar |
| `tolerancia_eta_dias` | numero | `2` | Alerta `ETA_MUDOU` |
| `margem_erro_cenarios_pct` | numero | `3` | Comparador: diferença menor é empate |
| `teto_ia_usd_mes` | numero | `0` | Consumo de IA por mês; 0 = IA desligada |
| `estado_sede` | texto | `null` | Sigla do estado da sede; a conferir com o dono |
| `moeda_padrao` | texto | `"USD"` | A conferir com o dono |
| `tolerancia_conferencia_peso_pct` | numero | `0` | A conferir com o dono |
| `tolerancia_conferencia_valor_pct` | numero | `0` | A conferir com o dono |
| `remetente_email` | texto | `null` | A conferir com o dono |

- `alcada_pagamento_usd` nasce `0`, e nunca `null`: zero exige a segunda aprovação em todo pagamento ao exterior, e `null` a desligaria. Não confunda com `teto_ia_usd_mes`, em que zero quer dizer desligado.
- `empresa_padrao_rotinas` guarda o `id` de `tenants` em texto e tem o mesmo valor em todas as empresas do grupo: `comex_configuracao_inicial` copia o valor já gravado em outra empresa do mesmo `organization_id`; não havendo, usa a empresa de menor `created_at` do grupo. O dono confirma qual é a matriz na E498.
- Parâmetro não é cancelado: muda de valor. Exceção de exportação não é cancelada: é revogada (`revogada_em`). Por isso nenhuma das duas tabelas recebe as colunas de cancelamento da seção 3 das convenções; registre na PR.
- `valor` é `jsonb` obrigatório: "sem valor" é o `null` do JSON, não `NULL` do SQL.
- `excecao_exportacao.evidencia_anexo_id` nasce sem chave estrangeira: `anexo` só existe na E035 e a restrição entra na E167 (`plano/contrato/fks_tardias.md`).
- Exceção vigente é a linha com `revogada_em` nulo e a data atual entre `valida_de` e `valida_ate`. A tabela nasce vazia: nenhum botão de exportar aparece no sistema (decisão D-09). `autorizada_por` é o nome do dono que autorizou.
- Regra de gatilho desta tabela (campo que não muda, vínculo inválido, linha já encerrada) levanta `22023` com mensagem em português; falta de papel, `42501`. Código `CX` é só das funções de `plano/contrato/codigos_de_erro.md`.
- Casos de `configuracao_sistema`: empresa nova recebe as 14 chaves; `alcada_pagamento_usd` nasce `0` e não `null`; a segunda empresa do grupo recebe a mesma `empresa_padrao_rotinas` da primeira; chave repetida na mesma empresa levanta `23505`; `tipo_valor` fora da lista levanta `23514`; coordenador altera 0 linhas em chave de `admin`; comprador que insere recebe `42501`; leitor lê as 14.
- Casos de `excecao_exportacao`: administrador e diretor criam; comprador recebe `42501`; `valida_ate` menor ou igual a `valida_de` levanta `23514`; diretor não revoga; administrador revoga e `revogada_por` é preenchido; `delete` é negado a todos.

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato, na ordem, mais as colunas padrão.
- [ ] Toda empresa existente e toda empresa nova tem as 14 chaves, com os valores da tabela.
- [ ] `excecao_exportacao` está vazia e não tem chave estrangeira em `evidencia_anexo_id`.
- [ ] `authenticated` não tem `delete` em nenhuma das duas.
- [ ] Os dois testes passam com todos os casos listados.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from configuracao_sistema c join tenants t on t.id = c.tenant_id group by t.id;` → `14` por empresa. Consulta: `select distinct valor from configuracao_sistema where chave = 'alcada_pagamento_usd';` → `0`. Consulta: `select count(*) from pg_constraint where conrelid = 'public.excecao_exportacao'::regclass and contype = 'f' and conname like '%anexo%';` → `0`.

**Não fazer**
- Não criar `usuario_pode_exportar` (E192) nem a função de borda `exportar-relatorio` (E289).
- Não criar chave de parâmetro fora das 14 nomeadas no contrato.
- Não criar a tela de parâmetros (E460).

### E034 — Criar link_publico (token com hash, validade e revogação)
- **Fase:** F02 · **Tipo:** banco
- **Depende de:** E017, E019, E025
- **Contrato:** tabela `link_publico` e domínio `tipo_link_publico` (`plano/contrato/dados_01_base_e_transversais.md`, parte B); grupo G26 de `plano/contrato/permissoes.md`; seção 10 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_link_publico.sql`, `supabase/rollbacks/<carimbo>_revert_link_publico.sql`, `supabase/tests/link_publico.test.sql`, `src/integrations/supabase/types.ts`

**O que fazer**
1. Crie a migração `link_publico` a partir do modelo: tabela `[PADRAO]` com as colunas do contrato, na ordem.
2. Restrições: `ck_link_publico_tipo` com os quatro valores do domínio (`cotacao`, `pedido`, `processo`, `despesa`); `ck_link_publico_entidade_tipo` com os quatro tipos do comentário do contrato (`rfq_convite`, `pedido_exterior`, `processo_importacao`, `parceiro`); `uq_link_publico_token_hash`; `ck_link_publico_expira` (`expira_em > created_at`).
3. Índices: `idx_link_publico_entidade` em (`entidade_tipo`, `entidade_id`) e o de `tenant_id`.
4. Privilégios, depois de `revoke all` dos três papéis: `authenticated` recebe só `select`; `service_role`, `all`; `anon`, nada.
5. Políticas do grupo G26: `tenant_isolation_link_publico`; `link_publico_leitura` para `coordinator`, `diretor` e `admin`, e ainda para quem criou o link (`or created_by = (select auth.uid())`). Nenhuma política de inserção nem de alteração: criar é só por `criar_link_publico` e revogar é só por `revogar_link_publico` (E192), chamada por quem criou o link, por coordenador ou por administrador.
6. Crie o gatilho `trg_link_publico_revogacao` (`before update`), que vale também dentro da função de revogar: quando há usuário na sessão, só `revogado_em` e `revogado_por` podem mudar, `revogado_por` recebe o usuário e link já revogado não muda.
7. Escreva a prova, a reversão e o teste; rode `npx supabase db reset`, `npm run teste:banco` e `npm run gerar:tipos`.

**Detalhes que não podem faltar**
- O token nunca é gravado: a tabela guarda só `token_hash`, o HMAC-SHA256 do token com o segredo `LINK_PUBLICO_PEPPER`, que fica no cofre do banco (E029). Quem gera o token, calcula o hash e devolve o token uma única vez é `criar_link_publico` (E192); quem confere e conta o acesso é `validar_link_publico` (E192). O gatilho do passo 6 deixa passar a atualização de `acessos` e `ultimo_acesso_em` feita sem usuário na sessão, que é como essas funções rodam.
- `processo_id` não tem chave estrangeira no contrato: fica sem. Serve à despesa de parceiro em um processo.
- `expira_em` é obrigatório: não existe link sem prazo. Link vigente é o que tem `revogado_em` nulo e `expira_em` no futuro.
- Nada é apagado: link é revogado, com `revogado_em` e `revogado_por`. Sem `delete` para `authenticated`. Regra de gatilho desta tabela (campo que não muda, vínculo inválido, linha já encerrada) levanta `22023` com mensagem em português; falta de papel, `42501`. Código `CX` é só das funções de `plano/contrato/codigos_de_erro.md`.
- A tabela aceita os quatro tipos. Os tipos `processo` e `despesa` (links para parceiro) nascem desligados por decisão do dono (D-08); quem recusa a criação enquanto estiverem desligados é a função da E192, não esta tabela.
- `idioma` tem padrão `pt`; as telas públicas existem em português, inglês e chinês.
- Comprador cria link pela função e lê só os links que ele criou; todos os links da empresa, só coordenador, diretor e administrador (`plano/contrato/regras_complementares.md`, "Exceções e listas"). `created_by` guarda quem criou.
- Casos do teste: como `service_role`, inserir um link válido; administrador lê; administrador que insere ou altera direto recebe `42501`; com usuário na sessão e o papel do dono do banco (como roda a função da E192), gravar `revogado_em` preenche `revogado_por`, e mudar `expira_em` levanta `22023`; `tipo` fora do domínio e `entidade_tipo` fora da lista levantam `23514`; `token_hash` repetido levanta `23505`; leitor lê 0 linhas; comprador lê o link que ele criou e não lê o de outro; administrador de outro grupo lê 0 linhas; `anon` recebe `42501`.

**Pronto quando**
- [ ] A tabela existe com as colunas do contrato e as quatro restrições do passo 2.
- [ ] Não existe política de escrita e `authenticated` não tem `insert`, `update` nem `delete`.
- [ ] A coluna `token_hash` é única e não há coluna que guarde o token.
- [ ] O teste passa com todos os casos listados.
- [ ] `types.ts` foi regenerado e commitado.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select has_table_privilege('authenticated', 'public.link_publico', 'INSERT'), has_table_privilege('anon', 'public.link_publico', 'SELECT');` → `f | f`. Consulta: `select count(*) from pg_policies where tablename = 'link_publico';` → `2`.

**Não fazer**
- Não criar `criar_link_publico`, `validar_link_publico` nem `revogar_link_publico` (E192).
- Não criar função de borda nem tela pública (E286 a E288, E462, E463).
- Não calcular hash nem ler `LINK_PUBLICO_PEPPER` aqui: é da E192.

### E035 — Criar anexo, com versão, hash e ligação a qualquer entidade
- **Fase:** F02 · **Tipo:** banco
- **Depende de:** E017, E019, E025, E030, E034
- **Contrato:** tabela `anexo` (`plano/contrato/dados_01_base_e_transversais.md`, parte B); grupo G24 de `plano/contrato/permissoes.md`, com a observação sobre G08 e G19; seções 7 e 9 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_anexo.sql`, `supabase/rollbacks/<carimbo>_revert_anexo.sql`, `supabase/tests/anexo.test.sql`, `src/integrations/supabase/types.ts`

**O que fazer**
1. Crie a migração `anexo` a partir do modelo: tabela `[PADRAO]` com as 16 colunas do contrato, na ordem, mais `cancelado_por uuid` e `motivo_cancelamento text` (seção 3 das convenções: o bloco do contrato traz só `cancelado_em`). `substitui_id` aponta para `anexo`; `enviado_por_link_id` aponta para `link_publico` (já existe: a chave estrangeira nasce aqui).
2. Restrições: `ck_anexo_bucket` (os cinco buckets); `ck_anexo_caminho_empresa` (`caminho like tenant_id::text || '/%'`); `ck_anexo_tamanho` (`tamanho_bytes > 0`); `ck_anexo_hash` (64 caracteres hexadecimais minúsculos); `ck_anexo_entidade_tipo` (nome de tabela em minúsculas com sublinhado); `uq_anexo_bucket_caminho`; `ck_anexo_cancelamento` (`cancelado_em is null or nullif(btrim(motivo_cancelamento), '') is not null`).
3. Índices: `idx_anexo_entidade` em (`entidade_tipo`, `entidade_id`), mais `tenant_id`, `substitui_id` e `enviado_por_link_id`.
4. Gatilho `trg_anexo_versao` (`before insert`): com `substitui_id` preenchido, exige que o anexo substituído seja da mesma entidade e grava `versao` como a versão dele mais 1; com usuário na sessão e `enviado_por` nulo, grava o usuário.
5. Gatilho `trg_anexo_protecao` (`before update`): não deixa mudar `bucket`, `caminho`, `nome_arquivo`, `tipo_mime`, `tamanho_bytes`, `hash_sha256`, `entidade_tipo`, `entidade_id`, `versao` nem `substitui_id`; preencher `cancelado_em` só é permitido a quem enviou, a coordenador e a administrador, e grava `cancelado_por` com o usuário. Quem cancela o próprio envio sem escrever motivo recebe o texto "Removido por quem enviou"; os outros precisam informar o motivo.
6. `grant` de `select`, `insert` e `update` para `authenticated`; `all` para `service_role`.
7. Políticas: `tenant_isolation_anexo`, `anexo_leitura`, `anexo_insercao` e `anexo_alteracao`, com as regras do item abaixo.
8. Escreva a prova, a reversão e o teste; rode `npx supabase db reset`, `npm run teste:banco` e `npm run gerar:tipos`.

**Detalhes que não podem faltar**
- O arquivo fica no Storage; a linha guarda bucket, caminho, tamanho e hash. Formato do caminho: `<tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>`.
- Leitura (G24): os sete papéis. Exceções: anexo com `entidade_tipo = 'fornecedor_dado_bancario'` só para `comex_ve_dado_bancario()`; anexo de tabela do grupo G19 (`pagamento_exterior`, `contrato_cambio`, `contrato_cambio_vinculo`, `cotacao_cambio_instituicao`, `exposicao_cambial`, `numerario`, `prestacao_contas`, `despesa_parceiro`, `custo_lancamento`, `custo_rateio`, `fechamento_processo`) só para `comex_ve_financeiro()`. Forma do `using`: `comex_papel_em(<sete papéis>) and case when entidade_tipo = 'fornecedor_dado_bancario' then comex_ve_dado_bancario() when entidade_tipo in (<tabelas do G19>) then comex_ve_financeiro() else true end`.
- Escrita (G24): todos menos leitor, com `enviado_por` igual ao usuário. Exceções: `fornecedor_dado_bancario` e tabelas do G19 exigem `comex_edita_financeiro()`; em `custo_lancamento` e `despesa_parceiro`, comprador e coordenador também gravam.
- Anexo nunca muda de entidade (`plano/contrato/regras_complementares.md`, "Exceções e listas"). Quando o registro ainda não existe, quem envia gera antes o id que ele terá e usa esse id em `entidade_id`: por isso não há chave estrangeira nem conferência de que a entidade já existe.
- Versão nova é linha nova com `substitui_id`; a linha antiga não é alterada nem cancelada por isso.
- Cancelar é preencher `cancelado_em` e o motivo. O arquivo no Storage não é removido. As visões e telas filtram `cancelado_em is null`. Regra de gatilho desta tabela (campo que não muda, vínculo inválido, linha já encerrada) levanta `22023` com mensagem em português; falta de papel, `42501`. Código `CX` é só das funções de `plano/contrato/codigos_de_erro.md`.
- Tipos e tamanho aceitos: PDF, JPG, PNG, WEBP, XLSX e DOCX, até 20 MB (`plano/contrato/regras_complementares.md`). O tamanho é conferido pelo bucket (E030) e o tipo por quem recebe o arquivo; não crie `CHECK` de tipo.
- `compartilhavel` nasce falso: só anexo marcado como verdadeiro pode aparecer em link público.
- Arquivo recebido por link público é gravado por função de borda com `service_role`, com `enviado_por_link_id` preenchido e `enviado_por` nulo.
- Casos do teste: comprador anexa a um processo e lê; versão 2 com `substitui_id` recebe `versao = 2`; substituir anexo de outra entidade dá erro; leitor que insere recebe `42501`; `bucket` fora da lista e caminho com `tenant_id` de outra empresa levantam `23514`; par bucket e caminho repetido levanta `23505`; assistente não lê anexo de `fornecedor_dado_bancario` nem de `contrato_cambio`; comprador não cancela anexo de outro; coordenador cancela com motivo e `cancelado_por` é preenchido; coordenador sem motivo recebe `23514`; quem enviou cancela sem motivo e o texto padrão é gravado; alterar `hash_sha256` dá erro; usuário de outro grupo lê 0 linhas.

**Pronto quando**
- [ ] A tabela tem as 16 colunas do contrato e as sete restrições do passo 2.
- [ ] A chave estrangeira de `enviado_por_link_id` para `link_publico` existe.
- [ ] As quatro políticas existem e `authenticated` não tem `delete`.
- [ ] O teste passa com todos os casos listados.
- [ ] `types.ts` foi regenerado e commitado.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from information_schema.columns where table_name = 'anexo' and table_schema = 'public';` → `24` (16 do contrato, 2 de cancelamento e 6 padrão). Consulta: `select count(*) from pg_policies where tablename = 'anexo';` → `4`.

**Não fazer**
- Não criar política de Storage (E204) nem componente de envio (E314).
- Não criar a chave estrangeira de `excecao_exportacao.evidencia_anexo_id` (E167).
- Não criar `delete` nem rotina que remova arquivo.

### E036 — Criar comentario e atividade
- **Fase:** F02 · **Tipo:** banco
- **Depende de:** E017, E019, E025, E027
- **Contrato:** tabelas `comentario` e `atividade`, domínios `tipo_atividade` e `origem_atividade` (`plano/contrato/dados_01_base_e_transversais.md`, parte B); grupos G24 e G15 de `plano/contrato/permissoes.md`; seção 8 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_comentario.sql`, `supabase/migrations/<carimbo>_atividade.sql`, as duas reversões em `supabase/rollbacks/`, `supabase/tests/comentario.test.sql`, `supabase/tests/atividade.test.sql`, `src/integrations/supabase/types.ts`

**O que fazer**
1. Crie a migração `comentario` a partir do modelo: tabela `[PADRAO]` com as colunas do contrato, mais `cancelado_por uuid` e `motivo_cancelamento text` (seção 3 das convenções); `respondendo_a_id` aponta para `comentario`.
2. Em `comentario`: `ck_comentario_cancelamento` (`cancelado_em is null or nullif(btrim(motivo_cancelamento), '') is not null`); `ck_comentario_texto` (texto não vazio depois de `btrim`); `ck_comentario_entidade_tipo` (nome de tabela em minúsculas com sublinhado); `idx_comentario_entidade` em (`entidade_tipo`, `entidade_id`, `created_at`).
3. Gatilho `trg_comentario_autoria` (`before insert`): grava `autor_id` com o usuário da sessão; resposta tem de ser a comentário da mesma entidade e não cancelado.
4. Gatilho `trg_comentario_protecao` (`before update`): só o autor muda `texto` e `mencoes`, e a mudança grava `editado_em`; `autor_id`, `entidade_tipo`, `entidade_id` e `respondendo_a_id` não mudam; preencher `cancelado_em` só é permitido ao autor, a coordenador e a administrador, e grava `cancelado_por`; o autor que não escreve motivo recebe o texto "Removido pelo autor", os outros precisam informar; comentário cancelado não muda.
5. Gatilho `trg_comentario_mencao` (`after insert or update of mencoes`), com a função `comentario_notificar_mencoes()` (`security definer`, `set search_path = public, pg_temp`, sem execução para `anon` e `authenticated`): cria uma linha em `notifications` (E027) para cada pessoa citada em `mencoes`. Na alteração, só para quem não estava na lista antiga.
6. Políticas de `comentario` (G24): restritiva de empresa; leitura para os sete papéis; inserção e alteração para todos menos leitor, com `autor_id` igual ao usuário na inserção. Sem `delete`.
7. Crie a migração `atividade`: tabela `[SEM PADRAO]` com `id uuid` (padrão `gen_random_uuid()`), `tenant_id uuid not null` apontando para `tenants`, e as colunas do contrato. Sem `created_at`, `updated_at`, `created_by` e `updated_by`.
8. Em `atividade`: `ck_atividade_tipo` com os 18 valores de `tipo_atividade`; `ck_atividade_origem` com os 7 de `origem_atividade` e padrão `tela`; os dois índices do contrato, com `ocorrido_em desc`; gatilho `a_fill_tenant_id`; gatilho `trg_atividade_somente_insercao` (`before update or delete`), que levanta exceção.
9. Privilégios em `atividade`, depois de `revoke all` dos três papéis: `authenticated` só `select`; `service_role` só `select` e `insert`. Políticas (G15): restritiva de empresa e leitura para os sete papéis.
10. Escreva as provas, as reversões e os testes; rode `npx supabase db reset`, `npm run teste:banco` e `npm run gerar:tipos`.

**Detalhes que não podem faltar**
- `atividade` é a linha do tempo de negócio e só aceita inserção, para todos, inclusive `service_role`. Quem grava é `registrar_atividade` (E169) e os gatilhos das tabelas principais; não há política de escrita.
- `atividade.processo_id` não tem chave estrangeira no contrato: fica sem.
- `titulo` e `detalhe` de `atividade` são lidos por todos os papéis da empresa: escreva no comentário das colunas que valor financeiro e dado bancário não entram ali. `ator_id` é o usuário; `ator_externo` é o nome do contato quando a ação veio por link público.
- Os valores dos dois domínios são copiados do contrato para o `CHECK`, na mesma ordem. Não redigite de memória.
- Cancelar comentário é preencher `cancelado_em` e o motivo; o texto continua no banco. Regra de gatilho desta tabela (campo que não muda, vínculo inválido, linha já encerrada) levanta `22023` com mensagem em português; falta de papel, `42501`. Código `CX` é só das funções de `plano/contrato/codigos_de_erro.md`.
- Menção: não avisa o próprio autor, nem quem não é do mesmo grupo de empresas (`profiles.current_organization_id`), nem duas vezes a mesma pessoa. A notificação leva título, quem comentou e a entidade (`entidade_tipo` e `entidade_id`), nas colunas que a E027 copiou do molde; não leva o texto do comentário. O envio por e-mail ou WhatsApp é da E268; o campo de citar pessoa é da E315. A publicação no Realtime é da E126.
- Casos de `comentario`: assistente comenta e responde; comentário que cita duas pessoas do grupo cria duas notificações; citar a si mesmo ou alguém de outro grupo não cria nenhuma; editar acrescentando uma terceira pessoa cria só a dela; leitor recebe `42501`; texto só com espaços levanta `23514`; resposta a comentário de outra entidade dá erro; outro usuário não altera o texto; comprador não cancela comentário alheio; coordenador cancela com motivo, e sem motivo recebe `23514`; o autor cancela sem motivo e o texto padrão é gravado; usuário de outro grupo lê 0 linhas.
- Casos de `atividade`: como `authenticated`, inserir levanta `42501`; `service_role` insere; `update` e `delete` falham até para `service_role`; `tipo` fora do domínio levanta `23514`; sem `origem`, o valor é `tela`; leitor lê as do próprio grupo e 0 do outro.

**Pronto quando**
- [ ] `comentario` tem as colunas do contrato, as padrão, `cancelado_por` e `motivo_cancelamento`; `atividade` tem só `id`, `tenant_id` e as colunas do contrato.
- [ ] `authenticated` não tem `insert`, `update` nem `delete` em `atividade`.
- [ ] Citar uma pessoa em `mencoes` cria a notificação dela, uma vez só.
- [ ] Os `CHECK` de `tipo` e `origem` têm 18 e 7 valores.
- [ ] Os dois testes passam com todos os casos listados.
- [ ] `types.ts` foi regenerado e commitado.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'atividade';` → `12`. Consulta: `select has_table_privilege('authenticated', 'public.atividade', 'INSERT'), has_table_privilege('service_role', 'public.atividade', 'UPDATE');` → `f | f`.

**Não fazer**
- Não criar `registrar_atividade` nem gatilho de atividade em outra tabela (E169).
- Não criar componente de comentário nem linha do tempo (E315).

### E037 — Criar etiqueta, etiqueta_vinculo, visao_salva e preferencia_usuario
- **Fase:** F02 · **Tipo:** banco
- **Depende de:** E017, E019, E025
- **Contrato:** tabelas `etiqueta`, `etiqueta_vinculo`, `visao_salva` e `preferencia_usuario` (`plano/contrato/dados_01_base_e_transversais.md`, parte B); grupos G10, G24 e G25 de `plano/contrato/permissoes.md`
- **Arquivos:** `supabase/migrations/<carimbo>_etiquetas.sql`, `supabase/migrations/<carimbo>_preferencias_usuario.sql`, as duas reversões em `supabase/rollbacks/`, `supabase/tests/etiquetas.test.sql`, `supabase/tests/preferencias_usuario.test.sql`, `src/integrations/supabase/types.ts`

**O que fazer**
1. Migração `etiquetas`, tabela `etiqueta` (`[PADRAO]`): colunas do contrato; `ck_etiqueta_escopo` (`processo`, `fornecedor`, `produto`, `geral`; padrão `geral`); `uq_etiqueta_tenant_escopo_nome`; as três colunas de cancelamento da seção 3 das convenções, com `ck_etiqueta_cancelamento` (motivo obrigatório).
2. Políticas de `etiqueta` (G10): leitura para os sete papéis; inserção e alteração para `comex_pode_configurar()`, com `cancelado_em is null or comex_papel_em(array['admin']::app_role[])` no `using` e no `with check`: só administrador cancela. Sem `delete`.
3. Na mesma migração, tabela `etiqueta_vinculo` (`[PADRAO]`): `etiqueta_id` aponta para `etiqueta`; `uq_etiqueta_vinculo` em (`etiqueta_id`, `entidade_tipo`, `entidade_id`); `idx_etiqueta_vinculo_entidade` em (`entidade_tipo`, `entidade_id`).
4. Gatilho `trg_etiqueta_vinculo_escopo` (`before insert`): a etiqueta tem de ser da mesma empresa; etiqueta de escopo `processo` só liga a `processo_importacao`, `fornecedor` só a `fornecedor_exterior`, `produto` só a `produto`; `geral` liga a qualquer entidade.
5. Políticas de `etiqueta_vinculo` (G24): leitura para os sete papéis; inserção, alteração e exclusão (`etiqueta_vinculo_exclusao`, `for delete`) para todos menos leitor, com `grant` de `delete` para `authenticated`. Tirar a etiqueta é apagar o vínculo.
6. Migração `preferencias_usuario`, tabela `visao_salva` (`[PADRAO]`): colunas do contrato; `uq_visao_salva_usuario_tela_nome`; gatilho `trg_visao_salva_padrao` (`before insert or update`), que na inserção grava `usuario_id` com o usuário da sessão, não deixa trocar `usuario_id` depois e, quando `padrao` é verdadeiro, desmarca as outras visões padrão do mesmo usuário na mesma tela.
7. Na mesma migração, tabela `preferencia_usuario` (`[PADRAO]`): colunas do contrato; `uq_preferencia_usuario_usuario_chave`.
8. Políticas do grupo G25: em `visao_salva`, leitura com `usuario_id = (select auth.uid()) or compartilhada`; inserção, alteração e exclusão só da própria linha. Em `preferencia_usuario`, as quatro operações só na própria linha. Nas duas, `grant` de `select`, `insert`, `update` e `delete` para `authenticated`.
9. Escreva as provas, as reversões e os testes; rode `npx supabase db reset`, `npm run teste:banco` e `npm run gerar:tipos`.

**Detalhes que não podem faltar**
- `etiqueta_vinculo`, `visao_salva` e `preferencia_usuario` são as únicas tabelas desta fase com `delete` físico, porque `plano/contrato/permissoes.md` (G24 e G25) permite. `etiqueta` não tem `delete`: etiqueta criada por engano é cancelada.
- A política restritiva de empresa vale nas quatro tabelas. Visão compartilhada é lida por todos do mesmo grupo, mas só o dono altera ou apaga.
- `visao_salva.tela` guarda a rota da tela (começa com `/`); `filtros`, `colunas` e `ordenacao` são `jsonb` com os padrões do contrato (`{}`, `[]`, `[]`).
- `preferencia_usuario.chave` é texto livre (exemplos do contrato: `tema`, `densidade`, `visao_inicial_processos`, `resumo_diario_hora`); o front grava com `upsert` pela restrição única.
- A cor da etiqueta é texto; a validação do formato fica no formulário (E316). Regra de gatilho desta tabela (campo que não muda, vínculo inválido, linha já encerrada) levanta `22023` com mensagem em português; falta de papel, `42501`. Código `CX` é só das funções de `plano/contrato/codigos_de_erro.md`.
- Casos de `etiquetas`: coordenador cria etiqueta; comprador recebe `42501`; nome repetido no mesmo escopo levanta `23505`; comprador etiqueta um processo; leitor recebe `42501`; vínculo repetido levanta `23505`; etiqueta de escopo `fornecedor` ligada a `processo_importacao` dá erro; assistente apaga um vínculo; leitor que tenta apagar atinge 0 linhas; coordenador que cancela etiqueta recebe `42501` e administrador cancela com motivo; `delete` em `etiqueta` levanta `42501`.
- Casos de `preferencias_usuario`: usuário A cria visão privada e B não a lê; visão compartilhada de A é lida por B, que não a altera (0 linhas); marcar a segunda visão como padrão desmarca a primeira; A apaga a própria visão; A grava e lê a própria preferência; B não lê a de A; chave repetida levanta `23505`.

**Pronto quando**
- [ ] As quatro tabelas existem com as colunas do contrato mais as padrão; `etiqueta` tem também as de cancelamento.
- [ ] `authenticated` tem `delete` só em `etiqueta_vinculo`, `visao_salva` e `preferencia_usuario`.
- [ ] As restrições únicas dos passos 1, 3, 6 e 7 existem.
- [ ] Os dois testes passam com todos os casos listados.
- [ ] `types.ts` foi regenerado e commitado.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select string_agg(c.relname, ',' order by c.relname) from pg_class c where c.relname in ('etiqueta','etiqueta_vinculo','visao_salva','preferencia_usuario') and has_table_privilege('authenticated', c.oid, 'DELETE');` → `etiqueta_vinculo,preferencia_usuario,visao_salva`.

**Não fazer**
- Não criar os componentes de etiqueta, visão salva e preferência (E316).
- Não criar chave estrangeira de `entidade_id`: a referência é polimórfica.
- Não carregar etiquetas de exemplo (os dados de demonstração são da E220).

### E038 — Criar o gerador de constantes de domínio: lê os domínios do contrato e grava src/dominio/valores.ts
- **Fase:** F02 · **Tipo:** infra
- **Depende de:** E004, E008, E009
- **Contrato:** blocos `### dominio:` de `plano/contrato/*.md`; seção 4 de `plano/contrato/dados_00_convencoes.md`
- **Arquivos:** `scripts/gerar-dominios.mjs`, `scripts/gerar-dominios.test.mjs`, `src/dominio/valores.ts`, `supabase/functions/_shared/dominio_valores.ts`, `deno.json`

**O que fazer**
1. Substitua o arquivo provisório `scripts/gerar-dominios.mjs`. Exporte `lerDominios(pasta)` e `gerarCodigo(dominios)`.
2. `lerDominios` percorre `plano/contrato/*.md` em ordem de nome. Para cada linha `### dominio: <nome>`, pega a primeira linha não vazia seguinte, separa por `|` e tira os espaços de cada valor.
3. Valide: nome e valores no formato `^[a-z][a-z0-9_]*$`; nenhum valor repetido dentro do domínio; nenhum domínio definido duas vezes. Erro sai com código 1 e cita arquivo e domínio.
4. `gerarCodigo` produz, para cada domínio, na ordem do contrato: `export const <NOME_EM_MAIUSCULAS> = [ ... ] as const;` (um valor por linha, na ordem do contrato) e `export type <NomeEmPascal> = (typeof <NOME_EM_MAIUSCULAS>)[number];`.
5. No fim do arquivo gerado: `export const DOMINIOS = { <nome>: <NOME_EM_MAIUSCULAS>, ... } as const;`, `export type NomeDominio = keyof typeof DOMINIOS;` e a função `ehValorDe(dominio, valor)`, que devolve verdadeiro se o valor pertence ao domínio.
6. O script grava o mesmo conteúdo em `src/dominio/valores.ts` e em `supabase/functions/_shared/dominio_valores.ts` (cópia para o Deno), com a primeira linha `// Gerado por scripts/gerar-dominios.mjs a partir de plano/contrato. Não editar à mão.`
7. Com `--conferir`, não grava: compara os dois arquivos com o que geraria e sai com 1 se algum diferir.
8. Acrescente `supabase/functions/_shared/dominio_valores.ts` ao `exclude` de `fmt` em `deno.json`, escreva o teste e rode `npm run gerar:dominios`.

**Detalhes que não podem faltar**
- Na revisão do plano, o contrato tinha 100 domínios e 724 valores, cada domínio em uma linha só, distribuídos em dez arquivos (`dados_01` a `dados_10`). O script imprime ao final `<n> domínios, <m> valores`; `<n>` tem de ser igual ao total que `validar_plano.py` imprime.
- A legenda `CK dom(x)` de `dados_02_referencia.md` não é domínio: só conta bloco que começa com `### dominio:`.
- As listas embutidas em coluna (`CK in ('a','b')`) não viram constante: o gerador cobre só os domínios nomeados.
- O arquivo gerado não importa nada: só assim serve ao front e ao Deno sem mudança.
- Front e funções de borda importam os valores daqui e nunca redigitam uma lista. Os rótulos de tela de cada valor ficam em `src/locales/pt/dominios.json`, criado na E320.
- A saída é determinística: rodar duas vezes não muda nenhum byte.
- A integração contínua já chama `npm run gerar:dominios -- --conferir` (E011): contrato alterado sem regenerar reprova a PR.
- Casos do teste, com uma pasta de contrato de mentira: domínio simples; dois arquivos em ordem; valor repetido (erro); domínio repetido (erro); valor com maiúscula (erro); bloco que não é domínio é ignorado. E, sobre o contrato real: `TIPO_ATIVIDADE` tem 18 valores, `ORIGEM_ATIVIDADE` 7, `TIPO_LINK_PUBLICO` 4 e `SISTEMA_EXTERNO` 11.

**Pronto quando**
- [ ] `npm run gerar:dominios` imprime `100 domínios, 724 valores`, ou os totais atuais do contrato, com o número de domínios igual ao de `validar_plano.py`.
- [ ] `npm run gerar:dominios -- --conferir` sai com 0 logo depois de gerar e com 1 se um valor for trocado à mão no arquivo gerado.
- [ ] `src/dominio/valores.ts` e a cópia do Deno são idênticos.
- [ ] `npm run typecheck`, `npm run lint` e `deno task verificar` continuam verdes.
- [ ] O teste passa com os casos listados.

**Como verificar**
`npm run gerar:dominios && npm run gerar:dominios -- --conferir; echo $?` → `0`. `grep -c '^export const [A-Z_0-9]* = \[' src/dominio/valores.ts` → o mesmo número de domínios. `diff src/dominio/valores.ts supabase/functions/_shared/dominio_valores.ts` → sem diferença. `npm run test -- scripts/gerar-dominios.test.mjs` → todos passam.

**Não fazer**
- Não criar `src/locales/pt/dominios.json` (E320).
- Não gerar SQL nem alterar `CHECK` de tabela a partir deste script.
- Não editar à mão os arquivos gerados nem o contrato.

### E039 — Criar vinculo_externo e integracao_chamada_log
- **Fase:** F02 · **Tipo:** banco
- **Depende de:** E017, E019, E025
- **Contrato:** tabelas `vinculo_externo` e `integracao_chamada_log`, domínio `sistema_externo` (`plano/contrato/dados_01_base_e_transversais.md`, parte B); grupos G26 e G13 de `plano/contrato/permissoes.md`; `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_vinculo_externo.sql`, `supabase/migrations/<carimbo>_integracao_chamada_log.sql`, as duas reversões em `supabase/rollbacks/`, `supabase/tests/vinculo_externo.test.sql`, `supabase/tests/integracao_chamada_log.test.sql`, `src/integrations/supabase/types.ts`

**O que fazer**
1. Crie a migração `vinculo_externo` a partir do modelo: tabela `[PADRAO]` com as colunas do contrato.
2. Restrições: `ck_vinculo_externo_sistema` com os 11 valores de `sistema_externo`; `ck_vinculo_externo_direcao` (`envia`, `recebe`, `ambos`); `ck_vinculo_externo_situacao` (`ok`, `pendente`, `erro`, `divergente`; padrão `pendente`); `uq_vinculo_externo_local` em (`sistema`, `entidade_local`, `id_local`); `idx_vinculo_externo_externo` em (`sistema`, `entidade_externa`, `id_externo`).
3. Privilégios e políticas do grupo G26, depois de `revoke all` de `anon` e de `authenticated`: `authenticated` só `select`; `tenant_isolation_vinculo_externo`; `vinculo_externo_leitura` para `coordinator`, `diretor` e `admin`. Nenhuma política de escrita: grava só por função.
4. Crie a migração `integracao_chamada_log`: tabela `[SEM PADRAO]` com `id uuid` (padrão `gen_random_uuid()`) e as colunas do contrato. Sem `tenant_id` e sem colunas de autoria.
5. Em `integracao_chamada_log`: `tentativa` com padrão 1; `ocorrido_em` com padrão `now()`; `idx_integracao_chamada_log_destino` em (`destino`, `ocorrido_em desc`); `idx_integracao_chamada_log_correlacao` em (`correlacao_id`).
6. `integracao_chamada_log` é infraestrutura (G13): RLS ligada, nenhuma política, `revoke all` dos três papéis e `grant` de `select` e `insert` só para `service_role`. Nada para `authenticated` nem `anon`.
7. Escreva as provas, as reversões e os testes; rode `npx supabase db reset`, `npm run teste:banco` e `npm run gerar:tipos`.

**Detalhes que não podem faltar**
- `integracao_chamada_log.execucao_id` nasce sem chave estrangeira: `fonte_execucao` só existe na E092 e a restrição entra na E167 (`plano/contrato/fks_tardias.md`).
- `vinculo_externo.ultimo_evento_id` e `id_externo` não têm chave estrangeira: apontam para registro do barramento ou de outro sistema. `id_externo` é texto porque a chave do outro sistema pode não ser `uuid`.
- `vinculo_externo` é gravado só por função: não recebe colunas de cancelamento (seção 3 das convenções).
- `vinculo_externo` só é usado quando a chave do sistema dono não cabe em coluna própria (`gifts_produto_id`, `singu_fornecedor_id` e as demais continuam em coluna da tabela de negócio).
- O registro de chamadas nunca guarda corpo de requisição com dado sensível nem cabeçalho de autenticação. `url_sem_segredo` é a URL já sem chave, token ou senha na consulta. Escreva essa regra no comentário da tabela e da coluna; quem limpa a URL antes de gravar é o módulo `_shared` da E223.
- Quem grava no registro são as funções de borda, com `service_role`; quem grava em `vinculo_externo` são as funções de integração da F18. O registro cresce sem parar: linha com mais de 180 dias é apagada por `rotina_limpar_infra` (E191), que roda como dona da tabela; aqui não há rotina de limpeza nem `grant` de `delete`.
- Os 11 valores de `sistema_externo` são copiados do contrato, na ordem.
- Casos de `vinculo_externo`: `service_role` insere e a `situacao` nasce `pendente`; `sistema` ou `direcao` fora da lista levantam `23514`; trio (`sistema`, `entidade_local`, `id_local`) repetido levanta `23505`; comprador lê 0 linhas; administrador lê as do próprio grupo; `authenticated` que insere recebe `42501`.
- Casos de `integracao_chamada_log`: `authenticated` que lê recebe `42501`; `service_role` insere e lê; `tentativa` nasce 1; a tabela não tem coluna `tenant_id`; não há chave estrangeira em `execucao_id`.

**Pronto quando**
- [ ] As duas tabelas existem com as colunas do contrato, na ordem.
- [ ] `integracao_chamada_log` tem RLS ligada, zero políticas e nenhum privilégio para `authenticated`.
- [ ] `vinculo_externo` tem duas políticas (restritiva e leitura) e nenhuma de escrita.
- [ ] Os dois testes passam com todos os casos listados.
- [ ] `node scripts/verificar-contrato.mjs --tipo=tabela | head -1` mostra `tabela: 49 de 187 prontas`.

**Como verificar**
`npx supabase db reset && npm run teste:banco` → verde. Consulta: `select count(*) from pg_policies where tablename = 'integracao_chamada_log';` → `0`. Consulta: `select has_table_privilege('authenticated', 'public.integracao_chamada_log', 'SELECT');` → `f`. Consulta: `select count(*) from pg_constraint where conrelid = 'public.integracao_chamada_log'::regclass and contype = 'f';` → `0`.

**Não fazer**
- Não criar a chave estrangeira de `execucao_id` (E167).
- Não criar visão nem função para a tela `/config/integracoes` ler estas tabelas (E461 e etapas de função).
- Não criar o módulo de registro de chamadas (E223).

### E040 — Criar o gerador de fks_tardias.md e do dicionário de dados a partir do contrato
- **Fase:** F02 · **Tipo:** infra
- **Depende de:** E008, E025
- **Contrato:** `plano/contrato/fks_tardias.md`; blocos `### tabela:` e `### dominio:` de `plano/contrato/*.md`; legenda das colunas no início de `plano/contrato/dados_02_referencia.md`
- **Arquivos:** `scripts/gerar-dicionario.mjs`, `scripts/gerar-dicionario.test.mjs`, `docs/banco/dicionario.md`

**O que fazer**
1. Confira as chaves tardias: rode `python3 plano/ferramentas/validar_plano.py --gerar-fks` e depois `git diff --exit-code plano/contrato/fks_tardias.md`. O gerador dessa lista já existe: é esse script. O resultado esperado é nenhuma diferença, com a última linha do arquivo dizendo `Total: 33 restrições.`
2. Se houver diferença, o contrato ou o roteiro mudou depois da geração: commite o arquivo regenerado nesta PR, explique na PR qual mudança causou a diferença e registre em "Achados" de `PROGRESSO.md` as etapas de tabela já concluídas que a mudança atinge.
3. Crie `scripts/gerar-dicionario.mjs`, que lê o contrato e grava `docs/banco/dicionario.md`. Reaproveite a leitura de grupos de `scripts/gerar-matriz-permissoes.mjs` (E025).
4. Estrutura do dicionário: topo com "Gerado por `scripts/gerar-dicionario.mjs`. Não editar à mão." e os totais; depois, por arquivo do contrato, uma seção por tabela com: descrição, marca de colunas padrão (`[PADRAO]`, `[PADRAO SEM TENANT]` ou `[SEM PADRAO]`), grupo de permissões e a tabela de colunas (nome, tipo, obrigatória, padrão, restrição ou domínio, aponta para, comentário); depois as linhas de índice e de unicidade; no fim, os domínios com seus valores.
5. Leitura de cada linha de coluna: primeiro termo é o nome, segundo é o tipo; `NN`, `UQ`, `FK→<tabela>`, `DF=<valor>`, `CK dom(<domínio>)` e `CK in (...)` viram as colunas correspondentes; o que vem depois de `--` é o comentário. Linhas que começam com `IDX` ou `UQ (` são índices e restrições da tabela, separados por `·`.
6. Coluna que está em `plano/contrato/fks_tardias.md` aparece como "aponta para `<tabela>` (tardia, E167)".
7. Com `--conferir`, o script não grava: compara e sai com 1 se o arquivo estiver desatualizado.
8. Escreva o teste, gere o dicionário e commite.

**Detalhes que não podem faltar**
- Tabela do molde ou do kit não tem bloco de colunas no contrato: no dicionário ela aparece com a frase de origem do contrato e a nota "estrutura da origem".
- Recebem `[PADRAO SEM TENANT]` as tabelas de `dados_02_referencia.md` e mais `risco_catalogo`, `conhecimento_artigo`, `glossario_termo`, `dica_contextual`, `fonte_dados`, `marco_tipo`, `indice_frete` e `escala_navio` (seção 3 de `plano/contrato/dados_00_convencoes.md`). Recebe `[SEM PADRAO]` a tabela cujo bloco traz essa marca.
- Os totais do topo são os que `validar_plano.py` imprime (na revisão do plano: 187 tabelas, 100 domínios e 33 chaves tardias).
- O dicionário desta etapa vem do contrato. A versão conferida contra o banco real, com diagrama, é da E481.
- A saída é determinística e a integração contínua já tem o passo condicional `node scripts/gerar-dicionario.mjs --conferir` e a conferência de `fks_tardias.md` (E011).
- Não altere `plano/ferramentas/validar_plano.py` nem os arquivos de `plano/contrato/` (fora o caso do passo 2).
- Se uma linha do contrato não couber nas regras do passo 5, o script não adivinha: sai com 1 e cita arquivo, tabela e linha. Registre o caso em "Achados".
- Casos do teste: o bloco de `anexo` rende 16 colunas, 2 colunas que apontam para outra tabela, 1 índice e 1 restrição única; `atividade` sai marcada `[SEM PADRAO]`; `organizations` sai como "estrutura da origem"; `excecao_exportacao.evidencia_anexo_id` sai marcada como tardia; `link_publico.tipo` cita o domínio `tipo_link_publico`.

**Pronto quando**
- [ ] `git diff --exit-code plano/contrato/fks_tardias.md` não mostra diferença depois de `--gerar-fks` (ou a diferença está explicada na PR).
- [ ] `docs/banco/dicionario.md` tem uma seção por tabela e por domínio do contrato, nos mesmos totais de `validar_plano.py`.
- [ ] `node scripts/gerar-dicionario.mjs --conferir` sai com 0.
- [ ] O teste passa com os cinco casos.
- [ ] `npm run verificar` termina com código 0.

**Como verificar**
`python3 plano/ferramentas/validar_plano.py --gerar-fks && git diff --exit-code plano/contrato/fks_tardias.md; echo $?` → `0`. `tail -1 plano/contrato/fks_tardias.md` → `Total: 33 restrições.` `node scripts/gerar-dicionario.mjs --conferir; echo $?` → `0`. `npm run test -- scripts/gerar-dicionario.test.mjs` → todos passam.

**Não fazer**
- Não criar as chaves estrangeiras tardias no banco (E167).
- Não gerar o dicionário a partir do banco nem o diagrama (E481).
- Não escrever outro gerador de `fks_tardias.md`: o que vale é `plano/ferramentas/validar_plano.py --gerar-fks`.

## Anotações de quem escreveu a fase

Só ficaram os pontos ainda sem resposta em `plano/contrato/`. O executor relata na PR o que encontrar.

- E033: o contrato não define a ordem dos papéis em `editavel_por` e não diz como os parâmetros chegam a cada empresa nova (a etapa usa gatilho em `tenants`). `estado_sede`, `moeda_padrao`, `remetente_email` e as duas tolerâncias de conferência não têm padrão em `regras_complementares.md`.
- E033: a chave de "numeração" da tela `/config/sistema` não tem nome no contrato; a etapa não a cria.
- E033: `configuracao_sistema` e `excecao_exportacao` têm "cancela" na matriz, e a seção 3 das convenções daria a elas as colunas de cancelamento. A etapa não as cria: parâmetro muda de valor e exceção é revogada.
- E038: as 52 listas `CK in (...)` embutidas em colunas não são domínios nomeados e ficam fora de `src/dominio/valores.ts`. O contrato diz que as funções de borda importam de `src/dominio/valores.ts`; a etapa grava também uma cópia em `supabase/functions/_shared/`, porque a publicação de função pode não alcançar arquivo fora de `supabase/functions/`.
- E039: a tela `/config/integracoes` lê `integracao_chamada_log`, `webhook_events` e as tabelas do barramento, que são infraestrutura sem política (G13); o contrato não diz por qual visão ou função o administrador lê.
