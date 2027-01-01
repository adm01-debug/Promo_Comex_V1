
export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type Database = {

  "graphql_public": {
          Tables: {
            [_ in never]: never
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "graphql":
{ Args: { "extensions"?: Json,"operationName"?: string,"query"?: string,"variables"?: Json }; Returns: Json
                           }
          }
          Enums: {
            [_ in never]: never
          }
          CompositeTypes: {
            [_ in never]: never
          }
        },"public": {
          Tables: {
            "acesso_auditoria": {
                  Row: {
                    "acao": string,"antes": Json | null,"ator_user_id": string | null,"colaborador_id": string | null,"criado_em": string,"depois": Json | null,"entidade": string,"entidade_id": string | null,"id": number,"origem": string | null,"tenant_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "acao": string,"antes"?: Json | null,"ator_user_id"?: string | null,"colaborador_id"?: string | null,"criado_em"?: string,"depois"?: Json | null,"entidade": string,"entidade_id"?: string | null,"id"?: number,"origem"?: string | null,"tenant_id"?: string | null
                  }
                  Update: {
                    "acao"?: string,"antes"?: Json | null,"ator_user_id"?: string | null,"colaborador_id"?: string | null,"criado_em"?: string,"depois"?: Json | null,"entidade"?: string,"entidade_id"?: string | null,"id"?: number,"origem"?: string | null,"tenant_id"?: string | null
                  }
                  Relationships: [

                  ]
                },"acesso_delegacao": {
                  Row: {
                    "criado_em": string,"de_colaborador": string,"fim": string,"id": string,"inicio": string,"papeis": (string)[],"para_colaborador": string,"revogada_em": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "criado_em"?: string,"de_colaborador": string,"fim": string,"id"?: string,"inicio"?: string,"papeis"?: (string)[],"para_colaborador": string,"revogada_em"?: string | null
                  }
                  Update: {
                    "criado_em"?: string,"de_colaborador"?: string,"fim"?: string,"id"?: string,"inicio"?: string,"papeis"?: (string)[],"para_colaborador"?: string,"revogada_em"?: string | null
                  }
                  Relationships: [

                  ]
                },"acesso_papeis": {
                  Row: {
                    "ativo": boolean,"atualizado_em": string,"colaborador_id": string,"desde": string,"id": string,"origem_evento_id": string | null,"papel": string,"sistema": string,"valido_ate": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"atualizado_em"?: string,"colaborador_id": string,"desde"?: string,"id"?: string,"origem_evento_id"?: string | null,"papel": string,"sistema": string,"valido_ate"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"atualizado_em"?: string,"colaborador_id"?: string,"desde"?: string,"id"?: string,"origem_evento_id"?: string | null,"papel"?: string,"sistema"?: string,"valido_ate"?: string | null
                  }
                  Relationships: [

                  ]
                },"acesso_usuario": {
                  Row: {
                    "ativo": boolean,"atualizado_em": string,"auth_user_id": string | null,"cargo_id": string | null,"chefe_id": string | null,"colaborador_id": string | null,"departamento_id": string | null,"dp_atualizado_em": string | null,"dp_colaborador_id": string | null,"email": string,"situacao": string | null,"time_id": string | null,"user_id": string | null,"valido_ate": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"atualizado_em"?: string,"auth_user_id"?: string | null,"cargo_id"?: string | null,"chefe_id"?: string | null,"colaborador_id"?: string | null,"departamento_id"?: string | null,"dp_atualizado_em"?: string | null,"dp_colaborador_id"?: string | null,"email"?: string,"situacao"?: string | null,"time_id"?: string | null,"user_id"?: string | null,"valido_ate"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"atualizado_em"?: string,"auth_user_id"?: string | null,"cargo_id"?: string | null,"chefe_id"?: string | null,"colaborador_id"?: string | null,"departamento_id"?: string | null,"dp_atualizado_em"?: string | null,"dp_colaborador_id"?: string | null,"email"?: string,"situacao"?: string | null,"time_id"?: string | null,"user_id"?: string | null,"valido_ate"?: string | null
                  }
                  Relationships: [

                  ]
                },"anexo": {
                  Row: {
                    "bucket": string,"caminho": string,"cancelado_em": string | null,"cancelado_por": string | null,"categoria": string | null,"compartilhavel": boolean,"created_at": string,"created_by": string | null,"descricao": string | null,"entidade_id": string,"entidade_tipo": string,"enviado_por": string | null,"enviado_por_link_id": string | null,"hash_sha256": string,"id": string,"motivo_cancelamento": string | null,"nome_arquivo": string,"substitui_id": string | null,"tamanho_bytes": number,"tenant_id": string,"tipo_mime": string,"updated_at": string,"updated_by": string | null,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "bucket": string,"caminho": string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"categoria"?: string | null,"compartilhavel"?: boolean,"created_at"?: string,"created_by"?: string | null,"descricao"?: string | null,"entidade_id": string,"entidade_tipo": string,"enviado_por"?: string | null,"enviado_por_link_id"?: string | null,"hash_sha256": string,"id"?: string,"motivo_cancelamento"?: string | null,"nome_arquivo": string,"substitui_id"?: string | null,"tamanho_bytes": number,"tenant_id": string,"tipo_mime": string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: number
                  }
                  Update: {
                    "bucket"?: string,"caminho"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"categoria"?: string | null,"compartilhavel"?: boolean,"created_at"?: string,"created_by"?: string | null,"descricao"?: string | null,"entidade_id"?: string,"entidade_tipo"?: string,"enviado_por"?: string | null,"enviado_por_link_id"?: string | null,"hash_sha256"?: string,"id"?: string,"motivo_cancelamento"?: string | null,"nome_arquivo"?: string,"substitui_id"?: string | null,"tamanho_bytes"?: number,"tenant_id"?: string,"tipo_mime"?: string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "anexo_enviado_por_link_id_fkey"
      columns: ["enviado_por_link_id"]
isOneToOne: false
      referencedRelation: "link_publico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "anexo_substitui_id_fkey"
      columns: ["substitui_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "anexo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"atividade": {
                  Row: {
                    "ator_externo": string | null,"ator_id": string | null,"created_at": string,"created_by": string | null,"detalhe": NonNullable<Json>,"entidade_id": string,"entidade_tipo": string,"id": string,"ocorrido_em": string,"origem": string,"processo_id": string | null,"tenant_id": string,"tipo": string,"titulo": string
                  }
                  ComputedFields: never
                  Insert: {
                    "ator_externo"?: string | null,"ator_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"detalhe"?: NonNullable<Json>,"entidade_id": string,"entidade_tipo": string,"id"?: string,"ocorrido_em"?: string,"origem"?: string,"processo_id"?: string | null,"tenant_id": string,"tipo": string,"titulo": string
                  }
                  Update: {
                    "ator_externo"?: string | null,"ator_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"detalhe"?: NonNullable<Json>,"entidade_id"?: string,"entidade_tipo"?: string,"id"?: string,"ocorrido_em"?: string,"origem"?: string,"processo_id"?: string | null,"tenant_id"?: string,"tipo"?: string,"titulo"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "atividade_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"audit_logs": {
                  Row: {
                    "action_type": Database["public"]['Enums']["audit_action_type"],"created_at": string,"entity_description": string | null,"entity_id": string | null,"entity_type": Database["public"]['Enums']["audit_entity_type"],"hash_anterior": string,"id": string,"ip_address": string | null,"metadata": Json | null,"new_values": Json | null,"old_values": Json | null,"organization_id": string | null,"registro_hash": string,"sequencia": number,"tenant_id": string | null,"user_agent": string | null,"user_email": string | null,"user_id": string | null,"user_name": string | null,"audit_log_conteudo_canonico": string | null
                  }
                  ComputedFields: "audit_log_conteudo_canonico"
                  Insert: {
                    "action_type": Database["public"]['Enums']["audit_action_type"],"created_at"?: string,"entity_description"?: string | null,"entity_id"?: string | null,"entity_type": Database["public"]['Enums']["audit_entity_type"],"hash_anterior"?: string,"id"?: string,"ip_address"?: string | null,"metadata"?: Json | null,"new_values"?: Json | null,"old_values"?: Json | null,"organization_id"?: string | null,"registro_hash"?: string,"sequencia"?: number,"tenant_id"?: string | null,"user_agent"?: string | null,"user_email"?: string | null,"user_id"?: string | null,"user_name"?: string | null
                  }
                  Update: {
                    "action_type"?: Database["public"]['Enums']["audit_action_type"],"created_at"?: string,"entity_description"?: string | null,"entity_id"?: string | null,"entity_type"?: Database["public"]['Enums']["audit_entity_type"],"hash_anterior"?: string,"id"?: string,"ip_address"?: string | null,"metadata"?: Json | null,"new_values"?: Json | null,"old_values"?: Json | null,"organization_id"?: string | null,"registro_hash"?: string,"sequencia"?: number,"tenant_id"?: string | null,"user_agent"?: string | null,"user_email"?: string | null,"user_id"?: string | null,"user_name"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "audit_logs_organization_id_fkey"
      columns: ["organization_id"]
isOneToOne: false
      referencedRelation: "organizations"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "audit_logs_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"audit_logs_ancora": {
                  Row: {
                    "atualizado_em": string,"id": boolean,"registro_hash": string,"sequencia": number
                  }
                  ComputedFields: never
                  Insert: {
                    "atualizado_em"?: string,"id"?: boolean,"registro_hash": string,"sequencia": number
                  }
                  Update: {
                    "atualizado_em"?: string,"id"?: boolean,"registro_hash"?: string,"sequencia"?: number
                  }
                  Relationships: [

                  ]
                },"busca_plataforma": {
                  Row: {
                    "buscado_por_id": string | null,"codigo": string | null,"concluida_em": string | null,"created_at": string,"created_by": string | null,"duracao_ms": number | null,"estado": string,"execucao_id": string | null,"executada_em": string,"filtros": NonNullable<Json>,"id": number,"itens_encontrados": number,"itens_lidos": number,"lista_id": string | null,"motivo_falha_md": string | null,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"termo": string,"termo_normalizado": string,"termos_uso_md": string | null,"updated_at": string,"updated_by": string | null,"url_busca": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "buscado_por_id"?: string | null,"codigo"?: string | null,"concluida_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"duracao_ms"?: number | null,"estado"?: string,"execucao_id"?: string | null,"executada_em"?: string,"filtros"?: NonNullable<Json>,"id"?: number,"itens_encontrados"?: number,"itens_lidos"?: number,"lista_id"?: string | null,"motivo_falha_md"?: string | null,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"termo": string,"termo_normalizado": string,"termos_uso_md"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_busca"?: string | null
                  }
                  Update: {
                    "buscado_por_id"?: string | null,"codigo"?: string | null,"concluida_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"duracao_ms"?: number | null,"estado"?: string,"execucao_id"?: string | null,"executada_em"?: string,"filtros"?: NonNullable<Json>,"id"?: number,"itens_encontrados"?: number,"itens_lidos"?: number,"lista_id"?: string | null,"motivo_falha_md"?: string | null,"plataforma"?: Database["public"]['Enums']["plataforma_fornecedor"],"termo"?: string,"termo_normalizado"?: string,"termos_uso_md"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_busca"?: string | null
                  }
                  Relationships: [

                  ]
                },"busca_plataforma_passo": {
                  Row: {
                    "busca_id": number,"created_at": string,"detalhe_md": string | null,"duracao_ms": number | null,"etapa": string,"http_status": number | null,"id": string,"itens_vistos": number,"ordem": number,"situacao": string,"updated_at": string,"url": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "busca_id": number,"created_at"?: string,"detalhe_md"?: string | null,"duracao_ms"?: number | null,"etapa": string,"http_status"?: number | null,"id"?: string,"itens_vistos"?: number,"ordem": number,"situacao"?: string,"updated_at"?: string,"url"?: string | null
                  }
                  Update: {
                    "busca_id"?: number,"created_at"?: string,"detalhe_md"?: string | null,"duracao_ms"?: number | null,"etapa"?: string,"http_status"?: number | null,"id"?: string,"itens_vistos"?: number,"ordem"?: number,"situacao"?: string,"updated_at"?: string,"url"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "busca_plataforma_passo_busca_id_fkey"
      columns: ["busca_id"]
isOneToOne: false
      referencedRelation: "busca_plataforma"
      referencedColumns: ["id"]
    }
                  ]
                },"chave_mestra_alvo": {
                  Row: {
                    "criado_em": string,"entidade": string,"tabela": string
                  }
                  ComputedFields: never
                  Insert: {
                    "criado_em"?: string,"entidade": string,"tabela": string
                  }
                  Update: {
                    "criado_em"?: string,"entidade"?: string,"tabela"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "chave_mestra_alvo_entidade_fkey"
      columns: ["entidade"]
isOneToOne: false
      referencedRelation: "chave_mestra_registro"
      referencedColumns: ["entidade"]
    }
                  ]
                },"chave_mestra_registro": {
                  Row: {
                    "coluna": string,"comentario": string,"criado_em": string,"dono": string,"entidade": string,"tipo": string
                  }
                  ComputedFields: never
                  Insert: {
                    "coluna": string,"comentario": string,"criado_em"?: string,"dono": string,"entidade": string,"tipo": string
                  }
                  Update: {
                    "coluna"?: string,"comentario"?: string,"criado_em"?: string,"dono"?: string,"entidade"?: string,"tipo"?: string
                  }
                  Relationships: [

                  ]
                },"comentario": {
                  Row: {
                    "autor_id": string,"cancelado_em": string | null,"created_at": string,"created_by": string | null,"editado_em": string | null,"entidade_id": string,"entidade_tipo": string,"fixado": boolean,"id": string,"mencoes": (string)[],"respondendo_a_id": string | null,"tenant_id": string,"texto": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "autor_id"?: string,"cancelado_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"editado_em"?: string | null,"entidade_id": string,"entidade_tipo": string,"fixado"?: boolean,"id"?: string,"mencoes"?: (string)[],"respondendo_a_id"?: string | null,"tenant_id": string,"texto": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "autor_id"?: string,"cancelado_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"editado_em"?: string | null,"entidade_id"?: string,"entidade_tipo"?: string,"fixado"?: boolean,"id"?: string,"mencoes"?: (string)[],"respondendo_a_id"?: string | null,"tenant_id"?: string,"texto"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "comentario_respondendo_a_id_fkey"
      columns: ["respondendo_a_id"]
isOneToOne: false
      referencedRelation: "comentario"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "comentario_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"configuracao_sistema": {
                  Row: {
                    "chave": string,"created_at": string,"created_by": string | null,"descricao": string,"editavel_por": string,"id": string,"tenant_id": string,"tipo_valor": string,"updated_at": string,"updated_by": string | null,"valor": NonNullable<Json>
                  }
                  ComputedFields: never
                  Insert: {
                    "chave": string,"created_at"?: string,"created_by"?: string | null,"descricao": string,"editavel_por"?: string,"id"?: string,"tenant_id": string,"tipo_valor": string,"updated_at"?: string,"updated_by"?: string | null,"valor": NonNullable<Json>
                  }
                  Update: {
                    "chave"?: string,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"editavel_por"?: string,"id"?: string,"tenant_id"?: string,"tipo_valor"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor"?: NonNullable<Json>
                  }
                  Relationships: [
                    {
      foreignKeyName: "configuracao_sistema_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"contratos_produzidos": {
                  Row: {
                    "chave_negocio": string | null,"criado_em": string,"dono": string,"tipo": string,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "chave_negocio"?: string | null,"criado_em"?: string,"dono": string,"tipo": string,"versao"?: number
                  }
                  Update: {
                    "chave_negocio"?: string | null,"criado_em"?: string,"dono"?: string,"tipo"?: string,"versao"?: number
                  }
                  Relationships: [

                  ]
                },"cron_heartbeats": {
                  Row: {
                    "error_count": number,"job_name": string,"last_error": string | null,"last_run_at": string,"last_status": string,"run_count": number,"success_count": number,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "error_count"?: number,"job_name": string,"last_error"?: string | null,"last_run_at"?: string,"last_status"?: string,"run_count"?: number,"success_count"?: number,"updated_at"?: string
                  }
                  Update: {
                    "error_count"?: number,"job_name"?: string,"last_error"?: string | null,"last_run_at"?: string,"last_status"?: string,"run_count"?: number,"success_count"?: number,"updated_at"?: string
                  }
                  Relationships: [

                  ]
                },"cron_watchdog_seen": {
                  Row: {
                    "first_seen": string,"jobid": number,"jobname": string
                  }
                  ComputedFields: never
                  Insert: {
                    "first_seen"?: string,"jobid": number,"jobname": string
                  }
                  Update: {
                    "first_seen"?: string,"jobid"?: number,"jobname"?: string
                  }
                  Relationships: [

                  ]
                },"dependency_health": {
                  Row: {
                    "id": boolean,"payload": NonNullable<Json>,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "id"?: boolean,"payload": NonNullable<Json>,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "id"?: boolean,"payload"?: NonNullable<Json>,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [

                  ]
                },"dependency_health_history": {
                  Row: {
                    "barrel_imports": number,"created_at": string,"created_by": string | null,"drift_count": number,"generated_at": string,"id": string,"payload": NonNullable<Json>
                  }
                  ComputedFields: never
                  Insert: {
                    "barrel_imports"?: number,"created_at"?: string,"created_by"?: string | null,"drift_count"?: number,"generated_at"?: string,"id"?: string,"payload": NonNullable<Json>
                  }
                  Update: {
                    "barrel_imports"?: number,"created_at"?: string,"created_by"?: string | null,"drift_count"?: number,"generated_at"?: string,"id"?: string,"payload"?: NonNullable<Json>
                  }
                  Relationships: [

                  ]
                },"edge_function_calls": {
                  Row: {
                    "checked_at": string | null,"fired_at": string,"function_name": string,"outcome": string | null,"request_id": number,"status_code": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "checked_at"?: string | null,"fired_at"?: string,"function_name": string,"outcome"?: string | null,"request_id": number,"status_code"?: number | null
                  }
                  Update: {
                    "checked_at"?: string | null,"fired_at"?: string,"function_name"?: string,"outcome"?: string | null,"request_id"?: number,"status_code"?: number | null
                  }
                  Relationships: [

                  ]
                },"embarque_registro": {
                  Row: {
                    "agente_carga_nome_bruto": string | null,"armador_bruto": string | null,"bl_numero": string | null,"bl_pai_numero": string | null,"campos_ausentes": (string)[],"codigo_hs": string | null,"consignatario_e_agente": boolean,"conteineres": (string)[],"created_at": string,"created_by": string | null,"dado_espelho": boolean,"data_chegada": string | null,"data_embarque": string | null,"data_registro": string,"descricao_produto": string | null,"execucao_id": string | null,"exportador_endereco": string | null,"exportador_nome_bruto": string | null,"fabricante_nome_bruto": string | null,"fcl_lcl": string | null,"fonte_id": string,"fornecedor_id": string | null,"frete_usd": number | null,"hash_dedup": string,"id": string,"id_externo": string | null,"importador_cnpj": string | null,"importador_id": string | null,"importador_nome_bruto": string,"incoterm_codigo": string | null,"item_bruto_id": string | null,"modal": string | null,"moeda_codigo": string | null,"navio": string | null,"ncm_codigo": string | null,"ncm_digitos": number | null,"notify_nome_bruto": string | null,"origem_valor": string,"pais_origem_id": string | null,"pais_reportante_id": string | null,"peso_bruto_kg": number | null,"peso_liquido_kg": number | null,"porto_destino_bruto": string | null,"porto_destino_id": string | null,"porto_origem_bruto": string | null,"porto_origem_id": string | null,"preco_por_kg_usd": number | null,"quantidade": number | null,"tenant_id": string,"teus": number | null,"tipo_bl": string,"tipo_conteiner": string | null,"unidade_bruta": string | null,"updated_at": string,"updated_by": string | null,"valor_total": number | null,"valor_usd": number | null,"viagem": string | null,"volumes": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "agente_carga_nome_bruto"?: string | null,"armador_bruto"?: string | null,"bl_numero"?: string | null,"bl_pai_numero"?: string | null,"campos_ausentes"?: (string)[],"codigo_hs"?: string | null,"consignatario_e_agente"?: boolean,"conteineres"?: (string)[],"created_at"?: string,"created_by"?: string | null,"dado_espelho"?: boolean,"data_chegada"?: string | null,"data_embarque"?: string | null,"data_registro": string,"descricao_produto"?: string | null,"execucao_id"?: string | null,"exportador_endereco"?: string | null,"exportador_nome_bruto"?: string | null,"fabricante_nome_bruto"?: string | null,"fcl_lcl"?: string | null,"fonte_id": string,"fornecedor_id"?: string | null,"frete_usd"?: number | null,"hash_dedup": string,"id"?: string,"id_externo"?: string | null,"importador_cnpj"?: string | null,"importador_id"?: string | null,"importador_nome_bruto": string,"incoterm_codigo"?: string | null,"item_bruto_id"?: string | null,"modal"?: string | null,"moeda_codigo"?: string | null,"navio"?: string | null,"ncm_codigo"?: string | null,"ncm_digitos"?: number | null,"notify_nome_bruto"?: string | null,"origem_valor"?: string,"pais_origem_id"?: string | null,"pais_reportante_id"?: string | null,"peso_bruto_kg"?: number | null,"peso_liquido_kg"?: number | null,"porto_destino_bruto"?: string | null,"porto_destino_id"?: string | null,"porto_origem_bruto"?: string | null,"porto_origem_id"?: string | null,"preco_por_kg_usd"?: never,"quantidade"?: number | null,"tenant_id": string,"teus"?: number | null,"tipo_bl"?: string,"tipo_conteiner"?: string | null,"unidade_bruta"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total"?: number | null,"valor_usd"?: number | null,"viagem"?: string | null,"volumes"?: number | null
                  }
                  Update: {
                    "agente_carga_nome_bruto"?: string | null,"armador_bruto"?: string | null,"bl_numero"?: string | null,"bl_pai_numero"?: string | null,"campos_ausentes"?: (string)[],"codigo_hs"?: string | null,"consignatario_e_agente"?: boolean,"conteineres"?: (string)[],"created_at"?: string,"created_by"?: string | null,"dado_espelho"?: boolean,"data_chegada"?: string | null,"data_embarque"?: string | null,"data_registro"?: string,"descricao_produto"?: string | null,"execucao_id"?: string | null,"exportador_endereco"?: string | null,"exportador_nome_bruto"?: string | null,"fabricante_nome_bruto"?: string | null,"fcl_lcl"?: string | null,"fonte_id"?: string,"fornecedor_id"?: string | null,"frete_usd"?: number | null,"hash_dedup"?: string,"id"?: string,"id_externo"?: string | null,"importador_cnpj"?: string | null,"importador_id"?: string | null,"importador_nome_bruto"?: string,"incoterm_codigo"?: string | null,"item_bruto_id"?: string | null,"modal"?: string | null,"moeda_codigo"?: string | null,"navio"?: string | null,"ncm_codigo"?: string | null,"ncm_digitos"?: number | null,"notify_nome_bruto"?: string | null,"origem_valor"?: string,"pais_origem_id"?: string | null,"pais_reportante_id"?: string | null,"peso_bruto_kg"?: number | null,"peso_liquido_kg"?: number | null,"porto_destino_bruto"?: string | null,"porto_destino_id"?: string | null,"porto_origem_bruto"?: string | null,"porto_origem_id"?: string | null,"preco_por_kg_usd"?: never,"quantidade"?: number | null,"tenant_id"?: string,"teus"?: number | null,"tipo_bl"?: string,"tipo_conteiner"?: string | null,"unidade_bruta"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total"?: number | null,"valor_usd"?: number | null,"viagem"?: string | null,"volumes"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "embarque_registro_execucao_id_fkey"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "fonte_execucao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_registro_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_registro_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_registro_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "embarque_registro_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_registro_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "embarque_registro_item_bruto_id_fkey"
      columns: ["item_bruto_id"]
isOneToOne: false
      referencedRelation: "fonte_item_bruto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_registro_pais_origem_id_fkey"
      columns: ["pais_origem_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_registro_pais_reportante_id_fkey"
      columns: ["pais_reportante_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_registro_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"empresa": {
                  Row: {
                    "ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"cep": string | null,"cidade": string,"cnae_principal": string | null,"cnpj": string,"contribuinte_icms": boolean,"created_at": string,"created_by": string | null,"empresa_tenant_id": string,"endereco": string | null,"finance_empresa_id": string | null,"id": string,"inscricao_estadual": string | null,"matriz_id": string | null,"motivo_cancelamento": string | null,"nome_fantasia": string | null,"radar_limite_usd": number | null,"radar_modalidade": string,"radar_valido_ate": string | null,"razao_social": string,"regime": string,"tenant_id": string,"uf_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cep"?: string | null,"cidade": string,"cnae_principal"?: string | null,"cnpj": string,"contribuinte_icms"?: boolean,"created_at"?: string,"created_by"?: string | null,"empresa_tenant_id": string,"endereco"?: string | null,"finance_empresa_id"?: string | null,"id"?: string,"inscricao_estadual"?: string | null,"matriz_id"?: string | null,"motivo_cancelamento"?: string | null,"nome_fantasia"?: string | null,"radar_limite_usd"?: number | null,"radar_modalidade"?: string,"radar_valido_ate"?: string | null,"razao_social": string,"regime": string,"tenant_id": string,"uf_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cep"?: string | null,"cidade"?: string,"cnae_principal"?: string | null,"cnpj"?: string,"contribuinte_icms"?: boolean,"created_at"?: string,"created_by"?: string | null,"empresa_tenant_id"?: string,"endereco"?: string | null,"finance_empresa_id"?: string | null,"id"?: string,"inscricao_estadual"?: string | null,"matriz_id"?: string | null,"motivo_cancelamento"?: string | null,"nome_fantasia"?: string | null,"radar_limite_usd"?: number | null,"radar_modalidade"?: string,"radar_valido_ate"?: string | null,"razao_social"?: string,"regime"?: string,"tenant_id"?: string,"uf_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "empresa_empresa_tenant_id_fkey"
      columns: ["empresa_tenant_id"]
isOneToOne: true
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "empresa_matriz_id_fkey"
      columns: ["matriz_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "empresa_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "empresa_uf_id_fkey"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"etiqueta": {
                  Row: {
                    "cor": string,"created_at": string,"created_by": string | null,"escopo": string,"id": string,"nome": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cor": string,"created_at"?: string,"created_by"?: string | null,"escopo"?: string,"id"?: string,"nome": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cor"?: string,"created_at"?: string,"created_by"?: string | null,"escopo"?: string,"id"?: string,"nome"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "etiqueta_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"etiqueta_vinculo": {
                  Row: {
                    "created_at": string,"created_by": string | null,"entidade_id": string,"entidade_tipo": string,"etiqueta_id": string,"id": string,"tenant_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"entidade_id": string,"entidade_tipo": string,"etiqueta_id": string,"id"?: string,"tenant_id": string
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"entidade_id"?: string,"entidade_tipo"?: string,"etiqueta_id"?: string,"id"?: string,"tenant_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "etiqueta_vinculo_etiqueta_id_fkey"
      columns: ["etiqueta_id"]
isOneToOne: false
      referencedRelation: "etiqueta"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "etiqueta_vinculo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"evento_destinos": {
                  Row: {
                    "ativo": boolean,"criado_em": string,"max_tentativas": number,"nome": string,"nome_chave": string,"segredo_env": string,"tipos": (string)[],"url": string
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"criado_em"?: string,"max_tentativas"?: number,"nome": string,"nome_chave"?: string,"segredo_env": string,"tipos"?: (string)[],"url": string
                  }
                  Update: {
                    "ativo"?: boolean,"criado_em"?: string,"max_tentativas"?: number,"nome"?: string,"nome_chave"?: string,"segredo_env"?: string,"tipos"?: (string)[],"url"?: string
                  }
                  Relationships: [

                  ]
                },"evento_inbox": {
                  Row: {
                    "dados": NonNullable<Json>,"evento_id": string,"ids": NonNullable<Json>,"motivo": string | null,"ocorrido_em": string | null,"origem": string | null,"processado_em": string | null,"recebido_em": string,"tipo": string
                  }
                  ComputedFields: never
                  Insert: {
                    "dados"?: NonNullable<Json>,"evento_id": string,"ids"?: NonNullable<Json>,"motivo"?: string | null,"ocorrido_em"?: string | null,"origem"?: string | null,"processado_em"?: string | null,"recebido_em"?: string,"tipo": string
                  }
                  Update: {
                    "dados"?: NonNullable<Json>,"evento_id"?: string,"ids"?: NonNullable<Json>,"motivo"?: string | null,"ocorrido_em"?: string | null,"origem"?: string | null,"processado_em"?: string | null,"recebido_em"?: string,"tipo"?: string
                  }
                  Relationships: [

                  ]
                },"evento_inbox_erros": {
                  Row: {
                    "erro": string,"evento_id": string,"primeiro_em": string,"resolvido_em": string | null,"tentativas": number,"tipo": string,"ultimo_em": string
                  }
                  ComputedFields: never
                  Insert: {
                    "erro": string,"evento_id": string,"primeiro_em"?: string,"resolvido_em"?: string | null,"tentativas"?: number,"tipo": string,"ultimo_em"?: string
                  }
                  Update: {
                    "erro"?: string,"evento_id"?: string,"primeiro_em"?: string,"resolvido_em"?: string | null,"tentativas"?: number,"tipo"?: string,"ultimo_em"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "evento_inbox_erros_evento_id_fkey"
      columns: ["evento_id"]
isOneToOne: true
      referencedRelation: "evento_inbox"
      referencedColumns: ["evento_id"]
    }
                  ]
                },"evento_publicacao_falha": {
                  Row: {
                    "chave_negocio": string | null,"criado_em": string,"dados": Json | null,"evento_id": string | null,"id": number,"ids": Json | null,"motivo": string,"origem": string | null,"republicado_em": string | null,"tipo": string,"versao": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "chave_negocio"?: string | null,"criado_em"?: string,"dados"?: Json | null,"evento_id"?: string | null,"id"?: number,"ids"?: Json | null,"motivo": string,"origem"?: string | null,"republicado_em"?: string | null,"tipo": string,"versao"?: number | null
                  }
                  Update: {
                    "chave_negocio"?: string | null,"criado_em"?: string,"dados"?: Json | null,"evento_id"?: string | null,"id"?: number,"ids"?: Json | null,"motivo"?: string,"origem"?: string | null,"republicado_em"?: string | null,"tipo"?: string,"versao"?: number | null
                  }
                  Relationships: [

                  ]
                },"excecao_exportacao": {
                  Row: {
                    "autorizada_por": string,"created_at": string,"created_by": string | null,"escopo": string,"evidencia_anexo_id": string | null,"id": string,"motivo": string,"revogada_em": string | null,"revogada_por": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"usuario_id": string,"valida_ate": string,"valida_de": string
                  }
                  ComputedFields: never
                  Insert: {
                    "autorizada_por": string,"created_at"?: string,"created_by"?: string | null,"escopo": string,"evidencia_anexo_id"?: string | null,"id"?: string,"motivo": string,"revogada_em"?: string | null,"revogada_por"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id": string,"valida_ate": string,"valida_de"?: string
                  }
                  Update: {
                    "autorizada_por"?: string,"created_at"?: string,"created_by"?: string | null,"escopo"?: string,"evidencia_anexo_id"?: string | null,"id"?: string,"motivo"?: string,"revogada_em"?: string | null,"revogada_por"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string,"valida_ate"?: string,"valida_de"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "excecao_exportacao_evidencia_anexo_id_fkey"
      columns: ["evidencia_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "excecao_exportacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fonte_consumo": {
                  Row: {
                    "created_at": string,"created_by": string | null,"creditos": number | null,"custo_usd": number | null,"descricao": string | null,"execucao_id": string | null,"fonte_id": string,"id": string,"ocorrido_em": string,"operacao": string,"resultados": number | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"usuario_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"creditos"?: number | null,"custo_usd"?: number | null,"descricao"?: string | null,"execucao_id"?: string | null,"fonte_id": string,"id"?: string,"ocorrido_em"?: string,"operacao": string,"resultados"?: number | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"creditos"?: number | null,"custo_usd"?: number | null,"descricao"?: string | null,"execucao_id"?: string | null,"fonte_id"?: string,"id"?: string,"ocorrido_em"?: string,"operacao"?: string,"resultados"?: number | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fonte_consumo_execucao_id_fkey"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "fonte_execucao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fonte_consumo_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fonte_consumo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fonte_dados": {
                  Row: {
                    "ativa": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"categoria": string,"cobertura_md": string | null,"codigo": string,"configuracao": NonNullable<Json>,"created_at": string,"created_by": string | null,"custo_por_consulta_usd": number | null,"frequencia_cron": string | null,"id": string,"limite_requisicoes": string | null,"motivo_cancelamento": string | null,"nome": string,"orcamento_mensal_usd": number | null,"paga": boolean,"prioridade": number,"termos_uso_md": string | null,"tipo": string,"ultima_execucao_em": string | null,"ultima_situacao": string | null,"updated_at": string,"updated_by": string | null,"url_base": string | null,"url_documentacao": string | null,"variavel_segredo": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativa"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"categoria": string,"cobertura_md"?: string | null,"codigo": string,"configuracao"?: NonNullable<Json>,"created_at"?: string,"created_by"?: string | null,"custo_por_consulta_usd"?: number | null,"frequencia_cron"?: string | null,"id"?: string,"limite_requisicoes"?: string | null,"motivo_cancelamento"?: string | null,"nome": string,"orcamento_mensal_usd"?: number | null,"paga"?: boolean,"prioridade"?: number,"termos_uso_md"?: string | null,"tipo": string,"ultima_execucao_em"?: string | null,"ultima_situacao"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_base"?: string | null,"url_documentacao"?: string | null,"variavel_segredo"?: string | null
                  }
                  Update: {
                    "ativa"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"categoria"?: string,"cobertura_md"?: string | null,"codigo"?: string,"configuracao"?: NonNullable<Json>,"created_at"?: string,"created_by"?: string | null,"custo_por_consulta_usd"?: number | null,"frequencia_cron"?: string | null,"id"?: string,"limite_requisicoes"?: string | null,"motivo_cancelamento"?: string | null,"nome"?: string,"orcamento_mensal_usd"?: number | null,"paga"?: boolean,"prioridade"?: number,"termos_uso_md"?: string | null,"tipo"?: string,"ultima_execucao_em"?: string | null,"ultima_situacao"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_base"?: string | null,"url_documentacao"?: string | null,"variavel_segredo"?: string | null
                  }
                  Relationships: [

                  ]
                },"fonte_execucao": {
                  Row: {
                    "concluida_em": string | null,"correlacao_id": string,"created_at": string,"created_by": string | null,"creditos_consumidos": number | null,"custo_usd": number | null,"erro_resumo": string | null,"fonte_id": string,"gatilho": string,"id": string,"iniciada_em": string,"itens_atualizados": number,"itens_com_erro": number,"itens_duplicados": number,"itens_lidos": number,"itens_novos": number,"parametros": NonNullable<Json>,"situacao": string,"solicitada_por": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "concluida_em"?: string | null,"correlacao_id"?: string,"created_at"?: string,"created_by"?: string | null,"creditos_consumidos"?: number | null,"custo_usd"?: number | null,"erro_resumo"?: string | null,"fonte_id": string,"gatilho": string,"id"?: string,"iniciada_em"?: string,"itens_atualizados"?: number,"itens_com_erro"?: number,"itens_duplicados"?: number,"itens_lidos"?: number,"itens_novos"?: number,"parametros"?: NonNullable<Json>,"situacao"?: string,"solicitada_por"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "concluida_em"?: string | null,"correlacao_id"?: string,"created_at"?: string,"created_by"?: string | null,"creditos_consumidos"?: number | null,"custo_usd"?: number | null,"erro_resumo"?: string | null,"fonte_id"?: string,"gatilho"?: string,"id"?: string,"iniciada_em"?: string,"itens_atualizados"?: number,"itens_com_erro"?: number,"itens_duplicados"?: number,"itens_lidos"?: number,"itens_novos"?: number,"parametros"?: NonNullable<Json>,"situacao"?: string,"solicitada_por"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fonte_execucao_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fonte_execucao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fonte_item_bruto": {
                  Row: {
                    "erro_processamento": string | null,"execucao_id": string,"fonte_id": string,"hash_conteudo": string,"id": string,"id_externo": string | null,"organization_id": string,"payload": NonNullable<Json>,"processado_em": string | null,"recebido_em": string,"tipo_item": string
                  }
                  ComputedFields: never
                  Insert: {
                    "erro_processamento"?: string | null,"execucao_id": string,"fonte_id": string,"hash_conteudo": string,"id"?: string,"id_externo"?: string | null,"organization_id": string,"payload": NonNullable<Json>,"processado_em"?: string | null,"recebido_em"?: string,"tipo_item": string
                  }
                  Update: {
                    "erro_processamento"?: string | null,"execucao_id"?: string,"fonte_id"?: string,"hash_conteudo"?: string,"id"?: string,"id_externo"?: string | null,"organization_id"?: string,"payload"?: NonNullable<Json>,"processado_em"?: string | null,"recebido_em"?: string,"tipo_item"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "fonte_item_bruto_execucao_id_fkey"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "fonte_execucao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fonte_item_bruto_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fonte_item_bruto_organization_id_fkey"
      columns: ["organization_id"]
isOneToOne: false
      referencedRelation: "organizations"
      referencedColumns: ["id"]
    }
                  ]
                },"fornecedor_alias": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"confirmado": boolean,"created_at": string,"created_by": string | null,"fonte_id": string | null,"fornecedor_id": string,"id": string,"idioma": string,"motivo_cancelamento": string | null,"nome_bruto": string,"nome_normalizado": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"confirmado"?: boolean,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"fornecedor_id": string,"id"?: string,"idioma"?: string,"motivo_cancelamento"?: string | null,"nome_bruto": string,"nome_normalizado": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"confirmado"?: boolean,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"fornecedor_id"?: string,"id"?: string,"idioma"?: string,"motivo_cancelamento"?: string | null,"nome_bruto"?: string,"nome_normalizado"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_alias_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_alias_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_alias_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_alias_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fornecedor_classe_evidencia": {
                  Row: {
                    "anexo_id": string | null,"aponta_para": string,"automatica": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"descricao": string,"fonte_id": string | null,"fonte_url": string | null,"fornecedor_id": string,"id": string,"motivo_cancelamento": string | null,"observado_em": string,"peso": number,"registrado_por": string | null,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"aponta_para": string,"automatica"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao": string,"fonte_id"?: string | null,"fonte_url"?: string | null,"fornecedor_id": string,"id"?: string,"motivo_cancelamento"?: string | null,"observado_em": string,"peso": number,"registrado_por"?: string | null,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"aponta_para"?: string,"automatica"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"fonte_id"?: string | null,"fonte_url"?: string | null,"fornecedor_id"?: string,"id"?: string,"motivo_cancelamento"?: string | null,"observado_em"?: string,"peso"?: number,"registrado_por"?: string | null,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_classe_evidencia_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_classe_evidencia_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_classe_evidencia_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_classe_evidencia_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_classe_evidencia_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fornecedor_exterior": {
                  Row: {
                    "aceita_inspecao_terceiro": boolean | null,"aceita_trade_assurance": boolean | null,"area_m2": number | null,"busca": unknown,"cancelado_em": string | null,"cancelado_por": string | null,"capacidade_mensal": string | null,"capital_registrado": string | null,"categorias": (string)[],"certificacoes": (string)[],"cidade": string | null,"classe": string,"classe_pontuacao": number,"classe_revisada_em": string | null,"classe_revisada_por": string | null,"codigo": string,"codigo_registro": string | null,"condicao_pagamento_usual": string | null,"created_at": string,"created_by": string | null,"data_fundacao": string | null,"email_geral": string | null,"endereco": string | null,"endereco_fabrica": string | null,"escopo_registrado": string | null,"exporta_direto": boolean | null,"faturamento_declarado": string | null,"funcionarios": number | null,"grupo_id": string | null,"id": string,"incoterm_usual": string | null,"mercados": (string)[],"moq_usual": string | null,"motivo_bloqueio": string | null,"motivo_cancelamento": string | null,"nome_curto": string | null,"nome_en": string,"nome_local": string | null,"nota_geral": number | null,"observacao_md": string | null,"origem": string,"origem_detalhe": string | null,"pais_id": string,"porto_embarque_id": string | null,"prazo_producao_dias": number | null,"produtos_principais": (string)[],"provincia": string | null,"sancao_resultado": string,"sancao_triado_em": string | null,"singu_fornecedor_id": string | null,"site": string | null,"status": string,"telefone": string | null,"tem_conta_verificada": boolean,"tenant_id": string,"tipo_declarado": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aceita_inspecao_terceiro"?: boolean | null,"aceita_trade_assurance"?: boolean | null,"area_m2"?: number | null,"busca"?: unknown,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"capacidade_mensal"?: string | null,"capital_registrado"?: string | null,"categorias"?: (string)[],"certificacoes"?: (string)[],"cidade"?: string | null,"classe"?: string,"classe_pontuacao"?: number,"classe_revisada_em"?: string | null,"classe_revisada_por"?: string | null,"codigo": string,"codigo_registro"?: string | null,"condicao_pagamento_usual"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_fundacao"?: string | null,"email_geral"?: string | null,"endereco"?: string | null,"endereco_fabrica"?: string | null,"escopo_registrado"?: string | null,"exporta_direto"?: boolean | null,"faturamento_declarado"?: string | null,"funcionarios"?: number | null,"grupo_id"?: string | null,"id"?: string,"incoterm_usual"?: string | null,"mercados"?: (string)[],"moq_usual"?: string | null,"motivo_bloqueio"?: string | null,"motivo_cancelamento"?: string | null,"nome_curto"?: string | null,"nome_en": string,"nome_local"?: string | null,"nota_geral"?: number | null,"observacao_md"?: string | null,"origem": string,"origem_detalhe"?: string | null,"pais_id": string,"porto_embarque_id"?: string | null,"prazo_producao_dias"?: number | null,"produtos_principais"?: (string)[],"provincia"?: string | null,"sancao_resultado"?: string,"sancao_triado_em"?: string | null,"singu_fornecedor_id"?: string | null,"site"?: string | null,"status"?: string,"telefone"?: string | null,"tem_conta_verificada"?: boolean,"tenant_id": string,"tipo_declarado"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "aceita_inspecao_terceiro"?: boolean | null,"aceita_trade_assurance"?: boolean | null,"area_m2"?: number | null,"busca"?: unknown,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"capacidade_mensal"?: string | null,"capital_registrado"?: string | null,"categorias"?: (string)[],"certificacoes"?: (string)[],"cidade"?: string | null,"classe"?: string,"classe_pontuacao"?: number,"classe_revisada_em"?: string | null,"classe_revisada_por"?: string | null,"codigo"?: string,"codigo_registro"?: string | null,"condicao_pagamento_usual"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_fundacao"?: string | null,"email_geral"?: string | null,"endereco"?: string | null,"endereco_fabrica"?: string | null,"escopo_registrado"?: string | null,"exporta_direto"?: boolean | null,"faturamento_declarado"?: string | null,"funcionarios"?: number | null,"grupo_id"?: string | null,"id"?: string,"incoterm_usual"?: string | null,"mercados"?: (string)[],"moq_usual"?: string | null,"motivo_bloqueio"?: string | null,"motivo_cancelamento"?: string | null,"nome_curto"?: string | null,"nome_en"?: string,"nome_local"?: string | null,"nota_geral"?: number | null,"observacao_md"?: string | null,"origem"?: string,"origem_detalhe"?: string | null,"pais_id"?: string,"porto_embarque_id"?: string | null,"prazo_producao_dias"?: number | null,"produtos_principais"?: (string)[],"provincia"?: string | null,"sancao_resultado"?: string,"sancao_triado_em"?: string | null,"singu_fornecedor_id"?: string | null,"site"?: string | null,"status"?: string,"telefone"?: string | null,"tem_conta_verificada"?: boolean,"tenant_id"?: string,"tipo_declarado"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_exterior_grupo_id_fkey"
      columns: ["grupo_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_exterior_grupo_id_fkey"
      columns: ["grupo_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_exterior_pais_id_fkey"
      columns: ["pais_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_exterior_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"homologacao_anatel": {
                  Row: {
                    "categoria": string | null,"created_at": string,"created_by": string | null,"data_homologacao": string | null,"execucao_id": string | null,"fabricante_nome": string,"fabricante_pais": string | null,"fornecedor_id": string | null,"id": string,"importador_id": string | null,"modelo": string | null,"nome_comercial": string | null,"numero_homologacao": string,"solicitante_cnpj": string,"solicitante_nome": string | null,"tenant_id": string,"tipo_produto": string | null,"updated_at": string,"updated_by": string | null,"validade": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "categoria"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_homologacao"?: string | null,"execucao_id"?: string | null,"fabricante_nome": string,"fabricante_pais"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"importador_id"?: string | null,"modelo"?: string | null,"nome_comercial"?: string | null,"numero_homologacao": string,"solicitante_cnpj": string,"solicitante_nome"?: string | null,"tenant_id": string,"tipo_produto"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"validade"?: string | null
                  }
                  Update: {
                    "categoria"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_homologacao"?: string | null,"execucao_id"?: string | null,"fabricante_nome"?: string,"fabricante_pais"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"importador_id"?: string | null,"modelo"?: string | null,"nome_comercial"?: string | null,"numero_homologacao"?: string,"solicitante_cnpj"?: string,"solicitante_nome"?: string | null,"tenant_id"?: string,"tipo_produto"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"validade"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "homologacao_anatel_execucao_id_fkey"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "fonte_execucao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "homologacao_anatel_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "homologacao_anatel_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "homologacao_anatel_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "homologacao_anatel_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "homologacao_anatel_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"importador_alias": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"confirmado": boolean,"created_at": string,"created_by": string | null,"fonte_id": string | null,"id": string,"importador_id": string,"motivo_cancelamento": string | null,"nome_bruto": string,"nome_normalizado": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"confirmado"?: boolean,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"id"?: string,"importador_id": string,"motivo_cancelamento"?: string | null,"nome_bruto": string,"nome_normalizado": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"confirmado"?: boolean,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"id"?: string,"importador_id"?: string,"motivo_cancelamento"?: string | null,"nome_bruto"?: string,"nome_normalizado"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "importador_alias_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importador_alias_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importador_alias_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "importador_alias_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"importador_cnpj": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"cidade": string | null,"cnae_principal": string | null,"cnpj": string,"consultado_em": string | null,"created_at": string,"created_by": string | null,"data_abertura": string | null,"endereco": string | null,"fonte_id": string | null,"id": string,"importador_id": string,"motivo_cancelamento": string | null,"nome_fantasia": string | null,"radar_consultado_em": string | null,"radar_modalidade": string | null,"radar_situacao": string | null,"razao_social": string | null,"situacao_cadastral": string | null,"tenant_id": string,"tipo": string,"uf_id": string | null,"updated_at": string,"updated_by": string | null,"vinculo_evidencia": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"cidade"?: string | null,"cnae_principal"?: string | null,"cnpj": string,"consultado_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_abertura"?: string | null,"endereco"?: string | null,"fonte_id"?: string | null,"id"?: string,"importador_id": string,"motivo_cancelamento"?: string | null,"nome_fantasia"?: string | null,"radar_consultado_em"?: string | null,"radar_modalidade"?: string | null,"radar_situacao"?: string | null,"razao_social"?: string | null,"situacao_cadastral"?: string | null,"tenant_id": string,"tipo": string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"vinculo_evidencia"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"cidade"?: string | null,"cnae_principal"?: string | null,"cnpj"?: string,"consultado_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_abertura"?: string | null,"endereco"?: string | null,"fonte_id"?: string | null,"id"?: string,"importador_id"?: string,"motivo_cancelamento"?: string | null,"nome_fantasia"?: string | null,"radar_consultado_em"?: string | null,"radar_modalidade"?: string | null,"radar_situacao"?: string | null,"razao_social"?: string | null,"situacao_cadastral"?: string | null,"tenant_id"?: string,"tipo"?: string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"vinculo_evidencia"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "importador_cnpj_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importador_cnpj_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importador_cnpj_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "importador_cnpj_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importador_cnpj_uf_id_fkey"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"importador_nacional": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"codigo": string,"created_at": string,"created_by": string | null,"grupo_economico": string | null,"id": string,"monitorado": boolean,"motivo_cancelamento": string | null,"nome_comercial": string,"observacao_md": string | null,"papel": string,"prioridade": number,"razao_social_principal": string | null,"segmento": string | null,"singu_fornecedor_id": string | null,"site": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo": string,"created_at"?: string,"created_by"?: string | null,"grupo_economico"?: string | null,"id"?: string,"monitorado"?: boolean,"motivo_cancelamento"?: string | null,"nome_comercial": string,"observacao_md"?: string | null,"papel": string,"prioridade"?: number,"razao_social_principal"?: string | null,"segmento"?: string | null,"singu_fornecedor_id"?: string | null,"site"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"grupo_economico"?: string | null,"id"?: string,"monitorado"?: boolean,"motivo_cancelamento"?: string | null,"nome_comercial"?: string,"observacao_md"?: string | null,"papel"?: string,"prioridade"?: number,"razao_social_principal"?: string | null,"segmento"?: string | null,"singu_fornecedor_id"?: string | null,"site"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "importador_nacional_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"integracao_chamada_log": {
                  Row: {
                    "correlacao_id": string | null,"destino": string,"duracao_ms": number | null,"erro": string | null,"execucao_id": string | null,"id": string,"metodo": string,"ocorrido_em": string,"operacao": string,"status_http": number | null,"tentativa": number,"url_sem_segredo": string
                  }
                  ComputedFields: never
                  Insert: {
                    "correlacao_id"?: string | null,"destino": string,"duracao_ms"?: number | null,"erro"?: string | null,"execucao_id"?: string | null,"id"?: string,"metodo": string,"ocorrido_em"?: string,"operacao": string,"status_http"?: number | null,"tentativa"?: number,"url_sem_segredo": string
                  }
                  Update: {
                    "correlacao_id"?: string | null,"destino"?: string,"duracao_ms"?: number | null,"erro"?: string | null,"execucao_id"?: string | null,"id"?: string,"metodo"?: string,"ocorrido_em"?: string,"operacao"?: string,"status_http"?: number | null,"tentativa"?: number,"url_sem_segredo"?: string
                  }
                  Relationships: [

                  ]
                },"layout_importacao": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"codificacao": string | null,"created_at": string,"created_by": string | null,"fonte_id": string,"formato": string,"formato_data": string | null,"id": string,"linha_cabecalho": number,"mapeamento": NonNullable<Json>,"motivo_cancelamento": string | null,"nome": string,"padrao": boolean,"separador": string | null,"separador_decimal": string | null,"tenant_id": string,"transformacoes": NonNullable<Json>,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codificacao"?: string | null,"created_at"?: string,"created_by"?: string | null,"fonte_id": string,"formato": string,"formato_data"?: string | null,"id"?: string,"linha_cabecalho"?: number,"mapeamento": NonNullable<Json>,"motivo_cancelamento"?: string | null,"nome": string,"padrao"?: boolean,"separador"?: string | null,"separador_decimal"?: string | null,"tenant_id": string,"transformacoes"?: NonNullable<Json>,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codificacao"?: string | null,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string,"formato"?: string,"formato_data"?: string | null,"id"?: string,"linha_cabecalho"?: number,"mapeamento"?: NonNullable<Json>,"motivo_cancelamento"?: string | null,"nome"?: string,"padrao"?: boolean,"separador"?: string | null,"separador_decimal"?: string | null,"tenant_id"?: string,"transformacoes"?: NonNullable<Json>,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "layout_importacao_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "layout_importacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"link_publico": {
                  Row: {
                    "acessos": number,"created_at": string,"created_by": string | null,"destinatario_email": string | null,"destinatario_nome": string | null,"entidade_id": string,"entidade_tipo": string,"expira_em": string,"id": string,"idioma": string,"processo_id": string | null,"revogado_em": string | null,"revogado_por": string | null,"tenant_id": string,"tipo": string,"token_hash": string,"ultimo_acesso_em": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "acessos"?: number,"created_at"?: string,"created_by"?: string | null,"destinatario_email"?: string | null,"destinatario_nome"?: string | null,"entidade_id": string,"entidade_tipo": string,"expira_em": string,"id"?: string,"idioma"?: string,"processo_id"?: string | null,"revogado_em"?: string | null,"revogado_por"?: string | null,"tenant_id": string,"tipo": string,"token_hash": string,"ultimo_acesso_em"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "acessos"?: number,"created_at"?: string,"created_by"?: string | null,"destinatario_email"?: string | null,"destinatario_nome"?: string | null,"entidade_id"?: string,"entidade_tipo"?: string,"expira_em"?: string,"id"?: string,"idioma"?: string,"processo_id"?: string | null,"revogado_em"?: string | null,"revogado_por"?: string | null,"tenant_id"?: string,"tipo"?: string,"token_hash"?: string,"ultimo_acesso_em"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "link_publico_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"marketplace_catalogo": {
                  Row: {
                    "api_url": string | null,"api_variavel_segredo": string | null,"conferido_em": string | null,"conferido_estado": string | null,"created_at": string,"created_by": string | null,"id": string,"idiomas": (string)[],"intervalo_ms": number,"liberado_em": string | null,"liberado_por_id": string | null,"modo": string,"nome": string,"nota_liberacao_md": string | null,"paginas_por_busca": number,"pais": string,"parametros": NonNullable<Json>,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"respeita_robots": boolean,"seletores": NonNullable<Json>,"termos_uso_md": string | null,"updated_at": string,"updated_by": string | null,"url_base": string,"url_busca_padrao": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "api_url"?: string | null,"api_variavel_segredo"?: string | null,"conferido_em"?: string | null,"conferido_estado"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"idiomas"?: (string)[],"intervalo_ms"?: number,"liberado_em"?: string | null,"liberado_por_id"?: string | null,"modo"?: string,"nome": string,"nota_liberacao_md"?: string | null,"paginas_por_busca"?: number,"pais"?: string,"parametros"?: NonNullable<Json>,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"respeita_robots"?: boolean,"seletores"?: NonNullable<Json>,"termos_uso_md"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_base": string,"url_busca_padrao"?: string | null
                  }
                  Update: {
                    "api_url"?: string | null,"api_variavel_segredo"?: string | null,"conferido_em"?: string | null,"conferido_estado"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"idiomas"?: (string)[],"intervalo_ms"?: number,"liberado_em"?: string | null,"liberado_por_id"?: string | null,"modo"?: string,"nome"?: string,"nota_liberacao_md"?: string | null,"paginas_por_busca"?: number,"pais"?: string,"parametros"?: NonNullable<Json>,"plataforma"?: Database["public"]['Enums']["plataforma_fornecedor"],"respeita_robots"?: boolean,"seletores"?: NonNullable<Json>,"termos_uso_md"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_base"?: string,"url_busca_padrao"?: string | null
                  }
                  Relationships: [

                  ]
                },"monitoramento": {
                  Row: {
                    "ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"fontes": (string)[],"fornecedor_id": string | null,"frequencia_cron": string,"id": string,"importador_id": string | null,"motivo_cancelamento": string | null,"ncm_codigo": string | null,"nome": string,"notificar_usuarios": (string)[] | null,"palavra_chave": string | null,"resumo_ultima_rodada": Json | null,"tenant_id": string,"tipo": string,"ultima_rodada_em": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"fontes"?: (string)[],"fornecedor_id"?: string | null,"frequencia_cron"?: string,"id"?: string,"importador_id"?: string | null,"motivo_cancelamento"?: string | null,"ncm_codigo"?: string | null,"nome": string,"notificar_usuarios"?: (string)[] | null,"palavra_chave"?: string | null,"resumo_ultima_rodada"?: Json | null,"tenant_id": string,"tipo": string,"ultima_rodada_em"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"fontes"?: (string)[],"fornecedor_id"?: string | null,"frequencia_cron"?: string,"id"?: string,"importador_id"?: string | null,"motivo_cancelamento"?: string | null,"ncm_codigo"?: string | null,"nome"?: string,"notificar_usuarios"?: (string)[] | null,"palavra_chave"?: string | null,"resumo_ultima_rodada"?: Json | null,"tenant_id"?: string,"tipo"?: string,"ultima_rodada_em"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "monitoramento_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "monitoramento_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "monitoramento_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "monitoramento_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "monitoramento_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"monitoramento_achado": {
                  Row: {
                    "acao_tomada": string | null,"created_at": string,"created_by": string | null,"dados": NonNullable<Json>,"descricao": string | null,"detectado_em": string,"fornecedor_id": string | null,"id": string,"importador_id": string | null,"monitoramento_id": string,"tenant_id": string,"tipo": string,"titulo": string,"updated_at": string,"updated_by": string | null,"visto_em": string | null,"visto_por": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "acao_tomada"?: string | null,"created_at"?: string,"created_by"?: string | null,"dados"?: NonNullable<Json>,"descricao"?: string | null,"detectado_em"?: string,"fornecedor_id"?: string | null,"id"?: string,"importador_id"?: string | null,"monitoramento_id": string,"tenant_id": string,"tipo": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null,"visto_em"?: string | null,"visto_por"?: string | null
                  }
                  Update: {
                    "acao_tomada"?: string | null,"created_at"?: string,"created_by"?: string | null,"dados"?: NonNullable<Json>,"descricao"?: string | null,"detectado_em"?: string,"fornecedor_id"?: string | null,"id"?: string,"importador_id"?: string | null,"monitoramento_id"?: string,"tenant_id"?: string,"tipo"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null,"visto_em"?: string | null,"visto_por"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "monitoramento_achado_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "monitoramento_achado_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "monitoramento_achado_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "monitoramento_achado_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "monitoramento_achado_monitoramento_id_fkey"
      columns: ["monitoramento_id"]
isOneToOne: false
      referencedRelation: "monitoramento"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "monitoramento_achado_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"notification_preferences": {
                  Row: {
                    "created_at": string,"email_notifications": boolean | null,"id": string,"order_updates": boolean | null,"payment_alerts": boolean | null,"price_alerts": boolean | null,"push_notifications": boolean | null,"sla_critical": boolean | null,"sla_warnings": boolean | null,"sound_enabled": boolean | null,"supplier_alerts": boolean | null,"tenant_id": string,"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"email_notifications"?: boolean | null,"id"?: string,"order_updates"?: boolean | null,"payment_alerts"?: boolean | null,"price_alerts"?: boolean | null,"push_notifications"?: boolean | null,"sla_critical"?: boolean | null,"sla_warnings"?: boolean | null,"sound_enabled"?: boolean | null,"supplier_alerts"?: boolean | null,"tenant_id": string,"updated_at"?: string,"user_id": string
                  }
                  Update: {
                    "created_at"?: string,"email_notifications"?: boolean | null,"id"?: string,"order_updates"?: boolean | null,"payment_alerts"?: boolean | null,"price_alerts"?: boolean | null,"push_notifications"?: boolean | null,"sla_critical"?: boolean | null,"sla_warnings"?: boolean | null,"sound_enabled"?: boolean | null,"supplier_alerts"?: boolean | null,"tenant_id"?: string,"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "notification_preferences_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"notifications": {
                  Row: {
                    "action_label": string | null,"action_url": string | null,"created_at": string,"data": Json | null,"id": string,"message": string,"priority": string,"read": boolean | null,"sent_email": boolean | null,"sent_push": boolean | null,"tenant_id": string,"title": string,"type": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "action_label"?: string | null,"action_url"?: string | null,"created_at"?: string,"data"?: Json | null,"id"?: string,"message": string,"priority"?: string,"read"?: boolean | null,"sent_email"?: boolean | null,"sent_push"?: boolean | null,"tenant_id": string,"title": string,"type": string,"user_id": string
                  }
                  Update: {
                    "action_label"?: string | null,"action_url"?: string | null,"created_at"?: string,"data"?: Json | null,"id"?: string,"message"?: string,"priority"?: string,"read"?: boolean | null,"sent_email"?: boolean | null,"sent_push"?: boolean | null,"tenant_id"?: string,"title"?: string,"type"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "notifications_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"organizations": {
                  Row: {
                    "cnpj_matriz": string | null,"created_at": string | null,"id": string,"logo_url": string | null,"name": string,"razao_social": string | null,"settings": Json | null,"slug": string,"updated_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cnpj_matriz"?: string | null,"created_at"?: string | null,"id"?: string,"logo_url"?: string | null,"name": string,"razao_social"?: string | null,"settings"?: Json | null,"slug": string,"updated_at"?: string | null
                  }
                  Update: {
                    "cnpj_matriz"?: string | null,"created_at"?: string | null,"id"?: string,"logo_url"?: string | null,"name"?: string,"razao_social"?: string | null,"settings"?: Json | null,"slug"?: string,"updated_at"?: string | null
                  }
                  Relationships: [

                  ]
                },"outbox": {
                  Row: {
                    "chave_unica": string,"dados": NonNullable<Json>,"evento_id": string,"ids": NonNullable<Json>,"ocorrido_em": string,"origem": string,"tipo": string,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "chave_unica": string,"dados"?: NonNullable<Json>,"evento_id"?: string,"ids"?: NonNullable<Json>,"ocorrido_em"?: string,"origem": string,"tipo": string,"versao"?: number
                  }
                  Update: {
                    "chave_unica"?: string,"dados"?: NonNullable<Json>,"evento_id"?: string,"ids"?: NonNullable<Json>,"ocorrido_em"?: string,"origem"?: string,"tipo"?: string,"versao"?: number
                  }
                  Relationships: [

                  ]
                },"outbox_entregas": {
                  Row: {
                    "destino": string,"entregue_em": string | null,"evento_id": string,"proxima_tentativa_em": string,"reservado_em": string | null,"status": string,"tentativas": number,"ultimo_erro": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "destino": string,"entregue_em"?: string | null,"evento_id": string,"proxima_tentativa_em"?: string,"reservado_em"?: string | null,"status"?: string,"tentativas"?: number,"ultimo_erro"?: string | null
                  }
                  Update: {
                    "destino"?: string,"entregue_em"?: string | null,"evento_id"?: string,"proxima_tentativa_em"?: string,"reservado_em"?: string | null,"status"?: string,"tentativas"?: number,"ultimo_erro"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "outbox_entregas_destino_fkey"
      columns: ["destino"]
isOneToOne: false
      referencedRelation: "evento_destinos"
      referencedColumns: ["nome"]
    },{
      foreignKeyName: "outbox_entregas_destino_fkey"
      columns: ["destino"]
isOneToOne: false
      referencedRelation: "evento_fila_saude"
      referencedColumns: ["destino"]
    },{
      foreignKeyName: "outbox_entregas_destino_fkey"
      columns: ["destino"]
isOneToOne: false
      referencedRelation: "evento_rota_saude"
      referencedColumns: ["destino"]
    },{
      foreignKeyName: "outbox_entregas_evento_id_fkey"
      columns: ["evento_id"]
isOneToOne: false
      referencedRelation: "outbox"
      referencedColumns: ["evento_id"]
    }
                  ]
                },"pais": {
                  Row: {
                    "acordo_preferencial": boolean,"ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"codigo_bacen": string | null,"codigo_iso2": string,"codigo_iso3": string,"created_at": string,"created_by": string | null,"id": string,"motivo_cancelamento": string | null,"nome_en": string,"nome_local": string | null,"nome_pt": string,"observacao": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "acordo_preferencial"?: boolean,"ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo_bacen"?: string | null,"codigo_iso2": string,"codigo_iso3": string,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nome_en": string,"nome_local"?: string | null,"nome_pt": string,"observacao"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "acordo_preferencial"?: boolean,"ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo_bacen"?: string | null,"codigo_iso2"?: string,"codigo_iso3"?: string,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nome_en"?: string,"nome_local"?: string | null,"nome_pt"?: string,"observacao"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [

                  ]
                },"permissions": {
                  Row: {
                    "action": string,"created_at": string,"description": string | null,"id": string,"module": string,"name": string
                  }
                  ComputedFields: never
                  Insert: {
                    "action": string,"created_at"?: string,"description"?: string | null,"id"?: string,"module": string,"name": string
                  }
                  Update: {
                    "action"?: string,"created_at"?: string,"description"?: string | null,"id"?: string,"module"?: string,"name"?: string
                  }
                  Relationships: [

                  ]
                },"preco_referencia_ncm": {
                  Row: {
                    "ano_mes": string,"created_at": string,"created_by": string | null,"fonte_id": string | null,"frete_usd": number | null,"id": string,"ncm_codigo": string,"origem": string,"pais_origem_id": string,"peso_liquido_kg": number | null,"preco_medio_kg_usd": number | null,"preco_medio_unid_usd": number | null,"quantidade_estatistica": number | null,"seguro_usd": number | null,"tenant_id": string,"uf_id": string | null,"updated_at": string,"updated_by": string | null,"urf": string | null,"valor_fob_usd": number | null,"via": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ano_mes": string,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"frete_usd"?: number | null,"id"?: string,"ncm_codigo": string,"origem": string,"pais_origem_id": string,"peso_liquido_kg"?: number | null,"preco_medio_kg_usd"?: number | null,"preco_medio_unid_usd"?: number | null,"quantidade_estatistica"?: number | null,"seguro_usd"?: number | null,"tenant_id": string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"urf"?: string | null,"valor_fob_usd"?: number | null,"via"?: string | null
                  }
                  Update: {
                    "ano_mes"?: string,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"frete_usd"?: number | null,"id"?: string,"ncm_codigo"?: string,"origem"?: string,"pais_origem_id"?: string,"peso_liquido_kg"?: number | null,"preco_medio_kg_usd"?: number | null,"preco_medio_unid_usd"?: number | null,"quantidade_estatistica"?: number | null,"seguro_usd"?: number | null,"tenant_id"?: string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"urf"?: string | null,"valor_fob_usd"?: number | null,"via"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "preco_referencia_ncm_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "preco_referencia_ncm_pais_origem_id_fkey"
      columns: ["pais_origem_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "preco_referencia_ncm_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "preco_referencia_ncm_uf_id_fkey"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"preferencia_usuario": {
                  Row: {
                    "chave": string,"created_at": string,"created_by": string | null,"id": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"usuario_id": string,"valor": NonNullable<Json>
                  }
                  ComputedFields: never
                  Insert: {
                    "chave": string,"created_at"?: string,"created_by"?: string | null,"id"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string,"valor": NonNullable<Json>
                  }
                  Update: {
                    "chave"?: string,"created_at"?: string,"created_by"?: string | null,"id"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string,"valor"?: NonNullable<Json>
                  }
                  Relationships: [
                    {
      foreignKeyName: "preferencia_usuario_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"profiles": {
                  Row: {
                    "avatar_url": string | null,"created_at": string,"current_organization_id": string | null,"department": string | null,"email": string | null,"empresa_default_id": string | null,"full_name": string | null,"id": string,"phone": string | null,"preferred_locale": string,"tenant_id": string | null,"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "avatar_url"?: string | null,"created_at"?: string,"current_organization_id"?: string | null,"department"?: string | null,"email"?: string | null,"empresa_default_id"?: string | null,"full_name"?: string | null,"id"?: string,"phone"?: string | null,"preferred_locale"?: string,"tenant_id"?: string | null,"updated_at"?: string,"user_id": string
                  }
                  Update: {
                    "avatar_url"?: string | null,"created_at"?: string,"current_organization_id"?: string | null,"department"?: string | null,"email"?: string | null,"empresa_default_id"?: string | null,"full_name"?: string | null,"id"?: string,"phone"?: string | null,"preferred_locale"?: string,"tenant_id"?: string | null,"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "profiles_current_organization_id_fkey"
      columns: ["current_organization_id"]
isOneToOne: false
      referencedRelation: "organizations"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "profiles_empresa_default_id_fkey"
      columns: ["empresa_default_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "profiles_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"rate_limit_logs": {
                  Row: {
                    "blocked": boolean,"created_at": string,"endpoint": string,"id": string,"ip_address": string,"request_count": number,"retry_after": string | null,"user_agent": string | null,"user_id": string | null,"window_start": string
                  }
                  ComputedFields: never
                  Insert: {
                    "blocked"?: boolean,"created_at"?: string,"endpoint": string,"id"?: string,"ip_address": string,"request_count"?: number,"retry_after"?: string | null,"user_agent"?: string | null,"user_id"?: string | null,"window_start"?: string
                  }
                  Update: {
                    "blocked"?: boolean,"created_at"?: string,"endpoint"?: string,"id"?: string,"ip_address"?: string,"request_count"?: number,"retry_after"?: string | null,"user_agent"?: string | null,"user_id"?: string | null,"window_start"?: string
                  }
                  Relationships: [

                  ]
                },"regras_tarefa": {
                  Row: {
                    "ativa": boolean,"atualizado_em": string,"campos_travados": (string)[],"chave_negocio": string | null,"chave_regra": string | null,"checklist_modelo": NonNullable<Json>,"coluna_id": string | null,"conclusao": string,"condicao": NonNullable<Json>,"condicao_conclusao": NonNullable<Json>,"criado_em": string,"descricao_modelo": string | null,"evento": string,"evento_conclusao": string | null,"id": string,"nome": string,"para_cada": string | null,"prazo_campo": string | null,"prazo_dias_uteis": number | null,"prazo_horas_corridas": number | null,"prioridade": string,"quadro_id": string | null,"responsavel": NonNullable<Json>,"sistema": string,"sla_horas_uteis": number | null,"time_id": string,"tipo": string,"titulo_modelo": string
                  }
                  ComputedFields: never
                  Insert: {
                    "ativa"?: boolean,"atualizado_em"?: string,"campos_travados"?: (string)[],"chave_negocio"?: string | null,"chave_regra"?: string | null,"checklist_modelo"?: NonNullable<Json>,"coluna_id"?: string | null,"conclusao"?: string,"condicao"?: NonNullable<Json>,"condicao_conclusao"?: NonNullable<Json>,"criado_em"?: string,"descricao_modelo"?: string | null,"evento": string,"evento_conclusao"?: string | null,"id"?: string,"nome": string,"para_cada"?: string | null,"prazo_campo"?: string | null,"prazo_dias_uteis"?: number | null,"prazo_horas_corridas"?: number | null,"prioridade"?: string,"quadro_id"?: string | null,"responsavel"?: NonNullable<Json>,"sistema": string,"sla_horas_uteis"?: number | null,"time_id": string,"tipo": string,"titulo_modelo": string
                  }
                  Update: {
                    "ativa"?: boolean,"atualizado_em"?: string,"campos_travados"?: (string)[],"chave_negocio"?: string | null,"chave_regra"?: string | null,"checklist_modelo"?: NonNullable<Json>,"coluna_id"?: string | null,"conclusao"?: string,"condicao"?: NonNullable<Json>,"condicao_conclusao"?: NonNullable<Json>,"criado_em"?: string,"descricao_modelo"?: string | null,"evento"?: string,"evento_conclusao"?: string | null,"id"?: string,"nome"?: string,"para_cada"?: string | null,"prazo_campo"?: string | null,"prazo_dias_uteis"?: number | null,"prazo_horas_corridas"?: number | null,"prioridade"?: string,"quadro_id"?: string | null,"responsavel"?: NonNullable<Json>,"sistema"?: string,"sla_horas_uteis"?: number | null,"time_id"?: string,"tipo"?: string,"titulo_modelo"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "regras_tarefa_coluna_id_fkey"
      columns: ["coluna_id"]
isOneToOne: false
      referencedRelation: "tarefa_colunas"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "regras_tarefa_quadro_id_fkey"
      columns: ["quadro_id"]
isOneToOne: false
      referencedRelation: "tarefa_quadros"
      referencedColumns: ["id"]
    }
                  ]
                },"relacao_comercial": {
                  Row: {
                    "ativa_ultimos_12m": boolean,"contagem_por_fonte": NonNullable<Json>,"created_at": string,"created_by": string | null,"fonte_principal_id": string | null,"fontes": (string)[],"fornecedor_id": string,"id": string,"importador_id": string,"ncms_principais": NonNullable<Json>,"participacao_embarques_pct": number | null,"participacao_valor_pct": number | null,"peso_total_kg": number | null,"portos_origem": NonNullable<Json>,"primeiro_embarque": string | null,"qtd_embarques": number,"recalculada_em": string,"serie_mensal": NonNullable<Json>,"tenant_id": string,"ultimo_embarque": string | null,"updated_at": string,"updated_by": string | null,"valor_total_usd": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativa_ultimos_12m"?: boolean,"contagem_por_fonte"?: NonNullable<Json>,"created_at"?: string,"created_by"?: string | null,"fonte_principal_id"?: string | null,"fontes"?: (string)[],"fornecedor_id": string,"id"?: string,"importador_id": string,"ncms_principais"?: NonNullable<Json>,"participacao_embarques_pct"?: number | null,"participacao_valor_pct"?: number | null,"peso_total_kg"?: number | null,"portos_origem"?: NonNullable<Json>,"primeiro_embarque"?: string | null,"qtd_embarques"?: number,"recalculada_em"?: string,"serie_mensal"?: NonNullable<Json>,"tenant_id": string,"ultimo_embarque"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total_usd"?: number | null
                  }
                  Update: {
                    "ativa_ultimos_12m"?: boolean,"contagem_por_fonte"?: NonNullable<Json>,"created_at"?: string,"created_by"?: string | null,"fonte_principal_id"?: string | null,"fontes"?: (string)[],"fornecedor_id"?: string,"id"?: string,"importador_id"?: string,"ncms_principais"?: NonNullable<Json>,"participacao_embarques_pct"?: number | null,"participacao_valor_pct"?: number | null,"peso_total_kg"?: number | null,"portos_origem"?: NonNullable<Json>,"primeiro_embarque"?: string | null,"qtd_embarques"?: number,"recalculada_em"?: string,"serie_mensal"?: NonNullable<Json>,"tenant_id"?: string,"ultimo_embarque"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total_usd"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "relacao_comercial_fonte_principal_id_fkey"
      columns: ["fonte_principal_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "relacao_comercial_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "relacao_comercial_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "relacao_comercial_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "relacao_comercial_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "relacao_comercial_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"resolucao_entidade_fila": {
                  Row: {
                    "created_at": string,"created_by": string | null,"desfeito_em": string | null,"fonte_id": string | null,"id": string,"nome_bruto": string,"nome_normalizado": string,"registros_afetados": number,"resolvido_em": string | null,"resolvido_id": string | null,"resolvido_por": string | null,"similaridade": number | null,"status": string,"sugestao_id": string | null,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"desfeito_em"?: string | null,"fonte_id"?: string | null,"id"?: string,"nome_bruto": string,"nome_normalizado": string,"registros_afetados"?: number,"resolvido_em"?: string | null,"resolvido_id"?: string | null,"resolvido_por"?: string | null,"similaridade"?: number | null,"status"?: string,"sugestao_id"?: string | null,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"desfeito_em"?: string | null,"fonte_id"?: string | null,"id"?: string,"nome_bruto"?: string,"nome_normalizado"?: string,"registros_afetados"?: number,"resolvido_em"?: string | null,"resolvido_id"?: string | null,"resolvido_por"?: string | null,"similaridade"?: number | null,"status"?: string,"sugestao_id"?: string | null,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "resolucao_entidade_fila_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "resolucao_entidade_fila_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"role_permissions": {
                  Row: {
                    "created_at": string,"created_by": string | null,"id": string,"permission_id": string,"role": Database["public"]['Enums']["app_role"]
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"id"?: string,"permission_id": string,"role": Database["public"]['Enums']["app_role"]
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"id"?: string,"permission_id"?: string,"role"?: Database["public"]['Enums']["app_role"]
                  }
                  Relationships: [
                    {
      foreignKeyName: "role_permissions_permission_id_fkey"
      columns: ["permission_id"]
isOneToOne: false
      referencedRelation: "permissions"
      referencedColumns: ["id"]
    }
                  ]
                },"security_logs": {
                  Row: {
                    "created_at": string,"event_description": string | null,"event_type": string,"id": string,"ip_address": string | null,"metadata": Json | null,"organization_id": string | null,"severity": string,"tenant_id": string | null,"user_agent": string | null,"user_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"event_description"?: string | null,"event_type": string,"id"?: string,"ip_address"?: string | null,"metadata"?: Json | null,"organization_id"?: string | null,"severity"?: string,"tenant_id"?: string | null,"user_agent"?: string | null,"user_id"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"event_description"?: string | null,"event_type"?: string,"id"?: string,"ip_address"?: string | null,"metadata"?: Json | null,"organization_id"?: string | null,"severity"?: string,"tenant_id"?: string | null,"user_agent"?: string | null,"user_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "security_logs_organization_id_fkey"
      columns: ["organization_id"]
isOneToOne: false
      referencedRelation: "organizations"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "security_logs_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"system_alerts": {
                  Row: {
                    "alert_type": string,"created_at": string,"description": string | null,"dispatch_error": string | null,"dispatch_lease_until": string | null,"dispatch_status": string | null,"dispatched_at": string | null,"id": string,"message": string | null,"metadata": NonNullable<Json>,"resolved_at": string | null,"resolved_by": string | null,"severity": string,"source": string | null,"tenant_id": string | null,"title": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "alert_type": string,"created_at"?: string,"description"?: string | null,"dispatch_error"?: string | null,"dispatch_lease_until"?: string | null,"dispatch_status"?: string | null,"dispatched_at"?: string | null,"id"?: string,"message"?: string | null,"metadata"?: NonNullable<Json>,"resolved_at"?: string | null,"resolved_by"?: string | null,"severity": string,"source"?: string | null,"tenant_id"?: string | null,"title"?: string | null
                  }
                  Update: {
                    "alert_type"?: string,"created_at"?: string,"description"?: string | null,"dispatch_error"?: string | null,"dispatch_lease_until"?: string | null,"dispatch_status"?: string | null,"dispatched_at"?: string | null,"id"?: string,"message"?: string | null,"metadata"?: NonNullable<Json>,"resolved_at"?: string | null,"resolved_by"?: string | null,"severity"?: string,"source"?: string | null,"tenant_id"?: string | null,"title"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "system_alerts_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_anexos": {
                  Row: {
                    "caminho": string,"criado_em": string,"enviado_por_id": string,"hash_sha256": string | null,"id": string,"nome": string | null,"tamanho_bytes": number | null,"tarefa_id": string,"tipo": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "caminho": string,"criado_em"?: string,"enviado_por_id": string,"hash_sha256"?: string | null,"id"?: string,"nome"?: string | null,"tamanho_bytes"?: number | null,"tarefa_id": string,"tipo"?: string | null
                  }
                  Update: {
                    "caminho"?: string,"criado_em"?: string,"enviado_por_id"?: string,"hash_sha256"?: string | null,"id"?: string,"nome"?: string | null,"tamanho_bytes"?: number | null,"tarefa_id"?: string,"tipo"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_anexos_tarefa_id_fkey"
      columns: ["tarefa_id"]
isOneToOne: false
      referencedRelation: "tarefas"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_carteira": {
                  Row: {
                    "atualizado_em": string,"origem_evento_id": string | null,"singu_empresa_id": string,"transferida_em": string,"vendedor_colaborador_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "atualizado_em"?: string,"origem_evento_id"?: string | null,"singu_empresa_id": string,"transferida_em": string,"vendedor_colaborador_id"?: string | null
                  }
                  Update: {
                    "atualizado_em"?: string,"origem_evento_id"?: string | null,"singu_empresa_id"?: string,"transferida_em"?: string,"vendedor_colaborador_id"?: string | null
                  }
                  Relationships: [

                  ]
                },"tarefa_checklist": {
                  Row: {
                    "feito": boolean,"feito_em": string | null,"feito_por_id": string | null,"id": string,"item": string,"obrigatorio": boolean,"posicao": number,"tarefa_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "feito"?: boolean,"feito_em"?: string | null,"feito_por_id"?: string | null,"id"?: string,"item": string,"obrigatorio"?: boolean,"posicao"?: number,"tarefa_id": string
                  }
                  Update: {
                    "feito"?: boolean,"feito_em"?: string | null,"feito_por_id"?: string | null,"id"?: string,"item"?: string,"obrigatorio"?: boolean,"posicao"?: number,"tarefa_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_checklist_tarefa_id_fkey"
      columns: ["tarefa_id"]
isOneToOne: false
      referencedRelation: "tarefas"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_colunas": {
                  Row: {
                    "ativo": boolean,"id": string,"limite_cartoes": number | null,"nome": string,"posicao": number,"quadro_id": string,"status": string
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"id"?: string,"limite_cartoes"?: number | null,"nome": string,"posicao"?: number,"quadro_id": string,"status": string
                  }
                  Update: {
                    "ativo"?: boolean,"id"?: string,"limite_cartoes"?: number | null,"nome"?: string,"posicao"?: number,"quadro_id"?: string,"status"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_colunas_quadro_id_fkey"
      columns: ["quadro_id"]
isOneToOne: false
      referencedRelation: "tarefa_quadros"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_comentarios": {
                  Row: {
                    "autor_id": string | null,"autor_tipo": string,"criado_em": string,"id": string,"mencoes": (string)[],"robo_id": string | null,"tarefa_id": string,"texto": string
                  }
                  ComputedFields: never
                  Insert: {
                    "autor_id"?: string | null,"autor_tipo"?: string,"criado_em"?: string,"id"?: string,"mencoes"?: (string)[],"robo_id"?: string | null,"tarefa_id": string,"texto": string
                  }
                  Update: {
                    "autor_id"?: string | null,"autor_tipo"?: string,"criado_em"?: string,"id"?: string,"mencoes"?: (string)[],"robo_id"?: string | null,"tarefa_id"?: string,"texto"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_comentarios_tarefa_id_fkey"
      columns: ["tarefa_id"]
isOneToOne: false
      referencedRelation: "tarefas"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_config": {
                  Row: {
                    "atualizado_em": string,"chave": string,"descricao": string | null,"valor": NonNullable<Json>
                  }
                  ComputedFields: never
                  Insert: {
                    "atualizado_em"?: string,"chave": string,"descricao"?: string | null,"valor": NonNullable<Json>
                  }
                  Update: {
                    "atualizado_em"?: string,"chave"?: string,"descricao"?: string | null,"valor"?: NonNullable<Json>
                  }
                  Relationships: [

                  ]
                },"tarefa_eventos": {
                  Row: {
                    "autor_id": string | null,"criado_em": string,"dados": NonNullable<Json>,"seq": number,"tarefa_id": string,"tipo": string,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "autor_id"?: string | null,"criado_em"?: string,"dados"?: NonNullable<Json>,"seq"?: never,"tarefa_id": string,"tipo": string,"versao": number
                  }
                  Update: {
                    "autor_id"?: string | null,"criado_em"?: string,"dados"?: NonNullable<Json>,"seq"?: never,"tarefa_id"?: string,"tipo"?: string,"versao"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_eventos_tarefa_id_fkey"
      columns: ["tarefa_id"]
isOneToOne: false
      referencedRelation: "tarefas"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_feriados": {
                  Row: {
                    "atualizado_em": string,"cidade": string | null,"data": string,"dp_feriado_id": string | null,"id": string,"nome": string | null,"origem": string | null,"removido_em": string | null,"uf": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "atualizado_em"?: string,"cidade"?: string | null,"data": string,"dp_feriado_id"?: string | null,"id"?: string,"nome"?: string | null,"origem"?: string | null,"removido_em"?: string | null,"uf"?: string | null
                  }
                  Update: {
                    "atualizado_em"?: string,"cidade"?: string | null,"data"?: string,"dp_feriado_id"?: string | null,"id"?: string,"nome"?: string | null,"origem"?: string | null,"removido_em"?: string | null,"uf"?: string | null
                  }
                  Relationships: [

                  ]
                },"tarefa_ferias": {
                  Row: {
                    "atualizado_em": string,"colaborador_id": string,"dp_ferias_id": string,"fim": string,"inicio": string,"ocorrido_em": string,"situacao": string
                  }
                  ComputedFields: never
                  Insert: {
                    "atualizado_em"?: string,"colaborador_id": string,"dp_ferias_id": string,"fim": string,"inicio": string,"ocorrido_em": string,"situacao": string
                  }
                  Update: {
                    "atualizado_em"?: string,"colaborador_id"?: string,"dp_ferias_id"?: string,"fim"?: string,"inicio"?: string,"ocorrido_em"?: string,"situacao"?: string
                  }
                  Relationships: [

                  ]
                },"tarefa_inbox": {
                  Row: {
                    "dados": NonNullable<Json>,"evento_id": string,"origem": string | null,"processado_em": string | null,"recebido_em": string,"resultado": Json | null,"tipo": string
                  }
                  ComputedFields: never
                  Insert: {
                    "dados"?: NonNullable<Json>,"evento_id": string,"origem"?: string | null,"processado_em"?: string | null,"recebido_em"?: string,"resultado"?: Json | null,"tipo": string
                  }
                  Update: {
                    "dados"?: NonNullable<Json>,"evento_id"?: string,"origem"?: string | null,"processado_em"?: string | null,"recebido_em"?: string,"resultado"?: Json | null,"tipo"?: string
                  }
                  Relationships: [

                  ]
                },"tarefa_modelos_aviso": {
                  Row: {
                    "aprovado_em": string | null,"aprovado_por_id": string | null,"ativo": boolean,"canal": string,"criado_em": string,"id": string,"nome": string,"sistema": string,"texto": string
                  }
                  ComputedFields: never
                  Insert: {
                    "aprovado_em"?: string | null,"aprovado_por_id"?: string | null,"ativo"?: boolean,"canal"?: string,"criado_em"?: string,"id"?: string,"nome": string,"sistema": string,"texto": string
                  }
                  Update: {
                    "aprovado_em"?: string | null,"aprovado_por_id"?: string | null,"ativo"?: boolean,"canal"?: string,"criado_em"?: string,"id"?: string,"nome"?: string,"sistema"?: string,"texto"?: string
                  }
                  Relationships: [

                  ]
                },"tarefa_motivos_cancelamento": {
                  Row: {
                    "ativo": boolean,"criado_em": string,"id": string,"motivo": string,"posicao": number,"quadro_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"criado_em"?: string,"id"?: string,"motivo": string,"posicao"?: number,"quadro_id"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"criado_em"?: string,"id"?: string,"motivo"?: string,"posicao"?: number,"quadro_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_motivos_cancelamento_quadro_id_fkey"
      columns: ["quadro_id"]
isOneToOne: false
      referencedRelation: "tarefa_quadros"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_papeis_vagos": {
                  Row: {
                    "aberta_em": string,"escopo": string,"fechada_em": string | null,"papel": string,"sistema": string | null,"tarefa_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "aberta_em"?: string,"escopo": string,"fechada_em"?: string | null,"papel": string,"sistema"?: string | null,"tarefa_id": string
                  }
                  Update: {
                    "aberta_em"?: string,"escopo"?: string,"fechada_em"?: string | null,"papel"?: string,"sistema"?: string | null,"tarefa_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_papeis_vagos_tarefa_id_fkey"
      columns: ["tarefa_id"]
isOneToOne: true
      referencedRelation: "tarefas"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_quadros": {
                  Row: {
                    "ativo": boolean,"cargo_id": string | null,"criado_em": string,"departamento_id": string | null,"distribuicao": string,"exigir_resultado": string,"id": string,"limite_por_pessoa": number | null,"nome": string,"posicao": number,"sistema": string,"slug": string | null,"time_id": string,"tipo": string
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"cargo_id"?: string | null,"criado_em"?: string,"departamento_id"?: string | null,"distribuicao"?: string,"exigir_resultado"?: string,"id"?: string,"limite_por_pessoa"?: number | null,"nome": string,"posicao"?: number,"sistema": string,"slug"?: string | null,"time_id": string,"tipo"?: string
                  }
                  Update: {
                    "ativo"?: boolean,"cargo_id"?: string | null,"criado_em"?: string,"departamento_id"?: string | null,"distribuicao"?: string,"exigir_resultado"?: string,"id"?: string,"limite_por_pessoa"?: number | null,"nome"?: string,"posicao"?: number,"sistema"?: string,"slug"?: string | null,"time_id"?: string,"tipo"?: string
                  }
                  Relationships: [

                  ]
                },"tarefa_robo_execucoes": {
                  Row: {
                    "chave_unica": string,"criado_em": string,"dados": NonNullable<Json>,"gatilho": string,"id": string,"profundidade": number,"proxima_em": string,"robo_id": string,"robo_versao": number,"status": string,"tarefa_alerta_id": string | null,"tarefa_id": string,"tentativas": number,"terminada_em": string | null,"ultimo_erro": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "chave_unica": string,"criado_em"?: string,"dados"?: NonNullable<Json>,"gatilho": string,"id"?: string,"profundidade"?: number,"proxima_em"?: string,"robo_id": string,"robo_versao": number,"status"?: string,"tarefa_alerta_id"?: string | null,"tarefa_id": string,"tentativas"?: number,"terminada_em"?: string | null,"ultimo_erro"?: string | null
                  }
                  Update: {
                    "chave_unica"?: string,"criado_em"?: string,"dados"?: NonNullable<Json>,"gatilho"?: string,"id"?: string,"profundidade"?: number,"proxima_em"?: string,"robo_id"?: string,"robo_versao"?: number,"status"?: string,"tarefa_alerta_id"?: string | null,"tarefa_id"?: string,"tentativas"?: number,"terminada_em"?: string | null,"ultimo_erro"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_robo_execucoes_robo_id_fkey"
      columns: ["robo_id"]
isOneToOne: false
      referencedRelation: "tarefa_robos"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "tarefa_robo_execucoes_tarefa_alerta_id_fkey"
      columns: ["tarefa_alerta_id"]
isOneToOne: false
      referencedRelation: "tarefas"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "tarefa_robo_execucoes_tarefa_id_fkey"
      columns: ["tarefa_id"]
isOneToOne: false
      referencedRelation: "tarefas"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_robo_passos": {
                  Row: {
                    "acao": string | null,"criado_em": string,"detalhe": NonNullable<Json>,"erro": string | null,"execucao_id": string,"id": number,"ordem": number,"status": string,"tentativa": number
                  }
                  ComputedFields: never
                  Insert: {
                    "acao"?: string | null,"criado_em"?: string,"detalhe"?: NonNullable<Json>,"erro"?: string | null,"execucao_id": string,"id"?: never,"ordem": number,"status": string,"tentativa": number
                  }
                  Update: {
                    "acao"?: string | null,"criado_em"?: string,"detalhe"?: NonNullable<Json>,"erro"?: string | null,"execucao_id"?: string,"id"?: never,"ordem"?: number,"status"?: string,"tentativa"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_robo_passos_execucao_id_fkey"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "tarefa_robo_execucoes"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_robo_versoes": {
                  Row: {
                    "dados": NonNullable<Json>,"gravado_em": string,"robo_id": string,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "dados": NonNullable<Json>,"gravado_em"?: string,"robo_id": string,"versao": number
                  }
                  Update: {
                    "dados"?: NonNullable<Json>,"gravado_em"?: string,"robo_id"?: string,"versao"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_robo_versoes_robo_id_fkey"
      columns: ["robo_id"]
isOneToOne: false
      referencedRelation: "tarefa_robos"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_robos": {
                  Row: {
                    "acoes": NonNullable<Json>,"ativo": boolean,"atualizado_em": string,"campo": string | null,"chave_negocio": string | null,"coluna_id": string | null,"condicao": NonNullable<Json>,"criado_em": string,"evento": string | null,"gatilho": string,"id": string,"nome": string,"quadro_id": string | null,"regra_id": string | null,"sistema": string,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "acoes": NonNullable<Json>,"ativo"?: boolean,"atualizado_em"?: string,"campo"?: string | null,"chave_negocio"?: string | null,"coluna_id"?: string | null,"condicao"?: NonNullable<Json>,"criado_em"?: string,"evento"?: string | null,"gatilho": string,"id"?: string,"nome": string,"quadro_id"?: string | null,"regra_id"?: string | null,"sistema": string,"versao"?: number
                  }
                  Update: {
                    "acoes"?: NonNullable<Json>,"ativo"?: boolean,"atualizado_em"?: string,"campo"?: string | null,"chave_negocio"?: string | null,"coluna_id"?: string | null,"condicao"?: NonNullable<Json>,"criado_em"?: string,"evento"?: string | null,"gatilho"?: string,"id"?: string,"nome"?: string,"quadro_id"?: string | null,"regra_id"?: string | null,"sistema"?: string,"versao"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefa_robos_coluna_id_fkey"
      columns: ["coluna_id"]
isOneToOne: false
      referencedRelation: "tarefa_colunas"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "tarefa_robos_quadro_id_fkey"
      columns: ["quadro_id"]
isOneToOne: false
      referencedRelation: "tarefa_quadros"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "tarefa_robos_regra_id_fkey"
      columns: ["regra_id"]
isOneToOne: false
      referencedRelation: "regras_tarefa"
      referencedColumns: ["id"]
    }
                  ]
                },"tarefa_rodizio_posicao": {
                  Row: {
                    "atualizado_em": string,"chave": string,"ultimo_colaborador_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "atualizado_em"?: string,"chave": string,"ultimo_colaborador_id"?: string | null
                  }
                  Update: {
                    "atualizado_em"?: string,"chave"?: string,"ultimo_colaborador_id"?: string | null
                  }
                  Relationships: [

                  ]
                },"tarefa_times_dp": {
                  Row: {
                    "atualizado_em": string,"dp_departamento": string,"time_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "atualizado_em"?: string,"dp_departamento": string,"time_id": string
                  }
                  Update: {
                    "atualizado_em"?: string,"dp_departamento"?: string,"time_id"?: string
                  }
                  Relationships: [

                  ]
                },"tarefas": {
                  Row: {
                    "avisado_em": string | null,"campos_travados": (string)[],"chave_idempotencia": string | null,"coluna_id": string | null,"coluna_retida_id": string | null,"compra_id": string | null,"concluida_em": string | null,"conclusao": string,"created_at": string,"criado_por_id": string | null,"cronometro_iniciado_em": string | null,"descricao": string | null,"estimativa_minutos": number | null,"etiquetas": (string)[],"evento_conclusao": string | null,"fim_previsto": string | null,"id": string,"iniciada_em": string | null,"inicio_previsto": string | null,"item_id": string | null,"lembrar_em": string | null,"motivo_cancelamento": string | null,"motivo_espera": string | null,"origem_evento": string | null,"origem_evento_id": string | null,"os_id": string | null,"pedido_id": string | null,"posicao": number,"prazo": string | null,"prioridade": string,"quadro_id": string | null,"recurso_id": string | null,"ref_id": string | null,"ref_tipo": string | null,"regra_id": string | null,"responsavel_id": string | null,"responsavel_origem": string | null,"resultado": string | null,"sistema": string,"sla_horas_uteis": number | null,"status": string,"status_mudou_em": string,"tarefa_mae_id": string | null,"tarefa_mae_sistema": string | null,"tempo_gasto_minutos": number,"time_id": string | null,"tipo": string,"titulo": string,"updated_at": string,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "avisado_em"?: string | null,"campos_travados"?: (string)[],"chave_idempotencia"?: string | null,"coluna_id"?: string | null,"coluna_retida_id"?: string | null,"compra_id"?: string | null,"concluida_em"?: string | null,"conclusao"?: string,"created_at"?: string,"criado_por_id"?: string | null,"cronometro_iniciado_em"?: string | null,"descricao"?: string | null,"estimativa_minutos"?: number | null,"etiquetas"?: (string)[],"evento_conclusao"?: string | null,"fim_previsto"?: string | null,"id"?: string,"iniciada_em"?: string | null,"inicio_previsto"?: string | null,"item_id"?: string | null,"lembrar_em"?: string | null,"motivo_cancelamento"?: string | null,"motivo_espera"?: string | null,"origem_evento"?: string | null,"origem_evento_id"?: string | null,"os_id"?: string | null,"pedido_id"?: string | null,"posicao"?: number,"prazo"?: string | null,"prioridade"?: string,"quadro_id"?: string | null,"recurso_id"?: string | null,"ref_id"?: string | null,"ref_tipo"?: string | null,"regra_id"?: string | null,"responsavel_id"?: string | null,"responsavel_origem"?: string | null,"resultado"?: string | null,"sistema": string,"sla_horas_uteis"?: number | null,"status"?: string,"status_mudou_em"?: string,"tarefa_mae_id"?: string | null,"tarefa_mae_sistema"?: string | null,"tempo_gasto_minutos"?: number,"time_id"?: string | null,"tipo"?: string,"titulo": string,"updated_at"?: string,"versao"?: number
                  }
                  Update: {
                    "avisado_em"?: string | null,"campos_travados"?: (string)[],"chave_idempotencia"?: string | null,"coluna_id"?: string | null,"coluna_retida_id"?: string | null,"compra_id"?: string | null,"concluida_em"?: string | null,"conclusao"?: string,"created_at"?: string,"criado_por_id"?: string | null,"cronometro_iniciado_em"?: string | null,"descricao"?: string | null,"estimativa_minutos"?: number | null,"etiquetas"?: (string)[],"evento_conclusao"?: string | null,"fim_previsto"?: string | null,"id"?: string,"iniciada_em"?: string | null,"inicio_previsto"?: string | null,"item_id"?: string | null,"lembrar_em"?: string | null,"motivo_cancelamento"?: string | null,"motivo_espera"?: string | null,"origem_evento"?: string | null,"origem_evento_id"?: string | null,"os_id"?: string | null,"pedido_id"?: string | null,"posicao"?: number,"prazo"?: string | null,"prioridade"?: string,"quadro_id"?: string | null,"recurso_id"?: string | null,"ref_id"?: string | null,"ref_tipo"?: string | null,"regra_id"?: string | null,"responsavel_id"?: string | null,"responsavel_origem"?: string | null,"resultado"?: string | null,"sistema"?: string,"sla_horas_uteis"?: number | null,"status"?: string,"status_mudou_em"?: string,"tarefa_mae_id"?: string | null,"tarefa_mae_sistema"?: string | null,"tempo_gasto_minutos"?: number,"time_id"?: string | null,"tipo"?: string,"titulo"?: string,"updated_at"?: string,"versao"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "tarefas_coluna_id_fkey"
      columns: ["coluna_id"]
isOneToOne: false
      referencedRelation: "tarefa_colunas"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "tarefas_coluna_retida_id_fkey"
      columns: ["coluna_retida_id"]
isOneToOne: false
      referencedRelation: "tarefa_colunas"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "tarefas_quadro_id_fkey"
      columns: ["quadro_id"]
isOneToOne: false
      referencedRelation: "tarefa_quadros"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "tarefas_regra_id_fkey"
      columns: ["regra_id"]
isOneToOne: false
      referencedRelation: "regras_tarefa"
      referencedColumns: ["id"]
    }
                  ]
                },"tenants": {
                  Row: {
                    "cnpj": string | null,"cor_identificacao": string | null,"created_at": string,"default_currency": string,"default_locale": string,"empresa_codigo": string | null,"endereco_fiscal": Json | null,"id": string,"inscricao_estadual": string | null,"inscricao_municipal": string | null,"name": string,"nome_fantasia": string | null,"organization_id": string | null,"plan": string,"razao_social": string | null,"regime_tributario": string | null,"settings": NonNullable<Json>,"slug": string,"status": Database["public"]['Enums']["tenant_status"],"uf": string | null,"updated_at": string,"xbz_last_sync_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cnpj"?: string | null,"cor_identificacao"?: string | null,"created_at"?: string,"default_currency"?: string,"default_locale"?: string,"empresa_codigo"?: string | null,"endereco_fiscal"?: Json | null,"id"?: string,"inscricao_estadual"?: string | null,"inscricao_municipal"?: string | null,"name": string,"nome_fantasia"?: string | null,"organization_id"?: string | null,"plan"?: string,"razao_social"?: string | null,"regime_tributario"?: string | null,"settings"?: NonNullable<Json>,"slug": string,"status"?: Database["public"]['Enums']["tenant_status"],"uf"?: string | null,"updated_at"?: string,"xbz_last_sync_at"?: string | null
                  }
                  Update: {
                    "cnpj"?: string | null,"cor_identificacao"?: string | null,"created_at"?: string,"default_currency"?: string,"default_locale"?: string,"empresa_codigo"?: string | null,"endereco_fiscal"?: Json | null,"id"?: string,"inscricao_estadual"?: string | null,"inscricao_municipal"?: string | null,"name"?: string,"nome_fantasia"?: string | null,"organization_id"?: string | null,"plan"?: string,"razao_social"?: string | null,"regime_tributario"?: string | null,"settings"?: NonNullable<Json>,"slug"?: string,"status"?: Database["public"]['Enums']["tenant_status"],"uf"?: string | null,"updated_at"?: string,"xbz_last_sync_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "tenants_organization_id_fkey"
      columns: ["organization_id"]
isOneToOne: false
      referencedRelation: "organizations"
      referencedColumns: ["id"]
    }
                  ]
                },"uf": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"codigo_ibge": string,"created_at": string,"created_by": string | null,"id": string,"motivo_cancelamento": string | null,"nome": string,"regiao": string,"sigla": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo_ibge": string,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nome": string,"regiao": string,"sigla": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo_ibge"?: string,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nome"?: string,"regiao"?: string,"sigla"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [

                  ]
                },"user_organizations": {
                  Row: {
                    "created_at": string | null,"id": string,"is_default": boolean | null,"organization_id": string | null,"role": string | null,"user_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string | null,"id"?: string,"is_default"?: boolean | null,"organization_id"?: string | null,"role"?: string | null,"user_id"?: string | null
                  }
                  Update: {
                    "created_at"?: string | null,"id"?: string,"is_default"?: boolean | null,"organization_id"?: string | null,"role"?: string | null,"user_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "user_organizations_organization_id_fkey"
      columns: ["organization_id"]
isOneToOne: false
      referencedRelation: "organizations"
      referencedColumns: ["id"]
    }
                  ]
                },"user_roles": {
                  Row: {
                    "created_at": string,"id": string,"role": Database["public"]['Enums']["app_role"],"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"id"?: string,"role": Database["public"]['Enums']["app_role"],"user_id": string
                  }
                  Update: {
                    "created_at"?: string,"id"?: string,"role"?: Database["public"]['Enums']["app_role"],"user_id"?: string
                  }
                  Relationships: [

                  ]
                },"user_tenants": {
                  Row: {
                    "is_default": boolean,"joined_at": string,"role": Database["public"]['Enums']["app_role"],"tenant_id": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "is_default"?: boolean,"joined_at"?: string,"role"?: Database["public"]['Enums']["app_role"],"tenant_id": string,"user_id": string
                  }
                  Update: {
                    "is_default"?: boolean,"joined_at"?: string,"role"?: Database["public"]['Enums']["app_role"],"tenant_id"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "user_tenants_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"vinculo_externo": {
                  Row: {
                    "created_at": string,"created_by": string | null,"direcao": string,"entidade_externa": string,"entidade_local": string,"id": string,"id_externo": string,"id_local": string,"sincronizado_em": string | null,"sistema": string,"situacao": string,"tenant_id": string,"ultimo_erro": string | null,"ultimo_evento_id": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"direcao": string,"entidade_externa": string,"entidade_local": string,"id"?: string,"id_externo": string,"id_local": string,"sincronizado_em"?: string | null,"sistema": string,"situacao"?: string,"tenant_id": string,"ultimo_erro"?: string | null,"ultimo_evento_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"direcao"?: string,"entidade_externa"?: string,"entidade_local"?: string,"id"?: string,"id_externo"?: string,"id_local"?: string,"sincronizado_em"?: string | null,"sistema"?: string,"situacao"?: string,"tenant_id"?: string,"ultimo_erro"?: string | null,"ultimo_evento_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "vinculo_externo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"visao_salva": {
                  Row: {
                    "agrupamento": string | null,"colunas": NonNullable<Json>,"compartilhada": boolean,"created_at": string,"created_by": string | null,"filtros": NonNullable<Json>,"id": string,"nome": string,"ordenacao": NonNullable<Json>,"padrao": boolean,"tela": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"usuario_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "agrupamento"?: string | null,"colunas"?: NonNullable<Json>,"compartilhada"?: boolean,"created_at"?: string,"created_by"?: string | null,"filtros"?: NonNullable<Json>,"id"?: string,"nome": string,"ordenacao"?: NonNullable<Json>,"padrao"?: boolean,"tela": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string
                  }
                  Update: {
                    "agrupamento"?: string | null,"colunas"?: NonNullable<Json>,"compartilhada"?: boolean,"created_at"?: string,"created_by"?: string | null,"filtros"?: NonNullable<Json>,"id"?: string,"nome"?: string,"ordenacao"?: NonNullable<Json>,"padrao"?: boolean,"tela"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "visao_salva_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"webhook_events": {
                  Row: {
                    "created_at": string,"error_message": string | null,"id": string,"idempotency_key": string,"request_headers": Json | null,"response_payload": Json | null,"source": string,"status": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"error_message"?: string | null,"id"?: string,"idempotency_key": string,"request_headers"?: Json | null,"response_payload"?: Json | null,"source": string,"status"?: string,"updated_at"?: string
                  }
                  Update: {
                    "created_at"?: string,"error_message"?: string | null,"id"?: string,"idempotency_key"?: string,"request_headers"?: Json | null,"response_payload"?: Json | null,"source"?: string,"status"?: string,"updated_at"?: string
                  }
                  Relationships: [

                  ]
                }
          }
          Views: {
            "evento_fila_motivos": {
                  Row: {
                    "destino": string | null,"mais_antiga": string | null,"motivo": string | null,"quantidade": number | null
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"evento_fila_saude": {
                  Row: {
                    "ativo": boolean,"com_erro": number,"destino": string,"idade_minutos": number,"mortos": number,"pendentes": number,"sem_destino": number | null
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"evento_inbox_sem_tratador": {
                  Row: {
                    "mais_antigo": string | null,"mais_recente": string | null,"origem": string | null,"quantidade": number,"tipo": string
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"evento_rota_entrada": {
                  Row: {
                    "origem": string | null,"testes_recebidos": number,"ultimo_teste_recebido_em": string | null
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"evento_rota_saude": {
                  Row: {
                    "ativo": boolean,"destino": string,"situacao": string | null,"ultima_entrega_real_em": string | null,"ultimo_teste_em": string | null,"ultimo_teste_entregue_em": string | null,"ultimo_teste_erro": string | null,"ultimo_teste_status": string | null
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"tarefa_inbox_sem_tratador": {
                  Row: {
                    "mais_antigo": string | null,"mais_recente": string | null,"origem": string | null,"quantidade": number,"tipo": string
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"vw_chaves_sem_dono": {
                  Row: {
                    "coluna": string | null,"dono": string | null,"entidade": string | null,"pct_sem_chave": number | null,"sem_chave": number | null,"tabela": string | null,"total": number | null
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"vw_fonte_saude": {
                  Row: {
                    "ativa": boolean,"buscas_com_falha_24h": number | null,"categoria": string,"consumo_mes_usd": number | null,"erros_24h": number | null,"fila_processamento": number | null,"fonte_codigo": string,"fonte_nome": string,"teto_mes_usd": number | null,"ultima_execucao_em": string | null,"ultima_situacao": string | null
                  }
                  ComputedFields: never
                  Insert: {
                           "ativa"?: boolean | null,"buscas_com_falha_24h"?: never,"categoria"?: string | null,"consumo_mes_usd"?: never,"erros_24h"?: never,"fila_processamento"?: never,"fonte_codigo"?: string | null,"fonte_nome"?: string | null,"teto_mes_usd"?: never,"ultima_execucao_em"?: string | null,"ultima_situacao"?: string | null
                         }
                        Update: {
                           "ativa"?: boolean | null,"buscas_com_falha_24h"?: never,"categoria"?: string | null,"consumo_mes_usd"?: never,"erros_24h"?: never,"fila_processamento"?: never,"fonte_codigo"?: string | null,"fonte_nome"?: string | null,"teto_mes_usd"?: never,"ultima_execucao_em"?: string | null,"ultima_situacao"?: string | null
                         }
                        Relationships: [

                  ]
                },"vw_fornecedor_resumo": {
                  Row: {
                    "aceita_inspecao_terceiro": boolean | null,"aceita_trade_assurance": boolean | null,"cidade": string | null,"classe": string,"classe_pontuacao": number,"classe_revisada_em": string | null,"codigo": string,"email_geral": string | null,"embarques_registrados": number | null,"evidencias": number | null,"exporta_direto": boolean | null,"fornecedor_id": string,"importadores_atendidos": number | null,"ja_e_nosso_fornecedor": boolean | null,"nome": string,"nome_curto": string | null,"nome_local": string | null,"nota_geral": number | null,"origem": string,"pais": string | null,"provincia": string | null,"sancao_resultado": string,"sancao_triado_em": string | null,"singu_fornecedor_id": string | null,"site": string | null,"status": string,"telefone": string | null,"tem_conta_verificada": boolean,"tipo_declarado": string,"ultimo_dado": string | null,"valor_12m_usd": number | null
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                },"vw_importador_fornecedores": {
                  Row: {
                    "ativa_ultimos_12m": boolean,"cidade": string | null,"classe": string,"classe_pontuacao": number,"fornecedor_id": string,"fornecedor_nome": string,"fornecedor_status": string,"importador_codigo": string,"importador_id": string,"importador_nome": string,"ja_e_nosso_fornecedor": boolean | null,"ncms_principais": NonNullable<Json>,"nota_geral": number | null,"pais": string | null,"participacao_embarques_pct": number | null,"participacao_valor_pct": number | null,"peso_total_kg": number | null,"primeiro_embarque": string | null,"qtd_embarques": number,"recalculada_em": string,"ultimo_embarque": string | null,"valor_total_usd": number | null
                  }
                  ComputedFields: never
                  Relationships: [
                    {
      foreignKeyName: "relacao_comercial_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "relacao_comercial_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "relacao_comercial_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "relacao_comercial_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    }
                  ]
                },"vw_importador_resumo": {
                  Row: {
                    "achados_nao_vistos": number | null,"cnpjs": number | null,"codigo": string,"dados_recalculados_em": string | null,"embarques_12m": number | null,"fontes": string | null,"fornecedores_conhecidos": number | null,"importador_id": string,"monitorado": boolean,"nome_comercial": string,"papel": string,"prioridade": number,"razao_social_principal": string | null,"relacoes_ativas_12m": number | null,"segmento": string | null,"ufs": string | null,"ultimo_dado": string | null,"valor_12m_usd": number | null
                  }
                  ComputedFields: never
                  Insert: {
                           "achados_nao_vistos"?: never,"cnpjs"?: never,"codigo"?: string | null,"dados_recalculados_em"?: never,"embarques_12m"?: never,"fontes"?: never,"fornecedores_conhecidos"?: never,"importador_id"?: string | null,"monitorado"?: boolean | null,"nome_comercial"?: string | null,"papel"?: string | null,"prioridade"?: number | null,"razao_social_principal"?: string | null,"relacoes_ativas_12m"?: never,"segmento"?: string | null,"ufs"?: never,"ultimo_dado"?: never,"valor_12m_usd"?: never
                         }
                        Update: {
                           "achados_nao_vistos"?: never,"cnpjs"?: never,"codigo"?: string | null,"dados_recalculados_em"?: never,"embarques_12m"?: never,"fontes"?: never,"fornecedores_conhecidos"?: never,"importador_id"?: string | null,"monitorado"?: boolean | null,"nome_comercial"?: string | null,"papel"?: string | null,"prioridade"?: number | null,"razao_social_principal"?: string | null,"relacoes_ativas_12m"?: never,"segmento"?: string | null,"ufs"?: never,"ultimo_dado"?: never,"valor_12m_usd"?: never
                         }
                        Relationships: [

                  ]
                },"vw_matriz_importador_fornecedor": {
                  Row: {
                    "classe": string,"embarques": number | null,"fornecedor_id": string,"fornecedor_nome": string,"fornecedor_status": string,"importador_codigo": string,"importador_id": string,"importador_nome": string,"importador_papel": string,"importadores_atendidos": number | null,"ultimo_embarque": string | null,"valor_usd": number | null
                  }
                  ComputedFields: never
                  Relationships: [
                    {
      foreignKeyName: "relacao_comercial_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "relacao_comercial_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "relacao_comercial_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "relacao_comercial_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    }
                  ]
                },"vw_preco_ncm_comparado": {
                  Row: {
                    "ano_mes": string | null,"diferenca_pct": number | null,"embarques": number | null,"ncm_codigo": string | null,"pais": string | null,"pais_origem_id": string | null,"peso_oficial_kg": number | null,"peso_registrado_kg": number | null,"preco_oficial_kg_usd": number | null,"preco_registrado_kg_usd": number | null,"valor_oficial_usd": number | null,"valor_registrado_usd": number | null
                  }
                  ComputedFields: never
                  Relationships: [

                  ]
                }
          }
          Functions: {
            "_chave_dados_bancarios":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"_invoke_edge_function":
{ Args: { "_name": string }; Returns: number
                           },
"acesso_auditar":
{ Args: { "p_acao": string,"p_antes"?: Json,"p_colaborador_id"?: string,"p_depois"?: Json,"p_entidade": string,"p_entidade_id": string,"p_origem"?: string,"p_tenant_id"?: string }; Returns: number
                           },
"acesso_chefe_id":
{ Args: { "p_time_id": string }; Returns: string
                           },
"acesso_meu_colaborador_id":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"acesso_meu_time_id":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"acesso_meus_papeis":
{ Args: { "p_sistema"?: string }; Returns: {
              "origem": string,"papel": string,"sistema": string
            }[]
                           },
"acesso_minha_conta_id":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"acesso_pode":
{ Args: { "p_acao": string,"p_alvo"?: string,"p_entidade": string,"p_escopo"?: string,"p_sistema"?: string,"p_time"?: string }; Returns: boolean
                           },
"acesso_tem_papel":
{ Args: { "p_papel": string,"p_sistema"?: string }; Returns: boolean
                           },
"audit_log_conteudo_canonico":
{ Args: { "r": Omit<Database["public"]['Tables']["audit_logs"]['Row'], Database["public"]['Tables']["audit_logs"]['ComputedFields']> }; Returns: string
                           },
"chaves_mestras_aplicar":
{ Args: Record<PropertyKey, never>; Returns: {
              "acao": string,"coluna": string,"tabela": string
            }[]
                           },
"chaves_sem_dono":
{ Args: Record<PropertyKey, never>; Returns: {
              "coluna": string,"dono": string,"entidade": string,"sem_chave": number,"tabela": string,"total": number
            }[]
                           },
"check_rate_limit":
{ Args: { "_endpoint": string,"_identifier": string,"_max_requests"?: number,"_window_seconds"?: number }; Returns: {
              "allowed": boolean,"remaining": number,"retry_after_seconds": number
            }[]
                           },
"cifrar_conta":
{ Args: { "p_texto": string }; Returns: string
                           },
"comex_edita_financeiro":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"comex_normalizar_termo_busca":
{ Args: { "p_termo": string }; Returns: string
                           },
"comex_papel_em":
{ Args: { "papeis": (Database["public"]['Enums']["app_role"])[] }; Returns: boolean
                           },
"comex_pode_configurar":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"comex_pode_forcar_etapa":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"comex_ve_dado_bancario":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"comex_ve_financeiro":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"configuracao_permite_edicao":
{ Args: { "p_editavel_por": string }; Returns: boolean
                           },
"configuracao_sistema_semear":
{ Args: { "p_tenant_id": string }; Returns: number
                           },
"cron_watchdog":
{ Args: Record<PropertyKey, never>; Returns: undefined
                           },
"current_tenant_id":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"decifrar_conta":
{ Args: { "p_cifra": string }; Returns: string
                           },
"evento_inbox_processar":
{ Args: { "p_evento_id": string,"p_processar"?: string }; Returns: Json
                           },
"eventos_cron_valido":
{ Args: { "p_token": string }; Returns: boolean
                           },
"eventos_destino_ativar":
{ Args: { "p_ativo": boolean,"p_nome": string }; Returns: boolean
                           },
"eventos_destino_salvar":
{ Args: { "p_ativo"?: boolean,"p_max_tentativas"?: number,"p_nome": string,"p_segredo_env": string,"p_tipos": (string)[],"p_url": string }; Returns: string
                           },
"eventos_finalizar":
{ Args: { "p_destino": string,"p_erro"?: string,"p_evento_id": string,"p_ok": boolean }; Returns: string
                           },
"eventos_publicar":
{ Args: { "p_chave_unica"?: string,"p_dados"?: Json,"p_ids"?: Json,"p_origem": string,"p_tipo": string,"p_versao"?: number }; Returns: string
                           },
"eventos_receber":
{ Args: { "p_dados": Json,"p_evento_id": string,"p_ids": Json,"p_ocorrido_em": string,"p_origem": string,"p_processar"?: string,"p_tipo": string }; Returns: boolean
                           },
"eventos_reenfileirar":
{ Args: { "p_destino"?: string,"p_evento_id": string }; Returns: number
                           },
"eventos_reenviar_janela":
{ Args: { "p_ate": string,"p_de": string,"p_destino": string }; Returns: number
                           },
"eventos_reprocessar_entrada":
{ Args: { "p_evento_id": string }; Returns: boolean
                           },
"eventos_reprocessar_sem_tratador":
{ Args: { "p_desde"?: string,"p_limite"?: number,"p_tipo"?: string }; Returns: number
                           },
"eventos_republicar_sem_destino":
{ Args: { "p_limite"?: number,"p_tipo"?: string }; Returns: number
                           },
"eventos_reservar_lote":
{ Args: { "p_limite"?: number }; Returns: Json
                           },
"eventos_rota_testar":
{ Args: { "p_destino"?: string,"p_origem": string }; Returns: Json
                           },
"eventos_segredo_destino":
{ Args: { "p_nome": string }; Returns: string
                           },
"get_my_organization":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"get_my_permissions":
{ Args: Record<PropertyKey, never>; Returns: {
              "action": string,"module": string
            }[]
                           },
"get_user_grupo_id":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"get_user_role":
{ Args: { "_user_id": string }; Returns: Database["public"]['Enums']["app_role"]
                           },
"has_role":
{ Args: { "_role": Database["public"]['Enums']["app_role"],"_user_id": string }; Returns: boolean
                           },
"normalizar_nome_empresa":
{ Args: { "nome": string }; Returns: string
                           },
"perfil_atual":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"perfil_no_meu_grupo":
{ Args: { "_org_id": string,"_tenant_id": string }; Returns: boolean
                           },
"promo_tarefas_agenda_saude":
{ Args: Record<PropertyKey, never>; Returns: {
              "agendado": boolean,"ativo": boolean,"nome": string,"ultima_execucao": string,"ultimo_status": string
            }[]
                           },
"resolve_stale_system_error_alerts":
{ Args: Record<PropertyKey, never>; Returns: number
                           },
"tarefas_abrir_papel_vago":
{ Args: { "p_escopo": string,"p_evento_id": string,"p_papel": string,"p_sistema": string,"p_sistema_papel": string,"p_time_id": string }; Returns: string
                           },
"tarefas_ajustar_para_janela":
{ Args: { "p_abre"?: string,"p_fecha"?: string,"p_feriados"?: (string)[],"p_fuso"?: string,"p_instante": string }; Returns: string
                           },
"tarefas_andar_dias_uteis":
{ Args: { "p_dia": string,"p_feriados": (string)[],"p_n": number,"p_sentido": number }; Returns: string
                           },
"tarefas_api_atualizar":
{ Args: { "p_autor_id": string,"p_patch": Json,"p_tarefa_id": string,"p_versao": number }; Returns: Json
                           },
"tarefas_api_listar":
{ Args: { "p_desde_seq"?: number,"p_responsavel_id": string }; Returns: Json
                           },
"tarefas_aplicar_acesso":
{ Args: { "p_dados": Json,"p_evento_id": string,"p_tipo": string }; Returns: Json
                           },
"tarefas_aplicar_carteira":
{ Args: { "p_dados": Json,"p_evento_id": string }; Returns: Json
                           },
"tarefas_aplicar_colaborador":
{ Args: { "p_dados": Json,"p_tipo": string }; Returns: Json
                           },
"tarefas_aplicar_ferias":
{ Args: { "p_dados": Json,"p_tipo": string }; Returns: Json
                           },
"tarefas_avaliar_condicao":
{ Args: { "p_condicao": Json,"p_dados": Json }; Returns: boolean
                           },
"tarefas_avaliar_folha":
{ Args: { "c": Json,"p_dados": Json }; Returns: boolean
                           },
"tarefas_condicao_data":
{ Args: { "p_valor": Json }; Returns: string
                           },
"tarefas_condicao_valida":
{ Args: { "p_cond": Json,"p_nivel"?: number }; Returns: boolean
                           },
"tarefas_config":
{ Args: { "p_chave": string,"p_padrao": Json }; Returns: Json
                           },
"tarefas_cronometro":
{ Args: { "p_acao": string,"p_minutos"?: number,"p_tarefa_id": string }; Returns: Json
                           },
"tarefas_dados_por_item":
{ Args: { "p_dados": Json,"p_para_cada": string }; Returns: Json[]
                           },
"tarefas_dia_util":
{ Args: { "p_data": string,"p_feriados": (string)[] }; Returns: boolean
                           },
"tarefas_dias_uteis_entre":
{ Args: { "p_a": string,"p_b": string,"p_feriados": (string)[] }; Returns: number
                           },
"tarefas_disponivel":
{ Args: { "p_colaborador_id": string }; Returns: boolean
                           },
"tarefas_eh_dia_util":
{ Args: { "p_data": string }; Returns: boolean
                           },
"tarefas_fechar_papeis_preenchidos":
{ Args: { "p_tipo": string }; Returns: (string)[]
                           },
"tarefas_feriados_do_espelho":
{ Args: { "p_cidade"?: string,"p_uf"?: string }; Returns: (string)[]
                           },
"tarefas_horas_uteis_entre":
{ Args: { "p_fim": string,"p_inicio": string }; Returns: number
                           },
"tarefas_meu_colaborador_id":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"tarefas_modelo_aviso_aprovar":
{ Args: { "p_aprovar"?: boolean,"p_id": string }; Returns: Json
                           },
"tarefas_modelo_aviso_ligar":
{ Args: { "p_ativo": boolean,"p_id": string }; Returns: Json
                           },
"tarefas_modelo_aviso_salvar":
{ Args: { "p_modelo": Json }; Returns: Json
                           },
"tarefas_ocupantes":
{ Args: { "p_departamento"?: string,"p_papel": string,"p_sistema"?: string }; Returns: (string)[]
                           },
"tarefas_origem":
{ Args: { "p_criado_por_id": string,"p_regra_id": string,"p_responsavel_id": string }; Returns: string
                           },
"tarefas_pode":
{ Args: { "p_acao": string,"p_criado_por_id": string,"p_responsavel_id": string,"p_time_id": string }; Returns: boolean
                           },
"tarefas_pode_aprovar_aviso":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"tarefas_pode_configurar":
{ Args: { "p_time_id": string }; Returns: boolean
                           },
"tarefas_pode_configurar_algum":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"tarefas_pode_mudar_prazo":
{ Args: { "p_criado_por_id": string,"p_responsavel_id": string }; Returns: boolean
                           },
"tarefas_pode_na_tarefa":
{ Args: { "p_acao": string,"p_tarefa_id": string }; Returns: boolean
                           },
"tarefas_pode_no_anexo":
{ Args: { "p_acao": string,"p_caminho": string }; Returns: boolean
                           },
"tarefas_pode_ver_quadro":
{ Args: { "p_quadro_id": string }; Returns: boolean
                           },
"tarefas_prazo_da_regra":
{ Args: { "p_agora"?: string,"p_dados": Json,"p_regra": Omit<Database["public"]['Tables']["regras_tarefa"]['Row'], Database["public"]['Tables']["regras_tarefa"]['ComputedFields']> }; Returns: string
                           },
"tarefas_prazo_horas_uteis":
{ Args: { "p_horas": number,"p_inicio": string }; Returns: string
                           },
"tarefas_preencher_modelo":
{ Args: { "p_dados": Json,"p_modelo": string }; Returns: string
                           },
"tarefas_processar_evento":
{ Args: { "p_dados": Json,"p_evento_id": string,"p_origem": string,"p_tipo": string }; Returns: Json
                           },
"tarefas_proximo_dia_util":
{ Args: { "p_data": string,"p_feriados": (string)[] }; Returns: string
                           },
"tarefas_publicar_ponte":
{ Args: { "p_prazo_anterior": string,"p_status_anterior": string,"t": Omit<Database["public"]['Tables']["tarefas"]['Row'], Database["public"]['Tables']["tarefas"]['ComputedFields']> }; Returns: string
                           },
"tarefas_regra_remover":
{ Args: { "p_apagar"?: boolean,"p_id": string }; Returns: Json
                           },
"tarefas_regra_salvar":
{ Args: { "p_regra": Json }; Returns: Json
                           },
"tarefas_resolver_responsavel":
{ Args: { "p_base"?: string,"p_dados": Json,"p_quadro_id"?: string,"p_resp": Json,"p_time_id": string }; Returns: Json
                           },
"tarefas_responsavel_valido":
{ Args: { "p_resp": Json }; Returns: boolean
                           },
"tarefas_robo_acao":
{ Args: { "a": Json,"p_exec": Omit<Database["public"]['Tables']["tarefa_robo_execucoes"]['Row'], Database["public"]['Tables']["tarefa_robo_execucoes"]['ComputedFields']>,"p_ordem": number,"p_robo": Omit<Database["public"]['Tables']["tarefa_robos"]['Row'], Database["public"]['Tables']["tarefa_robos"]['ComputedFields']> }; Returns: Json
                           },
"tarefas_robo_acao_valida":
{ Args: { "a": Json }; Returns: boolean
                           },
"tarefas_robo_enfileirar":
{ Args: { "p_chave": string,"p_dados"?: Json,"p_gatilho": string,"p_robo_id": string,"p_robo_versao": number,"p_tarefa_id": string }; Returns: string
                           },
"tarefas_robo_executar":
{ Args: { "p_agora"?: string,"p_execucao_id": string }; Returns: string
                           },
"tarefas_robo_ligar":
{ Args: { "p_ativo": boolean,"p_id": string }; Returns: Json
                           },
"tarefas_robo_salvar":
{ Args: { "p_robo": Json }; Returns: Json
                           },
"tarefas_robos_reprocessar":
{ Args: { "p_execucao_id": string }; Returns: boolean
                           },
"tarefas_robos_rodar":
{ Args: { "p_agora"?: string,"p_limite"?: number }; Returns: Json
                           },
"tarefas_rodizio_escolher":
{ Args: { "p_chave": string,"p_criterio": string,"p_membros": (string)[],"p_quadro_id": string,"p_time_id": string }; Returns: string
                           },
"tarefas_somar_dias_uteis":
{ Args: { "p_feriados": (string)[],"p_inicio": string,"p_n": number }; Returns: string
                           },
"tarefas_somar_horas_uteis":
{ Args: { "p_abre"?: string,"p_fecha"?: string,"p_feriados"?: (string)[],"p_fuso"?: string,"p_horas": number,"p_inicio": string }; Returns: string
                           },
"tarefas_status_publicacao":
{ Args: { "p_retorno": string }; Returns: string
                           },
"tarefas_subtrair_dias_uteis":
{ Args: { "p_feriados": (string)[],"p_fim": string,"p_n": number }; Returns: string
                           },
"tarefas_trata_tipo":
{ Args: { "p_tipo": string }; Returns: boolean
                           },
"tarefas_ultimo_dia_util_ate":
{ Args: { "p_data": string,"p_feriados": (string)[] }; Returns: string
                           },
"tarefas_valor":
{ Args: { "p_campo": string,"p_dados": Json }; Returns: Json
                           },
"tarefas_varrer_atrasos":
{ Args: { "p_agora"?: string }; Returns: number
                           },
"tenant_in_my_group":
{ Args: { "_tenant_id": string }; Returns: boolean
                           },
"upsert_cron_heartbeat":
{ Args: { "p_error"?: string,"p_job_name": string,"p_status": string }; Returns: undefined
                           },
"user_belongs_to_tenant":
{ Args: { "_tenant_id": string,"_user_id": string }; Returns: boolean
                           },
"usuario_pode_exportar":
{ Args: { "p_escopo": string }; Returns: boolean
                           },
"validar_cnpj":
{ Args: { "cnpj": string }; Returns: boolean
                           },
"verificar_integridade_audit_logs":
{ Args: Record<PropertyKey, never>; Returns: {
              "detalhe": string,"primeiro_divergente": string,"sequencia_divergente": number,"situacao": string,"total_registros": number,"verificados_ate": number
            }[]
                           }
          }
          Enums: {
            "app_role": "admin"|"coordinator"|"buyer"|"finance"|"viewer"|"diretor"|"assistente","audit_action_type": "create"|"update"|"delete"|"view"|"export"|"login"|"logout"|"approve"|"reject"|"cancel","audit_entity_type": "solicitacao"|"cotacao"|"pedido"|"pagamento"|"fornecedor"|"usuario"|"configuracao"|"relatorio","categoria_fonte": "embarques"|"cadastro_empresa"|"cambio"|"tributos"|"estatistica"|"conformidade"|"rastreio"|"marketplace"|"frete"|"calendario"|"ia"|"logistica","plataforma_fornecedor": "alibaba"|"made_in_china"|"global_sources"|"dhgate"|"hktdc"|"sourcing_hktdc"|"c1688"|"chinagoods"|"indiamart"|"tradeindia"|"site_proprio"|"linkedin"|"outro","sistema_externo": "supply"|"gifts"|"finance"|"singu"|"estoki"|"loggi"|"zapp"|"dp"|"logcomex"|"rastreio"|"portal_unico","status_execucao": "agendada"|"em_andamento"|"concluida"|"concluida_com_avisos"|"falhou"|"cancelada","tenant_status": "active"|"suspended"|"trial"|"churned","tipo_fonte": "api"|"arquivo"|"manual"|"dados_abertos"|"conector_mcp"|"raspagem_terceiro"
          }
          CompositeTypes: {
            [_ in never]: never
          }
        }
}

type DatabaseWithoutInternals = Omit<Database, '__InternalSupabase'>

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
  ? (DefaultSchema["Tables"] & DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
      Row: infer R
    }
    ? R
    : never
  : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
  ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Insert: infer I
    }
    ? I
    : never
  : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
  ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Update: infer U
    }
    ? U
    : never
  : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never
> = DefaultSchemaEnumNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
  ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
  : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never
> = PublicCompositeTypeNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
  ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
  : never

export const Constants = {
  "graphql_public": {
          Enums: {

          }
        },"public": {
          Enums: {
            "app_role": ["admin", "coordinator", "buyer", "finance", "viewer", "diretor", "assistente"],"audit_action_type": ["create", "update", "delete", "view", "export", "login", "logout", "approve", "reject", "cancel"],"audit_entity_type": ["solicitacao", "cotacao", "pedido", "pagamento", "fornecedor", "usuario", "configuracao", "relatorio"],"categoria_fonte": ["embarques", "cadastro_empresa", "cambio", "tributos", "estatistica", "conformidade", "rastreio", "marketplace", "frete", "calendario", "ia", "logistica"],"plataforma_fornecedor": ["alibaba", "made_in_china", "global_sources", "dhgate", "hktdc", "sourcing_hktdc", "c1688", "chinagoods", "indiamart", "tradeindia", "site_proprio", "linkedin", "outro"],"sistema_externo": ["supply", "gifts", "finance", "singu", "estoki", "loggi", "zapp", "dp", "logcomex", "rastreio", "portal_unico"],"status_execucao": ["agendada", "em_andamento", "concluida", "concluida_com_avisos", "falhou", "cancelada"],"tenant_status": ["active", "suspended", "trial", "churned"],"tipo_fonte": ["api", "arquivo", "manual", "dados_abertos", "conector_mcp", "raspagem_terceiro"]
          }
        }
} as const
