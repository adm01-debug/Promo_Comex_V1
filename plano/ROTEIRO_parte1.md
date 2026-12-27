# Roteiro das 500 etapas — parte 1 (F00 a F13: preparação e banco de dados)

Uma linha por etapa: `código | fase | tipo | título | itens do contrato que a etapa implementa`. A descrição completa de cada etapa está em `plano/etapas/`. A ordem é a de execução. Prefixos do contrato: `tabela:`, `visao:`, `funcao:` (banco), `borda:` (função de borda), `tela:`, `doc:`.

## F00 — Preparação do repositório e do ambiente (E001–E014)
Objetivo: deixar o repositório pronto para qualquer etapa seguinte rodar com lint, testes e integração contínua. Saída da fase: `npm run verificar` passa em máquina limpa e a integração contínua fica verde.
```
E001 | F00 | preparo | Ler o plano, os contratos e as regras do executor; conferir os pré-requisitos da máquina | doc:plano/README.md
E002 | F00 | infra | Criar a estrutura de pastas do repositório, .gitignore, .editorconfig e .gitattributes |
E003 | F00 | infra | Gravar as regras de trabalho do executor: branch, commit, PR e modelo de PR | doc:CONTRIBUINDO.md
E004 | F00 | infra | Fixar versões de Node e do gerenciador de pacotes; criar package.json com os scripts padrão |
E005 | F00 | infra | Instalar e configurar o Supabase CLI local (supabase/config.toml) |
E006 | F00 | infra | Criar o esqueleto Vite + React + TypeScript que compila e mostra uma página de estado |
E007 | F00 | infra | Configurar TypeScript estrito, ESLint e Prettier com as regras do ecossistema |
E008 | F00 | teste | Configurar Vitest e Testing Library com um teste de exemplo |
E009 | F00 | infra | Configurar Deno para as funções de borda: deno.json, lint, fmt e teste de exemplo |
E010 | F00 | teste | Configurar testes de banco com pgTAP e o script npm run teste:banco |
E011 | F00 | infra | Criar a integração contínua inicial: lint, tipos, testes, build e banco limpo |
E012 | F00 | infra | Criar .env.example com todas as variáveis do contrato e o validador de ambiente | doc:plano/contrato/integracoes.md
E013 | F00 | infra | Criar o script verificar-contrato, que lista o que o contrato pede e o código ainda não tem |
E014 | F00 | preparo | Criar PROGRESSO.md e a rotina de marcar etapas concluídas com evidência |
```

## F01 — Supabase: projeto, molde do ecossistema e base de segurança (E015–E032)
Objetivo: banco com o molde do `Promo_Supply_V2` e o kit do ecossistema instalado (acessos, eventos, tarefas, chaves mestras), antes de qualquer tabela de negócio. Contrato: `dados_00_convencoes.md` e `dados_01_base_e_transversais.md`. Saída da fase: o banco local sobe do zero, um usuário de cada papel entra, o teste de rota do barramento passa e os testes da base ficam verdes.
```
E015 | F01 | infra | Criar o projeto Supabase do Promo Comex e registrar o ref oficial (exige aprovação do dono: custo) |
E016 | F01 | banco | Habilitar as extensões: pgcrypto, pg_trgm, unaccent, pg_cron, pg_net, pgtap e supabase_vault |
E017 | F01 | banco | Criar o padrão de migração (modelo com prova e reversão) e os gatilhos padrão de updated_at e autoria | doc:plano/contrato/dados_00_convencoes.md
E018 | F01 | banco | Criar a base multiempresa no molde do Supply: organizations, tenants, user_tenants, user_organizations e funções | tabela:organizations, tabela:tenants, tabela:user_tenants, tabela:user_organizations
E019 | F01 | banco | Criar perfis e papéis no molde do Supply: profiles, user_roles, app_role, permissions, role_permissions e funções | tabela:profiles, tabela:user_roles, tabela:permissions, tabela:role_permissions
E020 | F01 | infra | Instalar o kit promo-tarefas pelo sincronizador, gravar a trava de versão e ligar a conferência na integração contínua | borda:eventos-despachante, borda:eventos-inbox, borda:tarefas-inbox, borda:tarefas-api
E021 | F01 | banco | Aplicar o modelo de acessos do kit | tabela:acesso_usuario, tabela:acesso_papeis, tabela:acesso_delegacao, tabela:acesso_auditoria
E022 | F01 | banco | Aplicar o modelo de eventos do kit e registrar o sistema comex | tabela:outbox, tabela:outbox_entregas, tabela:evento_destinos, tabela:evento_publicacao_falha, tabela:evento_inbox, tabela:evento_inbox_erros, tabela:contratos_produzidos
E023 | F01 | banco | Aplicar o modelo de tarefas do kit e criar o quadro Importação | tabela:tarefas, tabela:tarefa_quadros, tabela:tarefa_colunas, tabela:tarefa_checklist, tabela:tarefa_eventos, tabela:tarefa_inbox, tabela:regras_tarefa
E024 | F01 | banco | Aplicar o modelo de chaves mestras do kit | tabela:chave_mestra_registro, tabela:chave_mestra_alvo
E025 | F01 | banco | Escrever a matriz de permissões por papel e tabela e criar as funções de autorização do Comex | doc:docs/banco/matriz_de_permissoes.md, funcao:perfil_atual
E026 | F01 | banco | Criar a trilha de auditoria e o registro de segurança no molde do Supply | tabela:audit_logs, tabela:security_logs
E027 | F01 | banco | Criar notificações no molde do Supply | tabela:notifications, tabela:notification_preferences
E028 | F01 | banco | Criar a observabilidade no molde do Supply: batimentos, alertas de sistema, saúde de dependências e idempotência de webhook | tabela:cron_heartbeats, tabela:system_alerts, tabela:dependency_health, tabela:edge_function_calls, tabela:webhook_events
E029 | F01 | banco | Configurar o cofre de segredos do banco e a cifragem dos dados bancários |
E030 | F01 | infra | Configurar o Auth (e-mail, convites, senha, URLs) e criar os buckets do Storage |
E031 | F01 | infra | Criar o script de geração de tipos do banco e as sementes de desenvolvimento (grupo, empresa, um usuário por papel) |
E032 | F01 | teste | Testar a base: papéis, isolamento por empresa, auditoria, gatilhos padrão e rota de eventos |
```

## F02 — Banco: tabelas transversais (E033–E040)
Objetivo: recursos usados por todos os módulos. Contrato: `dados_01_base_e_transversais.md`, parte B. Saída da fase: anexar arquivo, comentar, etiquetar e registrar atividade funcionam para qualquer entidade.
```
E033 | F02 | banco | Criar configuracao_sistema, com os parâmetros iniciais, e excecao_exportacao | tabela:configuracao_sistema, tabela:excecao_exportacao
E034 | F02 | banco | Criar link_publico (token com hash, validade e revogação) | tabela:link_publico
E035 | F02 | banco | Criar anexo, com versão, hash e ligação a qualquer entidade | tabela:anexo
E036 | F02 | banco | Criar comentario e atividade | tabela:comentario, tabela:atividade
E037 | F02 | banco | Criar etiqueta, etiqueta_vinculo, visao_salva e preferencia_usuario | tabela:etiqueta, tabela:etiqueta_vinculo, tabela:visao_salva, tabela:preferencia_usuario
E038 | F02 | infra | Criar o gerador de constantes de domínio: lê os domínios do contrato e grava src/dominio/valores.ts |
E039 | F02 | banco | Criar vinculo_externo e integracao_chamada_log | tabela:vinculo_externo, tabela:integracao_chamada_log
E040 | F02 | infra | Criar o gerador de fks_tardias.md e do dicionário de dados a partir do contrato | doc:plano/contrato/fks_tardias.md
```

## F03 — Banco: tabelas de referência (E041–E060)
Objetivo: o conhecimento fixo do setor em tabelas. Contrato: `dados_02_referencia.md`. Saída da fase: todas as tabelas criadas, com RLS de leitura para todos e escrita só de administrador, e as cargas pequenas feitas.
```
E041 | F03 | banco | Criar pais e uf, com carga de países (ISO) e das 27 unidades da federação | tabela:pais, tabela:uf
E042 | F03 | banco | Criar moeda e cotacao_moeda, com carga das moedas USD, CNY, INR, EUR e BRL | tabela:moeda, tabela:cotacao_moeda
E043 | F03 | banco | Criar incoterm, com carga dos 11 termos de 2020 e a matriz de responsabilidades | tabela:incoterm
E044 | F03 | banco | Criar unidade_medida, com carga | tabela:unidade_medida
E045 | F03 | banco | Criar local_logistico, com índices de busca | tabela:local_logistico
E046 | F03 | banco | Criar tipo_conteiner, com carga das medidas úteis | tabela:tipo_conteiner
E047 | F03 | banco | Criar rota_logistica | tabela:rota_logistica
E048 | F03 | banco | Criar tarifa_local | tabela:tarifa_local
E049 | F03 | banco | Criar feriado | tabela:feriado
E050 | F03 | banco | Criar ncm, com busca textual | tabela:ncm
E051 | F03 | banco | Criar tributo, com carga dos tributos da importação | tabela:tributo
E052 | F03 | banco | Criar ncm_aliquota, com vigência | tabela:ncm_aliquota
E053 | F03 | banco | Criar icms_uf | tabela:icms_uf
E054 | F03 | banco | Criar parametro_fiscal e a função parametro_fiscal_vigente | tabela:parametro_fiscal, funcao:parametro_fiscal_vigente
E055 | F03 | banco | Criar regime_tributario | tabela:regime_tributario
E056 | F03 | banco | Criar orgao_anuente e ncm_exigencia | tabela:orgao_anuente, tabela:ncm_exigencia
E057 | F03 | banco | Criar medida_defesa_comercial | tabela:medida_defesa_comercial
E058 | F03 | banco | Criar beneficio_fiscal_uf | tabela:beneficio_fiscal_uf
E059 | F03 | banco | Criar documento_tipo | tabela:documento_tipo
E060 | F03 | banco | Criar custo_categoria | tabela:custo_categoria
```

## F04 — Banco: empresas, parceiros e produtos (E061–E070)
Contrato: `dados_03_empresas_parceiros_produtos.md`.
```
E061 | F04 | banco | Criar a função validar_cnpj e a tabela empresa | tabela:empresa, funcao:validar_cnpj
E062 | F04 | banco | Criar empresa_habilitacao | tabela:empresa_habilitacao
E063 | F04 | banco | Criar parceiro | tabela:parceiro
E064 | F04 | banco | Criar parceiro_contato | tabela:parceiro_contato
E065 | F04 | banco | Criar parceiro_tabela_preco | tabela:parceiro_tabela_preco
E066 | F04 | banco | Criar parceiro_avaliacao | tabela:parceiro_avaliacao
E067 | F04 | banco | Criar trading_contrato | tabela:trading_contrato
E068 | F04 | banco | Criar produto, com cubagem calculada e busca | tabela:produto
E069 | F04 | banco | Criar produto_conformidade e produto_catalogo_pu | tabela:produto_conformidade, tabela:produto_catalogo_pu
E070 | F04 | banco | Criar produto_preco_historico | tabela:produto_preco_historico
```

## F05 — Banco: fornecedores no exterior e compra (E071–E090)
Contrato: `dados_05_sourcing.md`.
```
E071 | F05 | banco | Criar fornecedor_exterior, com busca e índices de semelhança | tabela:fornecedor_exterior
E072 | F05 | banco | Criar fornecedor_contato | tabela:fornecedor_contato
E073 | F05 | banco | Criar fornecedor_perfil_plataforma | tabela:fornecedor_perfil_plataforma
E074 | F05 | banco | Criar fornecedor_certificacao | tabela:fornecedor_certificacao
E075 | F05 | banco | Criar fornecedor_dado_bancario, com a conta cifrada e acesso restrito | tabela:fornecedor_dado_bancario
E076 | F05 | banco | Criar verificacao_modelo e verificacao_modelo_item | tabela:verificacao_modelo, tabela:verificacao_modelo_item
E077 | F05 | banco | Criar verificacao_execucao e verificacao_execucao_item | tabela:verificacao_execucao, tabela:verificacao_execucao_item
E078 | F05 | banco | Criar fornecedor_avaliacao | tabela:fornecedor_avaliacao
E079 | F05 | banco | Criar fornecedor_oferta | tabela:fornecedor_oferta
E080 | F05 | banco | Criar lista_sourcing e lista_sourcing_item | tabela:lista_sourcing, tabela:lista_sourcing_item
E081 | F05 | banco | Criar rfq e rfq_item | tabela:rfq, tabela:rfq_item
E082 | F05 | banco | Criar rfq_convite | tabela:rfq_convite
E083 | F05 | banco | Criar cotacao_fornecedor | tabela:cotacao_fornecedor
E084 | F05 | banco | Criar cotacao_fornecedor_item | tabela:cotacao_fornecedor_item
E085 | F05 | banco | Criar amostra | tabela:amostra
E086 | F05 | banco | Criar interacao_fornecedor | tabela:interacao_fornecedor
E087 | F05 | banco | Criar modelo_mensagem | tabela:modelo_mensagem
E088 | F05 | banco | Criar inspecao | tabela:inspecao
E089 | F05 | banco | Criar inspecao_item | tabela:inspecao_item
E090 | F05 | banco | Criar contrato_fornecedor | tabela:contrato_fornecedor
```

## F06 — Banco: inteligência de mercado (E091–E108)
Contrato: `dados_04_inteligencia.md`.
```
E091 | F06 | banco | Criar fonte_dados | tabela:fonte_dados
E092 | F06 | banco | Criar fonte_execucao | tabela:fonte_execucao
E093 | F06 | banco | Criar fonte_item_bruto (camada bronze) | tabela:fonte_item_bruto
E094 | F06 | banco | Criar fonte_consumo | tabela:fonte_consumo
E095 | F06 | banco | Criar importador_nacional | tabela:importador_nacional
E096 | F06 | banco | Criar importador_cnpj | tabela:importador_cnpj
E097 | F06 | banco | Criar a função normalizar_nome_empresa, com testes de nomes reais | funcao:normalizar_nome_empresa
E098 | F06 | banco | Criar importador_alias e fornecedor_alias, com índices de semelhança | tabela:importador_alias, tabela:fornecedor_alias
E099 | F06 | banco | Criar embarque_registro (camada prata), com todos os índices | tabela:embarque_registro
E100 | F06 | banco | Criar resolucao_entidade_fila | tabela:resolucao_entidade_fila
E101 | F06 | banco | Criar relacao_comercial (camada ouro) | tabela:relacao_comercial
E102 | F06 | banco | Criar fornecedor_classe_evidencia | tabela:fornecedor_classe_evidencia
E103 | F06 | banco | Criar homologacao_anatel | tabela:homologacao_anatel
E104 | F06 | banco | Criar preco_referencia_ncm | tabela:preco_referencia_ncm
E105 | F06 | banco | Criar monitoramento e monitoramento_achado | tabela:monitoramento, tabela:monitoramento_achado
E106 | F06 | banco | Criar layout_importacao | tabela:layout_importacao
E107 | F06 | banco | Criar importacao_arquivo e importacao_arquivo_erro | tabela:importacao_arquivo, tabela:importacao_arquivo_erro
E108 | F06 | banco | Criar cobertura_fonte | tabela:cobertura_fonte
```

## F07 — Banco: processo de importação (E109–E126)
Contrato: `dados_06_processo.md`.
```
E109 | F07 | banco | Criar kanban_etapa | tabela:kanban_etapa
E110 | F07 | banco | Criar kanban_etapa_item_modelo | tabela:kanban_etapa_item_modelo
E111 | F07 | banco | Criar marco_tipo | tabela:marco_tipo
E112 | F07 | banco | Criar processo_importacao, com todos os índices | tabela:processo_importacao
E113 | F07 | banco | Criar processo_participante | tabela:processo_participante
E114 | F07 | banco | Criar processo_etapa_historico | tabela:processo_etapa_historico
E115 | F07 | banco | Criar processo_checklist_item | tabela:processo_checklist_item
E116 | F07 | banco | Criar processo_marco | tabela:processo_marco
E117 | F07 | banco | Criar pedido_exterior | tabela:pedido_exterior
E118 | F07 | banco | Criar pedido_item | tabela:pedido_item
E119 | F07 | banco | Criar processo_item | tabela:processo_item
E120 | F07 | banco | Criar producao_acompanhamento | tabela:producao_acompanhamento
E121 | F07 | banco | Criar processo_documento | tabela:processo_documento
E122 | F07 | banco | Criar conferencia_cruzada | tabela:conferencia_cruzada
E123 | F07 | banco | Criar ocorrencia | tabela:ocorrencia
E124 | F07 | banco | Criar processo_risco | tabela:processo_risco
E125 | F07 | banco | Criar reclamacao_fornecedor | tabela:reclamacao_fornecedor
E126 | F07 | banco | Publicar no Realtime as tabelas que as telas acompanham ao vivo |
```

## F08 — Banco: logística, embarque e rastreio (E127–E136)
Contrato: `dados_07_logistica.md`.
```
E127 | F08 | banco | Criar embarque | tabela:embarque
E128 | F08 | banco | Criar conteiner e a função validar_numero_conteiner | tabela:conteiner, funcao:validar_numero_conteiner
E129 | F08 | banco | Criar rastreio_evento, com gravação idempotente | tabela:rastreio_evento
E130 | F08 | banco | Criar sobreestadia | tabela:sobreestadia
E131 | F08 | banco | Criar cotacao_frete | tabela:cotacao_frete
E132 | F08 | banco | Criar seguro_carga | tabela:seguro_carga
E133 | F08 | banco | Criar transporte_interno | tabela:transporte_interno
E134 | F08 | banco | Criar recebimento e recebimento_item | tabela:recebimento, tabela:recebimento_item
E135 | F08 | banco | Criar indice_frete | tabela:indice_frete
E136 | F08 | banco | Criar escala_navio | tabela:escala_navio
```

## F09 — Banco: aduana, licenças e fiscal (E137–E146)
Contrato: `dados_08_aduana_fiscal.md`.
```
E137 | F09 | banco | Criar licenca | tabela:licenca
E138 | F09 | banco | Criar declaracao_importacao | tabela:declaracao_importacao
E139 | F09 | banco | Criar declaracao_adicao e declaracao_item | tabela:declaracao_adicao, tabela:declaracao_item
E140 | F09 | banco | Criar exigencia_fiscal | tabela:exigencia_fiscal
E141 | F09 | banco | Criar nota_fiscal | tabela:nota_fiscal
E142 | F09 | banco | Criar numerario | tabela:numerario
E143 | F09 | banco | Criar prestacao_contas | tabela:prestacao_contas
E144 | F09 | banco | Criar despesa_parceiro | tabela:despesa_parceiro
E145 | F09 | banco | Criar radar_movimento | tabela:radar_movimento
E146 | F09 | banco | Criar classificacao_fiscal_parecer | tabela:classificacao_fiscal_parecer
```

## F10 — Banco: financeiro, câmbio, custos e simulações (E147–E158)
Contrato: `dados_09_financeiro_custos.md`.
```
E147 | F10 | banco | Criar pagamento_exterior | tabela:pagamento_exterior
E148 | F10 | banco | Criar contrato_cambio, com as colunas calculadas | tabela:contrato_cambio
E149 | F10 | banco | Criar contrato_cambio_vinculo | tabela:contrato_cambio_vinculo
E150 | F10 | banco | Criar cotacao_cambio_instituicao | tabela:cotacao_cambio_instituicao
E151 | F10 | banco | Criar exposicao_cambial | tabela:exposicao_cambial
E152 | F10 | banco | Criar custo_lancamento | tabela:custo_lancamento
E153 | F10 | banco | Criar custo_rateio | tabela:custo_rateio
E154 | F10 | banco | Criar fechamento_processo | tabela:fechamento_processo
E155 | F10 | banco | Criar simulacao_comparacao | tabela:simulacao_comparacao
E156 | F10 | banco | Criar simulacao_custo | tabela:simulacao_custo
E157 | F10 | banco | Criar simulacao_item | tabela:simulacao_item
E158 | F10 | banco | Criar plano_importacao | tabela:plano_importacao
```

## F11 — Banco: conhecimento, riscos e alertas (E159–E166)
Contrato: `dados_10_conhecimento_riscos.md`.
```
E159 | F11 | banco | Criar risco_catalogo | tabela:risco_catalogo
E160 | F11 | banco | Criar conhecimento_artigo, com busca textual | tabela:conhecimento_artigo
E161 | F11 | banco | Criar glossario_termo, com busca textual | tabela:glossario_termo
E162 | F11 | banco | Criar dica_contextual | tabela:dica_contextual
E163 | F11 | banco | Criar regra_alerta | tabela:regra_alerta
E164 | F11 | banco | Criar alerta, com chave de deduplicação | tabela:alerta
E165 | F11 | banco | Criar licao_aprendida e decisao_registro | tabela:licao_aprendida, tabela:decisao_registro
E166 | F11 | banco | Criar assistente_consulta | tabela:assistente_consulta
```

## F12 — Banco: chaves tardias, funções, gatilhos e visões (E167–E196)
Contrato: `dados_11_visoes_e_funcoes.md` e `fks_tardias.md`. Saída da fase: todas as regras de negócio do banco existem como função testável.
```
E167 | F12 | banco | Criar as chaves estrangeiras tardias listadas em fks_tardias.md | doc:plano/contrato/fks_tardias.md
E168 | F12 | banco | Criar gerar_codigo e os gatilhos de código automático nas tabelas com coluna codigo | funcao:gerar_codigo
E169 | F12 | banco | Criar registrar_atividade e os gatilhos de atividade nas tabelas principais | funcao:registrar_atividade
E170 | F12 | banco | Criar instanciar_checklist_etapa e marcar_checklist_item | funcao:instanciar_checklist_etapa, funcao:marcar_checklist_item, funcao:adicionar_item_checklist, funcao:atribuir_item_checklist, funcao:licao_virar_item
E171 | F12 | banco | Criar validar_saida_etapa | funcao:validar_saida_etapa
E172 | F12 | banco | Criar mover_processo_etapa e avancar_processo_por_evento | funcao:mover_processo_etapa, funcao:avancar_processo_por_evento
E173 | F12 | banco | Criar registrar_marco e recalcular_previsoes_processo | funcao:registrar_marco, funcao:recalcular_previsoes_processo
E174 | F12 | banco | Criar calcular_saude_processo, rotina_fechar_dia, pausar_processo e retomar_processo | funcao:calcular_saude_processo, funcao:rotina_fechar_dia, funcao:pausar_processo, funcao:retomar_processo
E175 | F12 | banco | Criar criar_processo, duplicar_processo e cancelar_processo | funcao:criar_processo, funcao:duplicar_processo, funcao:cancelar_processo, funcao:seguir_processo
E176 | F12 | banco | Criar criar_processo_de_cotacao e criar_processo_de_simulacao | funcao:criar_processo_de_cotacao, funcao:criar_processo_de_simulacao
E177 | F12 | banco | Criar alocar_item_pedido, cancelar_pedido, gerar_parcelas_pedido, recalcular_saldo_pedido e os gatilhos de saldo do pedido | funcao:alocar_item_pedido, funcao:cancelar_pedido, funcao:gerar_parcelas_pedido, funcao:recalcular_saldo_pedido, funcao:criar_pedido
E178 | F12 | banco | Criar registrar_evento_rastreio e calcular_free_time | funcao:registrar_evento_rastreio, funcao:calcular_free_time, funcao:criar_embarque
E179 | F12 | banco | Criar executar_conferencia_cruzada e confirmar_recebimento | funcao:executar_conferencia_cruzada, funcao:confirmar_recebimento
E180 | F12 | banco | Criar verificar_conformidade_produto e verificar_conformidade_processo | funcao:verificar_conformidade_produto, funcao:verificar_conformidade_processo
E181 | F12 | banco | Criar sugerir_riscos_processo e decidir_inspecao | funcao:sugerir_riscos_processo, funcao:decidir_inspecao
E182 | F12 | banco | Criar o gatilho registrar_alteracao_dado_bancario e as funções propor_dado_bancario, verificar_dado_bancario, fornecedor_dado_bancario_ler, liberar_pagamento e registrar_envio_pagamento | funcao:registrar_alteracao_dado_bancario, funcao:fornecedor_dado_bancario_ler, funcao:liberar_pagamento, funcao:propor_dado_bancario, funcao:verificar_dado_bancario, funcao:registrar_envio_pagamento, funcao:cumprir_condicao_pagamento, funcao:confirmar_pagamento_fornecedor, funcao:cancelar_pagamento, funcao:registrar_excecao_titular, funcao:desativar_dado_bancario
E183 | F12 | banco | Criar vincular_cambio_pagamento, aprovar_numerario, aprovar_despesa_parceiro e os gatilhos de saldo do contrato de câmbio | funcao:vincular_cambio_pagamento, funcao:aprovar_numerario, funcao:aprovar_despesa_parceiro, funcao:conferir_prestacao_contas, funcao:registrar_pagamento_numerario, funcao:desfazer_vinculo_cambio
E184 | F12 | banco | Criar ratear_custos_processo e fechar_processo | funcao:ratear_custos_processo, funcao:fechar_processo, funcao:importar_custos_simulacao
E185 | F12 | banco | Criar gravar_resultado_simulacao, radar_saldo e registrar_declaracao | funcao:gravar_resultado_simulacao, funcao:radar_saldo, funcao:registrar_declaracao, funcao:registrar_nova_vigencia, funcao:registrar_decisao
E186 | F12 | banco | Criar processar_itens_brutos | funcao:processar_itens_brutos
E187 | F12 | banco | Criar resolver_entidade, desfazer_resolucao e mesclar_fornecedores | funcao:resolver_entidade, funcao:desfazer_resolucao, funcao:mesclar_fornecedores
E188 | F12 | banco | Criar consolidar_relacoes_comerciais e comparar_periodos_importador | funcao:consolidar_relacoes_comerciais, funcao:comparar_periodos_importador
E189 | F12 | banco | Criar recalcular_classe_fornecedor e gerar_evidencias_automaticas | funcao:recalcular_classe_fornecedor, funcao:gerar_evidencias_automaticas
E190 | F12 | banco | Criar promover_item_lista, pontuar_cotacoes e tamanho_amostra_aql | funcao:promover_item_lista, funcao:pontuar_cotacoes, funcao:tamanho_amostra_aql, funcao:aplicar_verificacao, funcao:concluir_verificacao, funcao:importar_lista_sourcing, funcao:enviar_rfq, funcao:registrar_resposta_cotacao, funcao:escolher_cotacao
E191 | F12 | banco | Criar rotina_avaliar_alertas, reconhecer_alerta, resolver_alerta, rotina_atualizar_exposicao_cambial e rotina_limpar_infra | funcao:rotina_avaliar_alertas, funcao:reconhecer_alerta, funcao:resolver_alerta, funcao:rotina_atualizar_exposicao_cambial, funcao:rotina_limpar_infra, funcao:atribuir_alerta, funcao:adiar_alerta, funcao:converter_alerta_em_ocorrencia, funcao:testar_regra_alerta
E192 | F12 | banco | Criar criar_link_publico, validar_link_publico e usuario_pode_exportar | funcao:criar_link_publico, funcao:validar_link_publico, funcao:usuario_pode_exportar, funcao:revogar_link_publico, funcao:reenviar_evento
E193 | F12 | banco | Criar busca_global e painel_indicadores | funcao:busca_global, funcao:painel_indicadores
E194 | F12 | banco | Criar as visões de processo e de início | visao:vw_kanban_processo, visao:vw_processo_resumo, visao:vw_processo_publico, visao:vw_processo_prazos, visao:vw_painel_contadores, visao:vw_excecoes, visao:vw_minhas_pendencias
E195 | F12 | banco | Criar as visões de operação e de financeiro | visao:vw_pedido_saldo, visao:vw_embarque_rastreio, visao:vw_conteiner_free_time, visao:vw_documento_pendente, visao:vw_pagamento_agenda, visao:vw_fluxo_caixa_previsto, visao:vw_custo_previsto_realizado, visao:vw_radar_uso, visao:vw_exposicao_cambial_atual, visao:vw_fornecedor_credito
E196 | F12 | banco | Criar as visões de inteligência, fornecedores e indicadores | visao:vw_importador_resumo, visao:vw_importador_fornecedores, visao:vw_matriz_importador_fornecedor, visao:vw_fornecedor_resumo, visao:vw_fornecedor_placar, visao:vw_cotacao_comparativo, visao:vw_preco_ncm_comparado, visao:vw_fonte_saude, visao:vw_lead_time_etapa, visao:vw_economia_importacao, visao:vw_ncm_atributos
```

## F13 — Banco: auditoria de permissões, testes e cargas iniciais (E197–E220)
Objetivo: fechar o banco. As políticas já nasceram com cada tabela; aqui se prova, papel por papel, que cada um vê e grava só o que a matriz permite, e carrega-se o conhecimento do setor. Saída da fase: nenhum aviso de segurança do Supabase, auditoria de RLS sem pendência, testes de banco verdes e cargas conferidas por contagem.
```
E197 | F13 | teste | Criar a auditoria de RLS no molde do Supply e confrontar pg_policies com a matriz de permissões |
E198 | F13 | teste | Testar por papel as permissões de referência, empresas, parceiros e produtos |
E199 | F13 | teste | Testar por papel as permissões de fornecedores e compra, inclusive o acesso restrito aos dados bancários |
E200 | F13 | teste | Testar por papel as permissões da inteligência |
E201 | F13 | teste | Testar por papel as permissões de processo, logística e aduana |
E202 | F13 | teste | Testar por papel as permissões de financeiro, custos e simulações |
E203 | F13 | teste | Testar por papel as permissões de conhecimento, alertas e tabelas transversais, e o isolamento entre empresas |
E204 | F13 | banco | Criar as políticas do Storage por bucket e testá-las |
E205 | F13 | banco | Ligar a trilha de auditoria nas tabelas sensíveis |
E206 | F13 | banco | Rodar os assessores de segurança e de desempenho do Supabase e corrigir cada apontamento |
E207 | F13 | teste | Testar no banco as funções do processo: criar, mover etapa, checklist, marcos e saúde |
E208 | F13 | teste | Testar no banco as funções financeiras: liberar pagamento, câmbio, rateio, fechamento e Radar |
E209 | F13 | teste | Testar no banco as funções de inteligência: normalização, resolução de nomes, consolidação e classe |
E210 | F13 | dados | Carregar portos, terminais, tarifas e rotas com tempo de trânsito (Brasil, China e Índia) | tabela:local_logistico, tabela:rota_logistica, tabela:tarifa_local
E211 | F13 | dados | Carregar parâmetros fiscais e regimes tributários com vigência e base legal | tabela:parametro_fiscal, tabela:regime_tributario
E212 | F13 | dados | Carregar ICMS por estado e benefícios fiscais estaduais | tabela:icms_uf, tabela:beneficio_fiscal_uf
E213 | F13 | dados | Carregar órgãos anuentes, exigências por NCM de brindes e medidas de defesa comercial | tabela:orgao_anuente, tabela:ncm_exigencia, tabela:medida_defesa_comercial
E214 | F13 | dados | Carregar os tipos de documento com os campos de conferência | tabela:documento_tipo
E215 | F13 | dados | Carregar as categorias de custo | tabela:custo_categoria
E216 | F13 | dados | Carregar as etapas do Kanban, os marcos e a lista de verificação de cada etapa | tabela:kanban_etapa, tabela:kanban_etapa_item_modelo, tabela:marco_tipo
E217 | F13 | dados | Carregar a biblioteca de riscos e as regras de alerta | tabela:risco_catalogo, tabela:regra_alerta
E218 | F13 | dados | Carregar o glossário, os artigos do manual e as dicas contextuais | tabela:glossario_termo, tabela:conhecimento_artigo, tabela:dica_contextual
E219 | F13 | dados | Carregar os modelos de lista de verificação e os modelos de mensagem em inglês e chinês | tabela:verificacao_modelo, tabela:verificacao_modelo_item, tabela:modelo_mensagem
E220 | F13 | dados | Carregar feriados e paradas de 2027 e os dados de demonstração para desenvolvimento | tabela:feriado
```
