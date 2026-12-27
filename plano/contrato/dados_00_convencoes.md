# Modelo de dados 00 — Convenções do banco

Regras que valem para todas as tabelas. Seguem o molde do `Promo_Supply_V2`, levantado em `pesquisa/08_padroes_do_ecossistema.md`. Onde este documento e o molde divergirem, vale o molde, e a divergência deve ser reportada na PR.

## 1. Molde e fronteiras

- Molde técnico: `adm01-debug/Promo_Supply_V2`. O sistema novo nasce igual a ele em pastas, nomes de função auxiliar, padrão de política e padrão de migração.
- Nome curto do sistema no ecossistema: `comex`.
- Projeto Supabase próprio e dedicado. O `ref` oficial fica em `AGENTS.md` e todo SQL confere o `ref` antes de rodar.
- Fronteiras do ecossistema que este banco respeita:
  - Quem paga fornecedor e prestador é o Finance. O Comex aprova e pede o pagamento por evento; não registra baixa por conta própria, só espelha a volta.
  - O cadastro mestre de fornecedor nacional é do Singu. O Comex guarda `singu_fornecedor_id`, não copia cadastro.
  - Produto e NCM do catálogo são do Gifts (banco "Gestão de Produtos"). O Comex guarda `gifts_produto_id` e mantém uma tabela `ncm` própria só como referência de cálculo, vinda da fonte oficial.
  - Pedido de compra nacional é do Supply. O pedido ao exterior nasce no Comex (decisão em aberto para o dono, ver `plano/00_VISAO_E_ARQUITETURA.md`).
  - Recebimento físico é do Estoki. O Comex avisa a chegada prevista e espelha a conferência.
  - Frete rodoviário nacional é do Loggi; conversa com terceiros por WhatsApp sai pelo Zapp.
  - O cadastro mestre das empresas do grupo é do Finance: a chave é `finance_empresa_id`.

## 2. Nomes

- Tabelas e colunas de negócio em português, `snake_case`, no singular: `processo_importacao`, `fornecedor_exterior`.
- Tabelas herdadas do molde e do kit mantêm o nome original, mesmo em inglês: `profiles`, `user_roles`, `tenants`, `outbox`, `tarefas`.
- Chave primária `id uuid DEFAULT gen_random_uuid()`.
- Chave estrangeira `<tabela>_id`. Quando há duas para a mesma tabela, o papel vem antes: `origem_id`, `destino_id`.
- Chave de outro sistema no formato universal do ecossistema, `<sistema>_<entidade>_id`: `gifts_produto_id`, `singu_fornecedor_id`, `finance_empresa_id`, `supply_pedido_compra_id`. Declarar em `chave_mestra_alvo`.
- Datas: `_em` para instante (`timestamptz`), sem sufixo ou com `data_` para dia (`date`).
- Fuso: instante é gravado em UTC e mostrado em horário de Brasília (`America/Sao_Paulo`). Campo de dia (`date`) guarda a data local do lugar do fato: a descarga em Santos às 22h de 9 de março é dia 9, embora em UTC já seja dia 10. Quem converte instante em dia usa o fuso do local (`local_logistico`, com padrão `America/Sao_Paulo` no Brasil e `Asia/Shanghai` na China), nunca o dia em UTC. "Hoje", nas rotinas e nos alertas, é o dia de Brasília. Prazo de porto conta em dias corridos do local.
- Guarda de dados: dado de negócio nunca é apagado. Dado de infraestrutura tem prazo: `fonte_item_bruto` já processado, `integracao_chamada_log`, `edge_function_calls` e `webhook_events` são apagados depois de 180 dias pela rotina `rotina_limpar_infra`, menos o item mais novo de cada `(fonte_id, tipo_item, id_externo)`, que é a cópia vigente (sanções, atributos de NCM, medidas de defesa); `rastreio_evento`, `atividade` e `audit_logs` ficam para sempre.
- Dinheiro: `numeric`, nunca `float`. Valor em moeda estrangeira sempre acompanhado da moeda; valor em reais com sufixo `_brl`; em dólar, `_usd`.
- Booleano afirmativo, sem "nao_": `ativo`, `verificado`.
- Código legível gerado pelo sistema na coluna `codigo`, formato `PREFIXO-AAAA-NNNN`.
- Índice `idx_<tabela>_<colunas>`; restrição `ck_`, `uq_`, `fk_`; gatilho `trg_<tabela>_<acao>`; política com nome que descreve a regra.

## 3. Colunas padrão `[PADRAO]`

Toda tabela de negócio recebe, além das colunas do contrato:

```
id            uuid PRIMARY KEY DEFAULT gen_random_uuid()
tenant_id     uuid NOT NULL REFERENCES tenants(id)    -- empresa do grupo; preenchida pelo gatilho a_fill_tenant_id
created_at    timestamptz NOT NULL DEFAULT now()
updated_at    timestamptz NOT NULL DEFAULT now()       -- mantida por gatilho
created_by    uuid DEFAULT auth.uid()
updated_by    uuid                                     -- mantida por gatilho
```

- Tabelas de referência compartilhadas por todas as empresas (as do arquivo `dados_02_referencia.md`, mais `risco_catalogo`, `conhecimento_artigo`, `glossario_termo`, `dica_contextual`, `fonte_dados`, `marco_tipo`, `indice_frete`, `escala_navio`) **não** têm `tenant_id`: são `[PADRAO SEM TENANT]`.
- Tabelas marcadas `[SEM PADRAO]` no contrato listam as próprias colunas de controle.
- Exportação de dados é desligada por padrão (decisões DD-07 e DD-97 do ecossistema): só exporta quem tem exceção vigente em `excecao_exportacao`, dada pelo dono por escrito e com prazo. Documento operacional destinado a terceiro (pedido de compra ao fornecedor, mensagem) não é exportação.
- Nada é apagado. Tabela em que o usuário "exclui" recebe `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, e as visões filtram `cancelado_em IS NULL`. Vale para toda tabela cujo grupo em `permissoes.md` tem papel na coluna "Cancela", mesmo que o bloco da tabela não repita as três colunas; tabela só de inserção ou gravada só por função não as recebe, nem a que tem fim próprio (revogada, desfeita, ignorada, encerrada), a de parâmetro e a de registro de fato: `configuracao_sistema`, `excecao_exportacao`, `fonte_execucao`, `fonte_consumo`, `resolucao_entidade_fila`, `monitoramento_achado` e `importacao_arquivo`. Nelas, "Cancela" quer dizer esse fim próprio. `DELETE` só é concedido onde o contrato disser.

## 4. Domínios

- Lista fechada de valores vira coluna `text` com `CHECK (coluna IN (...))`, não `enum` do Postgres. Motivo: trocar a lista é uma migração simples. Exceção: `app_role`, que já é `enum` no molde.
- Os valores estão nos blocos `### dominio:` de cada arquivo do contrato. O script da etapa E038 gera `src/dominio/valores.ts` a partir deles; front e funções de borda importam dali e nunca redigitam a lista.
- Rótulo de tela de cada valor fica em `src/locales/pt/dominios.json`.

## 5. Multiempresa e permissões

Molde: uma política restritiva de empresa e políticas permissivas por papel.

- Tabelas do molde: `organizations` (grupo), `tenants` (empresa/CNPJ), `user_tenants`, `user_organizations`, `profiles`, `user_roles`, `permissions`, `role_permissions`.
- Funções do molde, copiadas com o mesmo nome e corpo: `current_tenant_id()`, `tenant_in_my_group(uuid)`, `user_belongs_to_tenant`, `get_user_grupo_id()`, `fill_tenant_id_from_profile()` (gatilho `a_fill_tenant_id`), `has_role(uuid, app_role)`, `get_user_role(uuid)`, `get_my_permissions()`.
- Enum `app_role`, com os mesmos valores do Supply. Nomes usados no plano e o valor correspondente:

| No plano | `app_role` | Pode, em resumo |
| --- | --- | --- |
| administrador | `admin` | Tudo, inclusive configurações e usuários |
| diretor | `diretor` | Ver tudo, dar a segunda aprovação de todo pagamento ao exterior, decidir cenários |
| coordenador | `coordinator` | Gerir processos, forçar etapa, configurar Kanban e alertas |
| comprador | `buyer` | Fornecedores, cotações, pedidos, processos |
| financeiro | `finance` | Pagamentos, câmbio, custos, dados bancários |
| assistente | `assistente` | Lançar dados e documentos, sem aprovar |
| leitor | `viewer` | Só leitura, sem valores financeiros sensíveis |

- Toda tabela com `tenant_id` tem a política restritiva `tenant_isolation_<tabela>`: `AS RESTRICTIVE FOR ALL TO authenticated USING (tenant_in_my_group(tenant_id))`.
- As políticas permissivas vêm da matriz `docs/banco/matriz_de_permissoes.md` (etapa E025), que diz, por tabela, quem lê, cria, altera e cancela.
- Funções auxiliares próprias, para a política ficar legível: as listadas no fim de `permissoes.md` (`comex_papel_em`, `comex_ve_financeiro`, `comex_edita_financeiro`, `comex_ve_dado_bancario`, `comex_pode_forcar_etapa`, `comex_pode_configurar`, `usuario_pode_exportar`). Todas `STABLE SECURITY DEFINER` com `SET search_path = public, pg_temp`.
- Toda tabela nova tem **GRANT, `ENABLE ROW LEVEL SECURITY` e políticas na mesma migração**. Tabela de infraestrutura fica com RLS ligada e sem política: só `service_role` e função `SECURITY DEFINER` chegam nela.
- O módulo `acesso_*` do kit é instalado (etapa E021) e passa a ser a fonte dos papéis quando o ecossistema ligar a Central de Acessos; até lá vale `user_roles`.
- `responsavel_id` de tarefa é a pessoa do Departamento Pessoal (`acesso_usuario.colaborador_id`), não o login. Nas tabelas do Comex, `responsavel_id` e `*_por` guardam `auth.users.id`; a conversão para a pessoa do DP acontece na fronteira com o kit de tarefas.

## 6. Padrão de migração

- Arquivo `supabase/migrations/AAAAMMDDHHMMSS_<slug>.sql`, um assunto por arquivo.
- Idempotente: `CREATE TABLE IF NOT EXISTS`, `CREATE INDEX IF NOT EXISTS`, `DROP POLICY IF EXISTS` antes de `CREATE POLICY`, `CREATE OR REPLACE FUNCTION`.
- Ordem dos blocos, igual à do molde: tabela → comentários (`COMMENT ON TABLE` e `COMMENT ON COLUMN`, em português) → índices → gatilho de empresa e demais gatilhos → `ENABLE ROW LEVEL SECURITY` → `GRANT` para `authenticated` e `service_role` (nada para `anon`) → política restritiva de empresa → políticas por papel → funções da etapa com `REVOKE` e `GRANT` → bloco `DO` de prova. Exemplo real para seguir: `Promo_Supply_V2:supabase/migrations/20261231160000_rb020_homologacao_checklist.sql`.
- O bloco `DO $prova$` no fim confere o que a migração criou (tabela existe, RLS ligada, número de políticas, gatilhos) e levanta exceção se faltar algo.
- Arquivo de reversão em `supabase/rollbacks/<mesmo carimbo>_revert_<slug>.sql`.
- Gatilhos padrão em toda tabela `[PADRAO]`: `a_fill_tenant_id` (antes de inserir), `trg_<tabela>_updated_at` (antes de alterar, grava `updated_at` e `updated_by`).
- Função `SECURITY DEFINER` sempre com `SET search_path = public, pg_temp` e conferência de quem chama na primeira linha.
- DDL em banco de produção só por PR aprovada pelo dono. O executor desenvolve e testa no banco local do Supabase CLI.

## 7. Chaves estrangeiras

- `ON DELETE RESTRICT` por padrão. `ON DELETE SET NULL` em toda chave para `fonte_item_bruto`, porque a limpeza de 180 dias apaga essa tabela. `ON DELETE CASCADE` só em tabela filha que não existe sem a mãe (`*_item`, `*_contato`, `*_erro`).
- Coluna que aponta para tabela criada em etapa posterior nasce sem a restrição; a restrição entra na etapa E167, listada em `fks_tardias.md`.
- Referência polimórfica usa o par `entidade_tipo text` + `entidade_id uuid`, sem FK, com `CHECK` nos tipos aceitos.

## 8. Auditoria, atividade e eventos

- Trilha de auditoria: `audit_logs`, no molde do Supply, por gatilho genérico nas tabelas sensíveis (etapa E205).
- Linha do tempo de negócio: `atividade`, gravada por `registrar_atividade`.
- Evento para outros sistemas: sempre por `eventos_publicar(...)` do kit, em gatilho `SECURITY DEFINER` na mesma transação do fato. Tipos e chaves em `plano/contrato/integracoes.md`.

## 9. Texto, busca e arquivos

- Busca textual: coluna `busca tsvector` mantida por gatilho, configuração `portuguese` com `unaccent`, índice GIN.
- Semelhança de nomes: extensão `pg_trgm`, índice GIN com `gin_trgm_ops` sobre o nome normalizado.
- Arquivo nunca vai no banco: fica no Storage e a linha em `anexo` guarda bucket, caminho, tamanho e hash.
- Campo com sufixo `_md` guarda markdown.

## 10. Dado sensível

- Dados bancários de fornecedor: em tabela própria, com RLS própria, como manda o ecossistema para campo sensível. A coluna `conta` é cifrada e decifrada dentro do banco, com `pgcrypto` (`pgp_sym_encrypt` com AES-256), pelas funções internas `cifrar_conta` e `decifrar_conta` (E029), chamadas só por `propor_dado_bancario` e `fornecedor_dado_bancario_ler`. A chave fica no cofre do Supabase (Vault) com o nome `DADOS_BANCARIOS_CHAVE`; nenhuma função de borda nem o front a conhece. A leitura passa por função restrita aos papéis financeiro, diretor e administrador, com registro em `audit_logs`, e o gatilho de auditoria não copia a coluna cifrada para a trilha.
- Segredo de integração nunca fica em tabela: só o nome da variável de ambiente.
- Token de link público: guarda-se o hash, nunca o token.
- Log não grava corpo de requisição com dado bancário nem cabeçalho de autenticação.
