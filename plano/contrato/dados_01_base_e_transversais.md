# Modelo de dados 01 — Base herdada do ecossistema e tabelas transversais

Duas partes: (A) o que vem pronto do molde `Promo_Supply_V2` e do kit `promo-tarefas`, que o executor copia e não redesenha; (B) as tabelas transversais próprias do Comex. Leia antes `dados_00_convencoes.md`. Legenda das colunas em `dados_02_referencia.md`.

## A. Herdado do molde e do kit

O executor copia a estrutura real destes objetos do repositório de origem, na versão vigente no dia da execução. As colunas listadas em `pesquisa/08_padroes_do_ecossistema.md` servem de conferência. Se a origem tiver mudado, vale a origem.

### A.1 Do molde `Promo_Supply_V2` (copiar estrutura e funções)

### tabela: organizations
Grupo econômico. Origem: `Promo_Supply_V2`, banco `supply.public.organizations`.

### tabela: tenants
Empresa do grupo (um CNPJ). É a fronteira de isolamento de todas as tabelas de negócio. Origem: `supply.public.tenants`.

### tabela: user_tenants
Quais empresas cada usuário acessa, com papel e empresa padrão. Origem: `supply.public.user_tenants`.

### tabela: user_organizations
Vínculo do usuário com o grupo. Origem: `supply.public.user_organizations`.

### tabela: profiles
Perfil do usuário. Origem: `supply.public.profiles`.

### tabela: user_roles
Papéis do usuário, com o enum `app_role`. Origem: `supply.public.user_roles`.

### tabela: permissions
Catálogo de permissões por módulo e ação. Origem: `supply.public.permissions`.

### tabela: role_permissions
Quais permissões cada papel tem. Origem: `supply.public.role_permissions`.

### tabela: audit_logs
Trilha de auditoria encadeada por hash. Origem: `supply.public.audit_logs`.

### tabela: security_logs
Eventos de segurança. Origem: `supply.public.security_logs`.

### tabela: notifications
Notificações ao usuário. Origem: `supply.public.notifications`.

### tabela: notification_preferences
Preferências de notificação por usuário. Origem: `supply.public.notification_preferences`.

### tabela: cron_heartbeats
Último batimento de cada rotina agendada. Origem: `supply.public.cron_heartbeats`, com a função `upsert_cron_heartbeat` e a vigia `cron_watchdog`.

### tabela: system_alerts
Alertas de sistema para o time técnico. Origem: `supply.public.system_alerts`.

### tabela: dependency_health
Retrato da saúde das dependências externas. Origem: `supply.public.dependency_health` e `dependency_health_history`.

### tabela: edge_function_calls
Chamadas de rotinas agendadas a funções de borda. Origem: `supply.public.edge_function_calls`, com a função `_invoke_edge_function`.

### tabela: webhook_events
Cache de idempotência das entradas por webhook. Origem: `supply.public.webhook_events`, usado por `_shared/idempotency.ts`. Todo webhook de fonte externa (Logcomex, rastreio) passa por aqui.

Funções do molde copiadas com o mesmo nome: `current_tenant_id`, `tenant_in_my_group`, `user_belongs_to_tenant`, `get_user_grupo_id`, `get_my_organization`, `fill_tenant_id_from_profile`, `has_role`, `get_user_role`, `get_my_permissions`, `trg_assign_numero_sequencial`, `check_rate_limit`, `upsert_cron_heartbeat`, `cron_watchdog`, `_invoke_edge_function`.

### A.2 Do kit `Promo_Tarefas_Integra-o_Sistemas` (instalar com o sincronizador do kit; não editar a cópia)

Ordem de instalação: acessos → eventos → tarefas → chaves mestras.

### tabela: acesso_usuario
### tabela: acesso_papeis
### tabela: acesso_delegacao
### tabela: acesso_auditoria
Módulo de acessos: liga a conta de login à pessoa do Departamento Pessoal. Origem: `KIT:sql/promo_acessos_modelo.sql`.

### tabela: outbox
### tabela: outbox_entregas
### tabela: evento_destinos
### tabela: evento_publicacao_falha
### tabela: evento_inbox
### tabela: evento_inbox_erros
### tabela: contratos_produzidos
Barramento de eventos. Origem: `KIT:sql/promo_eventos_modelo.sql`. Funções: `eventos_publicar`, `eventos_receber`, `eventos_reservar_lote`, `eventos_finalizar`, `eventos_reenfileirar`, `eventos_destino_salvar`, `eventos_rota_testar`, `evento_inbox_processar`. O Comex declara a função `eventos_tratador_do_sistema(uuid)` para tratar o que recebe.

### tabela: tarefas
### tabela: tarefa_quadros
### tabela: tarefa_colunas
### tabela: tarefa_checklist
### tabela: tarefa_eventos
### tabela: tarefa_inbox
### tabela: regras_tarefa
Tarefas, quadros e regras. Origem: modelo de tarefas do kit, com as tabelas auxiliares `tarefa_*` que ele trouxer. O Comex cria o quadro "Importação" e as regras que transformam eventos do processo em tarefas.

### tabela: chave_mestra_registro
### tabela: chave_mestra_alvo
Catálogo das chaves dos sistemas donos. Origem: `KIT:sql/modelo_chaves_mestras.sql`. O Comex declara em `chave_mestra_alvo`: `produto` → produto; `importador_nacional` → fornecedor; `empresa` → empresa; `parceiro` → fornecedor ou transportadora, conforme o tipo.

## B. Tabelas transversais próprias

### dominio: tipo_atividade
criado | alterado | cancelado | etapa_mudou | marco_registrado | documento_anexado | documento_conferido | evento_rastreio | pagamento | custo | alerta | ocorrencia | comentario | mensagem_enviada | sincronizacao | aprovacao | link_publico | integracao

### dominio: origem_atividade
tela | funcao_de_borda | rotina | gatilho | fonte_externa | link_publico | integracao

### dominio: tipo_link_publico
cotacao | pedido | processo | despesa

### dominio: sistema_externo
supply | gifts | finance | singu | estoki | loggi | zapp | dp | logcomex | rastreio | portal_unico

### tabela: configuracao_sistema
Parâmetros gerais do sistema, por empresa.
```
chave              text NN             -- estado_sede, moeda_padrao, alcada_pagamento_usd, radar_margem_seguranca_pct, tolerancia_conferencia_peso_pct, tolerancia_conferencia_valor_pct, tolerancia_eta_dias, teto_ia_usd_mes, remetente_email, recebimento_modo...
valor              jsonb NN
descricao          text NN
tipo_valor         text NN CK in ('texto','numero','booleano','lista','objeto')
editavel_por       text NN DF='admin'  -- papel mínimo
UQ (tenant_id, chave)
```

### tabela: anexo
Metadados de todo arquivo guardado no Storage, ligado a qualquer entidade.
```
entidade_tipo      text NN
entidade_id        uuid NN
bucket             text NN CK in ('documentos','fotos','importacoes','relatorios','publico')
caminho            text NN             -- <tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>
nome_arquivo       text NN
tipo_mime          text NN
tamanho_bytes      bigint NN
hash_sha256        text NN
categoria          text                -- documento, foto, comprovante, relatorio, contrato
descricao          text
versao             smallint NN DF=1
substitui_id       uuid FK→anexo
compartilhavel     boolean NN DF=false -- pode aparecer em link público
enviado_por        uuid
enviado_por_link_id uuid FK→link_publico -- quando veio de fora
cancelado_em       timestamptz
IDX (entidade_tipo, entidade_id) · UQ (bucket, caminho)
```

### tabela: comentario
```
entidade_tipo      text NN
entidade_id        uuid NN
texto              text NN
mencoes            uuid[] NN DF='{}'
autor_id           uuid NN
respondendo_a_id   uuid FK→comentario
fixado             boolean NN DF=false
editado_em         timestamptz
cancelado_em       timestamptz
IDX (entidade_tipo, entidade_id, created_at)
```

### tabela: atividade
Linha do tempo de negócio de qualquer entidade. Só inserção.
```
entidade_tipo      text NN
entidade_id        uuid NN
processo_id        uuid                -- preenchido quando a entidade pertence a um processo
tipo               text NN CK dom(tipo_atividade)
titulo             text NN
detalhe            jsonb NN DF='{}'
ator_id            uuid
ator_externo       text                -- nome do contato externo, quando veio por link
origem             text NN CK dom(origem_atividade) DF='tela'
ocorrido_em        timestamptz NN DF=now()
IDX (entidade_tipo, entidade_id, ocorrido_em desc) · IDX (processo_id, ocorrido_em desc)
[SEM PADRAO: id, tenant_id e as colunas acima]
```

### tabela: etiqueta
```
nome               text NN
cor                text NN
escopo             text NN CK in ('processo','fornecedor','produto','geral') DF='geral'
UQ (tenant_id, escopo, nome)
```

### tabela: etiqueta_vinculo
```
etiqueta_id        uuid NN FK→etiqueta
entidade_tipo      text NN
entidade_id        uuid NN
UQ (etiqueta_id, entidade_tipo, entidade_id) · IDX (entidade_tipo, entidade_id)
```

### tabela: visao_salva
Filtros, colunas e ordenação salvos de uma tela.
```
usuario_id         uuid NN
tela               text NN             -- rota da tela
nome               text NN
filtros            jsonb NN DF='{}'
colunas            jsonb NN DF='[]'
ordenacao          jsonb NN DF='[]'
agrupamento        text
padrao             boolean NN DF=false
compartilhada      boolean NN DF=false
UQ (usuario_id, tela, nome)
```

### tabela: preferencia_usuario
```
usuario_id         uuid NN
chave              text NN             -- tema, densidade, visao_inicial_processos, resumo_diario_hora...
valor              jsonb NN
UQ (usuario_id, chave)
```

### tabela: link_publico
Acesso sem login a um recurso, por token. Guarda só o hash do token.
```
tipo               text NN CK dom(tipo_link_publico)
entidade_tipo      text NN             -- rfq_convite, pedido_exterior, processo_importacao, parceiro
entidade_id        uuid NN
processo_id        uuid                -- para despesa de parceiro em um processo
token_hash         text NN UQ
destinatario_nome  text
destinatario_email text
idioma             text NN DF='pt'
expira_em          timestamptz NN
revogado_em        timestamptz
revogado_por       uuid
acessos            integer NN DF=0
ultimo_acesso_em   timestamptz
IDX (entidade_tipo, entidade_id)
```

### tabela: excecao_exportacao
Exceção à regra do ecossistema de que nenhuma informação sai do sistema. Só o dono concede, por escrito e com prazo. Sem linha vigente aqui, nenhum botão de exportar aparece e a função de exportação recusa.
```
usuario_id         uuid NN
escopo             text NN             -- rota da tela, código do relatório ou '*' 
motivo             text NN
autorizada_por     text NN             -- nome do dono que autorizou
evidencia_anexo_id uuid FK→anexo       -- a autorização escrita
valida_de          timestamptz NN DF=now()
valida_ate         timestamptz NN
revogada_em        timestamptz
revogada_por       uuid
IDX (usuario_id, valida_ate)
```

### tabela: vinculo_externo
Liga um registro do Comex ao registro correspondente em outro sistema, quando a chave do dono não cabe em coluna própria, e guarda a situação da última sincronização.
```
sistema            text NN CK dom(sistema_externo)
entidade_local     text NN
id_local           uuid NN
entidade_externa   text NN
id_externo         text NN
direcao            text NN CK in ('envia','recebe','ambos')
ultimo_evento_id   uuid
sincronizado_em    timestamptz
situacao           text NN CK in ('ok','pendente','erro','divergente') DF='pendente'
ultimo_erro        text
UQ (sistema, entidade_local, id_local) · IDX (sistema, entidade_externa, id_externo)
```

### tabela: integracao_chamada_log
Registro de cada chamada de saída a serviço externo: para depurar e para medir custo. Sem corpo de requisição com dado sensível e sem cabeçalho de autenticação.
```
destino            text NN             -- código da fonte ou do sistema
operacao           text NN
metodo             text NN
url_sem_segredo    text NN
status_http        integer
duracao_ms         integer
tentativa          smallint NN DF=1
erro               text
correlacao_id      uuid
execucao_id        uuid FK→fonte_execucao
ocorrido_em        timestamptz NN DF=now()
IDX (destino, ocorrido_em desc) · IDX (correlacao_id)
[SEM PADRAO: id e as colunas acima; infraestrutura, sem política]
```
